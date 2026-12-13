# PB7080 Part A: the review's findings F1 to F11 fixed at their roots; Part B left

**Built** on branch `pb7080-decision-owners`, on top of `w20262486c-jobs`. The rules are written into
`docs/rearchitecture/DESIGN-landing-pipeline.md` sections 7.4, 7.5, 8.1, 8.2 and 8.3.

- **The refusals.** A refusal at enqueue turns no member back: the refused train stays a train, STOPPED, for the
  refusal finisher. `reports.TURN_BACKS` holds the lanes' four turn-backs: a merge conflict, a gate RED, the audits
  RED, and a parked train's own commits. `landing_states.STATES` and the design's table agree with it.
- **F1.** A branch whose newest finisher job ended BLOCKED or PARKED is closed for nobody (`jobs.ended_short`). The jobs
  step skips it (`jobs.subjects`), and the survey reads it parked (`Row.ended` keeps `lane_closes` false). The job a
  close answers is `jobs.answered`, and its prose alone is written. Case: `test_decide.py` `case_060`, a FINISH that
  pushed past the head and ended BLOCKED; its CONTROL closes the same FINISH when it returns DONE, with that job's prose.
- **F3.** A branch whose hold was recorded while it was unheld cannot win (`landing_states.holds`' `cannot_win`).
  Case: `test_held.py` `case_080`, three surveys that before this fix left two branches each holding the other.
- **F4.** Not built here: PB7127 fixes it from main. No case of this branch depends on that fix: `test_turn_back.py`
  plants what the survey computes and checks `train.ready_branches`, not the survey's READY.
- **F5.** A RED gate at the lane's close registers a `red-gate` finisher job with its command and the lane's record
  of the red gate (`jobs.RealClose.finisher`). The review lane starts a registered, never-started job once
  `DUE_GRACE_S` has passed (`jobs.due`, `review_lane.due_starts`). If the gate is still RED after the job returns DONE,
  or `RED_GATE_MAX` such jobs are open, the branch is parked. Case: `test_jobs.py` `case_110`.
- **F6.** A row that a live job holds (`Row.job`) is unheld in both hold arms, and the lane keeps its hold record.
  Case: `test_held.py` `case_070`.
- **F7.** The queue watch re-queues no branch that the survey reads HELD. Case: `test_queue_watch.py` `case_024`.
- **F8.** A TURNED BACK row with no worktree is DECISION, and the survey says why. A `decide` job's DONE that names no
  worktree holds nothing. `jobs.subjects` names a subject it cannot close. Cases: `test_turn_back.py` `case_050`,
  `test_decide.py` `case_070`.
- **F9.** `TURN_BACK_MAX` = 3: a report with three turn-backs and no landing between them is parked. Case:
  `test_turn_back.py` `case_080`.
- **F11.** `reports.read_text` is the one reader of a report's text. A report that is missing its heading is named,
  never raised into the tick. Case: `test_turn_back.py` `case_100`.
- **F2, F10.** These are Part B's, and this branch does not change them. The jobs head this branch merges
  (`f98ea1e0b0`, through `pb7081-observe-train`) answers F10's close: `jobs.RealClose.live` waits for a review-lane
  run of the subject that has not ended (`RealClose.review_run`, `test_jobs.py` `case_065`), beside this branch's
  wait for a job with no result.
- **The left items.**
  - `units/enqueue.md` step 4 starts the finisher of a landing stop as a job (role `stop`).
  - The mailbox text that `orchestrate.ps1` sends for a held row names `jobs.py decide`.
  - The shelved train branch is SHELVED (PB7117), and a parked train's own commits go to its members first (PB7131).

**Witness.** Each replay fails, on the code before this branch, on a behaviour check before any missing name.

**Left (Part B).** The review lane's runs become jobs under the worktree lease. This covers F2 (the finisher's
result and its judge) and F10 (the close's wait on the lane's run records, `RealClose.review_run`, which the runs as
jobs replace), together with `finisher_prompt` and `findings_prompt`. The lane's conflict, refusal, findings and bounce finishers then become jobs as well.
