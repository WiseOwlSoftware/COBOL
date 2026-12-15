#!/usr/bin/env python3
"""Cases of `pipeline run` (scripts/pipeline/cli.py) and the governor it runs under (scripts/pipeline/capacity.py;
DESIGN-pipeline.md section 5.6): a run plans only what it may start and refuses the rest; the class table is the
design's and each class holds its own pool; a run's whole tree is governed, a grandchild that asks for Normal included;
at a cap of one a second run waits, and takes the slot once the holder dies; the exclusive class holds every gate slot;
`pipeline gate` runs the worktree's own gate, whose slot is the `gate` class; a test case runs in the environment every
test host starts in, and a filtered one is held to the population guard (scripts/filter_population.py) before it runs.
Every case uses its own slot directory and child budget, never the repository's.
Run: python scripts/self_tests.py --only scripts/selftests/pipeline/cli/test_run.py"""
from __future__ import annotations

import os
import re
import subprocess
import sys
import threading
import time
from pathlib import Path

import selftest_cases
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

cli = selftest_cases.subject(__file__)   # scripts/pipeline/cli.py
capacity = cli.capacity

REPO = selftest_cases.REPO
CLI = REPO / "scripts" / "pipeline" / "cli.py"
GUARD_S = 120.0   # a HANG guard: a child that has not said its line by then has failed; never a speed bound


class _Child:
    """A child process whose output lines are read on a thread, so a case can wait for one."""

    def __init__(self, argv: list[str], env: dict[str, str]):
        self.proc = subprocess.Popen(argv, cwd=REPO, env=env, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE,
                                     stderr=subprocess.STDOUT, text=True, encoding="utf-8", errors="replace")
        self.lines: list[str] = []
        self._thread = threading.Thread(target=self._read, daemon=True)
        self._thread.start()

    def _read(self) -> None:
        for line in self.proc.stdout:
            self.lines.append(line.rstrip("\n"))

    def saw(self, pattern: str) -> bool:
        return any(re.search(pattern, ln) for ln in self.lines)

    def wait_for(self, pattern: str) -> bool:
        end = time.monotonic() + GUARD_S
        while time.monotonic() < end:
            if self.saw(pattern):
                return True
            if self.proc.poll() is not None and not self._thread.is_alive():
                return self.saw(pattern)
            time.sleep(0.05)
        return False

    def finish(self) -> int:
        try:
            rc = self.proc.wait(timeout=GUARD_S)
        except subprocess.TimeoutExpired:
            self.proc.kill()
            rc = self.proc.wait(timeout=GUARD_S)
        self._thread.join(timeout=10)
        return rc


def _env(slots: Path) -> dict[str, str]:
    """A child's environment: its own child budget under `slots`, and no governed job named, so it makes its own."""
    env = {k: v for k, v in os.environ.items() if k not in (capacity.GOVERNED_ENV, capacity.CHECK_HELD_ENV)}
    env[capacity.CHILD_DIR_ENV] = str(slots / capacity.CHILD_SUBDIR)
    env["PYTHONPATH"] = os.pathsep.join([str(REPO / "scripts"), str(REPO / "scripts" / "pipeline")])
    return env


def _run(slots: Path, *argv: str) -> list[str]:
    return [sys.executable, str(CLI), "run", "--slot-dir", str(slots), *argv]


def _wait_file(path: Path) -> str:
    """Python source that waits until `path` exists (the case's signal to go on)."""
    return f"import pathlib, time\nwhile not pathlib.Path({str(path)!r}).exists(): time.sleep(0.05)\n"


