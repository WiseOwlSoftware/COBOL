## Entry 4297 — 2026-12-02 19:54 PST — PB6707: a fixed 5 s kill-wait makes the observer's timeout witness flaky on a loaded host

Wave 20262274 group a (PB2622) saw `Observe_ReportsATimeoutWithoutThrowing` report `SurvivedKill` with no regression: `ProcessObserver.ReportKilled` waits a fixed `KillWaitMs` of 5,000 ms for a killed process to exit, and on a loaded WSL host a killed `sleep infinity` can outlive that. Filed as `kb/Work/PB6707.md` (MINOR, area tests, open). It shares PB4388's survivor wait and is distinct from PB6641's untested kill-path record. No code changed.

