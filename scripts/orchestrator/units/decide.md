UNIT: decide.

`next_unit.py` started this unit for the DECISION rows of the landing lane's branch survey that no script can decide:
the choice's reason names each as `branch@tip`, and the supervisor's log line and the newest `{COORD}\units.jsonl` line
carry the full list (`decision_rows`). The supervisor already removed the LANDED branches and every DECISION branch a
kb/Work note records ABANDONED; a planner or review-lane finisher already owns every SPLIT, NOT STARTED or FINDINGS
row. Decide ONLY the rows named; everything else is a script's or a lane's. A row you are not given at its tip is
not yours, and you will not be asked about the same row again at the same tip.
1. `python scripts/prune_worktrees.py --brief` (dry run): each named row's line carries its evidence (the report,
   its status and lead, what is absent from main, commits ahead, idle hours). Read only what that evidence does not
   settle: `git log --oneline origin/main..<branch>`, `git cherry origin/main <branch>`, the report it names.
2. Decide each row by MANDATORY-PRACTICES O10 (owner 2026-10-08, kb/Work PB2600):
   - LAND: a finished branch whose work is not on main. Say so in the handoff; the review and landing lanes take it
     once its report covers its tip.
   - FINISH: work worth keeping that is not finished. Say so; the next wave plans its finisher (`plan_wave.py`).
   - ABANDON: nothing unique remains (its lead landed another way, every commit is on main or on a branch that lands
     it), or the work is not worth finishing. Record it in the lead note's kb/Work addendum
     (`kb/Work/<id>/<yyyy-mm-dd>-<slug>.md`) as a line with the word ABANDONED directly after the branch's name, and
     why, on one notes branch for this unit's rows, landed with `python scripts/orchestrator/enqueue.py land
     <branch>`. Once the record is on main the supervisor's housekeeping removes the branch; never delete it yourself.
   - A row only the owner can decide: `outcome: owner-question`.
   Commit or remove nothing you have not read. Append one milestone line per decision.
3. Write the handoff: each row's decision in `summary`, `branches_pending` for the LAND and FINISH rows, and
   `next_unit` null.
