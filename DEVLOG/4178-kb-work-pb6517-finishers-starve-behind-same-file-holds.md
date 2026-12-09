## Entry 4178 — 2026-11-30 06:27 PST — kb/Work PB6517: finishers starve behind same-file holds

The resume unit of 2026-11-30 filed PB6517. A dry run of `plan_wave.py` showed 113 of the 114 waiting notes held by
same-file collisions with in-flight, bounced or DECISION branches, most of them through `Directory.Build.props`. This
is why 21 DECISION rows that successive resume units decided FINISH were never planned. The unit also abandoned
`train-20261130T100000Z` (`prune_worktrees.py --apply --abandon`), as already recorded in PB6495.

