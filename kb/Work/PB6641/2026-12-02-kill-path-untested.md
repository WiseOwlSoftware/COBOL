# PB6641: the observer's kill-path wiring has no test (review lead R1-1 of w20262266a, 2026-12-02)

**Lead, severity low, not blocking.** Branch `pb6641-observer-records-killed-tail` (merged as merge ad617c82d6) wired the kill path of
`tests/_shared/ProcessObserver.cs#Observe`: `Drain` fills a `StringBuilder` per stream while the child runs, and on the budget
kill `HarnessLog.Record($"KILLED-TAIL  {CommandLine(psi)} :: {KilledTail(Snapshot(outText), Snapshot(errText))}")` runs before
`proc.Kill(entireProcessTree: true)` (ProcessObserver.cs lines 178-199 on origin/main a6c5791a1f).

**What is tested and what is not.** The only test the change added, in
`tests/WiseOwl.Cobol.Tests.Unit/ProcessObservationDriftTests.cs`, calls the pure formatter `ProcessObserver.KilledTail` on
strings (lines 117 and 123). `Observe_ReportsATimeoutWithoutThrowing` (line 79) kills a process that runs forever and asserts
`ProcessOutcome.TimedOut` and an empty `Stdout`; it never reads `HarnessLog`. Nothing drives `Drain`, `Snapshot` or the
`HarnessLog.Record` call, so a regression that left the buffers empty at the kill, dropped the record, or moved the record
after the kill would pass every test, and the evidence this note's fix depends on would vanish again without a red.

**What a test must assert.** Run a child that writes a known line to stdout and to stderr and then blocks, observe it with a
short budget, and read `HarnessLog.ReadAll()`: it holds one `KILLED-TAIL` record for that command line, and the record carries
both written lines and each stream's line count. The test must use a log path of its own (or compare the log's content before
and after), not rely on the shared log being empty.

The note stays open; its status does not change. This addendum only records the missing witness.
