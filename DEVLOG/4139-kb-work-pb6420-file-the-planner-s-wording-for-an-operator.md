## Entry 4139 — 2026-11-29 10:39 PST — kb/Work PB6420: file the planner's wording for an operator HELD worktree lock

The wave of 2026-11-29 at main ed77bd35e6 planned no group. Its waiting reasons said that about 25 notes on worktrees
HELD under the owner's 2002 freeze were "locked by a live agent that no dispatch record names", which is not true: the
lock is the operator's hold, and no agent is finishing the branch. Filed as kb/Work PB6420 (open, MINOR,
process/orchestrator). This change adds only the note; the wording fix in `scripts/orchestrator/plan_wave.py` is its
own work.

