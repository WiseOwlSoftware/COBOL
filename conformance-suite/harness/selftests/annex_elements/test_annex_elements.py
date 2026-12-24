#!/usr/bin/env python3
"""annex_elements.py on planted texts and on the held ones (DESIGN-conformance-suite.md §3.1 `requires`): the elements each
edition's own list has, which 2023 element each older one is, the names a test judged at some editions may hold, and what a
profile must claim for them at each edition."""
import json
import sys
from pathlib import Path

import selftest_cases
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

T = selftest_cases.subject(__file__)   # conformance-suite/harness/annex_elements.py

REPO = Path(__file__).resolve().parents[4]

TEXTS = {
    "2002": "#### B.2 Other\n\n1\\) not one\n\n#### B.3 Processor-dependent language element list\n\n1\\) Screens.\n\n"
            "## Page 719\n\n9\\) Padding.\n\n### Annex C\n\n7\\) not one\n",
    "2014": "B.3 a contents line\n\n#### A.3 Processor-dependent list\n\n6\\) FLOAT-BINARY.\n   a) a part\n\n#### A.4 Optional\n\n"
            "1\\) not one\n\n##### A.4.1 Screens\n\n1\\) ACCEPT\n\n##### A.4.2 ARITHMETIC IS STANDARD\n\n### Annex B\n",
    "2023": "### A.3 Processor-dependent list\n\n12\\) FLOAT-BINARY.\n\n### A.4 Optional\n\n#### A.4.1 General\n\n"
            "#### A.4.2 Screens\n\n#### A.4.12 RESUME\n",
}
TABLE = {"$comment": ["x"], "2002": {"B.3-1": "A.4.2", "B.3-9": None}, "2014": {"A.3-6": "A.3-12", "A.4.1": "A.4.2", "A.4.2": None}}


def _load(table, texts=TEXTS):
    path = scratch_dir("annex-elements") / T.FILE
    path.write_text(json.dumps(table), encoding="utf-8")
    return T.load(path, texts)


def case_00_each_text_gives_its_own_list(expect):
    expect.equal("2002's Annex B.3, a page heading inside it, no item of another clause", sorted(T.elements_of(TEXTS["2002"], "2002")),
                 ["B.3-1", "B.3-9"])
    expect.equal("2014's A.3 items and A.4 modules, A.4.1 among them", sorted(T.elements_of(TEXTS["2014"], "2014")),
                 ["A.3-6", "A.4.1", "A.4.2"])
    expect.equal("2023's, whose A.4.1 is the list's General", sorted(T.elements_of(TEXTS["2023"], "2023")), ["A.3-12", "A.4.12", "A.4.2"])


def case_01_the_file_has_every_older_element_and_no_other(expect):
    expect.equal("a whole file has no problem", _load(TABLE)[1], [])
    expect.equal("an element with no entry, an entry no text lists, a value that is no 2023 element, an edition with no list",
                 _load({"2002": {"B.3-1": "A.4.2"}, "2014": {**TABLE["2014"], "A.3-7": None, "A.3-6": "A.3-99"}, "85": {}})[1],
                 ["2002: B.3-9 has no entry (the 2023 element it is, or null)", "2014: A.3-7 is no element the 2014 text lists",
                  "2014: A.3-6 is 'A.3-99', no 2023 element", "'85' is no older edition with a list"])
    expect("a list no element was read from is a problem",
                "no element of B.3 was read from the 2002 text" in _load(TABLE, {**TEXTS, "2002": ""})[1])


