## 2026-12-08 - the SPLIT predecessor branch is abandoned

`worktree-wf_31376f43-8da-3` ABANDONED: superseded by `worktree-wf_4bbfdd19-d75-2` (wave 20262381 group B, report `w20262381b-PB6312-report.md`, status READY,
account `operator`), which cherry-picked its nine landed notes (PB6312, PB6313, PB6421, PB6532, PB6533, PB6535, PB6554, PB6555, PB6557) on main 6df66cac2e and is staged for the train lane. Nothing of the predecessor is
lost: every note it landed on its branch is landed again on the successor. The resume unit of 2026-12-08 decided it,
so `prune_worktrees.py --apply --abandon worktree-wf_31376f43-8da-3` may remove the worktree and branch once this record is on main.
