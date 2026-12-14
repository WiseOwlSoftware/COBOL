#!/usr/bin/env python3
"""THE GATE'S PREFLIGHT on a planted machine (DESIGN-test-build-ci.md section 3.14.15): a red one ends the
gate before the population starts, a green one leaves the population to run less its cases with no case run twice, a
declared class that runs no case is red, and the audits and the inert and tooling lanes are unchanged (no preflight)."""
import json
import sys
from pathlib import Path

import fixtures
import selftest_cases
from gate_fake_host import FakeHost
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

gate_mod = selftest_cases.subject(__file__)   # scripts/gate.py
Gate = gate_mod.Gate
import gate_legs
from gate_host import ONLY_CASES
from gate_runs import VERDICT_FILE, run_dirs
from gate_verdict import NOT_RUN_CAUSES, PREFLIGHT, read_verdict
from host_resources import GENUINE_TEXT
from test_population import CAUSE_CHARS, COLLECTIONS_DIFFER, failed_texts, failure_cause, read_trx

#: THE RECORDED PREFLIGHT: the trx and log of a gate's RepoDrift preflight host (the drift stage), cut to its four failed
#: cases and three of its passed ones, every text as the host wrote it. Each failure is a harness non-observation: the
#: child killed at its limit in both attempts, the host 100 % busy across each (the starved-child signature). Read as
#: test reds, they would end a gate `RED — PREFLIGHT RED`, the population not run.
RECORDED = Path(__file__).resolve().parents[2] / "testdata" / "gate" / "000002-20261213T180817Z"
#: The recorded preflight's classes, both drift classes of the RepoDrift preflight host.
RECORDED_CLASSES = ("WiseOwl.Cobol.Tests.RepoDrift.ArchReviewFleetDriftTests",
                    "WiseOwl.Cobol.Tests.RepoDrift.TrackedTreeScopeDriftTests")


def _pinned_world(root, name: str, plant: set[str] = frozenset()):
    """A planted machine whose Unit holds a pin class (`N.Pin`) beside its own, and whose preflight declares the planted
    Characterization whole and that pin class: one whole assembly and one part of another."""
    d = root / name
    d.mkdir()
    host = FakeHost(d, d / "gate.lock", plant=set(plant), preflight={"Characterization": ("N.Char",), "Unit": ("N.Pin",)})
    host.POPULATION = {**host.POPULATION, "Unit": [*host.POPULATION["Unit"], "N.Pin.A", "N.Pin.B"]}
    return d, host


def case_00_a_preflight_red_ends_the_gate_before_the_population(expect):
    root, sink, gate, said = fixtures.world()
    o, h = gate("preflight-red", plant={"preflight-red"})
    run = run_dirs(root / "preflight-red" / "runs")[-1]
    rec = json.loads((run / VERDICT_FILE).read_text(encoding="utf-8"))
    expect("a red case in the preflight ends the gate RED at once (exit 1), its line saying PREFLIGHT and naming the "
           "case; no population host started, so nothing of the whole population ran",
           o.verdict == "RED" and o.exit_code == 1 and f"{PREFLIGHT} RED: Characterization N.Char.A" in o.line
           and "the whole population did NOT run" in o.line and h.hosts_run == ["preflight-Characterization"]
           and not o.runs and not o.populations and h.slots_taken == 1 and h.built and sink[-1] == o.line
           and read_verdict(o.line.split(": ", 1)[1].removesuffix(" ===")).word == "RED", o.line)
    expect("its case's message names no cause and its class is a declared one, so the line says what such a red means, "
           "as the declaration's meaning, and that no message names a cause",
           f"— fail-fast: {gate_legs.STALE_PIN}, what a red of a class scripts/build_targets.json declares means; no "
           "failed case's message names its cause; the whole population did NOT run" in o.line, o.line)
    expect("the record says PREFLIGHT: its verdict, the red case, the classes it ran and its seconds, and the first red "
           "is the preflight's, so a later measurement can count what the stage saved",
           rec["preflight"]["verdict"] == "RED" and rec["preflight"]["red"] == ["Characterization: N.Char.A"]
           and rec["preflight"]["observed"].startswith(gate_legs.STALE_PIN)
           and rec["preflight"]["classes"] == {"Characterization": ["N.Char"]}
           and rec["preflight"]["cases"] == {"Characterization": 2}
           and "preflight_s" in rec["timings"] and "first_red_s" in rec["timings"] and "tests_s" not in rec["timings"]
           and h.growth == [], json.dumps(rec["preflight"]))


