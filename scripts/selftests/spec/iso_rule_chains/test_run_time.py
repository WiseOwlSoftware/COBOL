#!/usr/bin/env python3
"""The run-time part of the ISO rule chains (kb/Work PB7733): what a source line cites, a clause named without its edition,
and the audit's refusal of a citation with no counterpart and of an arm that is wrong."""
import json
import sys

import selftest_cases
from standard_streams import ensure_utf8

R = selftest_cases.subject(__file__)   # scripts/spec/iso_rule_chains.py


def case_00_what_a_line_of_code_cites(expect):
    expect.equal("a chained designator is a citation of the same clause",
                 R.cited_in('Raise("x (ISO §2023:14.9.4.4 GR3b/GR15, §2023:8.6.4)")'),
                 ["§2023:14.9.4.4 GR3b", "§2023:14.9.4.4 GR15", "§2023:8.6.4"])
    expect.equal("a table is no rule", R.cited_in('"not a cell of §2023:14.9.6.4 Table 14"'), [])
    expect.equal("another edition's citation needs no counterpart", R.cited_in('"§1985:VI.6.25.3 SR3 and §2002:8.4.1.2.3 GR2"'), [])
    expect.equal("a comment line is no text", [n for n, _ in R.code_lines('/// "§2023:8.6.4"\nx = "a";   // §2023:8.6.4\ny = 1;')], [2])
    expect.equal("a trailing comment is not read", [R.cited_in(t) for _, t in R.code_lines('x = "a";   // §2023:8.6.4')], [[]])


def case_01_a_clause_without_its_edition_is_refused(expect):
    expect.equal("ISO and a clause number", len(R.unmarked("X.cs", '"not an integer (ISO 14.9.39.4 GR3)"')), 1)
    expect.equal("the edition's prose name", len(R.unmarked("X.cs", '"(ISO/IEC 1989:2002 A.1.2.3 GR6)"')), 1)
    expect.equal("a marked citation and another standard are not",
                 R.unmarked("X.cs", '"(ISO §2023:14.9.39.4 GR3) ISO 14651_2020_TABLE1 ISO 8601"'), [])


def case_02_a_citation_needs_a_derived_counterpart_or_an_arm(expect):
    known = {e: next(iter(R.Book(e).units())) for e in R.TARGETS}
    derived = {e: ({"§2023:1.1 SR1": known[e]}, {}) for e in R.TARGETS}

    def table_of(cited, arms):
        R.run_time_citations = lambda: cited
        R.run_time_sources = lambda: iter(())
        R.ARMS = type("Arms", (), {"read_text": lambda self, encoding: json.dumps({"arms": arms}), "name": "arms.json"})()
        return R.run_time_table(derived)

    table, found = table_of({"§2023:1.1 SR1": "X.cs:1"}, {})
    expect.equal("a derived rule needs no arm", (found, table[2002]["§2023:1.1 SR1"]), ([], known[2002]))
    unknown = {"§2023:1.1 SR2": "X.cs:1"}
    expect.equal("a rule with neither is refused at each edition", len(table_of(unknown, {})[1]), 2)
    expect.equal("null says the edition has no such rule",
                 table_of(unknown, {"§2023:1.1 SR2": {"2002": None, "2014": None}})[1], [])
    expect.equal("an arm beside a derived rule is refused",
                 len(table_of({"§2023:1.1 SR1": "X.cs:1"}, {"§2023:1.1 SR1": {"2002": known[2002]}})[1]), 1)
    expect.equal("an arm naming no rule of its edition is refused",
                 len(table_of(unknown, {"§2023:1.1 SR2": {"2002": "§2002:99.9 SR1", "2014": None}})[1]), 1)
    expect.equal("an arm no text needs is refused", len(table_of({}, {"§2023:1.1 SR2": {"2002": None}})[1]), 1)


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
