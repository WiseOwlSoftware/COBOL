#!/usr/bin/env python3
"""probe.py — THE PROBE: named checks at one commit (docs/rearchitecture/DESIGN-landing-pipeline.md section 4).

    python scripts/probe.py run --worktree DIR --base SHA [--merge TIP ...] --check CHECK [--check ...] --answer FILE
                                [--lease ID]

A targeted helper like `preflight.py`, not a gate shape: it writes no gate record and nothing carries from it. The train
lane (`train_lane.search`) starts it detached (`launch`) to answer one question of its search: do these checks pass at
the base, with one member merged, or with a prefix of the merge? It checks `--base` out in the probe worktree (one per
account, reused, so each build is incremental over the last), merges each `--merge` tip in order, and observes exactly
the named checks inside a gate slot of the `landing` class (`observe`):

  `<assembly>::<case>`  a test case, built by the gate's build and run through the gate's own host
                        (`gate_host.Host.run_host`) and its retry channel (ONLY_CASES): the host runs only the named cases;
  `audit::<NAME>`       an audit of the gate, through the tree's own `gate.py --audits-only --audit <NAME>`: each named
                        audit alone, none stopped by another's red;
  `selftest::<path>`    a script self-test by its repository path, through the tree's own `self_tests.py --only <path>`.

THE ONE SPELLING OF A CHECK is this module's (`check_of`), for every reader of a red. The landing lane spells with
it the checks it reads from a failed merge-group run (`land_lane.red_checks`) and from a gate record
(`land_lane.record_checks`): a case and an audit as above, `selftest::<repository path>` for a script self-test file
(`selftest::<job>` where the job's files are unread) and `step::<job>: <step>` for a step only CI runs. The probe runs
no CI step and no self-test named by its job: one handed to it is answered UNOBSERVED.

THE ANSWER, per check: PASS, FAIL, ABSENT (the tree has no such check: its gate has no audit of that name, no file
stands at that self-test's path or its runner discovers no self-test in it, its assembly's listing has no case of that
test method), UNOBSERVED (the run gave no result for it: a case its host did not report, a self-test that hung, an
audit run that printed no line for it) or NOT RUN (the merge conflicted; for a case, the build failed). PASS, FAIL
and ABSENT are observations to the search (`train.locate`): a check ABSENT at the base is not main's, and one ABSENT
with a member or a prefix merged is not red on that tree. The search takes a check UNOBSERVED or NOT RUN again once
and then sends it to the whole-population control. The answer file is written whole when the probe ends
({"answers", "detail", "head"}); `answer` reads it, and a probe whose process died with no answer file answers
UNOBSERVED for every check.

THE OBSERVATION (`observe`) is one function for both of its callers: the probe's run (`run_leased`), after its checkout,
and the READY stamp's base control (ready.py, DESIGN-landing-pipeline.md section 5.2), which asks each red of a branch's
head at the branch's merge base in the lane's stamp worktree, where ABSENT is the branch's own check.

THE LEASE (DESIGN-landing-pipeline.md section 9.1). A probe runs under the probe worktree's lease (scripts/worktree_lease.py,
kind `probe`, its own process the heartbeat), nested over the lease the train lane holds the worktree under and hands
it (`--lease`; MAIN RED's probe, started by the planner, takes its own alone): nothing else starts or commits in the
worktree while it runs, and a worktree another holder works in answers NOT RUN, naming it.
"""
from __future__ import annotations

import argparse
import json
import os
import pathlib
import re
import subprocess
import sys
import tempfile
import time
from typing import Any, Callable, Iterable

REPO = pathlib.Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "scripts"))
import process_job  # noqa: E402  (BelowNormal for the probe's whole tree)
from gate_audits import ABSENT_AUDIT  # noqa: E402  (the named audits' line for a name its tree's gate has not)
from standard_streams import ensure_utf8  # noqa: E402
from pipeline import git  # noqa: E402  (the one door to git)

PASS, FAIL, UNOBSERVED, NOT_RUN, ABSENT = "PASS", "FAIL", "UNOBSERVED", "NOT RUN", "ABSENT"
#: The heads of a check that name no assembly: a gate audit, a script self-test, a step only CI runs.
AUDIT, SELFTEST, STEP = "audit", "selftest", "step"
HEADS = (AUDIT, SELFTEST, STEP)
SEP = "::"
#: The gate class a probe's slot is taken in (gate_slot.GATE_CLASSES): a probe serves a landing.
PROBE_CLASS = "landing"
#: Where a probe's test results go, inside the probe worktree.
RESULTS = pathlib.Path("TestResults") / "probe"

