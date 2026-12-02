# PB6388, 2026-12-02: the superseded train

This file stands beside the note (CLAUDE.md rule 8); the note's body is unchanged.

`train-20261202T115221Z` ABANDONED, superseded: it merged two members, and other branches carry every commit it adds beyond its
train merges. `git cherry` shows the PB6552/PB6543 commits (83d44d749a, e56669aa05) are carried by
`train-20261202T130428Z-b2` (WAITING FOR REVIEW). The PB6388 commits (604db882ad, 2854bd4471, e172c32f8a, 45735d826a,
170b699997, 7337d2ca25) are carried by `worktree-wf_8f89a62f-e55-1` (IN FLIGHT), which also replays the re-train
`train-20261202T115221Z-b1`. The train holds nothing that main needs and that those two branches do not already carry
(resume unit 2026-12-02, `prune_worktrees.py` DECISION row).
