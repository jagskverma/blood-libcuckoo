#!/bin/sh
# Three-way, same driver. Emit new / C++ / previous as kinds 0 / 1 / 2.
set -eu
export LC_ALL=C BLOOD_THREADS=8
load=results/load-growth.csv
. ./comparison/quiet.sh
out=results/growth.csv
head -1 results/raw.csv | sed 's/$/,scenario/' >"$out"
for pair in 5 10 7 3 12; do
    for m in 0 1 2 3; do
        for h in 0 1; do
            quiet "growth$pair,$m,$h,4,75"
            echo "scenario=$pair mode=$m hot=$h"
            r=0
            for order in 012 012 210 120 021 201 102; do
                for engine in $(echo "$order" | sed 's/./& /g'); do
                    case "$engine" in
                        0) set -- lab "$pair" ;;
                        1) set -- lab "$((pair+1))" ;;
                        2) set -- prior-lab "$pair" ;;
                    esac
                    timeout 30 "build/$1" "$2" "$m" "$h" 4 75 "$r" >build/growth-row
                    sed -e "s/^$r,$2,/$r,$engine,/" -e "s/$/,$pair/" build/growth-row >>"$out"
                done
                r=$((r+1))
            done
        done
    done
done
