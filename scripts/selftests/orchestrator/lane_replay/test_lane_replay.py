#!/usr/bin/env python3
"""Cases of lane_replay.py: the recorded incidents replayed against the train lane (each `scripts/orchestrator/testdata/lane_replay/*.json` must hold),
that the crash sweep's case files run every kind at every point, each once (THE SWEEP and its OBSERVED runs are in
`test_sweep_<kind>_<when>.py`, one part each, fixtures.SWEEP_PARTS), and the teeth of each: a lane that launched a
gate without first reading whether that launch already happened is caught; a tick in which the driver does not act and
that reads nothing, starts work, or journals its hold twice is caught; and one that takes a lease, or gives the
train's back, is caught while the train's lease stays its own across the hold.
Run: python scripts/self_tests.py --only scripts/selftests/orchestrator/lane_replay/test_lane_replay.py"""
from __future__ import annotations

import sys
from pathlib import Path

import fixtures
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


def case_015_a_gate_that_ended_while_the_driver_did_not_act_is_read_by_the_observing_tick(expect):
    """The recorded incident (testdata/lane_replay/gate-ended-while-the-driver-did-not-act-20261212T074209Z.json): the
    train's gate ended at 08:24:39Z and was read at 08:34:22Z by the first acting tick. Replayed, the observing tick at
    08:27:14Z journals the end; with observing ticks that hold the train and read nothing, the replay fails on exactly the
    late read."""
    path = INCIDENTS / "gate-ended-while-the-driver-did-not-act-20261212T074209Z.json"
    expect.equal("replayed: read at the observing tick, inside the hold, and the train goes on to MAIN RED",
                 lr.incident(scratch_dir("replay-late-read-"), path), [])
    saved = dict(tl.OBSERVE_READS)
    tl.OBSERVE_READS.clear()
    try:
        late = lr.incident(scratch_dir("replay-late-read-blind-"), path)
    finally:
        tl.OBSERVE_READS.update(saved)
    expect("CONTROL: observing ticks that read nothing leave the end to the acting tick at 08:34, 45.5 minutes in, and "
           "the replay says so", any("expected within 60 s of 2026-12-12T08:27:14Z" in f for f in late)
           and any("minutes are 45.5" in f for f in late) and any("not journaled inside a hold" in f for f in late), late)


def case_020_the_sweep_s_case_files_run_every_kind_at_every_point_once(expect):
    """THE SWEEP runs in parts, one (kind, when) per case file (fixtures.SWEEP_PARTS), so the runner's deal spreads it:
    together they must be the whole sweep once: a kind or a point added to lane_replay is red until a part runs it."""
    here = Path(__file__).resolve().parent
    expect.equal("the sweep's case files run every kind of lane_replay.KINDS at every point of WHENS, each once, "
                 "and SWEEP_PARTS names exactly the sweep case files here", fixtures.parts_findings(here), [])
    dropped = {f: part for f, part in fixtures.SWEEP_PARTS.items() if f != "test_sweep_kill_after.py"}
    twice = {**fixtures.SWEEP_PARTS, "test_sweep_kill_again.py": ("kill", "after")}
    expect.equal("CONTROL: a part no file runs, and a part two files run, are each named",
                 (fixtures.parts_findings(here, dropped),
                  [f for f in fixtures.parts_findings(here, twice) if "each sweep" in f]),
                 (["no case file sweeps kill after",
                   "test_sweep_kill_after.py is a sweep case file SWEEP_PARTS does not name"],
                  ["test_sweep_kill_after.py and test_sweep_kill_again.py each sweep kill after"]))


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
    """The acceptance figure's reading (`recorded`) over a planted measurement: a main red (C) the retired search blamed on
    its member with one subset gate is MAIN RED from one probe of the base; a member's own red (A) it found with two is
    named from the base's probe and one per member; a non-observation (D) with no member named passes at the base, with
    each member and at the train's head, a flake. None spends a whole-population gate on attribution."""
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
    expect.equal("three red trains; four recorded subset gates before and none after; probes 1 (C), 4 (A), 4 (D); nobody "
                 "is named with no control; the main red is MAIN RED, the non-observation a flake, nothing split",
                 (got["red_trains"], got["before_gates"], got["after_gates"],
                  [got["by_mechanism"][k]["probes"] for k in "CAD"], got["named_without_control"], got["main_red"],
                  got["flake"], got["split"]),
                 (3, 4, 0, [1, 4, 4], 0, 1, 1, 0))


