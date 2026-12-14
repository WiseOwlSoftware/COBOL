# PB6581 - the first merge group inside the target (2026-12-14)

Merge group run 49325844876 (pull request 2780) took 11 minutes 14 seconds, and its pull request went from enqueued
to merged in 13 minutes 5 seconds. The three groups before it took 22.3 to 23.0 minutes, set by the Windows script
self-tests' first shard; that leg and the Linux self-tests were dealt into shards (PB7164) after the two longest
self-test files were cut (PB7166). The job times are in `kb/Work/PB7164/2026-12-14-the-first-merge-group-measured.md`.

This note's criterion is five consecutive merge groups with a wall under 12 minutes and an enqueued-to-merged median
under 15. This is the first of the five, so the note stays open until the count is read from
`landing_measure.py summary`.

The margin is 46 seconds. The wall is now `changes` (1.5 minutes), `Linux generated targets` (1.2), the slowest Linux
test shard (8.2) and `ci-gate` (0.3). Shard 12/16 ran 7.7 minutes in run 49277044832 and 15.9 in run 49224091437, so
a slow runner on one shard puts a group past 12. The remaining lever this note already names is the Linux shard
count.

`ci_bounds.py --durations` reads GREEN on the landed tree, and the audit partition is held by
`gate_audits.ci_audit_group_findings`.

## The group after it

Merge group run 49340045610 (pull request 2781) was red on a flake in a script self-test (PB7169) and took 14 minutes
55 seconds, so it is no group of the five. Its wall was one Linux test shard, 4/16, at 744 seconds against 353 in the
group before, and 220 of those seconds were that shard's restore of the package cache, before any test started. The
other fifteen shards ran 5,744 seconds in sum against 5,711. A slow restore on one shard is enough to put a group past
12 minutes.
