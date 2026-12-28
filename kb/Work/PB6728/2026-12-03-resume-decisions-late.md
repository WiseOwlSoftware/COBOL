# PB6728: the late resume unit's DECISION rows of 2026-12-03

This file stands beside the note (CLAUDE.md rule 8). `prune_worktrees.py` (dry run at origin/main cdcd77f100) listed 24
DECISION rows. Twenty-one are rows that `kb/Work/PB6728/2026-12-03-resume-decisions.md`, `-afternoon.md`, `-evening.md`
and `-night.md` already decided; those decisions stand. `train-20261203T174236Z` and `train-20261203T174236Z-b2` were
decided ABANDONED in `kb/Work/PB6308/2026-12-03-red-trains-abandoned.md` (PR merge f958d25edd, merged); this unit ran
`prune_worktrees.py --apply --abandon` on both. The one new row:

| Branch | Report | Decision |
|---|---|---|
| worktree-wf_df8e84d4-234-1 | w20262310a (SPLIT, tip cb2a568b46) | FINISH (PB6669) |

The finisher lands what the branch holds: PB6669, PB6673, PB6661's file-key half and PB6672's first half. The oracle
reported IDENTICAL over 24124 cases, and the moved 1985 code reads are re-sited. Only PB6672's second half is left out.
It waits on the PB6745 re-reads (branch `notes-pb6745-pb6672-rereads`, in flight), so it is the next group's work. The
finisher must not hold this 135-file branch open for it. After this branch lands, PB6672 gets `blocked_by: [PB6745]`, as
`kb/Work/PB6745.md` says.
