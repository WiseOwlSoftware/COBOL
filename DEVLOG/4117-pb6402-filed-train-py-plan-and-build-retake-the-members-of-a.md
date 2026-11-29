## Entry 4117 — 2026-11-28 17:37 PST — PB6402 filed: train.py plan and build retake the members of a live train

Filed `kb/Work/PB6402.md` (defect, MINOR, tooling/orchestrator, process only). On 2026-11-29 UTC train `20261129T010941Z` (PB6224 and
PB2683 members) was built, fixed and released by an attended session. At 01:12Z and 01:23Z an enqueue loop unit's `train.py plan`
still listed both branches READY and `build` built trains `20261129T011212Z` and `20261129T012336Z` of the same members. Their gates
went RED on the two reds the first train had already fixed, which cost two train builds and one 43,318-test Unit run (3 m 14 s). The
note records the mechanism (READY is read from the member branch alone, not from the train branches), the second effect (a train's
fixes stay on the train branch, so the members keep the red), and the fix direction. No code changed.

