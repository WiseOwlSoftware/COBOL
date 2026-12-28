# PB6717: two superseded branches abandoned (resume unit, 2026-12-03)

This file stands beside the note (CLAUDE.md rule 8); the note's body is unchanged.

`worktree-wf_23fac263-084-2` ABANDONED: its three commits (a7a7a43708, 456c6f2a90, 9eb5794d43) are already on main.
`git cherry origin/main worktree-wf_23fac263-084-2` marks all three `-` (patch-equivalent), and they landed through
train-20261203T113137Z (merge 7e6818e807, for example 05563f5400). The only file it adds that main lacks is
`DEVLOG/pending-pb6717-conformance-cites-its-edition.md`, which the landing numbered.

`train-20261203T101247Z` ABANDONED for the same reason. `git cherry origin/main train-20261203T101247Z` marks all six
non-merge commits `-` (PB6717, plus the PB6307, PB6267 and PB6308 WIP checkpoints from `worktree-wf_23fac263-084-1`,
which prune_worktrees.py already reads as LANDED). What remains is its two train merge commits and the same pending
DEVLOG. Its replayer, `train-20261203T101247Z-b1`, goes with it.

PB6717's open work continues on `worktree-wf_d1fa6548-dfb-5` (wave 20262297 group D, READY, report
`w20262297d-PB6717-report.md`). That branch is new work on top of main, not a replay of these two.

`train-20261203T101247Z-b1` ABANDONED: the same three PB6717 commits (`git cherry origin/main` marks all three `-`) and
one train merge commit, de3d90e0a3. With its two sources deleted, it carries nothing that main lacks except the numbered
pending DEVLOG.
