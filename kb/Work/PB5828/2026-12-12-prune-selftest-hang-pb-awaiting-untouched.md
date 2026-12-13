# PB5828: a tooling-lane gate's prune_worktrees self-test stopped as a HANG beside a whole-population gate (2026-12-12)

Measured by the review-findings finisher of branch pb-awaiting-untouched on 2026-12-12 (PST), at head b1acd39196.

- Gate run `000004-20261213T035513Z` (tooling lane, 8 changed paths, none read by `prune_worktrees.py`'s self-test
  beyond `plan_wave.py`/`reports.py`/`clusters.py` imports) ended
  `=== BUILD-LOCAL GATE: RED — SELF-TESTS HANG — ... (run 000004-20261213T035513Z) ===`:
  `self-test scripts/prune_worktrees.py --self-test: HANG in 3663.6s` (stopped by the hang detector).
- During the run `gate_slot.py status` showed child slots 18 through 32 held by one other gate's test host
  (pid 137316, the NIST and suite programs) and the host's 32 processors 99 % busy; every other self-test of the run
  took 2000 to 3600 s (`test_planner.py` 3514 s, `test_adopt_main.py` 3612 s, `self_tests.py --self-test` 3302 s).
- The same self-test at the same tree, run alone right after (`python scripts/self_tests.py --only
  scripts/prune_worktrees.py`): `GREEN in 97.1s` (host still 100 % busy, 0 s waited for places).

So the hang detector's fixed hour again reported a starved run as a hang, the shape this note records; nothing in the
branch's diff (a dict read in `plan_wave.plan_held`) reaches it.
