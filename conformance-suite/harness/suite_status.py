#!/usr/bin/env python3
"""The status line of one edition's suite: how far it is from complete (DESIGN-conformance-suite.md §8 Stage 0, kb/Work PB6047).

    python conformance-suite/harness/suite_status.py --edition 85

Seven terms, each read from its own tool and each a count of what is still owed (the NIST and awaiting terms are `n/a` at an edition
CCVS85 does not test, `crosswalk.applies`):

    rows            observable catalog rows no cleared test witnesses              obligations.py (PB6048)
    points          coverage points no test credits                                coverage.py `unmet(edition)` (PB6050)
    NIST            units that need an authored witness (open, unenumerated,       crosswalk.py `unmet(edition)` (PB6049)
                    or an observable row no cleared test witnesses)
    awaiting        NIST units whose only unmet rows are documented non-support that waits on work (a closed departure is met):   crosswalk.py `awaiting(edition)` (PB4696, PB7229)
                    no test can be authored until WiseOwl implements the row
    second compiler tests with no recorded verdict + failures with no cause       measurements.py (PB6054)
    wiseowl         the tests WiseOwl fails, each with its failure record, printed     measurements.py (PB7195)
    failures        `wiseowl failures N (unclassified M)`: a test it fails does not clear, so all N are
                    owed whatever their cause, and M of them have no cause decided (kb/Work PB7194's triage)
    transcription   the rows of the edition's text-layer diff left for a reader    TEXT-LAYER-DIFF-<edition>.json, read by
                    (kb/Work PB6135, PB6051's closing measure)                     text_layer_diff.py (PB6791)

`suite_slices.py` splits the rows, points, NIST and awaiting terms among the 85 suite's content slices (kb/Work PB7071).

Beside the terms it prints the edition's strength (`strength.py`): how many of the witnessed rows a test is read to show. That is no
term of the line.

A term whose tool does not exist yet prints UNMEASURED, never 0. A tool that exists and cannot answer fails loudly
(exit 2): so does a text-layer result that is not committed or no longer matches its inputs (STALE). The line reads `=== SUITE 85: COMPLETE ===` only when every term is a number and every number is zero;
otherwise `=== SUITE 85: INCOMPLETE ...` with each term, and exit status 1.
"""
from __future__ import annotations

import argparse
import importlib
import json
import sys
from pathlib import Path
from typing import Any, Callable

HERE = Path(__file__).resolve().parent
SUITE = HERE.parent
REPO = SUITE.parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(REPO / "scripts" / "spec"))
sys.path.append(str(Path(__file__).resolve().parents[2] / "scripts"))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402

UNMEASURED = "UNMEASURED"
#: A term that is no term of the edition (NIST at an edition CCVS85 does not test): neither owed nor unmeasured, so it neither fails the line nor reads 0.
NOT_APPLICABLE = "n/a"
#: edition -> the edition its transcription's text-layer diff measures (a key of text_layer_diff.RUNS)
TRANSCRIPTIONS = {"85": 1985, "2002": 2002}
#: the second-compiler measurement's compiler (adapters/<compiler>.json), read for every edition it records
SECOND_COMPILER = "gnucobol"
#: the compiler whose own failures are recorded (measurements.py, kb/Work PB7195)
OWN_COMPILER = "wiseowl"
FAILURES = "wiseowl failures"
#: the count the status line prints in brackets after the FAILURES term; a term of the dict beside the six, never one of TERMS
UNCLASSIFIED = "wiseowl unclassified"
TERMS = ("rows", "points", "NIST", "awaiting", "second compiler", FAILURES, "transcription")


class StatusError(Exception):
    """An input a tool cannot resolve: the status line fails loudly rather than print a number it cannot stand behind."""


def module_term(module: str, edition: str, root: Path, function: str = "unmet") -> int | str:
    """A term another tool owns: UNMEASURED while `<root>/harness/<module>.py` does not exist or its `measures(edition)` says
    it cannot yet measure the edition, NOT_APPLICABLE when its `applies(edition)` says the term is none of the edition's, else
    its `<function>(edition)`."""
    if not (root / "harness" / f"{module}.py").is_file():
        return UNMEASURED
    mod = importlib.import_module(module)
    if (applies := getattr(mod, "applies", None)) is not None and not applies(edition):
        return NOT_APPLICABLE
    if (measures := getattr(mod, "measures", None)) is not None and not measures(edition):
        return UNMEASURED
    count = getattr(mod, function, None)
    if not callable(count):
        raise StatusError(f"harness/{module}.py exists but defines no {function}(edition): the status line cannot read its term")
    n = count(edition)
    if not isinstance(n, int) or n < 0:
        raise StatusError(f"{module}.{function}({edition!r}) returned {n!r}, not a count")
    return n


def transcription_term(run: Any | None) -> int | str:
    """What the edition's text-layer diff leaves for a reader (`text_layer_diff.left_for_a_reader`, the count its
    `--check --require-zero` closes on: kb/Work PB6135, PB6791); UNMEASURED for an edition the diff does not measure.
    `run` is the edition's `text_layer_diff.Run`: its committed `result` and the inputs that result is bound to. A result
    not committed, or STALE against its inputs, fails loudly: a count measured from other text is not this text's."""
    if run is None:
        return UNMEASURED
    import text_layer_diff
    if not run.result.is_file():
        raise StatusError(f"{run.result.name} is not committed: measure it with {run.rerun}")
    result = json.loads(run.result.read_text(encoding="utf-8"))
    changed = text_layer_diff.stale(run, result)
    if changed:
        raise StatusError(f"{run.result.name} is STALE ({', '.join(changed)} changed since it was measured): re-run {run.rerun}")
    return text_layer_diff.left_for_a_reader(result)


