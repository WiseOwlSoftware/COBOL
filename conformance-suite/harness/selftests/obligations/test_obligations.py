#!/usr/bin/env python3
"""The 1985 catalog's row obligations on planted rows and tests (DESIGN-conformance-suite.md section 6.1, kb/Work PB6048):
each witness kind, the obligation of a kind, the counts, and the header edit that names an omitted row."""
import sys
from dataclasses import dataclass

import selftest_cases
from standard_streams import ensure_utf8

T = selftest_cases.subject(__file__)   # conformance-suite/harness/obligations.py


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

    def cleared_at(self, edition):
        return self.in_suite


def _row(rid, kind="GR", verdict="", ref=""):
    """A planted row with at most ONE test-ref, so `_classify` lists it without splitting on the schema's separator
    (DESIGN-architecture-review §8.2 rule 7: no script keeps a copy of it, kb/Work PB6098)."""
    return {"rule-id": rid, "kind": kind, "verdict": verdict, "test-ref": ref}


def _classify(rows, cases, diagnostics=None, determined=(), derived=(), implementor_only=(), departure_closed=(), beside=None):
    return {f.rule_id: f for f in T.classify(
        rows, cases, diagnostics=diagnostics or {}, determined=lambda r: r["rule-id"] in determined,
        derived=lambda r: r["rule-id"] in derived, test_refs=lambda r: [r["test-ref"]] if r["test-ref"] else [],
        implementor_only=lambda r: r["rule-id"] in implementor_only,
        refusal_beside=lambda r: (beside or {}).get(r["rule-id"], ()),
        departure_closed=lambda r: r["rule-id"] in departure_closed)}


FIXED = ("      *>--- conformance-case\n      *> id: a\n      *> rules: [SR-1-1]\n      *> accept: [85]\n"
         "      *>---\n       X\n")


def case_01_each_witness_kind_is_counted_under_the_first_that_holds(expect):
    rows = [_row("R-ns", verdict=T.NON_SUPPORT), _row("R-suite"), _row("R-det"), _row("R-der"), _row("R-unc"),
            _row("R-ref", "SR"), _row("R-oth", "RV"), _row("R-hdr", "FMT", ref="conformance:cases/x/t-acc"),
            _row("R-late", "AR", ref="conformance:cases/x/t-late2"), _row("R-none", ref="unit:abc"),
            _row("R-shared", ref="conformance:cases/x/t-shared")]
    cases = [Case("t-suite", ("R-suite",), ("85",), in_suite=True), Case("t-unc", ("R-unc",), ("85",)),
             Case("t-neg", ("R-ref",), (), Flag(("85",))), Case("t-late", ("R-oth",), ("2002",)),
             Case("t-acc", ("R-other",), ("85",)), Case("t-late2", ("R-other2",), ("2002",)),
             Case("t-shared", ("R-other3",), ("85", "2002"))]
    got = _classify(rows, cases, determined={"R-det"}, derived={"R-der"})
    want = {"R-ns": "non-support", "R-suite": "suite", "R-det": "determination", "R-der": "derivation",
            "R-unc": "accepted-uncleared", "R-ref": "refusal-only", "R-oth": "other-edition-only",
            "R-hdr": "header-omits", "R-late": "no-test", "R-none": "no-test", "R-shared": "shared-test"}
    for rid, witness in want.items():
        expect.equal(f"{rid} is {witness}", got[rid].witness, witness)
    expect.equal("a header-omits row names the test to repair", got["R-hdr"].repair, ("t-acc",))
    expect.equal("a shared-test row repairs nothing: its test accepts another edition too", got["R-shared"].repair, ())
    expect.equal("an SR row owes an accepted test of the legal form", got["R-ref"].obligation, T.OBLIGATION["SR"])
    expect.equal("the repairs are test id to rows", T.repairs(got.values()), {"t-acc": ["R-hdr"]})


