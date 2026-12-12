#!/usr/bin/env python3
"""ready.py - THE READY STAMP (docs/rearchitecture/DESIGN-landing-pipeline.md section 5.2).

    python scripts/orchestrator/ready.py stamp <report> [--worktree <dir>]

READY says the branch's targeted tests, the gate's audits and the preflight are GREEN at its committed head. This makes
the last two a record instead of a sentence: in the branch's worktree, at a CLEAN committed head that is the report's
HEAD, it runs `gate.py --audits-only` and `preflight.py` (the declared preflight, the drift stage, and the
compile-through classes when the change reaches them), reads each one's verdict line, and on two GREENs writes the
header line `reports.READY_CHECK` reads:

    **ready-check:** `<head>` · audits GREEN · preflight GREEN (<n> classes)

replacing an earlier stamp. A red, a dirty tree, a head that is not the report's, or a verdict line missing (a run that
died) writes nothing, prints why and exits 1. `Report.stamped` is true when the stamp's head is the report's HEAD.
"""
from __future__ import annotations

import argparse
import dataclasses
import pathlib
import re
import subprocess
import sys
from typing import Callable, Sequence

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.insert(1, str(HERE.parent))
import reports  # noqa: E402  (the one reader of a report: its header, HEAD, worktree and stamp)
from standard_streams import ensure_utf8  # noqa: E402

#: A check's command, from the worktree: (the verdict line's prefix, argv after the interpreter).
CHECKS = (("=== GATE AUDITS:", ("scripts/gate.py", "--audits-only")),
          ("=== PREFLIGHT:", ("scripts/preflight.py",)))
PREFLIGHT_CLASSES = re.compile(r"=== PREFLIGHT: GREEN - (\d+) class")
STAMP = "**ready-check:** `{head}` · audits GREEN · preflight GREEN ({classes} classes)"

#: (worktree, argv) -> the run's whole output. The default runs the command; the self-test plants one.
Runner = Callable[[pathlib.Path, Sequence[str]], str]


class Refused(Exception):
    """The stamp cannot be written: the reason, printed as is."""


@dataclasses.dataclass(frozen=True)
class Verdict:
    line: str          # the verdict line as printed, or '' when the run printed none
    green: bool


def run_check(worktree: pathlib.Path, argv: Sequence[str]) -> str:
    p = subprocess.run([sys.executable, *argv], cwd=worktree, capture_output=True, text=True, encoding="utf-8",
                       errors="replace")
    return p.stdout + p.stderr


def git(worktree: pathlib.Path, *args: str) -> str:
    return subprocess.run(["git", "-C", str(worktree), *args], capture_output=True, text=True, encoding="utf-8",
                          errors="replace", check=True).stdout.strip()


def verdict(output: str, prefix: str) -> Verdict:
    """The LAST line of `output` that starts with `prefix`: GREEN when it says GREEN; none is never GREEN."""
    line = next((l.strip() for l in reversed(output.splitlines()) if l.strip().startswith(prefix)), "")
    return Verdict(line, line.startswith(prefix + " GREEN"))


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


def stamp(report: pathlib.Path, worktree: pathlib.Path | None = None, runner: Runner = run_check,
          say: Callable[[str], None] = print) -> str:
    """Run the checks at the report's HEAD and write the stamp; returns the line written. Raises Refused."""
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
        raise Refused(f"{report.name}: its HEAD {r.head} is not the worktree's head {head[:12]}: stamp the head it reports")
    if dirty := git(wt, "status", "--porcelain", "--untracked-files=all"):
        raise Refused(f"{wt}: the tree is not clean ({dirty.splitlines()[0].strip()} ...): the stamp proves a committed head")
    results = []
    for prefix, argv in CHECKS:
        v = verdict(runner(wt, argv), prefix)
        say(v.line or f"{prefix} (no verdict line: the run died)")
        results.append(v)
    if git(wt, "rev-parse", "HEAD") != head or git(wt, "status", "--porcelain", "--untracked-files=all"):
        raise Refused(f"{wt}: the tree changed while the checks ran: nothing is stamped")
    if not all(v.green for v in results):
        raise Refused("not stamped: " + "; ".join(v.line or "a check printed no verdict line" for v in results if not v.green))
    classes = PREFLIGHT_CLASSES.search(results[1].line)
    line = STAMP.format(head=head[:12], classes=classes.group(1) if classes else "?")
    write_stamp(report, line)
    return line


def main(argv: list[str]) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    sub = ap.add_subparsers(dest="cmd", required=True)
    s = sub.add_parser("stamp", help="run the audits and the preflight at the report's HEAD and write its ready-check line")
    s.add_argument("report", type=pathlib.Path)
    s.add_argument("--worktree", type=pathlib.Path, default=None)
    a = ap.parse_args(argv)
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
