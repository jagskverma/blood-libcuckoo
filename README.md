# Concurrent cuckoo table in Blood

[table.blood](table.blood) stores unsigned 64-bit keys and values. It supports concurrent lookups, insertions, deletion, replacement and atomic counter updates. Both candidate buckets belong to one shard. Each shard grows independently. Automatic growth keeps versioned access within a fixed virtual memory budget. No worker rendezvous or manual rebuild is needed.

[Benchmark report](BENCHMARK.md) · [Raw trials](results/raw.csv) · [Design and exceptions](DECISIONS.md) · [Notices](notices/README.md) · [State](STATE.md)

## Automatic growth results

On an Apple M5 with four workers, Blood led the pinned C++ map in all 24 [native growth comparisons](results/growth.md). Geometric mean throughput reached 1.88× C++ after two doublings and 1.75× after six. When timing included the import and workers continued directly into the next operations, the ratio was 1.90×. No trial called `repack`.

The [presized regression check](results/regression.md) found four lower four-worker medians against the previous Blood build. The largest loss was 5.36% on hot writes. See [growth-call latency](results/pauses.md) and [memory limits](#after-automatic-growth) before sizing a table.

## Run locally

Run from this directory. The tested system used macOS on Apple Silicon and Blood 0.0.25, store e480e909. Make uses eight Blood pool workers. Set BLOOD to the compiler path if needed.

```sh
export BLOOD="$(command -v blood)"
make
./build/demo
make test
make tsan
make asan
make guard
```

The [demo](demo.blood) prints `Counter 42 = 17` to stderr and verifies duplicate rejection and deletion. The compiler needs its standard store. The product requires no external package or upstream checkout. Make uses the system timeout command for tests. To embed the library, copy table.blood into a Blood package and call the cuckoo namespace.

```blood
let t=cuckoo.reserve(262144)
assert(cuckoo.insert(t,7,10).ok)
let answer=cuckoo.upsert(t,7,5)
assert(answer.ok && answer.value==15)
cuckoo.destroy(move t)
```

## Contract

Use `reserve(slots)` to **construct** a table with a power-of-two capacity. This picks one shard for small tables, then roughly 512 slots per shard up to 512 shards. The minimum is eight slots. Allow space for load imbalance to reduce split costs. The benchmark starts at 50% and 75% occupancy.

Use `create(slots,parts)` to select the exact number of shards. Both arguments must be powers of two. The initial capacity is slots across all parts. Use 1–65,536 parts and 8 through 2^32 slots per part. Invalid sizes assert. One part serializes writes across the table. All key and value bit patterns are valid. Check `ok` before reading `value`.

| Call | Success | Failure |
|---|---|---|
| lookup(t,k) | Current value | Absent |
| insert(t,k,v) | Stored v | Duplicate, unchanged, or full |
| erase(t,k) | Removed value | Absent |
| update(t,k,v) | Replaced value with v and returned v | Absent |
| upsert(t,k,delta) | Stored delta if absent, otherwise added delta modulo 2^64. Returns the new value | Full |

Each call returns a copied Reply. The `grew` flag marks an insertion that doubled its shard at least once. `full` means the bounded path search failed at the 2^32-slot shard limit. A failed insertion leaves existing entries intact. Allocation failure follows Blood runtime behavior and can terminate the program before this limit. The fixed hash is unsuitable for hostile keys. Many colliding keys can force expensive growth even at low occupancy.

The [implementation](table.blood) uses nine atomic 64-bit words per four-slot bucket. One word marks occupied slots. The other eight store keys and values. The primary index uses low hash bits. The alternate XORs a folded hash offset into that index. When both choices are full, a breadth-first search examines at most 128 queue entries. A path ends at a free slot. Copy entries backwards into the free slot, then fill the root. A failed search changes no entries. At or above 29/32 shard occupancy, a blocked insertion skips the search and grows directly unless the shard has reached its capacity limit.

Doubling adds one high bucket bit. A resident in old bucket b moves to b or b plus the old bucket count. Preserve its choice of primary or alternate and its slot. When the old choices coincide, use primary. Different old buckets cannot produce the same new bucket. Retry insertion inside the critical section before publication. Shards never shrink.

## Synchronization and lifetime

- Each initial shard has a version word. Even versions are stable. An odd version indicates a writer, except the reserved redirect marker. Readers probe a fixed slice of atomic words and accept a lookup or rejection only if the same even version still holds. Overlapping modifications force a retry.
- A modifying call probes first. It can change slots only after a compare-and-exchange changes that same even version to odd. Its release store publishes a new even version. No second writer can change the shard while the version is odd. See the [memory ordering argument](DECISIONS.md).
- The top five bits of a stable version select the doubling level. Growth holds the writer claim on one shard. It publishes the new level and the insertion together. No operation acquires two shards. A shard that outgrows its window or exhausts the write counter switches under the claim to its own mutex. Only that fallback uses the claim-then-mutex order. Later calls on that shard take just the mutex.
- The linear Table retains the original atomic array and growth windows until destruction or exclusive repacking. This lets an old reader safely finish a rejected probe. In the fallback the extension owns the live replacement. Subsequent growth frees the previous extension vector under its mutex. No bucket reference escapes. Join all users before `destroy(move t)`.
- A writer can stall other callers on its shard. Readers may retry indefinitely. There is no fairness, lock-free or wait-free guarantee. `stats(t)` validates or locks one shard at a time. Its aggregate is exact while writers are quiescent. Reported capacity counts live slots only.
- Upstream supports templated types, user callbacks, configurable hashers, reserve, iterators and locked-table operations. This port exposes the five operations above, stats and exclusive repacking. It uses eager shard-local growth. API and ABI compatibility with C++ are outside this scope.

## After automatic growth

The first split copies one dense shard into its private growth window. Later splits expand that window in place. The split copies each four-slot row into the new upper bucket and partitions the occupancy mask. Each live entry remains visible in exactly one bucket. Speculative readers retain valid addresses and retry on a version change. No worker barrier is involved. A caller targeting a shard that is splitting can still wait for its writer.

Blood reserves a demand-zero atomic vector for the windows. For initial slots per shard S and shard count P, each window budgets `min(2^32, max(16*S, min(65536, 2^26/P)))` slots. Round the two counter words and 18 bytes per slot up to a multiple of 16 KiB. For 512 shards of 128 initial slots each, this reserves 584 MiB of additional **virtual** space. It covers nine doublings per shard. The tested Mac commits pages on demand. Resident use can be higher on systems with eager allocation. Allow for the reservation when using many small tables or a limited address space. Beyond the window the table still grows, with the slower mutex path. No throughput claim covers that path.

### Optional maintenance

`cuckoo.repack(mut t,slots)` remains available for an exclusive resize. It requires a quiescent table. Neither the new comparison nor the library calls it during growth.

The target must be at least the previous base capacity. Shard count is unchanged. The operation preserves entries and never shrinks any live shard. An extension larger than the new per-shard budget stays under its mutex. Total live capacity can therefore exceed the target. Each repack resets move and growth counters. Expect a pause proportional to the storage processed and enough temporary memory for a new base alongside the old one. Neither ordinary writes nor concurrent reads initiate a repack.


## Verification


[check.blood](check.blood) runs a deterministic 90% fill, a forced two-bucket collision, value wrap, reference traces, real-time histories and contention tests. To repeat release seed 1, use `BLOOD_THREADS=8 timeout 30 build/check 1 1`. Arguments are first seed and count. The test prints the active seed before work. Scheduling can vary. Failed history checks print tickets and responses. Timeout exits with status 124.

- Each seed uses 40,000 operations against an independent Blood B-tree map. It checks replies and all 4,096 possible final keys. The trace reserves zero for absence. Separate boundary checks exercise zero and maximum values.
- Each of 32 histories per seed has three workers and three calls each. Sequentially consistent tickets bound each call. Backtracking tries eligible calls whose real-time predecessors have already completed in the candidate order. It verifies all responses and both final values. A deliberately impossible history must fail. This is bounded evidence.
- Half the histories start after growth and deletion of all keys. A six-worker test exercises one shard at 75% occupancy, both presized and after seven doublings. Each case checks 16,384 shared increments per seed, racing erases and inserts, rejected modifications, monotonic reads and live size snapshots.
- Four writers race to insert a shared key with two readers. Exactly one of the six calls must win. Writers insert, replace and selectively erase disjoint keys while adding exactly 32,768 increments to one counter. Readers check monotonicity, permanent keys and transient values. The test checks every final entry. Odd and even seeds exercise sharded and single-shard operation.

## Reproduce comparisons

```sh
make fetch
make bench
make growth
make regression
make report
```

A fresh clone excludes the upstream C++ source. For comparisons, run `make fetch` with Git and network access. It checks out the pinned revision in `comparison/upstream/` and verifies the commit and tracked diff. The Blood demo, correctness tests and saved reports work without this checkout. Use Apple Clang and ar for the optional targets. Run these commands serially. `make guard` forces version retirement and window exhaustion in separate test builds. `make growth` interleaves the current table, previous table and C++ under the same driver. `make regression` checks presized performance and growth-call latency against the previous build. `make bench` includes test, validate and stock runs. Use `make stock` to rerun only the upstream benchmark. The sweep checks local CPU load with ps, then waits if another compute job is active. Run it where ps can list processes. Re-running overwrites result files. `make report` reads saved raw files and regenerates Markdown, CSV and SVG without C++. The narrative in BENCHMARK.md describes the recorded run. See the [previous version](prior/BENCHMARK.md) and [archived baseline](baseline/BENCHMARK.md).
