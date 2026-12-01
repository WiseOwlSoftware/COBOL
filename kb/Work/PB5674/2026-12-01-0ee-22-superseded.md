# PB5674 addendum, 2026-12-01 (resume unit): the first fix branch is superseded

- `worktree-wf_3da4b722-0ee-22` ABANDONED, superseded by `worktree-wf_2fd6cbd8-660-2`: `git cherry
  worktree-wf_2fd6cbd8-660-2 worktree-wf_3da4b722-0ee-22` prints nothing at main 4ab80137d8, so every one of its 11
  commits (the PB5674 fix baca06f7d2 through the merge 1a6db3a4b9) is on that branch, which carries the same
  `DEVLOG/pending-pb5674-set-index-2002-table-range.md`. PB5674 lands through `worktree-wf_2fd6cbd8-660-2`'s
  finisher; its report `w20262150h-PB5674-report.md` read DONE 25 h and never landed for that reason.
