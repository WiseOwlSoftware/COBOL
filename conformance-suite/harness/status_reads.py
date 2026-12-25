#!/usr/bin/env python3
"""Run the portable tests under WiseOwl's I-O status trace and record what each does after a critical status (DESIGN-conformance-suite.md
section 3.3, kb/Work PB6883); the reading itself, and the rule's text, are `critical_status.py`'s.

    python conformance-suite/harness/status_reads.py --edition 85 --record [--all] [--cobol <cobol.exe>] [--jobs N]
                                                                    run the portable tests of the edition that declare a file and have
                                                                    no current entry (--all: every one) under WiseOwl with the I-O
                                                                    status trace, write wiseowl/status-reads/85/
    python conformance-suite/harness/status_reads.py --edition 85 --survey OUT.json [--cobol <cobol.exe>]
                                                                    the same run over EVERY test the edition accepts, written to
                                                                    OUT.json and not recorded: the sweep that finds what to withdraw or restore

Each test runs as run.py runs it (its own staged directory, its declared files and standard input, the adapter's environment) with
`WISEOWL_COBOL_IO_TRACE` naming a file of that directory. The record is a measurement like the coverage record: `--record` on a built
tree whenever a portable test that declares a file is added or changed, and `--record --all` when the runtime's I-O changed: an entry is
current by the digests `generate.py --check` compares (the test's inputs and the classifier), which do not name the runtime.
"""
from __future__ import annotations

import argparse
import json
import os
import shutil
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from typing import Any

HERE = Path(__file__).resolve().parent
SUITE = HERE.parent
REPO = SUITE.parent
sys.path.insert(0, str(HERE))
sys.path.append(str(REPO / "scripts"))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402

import critical_status as reads  # noqa: E402  (this directory's: the reading and the record's check)
import config  # noqa: E402  (this directory's: the adapter and profile formats, and the writer of one file per test)
import run as runner  # noqa: E402  (this directory's: the suite runner)

#: The environment variable the runtime reads (src/WiseOwl.Cobol.Runtime/IO/IoStatusTrace.cs, registered in RuntimeConfig).
TRACE_VARIABLE = "WISEOWL_COBOL_IO_TRACE"
TRACE_FILE = "io-trace.txt"
VERDICT = "=== STATUS READS: "


# ── running ──────────────────────────────────────────────────────────────────────────────────────────────────────────

def observe(run: Any, edition: str, entry: dict[str, Any], keep: bool = False) -> tuple[str, str]:
    """Run one manifest entry at `edition` under the trace; its verdict and why."""
    work = run.work / edition / entry["id"]
    try:
        source, program = run.stage(entry, work)
        if (failed := run.units(edition, entry, work)) is not None:   # the units of its `compilations` before its own source (§3.1)
            return reads.UNRUN, failed[1]
        step = run.operation("compile", edition, entry, work, source, program)
        why = run.unjudgeable(step, "the compiler")
        if why:
            return reads.UNRUN, why
        if step.returncode != 0:
            return reads.UNRUN, f"it did not translate (exit {step.returncode}): {runner.first_lines(step.text())}"
        ran = run.operation("run", edition, entry, work, source, program)
        if ran.timed_out or ran.overflowed or ran.filled or ran.error is not None:
            return reads.UNRUN, "the program did not finish: " + (
                "the hang guard" if ran.timed_out else "its output ran away" if ran.overflowed
                else "its files ran away" if ran.filled else str(ran.error))
        trace = work / TRACE_FILE
        try:
            text = trace.read_text(encoding="utf-8")
        except FileNotFoundError:
            return reads.UNRUN, "the run wrote no trace (the runtime's WISEOWL_COBOL_IO_TRACE did not reach it)"
        return reads.verdict_of(reads.parse(text))
    finally:
        if not keep:
            shutil.rmtree(work, ignore_errors=True)


