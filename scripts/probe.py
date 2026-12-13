#!/usr/bin/env python3
"""probe.py — THE PROBE: named checks at one commit (docs/rearchitecture/DESIGN-landing-pipeline.md section 4).

    python scripts/probe.py run --worktree DIR --base SHA [--merge TIP ...] --check CHECK [--check ...] --answer FILE
                                [--lease ID]

A targeted helper like `preflight.py`, not a gate shape: it writes no gate record and nothing carries from it. The train
lane (`train_lane.search`) starts it detached (`launch`) to answer one question of its search: do these checks pass at
the base, with one member merged, or with a prefix of the merge? It checks `--base` out in the probe worktree (one per
account, reused, so each build is incremental over the last), merges each `--merge` tip in order, builds with the gate's
build, and runs exactly the named checks inside a gate slot of the `landing` class:

  `<assembly>::<case>`  a test case, run through the gate's own host (`gate_host.Host.run_host`) and its retry channel
                        (ONLY_CASES): the host runs only the named cases;
  `audit::<NAME>`       an audit of the gate, through `gate.py --audits-only`.

THE ONE SPELLING OF A CHECK is this module's (`check_of`), for every reader of a red. The landing lane spells with
it the checks it reads from a failed merge-group run (`land_lane.red_checks`) and from a gate record
(`land_lane.record_checks`): an audit as above, `selftest::<repository path>` for a script self-test file
(`selftest::<job>` where the job's files are unread) and `step::<job>: <step>` for a step only CI runs. The probe
runs neither of the last two: one handed to it is answered UNOBSERVED.

THE ANSWER, per check: PASS, FAIL, UNOBSERVED (the run gave no result for it: a case its host did not report, an audit
another red stopped) or NOT RUN (the merge conflicted, the build failed). Only PASS and FAIL are observations; the
search takes an unobserved check again once and then sends it to the whole-population control. The answer file is
written whole when the probe ends ({"answers", "detail", "head"}); `answer` reads it, and a probe whose process died with
no answer file answers UNOBSERVED for every check.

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
import subprocess
import sys
import time
from typing import Callable, Iterable

REPO = pathlib.Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "scripts"))
from standard_streams import ensure_utf8  # noqa: E402

PASS, FAIL, UNOBSERVED, NOT_RUN = "PASS", "FAIL", "UNOBSERVED", "NOT RUN"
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
    it (the audits run through the gate's audits; a self-test or a CI step is left unanswered, UNOBSERVED)."""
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


def audit_outcomes(text: str, names: Iterable[str]) -> dict[str, str]:
    """{audit: PASS|FAIL} of an audits-only run's output (`train.parse_audits`): RED or HANG is FAIL, a block that
    printed and is not red is PASS, an audit with no block (stopped, never run) is not answered."""
    sys.path.insert(0, str(REPO / "scripts" / "orchestrator"))
    import train  # noqa: PLC0415  (the one reader of an audits-only run)
    run = train.parse_audits(text)
    ran = {m.group(1) for ln in text.splitlines() if (m := train.AUDIT_BLOCK.match(ln))}
    return {n: FAIL if n in run.reds else PASS for n in names if n in run.reds or n in ran}


def git(wt: pathlib.Path, *args: str) -> tuple[int, str]:
    p = subprocess.run(["git", *args], cwd=wt, capture_output=True, text=True, encoding="utf-8", errors="replace")
    return p.returncode, (p.stdout + p.stderr).strip()


def create(wt: pathlib.Path, base: str) -> str | None:
    """The probe worktree, created detached at `base` when absent; -> None, or why it is not there."""
    if not (wt / ".git").exists():
        rc, out = git(REPO, "worktree", "add", "--detach", str(wt), base)
        if rc:
            return f"git worktree add failed: {out}"
    return None


def checkout(wt: pathlib.Path, base: str, merge: list[str], say: Say) -> str | None:
    """The probe worktree at `base` with `merge` merged in order; -> None, or why it is not there."""
    for args in (("merge", "--abort"), ("reset", "-q", "--hard"), ("clean", "-fdq"), ("checkout", "-q", "--detach", base)):
        rc, out = git(wt, *args)
        if rc and args[0] == "checkout":
            return f"git checkout {base[:12]} failed: {out}"
    for tip in merge:
        rc, out = git(wt, "merge", "--no-ff", "--no-edit", "-m", f"probe: merge {tip[:12]}", tip)
        if rc:
            git(wt, "merge", "--abort")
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
    """The probe's run under its lease (`run`)."""
    from gate_host import Host, host_env  # noqa: PLC0415  (the gate's own build and host)
    from gate_slot import GateSlots  # noqa: PLC0415
    import gate_slot  # noqa: PLC0415
    groups = by_assembly(checks)
    if why := checkout(wt, base, merge, say):
        return {"answers": {c: NOT_RUN for c in checks}, "detail": why, "head": None}
    _, head = git(wt, "rev-parse", "HEAD")
    answers: dict[str, str] = {}
    os.environ[gate_slot.CLASS_ENV] = PROBE_CLASS
    slot = GateSlots.for_repo(wt).acquire(f"probe {head[:12]}", say=say, gate_class=PROBE_CLASS)
    try:
        host = Host(wt)
        tests = hosted(groups)
        if tests and not host.build(slot.spawn_kwargs):
            return {"answers": {c: NOT_RUN for c in checks}, "detail": "the gate's build failed", "head": head}
        results = wt / RESULTS / time.strftime("%Y%m%dT%H%M%SZ", time.gmtime())
        results.mkdir(parents=True, exist_ok=True)
        for asm, cases in tests.items():
            only = results / f"only-{asm}.txt"
            only.write_text("".join(f"{c}\n" for c in cases), encoding="utf-8", newline="\n")
            env = host_env(None, results / f"probe-{asm}.observations.log", only)
            host.run_host(asm, results, env, slot.spawn_kwargs, f"probe-{asm}", say)
            trx = results / f"probe-{asm}.trx"
            got = trx_outcomes(trx) if trx.is_file() else {}
            answers |= {check_of(asm, c): got.get(c, UNOBSERVED) for c in cases}
    finally:
        slot.release()
    if audits := groups.get(AUDIT):
        p = subprocess.run([sys.executable, "scripts/gate.py", "--audits-only"], cwd=wt, capture_output=True, text=True,
                           encoding="utf-8", errors="replace")
        got = audit_outcomes(p.stdout + p.stderr, audits)
        answers |= {audit_check(a): got.get(a, UNOBSERVED) for a in audits}
    said = ", ".join(f"{c} {a}" for c, a in answers.items())
    return {"answers": {c: answers.get(c, UNOBSERVED) for c in checks}, "detail": said, "head": head}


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
