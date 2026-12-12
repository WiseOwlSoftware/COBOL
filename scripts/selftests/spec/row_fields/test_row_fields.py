#!/usr/bin/env python3
"""The row-field seed of the 2023 inventory on planted rules (DESIGN-conformance-suite.md section 6.1): the
restricting forms, the heading each rule stands under, and what a reviewer's decision overrides."""
import sys

import selftest_cases
from standard_streams import ensure_utf8

T = selftest_cases.subject(__file__)   # scripts/spec/row_fields.py


def case_01_the_first_restricting_form_is_the_words_cited(expect):
    for name, text, words in (
            ("shall", "The data item shall be numeric.", "shall"),
            ("shall not wins over shall", "It shall not be specified and shall be.", "shall not"),
            ("may ... only", "The EXIT statement may be specified only in a paragraph.", "may be specified only"),
            ("only ... may", "Only the NATIONAL phrase may be specified.", "only the national phrase may"),
            ("an exception to a permission", "Literal-8 may be any character from the set except digits.", "except"),
            ("none of ... may", "None of the names may be specified as a user-defined word.", "none of the names may"),
            ("mutually exclusive", "The symbol 'V' and the symbol '.' are mutually exclusive.", "mutually exclusive")):
        expect.equal(name, T.restricting_words(text), words)


def case_02_a_definition_an_equivalence_and_a_permission_restrict_nothing(expect):
    for text in ("The words THROUGH and THRU are equivalent.", "Identifier-1 is a sending operand.",
                 "The clauses that follow report-name-1 may appear in any order.", "PIC is an abbreviation for PICTURE."):
        expect.equal(text, T.restricting_words(text), "")


def case_03_the_heading_decides_what_a_rule_is_identified_as(expect):
    heads = {"14.9.14.3": "Syntax rules", "13.6.3": "Syntax rule", "14.9.14.2": "General formats", "8.3.2.1": "Reserved words"}
    sr = lambda section, text: {"id": "SR-x", "kind": "SR", "section": section, "text": text}  # noqa: E731
    expect.equal("an SR under Syntax rules", T.identity(sr("14.9.14.3", "x"), heads), "syntax-rule")
    expect.equal("an SR under Syntax rule", T.identity(sr("13.6.3", "x"), heads), "syntax-rule")
    expect.equal("an SR elsewhere has no seed: a decision places it", T.identity(sr("8.3.2.1", "x"), heads), None)
    fmt = {"id": "FMT-x", "kind": "FMT", "section": "14.9.14.2", "text": "x"}
    expect.equal("an FMT under General formats", T.identity(fmt, heads), "general-format")
    expect.equal("an FMT elsewhere", T.identity({**fmt, "section": "8.3.2.1"}, heads), "other")
    elsewhere = [{"id": "SR-8.3.2.1-9", "kind": "SR", "section": "8.3.2.1", "text": "It shall be."}]
    try:
        T.seed(elsewhere, {}, heads, {})
        expect("an SR outside a Syntax rules heading with no decision is refused", False, "no error")
    except ValueError as e:
        expect("an SR outside a Syntax rules heading with no decision is refused", "SR-8.3.2.1-9" in str(e), str(e))
    placed = T.seed(elsewhere, {"SR-8.3.2.1-9": {"identified-as": "other"}}, heads, {})
    expect.equal("a decision places it", placed[0]["identified-as"], "other")


