#!/usr/bin/env python3
"""The strength of each edition's suite: of the rows a cleared test witnesses, how many a test is READ to show
(DESIGN-conformance-suite.md section 6.1.1).

    python conformance-suite/harness/strength.py                                                  # every held edition, by kind of row
    python conformance-suite/harness/strength.py --edition 2002                                   # one of them
    python conformance-suite/harness/strength.py --list unread [--edition 2002] [--kind SR]       # its rows, one JSON line each

`obligations.py` counts a row as witnessed when a cleared test names it. That test may print the same under a compiler that breaks
the rule, so each witnessed row is one of four here, computed from the readings (`readings.py`) and the tests cleared AT the
edition, those it accepts and those it flags:

  strong      every observable part of the rule, less those its reading leaves open at the edition, is shown by a current reading of
              such a test: a part that restricts the source text by a test the edition refuses, a part of another syntax rule or
              format by one it accepts, any other part by either.
  not-shown   the row cannot be strong as it stands: `no-refusal`, the rule restricts the source text and no cleared test is refused
              at the edition; `all-read`, every cleared test was read and a part is left.
  unread      a cleared test is still to be read: `no-reading`, or `stale`, when a test, its expected output or a file of it has
              changed since its reading. A changed rule text has another digest, so its rows have no reading.
  not-observable   a reading says that no part of the rule shows in a portable program, so no test is owed and none is missing:
              `implementor`, what a program shows of a part is the implementor's choice; `no-program`, no program shows any part. The
              reading's clauses say why (`--list` gives them), and the row takes a ruling (implementor-only.json).

A RESTRICTION is a rule of the kind SR that stands under a Syntax rules heading and carries restricting words (`row_fields.py`; a
2023 row's decided fields first, and what they decide holds for the same text of an older edition), unless its reading divides it
into parts and says of each whether it restricts. A part of a rule of any kind that restricts owes the same: the class of an argument is
a condition of a syntax rule (§2023:8.4.3.2.3 SR8). It owes the refused program at every edition; at 85 a part whose violation the
source text does not show owes none (`readings.Part.owes_refusal`). This obligation is counted here and not by `obligations.py`, whose open rows
it does not change. The count is a measure: `suite_status.py` prints it beside its terms, and no gate reads it.
"""
from __future__ import annotations

import argparse
import functools
import json
import sys
from collections import Counter
from collections.abc import Callable, Iterable
from dataclasses import dataclass, replace
from pathlib import Path
from typing import Any

HERE = Path(__file__).resolve().parent
SUITE = HERE.parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(SUITE.parent / "scripts" / "spec"))
sys.path.append(str(SUITE.parent / "scripts"))  # scripts/, for standard_streams
import obligations  # noqa: E402  (this directory's: the rows a cleared test witnesses)
import reading_digests  # noqa: E402  (this directory's: the digests of a rule's text and of a test)
import readings  # noqa: E402  (this directory's: the readings and their files)
import row_fields  # noqa: E402  (scripts/spec: what makes a rule a restriction)
from standard_streams import ensure_utf8  # noqa: E402

STRONG, NOT_SHOWN, UNREAD, NOT_OBSERVABLE = "strong", "not-shown", "unread", "not-observable"
STATES = (STRONG, NOT_SHOWN, UNREAD, NOT_OBSERVABLE)
NO_REFUSAL, ALL_READ = "no-refusal", "all-read"
IMPLEMENTOR, NO_PROGRAM = "implementor", "no-program"
NO_READING, STALE = "no-reading", "stale"
#: The kinds whose rules are of the source text: what such a rule permits or defines, only a program the edition accepts shows.
SOURCE_KINDS = frozenset({"SR", "FMT"})
KINDS = tuple(obligations.OBLIGATION)


@dataclass(frozen=True)
class RowStrength:
    row: str
    kind: str
    state: str
    #: why the row is not strong: NO_REFUSAL or ALL_READ; NO_READING or STALE; IMPLEMENTOR or NO_PROGRAM; empty for a strong row
    reason: str
    rule_digest: str
    #: the cleared tests of the row at the edition; of those, the ones still to be read
    tests: tuple[str, ...]
    to_read: tuple[str, ...]
    #: of a NOT_OBSERVABLE row, the clauses its reading gives for its parts
    clauses: tuple[str, ...] = ()


def refused(case: Any, edition: str) -> bool:
    return case.flag is not None and edition in case.flag.refused_at


