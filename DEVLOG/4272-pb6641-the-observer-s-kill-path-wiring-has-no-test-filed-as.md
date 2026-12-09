## Entry 4272 — 2026-12-02 04:52 PST — PB6641: the observer's kill-path wiring has no test; filed as an addendum

The review of branch `pb6641-observer-records-killed-tail` (PR #2291) left one low lead: the live `Drain` into buffers and the `KILLED-TAIL` record written before the kill in `ProcessObserver.Observe` are not tested. The change's only new test exercises the pure formatter `KilledTail`, and `Observe_ReportsATimeoutWithoutThrowing` never reads `HarnessLog`. The lead is filed as `kb/Work/PB6641/2026-12-02-kill-path-untested.md`, which states what a test must assert (a killed child's record appears in the log with its written lines and line counts). PB6641 stays open and its status is unchanged.