def case_04_the_seed_is_one_record_per_row_and_a_decision_overrides_it(expect):
    rules = [{"id": "SR-1", "kind": "SR", "section": "14.9.14.3", "text": "It shall be."},
             {"id": "SR-2", "kind": "SR", "section": "14.9.14.3", "text": "A is B."},
             {"id": "FMT-1", "kind": "FMT", "section": "14.9.14.2", "text": "x"},
             {"id": "GR-1", "kind": "GR", "section": "14.9.14.4", "text": "x"},
             {"id": "DOC-A.1-1", "kind": "DOC", "section": "A.1", "text": "x"}]
    heads = {"14.9.14.3": "Syntax rules", "14.9.14.2": "General format"}
    values = {"DOC-A.1-2": "fixed,variable"}

    def seeded(decisions):
        return {r["rule-id"]: r for r in T.seed(rules + [{"id": "DOC-A.1-2", "kind": "DOC", "section": "A.1", "text": "y"}],
                                                decisions, heads, values)}
    got = seeded({"SR-2": {"restricts": "yes", "restricts-by": "is B"}})
    expect.equal("a GR row carries none", sorted(got), ["DOC-A.1-1", "DOC-A.1-2", "FMT-1", "SR-1", "SR-2"])
    expect.equal("a restricting SR", got["SR-1"], {"rule-id": "SR-1", "restricts": "yes", "restricts-by": "shall",
                                                  "identified-as": "syntax-rule"})
    expect.equal("a decision over the seed", got["SR-2"]["restricts-by"], "is B")
    expect.equal("an FMT restricts by its notation", (got["FMT-1"]["restricts"], got["FMT-1"]["restricts-by"]),
                 ("yes", "general format"))
    expect.equal("a DOC row enumerates none unless implementor-defined.json lists values",
                 (got["DOC-A.1-1"]["enumerates"], got["DOC-A.1-2"]["enumerates"]), ("none", "fixed,variable"))
    flipped = seeded({"SR-1": {"restricts": "no"}})
    expect.equal("a restricts decided no carries no words", flipped["SR-1"], {"rule-id": "SR-1", "restricts": "no",
                                                                             "identified-as": "syntax-rule"})


def case_05_a_rule_with_no_verdict_takes_its_row_fields_alone(expect):
    """The view refuses a new SR rule until its row fields are decided, so the writer takes a
    record of the row fields alone on a row with no verdict (what `--batch` writes for it), and the row stays a GAP."""
    import pathlib  # noqa: PLC0415
    import record_verdicts  # noqa: PLC0415  (the writer)
    schema = T.inventory_schema.load_schema()
    ed = T.inventory_schema.NEWEST
    rid = "SR-99.1-1"
    row = {"rule-id": rid, "kind": "SR", **ed.blank()}

    def errors(rec):
        return record_verdicts.validate([(pathlib.Path("b.json"), 0, rec)], schema, {rid: "SR"}, {rid: row}, ed, {})
    seeded = T.seed([{"id": rid, "kind": "SR", "section": "99.1", "text": "X shall be Y."}], {}, {"99.1": "Syntax rules"}, {})
    expect.equal("the seed's record of a new rule is written", errors(seeded[0]), [])
    expect("it is a record of the row fields alone", record_verdicts.is_row_fields_only(seeded[0], ed))
    expect("an illegal row field on it is still refused",
           any("cite the words" in e for e in errors({"rule-id": rid, "restricts": "yes", "identified-as": "syntax-rule"})))
    expect("a witness on a row with no verdict is still refused",
           any("needs a row that is already adjudicated" in e for e in errors({"rule-id": rid, "test-ref": "conformance:cases/X/y"})))
    expect("a row field with a witness is no row-fields-only record",
           not record_verdicts.is_row_fields_only({**seeded[0], "test-ref": "conformance:cases/X/y"}, ed))


def case_06_an_argument_rule_sets_an_exception_where_a_run_time_value_can_violate_it(expect):
    """A value, content or length constraint sets EC-ARGUMENT-FUNCTION (§2023:15.3); a class, category or
    kind-of-operand constraint is checked at compile time."""
    for name, text, words in (
            ("a value bound", "The value of argument-1 shall be greater than zero.",
             "the value of argument-1 shall be greater than zero"),
            ("a positive integer", "Argument-2 shall be a positive integer.", "positive integer"),
            ("an integer range", "Argument-3 shall be an integer greater than 1600 and less than 10000.",
             "integer greater than 1600 and less than 10000"),
            ("a date form", "Argument-1 shall be a value in integer date form.", "a value in integer date form"),
            ("a digit count", "The total number of digits in argument-1 shall not exceed 31.", "shall not exceed 31"),
            ("a run-time length", "Argument-1 shall not be of zero length.", "shall not be of zero length"),
            ("an exception named", "The EC-LOCALE-MISSING exception condition is set to exist.",
             "ec-locale-missing exception condition is set to exist")):
        expect.equal(name, T.exception_words(text), words)
    for text in ("Argument-1 shall be of class numeric.", "Argument-1 shall not be a zero-length literal.",
                 "Argument-1 shall be an integer.", "Locale-name-1 shall be associated with a locale in the SPECIAL-NAMES paragraph."):
        expect.equal(text, T.exception_words(text), "")
    rules = [{"id": "AR-1", "kind": "AR", "section": "15.9.3", "text": "The value of argument-1 shall be greater than zero."},
             {"id": "AR-2", "kind": "AR", "section": "15.9.3", "text": "Argument-1 shall be of class numeric."}]
    got = {r["rule-id"]: r for r in T.seed(rules, {"AR-1": {"sets-exception": "no"}}, {}, {})}
    expect.equal("a decision of no drops the cited words", got["AR-1"], {"rule-id": "AR-1", "sets-exception": "no"})
    expect.equal("a class rule sets none", got["AR-2"], {"rule-id": "AR-2", "sets-exception": "no"})


