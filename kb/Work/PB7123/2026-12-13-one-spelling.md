# PB7123 — one spelling of a check, the probe's

**What landed.** The one thing the built note left: a check had two spellings, `land_lane.check_name` for the landing
lane's red checks and `probe.check_of` for the train lane's search. `scripts/probe.py` (`check_of`, `audit_check`,
`split`, `by_assembly`, `hosted`, `AUDIT`, `SELFTEST`, `STEP`, `HEADS`, `SEP`) is the one home: a check is
`<head>::<what>`, the head an assembly or one of `HEADS`. `scripts/orchestrator/land_lane.py` (`red_checks`,
`record_checks`, `cause_text`, `step_kind`, `red_facts`) has no spelling and no check kinds of its own: `check_name`
and its `SELFTEST`, `AUDIT` and `STEP` are deleted, and a failed step's check kind is the probe's head.

`probe.run` starts a test host only for a head that names an assembly (`hosted`). A `selftest::` or `step::` check
handed to it is answered UNOBSERVED, where the old filter (every head but `audit`) would have started a host named
`selftest`.

**Witness.** `scripts/selftests/orchestrator/land_lane/test_red_checks.py` case_011: the lane has no `check_name` and no
kinds of its own; each red check of a planted run (a self-test job with no verdict file, a CI-only step, an audit) reads
back through `probe.split` with a head of `probe.HEADS`; `probe.hosted` keeps only the assembly's cases. RED on the
sources before the change (`module 'probe' has no attribute 'SELFTEST'`).

**Left.** Nothing to build. The acceptance figure on live reds (the share of INFRA reds that name a machinery step) is
read from `landing_measure.py summary`'s reds when a merge group next goes red: none has since the classifier landed.
