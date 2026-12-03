# PB5648: `worktree-wf_7ad07ffe-10a-2` is abandoned (resume unit, 2026-12-03)

This file stands beside the note (CLAUDE.md rule 8); the note's body is unchanged.

`worktree-wf_7ad07ffe-10a-2` ABANDONED: superseded by `worktree-wf_0d38d17f-b52-1`, which carries PB5648's newest report
(w20262289a-PB5648-report.md). `git cherry` shows every commit of the old branch patch-equivalent on the new one except two,
and both were redone there after its cherry-pick onto 3c0ce93063 (735a31d8c8 rewrites the PublicAPI order and the
cite-resolve baseline; 856e4e9e7d is the canonical-citations commit). Its files absent from main
(NativeArithmeticOperations.cs, the pb5648 and pb6353 goldens) are all on the new branch.

`train-20261203T031552Z` ABANDONED for the same reason: its work reaches main only through the old branch, which replays it,
and the new branch carries the same absent files.
