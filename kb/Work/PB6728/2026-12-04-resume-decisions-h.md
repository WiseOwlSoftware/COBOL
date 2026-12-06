# PB6728: the resume unit's DECISION rows of 2026-12-04 08:15 UTC

This file stands beside the note (CLAUDE.md rule 8). `prune_worktrees.py` (dry run at origin/main 3ba8e50651) listed 23
DECISION rows. The decisions of the earlier files (through `2026-12-04-resume-decisions-g.md`) stand for every row but one
new one, which the earlier units saw only while it was under the minimum idle age:

| Branch | Evidence | Decision |
|---|---|---|
| `train-20261204T045640Z` | gate run `000001-20261204T045914Z` RED (report `w20262314t2-PB6711-report.md.red`); the train lane bisected it. Each of its 18 non-merge commits ahead of origin/main is an ancestor of `train-20261204T045640Z-b2` (PB6711 alone) or `train-20261204T071813Z` (PB6744, PB6741, PB2622, PB6183, gating) | `train-20261204T045640Z` ABANDONED: superseded by its bisection child `train-20261204T045640Z-b2` and the newer train `train-20261204T071813Z`, which carry every commit it holds; its own commits are merges only |
