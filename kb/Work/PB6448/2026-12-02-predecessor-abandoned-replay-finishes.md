# PB6448: the predecessor branch is abandoned, the replay finishes after two 1985 re-reads (resume unit, 2026-12-02)

This file stands beside the note (CLAUDE.md rule 8); the note's body is unchanged. It replaces the 2026-11-30 decision
that `worktree-wf_3f84eda1-74d-4` is to finish.

worktree-wf_3f84eda1-74d-4 ABANDONED: wave 20262277 group B replayed its three commits onto main 9da03345c3 as
`worktree-wf_0054a8b7-11a-2`. `git range-diff 35fa43bc4f~3..35fa43bc4f 245b9a4053~3..245b9a4053` pairs all three: 2 and 3
are identical (`=`), and 1 (3eb3d39078 → 160bcf36e5) differs only by the conflict resolution against PB6464's
`ValueLiteralScreen.cs` and main's `binder-member-readers.json` that report `w20262277b-PB6448-report.md` describes.
Nothing unique remains on the predecessor.

`worktree-wf_0054a8b7-11a-2` (head f6ce27f1a1, report BLOCKED) is to FINISH. It waits on one step of the 1985 code-read lane: a reader and a
refuter re-read `1985-SR-VI.5.9.3-1` and `1985-GR-VI.5.15.6-4` at their new sites on that branch, then
`code_reads.py import --replace` (see `2026-12-02-replayed-waits-on-two-1985-re-reads.md` on the branch). After that step a
finisher re-gates the branch and it lands. Do not abandon it: no other branch carries this work.
