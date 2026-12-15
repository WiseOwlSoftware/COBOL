#!/usr/bin/env python3
"""A re-gate, the population that cannot be listed, and the audits that stop the gate (DESIGN-orchestrator-loop.md section 16.2)."""
import json
import os
import re
from pipeline.capacity import (ExclusiveLock, GateSlots, Heartbeat, QueueAbandoned, Slot,  # noqa: E402
                       gate_class_from_env)
from pathlib import Path
from test_population import (GATED_ASSEMBLIES, LINUX_GATE_RESULTS, Population, PopulationError,  # noqa: E402
                             UnreadableTrx, check as check_population, failed_results, list_population, not_passed, passed_cases,
                             parse_listing, red_classes, scrubbed_env, synthetic_listing, synthetic_trx)

import sys

import fixtures
import selftest_cases
from gate_fake_host import FakeHost
from standard_streams import ensure_utf8

gate_mod = selftest_cases.subject(__file__)   # scripts/gate.py
from gate_host import CI_BOUNCE_RESULTS, FIRST_CLASSES, ONLY_CASES, _no_slot, host_env
from self_tests import RED, reported
from detached import kill_tree, pid_alive
import sharedfile
Gate = gate_mod.Gate
from gate_verdict import VERDICT, read_verdict
from gate_runs import VERDICT_FILE, run_dirs


def case_00_re_gate_hands_every_host_classes_red(expect):
    root, sink, gate, said = fixtures.world()
    d = root / "first"
    d.mkdir()
    first_host = FakeHost(d, d / "gate.lock", plant={"red"}, trees=["tree-red"])
    Gate(first_host, d / "runs", say=sink.append).run()
    bounce = d / CI_BOUNCE_RESULTS / "test-results-Linux-shard-2"
    bounce.mkdir(parents=True)
    synthetic_trx(bounce / "Unit.trx", [("N.Bounced.Case", ["Failed"]), ("N.Unit.A", ["Passed"])])
    again_host = FakeHost(d, d / "gate.lock", trees=["tree-fixed"])
    sink.clear()
    again = Gate(again_host, d / "runs", say=sink.append).run()
    named = Path(again_host.envs["Unit"].get(FIRST_CLASSES, ""))
    expect("a re-gate hands every population host the classes red at the previous run and in the bounce (one file, "
        "FIRST_CLASSES), says so, and still runs and checks the whole population (the preflight's hosts run only their "
        "declared classes, so nothing orders them: kb/Work PB5872)",
        again.verdict == "GREEN" and again.first == ["N.Bounced", "N.Conf"]
        and all(v.get(FIRST_CLASSES) == str(named) for n, v in again_host.envs.items() if not n.startswith("preflight-"))
        and all(FIRST_CLASSES not in v for n, v in again_host.envs.items() if n.startswith("preflight-"))
        and fixtures.hosted_once(again_host)
        and named.read_text(encoding="utf-8") == "N.Bounced\nN.Conf\n"
        and said("2 class(es) red at the previous run or the merge queue run first")
        and "2 class(es) first" in again.line and all(p.exact for p in again.populations.values()),
        f"{again.line} {again.first}")
    (bounce / "Unit.trx").write_text("<TestRun><Results><UnitTestResult outcome=\"" + chr(1) + "\"/>",
                                     encoding="utf-8", newline="\n")
    torn_host = FakeHost(d, d / "gate.lock", trees=["tree-torn"])
    sink.clear()
    torn = Gate(torn_host, d / "runs", say=sink.append).run()
    kept = list(run_dirs(d / "runs")[-1].glob("unreadable-*"))
    expect("an unreadable trx among the first classes' sources is named and KEPT in the run directory (never as a .trx a "
        "later reader would glob), and the gate goes on GREEN without it (kb/Work PB3661)",
        torn.verdict == "GREEN" and said(str(bounce / "Unit.trx")) and len(kept) == 1
        and kept[0].name == "unreadable-test-results-Linux-shard-2-Unit.trx.bad", f"{torn.line} {kept}")
    stray = {"WISEOWL_COBOL_GATE_FIRST": "elsewhere", "WISEOWL_COBOL_GATE_ONLY": "elsewhere", "WISEOWL_COBOL_SHARD": "1/2",
             "VSTestTestCaseFilter": "FullyQualifiedName~Nothing"}
    os.environ.update(stray)
    try:
        observations = Path("run") / "Unit.observations.log"
        env = host_env(None, observations)
        ordered = host_env(Path("run") / "first-classes.txt", observations)
        retried = host_env(None, observations, Path("run") / "only-Unit.txt")
    finally:
        for k in stray:
            os.environ.pop(k, None)
    expect("a test host's environment is scrubbed of a stray ordering file, retry file, shard and VSTest property, and "
        "carries this gate's own first classes and retry file only when it has them",
        not set(stray) & set(env) and ordered[FIRST_CLASSES] == str(Path("run") / "first-classes.txt")
        and "WISEOWL_COBOL_SHARD" not in ordered and "VSTestTestCaseFilter" not in ordered
        and ONLY_CASES not in ordered and retried[ONLY_CASES] == str(Path("run") / "only-Unit.txt")
        and FIRST_CLASSES not in retried)
    expect("a test host writes the harness observation log into the run directory, one file per host (PB3108)",
        env.get("WISEOWL_COBOL_HARNESS_LOG") == str(observations) == ordered.get("WISEOWL_COBOL_HARNESS_LOG"),
        str(env.get("WISEOWL_COBOL_HARNESS_LOG")))


