#!/usr/bin/env python3
"""ready.py - THE READY STAMP (docs/rearchitecture/DESIGN-landing-pipeline.md section 5.2).

    python scripts/orchestrator/ready.py stamp <report> [--worktree <dir>]
    python scripts/orchestrator/ready.py stamp <report> --answer <file> --fallback <dir> --controls <dir>  # the lane's

READY says the branch's targeted tests, the gate's audits and the preflight are GREEN at its committed head. This makes
the last two a record instead of a sentence: in the branch's worktree, at a CLEAN committed head that is the report's
HEAD (clean of work, `dirt`: the harness's own files, coord.NEVER_WORK, are no change), it runs `gate.py --audits-only`
and `preflight.py` (the declared preflight, the drift stage, and the compile-through classes when the change reaches
them), reads each one's verdict line, and on two GREENs writes the header line `reports.READY_CHECK` reads:

    **ready-check:** `<head>` · audits GREEN · preflight GREEN (<n> classes)

replacing an earlier stamp. Each check's verdict line is read by the gate's own reader (`verdict`, over
`gate_verdict.read_verdict`) as GREEN, UNJUDGED or RED: a check that printed no verdict line, or whose line reads NOT RUN,
BUSY or HUNG, did not judge the head. A check that did not judge, with no RED beside it, stamps nothing and turns
nothing back (a `Refused`: the stamp is run again).

A RED IS THE BRANCH'S (`Red`, which the train lane turns back) when a red audit's finding line names a path the branch
changes against its merge base with origin/main (`attribute`, read as a train's audit pre-check reads its members':
train.audit_offenders). Before any other red is decided, the audits a red stopped are run at the head by name
(`complete`: `gate.py --audits-only --audit <NAME>`, each alone), so the head's red is whole, and it is attributed
again. What no path explains is decided by THE BASE CONTROL, which the lane's form runs (`controlled`): each red is
named as a check in the probe's spelling (`red_checks`: a red audit `audit::<NAME>`; a red self-test audit's red tests
`selftest::<path>`, by their report lines, self_tests.reported; a red preflight's red cases `<assembly>::<case>`, by
its lines preflight.RED_CASE), and THAT SAME CHECK is run again, alone, at the branch's merge base in the lane's stamp
worktree (probe.observe). A check that passes there, or that the base has not (ABSENT: no audit of that name in the
base's gate, no self-test at that path, no test of that method in the base's listing), is the branch's red: RED, each
check's control named. When every red check fails at the base too, the red is the base's, and the report is stamped
by THE BASE'S STAMP (BASE_STAMP), which names the base and the checks:

    **ready-check:** `<head>` · audits <GREEN|RED> · preflight <GREEN (<n> classes)|RED> · red at its base `<base>` too: <checks>

A control that did not judge decides nothing (`decide`): a check unobserved or not run at the base, a red the stamp
cannot name as a check (`Named.unnamed`: a preflight red no case accounts for, an audits run red before any audit ran,
a self-test audit red with no red test named) or a check that did not judge beside the red (`Named.unjudged`) leaves
the answer REFUSED, which the lane starts again, unless a check is the branch's. The hand form (`stamp`) runs no
control: a red no path explains is REFUSED there (`Uncontrolled`), naming that the lane's stamp controls it. Any of
these, a dirty tree or a head that is not the report's writes nothing, prints why and exits 1. The fold reads a READY report
whose stamp's head is its HEAD as VALIDATED there (`lane_import.ready`: READY for a train).

THE CONTROLS' STORE (`--controls`, the train lane's `controls/` beside its base gates' `<base>.json`): a control's
answer is kept per (base, check), one file each (`control_file`), and read before any control runs, so READY branches
on one base with one red cost one control of it. Only an observation is kept (PASS, FAIL, ABSENT): a check no control
observed is asked again by the next stamp.

THE TRAIN LANE'S STAMP. The implementer runs the stamp by hand as its last check; the lane does not depend on it: for a
READY report with no stamp at its HEAD, train_lane.ensure_stamps starts this script DETACHED (`launch`, an ensure on
`<answer>.pid`) with `--answer`, `--fallback` and `--controls`, and reads it back on a later tick (`answer`). That form
(`lane_stamp`) takes the worktree's lease (worktree_lease, kind `train`: a starter of work, never nested over another
holder) and a gate slot of the `landing` class (STAMP_CLASS) before it runs the checks, in this order (section 9.1,
capacity's order). Each check, in either form, also runs BelowNormal and holds a check slot of its own
(capacity.hold_check, from its own main), the lane's queued in the stamp's class. It runs in the report's own worktree, and in the lane's stamp worktree (`--fallback`, checked out at
the report's HEAD) when the own one is gone, is no linked worktree, is held by a lock that is no lease (an agent's, an
operator's hold) or cannot prove the HEAD (a dirty tree, another head, a tree that moved during the checks). A lease
another holder keeps (an implementer at work) is waited for: it ends with its holder or goes stale. A report that is
stamped meanwhile (its implementer's own stamp) or stops being READY at its head ends the wait with nothing run. The
base control runs after the head's holds are given back, in the lane's stamp worktree under its lease, checked out at
the base and proved clean there, inside a slot of its own. The answer file is written whole when the stamp ends:
{verdict: WRITTEN|RED|REFUSED, head, line, reds, findings, merge_base, control, worktree, why}; a stamp that dies
writes none.
"""
from __future__ import annotations

