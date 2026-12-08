# PB6183: the resume unit's DECISION on `pb6183-prose-hold` is LAND (2026-12-03, night)

This file stands beside the note (CLAUDE.md rule 8).

`prune_worktrees.py` (dry run at origin/main ba0674e7fb) listed `pb6183-prose-hold` as a DECISION row: one commit
(d847e6c4a6, wave 20262303's unit), no worktree, no pull request, no fix-lane report. It is the only row that
`kb/Work/PB6728/2026-12-03-resume-decisions*.md` had not decided.

Decision: LAND. The commit is finished work (the fix, its selftest case_25, PB5900 moved to `status: owner`, a DEVLOG pending
entry). Main does not carry it: `scripts/spec/work.py` on origin/main has no `prose_hold`, and PB5900 there is still
`status: open`, so `work.py next` still offers a note the owner holds for 2014. `git merge-tree --write-tree origin/main
origin/pb6183-prose-hold` merges clean. The enqueue unit gates it at its head and lands it through `enqueue.py land`.
