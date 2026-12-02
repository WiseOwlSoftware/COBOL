## Entry 4275 — 2026-12-02 07:32 PST — kb/Work: superseded train 20261202T115221Z recorded ABANDONED

The resume unit of 2026-12-02 found one new DECISION row, `train-20261202T115221Z`. `git cherry` against its carriers
shows that every non-merge commit is on `train-20261202T130428Z-b2` (PB6552, PB6543) or on `worktree-wf_8f89a62f-e55-1`
(PB6388). The decision is recorded beside PB6388 (`kb/Work/PB6388/2026-12-02-train-115221z-superseded.md`), so
`prune_worktrees.py --apply --abandon` can remove the branch. The other 19 DECISION rows already had finish decisions
recorded; this unit left them unchanged.