def case_01_population_cannot_be_listed_not_run_population(expect):
    root, sink, gate, said = fixtures.world()
    o, h = gate("population", plant={"population"})
    expect("a population that cannot be listed is NOT RUN [population], exit 2, and the one verdict reader classifies "
        "it BRANCH: the tree's own test projects (review R2-1 of wave 1150)",
        o.verdict == "NOT RUN [population]" and o.exit_code == 2 and h.built
        and "planted: `--list-tests` exited 1" in o.line
        and read_verdict(o.line[len(VERDICT):]).branch_carried, o.line)


def case_02_red_audit_tracked_rendered_view_known_before(expect):
    root, sink, gate, said = fixtures.world()
    o, h = gate("audit", plant={"audit"})
    expect("a red audit (a tracked rendered view) that is known before the slot STOPS the gate before the build: RED, the "
        "audit named, no test ran",
        o.verdict == "RED" and o.exit_code == 1 and "RENDERED VIEWS RED" in o.line and "NO TEST RAN" in o.line
        and h.audited and not h.built and not o.runs and not h.envs and sink[-1] == o.line
        and said("PLANTED-AUDIT-OUTPUT"), o.line)
    expect("the corpus fetch runs BEFORE the gate slot is taken, a red audit never queues for one (kb/Work PB2524), and "
        "the audits are no event of the main thread's order: they run beside it (kb/Work PB4326)",
        h.slots_taken == 0 and h.events == ["fetch"] and o.slot is None
        and gate("order")[1].events == ["fetch", "slot", "build"],
        str(h.events))


def case_03_audit_turns_red_while_gate_queues_slot(expect):
    root, sink, gate, said = fixtures.world()
    o, h = gate("audit-slot", plant={"audit-slot"})
    expect("an audit that turns RED while the gate queues for the slot ends the gate AT ONCE (kb/Work PB5322): RED, the "
        "audit named, the ticket withdrawn, the slot never taken, nothing built, the verdict written and its line "
        "printed; a planted queue that never lets the gate in returns in seconds, not at the slot",
        o.verdict == "RED" and o.exit_code == 1 and "RENDERED VIEWS RED" in o.line
        and "ticket was withdrawn and the slot never taken" in o.line and h.slots_taken == 0 and not h.ticket_live
        and o.slot is None and not h.built and not o.runs and h.events == ["fetch", "slot"]
        and sink[-1] == o.line and run_dirs(root / "audit-slot" / "runs")[-1].joinpath(VERDICT_FILE).exists()
        and o.timings.get("slot_wait_s", 99) < 30, f"{o.line} {h.events}")


