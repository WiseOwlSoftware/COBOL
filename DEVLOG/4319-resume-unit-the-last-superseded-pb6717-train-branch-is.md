## Entry 4319 — 2026-12-03 06:25 PST — Resume unit: the last superseded PB6717 train branch is abandoned

A resume unit on 2026-12-03 abandoned `worktree-wf_23fac263-084-2` and `train-20261203T101247Z` (PR #2340). Every commit
on them had already landed through PR #2337. Once both were deleted, their replayer `train-20261203T101247Z-b1` became a
DECISION row of its own. Its three PB6717 commits are on main too (`git cherry origin/main` marks all three `-`), so it is
recorded ABANDONED in `kb/Work/PB6717/2026-12-03-superseded-branches-abandoned.md`. PB6717's open work continues on
`worktree-wf_d1fa6548-dfb-5`.