def case_01a_a_non_support_row_with_a_closing_decision_is_a_closed_departure(expect):
    rows = [_row("R-wait", verdict=T.NON_SUPPORT), _row("R-closed", verdict=T.NON_SUPPORT), _row("R-plain")]
    got = _classify(rows, [], departure_closed={"R-closed", "R-plain"})
    expect.equal("a non-support row with no closing decision waits on work", got["R-wait"].witness, "non-support")
    expect.equal("a non-support row a decision closes is a closed departure", got["R-closed"].witness, "closed-departure")
    expect.equal("a row that is not non-support is never a closed departure", got["R-plain"].witness, "no-test")
    c = T.counts(got.values())
    expect.equal("both kinds are unobservable: neither is owed a test", (c["observable"], c["unmet"]), (1, 1))


def case_02_the_counts_count_every_row_once(expect):
    rows = [_row("R-ns", verdict=T.NON_SUPPORT), _row("R-der"), _row("R-suite"), _row("R-det"), _row("R-x")]
    got = _classify(rows, [Case("t", ("R-suite",), ("85",), in_suite=True)], determined={"R-det"}, derived={"R-der"})
    c = T.counts(got.values())
    expect.equal("every row is counted once", (c["rows"], sum(c[k] for k in T.WITNESS)), (5, 5))
    expect.equal("unobservable rows are not owed a test", c["observable"], 3)
    expect.equal("the unmet rows exclude the cleared and the determined", c["unmet"], 1)


def case_03_a_wiseowl_refusal_at_the_edition_is_refusal_only(expect):
    got = _classify([_row("R-d")], [Case("t-d", ("R-d",))], diagnostics={"t-d": {"refuse-at": ["85"]}})
    expect.equal("a WiseOwl refusal at 85 is refusal-only", got["R-d"].witness, "refusal-only")


def case_03a_a_directive_test_is_accepted_where_it_is_flagged(expect):
    cases = [Case("t-dir", ("R-dir",), ("85",), Flag(("85",), "directive")), Case("t-neg", ("R-neg",), ("2002",), Flag(("85",)))]
    got = _classify([_row("R-dir"), _row("R-neg")], cases)
    expect.equal("a test a FLAG directive flags is an accepted witness, no refusal", got["R-dir"].witness, "accepted-uncleared")
    expect.equal("a test of a violation is a refusal", got["R-neg"].witness, "refusal-only")


def case_04_an_unknown_row_kind_is_refused(expect):
    try:
        _classify([_row("R-x", "XYZ")], [])
        expect("an unknown row kind is refused", False, "no error")
    except ValueError:
        expect("an unknown row kind is refused", True)


def case_05_a_fixed_form_field_gains_the_id_and_an_id_held_is_not_repeated(expect):
    expect.equal("a one-line fixed-form field gains the id", T.add_rules(FIXED, ["1985-GR-II.1-1"]).split("\n")[2],
                 "      *> rules: [SR-1-1, 1985-GR-II.1-1]")
    expect.equal("an id already named is not repeated", T.add_rules(FIXED, ["SR-1-1"]), FIXED)


def case_06_a_long_field_wraps_inside_its_margin_with_the_continuation_indent(expect):
    long = ", ".join(f"GR-14.9.28.4-{n}" for n in range(1, 7))
    wrapped = T.add_rules(f"*>--- conformance-case\n*> id: a\n*> rules: [{long}]\n*>---\n",
                          [f"1985-GR-II.6.5.{n}-1" for n in range(2, 9)]).split("\n")
    expect("every line stays inside the free-form margin", all(len(ln) <= T.MARGIN["free"] for ln in wrapped[:6]),
           str(wrapped))
    expect("the continuation line carries the indent", wrapped[3].startswith("*>" + T.CONTINUATION), wrapped[3])
    fixed = T.add_rules(FIXED, [f"1985-GR-II.6.5.{n}-1" for n in range(2, 12)]).split("\n")
    expect("a fixed-form line stays inside margin R", all(len(ln) <= T.MARGIN["fixed"] for ln in fixed), str(fixed))


