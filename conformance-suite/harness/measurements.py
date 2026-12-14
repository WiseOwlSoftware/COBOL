#!/usr/bin/env python3
"""A second compiler's verdicts over every test of an edition's catalog rows: the status line's last measured term
(DESIGN-conformance-suite.md §5, §8 Stage 0, kb/Work PB6054).

    python conformance-suite/harness/measurements.py record --compiler gnucobol --edition 85 RESULTS.json [RESULTS.json ...]

`conformance-suite/measurements/<compiler>/` holds, per edition, the verdict of every test that edition's catalog rows
name and the test accepts there (the POPULATION, `population()`), recorded from `run.py --compiler <c>` results
(`results.json`: a whole run is the usual input, `select` takes the population's results out of it), and for every FAIL
and NO VERDICT its BUCKET and CAUSE, one file per test (config.py, ONE FILE PER TEST):

    <edition>/<test id>.json   {"verdict": PASS | FAIL | NOT APPLICABLE | NO VERDICT, "bucket", "cause"[, "citation"]}
                               (run.py's vocabulary, config.VERDICTS; the bucket and cause of a FAIL or NO VERDICT only)
    record.json                {"version": the compiler's version line, "complete": the editions whose record is complete}

A bucket is the mechanical key of the failure: for a compile failure the first diagnostic, its quoted names and numbers
normalised; for an output difference the test's clause folder; for a crash or a hang the kind. The CAUSE is the
adjudication Stage 2 makes, one of `gnucobol-nonconformance` (with the 1985 or 1989 citation that shows it), `non-portable-test`
or `wiseowl-expectation-defect`; a bucket nobody has adjudicated is `unclassified`, and the status line counts it.

This is not `baselines/<compiler>/`: a baseline names only tests the edition's SUITE holds (a cleared test,
`config.check_tree`), and the measurement covers the tests Stage 2 has yet to clear. `record` also writes the cleared
tests' verdicts into the baseline, so the regression net starts from them. `check_tree` is the generator's refusal of a
measurement's shape: a verdict outside the vocabulary, a failure with no bucket, a cause outside the three, an edition with
no population. A record naming a test of no population (`stale_records`) and a test of a complete edition with no verdict
(`unrecorded_verdicts`) are reported instead: the tree is RED but the suites are written, so `run.py` can measure them.
"""
from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path
from typing import Any, Iterable

HERE = Path(__file__).resolve().parent
SUITE = HERE.parent
sys.path.insert(0, str(HERE))
sys.path.append(str(Path(__file__).resolve().parents[2] / "scripts"))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402

import config  # noqa: E402  (this directory's: the verdict vocabulary and the baseline's writer)

VERDICT = "=== MEASUREMENTS: "
DIRECTORY = "measurements"
FAILED = ("FAIL", "NO VERDICT")
UNCLASSIFIED = "unclassified"
CAUSES = (UNCLASSIFIED, "gnucobol-nonconformance", "non-portable-test", "wiseowl-expectation-defect")
#: The one file of a measurement that is no test's entry: the version line of the compiler measured, and the editions whose
#: record is complete. `record` writes it only when either changes, so a slice that records a test leaves it as it is.
HEADER = "record.json"
#: An edition named in `complete` is the edition's claim, written by `record` the first time the record covers the whole
#: population: from then on a test of that population with no recorded verdict leaves the tree RED (`unrecorded_verdicts`,
#: reported like a stale record, so the suites are still written for `run.py` to measure it), and no test lands
#: unmeasured. `record` keeps it; it is never written by hand.
COMPLETE = "complete"
HEADER_FIELDS = frozenset({"version", COMPLETE})
#: A failure's fields, in the order an entry spells them after its verdict.
FAILURE_FIELDS = ("bucket", "cause", "citation")
#: edition spelling -> the citation of that edition's own text a `gnucobol-nonconformance` carries (each edition stands on
#: its own text): at 85 the 1985 standard or its 1989 amendment (the intrinsic function module, whose rows are rows of the 85
#: catalog), at 2002 `§2002:`; checked with `python scripts/spec/cite.py --edition <year> --check` before it is recorded.
CITATIONS = {"85": re.compile(r"^§(?:1985|1989):\S"), "2002": re.compile(r"^§2002:\S")}


