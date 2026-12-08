## 2026-12-08 - the SPLIT predecessor branch is abandoned

`worktree-wf_31376f43-8da-2` ABANDONED: superseded by `worktree-wf_4bbfdd19-d75-1` (wave 20262381 group A, report `w20262381a-PB6331-report.md`, status READY,
account `operator`), which replayed all nine of its landed notes (PB6376, PB6377, PB6331, PB6538, PB6423, PB6381, PB6391, PB6393, PB6392) on main 6df66cac2e and is staged for the train lane. Nothing of the predecessor is
lost: every note it landed on its branch is landed again on the successor. The resume unit of 2026-12-08 decided it,
so `prune_worktrees.py --apply --abandon worktree-wf_31376f43-8da-2` may remove the worktree and branch once this record is on main.
