#!/usr/bin/env python3
"""ready.py - THE READY STAMP (docs/rearchitecture/DESIGN-landing-pipeline.md section 5.2).

    python scripts/orchestrator/ready.py stamp <report> [--worktree <dir>]
    python scripts/orchestrator/ready.py stamp <report> --answer <file> --fallback <dir>    # the train lane's, detached

READY says the branch's targeted tests, the gate's audits and the preflight are GREEN at its committed head. This makes
the last two a record instead of a sentence: in the branch's worktree, at a CLEAN committed head that is the report's
HEAD (clean of work, `dirt`: the harness's own files, coord.NEVER_WORK, are no change), it runs `gate.py --audits-only`
and `preflight.py` (the declared preflight, the drift stage, and the compile-through classes when the change reaches
them), reads each one's verdict line, and on two GREENs writes the header line `reports.READY_CHECK` reads:

    **ready-check:** `<head>` · audits GREEN · preflight GREEN (<n> classes)

replacing an earlier stamp. Each check's verdict line is read by the gate's own reader (`verdict`, over
`gate_verdict.read_verdict`) as GREEN, UNJUDGED or RED: a check that printed no verdict line, or whose line reads NOT RUN,
BUSY or HUNG, did not judge the head. A RED names each check that did not judge after the red lines (`Judged`), and it
is THE BRANCH'S red (`Red`, which the train lane turns back) only on evidence that the branch brought it (`attribute`):
a red audit's finding line names a path the branch changes against its merge base with origin/main, read as a train's
audit pre-check reads its members' (train.audit_offenders). Any other red (one no finding line of the branch's paths
explains, a red self-test, a red preflight) is UNATTRIBUTED (`Unattributed`): nothing is stamped and nothing is turned
back. A check that did not judge, with no RED beside it, stamps nothing and turns nothing back (a `Refused` that is no
`Judged`: the stamp is run again). Any of these, a dirty tree or a head that is not the report's writes nothing,
prints why and exits 1. `Report.stamped` is true when the stamp's head is the report's HEAD, and `Report.ready` (READY
for a train) requires it.

THE TRAIN LANE'S STAMP. The implementer runs the stamp by hand as its last check; the lane does not depend on it: for a
READY report with no stamp at its HEAD, train_lane.ensure_stamps starts this script DETACHED (`launch`, an ensure on
`<answer>.pid`) with `--answer` and `--fallback`, and reads it back on a later tick (`answer`). That form (`lane_stamp`)
takes the worktree's lease (worktree_lease, kind `train`: a starter of work, never nested over another holder) and a
gate slot of the `landing` class (STAMP_CLASS) before it runs the checks, in this order (section 9.1, gate_slot's
order). It runs in the report's own worktree, and in the lane's stamp worktree (`--fallback`, checked out at the
report's HEAD) when the own one is gone, is no linked worktree, is held by a lock that is no lease (an agent's, an
operator's hold) or cannot prove the HEAD (a dirty tree, another head, a tree that moved during the checks). A lease
another holder keeps (an implementer at work) is waited for: it ends with its holder or goes stale. A report that is
stamped meanwhile (its implementer's own stamp) or stops being READY at its head ends the wait with nothing run. The
answer file is written whole when the stamp ends: {verdict: WRITTEN|RED|UNATTRIBUTED|REFUSED, head, line, reds,
findings, merge_base, worktree, why}; a stamp that dies writes none.
"""
from __future__ import annotations

import argparse
import dataclasses
import json
import pathlib
import re
import subprocess
import sys
import time
from typing import Any, Callable, Sequence

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.insert(1, str(HERE.parent))
import coord  # noqa: E402  (coord.runs_python: the one rule that tells the lane's own detached process)
import gate_verdict  # noqa: E402  (scripts/: the gate's one reader of a verdict line and its words)
import reports  # noqa: E402  (the one reader of a report: its header, HEAD, worktree and stamp)
from standard_streams import ensure_utf8  # noqa: E402

#: A check's command, from the worktree: (the verdict line's prefix, argv after the interpreter).
CHECKS = (("=== GATE AUDITS:", ("scripts/gate.py", "--audits-only")),
          ("=== PREFLIGHT:", ("scripts/preflight.py",)))