def path_of(root: Path, compiler: str) -> Path:
    return root / DIRECTORY / compiler


def entry_of(verdict: str, failure: dict[str, str] | None) -> dict[str, str]:
    """One test's file: its verdict and, for a failure, its bucket, cause and citation (FAILURE_FIELDS)."""
    return {"verdict": verdict, **{k: (failure or {})[k] for k in FAILURE_FIELDS if k in (failure or {})}}


def population(cases: Iterable[Any], edition: str, rows: set[str]) -> list[str]:
    """The ids of the tests of `cases/` that accept `edition` and whose header names a row of that edition's catalog
    (`rows`, its rule ids: at 85 the 1985 text's `1985-...` rows and its 1989 amendment's `1989-...` rows), sorted."""
    return sorted(c.test_id for c in cases
                  if c.tree == "cases" and edition in c.accept and any(r in rows for r in c.rules))


def populations(cases: Iterable[Any], schema: Any) -> dict[str, set[str]]:
    """edition spelling -> its population, for every held edition older than the newest (whose catalog is its own); an
    edition's rows are its catalog's rules (`Edition.rules`), the rows its inventory holds."""
    cases = list(cases)
    return {ed.spelling: set(population(cases, ed.spelling, {r["id"] for r in ed.rules()}))
            for ed in schema.all_editions if ed.held and not ed.newest}


# ── the bucket ───────────────────────────────────────────────────────────────────────────────────────────────────────

# A diagnostic is found by its structure, never by the characters of its file name: the message is what follows the first
# `:<line>[:<column>]: error: ` or `...: warning: `, and whatever precedes that location is the name. cobc 3.2.0 prints a
# garbled source name for an unclosed pseudo-text at end of file (bytes that vary run to run and may hold whitespace such as
# U+001F or a colon), and a bucket must not hold them. A diagnostic with no such tag loses a leading `name:<line>: ` and
# a bare tag (`_UNTAGGED`).
_DIAGNOSTIC = re.compile(r":\d+(?::\d+)?: (?:error|warning): ")
_UNTAGGED = re.compile(r"^(?:\S+?:\d+: )?(?:(?:error|warning): )?")
_NOISE = re.compile(r"_FORTIFY_SOURCE|<command-line>|In file included|in paragraph|note: ")


def bucket_of(result: dict[str, Any]) -> str:
    """The mechanical bucket of one failing result of `run.py` (the module docstring); raises on a verdict that has none."""
    reason, verdict = result.get("reason", ""), result["verdict"]
    if verdict == "NO VERDICT":
        if "hang guard" in reason:
            return "hang: the program exceeded the hang guard"
        if "crashed" in reason:
            return "abend: the compiler crashed"
        if "a runaway" in reason:
            return "runaway: the program wrote past the harness's output limit"
        raise ValueError(f"{result['id']}: a NO VERDICT of no known kind: {reason!r}")
    if verdict != "FAIL":
        raise ValueError(f"{result['id']}: {verdict} has no bucket")
    if reason.startswith("it did not translate"):
        diagnostics = [d.strip() for d in reason.split("): ", 1)[1].split(" | ") if d.strip()]
        # The first diagnostic of the compile: a driver's own note (a redefined macro, a source file name line) is not it.
        first = next((d for d in diagnostics if re.search(r"\b(?:error|warning): ", d) and not _NOISE.search(d)), diagnostics[0])
        tagged = _DIAGNOSTIC.search(first)
        message = first[tagged.end():] if tagged else _UNTAGGED.sub("", first, count=1)
        message = re.sub(r"'[^']*'|‘[^’]*’", "'N'", message)
        return "compile: " + re.sub(r"\d+", "#", message)
    if reason.startswith(("the output differs", "the output file")):
        return f"output: {result['clause']}"
    raise ValueError(f"{result['id']}: a FAIL of no known kind: {reason!r}")


