# Automatic growth and regression checks

Four workers. Each median covers six trials of 800,000 calls. Rates in million attempts/s. Each row compares three builds on the same traces. Count paired wins against C++. Previous used a mutex after growth. No trial calls repack.

## After two doublings

|Mix|Keys|Blood|CV %|Previous|C++|vs previous|vs C++|Paired wins|
|---|---|---:|---:|---:|---:|---:|---:|---:|
|Read|Uniform|148.86|31.33|60.55|75.41|145.83%|1.97×|6/6|
|Read|Hot|159.98|26.97|49.20|40.16|225.18%|3.98×|6/6|
|Mixed|Uniform|152.09|26.77|52.66|88.74|188.80%|1.71×|6/6|
|Mixed|Hot|59.87|11.31|38.74|34.39|54.55%|1.74×|6/6|
|Write|Uniform|77.88|26.03|50.98|71.43|52.77%|1.09×|5/6|
|Write|Hot|60.09|11.18|44.57|39.16|34.82%|1.53×|6/6|
|Grow|Uniform|51.94|22.54|38.63|30.86|34.48%|1.68×|6/6|
|Grow|Hot|58.18|17.68|31.93|24.52|82.21%|2.37×|6/6|

Geometric mean vs C++ was 1.88×, previously 0.98×. Blood led 8/8 medians and 47/48 pairs against C++. It led 8/8 medians against the previous version, a geometric mean change of 91.40%.

## Live growth inside the trace

|Mix|Keys|Blood|CV %|Previous|C++|vs previous|vs C++|Paired wins|
|---|---|---:|---:|---:|---:|---:|---:|---:|
|Read|Uniform|142.44|1.75|65.38|70.65|117.88%|2.02×|6/6|
|Read|Hot|124.94|24.71|52.60|37.62|137.53%|3.32×|6/6|
|Mixed|Uniform|72.23|13.96|47.13|47.93|53.27%|1.51×|6/6|
|Mixed|Hot|57.42|13.99|41.94|36.53|36.93%|1.57×|6/6|
|Write|Uniform|62.65|25.29|47.68|42.36|31.41%|1.48×|6/6|
|Write|Hot|50.07|15.10|32.49|26.55|54.13%|1.89×|6/6|
|Grow|Uniform|42.63|16.55|29.81|23.03|42.98%|1.85×|6/6|
|Grow|Hot|52.73|15.89|39.63|25.20|33.06%|2.09×|6/6|

Geometric mean vs C++ was 1.90×, previously 1.19×. Blood led 8/8 medians and 48/48 pairs against C++. It led 8/8 medians against the previous version, a geometric mean change of 59.48%.

## After six doublings

|Mix|Keys|Blood|CV %|Previous|C++|vs previous|vs C++|Paired wins|
|---|---|---:|---:|---:|---:|---:|---:|---:|
|Read|Uniform|251.41|3.08|74.94|137.24|235.47%|1.83×|6/6|
|Read|Hot|122.10|27.02|41.67|40.57|193.02%|3.01×|6/6|
|Mixed|Uniform|149.20|20.36|72.68|120.02|105.28%|1.24×|6/6|
|Mixed|Hot|85.36|0.81|50.45|42.58|69.20%|2.00×|6/6|
|Write|Uniform|70.14|21.44|51.95|54.42|35.01%|1.29×|4/6|
|Write|Hot|54.21|16.55|38.86|32.55|39.51%|1.67×|6/6|
|Grow|Uniform|48.99|15.87|42.65|33.66|14.86%|1.46×|6/6|
|Grow|Hot|54.11|21.80|38.55|26.55|40.36%|2.04×|6/6|

Geometric mean vs C++ was 1.75×, previously 0.98×. Blood led 8/8 medians and 46/48 pairs against C++. It led 8/8 medians against the previous version, a geometric mean change of 78.63%.

## Presized