def case_07_a_crlf_file_keeps_its_line_ends(expect):
    out = T.add_rules(FIXED.replace("\n", "\r\n"), ["N-1"])
    expect("no bare LF is written into a CRLF file", "\n" not in out.replace("\r\n", ""))


def case_08_a_header_with_no_rules_field_is_refused(expect):
    try:
        T.add_rules("*>--- conformance-case\n*>---\n", ["N-1"])
        expect("a header with no rules field is refused", False, "no error")
    except ValueError:
        expect("a header with no rules field is refused", True)



def case_09_a_wiseowl_tree_test_is_no_uncleared_witness_and_no_header_to_repair(expect):
    """kb/Work PB6104: the wiseowl/ tree joins no suite, so no clearing pass witnesses a row only it names."""
    rows = [_row("R-wo"), _row("R-mixed"), _row("R-hdr", "FMT", ref="conformance:wiseowl/x/t-wo-alone"),
            _row("R-shared", ref="conformance:wiseowl/x/t-wo-shared")]
    cases = [Case("t-wo", ("R-wo",), ("85",), tree="wiseowl"), Case("t-wo2", ("R-mixed",), ("85",), tree="wiseowl"),
             Case("t-cases", ("R-mixed",), ("85",)), Case("t-wo-alone", ("R-x",), ("85",), tree="wiseowl"),
             Case("t-wo-shared", ("R-y",), ("85", "2002"), tree="wiseowl")]
    got = _classify(rows, cases)
    expect.equal("only a wiseowl-tree test names it", got["R-wo"].witness, "wiseowl-tree-only")
    expect.equal("a cases/ test beside it keeps the row clearable", got["R-mixed"].witness, "accepted-uncleared")
    expect.equal("a wiseowl-tree test-ref is authoring, not a header", got["R-hdr"].witness, "no-test")
    expect.equal("a wiseowl-tree test-ref repairs nothing", got["R-hdr"].repair, ())
    expect.equal("a shared wiseowl-tree test-ref is authoring too", got["R-shared"].witness, "no-test")
    c = T.counts(got.values())
    expect.equal("the kind is counted once and stays observable", (c["wiseowl-tree-only"], c["rows"], c["observable"]), (1, 4, 4))


def case_10_what_a_row_owes_is_its_kinds_and_its_row_fields(expect):
    """§6.1, kb/Work PB4688: the flagged test of an SR row needs both of its row fields; an older catalog's rows have none."""
    def row(kind, **fields):
        return {"rule-id": "R", "kind": kind, **fields}
    expect.equal("GR, RV and AR owe an accepted test", [T.owed(row(k), "2023") for k in ("GR", "RV", "AR")], [("accepted",)] * 3)
    expect.equal("an SR that restricts and is a syntax rule owes a flagged test too",
                 T.owed(row("SR", restricts="yes", **{"identified-as": "syntax-rule"}), "2023"), ("accepted", "flagged"))
    expect.equal("an SR that restricts but is no syntax rule owes the accepted test alone",
                 T.owed(row("SR", restricts="yes", **{"identified-as": "other"}), "2023"), ("accepted",))
    expect.equal("an SR that does not restrict owes the accepted test alone",
                 T.owed(row("SR", restricts="no", **{"identified-as": "syntax-rule"}), "2023"), ("accepted",))
    expect.equal("an SR of an older catalog has no row fields: the accepted test alone", T.owed(row("SR"), "85"), ("accepted",))
    expect.equal("an FMT row of the newest catalog owes both polarities and its points",
                 T.owed(row("FMT", restricts="yes"), "2023"), ("accepted", "flagged", "points"))
    expect.equal("an FMT row of an older catalog owes the accepted test and its points", T.owed(row("FMT"), "85"),
                 ("accepted", "points"))
    expect.equal("a DOC row owes a test per value it enumerates",
                 T.owed(row("DOC", enumerates="fixed,variable"), "2023"), ("value:fixed", "value:variable"))
    expect.equal("a DOC row that enumerates none owes its determination", T.owed(row("DOC", enumerates="none"), "2023"),
                 ("determination",))
    try:
        T.owed(row("XX"), "2023")
        expect("a kind with no obligation is refused", False, "no error")
    except ValueError:
        expect("a kind with no obligation is refused", True)
    got = _classify([_row("R-fmt", "FMT")], [])
    expect.equal("classify carries what the row owes", got["R-fmt"].owes, ("accepted", "points"))


