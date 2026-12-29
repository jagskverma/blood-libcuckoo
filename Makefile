BLOOD ?= blood
export BLOOD_THREADS = 8
FLAGS = --release --opt 3
BC = $(BLOOD) --db build/db build
REV = ffd968880e11a48873ed30295d2d2e062137d378
U = comparison/upstream
CXXFLAGS = -std=c++17 -O3 -DNDEBUG -pthread -I$(U) -I$(U)/tests
.PHONY: all test pin fetch stock bench report tsan asan
all: build/demo
build results:
	mkdir -p $@
build/demo: table.blood demo.blood package.blood | build
	$(BC) demo.main $(FLAGS) -o $@
build/check: table.blood check.blood package.blood | build
	$(BC) check.main $(FLAGS) -o $@
fetch:
	test -d $(U)/.git || (git init $(U) && git -C $(U) fetch --depth=1 https://github.com/efficient/libcuckoo.git $(REV) && git -C $(U) checkout --detach FETCH_HEAD)
	$(MAKE) pin
pin:
	test "$$(git -C $(U) rev-parse HEAD)" = $(REV)
	git -C $(U) diff --exit-code HEAD
build/stock: $(U)/tests/universal-benchmark/universal_benchmark.cc Makefile | pin build
	clang++ $(CXXFLAGS) -DLIBCUCKOO -DKEY=uint64_t -DVALUE=uint64_t $< -o $@
test: build/demo build/check | results
	timeout 10 build/demo
	timeout 120 build/check 1 24 >results/tests.log 2>&1
	tail -2 results/tests.log
tsan asan: | build results
	$(BC) check.main --$@ --opt 1 -o build/$@
	timeout 180 build/$@ 1 6 >results/$@.log 2>&1
	tail -2 results/$@.log
build/lab: comparison/adapter.cpp comparison/package.blood comparison/lab.blood table.blood $(U)/libcuckoo/cuckoohash_map.hh | pin build
	mkdir -p build/runner
	clang++ $(CXXFLAGS) -c comparison/adapter.cpp -o build/ref.o
	ar rcs build/runner/libref.a build/ref.o
	cp table.blood comparison/lab.blood comparison/package.blood build/runner
	cd build/runner && $(BLOOD) --db ../matched-db build lab.main $(FLAGS) -o ../lab
.PHONY: validate
validate: build/lab | results
	timeout 30 build/lab 9 >results/adapter.log 2>&1
	tail -2 results/adapter.log
stock: build/stock
	sh comparison/sweep.sh stock
bench: test validate build/stock
	sh comparison/sweep.sh all
build/report: report/*.blood | build
	cd report && $(BLOOD) --db ../build/reportdb build report.main $(FLAGS) -o ../build/report
report: build/report
	build/report

.PHONY: variants diagnose
variants: validate
	sh comparison/variants.sh
diagnose: variants
	sh comparison/diagnose.sh
.PHONY: repack
repack: validate
	sh comparison/repack.sh

.PHONY: growth guard
build/prior-lab: build/lab prior/table.blood
	mkdir -p build/prior
	cp prior/table.blood comparison/lab.blood comparison/package.blood build/runner/libref.a build/prior
	cd build/prior && $(BLOOD) --db ../priordb build lab.main $(FLAGS) -o ../prior-lab
guard: build/check | results
	mkdir -p build/guard
	cp package.blood check.blood demo.blood build/guard
	sed 's/RETIRE:u64 = 0x07fffffffffffffc/RETIRE:u64 = 16/' table.blood >build/guard/table.blood
	grep -q 'RETIRE:u64 = 16' build/guard/table.blood
	cd build/guard && $(BLOOD) --db ../guarddb build check.main $(FLAGS) -o ../rollover
	timeout 90 build/rollover 1 4 >results/rollover.log 2>&1
	sed '/^priv fn window(/,/^}/d' table.blood >build/guard/table.blood
	echo 'priv fn window(initial:u64,parts:u64) -> u64 { initial*9+2 }' >>build/guard/table.blood
	cd build/guard && $(BLOOD) --db ../guarddb build check.main $(FLAGS) -o ../fallback
	timeout 90 build/fallback 1 4 >results/fallback.log 2>&1
growth: test validate build/prior-lab
	timeout 30 build/prior-lab 9 >results/prior-adapter.log 2>&1
	sh comparison/growth.sh

.PHONY: regression
regression: validate build/prior-lab
	timeout 30 build/prior-lab 9 >results/prior-adapter.log 2>&1
	sh comparison/regression.sh
	sh comparison/pauses.sh
