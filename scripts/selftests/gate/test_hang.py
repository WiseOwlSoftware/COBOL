#!/usr/bin/env python3
"""The gate's HANG WATCHDOG (scripts/gate_watchdog.py; DESIGN-test-build-ci.md section 3.14.16): a planted host
that blocks for ever, judged by the REAL watchdog over a real process tree (`Host.watched`), ends the gate HUNG naming the test its
stacks show; the window comes from the committed weights; the watchdog's rule on planted readings; the naming on the shape a
real `dotnet-stack report` prints; and the next gate of the same tree, which reds a host HUNG again in a name the first hang
named (UNJUDGED TWICE, DESIGN-landing-pipeline.md section 3.1)."""
import json
import sys
from pathlib import Path

import fixtures
import selftest_cases
from standard_streams import ensure_utf8

gate_mod = selftest_cases.subject(__file__)   # scripts/gate.py
import gate_watchdog as wd  # noqa: E402
from gate_fake_host import PLANTED_STACKS  # noqa: E402
from gate_host import ONLY_CASES  # noqa: E402
from gate_runs import VERDICT_FILE  # noqa: E402
from gate_verdict import HUNG, HUNG_READING, RED_READING, read_verdict  # noqa: E402


def _record(root: Path, name: str) -> dict:
    run = next(p for p in sorted((root / name / "runs").iterdir()) if p.is_dir())
    return json.loads((run / VERDICT_FILE).read_text(encoding="utf-8"))


def case_00_a_host_that_blocks_for_ever_ends_the_gate_hung_naming_its_test(expect):
    root, sink, gate, said = fixtures.world()
    o, h = gate("hang", plant={"hang-Unit"})
    expect("a Unit host that blocks for ever (a real process at no CPU) is judged HUNG by the real watchdog, killed, and the "
           "gate ends HUNG (exit 1), never RED and never waiting for ever",
           o.verdict == HUNG and o.exit_code == 1 and read_verdict(o.line.split(": ", 1)[1].rstrip(" =")) == HUNG_READING, o.line)
    expect("the verdict names the test the stacks show (the outermost test-assembly frame, an async state machine read as its "
           "method) and the stacks file",
           "WiseOwl.Cobol.Tests.Unit.MessagingPeerTests.AReceive_GetsTheMessage" in o.line and "Unit.hang-stacks.txt" in o.line, o.line)
    rec = _record(root, "hang")
    hung = rec["hung"][0] if rec.get("hung") else {}
    expect("the record keeps the hang: its host, tests, the repository assemblies on its stacks and their directories, "
           "which the train lane journals as the hang's evidence (train_lane.py `read_gate`)",
           hung.get("name") == "Unit" and hung.get("tests") == ["WiseOwl.Cobol.Tests.Unit.MessagingPeerTests.AReceive_GetsTheMessage"]
           and hung.get("modules") == ["WiseOwl.Cobol.Runtime", "WiseOwl.Cobol.Tests.Unit"]
           and hung.get("paths") == wd.module_paths(hung["modules"], h.repo) and "tests/_shared/" in hung["paths"], str(hung))
    expect("the other hosts ran to their end and are measured: only the hung host is unmeasured, and its unmeasured population "
           "is the hang's, no second reason",
           all(a in o.populations for a in ("Conformance", "Characterization")) and "Unit" not in o.populations
           and "POPULATION" not in o.line.split(" — ", 1)[1].split(" — ")[0], o.line)


def case_01_a_hang_beside_a_test_red_is_red_and_names_the_hang(expect):
    root, sink, gate, said = fixtures.world()
    o, _ = gate("hang-red", plant={"hang-Unit", "red"})
    expect("a test red beside the hang is the change's: the gate is RED, and the hang is named too",
           o.verdict == "RED" and "Conformance RED" in o.line and "Unit HUNG" in o.line
           and read_verdict("RED — x") == RED_READING, o.line)


def case_02_a_hung_preflight_host_ends_the_gate_hung_before_the_population(expect):
    root, sink, gate, said = fixtures.world()
    o, h = gate("hang-pre", plant={"hang-preflight-Characterization"})
    expect("a preflight host that hangs ends the gate HUNG at the preflight, the population not run, and the preflight's own "
           "record says HUNG, not RED",
           o.verdict == HUNG and "PREFLIGHT" in o.line and not any(not n.startswith("preflight-") for n in h.hosts_run)
           and o.preflight.get("verdict") == HUNG and o.preflight.get("reasons") == [], o.line)


