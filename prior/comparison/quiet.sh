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