|Mix|Keys|Blood|CV %|Previous|C++|vs previous|vs C++|Paired wins|
|---|---|---:|---:|---:|---:|---:|---:|---:|
|Read|Uniform|182.46|37.12|130.77|78.91|39.53%|2.31×|6/6|
|Read|Hot|192.20|26.43|187.62|45.85|2.44%|4.19×|6/6|
|Mixed|Uniform|92.36|9.54|90.30|62.78|2.28%|1.47×|5/6|
|Mixed|Hot|91.18|25.20|94.38|31.45|-3.40%|2.90×|6/6|
|Write|Uniform|75.17|9.98|72.56|69.97|3.61%|1.07×|5/6|
|Write|Hot|46.17|14.98|46.65|36.14|-1.03%|1.28×|6/6|
|Grow|Uniform|44.76|6.04|28.40|27.95|57.61%|1.60×|6/6|
|Grow|Hot|47.40|17.96|40.75|29.95|16.32%|1.58×|6/6|

Geometric mean vs C++ was 1.86×, previously 1.65×. Blood led 8/8 medians and 46/48 pairs against C++. It led 6/8 medians against the previous version, a geometric mean change of 12.98%.

## Sampled after two doublings

|Mix|Keys|Blood|CV %|Previous|C++|vs previous|vs C++|Paired wins|
|---|---|---:|---:|---:|---:|---:|---:|---:|
|Read|Uniform|243.68|1.45|73.68|133.58|230.74%|1.82×|6/6|
|Read|Hot|120.21|22.84|41.35|33.92|190.72%|3.54×|6/6|
|Mixed|Uniform|147.05|22.15|70.40|107.50|108.87%|1.37×|6/6|
|Mixed|Hot|58.38|18.01|36.08|33.17|61.79%|1.76×|6/6|
|Write|Uniform|69.53|26.94|57.27|63.03|21.40%|1.10×|5/6|
|Write|Hot|44.08|14.79|34.83|32.46|26.53%|1.36×|6/6|
|Grow|Uniform|40.73|31.79|33.50|22.69|21.59%|1.79×|6/6|
|Grow|Hot|50.35|14.82|33.08|30.07|52.24%|1.67×|6/6|

Geometric mean vs C++ was 1.70×, previously 0.97×. Blood led 8/8 medians and 47/48 pairs against C++. It led 8/8 medians against the previous version, a geometric mean change of 76.08%.

## Sampled latency after growth

Median per-trial percentiles in ns. Each trial samples 25,000 of 800,000 calls. See growth-summary.csv for successes, memory and rate ranges.

|Mix|Keys|Blood p50 / p95 / p99|C++ p50 / p95 / p99|Previous p50 / p95 / p99|p99 vs C++|
|---|---|---:|---:|---:|---:|
|Read|Uniform|41.0 / 42.0 / 84.0|42.0 / 84.0 / 84.0|83.0 / 125.0 / 125.0|0.00%|
|Read|Hot|41.0 / 104.0 / 188.0|83.5 / 313.0 / 625.0|83.0 / 250.0 / 833.5|-69.92%|
|Mixed|Uniform|42.0 / 84.0 / 125.0|42.0 / 104.5 / 146.0|83.0 / 125.0 / 166.0|-14.38%|
|Mixed|Hot|42.0 / 250.0 / 416.0|84.0 / 354.0 / 625.0|84.0 / 291.5 / 937.5|-33.44%|
|Write|Uniform|42.0 / 166.0 / 250.0|42.0 / 166.5 / 208.5|84.0 / 146.0 / 208.5|19.90%|
|Write|Hot|83.0 / 291.0 / 500.0|84.0 / 354.5 / 625.0|84.0 / 271.0 / 958.5|-20.00%|
|Grow|Uniform|83.0 / 250.0 / 563.0|84.0 / 520.5 / 1063.0|125.0 / 250.0 / 604.5|-47.04%|
|Grow|Hot|83.0 / 208.5 / 458.5|84.0 / 375.0 / 688.0|104.5 / 250.0 / 666.5|-33.36%|
