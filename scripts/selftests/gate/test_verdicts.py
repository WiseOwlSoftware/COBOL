#!/usr/bin/env python3
"""The gate's population verdicts on a planted machine (DESIGN-orchestrator-loop.md section 16.2)."""
import json
from collections import Counter
from test_population import (GATED_ASSEMBLIES, LINUX_GATE_RESULTS, Population, PopulationError,  # noqa: E402
                             UnreadableTrx, check as check_population, failed_results, list_population, not_passed, passed_cases,
                             parse_listing, red_classes, scrubbed_env, synthetic_listing, synthetic_trx)

import sys

import fixtures
import selftest_cases
from standard_streams import ensure_utf8

gate_mod = selftest_cases.subject(__file__)   # scripts/gate.py
from gate_host import FIRST_CLASSES, ONLY_CASES
from gate_runs import RECORD_SCHEMA, RUNS_LOCK, RUN_DIR, VERDICT_FILE
from gate_verdict import VERDICT


def case_00_whole_planted_population_green_every_assembly_exact(expect):
    root, sink, gate, said = fixtures.world()
    o, h = gate("green")
    expect("a whole planted population is GREEN, every assembly EXACT, one slot taken",
        o.verdict == "GREEN" and o.exit_code == 0 and all(p.exact for p in o.populations.values())
        and len(o.populations) == len(fixtures.RAN) and h.slots_taken == 1, o.line)
    population = [a for a in fixtures.RAN if a not in h.planted_preflight_whole()]
    expect("every assembly runs its WHOLE population in one host, handed no narrowing and no first classes: the "
        "population's host, or the preflight's for the assembly the planted preflight runs whole (kb/Work PB5872)",
        sorted(h.envs) == sorted(population + [f"preflight-{a}" for a in h.planted_preflight_whole()])
        and sorted(r.asm for r in o.runs) == sorted(population) and fixtures.hosted_once(h)
        and all(ONLY_CASES not in v for n, v in h.envs.items() if not n.startswith("preflight-"))
        and all(FIRST_CLASSES not in v for v in h.envs.values()) and o.first == [], str(h.envs.keys()))
    o2 = [l for l in sink if l.startswith(VERDICT)]
    expect("the verdict line is the last line, and counts every assembly's discovered cases",
        sink[-1] == o.line and "Conformance 6/6" in o.line and "Unit 4/4" in o.line
        and "Characterization 2/2" in o.line and len(o2) == 1 and "LEG" not in o.line, o.line)
    runs = sorted(p.name for p in (root / "green" / "runs").iterdir() if p.name != RUNS_LOCK)  # its run numbers' lock
    rec = json.loads((root / "green" / "runs" / runs[0] / VERDICT_FILE).read_text(encoding="utf-8"))
    expect("the run directory is fresh and holds the verdict file, every listing, trx and log, and the record is "
        f"schema {RECORD_SCHEMA}",
        len(runs) == 1 and RUN_DIR.fullmatch(runs[0]) is not None and rec["verdict"] == "GREEN"
        and rec["schema"] == RECORD_SCHEMA
        and sorted(p.name for p in (root / "green" / "runs" / runs[0]).glob("*.trx"))
        == sorted([f"{a}.trx" for a in population] + [f"preflight-{a}.trx" for a in h.planted_preflight])
        and len(list((root / "green" / "runs" / runs[0]).glob("listing-*.txt"))) == len(fixtures.RAN), str(runs))
    expect("a GREEN code-lane gate leaves ONE growth sample (kb/Work PB4333): its run, its test phase (the preflight's "
        "seconds and the population's, kb/Work PB5872) and the Conformance cases it discovered",
        h.growth == [(runs[0], round(rec["timings"]["tests_s"] + rec["timings"]["preflight_s"], 1), 6)]
        and "tests_s" in rec["timings"], str(h.growth))


def case_01_growth_sample_cannot_be_written_said_never(expect):
    root, sink, gate, said = fixtures.world()
    o, hg = gate("growth-unwritable", plant={"growth-unwritable"})
    expect("a growth sample that cannot be written is said and never changes a GREEN verdict",
        o.verdict == "GREEN" and o.exit_code == 0 and hg.growth == [] and said("the growth sample was not recorded"),
        o.line)


def case_02_dropped_case_never_ran_gate_red(expect):
    root, sink, gate, said = fixtures.world()
    o, _ = gate("drop", plant={"drop"})
    expect("a dropped case is NEVER RAN, and the gate is RED",
        o.verdict == "RED" and sum(o.populations["Conformance"].never_ran.values()) == 1
        and said("NEVER RAN"), o.line)


