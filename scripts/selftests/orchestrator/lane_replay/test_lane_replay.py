#!/usr/bin/env python3
"""Cases of lane_replay.py: the recorded incidents replayed against the train lane (each `scripts/orchestrator/testdata/lane_replay/*.json` must hold),
the crash sweep over every phase and effect of `train_lane.PHASE_EFFECTS` (no failure), and the sweep's teeth: a lane that
launched a gate without first reading whether that launch already happened is caught.
Run: python scripts/self_tests.py --only scripts/selftests/orchestrator/lane_replay/test_lane_replay.py"""
from __future__ import annotations

import sys
from pathlib import Path

import selftest_cases
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

lr = selftest_cases.subject(__file__)   # scripts/orchestrator/lane_replay.py
import train_lane as tl  # noqa: E402

INCIDENTS = Path(lr.__file__).resolve().parent / "testdata" / "lane_replay"


def case_010_every_recorded_incident_holds(expect):
    paths = sorted(INCIDENTS.glob("*.json"))
    expect("the recorded incidents are here, the 12-12 wedge among them",
           any("20261212" in p.name for p in paths) and len(paths) >= 3, [p.name for p in paths])
    for p in paths:
        expect.equal(f"{p.stem}: replayed, every expectation holds", lr.incident(scratch_dir(f"replay-{p.stem}-"), p), [])


def case_020_the_sweep_finds_nothing(expect):
    runs, failures = lr.sweep(scratch_dir("replay-sweep-"))
    pairs = sum(len(v) for v in tl.PHASE_EFFECTS.values())
    expect("the sweep ran every kind at both points of every reached (phase, effect) pair",
           runs >= pairs * len(lr.KINDS) * len(lr.WHENS), (runs, pairs))
    expect.equal("a crash (SystemExit, OSError, a kill) before or after any effect of any phase changes nothing the lane "
                 "did: no train left open, the world as with no crash, no fault run past FAULT_MAX, no pair unswept",
                 failures, [])


def case_030_the_sweep_catches_a_lane_that_launches_twice(expect):
    """Teeth: with the launch's ensure disabled (the world says no gate ran since the phase began), a kill after the launch
    and before its event makes the next tick launch a second gate, and the sweep must say so."""
    saved = lr.World.effects

    def no_ensure(self):
        fx = saved(self)
        fx.gate_since = lambda ref, since: False
        return fx
    lr.World.effects = no_ensure
    try:
        root = scratch_dir("replay-teeth-")
        base = lr.world(root / "base", lr.SCENARIOS["green"])
        base.run()
        w = lr.world(root / "kill", lr.SCENARIOS["green"])
        w.injection = lr.Injection(tl.ts.BUILT, "launch", "after", "kill")
        w.run()
    finally:
        lr.World.effects = saved
    expect.equal("the second gate shows in the world's outcome, so the sweep's comparison fails it",
                 (base.outcome()["launches"], w.outcome()["launches"]), ([(("a", "b"), 1)], [(("a", "b"), 2)]))


def case_040_recorded_red_trains_are_searched_again_by_their_measured_mechanism(expect):
    """The acceptance figure's reading (`recorded`) over a planted measurement: a main red (C) the old search blamed on its
    member with one subset gate, and a member's own red (A) it found with two, are each located by probes alone; a
    non-observation (D) with no member named is searched through the base's gate and the halves."""
    import json
    d = scratch_dir("replay-recorded-")
    gate = {"v_kind": "RED", "gate_min": 30.0}
    trains = [
        {"train": "20261129T031339Z", "outcome": "red", "members": ["m1", "m2"], "red_member": "m1", "gates": [gate],
         "bisect_subsets": [{"gates": [{"gate_min": 1.2}]}]},
        {"train": "20261129T044350Z", "outcome": "red", "members": ["a1", "a2", "a3"], "red_member": "a3", "gates": [gate],
         "bisect_subsets": [{"gates": [{"gate_min": 20.0}]}, {"gates": [{"gate_min": 20.0}]}]},
        {"train": "20261204T071813Z", "outcome": "red", "members": ["d1", "d2"], "red_member": None, "gates": [gate],
         "bisect_subsets": [{"gates": [{"gate_min": 10.0}]}]},
        {"train": "20261205T000000Z", "outcome": "green", "members": ["g1"], "gates": [gate], "bisect_subsets": []}]
    mech = {"20261129T031339Z": "C common cause", "20261129T044350Z": "A multi-member", "20261204T071813Z": "D host"}
    (d / "trains.jsonl").write_text("".join(json.dumps(t) + "\n" for t in trains), encoding="utf-8", newline="\n")
    (d / "classified.jsonl").write_text("".join(json.dumps({"train": k, "base": k, "mechanism": v}) + "\n"
                                                for k, v in mech.items()), encoding="utf-8", newline="\n")
    got = lr.recorded(d, d / "worlds")
    expect.equal("three red trains; four recorded subset gates before; C and A take none after; D takes the base's gate and "
                 "its two halves; nobody is named with no control; the main red is MAIN RED",
                 (got["red_trains"], got["before_gates"], got["by_mechanism"]["C"]["after"], got["by_mechanism"]["A"]["after"],
                  got["by_mechanism"]["D"]["after"], got["named_without_control"], got["main_red"]),
                 (3, 4, 0, 0, 3, 0, 1))


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
