#!/usr/bin/env python3
"""A second compiler's verdicts over every test of an edition's catalog rows: the status line's last measured term
(DESIGN-conformance-suite.md §5, §8 Stage 0, kb/Work PB6054).

    python conformance-suite/harness/measurements.py record --compiler gnucobol --edition 85 RESULTS.json [RESULTS.json ...]

`conformance-suite/measurements/<compiler>/` holds, per edition, the verdict of every test that edition's catalog rows
name and the test accepts there (the POPULATION, `population()`; at an edition of `WHOLE_POPULATION` every test judged there), recorded from `run.py --compiler <c>` results
(`results.json`: a whole run is the usual input, `select` takes the population's results out of it), and for every FAIL
and NO VERDICT its BUCKET and CAUSE, one file per test (config.py, ONE FILE PER TEST):

    <edition>/<test id>.json   {"verdict": PASS | FAIL | NOT APPLICABLE | NO VERDICT, "bucket", "cause"[, "citation"]}
                               (run.py's vocabulary, config.VERDICTS; the bucket and cause of a FAIL or NO VERDICT only)
                               [, "defects": ["PB<number>", ...]]: the kb/Work `upstream` notes the failure shows
    record.json                {"version": the compiler's version line, "complete": the editions whose record is complete,
                               "owed": {edition: the most failures it may hold with no cause or no link}}

A bucket is the mechanical key of the failure: for a compile failure the first diagnostic, its quoted names and numbers
normalised; for an output difference the test's clause folder; for a crash or a hang the kind. The CAUSE is the
adjudication Stage 2 makes, one of `gnucobol-nonconformance` (with the citation of the edition's text that shows it),
`gnucobol-edition-unclaimed` (with its citation: the test needs a facility new in an edition the compiler has no mode for, a
feature request and no defect), `non-portable-test` or `wiseowl-expectation-defect`; a bucket nobody has adjudicated is
`unclassified`, and the status line counts it.

THE LINK. A failure of the first two causes names the kb/Work notes of kind `upstream` it shows (`defects`): one note is one
defect or missing feature of the compiler, and many tests show it. The link is part of the test's own adjudication, so it goes
where the file goes and `record` keeps or drops it with the cause (same bucket: kept). This module holds its shape;
`work.py check` holds what it names (scripts/spec/work_upstream.py), since the generator reads no kb/ file. A failure with no
cause, or with one of the two causes and no link, is OWED (`owed`): each edition's stored count is a ceiling
(`over_ceiling`), so a new failure lands categorized and linked, and `owed --lower` brings the count down to what is held.

    measurements.py owed --compiler gnucobol [--edition E] [--list] [--lower]    # the counts, the tests, the new ceiling
    measurements.py judge --compiler gnucobol --from FILE.json                   # write causes, citations and links (`judge`)

WISEOWL'S OWN FAILURES are the same mechanism with one difference (DESIGN-conformance-suite.md §5, §8, kb/Work PB7194):
`measurements/wiseowl/<edition>/<test id>.json` exists only for a test WiseOwl FAILs or has NO VERDICT on (a test it passes has
no file), `{"verdict": FAIL | NO VERDICT, "bucket", "cause"[, "note"]}`; there is no `record.json`; and the cause is one of
`unclassified` (what `record` writes), `test-defect` (the test is wrong: it is corrected, then passes or is withdrawn) or
`wiseowl-defect` (a compiler fault, with the kb/Work `note` that holds it). WiseOwl is judged against each test's OWN
expectation: a positive test (accepted at the edition) fails when WiseOwl refuses legal source (bucket `refused-legal:`, the
first diagnostic), cannot parse it, or prints other output (`output-differs:`); a negative test (flagged at the edition, judged
against its control) fails only when WiseOwl ACCEPTS what it must reject (`accepted-must-reject:`), a compile failure being
that test's correct result. The population is every test of `cases/` accepted or flagged at the edition, a catalog row or not. `record --compiler wiseowl` writes the file of a test the run shows failing, removes
the file of one it shows passing, and leaves the files of the tests the run did not cover. A file WITHDRAWS its
test at its edition (`withdraw`: the key of a record is the pair test and edition, so a test accepted at 85 and failing at 2002 is
cleared at 85 only), and `failure_records` reports one on a test of no `cases/` accepting the edition as stale;
`verify` compares a run with the files and names each test they disagree on.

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
NON_PORTABLE = "non-portable-test"
NONCONFORMANCE = "gnucobol-nonconformance"
#: The test needs a facility its edition introduced, and the compiler has no mode for that edition: a feature request.
EDITION_UNCLAIMED = "gnucobol-edition-unclaimed"
CAUSES = (UNCLASSIFIED, NONCONFORMANCE, EDITION_UNCLAIMED, NON_PORTABLE, "wiseowl-expectation-defect")
#: The causes that say the compiler lacks what the edition's text requires: each carries its citation and, once it is linked,
#: its `defects`.
COMPILER_CAUSES = frozenset({NONCONFORMANCE, EDITION_UNCLAIMED})
DEFECTS = "defects"
#: The compilers whose record holds only their failures (the module docstring), by the name `measurements/` holds them under.
FAILURES_ONLY = frozenset({"wiseowl"})
TEST_DEFECT = "test-defect"
WISEOWL_DEFECT = "wiseowl-defect"
WISEOWL_CAUSES = (UNCLASSIFIED, TEST_DEFECT, WISEOWL_DEFECT)
#: A failures-only entry's fields after its verdict: a `wiseowl-defect` carries the kb/Work note that holds the fault.
WISEOWL_FIELDS = ("bucket", "cause", "note")
NOTE = re.compile(r"^PB\d+$")
#: The buckets of a failure in WiseOwl's translation of the source (its front end refusing or failing to parse it, or the
#: compiler crashing or hanging on it): such a test has no parse to credit, so it credits no coverage points (coverage.py, §3.4).
UNPARSED_BUCKETS = ("refused-legal: ", "abend: ", "hang: ")
#: The kinds of a failures-only entry's bucket, each the prefix `bucket_of(own=True)` writes: the kinds the C# runner holds a recorded test to
#: (`tests/_shared/RecordedFailure.cs`, whose table `WiseOwlFailureRecordDriftTests` holds equal to this one).
FAILURE_KINDS = ("refused-legal: ", "output-differs: ", "accepted-must-reject: ", "abend: ", "hang: ", "runaway: ")
#: The one file of a measurement that is no test's entry: the version line of the compiler measured, and the editions whose
#: record is complete. `record` writes it only when either changes, so a slice that records a test leaves it as it is.
HEADER = "record.json"
#: An edition named in `complete` is the edition's claim, written by `record` the first time the record covers the whole
#: population: from then on a test of that population with no recorded verdict leaves the tree RED (`unrecorded_verdicts`,
#: reported like a stale record, so the suites are still written for `run.py` to measure it), and no test lands
#: unmeasured. `record` keeps it; it is never written by hand.
COMPLETE = "complete"
#: The header's `{edition: count}`: the most OWED failures (`owed`) an edition's record may hold. An edition it does not name
#: may hold none. The first `record` of an edition writes its count, and `owed --lower` lowers it; nothing raises it.
OWED = "owed"
HEADER_FIELDS = frozenset({"version", COMPLETE, OWED})
#: A failure's fields, in the order an entry spells them after its verdict.
FAILURE_FIELDS = ("bucket", "cause", "citation", DEFECTS)
#: edition spelling -> the citation of that edition's own text a failure of `COMPILER_CAUSES` carries (each edition stands on
#: its own text): at 85 the 1985 standard or its 1989 amendment (the intrinsic function module, whose rows are rows of the 85
#: catalog), at 2002 `§2002:`, at 2023 `§2023:`; checked with `python scripts/spec/cite.py --check` (and `--edition <year>` for an
#: older text) before it is recorded.
CITATIONS = {"85": re.compile(r"^§(?:1985|1989):\S"), "2002": re.compile(r"^§2002:\S"), "2023": re.compile(r"^§2023:\S")}


def path_of(root: Path, compiler: str) -> Path:
    return root / DIRECTORY / compiler


def entry_of(verdict: str, failure: dict[str, Any] | None, fields: tuple[str, ...] = FAILURE_FIELDS) -> dict[str, Any]:
    """One test's file: its verdict and, for a failure, its bucket, cause, citation and links (FAILURE_FIELDS; a failures-only
    compiler's `WISEOWL_FIELDS`)."""
    return {"verdict": verdict, **{k: (failure or {})[k] for k in fields if k in (failure or {})}}


