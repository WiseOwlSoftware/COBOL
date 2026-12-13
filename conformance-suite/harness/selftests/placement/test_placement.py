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


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
