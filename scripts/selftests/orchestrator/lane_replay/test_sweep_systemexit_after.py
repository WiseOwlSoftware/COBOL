#!/usr/bin/env python3
"""THE SWEEP of lane_replay.py, one part (fixtures.SWEEP_PARTS):
a SystemExit injected AFTER each effect and before its event, in every scenario that calls the effect in its phase (the
OBSERVE row's in the OBSERVED runs), with the sweep's own checks.
Run: python scripts/self_tests.py --only scripts/selftests/orchestrator/lane_replay/test_sweep_systemexit_after.py"""
from __future__ import annotations

import sys

import fixtures
import selftest_cases
from standard_streams import ensure_utf8


def case_020_the_sweep_finds_nothing(expect):
    kind, when, runs, pairs, failures = fixtures.swept(__file__)
    expect(f"the sweep ran {kind} {when} every reached (phase, effect) pair, the OBSERVE row's included",
           runs >= pairs and fixtures.tl.ts.OBSERVE in fixtures.tl.PHASE_EFFECTS, (runs, pairs))
    expect.equal(f"{kind} {when} any effect of any phase changes nothing the lane did: no train left open, the "
                 "world as with no crash, no fault run past FAULT_MAX, no pair unswept; and every scenario with "
                 "ticks in which the driver does not act before each acting tick ends as with acting ticks alone",
                 failures, [])


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
