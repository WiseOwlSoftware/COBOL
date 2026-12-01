# PB6578 - the mechanism is on main; the note waits on PB6580 (2026-12-01, wave 20262241 A)

**Re-probe (on main ad86cf43a7 plus train-20261201T081124Z).** The findings finisher rule landed with pull request #2236
(merged 2026-12-01 07:12 UTC; commits 3956670954, 31c7a38572, 505981f757, 800fccdb24 are ancestors of origin/main). Its
self-tests are green on this tree: `review_lane.py --self-test` `=== REVIEW LANE SELF-TEST: GREEN ===`; land_lane
`test_tick.py` (cases 005b, 005c) and plan_wave `test_planner.py` (case 234) each `=== SELF-TESTS: GREEN — 1 ran ...`;
`landing_driver/test_landing_driver.py` `=== SELF-TESTS: GREEN — 1 ran ...`. The landing driver (PB6580, first
mechanism) now runs `review_lane.py tick` every 30 s while a path is in flight, so a FINDINGS verdict gets its finisher
within one driver cycle.

**What is left is not code.** The `Done:` measure (DONE -> review clean p90 under 60 minutes over a day of landings) has
no data yet: `landing_measure.py summary --since 2026-12-01T07:12:48Z` prints `UNMEASURED (no pull request has landed
yet)`. The 2026-11-30 addendum already hands the closing to PB6580 ("PB6580 ... flips this note landed"), and PB6580's
`Done` says so too. That hand-off lived only in prose, so the planner kept planning this note as open, ready work: wave
20262241 is its fourth dispatch, and this one found nothing to change.

**Register change.** `blocked_by: ["PB6580"]`, so `work.py` reads the note as waiting on PB6580 and the planner stops
dispatching it on its own. PB6580's landing reads the measure, quotes `landing_measure.py summary` in an addendum here, and
flips this note `landed`.
