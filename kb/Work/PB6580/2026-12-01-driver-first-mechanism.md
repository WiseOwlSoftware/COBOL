# PB6580 - first mechanism landed: the driver owns the lanes' cadence (2026-12-01, wave 20262240 A)

`scripts/orchestrator/landing_driver.py`: one detached driver per coordination directory (OS lock, resumed by the
supervisor's `ensure`), a `land` step then a `review` step, repeated every 30 s while a path is in flight (300 s idle),
each step recorded in `landing-driver/steps.jsonl` before it runs, `gaps` printing a wait above a minute between steps as a
defect. DESIGN-orchestrator-loop.md 4.9.2 describes it; `test_landing_driver.py` has seven cases.

NOT yet done (so PB6580 stays open, PB6578 is not flipped): per-PATH run records (the driver is one per coord directory, not
one per train or branch), the lanes handing work to the driver instead of also ticking from the supervisor (they still
tick as a backstop), the rolling wave starting a driver in place of its in-wave review, `landing_measure.py summary`
printing the step gaps, and DESIGN 4.9 and 17.6 rewritten around the driver rather than beside it.

**Sites:** `scripts/orchestrator/landing_driver.py` (whole: new), `scripts/selftests/orchestrator/landing_driver/test_landing_driver.py` (whole: new)
