#!/usr/bin/env python3
"""The content-variant register of an edition edge on planted registers (DESIGN-conformance-suite.md section 3.5, slice S12):
what a well-formed register is, and each way it is wrong."""
import copy
import sys

import selftest_cases
from standard_streams import ensure_utf8

T = selftest_cases.subject(__file__)   # scripts/spec/audit_variants.py

RULES = {
    "changes": {"alters": {"expression": "per-edition-out"}, "restricts": {"expression": "flagged-twin"},
                "relaxes": {"expression": "relaxation"}, "removed": {"expression": "not-placed"}},
    "not-variant-classes": ["new-facility", "same-rule", "undefined-in-85"],
    "evidence": {"min-words": 3},
    "refutation": {"outcomes": ["UPHELD", "AMENDED", "OVERTURNED"]},
}
OLD = {"O-1": {"kind": "GR", "locator": "VI.1"}, "O-FMT": {"kind": "FMT", "locator": "VI.6.25.2"}}
NEW = {"N-1": {"kind": "GR", "section": "14.1"}}
LATEST = {"L-1": {"kind": "GR", "section": "14.1"}}


def _check(cited, quote):
    return None if "good" in quote else "the quotation is not in the text"


def _context(**over):
    base = dict(rules_older=OLD, rules_newer=NEW, rules_latest=LATEST, check=_check, real_words=lambda q: len([w for w in q.split() if len(w) > 1]),
                seeds={"F.1": 2, "F.2": 3}, directive="FLAG-85", flag_options=frozenset({"MOVE"}), vcr_rows=frozenset({"7.1"}),
                refutations=[{"item": i, "outcome": "UPHELD", "reason": "x"} for i in ("A", "B", "C", "D")])
    base.update(over)
    return T.Context(**base)


def _variant(item_id="A", **over):
    item = {"id": item_id, "sources": ["F.1-1"], "verdict": "variant", "title": "t", "change": "alters", "rows-older": ["O-1"],
            "rows-newer": ["N-1"], "quotes-older": [["§1985:VI.1", "good words here"]],
            "quotes-newer": [["§2002:14.1", "good words there"]], "why": "w"}
    item.update(over)
    return item


def _register(**over):
    doc = {"edge": "85|2002", "items": [
        _variant("A"),
        {"id": "B", "sources": ["F.1-2", "F.2-1"], "verdict": "not-variant", "class": "same-rule", "title": "t", "why": "w"},
        {"id": "C", "sources": ["F.2-2", "F.2-3", "VCR-7.1"], "verdict": "not-variant", "class": "new-facility", "title": "t",
         "why": "w"},
        {"id": "D", "sources": ["FLAG-85-MOVE"], "verdict": "not-variant", "class": "same-rule", "title": "t", "why": "w"}],
        "flag-85": {"ALL": "all", "MOVE": "D"}}
    doc.update(over)
    return doc


def _found(doc, ctx=None):
    return T.problems(doc, RULES, ctx or _context())


def _has(problems, text):
    return any(text in p for p in problems)


def _ruling(item_id, **over):
    item = {"id": item_id, "sources": ["RULE-O-1"], "verdict": "not-variant", "class": "same-rule", "title": "t", "why": "w",
            "rows-older": ["O-1"], "rows-newer": ["N-1"], "quotes-older": [["§1985:VI.1", "good words here"]],
            "quotes-newer": [["§2002:14.1", "good words there"]]}
    item.update(over)
    return item


def case_00_a_well_formed_register_has_no_problem(expect):
    expect.equal("the planted register", _found(_register()), [])


def case_01_a_variant_names_its_change_rows_and_both_editions(expect):
    for name, over, text in (
            ("an unknown change", {"change": "moves"}, "change 'moves'"),
            ("no older row", {"rows-older": []}, "names the older edition's rows"),
            ("a row the older catalog lacks", {"rows-older": ["O-9"]}, "O-9"),
            ("a row the newer catalog lacks", {"rows-newer": ["N-9"]}, "N-9"),
            ("no newer quotation", {"quotes-newer": []}, "quotes both editions"),
            ("a class on a variant", {"class": "same-rule"}, "has no class")):
        doc = _register()
        doc["items"][0] = _variant("A", **over)
        expect(name, _has(_found(doc), text), str(_found(doc)))


