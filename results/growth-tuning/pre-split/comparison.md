# Performance checks

Each scenario has equal weight in the geometric means. Wins count higher throughput medians. The archive is a separate run on the same machine. Compare each implementation with the C++ measurement from its own run.

|Workers|Old 64 / C++|New 64 / C++|New 512 / C++|New 512 wins|New 512 p99 / C++|Lower p99|
|---:|---:|---:|---:|---:|---:|---:|
|1|1.08×|1.91×|1.83×|16/16|0.54×|14/16|
|2|0.76×|1.67×|1.87×|16/16|0.62×|16/16|
|4|0.63×|1.70×|1.97×|16/16|0.62×|14/16|

## Native loops with new seeds

Four workers, 800,000 attempts per run, no latency clock sampling. Rates are median million attempts/s. Range is min to max. Paired wins compare Blood with C++ on the same seed.

### Presized

|Load|Mix|Keys|Blood|Range|C++|Range|Ratio|Δ|Paired wins|
|---:|---|---|---:|---|---:|---|---:|---:|---:|
|75%|Read|Uniform|183.48|167.21–219.57|81.60|69.40–126.72|2.25×|124.86%|6/6|
|75%|Read|Hot|142.76|132.92–224.73|39.14|33.26–45.01|3.65×|264.79%|6/6|
|75%|Mixed|Uniform|88.58|87.71–91.04|64.88|60.29–94.20|1.37×|36.53%|5/6|
|75%|Mixed|Hot|49.77|39.25–59.31|25.11|20.08–28.11|1.98×|98.19%|6/6|
|75%|Write|Uniform|90.91|66.02–112.35|81.27|39.90–112.71|1.12×|11.86%|3/6|
|75%|Write|Hot|44.75|37.88–48.20|27.99|26.39–35.02|1.60×|59.85%|6/6|
|75%|Grow|Uniform|54.72|45.85–58.01|32.18|22.97–34.77|1.70×|70.04%|6/6|
|75%|Grow|Hot|32.08|25.67–47.22|15.29|13.32–30.19|2.10×|109.86%|6/6|
|50%|Read|Uniform|330.19|286.36–342.18|136.63|99.56–139.80|2.42×|141.67%|6/6|
|50%|Read|Hot|269.12|158.27–272.19|46.85|42.17–46.91|5.74×|474.41%|6/6|
|50%|Mixed|Uniform|90.00|66.22–97.38|61.06|47.35–68.47|1.47×|47.38%|6/6|
|50%|Mixed|Hot|86.78|66.95–91.65|30.44|30.18–41.87|2.85×|185.07%|6/6|
|50%|Write|Uniform|79.19|51.65–114.95|61.11|53.82–110.64|1.30×|29.58%|3/6|
|50%|Write|Hot|43.15|40.59–48.84|28.03|25.44–30.71|1.54×|53.93%|6/6|
|50%|Grow|Uniform|37.87|30.31–48.29|23.04|18.66–29.04|1.64×|64.35%|6/6|
|50%|Grow|Hot|30.77|28.07–31.58|17.61|15.83–21.08|1.75×|74.71%|6/6|

Blood led 16 of 16 cells. Geometric mean throughput ratio was 1.96×.

### After growth during prefill

|Load|Mix|Keys|Blood|Range|C++|Range|Ratio|Δ|Paired wins|
|---:|---|---|---:|---|---:|---|---:|---:|---:|
|75%|Read|Uniform|254.05|239.93–258.93|137.01|136.43–137.65|1.85×|85.43%|6/6|
|75%|Read|Hot|124.12|92.48–127.11|32.97|29.84–45.05|3.76×|276.44%|6/6|
|75%|Mixed|Uniform|77.27|62.40–82.49|62.34|56.06–68.26|1.24×|23.96%|5/6|
|75%|Mixed|Hot|48.25|39.84–55.78|26.13|20.91–27.80|1.85×|84.62%|6/6|
|75%|Write|Uniform|70.30|56.20–71.17|57.21|49.33–58.20|1.23×|22.87%|6/6|
|75%|Write|Hot|59.41|43.94–60.63|38.63|28.69–39.34|1.54×|53.81%|6/6|
|75%|Grow|Uniform|36.50|24.41–40.03|21.47|16.93–25.82|1.70×|70.06%|5/6|
|75%|Grow|Hot|50.52|30.90–53.67|28.02|17.67–31.66|1.80×|80.31%|6/6|

Blood led 8 of 8 cells. Geometric mean throughput ratio was 1.76×.

