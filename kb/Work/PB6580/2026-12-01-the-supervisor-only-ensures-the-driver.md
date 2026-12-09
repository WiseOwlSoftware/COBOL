# PB6580 - the driver is the one runner of the lanes; per-path records; the step measure in landing_measure (2026-12-01, wave 20262245 A)

Third mechanism of the note (after 2026-12-01-driver-first-mechanism and 2026-12-01-driver-bound-to-supervisor).

- **The supervisor ticks no lane.** `orchestrate.ps1` `Step-Lane` only starts `landing_driver.py ensure`, in the
  background (`Start-DriverCall` through `Start-PyBackground`) as each unit starts and every `-LandLaneSeconds`; the
  supervisor's own `land_lane.py tick` and `review_lane.py tick` (the "slow backstop") and `Wait-LaneTick` are gone. Found
  in the re-read: the first mechanism's `Ensure-LandingDriver` ran SYNCHRONOUSLY (`Invoke-Py`) on every pass of the
  unit's event loop, a python start per pass, against kb/Work PB2590's "never on the event loop"; it now runs once per
  period, in the background. `-ReviewAgents 0` passes `--max-agents 0`, which gives the driver no review step.
- **The supervisor's git work shares no ref with the driver's ticks.** The driver's `land` step fetches the shared
  `refs/remotes/origin/main` at any moment a path is in flight, so the old `Wait-LaneTick` (which only waited on the
  supervisor's OWN tick) no longer kept the ledger check off a concurrent survey fetch (kb/Work PB4046: "cannot lock
  ref"). `ledger_state.refresh` now fetches into a ref only it writes, `refs/ledger-state/<ref>` (`--refmap=`,
  `--no-write-fetch-head`), as `adopt_main` already did, and a failed fetch reads that ref's last fetch (said); `test_orchestrate_adopt.ps1` case 6 holds that a run which adopts
  and checks the ledger leaves the shared ref where it was and fills both own refs.
- **Per-path records.** `landing_driver.paths` reads each lane's own per-path record (train `cycle.json`, a running
  landing attempt, a running review lane agent, a queue watch not ended, a FINDINGS or CONFLICT finisher due by the review
  lane's own `plan_findings`/`conflict_cause`/`plan_conflict`, a PATH_STATES survey row) into one `PathStep` per path
  (path, step, head, why). `run.json` carries them after every cycle; `status` prints them. DESIGN 4.9.2 records why the
  driver stays one per coordination directory rather than one process per path (shared gate slots, one train cycle, one
  agent cap; the lanes' records already are the per-path run records). Found: a FINDINGS branch reads DECISION and a
  CONFLICT stop STOPPED, neither a PATH_STATES state, so `in_flight` could read a due finisher as nothing in flight.
- **The measure.** The step records' writer, reader and gap rule moved to `landing_measure.py` (`record_step`,
  `read_steps`, `step_gaps`, `driver_summary`, verb `gaps`); `summary` prints them (land_lane imports landing_measure, so
  the measure cannot import the driver; the driver imports it). `landing_driver.py gaps` is gone.
- **Docs.** DESIGN 4.9 (what runs), 4.9.1, 4.9.2 (rewritten), 4.10 and 17.6; the docstrings of `land_lane.py`,
  `review_lane.py` and `train_lane.py` say what each still owns; MANDATORY-PRACTICES O11 and `units/enqueue.md`.

**Still open (so PB6580 and PB6578 stay open).** The rolling wave still reviews a DONE branch in-wave
(`wf_rolling_wave.js` `reviewed`, `review_fix_rounds`; the same-file successor merges the REVIEWED head through
`predecessorEnd`), so the hand-off to the driver changes the successor's contract and the review lane's report grace and
wave lease (`review_lane.REPORT_GRACE_MIN`, `prune_worktrees.findings_answerer` WAVE); that is its own mechanism. And the
decision's `Done when` (a day of landings, DONE -> main p90 under 45 min, `landing_measure.py summary`) is read only after
this lands.

**Sites:** `scripts/orchestrator/orchestrate.ps1` (`Start-DriverCall`, `Complete-DriverCall`, `Step-Lane`, `Wait-Until`, the adoption and ledger-check sites, header and parameter comments), `scripts/orchestrator/landing_driver.py` (`PathStep`, `STEP_OF`, `paths`, `in_flight` (removed: `paths` replaces it), `cycle_steps`, `cycle`, `drive`, `write_run`, `status`, `main`, `STEP_NAMES`, `DRIVER_DIR`), `scripts/orchestrator/landing_measure.py` (`DRIVER_DIR`, `DRIVER_STEPS`, `DRIVER_STEP_NAMES`, `GAP_MIN`, `record_step`, `read_steps`, `step_gaps`, `driver_summary`, `parser`, `main`, `ARMS`, `_self_test`), `scripts/orchestrator/ledger_state.py` (`fetch_ref`, `refresh`, `state`, module doc), `scripts/orchestrator/test_ledger_state.py` (whole: a script self-test, the own-ref arm added), `scripts/orchestrator/test_orchestrate_ledger.ps1` (whole: the lost-fetch case holds the own ref's lock and the stale line names the own ref), `scripts/orchestrator/testdata/fake-python.ps1` (whole: the fake records `ensure`, its lane-tick and timeline arms removed), `scripts/orchestrator/test_orchestrate_lane.ps1` (whole: every case now counts `ensure` calls), `scripts/orchestrator/test_orchestrate_adopt.ps1` (whole: case 6 rewritten, the shared ref left alone), `scripts/orchestrator/landing_rules.py` (`self_test`, module doc), `scripts/self_test_arms.py` (`WIRING`, `DECLARED` landing_measure), `scripts/orchestrator/land_lane.py` (`SURVEY_MAX_AGE_MIN`, module doc), `scripts/orchestrator/review_lane.py` (whole: its module doc says what the lane still owns; no code changes), `scripts/orchestrator/train_lane.py` (`RUN_SLACK_S`, module doc), `scripts/orchestrator/units/enqueue.md`, `.claude/skills/workstream/templates/MANDATORY-PRACTICES.md` (O11), `docs/rearchitecture/DESIGN-orchestrator-loop.md` (§4.9, §4.9.1, §4.9.2, §4.10, §17.6, the coordination table, the parameters), `scripts/selftests/orchestrator/landing_driver/test_landing_driver.py` (`case_060_the_cycle_s_steps_are_the_measure_s_steps_in_its_order`, `case_070_the_supervisor_starts_the_driver_and_the_cycle_is_the_lanes_own_ticks`, `case_100_a_branch_only_the_operator_can_move_is_no_path_in_flight`, `case_110_every_path_in_flight_is_named_once_with_the_step_that_moves_it_next`, `case_120_findings_and_conflict_finishers_due_are_paths_in_flight_by_the_review_lane_s_own_rule`, `case_130_minus_review_agents_0_gives_the_driver_no_review_step`, `case_140_a_released_train_is_reviewed_in_the_same_cycle_and_a_clean_review_landed_in_the_next`, `case_150_a_lane_record_the_reader_cannot_read_is_said_and_read_as_a_path_in_flight`, `_findings`), `scripts/selftests/orchestrator/train_lane/test_train_lane.py` (`case_120_drift_every_command_a_loop_refusal_names_is_started_by_the_loop`)
