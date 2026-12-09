## Entry 4346 — 2026-12-03 19:51 PST — Resume unit: cca-1 goes to the train lane, and the red train 233643Z and the replayed 47d-1 are abandoned

The resume unit at origin/main 79d7b24e6b found 25 DECISION rows. Two were new. `worktree-wf_26b0b935-cca-1` (PB2622
group, READY at its tip c49fd54851) goes to the train lane. `train-20261203T233643Z` is ABANDONED: its gate was red, and
its bisection trains `-b2` (PB5908) and `-b3` (PB6713) carry two members, while PB6711 and PB6744 keep READY reports for
the next train. One earlier FINISH changes: `worktree-wf_ca67efa7-47d-1` is ABANDONED because all six of its commits are
on cca-1. The record is `kb/Work/PB6728/2026-12-04-resume-decisions-c.md`. The abandons are applied once it is on main.

