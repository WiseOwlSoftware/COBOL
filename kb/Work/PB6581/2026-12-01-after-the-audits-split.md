# PB6581 - after the audits split (2026-12-01)

merge 4302809dba (the audits matrix, eight Linux shards, two Windows self-test shards) merged 2026-12-01 07:38 UTC. The audits
legs left the critical path, but the merge groups around it took 24-27 min wall (runs 46585195167, 46590722509,
46596561547, 46596279186): each shard's Conformance step, 8.5-16.6 min on Windows, set the wall. Its cause is the
runner-drift family's eight 405-759 s partitions, kb/Work PB6582 (landed with 32 partitions). This note's Done (five merge
groups under 12 min) is measured after PB6582.
