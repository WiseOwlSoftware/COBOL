# PB6728: the night resume unit's DECISION rows of 2026-12-03

This file stands beside the note (CLAUDE.md rule 8). `prune_worktrees.py` (dry run at origin/main ecf7017326) listed 22
DECISION rows. Twenty are rows that `kb/Work/PB6728/2026-12-03-resume-decisions.md`, `-afternoon.md` and `-evening.md`
already decided; those decisions stand. The two new rows:

| Branch | Report | Decision |
|---|---|---|
| worktree-wf_d4ca7bff-d2b-1 | w20262305b (SPLIT; train 174236Z-b2 RED) | ABANDONED: replayed by worktree-wf_bcfd9bc6-898-1 (`kb/Work/PB6308/2026-12-03-first-branch-abandoned.md`) |
| worktree-wf_fd7670df-b20-1 | w20262306a (READY) | TRAIN (PB6713): its report is READY at its tip 0c86f4ce3d, so the train lane carries it; it fixed train 160940Z-b1's ratchet red (two-arm Cite count 690 against 689) |

The same unit wrote `pb6183-prose-hold`'s READY report (`w20262312a-PB6183-report.md`, tip bca92dcf94), so the train lane
gates it: its own gate's red was host-exhausted (PB6643).