def traced_run(root: Path, cobol: str, work: Path, timeout: float) -> Any:
    """The suite runner (run.py) over WiseOwl's adapter, with the trace file in each test's directory."""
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
                return case.test_id, {"inputs": reads.case_inputs(root, case), "verdict": verdict, "why": why}
            with ThreadPoolExecutor(max_workers=max(1, jobs)) as pool:
                return dict(pool.map(one, cases))
        finally:
            if traced.workers is not None:
                traced.workers.close()


def current(root: Path, cases: list[Any], edition: str) -> dict[str, dict[str, str]]:
    """The entries of `cases` that need no run: made by this reading, of the same inputs, by a run that finished."""
    directory, kept = reads.path_of(root, edition), {}
    for case in cases:
        try:
            entry = json.loads((directory / f"{case.test_id}.json").read_text(encoding="utf-8"))
        except FileNotFoundError:
            continue
        if entry["reading"] == reads.reading(entry["verdict"]) and entry["verdict"] != reads.UNRUN and entry["inputs"] == reads.case_inputs(root, case):
            kept[case.test_id] = {"inputs": entry["inputs"], "verdict": entry["verdict"], "why": entry.get("why", "")}
    return kept


def write(root: Path, edition: str, tests: dict[str, dict[str, str]]) -> Path:
    """Make the edition's record hold exactly `tests`, each entry made by this reading, one file per test."""
    directory = reads.path_of(root, edition)
    config.write_sidecars(directory, {t: reads.entry_of(e["inputs"], reads.reading(e["verdict"]), e["verdict"], e["why"]) for t, e in sorted(tests.items())})
    return directory


def main(argv: list[str]) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--edition", required=True, choices=("85", "2002", "2014", "2023"))
    mode = ap.add_mutually_exclusive_group(required=True)
    mode.add_argument("--record", action="store_true")
    mode.add_argument("--survey", type=Path, metavar="OUT.json")
    ap.add_argument("--all", action="store_true", help="run every test, also those whose entry is current")
    ap.add_argument("--cobol", help="the cobol command (default: the one this tree's last Debug build released)")
    ap.add_argument("--jobs", type=int, default=max(1, min(8, (os.cpu_count() or 2) // 2)))
    args = ap.parse_args(argv)
    import generate  # noqa: PLC0415  (this directory's)
    inputs, problems = generate.repository_inputs()
    reader = generate.Reader(SUITE, inputs)
    reader.read_tree()
    cases = reader.cases
    import toolchain  # noqa: PLC0415  (scripts/)
    cobol = args.cobol or str(toolchain.compiler())
    if shutil.which(cobol) is None:   # every test would read `unrun`, a record of nothing measured
        ap.error(f"no compiler at {cobol}: build the tree's Debug configuration or name one with --cobol")
    if args.survey:
        chosen = sorted((c for c in cases if c.tree == "cases" and args.edition in c.accept and reads.FILE_WORD in c.words), key=lambda c: c.test_id)
    else:
        chosen = reads.population(cases, args.edition)
    kept = {} if args.all or args.survey else current(SUITE, chosen, args.edition)
    chosen_now = [c for c in chosen if c.test_id not in kept]
    tests = kept | measure(SUITE, chosen_now, args.edition, cobol, args.jobs, lambda c: generate.entry_for(c, args.edition, inputs))
    counts = {v: sum(1 for t in tests.values() if t["verdict"] == v) for v in reads.VERDICTS}
    if args.survey:
        args.survey.write_text(json.dumps({"edition": args.edition, "tests": {t: {**e, "portable": next(c.portable for c in chosen if c.test_id == t),
                                                                                  "in_suite": next(c.in_suite for c in chosen if c.test_id == t)}
                                                                         for t, e in sorted(tests.items())}}, indent=1) + "\n", encoding="utf-8", newline="\n")
        where = str(args.survey)
    else:
        where = str(write(SUITE, args.edition, tests))
    print(f"{VERDICT}{'SURVEYED' if args.survey else 'RECORDED'} — {args.edition}: {len(tests)} test(s), {len(chosen_now)} run ({', '.join(f'{v} {n}' for v, n in counts.items())}); written to {where} ===")
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main(sys.argv[1:]))
