#!/usr/bin/env python3
"""The placement of a test on the windows of its facilities (DESIGN-conformance-suite.md section 3.5, kb/Work PB4689): the
facility each witnessed rule names, the constructs a test declares, and what stops an accepted edition standing on them."""
import sys

import selftest_cases
from standard_streams import ensure_utf8

T = selftest_cases.subject(__file__)   # conformance-suite/harness/placement.py
F = T.facility

WINDOW = F.Window
REGISTRY = F.Registry({
    "construct:c-2002": WINDOW(("2002", "2014", "2023"), 2002),
    "construct:c-gone-2002": WINDOW(("85",), 85),
    "function:ABS": WINDOW(("2014", "2023"), 2014),
})
ROWS = {"GR-1": {"facility": "function:ABS"}, "GR-2": {}, "GR-3": {"facility": "construct:c-2002"},
        "GR-4": {"facility": "function:NOSUCH"}}


def case_00_a_rules_facility_is_derived(expect):
    expect.equal("a rule with none, or no row, contributes nothing", T.derived(["GR-1", "GR-2", "GR-3", "GR-9"], ROWS),
                 {"function:ABS": ["GR-1"], "construct:c-2002": ["GR-3"]})
    expect.equal("a rule named twice is listed twice, in order", T.derived(["GR-1", "GR-1"], ROWS),
                 {"function:ABS": ["GR-1", "GR-1"]})


def case_01_an_edition_outside_a_derived_window_is_refused(expect):
    expect.equal("an edition inside every window passes", T.refusals(["2014"], [], ["GR-1", "GR-3"], ROWS, REGISTRY), [])
    got = T.refusals(["2002", "2014"], [], ["GR-1"], ROWS, REGISTRY)
    expect("an edition before the window is refused, naming the facility and the rule",
           len(got) == 1 and "accepted at 2002" in got[0] and "function:ABS" in got[0] and "GR-1" in got[0], str(got))
    got = T.refusals(["2014"], [], ["GR-4"], ROWS, REGISTRY)
    expect("a derived facility no register holds is refused", len(got) == 1 and "no register holds" in got[0], str(got))


def case_02_a_declared_construct_must_exist_and_hold_the_edition(expect):
    got = T.refusals(["2014"], ["c-gone-2002"], [], ROWS, REGISTRY)
    expect("a construct that is gone at the edition is refused", len(got) == 1 and "the construct c-gone-2002" in got[0], str(got))
    got = T.refusals(["2014"], ["nope"], [], ROWS, REGISTRY)
    expect("an unknown construct is refused", len(got) == 1 and "does not have" in got[0], str(got))
    expect.equal("a construct declared and derived is one need", T.refusals(["2014"], ["c-2002"], ["GR-3"], ROWS, REGISTRY), [])
    expect.equal("a construct is a `construct:` facility", T.declared("c-2002"), "construct:c-2002")


def case_03_the_latest_introduction_of_the_declared_constructs(expect):
    expect.equal("the latest introduction", T.introduced(["c-2002", "c-gone-2002"], REGISTRY), 2002)
    expect.equal("none declared", T.introduced([], REGISTRY), None)
    expect.equal("only unknown ones", T.introduced(["nope"], REGISTRY), None)


V = T.variants
R = T.reach
CHANGES = {"alters": {"expression": "per-edition-out"}, "restricts": {"expression": "flagged-twin"},
           "relaxes": {"expression": "relaxation"}, "removed": {"expression": "not-placed"}}


def _item(item_id, change, rows, latest=()):
    return V.Item(item_id, (item_id,), "variant", "t", change, None, tuple(rows), (), tuple(latest), (), (), "")


def _cleared(item_id, rows, latest=()):
    return V.Item(item_id, (f"RULE-{item_id}",), "not-variant", "t", None, "same-rule", tuple(rows), (), tuple(latest), (), (), "")


EDGE = V.Register("85|2002", "85", "2002", (_item("I-alters", "alters", ["R-a"]), _item("I-restricts", "restricts", ["R-r"]),
                                            _item("I-gone", "removed", ["R-gone"]), _item("I-latest", "alters", [], ["L-1"]),
                                            _item("I-relax", "relaxes", ["R-x"]), _item("I-pts", "restricts", ["R-p"]),
                                            _item("I-new", "restricts", ["R-n"]), _item("I-rep", "restricts", ["R-rep"]), _cleared("I-same", ["R-changed"], ["L-2"])), {})
