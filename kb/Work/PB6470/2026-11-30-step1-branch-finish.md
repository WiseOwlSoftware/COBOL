# PB6470: the held step-1 branch is to finish, with its 1985 code re-read (resume unit, 2026-11-30)

`pb6470-step1-iocontrolbinder-w20262218c` (6124f275e9) shows as a DECISION row. No fix-lane report names it, and it
has no worktree. Its addendum `2026-11-30-step-1-held-on-code-reads.md` records the work: an ARCH-ORACLE IDENTICAL
extraction whose only red is the CODE READ LANDING audit, on 27 stored 1985 code reads.

**Decision: finish.** Abandoning it would throw away finished, oracle-proven work. The remedy is already named: run
`code_reads.py plan --edition 1985`, have a reader and a refuter re-read the 27 rows, run `code_reads.py import --replace`
on the branch, then merge main and gate. Its PB6473 commits are already carried by `train-20261130T165523Z`, so the
finisher's merge of main takes them once that train lands. 1985 code reads are account 2's lane, and this is
started work, so the drain allows it.

**Why now.** While it stays unlanded, the branch holds about 30 notes behind same-member collisions
(`plan_wave.py --dry-run --drain`, 2026-11-30). These include the drain finishers of PB2324, PB2312, PB6448 and PB6301.
The class of the defect is PB6517's.