def record_results(results: Iterable[dict[str, Any]], previous: dict[str, Any] | None) -> dict[str, Any]:
    """The `{verdicts, failures}` of one edition from run.py's `tests` entries; an adjudicated cause of an earlier
    record is kept for a test whose bucket is the same."""
    verdicts: dict[str, str] = {}
    failures: dict[str, dict[str, str]] = {}
    old = (previous or {}).get("failures", {})
    for r in results:
        verdicts[r["id"]] = r["verdict"]
        if r["verdict"] in FAILED:
            bucket = bucket_of(r)
            kept = old.get(r["id"])
            failures[r["id"]] = dict(kept) if kept and kept["bucket"] == bucket else {"bucket": bucket, "cause": UNCLASSIFIED}
    return {"verdicts": dict(sorted(verdicts.items())), "failures": dict(sorted(failures.items()))}


# ── reading and checking ─────────────────────────────────────────────────────────────────────────────────────────────

def load(root: Path, compiler: str) -> tuple[dict[str, Any] | None, list[tuple[str, str]]]:
    """`compiler`'s measurement under the suite `root` as `{"version": ..., "editions": {edition: {"verdicts": {test:
    verdict}, "failures": {test: {bucket, cause[, citation]}}[, "complete": True]}}}`, and its problems, each `(its path
    relative to root, what is wrong)`; a missing measurement is none (None) and no problem."""
    directory = path_of(root, compiler)
    record, problems = config.load_editions(directory, root, HEADER)
    if record is None:
        return None, problems
    rel = f"{DIRECTORY}/{compiler}"
    header: Any = None
    try:
        header = json.loads((directory / HEADER).read_text(encoding="utf-8"))
    except FileNotFoundError:
        pass
    except ValueError as e:
        problems.append((f"{rel}/{HEADER}", f"is not JSON: {e}"))
    if not (isinstance(header, dict) and set(header) == HEADER_FIELDS and isinstance(header["version"], str)
            and isinstance(header[COMPLETE], list) and all(isinstance(e, str) for e in header[COMPLETE])):
        problems.append((f"{rel}/{HEADER}", f"the record's header holds version, the compiler's version line, and "
                                            f"{COMPLETE}, the list of the editions whose record is complete"))
        header = {"version": "", COMPLETE: []}
    problems += [(f"{rel}/{HEADER}", f"{COMPLETE} names {e}, of which the record holds no test")
                 for e in header[COMPLETE] if e not in record]
    editions: dict[str, Any] = {}
    for edition, entries in record.items():
        verdicts: dict[str, str] = {}
        failures: dict[str, dict[str, str]] = {}
        for t, entry in entries.items():
            where = f"{rel}/{edition}/{config.sidecar_name(t)}"
            if not isinstance(entry, dict) or "verdict" not in entry or set(entry) - {"verdict", *FAILURE_FIELDS}:
                problems.append((where, "an entry holds its verdict and, for a FAIL or NO VERDICT, its bucket, cause and, "
                                        "for a conformance defect, citation"))
                continue
            verdicts[t] = v = entry["verdict"]
            failure = {k: entry[k] for k in FAILURE_FIELDS if k in entry}
            if v not in config.VERDICTS:
                problems.append((where, f"{v!r} is not one of {', '.join(config.VERDICTS)}"))
                continue
            if v not in FAILED:
                if failure:
                    problems.append((where, "a bucket for a test that did not FAIL"))
                continue
            if not {"bucket", "cause"} <= set(failure):
                problems.append((where, f"a {v} with no bucket and cause"))
                continue
            failures[t] = failure
            if failure["cause"] not in CAUSES:
                problems.append((where, f"cause {failure['cause']!r} is not one of {', '.join(CAUSES)}"))
            elif (failure["cause"] == "gnucobol-nonconformance") != ("citation" in failure):
                problems.append((where, "a citation goes with the cause gnucobol-nonconformance, and only with it"))
            elif "citation" in failure and not (edition in CITATIONS and CITATIONS[edition].match(failure["citation"])):
                problems.append((where, f"the citation names no clause of the {edition} text "
                                        f"({'§1985:... or §1989:...' if edition == '85' else f'§{edition}:...'})"))
        editions[edition] = {"verdicts": verdicts, "failures": failures,
                             **({COMPLETE: True} if edition in header[COMPLETE] else {})}
    return (None if problems else {"version": header["version"], "editions": editions}), problems