def case_01_a_green_preflight_runs_the_population_less_its_cases(expect):
    root, sink, gate, said = fixtures.world()
    d, h = _pinned_world(root, "preflight-green")
    o = Gate(h, d / "runs", say=sink.append).run()
    unit_only = h.envs["Unit"].get(ONLY_CASES)
    expect("a GREEN preflight leaves the whole population to run, each case ONCE: the assembly the preflight ran whole "
           "starts no population host, the other's host runs everything but the preflight's class, and the population "
           "check, reading both trx files, is EXACT for every assembly",
           o.verdict == "GREEN" and o.exit_code == 0 and fixtures.hosted_once(h)
           and "preflight-Characterization" in h.hosts_run and "Characterization" not in h.hosts_run and "preflight-Unit" in h.hosts_run and "Unit" in h.hosts_run
           and unit_only is not None and "N.Pin" not in open(unit_only, encoding="utf-8").read()
           and sorted(c for c in h.cases_run if c.startswith("Unit: ")) == sorted(
               f"Unit: {n}" for n in h.POPULATION["Unit"])
           and all(p.exact for p in o.populations.values()) and o.populations["Unit"].ran == 6
           and o.populations["Characterization"].ran == 2 and "Unit 6/6 ran" in o.line, f"{o.line} {h.hosts_run}")
    expect("the line and the record say the preflight ran GREEN, and its cases are counted as ran, never as carried "
           "from an earlier run",
           f"{PREFLIGHT} GREEN: 4 case(s) of 2 class(es)" in o.line and o.preflight["verdict"] == "GREEN"
           and o.carried == {} and o.composed_from == [] and "carried from run" not in o.line
           and said("the preflight ran Unit 2, Characterization 2 case(s)"), o.line)


def case_01b_the_drift_stage_runs_before_the_population_by_rule(expect):
    """DESIGN-landing-pipeline.md section 5.1: a class the listing names `*DriftTests` runs in its assembly's preflight host, declared or not;
    a red one ends the gate before the population; a green one is not run again by the population."""
    root, sink, gate, said = fixtures.world()
    for name, plant in (("stage-red", {"drift-red"}), ("stage-green", set())):
        d = root / name
        d.mkdir()
        h = FakeHost(d, d / "gate.lock", plant=plant)
        h.POPULATION = {**h.POPULATION, "RepoDrift": [*h.POPULATION["RepoDrift"], "N.Repo.ShapeDriftTests.A"]}
        sink.clear()
        o = Gate(h, d / "runs", say=sink.append).run()
        if plant:
            expect("a red drift-stage case ends the gate RED in its preflight host; no population host started",
                   o.verdict == "RED" and f"{PREFLIGHT} RED: RepoDrift N.Repo.ShapeDriftTests.A" in o.line
                   and "preflight-RepoDrift" in h.hosts_run and not o.runs, f"{o.line} {h.hosts_run}")
        else:
            only = h.envs["RepoDrift"].get(ONLY_CASES)
            expect("a green stage leaves the population less its class, each case once, the stage said",
                   o.verdict == "GREEN" and "preflight-RepoDrift" in h.hosts_run and fixtures.hosted_once(h)
                   and only is not None and "ShapeDriftTests" not in open(only, encoding="utf-8").read()
                   and all(p.exact for p in o.populations.values())
                   and said("the drift stage: RepoDrift 1 class(es)"), f"{o.line} {h.hosts_run}")


def case_01c_the_record_holds_the_drift_stage_s_wall_time_only_when_the_stage_ran(expect):
    """DESIGN-landing-pipeline.md sections 5.1 and 10: the gate's record carries the drift stage's wall time in its
    `timings` (`drift_stage_s`, whose median lane_health prints), green or red; a preflight that ran no drift class
    records none, so a gate that ran no stage is never read as a fast one."""
    root, sink, gate, said = fixtures.world()
    for name, plant in (("timed-red", {"drift-red"}), ("timed-green", set())):
        d = root / name
        d.mkdir()
        h = FakeHost(d, d / "gate.lock", plant=plant)
        h.POPULATION = {**h.POPULATION, "RepoDrift": [*h.POPULATION["RepoDrift"], "N.Repo.ShapeDriftTests.A"]}
        o = Gate(h, d / "runs", say=sink.append).run()
        rec = json.loads((run_dirs(d / "runs")[-1] / VERDICT_FILE).read_text(encoding="utf-8"))
        stage = rec["timings"].get("drift_stage_s")
        expect(f"a {o.verdict} drift stage's seconds are in the record, within the preflight's",
               isinstance(stage, float) and 0 <= stage <= rec["timings"]["preflight_s"]
               and o.timings.get("drift_stage_s") == stage, json.dumps(rec["timings"]))
    d, h = _pinned_world(root, "untimed")
    o = Gate(h, d / "runs", say=sink.append).run()
    rec = json.loads((run_dirs(d / "runs")[-1] / VERDICT_FILE).read_text(encoding="utf-8"))
    expect("a preflight of declared classes and no drift class records its seconds and no drift stage's",
           o.verdict == "GREEN" and "preflight_s" in rec["timings"] and "drift_stage_s" not in rec["timings"],
           json.dumps(rec["timings"]))


