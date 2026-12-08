## 2026-12-08 - the SPLIT predecessor branch is abandoned

`worktree-wf_02caab65-271-3` ABANDONED: superseded by `worktree-wf_4bbfdd19-d75-3` (wave 20262381 group C, report `w20262381c-PB6431-report.md`, status READY,
account `operator`), which redid PB6431 from scratch on main 6df66cac2e and is staged for the train lane. Nothing of the predecessor is
lost: every note it landed on its branch is landed again on the successor. The resume unit of 2026-12-08 decided it,
so `prune_worktrees.py --apply --abandon worktree-wf_02caab65-271-3` may remove the worktree and branch once this record is on main.
