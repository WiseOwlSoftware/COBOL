## Entry 4182 — 2026-11-30 09:12 PST — kb/Work PB4571: a second hung, evidence-less merge-group shard (PR #2200, Windows shard 2/7)

PR #2200's merge group (run 46430760608) lost Windows shard 2/7 to the job's 30-minute time limit. Its Conformance step
ran 27 minutes and uploaded nothing, so the landing lane classified the bounce UNCLASSIFIED. The finisher ran the same
shard population five times on the merged tree: 4212 passed each time in 1 to 2 minutes, with no hang. The bounce did not
come from the branch. The finding is filed beside PB4571 as `kb/Work/PB4571/2026-11-30-pr2200-windows-shard-2.md`. It is
the second hung shard on record that left no evidence. PB4571's fix (a step-level timeout, `--blame-hang`, and the
classifier reading the blame sequence) would have named the cause.

