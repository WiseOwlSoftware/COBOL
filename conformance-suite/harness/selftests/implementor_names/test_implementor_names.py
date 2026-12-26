#!/usr/bin/env python3
"""implementor_names.py (DESIGN-conformance-suite.md section 3.3, kb/Work PB9168): the substitution both runners make, held to
the shared fixture, and the check of an adapter's `implementor-names`."""
import json
import sys
from pathlib import Path

import selftest_cases
from standard_streams import ensure_utf8

T = selftest_cases.subject(__file__)   # conformance-suite/harness/implementor_names.py


def case_the_placeholders_are_those_of_the_shared_fixture(expect):
    # SuiteImplementorNamesTests holds the C# table to the same list: a word one runner replaces and the other leaves is two programs.
    fixture = Path(T.__file__).resolve().parent / "implementor-names-fixture.json"
    expect.equal("the words of the table", sorted(T.PLACEHOLDERS), sorted(json.loads(fixture.read_text(encoding="utf-8"))["placeholders"]))


def case_the_substitution_holds_the_shared_fixture(expect):
    # The one fixture both runners' substitutions are held to (SuiteImplementorNamesTests holds the C# one).
    fixture = Path(T.__file__).resolve().parent / "implementor-names-fixture.json"
    for case in json.loads(fixture.read_text(encoding="utf-8"))["cases"]:
        try:
            got = T.substitute(case["input"], case["source-format"], case["implementor-names"])
        except ValueError:
            got = None
        expect.equal(case["name"], got, None if case.get("refused") else case["output"])


def case_an_adapter_names_known_placeholders_in_their_form(expect):
    well = {T.SUITE_COMPUTER: "HOST-9", T.SUITE_SWITCH: "SWITCH-1", T.SUITE_LOCALE: '"C.UTF-8"', T.SUITE_LOCALE_2: '"C"'}
    expect.equal("a table of some placeholders is well formed", T.problems(well), [])
    expect.equal("so is a national literal of the locale", T.problems(well | {T.SUITE_LOCALE_NATIONAL: 'N"C.UTF-8"'}), [])
    expect.equal("so is an empty one", T.problems({}), [])
    for why, names, said in (
            ("a key that is no placeholder", {"SUITE-PRINTER": "LPT"}, "none of the suite's placeholders"),
            ("a word where a literal is promised", {T.SUITE_LOCALE: "C"}, "an alphanumeric literal"),
            ("an alphanumeric literal where a national one is promised", {T.SUITE_LOCALE_NATIONAL: '"C"'}, "a national literal"),
            ("a national literal where an alphanumeric one is promised", {T.SUITE_ORDER_TABLE: 'N"T"'}, "an alphanumeric literal"),
            ("a literal where a word is promised", {T.SUITE_SWITCH: '"SWITCH-1"'}, "a COBOL word"),
            ("one locale for the two", {T.SUITE_LOCALE: '"C"', T.SUITE_LOCALE_2: '"c"'}, "two different locales"),
            ("one locale for the two of a difference", {T.SUITE_LOCALE: '"C"', T.SUITE_OTHER_LC_TIME: '"C"'}, "two different locales"),
            ("no table at all", ["SUITE-COMPUTER"], "maps each placeholder")):
        got = T.problems(names)
        expect(why + " is refused", len(got) == 1 and said in got[0], got)


def case_the_placeholders_of_a_program_and_those_without_a_name(expect):
    got = T.used(["LOCALE", "SUITE-LOCALE-2", "SUITE-SWITCH", "SW"])
    expect.equal("the placeholders among a program's words, in the table's order", got, [T.SUITE_SWITCH, T.SUITE_LOCALE_2])
    expect.equal("those the adapter gives no name", T.missing(got, {T.SUITE_SWITCH: "SWITCH-1"}), [T.SUITE_LOCALE_2])


def case_the_placeholders_a_text_holds(expect):
    text = '       LOCALE L IS SUITE-LOCALE-2 *> SUITE-SWITCH\n           DISPLAY "SUITE-FEATURE" suite-locale.\n'
    expect.equal("where the program text writes them, in the table's order", T.written(text, "fixed"), [T.SUITE_LOCALE, T.SUITE_LOCALE_2])
    expect.equal("anywhere in data", T.written(text, T.DATA), [T.SUITE_SWITCH, T.SUITE_FEATURE, T.SUITE_LOCALE, T.SUITE_LOCALE_2])


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