def case_11_an_argument_rule_that_sets_an_exception_owes_a_test_observing_it_from_2002(expect):
    """§6.1, kb/Work PB6925: EC-ARGUMENT-FUNCTION exists from 2002 (§2002:15.2), so the 85 row owes its accepted test alone."""
    sets = {"rule-id": "AR-1", "kind": "AR", "sets-exception": "yes", "sets-exception-by": "shall be greater than zero"}
    for edition in ("2002", "2014", "2023"):
        expect.equal(f"at {edition}", T.owed(sets, edition), ("accepted", "exception"))
    expect.equal("at 85, no exception condition exists to observe", T.owed(sets, "85"), ("accepted",))
    expect.equal("an AR row that sets none owes the accepted test alone",
                 T.owed({"rule-id": "AR-2", "kind": "AR", "sets-exception": "no"}, "2023"), ("accepted",))
    got = _classify([_row("R-ar", "AR") | {"sets-exception": "yes"}], [])
    expect.equal("classify owes at the edition it counts (85)", got["R-ar"].owes, ("accepted",))


def case_12_a_row_ruled_implementor_only_owes_no_suite_test_beside_the_test_that_pins_wiseowls_choice(expect):
    """Design section 6.1: every effect a program can show of the row is the implementor's, so no portable test can witness
    it; WiseOwl's own test of either tree, accepted or refused at the edition, pins WiseOwl's choice, and a ruling with no
    such test is refused."""
    rows = [_row("R-io"), _row("R-io-suite"), _row("R-unc")]
    cases = [Case("t-pin", ("R-io",), ("85",)), Case("t-suite", ("R-io-suite",), ("85",), in_suite=True),
             Case("t-unc", ("R-unc",), ("85",))]
    got = _classify(rows, cases, implementor_only={"R-io", "R-io-suite"})
    expect.equal("a ruled row with its pinning test is implementor-only", got["R-io"].witness, "implementor-only")
    expect.equal("a cleared test of the row still comes first", got["R-io-suite"].witness, "suite")
    expect.equal("an unruled row stays accepted-uncleared", got["R-unc"].witness, "accepted-uncleared")
    c = T.counts(got.values())
    expect.equal("the ruled row owes no suite test and is not unmet", (c["observable"], c["unmet"]), (2, 1))
    for label, pins in (("a wiseowl-tree test that accepts at 85", [Case("t-wo", ("R-io",), ("85",), tree="wiseowl")]),
                        ("a test WiseOwl refuses at 85 (refuse-at)", [Case("t-ref", ("R-io",), ())])):
        diagnostics = {"t-ref": {"refuse-at": ["85"]}}
        expect.equal(f"a ruling pinned by {label} is implementor-only",
                     _classify([_row("R-io")], pins, diagnostics, implementor_only={"R-io"})["R-io"].witness,
                     "implementor-only")
    for label, pins in (("no test at all", []), ("only a test of another edition", [Case("t-02", ("R-io",), ("2002",))]),
                        ("a test accepted at no edition that WiseOwl does not refuse", [Case("t-none", ("R-io",), ())])):
        try:
            _classify([_row("R-io")], pins, implementor_only={"R-io"})
            expect(f"a ruling pinned by {label} is refused", False, "no error")
        except ValueError:
            expect(f"a ruling pinned by {label} is refused", True)


