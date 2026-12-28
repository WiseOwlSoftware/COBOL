# PB6717: the residue's two source branches abandoned; its train lands (resume unit, 2026-12-03 afternoon)

This file stands beside the note (CLAUDE.md rule 8); the note's body is unchanged.

The note's residue (the cross-references inside the conformance reasons, `kb/Work/PB6717/2026-12-03-cross-references.md`)
was implemented on `worktree-wf_d1fa6548-dfb-5` (wave 20262297 group D, SPLIT), replayed onto main b89f0c7d1a by
`worktree-wf_bd537dfa-66a-1` (wave 20262300 group A, READY) and gated in `train-20261203T150444Z` (report
`w20262300t1-PB6717-report.md`, DONE, GREEN local gate run 000001-20261203T150615Z at 07d8bf7a03).

`train-20261203T150444Z` is to LAND. It is unique against main (ConformanceClauses.cs +134, ConformanceClausesEditionTests.cs
+74, 25 files). `prune_worktrees.py` reads it DECISION "superseded" only because the note's status is `landed` from the
first landing (merge 7e6818e807); that is kb/Work PB4140's defect, witnessed again in `kb/Work/PB4140/2026-12-03-pb6717-residue-train.md`.

`worktree-wf_d1fa6548-dfb-5` ABANDONED: every commit of it is in `train-20261203T150444Z`. `git cherry
train-20261203T150444Z worktree-wf_d1fa6548-dfb-5` marks 7d1630b78e and d21c27c7ff `-`, and 0d13986150 differs from its
replay 967dad25ad only in `scripts/spec/data/cite-resolve-baseline.json`, which the replay regenerated on the newer main
(`git show` of both, the baseline excluded, is identical).

`train-20261203T132638Z` ABANDONED for the same reason: its non-merge commits are the same three (the same `git cherry`
result), and its one red was PB6641's harness non-observation (`kb/Work/PB6641/2026-12-03-train-20261203t132638z-pb6717.md`,
on the train branch).