def case_03_case_run_twice_ran_twice_gate_red(expect):
    root, sink, gate, said = fixtures.world()
    o, _ = gate("dup", plant={"duplicate"})
    expect("a case run twice is RAN TWICE, and the gate is RED",
        o.verdict == "RED" and sum(o.populations["Conformance"].ran_twice.values()) == 1, o.line)


def case_04_trx_definition_listing_never_printed_not_population(expect):
    root, sink, gate, said = fixtures.world()
    o, _ = gate("foreign", plant={"foreign"})
    expect("a trx definition the listing never printed is NOT IN THE POPULATION, and the gate is RED",
        o.verdict == "RED" and "Conformance POPULATION NOT EXACT" in o.line
        and o.populations["Conformance"].not_listed == Counter({"N.Conf.NeverListed": 1}), o.line)


def case_05_skipped_case_counted_skipped_never_ran_gate(expect):
    root, sink, gate, said = fixtures.world()
    o, _ = gate("skip", plant={"skip"})
    expect("a skipped case is counted skipped, never as ran — and the gate stays GREEN",
        o.verdict == "GREEN" and o.populations["Conformance"].skipped == 1 and "skipped 1" in o.line, o.line)


def case_06_host_wrote_trx_unmeasured_gate_red(expect):
    root, sink, gate, said = fixtures.world()
    o, _ = gate("no-trx", plant={"no-trx"})
    expect("a host that wrote no trx is UNMEASURED, and the gate is RED",
        o.verdict == "RED" and "Unit POPULATION UNMEASURED" in o.line, o.line)


def case_07_red_host_makes_gate_red_exit_1(expect):
    root, sink, gate, said = fixtures.world()
    o, h = gate("red", plant={"red"})
    expect("a red host makes the gate RED, exit 1, and every other host still ran its whole population",
        o.verdict == "RED" and o.exit_code == 1 and "Conformance RED" in o.line and fixtures.hosted_once(h)
        and o.populations["Unit"].exact and "first_red_s" in o.timings and h.growth == [], o.line)
    expect("a red host's whole output, its failure message included, reaches the console through test_leg_report.py",
        said("PLANTED-RED-MESSAGE") and said("Conformance: RED"), "\n".join(sink[-20:]))


def case_08_host_exhaustion_is_not_run_naming_the_resource(expect):
    """each PRIMARY signature, as a recorded host-exhaustion run shows it, beside a secondary symptom."""
    from gate_verdict import read_verdict
    root, sink, gate, said = fixtures.world()
    for tag, resource in (("pagefile-quota", "commit limit"), ("commitment-limit", "commit limit"), ("out-of-memory", "memory")):
        o, _ = gate(f"x-{tag}", plant={f"exhausted-{tag}"})
        r = read_verdict(o.verdict)
        run = next(p for p in (root / f"x-{tag}" / "runs").iterdir() if p.is_dir())
        rec = json.loads((run / VERDICT_FILE).read_text(encoding="utf-8"))
        expect(f"a red whose every case is the host's ({tag}) is NOT RUN [host-exhausted], exit 2, an ENVIRONMENT cause, "
               f"naming {resource} and both unjudged cases: never GREEN, never RED",
               o.verdict == "NOT RUN [host-exhausted]" and o.exit_code == 2 and r.cause is not None
               and r.cause.carried == "environment" and f"HOST EXHAUSTED ({resource} exhausted)" in o.line
               and "2 case(s) UNJUDGED" in o.line and "Conformance RED" not in o.line
               and rec["unjudged"] == {"Conformance": ["N.Conf.A", "N.Conf.B"]} and rec["peak_commit_bytes"] == 7 << 30
               and (run / gate_mod.UNJUDGED_FILE).read_text(encoding="utf-8").splitlines()
               == ["Conformance: N.Conf.A", "Conformance: N.Conf.B"], o.line)


def case_08a_a_starved_non_observation_alone_is_not_run_naming_processor_time(expect):
    """a gate whose only red is a harness non-observation on a saturated host measured nothing about the
    change: NOT RUN [host-exhausted] naming processor time, so the train lane blames no member on it."""
    root, sink, gate, said = fixtures.world()
    o, _ = gate("x-starved", plant={"starved-alone"})
    expect("a starved non-observation alone is NOT RUN [host-exhausted], exit 2, naming processor time and one unjudged "
           "case, and says to wait for the processors, not the commit",
           o.verdict == "NOT RUN [host-exhausted]" and o.exit_code == 2
           and "HOST EXHAUSTED (processor time exhausted)" in o.line and "1 case(s) UNJUDGED" in o.line
           and "RepoDrift RED" not in o.line and "free commit" not in o.line and "processors are free" in o.line, o.line)


def case_09_secondary_symptoms_alone_stay_red(expect):
    root, sink, gate, said = fixtures.world()
    o, _ = gate("empty-only", plant={"empty-only"})
    expect("an empty output and a silent exit with no primary signature are a test RED (exit 1), nothing unjudged",
           o.verdict == "RED" and o.exit_code == 1 and "Conformance RED" in o.line and "HOST EXHAUSTED" not in o.line
           and o.unjudged == {}, o.line)


