## Entry 4218 — 2026-12-01 01:21 PST — PB6581: the runner-drift comparison in 32 partitions, the merge group's next critical path

**What the re-probe showed.** The first PB6581 landing (DEVLOG 4212) is on main and did its job: the five `audits` legs
ran 1.5-6.1 min in the four merge groups after it, and a docs-only merge group took 7.1 min (run 46597412824). A merge
group that runs the test matrix still took 23-27 min (runs 46596279186, 46596561547), as it had before (46590722509,
46573833195); the note's first measurement had read only matrix-light runs. The trx of both runs (each shard's class
seconds, `shard_weights.class_seconds`) show the cause exactly: each shard's Conformance step lasted as long as the one
`BothRunnersVerdictDriftTests_P<k>` partition it held (Linux 301-583 s against steps of 305-591 s; Windows 653-748 s
against 660-753 s). The family is a third of every CI shard's work in 8 partitions.

**The fix, at the rule's one home.** DESIGN-test-build-ci.md section 3.11 already sets a partition count by P >= T x the
family's share of the leg; it now states the CI-shard form (a shard is a host of 1/N of the population on T processors,
so P >= N x T x share: 11 on Linux's 8 shards of 4, 15 on the 32-way gate host). `BothRunnersVerdictDriftTestsBase.Partitions`
is 32 (24 one-line classes on the existing slot ladder; `TestPartitionAudit` proves the cover), held at a floor of 16 by
`ConformancePartitioningDriftTests.TheRunnerDriftComparison_KeepsItsMeasuredPartitionFloor`. The weights file keeps
main's measurement and deals the family's 4,911.6 s over its 32 partitions (153.5 s each, stated in the file's `source`),
four to each Linux shard, until the next generate measures them. A full regeneration from the two runs was tried first
and refused by `gate.py --audits-only` (BUILD TARGETS: the preflight classes weighed 16.6 s against a 15 s budget), so it
was dropped rather than the budget raised.

**Landing after PB6582.** kb/Work PB6582 (DEVLOG 4216) made the same 8 -> 32 split from the suite's growth and lands
first; this branch merged its head and keeps one `Partitions` summary, one design-table row and one weights `source`
naming both notes. What this entry adds on top of it is the floor of 16, its drift test and section 3.11's CI-shard form.

**Sibling sweep.** Every class of both runs against the shard's ideal wall after the split: the heaviest is
`SequencePointCoverageDriftTests` (258 s, Windows) against about 611 s (Windows) and 347 s (Linux), so no other family or
class floors a shard.

**Still open.** The Done (five merge groups under 12 min) is measured after this lands. Both train merge groups after the
first landing ran every Windows shard (18-24 min), which the landing path decides (kb/Work PB6580), not this change.

