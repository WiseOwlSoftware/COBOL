## Entry 4230 — 2026-12-01 04:22 PST — PB6580: the rolling wave hands each READY or DONE branch to the landing driver and reviews nothing; PB6580 and PB6578 land

The fourth and last mechanism of kb/Work PB6580 (the decision is PB6579: "Each path to main should run sequentially, not
wait indefinate time for some random other process to detect its waiting and pick it up").

**Re-probe.** On 7a82175c58 the rolling wave still reviewed a DONE return in its own slot (`wf_rolling_wave.js`
`if (r.finished) r = await reviewed(g, r)`), answered FINDINGS with its own review finishers, and held a same-file
successor until that loop ended. That made the review lane wait 5 minutes on every fresh report (`REPORT_GRACE_MIN`) for a
wave reviewer that might come, and made the survey and the planner read agent transcripts (`prune_worktrees.wave_answers`)
to know whose findings a running wave's were. The landing driver's wait read only its end conditions, so a branch returned
to an idle driver waited up to 300 s.

**Fix.** `landing_driver.py wake` writes `landing-driver/wake.json`, and the driver's wait starts the next cycle within its
5 s poll once that record changed after the cycle began. The wave reviews nothing: each READY, DONE or DISCHARGED return
runs one `cobol-locator` with `landing_driver.py wake`; the train lane gates a READY branch, the review lane reviews a DONE
one and answers its findings (the only review finisher now), the landing lane lands it. Deleted with the in-wave review:
the wave's review loop, its finished test, `predecessorEnd`/`predecessorScope`/`lastVerdict`, the args `review_fix_rounds`,
`reviewer_ceiling_min` and `requirements`; the review lane's report grace; the survey's WAVE answerer
(`wave_answers`, `findings_answerer`, `group_agents_reader`), leaving `prune_worktrees.lane_findings_file` the one rule
(the planner's `lane_findings`). The lane's reviewer prompt now asks for each campaign standing requirement, which the
wave's reviewer prompt did. Docs: DESIGN-orchestrator-loop 4.9.1, 4.9.2, the standing requirements and the plan steps;
DESIGN-test-build-ci 3.17.2; MANDATORY-PRACTICES I10 and O2; rolling-wave.md; the workstream and review skills; the wave
and enqueue unit prompts.

**Tests.** `test_rolling_wave.py` rewritten: the wave runs under node with the real `wake` against a scratch coordination
directory (24 checks; a mutation that drops DONE from `HANDED` fails 8). `test_landing_driver.py` cases 160 and 170 (a
wake ends the idle wait within one poll; a wake during a cycle leaves no wait; `wake` alone starts no driver).
`test_tick` case 005c (a wave's findings file is the lane's), `test_planner` cases 109 and 234, `review_lane.py
--self-test` (a fresh report is reviewed in the same tick).

**Registered.** kb/Work PB6580 and PB6578 landed (addenda `2026-12-01-the-wave-hands-off-to-the-driver.md`,
`2026-12-01-landed-with-the-driver.md`); no inventory row (tooling). PB6579's `Done when` is read after a day of landings.

