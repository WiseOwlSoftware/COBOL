#!/usr/bin/env python3
"""One edition's catalog: its row obligations and what witnesses each row (DESIGN-conformance-suite.md §6.1, §8 Stage 0, kb/Work PB6048).

    python conformance-suite/harness/obligations.py                    [--edition 2002]  # one edition's rows by witness (default 85), one verdict line
    python conformance-suite/harness/obligations.py --repair-headers   # add each omitted row to the header of its test

§6.1 cut to a row of the edition's catalog (the examples read 1985; at 2002 the same cuts apply, the 2002 rows' ids `2002-<kind>-<clause>`): a GR, RV or AR row owes an accepted test whose output shows the rule's effect; an SR row owes an
accepted test of the legal form (the refused program a restriction owes is `strength.py`'s count, §6.1.1, and opens no row here);
an FMT row owes an accepted test and every coverage point (the points are PB6050's, so this module reports the
accepted-test half and `suite_status.py` reads the points term from its own tool). Each row is counted ONCE, under the
first witness kind that holds:

    closed-departure     the row's verdict is DOCUMENTED-NON-SUPPORT and a landed owner decision closes the departure for good
                         (`closed-departures.json`, kb/Work PB7229): nothing to observe, and nothing will ever implement it
    non-support          the row's verdict is DOCUMENTED-NON-SUPPORT: nothing to observe until implemented
    suite                a test of the suite (a cleared test) that accepts at the edition names the row in its header `rules`
    determination        a DOC row docs/CONFORMANCE.md determines (§7 a 2023 Annex A.1 item, §2 an A.3 item, §5 an
                         A.4 module, §10 to §14 an item of an older edition's annex; `Schema.determined`)
    derivation           a standing derivation settles the row (no test owed)
    implementor-only     every effect a program can show of the row is the implementor's choice, so no portable test can
                         witness it: the row is ruled so in `implementor-only.json` (the 1985 citation that leaves the effect
                         to the implementor, the argument, and an UPHELD refuter record), and a test of either tree that
                         accepts it at the edition, or that WiseOwl refuses there, pins WiseOwl's own choice (a ruled row with no
                         such test is refused: nothing would pin it). An entry that names tests in `refusal` rules the
                         accepted form alone: those tests, programs illegal under every choice, show the rest of the rule,
                         and each must name the row and be refused at the edition (kb/Work PB9010)
    accepted-uncleared   a `cases/` test that accepts at the edition names it, none of them cleared yet (Stage 2 clears them)
    wiseowl-tree-only    only accepted-at-the-edition tests of the `wiseowl/` tree name it: that tree joins no suite
                         (`generate.Case.in_suite`), so no clearing pass can witness the row; it needs a `cases/` test
                         (an authoring obligation, Stage 3, kb/Work PB6104)
    refusal-only         only tests WiseOwl refuses or the suite flags at the edition name it: no accepted test yet
    other-edition-only   only tests with no behaviour at the edition name it
    header-omits         no header names it, and its inventory `test-ref` names a `cases/` test that accepts at the edition ALONE
                         whose header omits it: a header to repair (`--repair-headers`), never an authoring task
    shared-test          no header names it, and the `test-ref` `cases/` tests that accept at the edition accept another edition too: a 1985
                         row's test runs at the edition alone (§12.1, and the generator refuses a test accepted outside its rules'
                         bands), so the row needs a test of that edition alone, an authoring obligation (Stage 3)
    no-test           no header names it and no `test-ref` `cases/` test accepts at the edition (a `wiseowl/` test does not count,
                         it can never join a suite): an authoring obligation (Stage 3)

The module takes the parsed tests and the inventory's rows and returns facts; `generate.py` stays the one reader of
headers. `suite_status.py` reads the rows term from `classify`.
"""
from __future__ import annotations

import argparse
import functools
import json
import re
import sys
from dataclasses import dataclass
from pathlib import Path
from typing import Any, Callable, Iterable