def case_02_every_quotation_checks_and_is_long_enough(expect):
    doc = _register()
    doc["items"][0] = _variant("A", **{"quotes-older": [["§1985:VI.1", "bad words here"]]})
    expect("a quotation the checker refuses is named", _has(_found(doc), "the quotation is not in the text"), str(_found(doc)))
    doc["items"][0] = _variant("A", **{"quotes-older": [["§1985:VI.1", "good a"]]})
    expect("a quotation under the minimum", _has(_found(doc), "fewer than 3 real words"), str(_found(doc)))
    doc = _register()
    doc["items"].append(_ruling("E", **{"quotes-older": [["§1985:VI.1", "good a"]]}))
    refs = [{"item": i, "outcome": "UPHELD", "reason": "x"} for i in ("A", "B", "C", "D", "E")]
    expect.equal("an item that judges a rule leaves a short quotation to the checker", _found(doc, _context(refutations=refs)), [])


def case_03_a_diagram_has_no_quotation_only_where_the_item_holds_the_format(expect):
    doc = _register()
    doc["items"][0] = _variant("A", **{"rows-older": ["O-1", "O-FMT"], "quotes-older": [["§1985:VI.1", "good words here"],
                                                                                      ["§1985:VI.6.25.2", None]]})
    expect.equal("a format row the item names", _found(doc), [])
    doc["items"][0] = _variant("A", **{"quotes-older": [["§1985:VI.6.25.2", None]]})
    expect("a null quotation with no format row", _has(_found(doc), "names no printed format"), str(_found(doc)))


def case_04_a_not_variant_names_its_class_and_no_rows(expect):
    doc = _register()
    doc["items"][1]["class"] = "bogus"
    expect("an unknown class", _has(_found(doc), "class 'bogus'"), str(_found(doc)))
    doc = _register()
    doc["items"][1]["rows-older"] = ["O-1"]
    expect("rows on a not-variant", _has(_found(doc), "names no rows"), str(_found(doc)))
    doc = _register()
    del doc["items"][1]["why"]
    expect("no reason", _has(_found(doc), "says why"), str(_found(doc)))


def case_05_every_seed_item_is_judged_exactly_once(expect):
    doc = _register()
    doc["items"][1]["sources"] = ["F.1-2"]
    expect("F.2 item 1 judged by none", _has(_found(doc), "F.2 item 1 of the held newer text is judged by no register item"), str(_found(doc)))
    doc = _register()
    doc["items"][2]["sources"].append("F.1-1")
    expect("a source claimed by two items", _has(_found(doc), "is also A's"), str(_found(doc)))
    doc = _register()
    doc["items"][2]["sources"].append("F.2-9")
    expect("a source beyond the printed items", _has(_found(doc), "beyond the 3"), str(_found(doc)))
    doc = _register()
    doc["items"][2]["sources"].remove("VCR-7.1")
    expect("a Table 7 row judged by none", _has(_found(doc), "Table 7 row 7.1"), str(_found(doc)))
    doc = _register()
    doc["items"][2]["sources"].append("VCR-7.9")
    expect("a source that is no Table 7 row", _has(_found(doc), "no row of Table 7"), str(_found(doc)))
    doc = _register()
    doc["items"][2]["sources"].append("X-1")
    expect("a source of no known form", _has(_found(doc), "is none of"), str(_found(doc)))


def case_06_the_flag_85_options_resolve(expect):
    doc = _register()
    del doc["flag-85"]["MOVE"]
    expect("an option the text lists and the map lacks", _has(_found(doc), "flag-85 names ['MOVE']"), str(_found(doc)))
    doc = _register()
    doc["flag-85"]["MOVE"] = "Z"
    expect("an option mapped to no item", _has(_found(doc), "item 'Z' is not in the register"), str(_found(doc)))