def case_02_a_case_run_by_both_is_ran_twice(expect):
    root, sink, gate, said = fixtures.world()
    d, h = _pinned_world(root, "preflight-twice", plant={"ignore-only"})
    o = Gate(h, d / "runs", say=sink.append).run()
    expect("a population host that runs a case the preflight already ran is RAN TWICE, and the gate is RED: the "
           "population check is what keeps a case from counting twice",
           o.verdict == "RED" and sum(o.populations["Unit"].ran_twice.values()) == 2
           and "Unit POPULATION NOT EXACT" in o.line, o.line)


def case_03_a_declared_class_that_runs_no_case_is_red(expect):
    root, sink, gate, said = fixtures.world()
    o, h = gate("preflight-gone", preflight={"Characterization": ("N.Char", "N.Gone")})
    expect("a declared class that runs no case (renamed or removed since it was declared) is a PREFLIGHT red naming "
           "it, never a silent green over nothing",
           o.verdict == "RED" and f"{PREFLIGHT} RED" in o.line and "N.Gone ran no case" in o.line
           and not o.runs, o.line)


def case_04_the_audits_and_the_other_lanes_are_unchanged(expect):
    root, sink, gate, said = fixtures.world()
    o, h = gate("audit", plant={"audit"})
    expect("an audit RED before the slot still ends the gate first: no preflight host and no population host starts",
           o.verdict == "RED" and "RENDERED VIEWS RED" in o.line and "NO TEST RAN" in o.line and h.hosts_run == []
           and o.preflight == {} and not h.built, o.line)
    oi, hi = gate("inert", plant={"inert"})
    ot, ht = gate("tooling-lane", plant={"tooling-lane"})
    expect("the inert and the tooling lanes run no preflight: no build, no host, nothing recorded for it",
           oi.verdict == "GREEN" and ot.verdict == "GREEN" and hi.hosts_run == [] == ht.hosts_run
           and oi.preflight == {} == ot.preflight and PREFLIGHT not in oi.line + ot.line, f"{oi.line} {ot.line}")
    on, hn = gate("none", preflight={})
    expect("a gate whose targets declare no preflight runs the whole population as before, one host per assembly",
           on.verdict == "GREEN" and on.preflight == {} and sorted(hn.hosts_run) == sorted(
               ["Conformance", "Unit", "RepoDrift", "Characterization"]) and PREFLIGHT not in on.line, on.line)


def case_05_a_regate_after_a_preflight_red(expect):
    root, sink, gate, said = fixtures.world()
    d = root / "regate"
    d.mkdir()
    red = Gate(FakeHost(d, d / "gate.lock", plant={"preflight-red"}), d / "runs", say=sink.append).run()
    same = FakeHost(d, d / "gate.lock")
    again = Gate(same, d / "runs", say=sink.append).run()
    changed = FakeHost(d, d / "gate.lock", trees=["tree-2"])
    fixed = Gate(changed, d / "runs", say=sink.append).run()
    expect("a re-gate at the same keys after a preflight red carries the preflight's passes (its trx is the run's) and "
           "retries only its red case, with no preflight host for that assembly (kb/Work PB5099); a re-gate at a changed "
           "key runs the preflight again",
           red.verdict == "RED" and again.verdict == "GREEN" and "preflight-Characterization" not in same.hosts_run
           and [c for c in same.cases_run if c.startswith("Characterization: ")] == ["Characterization: N.Char.A"]
           and again.carried.get("Characterization") == 1 and fixed.verdict == "GREEN"
           and "preflight-Characterization" in changed.hosts_run and "Characterization" not in changed.hosts_run,
           f"{again.line} {same.hosts_run} {fixed.line} {changed.hosts_run}")


def case_06_a_preflight_host_red_with_no_red_case_is_never_carried_green(expect):
    root, sink, gate, said = fixtures.world()
    d = root / "cleanup-red"
    d.mkdir()
    first = Gate(FakeHost(d, d / "gate.lock", plant={"preflight-cleanup-red"}), d / "runs", say=sink.append).run()
    again_host = FakeHost(d, d / "gate.lock", plant={"preflight-cleanup-red"})
    again = Gate(again_host, d / "runs", say=sink.append).run()
    rec = json.loads((run_dirs(d / "runs")[0] / VERDICT_FILE).read_text(encoding="utf-8"))
    expect("a preflight host red with every case Passed (a fixture's Dispose that throws) is RED, and its run is in the "
           "record by its own file stem; a re-gate at the SAME keys does not carry its passes around it (review R1-1, "
           "kb/Work PB5099): the preflight runs that assembly again and the gate is RED again",
           first.verdict == "RED" and "preflight host ended red with no red case" in first.line
           and [r["name"] for r in rec["preflight"]["runs"] if r["red"]] == ["preflight-Characterization"]
           and again.verdict == "RED" and "preflight-Characterization" in again_host.hosts_run
           and "Characterization" not in again.recorded, f"{first.line} | {again.line} {again_host.hosts_run}")


