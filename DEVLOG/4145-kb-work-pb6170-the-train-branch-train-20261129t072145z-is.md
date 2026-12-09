## Entry 4145 — 2026-11-29 14:03 PST — kb/Work PB6170: the train branch train-20261129T072145Z is abandoned, superseded by main

The resume unit of 2026-11-29 found `train-20261129T072145Z` as a DECISION row. The branch only merges `worktree-wf_1bef086d-cac-1`, which was abandoned in DEVLOG 4141 because PB6170 had already landed as DEVLOG 4136. Its thirteen changed files match that branch byte for byte. The addendum `kb/Work/PB6170/2026-11-29-train-072145z-superseded.md` records the decision, which lets `prune_worktrees.py --apply --abandon` delete the branch.