PREFLIGHT_CLASSES = re.compile(r"=== PREFLIGHT: GREEN - (\d+) class")
STAMP = "**ready-check:** `{head}` · audits GREEN · preflight GREEN ({classes} classes)"
#: The gate class of the lane's stamp's slot (gate_slot.GATE_CLASSES): a stamp serves a landing, as a probe does.
STAMP_CLASS = "landing"
#: How long the lane's stamp waits between two takes of a worktree another holder leases.
LEASE_POLL_S = 30
#: The lane's stamp's answers (the answer file's `verdict`).
WRITTEN, RED, UNATTRIBUTED, REFUSED = "WRITTEN", "RED", "UNATTRIBUTED", "REFUSED"
#: The ref a branch's change is read against (`attribute`): its merge base with it.
MAIN = "origin/main"
#: A check's three readings (`verdict`): GREEN; UNJUDGED, a check that did not judge the head; RED, as the answer's.
GREEN, UNJUDGED = "GREEN", "UNJUDGED"
#: The gate's words for a run that judged nothing, as its reader reads them (`gate_verdict.read_verdict`).
NOT_JUDGED = (gate_verdict.NOT_RUN, gate_verdict.BUSY, gate_verdict.HUNG)
#: The most finding lines a red stamp hands the lane for the report's SPLIT section.
MAX_FINDINGS = 40

#: (worktree, argv) -> the run's whole output. The default runs the command; the self-test plants one.
Runner = Callable[[pathlib.Path, Sequence[str]], str]
Say = Callable[[str], None]


class Refused(Exception):
    """The stamp cannot be written: the reason, printed as is."""


class Unfit(Refused):
    """The worktree cannot prove the report's HEAD (it holds another head, it is not clean, or it changed while the checks
    ran): a worktree clean at that head can."""


class Judged(Refused):
    """A check judged the head RED (`verdict`): the RED checks' verdict lines, then each check that did not judge named
    as not judged (`reds`: a red is never hidden by a loss beside it), the red audits' finding lines (`findings`), and
    the merge base the branch's paths were read against (`merge_base`, `attribute`; '' when it could not be read).
    `verdict`: the lane's answer for it."""
    verdict = ""

    def __init__(self, text: str, reds: list[str], findings: list[str], merge_base: str):
        super().__init__(text)
        self.reds, self.findings, self.merge_base = reds, findings, merge_base


class Red(Judged):
    """The branch's red: a red audit's finding line names a path the branch changes (`attribute`)."""
    verdict = RED


class Unattributed(Judged):
    """A red nothing shows the branch brought (`attribute`): nothing is stamped, and nothing is turned back."""
    verdict = UNATTRIBUTED


@dataclasses.dataclass(frozen=True)
class Verdict:
    line: str          # the verdict line as printed, or '' when the run printed none
    reading: str       # GREEN, UNJUDGED or RED


def run_check(worktree: pathlib.Path, argv: Sequence[str], **spawn: Any) -> str:
    """Run one check from `worktree`; `spawn`: a gate slot's spawn arguments, which keep the run inside the slot."""
    p = subprocess.run([sys.executable, *argv], cwd=worktree, capture_output=True, text=True, encoding="utf-8",
                       errors="replace", **spawn)
    return p.stdout + p.stderr


def git(worktree: pathlib.Path, *args: str) -> str:
    return subprocess.run(["git", "-C", str(worktree), *args], capture_output=True, text=True, encoding="utf-8",
                          errors="replace", check=True).stdout.strip()


def verdict(output: str, prefix: str) -> Verdict:
    """The LAST line of `output` that starts with `prefix`, its text after the prefix read by the gate's own reader
    (`gate_verdict.read_verdict`) as one of three readings: GREEN; UNJUDGED when the run printed no such line or the
    reader reads NOT RUN, BUSY or HUNG (the check did not judge the head); RED for every other verdict line."""
    line = next((l.strip() for l in reversed(output.splitlines()) if l.strip().startswith(prefix)), "")
    if not line:
        return Verdict(line, UNJUDGED)
    word = gate_verdict.read_verdict(line[len(prefix):].strip()).word
    return Verdict(line, GREEN if word == gate_verdict.GREEN_READING.word else UNJUDGED if word in NOT_JUDGED else RED)


