# PB5970 addendum (2026-12-03): a PlatformAssumptionTests child printed nothing in 120 s, host 100 % busy

**Source:** gate run `TestResults/build-local/000002-20261203T051056Z` of worktree `train-20261203T043632Z` (review-findings
finisher, round 1), head `44a00174b1`; log `E:\COBOL-coord\scratch\findings-train-20261203T043632Z\gate1.log`.

- Unit `PlatformAssumptionTests.ConnectToTheKilledListenersSocketFileFails`: `HARNESS NON-OBSERVATION — no stdout line from
  'dotnet ' within 120000 ms`; the child had used 1.4 s of processor time, the host (32 logical processors) 100 % busy across
  the attempt (`LiveProcess.ReadLine`, `tests/_shared/LiveProcess.cs:194`, from `StartChild` at `PlatformAssumptionTests.cs:111`).
  The other 44,090 Unit cases passed.

**What this adds.** A second harness of the same class: `LiveProcess` waits on a child's first stdout line under the one
`WISEOWL_COBOL_RUN_TIMEOUT_MS` unit with no retry, where `ProcessObserver.ObserveWithRetry` retries. Nothing the branch changed
(goldens, a doc comment, register lines) reaches the test. Same gate: kb/Work/PB6641/2026-12-03-train-20261203t043632z-finisher.md.