import argparse
import dataclasses
import hashlib
import json
import os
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
from pipeline import lane_import  # noqa: E402  (scripts/pipeline/: the fold's reading of a report: READY at its HEAD)
import probe  # noqa: E402  (scripts/: THE one spelling of a check, the observation, a control's answers)
from standard_streams import ensure_utf8  # noqa: E402

#: A check's command, from the worktree: (the verdict line's prefix, argv after the interpreter).
CHECKS = (("=== GATE AUDITS:", ("scripts/gate.py", "--audits-only")),
          ("=== PREFLIGHT:", ("scripts/preflight.py",)))
#: The named audits' option of the audits-only run (gate.named_audits): each named audit alone, none stopped by another.
AUDIT_OPTION = "--audit"
PREFLIGHT_CLASSES = re.compile(r"=== PREFLIGHT: GREEN - (\d+) class")
STAMP = "**ready-check:** `{head}` · audits GREEN · preflight GREEN ({classes} classes)"
#: THE BASE'S STAMP: every red of the head fails at the branch's merge base too (module doc), the checks named.
BASE_STAMP = ("**ready-check:** `{head}` · audits {audits} · preflight {preflight} · red at its base `{base}` too: "
              "{checks}")
#: The most checks the base's stamp names; the rest are counted (the journal's `control` holds every one).
BASE_STAMP_CHECKS = 5
#: The gate class of the lane's stamp's slot (capacity.GATE_CLASSES): a stamp serves a landing, as a probe does.
STAMP_CLASS = "landing"
#: How long the lane's stamp waits between two takes of a worktree another holder leases.
LEASE_POLL_S = 30
#: The lane's stamp's answers (the answer file's `verdict`).
WRITTEN, RED, REFUSED = "WRITTEN", "RED", "REFUSED"
#: The ref a branch's change is read against (`attribute`): its merge base with it.
MAIN = "origin/main"
#: A check's three readings (`verdict`): GREEN; UNJUDGED, a check that did not judge the head; RED, as the answer's.
GREEN, UNJUDGED = "GREEN", "UNJUDGED"
#: The gate's words for a run that judged nothing, as its reader reads them (`gate_verdict.read_verdict`).
NOT_JUDGED = (gate_verdict.NOT_RUN, gate_verdict.BUSY, gate_verdict.HUNG)
#: The most finding lines a red stamp hands the lane for the report's SPLIT section.
MAX_FINDINGS = 40
#: The control's answers the store keeps: the observations (probe.py's PASS, FAIL and ABSENT).
KEPT = (probe.PASS, probe.FAIL, probe.ABSENT)

#: (worktree, argv) -> the run's whole output. The default runs the command; the self-test plants one.
Runner = Callable[[pathlib.Path, Sequence[str]], str]
Say = Callable[[str], None]


class Refused(Exception):
    """The stamp cannot be written: the reason, printed as is."""


