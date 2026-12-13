#!/usr/bin/env python3
"""The lanes of a change (the toolchain, INERT, TOOLING, post-build self-tests) (DESIGN-orchestrator-loop.md section 16.2)."""
import json
from collections import Counter
from pathlib import Path
from test_population import (GATED_ASSEMBLIES, LINUX_GATE_RESULTS, Population, PopulationError,  # noqa: E402
                             UnreadableTrx, check as check_population, failed_results, list_population, not_passed, passed_cases,
                             parse_listing, red_classes, scrubbed_env, synthetic_listing, synthetic_trx)

import sys

import fixtures
import selftest_cases
from standard_streams import ensure_utf8

gate_mod = selftest_cases.subject(__file__)   # scripts/gate.py
from gate_audits import AUDITS, TOOLING_ONLY
from gate_verdict import ENVIRONMENT, GREEN_READING, NOT_RUN, NOT_RUN_CAUSES, VERDICT, Reading, read_verdict
Gate = gate_mod.Gate
from gate_host import Host, killed_by_signal, suite_case_ids, suite_rows
from gate_legs import Legs
from gate_verdict import HostRun, Outcome
from gate_runs import VERDICT_FILE, run_dirs


def case_00_script_self_tests_audits_tooling_only_post(expect):
    root, sink, gate, said = fixtures.world()
    o, h = gate("tooling-no", plant=set())
    o2, h2 = gate("tooling-yes", plant={"tooling"})
    rec = json.loads(run_dirs(root / "tooling-yes" / "runs")[-1].joinpath(VERDICT_FILE).read_text(encoding="utf-8"))
    rec_no = json.loads(run_dirs(root / "tooling-no" / "runs")[-1].joinpath(VERDICT_FILE).read_text(encoding="utf-8"))
    expect("the script self-tests (the audits in TOOLING_ONLY, and the post-build ones) run ONLY when the change touches "
        "tooling: the audits are told so, the post-build half runs beside the hosts only then, and the record says "
        "which (kb/Work PB4326)",
        h.tooling_seen is False and h2.tooling_seen is True and "post-build self-tests" not in h.events
        and "post-build self-tests" in h2.events and rec["tooling"] is True and rec_no["tooling"] is False,
        f"{h.events} {h2.events} {rec['tooling']} {rec_no['tooling']}")
    expect("the audits a change that touches no tooling runs are AUDITS less TOOLING_ONLY (SELF-TESTS), in order; with "
        "tooling they are all of AUDITS (the real host; kb/Work PB4326)",
        [n for n, _ in Host(root).audit_commands(False)] == [n for n, _ in AUDITS if n not in TOOLING_ONLY]
        and "SELF-TESTS" not in [n for n, _ in Host(root).audit_commands(False)]
        and Host(root).audit_commands(True) == AUDITS and TOOLING_ONLY == ("SELF-TESTS",)
        and "SELF-TESTS" in [n for n, _ in AUDITS], str(TOOLING_ONLY))
    two = Outcome(runs=[HostRun("Unit", 0, False, 30.0, 30.0), HostRun("Conformance", 0, False, 60.0, 60.0)],
                  timings={"tests_s": 60.0})
    expect("the verdict file records, per assembly whose population host ran (an assembly the preflight ran whole has "
        "none, and its preflight host's seconds are the record's `preflight`), the seconds its host ran and the hosts' "
        "effective concurrency (their summed wall seconds over the span they took; kb/Work PB4326, PB5872)",
        sorted(rec_no["assembly_wall_s"]) == sorted(a for a in GATED_ASSEMBLIES if a not in h.planted_preflight_whole())
        and sorted(rec_no["preflight"]["hosts_s"]) == sorted(h.planted_preflight)
        and all(isinstance(v, float) for v in rec_no["assembly_wall_s"].values())
        and isinstance(rec_no["effective_concurrency"], float)
        and Legs.concurrency(two) == 1.5 and Legs.assembly_walls(two) == {"Conformance": 60.0, "Unit": 30.0}
        and Legs.concurrency(Outcome()) is None and Legs.assembly_walls(Outcome()) == {},
        f"{rec_no['assembly_wall_s']} {rec_no['effective_concurrency']}")


