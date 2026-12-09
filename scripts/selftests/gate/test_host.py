#!/usr/bin/env python3
"""The REAL host's reads, which the planted `FakeHost` replaces everywhere else (DESIGN-orchestrator-loop.md section 16.2, kb/Work
PB5433): a module split that drops an import its real host needs is invisible to every case that plants the host, and the first
gate run after it ends NOT RUN [driver] on a NameError. Each case asks one real read that touches the names a split moves."""
import sys

import selftest_cases
from standard_streams import ensure_utf8

gate_mod = selftest_cases.subject(__file__)   # scripts/gate.py
from gate_host import Host, _Live


def case_00_real_host_reads_toolchain(expect):
    found = Host(gate_mod.REPO).toolchain()
    expect("the real host's toolchain read answers (the NOT RUN cause or None, the versions it found) from "
           "the toolchain.env the merged tree carries (kb/Work PB5459), naming which, without raising",
           found.cause in (None, "toolchain", "toolchain-unread") and found.matched == (found.cause is None)
           and isinstance(found.tools, str) and bool(found.tools)
           and found.expected is not None and "toolchain.env" in found.expected.source, repr(found))


def case_01_real_host_names_its_lock_and_default_audits(expect):
    host = Host(gate_mod.REPO)
    expect("the real host names its gate lock inside the worktree's git directory and lists the audits a change that touches no "
           "tooling runs, less TOOLING_ONLY",
           host.lock_path().name == "cobol-gate.lock" and [n for n, _ in host.audit_commands(False)]
           and "SELF-TESTS" not in [n for n, _ in host.audit_commands(False)], "")


def case_02_real_host_captures_in_the_test_hosts_working_directory(expect):
    """kb/Work PB4333 R2-1: the capture compiles where the Conformance test host runs, the directory of its BUILT
    assembly (measured: `<project>/bin/Debug/net11.0`), never the project directory, which the fake host cannot see."""
    host = Host(gate_mod.REPO)
    try:
        where = host.test_output_dir("Conformance")
    except OSError as e:   # an unbuilt tree: the capture fails and nothing is carried, which the gate's cases hold
        expect("the real host names the Conformance assembly's output directory, or refuses an unbuilt tree", "expected one built" in str(e), str(e))
        return
    expect("the real host's capture directory is the one holding the built WiseOwl.Cobol.Tests.Conformance.dll, under bin/",
           (where / "WiseOwl.Cobol.Tests.Conformance.dll").is_file() and "bin" in where.parts
           and where != gate_mod.REPO / "tests" / "WiseOwl.Cobol.Tests.Conformance", str(where))


def case_03_real_host_starts_every_test_process_on_the_built_assembly(expect):
    """kb/Work PB6824: the gate's fixed overhead. The real host's listing and every test host start on the BUILT dll (vstest,
    no MSBuild evaluation of the project at each of an assembly's up to three starts), and the build is the solution filter
    that drops the Benchmarks project. Counts and command shapes, never wall time."""
    import json
    import re
    import subprocess
    import tempfile
    from pathlib import Path
    from unittest import mock
    import gate_host
    import test_population

    seen: list[list[str]] = []
    asm = next(iter(test_population.GATED_ASSEMBLIES))
    name = (gate_mod.REPO / test_population.GATED_ASSEMBLIES[asm]).name
    host = Host(gate_mod.REPO)
    with tempfile.TemporaryDirectory() as tmp:
        run_dir = Path(tmp) / "run"
        run_dir.mkdir()
        with (mock.patch.object(Host, "test_output_dir", return_value=Path(tmp)),
              mock.patch.object(Host, "watched", lambda self, cmd, *a, **k: seen.append(cmd) or 0),
              mock.patch.object(gate_host, "list_population", lambda project, **k: seen.append(["list", str(k["built"])]) or ({}, ""))):
            host.run_host(asm, run_dir, {}, lambda **k: k, asm, print)
            host.listing(asm, lambda **k: k)
        with mock.patch.object(subprocess, "run", lambda cmd, **k: seen.append(cmd) or subprocess.CompletedProcess(cmd, 0)):
            host.build(lambda **k: k)
    run_cmd, listing, build = seen
    expect("a test host starts vstest on the built dll with no project and no --no-build, and the listing starts on the same dll",
           run_cmd[0] == "dotnet" and run_cmd[1] == "te" + "st" and run_cmd[2].endswith(f"{name}.dll")
           and "--no-build" not in run_cmd and not any(a.endswith(".csproj") for a in run_cmd)
           and listing[1].endswith(f"{name}.dll"), repr(seen))
    expect("the gate builds the solution filter, never the whole solution", build[:3] == ["dotnet", "build", gate_host.GATE_BUILD], repr(build))
    sln = (gate_mod.REPO / "WiseOwl.Cobol.sln").read_text(encoding="utf-8-sig")
    in_sln = sorted(p for p in re.findall(r'"([^"]*[.]csproj)"', sln) if "Benchmarks" not in p)
    slnf = json.loads((gate_mod.REPO / gate_host.GATE_BUILD).read_text(encoding="utf-8"))["solution"]
    expect("the solution filter is the solution less the Benchmarks project, no other project dropped",
           sorted(slnf["projects"]) == in_sln and slnf["path"] == "WiseOwl.Cobol.sln", f"{len(slnf['projects'])} vs {len(in_sln)}")
    # THE RUN COUNT: an assembly is started at most three times (listing, preflight, population), so a gate of N assemblies
    # starts at most 3N test processes and one build; a start folded away lowers the pin, one added fails here.
    expect("the gate starts at most 3 test hosts per assembly (listing, preflight, population)",
           gate_host.HOST_STARTS_PER_ASSEMBLY == 3, str(gate_host.HOST_STARTS_PER_ASSEMBLY))


class _Proc:
    """A registered audit process of `_Live`: `popen.poll()` None while running, a kill that may report the tree survived."""

    def __init__(self, pid: int, survives: bool) -> None:
        self.pid, self.survives, self.killed = pid, survives, False
        self.popen = self

    def poll(self) -> None:
        return None

    def kill(self) -> None:
        self.killed = True
        if self.survives:
            raise OSError(f"process_job: pids [{self.pid}] of a tree survived its kill")


def case_04_a_tree_that_survives_its_kill_neither_spares_its_siblings_nor_hides_the_red_audit(expect):
    """kb/Work PB6856: gate 000008 reported `AUDITS FAILED` after a RED audit because `_Live.stop_all` raised at the first survivor."""
    live = _Live()
    first, stuck, last = _Proc(1, False), _Proc(2, True), _Proc(3, False)
    live.procs.update((first, stuck, last))
    try:
        live.stop_all()
        raised = ""
    except OSError as e:
        raised = str(e)
    expect("every registered process is killed although one tree survived its kill, and the failure is raised after the loop",
           first.killed and stuck.killed and last.killed and "[2]" in raised and live.stopped == {1, 2, 3}, f"{raised!r} {live.stopped}")
    said: list[str] = []
    Host._stop_the_rest(live, "CITATIONS", "RED", said.append)
    expect("the audit phase says the stop failed, names the red audit, and does not raise",
           len(said) == 1 and "CITATIONS is RED" in said[0] and "stopping the audits still running FAILED" in said[0], repr(said))
    said.clear()
    Host._stop_the_rest(_Live(), "CITATIONS", "RED", said.append)
    expect("with nothing running the stop says nothing", said == [], repr(said))


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
