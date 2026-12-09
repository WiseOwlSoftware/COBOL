# PB6759: owners written for three unreadable SPLIT branches; scratch detached worktrees removed (resume unit, 2026-12-07)

This file stands beside the note (CLAUDE.md rule 8); the note's body is unchanged.

`prune_worktrees.py` read three branches OWNER UNKNOWN: their reports had no account field and their waves (20262213,
20262221, 20262227, 2026-11-29/30) predate the dispatch ledger's lane field. Account 2 (`operator`) owned the whole
PB1754/PB2119 fix lane from 2026-11-28 to 2026-12-04, so each report's Status line now names `**account:** `operator``.
The finish decisions already recorded stand: PB6431 (`worktree-wf_02caab65-271-3`, 2026-11-30-split-branch-finish.md),
PB3236 (`worktree-wf_719c2b9f-32b-1`, 2026-12-01-split-branch-finish.md) and PB2248 (`worktree-wf_dd592772-57f-2`,
2026-12-01-57f-2-blocked-finish.md). Without an owner, no lane could plan their finishers for a week.

Five detached scratch worktrees (no branch, no commit of their own unreachable from main except the backend prototype)
were removed with `git worktree remove`: `.claude/worktrees/acct1-plan` (0c0a1f762a, on main, clean),
`scratch/pb6832-w2/base` (ff28484b09, on main, clean), `scratch/w20262371/r/base` (70b5f0184e, on main, clean),
`scratch/pb6811/oldwt` (c244fa45f2, on main; its one edit was two `WODBG` debug prints in CobolErrorStrategy.cs) and
`scratch/designs/backend-proto` (581094b699, a never-pushed prototype merge of train-perf1 for the D1 backend question,
which the owner decided 2026-12-05; the design notes beside it in scratch/designs are kept).