def audit_findings(output: str) -> list[str]:
    """The red audits' finding lines of an audits-only run, each `<AUDIT>: <line>`, read by `train.parse_audits` (the
    one reader of that run's output, which the train's audit pre-check reads too)."""
    import train  # noqa: PLC0415  (heavy: only a red stamp reads it)
    run = train.parse_audits(output)
    return [f"{name}: {line.strip()}" for name, lines in run.findings.items() for line in lines if line.strip()][:MAX_FINDINGS]


def attribute(wt: pathlib.Path, head: str, audits: str) -> tuple[str, str, str]:
    """THE ATTRIBUTION OF A STAMP'S RED (DESIGN-landing-pipeline.md section 5.2): did the branch bring it? Read as a
    train's audit pre-check reads its members' (train.audit_offenders over train.parse_audits of `audits`, the red
    audits-only run's output, '' when the audits are not red): a red audit's finding line names a path `head` changes
    against its merge base with origin/main. A red self-test (gate_audits.TEST_RUNS) and a red preflight name no change,
    so they attribute nothing. -> (that merge base, '' when it cannot be read; the evidence, '' when there is none; why
    the red is not shown to be the branch's, '' when it is)."""
    import train  # noqa: PLC0415  (heavy: only a red stamp reads it)
    try:
        base = git(wt, "merge-base", MAIN, head)
        paths = git(wt, "diff", "--name-only", base, head).splitlines()
    except subprocess.CalledProcessError as exc:
        return "", "", f"the paths it changes against {MAIN} cannot be read ({(exc.stderr or str(exc)).strip()})"
    if audits and (blame := train.audit_offenders(train.parse_audits(audits), {head: paths}).get(head)):
        return base, blame, ""
    return base, "", (f"no red audit's finding line names a path it changes ({len(paths)} against its merge base "
                      f"{base[:12]} with {MAIN}), and a red self-test or preflight names no change")


def dirt(wt: pathlib.Path) -> str:
    """The changes of `wt` that can be work, as `git status --porcelain` prints them: every change but the NEVER_WORK
    paths' (coord.NEVER_WORK_PATHSPECS: the harness's own settings file changes in every worktree it runs in)."""
    return git(wt, "status", "--porcelain", "--untracked-files=all", "--", ".", *coord.NEVER_WORK_PATHSPECS)


def write_stamp(report: pathlib.Path, line: str) -> None:
    """`line` into the report's header: in place of an earlier stamp, else right after the status line."""
    text = report.read_text(encoding="utf-8")
    lines = text.splitlines()
    header = reports.header_lines(lines)
    old = next((i for i, l in enumerate(header) if reports.READY_CHECK.match(l)), None)
    if old is not None:
        lines[old] = line
    else:
        at = reports.status_line(header)
        if at is None:
            raise Refused(f"{report.name}: its header has no status line to stamp under")
        lines.insert(at[0] + 1, line)
    report.write_text("\n".join(lines) + ("\n" if text.endswith("\n") else ""), encoding="utf-8", newline="\n")


def proved_head(report: pathlib.Path, worktree: pathlib.Path | None = None) -> tuple[pathlib.Path, str]:
    """(the worktree, its head) when that worktree can prove the report's HEAD: the report is READY, and the worktree
    (`worktree`, else the one its header names) is clean of work (`dirt`) at that HEAD. Raises Refused (Unfit: another
    head, or a tree that is not clean)."""
    r = reports.parse_report(report)
    if r is None:
        raise Refused(f"{report.name}: not a fix-lane report name")
    if r.status != "READY":
        raise Refused(f"{report.name}: status {r.status or 'none'}, not READY: only a READY report is stamped")
    wt = worktree or (pathlib.Path(r.worktree) if r.worktree else None)
    if wt is None or not wt.is_dir():
        raise Refused(f"{report.name}: no worktree to run in (its header names {r.worktree!r}; pass --worktree)")
    head = git(wt, "rev-parse", "HEAD")
    if not reports.same_commit(r.head, head):
        raise Unfit(f"{report.name}: its HEAD {r.head} is not the worktree's head {head[:12]}: stamp the head it reports")
    if dirty := dirt(wt):
        raise Unfit(f"{wt}: the tree is not clean ({dirty.splitlines()[0].strip()} ...): the stamp proves a committed head")
    return wt, head