class Unfit(Refused):
    """The worktree cannot prove the report's HEAD (it holds another head, it is not clean, or it changed while the checks
    ran), or the lane's stamp worktree cannot prove the branch's base for its control: a worktree clean at that commit
    can."""


@dataclasses.dataclass(frozen=True)
class Named:
    """A head's red as the base control asks it (`red_checks`): each red check in the probe's spelling (probe.check_of),
    each red the stamp cannot name as a check (`unnamed`), and each check that did not judge beside the red
    (`unjudged`)."""
    checks: tuple[str, ...] = ()
    unnamed: tuple[str, ...] = ()
    unjudged: tuple[str, ...] = ()


class Judged(Refused):
    """A check judged the head RED (`verdict`): the RED checks' verdict lines, then each check that did not judge named
    as not judged (`reds`: a red is never hidden by a loss beside it), the red audits' finding lines (`findings`), and
    the merge base the branch's paths were read against (`merge_base`, `attribute`; '' when it could not be read)."""

    def __init__(self, text: str, reds: list[str], findings: list[str], merge_base: str):
        super().__init__(text)
        self.reds, self.findings, self.merge_base = reds, findings, merge_base


class Red(Judged):
    """THE BRANCH'S RED by its path: a red audit's finding line names a path the branch changes (`attribute`). A red the
    base control finds the branch's is the lane's form's RED answer (`lane_stamp`, `decide`), never raised."""


class Uncontrolled(Judged):
    """A RED no path of the branch explains, its base control not run: the hand form's refusal (it runs no control), the
    lane's form's cue to run it (`lane_stamp`). `named`: the red as the control asks it; `readings`: the two checks'
    verdicts at the head, which the base's stamp line spells."""

    def __init__(self, text: str, reds: list[str], findings: list[str], merge_base: str, named: Named,
                 readings: tuple["Verdict", "Verdict"]):
        super().__init__(text, reds, findings, merge_base)
        self.named, self.readings = named, readings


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
    """THE ATTRIBUTION OF A STAMP'S RED BY ITS PATHS (DESIGN-landing-pipeline.md section 5.2): read as a train's audit
    pre-check reads its members' (train.audit_offenders over train.parse_audits of `audits`, the red audits-only run's
    output, '' when the audits are not red): a red audit's finding line names a path `head` changes against its merge
    base with origin/main. A red self-test (gate_audits.TEST_RUNS) and a red preflight name no change, so they attribute
    nothing here: the base control decides them. -> (that merge base, '' when it cannot be read; the evidence, '' when
    there is none; why no path explains the red, '' when one does)."""
    import train  # noqa: PLC0415  (heavy: only a red stamp reads it)
    try:
        base = git(wt, "merge-base", MAIN, head)
        paths = git(wt, "diff", "--name-only", base, head).splitlines()
    except subprocess.CalledProcessError as exc:
        return "", "", f"the paths it changes against {MAIN} cannot be read ({(exc.stderr or str(exc)).strip()})"
    if audits and (blame := train.audit_offenders(train.parse_audits(audits), {head: paths}).get(head)):
        return base, blame, ""
    return base, "", (f"no red audit's finding line names a path it changes ({len(paths)} against its merge base "
                      f"{base[:12]} with {MAIN})")