def case_01_host_whose_tools_not_toolchain_env_s(expect):
    root, sink, gate, said = fixtures.world()
    o, h = gate("toolchain", plant={"toolchain"})
    expect("a host whose tools are not toolchain.env's is NOT RUN [toolchain] before anything runs, naming the tool, "
        "exit 2, an ENVIRONMENT cause (kb/Work PB4007); it tells no worker to install a tool or edit the manifest, "
        "naming the toolchain bump as the one way a host's tools move (kb/Work PB5459)",
        o.verdict == NOT_RUN_CAUSES["toolchain"].verdict and o.exit_code == 2 and h.toolchain_checked
        and "jdk 23.0.2 (toolchain.env 27.0.1)" in o.line and h.events == [] and not o.runs
        and "A worker installs nothing and edits no toolchain.env" in o.line and "Install" not in o.line
        and not read_verdict(o.line[len(VERDICT):]).branch_carried, o.line)


def case_01a_host_that_could_not_read_a_tool_s_version(expect):
    root, sink, gate, said = fixtures.world()
    o, h = gate("toolchain-unread", plant={"toolchain-unread"})
    expect("a host that could not read a tool's version just now (its probe did not answer) is NOT RUN "
        "[toolchain-unread], its own ENVIRONMENT cause: it names the tool and what happened, says the tool is not shown "
        "to be missing, and gives no install advice; nothing runs, exit 2 (kb/Work PB5616)",
        o.verdict == NOT_RUN_CAUSES["toolchain-unread"].verdict != NOT_RUN_CAUSES["toolchain"].verdict
        and o.exit_code == 2 and h.toolchain_checked and h.events == [] and not o.runs
        and "dotnet-sdk did not answer within 60 s" in o.line and "NOT shown to be missing" in o.line
        and "Install" not in o.line and "absent" not in o.line
        and read_verdict(o.line[len(VERDICT):]) == Reading(NOT_RUN, NOT_RUN_CAUSES["toolchain-unread"])
        and NOT_RUN_CAUSES["toolchain-unread"].carried == ENVIRONMENT, o.line)


def case_02_gate_names_toolchain_ran_under_verdict_line(expect):
    root, sink, gate, said = fixtures.world()
    o, h = gate("toolchain-named")
    expect("a gate names the toolchain it ran under, in its verdict line and its record (kb/Work PB4007)",
        "toolchain dotnet-sdk 10.0.403, python 3.15.2" in o.line and o.toolchain == "dotnet-sdk 10.0.403, python 3.15.2",
        o.line)


def case_03_change_inert_lane_kb_work_pb2878_runs(expect):
    root, sink, gate, said = fixtures.world()
    o, h = gate("inert", plant={"inert"})
    expect("a change in the INERT LANE (kb/Work PB2878) runs the audits and then ends GREEN, with no fetch, slot, build "
        "or test host, the lane recorded",
        o.verdict == "GREEN" and o.exit_code == 0 and "INERT LANE (kb/Work PB2878)" in o.line
        and h.audited and h.events == [] and not h.built and not o.runs and o.lane == "inert"
        and o.tooling is False and h.tooling_seen is False and h.growth == []
        and read_verdict(o.line[len(VERDICT):]) == GREEN_READING, f"{o.line} {h.events}")
    expect("the gate hands its audits the change it classified its lane from: (the base, the measured tree) (kb/Work "
        "PB5225)", h.change_seen == ("0" * 40, "tree-1") and (o.base, o.tree) == h.change_seen,
        f"{h.change_seen} {o.base} {o.tree}")


def case_04_red_audit_red_inert_lane_too_audits(expect):
    root, sink, gate, said = fixtures.world()
    o, h = gate("inert-audit", plant={"inert", "audit"})
    expect("a red audit is RED in the inert lane too: the audits ARE the inert lane's gate",
        o.verdict == "RED" and o.exit_code == 1 and h.audited and h.events == [] and o.lane == "inert"
        and "RENDERED VIEWS RED" in o.line, o.line)