Say = Callable[[str], None]


def check_of(head: str, what: str) -> str:
    """THE ONE SPELLING OF A CHECK, `<head>::<what>` (module doc): a test case under its assembly (what
    `train_lane.gate_checks` writes and `run` reads), and under a head of HEADS an audit's AUDITS name, a self-test's
    repository path or its job, or a CI step as `<job>: <step>`."""
    return f"{head}{SEP}{what}"


def audit_check(name: str) -> str:
    return f"{AUDIT}{SEP}{name}"


def split(check: str) -> tuple[str, str]:
    """(the head: an assembly or one of HEADS, what it names); ValueError for a check with no `::`."""
    head, sep, tail = check.partition(SEP)
    if not sep or not head or not tail:
        raise ValueError(f"{check!r} is no check: `<assembly>::<case>` or `<{'|'.join(HEADS)}>::<name>`")
    return head, tail


def by_assembly(checks: Iterable[str]) -> dict[str, list[str]]:
    """The checks grouped by head: each assembly's cases, and the names under each head of HEADS."""
    out: dict[str, list[str]] = {}
    for c in checks:
        head, tail = split(c)
        out.setdefault(head, []).append(tail)
    return out


def hosted(groups: dict[str, list[str]]) -> dict[str, list[str]]:
    """The groups a test host runs: every assembly's. A head of HEADS names no assembly, so no host is started for
    it (an audit runs through the tree's gate, a self-test through its runner, and a CI step is left unanswered,
    UNOBSERVED)."""
    return {a: cs for a, cs in groups.items() if a not in HEADS}


def trx_outcomes(trx: pathlib.Path) -> dict[str, str]:
    """{case name: PASS|FAIL} of one trx file (`test_population`'s spelling of a case); a case run in several results is
    FAIL when any one failed."""
    from test_population import TRX_NS, trx_root  # noqa: PLC0415
    root = trx_root(trx)
    names = {u.get("id", ""): u.get("name", "") for u in root.iter(TRX_NS + "UnitTest")}
    out: dict[str, str] = {}
    for r in root.iter(TRX_NS + "UnitTestResult"):
        name = names.get(r.get("testId", ""), r.get("testName", ""))
        outcome = r.get("outcome")
        if outcome == "Failed":
            out[name] = FAIL
        elif outcome == "Passed" and out.get(name) != FAIL:
            out[name] = PASS
    return out


#: An audits-only run's line for a name its tree's gate has no audit of (gate_audits.ABSENT_AUDIT, read back).
ABSENT_LINE = re.compile("^" + re.escape(ABSENT_AUDIT).replace(re.escape("{name}"), "(.+?)") + "$")
#: A self-test's state in its runner's report line (self_tests.reported) as the probe answers it: a hung one, or one
#: that did not run here, gave no result.
SELF_TEST_ANSWERS = {"GREEN": PASS, "REUSED": PASS, "RED": FAIL}


def audit_outcomes(text: str, names: Iterable[str]) -> dict[str, str]:
    """{audit: PASS|FAIL|ABSENT} of an audits-only run's output (`train.parse_audits`): RED or HANG is FAIL, a block that
    printed and is not red is PASS, a name the run says is no audit of its tree is ABSENT, and an audit with no block
    (stopped, never run) is not answered."""
    sys.path.insert(0, str(REPO / "scripts" / "orchestrator"))
    import train  # noqa: PLC0415  (the one reader of an audits-only run)
    run = train.parse_audits(text)
    absent = {m.group(1) for ln in text.splitlines() if (m := ABSENT_LINE.match(ln))}
    out = {n: FAIL if n in run.reds else PASS for n in names if n in run.reds or n in run.ran}
    return out | {n: ABSENT for n in names if n in absent and n not in out}


