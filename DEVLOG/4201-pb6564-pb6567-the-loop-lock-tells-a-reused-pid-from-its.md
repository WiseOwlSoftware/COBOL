## Entry 4201 — 2026-11-30 16:33 PST — PB6564, PB6567: the loop lock tells a reused PID from its supervisor, and the suite harness joins the campaign roots

After a CLI exit the orchestrator refused to restart: its lock named PID 34788, which Windows had handed to a new bash.
The lock is now held only while its PID is alive and that process started no later than the lock's `started_at`. One
rule serves the three readers: `LoopLock.psm1` for `orchestrate.ps1` and `stop.ps1`, and `coord.lock_held` for the
session probe and enqueue. `test_orchestrate_stop.ps1` takes over a reused-PID lock, and `coord.py --self-test` reads
one as stopped.

**PB6567.** The 1985 suite cluster (PB6561) works in `conformance-suite/harness/`, which lay outside every campaign root, so the
planner claimed none of its sites. PB6562 passed the register check on its one docs path alone. `conformance-suite`
joins `model_rules.json` `campaign.src`; PB6105's site block now claims `generate.py`. Filed beside it: PB6565 and PB6566
(the PB6563 review's leads R1-1 and R1-2) and PB6568 (a mixed site block drops its out-of-root paths silently).

