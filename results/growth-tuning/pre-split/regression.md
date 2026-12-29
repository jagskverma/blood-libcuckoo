# Presized regression check

Current and previous Blood, 75% prefill, 512 shards. Exclude the first pair. Each of the 12 remaining pairs uses one seed in both builds. Rates are median million attempts/s. Δ compares those medians. Paired Δ is the median of within-seed changes. The middle eight range discards the two largest and two smallest changes. This is a dispersion measure.

## 4 worker(s)

|Mix|Keys|Current|Previous|Δ|Paired Δ|Middle eight|Paired wins|
|---|---|---:|---:|---:|---:|---:|---:|
|Read|Uniform|310.96|192.33|61.68%|61.74%|59.21% to 64.11%|12/12|
|Read|Hot|189.32|184.80|2.45%|0.66%|-1.31% to 5.58%|9/12|
|Mixed|Uniform|84.72|85.28|-0.66%|-2.76%|-27.67% to 26.40%|6/12|
|Mixed|Hot|90.14|94.66|-4.77%|-2.49%|-2.79% to 31.52%|3/12|
|Write|Uniform|72.89|71.23|2.34%|-4.18%|-30.23% to 13.96%|4/12|
|Write|Hot|56.87|55.51|2.44%|-2.33%|-21.53% to 21.59%|5/12|
|Grow|Uniform|55.10|41.63|32.36%|28.19%|10.31% to 73.66%|12/12|
|Grow|Hot|42.59|31.60|34.76%|33.71%|9.09% to 59.96%|10/12|

Geometric mean change 14.38% across eight cells. Paired change 12.00%. Higher medians in 6/8.

## 1 worker(s)

|Mix|Keys|Current|Previous|Δ|Paired Δ|Middle eight|Paired wins|
|---|---|---:|---:|---:|---:|---:|---:|
|Read|Uniform|92.88|51.26|81.20%|81.03%|75.19% to 89.00%|12/12|
|Read|Hot|74.68|72.15|3.51%|4.25%|1.59% to 7.80%|11/12|
|Mixed|Uniform|70.63|48.63|45.24%|44.67%|37.93% to 46.29%|12/12|
|Mixed|Hot|73.45|67.81|8.32%|9.20%|5.81% to 12.96%|12/12|
|Write|Uniform|61.28|47.02|30.32%|30.76%|19.39% to 38.39%|12/12|
|Write|Hot|68.80|63.64|8.11%|8.81%|7.55% to 11.05%|12/12|
|Grow|Uniform|18.16|12.97|40.06%|32.11%|9.08% to 44.78%|10/12|
|Grow|Hot|20.29|15.97|27.08%|24.68%|14.74% to 32.40%|11/12|

Geometric mean change 28.42% across eight cells. Paired change 27.51%. Higher medians in 8/8.