def failure_population(cases: Iterable[Any], edition: str) -> set[str]:
    """The ids of the tests a failures-only compiler's record may name at `edition`: every test of `cases/` that accepts it
    (a positive test) or is flagged at it (a negative test, judged by its control), a catalog row or not."""
    return {c.test_id for c in cases if c.tree == "cases" and judged_at(c, edition)}


def judged_at(case: Any, edition: str) -> bool:
    """Is `case` judged at `edition`: accepted there (a positive test) or flagged there (a negative one)?"""
    return edition in case.accept or (case.flag is not None and edition in case.flag.at)


#: The editions whose population is every test judged there (`judged_at`), a catalog row or not: a test the 85 suite wrote and
#: placed at the edition (`accept: [85, 2002]`, `accept: {from: 85}`) names the 85 rows only, and a second compiler's verdict at
#: the edition is as owed for it as for a test that names an edition row. An edition not named keeps the tests that name a row
#: of its catalog.
WHOLE_POPULATION = frozenset({"2002", "2023"})


def population(cases: Iterable[Any], edition: str, rows: set[str]) -> list[str]:
    """The ids of the tests of `cases/` the second compiler is measured on at `edition`, sorted: every test judged there at an
    edition of `WHOLE_POPULATION`, and else the tests that accept it and whose header names a row of the edition's catalog
    (`rows`, its rule ids: at 85 the 1985 text's `1985-...` rows and its 1989 amendment's `1989-...` rows)."""
    if edition in WHOLE_POPULATION:
        return sorted(failure_population(cases, edition))
    return sorted(c.test_id for c in cases
                  if c.tree == "cases" and edition in c.accept and any(r in rows for r in c.rules))


def populations(cases: Iterable[Any], schema: Any) -> dict[str, set[str]]:
    """edition spelling -> its population, for every held edition, the newest included (a second compiler with no dialect of
    the newest edition runs it at the dialect its adapter maps the edition to, and a facility it lacks is a measured failure,
    adjudicated against that edition's text); an edition's rows are its catalog's rules (`Edition.rules`), the rows its
    inventory holds."""
    cases = list(cases)
    return {ed.spelling: set(population(cases, ed.spelling, {r["id"] for r in ed.rules()}))
            for ed in schema.all_editions if ed.held}


# ── the bucket ───────────────────────────────────────────────────────────────────────────────────────────────────────

# A diagnostic is found by its structure, never by the characters of its file name: the message is what follows the first
# `:<line>[:<column>]: error: ` or `...: warning: `, and whatever precedes that location is the name. cobc 3.2.0 prints a
# garbled source name for an unclosed pseudo-text at end of file (bytes that vary run to run and may hold whitespace such as
# U+001F or a colon), and a bucket must not hold them. A diagnostic with no such tag loses a leading `name:<line>: ` and
# a bare tag (`_UNTAGGED`).
_DIAGNOSTIC = re.compile(r":\d+(?::\d+)?: (?:error|warning): ")
_UNTAGGED = re.compile(r"^(?:\S+?:\d+: )?(?:(?:error|warning): )?")
_NOISE = re.compile(r"_FORTIFY_SOURCE|<command-line>|In file included|in paragraph|note: ")


