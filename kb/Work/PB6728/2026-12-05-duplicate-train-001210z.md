# PB6728: account 2's duplicate train of account 1's branch ABANDONED (2026-12-05)

This file stands beside the note (CLAUDE.md rule 8).

`train-20261205T001210Z` ABANDONED, replayed by `worktree-wf_37bfdf80-1fa-1`.

Account 2's train lane built `train-20261205T001210Z` (tip `3320af653b`) one second after account 1 built
`train-20261205T001209Z` of the same branch, `worktree-wf_37bfdf80-1fa-1` (tip `aa4ef8e785`). Account 1 owns that branch,
and account 2 had HELD it for account 1. Account 2's train was gated twice and both gates read NOT RUN, so it measured
nothing. Its work rides account 1's train. It holds no commit of its own: `git log --no-merges train-20261205T001210Z
^origin/main ^worktree-wf_37bfdf80-1fa-1` lists nothing (exit 0, run 2026-12-05 after `git fetch`, origin/main
`7b05c61dc7`).

The cause is kb/Work PB6759: the train lane did not know which account owns a branch. See
`kb/Work/PB6759/2026-12-05-train-lane-duplicate.md`.