def case_07_a_preflight_host_that_breaks_records_nothing(expect):
    root, sink, gate, said = fixtures.world()
    crash, _ = gate("crash", plant={"preflight-crash"})
    none, _ = gate("no-trx", plant={"preflight-no-trx"})
    short, hs = gate("short", plant={"preflight-short"})
    expect("a preflight host that DIES (vstest's abort line, no trx, exit 1) is no red of the preflight: the gate ends "
           "NOT RUN [host-died] at the PREFLIGHT, exit 2, naming the death; no population runs and nothing is recorded "
           "(DESIGN-landing-pipeline.md section 3.1)",
           crash.verdict == "NOT RUN [host-died]" and crash.exit_code == 2 and f"in the {PREFLIGHT}" in crash.line
           and "preflight-Characterization's test host DIED" in crash.line and not crash.runs and not crash.recorded
           and crash.preflight.get("verdict") == "NOT RUN [host-died]"
           and crash.died == {"preflight-Characterization": "The active test run was aborted. Reason: Test host process crashed"},
           crash.line)
    expect("a preflight host that exits 0 and writes NO trx is a PREFLIGHT red (its declared class ran no case)",
           none.verdict == "RED" and f"{PREFLIGHT} RED" in none.line and "N.Char ran no case" in none.line
           and not none.recorded, none.line)
    expect("a preflight host that exits 0 with a case SHORT in its trx leaves that case NEVER RAN: Characterization's "
           "population is NOT EXACT, the gate RED, and no pass of it is recorded",
           short.verdict == "RED" and "Characterization POPULATION NOT EXACT" in short.line
           and sum(short.populations["Characterization"].never_ran.values()) == 1
           and "Characterization" not in short.recorded, short.line)


def case_08_the_real_targets_declare_the_preflight(expect):
    from gate_host import Host  # noqa: PLC0415
    import buildgraph  # noqa: PLC0415
    real = Host().preflight()
    graph = buildgraph.load_targets()
    expect("the real host's preflight is the targets file's declaration (scripts/build_targets.json), bounded by its "
           "budget, and it holds the Characterization target's classes",
           real == graph.preflight() and graph.preflight_budget is not None and "Characterization" in real
           and "WiseOwl.Cobol.Tests.Characterization.EmittedCSharpSnapshotTests" in real["Characterization"], str(real))




def case_09_the_exclusive_stage_runs_a_build_starter_alone_before_the_preflight(expect):
    """THE EXCLUSIVE STAGE (DESIGN-landing-pipeline.md section 3.2)."""
    root, sink, gate, said = fixtures.world()
    plain, hp = gate("exclusive-up-to-date")
    expect("a change that touches no build file finds the build-graph target UP TO DATE: no exclusive stage, no widened "
           "slot, no BuildGraph host",
           plain.verdict == "GREEN" and "BuildGraph" in plain.up_to_date and "widen" not in hp.events
           and "BuildGraph" not in hp.hosts_run and "exclusive_s" not in plain.timings, plain.line)
    o, h = gate("exclusive-runs", plant={"build-graph"})
    expect("a build-file change runs the build-graph target in the exclusive stage: after the build, before the preflight, "
           "ALONE while every slot is held (the only host started between widen and narrow), then the population; its "
           "population is checked and its pass recorded like any target's",
           o.verdict == "GREEN" and h.events[-3:] == ["build", "widen", "narrow"] and h.hosts_widened == ["BuildGraph"]
           and h.hosts_run[0] == "BuildGraph" and h.hosts_run[1] == "preflight-Characterization"
           and o.populations["BuildGraph"].exact and "BuildGraph" in o.recorded and "exclusive_s" in o.timings
           and sorted(h.hosts_run[2:]) == sorted(a for a in fixtures.RAN
                                                                                    if a != "Characterization"),
           f"{o.line} {h.events} {h.hosts_run} {h.hosts_widened}")
    hung, hh = gate("exclusive-hang", plant={"build-graph", "hang-BuildGraph"})
    expect("a build-starter that hangs ends the gate HUNG in the EXCLUSIVE stage: the slots are narrowed again, and "
           "neither the preflight nor the population runs",
           hung.verdict == "HUNG" and "EXCLUSIVE stage" in hung.line and hh.hosts_run == ["BuildGraph"]
           and hh.events[-2:] == ["widen", "narrow"], f"{hung.line} {hh.events} {hh.hosts_run}")


def case_10_every_host_is_handed_the_runs_tracked_file_list(expect):
    """THE TRACKED-FILE LIST, ONCE PER GATE (DESIGN-landing-pipeline.md section 3.3)."""
    root, sink, gate, said = fixtures.world()
    o, h = gate("tracked", plant={"build-graph"})
    run = run_dirs(root / "tracked" / "runs")[-1]
    handed = {name: env.get("WISEOWL_COBOL_TRACKED_FILES") for name, env in h.envs.items()}
    expect("the gate lists the tracked files once, before any host, into the run directory, and hands that one file to "
           "every host it starts: the exclusive stage's, the preflight's and the population's",
           o.verdict == "GREEN" and (run / "tracked-files.z").read_bytes().split(b"\0") == [b"a.txt", b"src/b.cs", b""]
           and set(handed) >= {"BuildGraph", "preflight-Characterization", "Conformance"}
           and set(handed.values()) == {str(run / "tracked-files.z")}, f"{o.line} {handed}")