def case_04_gate_test_phase_writes_heartbeat_line_console(expect):
    root, sink, gate, said = fixtures.world()
    d = root / "slow-host"
    d.mkdir()
    slow = FakeHost(d, d / "gate.lock", plant={"slow-host"})
    beats: list[str] = []
    def console(line: str) -> None:
        beats.append(line)
        if "tests running" in line:
            slow.beat_seen.set()
    steps = iter(range(0, 10**9, 100))   # the arm's own clock: 100 s a reading, a beat every 300 s
    o = Gate(slow, d / "runs", say=console, heartbeat=lambda: Heartbeat(300.0, lambda: float(next(steps))),
             heartbeat_poll_s=0.01).run()
    expect("a gate in its test phase writes a heartbeat line to its console while its hosts run and say nothing "
        "(kb/Work PB5097), and the line names the hosts finished and the seconds since they started; the clock is "
        "the arm's own, so no wall-clock limit decides it",
        o.verdict == "GREEN" and any(re.search(r"build-local: tests running, 0 of \d+ test host\(s\) finished, \d+ s since the "
                                               r"hosts started", b) for b in beats), f"{o.line} {beats[-5:]}")


def case_05_audit_red_only_after_test_hosts_have(expect):
    root, sink, gate, said = fixtures.world()
    o, h = gate("audit-late", plant={"audit-late"})
    expect("an audit that is RED only after the test hosts have started STOPS them: the verdict is RED, the audit "
        "named, the hosts' partial results are NOT measured (no population) (kb/Work PB4326); the first hosts are the "
        "preflight's (kb/Work PB5872), so they are the ones stopped, and no population host starts",
        o.verdict == "RED" and o.exit_code == 1 and "RENDERED VIEWS RED" in o.line
        and "beside the preflight was RED and STOPPED its hosts" in o.line
        and all(n.startswith("preflight-") for n in h.hosts_run)
        and h.built and not o.runs and not o.populations and h.stopped_by_audit.is_set()
        and sink[-1] == o.line and said("PLANTED-AUDIT-OUTPUT"), f"{o.line} {h.events}")
    o2, h2 = gate("audit-late-no-preflight", plant={"audit-late"}, preflight={})
    expect("with no preflight declared, the population's hosts are the first, and the late RED audit STOPS them",
        o2.verdict == "RED" and "STOPPED them" in o2.line and not o2.populations and h2.stopped_by_audit.is_set()
        and not any(n.startswith("preflight-") for n in h2.hosts_run) and h2.hosts_run, f"{o2.line} {h2.hosts_run}")


