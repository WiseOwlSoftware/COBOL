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
CHANGES = {"alters": {"expression": "per-edition-out"}, "restricts": {"expression": "flagged-twin"},
           "relaxes": {"expression": "newer-form-twin"}, "removed": {"expression": "not-placed"}}


def _item(item_id, change, rows, latest=()):
    return V.Item(item_id, (item_id,), "variant", "t", change, None, tuple(rows), (), tuple(latest), (), (), "")


def _cleared(item_id, rows, latest=()):
    return V.Item(item_id, (f"RULE-{item_id}",), "not-variant", "t", None, "same-rule", tuple(rows), (), tuple(latest), (), (), "")


EDGE = V.Register("85|2002", "85", "2002", (_item("I-alters", "alters", ["R-a"]), _item("I-restricts", "restricts", ["R-r"]),
                                            _item("I-gone", "removed", ["R-gone"]), _item("I-relaxes", "relaxes", ["R-x"]),
                                            _item("I-latest", "alters", [], ["L-1"]),
                                            _cleared("I-same", ["R-changed"], ["L-2"])), {})
OLDER = {"R-a": {}, "R-r": {}, "R-x": {}, "R-kept": {}, "R-changed": {}, "R-gone": {}, "R-other": {}}
EDGE_ROWS = {"R-a": {"next": {"kind": "KEPT"}}, "R-r": {"next": {"kind": "KEPT"}}, "R-x": {"next": {"kind": "CHANGED"}},
             "R-kept": {"next": {"kind": "KEPT"}},
             "R-changed": {"next": {"kind": "CHANGED"}}, "R-gone": {"next": {"kind": "REMOVED"}},
             "R-other": {"next": {"kind": "CHANGED"}}, "N-1": {}}


def _stand(rules, successors=None):
    return T.standing(rules, EDGE_ROWS, OLDER, successors or {}, EDGE, CHANGES)


def case_04_a_test_is_classed_by_the_strongest_change_its_rules_meet(expect):
    expect.equal("a kept rule with no variant is unchanged", _stand(["R-kept"]).klass, "unchanged")
    expect.equal("an altering variant needs a per-edition output", _stand(["R-kept", "R-a"]).klass, "per-edition-out")
    expect.equal("a restricting variant needs a flagged twin, over an altering one", _stand(["R-a", "R-r"]).klass, "flagged-twin")
    got = _stand(["R-a", "R-r"]).hits
    expect.equal("each hit names the rule, the item and the change", got, (("R-a", "I-alters", "alters"), ("R-r", "I-restricts", "restricts")))


def case_05_a_rule_no_change_record_clears_leaves_the_test_unresolved(expect):
    expect.equal("a changed rule with no variant", _stand(["R-other"]).klass, "unresolved")
    expect.equal("a rule with no older source", _stand(["N-9"]).klass, "unresolved")
    expect.equal("a newer rule stands for the older rule that carries into it", _stand(["N-1"], {"N-1": ["R-r"]}).klass, "flagged-twin")
    expect.equal("a variant outranks an unresolved rule", _stand(["R-changed", "R-a"]).klass, "per-edition-out")


def case_06_a_test_across_a_variant_is_refused_unless_it_holds_the_output(expect):
    twin = _stand(["R-r"])
    got = T.variant_refusals(["85", "2002"], False, twin, CHANGES)
    expect("a restriction accepted on both sides is refused whatever its outputs", len(got) == 1 and "flagged twin" in got[0], str(got))
    expect.equal("even with a newer output", len(T.variant_refusals(["85", "2002"], True, twin, CHANGES)), 1)
    alters = _stand(["R-a"])
    got = T.variant_refusals(["85", "2002"], False, alters, CHANGES)
    expect("an alteration with no newer output is refused", len(got) == 1 and "<id>.2002.out" in got[0], str(got))
    expect.equal("the newer output clears it", T.variant_refusals(["85", "2002"], True, alters, CHANGES), [])
    expect.equal("one side only is never refused", T.variant_refusals(["85"], False, twin, CHANGES), [])
    expect.equal("newer side only is never refused", T.variant_refusals(["2002", "2023"], False, twin, CHANGES), [])
    expect.equal("an unchanged test is never refused", T.variant_refusals(["85", "2002"], False, _stand(["R-kept"]), CHANGES), [])


