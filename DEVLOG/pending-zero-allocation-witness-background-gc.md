## The zero-allocation witnesses run under blocking collections only: a background GC inflates the thread's allocation counter (PB7172)

**The red.** The merge group of PR #2781 (run 49352810591, Linux shard 1/16) failed
`WeightedKeyOrderLocaleTests.A_comparison_of_cached_keys_allocates_nothing(locale: "cs")`: 1,832 bytes over 1,000
comparisons of four cached keys, where the test requires 0. PR #2781 touches no collation code.

**What it was not.** Each candidate was forced and measured before any change. The key cache is reached through the
snapshot's pinned collator, so a collection cannot drop it: a `GC.Collect` or a `LocaleCollationResolver.ClearLocaleCache`
inside the loop leaves the window at 0, and 178,001 weak-table churns on another thread beside 19,382 rounds of
`CollationKeyCache.For` gave no other cache and no allocating round. Blocking collections requested from another thread,
tier-1 installation between rounds, a cold process, and 56 runs of the shard's 42 classes on Linux (with and without four
contended processes on four cores) all measured 0. A rebuilt key costs 584 to 632 bytes and a throw-away cache 664, and no
sum of them is forced by anything in the loop.

**What it was.** dotnet/runtime#134724 (open): under a background (concurrent) GC, `GC.GetAllocatedBytesForCurrentThread`
is not an allocation count. A background gen2 collection that completes inside the window retires the measured thread's
allocation context, and the counter adds the context's unused remainder with no object allocated. The test hosts run
Server GC with background collection on, and the red ran beside three compile-heavy classes.

**The replay.** `AllocationCounterHostTests` forces the condition: each of 24 trials requests a non-blocking gen2
collection over a live heap, allocates while it runs, and measures 100-comparison batches of the same cached keys until
the collection has completed, and the cache's miss count must stay unchanged. With background collection on
(`DOTNET_gcConcurrent=1`) it is RED in 3 of 3 runs on Windows (21 or 22 of 24 trials nonzero) and 3 of 3 on Linux (15 to
22 trials; values from 24 to 7,800 bytes, 1,328 and 2,040 among them), the misses unchanged. Off, it is GREEN in 2 of 2
runs on Windows and 3 of 3 on Linux, 0 trials nonzero. A first shape (a worker requesting collections every 4 ms beside
600 windows) also went red, but under blocking collections it stopped the host for 42 s, so the replay was made per
trial.

**The fix.** The product allocates nothing and was not changed. The instrument's precondition is fixed:
`tests/Directory.Build.props` sets `ConcurrentGarbageCollection` false for every test host but the benchmark host, so
each collection is a blocking one, for which the counter is exact. The class keeps the replay and asserts the host's
latency mode is `Batch`. No zero-allocation assertion was loosened. The siblings are the eleven classes of the Unit
assembly that read the counter, and the setting covers them all; no other test assembly reads it. DESIGN-test-build-ci.md
records the setting beside the Server GC paragraph.