def case_10_mixed_run_red_for_the_genuine_red_naming_the_unjudged_apart(expect):
    root, sink, gate, said = fixtures.world()
    o, _ = gate("mixed", plant={"exhausted-mixed"})
    expect("a genuine failure beside host signatures is RED for the genuine one (Unit RED) and names Conformance's "
           "two cases UNJUDGED apart, not as a test red",
           o.verdict == "RED" and o.exit_code == 1 and "Unit RED" in o.line and "Conformance RED" not in o.line
           and "HOST EXHAUSTED (commit limit exhausted): 2 case(s) UNJUDGED" in o.line
           and o.unjudged == {"Conformance": ["N.Conf.A", "N.Conf.B"]}, o.line)


def case_11_host_that_could_not_start_is_unjudged_whole(expect):
    root, sink, gate, said = fixtures.world()
    o, _ = gate("nostart", plant={"exhausted-nostart"})
    expect("a test host that could not start (its log: 0x8007000E, no trx) is the host's whole: its UNMEASURED "
           "population is no test red, and the verdict is NOT RUN [host-exhausted] naming memory",
           o.verdict == "NOT RUN [host-exhausted]" and "the whole of Unit" in o.line and "memory" in o.line
           and "Unit POPULATION UNMEASURED" not in o.line and o.unjudged.get("Unit") == ["*"], o.line)


def case_12_a_non_observation_is_unjudged_and_red_only_the_second_time(expect):
    """THE UNOBSERVED CLASS (DESIGN-landing-pipeline.md section 3.1): a harness non-observation no
    host-resource signature takes (both attempts at 58 % busy, a measured reading) is no test red."""
    from gate_fake_host import FakeHost
    from gate_verdict import read_verdict
    from pathlib import Path
    root, sink, gate, said = fixtures.world()
    alone, _ = gate("unobs-alone", plant={"unobserved"})
    r = read_verdict(alone.verdict)
    expect("a non-observation alone, on a host with processors to spare, is NOT RUN [unobserved], exit 2, an ENVIRONMENT "
           "cause, naming the case; no test red and nothing unjudged by the host",
           alone.verdict == "NOT RUN [unobserved]" and alone.exit_code == 2 and r.cause is not None
           and r.cause.carried == "environment" and "UNOBSERVED: 1 case(s)" in alone.line and "RepoDrift RED" not in alone.line
           and alone.unobserved == {"RepoDrift": ["N.Drift.A"]} and alone.unjudged == {}, alone.line)
    mixed, _ = gate("unobs-mixed", plant={"unobserved-mixed"})
    expect("beside a genuine red it is RED for the genuine one (Unit RED) and keeps RepoDrift's case apart as UNOBSERVED",
           mixed.verdict == "RED" and "Unit RED" in mixed.line and "RepoDrift RED" not in mixed.line
           and mixed.unobserved == {"RepoDrift": ["N.Drift.A"]}, mixed.line)

    def regate(d: Path, **fake):
        host = FakeHost(d, d / "gate.lock", **fake)
        return gate_mod.Gate(host, d / "runs", say=sink.append).run(), host
    d = root / "twice"
    d.mkdir()
    first, _ = regate(d, plant={"unobserved"})
    second, h2 = regate(d, plant={"unobserved"})
    expect("the same case unobserved again in a gate of the same tree that carries the first run is RED — UNJUDGED TWICE, "
           "exit 1, and the second gate ran only that case",
           first.verdict == "NOT RUN [unobserved]" and second.verdict == "RED" and second.exit_code == 1
           and "UNJUDGED TWICE: 1 case(s)" in second.line and "RepoDrift: N.Drift.A" in second.line
           and h2.cases_run == ["RepoDrift: N.Drift.A"], f"{second.line} {h2.cases_run}")
    d = root / "again"
    d.mkdir()
    regate(d, plant={"unobserved"})
    passed, h3 = regate(d)
    expect("observed and passed the second time it is GREEN naming the case OBSERVED AND PASSED, and the record's "
           "observed_again holds it for the release rule",
           passed.verdict == "GREEN" and passed.observed_again == {"RepoDrift": ["N.Drift.A"]}
           and "OBSERVED AND PASSED here (N.Drift.A)" in passed.line and h3.cases_run == ["RepoDrift: N.Drift.A"],
           f"{passed.line} {h3.cases_run}")
    d = root / "starved-second"
    d.mkdir()
    regate(d, plant={"unobserved"})
    starved, _ = regate(d, plant={"starved-alone"})
    expect("a second run whose host shows the starved signature counts for nothing: NOT RUN [host-exhausted], never "
           "UNJUDGED TWICE",
           starved.verdict == "NOT RUN [host-exhausted]" and "UNJUDGED TWICE" not in starved.line, starved.line)