HERE = Path(__file__).resolve().parent
SUITE = HERE.parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(SUITE.parent / "scripts" / "spec"))
sys.path.append(str(Path(__file__).resolve().parents[2] / "scripts"))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402
import inventory_view  # noqa: E402  (scripts/spec: the one view of a held edition's rows)
import lineage  # noqa: E402  (scripts/spec: the continuation of an older edition's rule)

#: The witness kinds in the order a row is counted under the first that holds.
WITNESS = ("closed-departure", "non-support", "suite", "determination", "derivation", "implementor-only", "accepted-uncleared",
           "wiseowl-tree-only", "refusal-only", "other-edition-only", "header-omits", "shared-test", "no-test")
#: The kinds that owe no suite test: a row no program can observe yet, one a derivation settles, and one whose every
#: observable effect is the implementor's (WiseOwl's own test pins that choice; no portable test can show it).
UNOBSERVABLE = frozenset({"closed-departure", "non-support", "derivation", "implementor-only"})

#: §6.1's row kinds (DOC rows are the later editions' only). A kind this table lacks is refused, never given a default obligation.
OBLIGATION = {
    "GR": "accepted test whose output shows the rule's effect",
    "RV": "accepted test whose output shows the rule's effect",
    "AR": "accepted test whose output shows the rule's effect",
    "SR": "accepted test of the legal form",
    "FMT": "accepted test and every coverage point",
    "DOC": "a test per value the row enumerates, otherwise the determination docs/CONFORMANCE.md carries",
}
NON_SUPPORT = "DOCUMENTED-NON-SUPPORT"
#: The editions with no EC-ARGUMENT-FUNCTION: an argument rule's violation sets it from 2002 (§2002:15.2, §2023:15.3);
#: the 1985 standard, with its 1989 intrinsic-function amendment, leaves the result undefined, so no test observes it.
NO_ARGUMENT_EXCEPTION = frozenset({"85"})


def owed(row: dict[str, Any], edition: str) -> tuple[str, ...]:
    """What a row owes at `edition` (§6.1), from its kind and, on a 2023 row, its row fields (kb/Work PB4688, PB6925):

        accepted      a test that accepts at the edition and whose output shows the rule's effect (GR, RV, AR, SR, FMT)
        flagged       a test the edition refuses: an FMT row, and an SR row with `restricts: yes` `identified-as: syntax-rule`
        points        every coverage point of an FMT row (`coverage.py`; the points are PB6050's)
        value:<v>     a test per value a DOC row `enumerates`
        determination the determination docs/CONFORMANCE.md carries, for a DOC row that enumerates no value
        exception     a test that observes the exception condition the rule sets: an AR row with `sets-exception: yes`, at
                      an edition that has EC-ARGUMENT-FUNCTION (from 2002: NO_ARGUMENT_EXCEPTION)

    A row of an older held edition's catalog has no row fields: its SR row owes an accepted test alone, its FMT row an
    accepted test and its points (a restriction's refused program is `strength.py`'s count, §6.1.1), and its AR row the accepted test
    alone. A kind this lacks is refused."""
    kind = row.get("kind")
    if kind not in OBLIGATION:
        raise ValueError(f"{row.get('rule-id')}: row kind {kind!r} has no obligation in §6.1 (obligations.OBLIGATION)")
    fields = "restricts" in row
    if kind == "SR":
        flagged = fields and row["restricts"] == "yes" and row.get("identified-as") == "syntax-rule"
        return ("accepted", "flagged") if flagged else ("accepted",)
    if kind == "FMT":
        return ("accepted", "flagged", "points") if fields else ("accepted", "points")
    if kind == "DOC":
        values = row.get("enumerates", "none")
        return tuple(f"value:{v}" for v in values.split(",")) if values not in ("", "none") else ("determination",)
    if kind == "AR" and row.get("sets-exception") == "yes" and edition not in NO_ARGUMENT_EXCEPTION:
        return ("accepted", "exception")
    return ("accepted",)
