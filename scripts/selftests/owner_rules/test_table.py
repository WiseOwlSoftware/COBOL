#!/usr/bin/env python3
"""Cases of scripts/owner_rules.py (kb/Work PB6982 rule 4): a row of docs/OWNER_RULES.md with no enforcer, two enforcers, an
enforcer or property test that is gone, a source that does not resolve, a second enforcer with no defect note, a reviewer that is gone,
a repeated id or a table below its floor is a finding; a sound table has none.
Run: python scripts/self_tests.py --only scripts/selftests/owner_rules/test_table.py"""
import sys

import fixtures as F
import selftest_cases
from standard_streams import ensure_utf8

C = selftest_cases.subject(__file__)   # scripts/owner_rules.py


def case_010_a_sound_table_has_no_finding(expect):
    expect.equal("one sound row", F.findings(F.row()), [])
    expect.equal("a module-level name and a class are enforcers", F.findings(F.row(enforcer="`a.py#NAME`"), F.row(id="OR02", enforcer="`a.py#K`")), [])
    expect.equal("a C# method is an enforcer", F.findings(F.row(enforcer="`C.cs#Run`")), [])
    expect.equal("a second enforcer with its defect note", F.findings(F.row(also="`b.py#other` (PB12)")), [])
    expect.equal("every source form", F.findings(F.row(source="PB11; MANDATORY-PRACTICES P1; PROMPT.md §2; d/design.md")), [])
    expect.equal("a named CLAUDE.md section", F.findings(F.row(source="CLAUDE.md Prove your work")), [])


def case_020_the_enforcer_is_one_function_that_exists(expect):
    expect("no enforcer", F.only(F.findings(F.row(enforcer="")), "names no enforcer"))
    expect("`none` is no enforcer", F.only(F.findings(F.row(enforcer="none")), "names no enforcer"))
    expect("two enforcers", F.only(F.findings(F.row(enforcer="`a.py#enforce`, `b.py#other`")), "more than one enforcer"))
    expect("a file that is gone", F.only(F.findings(F.row(enforcer="`gone.py#enforce`")), "does not exist"))
    expect("a symbol that is gone", F.only(F.findings(F.row(enforcer="`a.py#removed`")), "defines no `removed`"))
    expect("no symbol", F.only(F.findings(F.row(enforcer="`a.py`")), "names no `#symbol`"))


def case_030_the_property_test_exists(expect):
    expect("a test file that is gone", F.only(F.findings(F.row(test="`gone.py`")), "does not exist"))
    expect("a test case that is gone", F.only(F.findings(F.row(test="`t.py#case_two`")), "defines no `case_two`"))
    expect("no property test", F.only(F.findings(F.row(test="")), "names no property test"))


def case_040_the_source_resolves(expect):
    expect("a CLAUDE.md rule that is not numbered", F.only(F.findings(F.row(source="CLAUDE.md rule 9")), "no numbered rule"))
    expect("a practice that is no row", F.only(F.findings(F.row(source="MANDATORY-PRACTICES P9")), "no row"))
    expect("a PROMPT.md section that is gone", F.only(F.findings(F.row(source="PROMPT.md §7")), "no section of PROMPT.md"))
    expect("a defect note is no rule's source", F.only(F.findings(F.row(source="PB12")), "defect note"))
    expect("a document that is gone", F.only(F.findings(F.row(source="d/gone.md")), "does not exist"))


def case_050_a_second_enforcer_has_its_defect_note(expect):
    expect("no defect note", F.only(F.findings(F.row(also="`b.py#other` (PB11)")), "no defect note"))
    expect("the wrong form", F.only(F.findings(F.row(also="`b.py#other`")), "is not"))
    expect("a function that is gone", F.only(F.findings(F.row(also="`b.py#gone` (PB12)")), "defines no `gone`"))


def case_060_the_table_is_whole(expect):
    gone = "| OJ01 | r | CLAUDE.md rule 1 | `.claude/agents/x.md` |"
    expect("a reviewer that is gone", F.only(F.findings(F.row(), judgment=gone), "reviewer"))
    expect("a repeated id", F.only(F.findings(F.row(), F.row()), "used twice"))
    expect.equal("a table below its floor", len(C.judge("| OR01 | r |\n", F.TREE)) > 0, True)
    expect.equal("a missing document", C.judge(None, F.TREE), [f"{C.DOC} does not exist"])


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