def case_06_red_self_test_said_at_once_stops_hosts_runner_runs_on(expect):
    """A RED SELF-TEST IS SAID AT ONCE (DESIGN-test-build-ci.md section 3.14.10), end to end: the real runner over a
    planted tree is the SELF-TESTS audit of the real `Host.audits`, beside test hosts that run until the gate stops them.
    One self-test ends RED once a host runs; a slower one ends RED only once the hosts are stopped, and says so, so the
    order is proved by what it saw, never by a clock."""
    root, sink, _gate, _said = fixtures.world()
    marks = root / "marks"
    marks.mkdir()
    started, stopped = marks / "host-started", marks / "hosts-stopped"
    command = fixtures.planted_self_tests(root / "planted", {
        "test_quick.py": fixtures.red_once(started, "planted: the quick red, once a test host runs",
                                           "planted: no test host ever started"),
        "test_slow.py": fixtures.red_once(stopped, "planted: the slow red, which saw the test hosts stopped before it "
                                                   "ended", "planted: the slow red never saw the test hosts stopped")})
    timeline: list[str] = []
    d = root / "red-at-once"
    d.mkdir()
    host = fixtures.RealAudits(d, command, timeline, started, stopped, {"audit-late", "tooling"})

    def say(line: str) -> None:
        sink.append(line)
        timeline.append(line)
    o = Gate(host, d / "runs", say=say).run()
    quick = "⛔ SELF-TESTS: scripts/test_quick.py ended RED — FAIL     planted: the quick red, once a test host runs"
    slow = ("⛔ SELF-TESTS: scripts/test_slow.py ended RED — FAIL     planted: the slow red, which saw the test hosts "
            "stopped before it ended")
    block = next((i for i, line in enumerate(timeline) if line.startswith("--- audit SELF-TESTS (")), None)
    stop = timeline.index("hosts stopped") if "hosts stopped" in timeline else None
    shown = "\n".join(timeline)
    expect("the first red self-test's line is printed the moment the runner says it, and the gate stops the test hosts "
           "then: both before the slower self-test ended (it saw the hosts stopped) and before the audit's block",
           quick in timeline and stop is not None and block is not None and timeline.index(quick) < stop < block
           and "    FAIL     planted: the slow red, which saw the test hosts stopped before it ended" in timeline, shown)
    expect("a later red self-test is said at once too, after the stop and before the block, and each red's line once",
           slow in timeline and stop is not None and block is not None and stop < timeline.index(slow) < block
           and sink.count(quick) == 1 and sink.count(slow) == 1, shown)
    expect("the runner ran on to its end: the audit's block names both red self-tests and ends in the runner's own verdict",
           any(line.startswith("self-test scripts/test_quick.py: RED (exit 1)") for line in sink)
           and any(line.startswith("self-test scripts/test_slow.py: RED (exit 1)") for line in sink)
           and any(line.startswith("=== SELF-TESTS: RED — 2 of 2 failed: scripts/test_quick.py, scripts/test_slow.py")
                   for line in sink) and "=== SELF-TESTS: RED (see above) ===" in sink, shown)
    record = json.loads(run_dirs(d / "runs")[-1].joinpath(VERDICT_FILE).read_text(encoding="utf-8"))
    expect("the verdict is the gate's RED for a red audit that stopped the hosts, and the record's reason is "
           "`SELF-TESTS RED`",
           o.verdict == "RED" and o.exit_code == 1 and o.line.startswith(VERDICT + "RED — SELF-TESTS RED — fail-fast: ")
           and "STOPPED" in o.line and record.get("audit_reds") == ["SELF-TESTS RED"] and sink[-1] == o.line, o.line)
    gd = root / "green"
    gd.mkdir()
    green = fixtures.RealAudits(gd, fixtures.planted_self_tests(root / "planted-green", {
        "test_a.py": "print('PASS     planted: green')\n", "test_b.py": "print('PASS     planted: green')\n"}),
        [], marks / "green-started", marks / "green-stopped", {"tooling"})
    sink.clear()
    g = Gate(green, gd / "runs", say=sink.append).run()
    expect("a green pair says nothing at once and stops nothing: the gate is GREEN and the block holds the runner's GREEN",
           g.verdict == "GREEN" and not any(line.startswith("⛔ SELF-TESTS:") for line in sink)
           and not green.stopped_by_audit.is_set()
           and any(line.startswith("=== SELF-TESTS: GREEN — 2 ran") for line in sink), g.line)


