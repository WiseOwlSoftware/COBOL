# PB6581 - after PB6592: the Windows shards are the critical path (2026-12-08, wave 20262381 group A)

PB6592 (one CI leg for the runner-drift family) and PB6613 (Linux leg 12 -> 16 shards) are on main. `Done` is still not
met: the ten most recent matrix merge groups (`gh run list --workflow build-and-test.yml --event merge_group --status
success`, read 2026-12-08 11:25 UTC) took 14.9, 14.3, 14.6, 15.6, 10.9, 14.4, 14.2, 10.1, 15.9 and 14.6 min wall (runs
48046972739 back to 47982674585); docs-only groups 5.2-6.8 min. None of five consecutive is under 12.

**The critical path, read from the job timeline of run 48046972739 (wall 14.9 min, minutes after the run was created):**
`changes` ends at 1.1; `Windows generated targets` runs 1.1-3.1; the eight `Windows shard` jobs run from 3.2 and end
at 10.1-14.5; `ci-gate` 14.5-14.9. The Linux shards (16) end by 10.0 and every `audits` leg by 8.0, so the Windows
shards alone set the wall. Run 48042521855 (14.6 min) is the same shape: Windows shards 7.1-10.9 min each, 3.2 -> 14.2.

**Inside the slowest Windows shard (job 147412343448, 11.3 min):** checkout 26 s, toolchain 39 s, package restore 31 s,
`Build the solution` 192 s, `Unit, this shard` 173 s, `RepoDrift, this shard` 18 s, `Conformance, this shard` 187 s. A
Linux shard (job 147411910764) is checkout 15 s, toolchain 14 s, restore 15 s, build 184 s, Unit 100 s, Conformance 94 s.
So every shard of both legs pays its own 3-minute build, and a Windows shard's tests are about 6 minutes at 8 shards.

**Next step (not taken here: a job-layout change only a merge group can prove).** Either the Windows leg builds once and
every shard downloads the build output, as `Windows generated targets` already does for the generated suite (a shard
would then start its tests near 4 min and end near 10), or the Windows shard count rises until a shard's tests take
about 4 minutes (8 -> 12 by the measured 6 min per shard at 8; 3.2 + 1.6 + 3.2 + 4 puts the wall near 12, which the
build-once layout beats). The build-once layout is the one that makes the next shard count automatic, so it is the one
to build; its witness is five consecutive matrix merge groups under 12 min in this note's next addendum.
