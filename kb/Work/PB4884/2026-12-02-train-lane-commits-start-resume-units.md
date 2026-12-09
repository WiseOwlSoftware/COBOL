# PB4884: a train branch's commits start resume units too (resume unit, 2026-12-02)

This file stands beside the note (CLAUDE.md rule 8); the note's body is unchanged.

The same mechanism fires on the train lane's own branches. units.jsonl, 2026-12-02: two consecutive resume units
(16:12 and 16:34 local) were chosen by `fresh_unlanded`, the first naming `train-20261203T001030Z`, a branch the train
lane built at 00:10:30Z and gated and released at 00:36:10Z while the units ran. Neither unit had anything of its own to
resume: each re-read 25 DECISION rows whose decisions were already recorded, at roughly 20 minutes and one notes landing
each. The fix the note asks for (consult the lifecycle owner, not the committer date) must also treat a branch a lane owns
(train-*, a branch the landing or review lane holds) as owned, not as an agent of a dead unit.
