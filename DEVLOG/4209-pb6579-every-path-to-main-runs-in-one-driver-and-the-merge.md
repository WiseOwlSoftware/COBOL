## Entry 4209 — 2026-11-30 20:38 PST — PB6579: every path to main runs in one driver, and the merge queue gets under 15 minutes

The owner: "Each path to main should run sequentially, not wait indefinate time for some random other process to detect
its waiting and pick it up", and fix the merge-queue time. Decided: one driver process per train (or solo-eligible
branch) runs build, gate, release, review, finisher rounds, enqueue and the merge watch back to back (PB6580, which
absorbs PB6578). The polling lanes only resume a driver that died. The merge group's critical path, an `audits` job
running about a dozen steps in series for 14-15 minutes, is split into parallel jobs with more shards (PB6581). Both
are in cluster PB6561, so the campaign-only loop builds them next.