def bucket_of(result: dict[str, Any], own: bool = False) -> str:
    """The mechanical bucket of one failing result of `run.py` (the module docstring); raises on a verdict that has none.
    `own` is the bucket of a failures-only compiler (WiseOwl's own), which judges each test against ITS expectation: a
    positive test fails by `refused-legal: <first diagnostic>` (it did not translate), `output-differs: <clause>` or a crash,
    a hang or a runaway. A negative (flagged) test of either compiler fails by `accepted-must-reject: <clause>`, the compiler
    reporting no diagnostic at the marked line that its control did not."""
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
    if result.get("expect") == "flag":
        if reason.startswith("no diagnostic at the marked line"):
            return f"accepted-must-reject: {result['clause']}"
        raise ValueError(f"{result['id']}: a flagged FAIL of no known kind: {reason!r}")
    if reason.startswith("it did not translate"):
        diagnostics = [d.strip() for d in reason.split("): ", 1)[1].split(" | ") if d.strip()]
        # The first diagnostic of the compile: a driver's own note (a redefined macro, a source file name line) is not it.
        first = next((d for d in diagnostics if re.search(r"\b(?:error|warning): ", d) and not _NOISE.search(d)), diagnostics[0])
        tagged = _DIAGNOSTIC.search(first)
        message = first[tagged.end():] if tagged else _UNTAGGED.sub("", first, count=1)
        message = re.sub(r"'[^']*'|‘[^’]*’", "'N'", message)
        return ("refused-legal: " if own else "compile: ") + re.sub(r"\d+", "#", message)
    if reason.startswith(("the output differs", "the output file")):
        return f"{'output-differs' if own else 'output'}: {result['clause']}"
    raise ValueError(f"{result['id']}: a FAIL of no known kind: {reason!r}")


def record_results(results: Iterable[dict[str, Any]], previous: dict[str, Any] | None, own: bool = False) -> dict[str, Any]:
    """The `{verdicts, failures}` of one edition from run.py's `tests` entries; an adjudicated cause of an earlier
    record, with its citation and links, is kept for a test whose bucket is the same."""
    verdicts: dict[str, str] = {}
    failures: dict[str, dict[str, str]] = {}
    old = (previous or {}).get("failures", {})
    for r in results:
        verdicts[r["id"]] = r["verdict"]
        if r["verdict"] in FAILED:
            bucket = bucket_of(r, own)
            kept = old.get(r["id"])
            failures[r["id"]] = dict(kept) if kept and kept["bucket"] == bucket else {"bucket": bucket, "cause": UNCLASSIFIED}
    return {"verdicts": dict(sorted(verdicts.items())), "failures": dict(sorted(failures.items()))}


# ── reading and checking ─────────────────────────────────────────────────────────────────────────────────────────────

def load(root: Path, compiler: str) -> tuple[dict[str, Any] | None, list[tuple[str, str]]]:
    """`compiler`'s measurement under the suite `root` as `{"version": ..., "editions": {edition: {"verdicts": {test:
    verdict}, "failures": {test: {bucket, cause[, citation][, defects]}}, "owed": its stored count[, "complete": True]}}}`,
    and its problems, each `(its path relative to root, what is wrong)`; a missing measurement is none (None) and no problem."""
    if compiler in FAILURES_ONLY:
        return load_failures(root, compiler)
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
    if not (isinstance(header, dict) and HEADER_FIELDS - {OWED} <= set(header) <= HEADER_FIELDS
            and isinstance(header["version"], str)
            and isinstance(header[COMPLETE], list) and all(isinstance(e, str) for e in header[COMPLETE])
            and isinstance(header.get(OWED, {}), dict)
            and all(type(n) is int and n >= 0 for n in header.get(OWED, {}).values())):
        problems.append((f"{rel}/{HEADER}", f"the record's header holds version, the compiler's version line, "
                                            f"{COMPLETE}, the list of the editions whose record is complete, and {OWED}, the "
                                            f"count of failures with no cause or no link each edition may hold"))
        header = {"version": "", COMPLETE: []}
    ceilings = header.get(OWED, {})
    problems += [(f"{rel}/{HEADER}", f"{key} names {e}, of which the record holds no test")
                 for key in (COMPLETE, OWED) for e in header.get(key, ()) if e not in record]
    editions: dict[str, Any] = {}
    for edition, entries in record.items():
        verdicts: dict[str, str] = {}
        failures: dict[str, dict[str, Any]] = {}
        for t, entry in entries.items():
            where = f"{rel}/{edition}/{config.sidecar_name(t)}"
            if not isinstance(entry, dict) or "verdict" not in entry or set(entry) - {"verdict", *FAILURE_FIELDS}:
                problems.append((where, "an entry holds its verdict and, for a FAIL or NO VERDICT, its bucket, cause and, "
                                        f"for a fault of the compiler, citation and {DEFECTS}"))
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
            if why := failure_problem(edition, failure):
                problems.append((where, why))
        editions[edition] = {"verdicts": verdicts, "failures": failures, OWED: ceilings.get(edition, 0),
                             **({COMPLETE: True} if edition in header[COMPLETE] else {})}
    return (None if problems else {"version": header["version"], "editions": editions}), problems


def failure_problem(edition: str, failure: dict[str, Any]) -> str | None:
    """What is wrong with one failure's adjudication at `edition`, or None: its cause, the citation of the edition's own text
    and the links a cause of `COMPILER_CAUSES` carries and no other does. The links are a list of one or more kb/Work ids in
    number order, none twice: one spelling of a set, so two branches that write the same links write the same bytes. What each
    id names is `work.py check`'s."""
    cause, ids = failure["cause"], failure.get(DEFECTS)
    if cause not in CAUSES:
        return f"cause {cause!r} is not one of {', '.join(CAUSES)}"
    if (cause in COMPILER_CAUSES) != ("citation" in failure):
        return f"a citation goes with the causes {' and '.join(sorted(COMPILER_CAUSES))}, and only with them"
    if "citation" in failure and not (edition in CITATIONS and CITATIONS[edition].match(failure["citation"])):
        return (f"the citation names no clause of the {edition} text "
                f"({'§1985:... or §1989:...' if edition == '85' else f'§{edition}:...'})")
    if DEFECTS not in failure:
        return None
    if cause not in COMPILER_CAUSES:
        return f"{DEFECTS} go with the causes {' and '.join(sorted(COMPILER_CAUSES))}, and only with them"
    if not isinstance(ids, list) or not ids or not all(isinstance(i, str) and NOTE.match(i) for i in ids) or ids != sorted_ids(ids):
        return f"{DEFECTS} is {ids!r}, not a list of one or more kb/Work ids (PB<number>) in number order, none twice"
    return None


def sorted_ids(ids: Iterable[str]) -> list[str]:
    """kb/Work ids in number order, each once: the one spelling `defects` has."""
    return sorted(set(ids), key=lambda i: int(i[2:]))