def case_05_change_tooling_lane_kb_work_pb4395_runs(expect):
    root, sink, gate, said = fixtures.world()
    o, h = gate("tooling-lane", plant={"tooling-lane"})
    rec = json.loads(run_dirs(root / "tooling-lane" / "runs")[-1].joinpath(VERDICT_FILE).read_text(encoding="utf-8"))
    expect("a change in the TOOLING LANE (kb/Work PB4395) runs the audits WITH the script self-tests and then ends "
        "GREEN, with no fetch, slot, build or test host, its record saying `lane: tooling`",
        o.verdict == "GREEN" and o.exit_code == 0 and "TOOLING LANE (kb/Work PB4395)" in o.line
        and h.audited and h.tooling_seen is True and h.events == [] and not h.built and not o.runs
        and o.lane == "tooling" and rec["lane"] == "tooling" and rec["tooling"] is True and h.growth == []
        and read_verdict(o.line[len(VERDICT):]) == GREEN_READING, f"{o.line} {h.events}")


def case_06_red_audit_red_tooling_lane_audits_self(expect):
    root, sink, gate, said = fixtures.world()
    o, h = gate("tooling-lane-audit", plant={"tooling-lane", "audit"})
    expect("a red audit is RED in the tooling lane: the audits and the self-tests ARE its gate",
        o.verdict == "RED" and o.exit_code == 1 and h.audited and h.events == [] and not h.built
        and o.lane == "tooling" and "RENDERED VIEWS RED" in o.line, o.line)


def case_07_red_post_build_self_test_one_reads(expect):
    root, sink, gate, said = fixtures.world()
    o, h = gate("post-build", plant={"post-build", "tooling"})
    expect("a red post-build self-test (one that reads the built assemblies, kb/Work PB2563) runs beside the hosts and "
        "makes the gate RED after them, its output printed whole",
        o.verdict == "RED" and o.exit_code == 1 and "POST-BUILD SELF-TESTS RED" in o.line
        and fixtures.hosted_once(h) and not any(r.red for r in o.runs)
        and said("PLANTED-POST-BUILD-RED"), o.line)


def case_08_post_build_self_test_terminated_from_outside_is_named(expect):
    """A post-build self-test's exit 143 (a SIGTERM) is named as terminated from outside, not reported as a bare
    `RED (exit 143)`. The REAL `Host.built_self_tests` is run over a runner that
    answers each shape of a signal's end."""
    class Runner:
        def __init__(self, rc):
            self.rc = rc

        def _captured(self, cmd, spawn, live=None):
            return self.rc, f"self-test scripts/filter_population.py --self-test: RED (exit {self.rc})\n", 2076.4

        def verdict_dir(self):
            return []

    def run(rc):
        return Host.built_self_tests(Runner(rc), dict)
    reds, lines = run(143)
    expect("exit 143 (SIGTERM through a shell) is a verdict line naming the signal and the seconds, and the step is still "
        "the one RED reason the gate's record reads",
        reds == ["POST-BUILD SELF-TESTS RED"]
        and lines[-1].startswith("=== POST-BUILD SELF-TESTS: KILLED by signal 15 after 2076.4 s (exit 143)"), lines[-1])
    reds_posix, lines_posix = run(-9)
    expect("a POSIX signal death (a negative code) is named the same way", lines_posix[-1].startswith(
        "=== POST-BUILD SELF-TESTS: KILLED by signal 9 after"), lines_posix[-1])
    reds_red, lines_red = run(1)
    reds_ok, lines_ok = run(0)
    expect("an ordinary failure and a pass are not named a kill",
        reds_red == ["POST-BUILD SELF-TESTS RED"] and reds_ok == [] and not any("KILLED" in l for l in lines_red + lines_ok),
        lines_red)
    expect("only a code a signal can produce is one: 0, 1, 2, 128 and 193 are not, 129, 143 and -15 are",
        [killed_by_signal(c) for c in (0, 1, 2, 128, 193, 129, 143, -15, None)]
        == [None, None, None, None, None, 1, 15, 15, None])