def case_03_the_window_is_the_heaviest_class_of_the_committed_weights(expect):
    root, _, _, _ = fixtures.world()
    weights = root / "test-weights.json"   # the committed file's shape (scripts/shard_weights.py), planted
    weights.write_text(json.dumps({"schema": 1, "assemblies": {"Unit": {"N.Unit.Light": 2.5, "N.Unit.Heavy": 69.6}}}),
                       encoding="utf-8", newline="\n")
    w = wd.window_for("Unit", weights)
    expect("the Unit host's window is HANG_FACTOR times its heaviest class's merge-group median, and names that class",
           w.seconds == round(wd.HANG_FACTOR * 69.6, 1) and "Heavy" in w.why and "merge-group median" in w.why, repr(w))
    try:
        wd.window_for("NoSuchAssembly", weights)
        refused = False
    except ValueError as e:
        refused = "NoSuchAssembly" in str(e)
    expect("an assembly the weights do not measure has no window: refused, naming it (the host is then said unwatched)", refused, "")


def case_04_the_watchdog_rule_on_planted_readings(expect):
    def run(cpu_steps: list[float | None], sizes: list[int], window: float = 10.0) -> tuple[int | None, wd.Watchdog]:
        t = [0.0]
        cpu, size = iter(cpu_steps), iter(sizes)
        polls = [0]

        def poll():
            polls[0] += 1
            return 0 if polls[0] > len(cpu_steps) - 1 else None

        class P:   # one progress file whose size the plant steps
            def stat(self):
                class S:
                    st_size = next(size)
                    st_mtime_ns = 0
                return S()
        dog = wd.Watchdog(wd.Window(window, "planted"), poll_s=1.0, clock=lambda: t[0],
                          sleep=lambda s: t.__setitem__(0, t[0] + s))
        return dog.wait(poll, lambda: next(cpu), [P()], lambda _s: None), dog
    rc, dog = run([0.0] * 30, [5] * 30)
    expect("no CPU and no write for the window: HUNG (None), with the idle stretch and CPU it read", rc is None and dog.idle_s >= 10
           and dog.cpu_s == 0.0, repr((rc, dog.idle_s)))
    rc, _ = run([0.0] + [0.1 * i for i in range(1, 30)], [5] * 30)
    expect("a tree using CPU (10 % of a core) is never HUNG, though it writes nothing: it runs to its exit", rc == 0, repr(rc))
    rc, _ = run([0.0] * 30, list(range(30)))
    expect("a tree whose log grows is never HUNG, though it uses no CPU", rc == 0, repr(rc))
    rc, _ = run([None] * 30, [5] * 30)
    expect("a tree whose CPU cannot be read is never judged HUNG", rc == 0, repr(rc))


def case_05_the_naming_reads_the_shape_dotnet_stack_prints(expect):
    expect.equal("the outermost test-assembly frame of each thread, an async state machine read as its method, the shared "
                 "helpers inside it not named", wd.named_tests(PLANTED_STACKS),
                 ["WiseOwl.Cobol.Tests.Unit.MessagingPeerTests.AReceive_GetsTheMessage"])
    framework = ("Thread (0x1):\n  WiseOwl.Cobol.Tests.Unit!WiseOwl.Cobol.Tests.Shared.Gate.GateExecutor.RunTestCases()\n"
                 "Thread (0x2):\n  System.Private.CoreLib.il!System.Threading.Thread.Sleep(int32)\n")
    expect.equal("a thread in the gate framework alone, or in no test assembly, names no test", wd.named_tests(framework), [])
    expect.equal("the code a hang is in: every repository assembly on a test's thread", wd.stack_modules(PLANTED_STACKS),
                 ["WiseOwl.Cobol.Runtime", "WiseOwl.Cobol.Tests.Unit"])
    expect.equal("the directories those assemblies are built from, tests/_shared/ beside a test assembly, none for a module the "
                 "repository does not build", wd.module_paths(["WiseOwl.Cobol.Runtime", "WiseOwl.Cobol.Tests.Unit", "Other"], gate_mod.REPO),
                 ["src/WiseOwl.Cobol.Runtime/", "tests/WiseOwl.Cobol.Tests.Unit/", "tests/_shared/"])