def case_a_a_run_plans_its_steps_and_refuses_what_it_may_not_start(expect):
    projects = {"unit": "tests/U/", "conformance": "tests/C/"}
    steps = cli.plan(["unit:FullyQualifiedName~X", "selftest:scripts/selftests/a/test_b.py"], True, ["cobol", "x.cbl"],
                     projects)
    expect.equal("the build, each case, then the command", [s.argv for s in steps],
                 [("dotnet", "build", cli.SOLUTION), (*cli.DOTNET_TEST, "tests/U/", "--filter", "FullyQualifiedName~X"),
                  (sys.executable, "scripts/self_tests.py", "--only", "scripts/selftests/a/test_b.py"), ("cobol", "x.cbl")])
    for cases, build, command, why in (
            (["nope"], False, [], "no test target"),
            (["selftest:"], False, [], "name the self-test"), ([], False, [*cli.DOTNET_TEST, "x"], "starts `dotnet test`"),
            ([], False, ["pwsh", "scripts/build-local.ps1"], "starts `scripts/build-local.ps1`"),
            ([], False, [], "nothing to run")):
        try:
            cli.plan(cases, build, command, projects)
            got = "planned"
        except ValueError as e:
            got = str(e)
        expect(f"refused: {cases or command or 'nothing'}", why in got, got)
    expect.equal("a test case is a test step guarded by its project and filter; an unfiltered one has no guard",
                 [(s.test, s.guard) for s in cli.plan(["unit:FullyQualifiedName~X", "unit"], False, [], projects)],
                 [(True, ("tests/U/", "FullyQualifiedName~X")), (True, None)])
    expect.equal("the build targets' test targets are the cases a run knows",
                 sorted(cli.test_projects()), sorted(n for n, t in __import__("json").loads(
                     cli.TARGETS.read_text(encoding="utf-8"))["targets"].items() if t.get("kind") == "test"))


def case_b_the_class_table_is_the_designs_and_each_class_holds_its_own_pool(expect):
    text = (REPO / "docs" / "rearchitecture" / "DESIGN-pipeline.md").read_text(encoding="utf-8")
    section = text[text.index("### 5.6 "):text.index("### 5.7 ")]
    table = section[section.index("| Class | Holds |"):]
    named = re.findall(r"^\| (\w+) \|", table.split("\n\n")[0], re.M)[1:]
    expect.equal("the design's class table names the governor's classes", sorted(named), sorted(capacity.CLASSES))
    expect("every class holds a pool the governor has", all(c.pool in capacity.POOLS for c in capacity.CLASSES.values()),
           repr(capacity.CLASSES))
    slots = scratch_dir("governor-classes-")
    for name, cls in capacity.CLASSES.items():
        with capacity.hold(name, "case b", say=lambda _s: None, root=slots) as slot:
            held = capacity.GateSlots(slots, pool=cls.pool).state().held
            cap = capacity.GateSlots(slots, pool=cls.pool).settings().effective_cap(cls.pool)
            expect.equal(f"{name}: holds {'every slot' if cls.whole else 'one slot'} of the {cls.pool.name} pool",
                         (slot.directory, len(held)), (slots / cls.pool.subdir if cls.pool.subdir else slots,
                                                         cap if cls.whole else 1))
    try:
        capacity.hold("nope", "case b", root=slots)
        got = "held"
    except ValueError as e:
        got = str(e)
    expect("a class the table does not name is refused", "not a class of the governor" in got, got)


