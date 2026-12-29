#!/bin/sh
# Build single-change controls in an isolated Blood package. Never edit the library.
set -eu
export BLOOD_THREADS=8
mkdir -p build/variants
cp comparison/package.blood comparison/lab.blood build/runner/libref.a build/variants
cd build/variants
# A previous rollover run leaves a check module that uses the new API.
if [ -f check.blood ]; then mv check.blood check.blood.saved; fi
for name in legacy late exclusive rollover; do
    case "$name" in
      legacy)
        cp ../../baseline/table.blood table.blood
        echo 'pub fn reserve(slots:u64) -> Table { create(slots,if slots<262144 { 16u64 } else { 512u64 }) }' >> table.blood ;;
      late)
        sed '/else if ((mask+1).*|| !relocate/s/((mask+1).*|| !relocate/!relocate/' ../../table.blood >table.blood
        grep -q 'else if !relocate' table.blood ;;
      exclusive)
        # Validate and claim the version even on reads and rejected writes.
        sed '/^        if !changes(op,j) {$/,/^        }$/d
             /^        let r=write(words,h,op,k,v,index,j)$/c\
        let r=if changes(op,j) { write(words,h,op,k,v,index,j) } else { observed(words,op,index,j) }
        ' ../../table.blood >table.blood
        grep -q 'let r=if changes' table.blood ;;
      rollover)
        # Force the rare version retirement branch during ordinary tests.
        sed 's/RETIRE:u64 = 0x07fffffffffffffc/RETIRE:u64 = 16/' ../../table.blood >table.blood
        cp ../../check.blood .
        "$BLOOD" --db ../variants-db build check.main --release --opt 3 -o ../rollover
        timeout 90 ../rollover 1 4 >../../results/rollover.log 2>&1
        continue ;;
    esac
    "$BLOOD" --db ../variants-db build lab.main --release --opt 3 -o "../$name"
    timeout 30 "../$name" 9 >"../../results/$name.log" 2>&1
done
