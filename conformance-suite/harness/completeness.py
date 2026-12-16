#!/usr/bin/env python3
"""The completeness report: per edition, each inventory row counted once under the first witness kind that holds
(DESIGN-conformance-suite.md section 4.1, kb/Work PB4688).

    python conformance-suite/harness/completeness.py     # the report of the repository's tree, printed

`generate.py` writes it to `suites/completeness.json` and prints it (`generate.py --out DIR --report`); this module is the one
home of the figures and takes the parsed tests and the generator's inputs, so it reads no header and runs no compiler.

An edition whose own text is held is counted on that text's catalog by `obligations.py`'s witness kinds. Every other edition is
counted on the newest edition's rows banded at it, once under the first of: documented non-support, suite, determination,
derivation, WiseOwl-only, none, and the report adds the axes of section 4.1 to each:

  wiseowl-only-split   the rows only WiseOwl's own tests witness, by what witnesses them: a `cases/` or `wiseowl/` test that
                       accepts at the edition and none that refuses it (`positive-only`), both (`positive-and-negative`), only
                       a test the edition refuses or flags (`negative-only`), a test of another edition alone
                       (`other-edition-only`), only an xUnit test (`xunit-only`), no
                       reference at all (`no-reference`).
  polarity             the obligation of a row is its kind's (`obligations.owed`): a row that owes an accepted and a flagged test
                       (an FMT row, and an SR row with `restricts: yes` `identified-as` a syntax rule) is counted by which
                       it has (`both`, `accepted-only`, `negative-only`, `neither`), and a row that owes an accepted test alone
                       by whether it has one. Only the rows a program can observe are counted.
  exception            the rows that owe a test observing the exception condition their rule sets (an AR row with
                       `sets-exception: yes`, from 2002: `obligations.owed`), by whether an accepted test observes one
                       (`observed`, `unobserved`).
  newly-measured       the unmet observable rows that a measuring slice added (`measured-scope.json`: S13, S14, S19, S20,
                       decision 16), apart from the regression the other rows measure. A slice's rows are listed there by id
                       when it lands; until one does the axis is empty.
"""
from __future__ import annotations

import json
import sys
from pathlib import Path
from typing import Any, Iterable

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.append(str(HERE.parents[1] / "scripts"))  # scripts/, for standard_streams
import obligations  # noqa: E402  (this directory's: the held editions' row obligations and witnesses)
from standard_streams import ensure_utf8  # noqa: E402

#: The witness kinds of an edition counted on the newest rows, in the order a row is counted under the first that holds (§4.1).
WITNESS_KINDS = ("documented-non-support", "suite", "determination", "derivation", "wiseowl-only", "none")
NON_SUPPORT = obligations.NON_SUPPORT
#: The `wiseowl-only` row's split, in the order a row falls under the first that holds.
WISEOWL_ONLY = ("positive-only", "positive-and-negative", "negative-only", "other-edition-only", "xunit-only", "no-reference")
#: What a row that owes an accepted and a flagged test has of them.
POLARITY_BOTH = ("both", "accepted-only", "negative-only", "neither")
#: What a row that owes a test observing its exception condition has of it.
EXCEPTION = ("observed", "unobserved")
MEASURED_SCOPE = "measured-scope.json"
#: The `test-ref` schemes (inventory-schema.json `test-ref.forms`) of an xUnit test.
XUNIT_SCHEMES = frozenset({"unit", "conformance-test", "repo-drift"})


def negative_at(case: Any, diagnostics: dict[str, dict[str, Any]], edition: str) -> bool:
    """Does the test refuse or flag at `edition`: the negative half of a row's polarity (a test the suite flags, or WiseOwl refuses)."""
    return obligations.refused_at(case, diagnostics, edition)


def wiseowl_only_kind(refs: Iterable[str], tests: list[Any], diagnostics: dict[str, dict[str, Any]], edition: str) -> str:
    """The first of WISEOWL_ONLY a row that only WiseOwl's own witnesses fall under at `edition`.

    `refs` are its `test-ref` references; `tests` the tests whose header names it."""
    positive = any(edition in c.accept for c in tests)
    negative = any(negative_at(c, diagnostics, edition) for c in tests)
    if positive and negative:
        return "positive-and-negative"
    if positive:
        return "positive-only"
    if negative:
        return "negative-only"
    if tests:
        return "other-edition-only"
    schemes = {ref.partition(":")[0] for ref in refs}
    if schemes & XUNIT_SCHEMES:
        return "xunit-only"
    return "no-reference"


