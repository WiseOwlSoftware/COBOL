## Entry 4512 — 2026-12-08 02:59 PST — kb/Work PB6910 filed: a RepoDrift hang on Linux shard 16 and the evidence its timeout discarded; PB6853 gets PB6904's four lint gaps

The merge group of PR #2526 (run 47991198615) lost Linux shard 16: its `RepoDrift, this shard` step ran for 31 minutes
with no output, and the job's 30-minute timeout ended it. The timeout also skipped the upload step, so no TRX, harness log
or job log survives. The landing lane's `classify_red` called it INFRA and the pull request was re-queued once. PB6910
records the hang and the lost evidence. Its fix shape is a step timeout below the job's on every test step of both shard
jobs, plus a dotnet blame-hang dump. The site block names the members of `scripts/inert_watch.py` that the fix may touch
(`watch`, `Watch.drain`), because `work.py check` refuses a bare file name.

`kb/Work/PB6853/2026-12-08-pb6904-leads.md` lists four constructs that PB6904 refused by hand and that the lint still
passes: a symbolic character through MOVE, CLASS THRU, relation conditions, and an item read before anything stores it.