def owed(body: dict[str, Any]) -> tuple[list[str], list[str]]:
    """`(the unclassified, the unlinked)` tests of one edition's record: the failures with no cause, and those of a cause of
    `COMPILER_CAUSES` that name no upstream note."""
    failures = body["failures"]
    return (sorted(t for t, f in failures.items() if f["cause"] == UNCLASSIFIED),
            sorted(t for t, f in failures.items() if f["cause"] in COMPILER_CAUSES and DEFECTS not in f))


def load_failures(root: Path, compiler: str) -> tuple[dict[str, Any] | None, list[tuple[str, str]]]:
    """`load` of a failures-only compiler (the module docstring): the same shape, `version` empty, `verdicts` and `failures`
    naming the same tests (every one a FAIL or NO VERDICT), a failure's `note` present exactly for the cause `wiseowl-defect`."""
    directory = path_of(root, compiler)
    record, problems = config.load_editions(directory, root)
    if record is None:
        return None, problems
    editions: dict[str, Any] = {}
    for edition, entries in record.items():
        verdicts: dict[str, str] = {}
        failures: dict[str, dict[str, str]] = {}
        for t, entry in entries.items():
            where = f"{DIRECTORY}/{compiler}/{edition}/{config.sidecar_name(t)}"
            if (not isinstance(entry, dict) or not {"verdict", "bucket", "cause"} <= set(entry)
                    or set(entry) - {"verdict", *WISEOWL_FIELDS} or not all(isinstance(v, str) for v in entry.values())):
                problems.append((where, "an entry holds its verdict, bucket and cause and, for a wiseowl-defect, its note"))
            elif entry["verdict"] not in FAILED:
                problems.append((where, f"{entry['verdict']!r} is not {' or '.join(FAILED)}: a test {compiler} passes has no "
                                        f"file here"))
            elif not entry["bucket"].startswith(FAILURE_KINDS):
                problems.append((where, f"the bucket {entry['bucket']!r} opens with none of {' '.join(k.strip() for k in FAILURE_KINDS)}"))
            elif entry["cause"] not in WISEOWL_CAUSES:
                problems.append((where, f"cause {entry['cause']!r} is not one of {', '.join(WISEOWL_CAUSES)}"))
            elif (entry["cause"] == WISEOWL_DEFECT) != ("note" in entry):
                problems.append((where, f"a note goes with the cause {WISEOWL_DEFECT}, and only with it"))
            elif "note" in entry and not NOTE.match(entry["note"]):
                problems.append((where, f"the note {entry['note']!r} is no kb/Work id (PB<number>)"))
            else:
                verdicts[t] = entry["verdict"]
                failures[t] = {k: entry[k] for k in WISEOWL_FIELDS if k in entry}
        editions[edition] = {"verdicts": verdicts, "failures": failures}
    return (None if problems else {"version": "", "editions": editions}), problems


def write(root: Path, compiler: str, version: str, editions: dict[str, Any]) -> None:
    """Make `compiler`'s measurement under the suite `root` hold `editions` (`load`'s shape), measured by `version`: one file
    per test and edition (`config.write_editions`), and its HEADER, each written only when it does not already hold
    what it is to hold."""
    directory = path_of(root, compiler)
    if compiler in FAILURES_ONLY:
        config.write_editions(directory, {e: {t: entry_of(v, body["failures"].get(t), WISEOWL_FIELDS)
                                              for t, v in body["verdicts"].items()} for e, body in editions.items()})
        return
    config.write_editions(directory, {e: {t: entry_of(v, body["failures"].get(t)) for t, v in body["verdicts"].items()}
                                      for e, body in editions.items()}, HEADER)
    directory.mkdir(parents=True, exist_ok=True)
    write_header(root, compiler, version, editions)


def write_header(root: Path, compiler: str, version: str, editions: dict[str, Any]) -> None:
    config.write_entry(path_of(root, compiler) / HEADER, {
        "version": version, COMPLETE: sorted((e for e, body in editions.items() if body.get(COMPLETE)), key=int),
        OWED: {e: editions[e].get(OWED, 0) for e in sorted(editions, key=int)}})


Measured = dict[str, tuple[dict[str, Any] | None, list[tuple[str, str]]]]


def load_all(root: Path) -> Measured:
    """Every measurement under the suite `root`, read once, by the name `measurements/` holds it under: `load`'s pair."""
    try:
        names = sorted(p.name for p in (root / DIRECTORY).iterdir())
    except FileNotFoundError:
        return {}
    return {name: load(root, name) for name in names}


def failure_editions(schema: Any) -> frozenset[str]:
    """The editions a failures-only compiler records its own failures at: every held edition, the newest included. WiseOwl
    is judged at each edition it supports against each test's own expectation (`failure_population`, the module
    docstring), so a test of the newest edition it fails lands with its failure recorded as an older edition's does
    (DESIGN-conformance-suite.md section 8, the owner's order of work step 1), the editions of the second compiler's measured
    populations (`populations`)."""
    return frozenset(ed.spelling for ed in schema.all_editions if ed.held)


def check_tree(measured: Measured, populations: dict[str, set[str]],
               failure_eds: frozenset[str] = frozenset()) -> list[tuple[str, str]]:
    """Every problem of every measurement (`load_all`), as `(relative path, message)`: its shape and an edition with no
    population (`populations`: edition -> the ids of that edition's population; for a failures-only compiler
    `failure_eds`, `failure_editions`). A test no population holds any more is `stale_records`, and a test of a complete
    edition with no verdict is `unrecorded_verdicts`."""
    out: list[tuple[str, str]] = []
    for compiler, (raw, problems) in measured.items():
        out += problems
        known = failure_eds if compiler in FAILURES_ONLY else populations
        out += [(f"{DIRECTORY}/{compiler}/{edition}", f"edition {edition!r} has no population")
                for edition in ((raw or {}).get("editions") or {}) if edition not in known]
    return out


def unrecorded_verdicts(measured: Measured, populations: dict[str, set[str]]) -> list[tuple[str, str]]:
    """Every test of a population whose edition's record is complete and that has no recorded verdict, as `(the path of the
    file it lacks, message)`: a test added after the record covered the population is measured before it lands, by `run.py
    --compiler <c>` and `measurements.py record`. Like a stale record it leaves the tree RED and the suites written, because
    `run.py` needs the new test's suite to measure it."""
    out: list[tuple[str, str]] = []
    for compiler, (raw, _) in measured.items():
        for edition, body in ((raw or {}).get("editions") or {}).items():
            if compiler not in FAILURES_ONLY and edition in populations and body.get(COMPLETE):
                out += [(f"{DIRECTORY}/{compiler}/{edition}/{config.sidecar_name(t)}",
                         f"{edition} {t}: no recorded verdict, and the {edition} record is complete: run the test with "
                         f"`run.py --compiler {compiler}` and `measurements.py record` (§5, kb/Work PB7025)")
                        for t in sorted(populations[edition] - set(body["verdicts"]))]
    return out


