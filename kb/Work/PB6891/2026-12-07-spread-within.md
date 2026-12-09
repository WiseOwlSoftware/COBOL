# PB6891 addendum 2026-12-07: the regenerated weights hold the spread within its limit

The nightly of 2026-12-07 (run 47938198583, head 15a73c31c5, which includes the weights of PR #2514 at 0eb651803b) was red
on one job only, `Shard spread`: `1.59x OVER`, measured on run 47894028637 (2026-12-07T18:43Z, head 6637e81677, before
the weights landed). The job takes the worst of the newest 8 merge-group runs of the last 24 h, so it reads the old
weights until they leave the window. Its unweighted work fell from 0.26 to 0.00 of a mean shard.

Measured over the merge-group runs carrying the new weights only (runs 47932134536, 47940426603 and 47943644932, each a
descendant of 0eb651803b): `python scripts/shard_weights.py report --hours 2` at 2026-12-07T23:42Z read
`=== SHARD SPREAD: 1.37x WITHIN (<= 1.50x) (run 47940426603, Linux: slowest test-results-Linux-shard-7 224 s, mean 163 s
over 16 shards; 3 run(s) in the last 2 h; unweighted work 0.00 of a mean shard ...) ===`. The nightly of 2026-12-08 is
the confirming run.