def _recorded(busy: str = "100 % busy") -> tuple[dict[str, str], list[str]]:
    """(the recorded preflight's failed cases, each text with its two host readings made `busy`; every case it ran)."""
    trx = RECORDED / "preflight-RepoDrift.trx"
    return ({n: t.replace("100 % busy", busy) for n, t in failed_texts([trx]).items()},
            sorted(read_trx(trx).definitions))


def _replay_host(d: Path, failures: dict[str, dict[str, str]], cases: list[str], **fake) -> FakeHost:
    """A planted machine in `d` whose RepoDrift holds `cases` (the recorded preflight's: drift classes, which the drift
    stage runs in the RepoDrift preflight host as the recorded gate did) and a case of no drift class (`N.Drift.A`, the
    population's); each case `failures` names fails, with its text, in whichever host runs it."""
    host = FakeHost(d, d / "gate.lock", failures=failures, **fake)
    host.POPULATION = {**host.POPULATION, "RepoDrift": [*cases, "N.Drift.A"]}
    return host


def _record(d: Path, index: int = -1) -> dict:
    return json.loads((run_dirs(d / "runs")[index] / VERDICT_FILE).read_text(encoding="utf-8"))


def case_11_the_recorded_preflight_s_failures_are_classed_by_the_table(expect):
    """THE REPLAY OF THE RECORDED PREFLIGHT, READ (DESIGN-landing-pipeline.md section 3.1): the preflight's reader classes
    a failed case by the table the population's verdict uses, over the run's one judgement of its red hosts. The recorded
    four are UNJUDGED (host): the starved-child signature explains each. At 58 % busy no signature does, and they are
    UNOBSERVED. Neither is a red."""
    judged, _ = gate_legs.host_judgement(RECORDED, ["preflight-RepoDrift"])
    read = gate_legs.read_preflight("RepoDrift", RECORDED_CLASSES, RECORDED / "preflight-RepoDrift.trx", True, False,
                                    "preflight-RepoDrift.log", judged)
    texts, _cases = _recorded()
    expect("the recorded reading: no red and no FAILED case; the four are UNJUDGED by the host's processor time, the "
           "recorded host 100 % busy in both attempts of each",
           (read.reds, read.failed, read.red_classes, read.unjudged, read.unobserved, judged.resources, read.ran)
           == ([], [], [], sorted(texts), [], ("cpu",), 7), str(read))
    d = scratch_dir("gate-preflight-unobserved-")
    for f in RECORDED.iterdir():
        (d / f.name).write_text(f.read_text(encoding="utf-8").replace("100 % busy", "58 % busy"), encoding="utf-8",
                                newline="\n")
    judged, _ = gate_legs.host_judgement(d, ["preflight-RepoDrift"])
    read = gate_legs.read_preflight("RepoDrift", RECORDED_CLASSES, d / "preflight-RepoDrift.trx", True, False,
                                    "preflight-RepoDrift.log", judged)
    expect("the same four with the host 58 % busy: no signature explains them, so they are UNOBSERVED, and still no red",
           (read.reds, read.failed, read.unjudged, read.unobserved, judged.resources) == ([], [], [], sorted(texts), ()),
           str(read))
    (d / "preflight-RepoDrift.log").write_text(
        (d / "preflight-RepoDrift.log").read_text(encoding="utf-8").replace("Failed:     4,", "Failed:     5,"),
        encoding="utf-8", newline="\n")
    read = gate_legs.read_preflight("RepoDrift", RECORDED_CLASSES, d / "preflight-RepoDrift.trx", True, False,
                                    "preflight-RepoDrift.log", judged)
    expect("a host whose log counts a failure its trx does not hold is red with no case to account for it, as a "
           "population host's is, its UNOBSERVED cases named apart",
           read.reds == ["RepoDrift: its preflight host ended red with no red case (preflight-RepoDrift.log)"]
           and read.unobserved == sorted(texts), str(read))


