#!/bin/sh
set -eu
export LC_ALL=C BLOOD_THREADS=8
load=results/load-pauses.csv
. ./comparison/quiet.sh
out=results/pauses.csv
head -1 results/memory.csv >"$out"
quiet "pauses,8,0,1,0"
for r in 100 101 102 103 104 105 106 107 108 109 110 111 112; do
    order="0 1"
    if [ $((r%2)) = 0 ]; then order="1 0"; fi
    for k in $order; do
        bin=lab
        if [ "$k" = 1 ]; then bin=prior-lab; fi
        timeout 30 "build/$bin" 0 8 "$r" >build/pause
        sed "s/^$r,0,/$r,$k,/" build/pause >>"$out"
    done
done