def case_c_a_runs_whole_tree_is_governed_and_a_grandchild_cannot_leave_below_normal(expect):
    slots = scratch_dir("governor-job-")
    grandchild = ("import os, process_job\nprocess_job.set_priority_normal()\n"
                  "name = os.environ['" + capacity.GOVERNED_ENV + "']\n"
                  "print('GRANDCHILD', process_job.runs_below_normal(os.getpid()), process_job.in_job_named(name), "
                  "process_job.job_limits(name), name, flush=True)\n")
    child = f"import subprocess, sys\nsys.exit(subprocess.run([sys.executable, '-c', {grandchild!r}]).returncode)\n"
    run = _Child(_run(slots, "--", sys.executable, "-c", child), _env(slots))
    rc = run.finish()
    said = next((ln.split() for ln in run.lines if ln.startswith("GRANDCHILD ")), None)
    expect.equal("the run is GREEN", (rc, run.saw(r"^=== PIPELINE RUN: GREEN")), (0, True))
    expect("the grandchild spoke", said is not None, "\n".join(run.lines))
    if os.name == "nt" and said is not None:
        expect.equal("a grandchild that sets Normal still runs BelowNormal, inside the run's own governed job",
                     said[1:3], ["True", "True"])
        expect("the job is the run's, not the runner's", said[-1] != os.environ.get(capacity.GOVERNED_ENV), said[-1])
        expect.equal("the job holds every member at BelowNormal under the host's CPU cap",
                     " ".join(said[3:5]), f"(True, {capacity.cpu_rate_basis_points()})")
    elif said is not None:
        expect.equal("POSIX: the grandchild's niceness is at least BelowNormal's", said[1], "True")
    expect.equal("the run wrote the child budget's cap as the host's budget",
                 (slots / capacity.CHILD_SUBDIR / capacity.CHILD_CAP_FILE).read_text(encoding="ascii").strip(),
                 str(capacity.budget_processors()))


def case_d_at_a_cap_of_one_a_second_run_waits_until_the_holder_dies(expect):
    slots = scratch_dir("governor-cap-")
    never = slots / "never"
    capacity.GateSettings.write(slots / capacity.RUN_POOL.subdir, "cap", 1, None, "the case's cap", "self-test")
    first = _Child(_run(slots, "--label", "first", "--", sys.executable, "-c", "print('FIRST IN', flush=True)\n"
                        + _wait_file(never)), _env(slots))
    second = None
    try:
        expect("the first run holds the run pool's one slot", first.wait_for(r"^FIRST IN"), "\n".join(first.lines))
        second = _Child(_run(slots, "--label", "second", "--", sys.executable, "-c", "print('SECOND IN', flush=True)"),
                        _env(slots))
        expect("the second run waits next in line while the first holds the slot",
               second.wait_for(r"next in line; all 1 slot\(s\) of the run pool are held"), "\n".join(second.lines))
        expect("and has not started its command", not second.saw(r"^SECOND IN"), "\n".join(second.lines))
        first.proc.kill()        # the holder dies without releasing: the OS drops its lock, its job kills its child
        first.finish()
        expect("once the holder is dead the second takes the slot and runs", second.wait_for(r"^SECOND IN"),
               "\n".join(second.lines))
        expect.equal("and is GREEN", (second.finish(), second.saw(r"^=== PIPELINE RUN: GREEN")), (0, True))
    finally:
        for c in (first, second):
            if c is not None and c.proc.poll() is None:
                c.proc.kill()
                c.finish()


def case_e_the_exclusive_class_holds_every_gate_slot_and_a_gate_waits_for_it(expect):
    slots = scratch_dir("governor-exclusive-")
    gate = ("import sys\nfrom pipeline import capacity\n"
            f"with capacity.hold('gate', 'case e', say=lambda s: print(s, flush=True), root=__import__('pathlib').Path({str(slots)!r})):\n"
            "    print('GATE IN', flush=True)\n")
    with capacity.hold("exclusive", "case e", say=lambda _s: None, root=slots):
        state = capacity.GateSlots(slots).state()
        expect.equal("the exclusive holder holds every slot of the gate pool", len(state.held), state.cap)
        waiter = _Child([sys.executable, "-c", gate], _env(slots))
        expect("a gate waits while the exclusive stage runs",
               waiter.wait_for(r"next in line; all \d+ slot\(s\) of the gate pool are held"), "\n".join(waiter.lines))
        expect("and has not taken a slot", not waiter.saw(r"^GATE IN"), "\n".join(waiter.lines))
    expect("once the exclusive stage ends the gate takes its slot", waiter.wait_for(r"^GATE IN"), "\n".join(waiter.lines))
    expect.equal("and exits cleanly", waiter.finish(), 0)


