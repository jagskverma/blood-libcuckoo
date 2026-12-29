# Concurrent cuckoo table performance

**Blood led all 48 presized comparisons on median throughput.** Across the 16 four-worker cases it delivered 1.65× the C++ throughput and 0.70× its p99 latency by geometric mean. The old table delivered 0.63× throughput and 3.17× p99 with four workers. The comparison uses each run's own C++ baseline. Results reflect this M5 and these workloads.

There is an important limit. **If the table grows during prefill, the result changes.** Each expanded shard uses a mutex. In the independent post-growth control, Blood led five of eight cells but delivered just 0.96× C++ throughput overall. See the maintenance results below before choosing a capacity.

[Performance checks](results/comparison.md) · [All matched trials](results/matched.md) · [Method](METHOD.md) · [Archived release](../baseline/BENCHMARK.md) · [Source audit](DECISIONS.md)

## What changed

|Workers|Old 64 shards / C++|Revised 64 / C++|Revised 512 / C++|Revised 512 p99 / C++|
|---:|---:|---:|---:|---:|
|1|1.08×|1.38×|1.35×|0.52×|
|2|0.76×|1.46×|1.57×|0.74×|
|4|0.63×|1.44×|1.65×|0.70×|

The original implementation serialized every read and rejected write with a mutex. It also kept that mutex through a bounded breadth-first search when both buckets were full. Near saturation the search could examine 128 buckets and scan the queue repeatedly to check for duplicates. Increasing the number of shards alone helped, but left the search cost and read-side lock traffic.

The new implementation probes atomic data in a fixed allocation. Readers and rejected writes validate the shard version without changing it. A writer claims the same version before committing. A blocked insertion at or above 90.625% shard occupancy goes directly to growth if possible. The new constructor chooses 512 shards at the tested capacity. The old two-argument constructor still honors the chosen shard count. [Implementation and memory ordering](DECISIONS.md)

## Four workers at 75% initial occupancy

Each run attempted 800,000 operations. Throughput is in millions of attempts per second. Times are p99 in ns. Ratios compare unrounded medians across six measured trials, after a warm-up. The matched table includes success counts, p50, p95, p99, trial ranges, coefficients of variation, resident memory and final sizes.

|Workload|Keys|Blood|C++|Ratio|Blood p99|C++ p99|
|---|---|---:|---:|---:|---:|---:|
|Read-heavy|Uniform|185.01|132.96|1.39×|84|125|
|Read-heavy|Hot|222.56|46.53|4.78×|125|417|
|Mixed|Uniform|82.94|69.85|1.19×|209|209|
|Mixed|Hot|93.57|41.65|2.25×|250|458|
|Write-heavy|Uniform|113.24|108.10|1.05×|125|125|
|Write-heavy|Hot|64.17|37.74|1.70×|292|458.5|
|Grow|Uniform|38.25|24.93|1.53×|625|938|
|Grow|Hot|36.98|28.25|1.31×|645.5|813|

![Throughput ratios at 75%](results/speed-75.svg)

![Tail latency ratios at 75%](results/tail-75.svg)

[Throughput at 50%](results/speed-50.svg) · [Tail latency at 50%](results/tail-50.svg) · [Summary CSV](results/summary.csv) · [1,008 raw trials](results/raw.csv) · [Load checks](results/load-all.csv)

Across both occupancies, p99 fell in 13 four-worker cases and tied in three. Several differences were small relative to trial variation. The clock quantized short samples in roughly 42 ns steps. A recorded zero means both reads fell on one tick. Wins count higher medians and do not constitute a statistical significance test.

## Native loops and automatic growth

The C++ adapter incurs a boundary crossing per call in the matched comparison. To check its effect, both implementations also ran their own loops with fresh traces and latency sampling disabled. Blood led all 16 presized four-worker cells with a 1.78× geometric mean ratio. Some wins were narrow. See [paired wins and ranges](results/comparison.md) and [raw native-loop trials](results/control.csv).

The additional post-growth test starts both maps at 65,536 slots. They reach 262,144 slots during prefill before timing. With no maintenance, uniform read and mixed throughput both fell to about 0.54× C++. This exposes the cost of returning to mutex access in the expanded shards. A continuous service should size the initial allocation for its expected load and allow room for uneven shard occupancy. The constructor controls initial capacity. Throughput still depends on key distribution and subsequent growth.

### Repacking at a quiet point