OLDER = {"R-a": {}, "R-r": {}, "R-kept": {}, "R-changed": {}, "R-gone": {}, "R-other": {}, "R-x": {}, "R-p": {}, "R-n": {}, "R-rep": {}}
SPEC = R.Spec
REACH = R.Reach("85|2002", {
    "I-alters": SPEC((), (R.trigger("ALTERS-X"),), (), False, "does the output differ?", "w"),
    "I-restricts": SPEC((), (R.trigger("FORM-R"),), (), False, None, "w"),
    "I-gone": SPEC((), (R.trigger("GONE"),), (), False, None, "w"),
    "I-latest": SPEC((), (), (), False, "does it?", "w"),
    "I-pts": SPEC(("pt-1",), (), (), False, None, "w"),
    "I-new": SPEC((), (), (), True, None, "w"),
    "I-rep": SPEC((), (), (R.trigger("REPLACE"),), False, None, "w"),
}, {"t-2": {"I-alters": R.Judgment(True, "w"), "I-latest": R.Judgment(False, "w")},
    "t-neg": {"I-relax": R.Judgment(True, "w")}}, frozenset({"NEWWORD"}))


def _stand(rules, stream="", successors=None, test="t-1", points=frozenset(), written=""):
    return T.standing(test, stream, written, points, rules, OLDER, successors or {}, EDGE, CHANGES, REACH)


def case_04_a_test_is_classed_by_what_its_program_reaches(expect):
    expect.equal("a program reaching nothing is unchanged, whatever rules it names", _stand(["R-a", "R-r"]).klass, "unchanged")
    expect.equal("a rule with no recorded variant is unchanged", _stand(["R-kept"]).klass, "unchanged")
    expect.equal("a candidate no judgment decides is unresolved", _stand(["R-a"], "ALTERS-X").klass, "unresolved")
    expect.equal("a judged candidate decided as reached needs a per-edition output", _stand(["R-a"], "ALTERS-X", test="t-2").klass, "per-edition-out")
    expect.equal("a token that reaches a restriction is a flagged twin, over an altering one", _stand([], "ALTERS-X FORM-R", test="t-2").klass, "flagged-twin")
    got = _stand([], "ALTERS-X FORM-R", test="t-2").hits
    expect.equal("each hit names the item's first rule, the item and the change", got, (("R-a", "I-alters", "alters"), ("R-r", "I-restricts", "restricts")))
    expect.equal("a token inside another word is not the word", _stand([], "XFORM-RY").klass, "unchanged")
    expect.equal("a restricting token needs no rule named", _stand([], "A FORM-R B").klass, "flagged-twin")


def case_05_a_point_a_judgment_and_a_reserved_word_reach_an_item(expect):
    expect.equal("a credited point reaches an item", _stand([], points=frozenset({"pt-1"})).klass, "flagged-twin")
    expect.equal("another point does not", _stand([], points=frozenset({"pt-2"})).klass, "unchanged")
    expect.equal("a word the newer edition reserves reaches an item", _stand([], "MOVE NEWWORD TO X").klass, "flagged-twin")
    expect.equal("a candidate of a rule-named item needs the rule", _stand([], "", test="t-2").klass, "unchanged")
    expect.equal("a judged candidate decided as not reached is unchanged", _stand(["L-1"], test="t-2").klass, "unchanged")
    expect.equal("a rule-named candidate with no judgment is unresolved", _stand(["L-1"]).klass, "unresolved")
    expect.equal("a written token reads the program before its REPLACE statements act", _stand([], "A B", written="X REPLACE Y").klass, "flagged-twin")
    expect.equal("a stream token is not read in the written text", _stand([], "A B", written="FORM-R").klass, "unchanged")
    expect.equal("a stand-in closed by its token matches whole", R.token_pattern("ALL <A:[2-9]:[^>]*>").search("MOVE ALL <A:2:AB> TO X") is not None, True)
    expect.equal("a token that ends inside a stand-in matches nothing", R.token_pattern("ALL <A:[2-9]:").search("MOVE ALL <A:2:AB> TO X"), None)
    expect.equal("a newer rule stands for the older rule that carries into it", _stand(["N-1"], "FORM-R", {"N-1": ["R-r"]}).klass, "flagged-twin")


def case_06_a_test_across_a_variant_is_refused_unless_it_holds_the_output(expect):
    twin = _stand([], "FORM-R")
    got = T.variant_refusals(["85", "2002"], False, twin, CHANGES)
    expect("a restriction accepted on both sides is refused whatever its outputs", len(got) == 1 and "flagged twin" in got[0], str(got))
    expect.equal("even with a newer output", len(T.variant_refusals(["85", "2002"], True, twin, CHANGES)), 1)
    alters = _stand([], "ALTERS-X", test="t-2")
    got = T.variant_refusals(["85", "2002"], False, alters, CHANGES)
    expect("an alteration with no newer output is refused", len(got) == 1 and "<id>.2002.out" in got[0], str(got))
    expect.equal("the newer output clears it", T.variant_refusals(["85", "2002"], True, alters, CHANGES), [])
    got = T.variant_refusals(["85", "2002"], True, _stand([], "ALTERS-X"), CHANGES)
    expect("a candidate no judgment decides is refused", len(got) == 1 and "no judgment decides" in got[0], str(got))
    expect.equal("one side only is never refused", T.variant_refusals(["85"], False, twin, CHANGES), [])
    expect.equal("newer side only is never refused", T.variant_refusals(["2002", "2023"], False, twin, CHANGES), [])
    expect.equal("an unchanged test is never refused", T.variant_refusals(["85", "2002"], False, _stand(["R-kept"]), CHANGES), [])


