# Growth call regression check

12 pairs after warm-up. Each process inserts 1,572,864 keys and reports 1,024 shard growth calls. Latencies are median per-run percentiles in microseconds.

|Measurement|Current|Previous|Δ|
|---|---:|---:|---:|
|p50 µs|13.75|8.23|67.08%|
|p95 µs|15.33|11.62|31.91%|
|p99 µs|21.85|21.52|1.55%|
|Max µs|47.04|41.38|13.70%|
|Incremental B/key|32.79|36.00|-8.91%|
