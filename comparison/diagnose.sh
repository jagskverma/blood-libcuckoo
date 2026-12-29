#!/bin/sh
set -eu
export BLOOD_THREADS=8 LC_ALL=C
load=results/load-diagnose.csv
. ./comparison/quiet.sh
out=results/diagnose.csv
head -1 results/raw.csv >"$out"
for m in 0 1 2 3; do
    for h in 0 1; do
        quiet "diagnose,$m,$h,4,75"
        r=0
        # Every variant runs once in each position across measured rounds.
        for order in 012345 012345 543210 234501 105432 450123 321054; do
            for engine in $(echo "$order" | sed 's/./& /g'); do
                case "$engine" in
                    0) set -- lab 0 ;;
                    1) set -- legacy 2 ;;
                    2) set -- legacy 0 ;;
                    3) set -- late 0 ;;
                    4) set -- exclusive 0 ;;
                    5) set -- lab 1 ;;
                esac
                timeout 30 "build/$1" "$2" "$m" "$h" 4 75 "$r" >build/diag-row
                sed "s/^$r,[012],/$r,$engine,/" build/diag-row >>"$out"
            done
            r=$((r+1))
        done
    done
done
