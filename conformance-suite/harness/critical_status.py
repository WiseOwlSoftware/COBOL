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
connector is told (with whether it is critical and how many declaratives are executing), per declarative's start (`enter`, naming
the file whose I-O status selected it: the generated hook invokes the procedure inside `CobolFile.UseSelected`'s scope, so a
procedure it declines to run, already active by §2023:14.9.49.4 GR2, names nothing) and end (`leave`), per RESUME, per STOP RUN (or a
main program's GOBACK) and the run unit's end. `classify` reads the lines in order. A critical status arises at a depth d (the
declaratives executing when it is told) and is left to the implementor unless a USE procedure that APPLIES TO IT takes it: the
next event must be the start, at d + 1, of a declarative its own file's status selected (a later declarative, an EC-SIZE one or
another file's, is not the procedure the status invoked; kb/Work PB6883 review R1-1, R2-1). Then the run unit stays portable only by
one of these, inside that procedure or one it chains into, at a depth of at least d + 1:

    use-ends-run   it executes STOP RUN or GOBACK (the stop begins inside it): the implementor's action has nothing left to
                   decide;
    resume         the procedure executes RESUME, whose transfer of control the standard defines (§2023:14.9.33.4 GR2, GR3).

`classify` calls anything else `continues`: no USE procedure applies (the status is followed by anything but its file's `use`), the procedure
selected is not executed, it returns (falls off its end, EXIT PROGRAM: a `leave` to d or less), another I-O statement runs at d
or less, STOP RUN begins or the run unit ends outside it. A critical status inside a USE procedure is an obligation of its own,
judged the same way at its own depth. The status '9B' opens none: WiseOwl tells it when an exception condition raised while an operand
of the statement was evaluated ended the statement before it began (§2023:9.1.13.11 GR1; docs/CONFORMANCE.md D-IO-EVALUATED-CONDITION),
so what the run unit does next is that condition's rules', not an implementor's action after an I-O status. A test that sets no critical status is `none`; a run that never reached the run unit's end
is `unrun` and no verdict.

THE STOP THAT COMES NEXT. A run `classify` calls `continues` is `stop-next` when the event that follows the critical status is a
STOP RUN's (`stops_next`): no USE procedure was selected, nothing was displayed (`display`) and no input-output statement was
executed, so the output is the same whether the implementor ends the run unit or goes on to the STOP RUN. What the operating
system is told and the content of a file left open may differ, so a test that expects either (`termination`, an `output-file`)
is refused with that verdict.

THE RECORD, `wiseowl/status-reads/<edition>/<test id>.json`, one file per test (config.py, ONE FILE PER TEST): `{"inputs":
<digest of the test's source without its `requires` line, declared files and standard input>, "reading": <digest of what gave the verdict>, "verdict": ..., "why": ...}`
(`entry_of`), one for each portable test accepted at the edition whose program declares a file (a program with no SELECT sets no
I-O status and is not run). Each entry names the reading it was made by, so an entry measured under another reading of the trace
is stale wherever it came from. The record is a measurement of the tests as they stand, as the coverage record is (coverage.py):
`check_tree`, which `generate.py --check` runs, compares the digests and refuses a portable test whose verdict is `continues` or
`unrun`, a test with no entry, and an entry for no such test, so a new test cannot enter the portable suite in this shape;
`status_reads.py --record` on a built tree rewrites the edition's whole record.
"""
from __future__ import annotations

import hashlib
import inspect
import re
import sys
from pathlib import Path
from typing import Any, Iterable

sys.path.insert(0, str(Path(__file__).resolve().parent))
import config  # noqa: E402  (this directory's: the one reader of a record of one file per test)

DIRECTORY = Path("wiseowl") / "status-reads"
#: An entry's fields: `why` only when it says something.
ENTRY_FIELDS = ("inputs", "reading", "verdict", "why")
#: The word a program that declares a file holds (`generate.Case.words`): a program with none sets no I-O status.
FILE_WORD = "SELECT"

NONE, USE_ENDS_RUN, RESUME, STOP_NEXT, CONTINUES, UNRUN = "none", "use-ends-run", "resume", "stop-next", "continues", "unrun"
#: The verdicts that keep a test portable.
PORTABLE = (NONE, USE_ENDS_RUN, RESUME, STOP_NEXT)
VERDICTS = PORTABLE + (CONTINUES, UNRUN)


# ── the reading ──────────────────────────────────────────────────────────────────────────────────────────────────────

def parse(trace: str) -> list[tuple[str, ...]]:
    """The trace's events: `status` (file, told status, critical 0|1, depth), `enter` (depth, the file whose status selected
    the declarative or `-`), `leave` (depth), `resume` (depth), `display` (the standard output was written), `stop` (depth),
    `end` (depth), each a tuple of its fields."""
    return [tuple(line.split("\t")) for line in trace.splitlines() if line.strip()]


def classify(events: list[tuple[str, ...]]) -> tuple[str, str]:
    """The verdict of one run and, for `continues`, why: see the module's THE READING. The first critical status that the
    run unit goes on past decides; otherwise the last portable outcome seen. `pending` holds the critical statuses not yet
    taken care of, innermost last: [what, file, depth, state], the state `enter` (its file's USE procedure is yet to start)
    or `in` (executing at depth + 1)."""
    verdict = NONE
    pending: list[list[Any]] = []
    for event in events:
        kind = event[0]
        top = pending[-1] if pending else None
        if top is not None and top[3] == "enter":
            if kind == "enter" and int(event[1]) == top[2] + 1 and event[2] == top[1]:
                top[3] = "in"
                continue
            return CONTINUES, f"{top[0]}, and no USE procedure that applies to it is executed"
        if kind == "status":
            _, file, told, flag, depth = event
            if top is not None and int(depth) <= top[2]:
                return CONTINUES, f"{top[0]}, then the run unit does another input-output statement ({told} on {_name(file)})"
            # '9B' is told for an operand's exception condition, whose own rules say what the run unit does next.
            if flag == "1" and told != "9B":
                pending.append([f"{told} on {_name(file)}", file, int(depth), "enter"])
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


def stops_next(events: list[tuple[str, ...]]) -> bool:
    """Of a run `classify` calls `continues`: is the event after the critical status it goes on past a STOP RUN's? Up to that
    status `classify` finds nothing wrong, so it only misses the run unit's end."""
    return any(event[0] == "status" and after[0] == "stop" and classify(events[:i + 1])[0] == UNRUN
               and "after" in classify(events[:i + 1])[1] for i, (event, after) in enumerate(zip(events, events[1:])))


def verdict_of(events: list[tuple[str, ...]]) -> tuple[str, str]:
    """The verdict of one run and, for `continues`, why: the module's THE READING and THE STOP THAT COMES NEXT."""
    verdict, why = classify(events)
    return (STOP_NEXT, "") if verdict == CONTINUES and stops_next(events) else (verdict, why)


def _name(file: str) -> str:
    return Path(file.replace(chr(92), "/")).name


def reading(verdict: str = NONE) -> str:
    """The digest of what gives `verdict`: the text of the classifier and its helper, so a change of either makes every record
    stale, and with them that of `stops_next` for the one verdict it gives."""
    gives = [classify, _name] + ([stops_next] if verdict == STOP_NEXT else [])
    return hashlib.sha256("".join(map(inspect.getsource, gives)).encode()).hexdigest()[:12]


#: The header's `requires` line: the claims a compiler needs before the test judges it, a comment no run depends on.
_CLAIMS = re.compile(rb"(?m)^(?:      )?\*> requires: \[[^\]\n]*\][ \t]*\r?\n")


def inputs_of(root: Path, source: Path, files: Iterable[Path], stdin: Path | None) -> str:
    """The digest of what a run is a measurement of: the test's source without its header's `requires` line, its declared files
    by name and its standard input."""
    h = hashlib.sha256()
    h.update(b"source\0" + _CLAIMS.sub(b"", (root / source).read_bytes(), count=1) + b"\0")
    for name, path in [(f"file:{f.name}", f) for f in sorted(files)] + ([("stdin", stdin)] if stdin else []):
        h.update(name.encode() + b"\0" + (root / path).read_bytes() + b"\0")
    return h.hexdigest()[:12]


# ── what the record holds ────────────────────────────────────────────────────────────────────────────────────────────

def population(cases: Iterable[Any], edition: str) -> list[Any]:
    """The portable tests accepted at `edition` whose program declares a file, by id (`generate.Case`: in_suite, accept, words)."""
    return sorted((c for c in cases if c.in_suite and edition in c.accept and FILE_WORD in c.words), key=lambda c: c.test_id)


def path_of(root: Path, edition: str) -> Path:
    return root / DIRECTORY / edition


def entry_of(inputs: str, made_by: str, verdict: str, why: str = "") -> dict[str, str]:
    """One test's file: what its run measured (`inputs_of`), the reading that made it (`reading`), its verdict and why."""
    return {"inputs": inputs, "reading": made_by, "verdict": verdict, **({"why": why} if why else {})}


def case_inputs(root: Path, case: Any) -> str:
    folder = case.path.parent
    return inputs_of(root, case.path, [folder / f for f in case.files], folder / case.stdin if case.stdin else None)


def check_tree(root: Path, cases: list[Any], editions: Iterable[str]) -> list[tuple[str, str]]:
    """Every problem of the records under `root`, as `(path, message)`: a file of the wrong shape, a portable test with no
    current entry, an edition's entries made by another reading, one whose verdict says the run unit goes on past a critical
    status (or never reached its end), and an entry for no such test."""
    records, out = config.load_editions(root / DIRECTORY, root)
    records = records or {}
    for edition in editions:
        pop = population(cases, edition)
        rel = (DIRECTORY / edition).as_posix()
        how = f"python conformance-suite/harness/status_reads.py --edition {edition} --record"
        entries = records.get(edition)
        if entries is None:
            out += [(c.path.as_posix(), f"no status reading of the {edition} suite ({rel}/): run `{how}` on a built tree") for c in pop[:1]]
            continue
        malformed = sorted(t for t, e in entries.items() if not (
            isinstance(e, dict) and set(ENTRY_FIELDS[:3]) <= set(e) <= set(ENTRY_FIELDS) and all(isinstance(v, str) for v in e.values())))
        out += [(f"{rel}/{config.sidecar_name(t)}", f"an entry is {{{', '.join(ENTRY_FIELDS[:3])}[, why]}}, each a text") for t in malformed]
        entries = {t: e for t, e in entries.items() if t not in malformed}
        if other := sorted(t for t, e in entries.items() if e["reading"] != reading(e["verdict"])):
            out.append((rel, f"{len(other)} entr{'y was' if len(other) == 1 else 'ies were'} made by another reading of the trace "
                             f"({', '.join(other[:5])}{', ...' if len(other) > 5 else ''}); run `{how}`"))
            continue
        for case in pop:
            entry = entries.get(case.test_id)
            if entry is None or entry["inputs"] != case_inputs(root, case):
                out.append((case.path.as_posix(), f"{case.test_id} has no current status reading at {edition} ({rel}/); run `{how}`"))
            elif entry["verdict"] == CONTINUES:
                out.append((case.path.as_posix(), f"portable test goes on past a critical I-O status at {edition}: {entry.get('why', '')}. "
                            f"What the run unit does next is the implementor's (§1985:IX.1.3.4, §1985:C.2 item 43; "
                            f"§2002:9.1.12, §2014:9.1.12, §2023:9.1.13.1): a USE procedure that ends the run unit makes the test "
                            f"portable, otherwise mark it `portable: unverified` (§3.3)"))
            elif entry["verdict"] == STOP_NEXT and (case.termination is not None or case.output_file is not None):
                out.append((case.path.as_posix(), f"{case.test_id} at {edition}: STOP RUN follows a critical I-O status that no USE "
                            f"procedure takes, and the test expects its `{'termination' if case.termination else 'output-file'}`, which "
                            f"the implementor's action may change (§3.3): mark it `portable: unverified`"))
            elif entry["verdict"] not in PORTABLE:
                out.append((case.path.as_posix(), f"{case.test_id} at {edition}: its run has no verdict ({entry.get('why', '')}); run `{how}`"))
        ids = {c.test_id for c in pop}
        out += [(f"{rel}/{config.sidecar_name(t)}", f"{edition} {t}: an entry for a test that is not a portable test of the suite "
                                                    f"that declares a file")
                for t in sorted(set(entries) - ids)]
    return out
