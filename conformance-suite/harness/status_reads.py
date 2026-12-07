#!/usr/bin/env python3
"""Whether a portable test goes on past a critical I-O status: the run's own reading (DESIGN-conformance-suite.md section 3.3,
kb/Work PB6883).

    python conformance-suite/harness/status_reads.py --edition 85 --record [--cobol <cobol.exe>] [--jobs N]
                                                                    run every portable test of the edition that declares a file
                                                                    under WiseOwl with the I-O status trace, write wiseowl/status-reads/85.json
    python conformance-suite/harness/status_reads.py --edition 85 --check
                                                                    the record is current for the tests as they stand, and holds no
                                                                    test that continues (what generate.py --check reads)
    python conformance-suite/harness/status_reads.py --edition 85 --survey OUT.json [--cobol <cobol.exe>]
                                                                    the same run over EVERY test the edition accepts, written to
                                                                    OUT.json and not recorded: the sweep that finds what to withdraw or restore

THE RULE. "Certain classes of I-O status values indicate critical error conditions. These are: any that begin with the digit 3
or 4, and any that begin with the digit 9 that the implementor defines as critical. If the value of the I-O status for an
input-output operation indicates such an error condition, the implementor determines what action is taken after the execution
of any applicable USE AFTER STANDARD EXCEPTION procedure" (§1985:IX.1.3.4; §1985:VII.1.3.5, §1985:VIII.1.3.4; Annex C item 43,
§1985:C.2). The later editions say the same of the fatal exception conditions: "The implementor may either continue or terminate
the execution of the run unit" (§2002:9.1.12, §2014:9.1.12, §2023:9.1.13.1). What the run unit does next is no enumerated A.1
value, so a test whose expected output was produced by WiseOwl's determination is not portable.

THE READING. WiseOwl runs the test with `WISEOWL_COBOL_IO_TRACE` naming a file (IoStatusTrace.cs): one line per I-O status a file
connector is told (with whether it is critical and how many USE procedures are executing), per USE procedure's end, per RESUME,
per STOP RUN (or a main program's GOBACK) and the run unit's end. `classify` reads the lines in order. After a critical status
the run unit may do exactly one of these and stay portable:

    use-ends-run   a USE procedure it invoked executes STOP RUN or GOBACK (the stop begins inside a USE procedure): the
                   implementor's action has nothing left to decide;
    resume         a USE procedure executes RESUME, whose transfer of control the standard defines (§2023:14.9.33.4 GR2, GR3).

Anything else is `continues`: the USE procedure returned (fell off its end, EXIT PROGRAM), another I-O statement ran outside a
USE procedure, STOP RUN or the end of the run unit came outside one. A test that sets no critical status is `none`; a run that
never reached the run unit's end is `unrun` and no verdict.

THE RECORD, `wiseowl/status-reads/<edition>.json`: `{"reading": <digest of classify>, "tests": {<id>: {"inputs": <digest of
the test's source, declared files and standard input>, "verdict": ..., "why": ...}}}`, one entry for each portable test accepted at
the edition whose program declares a file (a program with no SELECT sets no I-O status and is not run). The record is a
measurement of the tests as they stand, as the coverage record is (coverage.py): `--check` compares the digests and refuses a
portable test whose verdict is `continues` or `unrun`, a test with no entry, and an entry for no such test, so a new test cannot
enter the portable suite in this shape; `--record` on a built tree rewrites the whole record.
"""
from __future__ import annotations

import argparse
import hashlib
import inspect
import json
import os
import shutil
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from typing import Any, Iterable

HERE = Path(__file__).resolve().parent
SUITE = HERE.parent
REPO = SUITE.parent
sys.path.insert(0, str(HERE))
sys.path.append(str(REPO / "scripts"))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402

DIRECTORY = Path("wiseowl") / "status-reads"
#: The environment variable the runtime reads (src/WiseOwl.Cobol.Runtime/IO/IoStatusTrace.cs, registered in RuntimeConfig).
TRACE_VARIABLE = "WISEOWL_COBOL_IO_TRACE"
TRACE_FILE = "io-trace.txt"
#: The word a program that declares a file holds (`generate.Case.words`): a program with none sets no I-O status.
FILE_WORD = "SELECT"