def over_ceiling(measured: Measured) -> list[tuple[str, str]]:
    """Every edition whose record holds more OWED failures (`owed`) than its header's count, as `(the header, message)`: a
    failure that arrived with no cause or no link. Like a stale record it leaves the tree RED and the suites written, because
    `run.py` and `record` are how the failure is read."""
    out: list[tuple[str, str]] = []
    for compiler, (raw, _) in measured.items():
        for edition, body in ((raw or {}).get("editions") or {}).items():
            if compiler in FAILURES_ONLY:
                continue
            unclassified, unlinked = owed(body)
            if len(unclassified) + len(unlinked) > body[OWED]:
                out.append((f"{DIRECTORY}/{compiler}/{HEADER}",
                            f"{edition}: {len(unclassified)} failure(s) with no cause and {len(unlinked)} linked to no upstream "
                            f"note, and the edition may hold {body[OWED]}: give each new failure its cause and its "
                            f"`{DEFECTS}` (`measurements.py judge`; `measurements.py owed --compiler {compiler} --edition "
                            f"{edition} --list` names them all)"))
    return out


def below_ceiling(measured: Measured) -> list[str]:
    """One line per edition whose record holds fewer owed failures than its header's count: the room a new failure could slip
    into until `owed --lower` takes it away. No fault: branches that link side by side leave the one line to the landing."""
    return [f"{compiler} {edition}: {n} failure(s) owed and the stored count is {body[OWED]}: "
            f"`measurements.py owed --compiler {compiler} --lower`"
            for compiler, (raw, _) in measured.items() if compiler not in FAILURES_ONLY
            for edition, body in ((raw or {}).get("editions") or {}).items()
            if (n := sum(map(len, owed(body)))) < body[OWED]]


def unbaselined_verdicts(measured: Measured, recorded: config.Baselines, suites: dict[str, set[str]]) -> list[tuple[str, str]]:
    """Every test an edition's SUITE holds whose recorded verdict its compiler's baseline does not carry (no entry, or another
    verdict), as `(the baseline file it lacks, message)`: `record` writes every cleared test's verdict into the baseline, so
    a test cleared after the last `record` (or a baseline file lost in a merge) leaves the regression net without it. Like a
    stale record it leaves the tree RED and the suites written; `measurements.py record` brings the baseline up to date."""
    out: list[tuple[str, str]] = []
    for compiler, (raw, _) in measured.items():
        if compiler in FAILURES_ONLY:
            continue
        baseline = (recorded.get(compiler) or (None, []))[0] or {}
        for edition, body in ((raw or {}).get("editions") or {}).items():
            if edition not in suites:
                continue
            have = baseline.get(edition, {})
            out += [(f"{config.BASELINES}/{compiler}/{edition}/{config.sidecar_name(t)}",
                     f"{edition} {t}: the suite holds it and {compiler}'s recorded verdict is {body['verdicts'][t]}, but its "
                     f"baseline {'has none' if t not in have else 'says ' + have[t]}: `measurements.py record` writes a "
                     f"cleared test's verdict into the baseline")
                    for t in sorted(suites[edition] & set(body.get("verdicts") or {})) if have.get(t) != body["verdicts"][t]]
    return out


def stale_records(measured: Measured, populations: dict[str, set[str]]) -> list[tuple[str, str]]:
    """Every measured test no population of its edition holds any more, as `(relative path, message)`: an out-of-date
    record, which `record` drops at the next measurement, reported without stopping the generator from writing the suites a
    run needs (`config.stale_records`, kb/Work PB6900)."""
    out: list[tuple[str, str]] = []
    for compiler, (raw, _) in measured.items():
        for edition, body in ((raw or {}).get("editions") or {}).items():
            if compiler not in FAILURES_ONLY and edition in populations:
                out += [(f"{DIRECTORY}/{compiler}/{edition}/{config.sidecar_name(t)}",
                         f"{edition} {t}: no test of the {edition} population has this id")
                        for t in sorted(set(body["verdicts"]) - populations[edition])]
    return out


def cleared_non_portable(measured: Measured, cases: Iterable[Any]) -> list[tuple[str, str]]:
    """Every cleared test whose recorded failure at an edition it is cleared at has the cause `non-portable-test`, as
    `(the path of its record, message)`: a test joins an edition's suite because the portability lint passes and WiseOwl
    passes it there (`Case.cleared_at`, §8 Stage 2), and the adjudication of a second compiler's failure that calls the test
    non-portable contradicts that clearing, so the tree refuses the pair: the test is withdrawn (`portable: unverified`
    with its `NOT PORTABLE:` reason), or the cause is corrected to what the run shows."""
    cleared: dict[str, set[str]] = {}
    for c in cases:
        for edition in c.accept:
            if c.cleared_at(edition):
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


#: The causes of a second compiler's failure that leave a test's expectation standing: the failure is the compiler's,
#: adjudicated against the edition's own text with a citation. Every other cause holds the test back from clearing:
#: `unclassified` is a failure nobody has read, `non-portable-test` withdraws the test (`cleared_non_portable`), and
#: `wiseowl-expectation-defect` says the expected output is wrong.
CLEARING_CAUSES = COMPILER_CAUSES


