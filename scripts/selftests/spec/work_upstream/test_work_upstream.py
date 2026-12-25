#!/usr/bin/env python3
"""The upstream records and the measured failures that show them (scripts/spec/work_upstream.py): the order of versions, the two
version lists of a record, what each failing test's link must name, and the counts of the view. Every case builds its own notes
and measurements; none reads kb/Work or the committed record."""
import json
import sys

import selftest_cases
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

U = selftest_cases.subject(__file__)   # scripts/spec/work_upstream.py
DEV = "3.3-dev r5751"


def _note(ident, **fm):
    return {"id": ident, "kind": "upstream", "upstream_project": "GnuCOBOL", "upstream_version": "3.2.0",
            "upstream_in": ["3.2.0", DEV], "upstream_not_in": [], "upstream_class": "wrong-output",
            "upstream_status": "unreported", "upstream_edition": "2014", **fm}


def _measured(*failures, version="cobc (GnuCOBOL) 3.2.0"):
    """A suite's measurement of the compiler `gnucobol` at 2023 whose tests a, b, ... failed as `failures` say, as the module
    reads it."""
    root = scratch_dir("work-upstream-") / "suite"
    at = root / "measurements" / "gnucobol"
    (at / "2023").mkdir(parents=True)
    (at / "record.json").write_text(json.dumps({"version": version, "complete": [], "owed": {"2023": 9}}), encoding="utf-8")
    for name, failure in zip("abcdefgh", failures):
        entry = {"verdict": "FAIL", "bucket": "compile: x", "cause": "gnucobol-nonconformance", "citation": "§2023:8.1", **failure}
        (at / "2023" / f"{name}.json").write_text(json.dumps({k: v for k, v in entry.items() if v is not None}), encoding="utf-8")
    measured, bad = U.measured_failures(root)
    assert not bad, bad
    return measured


def case_01_versions_have_one_order(expect):
    spelled = ["3.1.2", "3.2.0", "3.3-dev r5751", "3.3-dev r5758", "3.3.0", "4.0-early-dev r100"]
    keys = [U.version_key(v) for v in spelled]
    expect("a release, the development line after it and the next release are in order", None not in keys and keys == sorted(keys), str(keys))
    for bad in ("3.2", "3.3-dev", "trunk", "v3.2.0", ""):
        expect.equal(f"{bad!r} is no version: a development build is named by its revision", U.version_key(bad), None)


def case_02_a_record_names_the_versions_with_and_without_the_defect(expect):
    for what, note, want in (
            ("both lists present", _note("PB1"), ""),
            ("the lists absent", {k: v for k, v in _note("PB1").items() if k not in (U.IN, U.NOT_IN)}, "has upstream_in None"),
            ("a version spelled freely", _note("PB1", upstream_in=["3.2.0", "3.3-dev"]), "'3.3-dev'"),
            ("a version in both lists", _note("PB1", upstream_not_in=["3.2.0"]), "in both"),
            ("the version of the repro in neither", _note("PB1", upstream_in=[DEV]), "which upstream_in does not name"),
            ("a fix in no named version", _note("PB1", upstream_status="fixed-upstream"), "names no version without the defect"),
            ("a fix in a named one", _note("PB1", upstream_status="fixed-upstream", upstream_not_in=["3.3-dev r5758"]), ""),
            ("a withdrawn record, which is no defect of any version",
             {k: v for k, v in _note("PB1", upstream_status="withdrawn").items() if k not in (U.IN, U.NOT_IN)}, "")):
        problems = U.version_problems(note)
        expect(f"{what}: {want or 'no problem'}", any(want in p for p in problems) if want else not problems, str(problems))


def case_03_what_a_record_says_of_a_version_is_its_newest_word_not_newer(expect):
    fixed = _note("PB1", upstream_not_in=["3.3-dev r5758"])
    regression = _note("PB2", upstream_in=[DEV], upstream_not_in=["3.2.0"])
    for note, version, want in ((fixed, "3.2.0", True), (fixed, DEV, True), (fixed, "3.3-dev r5758", False), (fixed, "3.3.0", False),
                                (fixed, "3.1.2", None), (regression, "3.2.0", False), (regression, "3.3.0", True)):
        expect.equal(f"{note['id']} at {version}", U.has_defect(note, version), want)
    old = _note("PB3", upstream_in=["3.2.0"])
    expect.equal("a release says nothing of a development line nobody tried", U.has_defect_at(old, DEV), None)


