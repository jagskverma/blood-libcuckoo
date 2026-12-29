#!/bin/sh
# Derive a second Blood driver from the native post-growth control.
# Only change the seed, add the exclusive phase and include its time.
set -eu
export BLOOD_THREADS=8 LC_ALL=C
mkdir -p build/repacked
cp table.blood comparison/package.blood build/runner/libref.a build/repacked/
sed -e 's/901u64/1501u64/' -e '/^    let gate=std.sync.Barrier/i\
    let pause=0u64\
    if kind==5 {\
        let before=std.sys.Clock.now()\
        cuckoo.repack(mut t,cap)\
        pause=std.sys.Clock.now()-before\
        assert(size(t,p)==fill && capacity(t,p)==cap)\
    }
' -e 's/let ns=end-start/let ns=end-start+pause/' -e 's/\$fingerprint\\n/$fingerprint,$pause\\n/' comparison/lab.blood >build/repacked/lab.blood
grep -q 'ns=end-start+pause' build/repacked/lab.blood
grep -q 'fingerprint,$pause' build/repacked/lab.blood
(cd build/repacked && "$BLOOD" --db ../repacked-db build lab.main --release --opt 3 -o ../refresh)
timeout 30 build/refresh 9 >results/refresh.log 2>&1
load=results/load-repack.csv
. ./comparison/quiet.sh
out=results/repack.csv
head -1 results/raw.csv | sed 's/$/,pause_ns/' >"$out"
for m in 0 1 2 3; do
    for h in 0 1; do
        quiet "repack,$m,$h,4,75"
        for r in 0 1 2 3 4 5 6; do
            order="5 6"
            if [ $((r%2)) = 0 ]; then order="6 5"; fi
            for k in $order; do
                timeout 30 build/refresh "$k" "$m" "$h" 4 75 "$r" >>"$out"
            done
        done
    done
done