def case_f_the_gate_verb_runs_the_worktrees_own_gate_and_its_slot_is_the_gate_class(expect):
    expect.equal("`pipeline gate` runs the worktree's own gate, its base passed on",
                 cli.gate_argv(REPO, "abc123"), [sys.executable, str(REPO / "scripts" / "gate.py"), "--base", "abc123"])
    expect.equal("with no base the gate decides its own", cli.gate_argv(REPO, None),
                 [sys.executable, str(REPO / "scripts" / "gate.py")])
    try:
        got = repr(cli.gate_argv(scratch_dir("gate-verb-"), None))
    except ValueError as e:
        got = str(e)
    expect("a directory that carries no gate is refused", "carries no scripts/gate.py" in got, got)
    host = (REPO / "scripts" / "gate_host.py").read_text(encoding="utf-8")
    body = host[host.index("    def take_slot("):host.index("    def widen_slot(")]
    expect("the gate's build and hosts hold the governor's `gate` class (capacity.hold), never a pool of their own",
           'capacity.hold("gate", ' in body and ".acquire(" not in body, body)


def case_g_a_test_case_runs_in_the_test_host_environment_and_a_filter_naming_no_test_is_refused(expect):
    import filter_population as fp
    slots = scratch_dir("governor-population-")
    seen = slots / "env.txt"
    probe = ("import os, pathlib\npathlib.Path(" + repr(str(seen)) + ").write_text(' '.join(str(os.environ.get(k)) for k in "
             "('WISEOWL_COBOL_PROBE', 'VSTEST_PROBE', 'DOTNET_CLI_UI_LANGUAGE')), encoding='utf-8')\n")
    asked: list[list[str]] = []

    def vstest(live: bool):
        def run(cmd: list[str]) -> tuple[int, str]:
            asked.append(cmd)
            return fp.listing("U.Tests.X") if live else fp.listing(extra=fp.NO_MATCH)
        return run

    said: list[str] = []
    saved = {k: os.environ.get(k) for k in ("WISEOWL_COBOL_PROBE", "VSTEST_PROBE")}
    os.environ.update({"WISEOWL_COBOL_PROBE": "1", "VSTEST_PROBE": "1"})
    try:
        with capacity.hold("run", "case g", say=lambda _s: None, root=slots) as slot:
            test_step = cli.Step("unit:FullyQualifiedName~X", (sys.executable, "-c", probe), test=True,
                                 guard=("tests/U/", "FullyQualifiedName~X"))
            rc = cli.run([test_step], 1, slot, say=said.append, vstest=vstest(True))
            expect.equal("a guarded case whose filter names a test runs, GREEN",
                         (rc, said[-1].startswith(cli.VERDICT + "GREEN")), (0, True))
            expect.equal("the case ran in the test host environment: no product or vstest variable, in English",
                         seen.read_text(encoding="utf-8").split(), ["None", "None", "en"])
            expect.equal("the guard asked about the case's own project and filter",
                         [(c[2], c[c.index("--filter") + 1]) for c in asked], [("tests/U/", "FullyQualifiedName~X")])
            said.clear()
            seen.unlink()
            rc = cli.run([test_step], 1, slot, say=said.append, vstest=vstest(False))
            expect.equal("a filter that names no test is RED before any step runs",
                         (rc, len(said), "population guard" in said[-1], seen.exists()), (1, 1, True, False))
            asked.clear()
            plain = cli.Step("selftest:x", (sys.executable, "-c", "pass"))
            expect.equal("an unguarded step asks the guard nothing",
                         (cli.run([plain], 1, slot, say=lambda _s: None, vstest=vstest(False)), asked), (0, []))
    finally:
        for k, v in saved.items():
            if v is None:
                os.environ.pop(k, None)
            else:
                os.environ[k] = v


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