def case_07_the_decisions_file_and_the_store_are_checked(expect):
    """A decision states its `why` and row fields only; `drift` names a stored row the seed and decisions
    disagree with, and cited words its rule's text does not carry."""
    import json  # noqa: PLC0415
    from scratch_repo import scratch_dir  # noqa: PLC0415
    path = scratch_dir("row-fields-") / "decisions.json"
    for name, entry in (("no why", {"restricts": "no"}), ("no field", {"why": "w"}), ("a field that is none", {"verdict": "X", "why": "w"})):
        path.write_text(json.dumps({"decisions": {"SR-1": entry}}), encoding="utf-8", newline="\n")
        try:
            T.decisions_of(path)
            expect(f"a decision with {name} is refused", False, "no error")
        except ValueError:
            expect(f"a decision with {name} is refused", True)
    path.write_text(json.dumps({"decisions": {"SR-1": {"restricts": "no", "why": "w"}}}), encoding="utf-8", newline="\n")
    expect.equal("a decision with its why", T.decisions_of(path), {"SR-1": {"restricts": "no"}})
    rec = {"rule-id": "SR-1", "restricts": "yes", "restricts-by": "shall", "identified-as": "syntax-rule"}
    text = {"SR-1": "It shall be."}
    expect.equal("a store that holds the record", T.drift([rec], {"SR-1": dict(rec)}, text), [])
    expect("a store that holds another value", len(T.drift([rec], {"SR-1": {**rec, "restricts": "no"}}, text)) == 1)
    must = {**rec, "restricts-by": "must"}
    expect("cited words the text lacks", any("does not carry" in p for p in T.drift([must], {"SR-1": must}, text)))


def case_08_a_rules_facility_is_a_row_field_of_every_kind_and_the_store_holds_no_other(expect):
    rules = [{"id": "GR-1", "kind": "GR", "section": "14.9.3.4", "text": "x"},
             {"id": "GR-2", "kind": "GR", "section": "14.9.4.4", "text": "x"},
             {"id": "SR-1", "kind": "SR", "section": "14.9.3.3", "text": "It shall be."}]
    heads = {"14.9.3.3": "Syntax rules"}
    named = {"GR-1": "construct:allocate-2002", "SR-1": "construct:allocate-2002"}
    records = {r["rule-id"]: r for r in T.seed(rules, {}, heads, {}, facilities=lambda rule: named.get(rule["id"]))}
    expect.equal("a rule of a kind with no other row field gets a record for its facility alone",
                 records["GR-1"], {"rule-id": "GR-1", "facility": "construct:allocate-2002"})
    expect("a rule that names none and has no other row field has no record", "GR-2" not in records, str(records))
    expect.equal("a rule with row fields carries its facility among them", records["SR-1"]["facility"], "construct:allocate-2002")
    expect("a pass that proposes no facility writes none",
           all("facility" not in r for r in T.seed(rules, {}, heads, {})))
    store = {"GR-1": {"facility": "construct:allocate-2002"}, "GR-2": {"facility": "construct:allocate-2002"}}
    found = T.drift([records["GR-1"]], store, {"GR-1": "x"})
    expect("a store row holding a facility the seed does not give is named",
           len(found) == 1 and found[0].startswith("GR-2: the store holds facility"), str(found))
    import json  # noqa: PLC0415
    from scratch_repo import scratch_dir  # noqa: PLC0415
    path = scratch_dir("row-fields-") / "decisions.json"
    path.write_text(json.dumps({"decisions": {"GR-1": {"facility": "construct:allocate-2002", "why": "w"}}}), encoding="utf-8",
                    newline="\n")
    try:
        T.decisions_of(path)
        expect("a row-field decision may not decide a facility (facility-decisions.json does)", False, "no error")
    except ValueError:
        expect("a row-field decision may not decide a facility (facility-decisions.json does)", True)


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