def clearing_holds(measured: Measured, case: Any, populations: dict[str, set[str]]) -> list[str]:
    """Why a second compiler's record keeps `case` out of the suites (§8 Stage 2), one reason per edition and compiler, empty
    when it does not: at every edition the test accepts whose population holds it, each second compiler (every compiler not
    in `FAILURES_ONLY`) has a recorded verdict, and a FAIL or NO VERDICT among them has a cause of `CLEARING_CAUSES`. A PASS
    corroborates the expected output; NOT APPLICABLE is a recorded verdict of a compiler that lacks what the test needs
    (run.py). One rule for every edition: the evidence a 1985 test clears on is the evidence a 2002 test clears on."""
    holds: list[str] = []
    for compiler, (raw, _) in sorted(measured.items()):
        if compiler in FAILURES_ONLY:
            continue
        for edition in case.accept:
            body = ((raw or {}).get("editions") or {}).get(edition)
            if body is None or case.test_id not in populations.get(edition, ()):
                continue
            verdict = body["verdicts"].get(case.test_id)
            if verdict is None:
                holds.append(f"{compiler} at {edition}: no recorded verdict")
            elif verdict in FAILED and (cause := body["failures"][case.test_id]["cause"]) not in CLEARING_CAUSES:
                holds.append(f"{compiler} at {edition}: {verdict} recorded `{cause}`")
    return holds


def withdraw(measured: Measured, cases: Iterable[Any]) -> None:
    """A failures-only compiler's record withdraws a test at the edition it is recorded at (`Case.withdrawn_at`): a test is cleared
    at an edition when WiseOwl passes it there (§8 Stage 2), so the record of a failure is the one withdrawal a test accepted at
    several editions can carry for one of them, with no `portable: unverified` that would withdraw it at the others. The key of
    a record is the pair (test, edition), as a verdict's is (kb/Work PB7226)."""
    failed: dict[str, set[str]] = {}
    for compiler, (raw, _) in measured.items():
        if compiler in FAILURES_ONLY:
            for edition, body in ((raw or {}).get("editions") or {}).items():
                for t in body["failures"]:
                    failed.setdefault(t, set()).add(edition)
    for c in cases:
        if c.tree == "cases" and c.test_id in failed:
            c.withdrawn_at = c.withdrawn_at | frozenset(failed[c.test_id])


def failure_records(measured: Measured, cases: Iterable[Any]) -> list[tuple[str, str]]:
    """The stale records of every failures-only compiler's record (the module docstring), as `(relative path, message)`: a file
    on a test no `cases/` test of its edition has (`record` drops it at the next measurement). A file on a cleared test is no
    refusal: it withdraws the test at its edition (`withdraw`), and a file on a test that passes is what `verify` names. That a
    `wiseowl-defect`'s note is a kb/Work item is the register's check, not this one's: the conformance target reads no note."""
    by_id = {c.test_id: c for c in cases if c.tree == "cases"}
    stale: list[tuple[str, str]] = []
    for compiler, (raw, _) in measured.items():
        if compiler not in FAILURES_ONLY:
            continue
        for edition, body in ((raw or {}).get("editions") or {}).items():
            for t in sorted(body["failures"]):
                case = by_id.get(t)
                if case is None or not judged_at(case, edition):
                    stale.append((f"{DIRECTORY}/{compiler}/{edition}/{config.sidecar_name(t)}",
                                  f"{edition} {t}: no test of `cases/` accepted or flagged at {edition} has this id"))
    return stale


def recorded_failures(measured: Measured, compiler: str = "wiseowl") -> dict[str, dict[str, dict[str, str]]]:
    """A failures-only compiler's record as `{edition: {test id: its entry (verdict, bucket, cause[, note])}}`, the form the wiseowl
    manifest carries it in (`generate.py#manifests`, each test's `recorded-failure`) and the C# runner reads it from
    (`WiseOwlFailures`, DESIGN-conformance-suite.md §5): the one reading of the files. A missing or unreadable record holds none
    (`check_tree` reports its problems)."""
    raw, _ = measured.get(compiler, (None, []))
    return {edition: {t: {"verdict": body["verdicts"][t], **f} for t, f in sorted(body["failures"].items())}
            for edition, body in ((raw or {}).get("editions") or {}).items()}


def failure_counts(root: Path, compiler: str, edition: str) -> dict[str, Any]:
    """A failures-only compiler's term of the status line for one edition: `failures`, the tests it fails (each has a file),
    `unclassified` of them with no cause decided, and `unparsed`, the ids whose failure is in the compiler's translation of the
    source (`UNPARSED_BUCKETS`), which credit no coverage points. A missing record has no failure."""
    raw, problems = load(root, compiler)
    if problems:
        raise ValueError("; ".join(f"{where}: {why}" for where, why in problems))
    failures = (((raw or {}).get("editions") or {}).get(edition) or {"failures": {}})["failures"]
    return {"failures": len(failures),
            "unclassified": sum(1 for f in failures.values() if f["cause"] == UNCLASSIFIED),
            "unparsed": {t for t, f in failures.items() if f["bucket"].startswith(UNPARSED_BUCKETS)}}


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


def record_failures(root: Path, compiler: str, edition: str, results_files: list[Path],
                    population_ids: set[str]) -> tuple[dict[str, Any], int]:
    """`record` of a failures-only compiler: the edition's failures after the run, and the number of results set aside. A test
    the run shows failing has its file (the cause an earlier record adjudicated kept while its bucket is the same), one it shows
    passing or NOT APPLICABLE has none, and a test the run did not cover keeps its file while it is in the population."""
    merged, aside = select(results_files, edition, population_ids)
    previous, problems = load(root, compiler)
    if problems:
        raise ValueError("; ".join(f"{where}: {why}" for where, why in problems))
    editions = dict((previous or {}).get("editions", {}))
    prior = editions.get(edition) or {"verdicts": {}, "failures": {}}
    fresh = record_results(merged.values(), prior, own=True)
    body = {key: dict(sorted({**{t: v for t, v in prior[key].items() if t not in merged and t in population_ids},
                              **fresh[key]}.items())) for key in ("verdicts", "failures")}
    body["verdicts"] = {t: v for t, v in body["verdicts"].items() if v in FAILED}
    editions[edition] = body
    write(root, compiler, "", editions)
    return body, aside


