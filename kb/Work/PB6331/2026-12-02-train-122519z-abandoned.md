# PB6331: the stale train `train-20261201T122519Z` is abandoned (resume unit, 2026-12-02)

This file stands beside the note (CLAUDE.md rule 8); the note's body is unchanged.

train-20261201T122519Z ABANDONED: it carries nothing of its own. It is a local-only train worktree (head 092bf28b09,
2026-12-01 04:25 PST) that never reached the remote or a pull request. `git log --no-merges train-20261201T122519Z
^worktree-wf_31376f43-8da-2 ^origin/main` lists no commit: every commit is on `worktree-wf_31376f43-8da-2` (decided
"finish" in `2026-12-01-split-branch-finish.md`) or on main. `prune_worktrees.py` still counted it IN FLIGHT, and the
planner held every colliding group on it, so fifteen waves in a row planned nothing (kb/Work PB6642). The PB6331 work
lands through the 8da-2 finisher.
