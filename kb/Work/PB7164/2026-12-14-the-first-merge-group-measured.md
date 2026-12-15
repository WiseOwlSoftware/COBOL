# PB7164 - the first merge group of the sharded self-test legs, measured (2026-12-14)

The layout landed with pull request 2780 (merge commit 7c3cfd78c4): `linux-self-tests` in two shards,
`windows-self-tests` in six, the audits in four legs, after PB7166 cut the two longest self-test files. Its own merge
group, run 49325844876, was the first run of the layout.

**The wall: 11 minutes 14 seconds** (created 15:45:35Z, ended 15:56:49Z), against 22.3 to 23.0 minutes for the three
groups this note's table was read from. Enqueued 15:43:53Z, merged 15:56:58Z: 13 minutes 5 seconds, against 25.5
minutes for the landing before (pull request 2779: enqueued 11:33:25Z, merged 11:58:57Z).

Minutes after the run's creation at which each job ended, with the built note's prediction:

| job | ended | predicted |
|---|---|---|
| `changes` | 1.5 | |
| `audits` tree, views, lineage, citations | 3.8, 4.1, 4.2, 5.2 | 5.7 |
| `Linux script self-tests` 1/2, 2/2 | 5.0, 6.0 | 7.7 |
| `Windows script self-tests` 6/6, 4/6, 3/6, 1/6, 2/6, 5/6 | 6.4, 8.3, 8.3, 8.7, 8.7, 8.8 | 10.4 |
| `Linux post-build script self-tests` | 8.6 | |
| `Linux shard` slowest (2/16), next (12/16, 9/16) | 10.8, 10.5, 10.5 | |
| `ci-gate` | 11.2 | |

Every self-test job ended before the last Linux test shard, as the layout's rule asks, and each ended sooner than
predicted: the prediction scaled this host's seconds by the measured ratio of the old files, and the cut files ran
faster on the runners than that. The Windows test shards did not run in this group: the plan accepted the local
gate's recorded passes for every Windows target (`plan: windows_targets=[]`), and the jobs read skipped. They read
skipped in runs 49277044832 and 49224091437 too, so the walls compare like with like.

**What sets the wall now:** `changes` (1.5 minutes before any matrix job starts), then `Linux generated targets` (1.2),
then the slowest Linux test shard (8.2 minutes of run), then `ci-gate` (0.3). No self-test leg is on that path.

`ci_bounds.py --durations` on the landed tree, with the new jobs' first runs among the last 20:
`=== CI JOB DURATIONS: GREEN (20 runs a workflow, limit at least 2x the longest) ===`.
