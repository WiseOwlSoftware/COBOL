## Entry 4343 — 2026-12-03 18:07 PST — Resume unit applies the PB6183 prose-hold and train 214230Z abandons; two READY rows go to the train lane

The resume unit of 2026-12-04 02:10 UTC rebuilt state at origin/main c97044576a. `prune_worktrees.py` listed 26 DECISION
rows; twenty-four were decided by earlier PB6728 files. It ran `--apply --abandon` on `pb6183-prose-hold` (replayed by the
PB6183 finisher `worktree-wf_4367e3b9-98d-1`) and `train-20261203T214230Z` (gate RED; its members are re-trained in
`train-20261203T233643Z`), as `kb/Work/PB6728/2026-12-04-resume-decisions.md` decided. Both are gone from origin.

Two new rows are both READY: `worktree-wf_26b0b935-cca-2` (PB6741, in no train) goes to the train lane, and
`worktree-wf_26b0b935-cca-3` (PB6744) already lands through train 233643Z. The decisions are in
`kb/Work/PB6728/2026-12-04-resume-decisions-b.md`.

