# Automatic growth • 29 December 2026

- Delivered the Blood table, tests, demo and reports locally. No C++ product dependency. Previous implementations and measurements remain in prior/ and baseline/. The upstream checkout remains at ffd968880e11a48873ed30295d2d2e062137d378.
- Versioned windows preserve optimistic probes across splits. No worker rendezvous or repack. A busy shard can stall its callers. Finite windows and counter exhaustion fall back to a mutex. See DECISIONS.md.
- Passed 24 release seeds, six per sanitizer, four each with retirement and overflow forced, and both adapter checks. BENCHMARK.md summarizes the load-checked runs, including timing variability.
- Four-worker native throughput led C++ in 24/24 growth cells, with ratios of 1.88× after two doublings, 1.75× after six and 1.90× with the import timed. The paired growth p99 fell 23.72% vs previous Blood. All 48 matched throughput medians beat C++.
- Remaining risks include reserved virtual space, the fallback path, uniform-write p99 and presized hot writes. The latter fell 5.36% vs previous Blood in the 12-pair rerun. Recheck on a dedicated host before extrapolating. Archive results before rerunning the README commands.
