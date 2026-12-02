## Entry 4188 — 2026-11-30 10:58 PST — PB6487 the gate's hang watchdog and the HUNG verdict; PB6076 a compilation reads its source sharing write and delete, and a live start is retried by the observer's rule

**PB6487, the mechanism.** Train 20261129T182540Z's gate printed "2 of 3 test host(s) finished" for 110 minutes while its Unit
host sat at 0 CPU in one blocked test (PB6486): `Host.run_host` waited on each host with no bound. The re-probe on this tree:
`run_host` still ended in a bare `p.wait()`, and nothing in `scripts/gate*.py` read a host's progress. The fix is one new
module, `scripts/gate_watchdog.py`, and one wait in `Host.watched`: a host whose whole tree's CPU rose by at most 0.1 % of one
core (`ProcessJob.cpu_seconds`, new: the Windows job's accounting) and whose log, trx and observation log did not change over
4 x its assembly's heaviest class in the committed weights is HUNG. Its stacks are sampled with `dotnet-stack report` into
`<run>/<host>.hang-stacks.txt`, the test (the outermost test-assembly frame per thread) and the code on those threads (the
repository assemblies and their directories) are named in the record's `hung`, and the tree is killed. Measured: a .NET
process blocked in `WaitOne` used 0.0 s of CPU in 20 s; the real `Host.watched` with a 3 s window named
`HangingTests.ABlockedReceive_HoldsForEver` from its real stacks and killed it.

**HUNG is its own verdict.** `gate_verdict.HUNG` (exit 1) when every other red is the hung host's own; a test red beside it is
RED naming the hang; a hung preflight host ends the gate HUNG at the preflight. `read_verdict` reads it, `train.counted_gates`
counts it, and `train_lane.on_hung` bisects it as a red train from an UNCONFIRMED start: the train's own hang is a sample, so a
member is named only when a gate holding it hangs or reds again (a train of one is gated again alone). Its witnesses: `scripts/selftests/gate/test_hang.py` (a planted host that blocks for ever
under the REAL watchdog, the RED-beside-a-hang arm, the preflight arm, the window, the idle rule over planted readings, the
naming over a real dotnet-stack shape), train lane cases 077-079 and `process_job.py --self-test`'s `cpu_seconds` cases.
Design: DESIGN-test-build-ci.md section 3.14.16, DESIGN-orchestrator-loop.md sections 16.5 and 17.6; the gate skill names the
verdict. The self-review removed a dead duplicate `HostRun` from `gate_host.py`.

**PB6076, the sharing flake, at its root.** The staging was already write-then-rename; the reader was the defect. A probe of
the exact shape (write a temp file, `File.Move` it into place, a second thread reads the moment the name exists): 1,498 of
3,000 `File.ReadAllBytes` reads refused with "being used by another process", 0 of 3,000 with `FileShare.ReadWrite |
FileShare.Delete`: the move's handle still holds the file with delete access after its name is visible. The compiler now reads
every source and library text through that share (`CompilationInputs.ReadShared`, the share `RepositoryIndex.Open` already
took), and the compiled-program cache's reads of staged inputs do too (the same `CompilationInputs.ReadShared`; a refusal there was a
silent cold compile). `CompilationInputsSharedReadTests` holds the file with write and with delete access and requires the read.

**PB6076, the holder's silent 120 s.** Not reproduced: RunUnitProcessBoundaryTests is 18/18 in 10 s alone, and with a 400 ms
harness unit every holder start still printed its first line in time. The holder was starved by three gate hosts, the load
the observer's one-retry rule exists for, which its sibling arm `LiveProcess` lacked. `LiveProcess.StartExpecting` takes a live
process's first line by that rule (one retry under `ProcessObserver.RetryGate`, a second miss the non-observation naming both
attempts), and every live non-observation now names the process's processor time and the host's load. Policy test:
`LiveProcessTests.AStartWhoseFirstLineDoesNotCome_IsRetriedOnce_AndASecondMissIsTheNonObservation`, over planted attempts.

**Rows:** none; both notes are process-only (`closes_rows: []` with the reason). **Tests:** the gate's 11 self-test files
GREEN, train lane and train GREEN, `process_job.py --self-test` GREEN, `script_layering.py --check` PASS; Unit targeted 89/89,
Conformance targeted 29/29, RepoDrift targeted 11/11.

**The review of train 20261130T054705Z, answered.** R1-1: the first landing let `on_hung` CLEAR every member whose changed files
missed the hang's stack `paths` and hold the lane an hour as a "main defect". A stack sample shows only the frames on a test
thread, never the code that made the wait: a compiler change that emits a program blocking in the runtime shows
`src/WiseOwl.Cobol.Runtime/` and the test assembly, so the guilty member was cleared and the same train re-gated, and hung, every
hour. Merging main also broke that arm outright: `train.Ready` lost its `files` (PB6517), so `reaching` raised AttributeError
(cases 077-078 red after the merge). The rule now: paths are evidence, never a clearance; a hang is bisected from an
unconfirmed start (`train.bisect_next`'s `confirmed`). The same rule closes the PB6487 addendum of 2026-11-29: a member the
search left by ELIMINATION is gated alone before it is named, and GREEN there ends NOT REPRODUCED, naming nobody (a five-member
train's flake had been blamed on a notes-only branch). Witnesses: `test_train.py` case 030 (the extra gate exactly when
elimination named the member, the not-reproduced end, the unconfirmed train of one), `test_train_lane.py` cases 076-079.
R1-2: the shared read was written five times (the compiler's, `FileHarness`, `FaultHostMedium`, `KeyedFenceBoundaryTests`,
`SequentialCommitControlTests`); `CompilationInputs.ReadShared` is public and the only one. The merge also left
`CompilationInputsSharedReadTests` without the `Frontend.Pipeline` namespace main moved `CompilationInputs` to (a build error).

