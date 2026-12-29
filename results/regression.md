# Presized regression check

Current and previous Blood, 75% prefill, 512 shards. Exclude the first pair. Each of the 12 remaining pairs uses one seed in both builds. Rates are median million attempts/s. Δ compares those medians. Paired Δ is the median of within-seed changes. The middle eight range discards the two largest and two smallest changes. This is a dispersion measure.

## 4 worker(s)

|Mix|Keys|Current|Previous|Δ|Paired Δ|Middle eight|Paired wins|
|---|---|---:|---:|---:|---:|---:|---:|
|Read|Uniform|308.77|193.04|59.95%|59.30%|55.44% to 64.07%|12/12|
|Read|Hot|133.88|134.92|-0.77%|-1.73%|-10.95% to 5.76%|5/12|
|Mixed|Uniform|92.76|89.90|3.17%|2.87%|0.81% to 20.14%|10/12|
|Mixed|Hot|63.50|64.56|-1.64%|-2.57%|-9.46% to 6.32%|5/12|
|Write|Uniform|113.91|116.41|-2.14%|-1.61%|-2.54% to 4.51%|3/12|
|Write|Hot|55.59|58.73|-5.36%|-2.40%|-9.83% to 10.92%|3/12|
|Grow|Uniform|44.22|40.36|9.57%|15.72%|-3.33% to 44.83%|8/12|
|Grow|Hot|48.72|35.58|36.94%|40.89%|28.27% to 51.86%|10/12|

Geometric mean change 10.60% across eight cells. Paired change 11.89%. Higher medians in 4/8.

## 1 worker(s)

|Mix|Keys|Current|Previous|Δ|Paired Δ|Middle eight|Paired wins|
|---|---|---:|---:|---:|---:|---:|---:|
|Read|Uniform|94.58|52.05|81.72%|83.60%|73.35% to 90.19%|12/12|
|Read|Hot|75.99|70.30|8.09%|5.87%|3.06% to 10.02%|11/12|
|Mixed|Uniform|70.33|47.70|47.45%|47.00%|44.43% to 49.25%|12/12|
|Mixed|Hot|68.99|57.99|18.98%|10.78%|6.25% to 45.83%|10/12|
|Write|Uniform|61.83|46.98|31.61%|32.90%|23.89% to 37.36%|12/12|
|Write|Hot|67.56|62.87|7.45%|8.71%|-17.97% to 22.70%|9/12|
|Grow|Uniform|20.29|15.63|29.79%|25.04%|16.03% to 42.87%|10/12|
|Grow|Hot|15.79|13.78|14.55%|11.86%|-0.62% to 49.01%|9/12|

Geometric mean change 28.09% across eight cells. Paired change 26.11%. Higher medians in 8/8.