def case_07_a_runner_another_audit_stops_after_it_said_a_red_is_red(expect):
    """THE FIRST RED STOPS THE REST after a red self-test was said (DESIGN-test-build-ci.md section 3.14.10): the real
    runner over a planted tree says one self-test RED while a slower one runs; another audit then ends RED and stops the
    runner, process tree and all. The runner had judged the tree RED: it is RED, never STOPPED, and its block is its
    output up to the stop, which reports the red it said. The other audit ends once the red was said and the slower
    self-test has started. That self-test sleeps until it is killed: the runner runs it as the root of a process job of
    its own (scripts/process_job.py), inside the audit's and in a session of its own on POSIX, and the stop of the
    runner's tree ends it, so it is gone when the audits return, never ended on its own (its 60 s are a hang guard,
    and it marks an end of its own). The runner's temp directory is the case's own, so nothing is left behind."""
    root, *_ = fixtures.world()
    marks = root / "marks"
    marks.mkdir()
    heard_mark, slow_pid, slow_ended = marks / "heard", marks / "slow.pid", marks / "slow.ended"
    command = fixtures.planted_self_tests(root / "planted", {
        "test_quick.py": "import sys\nprint('FAIL     planted: the quick red')\nsys.exit(1)\n",
        "test_slow.py": ("import os, pathlib, sys, time\n"
                         f"pid = pathlib.Path({str(slow_pid)!r})\npart = pid.with_name(pid.name + '.part')\n"
                         "part.write_text(str(os.getpid()), encoding='utf-8')\nos.replace(part, pid)\n"
                         "time.sleep(60)\n"
                         f"pathlib.Path({str(slow_ended)!r}).touch()\n"
                         "print('FAIL     planted: the slow red ended')\nsys.exit(1)\n")})
    temp = root / "runner-temp"
    temp.mkdir()
    env = {**os.environ, "TEMP": str(temp), "TMP": str(temp), "TMPDIR": str(temp)}
    other = ("import pathlib, sys, time\n"
             f"m, s = pathlib.Path({str(heard_mark)!r}), pathlib.Path({str(slow_pid)!r})\nend = time.monotonic() + 60\n"
             "while not (m.exists() and s.exists()) and time.monotonic() < end:\n    time.sleep(0.05)\n"
             "print('planted: the other audit, RED once the red self-test was said')\nsys.exit(1)\n")
    d = root / "stopped-after-said"
    d.mkdir()
    host = fixtures.RealAudits(d, command, [], marks / "started", marks / "stopped", set(),
                               others=(("OTHER-RED", ["-c", other]),))
    heard: list[str] = []

    def at_once(red) -> None:
        heard.append(red.line)
        heard_mark.touch()
    reasons = host.audits(lambda **kw: _no_slot(**kw, env=env), heard.append, False, None, at_once=at_once)
    pid = sharedfile.read_text(slow_pid)
    try:
        expect("the stop of the runner's tree ends the slower self-test, a process job inside it in a session of its "
               "own: it is gone when the audits return, and it never ended on its own",
               pid is not None and not pid_alive(int(pid)) and not slow_ended.exists(),
               f"slow self-test pid {pid}, ended on its own {slow_ended.exists()}")
    finally:
        if pid is not None and pid_alive(int(pid)):
            kill_tree(int(pid))   # the case's own leftover, whatever it found
    shown = "\n".join(heard)
    said = "⛔ SELF-TESTS: scripts/test_quick.py ended RED — FAIL     planted: the quick red"
    start = next((i for i, line in enumerate(heard) if line.startswith("--- audit SELF-TESTS (")), None)
    end = heard.index("=== SELF-TESTS: RED (see above) ===") if "=== SELF-TESTS: RED (see above) ===" in heard else None
    block = heard[start + 1:end] if start is not None and end is not None and start < end else []
    expect("the other audit's red stopped the runner after it said a red self-test: the runner is RED in the reasons, in "
           "the audits' order, never STOPPED",
           reasons == ["SELF-TESTS RED", "OTHER-RED RED"] and said in heard and block
           and heard.index(said) < start and not any(line.startswith("--- audit SELF-TESTS: STOPPED") for line in heard)
           and any(line.startswith("=== OTHER-RED is RED: 1 audit(s) still running stopped") for line in heard), shown)
    expect("its block is its output up to the stop: it reports the red it said and no self-test it did not end, and "
           "says it was stopped",
           reported("\n".join(block)) == {"scripts/test_quick.py": RED}
           and not any("planted: the slow red ended" in line for line in heard)
           and any(line.startswith("SELF-TESTS: STOPPED after ") and "after it said 1 red self-test(s)" in line
                   for line in block), shown)


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
