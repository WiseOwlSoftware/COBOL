## Entry 4260 — 2026-12-01 22:21 PST — The second resume unit of 2026-12-02 decides five more DECISION rows

`prune_worktrees.py` listed 22 DECISION rows and one stale IN FLIGHT train. Seventeen rows already had a recorded
decision; this unit decided the other five. train-20261201T122519Z is ABANDONED: it is a local-only train, and all of its
commits are on `worktree-wf_31376f43-8da-2` or on main. It had held the planner's groups for fifteen empty waves
(PB6642). `worktree-wf_03ab6c0e-d2b-1` (PB6647, PB6648, READY) is to land. `worktree-wf_57dff069-506-1` (PB6520) and the
held `pb6470-step1-on-5c6064908b-w20262256a` (PB6470 step 1) are to finish. `worktree-wf_57dff069-506-3` (PB6502) is to
finish once its 11 owed 1985 code re-reads land.