def case_02_a_test_names_an_element_one_way(expect):
    el, _ = _load(TABLE)
    expect.equal("a 2023 name at 2023, and an older edition's own names where the test is not judged at 2023",
                 [el.problem("A.3-12", ["2014", "2023"]), el.problem("2014-A.3-6", ["2014"]), el.problem("2002-B.3-1", ["2002", "2014"])],
                 [None, None, None])
    expect.equal("an element 2023 does not list has its own edition's name in every test", el.problem("2014-A.4.2", ["2014", "2023"]), None)
    expect.equal("a 2023 name in a test not judged there: the names to write, or that the element is required there",
                 [el.problem("A.4.2", ["2002", "2014"]), el.problem("A.4.12", ["2002"])],
                 ["requires names 'A.4.2', a 2023 element, but the test is not judged at 2023: it names the elements of its own "
                  "editions' lists (2002-B.3-1, 2014-A.4.1)",
                  "requires names 'A.4.12', a 2023 element, but the test is not judged at 2023: it names the elements of its own "
                  "editions' lists (none lists this one, so the element is required there)"])
    expect.equal("an older name of a 2023 element in a test judged at 2023, and a name of an edition the test is not judged at",
                 [el.problem("2014-A.3-6", ["2014", "2023"]), el.problem("2014-A.3-6", ["2002"])],
                 ["requires names '2014-A.3-6', which is the 2023 element 'A.3-12': a test judged at 2023 names it so",
                  "requires names '2014-A.3-6', an element of 2014's list, but the test is not judged at 2014"])
    expect.equal("a construct row, and a program no edition's suite judges, are not this rule's",
                 [el.problem("communication-facility", ["2002"]), el.problem("A.4.12", [])], [None, None])


def case_03_a_claim_is_asked_where_the_edition_lists_the_element(expect):
    el, _ = _load(TABLE)
    expect.equal("the 2023 name at 2023, at an older edition that lists the element, and at 85 as written",
                 [el.claims(["A.3-12"], e) for e in ("2023", "2014", "85")], [["A.3-12"]] * 3)
    expect.equal("nothing at an edition that does not list it: every implementation provides it there",
                 [el.claims(["A.4.12"], "2002"), el.claims(["A.4.12"], "2014"), el.claims(["A.4.12"], "2023")], [[], [], ["A.4.12"]])
    expect.equal("an older name is the 2023 element's claim, at its own edition alone",
                 [el.claims(["2002-B.3-1", "2014-A.4.1"], e) for e in ("2002", "2014", "85")], [["A.4.2"], ["A.4.2"], []])
    expect.equal("an element 2023 does not list is claimed by its own name", el.claims(["2014-A.4.2", "A.4.2"], "2014"),
                 ["A.4.2", "2014-A.4.2"])
    expect.equal("a construct row is claimed as it is named", el.claims(["communication-facility"], "2002"), ["communication-facility"])
    expect.equal("a profile claims the 2023 elements and the older ones 2023 does not list", sorted(el.claimable),
                 ["2002-B.3-9", "2014-A.4.2", "A.3-12", "A.4.12", "A.4.2"])


def case_04_the_held_texts_and_the_repositorys_file(expect):
    el, problems = T.load(REPO / "conformance-suite" / T.FILE,
                          {e: (REPO / "specs" / f"ISO_COBOL_{e}.md").read_text(encoding="utf-8") for e in T.LISTS})
    expect.equal("the file has an entry for every element the older texts list", problems, [])
    expect.equal("2002 lists 31 items; 2014 lists 40 items and 13 modules; 2023 lists 46 items and 13 modules",
                 [len(el.older["2002"]), len(el.older["2014"]), len(el.newest)], [31, 53, 59])
    expect.equal("the FLOAT-BINARY and FLOAT-DECIMAL clauses and the USAGE clause's endianness and encoding phrases (§2014:A.3 items 6, 7, 12, "
                 "14, 15; §2023:A.3 items 12, 13, 18, 20, 21)",
                 [el.older["2014"][f"A.3-{n}"] for n in (6, 7, 12, 14, 15)], ["A.3-12", "A.3-13", "A.3-18", "A.3-20", "A.3-21"])
    expect.equal("STANDARD-COMPARE is item 8 of 2002's, 19 of 2014's and 25 of 2023's", [el.at("A.3-25", e) for e in T.OLDER],
                 [("2002-B.3-8",), ("2014-A.3-19",)])


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
