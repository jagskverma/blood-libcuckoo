#!/bin/sh
# From project root. This fails the original workload's interval assertion.
build/stock --initial-capacity 18 --prefill 75 --total-ops 300 --num-threads 1 --seed 101 --reads 95 --inserts 1 --erases 1 --updates 2 --upserts 1
