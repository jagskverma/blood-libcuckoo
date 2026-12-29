# Performance checks

Each scenario has equal weight in the geometric means. Wins count higher throughput medians. The archive is a separate run on the same machine. Compare each implementation with the C++ measurement from its own run.

|Workers|Old 64 / C++|New 64 / C++|New 512 / C++|New 512 wins|New 512 p99 / C++|Lower p99|
|---:|---:|---:|---:|---:|---:|---:|
|1|1.08×|1.38×|1.35×|16/16|0.52×|14/16|
|2|0.76×|1.46×|1.57×|16/16|0.74×|11/16|
|4|0.63×|1.44×|1.65×|16/16|0.70×|13/16|

## Native loops with new seeds

Four workers, 800,000 attempts per run, no latency clock sampling. Rates are median million attempts/s. Range is min to max. Paired wins compare Blood with C++ on the same seed.

### Presized

|Load|Mix|Keys|Blood|Range|C++|Range|Ratio|Δ|Paired wins|
|---:|---|---|---:|---|---:|---|---:|---:|---:|
|75%|Read|Uniform|151.94|119.21–180.53|77.96|69.85–130.17|1.95×|94.89%|6/6|
|75%|Read|Hot|227.19|218.78–230.44|46.07|45.81–46.92|4.93×|393.09%|6/6|
|75%|Mixed|Uniform|154.52|143.05–156.34|120.62|73.31–124.61|1.28×|28.10%|6/6|
|75%|Mixed|Hot|94.63|93.40–95.34|41.49|41.11–41.83|2.28×|128.08%|6/6|
|75%|Write|Uniform|115.15|108.42–116.67|111.69|103.64–114.16|1.03×|3.10%|5/6|
|75%|Write|Hot|53.63|43.96–64.82|28.64|27.76–29.49|1.87×|87.27%|6/6|
|75%|Grow|Uniform|37.99|35.81–40.73|30.33|23.52–34.95|1.25×|25.27%|6/6|
|75%|Grow|Hot|36.53|32.22–39.35|28.66|25.40–30.68|1.27×|27.43%|6/6|
|50%|Read|Uniform|173.67|123.63–210.13|81.61|55.72–137.12|2.13×|112.82%|6/6|
|50%|Read|Hot|205.26|184.14–266.59|41.61|37.02–46.18|4.93×|393.32%|6/6|
|50%|Mixed|Uniform|156.34|146.50–159.39|121.13|114.30–123.06|1.29×|29.07%|6/6|
|50%|Mixed|Hot|95.09|94.41–96.37|41.61|41.15–42.03|2.29×|128.52%|6/6|
|50%|Write|Uniform|116.08|114.53–116.95|111.98|109.58–112.67|1.04×|3.66%|6/6|
|50%|Write|Hot|64.98|63.69–65.98|38.42|38.09–38.65|1.69×|69.12%|6/6|
|50%|Grow|Uniform|32.37|26.37–35.16|22.86|18.44–29.53|1.42×|41.61%|6/6|
|50%|Grow|Hot|40.26|35.25–41.69|27.49|23.27–31.09|1.46×|46.44%|6/6|

Blood led 16 of 16 cells. Geometric mean throughput ratio was 1.78×.

### After growth during prefill

|Load|Mix|Keys|Blood|Range|C++|Range|Ratio|Δ|Paired wins|
|---:|---|---|---:|---|---:|---|---:|---:|---:|
|75%|Read|Uniform|72.47|71.82–73.80|133.53|131.56–136.39|0.54×|-45.73%|0/6|
|75%|Read|Hot|44.19|38.85–57.20|42.47|32.37–47.11|1.04×|4.06%|4/6|
|75%|Mixed|Uniform|49.81|37.87–70.16|92.09|54.99–117.01|0.54×|-45.91%|0/6|
|75%|Mixed|Hot|48.89|36.33–50.27|41.10|39.13–42.24|1.19×|18.97%|4/6|
|75%|Write|Uniform|58.65|45.08–70.93|59.90|55.71–107.33|0.98×|-2.10%|1/6|
|75%|Write|Hot|46.54|46.50–46.72|39.03|38.71–39.38|1.19×|19.24%|6/6|
|75%|Grow|Uniform|37.13|35.41–48.68|28.68|25.23–37.89|1.29×|29.48%|5/6|
|75%|Grow|Hot|45.58|45.08–46.26|33.95|33.47–34.66|1.34×|34.25%|6/6|

Blood led 5 of 8 cells. Geometric mean throughput ratio was 0.96×.

