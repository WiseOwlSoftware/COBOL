# PB6388: the SPLIT branch and its replayed predecessors are abandoned; PB6388 landed (resume unit, 2026-12-03)

This file stands beside the note (CLAUDE.md rule 8); the note's body is unchanged. It replaces the finish decision of
`2026-12-02-e55-1-finish.md`, which an earlier resume unit wrote before the work landed.

PB6388 landed through train 20261202T170841Z (03398dbbed, the merge of `worktree-wf_e488d052-5db-1`, the finisher of
`worktree-wf_8f89a62f-e55-1`), DEVLOG 4282. Every commit subject of the branches below is on origin/main: the refactor
(1f3c28f168, f6d36f87fe), the drift pictures (b105a332f8), the Landing section (bd5f0400cd), and the finisher's re-site of
GR-7.3.14.4-4 (1563309b8b). Nothing unique remains on any of them.

- `worktree-wf_8f89a62f-e55-1` ABANDONED: superseded by its finisher `worktree-wf_e488d052-5db-1`, landed (DEVLOG 4282).
- `worktree-wf_bcff6b2b-23b-3` ABANDONED: replayed by `worktree-wf_8f89a62f-e55-1`, whose work is on main.
- `train-20261202T115221Z-b1` ABANDONED: a bisection train whose commits all replay into the landed PB6388 work.
- `train-20261202T130428Z-b1` ABANDONED: a bisection train whose commits all replay into the landed PB6388 work.
- `train-20261202T130428Z-b3` ABANDONED: a bisection train whose commits all replay into the landed PB6388 work.