def write(root: Path, compiler: str, version: str, editions: dict[str, Any]) -> None:
    """Make `compiler`'s measurement under the suite `root` hold `editions` (`load`'s shape), measured by `version`: one file
    per test and edition (`config.write_editions`), and its HEADER, each written only when it does not already hold
    what it is to hold."""
    directory = path_of(root, compiler)
    config.write_editions(directory, {e: {t: entry_of(v, body["failures"].get(t)) for t, v in body["verdicts"].items()}
                                      for e, body in editions.items()}, HEADER)
    directory.mkdir(parents=True, exist_ok=True)
    config.write_entry(directory / HEADER, {"version": version, COMPLETE: sorted(
        (e for e, body in editions.items() if body.get(COMPLETE)), key=int)})


Measured = dict[str, tuple[dict[str, Any] | None, list[tuple[str, str]]]]


def load_all(root: Path) -> Measured:
    """Every measurement under the suite `root`, read once, by the name `measurements/` holds it under: `load`'s pair."""
    try:
        names = sorted(p.name for p in (root / DIRECTORY).iterdir())
    except FileNotFoundError:
        return {}
    return {name: load(root, name) for name in names}


def check_tree(measured: Measured, populations: dict[str, set[str]]) -> list[tuple[str, str]]:
    """Every problem of every measurement (`load_all`), as `(relative path, message)`: its shape and an edition with no
    population (`populations`: edition -> the ids of that edition's population). A test no population holds any more is
    `stale_records`, and a test of a complete edition with no verdict is `unrecorded_verdicts`."""
    out: list[tuple[str, str]] = []
    for compiler, (raw, problems) in measured.items():
        out += problems
        out += [(f"{DIRECTORY}/{compiler}/{edition}", f"edition {edition!r} has no population")
                for edition in ((raw or {}).get("editions") or {}) if edition not in populations]
    return out


def unrecorded_verdicts(measured: Measured, populations: dict[str, set[str]]) -> list[tuple[str, str]]:
    """Every test of a population whose edition's record is complete and that has no recorded verdict, as `(the path of the
    file it lacks, message)`: a test added after the record covered the population is measured before it lands, by `run.py
    --compiler <c>` and `measurements.py record`. Like a stale record it leaves the tree RED and the suites written, because
    `run.py` needs the new test's suite to measure it."""
    out: list[tuple[str, str]] = []
    for compiler, (raw, _) in measured.items():
        for edition, body in ((raw or {}).get("editions") or {}).items():
            if edition in populations and body.get(COMPLETE):
                out += [(f"{DIRECTORY}/{compiler}/{edition}/{config.sidecar_name(t)}",
                         f"{edition} {t}: no recorded verdict, and the {edition} record is complete: run the test with "
                         f"`run.py --compiler {compiler}` and `measurements.py record` (§5, kb/Work PB7025)")
                        for t in sorted(populations[edition] - set(body["verdicts"]))]
    return out


