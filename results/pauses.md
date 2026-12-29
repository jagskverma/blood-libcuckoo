# Growth call regression check

12 pairs after warm-up. Each process inserts 1,572,864 keys and reports 1,024 shard growth calls. Latencies are median per-run percentiles in microseconds.

|Measurement|Current|Previous|Δ|
|---|---:|---:|---:|
|p50 µs|7.88|8.29|-5.02%|
|p95 µs|9.71|13.27|-26.85%|
|p99 µs|16.21|21.25|-23.72%|
|Max µs|34.83|42.65|-18.32%|
|Incremental B/key|32.78|36.00|-8.94%|
