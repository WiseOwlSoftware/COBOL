# PB5459: `worktree-wf_1962b259-690-1` is to land with the next train (resume unit, 2026-12-02)

This file stands beside the note (CLAUDE.md rule 8); the note's body is unchanged.

`worktree-wf_1962b259-690-1` (report w20262276a-PB5459-report.md, READY at e75423da93) carries the uv 0.13.12 bump
(31e75563c4, cherry-picked from the abandoned `toolchain-bump-uv-0.13.12`) and the PB5459 fix: the gate measures under
the merged tree's toolchain (`toolchain.expected`). The host already runs the manifest's uv (`uv --version`: 0.13.12), so
no operator step stands between it and a train. Train 20261203T001030Z filled N=4 from 7 READY branches without it, and
prune_worktrees reads it as DECISION once idle past 180 min.
**Decision: land** with the next train (READY branches wait for a train, kb/Work PB6357).
