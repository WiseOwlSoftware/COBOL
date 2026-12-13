UNIT: decide.

`next_unit.py` started this unit for the PARKED rows of the landing lane's branch survey (DESIGN-landing-pipeline.md
section 7.4: a subject a lane parked, which no finisher, lane step or job owns): the choice's reason names each as
`branch@tip`, and the supervisor's log line and the newest `{COORD}\units.jsonl` line carry the full list
(`decision_rows`). The supervisor already removed the LANDED branches and every branch an abandon record ends; the
planner, the review lane and the landing lane own every other DECISION row (an unfinished report, review FINDINGS, a
tip past a finished report's head), and a branch the rule of evidence HOLDS is the landing lane's. Decide ONLY the rows
named. You never choose between branches that carry one note: `landing_states.prefer` does, on recorded evidence, and
the survey holds the branch it ranks lower (section 7.5).
EVERY ANSWER CHANGES THE ROW'S STATE: a row still DECISION at the same tip after you end is a failed answer, which the
supervisor puts to the operator; no unit is asked about it again at that tip.
1. `python scripts/prune_worktrees.py --brief` (dry run): each named row's line carries its evidence (the report,
   its status and lead, what is absent from main, commits ahead, idle hours, why it is parked). Read only what that
   evidence does not settle: `git log --oneline origin/main..<branch>`, `git cherry origin/main <branch>`, the report it
   names, and for a branch whose job ended BLOCKED or PARKED that job's record (`python scripts/orchestrator/jobs.py list`
   names it; its prose is in `{COORD}\jobs\<id>.json`).
2. Decide each row by MANDATORY-PRACTICES O10 (owner decision), with the action that moves it:
   - LAND: its report is finished and covers the tip, and its review stamp is CLEAN at the tip (a DONE branch that went
     stale waiting): run `python scripts/orchestrator/enqueue.py land <branch>` now. A refusal is not a LAND: take
     another answer below.
   - FINISH: work worth keeping that cannot land as it is (a stale branch with no clean review at its tip, a report that
     does not cover the tip, a BLOCKED report, a branch a lane turned back whose finisher job gave up): write why it is
     parked and what finishing it means into a file of your own, `'{SCRATCH}\decide-<branch>.md'`, then run
     `python scripts/orchestrator/jobs.py decide <branch> --brief '{SCRATCH}\decide-<branch>.md'`. It starts ONE
     `cobol-finisher` as a job of the lane, which the lane resumes if it dies and closes when it returns DONE: the lane
     gates the pushed head and writes the report, so the branch goes to review (READY to the next train when a lane
     turned it back). It refuses a branch the survey does not read parked, or one with no report naming its head: that
     refusal is not a FINISH, take another answer. Never dispatch a finisher yourself: an agent outside a job has no
     owner, and the survey reads the branch PARKED again.
   - ABANDON: nothing unique remains (its lead landed another way, every commit is on main or on a branch that lands
     it), or the work is not worth finishing: `python scripts/orchestrator/land_lane.py abandon <branch> --why "<why,
     naming the evidence>" --by "the decide unit"`, the one writer of an abandon record (never with `--owner`: those are
     the owner's words). It refuses a branch the rule of evidence ranks above a live branch carrying the same note: that
     refusal is not an ABANDON, take another answer. The supervisor's housekeeping removes the branch; never delete it
     yourself.
   - A row only the owner can decide: `outcome: owner-question`.
   Commit or remove nothing you have not read. Append one milestone line per decision.
3. Write the handoff: each row's decision and its action in `summary`, `branches_pending` for the LAND and FINISH
   rows, and `next_unit` null.
