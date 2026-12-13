## The drift stage and the stamp are built; `Report.ready` requiring the stamp waits for the lane's stamp

Built on branch `w20262477c-pins` (wave 20262477 group C), per DESIGN-landing-pipeline.md sections 5.1 and 5.2:

- **The drift stage, by rule.** `buildgraph.Graph.drift_stage` (one function) takes every listed class whose name, less a
  partition suffix, ends `DriftTests` or `RatchetTests`, and the classes `build_targets.json` adds under
  `preflight.drift_stage` (`RepositoryRoundTripCorpusTests`); only `DRIFT_STAGE_EXCLUDED` (AnalyzerBuildsOnceDriftTests,
  the build-spawning class kb/Work PB6641 and PB7075 own) is left, by name with why. The BUILD TARGETS audit
  (`drift_stage_findings`) holds each addition to a class declared in its target's sources and not in the stage by name.
- **In the gate.** `Legs.preflight` joins the listings the gate already started after the build and runs each assembly's
  stage classes in its preflight host beside the declared ones: a red ends the gate RED before the population; a green
  leaves the population less those classes (the population check reads both trx files, as before). A listing that fails
  is `NOT RUN [population]`.
- **In `preflight.py`.** The governed query (`governed`, `source_placer`, `GOVERNED_*`) is gone: the stage is its
  superset, read from each built assembly's listing, so an unmeasured class runs and a census no file names is picked.
- **The stamp.** `scripts/orchestrator/ready.py stamp <report>` runs `gate.py --audits-only` and `preflight.py` in the
  report's worktree at a clean head that is the report's HEAD and writes `**ready-check:** `<head>` · audits GREEN ·
  preflight GREEN (<n> classes)` under the status line; a red, a died run, a dirty tree, another head, a non-READY report
  or a tree that moved during the checks writes nothing. `reports.READY_CHECK` and `Report.stamped` read it. The
  implementer's step 8, the dispatch template and the report template say to run it last.

**Left, and why.** `Report.ready` does not yet require `stamped`: every READY report written before the stamp existed
(and every implementer who does not run it) would sit outside every train with nothing to stamp it, so the requirement
lands in the same change as the train lane's `ensure_stamp` (start `ready.py stamp` detached in a gate slot under the
worktree lease, journal `stamping`, read it back; a red stamp turns the report SPLIT; a dead one is retried once, then
PARKED). That change is in `train_lane.py` and `train.py`, which wave 20262477 group A is rewriting; it is left to it or
to the next landing after it, so the two do not collide.

**Acceptance.** Read from `lane_measure.py` (PB7082) after the landing: drift-class reds after the population, 23 gates
(11.3 h) before (train-measure SUMMARY.md) to 0 but the excluded class; the stage's median wall time under 6 minutes
(`lane_health`). READY reports with no stamp reaching a train, 0, measured once `Report.ready` requires the stamp.
