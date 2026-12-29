# Original universal benchmark

393,216 attempts per run, 75% prefill. One warm-up and three measured runs per row. Rates in million attempts/s.

|Mix|Workers|Median|Min|Max|
|---|---:|---:|---:|---:|
|Read|1|19.30|18.26|56.15|
|Read|2|51.23|50.20|56.19|
|Read|4|56.30|42.26|85.92|
|Mixed|1|21.72|9.35|34.28|
|Mixed|2|57.82|57.30|61.37|
|Mixed|4|61.64|41.50|71.79|
|Write|1|7.11|5.37|8.01|
|Write|2|27.87|13.58|31.78|
|Write|4|18.47|17.33|18.56|
|Grow|1|6.25|5.03|10.52|
|Grow|2|21.02|18.39|22.16|
|Grow|4|41.66|30.64|41.91|

# Isolated growth and resident memory

1,572,864 inserted keys. Medians of six fresh processes. RSS and high water in MiB. Incremental bytes per key subtract starting RSS. Growth call latency in µs.

|Engine|Slots|RSS|RSS Δ|Peak|Peak Δ|B/key|B/key Δ|Events|p50|p95|p99|Max|Max Δ|
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
|C++|2097152.0|69.02|0.00%|69.02|0.00%|44.75|0.00%|2.0|1413.37|2524.48|2524.48|2524.48|0.00%|
|Blood 512|2097152.0|51.06|-26.01%|51.06|-26.01%|32.78|-26.75%|1024.0|7.85|9.81|18.04|40.25|-98.41%|
|Blood 64|2097152.0|48.00|-30.45%|48.00|-30.45%|30.74|-31.31%|128.0|51.42|77.23|86.13|94.52|-96.26%|