def case_12_a_preflight_the_host_starved_ends_the_gate_there_not_run_host_exhausted(expect):
    """THE REPLAY OF THE RECORDED PREFLIGHT, GATED (DESIGN-landing-pipeline.md section 3.1): the gate ends AT THE PREFLIGHT
    as a stage that lost its observation, NOT RUN [host-exhausted], and the next gate of the same tree runs what it did not
    pass."""
    root, sink, gate, said = fixtures.world()
    texts, cases = _recorded()
    d = root / "starved"
    d.mkdir()
    h = _replay_host(d, {"RepoDrift": texts}, cases)
    o = Gate(h, d / "runs", say=sink.append).run()
    rec = _record(d)
    expect("the recorded failures end the gate at the preflight NOT RUN [host-exhausted], exit 2: the line names the "
           "processor time, the four cases, the stage and that the whole population did NOT run; no population host "
           "started",
           o.verdict == NOT_RUN_CAUSES["host-exhausted"].verdict and o.exit_code == 2
           and "HOST EXHAUSTED (processor time exhausted): 4 case(s) UNJUDGED" in o.line
           and f"in the {PREFLIGHT}: the whole population did NOT run" in o.line and f"{PREFLIGHT} RED" not in o.line
           and sorted(h.hosts_run) == ["preflight-Characterization", "preflight-RepoDrift"] and not o.runs
           and read_verdict(o.line.split(": ", 1)[1].removesuffix(" ===")).word == "NOT RUN", o.line)
    expect("its record: the host's reading and the four by host, the preflight's verdict with no red case and no "
           "reason, and the tree and keys at its end",
           rec["exhausted"] == ["cpu"] and rec["unjudged"] == {"preflight-RepoDrift": sorted(texts)}
           and rec["preflight"]["verdict"] == NOT_RUN_CAUSES["host-exhausted"].verdict
           and rec["preflight"]["red"] == [] and rec["preflight"]["reasons"] == []
           and rec["tree_end"] == rec["tree"] and rec["keys_end"] == rec["keys"], json.dumps(rec["preflight"]))
    again = _replay_host(d, {}, cases)
    o2 = Gate(again, d / "runs", say=sink.append).run()
    expect("the next gate of the same tree, the host free: no RepoDrift preflight (its passes are carried), the four and "
           "the population the first gate never ran; GREEN",
           o2.verdict == "GREEN" and "preflight-RepoDrift" not in again.hosts_run
           and sorted(c for c in again.cases_run if c.startswith("RepoDrift: "))
           == sorted(f"RepoDrift: {n}" for n in [*texts, "N.Drift.A"])
           and o2.carried.get("RepoDrift") == len(cases) - len(texts), f"{o2.line} {again.hosts_run}")


def case_13_a_preflight_the_harness_could_not_observe_ends_the_gate_there_not_run_unobserved(expect):
    """THE UNOBSERVED ROW AT THE PREFLIGHT (DESIGN-landing-pipeline.md section 3.1): the recorded failures with the host
    58 % busy end the gate at the preflight NOT RUN [unobserved]; the next gate of the same tree runs the four, and is
    RED — UNJUDGED TWICE when they are unobserved again, GREEN naming them when they are observed and pass; an assembly
    whose preflight passed nothing runs its preflight again, and a second non-observation there is RED at the preflight."""
    root, sink, gate, said = fixtures.world()
    texts, cases = _recorded("58 % busy")
    names = [f"RepoDrift: {n}" for n in sorted(texts)]
    worlds = {}
    for name in ("twice", "observed"):
        d = root / name
        d.mkdir()
        h = _replay_host(d, {"RepoDrift": texts}, cases)
        worlds[name] = (d, Gate(h, d / "runs", say=sink.append).run(), h)
    d, o, h = worlds["twice"]
    rec = _record(d)
    expect("the gate ends at the preflight NOT RUN [unobserved], exit 2, naming the four, the stage and that the whole "
           "population did NOT run; no population host started",
           o.verdict == NOT_RUN_CAUSES["unobserved"].verdict and o.exit_code == 2
           and "UNOBSERVED: 4 case(s) the harness could not observe" in o.line
           and f"in the {PREFLIGHT}: the whole population did NOT run" in o.line and not o.runs
           and sorted(h.hosts_run) == ["preflight-Characterization", "preflight-RepoDrift"], o.line)
    expect("its record holds the four by assembly, no host reading, and the preflight's verdict with no red case",
           rec["unobserved"] == {"RepoDrift": sorted(texts)} and rec["exhausted"] == [] and rec["unjudged"] == {}
           and rec["preflight"]["verdict"] == NOT_RUN_CAUSES["unobserved"].verdict and rec["preflight"]["red"] == []
           and rec["tree_end"] == rec["tree"], json.dumps(rec["preflight"]))
    second = _replay_host(d, {"RepoDrift": texts}, cases)
    o2 = Gate(second, d / "runs", say=sink.append).run()
    expect("unobserved again in the next gate of the same tree: RED — UNJUDGED TWICE, naming them",
           o2.verdict == "RED" and o2.exit_code == 1 and "UNJUDGED TWICE: 4 case(s)" in o2.line
           and o2.unobserved_before == {"RepoDrift": sorted(texts)} and "preflight-RepoDrift" not in second.hosts_run,
           o2.line)
    d, _o, _h = worlds["observed"]
    seen = _replay_host(d, {}, cases)
    o3 = Gate(seen, d / "runs", say=sink.append).run()
    expect("observed and passed in the next gate: GREEN, naming the four in `observed_again` (the release waits for "
           "their defect)",
           o3.verdict == "GREEN" and o3.observed_again == {"RepoDrift": sorted(texts)}
           and sorted(c for c in seen.cases_run if c.startswith("RepoDrift: ")) == sorted([*names, "RepoDrift: N.Drift.A"]),
           f"{o3.line} {seen.cases_run}")
    d = root / "preflight-again"
    d.mkdir()
    first = Gate(_replay_host(d, {"RepoDrift": texts}, sorted(texts)), d / "runs", say=sink.append).run()
    again = _replay_host(d, {"RepoDrift": texts}, sorted(texts))
    o4 = Gate(again, d / "runs", say=sink.append).run()
    expect("an assembly whose preflight passed no case runs its preflight again; unobserved again there, the gate ends "
           "at the preflight RED — UNJUDGED TWICE",
           first.verdict == NOT_RUN_CAUSES["unobserved"].verdict and o4.verdict == "RED"
           and "UNJUDGED TWICE: 4 case(s)" in o4.line and f"in the {PREFLIGHT}" in o4.line
           and again.hosts_run == ["preflight-RepoDrift"], f"{first.line} | {o4.line} {again.hosts_run}")


