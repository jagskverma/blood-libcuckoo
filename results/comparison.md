# Performance checks

Each scenario has equal weight in the geometric means. Wins count higher throughput medians. The archive is a separate run on the same machine. Compare each implementation with the C++ measurement from its own run.

|Workers|Old 64 / C++|New 64 / C++|New 512 / C++|New 512 wins|New 512 p99 / C++|Lower p99|
|---:|---:|---:|---:|---:|---:|---:|
|1|1.08×|1.84×|1.81×|16/16|0.51×|15/16|
|2|0.76×|1.70×|1.79×|16/16|0.68×|15/16|
|4|0.63×|1.70×|2.05×|16/16|0.61×|15/16|

## Native loops with new seeds

Four workers, 800,000 attempts per run, no latency clock sampling. Rates are median million attempts/s. Range is min to max. Paired wins compare Blood with C++ on the same seed.

### Presized

|Load|Mix|Keys|Blood|Range|C++|Range|Ratio|Δ|Paired wins|
|---:|---|---|---:|---|---:|---|---:|---:|---:|
|75%|Read|Uniform|189.47|180.06–308.74|72.18|61.43–137.90|2.62×|162.47%|6/6|
|75%|Read|Hot|175.29|147.07–237.48|34.88|30.31–41.04|5.02×|402.50%|6/6|
|75%|Mixed|Uniform|160.53|95.24–161.58|119.88|66.20–124.74|1.34×|33.90%|6/6|
|75%|Mixed|Hot|92.58|92.12–93.40|41.93|37.79–42.06|2.21×|120.80%|6/6|
|75%|Write|Uniform|114.36|103.50–115.17|111.46|58.12–115.30|1.03×|2.60%|5/6|
|75%|Write|Hot|63.74|63.59–64.02|38.80|38.50–38.94|1.64×|64.26%|6/6|
|75%|Grow|Uniform|56.89|50.10–60.64|31.75|28.47–32.95|1.79×|79.15%|6/6|
|75%|Grow|Hot|50.41|46.83–52.77|28.00|26.12–30.27|1.80×|80.04%|6/6|
|50%|Read|Uniform|330.62|318.69–338.36|134.91|115.50–139.55|2.45×|145.07%|6/6|
|50%|Read|Hot|266.59|265.33–270.74|46.83|46.24–46.95|5.69×|469.31%|6/6|
|50%|Mixed|Uniform|163.92|163.06–164.82|121.63|107.20–122.66|1.35×|34.76%|6/6|
|50%|Mixed|Hot|64.56|61.74–93.99|33.02|30.62–41.84|1.95×|95.49%|6/6|
|50%|Write|Uniform|115.37|103.89–115.97|111.79|110.97–113.39|1.03×|3.20%|5/6|
|50%|Write|Hot|64.04|63.87–64.26|38.51|26.14–38.76|1.66×|66.26%|6/6|
|50%|Grow|Uniform|40.07|32.82–55.48|24.37|21.85–31.39|1.64×|64.43%|6/6|
|50%|Grow|Hot|52.73|39.17–54.12|29.04|22.04–31.56|1.82×|81.58%|6/6|

Blood led 16 of 16 cells. Geometric mean throughput ratio was 1.94×.

### After growth during prefill

|Load|Mix|Keys|Blood|Range|C++|Range|Ratio|Δ|Paired wins|
|---:|---|---|---:|---|---:|---|---:|---:|---:|
|75%|Read|Uniform|150.00|127.39–254.10|76.10|64.06–136.13|1.97×|97.11%|6/6|
|75%|Read|Hot|119.94|113.50–206.00|33.54|31.14–41.38|3.58×|257.60%|6/6|
|75%|Mixed|Uniform|152.16|149.40–153.32|124.10|103.98–124.36|1.23×|22.61%|6/6|
|75%|Mixed|Hot|85.74|60.58–86.70|42.23|30.24–42.59|2.03×|103.01%|6/6|
|75%|Write|Uniform|83.28|66.86–84.74|62.36|44.53–79.02|1.34×|33.56%|6/6|
|75%|Write|Hot|60.06|58.82–60.76|39.23|38.95–39.33|1.53×|53.09%|6/6|
|75%|Grow|Uniform|54.47|37.93–64.77|28.37|24.26–33.06|1.92×|92.01%|6/6|
|75%|Grow|Hot|55.11|51.27–57.64|29.84|24.96–31.42|1.85×|84.69%|6/6|

Blood led 8 of 8 cells. Geometric mean throughput ratio was 1.83×.

