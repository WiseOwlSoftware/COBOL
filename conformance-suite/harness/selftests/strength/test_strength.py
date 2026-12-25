#!/usr/bin/env python3
"""The strength count on planted rows, tests and readings (DESIGN-conformance-suite.md section 6.1.1): each state and its reason, the
staleness of an edited test, and the refusal a restriction owes."""
import sys
from dataclasses import dataclass, field, replace
from pathlib import Path

import selftest_cases
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

T = selftest_cases.subject(__file__)   # conformance-suite/harness/strength.py
R = T.readings

RULE, NOW, OLD = "a" * 16, "1" * 16, "0" * 16


@dataclass
class Flag:
    at: tuple
    kind: str = "syntax"

    @property
    def refused_at(self):
        return () if self.kind == "directive" else self.at


@dataclass
class Case:
    test_id: str
    accept: tuple = ()
    flag: object = None
    cleared: tuple = ("85", "2002", "2014", "2023")
    path: Path = Path("cases/1.1-Rule/t.cob")
    outputs: dict = field(default_factory=lambda: {(None, ()): Path("cases/1.1-Rule/t.out")})
    files: tuple = ()
    stdin: str | None = None
    output_file: tuple | None = None

    def cleared_at(self, edition):
        return edition in self.cleared


ALL = ("85", "2002", "2014", "2023")
ACCEPTED, REFUSED = Case("acc", ALL), Case("ref", (), Flag(("2002", "2014", "2023")))


def _pair(test="acc", shows=("rule",), digest=NOW, places=1):
    return R.Pair(test, digest, tuple(shows), "read", "opus", places)


def _state(tests, *pairs, parts=None, restricts=False, kind="GR", edition="2002", rows=("r",), known=True):
    claims = R.Claims({r: RULE for r in rows}, {r: tuple(tests) for r in rows})
    held = {RULE: R.Reading(parts or R.whole(restricts), pairs)} if known else {}
    got = T.strength_of("r", kind, edition, claims, held, lambda digest: restricts, lambda case: NOW)
    return (got.state, got.reason)


def case_01_a_row_is_strong_when_a_current_reading_shows_it(expect):
    expect.equal("shown", _state([ACCEPTED], _pair()), ("strong", ""))
    expect.equal("no reading", _state([ACCEPTED], known=False), ("unread", "no-reading"))
    expect.equal("read, and not shown", _state([ACCEPTED], _pair(shows=())), ("not-shown", "all-read"))
    expect.equal("a second test is still to be read", _state([ACCEPTED, Case("b", ALL)], _pair(shows=())), ("unread", "no-reading"))
    expect.equal("one test that shows it is enough", _state([ACCEPTED, Case("b", ALL)], _pair()), ("strong", ""))
    expect.equal("the reading of a test that does not claim the row counts for nothing", _state([ACCEPTED], _pair("other")), ("unread", "no-reading"))


def case_02_an_edited_test_is_unread_again(expect):
    expect.equal("a reading of the test as it was", _state([ACCEPTED], _pair(digest=OLD)), ("unread", "stale"))
    expect.equal("a stale verdict that nothing is shown", _state([ACCEPTED], _pair(shows=(), digest=OLD)), ("unread", "stale"))
    root = scratch_dir("strength-")
    held = root / "cases" / "1.1-Rule"
    held.mkdir(parents=True)
    for name in ("t.cob", "t.out"):
        (held / name).write_text("1\n", encoding="utf-8", newline="\n")
    was = T.digester(root)(ACCEPTED)
    expect.equal("the digest of an unchanged test stands", T.digester(root)(ACCEPTED), was)
    (held / "t.out").write_text("2\n", encoding="utf-8", newline="\n")
    expect("an edited expected output changes the digest the count compares", T.digester(root)(ACCEPTED) != was)


def case_03_a_restriction_owes_a_refused_program(expect):
    for edition in ALL:
        expect.equal(f"an accepted test alone at {edition}", _state([ACCEPTED], restricts=True, kind="SR", edition=edition), ("not-shown", "no-refusal"))
    at_85 = Case("ref", (), Flag(("85",)))
    expect.equal("a refused test shows it at 85 too", _state([ACCEPTED, at_85], _pair("ref"), restricts=True, kind="SR", edition="85"), ("strong", ""))
    hidden = (R.Part("rule", "x", "yes", True, "§1985:I.1.5.2.5.2", "w", distinguishable=False),)
    expect.equal("where the source text does not show the violation, the legal form shows the rule at 85",
                 _state([ACCEPTED], _pair(), parts=hidden, kind="SR", edition="85"), ("strong", ""))
    expect.equal("no refusal is owed there before the test is read",
                 _state([ACCEPTED], parts=hidden, kind="SR", edition="85"), ("unread", "no-reading"))
    expect.equal("from 2002 on every explicit syntax rule is flagged",
                 _state([ACCEPTED], _pair(), parts=hidden, kind="SR"), ("not-shown", "no-refusal"))
    both = [ACCEPTED, REFUSED]
    expect.equal("a refused test to read", _state(both, restricts=True, kind="SR"), ("unread", "no-reading"))
    expect.equal("a refused test that shows it", _state(both, _pair("ref"), restricts=True, kind="SR"), ("strong", ""))
    expect.equal("the reading at 85 of the accepted test shows no restriction at 2002",
                 _state(both, _pair(), _pair("ref", ()), restricts=True, kind="SR"), ("not-shown", "all-read"))
    expect.equal("a reading that says the rule only permits owes no refusal",
                 _state([ACCEPTED], _pair(), parts=R.whole(False), restricts=True, kind="SR"), ("strong", ""))
    directed = Case("dir", ALL, Flag(ALL, "directive"))
    expect.equal("a test a FLAG directive flags is no refused program", _state([directed], restricts=True, kind="SR"), ("not-shown", "no-refusal"))
    late = Case("late", (), Flag(("2023",)))
    expect.equal("a test refused at another edition is none here", _state([ACCEPTED, late], restricts=True, kind="SR"), ("not-shown", "no-refusal"))


