## The drift stage's wall time is on the health line; nothing of sections 5.1 and 5.2 is left

Built on branch `pb7078-lane-stamp` per DESIGN-landing-pipeline.md sections 5.1 and 10, beside the lane's stamp
(`2026-12-13-the-train-lane-stamps-every-unstamped-ready-report.md`).

**What was missing.** Section 5.1 has `lane_health` print the drift stage's median wall time, ⛔ past 6 minutes, and
section 10's threshold table has the row. No record held the figure. The stage runs in the preflight's own hosts, beside
the declared classes, so the record's `preflight_s` is the wall time of both, and its `preflight.classes` merges the two
lists: a reader could tell a gate that ran the stage from one that did not only by applying the stage's rule a second
time. The train lane's `gate-read` carried no stage time at all.

**What is built.**
- **The gate writes it, one writer.** `gate_legs.Legs.preflight` records `timings.drift_stage_s` beside `preflight_s`
  and `exclusive_s`: the stage's hosts start together, so it is the finish of the last of them. It is written only when
  the stage ran and its hosts were not stopped by a red audit, so a gate that ran no stage is never read as a fast one.
- **The lane carries it.** `train_lane.gate_checks`, the `gate-read` event's evidence, holds the record's
  `drift_stage_s`, and `read_gate` journals it (null for a gate that ran no stage). The train's worktree and its run
  store are pruned after the train, and the journal is not, so the journal is what a 7-day window can read.
- **The line.** `lane_health.drift_stage` takes the median over each account's window of the gates that recorded the
  stage. The line prints `drift stage median <m> min (<n> gate(s))`. Past `drift_stage_min` (6, in `model_rules.json`
  `lane_health`) it prints ⛔ with the gates past it, the slowest first, at most five and a count of the rest. A window
  whose gates recorded no stage prints `drift stage UNMEASURED (none of the window's <n> gate(s) recorded the stage)`,
  and one with no gate `(no gate in the window)`. `--json` carries the figure as `drift_stage`.
- `lane_measure` needs nothing: section 1's tables hold no drift stage figure.

**Sites.** `scripts/gate_legs.py` (`Legs.preflight`), `scripts/orchestrator/train_lane.py` (`Effects`, `read_gate`,
`gate_checks`, `gate_outcome`), `scripts/orchestrator/lane_health.py` (`DRIFT_NAMED`, `DriftStage`, `drift_stage`,
`lines`, `main`), `scripts/orchestrator/model_rules.json` (`lane_health.drift_stage_min`),
`docs/rearchitecture/DESIGN-landing-pipeline.md` (sections 5.1 and 10), `docs/rearchitecture/DESIGN-test-build-ci.md`
(the preflight's record).

**Witnesses.** Each fails on the code before it:
- `scripts/selftests/gate/test_preflight.py` `case_01c_the_record_holds_the_drift_stage_s_wall_time_only_when_the_stage_ran`:
  a red and a green stage each record their seconds, within the preflight's; a preflight of declared classes only
  records none.
- `scripts/selftests/orchestrator/train_lane/test_train_lane.py`
  `case_055_the_gate_read_carries_the_drift_stage_s_wall_time_from_the_gate_record`: the gate-read carries 248.4 from a
  record that holds it, and null from one that does not.
- `scripts/selftests/orchestrator/lane_health/test_lane_health.py`
  `case_028_the_drift_stage_s_median_wall_time_is_a_figure_and_a_stop_past_six_minutes`: gates built from records on
  both sides of the threshold. A median of 5.0 minutes is a plain figure; one of 6.7 is ⛔ naming the two gates past 6
  minutes, the slowest first; a gate older than the window is not counted; gates that recorded no stage, and a window
  with no gate, print UNMEASURED with the reason.

**Left of sections 5.1 and 5.2: nothing.** The drift stage, its exclusions, the exclusive stage's assemblies, the one
function and its audit, `preflight.py` and the stage's wall time (5.1) are built, and so are the one predicate, the
lane's stamp, where a stamp runs, and the survey and health readings (5.2). The note is `landed` with this branch. The
design's status table (section 0) is the planner's to update at the landing.