def judged(case: Any, edition: str) -> bool:
    """Is the test in the suite of `edition`: cleared there, and accepted or flagged?"""
    return case.cleared_at(edition) and (edition in case.accept or (case.flag is not None and edition in case.flag.at))


def can_show(part: readings.Part, kind: str, case: Any, edition: str) -> bool:
    """Can `case` show `part` at `edition`, whatever its reading says?"""
    if part.owes_refusal(edition):
        return refused(case, edition)
    return kind not in SOURCE_KINDS or edition in case.accept


def strength_of(row: str, kind: str, edition: str, claims: readings.Claims, held: dict[str, readings.Reading],
                restricts: Callable[[str], bool], digest_of: Callable[[Any], str]) -> RowStrength:
    """One row a cleared test witnesses at `edition` (the module docstring)."""
    digest, tests = claims.digest[row], claims.tests[row]
    reading = held.get(digest) or readings.Reading(readings.whole(restricts(digest)))
    pairs = {p.test: p for p in reading.pairs}
    current = {c.test_id: pairs[c.test_id] for c in tests
               if c.test_id in pairs and pairs[c.test_id].test_digest == digest_of(c)
               and pairs[c.test_id].places >= claims.places[digest, c.test_id]}
    to_read = tuple(c.test_id for c in tests if c.test_id not in current)

    def is_(state: str, reason: str = "") -> RowStrength:
        return RowStrength(row, kind, state, reason, digest, tuple(c.test_id for c in tests), to_read)

    owed = reading.owed_at(edition, row)
    if not owed:
        return replace(is_(NOT_OBSERVABLE, IMPLEMENTOR if any(p.observable == "implementor" for p in reading.parts) else NO_PROGRAM),
                       clauses=tuple(dict.fromkeys(p.clause for p in reading.parts if p.clause)))
    if any(p.owes_refusal(edition) for p in owed) and not any(refused(c, edition) for c in tests):
        return is_(NOT_SHOWN, NO_REFUSAL)
    if all(any(p.id in current[c.test_id].shows and can_show(p, kind, c, edition) for c in tests if c.test_id in current)
           for p in owed):
        return is_(STRONG)
    if to_read:
        return is_(UNREAD, STALE if any(c.test_id in pairs and pairs[c.test_id].test_digest != digest_of(c) for c in tests) else NO_READING)
    return is_(NOT_SHOWN, ALL_READ)


# ── the repository ───────────────────────────────────────────────────────────────────────────────────────────────────

def restrictions(rules: dict[str, list[dict[str, Any]]], digests: dict[str, dict[str, str]], decided: dict[str, dict[str, Any]],
                 headings: Callable[[str], dict[str, str]]) -> dict[str, bool]:
    """Rule digest -> does the text restrict the source text? The newest edition that prints it says: by its row's decided fields
    (`decided`, row id to row), otherwise by its heading and its words. `rules` lists each edition's rules, the oldest edition first;
    `headings` gives an edition's subclause headings."""
    out: dict[str, bool] = {}
    for edition in reversed(rules):
        heads = headings(edition)
        for rule in rules[edition]:
            digest, fields = digests[edition][rule["id"]], decided.get(rule["id"], {})
            if digest in out:
                continue
            if rule["kind"] != "SR":
                out[digest] = False
            elif "restricts" in fields:
                out[digest] = fields["restricts"] == "yes" and fields.get("identified-as") == "syntax-rule"
            else:
                out[digest] = row_fields.identity(rule, heads) == "syntax-rule" and bool(row_fields.restricting_words(rule["text"]))
    return out


@dataclass(frozen=True)
class Repository:
    """The suite as the readings are recorded and counted against it."""
    cases: list[Any]
    readings: dict[str, readings.Reading]
    #: edition -> its catalog's digests and the cleared tests of its rows
    claims: dict[str, readings.Claims]
    #: row -> its kind
    kinds: dict[str, str]
    #: does the rule text of a digest restrict the source text (`restrictions`)?
    restricts: Callable[[str], bool]
    digest_of: Callable[[Any], str]

    def strengths(self, edition: str) -> list[RowStrength]:
        """Every row of `edition` a cleared test witnesses, in the catalog's order."""
        claims = self.claims[edition]
        return [strength_of(row, self.kinds[row], edition, claims, self.readings, self.restricts, self.digest_of)
                for row in claims.tests]