def case_04_a_permission_is_shown_by_an_accepted_program(expect):
    expect.equal("a syntax rule that permits", _state([REFUSED], _pair("ref"), kind="SR"), ("not-shown", "all-read"))
    expect.equal("a general rule may show by a refused one", _state([REFUSED], _pair("ref")), ("strong", ""))


def case_05_every_observable_part_is_shown(expect):
    parts = (R.Part("a", "x", "yes", False), R.Part("b", "y", "yes", True), R.Part("c", "z", "implementor", False, "§2023:4.2.2", "w"))
    both = [ACCEPTED, REFUSED]
    expect.equal("one part left", _state(both, _pair(shows=("a",)), _pair("ref", ()), parts=parts, kind="SR"), ("not-shown", "all-read"))
    expect.equal("two tests show the two parts; the implementor's owes nothing",
                 _state(both, _pair(shows=("a",)), _pair("ref", ("b",)), parts=parts, kind="SR"), ("strong", ""))


def case_06_a_test_that_claims_two_rows_of_one_text_is_read_for_both(expect):
    expect.equal("one of two rows read", _state([ACCEPTED], _pair(), rows=("r", "twin")), ("unread", "no-reading"))
    expect.equal("both read", _state([ACCEPTED], _pair(places=2), rows=("r", "twin")), ("strong", ""))


def case_07_only_the_tests_of_the_editions_suite_count(expect):
    tests = {"cleared": Case("cleared", ("2002",)), "failed": Case("failed", ("2002",), cleared=("2023",)), "elsewhere": Case("elsewhere", ("2023",)),
             "flagged": Case("flagged", (), Flag(("2002",)))}
    facts = [T.obligations.RowFacts("r", "GR", "", "suite", tuple(tests)), T.obligations.RowFacts("d", "GR", "", "derivation", ("cleared",))]
    got = T.claims_of("2002", {"r": RULE, "d": RULE}, facts, tests).tests
    expect.equal("cleared at the edition, and accepted or flagged there; of a row the suite witnesses",
                 {r: [c.test_id for c in cs] for r, cs in got.items()}, {"r": ["cleared", "flagged"]})


def case_08_what_restricts(expect):
    def rule(rid, kind="SR", section="1.2", text="It shall be unique."):
        return {"id": rid, "kind": kind, "section": section, "text": text}
    rules = {"85": [{**rule("o1", section="VI", text="It must be unique."), "locator": "VI.1.2"},
                    {**rule("o2", section="II", text="It must be one."), "locator": "II.1.2"}],
             "2002": [rule("a"), rule("b", "GR"), rule("c", section="1.3"), rule("d", text="It is a name."), rule("e", text="It cannot.")],
             "2023": [rule("n", text="It cannot.")]}
    digests = {e: {r["id"]: f"{r['kind']} {r['section']} {r['text']}" for r in rs} for e, rs in rules.items()}
    got = T.restrictions(rules, digests, {"n": {"restricts": "no", "identified-as": "syntax-rule"}},
                         lambda e: {"1.2": "Syntax Rules", "1.3": "Separators", "VI.1.2": "Syntax Rules", "II.1.2": "Table Definition"})
    of = {r["id"]: got[digests[e][r["id"]]] for e, rs in rules.items() for r in rs}
    expect.equal("a syntax rule with restricting words; no general rule, no rule under another heading, no definition; the decided 2023 "
                 "row speaks for the same text of 2002", of,
                 {"o1": True, "o2": False, "a": True, "b": False, "c": False, "d": False, "e": False, "n": False})