NONE, USE_ENDS_RUN, RESUME, CONTINUES, UNRUN = "none", "use-ends-run", "resume", "continues", "unrun"
#: The verdicts that keep a test portable.
PORTABLE = (NONE, USE_ENDS_RUN, RESUME)
VERDICTS = PORTABLE + (CONTINUES, UNRUN)

VERDICT = "=== STATUS READS: "


# ── the reading ──────────────────────────────────────────────────────────────────────────────────────────────────────

def parse(trace: str) -> list[tuple[str, ...]]:
    """The trace's events: `status` (file, told status, critical 0|1, depth), `leave` (depth), `resume` (depth), `stop` (depth),
    `end` (depth), each a tuple of its fields."""
    return [tuple(line.split("\t")) for line in trace.splitlines() if line.strip()]


def classify(events: list[tuple[str, ...]]) -> tuple[str, str]:
    """The verdict of one run and, for `continues`, why: see the module's THE READING. The first critical status that the
    run unit goes on past decides; otherwise the last portable outcome seen."""
    verdict = NONE
    critical: str | None = None   # the critical status the run unit is yet to leave behind, as `<status> on <file>`
    for event in events:
        kind = event[0]
        if kind == "status":
            _, file, told, flag, depth = event
            if critical is not None and int(depth) == 0:
                return CONTINUES, f"{critical}, then the run unit does another input-output statement ({told} on {Path(file.replace(chr(92), '/')).name})"
            if flag == "1" and critical is None:
                critical = f"{told} on {Path(file.replace(chr(92), '/')).name}"
        elif critical is None:
            if kind == "end":
                return verdict, ""
        elif kind == "leave":
            if int(event[1]) == 0:
                return CONTINUES, f"{critical}, then the USE procedure returns and the run unit goes on"
        elif kind == "resume":
            critical, verdict = None, RESUME
        elif kind == "stop":
            if int(event[1]) > 0:
                return USE_ENDS_RUN, ""
            return CONTINUES, f"{critical}, then STOP RUN outside any USE procedure"
        elif kind == "end":
            return CONTINUES, f"{critical}, then the run unit ends outside any USE procedure"
    return UNRUN, "the run never reached the run unit's end" + (f" after {critical}" if critical else "")


def reading() -> str:
    """The digest of the reading: the classifier's text, so a change of it makes every record stale."""
    return hashlib.sha256(inspect.getsource(classify).encode()).hexdigest()[:12]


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
    return json.loads(path.read_text(encoding="utf-8")) if path.is_file() else None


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


# ── running ──────────────────────────────────────────────────────────────────────────────────────────────────────────

def observe(run: Any, edition: str, entry: dict[str, Any], keep: bool = False) -> tuple[str, str]:
    """Run one manifest entry at `edition` under the trace; its verdict and why."""
    import run as runner  # noqa: PLC0415  (this directory's)
    work = run.work / edition / entry["id"]
    try:
        source, program = run.stage(entry, work)
        step = run.operation("compile", edition, entry, work, source, program)
        why = run.unjudgeable(step, "the compiler")
        if why:
            return UNRUN, why
        if step.returncode != 0:
            return UNRUN, f"it did not translate (exit {step.returncode}): {runner.first_lines(step.text())}"
        ran = run.operation("run", edition, entry, work, source, program)
        if ran.timed_out or ran.overflowed or ran.error is not None:
            return UNRUN, "the program did not finish: " + ("the hang guard" if ran.timed_out else "its output ran away" if ran.overflowed else str(ran.error))
        trace = work / TRACE_FILE
        if not trace.is_file():
            return UNRUN, "the run wrote no trace (the runtime's WISEOWL_COBOL_IO_TRACE did not reach it)"
        return classify(parse(trace.read_text(encoding="utf-8")))
    finally:
        if not keep:
            shutil.rmtree(work, ignore_errors=True)


def traced_run(root: Path, cobol: str, work: Path, timeout: float) -> Any:
    """The suite runner (run.py) over WiseOwl's adapter, with the trace file in each test's directory."""
    import config  # noqa: PLC0415
    import run as runner  # noqa: PLC0415
    adapter, problems = config.load_adapter(root / "adapters" / "wiseowl.json")
    profile, more = config.load_profile(root / "profiles" / f"{adapter.profile}.json") if adapter else (None, [])
    if adapter is None or profile is None:
        raise SystemExit("; ".join(problems + more))

    class Traced(runner.Run):
        def environment_for(self, entry, directory, values):
            env = super().environment_for(entry, directory, values)
            env[TRACE_VARIABLE] = str(directory / TRACE_FILE)
            return env

    traced = Traced(root=root, adapter=adapter, profile=profile, variables={**adapter.variables, "cobol": cobol}, tests={},
                    work=work, timeout=timeout, keep=False)
    if adapter.compile_server is not None:
        command = tuple(runner.fill(a, {**traced.variables, "python": sys.executable}) for a in adapter.compile_server.command)
        traced.workers = runner.WorkerPool(adapter.compile_server, command, 2)
    return traced