def polarity_of(owes: tuple[str, ...], tests: list[Any], diagnostics: dict[str, dict[str, Any]], edition: str) -> tuple[str, str]:
    """`(group, outcome)` of one observable row: `owes-both` with one of POLARITY_BOTH, or `owes-accepted` with
    `witnessed` or `unwitnessed`."""
    positive = any(edition in c.accept for c in tests)
    if "flagged" in owes:
        negative = any(negative_at(c, diagnostics, edition) for c in tests)
        return "owes-both", ("both" if positive and negative else "accepted-only" if positive
                             else "negative-only" if negative else "neither")
    return "owes-accepted", "witnessed" if positive else "unwitnessed"


def exception_of(owes: tuple[str, ...], tests: list[Any], edition: str) -> str | None:
    """Of a row that owes a test observing the exception condition its rule sets (an AR row, `obligations.owed`): `observed`
    when a test that accepts at `edition` observes an exception condition (`Case.observes_at`), else `unobserved`; None for
    a row that owes none."""
    if "exception" not in owes:
        return None
    return "observed" if any(edition in c.accept and c.observes_at is not None for c in tests) else "unobserved"


def load_measured(path: Path, row_ids: set[str]) -> tuple[dict[str, tuple[str, ...]], list[tuple[str, str]]]:
    """measured-scope.json: slice -> the ids of the rows it added, and its problems (a file name and the refusal)."""
    if not path.is_file():
        return {}, []
    problems: list[tuple[str, str]] = []
    out: dict[str, tuple[str, ...]] = {}
    for entry in json.loads(path.read_text(encoding="utf-8")).get("measured", []):
        name, rows = entry.get("slice"), entry.get("rows")
        if not isinstance(name, str) or not isinstance(rows, list) or not all(isinstance(r, str) for r in rows):
            problems.append((path.name, f"an entry names its `slice` and lists the `rows` it added: {entry!r}"))
            continue
        if name in out:
            problems.append((path.name, f"slice {name} is listed twice"))
        if unknown := sorted(set(rows) - row_ids):
            problems.append((path.name, f"slice {name} lists rows that are no inventory row: {unknown[:3]}"))
        out[name] = tuple(rows)
    return out, problems


def build(cases: list[Any], inputs: Any) -> dict[str, dict[str, Any]]:
    """Per edition, the inventory rows of that edition counted by witness kind, and the suite's own measure."""
    suite_rules = {e: set() for e in inputs.editions}
    wiseowl_rules = {e: set() for e in inputs.editions}
    named: dict[str, list[Any]] = {}
    for c in cases:
        for e in set(c.accept) | set(c.flag.at if c.flag else ()):
            (suite_rules if c.cleared_at(e) else wiseowl_rules)[e].update(c.rules)
        for rule in c.rules:
            named.setdefault(rule, []).append(c)
    added = {rid: name for name, rows in inputs.measured.items() for rid in rows}
    report: dict[str, dict[str, Any]] = {}
    schema = inputs.schema
    split_refs = lambda row: schema.split(row.get("test-ref", ""), schema.test_ref_sep)  # noqa: E731
    for e in inputs.editions:
        # An edition whose own text is held is counted on that text's catalog, split by what witnesses each row (§4.1,
        # obligations.py), never on the newest edition's rows banded at it: the 85 suite is the 1985 rows' (revision 4).
        catalog = [row for rule_id, row in inputs.rows.items() if rule_id in inputs.older and inputs.older[rule_id].spelling == e]
        if catalog:
            report[e] = obligations.counts(obligations.classify(
                catalog, cases, diagnostics=inputs.diagnostics, determined=inputs.determined, derived=inputs.derived,
                test_refs=split_refs, edition=e, implementor_only=inputs.implementor_only,
                departure_closed=inputs.departure_closed))
            continue
        counts: dict[str, Any] = dict.fromkeys(WITNESS_KINDS, 0)
        split = dict.fromkeys(WISEOWL_ONLY, 0)
        polarity: dict[str, dict[str, int]] = {"owes-accepted": {"witnessed": 0, "unwitnessed": 0},
                                              "owes-both": dict.fromkeys(POLARITY_BOTH, 0)}
        exception = dict.fromkeys(EXCEPTION, 0)
        measured: dict[str, dict[str, int]] = {}
        for rule_id, row in inputs.rows.items():
            # The newest edition's rows, banded: an older edition's rules are counted by its own view (inventory_view.py
            # --summary), never a second time here beside the newer rules their KEPT records carry into.
            if rule_id in inputs.older or e not in inputs.band(rule_id):
                continue
            tests = named.get(rule_id, [])
            if row.get("verdict") == NON_SUPPORT:
                kind = "documented-non-support"
            elif rule_id in suite_rules[e]:
                kind = "suite"
            elif inputs.determined(row):
                kind = "determination"
            elif inputs.derived(row):
                kind = "derivation"
            elif rule_id in wiseowl_rules[e] or any(schema.is_spec_derived(r) for r in split_refs(row)):
                kind = "wiseowl-only"
                split[wiseowl_only_kind(split_refs(row), tests, inputs.diagnostics, e)] += 1
            else:
                kind = "none"
            counts[kind] += 1
            if kind in ("documented-non-support", "derivation"):
                continue   # no program observes them: no polarity, no scope to measure
            owes = obligations.owed(row, e)
            group, outcome = polarity_of(owes, tests, inputs.diagnostics, e)
            polarity[group][outcome] += 1
            if observed := exception_of(owes, tests, e):
                exception[observed] += 1
            if rule_id in added and kind not in ("suite", "determination"):
                slot = measured.setdefault(added[rule_id], {"rows": 0, "unmet": 0})
                slot["unmet"] += 1
        for rule_id, name in added.items():
            if e in inputs.band(rule_id) and rule_id not in inputs.older:
                measured.setdefault(name, {"rows": 0, "unmet": 0})["rows"] += 1
        counts["rows"] = sum(counts[k] for k in WITNESS_KINDS)
        counts["observable"] = counts["rows"] - counts["documented-non-support"] - counts["derivation"]
        counts["wiseowl-only-split"] = split
        counts["polarity"] = polarity
        counts["exception"] = exception
        counts["newly-measured"] = measured
        report[e] = counts
    return report


