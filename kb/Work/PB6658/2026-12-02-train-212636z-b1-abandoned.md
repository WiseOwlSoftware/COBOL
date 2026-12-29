# PB6658: the train branch `train-20261202T212636Z-b1` is abandoned (resume unit, 2026-12-02)

This file stands beside the note (CLAUDE.md rule 8); the note's body is unchanged.

train-20261202T212636Z-b1 ABANDONED: its two commits are the train's merges of `worktree-wf_57ed8558-f68-3` (PB6666) and
`worktree-wf_57ed8558-f68-2` (PB6658), and both members landed elsewhere: f68-3 through `train-20261202T212636Z-b2`
(0904bf0f62, merge 442c746f09), f68-2 through `train-20261203T004141Z` (08de03f9d4, merge b5f887336f, whose DEVLOG 4295 carries the
member's `pending-odo-walk-offset-memo-record-geometry-file-status-subject.md` entry). `git cherry -v origin/main
train-20261202T212636Z-b1` lists no commit, and `git log train-20261202T212636Z-b1 --not origin/main
worktree-wf_57ed8558-f68-2` lists only the two merges. Nothing unique remains.
