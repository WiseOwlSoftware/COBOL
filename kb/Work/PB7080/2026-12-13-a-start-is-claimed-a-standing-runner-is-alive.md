# PB7080 — the review of the jobs on the second integration: four findings fixed, one left

A read-only review of the jobs and the review lane on `acct1-pipeline-all`, before its gate, reported five defects.
Four are fixed on that branch, in `scripts/orchestrator/jobs.py` and `scripts/orchestrator/review_lane.py`; each has
its case in `scripts/selftests/orchestrator/jobs/`. DESIGN-landing-pipeline.md sections 8.1 and 8.2 state the rules.
The status stays `half`: the finisher job for a red `main` is not built (section 0.1, item 2).

- **A. A resume could start a second agent beside a live one (critical).** `jobs.alive` read a job dead once its last
  act was `HEARTBEAT_MAX_S` (30 minutes) old, whether or not its runner stood. A host that slept, or a lane that did
  not tick, for longer than that left the runner and its agent at work and the job read dead; `jobs.recover` then
  started the job again in the same worktree. A runner that ended on an exception also left its agent running with
  nothing to end it. This rule reached `main` with the first integration (merge e803baccd7) for the roles it landed; the second
  integration would have widened it to every agent of the review lane.
  The rule now: a job the lane starts is alive while it has no outcome and its runner stands (`jobs.runner_stands`:
  the recorded pid is a running Python whose command line names the job, started when the record says), whatever the
  heartbeat's age. The runner records its agent's process on the job at the spawn (`Job.agent`). However its loop
  ends other than at the agent's exit, the runner ends the agent's process tree and writes why on the job. The recovery
  ends an agent that outlived its runner before it resumes or parks anything (`jobs.end_agent`, journaled
  `job-agent-ended`).
- **B. A finished job could be resumed, and one job started twice.** Nothing decided a start under the record's lock:
  two ticks, or a tick and `jobs.py start`, could both read the job not started and both launch it, and a recovery
  could resume a job whose agent had just returned its result. Every start and resume is now claimed inside
  `jobs.update` (`jobs.claim`): not while the job has an outcome, another starter's claim is open, or a start was
  recorded since the job was read. The runner's first act takes the start it was spawned for (`jobs.take_start`), and
  a runner of a start another runner took starts no agent.
- **C. A refused job took a start slot every tick.** The review lane cut its candidates to its free slots before it
  tried any (`cands[:slots]`), so a job whose worktree refused its start (an operator's hold, another holder's lease)
  held a slot each tick while startable candidates behind it waited. The slots now count starts.
- **D. A refused job outlived its head.** A job registered and never started stayed due after a newer job of its
  branch replaced it, or after the branch's tip moved: once its worktree was free the lane started a finisher at a
  stale head. Such a job is now ended OVERTAKEN, never started (`jobs.overtaken`, `jobs.end_overtaken`, journaled
  `job-overtaken`), and counts as no attempt of its head.
- **E. Left: a `decide` finisher for a branch with no worktree starts under no lease and no hold check**
  (`review_lane.start_decided`). It is fixed with the finisher job for a red `main`, whose worktree is born leased by
  the same mechanism, on `pb7077-main-finisher`.

Evidence, on the integration branch at `e35ea0e409`: `python scripts/self_tests.py --only` over the fourteen
self-test files the review fixes and the last merges touch ran the five files of
`scripts/selftests/orchestrator/jobs/` green in one run with seven others; the two files that run reported red
(`train_lane/test_train_lane.py`, `ready/test_ready.py`) were tests of other merged branches, repaired and each run
again alone: `=== SELF-TESTS: GREEN — 1 ran in 85s` and `=== SELF-TESTS: GREEN — 1 ran in 109s`.

The fixes A to D were written by a builder agent to these rules and stood uncommitted in its worktree when the fleet
was stopped; they were applied to the integration branch as a patch and committed there (`e35ea0e409`).