def case_07_each_item_has_one_refutation_record(expect):
    refs = [{"item": i, "outcome": "UPHELD", "reason": "x"} for i in ("A", "B", "C")]
    expect("an item with no record", _has(_found(_register(), _context(refutations=refs)), "D: 0 refutation records"), "")
    refs = [{"item": i, "outcome": "UPHELD", "reason": "x"} for i in ("A", "A", "B", "C", "D")]
    expect("an item with two", _has(_found(_register(), _context(refutations=refs)), "A: 2 refutation records"), "")
    refs = [{"item": i, "outcome": "MAYBE", "reason": "x"} for i in ("A", "B", "C", "D")]
    expect("an unknown outcome", _has(_found(_register(), _context(refutations=refs)), "outcome 'MAYBE'"), "")
    refs = [{"item": i, "outcome": "UPHELD", "reason": ""} for i in ("A", "B", "C", "D")]
    expect("no reason", _has(_found(_register(), _context(refutations=refs)), "no reason"), "")


def case_08_the_register_reads_back_by_older_rule(expect):
    reg = T.variants.parse(copy.deepcopy(_register()))
    expect.equal("the variants", [i.id for i in reg.variants()], ["A"])
    expect.equal("a rule carries its items", [i.id for i in reg.by_rule()["O-1"]], ["A"])
    expect.equal("the editions of the edge", (reg.older, reg.newer), ("85", "2002"))
    expect.equal("a wrong edge is refused", _found(_register(edge="2002|2014")), ["edge is '2002|2014', not '85|2002'"])


def case_09_the_seed_texts_are_counted(expect):
    text = "#### F.1 A\n1) one\n2) two\n#### F.2 B\n1) x\n2) y\n3) z\n### Annex G"
    seeds = {"F.1": {"start": "#### F.1 A", "end": "#### F.2 "}, "F.2": {"start": "#### F.2 B", "end": "### Annex G"}}
    expect.equal("items by list", T.seed_counts(text.replace(") ", "\\) "), seeds), {"F.1": 2, "F.2": 3})


def case_10_an_item_that_judges_a_rule_is_a_variant_or_a_not_variant_that_names_it(expect):
    doc = _register()
    doc["items"].append(_ruling("E"))
    refs = [{"item": i, "outcome": "UPHELD", "reason": "x"} for i in ("A", "B", "C", "D", "E")]
    expect.equal("a not-variant that judges a rule names its rows", _found(doc, _context(refutations=refs)), [])
    doc["items"][-1]["sources"] = ["RULE-O-9"]
    expect("a RULE- source names a rule of the item", _has(_found(doc, _context(refutations=refs)), "RULE-O-9"), str(_found(doc)))
    doc["items"][-1] = _ruling("E", **{"rows-older": [], "rows-latest": ["L-1"], "sources": ["RULE-L-1"], "quotes-older": []})
    expect.equal("a rule of the newest text no older rule carries into", _found(doc, _context(refutations=refs)), [])
    doc["items"][-1]["rows-latest"] = ["L-9"]
    expect("a rows-latest rule the newest catalog lacks", _has(_found(doc, _context(refutations=refs)), "rows-latest names L-9"), "")
    doc = _register()
    doc["items"][1]["rows-latest"] = ["L-1"]
    expect("a change list's not-variant names no rows", _has(_found(doc), "only a RULE- item judges rules"), str(_found(doc)))
    doc = _register()
    doc["items"][0]["change"] = "removed"
    expect.equal("a removal is a change a variant may carry", _found(doc), [])


def case_11_the_register_reads_back_the_rules_it_clears(expect):
    doc = _register()
    doc["items"].append(_ruling("E"))
    doc["items"].append(_ruling("G", **{"sources": ["RULE-L-1"], "rows-older": [], "rows-latest": ["L-1"], "verdict": "variant",
                                        "change": "alters", "quotes-older": [["§1985:VI.1", "good words here"]]}))
    del doc["items"][-1]["class"]
    reg = T.variants.parse(doc)
    expect.equal("a not-variant clears the rules it judges", sorted(reg.cleared()), ["O-1"])
    expect.equal("a variant of a rule no older rule carries into is found by that rule", [i.id for i in reg.by_rule()["L-1"]], ["G"])


