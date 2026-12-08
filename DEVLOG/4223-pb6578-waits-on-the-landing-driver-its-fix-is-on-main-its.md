## Entry 4223 — 2026-12-01 02:48 PST — PB6578 waits on the landing driver: its fix is on main, its close is PB6580's

Wave 20262241 group A was the fourth dispatch of PB6578 (review findings wait hours for a wave to plan their finisher).
The re-probe found nothing to fix. The lane-started findings finisher landed with pull request #2236 (2026-12-01 07:12
UTC), and its self-tests are green on this tree: the review lane self-test, land_lane test_tick (cases 005b, 005c),
plan_wave test_planner (case 234), and the landing driver's seven cases (merged from train-20261201T081124Z, PB6580's
first mechanism, which now runs the review lane every 30 s while a path is in flight).

The note's remaining `Done:` item is a measurement: DONE -> review clean p90 under 60 minutes over a day of landings.
`landing_measure.py summary --since 2026-12-01T07:12:48Z` has no landings yet. The 2026-11-30 addendum hands the close
to PB6580, but only in prose, so the planner kept dispatching the note as ready work. The change records that
dependency as `blocked_by: ["PB6580"]`, and `work.py next --cluster PB6561` now prints PB6578 `waiting on PB6580`. The
addendum `kb/Work/PB6578/2026-12-01-landed-waits-on-the-driver.md` carries the evidence. No code changed.

Sweep: two other open notes (PB2045, PB3160) also wait on evidence after landing. Each has its own reading and
neither names a blocker it waits on, so neither changed.

The train also carries one orchestrator fix found by its own gate. `Start-LaneTick` and `Start-ReviewTick` in
`orchestrate.ps1` now finish the previous tick and then read STOP themselves. `Step-Lane` runs the landing driver's
`ensure` (a Python start) between `Wait-Until`'s STOP check and the tick start, so a tick that wrote STOP inside that
window was followed by one more tick (gate 000004-20261201T093943Z: `test_orchestrate_lane.ps1` 'backoff' counted 9 ticks
where it wants 8). The train's own answer to PB6580 review R1-1 (the driver bound to its supervisor) was dropped at the
merge with main. Main had already landed a fuller fix for the same finding (a745699e69: the binding takes the lock's
`pid` and `started_at`, `ensure` reads the holder itself, and it also answers R1-2 and R1-3). Two mechanisms for one job
would be a defect.