#: The one tree whose tests can join a per-edition suite (`generate.Case.in_suite` requires it); the `wiseowl/` tree never does.
SUITE_TREE = "cases"
CONFORMANCE_REF = "conformance:"
MARGIN = {"fixed": 72, "free": 100}  # a wrapped header line stays inside margin R (fixed) or well inside 255 (free)
CONTINUATION = "    "  # generate.CONTINUATION: the indent that marks a field's continuation line


@dataclass(frozen=True)
class RowFacts:
    rule_id: str
    kind: str
    obligation: str
    witness: str
    #: the tests whose header names the row
    tests: tuple[str, ...]
    #: for `header-omits`: the accepted-at-the-edition tests of the row's `test-ref` whose header must name it
    repair: tuple[str, ...] = ()
    #: what the row owes (`owed`)
    owes: tuple[str, ...] = ()


def accepts(case: Any, edition: str) -> bool:
    return edition in case.accept


def refused_at(case: Any, diagnostics: dict[str, dict[str, Any]], edition: str) -> bool:
    """Does the suite flag the test at `edition`, or does WiseOwl refuse it there (§3.2)?"""
    if case.flag is not None and edition in case.flag.refused_at:
        return True
    return edition in diagnostics.get(case.test_id, {}).get("refuse-at", ())


def classify(rows: Iterable[dict[str, Any]], cases: Iterable[Any], *, diagnostics: dict[str, dict[str, Any]],
             determined: Callable[[dict[str, Any]], bool], derived: Callable[[dict[str, Any]], bool],
             test_refs: Callable[[dict[str, Any]], list[str]], edition: str = "85",
             implementor_only: Callable[[dict[str, Any]], bool] = lambda row: False,
             refusal_beside: Callable[[dict[str, Any]], Iterable[str]] = lambda row: (),
             departure_closed: Callable[[dict[str, Any]], bool] = lambda row: False,
             continues: Callable[[dict[str, Any]], Iterable[str]] = lambda row: ()) -> list[RowFacts]:
    """Every row of one edition's catalog with its obligation and its witness kind (the module docstring). A row ruled
    `implementor-only` that no test names at the edition is refused (ValueError): the ruling stands in for the portable
    test only beside the test that pins WiseOwl's choice, and a count that hid the missing pin is no measure. The pin is a
    test of either tree that accepts the row at the edition or that WiseOwl refuses there: a choice of the implementor's
    is WiseOwl's own, so its test belongs to the `wiseowl/` tree as readily as to `cases/`, and refusing a form the
    implementor may decline (ENTER) is a choice a refusal test pins.

    `continues` names, for a row, the rules of an older edition the row continues (the rule lineage, DESIGN-conformance-suite.md
    §3.5: `continuation`). A test of such a rule that accepts at the edition names the row as well: the test is the older rule's,
    placed at the edition because the rule stands there unchanged. It clears the row only where it is cleared AT THE EDITION
    (`Case.cleared_at`): a test cleared at the older edition alone, or one WiseOwl fails here, credits nothing."""
    cases = list(cases)
    by_id = {c.test_id: c for c in cases}
    named: dict[str, list[Any]] = {}
    for c in cases:
        for rule in c.rules:
            named.setdefault(rule, []).append(c)
    out: list[RowFacts] = []
    for row in rows:
        rule_id, kind, owes = row["rule-id"], row["kind"], owed(row, edition)   # owed refuses a kind §6.1 gives no obligation
        tests = list(named.get(rule_id, []))
        for older_rule in continues(row):
            tests += [c for c in named.get(older_rule, []) if accepts(c, edition) and c not in tests]
        accepted = [c for c in tests if accepts(c, edition)]
        repair: tuple[str, ...] = ()
        if row.get("verdict") == NON_SUPPORT:
            witness = "closed-departure" if departure_closed(row) else "non-support"
        elif any(c.cleared_at(edition) for c in accepted):
            witness = "suite"
        elif determined(row):
            witness = "determination"
        elif derived(row):
            witness = "derivation"
        elif implementor_only(row):
            if not accepted and not any(refused_at(c, diagnostics, edition) for c in tests):
                raise ValueError(f"{rule_id} is ruled implementor-only, but no test that accepts it at {edition}, or "
                                 f"that WiseOwl refuses there, names it to pin WiseOwl's choice")
            refused = {c.test_id for c in tests if refused_at(c, diagnostics, edition)}
            if lacking := [t for t in refusal_beside(row) if t not in refused]:
                raise ValueError(f"{rule_id} is ruled implementor-only beside refusal tests, but no test {', '.join(lacking)} "
                                 f"names the row and is refused at {edition}")
            witness = "implementor-only"
        elif any(c.tree == SUITE_TREE for c in accepted):
            witness = "accepted-uncleared"
        elif accepted:
            witness = "wiseowl-tree-only"
        elif any(refused_at(c, diagnostics, edition) for c in tests):
            witness = "refusal-only"
        elif tests:
            witness = "other-edition-only"
        else:
            # a `wiseowl/` test is no witness and no header to repair: that tree joins no suite (PB6104)
            at_edition = {tid for tid in map(_test_id_of, test_refs(row))
                     if tid in by_id and by_id[tid].tree == SUITE_TREE and accepts(by_id[tid], edition)}
            repair = tuple(sorted(tid for tid in at_edition if tuple(by_id[tid].accept) == (edition,)))
            witness = "header-omits" if repair else "shared-test" if at_edition else "no-test"
        out.append(RowFacts(rule_id, kind, OBLIGATION[kind], witness, tuple(sorted(c.test_id for c in tests)), repair,
                            owes))
    return out


