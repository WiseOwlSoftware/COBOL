# PB7080 — built: every branch that is not parked has an owner step (branch pb7080-decision-owners)

Three of the four items `2026-12-13-left.md` left are built here, with PB7117's turned-back branch; the review lane's
run records are not (another branch's change).

**What landed, by DESIGN-landing-pipeline.md section.**
- 7.2, 7.4, 8.1 to 8.3, TURNED BACK (PB7117): a READY report a lane turned SPLIT under one of the four turn-back
  headings reads TURNED BACK, never DECISION, and its owner step is a finisher job the review lane starts from the
  lane's own record (one job per turn-back); the lane closes its DONE at the tip READY and ungated (the next train gates
  it); past its deadline the job's recovery, then PARKED.
- 7.4, 7.5, HELD: of the live branches carrying one note, the rule of evidence holds every branch the best unparked one
  outranks (no agent, no gate, no train: `landing_states.held`, which every starter asks); the lane records each hold
  and, once the winner or its note landed, abandons the held branch through its one writer with both evidence rows; a
  winner parked or abandoned first releases it.
- 7.4, 7.5, 8.3, the `decide` unit: it is given PARKED rows only (`parked` rides every survey row); a tip past a finished
  report's head is the landing lane's close, never a judgment; its FINISH is a job (`jobs.py decide`), which has the
  branch (IN FLIGHT) until the lane closes its DONE once; its ABANDON is the lane's writer.
- 8.3, the finisher brief: a finisher returns through `jobs.py finish` and never writes the report's header; the lane
  writes status, head, gate line and prose. Its turn-cap handoff is DONE at the pushed head, the lane waiting for the
  running gate.

**Sites.** `scripts/orchestrator/reports.py` (`TURN_BACKS`, `turn_backs`, `Report`, `unfinished`,
`write_lane_head`), `scripts/orchestrator/train.py` (`turn_split`, `mark_red`),
`scripts/orchestrator/train_lane.py` (`offered`: the turn-back's record),
`scripts/prune_worktrees.py` (`lifecycle`, `STATES`, `FOREIGN_OVER`, `parked`,
`lane_closes`, `finisher_answers`, `job_rows`, `hold_rows`, `notes_carried`, `abandon_records`, `survey`),
`scripts/orchestrator/landing_states.py` (`STATES`, `holds`, `held`, `hold_step`, `abandon_text`, `abandons`, `UNHELD`),
`scripts/orchestrator/jobs.py` (`turn_back`, `launch`, `run_job`, `close_tip`, `close_job`, `holding`, `subjects`,
`decide_refusal`, `decide_id`, `decide_prompt`, `start_decided`, `real_step`, `main`),
`scripts/orchestrator/review_lane.py` (`start_turn_back`, `turn_back_starts`, `turn_back_prompt`, `claude_argv`,
`tick`), `scripts/orchestrator/land_lane.py` (`step_held`, `abandon`, `abandon_command`, `fresh_rows`, `row_dicts`),
`scripts/orchestrator/next_unit.py` (`Triage`, `triage`, `survey_triage`, `decide_choice`),
`scripts/orchestrator/plan_wave.py` (`plan_held`), `scripts/orchestrator/inflight.py` (`IDLE_STATES`),
`scripts/orchestrator/landing_driver.py` (`PATH_STATES`, `STEP_OF`), `scripts/orchestrator/units/decide.md`,
`.claude/skills/workstream/templates/finisher-brief.md`, `.claude/agents/cobol-finisher.md`,
`.claude/skills/workstream/templates/MANDATORY-PRACTICES.md` (P2), `.claude/skills/workstream/SKILL.md`,
`.claude/skills/workstream/check_practices.py` (`CODE_PROMPTS`), DESIGN-orchestrator-loop.md (the `decide` row, rule 2).

**Witness tests.** `scripts/selftests/orchestrator/jobs/test_turn_back.py` (train 20261213T005509Z's dropped member,
train 20261213T013219Z's named red member); `scripts/selftests/orchestrator/landing_states/test_held.py` (the recorded
abandon of decision-class-20261212: the hold, every starter, the winner landing, the winner parked);
`scripts/selftests/orchestrator/jobs/test_decide.py` (the dead conflict finisher's branch goes to the lane's close; the
`decide` unit of decision-class-20261212, its FINISH a job the chooser reads). Each fails on the code before its part.

**Left, and why.**
- The review lane's run records (`review_lane.launch`, `run_agent`, `reap`) are not job records: another branch's
  change. Until it lands, the review lane's conflict and findings finishers are no jobs, and their prompts
  (`review_lane.finisher_prompt`, `findings_prompt`) still name SPLIT and GATE-PENDING results.
- The worktree lease of section 9.1 (W10) is not built: a `decide` or turned-back job holds its branch by its job
  record (`jobs.holding`) until then.
- `units/enqueue.md` step 4 still dispatches a finisher by hand, outside a job, and `orchestrate.ps1`'s mailbox text
  for a held row still says to record an abandon in a kb/Work note and dispatch a finisher.
- PB7117's shelved train branch (closed by the lane, never surveyed as DECISION) was not this branch's part.

**Acceptance figure** (read once this lands and the lanes run it): `lane_health.py` names no subject past its state's
deadline, and hand finisher dispatches are 0.
