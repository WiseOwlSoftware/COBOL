# PB5580: the train branch `train-20261203T021901Z` is abandoned (resume unit, 2026-12-02)

This file stands beside the note (CLAUDE.md rule 8); the note's body is unchanged.

train-20261203T021901Z ABANDONED: its one commit (68a8ee9566) is the train's merge of `worktree-wf_0054a8b7-11a-1`
(PB5580), and that member landed through `train-20261203T041156Z` (3e56a4ec49, PR #2324, DEVLOG 4301). The merge's
second parent 0b9800330d is an ancestor of origin/main 31d7b2ff70, `git cherry -v origin/main train-20261203T021901Z`
lists no commit, and `git log train-20261203T021901Z --not origin/main 0b9800330d` lists only the merge itself. Nothing
unique remains.
