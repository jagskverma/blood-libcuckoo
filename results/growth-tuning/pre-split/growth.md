# Automatic growth and regression checks

Four workers. Each median covers six trials of 800,000 calls. Rates in million attempts/s. Each row compares three builds on the same traces. Count paired wins against C++. Previous used a mutex after growth. No trial calls repack.

## After two doublings

|Mix|Keys|Blood|CV %|Previous|C++|vs previous|vs C++|Paired wins|
|---|---|---:|---:|---:|---:|---:|---:|---:|
|Read|Uniform|91.01|7.49|36.83|44.25|147.10%|2.06×|6/6|
|Read|Hot|177.77|29.37|51.41|39.54|245.77%|4.50×|6/6|
|Mixed|Uniform|64.59|27.57|40.50|54.20|59.47%|1.19×|4/6|
|Mixed|Hot|41.54|15.06|22.78|21.41|82.40%|1.94×|6/6|
|Write|Uniform|51.00|17.33|41.00|36.89|24.38%|1.38×|6/6|
|Write|Hot|25.70|13.68|20.28|19.57|26.69%|1.31×|6/6|
|Grow|Uniform|35.45|13.42|24.44|19.45|45.08%|1.82×|6/6|
|Grow|Hot|29.68|13.72|21.86|16.90|35.78%|1.76×|6/6|

Geometric mean vs C++ was 1.83×, previously 1.06×. Blood led 8/8 medians and 46/48 pairs against C++. It led 8/8 medians against the previous version, a geometric mean change of 72.15%.

## Live growth inside the trace

|Mix|Keys|Blood|CV %|Previous|C++|vs previous|vs C++|Paired wins|
|---|---|---:|---:|---:|---:|---:|---:|---:|
|Read|Uniform|52.66|12.47|25.38|29.32|107.53%|1.80×|6/6|
|Read|Hot|54.65|18.67|24.59|15.36|122.29%|3.56×|6/6|
|Mixed|Uniform|57.41|19.63|40.58|40.39|41.46%|1.42×|5/6|
|Mixed|Hot|37.47|28.94|27.98|19.64|33.90%|1.91×|6/6|
|Write|Uniform|37.32|17.81|24.44|25.70|52.67%|1.45×|6/6|
|Write|Hot|30.84|21.13|23.26|18.24|32.59%|1.69×|6/6|
|Grow|Uniform|31.41|23.79|22.20|15.50|41.50%|2.03×|6/6|
|Grow|Hot|21.61|39.96|18.17|12.30|18.92%|1.76×|6/6|

Geometric mean vs C++ was 1.87×, previously 1.23×. Blood led 8/8 medians and 47/48 pairs against C++. It led 8/8 medians against the previous version, a geometric mean change of 52.83%.

## After six doublings

|Mix|Keys|Blood|CV %|Previous|C++|vs previous|vs C++|Paired wins|
|---|---|---:|---:|---:|---:|---:|---:|---:|
|Read|Uniform|68.15|17.82|29.09|33.70|134.24%|2.02×|6/6|
|Read|Hot|78.78|4.79|25.82|21.84|205.09%|3.61×|6/6|
|Mixed|Uniform|56.39|35.81|34.82|42.91|61.96%|1.31×|5/6|
|Mixed|Hot|31.22|13.14|20.98|18.85|48.86%|1.66×|6/6|
|Write|Uniform|39.46|8.50|29.45|33.26|34.00%|1.19×|6/6|
|Write|Hot|26.13|7.99|19.56|18.15|33.54%|1.44×|6/6|
|Grow|Uniform|20.48|14.13|16.51|12.07|24.00%|1.70×|6/6|
|Grow|Hot|22.35|13.73|19.32|13.34|15.68%|1.68×|6/6|

Geometric mean vs C++ was 1.72×, previously 1.07×. Blood led 8/8 medians and 47/48 pairs against C++. It led 8/8 medians against the previous version, a geometric mean change of 60.58%.

## Presized

|Mix|Keys|Blood|CV %|Previous|C++|vs previous|vs C++|Paired wins|
|---|---|---:|---:|---:|---:|---:|---:|---:|
|Read|Uniform|103.16|33.14|82.71|49.72|24.72%|2.07×|6/6|
|Read|Hot|86.06|9.87|92.36|21.59|-6.82%|3.99×|6/6|
|Mixed|Uniform|56.16|13.96|59.33|36.57|-5.33%|1.54×|6/6|
|Mixed|Hot|31.32|34.54|39.05|20.74|-19.80%|1.51×|6/6|
|Write|Uniform|47.17|19.63|46.31|41.61|1.87%|1.13×|4/6|
|Write|Hot|32.67|19.83|37.71|24.60|-13.35%|1.33×|6/6|
|Grow|Uniform|22.83|12.90|18.42|12.34|23.94%|1.85×|6/6|
|Grow|Hot|32.20|14.50|23.48|18.87|37.17%|1.71×|6/6|

Geometric mean vs C++ was 1.76×, previously 1.70×. Blood led 8/8 medians and 46/48 pairs against C++. It led 4/8 medians against the previous version, a geometric mean change of 3.57%.

## Sampled after two doublings

|Mix|Keys|Blood|CV %|Previous|C++|vs previous|vs C++|Paired wins|
|---|---|---:|---:|---:|---:|---:|---:|---:|
|Read|Uniform|76.85|22.07|37.95|51.17|102.52%|1.50×|6/6|
|Read|Hot|96.15|11.38|27.02|21.39|255.89%|4.49×|6/6|
|Mixed|Uniform|59.71|28.04|37.64|42.99|58.64%|1.39×|6/6|
|Mixed|Hot|35.92|23.64|21.53|18.27|66.80%|1.97×|6/6|
|Write|Uniform|54.44|3.30|40.33|46.95|34.98%|1.16×|5/6|
|Write|Hot|28.07|16.02|19.80|20.64|41.79%|1.36×|6/6|
|Grow|Uniform|31.21|15.57|22.82|17.70|36.76%|1.76×|6/6|
|Grow|Hot|33.95|8.16|25.62|21.23|32.53%|1.60×|6/6|

Geometric mean vs C++ was 1.73×, previously 1.03×. Blood led 8/8 medians and 47/48 pairs against C++. It led 8/8 medians against the previous version, a geometric mean change of 68.88%.