def stamp(report: pathlib.Path, worktree: pathlib.Path | None = None, runner: Runner = run_check,
          say: Say = print) -> str:
    """Run the checks at the report's HEAD and write the stamp; returns the line written. Raises Refused (Unfit: this
    worktree cannot prove the HEAD; Red: a check is RED and the red is the branch's; Unattributed: a check is RED and
    the red is not shown to be the branch's; a Refused of its own: no check is RED and one did not judge)."""
    wt, head = proved_head(report, worktree)
    outputs, results = [], []
    for prefix, argv in CHECKS:
        out = runner(wt, argv)
        v = verdict(out, prefix)
        say(v.line or f"{prefix} (no verdict line: the run died)")
        outputs.append(out)
        results.append(v)
    if git(wt, "rev-parse", "HEAD") != head or dirt(wt):
        raise Unfit(f"{wt}: the tree changed while the checks ran: nothing is stamped")
    unjudged = [v.line or f"{prefix} printed no verdict line (the run died)"
                for (prefix, _), v in zip(CHECKS, results) if v.reading == UNJUDGED]
    if red := [v.line for v in results if v.reading == RED]:
        reds = red + [f"not judged: {line}" for line in unjudged]
        audits = outputs[0] if results[0].reading == RED else ""
        base, blame, unshown = attribute(wt, head, audits)
        findings = audit_findings(audits) if audits else []
        text = "not stamped: " + "; ".join(reds)
        if blame:
            raise Red(f"{text}: the red is the branch's: {blame}", reds, findings, base)
        raise Unattributed(f"{text}: the red is not shown to be the branch's: {unshown}", reds, findings, base)
    if unjudged:
        raise Refused("not stamped: " + "; ".join(unjudged) + ": no check is red, the stamp is run again")
    classes = PREFLIGHT_CLASSES.search(results[1].line)
    line = STAMP.format(head=head[:12], classes=classes.group(1) if classes else "?")
    write_stamp(report, line)
    return line


# ── the train lane's stamp ─────────────────────────────────────────────────────────────────────────────────────────
@dataclasses.dataclass
class Host:
    """What the lane's stamp holds and runs, the self-test's to plant: the worktree's lease (`take` -> the held lease, None
    when the path is no linked worktree, or worktree_lease.LeaseHeld; `release`), the kind of the live holder a refused
    take met (`lock_kind`: the lock read through its stale layers, worktree_lease.live_holder), the lane's stamp
    worktree (`create` when it is absent, `checkout` at a head under its lease; each -> None or why it is not there), a
    gate slot (`slot` -> the held slot; its `abandon` predicate ends the wait with gate_slot.QueueAbandoned), the checks
    inside the slot (`run`), and the wait between two takes."""
    take: Callable[[pathlib.Path, str], Any]
    release: Callable[[Any], None]
    lock_kind: Callable[[pathlib.Path], str | None]
    create: Callable[[pathlib.Path, str], str | None]
    checkout: Callable[[pathlib.Path, str], str | None]
    slot: Callable[[pathlib.Path, str, Callable[[], bool]], Any]
    run: Callable[[Any, pathlib.Path, Sequence[str]], str]
    sleep: Callable[[float], None] = time.sleep


def real_host(say: Say, create_lock: pathlib.Path) -> Host:
    """The lane's stamp's real holds: a `train` lease (worktree_lease.hold, this process its heartbeat), a `landing`
    gate slot, and the lane's stamp worktree, created as the probe creates its own (probe.create: detached at the head)
    under `create_lock` (an OS lock its holder's death drops: two stamps may find the worktree absent at once, and a
    lease is taken only on a worktree that exists), and checked out as the probe checks its own out (probe.checkout,
    which creates nothing)."""
    import gate_slot  # noqa: PLC0415  (scripts/)
    import probe  # noqa: PLC0415  (scripts/)
    import worktree_lease  # noqa: PLC0415  (scripts/)

    def create(wt: pathlib.Path, head: str) -> str | None:
        while (lock := gate_slot.ExclusiveLock.try_take(create_lock, f"ready.py stamp creates {wt}")) is None:
            time.sleep(1)
        try:
            return probe.create(wt, head)
        finally:
            lock.release()

    def slot(wt: pathlib.Path, label: str, abandon: Callable[[], bool]) -> Any:
        return gate_slot.GateSlots.for_repo(wt).acquire(label, say=say, gate_class=STAMP_CLASS, abandon=abandon)

    return Host(take=lambda wt, holder: worktree_lease.hold(wt, "train", holder, "ready.py stamp for the train lane"),
                release=lambda held: held.release(),
                lock_kind=lambda wt: worktree_lease.live_holder(worktree_lease.read_reason(wt)).kind,
                create=create, checkout=lambda wt, head: probe.checkout(wt, head, [], say), slot=slot,
                run=lambda held, wt, argv: run_check(wt, argv, **held.spawn_kwargs()))