def case_07_the_older_rules_a_newer_rule_carries_from(expect):
    rows = {"A": {"next": {"to": ["N-1", "N-2"]}}, "B": {"next": {"to": ["N-1"]}}, "C": {}, "D": {"next": None}}
    expect.equal("successors inverts next.to", T.successors(rows, ["A", "B", "C", "D"]), {"N-1": ["A", "B"], "N-2": ["A"]})


def case_08_a_register_item_clears_or_removes_what_its_rule_leaves_open(expect):
    expect.equal("a rule a not-variant item clears is unchanged", _stand(["R-changed"]).klass, "unchanged")
    expect.equal("a variant of a rule of the newest text with no older source is a candidate until judged", _stand(["L-1"], test="t-3").klass, "unresolved")
    expect.equal("a removed facility the program writes is not placed at the newer edition, over a twin", _stand([], "FORM-R GONE").klass, "not-placed")
    got = T.variant_refusals(["85", "2002"], True, _stand([], "GONE"), CHANGES)
    expect("a removal accepted on both sides is refused", len(got) == 1 and "no longer describes" in got[0], str(got))
    expect.equal("accepted at the older edition only is not refused", T.variant_refusals(["85"], False, _stand([], "GONE"), CHANGES), [])


def case_09_a_relaxation_reaches_only_a_test_the_older_edition_refuses(expect):
    # A test accepted at 85 obeys the restriction 2002 lifts, so its source is legal at 2002 too (pb1129_rd_code_literal on
    # VCR-7.94); only a test of the newly legal form, which 85 refuses, is reached.
    relaxed = _stand(["R-x"], "X")
    expect.equal("a relaxation is no hit of a program the older edition accepts", relaxed.klass, "unchanged")
    expect.equal("accepted on both sides across it is not refused", T.variant_refusals(["85", "2002"], False, relaxed, CHANGES), [])
    expect.equal("it does not hide a stronger change", _stand(["R-x"], "FORM-R").klass, "flagged-twin")

    def neg(test, rules=("R-x",)):
        return T.standing_negative(test, rules, OLDER, {}, EDGE, CHANGES, REACH)

    expect.equal("a refused test whose violation is judged the relaxed form", neg("t-neg").klass, "relaxation")
    expect.equal("a refused test with no judgment is unresolved", neg("t-new").klass, "unresolved")
    expect.equal("a refused test of another rule stays as it is", neg("t-neg", ("R-kept",)).klass, "unchanged")


def case_10_an_unchanged_test_is_placed_by_its_accept_field_alone(expect):
    order = ["85", "2002", "2014", "2023"]
    expect.equal("the newer edition joins in the order of the editions", T.placed(["85", "2014"], "2002", order), ["85", "2002", "2014"])
    src = ("      *>--- conformance-case\n      *> id: t\n      *> accept: [85]\n      *> source-format: fixed\n"
           "      *>---\n       IDENTIFICATION DIVISION.\n")
    expect.equal("only the header's accept line changes", T.with_accept(src, "[85, 2002]"), src.replace("accept: [85]", "accept: [85, 2002]"))
    crlf = src.replace("\n", "\r\n")
    expect.equal("a CRLF file keeps its line ends", T.with_accept(crlf, "{from: 85}"), crlf.replace("accept: [85]", "accept: {from: 85}"))
    expect.equal("a header with no accept line is refused", T.with_accept(src.replace("      *> accept: [85]\n", ""), "[85, 2002]"), None)
    expect.equal("a wrapped accept is refused", T.with_accept(src.replace("[85]\n", "[85,\n      *>     2002]\n"), "[85]"), None)

