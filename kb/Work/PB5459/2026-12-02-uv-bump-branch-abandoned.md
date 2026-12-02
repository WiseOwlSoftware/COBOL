# PB5459: the uv-bump branch is superseded by the PB5459 finisher branch (resume unit, 2026-12-02)

This file stands beside the note (CLAUDE.md rule 8); the note's body is unchanged.

`toolchain-bump-uv-0.13.12` ABANDONED: superseded by `worktree-wf_1962b259-690-1` (wave 20262276 group A, report
w20262276a-PB5459-report.md, READY at e75423da93). That branch's commit 31e75563c4 is a cherry-pick of this branch's one
unlanded commit 99d445ed61 (uv 0.13.12 in `toolchain.env` and `scripts/cloud/setup-env.sh`), and its DEVLOG entry folds
in this branch's pending entry. Landing both would add a second DEVLOG entry for one change. The earlier decision in
2026-12-02-uv-bump-rides-a-train.md (land with the next train) is replaced: the bump lands through the finisher branch.