def lane_stamp(report: pathlib.Path, fallback: pathlib.Path, host: Host, say: Say = print) -> dict[str, Any]:
    """THE TRAIN LANE'S STAMP (module doc) -> its answer: the report's own worktree first, then the lane's stamp
    worktree `fallback`; `fell` names each worktree passed over and why it could not prove the HEAD."""
    import gate_slot  # noqa: PLC0415  (scripts/: QueueAbandoned)
    import worktree_lease  # noqa: PLC0415  (scripts/: LeaseHeld)
    first = reports.parse_report(report)
    if first is None or first.status != "READY" or not first.head:
        return {"verdict": REFUSED, "head": first.head if first else None, "fell": [],
                "why": f"{report.name}: {'not a fix-lane report name' if first is None else 'not READY at a HEAD'}"}
    head, holder = first.head, first.branch or report.name
    own = pathlib.Path(first.worktree) if first.worktree else None
    fell: list[dict[str, str]] = []

    def settled() -> dict[str, Any] | None:
        """The answer the report gives with nothing run: it is stamped at its HEAD, or it is not READY at that HEAD."""
        r = reports.parse_report(report)
        if r is None or r.status != "READY" or not reports.same_commit(r.head, head):
            return {"verdict": REFUSED, "head": head,
                    "why": f"{report.name} does not say READY at {head}: {(r.status or 'no status') if r else 'gone'}"}
        if r.stamped:
            return {"verdict": WRITTEN, "head": head, "line": "", "already": True,
                    "why": f"{report.name} is stamped at {head}: nothing ran"}
        return None

    def under_lease(wt: pathlib.Path, lanes_own: bool) -> dict[str, Any] | None:
        """The stamp in `wt`, its lease held: the answer, or None when the slot's wait was abandoned. An unfit tree is
        refused before it waits for a slot."""
        if lanes_own and (why := host.checkout(wt, head)):
            raise Unfit(f"the lane's stamp worktree is not at {head}: {why}")
        proved_head(report, wt)
        try:
            slot = host.slot(wt, f"ready stamp {holder} {head[:12]}", lambda: settled() is not None)
        except gate_slot.QueueAbandoned:
            return None              # stamped or moved while it waited: `settled` answers
        try:
            line = stamp(report, wt, runner=lambda w, argv: host.run(slot, w, argv), say=say)
            return {"verdict": WRITTEN, "head": head, "line": line, "worktree": str(wt)}
        finally:
            slot.release()

    def attempt(wt: pathlib.Path, lanes_own: bool) -> dict[str, Any] | None:
        """The stamp in `wt` under its lease: the answer, or None when `wt` cannot prove the HEAD (named in `fell`)."""
        while True:
            if (done := settled()) is not None:
                return done
            try:
                held = host.take(wt, holder)
            except worktree_lease.LeaseHeld as exc:
                if host.lock_kind(wt) not in (None, "lease"):
                    fell.append({"worktree": str(wt), "why": str(exc)})   # an agent's, an operator's or a hand's lock
                    return None
                say(f"ready stamp: {exc}; asked again in {LEASE_POLL_S} s")
                host.sleep(LEASE_POLL_S)
                continue
            if held is None:
                fell.append({"worktree": str(wt), "why": "no linked worktree, so no lease can be taken there"})
                return None
            try:
                got = under_lease(wt, lanes_own)
            except Judged as exc:
                return {"verdict": exc.verdict, "head": head, "reds": exc.reds, "findings": exc.findings,
                        "merge_base": exc.merge_base, "worktree": str(wt), "why": str(exc)}
            except (Unfit, subprocess.CalledProcessError) as exc:
                fell.append({"worktree": str(wt), "why": str(exc)})
                return None
            except Refused as exc:
                return {"verdict": REFUSED, "head": head, "worktree": str(wt), "why": str(exc)}
            finally:
                host.release(held)
            if got is not None:
                return got

    got = attempt(own, False) if own is not None and own.is_dir() and own != fallback else None
    if got is None:
        if not (fallback / ".git").exists() and (why := host.create(fallback, head)):
            fell.append({"worktree": str(fallback), "why": f"not created: {why}"})
        else:
            got = attempt(fallback, True)
    if got is None:
        got = {"verdict": REFUSED, "head": head, "why": "no worktree could prove the HEAD: " + fell[-1]["why"]}
    return {**got, "fell": fell}


