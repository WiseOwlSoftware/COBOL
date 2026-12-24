#!/usr/bin/env python3
"""The completeness report's axes on planted rows and tests (DESIGN-conformance-suite.md section 4.1, kb/Work PB4688): the
WiseOwl-only split, the polarity of what a row owes, and the rows a measuring slice added."""
import json
import sys
from dataclasses import dataclass
from types import SimpleNamespace

import selftest_cases
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

T = selftest_cases.subject(__file__)   # conformance-suite/harness/completeness.py


@dataclass
class Flag:
    at: tuple
    kind: str = "syntax"

    @property
    def refused_at(self):
        return () if self.kind == "directive" else self.at


@dataclass
class Case:
    test_id: str
    rules: tuple
    accept: tuple = ()
    flag: object = None
    in_suite: bool = False
    tree: str = "cases"
    observes_at: object = None

    def cleared_at(self, edition):
        return self.in_suite and edition in self.accept


def _kind_of(refs, tests, diagnostics=None, edition="2023"):
    return T.wiseowl_only_kind(refs, tests, diagnostics or {}, edition)


def case_01_the_wiseowl_only_split_takes_the_first_that_holds(expect):
    accept, refuse, other = Case("a", ("R",), ("2023",)), Case("f", ("R",), (), Flag(("2023",))), Case("o", ("R",), ("2002",))
    expect.equal("an accepting test alone", _kind_of([], [accept]), "positive-only")
    expect.equal("an accepting and a flagged test", _kind_of([], [accept, refuse]), "positive-and-negative")
    expect.equal("a flagged test alone", _kind_of([], [refuse]), "negative-only")
    expect.equal("a test WiseOwl refuses at the edition (wiseowl/diagnostics) is negative",
                 _kind_of([], [Case("d", ("R",), ())], {"d": {"refuse-at": ["2023"]}}), "negative-only")
    expect.equal("a test of another edition alone", _kind_of([], [other]), "other-edition-only")
    expect.equal("an xUnit reference and no test", _kind_of(["unit:A.B", "characterization:positive/x"], []), "xunit-only")
    expect.equal("a characterization snapshot alone is no witness a row can name", _kind_of(["characterization:positive/x"], []), "no-reference")
    expect.equal("no reference at all", _kind_of([], []), "no-reference")


def case_02_polarity_counts_what_a_row_owes_against_what_witnesses_it(expect):
    accept, refuse = Case("a", ("R",), ("2023",)), Case("f", ("R",), (), Flag(("2023",)))
    both = ("accepted", "flagged")
    expect.equal("both", T.polarity_of(both, [accept, refuse], {}, "2023"), ("owes-both", "both"))
    expect.equal("an accepted test and no flagged one", T.polarity_of(both, [accept], {}, "2023"), ("owes-both", "accepted-only"))
    expect.equal("a flagged test and no accepted one", T.polarity_of(both, [refuse], {}, "2023"), ("owes-both", "negative-only"))
    expect.equal("neither", T.polarity_of(both, [], {}, "2023"), ("owes-both", "neither"))
    expect.equal("a row owing an accepted test: witnessed", T.polarity_of(("accepted",), [accept], {}, "2023"),
                 ("owes-accepted", "witnessed"))
    expect.equal("a flagged test is no witness of an accepted obligation", T.polarity_of(("accepted",), [refuse], {}, "2023"),
                 ("owes-accepted", "unwitnessed"))


def case_03_the_measured_scope_is_read_and_its_rows_checked(expect):
    d = scratch_dir("completeness-")
    path = d / "measured-scope.json"
    path.write_text(json.dumps({"measured": [{"slice": "S13", "rows": ["A", "B"]}]}), encoding="utf-8", newline="\n")
    expect.equal("a slice's rows", T.load_measured(path, {"A", "B", "C"}), ({"S13": ("A", "B")}, []))
    got, problems = T.load_measured(path, {"A"})
    expect("a row that is no inventory row is refused", len(problems) == 1 and "'B'" in problems[0][1], str(problems))
    path.write_text(json.dumps({"measured": [{"slice": "S13", "rows": []}, {"slice": "S13", "rows": []}]}), encoding="utf-8", newline="\n")
    expect("a slice listed twice is refused", any("twice" in p[1] for p in T.load_measured(path, set())[1]))
    path.write_text(json.dumps({"measured": [{"rows": []}]}), encoding="utf-8", newline="\n")
    expect("an entry with no slice is refused", len(T.load_measured(path, set())[1]) == 1)
    expect.equal("no file, no scope", T.load_measured(d / "none.json", set()), ({}, []))


def case_04_an_exception_obligation_is_met_by_an_accepted_test_that_observes_one(expect):
    """kb/Work PB6925: an AR row that sets an exception condition owes a test observing it (`obligations.owed`)."""
    owes = ("accepted", "exception")
    observing, plain = Case("o", ("R",), ("2023",), observes_at=("t.cob", 9)), Case("p", ("R",), ("2023",))
    expect.equal("an accepted test that observes an exception condition", T.exception_of(owes, [plain, observing], "2023"),
                 "observed")
    expect.equal("an accepted test that observes none", T.exception_of(owes, [plain], "2023"), "unobserved")
    expect.equal("an observing test of another edition", T.exception_of(owes, [observing], "2014"), "unobserved")
    expect.equal("a row that owes no such test", T.exception_of(("accepted",), [observing], "2023"), None)


def case_05_an_older_editions_catalog_is_counted_as_the_status_line_counts_it(expect):
    """A row of a held edition that continues a rule of the edition before it is met by the test of that older rule, as
    `obligations.py --edition` counts it: the report reads the same facts, never a classification without the credit."""
    rule = "2002-GR-1"
    test = Case("t", ("1985-GR-1",), ("2002",), in_suite=True)
    row = {"rule-id": rule, "kind": "GR", "verdict": "", "test-ref": ""}
    schema = SimpleNamespace(test_ref_sep="", split=lambda text, sep: [])
    inputs = SimpleNamespace(
        editions=("2002",), measured={}, schema=schema, rows={rule: row}, older={rule: SimpleNamespace(spelling="2002")},
        diagnostics={}, determined=lambda r: False, derived=lambda r: False, implementor_only=lambda r: False,
        refusal_beside=lambda r: (), departure_closed=lambda r: False)
    original = T.obligations.continuation
    try:
        T.obligations.continuation = lambda edition, given: lambda r: ["1985-GR-1"] if edition == "2002" else []
        counted = T.build([test], inputs)["2002"]
        T.obligations.continuation = lambda edition, given: lambda r: []
        without = T.build([test], inputs)["2002"]
    finally:
        T.obligations.continuation = original
    expect.equal("the continued rule's cleared test meets the row", (counted["suite"], counted["unmet"]), (1, 0))
    expect.equal("a row that continues nothing stays unmet", (without["suite"], without["unmet"]), (0, 1))


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