def _ran(wt: pathlib.Path, argv: list[str], spawn: Callable[..., dict]) -> tuple[int, str]:
    """`argv` under this interpreter from `wt`, inside the caller's slot (`spawn`), its output to a file and never a pipe
    (an orphaned grandchild holding a pipe blocks its reader) -> (its exit code, its output)."""
    with tempfile.TemporaryFile("w+", encoding="utf-8", errors="replace", newline="\n") as fh:
        rc = subprocess.run([sys.executable, *argv], cwd=wt, stdout=fh, stderr=subprocess.STDOUT, **spawn()).returncode
        fh.seek(0)
        return rc, fh.read()


def _last_line(text: str) -> str:
    return next((ln.strip() for ln in reversed(text.splitlines()) if ln.strip()), "no output")


def observe(wt: pathlib.Path, checks: list[str], spawn: Callable[..., dict], say: Say = print,
            host: Any = None) -> tuple[dict[str, str], str]:
    """THE OBSERVATION of `checks` (module doc) in `wt` at the commit it stands at, every process inside the caller's gate
    slot (`spawn`: the slot's spawn arguments): the cases built by the gate's build and run by its host (`host`, the
    gate's Host of `wt` unless one is planted), the audits by the tree's own gate, each alone, the self-tests by the
    tree's own runner. -> ({check: its answer}, what was observed, said)."""
    groups = by_assembly(checks)
    answers: dict[str, str] = {}
    notes: list[str] = []
    if tests := hosted(groups):
        answers |= _observe_cases(wt, tests, spawn, say, host, notes)
    if audits := groups.get(AUDIT):
        answers |= _observe_audits(wt, audits, spawn, notes)
    if named := groups.get(SELFTEST):
        answers |= _observe_self_tests(wt, named, spawn, notes)
    out = {c: answers.get(c, UNOBSERVED) for c in checks}
    return out, "; ".join([", ".join(f"{c} {a}" for c, a in out.items()), *notes])


def _observe_cases(wt: pathlib.Path, tests: dict[str, list[str]], spawn: Callable[..., dict], say: Say, host: Any,
                   notes: list[str]) -> dict[str, str]:
    """The cases: the gate's build, then each assembly's host over the retry file naming its cases (ONLY_CASES). A case
    the host did not report is ABSENT when no case of its test method is in the assembly's listing here
    (`Host.listing`): the tree has no such test."""
    from gate_host import Host, host_env  # noqa: PLC0415  (the gate's own build and host)
    from test_population import PopulationError  # noqa: PLC0415
    h = host if host is not None else Host(wt)
    if not h.build(spawn):
        notes.append("the gate's build failed")
        return {check_of(asm, c): NOT_RUN for asm, cases in tests.items() for c in cases}
    out: dict[str, str] = {}
    results = wt / RESULTS / time.strftime("%Y%m%dT%H%M%SZ", time.gmtime())
    results.mkdir(parents=True, exist_ok=True)
    for asm, cases in tests.items():
        only = results / f"only-{asm}.txt"
        only.write_text("".join(f"{c}\n" for c in cases), encoding="utf-8", newline="\n")
        env = host_env(None, results / f"probe-{asm}.observations.log", only)
        h.run_host(asm, results, env, spawn, f"probe-{asm}", say)
        trx = results / f"probe-{asm}.trx"
        got = trx_outcomes(trx) if trx.is_file() else {}
        out |= {check_of(asm, c): got.get(c, UNOBSERVED) for c in cases}
        if unreported := [c for c in cases if c not in got]:
            try:
                listed, _ = h.listing(asm, spawn)
            except PopulationError as exc:
                notes.append(f"{asm}: {len(unreported)} case(s) unreported and its listing failed ({exc})")
                continue
            methods = {test_method(n) for n in listed}
            out |= {check_of(asm, c): ABSENT for c in unreported if test_method(c) not in methods}
    return out


def test_method(name: str) -> str:
    """A case's test method, `<namespace>.<class>.<method>`: its display name before its arguments, the part a listing
    and a trx spell alike (xunit cuts only a long theory's arguments short, TRUNCATION)."""
    return name.split("(", 1)[0]