def print_report(report: dict[str, dict[str, Any]]) -> None:
    print("=== COMPLETENESS, by witness kind (DESIGN-conformance-suite.md section 4) ===")
    head = ["edition", "rows", *WITNESS_KINDS]
    widths = [max(len(h), 5) for h in head]
    print("  " + "  ".join(f"{h:>{w}}" for h, w in zip(head, widths)))
    for e, c in report.items():
        if "unmet" not in c:
            cells = [e, str(c["rows"]), *(str(c[k]) for k in WITNESS_KINDS)]
            print("  " + "  ".join(f"{v:>{w}}" for v, w in zip(cells, widths)))
    for e, c in report.items():
        if "unmet" in c:  # a held edition's own catalog (obligations.py)
            print(f"  {e}'s own catalog, {c['rows']} rows, by witness: " + ", ".join(f"{k} {c[k]}" for k in obligations.WITNESS))
            print(f"  suite measure at {e}: {c['suite'] + c['determination']} of the {c['observable']} observable rows have a "
                  f"cleared test; {c['unmet']} do not: {c['accepted-uncleared']} only an uncleared accepted test, "
                  f"{c['wiseowl-tree-only']} only a test of the wiseowl/ tree, {c['refusal-only']} only a refusal test, "
                  f"{c['header-omits'] + c['shared-test'] + c['no-test']} named by no header")
            continue
        print(f"  suite measure at {e}: {c['suite']} of the {c['observable']} rows a program can observe are "
              f"witnessed by a suite test; documented non-support ({c['documented-non-support']}) is unwitnessed "
              f"until implemented")
        print(f"    WiseOwl-only {c['wiseowl-only']}: " + ", ".join(f"{k} {v}" for k, v in c["wiseowl-only-split"].items()))
        both, one = c["polarity"]["owes-both"], c["polarity"]["owes-accepted"]
        print(f"    polarity: owing accepted and flagged " + ", ".join(f"{k} {v}" for k, v in both.items())
              + f"; owing accepted {one['witnessed']} witnessed, {one['unwitnessed']} not")
        ex = c["exception"]
        print(f"    exception condition: {ex['observed'] + ex['unobserved']} rows owe a test observing it, "
              f"{ex['observed']} observed, {ex['unobserved']} not")
        for name, m in c["newly-measured"].items():
            print(f"    newly measured by {name}: {m['unmet']} of {m['rows']} rows unmet")


def main() -> int:
    import generate as g
    inputs, problems = g.repository_inputs()
    _, reader = g.generate(g.SUITE, inputs, problems, None, echo=False, report=False)
    if reader.refusals:
        print("generate.py refuses the tree; run `generate.py --check` and fix it first")
        return 1
    print_report(build(reader.cases, inputs))
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