def stale_records(measured: Measured, populations: dict[str, set[str]]) -> list[tuple[str, str]]:
    """Every measured test no population of its edition holds any more, as `(relative path, message)`: an out-of-date
    record, which `record` drops at the next measurement, reported without stopping the generator from writing the suites a
    run needs (`config.stale_records`, kb/Work PB6900)."""
    out: list[tuple[str, str]] = []
    for compiler, (raw, _) in measured.items():
        for edition, body in ((raw or {}).get("editions") or {}).items():
            if edition in populations:
                out += [(f"{DIRECTORY}/{compiler}/{edition}/{config.sidecar_name(t)}",
                         f"{edition} {t}: no test of the {edition} population has this id")
                        for t in sorted(set(body["verdicts"]) - populations[edition])]
    return out


NON_PORTABLE = "non-portable-test"


def cleared_non_portable(measured: Measured, cases: Iterable[Any]) -> list[tuple[str, str]]:
    """Every cleared test whose recorded failure at an edition it is cleared at has the cause `non-portable-test`, as
    `(the path of its record, message)`: a test joins an edition's suite because the portability lint passes and WiseOwl
    passes it (`Case.in_suite`, §8 Stage 2), and the adjudication of a second compiler's failure that calls the test
    non-portable contradicts that clearing, so the tree refuses the pair: the test is withdrawn (`portable: unverified`
    with its `NOT PORTABLE:` reason), or the cause is corrected to what the run shows."""
    cleared: dict[str, set[str]] = {}
    for c in cases:
        if c.in_suite:
            for edition in c.accept:
                cleared.setdefault(edition, set()).add(c.test_id)
    out: list[tuple[str, str]] = []
    for compiler, (raw, _) in measured.items():
        for edition, body in ((raw or {}).get("editions") or {}).items():
            out += [(f"{DIRECTORY}/{compiler}/{edition}/{config.sidecar_name(t)}",
                     f"{edition} {t}: the {compiler} failure is recorded `{NON_PORTABLE}` and the test is cleared into the "
                     f"{edition} suite: withdraw the test (`portable: unverified` with a `NOT PORTABLE:` reason) or "
                     f"correct the recorded cause (§8 Stage 2)")
                    for t, f in sorted(body["failures"].items()) if f["cause"] == NON_PORTABLE and t in cleared.get(edition, ())]
    return out


def unmet(root: Path, compiler: str, edition: str, population_ids: set[str]) -> dict[str, int]:
    """The second-compiler term of the status line for one edition: the population's tests with no recorded verdict, and
    the recorded failures nobody has classified by cause. A missing measurement leaves every test unrecorded."""
    raw, problems = load(root, compiler)
    if problems:
        raise ValueError("; ".join(f"{where}: {why}" for where, why in problems))
    body = ((raw or {}).get("editions") or {}).get(edition, {"verdicts": {}, "failures": {}})
    return {"population": len(population_ids),
            "unrecorded": len(population_ids - set(body["verdicts"])),
            "unclassified": sum(1 for f in body["failures"].values() if f["cause"] == UNCLASSIFIED)}


# ── recording ────────────────────────────────────────────────────────────────────────────────────────────────────────

def select(results_files: list[Path], edition: str,
           population_ids: set[str]) -> tuple[dict[str, dict[str, Any]], int]:
    """The results of `edition`'s POPULATION in run.py's results files (a later file's result replaces an earlier one's for
    a test), and how many other results of that edition (a suite test no catalog row names) the files held. A run of the
    whole suite is the usual input: the population is what `population()` says it is, the one reading `suite_status`
    counts against, never a cut the caller makes first (kb/Work PB6903)."""
    merged: dict[str, dict[str, Any]] = {}
    for f in results_files:
        for r in json.loads(f.read_text(encoding="utf-8"))["tests"]:
            if r["edition"] == edition:
                merged[r["id"]] = r
    chosen = {t: r for t, r in merged.items() if t in population_ids}
    return chosen, len(merged) - len(chosen)


