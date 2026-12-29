// Comparison only. Keep the original map, allocator and locking intact.
#include <libcuckoo/cuckoohash_map.hh>
#include <cstdint>
using Word = std::uint64_t;
struct Hash {
    std::size_t operator()(Word k) const noexcept {
        k = (k ^ (k >> 30)) * 0xbf58476d1ce4e5b9ULL;
        k = (k ^ (k >> 27)) * 0x94d049bb133111ebULL;
        return k ^ (k >> 31);
    }
};
using Map = libcuckoo::cuckoohash_map<Word, Word, Hash>;
extern "C" {
Map* ref_new(Word slots) { return new Map(slots); }
void ref_drop(Map* t) { delete t; }
Word ref_size(Map* t) { return t->size(); }
Word ref_capacity(Map* t) { return t->capacity(); }
Word ref_hash(Word k) { return Hash{}(k); }
// Zero denotes failure. Benchmark values are strictly positive.
Word ref_call(Map* t, Word op, Word k, Word v) {
    Word found;
    switch (op) {
    case 0: return t->find(k, found) ? found : 0;
    case 1: return t->insert(k,v);
    case 2: return t->erase(k);
    case 3: return t->update(k,v);
    default: t->upsert(k,[v](Word& x){ x += v; },v); return 1;
    }
}
// Independent throughput control. The timed loop stays in C++ and makes
// no per-operation FFI calls. Blood owns traces, workers and timing.
Word ref_batch(Map* t, const Word* trace, Word n, Word* successes) {
    Word count = 0, sum = 0;
    for (Word i = 0; i < n; ++i) {
        const Word item = trace[i];
        const Word result = ref_call(t, item & 7, item >> 3, 2);
        count += result != 0;
        sum += result;
    }
    *successes = count;
    return sum;
}
}
