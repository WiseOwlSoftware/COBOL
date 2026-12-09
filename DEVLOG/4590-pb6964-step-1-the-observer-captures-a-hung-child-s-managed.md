## Entry 4590 — 2026-12-09 15:02 PST — PB6964 step 1: the observer captures a hung child's managed stacks before it kills it

**Mechanism.** `ProcessObserver.ObserveHolding`'s timeout arm recorded processor time, host load, flush latency and the output tail, then killed the process tree, so every sighting of the file-I/O family (OBSQ3A-5A, SQ204A, SQ214A, IC114A, pb3350_open_reversed_varying_span_85) ended at "re-gate" with no sign of what the child waited on. The arm now calls `HungChildStacks.Capture(pid)` before the kill.

**Fix shape.** `tests/_shared/HungChildStacks.cs` attaches ClrMD (`Microsoft.Diagnostics.Runtime` 4.2.751201, referenced once in `tests/Directory.Build.props`, not in the benchmark or oracle hosts) to the child and to each descendant (ToolHelp snapshot on Windows, `/proc/*/stat` elsewhere), reads every managed thread's stack (at most 64 frames), and writes `hung-stacks-<pid>-<tick>.txt` beside the harness log (at most 256 K characters, 20 s in all, on a thread of its own). The observation's detail and a `KILLED-STACKS` log record carry the file name and the top frames of the first four threads. A failed or out-of-time capture says so in that line and never hides the timeout. A non-.NET child (the `ping` stand-in) reads "no managed runtime in the process", seen in the harness log of this run.

**Tests** (`HungChildStacksTests`, Unit): a Roslyn-built child blocked on a named lock the test holds; the captured stack names `Child.WaitOnHeldLock` and `WaitHandle.WaitOne`; a reader that throws is reported in the line and the file; the file is size-bounded; `Observe` of a managed child at a 3 s budget carries `stacks:` and `hung-stacks-` in its detail. `dotnet test --filter HungChildStacksTests|ProcessObservationDriftTests`: Passed 42, Failed 0.

**Not closed.** Step 2 of the note (name the waiting member and fix it) needs the first sighting's stack file; PB6964 stays open, `closes_rows: []`. Doc: DESIGN-test-build-ci.md's ProcessObserver row.

