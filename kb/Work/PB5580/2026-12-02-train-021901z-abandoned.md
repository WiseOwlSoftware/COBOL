# PB5580: the train branch `train-20261203T021901Z` is abandoned (resume unit, 2026-12-02)

This file stands beside the note (CLAUDE.md rule 8); the note's body is unchanged.

train-20261203T021901Z ABANDONED: its one commit (68a8ee9566) is the train's merge of `worktree-wf_0054a8b7-11a-1`
(PB5580), and that member landed through `train-20261203T041156Z` (37399c07f1, merge 84cf74d4c2, DEVLOG 4301). The merge's
second parent 2d2f3da929 is an ancestor of origin/main 84cf74d4c2, `git cherry -v origin/main train-20261203T021901Z`
lists no commit, and `git log train-20261203T021901Z --not origin/main 2d2f3da929` lists only the merge itself. Nothing
unique remains.
