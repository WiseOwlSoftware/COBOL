# PB6385: `worktree-wf_31376f43-8da-4` and its train replay are superseded by `worktree-wf_af12e80d-f4b-1` (resume unit, 2026-12-01)

This file stands beside the note (CLAUDE.md rule 8); the note's body is unchanged.

Wave 20262252 group A (report w20262252a-PB6385-report.md, "finish of w20262246d") replayed every commit of
`worktree-wf_31376f43-8da-4` (head 394ca445d0) onto a99ded3b95. `git cherry worktree-wf_af12e80d-f4b-1
worktree-wf_31376f43-8da-4` shows five `-` and two `+`; the two `+` (8e6e9b949a PB6543 page size / WeightedKeyOrder,
944870c978 DEVLOG pending entry) are on the finisher as bd85609dd5 and 756d809669, conflict-resolved, and the finisher's
tree carries `IO/WeightedKeyOrder.cs` and `StorePageSizeDriftTests.cs`.

`worktree-wf_31376f43-8da-4` ABANDONED, superseded by `worktree-wf_af12e80d-f4b-1`, which carries its seven commits.
`train-20261201T130543Z` ABANDONED, superseded by `worktree-wf_af12e80d-f4b-1`: it only replays `worktree-wf_31376f43-8da-4`.

`worktree-wf_af12e80d-f4b-1` (head 2765401835, SPLIT; its train 20261201T184213Z went red) **is to finish**:
plan_wave.py plans its finisher.
