#!/usr/bin/env python3
"""linux_gate_record.py - THE RECORD OF A LINUX RUN (docs/rearchitecture/DESIGN-test-build-ci.md section 3.15).

    python scripts/linux_gate_record.py write --results <dir> --head <sha> --verdict "<the verdict line>"
    python scripts/linux_gate_record.py show [--worktree <dir>]

`scripts/linux-gate.sh` writes ONE record as a run that tested a head ends, GREEN or RED: `record.json` in the tree's
results directory (`TestResults/linux-gate`, test_population.LINUX_GATE_RESULTS, which holds only the newest run). The
record names the head the run cloned and tested, its verdict line, and each leg's status as the leg wrote it
(`<leg>.status`). A run that stops before its legs (NOT RUN, BUSY) tested nothing and writes none, so a record is
always a run's verdict on a commit, read without the console the run printed to.

`show` prints the newest record and whether it is proof of a whole Linux run (`Record.problem`: it reads GREEN, with
every leg of REQUIRED green); COMMAND is the run that writes such a record. The tool's `--ready` question answers with a
READY line, which is no verdict of a run (`verdict_of` reads none in it).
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
import gate_verdict  # noqa: E402  (the one reader of a gate's verdict line, the Linux tool's included)
from standard_streams import ensure_utf8  # noqa: E402
from test_population import LINUX_GATE_RESULTS  # noqa: E402  (the one name of the tool's results directory)

SCHEMA = 1
RECORD = "record.json"
#: A leg's status file in the results directory: `<leg>.status`, holding GREEN, RED or NOT RUN.
STATUS_SUFFIX = ".status"
GREEN = "GREEN"
#: The tool's verdict line starts with this; `gate_verdict.read_verdict` reads what follows it.
PREFIX = "=== LINUX GATE: "
#: THE WHOLE RUN: the tool, the one leg it is asked for, and the legs that run then, each of which the
#: record must show GREEN (every script self-test in the Linux clone, RepoDrift, and the watch of the inert paths
#: around them).
TOOL = "scripts/linux-gate.sh"
LEGS = "repo-drift"
COMMAND = f"bash {TOOL} --legs {LEGS}"
REQUIRED = ("selftests", LEGS, "inert-watch")
#: The question's answer when a run would start (the tool's `--ready`) starts with PREFIX + READY.
READY = "READY"


class Unreadable(Exception):
    """The results directory holds a record file that is no record: it is said, never read as a run or as none."""


@dataclasses.dataclass(frozen=True)
class Record:
    """One Linux run (module doc): the head it tested, its verdict line, each leg's status, when it ended (UTC)."""
    head: str
    verdict: str
    legs: dict[str, str]
    at: str

    def reading(self) -> gate_verdict.Reading:
        """The run's verdict, by the gate's one reader; a line that is no verdict line of the tool reads RED."""
        return verdict_of(self.verdict) or gate_verdict.RED_READING

    @property
    def red(self) -> bool:
        """The run tested its head and ended RED."""
        return self.reading() == gate_verdict.RED_READING

    def problem(self) -> str:
        """Why this run is no proof of the whole Linux run, '' when it is one: it read GREEN, and every leg of
        REQUIRED ran GREEN (a run of other legs, however green, did not run COMMAND's)."""
        if verdict_of(self.verdict) is None:
            return f"its record holds no verdict line of the tool ({self.verdict[:80]!r})"
        if self.reading() != gate_verdict.GREEN_READING:
            return f"it read {words(self.verdict)[:160]}"
        if missing := [leg for leg in REQUIRED if self.legs.get(leg) != GREEN]:
            return (f"it did not run {', '.join(missing)} GREEN (its legs: "
                    f"{', '.join(f'{k} {v}' for k, v in sorted(self.legs.items())) or 'none'})")
        return ""


def is_ready(line: str) -> bool:
    """`line` is the `--ready` question's READY answer (module doc): a run would start now."""
    return line.strip().startswith(f"{PREFIX}{READY} (")


def verdict_of(line: str) -> gate_verdict.Reading | None:
    """What a verdict line of the tool says (gate_verdict.read_verdict), None for a line that is none: the question's
    READY answer is none."""
    line = line.strip()
    if not line.startswith(PREFIX) or is_ready(line):
        return None
    return gate_verdict.read_verdict(line.removeprefix(PREFIX))


def words(line: str) -> str:
    """What a line of the tool's own says, in the tool's words: the line without its frame (PREFIX and the closing
    ` ===`); any other line as it is."""
    line = line.strip()
    return line.removeprefix(PREFIX).removesuffix(" ===") if line.startswith(PREFIX) else line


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
    s = sub.add_parser("show", help="the record of the worktree's newest Linux run, and whether it is proof of the "
                                    "whole run (exit 0) or not (exit 1)")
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
              f"verdict of its legs (`{COMMAND}`)")
        return 1
    print(f"linux-gate record: {rec.head[:12]} at {rec.at}: {rec.verdict}")
    for leg, status in rec.legs.items():
        print(f"  {leg}: {status}")
    why = rec.problem()
    print("linux-gate record: " + (f"no proof of the whole run: {why} (`{COMMAND}`)" if why else
                                   "proof of the whole run at that head"))
    return 1 if why else 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
