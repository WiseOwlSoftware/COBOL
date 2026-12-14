#!/usr/bin/env python3
"""linux_gate_record.py - THE RECORD OF A LINUX RUN, and the one statement of the run a landing asks for
(docs/rearchitecture/DESIGN-test-build-ci.md section 3.15).

    python scripts/linux_gate_record.py write --results <dir> --head <sha> --verdict "<the verdict line>"
    python scripts/linux_gate_record.py show [--worktree <dir>]

`scripts/linux-gate.sh` writes ONE record as a run that tested a head ends, GREEN or RED: `record.json` in the tree's
results directory (`TestResults/linux-gate`, test_population.LINUX_GATE_RESULTS, which holds only the newest run). The
record names the head the run cloned and tested, its verdict line, and each leg's status as the leg wrote it
(`<leg>.status`). A run that stops before its legs (NOT RUN, BUSY) tested nothing and writes none, so a record is
always a run's verdict on a commit, read without the console the run printed to.

THE LANDING READS IT (scripts/orchestrator/enqueue.py `linux_tested`): a change that touches a path under SCRIPTS lands
only when the record is proof (`Record.problem`: it reads GREEN, with every leg of REQUIRED green) at a head that covers
the branch's tip. COMMAND is the run that writes such a record: the one spelling of it, which the landing's refusal
names. The landing starts no run. THE ONE START of that run by a script is `run`, the landing lane's
(scripts/orchestrator/land_lane.py `linux_first`): its runner makes the run a landing will ask for before it starts the
landing, and the tool takes its own gate slot.

THE QUESTION, `ready`: would the tool start that run now (QUESTION, the tool's `--ready`)? The tool makes every refusal
the run makes before it tests anything, in the run's own flow, and answers READY or the NOT RUN or BUSY line the run
would have ended on; it takes no gate slot, clones nothing and writes nothing in the results directory. Its one start by
a script is `ready`, the landing lane's too: its runner asks it before it makes the run, and its tick asks it while a
landing waits for the Linux host (land_lane.py, THE LINUX WAIT). A READY line is no verdict of a run (`verdict_of` reads
none in it). Every refusal is the same code for the question and the run but one: the question's own argument,
`--ready`, which the run is not given. So a question answered NOT RUN [arguments] predicts nothing of the run
(`no_prediction`): the lane makes the run and reads its record, as on READY.
"""
from __future__ import annotations

import argparse
import dataclasses
import datetime as dt
import json
import pathlib
import subprocess
import sys
from collections.abc import Mapping
from typing import IO

REPO = pathlib.Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "scripts"))
import detached  # noqa: E402  (THE one bounded wait on a child whose output is read: the question)
import gate_verdict  # noqa: E402  (the one reader of a gate's verdict line, the Linux tool's included)
import host_bash  # noqa: E402  (the bash a host runs a repository script with)
from standard_streams import ensure_utf8  # noqa: E402
from test_population import LINUX_GATE_RESULTS  # noqa: E402  (the one name of the tool's results directory)

SCHEMA = 1
RECORD = "record.json"
#: A leg's status file in the results directory: `<leg>.status`, holding GREEN, RED or NOT RUN.
STATUS_SUFFIX = ".status"
GREEN = "GREEN"
#: The tool's verdict line starts with this; `gate_verdict.read_verdict` reads what follows it.
PREFIX = "=== LINUX GATE: "
#: A change that touches a path under this lands only with a Linux run's record (module doc).
SCRIPTS = "scripts/"
#: THE RUN A LANDING ASKS FOR: the tool, the one leg it is asked for, and the legs that run then, each of which the
#: record must show GREEN (every script self-test in the Linux clone, RepoDrift, and the watch of the inert paths
#: around them).
TOOL = "scripts/linux-gate.sh"
LEGS = "repo-drift"
COMMAND = f"bash {TOOL} --legs {LEGS}"
REQUIRED = ("selftests", LEGS, "inert-watch")
#: THE QUESTION (module doc): the tool's refusals for COMMAND, and no run. Its answer when a run would start is a line
#: that starts with PREFIX + READY.
QUESTION = f"{COMMAND} --ready"
READY = "READY"
#: How long the question may take before it is read as no answer (`ready`), a host's: its refusals read the host's tool
#: versions (scripts/toolchain.py check) and a gate root's disk, 8.6 s on the Windows host through WSL
#: (DESIGN-test-build-ci.md section 3.15 measures it), and a version probe that runs to its own 60 s limit
#: (toolchain.PROBE_LIMIT_S) still answers inside this one. The landing lane's tick waits on it, at most this long.
READY_LIMIT_S = 120
#: This module's path in a tree: a tree without it carries a tool that writes no record (`enqueue.linux_tested`).
WRITER = "scripts/linux_gate_record.py"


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
        """Why this run is no proof for a landing, '' when it is one: it read GREEN, and every leg of REQUIRED ran
        GREEN (a run of other legs, however green, did not run what the landing asks for)."""
        if verdict_of(self.verdict) is None:
            return f"its record holds no verdict line of the tool ({self.verdict[:80]!r})"
        if self.reading() != gate_verdict.GREEN_READING:
            return f"it read {words(self.verdict)[:160]}"
        if missing := [leg for leg in REQUIRED if self.legs.get(leg) != GREEN]:
            return (f"it did not run {', '.join(missing)} GREEN (its legs: "
                    f"{', '.join(f'{k} {v}' for k, v in sorted(self.legs.items())) or 'none'})")
        return ""


