# PB6728: the resume unit's DECISION rows of 2026-12-04 06:00 UTC

This file stands beside the note (CLAUDE.md rule 8). `prune_worktrees.py` (dry run at origin/main 44d61f6cb4) listed 24
DECISION rows. This unit ran `--apply --abandon worktree-wf_af12e80d-f4b-2`, which `2026-12-04-resume-decisions-e.md`
decided ABANDONED (PR #2373 merged). The decisions of the earlier files stand for every other row but one new one:

| Branch | Evidence | Decision |
|---|---|---|
| `train-20261203T233643Z-b1` | its two members landed through its siblings: `worktree-wf_bcfd9bc6-898-1` (PB5908) through `train-20261203T233643Z-b2` (PR #2368) and `worktree-wf_fd7670df-b20-1` (PB6713, `status: landed`) through `train-20261203T233643Z-b3` (PR #2372, DEVLOG 4349); the PB6713 goldens and diagnostics manifests are on origin/main; its pending DEVLOG files are stamped there as 4349 and 4345 | ABANDONED |

`train-20261203T233643Z-b1` ABANDONED, superseded by `train-20261203T233643Z-b2` and `train-20261203T233643Z-b3`, which
landed both of its members' work.