def _test_id_of(ref: str) -> str | None:
    """The test id a `conformance:<path>/<id>` reference names, None for any other reference kind."""
    return ref[len(CONFORMANCE_REF):].rsplit("/", 1)[-1] if ref.startswith(CONFORMANCE_REF) else None


def counts(facts: Iterable[RowFacts]) -> dict[str, int]:
    """Rows per witness kind, plus `rows` and `observable` (the rows a program can observe and no derivation settles)
    and `unmet` (the observable rows no cleared test witnesses yet: the rows term of the status line)."""
    c = dict.fromkeys(WITNESS, 0)
    for f in facts:
        c[f.witness] += 1
    c["rows"] = sum(c[k] for k in WITNESS)
    c["observable"] = c["rows"] - sum(c[k] for k in UNOBSERVABLE)
    c["unmet"] = c["observable"] - c["suite"] - c["determination"]
    return c


def repairs(facts: Iterable[RowFacts]) -> dict[str, list[str]]:
    """test id -> the rows whose `test-ref` names it and whose header omits them, in row order."""
    out: dict[str, list[str]] = {}
    for f in facts:
        for tid in f.repair:
            out.setdefault(tid, []).append(f.rule_id)
    return out


# ── the header repair ────────────────────────────────────────────────────────────────────────────────────────────────

_RULES_LINE = re.compile(r"^(?P<lead>(?:      )?\*>) rules: \[(?P<body>.*)$")


