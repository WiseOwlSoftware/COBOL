#!/usr/bin/env python3
"""The tree's drift test of WHOLE-POPULATION WORK RUNS BELOW NORMAL AND BOUNDED, BY CONSTRUCTION (DESIGN-test-build-ci.md
section 3.14.6, THE CHECK POOL; DESIGN-pipeline.md section 5.6; scripts/pipeline/capacity.py `hold_check` and `govern`).

The gate's checks (its audits, its preflight, the self-tests, a probe's controls) are started by many callers: the gate,
the READY stamp, the train's pre-check, the probe, and every agent and hand that proves its own head. A rule each caller
keeps is a rule the next caller forgets, so the rule is kept by the work itself: each ENTRY, a live script that runs
whole-population work, calls the guard its entry form needs first thing, whoever started it. This test holds that:
  - every live script that calls the work (POPULATION_CALLS: an audits run, a test host, the preflight) and can be run as
    a script is an ENTRY, and its `main` calls each guard ENTRIES names for it; a library with no entry form is reached
    only through one;
  - no live module outside an ENTRY's own file calls the standalone checks' bodies (`audits_only`, `named_audits`,
    `run_preflight`) in process, around their entry's guard;
  - the guards do what they say: a process started at Normal that takes a check slot runs BelowNormal, and so does every
    process it starts; at a cap of one the second check waits for the first; a check inside a holder's tree takes none.
Run: python scripts/self_tests.py --only scripts/selftests/_tree/check_pool/test_whole_population_entries.py"""
from __future__ import annotations

import ast
import json
import os
import subprocess
import sys
import threading
import time
from collections.abc import Mapping
from pathlib import Path

from pipeline import capacity
import live_tools
import process_job
import scratch_repo
import selftest_cases
import selftest_layout
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

REPO = selftest_cases.REPO

#: THE ENTRIES: each live script that runs whole-population work -> the guards its `main` calls. `hold_check` governs the
#: process and holds a check slot (a standalone check); `capacity.govern` only governs it: BelowNormal under the host's
#: CPU cap (the gate holds a gate slot, the self-tests' runner the machine-wide budget, the probe its landing slot).
ENTRIES: dict[str, tuple[str, ...]] = {
    "scripts/gate.py": ("hold_check", "capacity.govern"),
    "scripts/preflight.py": ("hold_check",),
    "scripts/self_tests.py": ("capacity.govern",),
    "scripts/probe.py": ("capacity.govern",),
}
#: The calls that ARE whole-population work: the gate host's methods that run the audits and a test host (gate_host.Host,
#: called on a host: `host.audits(...)`), and the standalone checks' bodies, by the file that defines and guards each.
HOST_METHODS = frozenset({"audits", "run_host"})
BODIES = {"audits_only": "scripts/gate.py", "named_audits": "scripts/gate.py", "run_preflight": "scripts/preflight.py"}


def _work(calls: list[str]) -> set[str]:
    """The whole-population work among `calls` (dotted names), by its leaf name."""
    leaves = [(c, c.rsplit(".", 1)[-1]) for c in calls]
    return {leaf for c, leaf in leaves if ("." in c and leaf in HOST_METHODS) or leaf in BODIES}


def _name(func: ast.expr) -> str:
    """The dotted name a call is spelled with: `f`, `mod.f`, `<expr>.f`."""
    if isinstance(func, ast.Name):
        return func.id
    if isinstance(func, ast.Attribute):
        inner = _name(func.value)
        return f"{inner or '<expr>'}.{func.attr}"
    return ""


def _self_test_code(name: str) -> bool:
    low = name.lower()
    return "self_test" in low or "selftest" in low or low.endswith("_arms")


def _calls(tree: ast.AST) -> list[str]:
    """Every call's dotted name, outside the functions named for a self-test."""
    out: list[str] = []

    def walk(node: ast.AST) -> None:
        for child in ast.iter_child_nodes(node):
            if isinstance(child, (ast.FunctionDef, ast.AsyncFunctionDef)) and _self_test_code(child.name):
                continue
            if isinstance(child, ast.Call):
                out.append(_name(child.func))
            walk(child)
    walk(tree)
    return out


def _runs_as_script(tree: ast.Module) -> bool:
    return any(isinstance(n, ast.If) and "__main__" in ast.unparse(n.test) for n in tree.body)


def _main(tree: ast.Module) -> ast.FunctionDef | None:
    return next((n for n in tree.body if isinstance(n, ast.FunctionDef) and n.name == "main"), None)


