# PB6728: the resume unit's DECISION rows of 2026-12-04 09:00 UTC

This file stands beside the note (CLAUDE.md rule 8). `prune_worktrees.py` (dry run at origin/main ca58ed4c4d) listed 24
DECISION rows. This unit ran `--apply --abandon train-20261204T045640Z`, which `2026-12-04-resume-decisions-h.md` decided
ABANDONED. The decisions of the earlier files stand for every other row but one new one:

| Branch | Evidence | Decision |
|---|---|---|
| `train-20261204T045640Z-b1` | bisection child of the red `train-20261204T045640Z`. Of its three non-merge commits ahead of origin/main, 3b61b67597 and 8bd9bf8490 (PB6744) are ancestors of `train-20261204T071813Z-b1`, and 61a8592214 (PB6711, PB6714) is an ancestor of `train-20261204T045640Z-b2`; its own commits are merges only | `train-20261204T045640Z-b1` ABANDONED: superseded by `train-20261204T071813Z-b1` and `train-20261204T045640Z-b2`, which carry every commit it holds |
