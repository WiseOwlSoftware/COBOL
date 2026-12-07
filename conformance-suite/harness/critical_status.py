#!/usr/bin/env python3
"""Whether a portable test goes on past a critical I-O status, read from the run's trace (DESIGN-conformance-suite.md section 3.3,
kb/Work PB6883). The reading and the record's check; `status_reads.py` runs the tests and writes the record.

THE RULE. "Certain classes of I-O status values indicate critical error conditions. These are: any that begin with the digit 3
or 4, and any that begin with the digit 9 that the implementor defines as critical. If the value of the I-O status for an
input-output operation indicates such an error condition, the implementor determines what action is taken after the execution
of any applicable USE AFTER STANDARD EXCEPTION procedure" (§1985:IX.1.3.4; §1985:VII.1.3.5, §1985:VIII.1.3.4; Annex C item 43,
§1985:C.2). The later editions say the same of the fatal exception conditions: "The implementor may either continue or terminate
the execution of the run unit" (§2002:9.1.12, §2014:9.1.12, §2023:9.1.13.1). What the run unit does next is no enumerated A.1
value, so a test whose expected output was produced by WiseOwl's determination is not portable.

THE READING. WiseOwl runs the test with `WISEOWL_COBOL_IO_TRACE` naming a file (IoStatusTrace.cs): one line per I-O status a file
connector is told (with whether it is critical and how many declaratives are executing), per USE procedure the generated I-O hook
selects for a file's status (`use`, naming the file), per declarative's start (`enter`) and end (`leave`), per RESUME, per STOP RUN
(or a main program's GOBACK) and the run unit's end. `classify` reads the lines in order. A critical status arises at a depth d
(the declaratives executing when it is told) and is left to the implementor unless a USE procedure that APPLIES TO IT takes it:
the next events must be that file's `use` at d and the procedure's `enter` at d + 1 (a later declarative, an EC-SIZE one or
another file's, is not the procedure the status invoked; kb/Work PB6883 review R1-1). Then the run unit stays portable only by
one of these, inside that procedure or one it chains into, at a depth of at least d + 1:

    use-ends-run   it executes STOP RUN or GOBACK (the stop begins inside it): the implementor's action has nothing left to
                   decide;
    resume         the procedure executes RESUME, whose transfer of control the standard defines (§2023:14.9.33.4 GR2, GR3).

Anything else is `continues`: no USE procedure applies (the status is followed by anything but its file's `use`), the procedure
selected is not executed, it returns (falls off its end, EXIT PROGRAM: a `leave` to d or less), another I-O statement runs at d
or less, STOP RUN begins or the run unit ends outside it. A critical status inside a USE procedure is an obligation of its own,
judged the same way at its own depth. A test that sets no critical status is `none`; a run that never reached the run unit's end
is `unrun` and no verdict.

THE RECORD, `wiseowl/status-reads/<edition>.json`: `{"reading": <digest of classify>, "tests": {<id>: {"inputs": <digest of
the test's source, declared files and standard input>, "verdict": ..., "why": ...}}}`, one entry for each portable test accepted at
the edition whose program declares a file (a program with no SELECT sets no I-O status and is not run). The record is a
measurement of the tests as they stand, as the coverage record is (coverage.py): `check_tree`, which `generate.py --check` runs,
compares the digests and refuses a portable test whose verdict is `continues` or `unrun`, a test with no entry, and an entry for no
such test, so a new test cannot enter the portable suite in this shape; `status_reads.py --record` on a built tree rewrites the
whole record.
"""
from __future__ import annotations

import hashlib
import inspect
import json
from pathlib import Path
from typing import Any, Iterable

DIRECTORY = Path("wiseowl") / "status-reads"
#: The word a program that declares a file holds (`generate.Case.words`): a program with none sets no I-O status.
FILE_WORD = "SELECT"

NONE, USE_ENDS_RUN, RESUME, CONTINUES, UNRUN = "none", "use-ends-run", "resume", "continues", "unrun"
#: The verdicts that keep a test portable.
PORTABLE = (NONE, USE_ENDS_RUN, RESUME)
VERDICTS = PORTABLE + (CONTINUES, UNRUN)


# ── the reading ──────────────────────────────────────────────────────────────────────────────────────────────────────

def parse(trace: str) -> list[tuple[str, ...]]:
    """The trace's events: `status` (file, told status, critical 0|1, depth), `use` (file, depth), `enter` (depth), `leave`
    (depth), `resume` (depth), `stop` (depth), `end` (depth), each a tuple of its fields."""
    return [tuple(line.split("\t")) for line in trace.splitlines() if line.strip()]


