# PB6606: the train `train-20261201T213143Z` and its bisect legs `-b1`, `-b2` are abandoned (resume unit, 2026-12-01)

This file stands beside the note (CLAUDE.md rule 8); the note's body is unchanged.

`train-20261201T213143Z` merged three members: `worktree-wf_9fe2b146-81c-2` (PB6618, merged tip 366a7a0cec),
`worktree-wf_9fe2b146-81c-3` (PB6626, d3fd55f15a) and `worktree-wf_af12e80d-f4b-5` (PB6606, 4524403ac4). Its bisect legs
`-b1` (81c-3, f4b-5) and `-b2` (f4b-5) replay subsets of the same members. `git log origin/main..<train>` lists only the
train's own merge commits, no other commit, and `git merge-base --is-ancestor` reports all three member tips on main at
5c6064908b: PB6618 and PB6626 landed in `train-20261201T221138Z` (DEVLOG 4251), PB6606 in `train-20261201T225130Z`
(DEVLOG 4253). The "added files absent from main" the lifecycle lists are those members' `DEVLOG/pending-*` entries,
which main carries stamped.

`train-20261201T213143Z` ABANDONED: a train whose three members are all on main; it carries nothing else.
`train-20261201T213143Z-b1` ABANDONED: a bisect leg replaying two members that are on main.
`train-20261201T213143Z-b2` ABANDONED: a bisect leg replaying one member that is on main.
`prune_worktrees.py --apply --abandon <branch>` for each once this file is on main.
