# PB6728: the resume unit's DECISION rows of 2026-12-04 04:50 UTC

This file stands beside the note (CLAUDE.md rule 8). `prune_worktrees.py` (dry run at origin/main c11aff5c74) listed 26
DECISION rows. Twenty-four were decided by the earlier files beside this note, and those decisions stand. The two new rows:

| Branch | Evidence | Decision |
|---|---|---|
| `train-20261203T214230Z-b1` | its one member `worktree-wf_bcfd9bc6-898-1` (PB5908) landed through `train-20261203T233643Z-b2` (merge ffc1751cf6, merged); its report w20262312t2 is RED ("the bisection's subset dropped a member at its merge: never gated"); its one added file, `DEVLOG/pending-w20262305b-one-lane-walk.md`, is stamped on main as DEVLOG 4345; worktree clean | ABANDONED |
| (detached) `notes-pb6739` | detached worktree at 77e17f331b, clean; PB6739 is on main (097fa52d1e) | removed (`git worktree remove`): no branch, nothing unlanded |

`train-20261203T214230Z-b1` ABANDONED, superseded by `train-20261203T233643Z-b2`, which landed its only member's work.