def _reach(doc, reach, judgments=None, refutations=(), points=None):
    return T.reach_problems(doc, {"edge": "85|2002", "reach": reach}, {"edge": "85|2002", "judgments": judgments or {}}, list(refutations), RULES,
                            points)


def case_12_each_variant_but_a_relaxation_has_one_reach_entry(expect):
    doc = _register()
    doc["items"].append(_variant("R", change="relaxes", sources=["F.2-4"]))
    ok = {"A": {"tokens": ["LABEL RECORDS?"], "why": "the clause"}}
    expect.equal("an entry for each non-relaxation variant is well formed", _reach(doc, ok), [])
    expect("a variant with no entry is named", _has(_reach(doc, {}), "A: a alters variant has no reach entry"), str(_reach(doc, {})))
    expect("a relaxation with an entry is refused", _has(_reach(doc, {**ok, "R": {"judged": "q?", "why": "w"}}), "R: a relaxation is reached by no test"), "")
    expect("an entry for no item is refused", _has(_reach(doc, {**ok, "Z": {"tokens": ["X"], "why": "w"}}), "Z: not a variant item"), "")
    expect("an entry with no why is refused", _has(_reach(doc, {"A": {"tokens": ["X"]}}), "no why"), "")
    expect("an entry that names no trigger is refused", _has(_reach(doc, {"A": {"why": "w"}}), "names no trigger"), "")
    expect("a token that does not compile is refused", _has(_reach(doc, {"A": {"tokens": ["("], "why": "w"}}), "does not compile"), "")
    expect("a point the catalog lacks is refused", _has(_reach(doc, {"A": {"points": ["p-9"], "why": "w"}}, points=frozenset({"p-1"})), "p-9"), "")
    expect.equal("a point the catalog holds passes", _reach(doc, {"A": {"points": ["p-1"], "why": "w"}}, points=frozenset({"p-1"})), [])


def case_13_each_judgment_has_one_refuter_record(expect):
    doc = _register()
    reach = {"A": {"tokens": ["X"], "judged": "q?", "why": "w"}}
    judged = {"t-1": {"A": {"reached": True, "why": "the line"}}}
    rec = {"test": "t-1", "item": "A", "outcome": "UPHELD", "reason": "r"}
    expect.equal("a judgment with one record is well formed", _reach(doc, reach, judged, [rec]), [])
    expect("a judgment with no record is named", _has(_reach(doc, reach, judged, []), "0 refuter records"), "")
    expect("a record with no judgment is named", _has(_reach(doc, reach, {}, [rec]), "no such judgment"), "")
    expect("a judgment with no reason is refused", _has(_reach(doc, reach, {"t-1": {"A": {"reached": True, "why": ""}}}, [rec]), "a judgment is"), "")
    expect("a judgment of an item whose reach asks no question is refused",
           _has(_reach(doc, {"A": {"tokens": ["X"], "why": "w"}}, judged, [rec]), "names no `judged` question"), "")