def case_04_a_link_that_does_not_hold_is_named(expect):
    notes = [_note("PB1"), {"id": "PB2", "kind": "defect"}, _note("PB3", upstream_status="withdrawn"),
             _note("PB4", upstream_in=["3.2.0"], upstream_not_in=["3.3-dev r5758"]), _note("PB5", upstream_project="Other"),
             _note("PB6", upstream_in=[DEV], upstream_not_in=["3.2.0"]),
             _note("PB7", upstream_edition="2023", upstream_class="feature-missing")]
    unclaimed = {"cause": "gnucobol-edition-unclaimed"}
    for what, failure, version, want in (
            ("a record of the measured version", {"defects": ["PB1"]}, "3.2.0", ""),
            ("no link", {}, "3.2.0", ""),
            ("no such note", {"defects": ["PB99"]}, "3.2.0", "PB99 is no note of kb/Work"),
            ("a defect of ours", {"defects": ["PB2"]}, "3.2.0", "PB2 is no `kind: upstream` record of gnucobol"),
            ("another project's record", {"defects": ["PB5"]}, "3.2.0", "PB5 is no `kind: upstream` record of gnucobol"),
            ("a withdrawn record", {"defects": ["PB1", "PB3"]}, "3.2.0", "PB3 is withdrawn"),
            ("a defect fixed after the measured version", {"defects": ["PB4"]}, "3.2.0", ""),
            ("a defect fixed in a version not newer than the measured one", {"defects": ["PB4"]}, "3.3.0", "PB4 does not say that 3.3.0"),
            ("a defect the measured version never had", {"defects": ["PB6"]}, "3.2.0", "PB6 does not say that 3.2.0"),
            ("a feature request of the unclaimed edition", {"defects": ["PB7"], **unclaimed}, "3.2.0", ""),
            ("a feature request called a nonconformance", {"defects": ["PB7"]}, "3.2.0", "disagrees with PB7"),
            ("a defect called an unclaimed edition's facility", {"defects": ["PB1"], **unclaimed}, "3.2.0", "disagrees with PB1"),
            ("a defect beside a feature request is a nonconformance", {"defects": ["PB1", "PB7"]}, "3.2.0", "")):
        problems = U.link_problems(notes, _measured(failure, version=f"cobc (GnuCOBOL) {version}"))
        expect(f"{what}: {want or 'no problem'}", len(problems) == 1 and want in problems[0] if want else not problems, str(problems))
    many = U.link_problems(notes, _measured({"defects": ["PB99"]}, {"defects": ["PB99"]}, {"defects": ["PB99"]}))
    expect("one bad note is one problem, whatever the tests that name it", len(many) == 1 and "2023 a and 2 more" in many[0], str(many))


def case_05_the_summary_counts_defects_requests_and_what_is_owed(expect):
    notes = [_note("PB1", upstream_status="reported"), _note("PB2"), _note("PB3", upstream_status="withdrawn"),
             _note("PB4", upstream_edition="2023", upstream_class="feature-missing"), {"id": "PB5", "kind": "defect"}]
    measured = _measured({"defects": ["PB1"]}, {"defects": ["PB1", "PB2"]}, {}, {"cause": "unclassified", "citation": None},
                         {"cause": "gnucobol-edition-unclaimed", "defects": ["PB4"]},
                         {"cause": "non-portable-test", "citation": None}, {"cause": "gnucobol-edition-unclaimed"},
                         {"cause": "gnucobol-edition-unclaimed"})
    expect.equal("each record's tests", U.shown_by(measured), {"PB1": ["a", "b"], "PB2": ["b"], "PB4": ["e"]})
    [s] = U.summary(notes, measured)
    expect.equal("a withdrawn record is no known defect, and a request is counted apart", (s["defects"], s["requests"]),
                 ({"known": 2, "unreported": 1, "without a test": 0}, {"known": 1, "unreported": 1, "without a test": 0}))
    at = s["versions"]["3.2.0"]
    expect.equal("the nonconformances linked, unlinked and the failures unclassified", (at["linked"], at["unlinked"], at["unclassified"]),
                 (2, {"2023": 1}, {"2023": 1}))
    expect.equal("a facility of an edition the compiler has no mode for is counted apart, linked and not",
                 (at["requests linked"], at["requests unlinked"]), (1, {"2023": 2}))
    line = U.headline(s)
    expect("the one line says both numbers and that they are a lower bound while failures are owed",
           "2 defects and missing features known, 1 of them not reported" in line and "at least so many, since 1 measured nonconformances" in line and "2 more failures show a facility" in line, line)
    [done] = U.summary(notes, _measured({"defects": ["PB1"]}))
    expect("with nothing owed the line claims no bound", "at least" not in U.headline(done), U.headline(done))
    expect.equal("and a record no test shows is counted", done["defects"]["without a test"], 1)


