# PB6308: the first fix branch abandoned, its finisher's replay lands (resume unit, 2026-12-03 night)

This file stands beside the note (CLAUDE.md rule 8); the note's body is unchanged.

`worktree-wf_d4ca7bff-d2b-1` ABANDONED: its finisher `worktree-wf_bcfd9bc6-898-1` (wave 20262309 group A, report
`w20262309a-PB5908-report.md`) cherry-picked all four of its commits onto main 422bdd6795. `git cherry
worktree-wf_bcfd9bc6-898-1 worktree-wf_d4ca7bff-d2b-1` marks 43e14dc8c0, dd420c6a0c and ed06d13477 `-`; c6df97cb87 shows `+`
only because its `scripts/spec/data/cite-resolve-baseline.json` count conflicted and the finisher regenerated that file
(replayed as 94d847fa04). PB6308, PB5908 and the PB6257 first step land through `worktree-wf_bcfd9bc6-898-1`, which
train-20261203T200555Z carries.