def _observe_audits(wt: pathlib.Path, audits: list[str], spawn: Callable[..., dict], notes: list[str]) -> dict[str, str]:
    """The audits: the tree's own gate runs each named one alone (`gate.py --audits-only --audit <NAME>`)."""
    rc, text = _ran(wt, ["scripts/gate.py", "--audits-only", *(x for a in audits for x in ("--audit", a))], spawn)
    got = audit_outcomes(text, audits)
    if missing := [a for a in audits if a not in got]:
        notes.append(f"the audits run (exit {rc}) answered nothing for {', '.join(missing)}: {_last_line(text)}")
    return {audit_check(a): got.get(a, UNOBSERVED) for a in audits}


def _observe_self_tests(wt: pathlib.Path, named: list[str], spawn: Callable[..., dict], notes: list[str]) -> dict[str, str]:
    """The self-tests named by path: the tree's own runner over them (`self_tests.py --only <path> ...`), each answered
    by its report line (self_tests.reported). A path with no file here, or a file the runner discovers no self-test in
    (self_tests.undiscovered), is ABSENT; a self-test named by its job is no file and stays UNOBSERVED."""
    import self_tests  # noqa: PLC0415  (scripts/: the one reader of its report lines)
    paths = [p for p in named if "/" in p]
    present = [p for p in paths if (wt / p).is_file()]
    absent = [p for p in paths if p not in present]
    rc, text = _ran(wt, ["scripts/self_tests.py", "--only", *present], spawn) if present else (0, "")
    if unknown := [p for p in self_tests.undiscovered(text) if p in present]:
        absent += unknown
        present = [p for p in present if p not in unknown]
        rc, text = _ran(wt, ["scripts/self_tests.py", "--only", *present], spawn) if present else (0, "")
    states = self_tests.reported(text)
    if missing := [p for p in present if p not in states]:
        notes.append(f"the self-tests run (exit {rc}) reported nothing of {', '.join(missing)}: {_last_line(text)}")
    return ({check_of(SELFTEST, p): ABSENT for p in absent}
            | {check_of(SELFTEST, p): SELF_TEST_ANSWERS.get(states.get(p, ""), UNOBSERVED) for p in present})


def create(wt: pathlib.Path, base: str) -> str | None:
    """The probe worktree, created detached at `base` when absent; -> None, or why it is not there."""
    if not (wt / ".git").exists():
        r = git.run("worktree", "add", "--detach", str(wt), base, cwd=REPO, check=False)
        if r.returncode:
            return f"git worktree add failed: {(r.stdout + r.stderr).strip()}"
    return None


def checkout(wt: pathlib.Path, base: str, merge: list[str], say: Say) -> str | None:
    """The probe worktree at `base` with `merge` merged in order; -> None, or why it is not there."""
    for args in (("merge", "--abort"), ("reset", "-q", "--hard"), ("clean", "-fdq"), ("checkout", "-q", "--detach", base)):
        r = git.run(*args, cwd=wt, check=False)
        if r.returncode and args[0] == "checkout":
            return f"git checkout {base[:12]} failed: {(r.stdout + r.stderr).strip()}"
    for tip in merge:
        r = git.run("merge", "--no-ff", "--no-edit", "-m", f"probe: merge {tip[:12]}", tip, cwd=wt, check=False)
        out = (r.stdout + r.stderr).strip()
        if r.returncode:
            git.run("merge", "--abort", cwd=wt, check=False)
            return f"the merge of {tip[:12]} conflicts: {out.splitlines()[0] if out else 'no detail'}"
    say(f"probe: {wt} at {base[:12]} + {len(merge)} merge(s)")
    return None


def run(wt: pathlib.Path, base: str, merge: list[str], checks: list[str], say: Say = print,
        lease: str | None = None) -> dict:
    """THE PROBE (module doc) -> {"answers": {check: answer}, "detail", "head"}, under the probe worktree's lease (module
    doc, THE LEASE), nested over `lease`, the train lane's."""
    import worktree_lease  # noqa: PLC0415  (THE worktree lease)
    if why := create(wt, base):
        return {"answers": {c: NOT_RUN for c in checks}, "detail": why, "head": None}
    try:
        held = worktree_lease.hold(wt, "probe", f"probe.py run (pid {os.getpid()})", "a probe run", present=lease)
    except worktree_lease.LeaseHeld as e:
        return {"answers": {c: NOT_RUN for c in checks}, "detail": f"the probe worktree is another holder's: {e}",
                "head": None}
    try:
        return run_leased(wt, base, merge, checks, say)
    finally:
        if held is not None:
            held.release()