def red_checks(audits: str, readings: tuple[Verdict, Verdict], preflight: str) -> Named:
    """THE HEAD'S RED AS ITS BASE CONTROL ASKS IT (module doc): `audits`, the head's audits-only output with its
    completion (`complete`), read by train.parse_audits, and `preflight`, the preflight's output, read by its red lines
    (preflight.RED_CASE, RED_CASELESS). A red audit is `audit::<NAME>`; a red self-test audit (gate_audits.TEST_RUNS) is
    each test its report lines read RED (self_tests.reported), a hung one unjudged; an audit still stopped is unjudged;
    a red preflight is each red case, and each red no case accounts for is unnamed, as is a red run that names nothing
    (an audits run red before any audit ran, a preflight whose build or listing failed)."""
    import preflight as preflight_mod  # noqa: PLC0415  (scripts/: its red lines)
    import self_tests  # noqa: PLC0415  (scripts/: the one reader of its report lines)
    import train  # noqa: PLC0415
    from gate_audits import TEST_RUNS  # noqa: PLC0415
    checks: list[str] = []
    unnamed: list[str] = []
    unjudged: list[str] = []
    for (prefix, _), v in zip(CHECKS, readings):
        if v.reading == UNJUDGED:
            unjudged.append(v.line or f"{prefix} printed no verdict line (the run died)")
    if readings[0].reading == RED:
        run = train.parse_audits(audits)
        for name in dict.fromkeys(run.reds):
            if name not in TEST_RUNS:
                checks.append(probe.audit_check(name))
                continue
            states = self_tests.reported("\n".join(run.findings.get(name, ())))
            red = [p for p, s in states.items() if s == self_tests.RED]
            checks += [probe.check_of(probe.SELFTEST, p) for p in red]
            unjudged += [f"self-test {p} HANG" for p, s in states.items() if s == self_tests.HANG]
            if not red and self_tests.HANG not in states.values():
                unnamed.append(f"{name}: red with no self-test named red")
        unjudged += [f"audit {name} stopped by another's red, and not judged alone"
                     for name in run.stopped if name not in run.ran]
        if not run.reds:
            unnamed.append(readings[0].line)
    if readings[1].reading == RED:
        lines = [ln.strip() for ln in preflight.splitlines()]
        cases = [ln[len(preflight_mod.RED_CASE):] for ln in lines if ln.startswith(preflight_mod.RED_CASE)]
        caseless = [ln[len(preflight_mod.RED_CASELESS):] for ln in lines if ln.startswith(preflight_mod.RED_CASELESS)]
        checks += cases
        unnamed += caseless if cases or caseless else [readings[1].line]
    return Named(tuple(dict.fromkeys(checks)), tuple(unnamed), tuple(unjudged))


def complete(wt: pathlib.Path, audits: str, runner: Runner, say: Say) -> str:
    """THE HEAD'S RED MADE WHOLE: the audits a red stopped in `audits` (train.AuditRun.stopped) run at the head by name,
    each alone (`gate.py --audits-only --audit <NAME> ...`, gate.named_audits) -> `audits` with that run's output after
    it, '' added when no audit was stopped."""
    import train  # noqa: PLC0415
    stopped = train.parse_audits(audits).stopped
    if not stopped:
        return audits
    out = runner(wt, (*CHECKS[0][1], *(x for name in stopped for x in (AUDIT_OPTION, name))))
    v = verdict(out, CHECKS[0][0])
    say(v.line or f"{CHECKS[0][0]} (the stopped audits' run printed no verdict line)")
    return audits + "\n" + out


