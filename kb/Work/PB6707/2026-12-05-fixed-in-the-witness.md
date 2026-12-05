# PB6707 - fixed in the witness, 2026-12-05 (branch notes-pb6769-plan-landed-note)

**Recurrence.** The finisher's fix gate of `notes-pb6769-plan-landed-note` (run `000002-20261205T072648Z`, a host 88-96 %
busy) went RED on `Observe_ReportsATimeoutWithoutThrowing` alone: `Expected: TimedOut / Actual: SurvivedKill`. The branch
touched no C# and no `tests/_shared` file.

**Root.** The observer is right: PB4388 made a kill a request whose exit is read, and an exit not seen within
`KillWaitMs` is `SurvivedKill`, carrying the process so the retry waits up to `SurvivorWaitMs` for it. Its three arms are
pinned by in-process stand-ins whose exit the test chooses. The one test that kills a REAL child asserted the first arm,
so the host's scheduling, not the observer's logic, decided its verdict: a fixed wall-clock bound in an assertion.

**Fix.** The real-child witness asserts what holds whatever the load: the outcome is one of the two killed outcomes; a
`TimedOut` carries no survivor; a `SurvivedKill`'s process exits within the wait the retry itself gives it
(`SurvivorWaitMs`), so the kill did end the child; the stdout stays empty. Removing the observer's bound instead would let
a child that never dies hang the test host, which PB4388's survivor arm exists to name.
`ProcessObservationDriftTests`: 38 of 38 pass.