def case_11_an_unchanged_test_whose_twin_differs_is_a_miss(expect):
    import tempfile
    from pathlib import Path
    from types import SimpleNamespace as NS
    with tempfile.TemporaryDirectory() as tmp:
        root = Path(tmp)
        (root / "a.out").write_bytes(b"X\n")
        (root / "b.out").write_bytes(b"Y\n")

        def case(test_id, accept, outputs=None, flag_at=None, stream="PROGRAM-ID . P WORKING-STORAGE ."):
            return NS(test_id=test_id, accept=accept, outputs=outputs or {}, flag=NS(at=flag_at, refused_at=flag_at) if flag_at else None, stream=stream)

        mine = case("t-a_85", ["85"], {(None, ()): Path("a.out")})
        same = case("t-a_2002", ["2002"], {(None, ()): Path("a.out")})
        other = case("t-a-2002", ["2002"], {(None, ()): Path("b.out")})
        flagged = case("t-a_2002", [], flag_at=["2002"])
        unchanged = T.Standing("unchanged", (), ())
        expect.equal("twin ids drop the edition mark and add the newer one", T.twin_ids("t-a_85"), ("t-a_2002", "t-a-2002"))
        expect.equal("a twin with the same output is no miss", T.twin_misses(mine, unchanged, {"t-a_2002": same}, root), [])
        got = T.twin_misses(mine, unchanged, {"t-a-2002": other}, root)
        expect("a twin that expects another output is named", len(got) == 1 and "expects another output" in got[0], str(got))
        got = T.twin_misses(mine, unchanged, {"t-a_2002": flagged}, root)
        expect("a twin flagged at the newer edition is named", len(got) == 1 and "is flagged at 2002" in got[0], str(got))
        rewritten = case("t-a-2002", ["2002"], {(None, ()): Path("b.out")}, stream="PROGRAM-ID . Q DISPLAY .")
        expect.equal("a twin that is another program proves nothing", T.twin_misses(mine, unchanged, {"t-a-2002": rewritten}, root), [])
        own = case("t-b", ["85", "2002"], {(None, ()): Path("a.out"), ("2002", ()): Path("b.out")})
        got = T.twin_misses(own, unchanged, {}, root)
        expect("its own newer output that differs is named", len(got) == 1 and "its own 2002 expected output differs" in got[0], str(got))
        expect.equal("a class other than unchanged is never a miss",
                     T.twin_misses(mine, T.Standing("flagged-twin", (), ()), {"t-a-2002": other}, root), [])



def case_12_an_expression_placement_does_not_know_is_refused_loudly(expect):
    edge = V.Register("85|2002", "85", "2002", (_item("I-alters", "widens", ["R-a"]),), {})
    try:
        T.standing("t-1", "ALTERS-X", "", frozenset(), ["R-a"], OLDER, {}, edge, {"widens": {"expression": "something-new"}}, REACH)
    except ValueError as e:
        expect("the error names the change and the expression", "widens" in str(e) and "something-new" in str(e), str(e))
    else:
        expect("an unknown expression raises", False, "no error")


def case_13_place_leaves_a_negative_test_and_a_test_whose_rules_miss_the_newer_edition(expect):
    import tempfile
    from pathlib import Path
    from types import SimpleNamespace as NS
    header = ("      *>--- conformance-case\n      *> id: {id}\n      *> accept: [85]\n      *> source-format: fixed\n"
              "      *>---\n       IDENTIFICATION DIVISION.\n")
    edge = V.Register("85|2002", "85", "2002", (), {})
    unchanged = T.Standing("unchanged", (), ())
    with tempfile.TemporaryDirectory() as tmp:
        root = Path(tmp)
        for name in ("a", "b", "n"):
            (root / f"{name}.cob").write_text(header.format(id=name), encoding="utf-8", newline="\n")
        cases = [(NS(test_id="a", accept=["85"], path="a.cob", rules=["r-ok"]), unchanged),
                 (NS(test_id="b", accept=["85"], path="b.cob", rules=["r-85-only"]), unchanged),
                 (NS(test_id="n", accept=[], path="n.cob", rules=["r-ok"]), unchanged)]
        got = T.place(cases, edge, ["85", "2002", "2014", "2023"], root, lambda c: c.rules == ["r-ok"])
        expect.equal("one test written and one held back by its rules", got, (1, 1))
        expect("the placed test names 2002", "accept: [85, 2002]" in (root / "a.cob").read_text(encoding="utf-8"))
        expect("the held-back test is unchanged", "accept: [85]\n" in (root / "b.cob").read_text(encoding="utf-8"))
        expect("the negative test is unchanged", "accept: [85]\n" in (root / "n.cob").read_text(encoding="utf-8"))


def case_14_an_edge_with_no_reach_classes_a_test_by_the_rules_it_names(expect):
    edge = V.Register("2002|2014", "2002", "2014", (_item("I-alters", "restricts", ["R-a"]), _item("I-relaxes", "widens", ["R-b"])), {})
    changes = {"restricts": {"expression": "per-edition-out"}, "widens": {"expression": "relaxation"}}
    older = {"R-a": {}, "R-b": {}, "R-c": {}}
    got = {r: T.standing_by_rule([r], older, {}, edge, changes).klass for r in older}
    expect.equal("a rule a variant alters holds the test back, a relaxed or unaltered one does not", got,
                 {"R-a": "unresolved", "R-b": "unchanged", "R-c": "unchanged"})


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