def _findings(sources: Mapping[str, str], entries: Mapping[str, tuple[str, ...]]) -> list[str]:
    """The drift of `sources` (repository path -> text) against `entries` (module docstring)."""
    found: list[str] = []
    for rel, text in sorted(sources.items()):
        if selftest_layout.in_tree(rel) or Path(rel).name.startswith("test_"):
            continue
        tree = ast.parse(text, filename=rel)
        work = _work(_calls(tree))
        if rel in entries:
            main = _main(tree)
            made = set(_calls(main)) | {c.rsplit(".", 1)[-1] for c in _calls(main)} if main is not None else set()
            found += [f"{rel}: its main does not call {g}: whole-population work started here would run at the "
                      f"starter's priority{', outside the check pool' if g == 'hold_check' else ''}"
                      for g in entries[rel] if g not in made]
        elif work and _runs_as_script(tree):
            found.append(f"{rel}: runs whole-population work ({', '.join(sorted(work))}) as a "
                         f"script, and is no ENTRY of {Path(__file__).name}: call the guard in its main and name it there")
        found += [f"{rel}: calls {body} in process, around the guard of {BODIES[body]}'s main: start the check as a "
                  f"process" for body in sorted(work & set(BODIES)) if BODIES[body] != rel]
    found += [f"{rel}: an ENTRY that is no live script: delete its line" for rel in sorted(set(entries) - set(sources))]
    return found


def case_00_an_entry_whose_main_skips_its_guard_is_a_finding(expect):
    entries = {"scripts/w.py": ("hold_check", "capacity.govern")}
    guarded = ("from pipeline import capacity\nfrom pipeline.capacity import hold_check\ndef main():\n    capacity.govern()\n"
               "    hold_check('x')\n    return Host().run_host(1)\nif __name__ == '__main__':\n    main()\n")
    expect.equal("an entry whose main calls each of its guards is no finding", _findings({"scripts/w.py": guarded}, entries), [])
    bare = "def main():\n    return Host().run_host(1)\nif __name__ == '__main__':\n    main()\n"
    expect.equal("an entry whose main calls neither guard is a finding per guard",
                 [f.split(": ")[1] for f in _findings({"scripts/w.py": bare}, entries)],
                 ["its main does not call hold_check", "its main does not call capacity.govern"])
    elsewhere = ("from pipeline import capacity\ndef helper():\n    capacity.govern()\ndef main():\n    return 1\n"
                 "if __name__ == '__main__':\n    main()\n")
    expect("a guard called outside main does not count", len(_findings({"scripts/w.py": elsewhere}, entries)) == 2,
           repr(_findings({"scripts/w.py": elsewhere}, entries)))


def case_01_a_new_script_that_runs_the_work_and_is_no_entry_is_a_finding(expect):
    lane = "def main():\n    Host().audits(spawn, say, True, None)\nif __name__ == '__main__':\n    main()\n"
    expect("a script that runs the gate's audits and is not in ENTRIES is a finding",
           _findings({"scripts/orchestrator/lane.py": lane}, {}) != [], "no finding")
    parameter = "def build(audits):\n    return audits(wt, base)\nif __name__ == '__main__':\n    build(f)\n"
    expect.equal("a call of a parameter that only shares a host method's name is no host's work",
                 _findings({"scripts/orchestrator/t.py": parameter}, {}), [])
    library = "def run(host):\n    return host.run_host('Unit', r, env, spawn, 'x', say)\n"
    expect.equal("a library with no entry form is reached only through an entry: no finding",
                 _findings({"scripts/lib.py": library}, {}), [])
    in_process = "import gate\ndef stamp():\n    return gate.audits_only(Host(), None)\n"
    expect("a module that calls a standalone check's body in process, around its guard, is a finding",
           any("calls audits_only in process" in f for f in _findings({"scripts/orchestrator/r.py": in_process}, {})),
           repr(_findings({"scripts/orchestrator/r.py": in_process}, {})))
    expect("an ENTRY that names no live script is a finding",
           _findings({}, {"scripts/gone.py": ("hold_check",)}) == ["scripts/gone.py: an ENTRY that is no live script: "
                                                                    "delete its line"], "no finding")


def case_02_the_live_tools_start_whole_population_work_only_through_a_guarded_entry(expect):
    files = live_tools.tracked(REPO, (".py",), scratch_repo.git_env())
    sources = {rel: (REPO / rel).read_text(encoding="utf-8") for rel in files}
    expect.equal("every entry of whole-population work calls its guard in main, and no lane runs the work around one",
                 _findings(sources, ENTRIES), [])
    expect("the sweep read the tree: every ENTRY is a live script", set(ENTRIES) <= set(sources),
           f"{len(sources)} files")


