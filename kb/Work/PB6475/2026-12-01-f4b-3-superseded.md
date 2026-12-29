# PB6475: `worktree-wf_af12e80d-f4b-3` is superseded by `worktree-wf_b1c3551b-824-1` (resume unit, 2026-12-01)

This file stands beside the note (CLAUDE.md rule 8); the note's body is unchanged.

Wave 20262255 group A (report `w20262255a-PB6475-report.md`) cherry-picked PB6475's two commits onto main d3e23f0a43.
`git cherry -v worktree-wf_b1c3551b-824-1 worktree-wf_af12e80d-f4b-3` shows both commits `-` (a8027d1361 as 506ff68a36,
a1c7318b9b as 6accd07611): every change of the older branch is on the finisher, which waits for the train lane.

worktree-wf_af12e80d-f4b-3 ABANDONED: superseded by `worktree-wf_b1c3551b-824-1`, which carries all its work; PB6475 lands
through that branch. `prune_worktrees.py --apply --abandon worktree-wf_af12e80d-f4b-3` once this file is on main.
