UNIT: decide.

`next_unit.py` started this unit for the DECISION rows of the landing lane's branch survey that no script can decide:
the choice's reason names each as `branch@tip`, and the supervisor's log line and the newest `{COORD}\units.jsonl` line
carry the full list (`decision_rows`). The supervisor already removed the LANDED branches and every DECISION branch a
kb/Work note records ABANDONED; the planner or the review lane already continues every branch whose report is
unfinished, whose review found FINDINGS, or whose commits name an open note with no report. Decide ONLY the rows named.
EVERY ANSWER CHANGES THE ROW'S STATE: a row still DECISION at the same tip after you end is a failed answer, which the
supervisor puts to the operator; no unit is asked about it again at that tip.
1. `python scripts/prune_worktrees.py --brief` (dry run): each named row's line carries its evidence (the report,
   its status and lead, what is absent from main, commits ahead, idle hours). Read only what that evidence does not
   settle: `git log --oneline origin/main..<branch>`, `git cherry origin/main <branch>`, the report it names.
2. Decide each row by MANDATORY-PRACTICES O10 (owner 2026-10-08, kb/Work PB2600), with the action that moves it:
   - LAND: its report is finished and covers the tip, and its review stamp is CLEAN at the tip (a DONE branch that went
     stale waiting): run `python scripts/orchestrator/enqueue.py land <branch>` now. A refusal is not a LAND: take
     another answer below.
   - FINISH: work worth keeping that cannot land as it is (a report that does not cover the tip, a stale branch with
     no clean review, an orphan with no report): dispatch ONE `cobol-finisher` agent for the branch, naming its
     worktree, its report and why it is a DECISION; its rewritten report moves the row to review.
   - ABANDON: nothing unique remains (its lead landed another way, every commit is on main or on a branch that lands
     it), or the work is not worth finishing. Record it in the lead note's kb/Work addendum
     (`kb/Work/<id>/<yyyy-mm-dd>-<slug>.md`) as a line with the word ABANDONED directly after the branch's name, and
     why, on one notes branch for this unit's rows, landed with `python scripts/orchestrator/enqueue.py land
     <branch>`. Once the record is on main the supervisor's housekeeping removes the branch; never delete it yourself.
   - A row only the owner can decide: `outcome: owner-question`.
   Commit or remove nothing you have not read. Append one milestone line per decision.
3. Write the handoff: each row's decision and its action in `summary`, `branches_pending` for the LAND and FINISH
   rows, and `next_unit` null.
