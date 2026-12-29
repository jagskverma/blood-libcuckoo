# Measurement protocol

[Environment](results/environment.txt) · [Sweep](comparison/sweep.sh) · [Blood harness](comparison/lab.blood) · [Analysis](report/report.blood)

## Matched experiment

One executable drives three engines. Kind 0 is Blood with reserve, giving 512 shards here. Kind 1 is the original C++ map. Kind 2 is Blood with 64 explicit shards. Both Blood configurations use the product code. The original uses the default allocator and four slots per bucket. All engines use the same SplitMix64 finalizer and 64-bit unsigned keys and values. The C++ adapter implements this hash directly to avoid a callback into Blood. Check mode compares hash outputs and operation results for eight traces of 40,000 calls plus every possible final lookup. The C++ adapter returns a positive value on success and zero on failure. Generated values stay positive.

| ID | Name | Lookup | Insert | Erase | Update | Additive upsert |
|---:|---|---:|---:|---:|---:|---:|
| 0 | Read | 95% | 1% | 1% | 2% | 1% |
| 1 | Mixed | 50% | 10% | 10% | 15% | 15% |
| 2 | Write | 10% | 20% | 20% | 25% | 25% |
| 3 | Grow | 20% | 60% | 0% | 10% | 10% |

- Allocate 262,144 slots. Insert consecutive keys from zero, all with value one. Verify capacity and size before timing. The sweep uses 50% and 75% initial occupancy. Occupancy can change as calls succeed.
- Blood generates 800,000 operations per run outside timing. Every 100-call block permutes the percentages above with a fixed stride and seeded offset. Uniform keys use the initial range. Hot keys draw 80% from the first 16 and the rest from the initial range. Growth inserts always use distinct new keys, so the skew applies to the other 40% in that workload. Other inserts may be duplicates. Insert and update use value two. Upsert adds two or inserts two.
- Seeds are 101 through 107. A worker gets a contiguous equal slice in each engine. A fingerprint covers the entire packed trace. Each engine gets the same keys and per-worker call order for a given cell and round. Cross-worker scheduling varies. Report generation checks identical single-worker successes, final size and result checksum across engines. It permits differences for concurrent conflicting operations.
- One, two and four workers use the same Blood task pool and barrier. Each worker warms up with 2,048 validated reads before the barrier. Time spans the first worker start through last worker finish. Exclude process launch, allocation, trace generation, prefill, warm-up, percentile sorting and teardown. Include trace dispatch, result consumption, growth during play and clock sampling. C++ pays a C ABI call per operation. The Blood branches return a richer Reply internally. Neither path compensates for overhead.
- Count a read hit or successful modification as a success. Upsert succeeds for both cases. Throughput uses attempts, including misses and rejected duplicates. Each worker accumulates response values or success flags. Report the total checksum to consume work. One call in 32 per worker is timed with a rotating offset for 25,000 samples per run. Use nearest-rank p50, p95 and p99 across workers. The system clock quantizes short intervals. No overhead is subtracted. Sample maxima can miss rare growth events.
- Run each engine in a fresh process. Keep round zero as an excluded warm-up. The six measured rounds use every engine order once. Report medians, rate extrema and sample standard deviation divided by mean (CV). A ratio divides the two medians. Percentage change is 100 × (Blood / C++ − 1). Charts invert the latency ratio so larger bars consistently favor Blood. The [CSV](results/summary.csv) uses Blood / C++ for both metrics.
- The [load log](results/load-all.csv) records checks before each cell, with one core equal to 100%. Wait three seconds and retry if total CPU is at least 300%, any process exceeds 70%, or a recognized build or compute process exceeds 15%. A check is a snapshot. There is no exclusive reservation, CPU affinity or control over subsequent jobs, thermals or P/E-core scheduling. Inspect dispersion before interpreting small differences.

## Separate memory and growth experiment

Use one worker, no pre-generated trace and one fresh process per trial. Insert 1,572,864 distinct consecutive keys into 524,288 initial slots. Shift the key range by two million per round. Record each full insert duration when Blood reports growth or the original map changes capacity. The C++ capacity poll runs after the timer. Report the median across runs of each per-run statistic. For the original map, two whole-table doubles per run make p95 and p99 the maximum. A Blood shard double does less work and occurs more often.

The original can migrate lazily once it has 65,536 buckets. A triggering call omits later work. A growth call duration measures the caller's delay. It does not establish how long concurrent readers stopped. The timed Grow workload includes concurrent effects and later migration.

