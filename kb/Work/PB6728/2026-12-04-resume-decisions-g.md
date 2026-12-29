# PB6728: the resume unit's DECISION rows of 2026-12-04 07:30 UTC

This file stands beside the note (CLAUDE.md rule 8). `prune_worktrees.py` (dry run at origin/main 2fbb12d263) listed 25
DECISION rows. This unit ran `--apply --abandon train-20261203T233643Z-b1`, which `2026-12-04-resume-decisions-f.md`
decided ABANDONED (merge 2fbb12d263 merged). The decisions of the earlier files stand for every other row but two new ones:

| Branch | Evidence | Decision |
|---|---|---|
| `train-20261203T063317Z` | report `w20262280t1-PB3231-report.md` DONE, review CLEAN (`lane-review-train-20261203T063317Z-r1-416`) and GREEN gate run `000001-20261203T063540Z` at 3234e10d2c; DONE over 24 h only because the enqueue unit took it for a link of the SPLIT chain under `worktree-wf_f57ded5e-f53-1` (which merged it) | LAND. `enqueue.py land` at this unit stopped: bringing origin/main in conflicted in `scripts/spec/data/cite-resolve-baseline.json`; the report now reads BLOCKED, so the enqueue unit's finisher merges main, resolves, re-gates, and the lanes review and land it |
| `worktree-wf_56019948-8e3-1` | its every commit is in `train-20261203T063317Z` (PB3231, report READY) | lands through `train-20261203T063317Z` |

Landing the train ahead of `worktree-wf_f57ded5e-f53-1` costs that chain nothing: it already holds 3234e10d2c, which
reaches main as the same commits.
