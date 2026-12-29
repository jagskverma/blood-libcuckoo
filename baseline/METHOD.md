# Measurement protocol

[Environment](results/environment.txt) · [Sweep](comparison/sweep.sh) · [Blood harness](comparison/lab.blood) · [Analysis](report/report.blood)

## Matched experiment

One executable drives three engines. Kind 0 is Blood with 64 shards. Kind 1 is the original C++ map. Kind 2 is Blood with a single shard. Both Blood configurations use the product code. The original uses the default allocator and four slots per bucket. All engines use the same SplitMix64 finalizer and 64-bit unsigned keys and values. The C++ adapter implements this hash directly to avoid a callback into Blood. Check mode compares hash outputs and operation results for eight traces of 40,000 calls plus every possible final lookup. The C++ adapter returns a positive value on success and zero on failure. Generated values stay positive.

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

Use one worker, no pre-generated trace and one fresh process per trial. Insert 1,572,864 distinct consecutive keys into 524,288 initial slots. Shift the key range by two million per round. Record each full insert duration when Blood reports growth or the original map changes capacity. The C++ capacity poll runs after the timer. Report the median across runs of each per-run statistic. With two whole-table doubles per run, p95 and p99 are the maximum. A Blood shard double does less work and occurs more often.

The original can migrate lazily once it has 65,536 buckets. A triggering call omits later work. A growth call duration measures the caller's delay. It does not establish how long concurrent readers stopped. The timed Grow workload includes concurrent effects and later migration.

Darwin proc_pid_rusage reports resident bytes after all inserts, before destruction. getrusage reports process peak to that point. Incremental bytes/key use (final RSS − initial RSS) / final keys. This measures the runtime and allocator as well as the data structure. Retained pages and lazy migration can raise it. The matched RSS includes traces, samples and workers. Neither measurement represents exact allocator requests.

## Unmodified upstream run

[Upstream walkthrough](https://github.com/efficient/libcuckoo/blob/ffd968880e11a48873ed30295d2d2e062137d378/tests/universal-benchmark/README.md) · [Driver](https://github.com/efficient/libcuckoo/blob/ffd968880e11a48873ed30295d2d2e062137d378/tests/universal-benchmark/universal_benchmark.cc) · [JSON](results/stock/)

The direct Clang build uses the original CMake target's uint64_t macros and LIBCUCKOO with the tracking allocator off. Each run uses 2^18 initial slots, 75% prefill, 150% total operations, and the percentages above. Worker counts are 1, 2 and 4. Exclude seed 101 and report 102–104. The original driver shuffles a 100-operation mix, generates PCG keys per worker and times a start signal through thread joins. It uses its default hash, sequence-based inserts and erases, zero values, an identity updater and its own lookup generator. A partial final block can change realized proportions slightly. These rates provide a stock baseline only.

At 300% total operations, the original driver failed its [read assertion](results/stock-failure.txt) in the single-worker read-heavy case. [Replay](results/reproduce-stock.sh) from the project directory after building stock. In mix(), the membership oracle expects one interval between erase_seq and insert_seq. UPSERT caps the upper index only. It can restore a deleted key below erase_seq. The lookup sequence can revisit this key after a full cycle. This is a limitation of the workload oracle and does not establish a map error. At 150%, the lookup sequence stays within its first cycle. All measured stock runs use that setting, with no source changes or disabled workload checks.
