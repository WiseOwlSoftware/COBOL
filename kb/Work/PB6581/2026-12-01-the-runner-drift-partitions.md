**2026-12-01, the measurement after the audits matrix, and the next critical path (wave 20262241 group B).** The first
landing (merge b33d98d0c1, DEVLOG 4212) took `audits` off the critical path: in the four merge groups after it the five legs ran
1.5-6.1 min (run 46597412824, docs only: wall 7.1 min, `audits (views)` 6.1 the longest). A merge group that runs the test
matrix is still 22-27 min (runs 46596279186 at 27.0 and 46596561547 at 23.2; before the first landing 46590722509 at 26.8
and 46573833195 at 26.3), and the note's first measurement had missed it: its four runs were the matrix-light ones.

**The cause, read from the trx of runs 46596279186 and 46596561547** (`shard_weights.class_seconds` per shard): each
shard's `Conformance, this shard` step is as long as the one `BothRunnersVerdictDriftTests_P<k>` partition it holds.
Run 46596561547, Linux shard: partition seconds / step seconds 512/520, 404/410, 519/527, 380/386, 301/305, 556/563,
430/437, 583/591; Windows 728/735, 700/707, 687/694, 686/693, 670/677, 653/660, and shard 7 held two (748 and 747) for a
753 s step. The family is 33 % of a CI shard's work on both OSes (Linux 3,685 of 11,115 s; Windows 5,619 of 17,113 s)
and 44 % of the Conformance leg, in 8 partitions of 300-750 s. By DESIGN-test-build-ci.md section 3.11's rule a
partition stays under its host's ideal wall while P >= T x share; a CI shard is a host of 1/N of the population on T
processors, so P >= N x T x share = 8 x 4 x 0.33 = 11 on Linux (9 on Windows), and 32 x 0.44 = 15 on the gate host.
Eight broke both.

**The fix.** `BothRunnersVerdictDriftTestsBase.Partitions` 8 -> 32 (24 one-line partition classes on the existing slot
ladder), the floor 16 held by `ConformancePartitioningDriftTests.TheRunnerDriftComparison_KeepsItsMeasuredPartitionFloor`,
section 3.11 states the CI-shard form of the rule. `tests/_shared/test-weights.json` keeps main's measurement and deals
the family's measured 4,911.6 s evenly over its 32 partitions (153.5 s each, the file's `source` says so) until the next
generate measures them: a full regeneration from the two runs above put the preflight classes at 16.6 s, over the build
targets audit's 15 s budget, so it is left to the nightly's STALE trigger. The sibling sweep over
every class of the two runs: after the split the heaviest class of any shard is `SequencePointCoverageDriftTests` (258 s,
Windows) against a Windows shard's ideal of about 611 s and a Linux one's of about 347 s, so no other family or class is
a shard's floor.

**Still open, and why the note stays open.** The Done needs five merge groups under 12 min. A matrix merge group's Linux
shard is about 4 min of fixed cost (checkout, toolchain, restore, build 85-150 s, upload) before its tests, and a Windows
shard runs at all only where the store ref holds no pass at the merged tree's key; in both train merge groups after the
first landing (PRs 2235, 2236) every Windows shard ran (18-24 min each). Train 20261201T064147Z was merged with main
after its gate (cc0f357602, `enqueue.py`), which would leave the merged tree's key with no pass; that cause is not
verified here. It is the landing path's (kb/Work PB6580's driver gates the tree it lands), and this note's next
measurement reads it.