def case_14_a_red_beside_an_unjudged_preflight_keeps_the_gate_red(expect):
    """THE CONTROLS (DESIGN-landing-pipeline.md section 3.1): an unjudged case never hides a red beside it. A FAILED case
    beside unobserved ones in the preflight is a PREFLIGHT RED naming only it, the unobserved named apart; a declared
    class that ran no case is RED as it is alone; a red of the exclusive stage before an unobserved preflight is RED."""
    root, sink, gate, said = fixtures.world()
    texts, cases = _recorded("58 % busy")
    genuine = sorted(texts)[0]
    d = root / "mixed"
    d.mkdir()
    o = Gate(_replay_host(d, {"RepoDrift": {**texts, genuine: GENUINE_TEXT}}, cases), d / "runs", say=sink.append).run()
    expect("a FAILED case beside three UNOBSERVED ones: PREFLIGHT RED naming the FAILED case alone, exit 1, the three "
           "named apart and recorded for the next gate",
           o.verdict == "RED" and o.exit_code == 1 and f"{PREFLIGHT} RED: RepoDrift {genuine} —" in o.line
           and "UNOBSERVED: 3 case(s)" in o.line and o.preflight["red"] == [f"RepoDrift: {genuine}"]
           and o.unobserved == {"RepoDrift": sorted(texts)[1:]}, o.line)
    d = root / "gone"
    d.mkdir()
    gone = Gate(_replay_host(d, {"RepoDrift": texts}, cases, preflight={"RepoDrift": ("N.Gone",)}), d / "runs",
                say=sink.append).run()
    expect("a declared class that ran no case beside an UNOBSERVED preflight is RED, as it is alone",
           gone.verdict == "RED" and f"{PREFLIGHT} RED" in gone.line and "N.Gone ran no case" in gone.line
           and "UNOBSERVED: 4 case(s)" in gone.line, gone.line)
    d = root / "exclusive-red"
    d.mkdir()
    o = Gate(_replay_host(d, {"RepoDrift": texts, "BuildGraph": {"N.Build.A": GENUINE_TEXT}}, cases,
                          plant={"build-graph"}), d / "runs", say=sink.append).run()
    expect("a test red of the exclusive stage before a preflight the harness could not observe: RED, naming it and the "
           "unobserved cases, at the preflight",
           o.verdict == "RED" and o.exit_code == 1 and "BuildGraph RED" in o.line and "UNOBSERVED: 4 case(s)" in o.line
           and f"in the {PREFLIGHT}: the whole population did NOT run" in o.line, o.line)
    d = root / "exclusive-and-preflight-red"
    d.mkdir()
    o = Gate(_replay_host(d, {"RepoDrift": {**texts, genuine: GENUINE_TEXT}, "BuildGraph": {"N.Build.A": GENUINE_TEXT}},
                          cases, plant={"build-graph"}), d / "runs", say=sink.append).run()
    expect("a test red of the exclusive stage beside a PREFLIGHT RED is named on its line too, with the unobserved cases",
           o.verdict == "RED" and f"{PREFLIGHT} RED: RepoDrift {genuine} —" in o.line and "; BuildGraph RED" in o.line
           and "UNOBSERVED: 3 case(s)" in o.line, o.line)


#: A failed case's message as xunit writes it when the compiler refuses a torn runtime: an exception's type and message.
TORN_RUNTIME = ("WiseOwl.Cobol.Compiler.Backend.CompilerDeploymentException : The WiseOwl COBOL compiler's runtime "
                "X:/w/bin/ReadyToRun/win-x64/WiseOwl.Cobol.Runtime.dll is not a whole assembly: the file is 0 bytes. A "
                "build or an install stopped while it wrote the file leaves it so.")

#: A failed case's message as xunit writes it for `Assert.True(condition)`: the header gives no way the assertion failed,
#: and the two lines under it restate it.
BARE_TRUE = "Assert.True() Failure\nExpected: True\nActual:   False"


