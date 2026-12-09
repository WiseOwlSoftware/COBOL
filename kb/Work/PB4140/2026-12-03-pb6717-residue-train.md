# PB4140: witness 2026-12-03, a residue train on a landed note reads "superseded"

`prune_worktrees.py` (dry run, 2026-12-03 afternoon) listed `train-20261203T150444Z` as DECISION: "w20262300t1-PB6717-report.md:
DONE, but PB6717 is already landed: superseded (its work reached main through another branch)". Its own evidence clause
says UNLANDED, 7 added files absent from main, 5 commits ahead. The branch carries PB6717's recorded residue (the
cross-references, `kb/Work/PB6717/2026-12-03-cross-references.md`), which a wave dispatched after the first landing.
The `rep.lead_terminal` arm (prune_worktrees.py `lifecycle`, line 981) runs before any uniqueness test, so a GREEN, unreviewed
train never reads WAITING FOR REVIEW and the review lane never takes it. The resume unit decided it LAND by hand
(`kb/Work/PB6717/2026-12-03-replayed-branches-abandoned.md`).
