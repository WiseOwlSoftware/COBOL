# PB6728: the resume unit's DECISION rows of 2026-12-04 20:35 (local)

This file stands beside the note (CLAUDE.md rule 8). `prune_worktrees.py` (dry run at main 4c437e7986) listed 11 DECISION
rows. The decisions of the earlier files stand for all of them but one new row:

| Branch | Evidence | Decision |
|---|---|---|
| `worktree-wf_b7a0870d-813-1` | w20262320a (SPLIT, PB6712). Wave 20262327 group A (report `w20262327a-PB6712-report.md`, READY) cherry-picked all five of its commits onto main 7f3b1fec0d as `worktree-wf_a321fd7b-cd7-1` (693a6da5db, 0bd0952752, 164a4c8b6d, 5e3d5ca482, 270756b6eb). `git cherry -v worktree-wf_a321fd7b-cd7-1 worktree-wf_b7a0870d-813-1` marks four patch-equivalent; the fifth, c36e26c964, replays as 0bd0952752 with the same file list (`git show --stat`), differing only by the one conflict the report records (`EditionCitationNetDriftTests.cs` InlineData, both sets kept) | `worktree-wf_b7a0870d-813-1` ABANDONED: superseded by `worktree-wf_a321fd7b-cd7-1`, which carries all five of its commits and whose READY report stands for the train lane |

The three READY branches `worktree-wf_2c81f5dd-64d-1` (PB6711, PB6714), `worktree-wf_b7a0870d-813-2` (PB6762) and
`worktree-wf_fad0fe2b-483-1` (PB6763) are members of `train-20261205T033101Z` (merges 3679120443, 261dd50acd, 4dae16d957),
whose gate is running: they land through it (TRAIN). The other seven DECISION rows keep their recorded FINISH decisions
(PB6448, PB6431, PB6331, PB6312, PB3236, PB5575, PB2248 notes and the earlier files beside this one).
