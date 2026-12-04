# PB6308: the two red trains of the first branch abandoned (resume unit, 2026-12-03 night)

This file stands beside the note (CLAUDE.md rule 8). Once `worktree-wf_d4ca7bff-d2b-1` was abandoned
(`2026-12-03-first-branch-abandoned.md`), the two shelved trains that carried it became DECISION rows:

- `train-20261203T174236Z` ABANDONED: `git cherry origin/main` lists only d4ca7bff's four commits (43e14dc8c0, dd420c6a0c,
  c6df97cb87, ed06d13477) beyond main. Its other member, PB6721, landed through train-20261203T174236Z-b1. The finisher
  `worktree-wf_bcfd9bc6-898-1` replays the four commits.
- `train-20261203T174236Z-b2` ABANDONED: the red subset train of d4ca7bff alone. It carries the same four commits and nothing else.

PB6308, PB5908 and the PB6257 step land through `worktree-wf_bcfd9bc6-898-1`, which the train lane carries.
