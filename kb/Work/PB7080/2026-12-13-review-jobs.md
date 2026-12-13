# PB7080 — built: the review lane's reviewer and finishers are jobs (branch pb7080-review-jobs)

The first item `2026-12-13-left.md` left: the review lane's run records are job records. Decision (Claude's, per
CLAUDE.md Ownership): all five run kinds become jobs, the run record and its runner, ceilings, reaper and restart go
in the same change, and the run records on the live directory are adopted once by code, not by hand.

**What is built, by DESIGN-landing-pipeline.md section.**
- 8.1, one record: `review_lane.launch` registers a job (roles `reviewer`, `conflict`, `refusal`, `bounce`,
  `findings`; `jobs.ROLES` gains `refusal`) and starts it through `jobs.start_registered` and `jobs.py run`.
  `RUNS`, `runs`, `run_agent`, `reap`, `finished`, `REVIEWER_CEILING_MIN`, `FINISHER_CEILING_MIN` and the `run` verb
  are deleted; every caller reads jobs.
- 8.1, one runner: `jobs.run_job` holds the one copy of the deadline rule and the loop-stop end, and records the end
  (`jobs.end_start`, through `jobs.update`).
- 8.2, one recovery: a dead lane job is `jobs.recover`'s. The restart from nothing of a DIED run is deleted. Kept, read
  from the jobs: a review ENDED with no verdict (ATTEMPT_LIMIT), a finisher ENDED with the head unchanged, the round
  cap, STOPPED, the stamp grace.
- 8.3, one reader: `landing_driver.paths`, `review_lane.stalled`, `agent_work`, `status` and `jobs.RealClose.live`
  (its `holder`: any job of the subject with no result) read jobs; `RealClose.review_run` is deleted.
- 8.1, adoption: `review_lane.adopt_runs` in each review tick and in the jobs step.
- Merged whole: `pb7080-jobs-findings` (the review's findings R1-1 to R1-3, `2026-12-13-jobs-findings.md`), its
  `green_at_tip` fix and its cases kept. Where its tree said the review lane's agents are runs (the 7.4 table and
  `landing_states.STATES`, 8.1 to 8.3, 9.1, section 11) the text says jobs, and `RealClose.finisher` writes its PARKED
  through `jobs.update`.

**Decisions where the design was silent (each written into the section named).**
- The field rule: a fact a rule or reader reads after the start is a job field (`round`, `findings`, and for an
  `ends_at_exit` job `rc`, `end_head`, `verdict`, `end`, `published`, `judged`); a prompt-only input stays in the
  brief (8.1).
- A review lane job's exit is its result (`ends_at_exit`), so it ends ENDED, never DONE: nothing answers it (8.1).
- Where the STALLED rule lives: `jobs.run_job`, one copy for every job; the deadline values are the 7.4 rows of
  `landing_states.STATES` (`review_lane.deadline_min`), so the old ceilings are not a second copy (8.1).
- A loop stop ends only an `ends_at_exit` job's agent (STOPPED; its lane starts it again), as the review lane's runner
  did; the close's finishers run on to their result, as they did (8.1).
- The loop-session mark (`COBOL_LOOP_UNIT`, `jobs.LANE_UNIT`) is set for every job's agent: the close's finishers
  (red-gate, turn-back, `decide`, `stop`) ran unmarked, the sibling of the review lane's own unmarked agents (8.1).
- A lane job PARKED by its recovery at the head it started at is the hold of its kind; a reviewer's branch then goes to
  the enqueue unit (its holds), not to the `decide` unit: a review its agents cannot finish is no judgment on the
  branch (8.2).
- DIED exists only on an adopted run and counts as an ended attempt, as it did (8.1, 8.2).
- The survey reads a lane job like any job of its branch: one with no result has the branch (`jobs.holding`), so a
  parked branch a lane agent works on reads IN FLIGHT and no unit is asked about it beside the agent; a lane finisher's
  ENDED after a BLOCKED or PARKED job is the newest finisher job (`jobs.ended_short`, over `FINISHER_ROLES`, which
  named these roles already), so the close reads its tip again (8.2).
- Adoption: the job keeps the run's id; its account is the survey row's owner, else this account; a live run's old
  runner is read through `coord.runs_python` (the adoption beats its job), and its end is read by folding the record
  that runner writes again at its exit (`land_lane.update` writes a record it does not find), so the runs directory
  stays until it is empty and no adopted runner runs; a runner gone with no end leaves a dead job that
  `jobs.recover` resumes, the old `--session-id` read back as `--resume` (8.1).

**Replays** (`scripts/selftests/orchestrator/jobs/test_review_lane_jobs.py`, data in `fixtures.REVIEW_LANE`):
- A, conflict finishers 000781 and 000782 dead after their merges of main (2026-12-12 host restart): resumed at the
  merge commit within one tick of the jobs step under the lane's preamble, its session resumed, no second finisher.
- B, a reviewer dead with no verdict (a round-1 review of a train branch, run 000848's shape): resumed twice in its own
  session, never restarted; after the last resume PARKED, the lane holds the branch, no third agent.
- C, reviewers 000022 and 000023 ended exit 4294967295 with no verdict at one head: held, from the jobs alone.
- D and E, the live directory's records (every kind, live and ended): adopted in one tick, no record left, the two
  live runs alive under their runners and given no second agent, an end written after the adoption recorded, a runner
  gone resumed; the driver's paths, `agent_work`, the stall lines and `status` equal the answers the run-record
  readers gave over the same directory (pinned from that code).
- On the code before (274df4f7ad, the same case file run over a copy of it), each fails on what it does: A and B, the
  tick starts its agent as a run and registers no job (`got ([], 1)`), so no recovery reaches it; C, the lane starts a
  third reviewer and keeps a run record; D and E, no record is adopted (`got ([], [the nine run files])`).

**Left, and why.**
- `units/enqueue.md` step 4 writes a stop job's brief before `jobs.py register` names it; not this change's.
- The jobs directory takes the adopted records (849 on the live directory when read) and keeps every ended job: no
  retention rule exists for jobs, and every `jobs.load` reads them all.
- An old runner that writes its end between the jobs step's adoption and its recovery can have its finished session
  resumed once; the window is the step's own milliseconds, and only while adopted runners run.