def run_leased(wt: pathlib.Path, base: str, merge: list[str], checks: list[str], say: Say = print) -> dict:
    """The probe's run under its lease (`run`): the checkout, then the observation (`observe`) inside a gate slot."""
    from gate_slot import GateSlots  # noqa: PLC0415
    import gate_slot  # noqa: PLC0415
    if why := checkout(wt, base, merge, say):
        return {"answers": {c: NOT_RUN for c in checks}, "detail": why, "head": None}
    head = git.run("rev-parse", "HEAD", cwd=wt, check=False).stdout.strip()
    os.environ[gate_slot.CLASS_ENV] = PROBE_CLASS
    slot = GateSlots.for_repo(wt).acquire(f"probe {head[:12]}", say=say, gate_class=PROBE_CLASS)
    try:
        answers, detail = observe(wt, checks, slot.spawn_kwargs, say)
    finally:
        slot.release()
    return {"answers": answers, "detail": detail, "head": head}


# ── the lane's side: start one detached, read its answer ──────────────────────────────────────────────────────────
def launch(wt: pathlib.Path, req: dict, answer: pathlib.Path) -> int:
    """Start the probe `req` asks ({base, merge: [[branch, tip]], checks, lease}) DETACHED, its answer to `answer`, under
    `lease`, the lane's lease of the worktree, when it holds one. An ENSURE: a probe whose answer is written, or whose
    process (`<answer>.pid`) lives, is that launch, and its pid is returned."""
    from detached import pid_alive, spawn_detached  # noqa: PLC0415
    pidfile = answer.with_suffix(".pid")
    if pidfile.is_file():
        pid = int(pidfile.read_text(encoding="utf-8").strip() or 0)
        if answer.is_file() or pid_alive(pid):
            return pid
    answer.parent.mkdir(parents=True, exist_ok=True)
    argv = [sys.executable, str(REPO / "scripts" / "probe.py"), "run", "--worktree", str(wt), "--base", req["base"],
            "--answer", str(answer), *(["--lease", str(req["lease"])] if req.get("lease") else [])]
    for _, tip in req.get("merge") or []:
        argv += ["--merge", tip]
    for c in req["checks"]:
        argv += ["--check", c]
    pid = spawn_detached(argv, answer.with_suffix(".log"), cwd=str(REPO))
    pidfile.write_text(str(pid), encoding="utf-8", newline="\n")
    return pid


def answer(probe: dict) -> tuple[str, dict[str, str], str]:
    """The launched probe read back -> (RUNNING|DONE, {check: answer}, detail): its answer file, or RUNNING while its
    process lives, or DONE with nothing answered (every check UNOBSERVED to the search) when it died with no answer."""
    from detached import pid_alive  # noqa: PLC0415
    path = pathlib.Path(str(probe.get("answer")))
    if path.is_file():
        got = json.loads(path.read_text(encoding="utf-8"))
        return "DONE", dict(got.get("answers") or {}), str(got.get("detail") or "")
    if isinstance(probe.get("pid"), int) and pid_alive(probe["pid"]):
        return "RUNNING", {}, f"pid {probe['pid']}"
    return "DONE", {}, f"the probe (pid {probe.get('pid')}) ended with no answer file {path}"


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    sub = ap.add_subparsers(dest="verb", required=True)
    r = sub.add_parser("run", help="run the named checks at the base with the tips merged; write the answer file")
    r.add_argument("--worktree", type=pathlib.Path, required=True)
    r.add_argument("--base", required=True)
    r.add_argument("--merge", action="append", default=[])
    r.add_argument("--check", action="append", required=True)
    r.add_argument("--answer", type=pathlib.Path, required=True)
    r.add_argument("--lease", default=None, help="the train lane's lease of the probe worktree, which the probe nests under")
    a = ap.parse_args(argv)
    process_job.below_normal()   # whole-population work: BelowNormal, inherited by every process it starts
    for c in a.check:
        split(c)
    got = run(a.worktree.resolve(), a.base, a.merge, a.check, lease=a.lease)
    tmp = a.answer.with_suffix(".tmp")
    tmp.write_text(json.dumps(got, indent=1), encoding="utf-8", newline="\n")
    tmp.replace(a.answer)
    print(f"=== PROBE: {got['detail']} ===")
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