def _regate(root: Path, name: str, plants: list[set[str]]) -> list[tuple]:
    """Gates of ONE planted worktree, one after another, each over a fake host planted with the next of `plants`:
    the second sees the first's run, as a train's second gate of the same tree does."""
    from gate_fake_host import FakeHost  # noqa: PLC0415
    d = root / name
    d.mkdir()
    out = []
    for plant in plants:
        host = FakeHost(d, d / "gate.lock", plant=plant)
        out.append((gate_mod.Gate(host, d / "runs", say=lambda _line: None).run(), host))
    return out


TEST = "WiseOwl.Cobol.Tests.Unit.MessagingPeerTests.AReceive_GetsTheMessage"   # the test PLANTED_STACKS name


def case_06_a_host_hung_again_in_a_test_the_first_hang_named_is_unjudged_twice(expect):
    """DESIGN-landing-pipeline.md section 3.1: the first hang is handed forward (`Carry.hung`) to the next gate of the
    same tree, which runs the hung assembly whole and nothing else."""
    root, _, _, _ = fixtures.world()
    (first, _), (second, h2) = _regate(root, "twice", [{"hang-Unit"}, {"hang-Unit"}])
    expect("the first hang is HUNG; the same host HUNG again in the test the first named is RED — UNJUDGED TWICE, exit 1, "
           "naming the test and the carried run; the second gate ran Unit whole and no other host",
           first.verdict == HUNG and second.verdict == "RED" and second.exit_code == 1
           and f"UNJUDGED TWICE: Unit HUNG again in {TEST}, which a carried run's hang named" in second.line
           and second.hung_before == {"Unit": [TEST]} and h2.hosts_run == ["Unit"] and ONLY_CASES not in h2.envs["Unit"],
           f"{second.line} {h2.hosts_run}")
    (_, _), (passed, h3) = _regate(root, "again", [{"hang-Unit"}, set()])
    expect("a hung host observed and passed the next time is GREEN naming the hung test OBSERVED AND PASSED, and the "
           "record's observed_again holds it for the release rule",
           passed.verdict == "GREEN" and passed.observed_again == {"Unit": [TEST]}
           and f"OBSERVED AND PASSED here ({TEST})" in passed.line and h3.hosts_run == ["Unit"], passed.line)
    (_, _), (starved, _), (after, _) = _regate(root, "exhausted", [{"hang-Unit", "red"},
                                                                   {"hang-Unit", "exhausted-pagefile-quota"}, {"hang-Unit"}])
    expect("a host HUNG again in a run whose host shows a resource signature counts for nothing: HUNG, naming the host's "
           "exhaustion, never UNJUDGED TWICE",
           starved.verdict == HUNG and "UNJUDGED TWICE:" not in starved.line and "HOST EXHAUSTED" in starved.line,
           starved.line)
    expect("its hang is still handed forward: the gate after the hold, on a clean host, HUNG again in the named test, is "
           "RED — UNJUDGED TWICE",
           after.verdict == "RED" and f"UNJUDGED TWICE: Unit HUNG again in {TEST}" in after.line, after.line)


def case_07_the_preflight_hang_of_train_20261208T121621Z_twice_is_unjudged_twice(expect):
    """The recorded hang (logs/train-lane-20261208T121621Z-gate1.log): the preflight-Characterization host HUNG with no
    test frame on its stacks, and the population did not run, so its run carries no pass: the hang is handed forward
    all the same, and the host is the name it hangs in."""
    root, _, _, _ = fixtures.world()
    plant = {"hang-preflight-Characterization", "stacks-no-test"}
    (first, _), (second, h2) = _regate(root, "twice", [plant, plant])
    expect("its first gate is HUNG at the PREFLIGHT with no test frame; its second, which carries no pass of the first, "
           "is RED — UNJUDGED TWICE at the PREFLIGHT naming the host, exit 1",
           first.verdict == HUNG and "no test frame on its stacks" in first.line and second.verdict == "RED"
           and second.exit_code == 1 and "in the PREFLIGHT" in second.line
           and "UNJUDGED TWICE: preflight-Characterization HUNG again in Characterization host hung" in second.line
           and not second.composed_from and h2.hosts_run == ["preflight-Characterization"], second.line)
    (_, _), (other, _) = _regate(root, "other", [plant, {"hang-preflight-Characterization"}])
    expect("a second hang in a name the first did not name (a test, where the first named none) is a first observation "
           "of it: HUNG again, never UNJUDGED TWICE",
           other.verdict == HUNG and "UNJUDGED TWICE:" not in other.line and TEST in other.line, other.line)


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