Darwin proc_pid_rusage reports resident bytes after all inserts, before destruction. getrusage reports process peak to that point. Incremental bytes/key use (final RSS − initial RSS) / final keys. This measures the runtime and allocator as well as the data structure. Retained pages and lazy migration can raise it. The matched RSS includes traces, samples and workers. Neither measurement represents exact allocator requests.

## Unmodified upstream run

[Upstream walkthrough](https://github.com/efficient/libcuckoo/blob/ffd968880e11a48873ed30295d2d2e062137d378/tests/universal-benchmark/README.md) · [Driver](https://github.com/efficient/libcuckoo/blob/ffd968880e11a48873ed30295d2d2e062137d378/tests/universal-benchmark/universal_benchmark.cc) · [JSON](results/stock/)

The direct Clang build uses the original CMake target's uint64_t macros and LIBCUCKOO with the tracking allocator off. Each run uses 2^18 initial slots, 75% prefill, 150% total operations, and the percentages above. Worker counts are 1, 2 and 4. Exclude seed 101 and report 102–104. The original driver shuffles a 100-operation mix, generates PCG keys per worker and times a start signal through thread joins. It uses its default hash, sequence-based inserts and erases, zero values, an identity updater and its own lookup generator. A partial final block can change realized proportions slightly. These rates provide a stock baseline only.

At 300% total operations, the original driver failed its [read assertion](results/stock-failure.txt) in the single-worker read-heavy case. [Replay](results/reproduce-stock.sh) from the project directory after building stock. In mix(), the membership oracle expects one interval between erase_seq and insert_seq. UPSERT caps the upper index only. It can restore a deleted key below erase_seq. The lookup sequence can revisit this key after a full cycle. This is a limitation of the workload oracle and does not establish a map error. At 150%, the lookup sequence stays within its first cycle. All measured stock runs use that setting, with no source changes or disabled workload checks.

## Native-loop control

The keys, worker assignment, synchronization and hash remain the same. [control.csv](results/control.csv) uses fresh seeds 901–907 with four workers, rotating the first engine between rounds. Exclude round zero. All per-call latency sampling is off. The zeroes in latency columns denote missing data. Blood times a full native loop for each worker. The C++ [adapter](comparison/adapter.cpp) consumes the same packed trace through one call per worker. This removes per-operation FFI overhead and lets Clang optimize the loop. Verify the sum, success count and final map of that loop against Blood in adapter checks.

Kinds 3 and 4 use the same initial capacity as the matched runs for Blood and C++ respectively. Kinds 5 and 6 start at 65,536 slots and grow to 262,144 during prefill. Use 512 shards for Blood in both cases. The latter pair uses 75% occupancy so every shard must grow. Both implementations must report exactly the target capacity and key count before timing. First growth permanently changes the Blood synchronization path. C++ may still have deferred work. The results capture that real difference. As in the sampled runs, no attempt is made to reset allocator or cache state within a process.

## Isolating changes

[diagnose.sh](comparison/diagnose.sh) rotates six configurations at 75% initial occupancy with four workers. Each group uses the same traces and sampling as the main run. Exclude round zero. In [diagnose.csv](results/diagnose.csv), kind 0 is the product with 512 shards, 1 and 2 use the archived implementation with 64 and 512 shards, 3 disables early growth, 4 claims the version for all operations and 5 is the original C++ map. For kind 4, probing still happens speculatively. The control forces an exclusive claim to commit the result even on rejection or a read. This specifically tests the cost of turning those calls into writes to shared cache lines. Kind 3 still grows on bounded search failure. These variants are generated in a separate package. All use the same allocator, benchmark and compiler flags as the main comparison for their language.

[Original results](../baseline/BENCHMARK.md) use seeds 101–107 and the same initial key counts and traces. They were taken earlier, under different system load. The report checks archived fingerprints and single-worker results. Its geometric means use the log of each cell's unrounded median throughput ratio, averaged across the indicated cells then exponentiated. All wins are descriptive.

## Timed maintenance after automatic growth

[repack.sh](comparison/repack.sh) derives a separate Blood executable from the native-loop control. Both tables start at 65,536 slots, reach 262,144 during prefill and contain 196,608 live keys. For this experiment the Blood caller has a quiet point before the workers start. Repack to the same 262,144 slots, verify the size and capacity again and warm the readers identically. Add the entire exclusive repack time to Blood's timed operations. C++ gets zero maintenance charge. The [raw data](results/repack.csv) includes this time in ns and records it separately as pause_ns. Seeds 1501–1507 are independent of the earlier controls. Medians use six pairs after one warm-up. No scheduling guarantee follows from this test. A continuous service that cannot pause should use the unassisted post-growth results.