def case_050_the_observed_runs_catch_an_observing_tick_that_acts_or_holds_twice(expect):
    """Teeth of the OBSERVED runs: an observing tick that runs the acting step starts work while the driver does not act,
    and one that journals `held` every tick holds twice; `observed_failures` names each."""
    root = scratch_dir("replay-observed-teeth-")
    sc = lr.SCENARIOS["green"]
    base = lr.world(root / "base", sc)
    base.run()
    saved = tl.observe

    def run(name, observe):
        tl.observe = observe
        try:
            w = lr.world(root / name, sc)
            w.run(observing=lr.OBSERVING)
        finally:
            tl.observe = saved
        return lr.observed_failures(w, base.outcome(), base.faults(), name)

    def every_tick(cdir, fx, why, say):
        lane = tl.lane_dir(cdir, fx.account)
        if (st := tl.ts.open_train(lane)) is not None:
            tl.ts.append(tl.ts.journal_path(lane, st.train), fx.now(), "held", cause=tl.ts.OBSERVE, why=why)
    acts = run("acts", lambda cdir, fx, why, say: tl.step(cdir, fx, say))
    expect("an observing tick that runs the acting step is caught starting work",
           any("launch" in f and "called while the driver did not act" in f for f in acts), acts)
    twice = run("twice", every_tick)
    expect("an observing tick that journals its hold every tick is caught", any("a second `held` inside one hold" in f
                                                                                for f in twice), twice)
    expect.equal("CONTROL: the lane's own observing half passes", run("own", saved), [])


def case_060_an_observing_tick_takes_no_lease_and_the_acting_tick_resumes_the_trains(expect):
    """Sections 9.1 and 9.2: the driver turns to OBSERVE while a train's gate runs under the train's lease, and the gate
    ends while it observes. The observing ticks read the gate back (NONE: UNJUDGED under the hold), reach neither `lease`
    nor `unlease`, journal no lease event and leave the lock holding the train's lease as it was; they say that the first
    acting tick gates the train again under its own lease, and what a refused take would change. That tick ends the hold,
    resumes the lease by its holder (nothing minted, nothing taken over) and launches the second gate under it; the lease
    is handed over at RELEASED. Teeth: an observing tick that takes the train's lease, or gives it back, is caught."""
    def run(name, extra=None):
        saved = tl.observe

        def observe(cdir, fx, why, say):
            saved(cdir, fx, why, say)
            if extra is not None:
                lane = tl.lane_dir(cdir, fx.account)
                extra(lane, tl.ts.open_train(lane), fx, say)
        tl.observe = observe
        try:
            w = lr.World(scratch_dir(f"replay-lease-observed-{name}-"), ["a"], verdicts={"train#1": "NONE"},
                         gate_s=1.5 * lr.TICK_S)
            w.tick()                                  # planned, built born leased, its gate launched under that lease
            for _ in range(2):                        # the gate runs on, then ends, while the driver does not act
                w.t += lr.TICK_S
                w.observe_tick()
            seen = (list(w.observed_effects), dict(w.leases))
            w.t += lr.TICK_S
            w.run()                                   # the first acting tick, and on to the end
        finally:
            tl.observe = saved
        return w, seen

    def wrong(w, seen):
        """What the run did against sections 9.1 and 9.2, a line each."""
        effects, lock = seen
        tid = tl.ts.history(w.lane())[0].train
        wt = str(w.root / "wt" / tid)
        events = tl.ts.read(tl.ts.journal_path(w.lane(), tid))
        leases = [(e["event"], e.get("lease")) for e in events if e["event"] in ("leased", "unleased", "lease-refused")]
        out = [f"the observing ticks called {name}" for name in sorted({e for e in effects if e in ("lease", "unlease")})]
        if lock != {wt: (tid, "L-1", 0)}:
            out.append(f"after the observing ticks the lock holds {lock}, not the train's lease L-1")
        out += w.holds()
        if leases != [("leased", "L-1"), ("unleased", "L-1")]:
            out.append(f"the train's lease events are {leases}, not its take at the build and its hand-over at RELEASED")
        if w.presented != [(wt, "L-1"), (wt, "L-1")] or w.lease_n != 1 or w.stolen:
            out.append(f"the gates presented {w.presented}, {w.lease_n} lease(s) minted, {len(w.stolen)} taken over")
        return out

    w, seen = run("own")
    expect.equal("the lane's own observing ticks take, hand over and give back no lease and journal none; the first acting "
                 "tick resumes the train's lease for the second gate, and RELEASED hands it over", wrong(w, seen), [])
    expect("the observing tick says that the first acting tick gates the train again under its own lease, and that a "
           "refused take would make it wait",
           any(f"the first acting tick gates it again in the same worktree (try 2 of {tl.GATE_TRIES}) under its own lease "
               "of it; if another holder's live lease refuses that take, it waits in UNJUDGED until that lease ends" in s
               for s in w.said), w.said)
    takes = wrong(*run("takes", lambda lane, st, fx, say: tl.take_lease(lane, st, fx, say, str(st.built["worktree"]),
                                                                        st.train, "a planted observing take")))
    expect("CONTROL: an observing tick that takes the train's lease is caught", "the observing ticks called lease" in takes,
           takes)
    gives = wrong(*run("gives", lambda lane, st, fx, say: tl.give_back(lane, st, fx, say)))
    expect("CONTROL: an observing tick that gives the train's lease back is caught, its `unleased` journaled inside the "
           "hold", "the observing ticks called unlease" in gives and any("`unleased` inside a hold" in f for f in gives),
           gives)


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
