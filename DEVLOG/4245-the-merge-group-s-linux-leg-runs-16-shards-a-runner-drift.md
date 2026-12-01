## Entry 4245 — 2026-12-01 13:35 PST — The merge group's Linux leg runs 16 shards: a runner-drift partition's time follows how many its shard runs at once

kb/Work PB6613. After PB6592, merge groups 46646002841 and 46694281132 took 13.4 and 14.5 minutes with Linux the critical path.
The shards' trx show a `BothRunnersVerdictDriftTests_P*` partition at 195 s in a shard running two of them and 375-383 s in
shards running three, so the partitions are not a fixed floor (the earlier "64 partitions" plan would not help): the shard's
processors are shared. Linux goes from 12 to 16 shards, two partitions each; the committed weights deal 16 within 1.10x.
The deal (`TestWeights.Deal`) now spreads every partitioned family (`X_P<k>`) by count, the floor or ceiling of the family
over the shard count in each shard: longest first over the weights alone had put three runner-drift partitions in one
16-way shard and one in another, since a partition's measured weight records how many siblings shared its shard.
DESIGN-test-build-ci.md sections 1.4, 3.11.1 and 3.17.6 updated with the measurement and the job budget (about 56 of 60 for two full
groups).