def add_rules(text: str, new_ids: list[str]) -> str:
    """`text` with `new_ids` appended to the `rules` field of its metadata block (generate.py's header grammar), the
    field re-wrapped inside the margin of its form; every other byte unchanged. The ids already named are kept in
    place; one the field already holds is not repeated."""
    newline = "\r\n" if "\r\n" in text else "\n"
    lines = text.split(newline)
    start = next((i for i, ln in enumerate(lines) if _RULES_LINE.match(ln)), None)
    if start is None:
        raise ValueError("the header has no single-line-opened `rules: [` field")
    lead = _RULES_LINE.match(lines[start]).group("lead")
    end = start + 1
    while end < len(lines) and lines[end].startswith(lead + CONTINUATION) and lines[end][len(lead):].strip():
        end += 1
    value = " ".join([lines[start][len(lead) + len(" rules:"):].strip(), *(ln[len(lead):].strip() for ln in lines[start + 1:end])])
    if not (value.startswith("[") and value.endswith("]")):
        raise ValueError(f"the `rules` value is not a bracketed list: {value!r}")
    held = [t.strip() for t in value[1:-1].split(",") if t.strip()]
    ids = held + [i for i in new_ids if i not in held]
    limit = MARGIN["fixed" if lead.startswith(" ") else "free"]
    wrapped: list[str] = []
    prefix = f"{lead} rules: ["
    current = prefix
    for n, rid in enumerate(ids):
        piece = rid + ("," if n < len(ids) - 1 else "]")
        fresh = current in (prefix, lead + CONTINUATION)
        if not fresh and len(current) + 1 + len(piece) > limit:
            wrapped.append(current)
            current = lead + CONTINUATION + piece
        else:
            current += ("" if fresh else " ") + piece
    wrapped.append(current)
    return newline.join(lines[:start] + wrapped + lines[end:])


def repair_headers(root: Path, cases: Iterable[Any], todo: dict[str, list[str]]) -> int:
    """Write `todo` (test id -> rows) into the headers of the tests; the number of files changed."""
    by_id = {c.test_id: c for c in cases}
    changed = 0
    for tid, ids in sorted(todo.items()):
        path = root / by_id[tid].path
        text = path.read_bytes().decode("utf-8")
        new = add_rules(text, ids)
        if new != text:
            path.write_bytes(new.encode("utf-8"))
            changed += 1
    return changed


# ── running ──────────────────────────────────────────────────────────────────────────────────────────────────────────

def continuation(edition: str, inputs: Any) -> Callable[[dict[str, Any]], Iterable[str]]:
    """Each row of `edition`'s catalog to the older rules it continues unchanged, through one edge after another
    (`lineage.continued_through` over `inputs.edge_credits`: a 2014 rule that continues a 2002 rule continues the 1985 rule that one
    continues). An edition no edge ends at continues nothing."""
    continues = lineage.continued_through(inputs.edge_credits, edition)
    return lambda row: continues.get(row["rule-id"], ())


def catalog_facts(rows: list[dict[str, Any]], cases: list[Any], inputs: Any, edition: str) -> list[RowFacts]:
    """`rows`, the catalog of `edition`, classified by the generator's inputs: the one reading the status line and the
    completeness report share, so the two count the same rows as unmet (the credit of a continued older rule among them)."""
    schema = inputs.schema
    return classify(rows, cases, diagnostics=inputs.diagnostics, determined=inputs.determined, derived=inputs.derived,
                    implementor_only=inputs.implementor_only, refusal_beside=inputs.refusal_beside,
                    departure_closed=inputs.departure_closed,
                    continues=continuation(edition, inputs),
                    test_refs=lambda row: schema.split(row.get("test-ref", ""), schema.test_ref_sep), edition=edition)


def suite_edition(edition: str) -> str:
    """The suite's spelling of an edition, the one a header's `accept` writes: 85 for the 1985 standard (also read when
    spelled 1985), the year for each later one."""
    return edition[2:] if len(edition) == 4 and edition.startswith("19") else edition


def facts_of_repository(edition: str = "85") -> tuple[list[RowFacts], list[Any], Any]:
    """`_facts_of_repository` of the edition in the suite's spelling (`suite_edition`): a test accepts at `85`, so a row of
    the 1985 catalog asked for as `1985` is classified against the tests that accept it at 85."""
    return _facts_of_repository(suite_edition(edition))


