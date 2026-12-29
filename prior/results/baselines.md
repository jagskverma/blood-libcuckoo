# Original universal benchmark

393,216 attempts per run, 75% prefill. One warm-up and three measured runs per row. Rates in million attempts/s.

|Mix|Workers|Median|Min|Max|
|---|---:|---:|---:|---:|
|Read|1|79.41|53.77|79.61|
|Read|2|129.38|117.17|134.38|
|Read|4|117.55|112.50|117.86|
|Mixed|1|30.72|25.28|40.86|
|Mixed|2|72.25|69.73|79.63|
|Mixed|4|110.63|69.77|112.54|
|Write|1|15.47|15.21|17.01|
|Write|2|26.72|23.41|27.44|
|Write|4|43.76|34.46|43.82|
|Grow|1|10.48|8.32|12.29|
|Grow|2|22.79|19.86|26.40|
|Grow|4|38.50|25.15|46.43|

# Isolated growth and resident memory

1,572,864 inserted keys. Medians of six fresh processes. RSS and high water in MiB. Incremental bytes per key subtract starting RSS. Growth call latency in µs.

|Engine|Slots|RSS|RSS Δ|Peak|Peak Δ|B/key|B/key Δ|Events|p50|p95|p99|Max|Max Δ|
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
|C++|2097152.0|69.02|0.00%|69.02|0.00%|44.72|0.00%|2.0|1473.21|2543.54|2543.54|2543.54|0.00%|
|Blood 512|2097152.0|56.09|-18.73%|56.09|-18.73%|36.10|-19.28%|1024.0|8.44|12.19|20.46|41.15|-98.38%|
|Blood 64|2097152.0|51.55|-25.30%|51.55|-25.30%|33.08|-26.03%|128.0|57.67|96.83|112.75|114.94|-95.48%|
