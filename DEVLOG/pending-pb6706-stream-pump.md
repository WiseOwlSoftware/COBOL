## PB6706: the test harness reads a child's output on threads of its own, not the thread pool

Two red legs on 2026-12-02 had the same cause:
- RepoDrift in a branch gate, 56 tests.
- Unit in train 20261202T173939Z, 22 tests. The bisection blamed its only member, account 1's wave C.

Each was one `git ls-files -z` killed at 120 s after using no processor time. The harness drained the child's stdout with
`ReadAsync`, so each block waited for a pool thread. The tests waiting on the shared `TrackedTree.List()` held those threads,
so git blocked in a full pipe. A scratch program reproduced it: with 3,000 pool blockers queued, the pool read had not exited
after 30 s and had read 0 characters; read on its own thread it finished in 47 ms.

`tests/_shared/StreamPump.cs` now reads every child stream on a background thread of its own, in `ProcessObserver`,
`LiveProcess` and the grammar-diagram test. A non-parallel RepoDrift test starves the pool and observes `git ls-files -z`; it fails
with the old drain and passes with the pump. A drift test forbids pool reads of a child's stream in test sources.
It does not cure PB6641 (the AnalyzerBuildsOnce build): in this branch's gate that build was still killed at 360 s after
11-12 s of processor time, slow under host load rather than blocked, and that note stays open.
