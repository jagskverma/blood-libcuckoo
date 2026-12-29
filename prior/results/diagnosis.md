# Which change helped?

Four workers, 75% prefill, six measured repeats after warm-up. Each cell gives median million attempts per second and p99 ns. The columns use the same trace for each round. All Blood columns use 512 shards except Old 64. Late grows only after search failure. Exclusive claims the version even on a read or rejection.

|Mix|Keys|Old 64|Old 512|Late|Exclusive|Product|C++|
|---|---|---:|---:|---:|---:|---:|---:|
|Read|Uniform|51.11 / 375.0|112.92 / 84.0|186.96 / 84.0|125.29 / 84.0|186.89 / 84.0|135.68 / 84.0|
|Read|Hot|32.71 / 1229.5|72.60 / 500.0|224.59 / 125.0|83.71 / 209.0|224.00 / 125.0|46.90 / 417.0|
|Mixed|Uniform|50.39 / 354.5|97.64 / 125.0|151.79 / 125.0|107.30 / 84.0|151.14 / 125.0|120.89 / 125.0|
|Mixed|Hot|32.19 / 1229.5|57.24 / 625.0|94.23 / 250.0|64.02 / 291.5|94.57 / 250.0|41.98 / 437.5|
|Write|Uniform|49.90 / 334.0|89.87 / 125.0|114.17 / 125.0|95.85 / 84.0|114.01 / 125.0|111.10 / 125.0|
|Write|Hot|31.86 / 1208.0|49.17 / 667.0|65.37 / 292.0|54.89 / 333.0|65.43 / 292.0|38.91 / 458.0|
|Grow|Uniform|24.92 / 2500.0|23.38 / 4104.0|22.99 / 4208.0|50.17 / 437.5|48.33 / 458.0|38.58 / 583.5|
|Grow|Hot|24.34 / 2625.0|23.00 / 4187.5|22.60 / 3875.0|47.42 / 541.0|45.99 / 500.0|35.20 / 604.0|