def record(root: Path, compiler: str, edition: str, version: str, results_files: list[Path],
           population_ids: set[str], in_suite: set[str]) -> tuple[dict[str, Any], int, int]:
    """Write the measurement of `edition` from the population's results in run.py's results files (`select`; a test no
    file holds keeps its recorded verdict while it is in the population), and the verdicts of the `in_suite` tests into the
    compiler's baseline; return the edition's record, the number of baseline verdicts written and the number of results
    outside the population that were set aside."""
    merged, aside = select(results_files, edition, population_ids)
    previous, problems = load(root, compiler)
    if problems:
        raise ValueError("; ".join(f"{where}: {why}" for where, why in problems))
    editions = dict((previous or {}).get("editions", {}))
    prior = editions.get(edition) or {"verdicts": {}, "failures": {}}
    fresh = record_results(merged.values(), prior)
    # A run of some tests re-measures those and keeps the others' recorded verdicts (a test that left the population
    # goes), so a re-measure of the tests a clearing rewrote needs no run of the whole population.
    body = {key: dict(sorted({**{t: v for t, v in prior[key].items() if t not in merged and t in population_ids},
                              **fresh[key]}.items())) for key in ("verdicts", "failures")}
    if prior.get(COMPLETE) or population_ids <= set(body["verdicts"]):
        body[COMPLETE] = True
    editions[edition] = body
    write(root, compiler, version, editions)
    baseline, problems = config.load_baseline(root, compiler)
    if problems:
        raise ValueError("; ".join(problems))
    verdicts = {e: dict(t) for e, t in (baseline or {}).items()}
    cleared = {t: v for t, v in body["verdicts"].items() if t in in_suite}
    verdicts.setdefault(edition, {}).update(cleared)
    config.write_baseline(root, compiler, verdicts)
    return body, len(cleared), aside


# ── running ──────────────────────────────────────────────────────────────────────────────────────────────────────────

def main(argv: list[str]) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    sub = ap.add_subparsers(dest="command")
    rec = sub.add_parser("record", help="record a run's results as the edition's measurement")
    rec.add_argument("--compiler", required=True)
    rec.add_argument("--edition", required=True)
    rec.add_argument("--version", required=True, help="the compiler's version line, as `cobc --version` prints it")
    rec.add_argument("results", nargs="+", type=Path,
                     help="run.py's results.json, a later file replacing an earlier one; a whole run is fine, the "
                          "edition's population is selected from it")
    args = ap.parse_args(argv)
    if args.command != "record":
        ap.error("a command (record)")
    sys.path.insert(0, str(SUITE.parent / "scripts" / "spec"))
    import generate as g
    inputs, problems = g.repository_inputs()
    _, reader = g.generate(g.SUITE, inputs, problems, None, echo=False, report=False)
    if reader.refusals:   # a stale record (reader.stale) is what this recording brings up to date
        print(f"{VERDICT}ERROR — generate.py refuses the tree ===")
        return 2
    held = populations(reader.cases, inputs.schema)
    if args.edition not in held:
        print(f"{VERDICT}ERROR — {args.edition} is no held edition older than the newest ({', '.join(held)}) ===")
        return 2
    ids = held[args.edition]
    cleared = {c.test_id for c in reader.cases if c.in_suite and args.edition in c.accept}
    body, written, aside = record(SUITE, args.compiler, args.edition, args.version, args.results, ids, cleared)
    by = {v: sum(x == v for x in body["verdicts"].values()) for v in config.VERDICTS}
    print(f"{VERDICT}RECORDED — {args.compiler} at {args.edition}: {len(body['verdicts'])} of {len(ids)} tests "
          f"({' · '.join(f'{v} {n}' for v, n in by.items())}), {len(body['failures'])} bucketed, "
          f"{written} cleared verdict(s) in the baseline; {aside} result(s) of tests outside the population set aside ===")
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main(sys.argv[1:]))