def dirt(wt: pathlib.Path) -> str:
    """The changes of `wt` that can be work, as `git status --porcelain` prints them: every change but the NEVER_WORK
    paths' (coord.NEVER_WORK_PATHSPECS: the harness's own settings file changes in every worktree it runs in)."""
    return git(wt, "--no-optional-locks", "status", "--porcelain", "--untracked-files=all", "--", ".", *coord.NEVER_WORK_PATHSPECS)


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
    worktree cannot prove the HEAD; Red: a check is RED and a path of the branch explains it; Uncontrolled: a check is
    RED and no path explains it, for the base control to decide; a Refused of its own: no check is RED and one did not
    judge)."""
    wt, head = proved_head(report, worktree)
    outputs, results = [], []
    for prefix, argv in CHECKS:
        out = runner(wt, argv)
        v = verdict(out, prefix)
        say(v.line or f"{prefix} (no verdict line: the run died)")
        outputs.append(out)
        results.append(v)
    unchanged(wt, head)
    unjudged = [v.line or f"{prefix} printed no verdict line (the run died)"
                for (prefix, _), v in zip(CHECKS, results) if v.reading == UNJUDGED]
    if red := [v.line for v in results if v.reading == RED]:
        reds = red + [f"not judged: {line}" for line in unjudged]
        text = "not stamped: " + "; ".join(reds)
        audits = outputs[0] if results[0].reading == RED else ""
        base, blame, unshown = attribute(wt, head, audits)
        if not blame and audits and (whole := complete(wt, audits, runner, say)) != audits:
            unchanged(wt, head)
            audits = whole
            base, blame, unshown = attribute(wt, head, audits)
        findings = audit_findings(audits) if audits else []
        if blame:
            raise Red(f"{text}: the red is the branch's: {blame}", reds, findings, base)
        readings = (results[0], results[1])
        raise Uncontrolled(f"{text}: {unshown}: the train lane's stamp runs each red alone at the branch's merge base "
                           "(its base control), which this form does not", reds, findings, base,
                           red_checks(audits, readings, outputs[1]), readings)
    if unjudged:
        raise Refused("not stamped: " + "; ".join(unjudged) + ": no check is red, the stamp is run again")
    classes = PREFLIGHT_CLASSES.search(results[1].line)
    line = STAMP.format(head=head[:12], classes=classes.group(1) if classes else "?")
    write_stamp(report, line)
    return line


def unchanged(wt: pathlib.Path, head: str) -> None:
    """Raises Unfit unless `wt` stands clean at `head`: checks that ran in a tree that moved prove nothing."""
    if git(wt, "rev-parse", "HEAD") != head or dirt(wt):
        raise Unfit(f"{wt}: the tree changed while the checks ran: nothing is stamped")


# ── the base control ───────────────────────────────────────────────────────────────────────────────────────────────
def control_file(controls: pathlib.Path, base: str, check: str) -> pathlib.Path:
    """A control's file in the store (module doc): the base's directory, one file per check, named by the check's sha1
    (a case's display name is no file name); the file holds the check itself."""
    return controls / base / f"{hashlib.sha1(check.encode('utf-8')).hexdigest()}.json"


def kept(controls: pathlib.Path, base: str, check: str) -> str | None:
    """The answer the store keeps for `check` at `base`, or None when it keeps none."""
    got = coord.read_json(control_file(controls, base, check), None)
    return got["answer"] if isinstance(got, dict) and got.get("check") == check and got.get("answer") in KEPT else None


def keep(controls: pathlib.Path, base: str, check: str, answer: str, detail: str) -> None:
    """The control's answer kept when it is an observation (KEPT); an answer that observed nothing is not kept."""
    if answer in KEPT:
        f = control_file(controls, base, check)
        f.parent.mkdir(parents=True, exist_ok=True)
        coord.write_json(f, {"base": base, "check": check, "answer": answer, "detail": detail[:2000]})


def decide(named: Named, control: dict[str, str]) -> str:
    """THE BASE CONTROL'S DECISION over the head's red (`named`) and each check's answer at the base (`control`; a check
    with none is not yet asked): RED when a check passes there or is ABSENT there (the branch brought it); WRITTEN when
    every red check fails there too and the stamp named the whole red, nothing unnamed and nothing unjudged; REFUSED
    otherwise."""
    if any(control.get(c) in (probe.PASS, probe.ABSENT) for c in named.checks):
        return RED
    if (named.checks and all(control.get(c) == probe.FAIL for c in named.checks) and not named.unnamed
            and not named.unjudged):
        return WRITTEN
    return REFUSED


def base_stamp(head: str, readings: tuple[Verdict, Verdict], base: str, checks: Sequence[str]) -> str:
    """THE BASE'S STAMP line (BASE_STAMP) of `head`, whose red `checks` all fail at `base` too."""
    audits, pre = readings
    classes = PREFLIGHT_CLASSES.search(pre.line)
    named = ", ".join(checks[:BASE_STAMP_CHECKS]) + (
        f" and {len(checks) - BASE_STAMP_CHECKS} more" if len(checks) > BASE_STAMP_CHECKS else "")
    return BASE_STAMP.format(head=head[:12], audits=audits.reading, base=base[:12], checks=named,
                             preflight=(f"GREEN ({classes.group(1) if classes else '?'} classes)"
                                        if pre.reading == GREEN else pre.reading))


def controlled(red: Uncontrolled, control: dict[str, str]) -> str:
    """The why of a controlled answer: each red check and its answer at the base, then what else the red holds."""
    asked = "; ".join(f"{c} {control.get(c) or 'not asked'}" for c in red.named.checks) or "no check"
    rest = [f"unnamed: {u}" for u in red.named.unnamed] + [f"not judged: {u}" for u in red.named.unjudged]
    return (f"the base control at {red.merge_base[:12] or 'no merge base'}: {asked}"
            + (f" ({'; '.join(rest)})" if rest else ""))


# ── the train lane's stamp ─────────────────────────────────────────────────────────────────────────────────────────
@dataclasses.dataclass
class Host:
    """What the lane's stamp holds and runs, the self-test's to plant: the worktree's lease (`take` -> the held lease, None
    when the path is no linked worktree, or worktree_lease.LeaseHeld; `release`), the kind of the live holder a refused
    take met (`lock_kind`: the lock read through its stale layers, worktree_lease.live_holder), the lane's stamp
    worktree (`create` when it is absent, `checkout` at a commit under its lease; each -> None or why it is not there), a
    gate slot (`slot` -> the held slot; its `abandon` predicate ends the wait with capacity.QueueAbandoned), the checks
    inside the slot (`run`), the base control's observation inside the slot (`control` -> ({check: its answer}, what
    was observed): probe.observe), and the wait between two takes."""
    take: Callable[[pathlib.Path, str], Any]
    release: Callable[[Any], None]
    lock_kind: Callable[[pathlib.Path], str | None]
    create: Callable[[pathlib.Path, str], str | None]
    checkout: Callable[[pathlib.Path, str], str | None]
    slot: Callable[[pathlib.Path, str, Callable[[], bool]], Any]
    run: Callable[[Any, pathlib.Path, Sequence[str]], str]
    control: Callable[[Any, pathlib.Path, list[str]], tuple[dict[str, str], str]]
    sleep: Callable[[float], None] = time.sleep


def real_host(say: Say, create_lock: pathlib.Path) -> Host:
    """The lane's stamp's real holds: a `train` lease (worktree_lease.hold, this process its heartbeat), a `landing`
    gate slot, and the lane's stamp worktree, created as the probe creates its own (probe.create: detached at the commit)
    under `create_lock` (an OS lock its holder's death drops: two stamps may find the worktree absent at once, and a
    lease is taken only on a worktree that exists), checked out as the probe checks its own out (probe.checkout, which
    creates nothing), and observed at the base as the probe observes (probe.observe)."""
    from pipeline import capacity  # noqa: PLC0415  (scripts/)
    from pipeline import worktree_lease  # noqa: PLC0415  (scripts/)

    def create(wt: pathlib.Path, commit: str) -> str | None:
        while (lock := capacity.ExclusiveLock.try_take(create_lock, f"ready.py stamp creates {wt}")) is None:
            time.sleep(1)
        try:
            return probe.create(wt, commit)
        finally:
            lock.release()

    def slot(wt: pathlib.Path, label: str, abandon: Callable[[], bool]) -> Any:
        return capacity.GateSlots.for_repo(wt).acquire(label, say=say, gate_class=STAMP_CLASS, abandon=abandon)

    def landing(held: Any) -> Callable[..., dict]:
        """The slot's spawn arguments with the stamp's class in the child's environment: each check queues for its own
        check slot (capacity.hold_check) in the class the stamp serves."""
        return lambda **kw: held.spawn_kwargs(**{"env": {**os.environ, capacity.CLASS_ENV: STAMP_CLASS}, **kw})

    return Host(take=lambda wt, holder: worktree_lease.hold(wt, "train", holder, "ready.py stamp for the train lane"),
                release=lambda held: held.release(),
                lock_kind=lambda wt: worktree_lease.worktree_holder(wt).kind,
                create=create, checkout=lambda wt, commit: probe.checkout(wt, commit, [], say), slot=slot,
                run=lambda held, wt, argv: run_check(wt, argv, **landing(held)()),
                control=lambda held, wt, checks: probe.observe(wt, checks, landing(held), say))


def lane_stamp(report: pathlib.Path, fallback: pathlib.Path, host: Host, controls: pathlib.Path,
               say: Say = print) -> dict[str, Any]:
    """THE TRAIN LANE'S STAMP (module doc) -> its answer: the head's checks in the report's own worktree first, then the
    lane's stamp worktree `fallback`, `fell` naming each worktree passed over and why it could not prove the HEAD; a red
    no path explains then goes to the base control in `fallback` (`control`), its answers kept in `controls`."""
    from pipeline import capacity  # noqa: PLC0415  (scripts/: QueueAbandoned)
    from pipeline import worktree_lease  # noqa: PLC0415  (scripts/: LeaseHeld)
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
        if lane_import.ready(r):
            return {"verdict": WRITTEN, "head": head, "line": "", "already": True,
                    "why": f"{report.name} is stamped at {head}: nothing ran"}
        return None

    def at_head(lanes_own: bool) -> Callable[[pathlib.Path], dict[str, Any] | None]:
        """The head's checks in a worktree whose lease is held: the answer, or None when the slot's wait was abandoned.
        An unfit tree is refused before it waits for a slot."""
        def work(wt: pathlib.Path) -> dict[str, Any] | None:
            if lanes_own and (why := host.checkout(wt, head)):
                raise Unfit(f"the lane's stamp worktree is not at {head}: {why}")
            proved_head(report, wt)
            try:
                slot = host.slot(wt, f"ready stamp {holder} {head[:12]}", lambda: settled() is not None)
            except capacity.QueueAbandoned:
                return None              # stamped or moved while it waited: `settled` answers
            try:
                line = stamp(report, wt, runner=lambda w, argv: host.run(slot, w, argv), say=say)
                return {"verdict": WRITTEN, "head": head, "line": line, "worktree": str(wt)}
            except Uncontrolled as exc:
                return {"uncontrolled": exc, "worktree": str(wt)}
            except Red as exc:
                return {"verdict": RED, "head": head, "reds": exc.reds, "findings": exc.findings,
                        "merge_base": exc.merge_base, "control": {}, "worktree": str(wt), "why": str(exc)}
            except Unfit:
                raise
            except Refused as exc:
                return {"verdict": REFUSED, "head": head, "worktree": str(wt), "why": str(exc)}
            finally:
                slot.release()
        return work

    def at_base(base: str, checks: list[str]) -> Callable[[pathlib.Path], dict[str, Any] | None]:
        """The base control in the lane's stamp worktree, its lease held: each check the store does not keep (read again
        under the lease: another stamp may have run it meanwhile) observed at `base`, inside a slot -> {"control":
        {check: its answer}}, or None when the slot's wait was abandoned."""
        def work(wt: pathlib.Path) -> dict[str, Any] | None:
            got = {c: a for c in checks if (a := kept(controls, base, c)) is not None}
            if todo := [c for c in checks if c not in got]:
                if why := host.checkout(wt, base):
                    raise Unfit(f"the lane's stamp worktree is not at the base {base[:12]}: {why}")
                unchanged(wt, base)
                try:
                    slot = host.slot(wt, f"ready stamp control {holder} {base[:12]}", lambda: settled() is not None)
                except capacity.QueueAbandoned:
                    return None
                try:
                    answers, detail = host.control(slot, wt, todo)
                finally:
                    slot.release()
                unchanged(wt, base)
                say(f"ready stamp: the base control at {base[:12]}: {detail}")
                for c in todo:
                    keep(controls, base, c, answers.get(c, probe.UNOBSERVED), detail)
                got |= {c: answers.get(c, probe.UNOBSERVED) for c in todo}
            return {"control": got}
        return work

    def attempt(wt: pathlib.Path, work: Callable[[pathlib.Path], dict[str, Any] | None]) -> dict[str, Any] | None:
        """`work` in `wt` under its lease: its answer, or None when `wt` cannot prove what it must (named in `fell`)."""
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
                got = work(wt)
            except (Unfit, subprocess.CalledProcessError) as exc:
                fell.append({"worktree": str(wt), "why": str(exc)})
                return None
            finally:
                host.release(held)
            if got is not None:
                return got

    def in_fallback(commit: str, work: Callable[[pathlib.Path], dict[str, Any] | None]) -> dict[str, Any] | None:
        """`work` in the lane's stamp worktree, created at `commit` when it is absent."""
        if not (fallback / ".git").exists() and (why := host.create(fallback, commit)):
            fell.append({"worktree": str(fallback), "why": f"not created: {why}"})
            return None
        return attempt(fallback, work)

    def control(red: Uncontrolled, wt: str) -> dict[str, Any]:
        """THE BASE CONTROL of the head's red (module doc): the store's answers first, then the rest observed at the
        merge base; RED, the base's stamp written (WRITTEN), or REFUSED (`decide`)."""
        base, checks = red.merge_base, list(red.named.checks)
        answer = {"head": head, "reds": red.reds, "findings": red.findings, "merge_base": base, "worktree": wt}
        lead = "not stamped: " + "; ".join(red.reds)
        if not base or not checks:
            return {**answer, "verdict": REFUSED, "control": {},
                    "why": f"{lead}: no base control can run: {controlled(red, {})}"}
        got = {c: a for c in checks if (a := kept(controls, base, c)) is not None}
        if decide(red.named, got) != RED and len(got) < len(checks):
            ran = in_fallback(base, at_base(base, checks))
            if ran is None:
                return {**answer, "verdict": REFUSED, "control": got,
                        "why": f"{lead}: the base control did not run: {fell[-1]['why']}"}
            if "control" not in ran:
                return ran                        # the report was stamped or moved meanwhile: `settled` answered
            got = ran["control"]
        why = controlled(red, got)
        decided = decide(red.named, got)
        if decided == RED:
            return {**answer, "verdict": RED, "control": got, "why": f"{lead}: the red is the branch's: {why}"}
        if decided == REFUSED:
            return {**answer, "verdict": REFUSED, "control": got, "why": f"{lead}: the base control decides nothing: {why}"}
        if (done := settled()) is not None:
            return done
        line = base_stamp(head, red.readings, base, checks)
        write_stamp(report, line)
        return {**answer, "verdict": WRITTEN, "line": line, "control": got,
                "why": f"every red of the head fails at its merge base too: {why}"}

    got = attempt(own, at_head(False)) if own is not None and own.is_dir() and own != fallback else None
    if got is None:
        got = in_fallback(head, at_head(True))
    if got is None:
        got = {"verdict": REFUSED, "head": head, "why": "no worktree could prove the HEAD: " + fell[-1]["why"]}
    if (red := got.pop("uncontrolled", None)) is not None:
        got = control(red, got["worktree"])
    return {**got, "fell": fell}


def launch(report: pathlib.Path, answer_file: pathlib.Path, fallback: pathlib.Path, controls: pathlib.Path) -> int:
    """Start the lane's stamp of `report` DETACHED (scripts/detached.py: it outlives the tick), its answer to
    `answer_file`, its base controls kept in `controls`. An ENSURE: a stamp whose answer is written, or whose process
    (`<answer>.pid`, coord.runs_python) runs, is that launch, and its pid is returned."""
    from detached import spawn_detached  # noqa: PLC0415  (scripts/)
    pidfile = answer_file.with_suffix(".pid")
    if pidfile.is_file():
        pid = int(pidfile.read_text(encoding="utf-8").strip() or 0)
        if answer_file.is_file() or coord.runs_python(pid, str(answer_file)):
            return pid
    answer_file.parent.mkdir(parents=True, exist_ok=True)
    argv = [sys.executable, str(HERE / "ready.py"), "stamp", str(report), "--answer", str(answer_file),
            "--fallback", str(fallback), "--controls", str(controls)]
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
    s.add_argument("--controls", type=pathlib.Path, default=None,
                   help="the train lane's form: the store of its base controls (`controls/` in its lane directory)")
    a = ap.parse_args(argv)
    if a.answer is not None:
        if a.fallback is None or a.controls is None or a.worktree is not None:
            ap.error("the train lane's form takes --answer, --fallback and --controls, never --worktree")
        got = lane_stamp(a.report, a.fallback, real_host(print, a.answer.parent / f"{a.fallback.name}.lock"), a.controls)
        tmp = a.answer.with_suffix(".tmp")
        tmp.write_text(json.dumps(got, indent=1), encoding="utf-8", newline="\n")
        tmp.replace(a.answer)
        print(f"=== READY STAMP: {got['verdict']} - {got.get('line') or got.get('why') or ''} ===")
        return 0
    if a.fallback is not None or a.controls is not None:
        ap.error("--fallback and --controls belong to the train lane's form, with --answer")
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
