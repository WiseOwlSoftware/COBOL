# PB6728: the resume unit's DECISION rows of 2026-12-04 03:40 UTC

This file stands beside the note (CLAUDE.md rule 8). `prune_worktrees.py` (dry run at origin/main 79d7b24e6b) listed 25
DECISION rows. Twenty-three were decided by the earlier files beside this note, and those decisions stand except for
`worktree-wf_ca67efa7-47d-1`, which new evidence changes (below). The two new rows and the one change:

| Branch | Evidence | Decision |
|---|---|---|
| `worktree-wf_26b0b935-cca-1` | w20262314a (READY, HEAD c49fd54851 = branch tip), PB2622 group with PB6712, PB6723, PB6322, PB6321 | TRAIN (PB2622): its report is READY at its tip, so the train lane carries it |
| `train-20261203T233643Z` | gate RED (w20262314t1, run 000001-20261203T234250Z); bisected into `-b1` (PB5908 + PB6713, red), `-b2` (PB5908, DONE) and `-b3` (PB6713, gating) | ABANDONED |
| `worktree-wf_ca67efa7-47d-1` | all six of its commits are on `worktree-wf_26b0b935-cca-1` by subject; w20262314a says it was cherry-picked there | ABANDONED (was FINISH) |

`train-20261203T233643Z` ABANDONED, superseded by its bisection trains. PB5908 (`worktree-wf_bcfd9bc6-898-1`) lands through
`train-20261203T233643Z-b2`, and PB6713 (`worktree-wf_fd7670df-b20-1`) through `-b3` once its gate settles. The two members
no bisection train carries keep READY reports at their tips, so the train lane re-trains them: PB6711
(`worktree-wf_4c63b440-d3a-2`, w20262302b) and PB6744 (`worktree-wf_26b0b935-cca-3`, w20262314c).

`worktree-wf_ca67efa7-47d-1` ABANDONED, replayed by `worktree-wf_26b0b935-cca-1`. Its PB6723 and PB6322 work lands through
that branch, so it gets no finisher of its own and stops holding its members in the partition.