When a bulk import ends and workers can pause, `cuckoo.repack(mut t,slots)` can replace the initial storage. The separate [timed repack test](results/repack.md) charges the entire pause to the next 800,000 operations. Blood led seven of eight cases with a geometric mean ratio of 1.57×. The per-cell median pause was 0.30–0.32 ms. Uniform write-heavy throughput was 111.52 versus 114.04 Mops/s, a 2.2% deficit, with C++ ahead on all six pairs. No pause was excluded from the Blood rate. The [raw maintenance data](results/repack.csv) uses new seeds.

## Memory and growth

At 1,572,864 live keys, both implementations ended with 2,097,152 live slots. The isolated process high water matched the final RSS reading. This measurement includes allocator retention and can miss very short peaks. The incremental bytes per key subtract starting RSS.

|Engine|Final and peak RSS|Incremental B/key|Doubles|Median of maximum growth-call times|
|---|---:|---:|---:|---:|
|Blood 512|56.09 MiB|36.10|1,024|41.15 µs|
|Blood 64|51.55 MiB|33.08|128|114.94 µs|
|C++|69.02 MiB|44.72|2|2,543.54 µs|

Blood 512 used 19.28% fewer incremental bytes per key than C++ here. The previous Blood release used just 27.37 B/key. The new implementation keeps its initial array alive for outstanding readers and uses more shards. Different sizes can reverse the memory result. In the matched 75% uniform four-worker Grow case, Blood used 47.96 MiB versus 44.25 MiB for C++ including buffers. See the [matched measurements](results/matched.md) for C++ and all other scenarios. A shard double is smaller and more frequent than a whole-map double. The original map can defer work. These call times measure the delay seen by individual inserts. They cannot establish the duration of a global stall.

[Memory measurements](results/memory.csv) · [Growth percentiles and raw stock summary](results/baselines.md)

## Separate upstream benchmark

The unmodified universal benchmark at four workers delivered 117.55, 110.63, 43.76 and 38.50 Mops/s in the read, mixed, write and growth cases respectively. It has a different generator, hash, upsert operation and timing boundary. Use these values only as [stock results](results/stock/). The [method](METHOD.md) covers the original 300% assertion failure and the 150% measured workload. All throughput ratios above come from matched comparisons.

## Which changes mattered?

The [diagnostic table](results/diagnosis.md) gives rates and p99 for the same inputs and six interleaved implementations. [Raw data](results/diagnose.csv) includes the warm-ups.

- **Shard contention.** Changing only the old table's shard count from 64 to 512 raised uniform read throughput from 51.11 to 112.92 Mops/s. The latter still trailed C++ at 135.68. During uniform growth, 512 shards alone made the old result slightly worse, from 24.92 to 23.38 Mops/s.
- **Unnecessary exclusive access.** Forcing the new implementation to claim the version even when a call could finish without writing reduced hot read throughput from 224.00 to 83.71 Mops/s. The corresponding uniform mixed rates were 151.14 and 107.30. These tests isolate exclusive claims within the new design. They do not attribute the whole improvement to one machine instruction or to the language.
- **Searching nearly full shards.** With the new data layout and version protocol unchanged, waiting for the bounded search to fail before growing yielded 22.99 Mops/s and 4,208 ns p99 during uniform growth. Earlier growth yielded 48.33 Mops/s and 458 ns. The trade-off is that a shard can now double even when a longer search might have found space.

## Reproducibility

This was a local run on an Apple M5 with 24 GiB, macOS 27.2.1, Blood 0.0.25 and Apple Clang 21.0.0. The original is [efficient/libcuckoo at ffd9688](https://github.com/efficient/libcuckoo/tree/ffd968880e11a48873ed30295d2d2e062137d378). Both builds used optimization level 3. The [load gate](comparison/quiet.sh) checks before each group and cannot prevent a job starting mid-group. Run-to-run changes in absolute rates were substantial, including for C++. In particular, compare the 82.94 Mops/s matched uniform mixed rate with the 151.14 diagnostic rate, and the corresponding 69.85 and 120.89 for C++. Use within-group ratios.

The source and data for the old release are preserved in baseline/ (local output). The revision passed [24 release seeds](results/tests.log), six each under [ThreadSanitizer](results/tsan.log) and [AddressSanitizer](results/asan.log), four [forced version retirement seeds](results/rollover.log), and [adapter parity checks](results/adapter.log). The tests are finite. They cannot rule out all possible schedules. The [binary audit](results/audit.txt) confirms that the product uses only libSystem. [Build and test commands](README.md) · [Environment](results/environment.txt) · [Source checksums](results/bench-sources.txt).
