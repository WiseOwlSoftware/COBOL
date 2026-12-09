# PB5553 - it fired again (nightly 2026-11-30)

Nightly run 46527636321: `=== SHARD SPREAD: 1.32x WITHIN ... unweighted work 0.13 of a mean shard (> 0.10; run 46495481476,
Linux: 119 class(es) the weights file does not name, 211 s ...` and the job ended RED, as this note predicted. The weights
were regenerated in kb/Work PB6569's branch (`shard_weights.py generate`: 1370 classes from 6 observations; the report then
read 1.41x WITHIN, unweighted 0.00). The note's question (a typical weight for an unknown class, spread across shards)
stays open and is the root: the next red is days away.