@functools.cache
def _facts_of_repository(edition: str = "85") -> tuple[list[RowFacts], list[Any], Any]:
    """The facts of the repository's `edition` catalog, with the parsed tests and the generator's inputs; refuses (raises)
    when the generator refuses the tree, since a count over a refused tree is no measure. Read once per process: the status
    line's rows term and the crosswalk's NIST term (crosswalk.py `unmet`) share the one generator run, and no caller edits
    the tree between its reads."""
    import generate as g
    inputs, problems = g.repository_inputs()
    _, reader = g.generate(g.SUITE, inputs, problems, None, echo=False, report=False)
    if reader.refusals:   # a stale record (reader.stale) leaves every count true
        raise RuntimeError("generate.py refuses the tree; run `generate.py --check` and fix it first")
    year = int(edition) + 1900 if len(edition) == 2 else int(edition)
    facts = catalog_facts(inventory_view.inventory(year, inputs.schema), reader.cases, inputs, edition)
    return facts, reader.cases, inputs


def unproved(facts: Iterable[RowFacts], cases: Iterable[Any], edition: str, passed: set[str]) -> dict[str, list[str]]:
    """Each `suite` row of `edition` that rests on no test of `passed` (the tests a run at the edition passed), with the cleared tests
    it does rest on. A test is cleared where no record says WiseOwl fails it, so one placed at an edition by the rule its row continues
    (`continuation`) counts there before it has run: this is the check that it ran and passed."""
    by_id = {c.test_id: c for c in cases}
    out: dict[str, list[str]] = {}
    for f in facts:
        if f.witness == "suite":
            cleared = [t for t in f.tests if accepts(by_id[t], edition) and by_id[t].cleared_at(edition)]
            if not passed.intersection(cleared):
                out[f.rule_id] = cleared
    return out


def passed_in(paths: Iterable[str], edition: str) -> set[str]:
    """The tests that pass at `edition` in the given result files of `run.py` (`results.json`, or the directory that holds it)."""
    out: set[str] = set()
    for path in map(Path, paths):
        doc = json.loads((path / "results.json" if path.is_dir() else path).read_text(encoding="utf-8"))
        out |= {r["id"] for r in doc["tests"] if r["edition"] == edition and r["verdict"] == "PASS"}
    return out


def verdict_line(c: dict[str, int], edition: str) -> str:
    kinds = ", ".join(f"{k} {c[k]}" for k in WITNESS)
    return (f"=== OBLIGATIONS {edition}: {c['unmet']} of {c['observable']} observable rows lack a cleared test ({c['rows']} rows: {kinds}) ===")


def main(argv: list[str]) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--edition", default="85", help="the edition, as 85 (or 1985), 2002 or 2014")
    ap.add_argument("--repair-headers", action="store_true",
                    help="add every `header-omits` row to the header of each accepted-at-the-edition test its test-ref names")
    ap.add_argument("--results", metavar="PATH", nargs="+",
                    help="results of run.py at the edition: list each `suite` row that rests on no test they pass, and fail if there is one")
    args = ap.parse_args(argv)
    edition = suite_edition(args.edition)
    facts, cases, _ = facts_of_repository(edition)
    if args.repair_headers:
        todo = repairs(facts)
        changed = repair_headers(SUITE, cases, todo)
        print(f"  repaired {sum(len(v) for v in todo.values())} row name(s) in {changed} header(s)")
        return 0
    print(verdict_line(counts(facts), edition))
    if args.results:
        left = unproved(facts, cases, edition, passed_in(args.results, edition))
        for rule_id, tests in sorted(left.items()):
            print(f"  not shown to pass at {edition}: {rule_id} ({', '.join(tests)})")
        print(f"=== OBLIGATIONS {edition}, SHOWN BY A RUN: {'GREEN' if not left else 'RED'} - {len(left)} suite row(s) rest on no test the results pass ===")
        return 1 if left else 0
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main(sys.argv[1:]))
