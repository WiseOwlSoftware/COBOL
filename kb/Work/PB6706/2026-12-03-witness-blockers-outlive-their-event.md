# PB6706 addendum (2026-12-03, operator): the starvation witness disposed its event while blockers were still queued

Train 20261203T021901Z (member `worktree-wf_0054a8b7-11a-1` alone) ended with RepoDrift RED, `RepoDrift 272/273 ran`: the test
host crashed with

    Unhandled exception. System.ObjectDisposedException: Cannot access a disposed object.
    Object name: 'System.Threading.ManualResetEventSlim'.
       at System.Threading.ManualResetEventSlim.Wait()
       at ...StreamPumpDriftTests...AChildWritingMoreThanAPipeHolds_IsReadToItsEnd_WhileThePoolIsStarved>b__0(Object _)
       at System.Threading.ThreadPoolWorkQueue.Dispatch()

The defect is in this note's own witness. `AChildWritingMoreThanAPipeHolds_IsReadToItsEnd_WhileThePoolIsStarved` queues 3,000
pool blockers that each wait on `release`. Its `finally` set `release`, and `using var` disposed it when the method returned.
A blocker that the pool had not started yet started later, called `Wait()` on the disposed event, and threw on a pool thread,
which ends the process. Whether a blocker is still queued at the return depends on how fast the pool drains, which is why
the witness passed in PB6706's own gates and in train 20261203T001030Z.

The fix: every blocker also signals a `CountdownEvent`, and the `finally` sets `release` and then waits until all 3,000 have
signalled. Both events therefore outlive the last blocker, and the pool is no longer starved for whatever test runs next.

Sibling sweep: `git grep -n "QueueUserWorkItem" tests` finds one other work item. `GrammarDiagramGeneratorDriftTests`'
`TakeWhenShared` catches every exception into the verdict and checks `_stopped` under its lock, so it cannot throw on a
pool thread.

The train's bisection named `worktree-wf_0054a8b7-11a-1`, which did nothing wrong.
