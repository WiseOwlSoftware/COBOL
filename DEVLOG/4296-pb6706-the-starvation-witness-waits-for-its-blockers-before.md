## Entry 4296 — 2026-12-02 19:36 PST — PB6706: the starvation witness waits for its blockers before disposing their event

Train 20261203T021901Z's RepoDrift test host crashed with an `ObjectDisposedException` thrown on a pool thread at
`ManualResetEventSlim.Wait()`. The cause was PB6706's own witness,
`StreamPumpDriftTests.AChildWritingMoreThanAPipeHolds_IsReadToItsEnd_WhileThePoolIsStarved`. It queues 3,000 pool blockers on
one event, sets the event, and disposes it when the method returns. A blocker that started after that return waited on the
disposed event, and an exception on a pool thread ends the test host.

Each blocker now also signals a `CountdownEvent`, and the test waits until all of them have run before it disposes either
event. That also leaves the pool unstarved for the next test. The sweep for siblings (`QueueUserWorkItem` in `tests/`) found
one other work item, which already catches everything it throws. The note is kb/Work PB6706, addendum
2026-12-03-witness-blockers-outlive-their-event. The train's bisection had blamed `worktree-wf_0054a8b7-11a-1`, which did
nothing wrong.

