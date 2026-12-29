# Exploratory measurements

These short pilots informed design selection. Use [the controlled comparisons](../comparison.md) and [one-change tests](../diagnosis.md) for conclusions. Pilots used four workers, 75% prefill, one warm-up and three repeats, no CPU load gate and a fixed order. The columns after engine use the original trace format. Kind 1 is the C++ reference, other numbers here specify the Blood shard count. The harness checked the actual capacity before starting.

- mutex uses the original implementation. retry adds up to 24 try-lock attempts. early also grows at 29/32 occupancy if both choices are full.
- compact uses eight words per bucket with separate zero-key bookkeeping. padded adds cache padding around its mutex. unroll keeps nine words and probes individual slots with a later 59/64 growth threshold.
- version uses separate version storage and claims exclusive write access before examining a write request. probeFirst moves the version next to its shard, probes before claiming and can reject a write without claiming. The shipped product adds counter retirement.
- The pilots rejected early growth with 1,024 shards because at least one shard doubled during prefill. The archived pilot CSVs include only runs with matching initial capacity. Temporary trial sources and binaries are outside the product. The reproducible diagnostic builds use the original and final sources.