def measure(root: Path, cases: list[Any], edition: str, cobol: str, jobs: int, entries_of: Any) -> dict[str, dict[str, str]]:
    """`{test id -> {inputs, verdict, why}}` for `cases` at `edition`, each run under the trace."""
    with tempfile.TemporaryDirectory(prefix="status-reads-") as scratch:
        traced = traced_run(root, cobol, Path(scratch), 600.0)
        try:
            def one(case: Any) -> tuple[str, dict[str, str]]:
                verdict, why = observe(traced, edition, entries_of(case))
                return case.test_id, {"inputs": case_inputs(root, case), "verdict": verdict, "why": why}
            with ThreadPoolExecutor(max_workers=max(1, jobs)) as pool:
                return dict(pool.map(one, cases))
        finally:
            if traced.workers is not None:
                traced.workers.close()


def write(root: Path, edition: str, tests: dict[str, dict[str, str]]) -> Path:
    path = path_of(root, edition)
    path.parent.mkdir(parents=True, exist_ok=True)
    body = {"reading": reading(), "tests": {t: {k: v for k, v in e.items() if v or k != "why"} for t, e in sorted(tests.items())}}
    path.write_text(json.dumps(body, indent=1) + "\n", encoding="utf-8", newline="\n")
    return path


def main(argv: list[str]) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--edition", required=True, choices=("85", "2002", "2014", "2023"))
    mode = ap.add_mutually_exclusive_group(required=True)
    mode.add_argument("--record", action="store_true")
    mode.add_argument("--check", action="store_true")
    mode.add_argument("--survey", type=Path, metavar="OUT.json")
    ap.add_argument("--cobol", help="the cobol command (default: this tree's Debug build)")
    ap.add_argument("--jobs", type=int, default=max(1, min(8, (os.cpu_count() or 2) // 2)))
    args = ap.parse_args(argv)
    import generate  # noqa: PLC0415  (this directory's; it imports this module for its check)
    inputs, problems = generate.repository_inputs()
    reader = generate.Reader(SUITE, inputs)
    reader.read_tree()
    cases = reader.cases
    if args.check:
        found = check_tree(SUITE, cases, [args.edition])
        for path, message in found:
            print(f"  REFUSED {path}: {message}")
        print(f"{VERDICT}{'RED' if found else 'GREEN'} — {args.edition}: {len(population(cases, args.edition))} test(s) read, {len(found)} refusal(s) ===")
        return 1 if found else 0
    cobol = args.cobol or str(REPO / "src" / "WiseOwl.Cobol.Cli" / "bin" / "Debug" / "net11.0" / "cobol.exe")
    if args.survey:
        chosen = sorted((c for c in cases if c.tree == "cases" and args.edition in c.accept and FILE_WORD in c.words), key=lambda c: c.test_id)
    else:
        chosen = population(cases, args.edition)
    tests = measure(SUITE, chosen, args.edition, cobol, args.jobs, lambda c: generate.entry_for(c, args.edition, inputs))
    counts = {v: sum(1 for t in tests.values() if t["verdict"] == v) for v in VERDICTS}
    if args.survey:
        args.survey.write_text(json.dumps({"edition": args.edition, "tests": {t: {**e, "portable": next(c.portable for c in chosen if c.test_id == t),
                                                                                  "in_suite": next(c.in_suite for c in chosen if c.test_id == t)}
                                                                         for t, e in sorted(tests.items())}}, indent=1) + "\n", encoding="utf-8")
        where = str(args.survey)
    else:
        where = str(write(SUITE, args.edition, tests))
    print(f"{VERDICT}{'SURVEYED' if args.survey else 'RECORDED'} — {args.edition}: {len(tests)} test(s) ({', '.join(f'{v} {n}' for v, n in counts.items())}); written to {where} ===")
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main(sys.argv[1:]))
