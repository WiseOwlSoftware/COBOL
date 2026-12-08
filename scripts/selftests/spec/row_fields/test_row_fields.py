#!/usr/bin/env python3
"""The row-field seed of the 2023 inventory on planted rules (DESIGN-conformance-suite.md section 6.1, kb/Work PB4688): the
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
    expect.equal("an SR under Syntax rules", T.identity(sr("14.9.14.3", "x"), heads, False), "syntax-rule")
    expect.equal("an SR under Syntax rule", T.identity(sr("13.6.3", "x"), heads, False), "syntax-rule")
    expect.equal("an SR elsewhere that restricts is a rule of syntax", T.identity(sr("8.3.2.1", "x"), heads, True), "syntax-rule")
    expect.equal("an SR elsewhere that restricts nothing is other", T.identity(sr("8.3.2.1", "x"), heads, False), "other")
    fmt = {"id": "FMT-x", "kind": "FMT", "section": "14.9.14.2", "text": "x"}
    expect.equal("an FMT under General formats", T.identity(fmt, heads, True), "general-format")
    expect.equal("an FMT elsewhere", T.identity({**fmt, "section": "8.3.2.1"}, heads, True), "other")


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
    """Branch review R1-1 of PB4688: the view refuses a new SR rule until its row fields are decided, so the writer takes a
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


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