#: A child that takes a check slot under ROOT, says its priority and its own child's, then holds the slot until told.
_HOLDER = r"""
import json, os, subprocess, sys
sys.path.insert(0, sys.argv[1])
from pipeline import capacity
import process_job
slot = capacity.hold_check(sys.argv[3], say=lambda line: print("SAY " + line, flush=True), root=__import__("pathlib").Path(sys.argv[2]))
kid = subprocess.run([sys.executable, "-c", "import os, sys; sys.path.insert(0, sys.argv[1]); import process_job; "
                      "print(process_job.runs_below_normal(os.getpid()))", sys.argv[1]], capture_output=True, text=True)
print("HELD " + json.dumps({"slot": slot is not None, "me": process_job.runs_below_normal(os.getpid()),
                            "child": kid.stdout.strip() == "True", "env": os.environ.get(capacity.CHECK_HELD_ENV, "")}),
      flush=True)
sys.stdin.readline()
"""


class _Holder:
    """A child running _HOLDER, its stdout lines read on a thread. On Windows it is started at NORMAL priority."""

    def __init__(self, root: Path, label: str, env: Mapping[str, str] | None = None):
        flags = {"creationflags": subprocess.NORMAL_PRIORITY_CLASS} if os.name == "nt" else {}
        self.proc = subprocess.Popen([sys.executable, "-c", _HOLDER, str(REPO / "scripts"), str(root), label],
                                     stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True,
                                     encoding="utf-8", env=dict(env if env is not None else os.environ), **flags)
        self.lines: list[str] = []
        self._thread = threading.Thread(target=self._read, daemon=True)
        self._thread.start()

    def _read(self) -> None:
        for line in self.proc.stdout:
            self.lines.append(line.rstrip("\n"))

    def held(self) -> dict | None:
        return next((json.loads(ln[5:]) for ln in self.lines if ln.startswith("HELD ")), None)

    def wait_for(self, what, guard_s: float = 90.0) -> bool:
        """Poll `what()` until true; False past the HANG guard (never a speed bound) or once the child has exited."""
        end = time.monotonic() + guard_s
        while time.monotonic() < end:
            if what():
                return True
            if self.proc.poll() is not None and not self._thread.is_alive():
                return bool(what())
            time.sleep(0.05)
        return False

    def release(self) -> None:
        if self.proc.poll() is None:
            self.proc.stdin.write("\n")
            self.proc.stdin.flush()
        self.proc.wait(timeout=90)
        self._thread.join(timeout=10)


def _clean_env() -> dict[str, str]:
    return {k: v for k, v in os.environ.items() if k not in (capacity.CHECK_HELD_ENV, capacity.GOVERNED_ENV)}


def case_03_a_check_slot_holder_runs_below_normal_and_so_does_its_child(expect):
    root = scratch_dir("check-pool-")
    a = _Holder(root, "first", _clean_env())
    try:
        expect("the holder took its slot", a.wait_for(lambda: a.held() is not None), repr(a.lines))
        got = a.held() or {}
        expect.equal("a process started at Normal that takes a check slot runs BelowNormal, and so does the process it "
                     "starts; it holds a slot and names it for its tree",
                     (got.get("slot"), got.get("me"), got.get("child"), "check slot 1 of" in str(got.get("env"))),
                     (True, True, True, True))
    finally:
        a.release()


def case_04_at_a_cap_of_one_the_second_check_waits_and_a_nested_check_takes_none(expect):
    root = scratch_dir("check-pool-")
    capacity.GateSettings.write(root / capacity.CHECK_POOL.subdir, "cap", 1, None, "the self-test's cap", "self-test")
    a = _Holder(root, "first", _clean_env())
    b = None
    try:
        expect("the first check took the one slot", a.wait_for(lambda: a.held() is not None), repr(a.lines))
        b = _Holder(root, "second", _clean_env())
        expect("the second check queues behind the first",
               b.wait_for(lambda: any("waiting" in ln for ln in b.lines)), repr(b.lines))
        expect("and holds nothing while the first holds the one slot", b.held() is None, repr(b.lines))
        nested = _Holder(root, "nested", {**_clean_env(), capacity.CHECK_HELD_ENV: "check slot 1 of 1 (pid 1)"})
        try:
            expect("a check inside a holder's tree takes no slot and does not wait",
                   nested.wait_for(lambda: nested.held() is not None) and (nested.held() or {}).get("slot") is False,
                   repr(nested.lines))
        finally:
            nested.release()
        a.release()
        expect("the second check takes the slot the first gave back",
               b.wait_for(lambda: (b.held() or {}).get("slot") is True), repr(b.lines))
    finally:
        a.release()
        if b is not None:
            b.release()


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