def launch(report: pathlib.Path, answer_file: pathlib.Path, fallback: pathlib.Path) -> int:
    """Start the lane's stamp of `report` DETACHED (scripts/detached.py: it outlives the tick), its answer to
    `answer_file`. An ENSURE: a stamp whose answer is written, or whose process (`<answer>.pid`, coord.runs_python) runs,
    is that launch, and its pid is returned."""
    from detached import spawn_detached  # noqa: PLC0415  (scripts/)
    pidfile = answer_file.with_suffix(".pid")
    if pidfile.is_file():
        pid = int(pidfile.read_text(encoding="utf-8").strip() or 0)
        if answer_file.is_file() or coord.runs_python(pid, str(answer_file)):
            return pid
    answer_file.parent.mkdir(parents=True, exist_ok=True)
    argv = [sys.executable, str(HERE / "ready.py"), "stamp", str(report), "--answer", str(answer_file),
            "--fallback", str(fallback)]
    pid = spawn_detached(argv, answer_file.with_suffix(".log"), cwd=str(coord.REPO))
    pidfile.write_text(str(pid), encoding="utf-8", newline="\n")
    return pid


def answer(started: dict[str, Any]) -> tuple[str, dict[str, Any]]:
    """The lane's stamp read back -> (RUNNING|DONE|DIED, its answer): the answer file once written; RUNNING while its
    process runs (coord.runs_python: a stranger on a reused pid is no stamp); DIED when it ended with no answer file.
    The process is read before the file, so a stamp that writes its answer and ends between the two reads is DONE."""
    path = pathlib.Path(str(started.get("answer")))
    pid = started.get("pid")
    alive = isinstance(pid, int) and coord.runs_python(pid, str(path))
    if path.is_file():
        return "DONE", json.loads(path.read_text(encoding="utf-8"))
    if alive:
        return "RUNNING", {"why": f"pid {pid}"}
    return "DIED", {"why": f"the stamp (pid {pid}) ended with no answer file {path}; its log {path.with_suffix('.log')}"}


def main(argv: list[str]) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    sub = ap.add_subparsers(dest="cmd", required=True)
    s = sub.add_parser("stamp", help="run the audits and the preflight at the report's HEAD and write its ready-check line")
    s.add_argument("report", type=pathlib.Path)
    s.add_argument("--worktree", type=pathlib.Path, default=None)
    s.add_argument("--answer", type=pathlib.Path, default=None, help="the train lane's form: its answer file")
    s.add_argument("--fallback", type=pathlib.Path, default=None, help="the train lane's form: its stamp worktree")
    a = ap.parse_args(argv)
    if a.answer is not None:
        if a.fallback is None or a.worktree is not None:
            ap.error("the train lane's form takes --answer and --fallback, never --worktree")
        got = lane_stamp(a.report, a.fallback, real_host(print, a.answer.parent / f"{a.fallback.name}.lock"))
        tmp = a.answer.with_suffix(".tmp")
        tmp.write_text(json.dumps(got, indent=1), encoding="utf-8", newline="\n")
        tmp.replace(a.answer)
        print(f"=== READY STAMP: {got['verdict']} - {got.get('line') or got.get('why') or ''} ===")
        return 0
    try:
        print(stamp(a.report, a.worktree))
    except Refused as e:
        print(f"=== READY STAMP: REFUSED - {e} ===")
        return 1
    print("=== READY STAMP: WRITTEN ===")
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main(sys.argv[1:]))
