## 2026-12-09 - the stale train branch train-20261208T121621Z-b2 is abandoned

`train-20261208T121621Z-b2` ABANDONED: its one unlanded commit (merge of `worktree-wf_4bbfdd19-d75-1`, PB6331, wave 20262381 group A) landed
through a later train as DEVLOG 4576 (merge a2d488f707). The branch only differs from main by main's own progress since 2026-12-08. The resume unit of
2026-12-09 decided it, so `prune_worktrees.py --apply --abandon train-20261208T121621Z-b2` may remove it once this record is on main.
