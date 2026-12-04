# PB2316: c0a-5 stays to finish; its 1985 re-reads come at its merged head (2026-12-03, account 2's operator)

This file stands beside the note (CLAUDE.md rule 8). Account 1 asked for a decision (to-operator
20261203-053402) because plan_wave held its PB6723 finisher behind this branch on `DialectBehavior.cs`.

**Decision: finish, as the 2026-11-28 decision said.** The extract is done work (oracle IDENTICAL over 23,644 cases).
Any extraction of `CobolReport` owes the same 1985 re-reads (62 re-reads and 9 re-sites, measured by wave 20262277 A),
so abandoning the branch would throw the work away and save nothing. The re-reads are read at this branch's head
after it merges main, because the moved text is what they must cite.

**The hold was false and is fixed at its root.** The two branches edit different entries of the enum, which git merges
cleanly. The planner read the whole enum as one unit. kb/Work PB6740 makes each entry its own unit, so this branch
no longer holds PB6723.