def case_09_the_report_counts_each_row_once(expect):
    def row(kind, state, reason=""):
        return T.RowStrength("r", kind, state, reason, RULE, (), ())
    got = T.report("2002", [row("GR", "strong"), row("GR", "unread", "stale"), row("SR", "not-shown", "no-refusal")])
    expect.equal("the closing line", got[-1], "=== STRENGTH 2002: strong 1 of the 3 rows a cleared test witnesses; not-shown 1 (no-refusal 1); "
                                              "unread 1 (stale 1); not-observable 0 ===")
    expect.equal("one line a kind that has rows", [ln.split() for ln in got[1:-1]], [["GR", "1", "0", "1", "0", "2"], ["SR", "0", "1", "0", "0", "1"]])
    hidden = T.report("2002", [row("AR", "not-observable", "implementor"), row("AR", "not-observable", "no-program")])
    expect("the rows no program shows stand in the count, by their reason",
           "strong 0 of the 2 rows a cleared test witnesses; not-shown 0; unread 0; not-observable 2 (implementor 1, no-program 1)" in hidden[-1], hidden[-1])


def case_10_a_rule_no_portable_program_shows_is_a_state_of_its_own(expect):
    chosen = R.Part("a", "x", "implementor", False, "§2023:4.2.2", "w")
    unseen = R.Part("b", "y", "no", False, "§2023:3.1", "w")
    for name, parts, reason in (("the implementor's", (chosen,), "implementor"), ("no program's", (unseen,), "no-program"),
                                ("some of each", (unseen, chosen), "implementor")):
        for tests in ([ACCEPTED], [ACCEPTED, REFUSED]):
            expect.equal(f"{name}, {len(tests)} test(s), none read", _state(tests, parts=parts), ("not-observable", reason))
    expect.equal("a test read for it leaves it so", _state([ACCEPTED], _pair(shows=()), parts=(unseen,)), ("not-observable", "no-program"))
    expect.equal("a restriction beside them is still owed", _state([ACCEPTED], parts=(chosen, R.Part("c", "z", "yes", True))),
                 ("not-shown", "no-refusal"))
    got = T.strength_of("r", "GR", "2002", R.Claims({"r": RULE}, {"r": (ACCEPTED,)}), {RULE: R.Reading((unseen, chosen, chosen), ())},
                        lambda digest: False, lambda case: NOW)
    expect.equal("the clauses of its reading are its reason", got.clauses, ("§2023:3.1", "§2023:4.2.2"))


def case_11_a_restriction_in_an_argument_or_general_rule_owes_a_refusal(expect):
    parts = (R.Part("class", "x", "yes", True), R.Part("value", "y", "yes", False))
    both = [ACCEPTED, REFUSED]
    for kind in ("AR", "GR"):
        expect.equal(f"{kind}: no refused test", _state([ACCEPTED], _pair(shows=("value",)), parts=parts, kind=kind), ("not-shown", "no-refusal"))
        expect.equal(f"{kind}: the refused test is not read", _state(both, _pair(shows=("value",)), parts=parts, kind=kind), ("unread", "no-reading"))
        expect.equal(f"{kind}: read", _state(both, _pair(shows=("value",)), _pair("ref", ("class",)), parts=parts, kind=kind), ("strong", ""))
        expect.equal(f"{kind}: a part that restricts nothing owes none", _state([ACCEPTED], _pair(shows=("value",)), parts=parts[1:], kind=kind),
                     ("strong", ""))


def case_12_a_part_an_edition_leaves_open_is_owed_at_the_others(expect):
    parts = (R.Part("a", "x", "yes", False), R.Part("b", "y", "yes", False, "§2023:4.2.2", "w", reason="z", open_at=("2023",)))
    first, second = _pair(shows=("a",)), _pair(shows=("b",))
    expect.equal("the other parts are enough there", _state([ACCEPTED], first, parts=parts, edition="2023"), ("strong", ""))
    expect.equal("and they are owed there", _state([ACCEPTED], second, parts=parts, edition="2023"), ("not-shown", "all-read"))
    expect.equal("another edition owes the part", _state([ACCEPTED], first, parts=parts), ("not-shown", "all-read"))
    one_row = R.Reading((parts[0], replace(parts[1], open_at=("SR-1.1-1",))))
    expect.equal("one row leaves a part open", [[p.id for p in one_row.owed_at("2023", r)] for r in ("SR-1.1-1", "SR-1.2-1")],
                 [["a"], ["a", "b"]])
    expect.equal("no part is left there", _state([ACCEPTED], second, parts=parts[1:], edition="2023"), ("not-observable", "no-program"))


def case_13_a_part_a_row_leaves_open_is_owed_at_the_other_rows_of_the_text(expect):
    def parts(row):
        return (R.Part("a", "x", "yes", False), R.Part("b", "y", "yes", False, "§2002:4.2.2", "w", reason="z", open_at=(row,)))
    first = _pair(shows=("a",))
    expect.equal("the other parts are enough for the row", _state([ACCEPTED], first, parts=parts("r")), ("strong", ""))
    expect.equal("another row owes the part", _state([ACCEPTED], first, parts=parts("2002-GR-9.9-1")), ("not-shown", "all-read"))
    expect.equal("a row with no part left owes no test", _state([ACCEPTED], first, parts=parts("r")[1:]), ("not-observable", "no-program"))


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
