## Entry 4221 — 2026-12-01 02:36 PST — PB6580: the landing driver is the one runner of the lanes; per-path records; the step measure in landing_measure

Wave 20262245, group A. The third mechanism of kb/Work PB6580 (the owner's rule of PB6579: each path to main runs
sequentially, never waiting for another process to notice it).

**What the re-read showed.** The landing driver (landing_driver.py, two earlier landings) ran the landing and review lanes
every 30 s while a path was in flight, but the supervisor still ticked both lanes itself every `-LandLaneSeconds` as a
"backstop", so two mechanisms ran one job. Worse, `Ensure-LandingDriver` was a synchronous `Invoke-Py` on EVERY pass of the
unit's event loop (kb/Work PB2590 forbids it). And `Wait-LaneTick`, which kept the ledger check's fetch of the shared
`refs/remotes/origin/main` off the lane tick's fetch (kb/Work PB4046), waited only on the supervisor's own tick, never on
the driver's, which fetches the same ref every 30 s. A FINDINGS branch (survey state DECISION) and a CONFLICT stop
(STOPPED) were not "in flight" for the driver's cadence, though the review lane starts their finisher next.

**The fix.**
- The supervisor ticks no lane: `Step-Lane` starts `landing_driver.py ensure` in the background (`Start-DriverCall`), once
  per period; the driver is the lanes' one runner. `-ReviewAgents 0` gives the driver no review step.
- `ledger_state.py` fetches into its own ref (`refs/ledger-state/<ref>`), as `adopt_main.py` does, so neither of the
  supervisor's fetches shares a ref with a lane tick (a failed fetch reads its own ref's last fetch, said); `Wait-LaneTick`
  is gone. The gate audits caught `test_orchestrate_ledger.ps1` still holding the shared ref's lock; it now holds the own ref's.
- `landing_driver.paths`: one `PathStep` per path in flight (path, the step that moves it next, head, why), read from the
  lanes' own per-path records and the review lane's own finisher rules; `run.json` carries them, `status` prints them.
  DESIGN 4.9.2 records why the driver is one per coordination directory, not one per path.
- The step records' writer, reader and gap rule live in `landing_measure.py` (`record_step`, `read_steps`, `step_gaps`,
  `gaps`), and `landing_measure.py summary` prints the driver's steps and every wait above a minute between two steps of
  one cycle as a DEFECT.
- DESIGN-orchestrator-loop.md 4.9, 4.9.1, 4.9.2, 4.10 and 17.6, the lanes' docstrings, MANDATORY-PRACTICES O11 and
  `units/enqueue.md` describe the driver as the runner.

**Tests.** `test_landing_driver.py` gains cases 110 (every path named once with its step; run.json and status), 120
(FINDINGS and CONFLICT finishers due are in flight, one already run at the head is not), 130 (-ReviewAgents 0), 140 (GREEN
-> review in the same cycle, a running reviewer -> FAST_S, CLEAN -> the next land step), 150 (a lane record the reader
cannot read is said and read as in flight, the self-review's silent-failure find); landing_measure's self-test an arm
for the step measure; `test_ledger_state.py` the own-ref fetch; `test_orchestrate_lane.ps1` counts `ensure` calls;
`test_orchestrate_adopt.ps1` case 6 the shared ref left alone. The self-review also removed `in_flight` (dead once
`paths` replaced it) and a second read of the review lane's runs in `paths`.

Targeted runs: `=== SELF-TESTS: GREEN — 9 ran in 30s` (test_landing_driver, test_train_lane, landing_measure,
test_ledger_state, landing_rules, self_test_arms, review_lane, test_orchestrate_lane.ps1, test_orchestrate_adopt.ps1),
`=== SELF-TESTS: GREEN — 8 ran in 62s` (the land_lane cases, test_orchestrate_startup.ps1, test_orchestrate_stop.ps1),
`=== PRACTICES CHECK: GREEN`, `python scripts/semgrep/verify.py` PASS, `work.py check` all well-formed.

**Still open.** The rolling wave still reviews a DONE branch in-wave instead of handing it to the driver (its own
mechanism: the same-file successor's contract and the review lane's report grace change with it), and PB6579's
measured `Done when` waits for a day of landings, so PB6580 and PB6578 stay open.

