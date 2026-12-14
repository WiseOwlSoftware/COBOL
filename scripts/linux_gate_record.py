#!/usr/bin/env python3
"""linux_gate_record.py - THE RECORD OF A LINUX RUN (docs/rearchitecture/DESIGN-test-build-ci.md section 3.15).

    python scripts/linux_gate_record.py write --results <dir> --head <sha> --verdict "<the verdict line>"
    python scripts/linux_gate_record.py show [--worktree <dir>]

`scripts/linux-gate.sh` writes ONE record as a run that tested a head ends, GREEN or RED: `record.json` in the tree's
results directory (`TestResults/linux-gate`, test_population.LINUX_GATE_RESULTS, which holds only the newest run). The
record names the head the run cloned and tested, its verdict line, and each leg's status as the leg wrote it
(`<leg>.status`). A run that stops before its legs (NOT RUN, BUSY) tested nothing and writes none, so a record is
always a run's verdict on a commit, read without the console the run printed to.
"""
from __future__ import annotations

import argparse
import dataclasses
import datetime as dt
import json
import pathlib
import sys

REPO = pathlib.Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "scripts"))
from standard_streams import ensure_utf8  # noqa: E402
from test_population import LINUX_GATE_RESULTS  # noqa: E402  (the one name of the tool's results directory)

SCHEMA = 1
RECORD = "record.json"
#: A leg's status file in the results directory: `<leg>.status`, holding GREEN, RED or NOT RUN.
STATUS_SUFFIX = ".status"


class Unreadable(Exception):
    """The results directory holds a record file that is no record: it is said, never read as a run or as none."""


@dataclasses.dataclass(frozen=True)
class Record:
    """One Linux run (module doc): the head it tested, its verdict line, each leg's status, when it ended (UTC)."""
    head: str
    verdict: str
    legs: dict[str, str]
    at: str


def record_path(worktree: pathlib.Path) -> pathlib.Path:
    return worktree / LINUX_GATE_RESULTS / RECORD


def statuses(results: pathlib.Path) -> dict[str, str]:
    """{leg: its status} of a run's results directory: each `<leg>.status` file the leg wrote."""
    return {f.name.removesuffix(STATUS_SUFFIX): f.read_text(encoding="utf-8").strip()
            for f in sorted(results.glob(f"*{STATUS_SUFFIX}"))}


def write(results: pathlib.Path, head: str, verdict: str, now: dt.datetime | None = None) -> Record:
    """The run's record, written whole into `results` (a temporary file, then one rename): the tool's last act before
    its verdict line."""
    at = (now or dt.datetime.now(dt.timezone.utc)).strftime("%Y-%m-%dT%H:%M:%SZ")
    rec = Record(head, verdict, statuses(results), at)
    tmp = results / (RECORD + ".tmp")
    tmp.write_text(json.dumps({"schema": SCHEMA, **dataclasses.asdict(rec)}, indent=1) + "\n", encoding="utf-8",
                   newline="\n")
    tmp.replace(results / RECORD)
    return rec


def read(worktree: pathlib.Path) -> Record | None:
    """The record of the worktree's newest Linux run, None when it holds none. Raises Unreadable for a file that is no
    record of this schema."""
    path = record_path(worktree)
    if not path.is_file():
        return None
    try:
        raw = json.loads(path.read_text(encoding="utf-8"))
        if raw["schema"] != SCHEMA:
            raise ValueError(f"schema {raw['schema']!r}, not {SCHEMA}")
        head, verdict, legs, at = raw["head"], raw["verdict"], raw["legs"], raw["at"]
        if not (isinstance(head, str) and head and isinstance(verdict, str) and isinstance(at, str)
                and isinstance(legs, dict) and all(isinstance(k, str) and isinstance(v, str) for k, v in legs.items())):
            raise ValueError("a field is not of its type")
    except (OSError, ValueError, KeyError, TypeError) as exc:
        raise Unreadable(f"{path} is no record of a Linux run ({type(exc).__name__}: {exc})") from exc
    return Record(head, verdict, dict(legs), at)


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="verb", required=True)
    w = sub.add_parser("write", help="scripts/linux-gate.sh's, as its run ends")
    w.add_argument("--results", type=pathlib.Path, required=True, help="the run's results directory")
    w.add_argument("--head", required=True, help="the commit the run cloned and tested")
    w.add_argument("--verdict", required=True, help="the run's verdict line")
    s = sub.add_parser("show", help="the record of the worktree's newest Linux run")
    s.add_argument("--worktree", type=pathlib.Path, default=pathlib.Path.cwd())
    a = ap.parse_args(argv)
    if a.verb == "write":
        write(a.results, a.head, a.verdict)
        return 0
    try:
        rec = read(a.worktree)
    except Unreadable as exc:
        print(f"linux-gate record: {exc}")
        return 2
    if rec is None:
        print(f"linux-gate record: {record_path(a.worktree)} is absent: no Linux run of this worktree ended with a "
              "verdict of its legs")
        return 1
    print(f"linux-gate record: {rec.head[:12]} at {rec.at}: {rec.verdict}")
    for leg, status in rec.legs.items():
        print(f"  {leg}: {status}")
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