def verify(root: Path, compiler: str, edition: str, results_files: list[Path],
           population_ids: set[str]) -> tuple[list[tuple[str, str]], int]:
    """What a failures-only compiler's files and a run disagree on, as `(the test's file, message)`, and how many tests the run
    covered: a failure with no file, a file on a test the run passes, a file whose bucket is not the run's. It is the one check
    that sees a failure no file of the tree can show; `record` makes the files agree."""
    merged, _ = select(results_files, edition, population_ids)
    previous, problems = load(root, compiler)
    if problems:
        raise ValueError("; ".join(f"{where}: {why}" for where, why in problems))
    held = ((previous or {}).get("editions") or {}).get(edition) or {"failures": {}}
    out: list[tuple[str, str]] = []
    for t, r in sorted(merged.items()):
        where = f"{DIRECTORY}/{compiler}/{edition}/{config.sidecar_name(t)}"
        have = held["failures"].get(t)
        if r["verdict"] in FAILED:
            bucket = bucket_of(r, own=True)
            if have is None:
                out.append((where, f"{edition} {t}: the run's {r['verdict']} has no file "
                                   f"(`measurements.py record --compiler {compiler}`)"))
            elif have["bucket"] != bucket:
                out.append((where, f"{edition} {t}: the file's bucket is {have['bucket']!r}, the run's is {bucket!r}"))
        elif have is not None:
            out.append((where, f"{edition} {t}: the run's {r['verdict']} keeps a file "
                               f"(`measurements.py record --compiler {compiler}` removes it)"))
    return out, len(merged)


def record(root: Path, compiler: str, edition: str, version: str, results_files: list[Path],
           population_ids: set[str], suite: set[str]) -> tuple[dict[str, Any], int, int]:
    """Write the measurement of `edition` from the population's results in run.py's results files (`select`; a test no
    file holds keeps its recorded verdict while it is in the population), and the verdicts of the tests the edition's `suite` holds
    (`generate.suite_ids`, the rule the check asks a baseline by) into the compiler's baseline, from which an entry for a test
    the suite no longer holds (one withdrawn at the edition) is dropped; return the edition's record, the number of baseline verdicts written and the number of results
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
    # the first measurement of an edition is what its count starts from; a later one never raises it
    body[OWED] = prior.get(OWED, sum(map(len, owed(body))))
    editions[edition] = body
    write(root, compiler, version, editions)
    baseline, problems = config.load_baseline(root, compiler)
    if problems:
        raise ValueError("; ".join(problems))
    verdicts = {e: dict(t) for e, t in (baseline or {}).items()}
    cleared = {t: v for t, v in body["verdicts"].items() if t in suite}
    verdicts[edition] = {**{t: v for t, v in verdicts.get(edition, {}).items() if t in suite}, **cleared}
    config.write_baseline(root, compiler, verdicts)
    return body, len(cleared), aside


def lower(root: Path, compiler: str) -> dict[str, tuple[int, int]]:
    """Lower each edition's stored count to the owed failures its record holds, never raise one: `{edition: (before, after)}`."""
    raw = readable(root, compiler)
    counts = {e: (body[OWED], min(body[OWED], sum(map(len, owed(body))))) for e, body in raw["editions"].items()}
    for e, (_, after) in counts.items():
        raw["editions"][e][OWED] = after
    write_header(root, compiler, raw["version"], raw["editions"])
    return counts


def readable(root: Path, compiler: str) -> dict[str, Any]:
    """`load`'s measurement; a missing or malformed one raises."""
    raw, problems = load(root, compiler)
    if problems or raw is None:
        raise ValueError("; ".join(f"{where}: {why}" for where, why in problems) or f"{compiler} has no measurement")
    return raw


#: What a judgement may state beside the test it is about: the fields of its adjudication, and the bucket it was read in.
JUDGEMENT_FIELDS = frozenset({"edition", "test", "bucket", "cause", "citation", DEFECTS})


def judge(root: Path, compiler: str, judgements: list[dict[str, Any]]) -> int:
    """Write each judgement `{edition, test[, bucket][, cause][, citation][, defects]}` into its test's file, and return how
    many files changed. A stated `cause` replaces the whole adjudication; without one, a stated `citation` or `defects`
    replaces that field alone. A judgement of a test with no recorded failure, of another bucket than the one recorded (the
    failure read is no longer the failure held), or that leaves a malformed entry is refused, and then nothing is written."""
    raw = readable(root, compiler)
    bad: list[str] = []
    fresh: dict[tuple[str, str], dict[str, Any]] = {}
    for j in judgements:
        edition, test = j.get("edition"), j.get("test")
        held = raw["editions"].get(edition, {"failures": {}})["failures"].get(test)
        if set(j) - JUDGEMENT_FIELDS:
            bad.append(f"{edition} {test}: a judgement holds no {', '.join(sorted(set(j) - JUDGEMENT_FIELDS))}")
        elif held is None:
            bad.append(f"{edition} {test}: no recorded failure")
        elif j.get("bucket", held["bucket"]) != held["bucket"]:
            bad.append(f"{edition} {test}: judged in the bucket {j['bucket']!r}, and the recorded bucket is {held['bucket']!r}")
        elif (edition, test) in fresh:
            bad.append(f"{edition} {test}: judged twice")
        else:
            entry = {"bucket": held["bucket"], "cause": j["cause"]} if "cause" in j else dict(held)
            entry.update({k: j[k] for k in ("citation", DEFECTS) if k in j})
            if why := failure_problem(edition, entry):
                bad.append(f"{edition} {test}: {why}")
            fresh[edition, test] = entry
    if bad:
        raise ValueError("\n  ".join([f"{len(bad)} judgement(s) refused, nothing written", *bad]))
    changed = 0
    for (edition, test), entry in fresh.items():
        body = raw["editions"][edition]
        if entry != body["failures"][test]:
            changed += 1
            config.write_entry(path_of(root, compiler) / edition / config.sidecar_name(test),
                               entry_of(body["verdicts"][test], entry))
    return changed


# ── running ──────────────────────────────────────────────────────────────────────────────────────────────────────────

def print_owed(root: Path, compiler: str, edition: str | None, listed: bool, lowered: bool) -> int:
    """The `owed` command: exit 1 when an edition holds more owed failures than its stored count."""
    if lowered:
        for e, (before, after) in lower(root, compiler).items():
            print(f"  {e}: the stored count {f'falls from {before} to {after}' if after < before else f'stays {before}'}")
    raw = readable(root, compiler)
    parts = []
    for e, body in raw["editions"].items():
        if edition not in (None, e):
            continue
        unclassified, unlinked = owed(body)
        for t in (unclassified + unlinked) if listed else ():
            print(f"  {e} {t}: {body['failures'][t]['cause']}: {body['failures'][t]['bucket']}")
        parts.append(f"{e}: {len(unclassified)} unclassified + {len(unlinked)} unlinked of {body[OWED]} allowed")
    print(f"{VERDICT}{compiler} — {' · '.join(parts)} ===")
    return 1 if over_ceiling({compiler: (raw, [])}) else 0