def case_07_the_older_rules_a_newer_rule_carries_from(expect):
    rows = {"A": {"next": {"to": ["N-1", "N-2"]}}, "B": {"next": {"to": ["N-1"]}}, "C": {}, "D": {"next": None}}
    expect.equal("successors inverts next.to", T.successors(rows, ["A", "B", "C", "D"]), {"N-1": ["A", "B"], "N-2": ["A"]})


def case_08_a_register_item_clears_or_removes_a_rule_its_change_record_leaves_open(expect):
    expect.equal("a not-variant item clears a changed rule", _stand(["R-changed"]).klass, "unchanged")
    expect.equal("a not-variant item clears a rule of the newest text with no older source", _stand(["L-2"]).klass, "unchanged")
    expect.equal("a variant of a rule of the newest text with no older source is a hit", _stand(["L-1"]).hits, (("L-1", "I-latest", "alters"),))
    expect.equal("a removed facility is not placed at the newer edition, over a twin", _stand(["R-r", "R-gone"]).klass, "not-placed")
    got = T.variant_refusals(["85", "2002"], True, _stand(["R-gone"]), CHANGES)
    expect("a removal accepted on both sides is refused", len(got) == 1 and "no longer describes" in got[0], str(got))
    expect.equal("accepted at the older edition only is not refused", T.variant_refusals(["85"], False, _stand(["R-gone"]), CHANGES), [])




def case_09_a_relaxation_leaves_a_test_of_the_older_form_standing_on_both_sides(expect):
    # A test accepted at 85 obeys the restriction 2002 lifts, so its source is legal at 2002 too (pb1129_rd_code_literal on
    # VCR-7.94); only a test of the newly legal form is a twin, and placement never sees it at 85.
    relaxed = _stand(["R-x"])
    expect.equal("a relaxation alone stands unchanged, though its change record says CHANGED", relaxed.klass, "unchanged")
    expect.equal("its hit is still recorded", relaxed.hits, (("R-x", "I-relaxes", "relaxes"),))
    expect.equal("accepted on both sides across it is not refused", T.variant_refusals(["85", "2002"], False, relaxed, CHANGES), [])
    expect.equal("it does not hide a stronger change", _stand(["R-x", "R-r"]).klass, "flagged-twin")
    expect.equal("nor an altering one", _stand(["R-x", "R-a"]).klass, "per-edition-out")
    expect.equal("nor an unresolved rule", _stand(["R-x", "R-other"]).klass, "unresolved")


def case_10_an_expression_placement_does_not_know_is_refused_loudly(expect):
    edge = V.Register("85|2002", "85", "2002", (_item("I-new", "widens", ["R-a"]),), {})
    try:
        T.standing(["R-a"], EDGE_ROWS, OLDER, {}, edge, {"widens": {"expression": "something-new"}})
    except ValueError as e:
        expect("the error names the change and the expression", "widens" in str(e) and "something-new" in str(e), str(e))
    else:
        expect("an unknown expression raises", False, "no error")


def case_11_an_unchanged_test_is_placed_by_its_accept_field_alone(expect):
    order = ["85", "2002", "2014", "2023"]
    expect.equal("the newer edition joins in the order of the editions", T.placed(["85", "2014"], "2002", order), ["85", "2002", "2014"])
    src = ("      *>--- conformance-case\n      *> id: t\n      *> accept: [85]\n      *> source-format: fixed\n"
           "      *>---\n       IDENTIFICATION DIVISION.\n")
    expect.equal("only the header's accept line changes", T.with_accept(src, "[85, 2002]"), src.replace("accept: [85]", "accept: [85, 2002]"))
    crlf = src.replace("\n", "\r\n")
    expect.equal("a CRLF file keeps its line ends", T.with_accept(crlf, "{from: 85}"), crlf.replace("accept: [85]", "accept: {from: 85}"))
    expect.equal("a header with no accept line is refused", T.with_accept(src.replace("      *> accept: [85]\n", ""), "[85, 2002]"), None)
    expect.equal("a wrapped accept is refused", T.with_accept(src.replace("[85]\n", "[85,\n      *>     2002]\n"), "[85]"), None)

if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
