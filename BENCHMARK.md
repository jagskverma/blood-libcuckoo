# Automatic growth in Blood

**Blood beat the pinned C++ map in all 24 native growth scenarios.** Four workers continued from each import into the next operations without a global pause. The timed live run included all 153,600 import inserts. Blood led all 48 paired live trials and delivered **1.90×** the C++ throughput by geometric mean. The two post-growth controls excluded preparation. No comparison called repack.

[Growth results](results/growth.md) · [Growth data](results/growth.csv) · [All matched trials](results/matched.md) · [Protocol](METHOD.md) · [Previous release](prior/BENCHMARK.md) · [Source audit](DECISIONS.md)

## How the gap closed

The [previous release](prior/table.blood) permanently routed a shard through its mutex on the first split. That serialized even successful lookups and failed inserts. With four workers, the previous release delivered 0.96× C++ throughput in the archived two-doubling test. Rebuilding that code under the current driver gave 0.98× in the same scenario.

[The new table](table.blood) keeps each version and size level together. A writer splits one shard into stable storage. It changes the occupancy masks and publishes the new level with the successful insert. Readers retry if their version changed. The probe now checks four keys as a group. A split copies a four-slot row and partitions its occupancy bits together. The [pilot](results/growth-tuning/README.md) found that moving one slot at a time had raised median split latency. These changes are measured together in the release comparison.

|Four-worker test|Current / C++|Previous / C++|Current vs previous|Median wins vs C++|Paired wins vs C++|
|---|---:|---:|---:|---:|---:|
|After two doublings|1.88×|0.98×|+91.40%|8/8|47/48|
|Live import and follow-on traffic|1.90×|1.19×|+59.48%|8/8|48/48|
|After six doublings|1.75×|0.98×|+78.63%|8/8|46/48|
|Presized control|1.86×|1.65×|+12.98%|8/8|46/48|

![Blood throughput relative to C++ across growth workloads](results/growth.svg)

Each row covers four operation mixes and both uniform and hot keys. Ratios use unrounded medians, then a geometric mean with equal weight per scenario. Each engine runs 800,000 attempts on each of six measured traces after a warm-up. The two Blood builds use the same driver. C++ executes a native loop with one call per worker. All use 64-bit keys, 64-bit values and the same hash. The live suffix permits access to the original shared keys and each worker's own import range. The worker does not wait for the others before starting that suffix.

The narrowest two-doubling lead was uniform writes at 77.88 vs 71.43 million attempts/s, or 1.09×. The four-worker hot read case reached 3.98×. The corresponding [sampled control](results/growth.md#sampled-latency-after-growth) found six lower p99s, one tie and one loss. Uniform write p99 was 250 vs 208.5 ns. See [success counts, p50/p95/p99, ranges, CV and RSS](results/growth-summary.csv). Zero percentiles denote unsampled loops.

## Checks against the previous Blood release

The separate [presized check](results/regression.md) used 12 measured pairs per scenario with fresh seeds. Across eight cases, throughput rose 28.09% with one worker and 10.60% with four. All one-worker medians rose. The four-worker medians fell on hot reads (−0.77%), hot mixed traffic (−1.64%), uniform writes (−2.14%) and hot writes (−5.36%). The middle eight paired changes straddled zero in all four cases. The separate six-trial presized comparison also showed lower hot mixed and hot write medians. Treat these as possible regressions.

The [paired growth-call test](results/pauses.md) found a median of 7.88 vs 8.29 µs, p95 of 9.71 vs 13.27 µs and p99 of 16.21 vs 21.25 µs. Incremental resident memory fell from 36.00 to 32.78 bytes/key. The table reserves 584 MiB of extra virtual space in this setup. This is separate from resident memory. Growth can stall calls on the affected shard. A shard beyond its window switches to the mutex fallback. See [memory and synchronization limits](README.md#after-automatic-growth).

## Wider comparison against efficient/libcuckoo

The [matched sweep](results/comparison.md) started at 50% or 75% fill. It covered one, two and four workers. Blood led all 48 throughput medians. Its p99 was lower in 45, tied in two and higher in one. The loss was the two-worker hot growth mix at 50% prefill (521 vs 500 ns). The sampled sweep calls the C++ adapter per operation. A second native-loop sweep removed this overhead. Blood led 16/16 presized medians at 1.94× overall and 8/8 after two doublings at 1.83×. This repeats the two-doubling seeds in a different run order.

|Workers|Throughput vs C++|p99 vs C++|Higher throughput|
|---:|---:|---:|---:|
|1|1.81×|0.51×|16/16|
|2|1.79×|0.68×|16/16|
|4|2.05×|0.61×|16/16|

[75% throughput chart](results/speed-75.svg) · [75% p99 chart](results/tail-75.svg) · [50% throughput chart](results/speed-50.svg) · [50% p99 chart](results/tail-50.svg) · [Machine-readable summary](results/summary.csv)

In the [memory sweep](results/baselines.md), 1,572,864 keys occupied 2,097,152 slots. Blood's median steady and peak process RSS were both 51.06 MiB vs 69.02 MiB for C++. Incremental resident bytes/key were 32.78 vs 44.75 (−26.75%). Blood's 1,024 shard growth events and C++'s two capacity changes have different granularity. C++ can defer migration. Growth-call percentiles measure the triggering insert and cannot establish a global worker pause.

The [unmodified upstream universal benchmark](results/baselines.md) ran separately with its own generator and default hash. It provides context only. The matched ratios use the original map at `ffd968880e11a48873ed30295d2d2e062137d378` through the comparison adapter. The [protocol](METHOD.md) documents the upstream workload assertion at longer trace lengths.

## Scope and reproducibility

These are local Apple M5 measurements. The [load gate](results/load-all.csv) delayed busy groups. CPU demand, scheduling and clock granularity still affected the results. For example, Blood's two-doubling uniform read throughput had a 31.33% coefficient of variation. A higher median does not establish statistical significance. Native and sampled comparisons use different timing loops. No results here establish performance past the growth window, with arbitrary key types or on other hardware.

The release passed 24 [seeded checks](results/tests.log), six each under [ThreadSanitizer](results/tsan.log) and [AddressSanitizer](results/asan.log), four forced [retirement](results/rollover.log) and four [window exhaustion](results/fallback.log) seeds. Both Blood builds passed the adapter cross-checks. See [commands](README.md), [environment](results/environment.txt), [source hashes](results/bench-sources.txt) and [binary dependencies](results/audit.txt).