def main(argv: list[str]) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    sub = ap.add_subparsers(dest="command")
    rec = sub.add_parser("record", help="record a run's results as the edition's measurement")
    rec.add_argument("--compiler", required=True)
    rec.add_argument("--edition", required=True)
    rec.add_argument("--version", help="the compiler's version line, as `cobc --version` prints it (a failures-only compiler "
                                       "records none)")
    rec.add_argument("results", nargs="+", type=Path,
                     help="run.py's results.json, a later file replacing an earlier one; a whole run is fine, the "
                          "edition's population is selected from it")
    ver = sub.add_parser("verify", help="compare a run with a failures-only compiler's files; exit 1 naming each disagreement")
    ver.add_argument("--compiler", required=True, choices=sorted(FAILURES_ONLY))
    ver.add_argument("--edition", required=True)
    ver.add_argument("results", nargs="+", type=Path, help="run.py's results.json")
    rd = sub.add_parser("read", help="print a failures-only compiler's record under ROOT as JSON, `{failures, problems}`: the reader "
                                     "the manifest's `recorded-failure` comes from, which the C# runner's reading is held to")
    rd.add_argument("--root", required=True, type=Path, help="a suite root: its measurements/ directory is read")
    rd.add_argument("--compiler", default="wiseowl", choices=sorted(FAILURES_ONLY))
    owes = sub.add_parser("owed", help="the failures with no cause or no link of a compiler that records every verdict, by edition")
    owes.add_argument("--compiler", required=True)
    owes.add_argument("--edition")
    owes.add_argument("--list", action="store_true", help="name each test, with its cause and bucket")
    owes.add_argument("--lower", action="store_true", help="lower each edition's stored count to what its record holds")
    jud = sub.add_parser("judge", help="write causes, citations and links to upstream notes into the tests' files")
    jud.add_argument("--compiler", required=True)
    jud.add_argument("--from", dest="source", type=Path, required=True, metavar="FILE.json",
                     help='a list of {"edition", "test"[, "bucket"][, "cause"][, "citation"][, "defects"]}')
    args = ap.parse_args(argv)
    if args.command in ("judge", "owed"):
        try:
            if args.command == "owed":
                return print_owed(SUITE, args.compiler, args.edition, args.list, args.lower)
            changed = judge(SUITE, args.compiler, json.loads(args.source.read_text(encoding="utf-8")))
        except ValueError as e:
            print(f"{VERDICT}ERROR — {e} ===")
            return 2
        print(f"{VERDICT}JUDGED — {changed} file(s) changed ===")
        return 0
    if args.command == "read":
        measured = {args.compiler: load(args.root, args.compiler)}
        problems = [list(p) for p in measured[args.compiler][1]]
        print(json.dumps({"failures": recorded_failures(measured, args.compiler), "problems": problems, "kinds": list(FAILURE_KINDS)},
                         sort_keys=True))
        return 0
    if args.command not in ("record", "verify"):
        ap.error("a command (record, verify, read, owed or judge)")
    if args.command == "record" and (args.version is None) != (args.compiler in FAILURES_ONLY):
        ap.error(f"--version is the compiler's version line, required for a compiler that records every verdict and refused "
                 f"for {', '.join(sorted(FAILURES_ONLY))}, which records none")
    sys.path.insert(0, str(SUITE.parent / "scripts" / "spec"))
    import generate as g
    inputs, problems = g.repository_inputs()
    _, reader = g.generate(g.SUITE, inputs, problems, None, echo=False, report=False)
    if reader.refusals:   # a stale record (reader.stale) is what this recording brings up to date
        print(f"{VERDICT}ERROR — generate.py refuses the tree ===")
        return 2
    held = populations(reader.cases, inputs.schema)
    own = failure_editions(inputs.schema)
    if args.compiler in FAILURES_ONLY and args.edition not in own:
        print(f"{VERDICT}ERROR — {args.edition} is no held edition ({', '.join(sorted(own))}) ===")
        return 2
    if args.compiler not in FAILURES_ONLY and args.edition not in held:
        print(f"{VERDICT}ERROR — {args.edition} is no held edition ({', '.join(held)}) ===")
        return 2
    if args.compiler in FAILURES_ONLY:
        ids = failure_population(reader.cases, args.edition)
        if args.command == "verify":
            disagree, covered = verify(SUITE, args.compiler, args.edition, args.results, ids)
            for where, message in disagree:
                print(f"  {where}: {message}")
            print(f"{VERDICT}{'RED' if disagree else 'CURRENT'} — {args.compiler} at {args.edition}: the run covered {covered} "
                  f"of {len(ids)} tests, {len(disagree)} disagree with the files ===")
            return 1 if disagree else 0
        body, aside = record_failures(SUITE, args.compiler, args.edition, args.results, ids)
        unclassified = sum(f["cause"] == UNCLASSIFIED for f in body["failures"].values())
        print(f"{VERDICT}RECORDED — {args.compiler} at {args.edition}: {len(body['failures'])} failing test(s) of {len(ids)} "
              f"({unclassified} unclassified); {aside} result(s) of tests outside the population set aside ===")
        return 0
    ids = held[args.edition]
    body, written, aside = record(SUITE, args.compiler, args.edition, args.version, args.results, ids,
                                  g.suite_ids(reader.cases, [args.edition])[args.edition])
    by = {v: sum(x == v for x in body["verdicts"].values()) for v in config.VERDICTS}
    print(f"{VERDICT}RECORDED — {args.compiler} at {args.edition}: {len(body['verdicts'])} of {len(ids)} tests "
          f"({' · '.join(f'{v} {n}' for v, n in by.items())}), {len(body['failures'])} bucketed, "
          f"{written} cleared verdict(s) in the baseline; {aside} result(s) of tests outside the population set aside ===")
    unclassified, unlinked = owed(body)
    if len(unclassified) + len(unlinked) > body[OWED]:
        print(f"  {args.edition} holds {len(unclassified)} failure(s) with no cause and {len(unlinked)} with no link, and may "
              f"hold {body[OWED]}: judge the new ones (`measurements.py judge`)")
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main(sys.argv[1:]))
