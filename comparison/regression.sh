#!/bin/sh
# Independent, balanced check of the presized path with only the Blood
# builds. Adjacent runs see the same seed. Exclude round 100.
set -eu
export LC_ALL=C BLOOD_THREADS=8
load=results/load-regression.csv
. ./comparison/quiet.sh
out=results/regression.csv
head -1 results/raw.csv >"$out"
for w in 4 1; do
    for m in 0 1 2 3; do
        for h in 0 1; do
            quiet "presized,$m,$h,$w,75"
            for r in 100 101 102 103 104 105 106 107 108 109 110 111 112; do
                order="0 1"
                if [ $((r%2)) = 0 ]; then order="1 0"; fi
                for k in $order; do
                    bin=lab
                    if [ "$k" = 1 ]; then bin=prior-lab; fi
                    timeout 30 "build/$bin" 3 "$m" "$h" "$w" 75 "$r" >build/pair
                    sed "s/^$r,3,/$r,$k,/" build/pair >>"$out"
                done
            done
        done
    done
done