def case_13_the_host_death_of_train_20261129T182540Z_is_unjudged_and_red_only_the_second_time(expect):
    """THE UNJUDGED (NOT RUN) CLASS OF A HOST THAT DIED (DESIGN-landing-pipeline.md section 3.1), replayed from the Unit
    host of the recorded logs/train-lane-20261129T182540Z-gate1.log (`gate_fake_host.died_log`): vstest's abort line, the host's own `Passed!`
    line over the cases its trx holds, `Test Run Aborted.`, exit 1, and listed cases no trx reports. Recorded, that gate
    read `RED — Unit RED; Unit POPULATION NOT EXACT` and its one member was named red."""
    from gate_fake_host import FakeHost
    from gate_verdict import read_verdict
    from pathlib import Path
    root, sink, gate, said = fixtures.world()
    abort = "The active test run was aborted. Reason: Test host process crashed : Process path: "
    alone, _ = gate("died", plant={"died-Unit"})
    r = read_verdict(alone.verdict)
    expect("a host that died, alone, is NOT RUN [host-died], exit 2, an ENVIRONMENT cause, naming the death and the listed "
           "case it never reported; no test red, no POPULATION NOT EXACT and no pass of it recorded",
           alone.verdict == "NOT RUN [host-died]" and alone.exit_code == 2 and r.cause is not None
           and r.cause.carried == "environment" and "Unit's test host DIED (" + abort in alone.line
           and "1 listed case(s) never ran" in alone.line and "Unit RED" not in alone.line
           and "POPULATION NOT EXACT" not in alone.line and list(alone.died) == ["Unit"]
           and alone.died["Unit"].startswith(abort) and "Unit" not in alone.recorded, alone.line)
    beside, _ = gate("died-red", plant={"died-Unit", "red"})
    expect("beside a test red it is RED for the test red (Conformance RED) and names the death apart, its unreported case "
           "no POPULATION reason of its own",
           beside.verdict == "RED" and "Conformance RED" in beside.line and "Unit RED" not in beside.line
           and "Unit POPULATION NOT EXACT" not in beside.line and "Unit's test host DIED" in beside.line, beside.line)

    def regate(d: Path, **fake):
        host = FakeHost(d, d / "gate.lock", **fake)
        return gate_mod.Gate(host, d / "runs", say=sink.append).run(), host
    d = root / "twice"
    d.mkdir()
    first, _ = regate(d, plant={"died-Unit"})
    second, h2 = regate(d, plant={"died-Unit"})
    expect("the same host dead again in the next gate of the tree is RED — UNJUDGED TWICE, exit 1, naming the run it died "
           "in first; that gate ran Unit whole (its death no case explains) and no other host",
           first.verdict == "NOT RUN [host-died]" and second.verdict == "RED" and second.exit_code == 1
           and "UNJUDGED TWICE: Unit's test host DIED again (it died in run 000001-" in second.line
           and list(second.died_before) == ["Unit"] and second.died_before["Unit"][0].startswith("000001-")
           and h2.hosts_run == ["Unit"] and h2.cases_run == [f"Unit: {n}" for n in h2.POPULATION["Unit"]],
           f"{second.line} {h2.hosts_run}")
    d = root / "again"
    d.mkdir()
    regate(d, plant={"died-Unit"})
    passed, h3 = regate(d)
    expect("a host that died, observed and passed whole the next time, is GREEN naming the host OBSERVED AND PASSED "
           "(`host_case`), and the record's observed_again holds it for the release rule",
           passed.verdict == "GREEN" and passed.observed_again == {"Unit": ["Unit host died"]}
           and "OBSERVED AND PASSED here (Unit host died)" in passed.line and h3.hosts_run == ["Unit"], passed.line)
    d = root / "exhausted-second"
    d.mkdir()
    regate(d, plant={"died-Unit", "red"})
    starved, _ = regate(d, plant={"died-Unit", "exhausted-pagefile-quota"})
    expect("a host dead again in a run whose host shows a resource signature counts for nothing: NOT RUN "
           "[host-exhausted] naming the death, never UNJUDGED TWICE",
           starved.verdict == "NOT RUN [host-exhausted]" and "UNJUDGED TWICE:" not in starved.line
           and "Unit's test host DIED" in starved.line, starved.line)
    after, _ = regate(d, plant={"died-Unit"})
    expect("its death is still handed forward: the gate after the hold, on a clean host, dead again, is RED — UNJUDGED "
           "TWICE", after.verdict == "RED" and "UNJUDGED TWICE: Unit's test host DIED again" in after.line, after.line)


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
