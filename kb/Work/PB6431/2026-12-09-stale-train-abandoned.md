## 2026-12-09 - the stale train branch is abandoned

`train-20261208T121621Z` ABANDONED: its one unlanded commit set (merge of `worktree-wf_4bbfdd19-d75-3`, PB6431, and `-d75-1`, PB6331)
landed through a later train; PB6431 is `status: landed` (DEVLOG 4516) and PB6331 is landed (DEVLOG 4576, merge 063dfc1ed3). The branch
only differs from main by main's own progress since 2026-12-08. The resume unit of 2026-12-09 decided it, so
`prune_worktrees.py --apply --abandon train-20261208T121621Z` may remove it once this record is on main.
