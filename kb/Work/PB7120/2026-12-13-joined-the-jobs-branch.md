# PB7120 — the three items that waited for the jobs branch, joined

`2026-12-13-landed-from-main.md` left three items on the stacked branch `pb7120-refused-train-stays` because the files or
functions they speak of arrived with the jobs branch (`w20262486c-jobs`) or would have made the train
`train-20261213T083925Z` (pull request #2765) conflict. The jobs branch merged that train's head, so all three are true
on one tree now and land with it.

1. **The STOPPED and BOUNCED rows of `landing_states.STATES`** (`scripts/orchestrator/landing_states.py`) named the
   finisher-job owners the jobs branch was written against. They now name the owners on main: the review lane's
   REFUSAL and CONFLICT finishers with `review_lane.plan_stop`'s recovery, `train.park_released` for a released train's
   REFUSAL hold, `land_lane.bounce_stop` and the BOUNCE finisher, and a BOUNCE hold that parks nothing. The BOUNCED row's
   re-queue clause says what `land_lane.bounce_step` does: a `PIPELINE_CLASSES` red is re-queued once per landing and once
   per cause. The matching rows of section 7.4 of `docs/rearchitecture/DESIGN-landing-pipeline.md` already named the
   owners; their recovery column now names the finisher's recovery the same way. Every function a row names exists on
   the merged tree. Witness: `scripts/selftests/orchestrator/landing_states/test_landing_states.py`.
2. **`scripts/selftests/orchestrator/land_lane/test_refused_train.py`** regains each replay's last expectation and its
   docstring clause: with `landing_driver.mode` present, the driver in OBSERVE runs the observing landing tick alone
   (`landing_driver.cycle_steps` with `observe`), so no review step starts a finisher. Witness: the test itself, GREEN on
   the merged tree.
3. **The docstring of `train.path_offenders`** named a refusal at enqueue (`refuse`) as a caller; no such function
   exists. Its callers are `train.audit_offenders` (a train's audit pre-check) and the train lane's search, whose first
   step (`train_lane.path_offenders`) hands `train.locate` its `offenders`; the docstring says so. Witness:
   `scripts/selftests/orchestrator/train/test_train.py` (the `path_offenders` cases).
