# Blood vs efficient/libcuckoo

**C++ led all 16 four-worker comparisons.** The 64-shard Blood table delivered 0.37–0.83× the throughput and 2.25–4.41× the p99 latency of the original. Sharding still delivered 2.11–5.70× the throughput of the single-lock Blood table at four workers. In a separate growth test the sharded table used 38.8% fewer incremental resident bytes per key.

This local run used an Apple M5, 24 GiB, macOS 27.2.1, Blood 0.0.25 and Apple Clang 21.0.0 on 29 December 2026. C++ revision [ffd9688](https://github.com/efficient/libcuckoo/tree/ffd968880e11a48873ed30295d2d2e062137d378). Both builds used optimization level 3. See [environment](results/environment.txt), [method](METHOD.md) and [build commands](README.md).

## Matched traffic

Each run attempted 800,000 operations. Each row below uses four workers and 75% initial occupancy. Rates are millions of attempts per second. Latency is the median of six per-run p99 values in ns. Each run samples 25,000 calls. Successful calls include lookup hits. The full tables give successes, p50, p95, p99, final counts, rate ranges, CV and process memory for all three engines.

|Workload|Keys|Blood|C++|Rate change|Blood p99|C++ p99|
|---|---|---:|---:|---:|---:|---:|
|Read-heavy|Uniform|36.40|56.90|−36.02%|646|209|
|Read-heavy|Hot|19.54|28.17|−30.65%|2,187.5|771|
|Mixed|Uniform|25.63|35.13|−27.05%|916.5|375|
|Mixed|Hot|26.61|32.05|−16.96%|1,458.5|562.5|
|Write-heavy|Uniform|29.01|52.62|−44.86%|708|270.5|
|Write-heavy|Hot|17.10|25.02|−31.66%|2,437.5|770.5|
|Grow|Uniform|14.26|25.65|−44.41%|4,250|1,000|
|Grow|Hot|13.25|16.51|−19.78%|4,375|1,437|

[All 144 engine summaries](results/matched.md) · [Summary CSV](results/summary.csv) · [1,008 rows including 144 warm-ups](results/raw.csv) · [Load checks](results/load-all.csv)

![Matched throughput at 75%](results/speed-75.svg)

![Matched p99 at 75%](results/tail-75.svg)

[Throughput at 50%](results/speed-50.svg) · [Tail latency at 50%](results/tail-50.svg)

### What changed with concurrency

- With one worker, Blood had the higher median in 12 of 16 cells. Some differences were very small. Uniform write-heavy throughput at 75% differed by just 0.14%. The Blood rate CV was 24.46% there. No general single-worker advantage follows from this run.
- Uniform mixed traffic at 75% went from 25.78 to 38.58 to 25.63 Mops/s for Blood at one, two and four workers. C++ went from 22.35 to 63.73 to 35.13. The four-worker Blood result included a median 650,672.5 successes against 650,654.5 for C++. The rate ranges overlapped at 19.10–30.01 and 27.65–47.35 Mops/s. Medians can have half counts because there are six trials.
- With four workers, 75% prefill and uniform mixed traffic, the coarse Blood lock delivered 4.50 Mops/s with p99 of 14,145.5 ns. Partitioning reduced that latency to 916.5 ns. Blood still serializes every access to a shard. The original can use up to 65,536 locks. The benchmark does not isolate how much of the remaining gap comes from locks, layout, scheduling or code generation.
- Lower occupancy did not close the gap. At 50% the four-worker uniform read rate was 40.27 Mops/s, 62.94% below C++. Hot traffic concentrates contention. It also changes the cache footprint and success rate. In the 75% read-heavy case, Blood had a median 776,838 successes with uniform keys and 588,949 with hot keys.

## Growth and memory

The separate insertion probe used 1,572,864 live keys. All three engines ended at 2,097,152 slots. Each row is the median of six fresh processes. The last column is the median per-run maximum duration of an insert that triggered growth.

|Engine|Final RSS|Peak RSS|Incremental B/key|Growth calls|Median maximum|
|---|---:|---:|---:|---:|---:|
|C++|68.98 MiB|68.98 MiB|44.72|2|2,611.23 µs|
|Blood, 64 shards|42.95 MiB|42.95 MiB|27.37|128|146.87 µs|
|Blood, one lock|65.00 MiB|65.00 MiB|42.06|2|5,885.63 µs|

Final RSS and the reported process high water were 37.73% lower with 64 shards. On this machine getrusage and the final resident sample agreed in the memory trials. The probe cannot resolve very brief allocation peaks or separate allocator retention from live storage. Incremental B/key subtracts baseline RSS.

The sharded table had a 94.38% lower median maximum growth-call duration. It doubled much smaller arrays 128 times. The original doubled twice and can defer migration to later accesses. The isolated result cannot predict the duration of a global stall. Under concurrent mixed growth, the tail favored C++ in every cell. See [growth percentiles and deltas](results/baselines.md) and [raw memory trials](results/memory.csv).

## Original universal benchmark

The unmodified stock executable delivered four-worker medians of 125.63 Mops/s read-heavy, 100.98 mixed, 28.36 write-heavy and 23.06 during growth. The [stock results](results/baselines.md) and [48 JSON files](results/stock/) stand apart from the matched timings. Stock has a different generator, hashing, upsert behavior and timing boundary. Dividing these rates into the matched Blood rates would conflate those effects.

A longer stock run failed the benchmark's membership assertion. [The failure](results/stock-failure.txt) is reproducible. The [method](METHOD.md) describes how an upsert can restore a deleted key and why the measured run stops before the lookup sequence cycles. The shorter stock runs preserved the operation ratios and prefill.

## Confidence and limitations

The suite passed 24 release seeds, six seeds each with ThreadSanitizer and AddressSanitizer, and eight cross-implementation checks. The load gate admitted 61 groups after checking other local work. New jobs can start during a group. Trials were interleaved within each cell, but different cells ran at different times. Treat small deltas and scaling reversals cautiously. The C++ per-call ABI crossing is part of the measured cost. Clock resolution is about 42 ns in the observed samples. A zero percentile indicates both reads fell on the same clock tick.

[Release checks](results/tests.log) · [ThreadSanitizer](results/tsan.log) · [AddressSanitizer](results/asan.log) · [Adapter checks](results/adapter.log) · [Execution audit](DECISIONS.md)