def case_12b_a_ruling_beside_a_refusal_test_needs_that_test_refused_at_the_edition(expect):
    """The accepted form is the implementor's; the named program, illegal under every choice, shows the rest (PB9010)."""
    refused = {"t-ref": {"refuse-at": ["85"]}}
    rows, ruled, beside = [_row("R-io")], {"R-io"}, {"R-io": ("t-ref",)}
    pin = Case("t-pin", ("R-io",), ("85",), tree="wiseowl")
    got = _classify(rows, [pin, Case("t-ref", ("R-io",), ())], refused, implementor_only=ruled, beside=beside)
    expect.equal("the refused test that names the row stands beside the ruling", got["R-io"].witness, "implementor-only")
    for label, cases, diagnostics in (("is not refused at the edition", [pin, Case("t-ref", ("R-io",), ())], {}),
                                      ("does not name the row", [pin, Case("t-ref", ("R-x",), ())], refused),
                                      ("does not exist", [pin], refused),
                                      ("is one of two and lacks", [pin, Case("t-other", ("R-io",), ())],
                                       {"t-other": {"refuse-at": ["85"]}})):
        try:
            _classify(rows, cases, diagnostics, implementor_only=ruled, beside=beside)
            expect(f"a refusal test that {label} is refused", False, "no error")
        except ValueError:
            expect(f"a refusal test that {label} is refused", True)


def case_13_the_verdict_line_names_its_edition(expect):
    c = dict.fromkeys(T.WITNESS, 0) | {"rows": 3, "observable": 3, "unmet": 2, "no-test": 3}
    expect("85", T.verdict_line(c, "85").startswith("=== OBLIGATIONS 85: 2 of 3 observable rows lack a cleared test (3 rows:"))
    expect("2002", T.verdict_line(c, "2002").startswith("=== OBLIGATIONS 2002: 2 of 3"))


def case_14_a_test_of_the_older_rule_a_row_continues_credits_the_row_where_it_accepts(expect):
    rows = [_row("2002-GR-1"), _row("2002-GR-2"), _row("2002-GR-3")]
    cases = [Case("t85", ("1985-GR-1",), ("85", "2002"), in_suite=True), Case("t85only", ("1985-GR-2",), ("85",), in_suite=True)]
    continues = {"2002-GR-1": ["1985-GR-1"], "2002-GR-2": ["1985-GR-2"]}
    got = {f.rule_id: f for f in T.classify(rows, cases, diagnostics={}, determined=lambda r: False, derived=lambda r: False,
                                           test_refs=lambda r: [], edition="2002", continues=lambda r: continues.get(r["rule-id"], ()))}
    expect.equal("a test accepted at 2002 that names the continued 1985 rule is a suite witness",
                 (got["2002-GR-1"].witness, got["2002-GR-1"].tests), ("suite", ("t85",)))
    expect.equal("a test accepted at 85 alone credits nothing", got["2002-GR-2"].witness, "no-test")
    expect.equal("a row that continues nothing is not credited", got["2002-GR-3"].witness, "no-test")


def case_15_the_1985_edition_is_read_in_the_suites_spelling_whichever_way_it_is_asked_for(expect):
    """A header accepts the 1985 standard as `85`: `--edition 1985` once classified every row against `1985`, which no test
    accepts, and refused the first ruled implementor-only row as unpinned."""
    expect.equal("1985 and 85 are both the suite's 85", (T.suite_edition("1985"), T.suite_edition("85")), ("85", "85"))
    expect.equal("a later edition is its year", [T.suite_edition(e) for e in ("2002", "2014", "2023")], ["2002", "2014", "2023"])
    got = T.classify([_row("R-io")], [Case("t-pin", ("R-io",), ("85",))], diagnostics={}, determined=lambda r: False,
                     derived=lambda r: False, test_refs=lambda r: [], edition=T.suite_edition("1985"),
                     implementor_only=lambda r: True)
    expect.equal("a ruling pinned at 85 is implementor-only for 1985 asked for as 1985", got[0].witness, "implementor-only")