def classify(events: list[tuple[str, ...]]) -> tuple[str, str]:
    """The verdict of one run and, for `continues`, why: see the module's THE READING. The first critical status that the
    run unit goes on past decides; otherwise the last portable outcome seen. `pending` holds the critical statuses not yet
    taken care of, innermost last: [what, file, depth, state], the state `use` (its file's USE procedure is yet to be
    selected), `enter` (selected, yet to start) or `in` (executing at depth + 1)."""
    verdict = NONE
    pending: list[list[Any]] = []
    for event in events:
        kind = event[0]
        top = pending[-1] if pending else None
        if top is not None and top[3] == "use":
            if kind == "use" and event[1] == top[1] and int(event[2]) == top[2]:
                top[3] = "enter"
                continue
            return CONTINUES, f"{top[0]}, and no USE procedure applies to it"
        if top is not None and top[3] == "enter":
            if kind == "enter" and int(event[1]) == top[2] + 1:
                top[3] = "in"
                continue
            if kind == "use" and event[1] == top[1] and int(event[2]) == top[2]:
                continue   # the next tier selects (the EC-I-O tier, the outward GLOBAL walk) when the first ran nothing
            return CONTINUES, f"{top[0]}, and the USE procedure selected for it is not executed"
        if kind == "status":
            _, file, told, flag, depth = event
            if top is not None and int(depth) <= top[2]:
                return CONTINUES, f"{top[0]}, then the run unit does another input-output statement ({told} on {_name(file)})"
            if flag == "1":
                pending.append([f"{told} on {_name(file)}", file, int(depth), "use"])
        elif top is None:
            if kind == "end":
                return verdict, ""
        elif kind == "leave":
            if int(event[1]) <= top[2]:
                return CONTINUES, f"{top[0]}, then the USE procedure returns and the run unit goes on"
        elif kind == "resume":
            if int(event[1]) == top[2] + 1:
                pending.pop()
                verdict = RESUME
        elif kind == "stop":
            if int(event[1]) > top[2]:
                return USE_ENDS_RUN, ""
            return CONTINUES, f"{top[0]}, then STOP RUN outside the USE procedure"
        elif kind == "end":
            return CONTINUES, f"{top[0]}, then the run unit ends outside a STOP RUN of the USE procedure"
    top = pending[-1] if pending else None
    return UNRUN, "the run never reached the run unit's end" + (f" after {top[0]}" if top else "")


def _name(file: str) -> str:
    return Path(file.replace(chr(92), "/")).name


def reading() -> str:
    """The digest of the reading: the classifier's text and its helper's, so a change of either makes every record stale."""
    return hashlib.sha256((inspect.getsource(classify) + inspect.getsource(_name)).encode()).hexdigest()[:12]


def inputs_of(root: Path, source: Path, files: Iterable[Path], stdin: Path | None) -> str:
    """The digest of what a run is a measurement of: the test's source, its declared files by name and its standard input."""
    h = hashlib.sha256()
    for name, path in [("source", source)] + [(f"file:{f.name}", f) for f in sorted(files)] + ([("stdin", stdin)] if stdin else []):
        h.update(name.encode() + b"\0" + (root / path).read_bytes() + b"\0")
    return h.hexdigest()[:12]


# ── what the record holds ────────────────────────────────────────────────────────────────────────────────────────────

def population(cases: Iterable[Any], edition: str) -> list[Any]:
    """The portable tests accepted at `edition` whose program declares a file, by id (`generate.Case`: in_suite, accept, words)."""
    return sorted((c for c in cases if c.in_suite and edition in c.accept and FILE_WORD in c.words), key=lambda c: c.test_id)


def path_of(root: Path, edition: str) -> Path:
    return root / DIRECTORY / f"{edition}.json"


def case_inputs(root: Path, case: Any) -> str:
    folder = case.path.parent
    return inputs_of(root, case.path, [folder / f for f in case.files], folder / case.stdin if case.stdin else None)


def load(path: Path) -> dict[str, Any] | None:
    try:
        return json.loads(path.read_text(encoding="utf-8"))
    except FileNotFoundError:
        return None


def check_tree(root: Path, cases: list[Any], editions: Iterable[str]) -> list[tuple[str, str]]:
    """Every problem of the records under `root`, as `(path, message)`: a portable test with no current entry, one whose
    verdict says the run unit goes on past a critical status (or never reached its end), and an entry for no such test."""
    out: list[tuple[str, str]] = []
    current = reading()
    for edition in editions:
        pop = population(cases, edition)
        record = load(path_of(root, edition))
        rel = (DIRECTORY / f"{edition}.json").as_posix()
        how = f"python conformance-suite/harness/status_reads.py --edition {edition} --record"
        if record is None:
            out += [(c.path.as_posix(), f"no status reading of the {edition} suite ({rel}): run `{how}` on a built tree") for c in pop[:1]]
            continue
        if record.get("reading") != current:
            out.append((rel, f"the record was made by another reading of the trace; run `{how}`"))
            continue
        entries = record.get("tests", {})
        for case in pop:
            entry = entries.get(case.test_id)
            if entry is None or entry.get("inputs") != case_inputs(root, case):
                out.append((case.path.as_posix(), f"{case.test_id} has no current status reading at {edition} ({rel}); run `{how}`"))
            elif entry["verdict"] == CONTINUES:
                out.append((case.path.as_posix(), f"portable test goes on past a critical I-O status at {edition}: {entry.get('why', '')}. "
                            f"What the run unit does next is the implementor's (§1985:IX.1.3.4, §1985:C.2 item 43; "
                            f"§2002:9.1.12, §2014:9.1.12, §2023:9.1.13.1): a USE procedure that ends the run unit makes the test "
                            f"portable, otherwise mark it `portable: unverified` (§3.3)"))
            elif entry["verdict"] not in PORTABLE:
                out.append((case.path.as_posix(), f"{case.test_id} at {edition}: its run has no verdict ({entry.get('why', '')}); run `{how}`"))
        ids = {c.test_id for c in pop}
        out += [(rel, f"{edition} {t}: an entry for a test that is not a portable test of the suite that declares a file")
                for t in sorted(set(entries) - ids)]
    return out
