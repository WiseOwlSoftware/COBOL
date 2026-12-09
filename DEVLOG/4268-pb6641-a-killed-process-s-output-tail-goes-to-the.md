## Entry 4268 — 2026-12-02 03:57 PST — PB6641: a killed process's output tail goes to the observation log

`AnalyzerBuildsOnceDriftTests` has been a harness non-observation in a gate on a busy host three days running: a Release
build of the runtime killed at 360 s twice with about 10 s of its own processor time. No occurrence left a cause, because
`ProcessObserver.Observe` discarded what a killed process had written. It now drains both streams into buffers the timeout
reads while the child runs, and appends one `KILLED-TAIL` record per kill to the observation log: the last 40 non-blank
lines of each stream, with each stream's line count. Nothing is returned to the caller, as before. The next occurrence's
detailed build log names the target the build stood in. A probe also refuted one hypothesis: a build started from a
BelowNormal process runs its MSBuild nodes, `csc` and `crossgen2` at BelowNormal too. DESIGN-test-build-ci §3.10 records the
record; kb/Work PB6641 stays open.