def case_18_what_a_refuter_owes_is_listed_and_only_that_is_recorded(expect):
    doc = {"items": [{"id": "A", "verdict": "variant", "title": "t", "why": "w"}, {"id": "B", "verdict": "not-variant", "title": "t", "why": "w"}]}
    reach = {"reach": {"A": {"judged": "q?"}}}
    judged = {"judgments": {"t-1": {"A": {"reached": True, "why": "y"}}, "t-2": {"A": {"reached": False, "why": "n"}}}}
    rec = {"test": "t-1", "item": "A", "outcome": "UPHELD", "reason": "r"}
    owing = T.owed(doc, reach, judged, [{"item": "A"}], [rec])
    expect.equal("the item and the judgment with no record", owing,
                 [{"item": "B", "verdict": "not-variant", "title": "t", "why": "w"},
                  {"test": "t-2", "item": "A", "question": "q?", "reached": False, "why": "n"}])
    outcomes = RULES["refutation"]["outcomes"]
    good = {**rec, "test": "t-2"}
    expect.equal("a record for each fits", T.misfit_records([good, {"item": "B", "outcome": "AMENDED", "reason": "r"}], owing, outcomes), [])
    expect("a record nothing owes does not", _has(T.misfit_records([rec], owing, outcomes), "no such record is owed"), "")
    expect("nor a second one", _has(T.misfit_records([good, good], owing, outcomes), "record 2"), "")
    expect("nor one with no reason", _has(T.misfit_records([{**good, "reason": ""}], owing, outcomes), "and a reason"), "")
    lost = _reach(_register(), {"A": {"judged": "q?", "tokens": ["X"], "why": "w"}}, {"t-1": {"A": {"reached": True, "why": "y"}}}, [])
    expect("the message of a missing record names what settles it", _has(lost, "cobol-refuter") and _has(lost, "--record FILE --edge '85|2002'"), str(lost))


def case_14_a_token_no_program_matches_is_dead(expect):
    entries = {"reach": {"A": {"tokens": ["ALL <A:[2-9]:[^>]*>"], "written": ["REPLACE"], "why": "w"}}}
    programs = [("MOVE ALL <A:2:AB> TO X", "REPLACE ==A== BY ==B== ."), ("STOP RUN", "STOP RUN")]
    expect.equal("tokens and written patterns that match a program are alive", T.dead_token_problems(entries, programs), [])
    dead = {"reach": {"A": {"tokens": ["ALL <A:[2-9]:"], "why": "w"}, "B": {"written": ["REPLACE"], "tokens": ["STOP"], "why": "w"}}}
    got = T.dead_token_problems(dead, [("MOVE ALL <A:2:AB> TO X", "MOVE ALL <A:2:AB> TO X")])
    expect("a token that ends inside a stand-in is named", len(got) == 3 and "reach A: tokens pattern 'ALL <A:[2-9]:'" in got[0], str(got))
    expect("a written pattern is read against the written text, a tokens pattern against the stream", "reach B: tokens pattern 'STOP'" in got[1] and "reach B: written pattern 'REPLACE'" in got[2], str(got))
    expect("a written pattern is not read against the stream", T.dead_token_problems({"reach": {"A": {"written": ["REPLACE"], "why": "w"}}},
           [("REPLACE X", "X")]) != [], "")


def case_15_each_edge_names_its_own_seed_lists_and_directive(expect):
    source = T.source_pattern(["E.2", "E.3"], "FLAG-02")
    for form, held in (("E.2-14", True), ("E.3-17-a", True), ("VCR-7.134", True), ("FLAG-02-MOVE", True), ("RULE-2002-GR-1.1-1", True),
                       ("F.1-1", False), ("FLAG-85-MOVE", False)):
        expect.equal(f"{form} is {'a' if held else 'no'} source of the edge", bool(source.match(form)), held)
    expect.equal("the register's key for the options follows the older edition", [T.variants.flag_key(e) for e in ("85|2002", "2002|2014")],
                 ["flag-85", "flag-02"])


def case_16_a_later_edge_judges_the_table_7_rows_the_earlier_register_leaves_to_it(expect):
    from types import SimpleNamespace as NS
    register = NS(items=(NS(klass="later-edge", sources=("VCR-7.2", "F.2-9")), NS(klass="same-rule", sources=("VCR-7.3",))))
    expect.equal("its later-edge Table 7 rows, and no other source", T.later_edge_rows(register), frozenset({"7.2"}))


def case_17_the_options_of_a_flag_directive_end_at_the_next_clause(expect):
    text = ("#### 7.3.12 FLAG-02 directive\n   a) ALL: every option\n## Page 80\n   b) MOVE: a move\n"
            "#### 7.3.13 FLAG-85 directive\n   a) ZERO-LENGTH: another directive's\n")
    expect.equal("a page heading does not end the list and the next clause does", T.flag_options(text, "7.3.12 FLAG-02"),
                 frozenset({"ALL", "MOVE"}))


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