def transcription_run(edition: str) -> Any | None:
    """The `text_layer_diff.Run` of an edition's transcription; None for an edition the diff does not measure."""
    if edition not in TRANSCRIPTIONS:
        return None
    import text_layer_diff
    return text_layer_diff.RUNS[TRANSCRIPTIONS[edition]]


def second_compiler_term(root: Path, edition: str, population: set[str]) -> int:
    import measurements
    m = measurements.unmet(root, SECOND_COMPILER, edition, population)
    return m["unrecorded"] + m["unclassified"]


def own_failures(root: Path, edition: str) -> dict[str, Any]:
    import measurements
    return measurements.failure_counts(root, OWN_COMPILER, edition)


def verdict_line(edition: str, terms: dict[str, int | str]) -> str:
    if all(v == NOT_APPLICABLE or (isinstance(v, int) and v == 0) for v in terms.values()):
        return f"=== SUITE {edition}: COMPLETE ==="
    parts = " · ".join(f"{name} {terms[name]}" + (f" (unclassified {terms[UNCLASSIFIED]})" if name == FAILURES and UNCLASSIFIED in terms else "")
                       for name in TERMS)
    return f"=== SUITE {edition}: INCOMPLETE — {parts} ==="


def status(edition: str, *, rows: Callable[[], dict[str, int]], population: Callable[[], set[str]],
           root: Path = SUITE, transcription: Any | None = None) -> tuple[dict[str, int | str], dict[str, str]]:
    """The seven terms of `edition` (and the unclassified count its FAILURES term prints beside it) and a line of detail for each."""
    counts = rows()
    terms: dict[str, int | str] = {"rows": counts["unmet"]}
    detail = {"rows": f"{counts['unmet']} of {counts['observable']} observable rows have no cleared test "
                      f"(accepted-uncleared {counts['accepted-uncleared']}, wiseowl-tree-only {counts['wiseowl-tree-only']}, refusal-only {counts['refusal-only']}, "
                      f"other-edition-only {counts['other-edition-only']}, header-omits {counts['header-omits']}, "
                      f"shared-test {counts['shared-test']}, no-test {counts['no-test']})"}
    terms["points"] = module_term("coverage", edition, root)
    terms["NIST"] = module_term("crosswalk", edition, root)
    terms["awaiting"] = module_term("crosswalk", edition, root, "awaiting")
    ids = population()
    terms["second compiler"] = second_compiler_term(root, edition, ids)
    import measurements
    m = measurements.unmet(root, SECOND_COMPILER, edition, ids)
    detail["second compiler"] = (f"{m['unrecorded']} of {m['population']} tests have no {SECOND_COMPILER} verdict, "
                                 f"{m['unclassified']} recorded failures have no cause")
    own = own_failures(root, edition)
    terms[FAILURES], terms[UNCLASSIFIED] = own["failures"], own["unclassified"]
    detail[FAILURES] = (f"{own['failures']} tests have a {OWN_COMPILER} failure record, {own['unclassified']} of them "
                        f"unclassified ({len(own['unparsed'])} fail in translation and credit no points)")
    terms["transcription"] = transcription_term(transcription)
    why = {"points": ("coverage.py (PB6050) does not exist yet" if not (root / "harness" / "coverage.py").is_file() else
                      f"the general-format catalog (points.py) does not read the {edition} text yet"),
           "NIST": "crosswalk.py (PB6049) does not exist yet",
           "awaiting": "crosswalk.py (PB6049) does not exist yet",
           "transcription": "the text-layer diff does not measure this edition (PB6135)"}
    for name in why:
        detail[name] = (f"{UNMEASURED}: {why[name]}" if terms[name] == UNMEASURED else
                        f"{NOT_APPLICABLE}: NIST CCVS85 tests the 1985 standard alone" if terms[name] == NOT_APPLICABLE else f"{terms[name]} owed")
    if terms["points"] != UNMEASURED and (argued := module_term("coverage", edition, root, "argued_upheld")):
        detail["points"] += f" ({argued} argued, upheld)"
    return terms, detail


def measure(edition: str) -> tuple[dict[str, int | str], dict[str, str]]:
    """The terms and detail of `edition`, read from the repository's own tools; raises StatusError, RuntimeError or ValueError
    where a tool cannot answer."""
    import measurements
    import obligations
    facts, cases, inputs = obligations.facts_of_repository(edition)
    held = measurements.populations(cases, inputs.schema)
    if edition not in held:
        raise StatusError(f"{edition} is no held edition ({', '.join(held)})")
    return status(edition, rows=lambda: obligations.counts(facts), population=lambda: held[edition],
                  transcription=transcription_run(edition))


def main(argv: list[str]) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--edition", required=True, help="the edition's spelling, as 85")
    args = ap.parse_args(argv)
    try:
        terms, detail = measure(args.edition)
    except (StatusError, RuntimeError, ValueError) as e:
        print(f"=== SUITE {args.edition}: ERROR — {e} ===")
        return 2
    for name in TERMS:
        print(f"  {name:<16} {detail[name]}")
    import strength
    print(f"  {'(strength)':<16} {strength.summary(strength.repository().strengths(args.edition))}")
    line = verdict_line(args.edition, terms)
    print(line)
    return 0 if line == f"=== SUITE {args.edition}: COMPLETE ===" else 1


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main(sys.argv[1:]))