def digester(root: Path) -> Callable[[Any], str]:
    """The digest of a test of the suite at `root`, computed once: only the tests that are asked for are read."""
    def read(path: Path) -> bytes | None:
        try:
            return (root / path).read_bytes()
        except FileNotFoundError:
            return None
    known: dict[str, str] = {}

    def digest_of(case: Any) -> str:
        if case.test_id not in known:
            known[case.test_id] = reading_digests.test_digest(case, read)
        return known[case.test_id]
    return digest_of


def claims_of(edition: str, digest: dict[str, str], facts: Iterable[obligations.RowFacts], by_id: dict[str, Any]) -> readings.Claims:
    """The rows of `edition` the suite witnesses and, of the tests that claim each, those in the edition's suite."""
    return readings.Claims(digest, {f.rule_id: tuple(c for t in f.tests if judged(c := by_id[t], edition))
                                    for f in facts if f.witness == "suite"})


@functools.cache
def repository() -> Repository:
    """The repository's own suite, by the one run of the generator a process makes (`obligations.facts_of_repository`)."""
    _, cases, inputs = obligations.facts_of_repository()
    by_id = {c.test_id: c for c in cases}
    year = {e.spelling: e.year for e in inputs.schema.all_editions if e.held}
    rules = {e: inputs.schema.edition(y).rules() for e, y in year.items()}
    digests = {e: {r["id"]: reading_digests.rule_digest(r["kind"], r["text"]) for r in rs} for e, rs in rules.items()}
    claims = {e: claims_of(e, digests[e], obligations.catalog_facts([inputs.rows[r["id"]] for r in rs], cases, inputs, e), by_id)
              for e, rs in rules.items()}
    restricting = restrictions(rules, digests, inputs.rows, lambda e: row_fields.headings(year[e]))
    return Repository(cases, readings.load(SUITE)[0], claims, {r["id"]: r["kind"] for rs in rules.values() for r in rs},
                      restricting.__getitem__, digester(SUITE))


# ── the report ───────────────────────────────────────────────────────────────────────────────────────────────────────

def summary(rows: list[RowStrength]) -> str:
    """The rows by state, those that are not strong by reason."""
    def of(state: str) -> str:
        why = Counter(r.reason for r in rows if r.state == state)
        return f"{state} {why.total()}" + (f" ({', '.join(f'{reason} {n}' for reason, n in why.most_common())})" if why else "")
    return f"strong {sum(r.state == STRONG for r in rows)} of the {len(rows)} rows a cleared test witnesses; " + "; ".join(map(of, STATES[1:]))


def report(edition: str, rows: list[RowStrength]) -> list[str]:
    """One edition's table by kind and its closing line."""
    out = [f"  {'kind':<5}" + "".join(f"{s:>16}" for s in (*STATES, "rows"))]
    for kind in KINDS:
        if (c := Counter(r.state for r in rows if r.kind == kind)):
            out.append(f"  {kind:<5}" + "".join(f"{c[s]:>16}" for s in STATES) + f"{c.total():>16}")
    return [*out, f"=== STRENGTH {edition}: {summary(rows)} ==="]


def main(argv: list[str]) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--edition", help="one edition, as 85 (or 1985) or 2002 (default: every held edition)")
    ap.add_argument("--list", choices=STATES, metavar="STATE", help=f"the rows of one state ({', '.join(STATES)}), one JSON line each")
    ap.add_argument("--kind", choices=KINDS, help="with --list, the rows of one kind")
    args = ap.parse_args(argv)
    if args.kind and not args.list:
        ap.error("--kind chooses among the rows of --list")
    repo = repository()
    chosen = [obligations.suite_edition(args.edition)] if args.edition else list(repo.claims)
    if chosen[0] not in repo.claims:
        ap.error(f"{chosen[0]} is no held edition ({', '.join(repo.claims)})")
    for edition in chosen:
        rows = repo.strengths(edition)
        if args.list:
            for r in rows:
                if r.state == args.list and args.kind in (None, r.kind):
                    print(json.dumps({"edition": edition, "row": r.row, "kind": r.kind, "reason": r.reason,
                                      "rule-digest": r.rule_digest, "tests": r.tests, "to-read": r.to_read,
                                      **({"clauses": r.clauses} if r.clauses else {})}, ensure_ascii=False))
        else:
            print("\n".join(report(edition, rows)))
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main(sys.argv[1:]))
