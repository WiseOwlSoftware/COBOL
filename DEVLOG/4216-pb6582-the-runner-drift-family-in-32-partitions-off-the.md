## Entry 4216 — 2026-12-01 01:04 PST — PB6582: the runner-drift family in 32 partitions, off the merge group's critical path

After PB6581's audits split, merge groups still took 24-27 min. Their slowest jobs were Windows shards whose Conformance
step ran up to 16.6 min, against 8.5 for a neighbour in the same run (46596279186). The weights file named the cause:
`BothRunnersVerdictDriftTests_P0 … _P7` weighed 405-759 s each, because the family was cut in eighths when the suite had
89 in-suite tests and suite 85 Stage 2 brought it to 1,696. A class runs serially, so the heaviest partition was a floor
under every shard holding one (12.6 min for the heaviest).

`Partitions` is now 32, the slot ladder's length, with the 24 new classes. The weights file carries the family's measured
total spread over 32 (153.5 s each, stated in its `source` line) until the next `shard_weights.py generate`. The merge-group
wall is measured under PB6581.