def case_09_suite_lane_runs_audits_generator_and_added_cases(expect):
    root, sink, gate, said = fixtures.world()
    o, h = gate("suite-lane", plant={"suite-lane"})
    rec = json.loads(run_dirs(root / "suite-lane" / "runs")[-1].joinpath(VERDICT_FILE).read_text(encoding="utf-8"))
    expect("a change in the SUITE LANE runs the audits, the generated suite and the changed cases, handed that suite, and "
        "ends GREEN with no fetch, slot, gate build or population host, its record saying `lane: suite`",
        o.verdict == "GREEN" and o.exit_code == 0 and "SUITE LANE:" in o.line and h.audited and h.events == ["suite"]
        and not h.built and h.slots_taken == 0 and not o.runs and o.lane == "suite" and rec["lane"] == "suite"
        and bool(h.suite_seen) and all(Path(d).name == "suite" for d in h.suite_seen.values()),
        f"{o.line} {h.events} {h.suite_seen}")


def case_10_suite_lane_red_on_an_added_case_or_an_audit(expect):
    root, sink, gate, said = fixtures.world()
    o, h = gate("suite-red", plant={"suite-lane", "suite-red"})
    expect("a changed case that fails makes the suite lane RED, its rows' count on the line",
        o.verdict == "RED" and o.exit_code == 1 and "SUITE LANE RED" in o.line and "1 failed" in o.line
        and o.lane == "suite", o.line)
    o, h = gate("suite-audit", plant={"suite-lane", "audit"})
    expect("a red audit makes the suite lane RED before any case runs",
        o.verdict == "RED" and o.exit_code == 1 and h.events == [] and o.lane == "suite" and "RENDERED VIEWS RED" in o.line,
        f"{o.line} {h.events}")


#: A case the generator keeps out of every per-edition manifest (`portable: unverified`, generate.py `Case.in_suite`):
#: only the `wiseowl` manifest, which the Conformance suite rows read, holds it.
UNVERIFIED_CASE = """      *>--- conformance-case
      *> id: lane-unverified
      *> rules: [2002-SR-10.5.2-6]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LANEUNV.
       PROCEDURE DIVISION.
           STOP RUN.
"""


def case_11_suite_lane_runs_a_non_portable_case_by_its_conformance_rows(expect):
    root, sink, gate, said = fixtures.world()
    folder = root / "conformance-suite" / "cases" / "10.5-X"
    folder.mkdir(parents=True)
    (folder / "lane_unverified.cob").write_text(UNVERIFIED_CASE, encoding="utf-8", newline="\n")
    (folder / "lane_unverified.out").write_text("", encoding="utf-8", newline="\n")
    (folder / "sub.cob").write_text("       IDENTIFICATION DIVISION.\n", encoding="utf-8", newline="\n")
    ids = suite_case_ids(root, ["conformance-suite/cases/10.5-X", "conformance-suite/cases/none"])
    stem = "WiseOwl.Cobol.Tests.Conformance.ConformanceSuiteTests_P"
    listed = Counter({f"{stem}3.SuiteTest_IsNoWorseThanItsVerdictAllows(edition: \"2002\", id: \"lane-unverified\")": 1,
                      f"{stem}9.SuiteTest_IsNoWorseThanItsVerdictAllows(edition: \"2014\", id: \"lane-unverified\")": 1,
                      f"{stem}9.SuiteTest_IsNoWorseThanItsVerdictAllows(edition: \"2014\", id: \"lane-unverified-2\")": 1,
                      f"{stem}4.WiseOwlRefusal_RefusesTheSourceWithItsDiagnostic(id: \"lane-unverified\", edition: \"85\")": 1,
                      "WiseOwl.Cobol.Tests.Conformance.Other.Row(id: \"lane-unverified\")": 1})
    rows, missing = suite_rows(listed, ids)
    _, absent = suite_rows(listed, ["lane-unverified", "never-generated"])
    expect("the suite lane names a `portable: unverified` case (in no per-edition manifest, so `run.py --suites` could not "
           "run it) by its header, skips a file with none, and selects its Conformance suite rows at every edition and "
           "its refusal rows, never a longer id's row or another class's; an id no row runs is named",
           ids == ["lane-unverified"] and len(rows) == 3 and not missing
           and all("id: \"lane-unverified\"" in r and "ConformanceSuiteTests_P" in r for r in rows)
           and absent == ["never-generated"], f"{ids} {rows} {missing} {absent}")


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
