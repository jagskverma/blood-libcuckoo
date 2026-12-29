# Original universal benchmark

393,216 attempts per run, 75% prefill. One warm-up and three measured runs per row. Rates in million attempts/s.

|Mix|Workers|Median|Min|Max|
|---|---:|---:|---:|---:|
|Read|1|72.64|61.17|77.71|
|Read|2|120.14|86.65|133.41|
|Read|4|125.63|105.07|129.63|
|Mixed|1|39.65|36.39|42.02|
|Mixed|2|67.52|65.82|68.26|
|Mixed|4|100.98|82.11|110.97|
|Write|1|20.05|17.27|20.83|
|Write|2|30.42|27.67|30.56|
|Write|4|28.36|27.37|29.53|
|Grow|1|17.38|15.68|18.27|
|Grow|2|29.97|29.94|30.32|
|Grow|4|23.06|20.73|26.13|

# Isolated growth and resident memory

1,572,864 inserted keys. Medians of six fresh processes. RSS and high water in MiB. Incremental bytes per key subtract starting RSS. Growth call latency in µs.

|Engine|Slots|RSS|RSS Δ|Peak|Peak Δ|B/key|B/key Δ|Events|p50|p95|p99|Max|Max Δ|
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
|C++|2097152.0|68.98|0.00%|68.98|0.00%|44.72|0.00%|2.0|1456.67|2611.23|2611.23|2611.23|0.00%|
|Blood 64|2097152.0|42.95|-37.73%|42.95|-37.73%|27.37|-38.80%|128.0|70.73|112.88|138.08|146.87|-94.38%|
|Blood 1|2097152.0|65.00|-5.78%|65.00|-5.78%|42.06|-5.94%|2.0|2569.00|5885.63|5885.63|5885.63|125.40%|
