## Entry 4141 — 2026-11-29 11:04 PST — kb/Work PB6170: the SPLIT branch worktree-wf_1bef086d-cac-1 is abandoned, superseded by main

The resume unit found `worktree-wf_1bef086d-cac-1` (PB6170, report SPLIT) as a DECISION row although PB6170 had already landed on main as DEVLOG 4136. A per-file diff against main showed eleven of its thirteen files identical and the other two older than main (the unnumbered DEVLOG entry and the case file without the train-red line-ending fix). The addendum `kb/Work/PB6170/2026-11-29-branch-superseded.md` records it ABANDONED so `prune_worktrees.py --apply --abandon` can delete it.