def is_ready(line: str) -> bool:
    """`line` is the question's READY answer (module doc): a run would start now."""
    return line.strip().startswith(f"{PREFIX}{READY} (")


def verdict_of(line: str) -> gate_verdict.Reading | None:
    """What a verdict line of the tool says (gate_verdict.read_verdict), None for a line that is none: the question's
    READY answer is none."""
    line = line.strip()
    if not line.startswith(PREFIX) or is_ready(line):
        return None
    return gate_verdict.read_verdict(line.removeprefix(PREFIX))


def no_prediction(answer: str) -> bool:
    """The question's answer `answer` predicts nothing of the run (module doc, THE QUESTION): a refusal of its
    arguments, which hold the one argument the run is not given."""
    return verdict_of(answer) == gate_verdict.not_run("arguments")


def words(line: str) -> str:
    """What a line of the tool's own says, in the tool's words: the line without its frame (PREFIX and the closing
    ` ===`); any other line as it is."""
    line = line.strip()
    return line.removeprefix(PREFIX).removesuffix(" ===") if line.startswith(PREFIX) else line


def answer_of(text: str) -> str | None:
    """The tool's last line of its own in `text` (a verdict line, or the question's READY), None when it holds none."""
    return next((line.strip() for line in reversed(text.splitlines()) if line.strip().startswith(PREFIX)), None)


def last_line(text: str) -> str | None:
    """The tool's newest verdict line in `text` (a log its output went to), None when it holds none."""
    return next((line.strip() for line in reversed(text.splitlines()) if verdict_of(line) is not None), None)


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


def run(worktree: pathlib.Path, log: IO[bytes], env: Mapping[str, str] | None = None) -> int:
    """THE ONE START BY A SCRIPT of the run a landing asks for (module doc): COMMAND in `worktree`, its output to
    `log` -> the tool's exit code. The tool tests the committed head, takes its own gate slot (of the class `env`
    names, gate_slot.CLASS_ENV) and writes the record, which says what the run found: the exit code alone proves
    nothing. Raises OSError on a host with no bash to run it with (host_bash.bash).
    THE OUTPUT IS COPIED through a pipe, as it arrives, never handed over as the tool's own handle: a log several
    processes append to is opened for append alone (detached.open_shared_log), and Git for Windows' bash reads a
    handle with no other write access as one it cannot write, so every line the script itself prints (its verdict
    line among them) would be lost."""
    with subprocess.Popen([host_bash.bash(), TOOL, "--legs", LEGS], cwd=worktree, stdin=subprocess.DEVNULL,
                          stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                          env=None if env is None else dict(env)) as tool:
        assert tool.stdout is not None
        for chunk in iter(lambda: tool.stdout.read1(65536), b""):
            log.write(chunk)
            log.flush()
    return tool.returncode


def ready(worktree: pathlib.Path) -> tuple[bool, str]:
    """THE ONE START BY A SCRIPT OF THE QUESTION (module doc): QUESTION in `worktree` -> (True, its READY line) when the
    run would start now; else (False, the line the run would have ended on: a NOT RUN or BUSY line of the tool), or
    (False, what happened instead: no line of the tool's own, or no answer within READY_LIMIT_S). Its output is read
    through a pipe and returned, never written to a log, and it is bounded (detached.run_bounded: at the limit the
    tool's whole tree is ended). Raises OSError on a host with no bash to run it with (host_bash.bash)."""
    try:
        p = detached.run_bounded([host_bash.bash(), TOOL, "--legs", LEGS, "--ready"], READY_LIMIT_S, cwd=worktree)
    except subprocess.TimeoutExpired:
        return False, f"the tool did not answer `{QUESTION}` within {READY_LIMIT_S} s"
    said = p.stdout + "\n" + p.stderr
    line = answer_of(said)
    if line is None:
        last = next((x.strip() for x in reversed(said.splitlines()) if x.strip()), "no output")
        return False, f"the tool printed no line of its own for `{QUESTION}` (exit {p.returncode}): {last[:300]}"
    if not is_ready(line):
        return False, line
    if p.returncode != 0:
        return False, f"the tool answered READY with exit {p.returncode}, not 0: {line}"
    return True, line


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="verb", required=True)
    w = sub.add_parser("write", help="scripts/linux-gate.sh's, as its run ends")
    w.add_argument("--results", type=pathlib.Path, required=True, help="the run's results directory")
    w.add_argument("--head", required=True, help="the commit the run cloned and tested")
    w.add_argument("--verdict", required=True, help="the run's verdict line")
    s = sub.add_parser("show", help="the record of the worktree's newest Linux run, and whether a landing reads it "
                                    "as proof (exit 0) or not (exit 1)")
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
    print("linux-gate record: " + (f"no proof for a landing: {why} (`{COMMAND}`)" if why else
                                   "proof for a landing of a tip that head covers"))
    return 1 if why else 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