def case_15_the_fail_fast_verdict_says_what_was_observed(expect):
    """DESIGN-test-build-ci.md section 3.14.15: a red preflight's line carries the first failed case's own named cause,
    never the meaning of a declared class's red in its place. The replay: a torn ReadyToRun runtime fails every compile
    of the declared oracle class, and the compiler's refusal names the file; a line that said only that a derived or
    pinned file is stale would send its reader to the pins. An assertion's message names its cause under its header, in
    what it compared."""
    root, sink, gate, said = fixtures.world()
    o, h = gate("named", failures={"Characterization": {"N.Char.A": TORN_RUNTIME}})
    rec = json.loads((run_dirs(root / "named" / "runs")[-1] / VERDICT_FILE).read_text(encoding="utf-8"))
    expect("a declared class's red whose message names its cause: the line carries that cause, from the case's own "
           "message, and not the meaning of the class's red; the record holds it",
           o.verdict == "RED" and o.exit_code == 1
           and f"{PREFLIGHT} RED: Characterization N.Char.A — fail-fast: N.Char.A: {TORN_RUNTIME}; the whole population "
           "did NOT run" in o.line and gate_legs.STALE_PIN not in o.line
           and rec["preflight"]["observed"] == f"N.Char.A: {TORN_RUNTIME}", o.line)
    o, h = gate("compared", failures={"Characterization": {"N.Char.A": COLLECTIONS_DIFFER}})
    expect("a declared class's red whose message is an assertion's: the line carries the header and what it compared, "
           "the element the actual list holds that the expected does not among it, and not the meaning of the class's red",
           o.verdict == "RED" and "— fail-fast: N.Char.A: Assert.Equal() Failure: Collections differ | Expected: string[] "
           '["IlDisassembler.cs", ' in o.line and ' | Actual: OrderedIterator<string, string> ["AssemblyPackager.cs", '
           in o.line and "; the whole population did NOT run" in o.line and gate_legs.STALE_PIN not in o.line, o.line)
    o, h = gate("carried", failures={"Characterization": {
        "N.Char.A": BARE_TRUE,
        "N.Char.B": "System.TypeInitializationException : The type initializer for 'N.Char' threw an exception.\n"
                    "---- System.InvalidOperationException : the table holds no row for N.Char.B"}})
    expect("the FIRST failed case with a named cause: a bare assertion names none, and an exception that only carries "
           "another names the one it carries",
           "fail-fast: N.Char.B: System.InvalidOperationException : the table holds no row for N.Char.B; the whole "
           "population did NOT run" in o.line, o.line)
    o, h = gate("bare", failures={"Characterization": {"N.Char.A": BARE_TRUE}})
    expect("a declared class's red whose message is a bare assertion's header: no cause named, so the line says what such "
           "a red means",
           f"— fail-fast: {gate_legs.STALE_PIN}, what a red of a class scripts/build_targets.json declares means; no "
           "failed case's message names its cause; the whole population did NOT run" in o.line, o.line)
    d = root / "drift-unnamed"
    d.mkdir()
    h = FakeHost(d, d / "gate.lock", plant={"drift-red"})
    h.POPULATION = {**h.POPULATION, "RepoDrift": [*h.POPULATION["RepoDrift"], "N.Repo.ShapeDriftTests.A"]}
    o = Gate(h, d / "runs", say=sink.append).run()
    expect("a red of the drift stage alone (no class the targets file declares) whose message names no cause says so, "
           "and not what a declared class's red means",
           o.verdict == "RED" and "— fail-fast: no failed case's message names its cause; the whole population did NOT "
           "run" in o.line and gate_legs.STALE_PIN not in o.line, o.line)


def case_16_a_failed_case_s_cause_is_what_its_own_message_names(expect):
    """`test_population.failure_cause`, the one reading of a failed case's named cause: an exception's or an
    assertion's own message line, or an assertion's header with what it compared (each shape of it has an arm in the
    self-test of scripts/test_population.py); never a header that stands alone, never a carrier's."""
    expect.equal("an exception's line, whole", failure_cause(TORN_RUNTIME + "\n   at N.Char.A()"), TORN_RUNTIME)
    expect.equal("an assertion given a message: that message",
                 failure_cause("the pin is stale: run gen-pin\nExpected: True\nActual:   False"),
                 "the pin is stale: run gen-pin")
    expect.equal("an assertion's header with what it compared, in one line", failure_cause(GENUINE_TEXT),
                 "Assert.Equal() Failure: Values differ | Expected: True | Actual: False")
    expect("a bare assertion's header, an empty message and a carrier with nothing carried name no cause",
           failure_cause(BARE_TRUE) is None and failure_cause("") is None and failure_cause(" \n ") is None
           and failure_cause("System.AggregateException : One or more errors occurred. (x)") is None)
    expect.equal("two carriers deep: the line of the exception they carry",
                 failure_cause("System.Reflection.TargetInvocationException : Exception has been thrown.\n"
                               "---- System.TypeInitializationException : The type initializer threw.\n"
                               "-------- System.IO.InvalidDataException : the pin holds no header"),
                 "System.IO.InvalidDataException : the pin holds no header")
    expect.equal("a cause is cut at CAUSE_CHARS characters", len(failure_cause("x" * (CAUSE_CHARS * 2))), CAUSE_CHARS)


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
