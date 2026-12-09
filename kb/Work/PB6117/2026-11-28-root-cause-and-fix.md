**2026-11-28, root cause and fix (operator dispatch op-PB6117).** A fifth sighting (train 20261129T021542Z, RepoDrift run 000001, process 47840) was the same test and the same throw.

**Cause, reproduced.** Every sighting is the one test that starts `node`, and `scripts/arch/test_wf_r2_review.mjs` spawns `python --version` in its first statement.
A probe (40 children, 8 at a time, the host in an outer kill-on-close job as under `gate_slot.py`, the assignment held back 0 to 100 ms after `Process.Start`) gave:

- node that spawns a child, delay up to 100 ms: 25 refusals in 40, every one `Win32 error 5 (Access is denied.)` with the child alive;
- the same with no delay: 40 of 40 assigned;
- node that spawns nothing, delay up to 100 ms: 40 of 40 assigned;
- python that spawns a child, delay up to 100 ms: 40 of 40 assigned;
- the host joining its job FIRST, then starting the node children, delay up to 100 ms: 40 of 40 in the host's job.

So the cause is the first candidate in the note, ERROR_ACCESS_DENIED, reached through the third, the window between `Start` and `Bind`. Once node has spawned its first child (libuv puts it in a kill-on-close job of its own), Windows refuses to assign the node process to another job that already holds processes and is not in its job hierarchy. On a loaded gate host the starting thread was descheduled long enough for node to boot and spawn. The child was not exiting.

**Fix.** The host joins its kill-on-close job before the instruments start their first child (`HostBoundChildren.BindHost`, called before `Process.Start` in `ProcessObserver.Observe` and `LiveProcess.Start`). A child is born in the job, so no window is left. A host already in a job nests the new job inside it (Windows 8 and later). Every job call's exception now carries `Win32 error N (<system text>)`. The PB5057 kill drift test is kept. Two new facts: `TheHost_IsInItsJobBeforeItStartsAChild` is false under the old shape on every run. `AChildThatJoinsAJobOfItsOwnFirst_IsStillInTheHostsJob` replays the race's end state in order of a stdout message, with no clock: a job that already holds a process refuses the child with error 5.
