# Repack after growth

Four workers and 75% initial occupancy. Both tables began at 65,536 slots and grew during prefill. Blood then rebuilt versioned storage. Its elapsed time includes the entire repack pause plus 800,000 timed operations. Rates in million attempts/s. Seeds 1501–1507. Exclude the first pair.

|Mix|Keys|Median pause ms|Blood incl. pause|C++|Ratio|Paired wins|
|---|---|---:|---:|---:|---:|---:|
|Read|Uniform|0.31|175.39|136.80|1.28×|6/6|
|Read|Hot|0.30|200.14|47.51|4.21×|6/6|
|Mixed|Uniform|0.31|146.28|124.01|1.18×|6/6|
|Mixed|Hot|0.31|91.54|42.50|2.15×|6/6|
|Write|Uniform|0.31|111.52|114.04|0.98×|0/6|
|Write|Hot|0.31|63.92|39.31|1.63×|6/6|
|Grow|Uniform|0.31|48.07|37.57|1.28×|6/6|
|Grow|Hot|0.32|45.95|34.02|1.35×|6/6|

Blood led 7 of 8 cells. Geometric mean throughput ratio was 1.57×.