def case_06_each_version_measured_is_answered_for_by_itself(expect):
    trunk = "4.0-dev r5800"
    fails = {"cause": "gnucobol-nonconformance", "citation": "§2023:8.1"}
    root = scratch_dir("work-upstream-versions-") / "suite"
    at = root / "measurements" / "gnucobol"
    (at / "2023").mkdir(parents=True)
    (at / "record.json").write_text(json.dumps({"version": "cobc (GnuCOBOL) 3.2.0", "complete": [], "owed": {"2023": 0},
                                                "versions": {trunk: {"complete": [], "owed": {"2023": 1}}}}), encoding="utf-8")
    for name, own, there, judged in (("still", "x", "x", {}), ("fixed", "x", None, {}), ("other", "x", "y", {"y": {"cause": "unclassified"}})):
        note = {"still": "PB1", "fixed": "PB2", "other": "PB3"}[name]
        entry = {"verdict": "FAIL", "bucket": own, **fails, "defects": [note],
                 "versions": {trunk: {"verdict": "FAIL", "bucket": there} if there else {"verdict": "PASS"}}}
        (at / "2023" / f"{name}.json").write_text(json.dumps({**entry, **({"judged": judged} if judged else {})}), encoding="utf-8")
    measured, bad = U.measured_failures(root)
    assert not bad, bad
    notes = [_note("PB1", upstream_in=["3.2.0"]), _note("PB2", upstream_in=["3.2.0"]), _note("PB3", upstream_in=["3.2.0"]),
             _note("PB4", upstream_in=["3.2.0", trunk], upstream_status="reported")]
    expect.equal("no link is wrong", U.link_problems(notes, measured), [])
    [s] = U.summary(notes, measured)
    expect.equal("on trunk: a test shows PB1 and a repro PB4, PB2's test passes, and PB3's test fails otherwise",
                 {k: s["versions"][trunk][k] for k in ("there", "there and unreported", "gone", "not known", "unclassified")},
                 {"there": 2, "there and unreported": 1, "gone": 1, "not known": 1, "unclassified": {"2023": 1}})
    expect("the line says so", U.version_line(trunk, s["versions"][trunk]).startswith(
        f"{trunk}: 2 of the defects are there, 1 of those not reported; 1 are gone, 1 not known"), U.version_line(trunk, s["versions"][trunk]))
    expect("and that its first measurement goes on", "its first measurement is not complete at 2023" in U.version_line(trunk, s["versions"][trunk]))
    gone = [_note("PB1", upstream_in=["3.2.0"], upstream_not_in=[trunk]), *notes[1:]]
    problems = U.link_problems(gone, measured)
    expect("a failure shared with a version whose record says the defect is gone is asked for again",
           len(problems) == 1 and "fails too, and PB1" in problems[0], str(problems))


def case_07_a_test_diagnosed_away_from_the_mark_shows_no_defect_gone(expect):
    """UNLOCATED (DESIGN-conformance-suite decision 9) is no pass: the version that reports elsewhere is not one without
    the defect."""
    trunk, words = "4.0-dev r5800", ["a.cob:9: error: x"]
    root = scratch_dir("work-upstream-unlocated-") / "suite"
    at = root / "measurements" / "gnucobol"
    (at / "2023").mkdir(parents=True)
    (at / "record.json").write_text(json.dumps({"version": "cobc (GnuCOBOL) 3.2.0", "complete": [], "owed": {"2023": 0},
                                                "versions": {trunk: {"complete": [], "owed": {"2023": 0}}}}), encoding="utf-8")
    (at / "2023" / "a.json").write_text(json.dumps(
        {"verdict": "FAIL", "bucket": "x", "cause": "gnucobol-nonconformance", "citation": "§2023:8.1", "defects": ["PB1"],
         "versions": {trunk: {"verdict": "UNLOCATED", "diagnostics": words}}}), encoding="utf-8")
    measured, bad = U.measured_failures(root)
    assert not bad, bad
    [s] = U.summary([_note("PB1", upstream_in=["3.2.0"])], measured)
    expect.equal("the defect is not known gone there, and the test counts among those the version measured",
                 {k: s["versions"][trunk][k] for k in ("there", "gone", "not known", "tests")},
                 {"there": 0, "gone": 0, "not known": 1, "tests": 1})


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
