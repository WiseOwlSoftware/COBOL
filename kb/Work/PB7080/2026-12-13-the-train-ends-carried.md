# PB7080: the train of the jobs lane ends carried by the second integration

Train `train-20261213T182238Z` carried one member, `w20262486c-jobs` (the jobs lane). Its review ended FINDINGS with
three findings: R1-1, a GREEN gate record of an ancestor read as GREEN at the tip; R1-2, a RED gate at the lane's close
registered a finisher job that nothing started; R1-3, the design's W9 row said more was built than was.

Two answers to the three findings were written:
- The review lane's findings finisher, run 000849, on the train's branch from 19:04:09Z to 19:26:44Z. It returned DONE
  at `fafc3593a6` with a GREEN gate, in commits `50b94621a0`, `650f861991` and `fafc3593a6`.
- The branch `pb7080-jobs-findings`, which the first integration carried and pull request 2770 landed
  (`kb/Work/PB7080/2026-12-13-jobs-findings.md`).

Two answers to one finding cannot both stand. The landed answer stands: it reached main first, and the review lane's
runs as jobs (`pb7080-review-jobs`) and the job runner's lease (`pb7079-job-lease`) are built on it. The integration
branch `acct1-pipeline-all` takes the train's head as a parent of a merge that changes no file but this note. The
survey then reads the train as carried (`prune_worktrees.contained`), so no lane reviews or lands the second answer;
once the integration is on main, the train's tip is on main and the lanes prune it.

| Finding | The train's answer | The standing answer |
|---|---|---|
| R1-1 | `green_at_tip` and `RealClose.gate` pass `git_batch.BASE`; `test_jobs.py` case_110 | `enqueue.tested_locally` reads against origin/main by default, and both readers pass no base; `test_landing_states.py` case_040 |
| R1-2 | a `gate` job role that `RealClose.finisher` starts itself (`gate_brief`, `job_argv`), and a HELD close; `test_jobs.py` case_120 | a `red-gate` job the review lane starts (`red_gate_prompt`, `agent_argv`), bounded by `red_since_close` and PARKED; `test_jobs.py` cases 110, 112 and 114, `test_turn_back.py` case_060 |
| R1-3 | the W9 row reads PARTLY BUILT; sections 7.5, 8.2 and 8.3 name the gate job | the W9 row and sections 7.5, 8.1, 8.2 and 8.3 |

The audit read all 28 hunks of `git diff 32350b3d73 fafc3593a6`. Every hunk has a counterpart in the standing answer
but one part of two `jobs.py` hunks: the train's `run_job` marks its agent a loop session (`coord.LOOP_UNIT_ENV`), so a
job's agent answers no inbox. That part is not kept: `pb7080-review-jobs` marks every agent `jobs.run_job` starts
(`jobs.LANE_UNIT`, which the session-start hook reads), and it reaches the integration through `pb7079-job-lease`. No
test case is ported: the train's cases test its own mechanism or prove what a case here proves.

The cost: run 000849's 22 minutes and its GREEN gate bought nothing, because the integration branch had no report in
the coordination directory when the review lane started that finisher. The first integration's report was written at
20:56:47Z, and the finisher started at 19:04:09Z.
