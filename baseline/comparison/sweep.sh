#!/bin/sh
set -eu
export BLOOD_THREADS=8 LC_ALL=C
mkdir -p results
phase=${1:-all}
load=results/load-$phase.csv
echo 'phase,mode,hot,threads,prefill,percent_cpu,other_busy' >"$load"
quiet() {
    while :; do
        ps -A -o pcpu=,ucomm= >build/load.txt
        if awk -v ctx="$1" '{total+=$1}
          $1>70 || ($1>15 && $2~/^(lab|bench|compare|perf|stock|flat|xcodebuild|blood|clang|clang\+\+|python3.*)$/) {busy=1}
          END {printf "%s,%.1f,%d\n",ctx,total,busy; exit !(total>0 && total<300 && !busy)}' build/load.txt >>"$load"
        then return; fi
        sleep 3
    done
}
if [ "$phase" != matched ]; then
    mkdir -p results/stock
    for m in 0 1 2 3; do
        case "$m" in
          0) set -- 95 1 1 2 1 ;;
          1) set -- 50 10 10 15 15 ;;
          2) set -- 10 20 20 25 25 ;;
          3) set -- 20 60 0 10 10 ;;
        esac
        for w in 1 2 4; do
            quiet "stock,$m,0,$w,75"
            for r in 0 1 2 3; do
                timeout 30 build/stock --initial-capacity 18 --prefill 75 --total-ops 150 --num-threads "$w" --seed "$((101+r))" --reads "$1" --inserts "$2" --erases "$3" --updates "$4" --upserts "$5" >"results/stock/$m-$w-$r.json" 2>build/stock.log
            done
        done
    done
fi
if [ "$phase" = stock ]; then exit 0; fi
raw=results/raw.csv
mem=results/memory.csv
echo 'round,kind,mode,hot,workers,prefill,attempts,ok,ns,samples,p50_ns,p95_ns,p99_ns,max_sample_ns,keys,slots,rss_bytes,peak_bytes,checksum,trace' >"$raw"
echo 'round,kind,keys,slots,base_bytes,rss_bytes,peak_bytes,events,p50_ns,p95_ns,p99_ns,max_ns' >"$mem"
run() {
    r=0
    for order in 012 012 210 120 021 201 102; do
        for engine in $(echo "$order" | sed 's/./& /g'); do
            if [ "$1" = memory ]; then
                timeout 30 build/lab "$engine" 8 "$r" >>"$mem"
            else
                timeout 30 build/lab "$engine" "$m" "$h" "$w" "$l" "$r" >>"$raw"
            fi
        done
        r=$((r+1))
    done
}
for l in 75 50; do
    for m in 0 1 2 3; do
        for h in 0 1; do
            for w in 1 2 4; do
                quiet "matched,$m,$h,$w,$l"
                echo "mode=$m hot=$h workers=$w prefill=$l"
                run matched
            done
        done
    done
done
quiet 'memory,8,0,1,0'
run memory
