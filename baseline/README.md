# Concurrent cuckoo table in Blood

[table.blood](table.blood) stores unsigned 64-bit keys and values. It supports concurrent lookups, insertions, deletion, replacement and atomic counter updates. Both candidate buckets belong to one shard. Each shard grows independently.

[Benchmark report](BENCHMARK.md) · [Raw trials](results/raw.csv) · [Design and exceptions](DECISIONS.md) · [Notices](../notices/README.md) · [State](../STATE.md)

## Run locally

Run from this directory. The tested system used macOS on Apple Silicon and Blood 0.0.25, store e480e909. Make uses eight Blood pool workers. Set BLOOD to the compiler path if needed.

```sh
export BLOOD="$(command -v blood)"
make
./build/demo
make test
make tsan
make asan
```

The [demo](demo.blood) prints `Counter 42 = 17` to stderr and verifies duplicate rejection and deletion. The compiler needs its standard store. The product requires no external package or upstream checkout. Make uses the system timeout command for tests. To embed the library, copy table.blood into a Blood package and call the cuckoo namespace.

```blood
let t=cuckoo.create(262144,64)
assert(cuckoo.insert(t,7,10).ok)
let answer=cuckoo.upsert(t,7,5)
assert(answer.ok && answer.value==15)
cuckoo.destroy(move t)
```

## Contract

Use powers of two for both arguments to `create(slots,parts)`. The initial capacity is slots across all parts. Use 1–65,536 parts and 8 through 2^32 slots per part. Invalid sizes assert. Use one part for the coarse lock. Choose more for concurrency. All key and value bit patterns are valid. Check `ok` before reading `value`.

| Call | Success | Failure |
|---|---|---|
| lookup(t,k) | Current value | Absent |
| insert(t,k,v) | Stored v | Duplicate, unchanged, or full |
| erase(t,k) | Removed value | Absent |
| update(t,k,v) | Replaced value with v and returned v | Absent |
| upsert(t,k,delta) | Stored delta if absent, otherwise added delta modulo 2^64. Returns the new value | Full |

Each call returns a copied Reply. The `grew` flag marks an insertion that doubled its shard at least once. `full` means the bounded path search failed at the 2^32-slot shard limit. A failed insertion leaves existing entries intact. Allocation failure follows Blood runtime behavior and can terminate the program before this limit. The fixed hash is unsuitable for hostile keys. Many colliding keys can force expensive growth even at low occupancy.

The [implementation](table.blood) uses nine 64-bit words per four-slot bucket. One word marks occupied slots. The other eight store keys and values. The primary index uses low hash bits. The alternate XORs a folded hash offset into that index. If both choices are full, breadth-first search examines at most 128 queue entries. A path ends at a free slot. Copy entries backwards into the free slot, then fill the root. A failed search changes no entries.

Doubling adds one high bucket bit. A resident in old bucket b moves to b or b plus the old bucket count. Preserve its choice of primary or alternate and its slot. When the old choices coincide, use primary. Different old buckets cannot produce the same new bucket. Retry insertion after publishing the new vector. Shards never shrink.

## Synchronization and lifetime

- A fixed high-bit shard index selects one Blood mutex per operation. Readers take the same exclusive mutex as writers. No call holds two locks. No lock ordering cycle is possible inside the table.
- The membership decision or value read under the lock determines a lookup or rejection. A successful operation takes effect at its final slot change. Relocation and growth are invisible outside the critical section. A slow operation blocks everyone targeting that shard. There is no fairness, lock-free or wait-free guarantee.
- The linear Table owns its mutex vector. Each mutex owns its shard vector. No pointer or reference to a bucket escapes. The old vector is released inside the mutex after replacement. Borrow the table for worker calls. Join all users before `destroy(move t)` consumes the owner and drains the mutexes.
- `stats(t)` takes one mutex at a time in ascending order. It sums size, capacity, individual shard doubles and entries moved by relocation. It gives an exact snapshot only while writers are quiescent.
- Upstream supports templated types, user callbacks, configurable hashers, reserve, iterators and locked-table operations. This port exposes the five operations above and stats. It uses eager shard-local growth. API and ABI compatibility with C++ are outside this scope.

## Verification

[check.blood](check.blood) runs a deterministic 90% fill, a forced two-bucket collision, value wrap, reference traces, real-time histories and contention tests. To repeat release seed 1, use `BLOOD_THREADS=8 timeout 30 build/check 1 1`. Arguments are first seed and count. The test prints the active seed before work. Scheduling can vary. Failed history checks print tickets and responses. Timeout exits with status 124.

- Each seed uses 40,000 operations against an independent Blood B-tree map. It checks replies and all 4,096 possible final keys. The trace reserves zero for absence. Separate boundary checks exercise zero and maximum values.
- Each of 32 histories per seed has three workers and three calls each. Sequentially consistent tickets bound each call. Backtracking tries eligible calls whose real-time predecessors have already completed in the candidate order. It verifies all responses and both final values. A deliberately impossible history must fail. This is bounded evidence.
- Four writers race to insert a shared key with two readers. Exactly one of the six calls must win. Writers insert, replace and selectively erase disjoint keys while adding exactly 32,768 increments to one counter. Readers check monotonicity, permanent keys and transient values. The test checks every final entry. Odd and even seeds exercise sharded and coarse locking.

## Reproduce comparisons

```sh
make fetch
make validate
make stock
make bench
make report
```

The checkout is already present locally. A new checkout needs Git and network access. Make verifies the commit and tracked diff. Use Apple Clang and ar for the optional targets. Run these commands serially. `make bench` includes test, validate and stock runs. The separate stock command is optional. It writes stock JSON again. The sweep checks local CPU load with ps, then waits if another compute job is active. Run it where ps can list processes. Re-running overwrites result files. `make report` reads saved raw files and regenerates Markdown, CSV and SVG without C++. The narrative in BENCHMARK.md records the original experiment.