@dataclass
class ClearedAt(Case):
    """A test in the suite whose record of WiseOwl fails at the editions of `fails`."""
    fails: tuple = ()

    def cleared_at(self, edition):
        return self.in_suite and edition not in self.fails


def case_16_a_test_of_a_continued_rule_credits_a_row_only_where_it_passes(expect):
    """The 2014 row is credited by a test of the 2002 rule, or of the 1985 rule that one continues, that accepts 2014 and passes there;
    a pass at the older edition alone is no witness of the newer."""
    from types import SimpleNamespace as NS
    credits = (T.lineage.EdgeCredit("85", "2002", {"2002-GR-1": ["1985-GR-1"]}),
               T.lineage.EdgeCredit("2002", "2014", {f"2014-GR-{n}": [f"2002-GR-{n}"] for n in (1, 2, 3)}))
    continues = T.continuation("2014", NS(edge_credits=credits))
    rows = [_row(f"2014-GR-{n}") for n in (1, 2, 3, 4)]
    cases = [ClearedAt("t85", ("1985-GR-1",), ("85", "2002", "2014"), in_suite=True),
             ClearedAt("t-fails", ("2002-GR-2",), ("2002", "2014"), in_suite=True, fails=("2014",)),
             ClearedAt("t-2002", ("2002-GR-3",), ("2002",), in_suite=True)]
    got = {f.rule_id: f.witness for f in T.classify(rows, cases, diagnostics={}, determined=lambda r: False, derived=lambda r: False,
                                                    test_refs=lambda r: [], edition="2014", continues=continues)}
    expect.equal("a cleared test of the 1985 rule credits through both edges", got["2014-GR-1"], "suite")
    expect.equal("a test that fails at 2014 is accepted and not cleared", got["2014-GR-2"], "accepted-uncleared")
    expect.equal("a test placed at 2002 alone credits nothing", got["2014-GR-3"], "no-test")
    expect.equal("a rule that continues nothing is not credited", got["2014-GR-4"], "no-test")
    expect.equal("no edge ends at 2023: its rows continue nothing", list(T.continuation("2023", NS(edge_credits=credits))(_row("GR-1"))), [])


def case_17_a_row_is_shown_by_a_run_only_through_a_test_the_run_passes(expect):
    import json
    import tempfile
    from pathlib import Path
    rows = [_row(f"2014-GR-{n}") for n in (1, 2, 3)]
    cases = [Case("t-ran", ("2014-GR-1",), ("2014",), in_suite=True), Case("t-failed", ("2014-GR-2",), ("2014",), in_suite=True),
             Case("t-not-run", ("2014-GR-1", "2014-GR-3"), ("2014",), in_suite=True)]
    facts = T.classify(rows, cases, diagnostics={}, determined=lambda r: False, derived=lambda r: False, test_refs=lambda r: [], edition="2014")
    with tempfile.TemporaryDirectory() as tmp:
        (Path(tmp) / "results.json").write_text(json.dumps({"tests": [
            {"id": "t-ran", "edition": "2014", "verdict": "PASS"}, {"id": "t-failed", "edition": "2014", "verdict": "FAIL"},
            {"id": "t-not-run", "edition": "2002", "verdict": "PASS"}]}), encoding="utf-8")
        passed = T.passed_in([tmp], "2014")
    expect.equal("a pass at another edition and a failure are no pass", passed, {"t-ran"})
    expect.equal("each cleared row no passing test witnesses, with its tests", T.unproved(facts, cases, "2014", passed),
                 {"2014-GR-2": ["t-failed"], "2014-GR-3": ["t-not-run"]})


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
