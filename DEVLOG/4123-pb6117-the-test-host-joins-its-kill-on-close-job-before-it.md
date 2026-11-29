## Entry 4123 — 2026-11-28 19:49 PST — PB6117: the test host joins its kill-on-close job before it starts a child

**The flake.** `ArchReviewFleetDriftTests.TheWorkflow_DryRunDrivesEveryArm` went red in five gates with `AssignProcessToJobObject failed for process N`, thrown by `KillOnCloseJob.Assign` from `ProcessObserver.Observe`. The message dropped the Win32 error, so nobody could classify the red.

**Re-probe.** The failing test is the only one that starts `node`, and its script spawns `python --version` in its first statement. A probe started 40 children, 8 at a time, in an outer kill-on-close job like `gate_slot.py`'s, and held the post-start assignment back by up to 100 ms:

- node that spawns a child: 25 of 40 refused, each with `Win32 error 5 (Access is denied.)` while the child was alive;
- with no delay: no refusals;
- node that spawns nothing, or python that spawns a child: no refusals;
- the host joining its job first and then starting the children: all 40 in the job.

The cause is ERROR_ACCESS_DENIED from the window between `Process.Start` and the binding. Once node has spawned (libuv puts that child in a job of node's own), Windows will not move the node process into another job that already holds processes and is outside its hierarchy. A loaded host lost that race. The PB5057 comment's claim that no child could act before its binding was wrong.

**Fix.** `HostBoundChildren.BindHost()` puts the host itself in its kill-on-close job, once, and `ProcessObserver.Observe` and `LiveProcess.Start` call it before `Process.Start`. Every child, and every descendant of a child, is now born in the job, so no window is left. A host already in a job (the gate slot's) nests the new job inside it. Every job call's exception now carries `Win32 error N (<system text>)`. `KillOnCloseJob.Assign(Process)` stays only for the drift test's stand-in child. `DESIGN-test-build-ci.md` §3.10 now describes the binding.

**Tests.** The PB5057 kill test is kept. `TheHost_IsInItsJobBeforeItStartsAChild` is false on every run under the old shape. `AChildThatJoinsAJobOfItsOwnFirst_IsStillInTheHostsJob` uses a python child that joins its own job and reports on stdout; the test acts only after that message, with no clock. The child is still in the host's job, and a job that already holds a process refuses the child with error 5, as the gates' job did. Targeted runs, each repeated three times, were green: the Unit ProcessObservation and LiveProcess tests, the RepoDrift ArchReviewFleet and ProcessObservation drift tests, and the Conformance MessagingProcessTests (25/25).

**Rows.** None. This is a process-only test-infrastructure defect: `closes_rows: []`.

