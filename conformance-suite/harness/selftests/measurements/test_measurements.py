#!/usr/bin/env python3
"""A second compiler's measurement on planted results (DESIGN-conformance-suite.md section 5, kb/Work PB6054): the bucket of
each failure kind, the record and its checks, the baseline it feeds and the counts the status line reads."""
import json
import subprocess
import sys
from types import SimpleNamespace

import selftest_cases
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

T = selftest_cases.subject(__file__)   # conformance-suite/harness/measurements.py
COMPILE_FAIL = ("it did not translate (exit 1): t.cob:34: warning: COMMUNICATION SECTION is not implemented "
                "[-Wpending] | 32 |  01 X PIC 9.")


def _res(i, verdict, reason="", clause="c", program="p1"):
    return {"edition": "85", "id": i, "clause": clause, "verdict": verdict, "reason": reason, "expect": "accept", "program": program}


def _record(root, ids, suite, *files, version=""):
    """`record` of one run of the stub at 85 (the record's own version's, or `version`'s): that version's record, and the results set aside."""
    aside = T.record(root, "stub", {(version, "85"): list(files)}, {"85": set(ids)}, {"85": set(suite)}, "stub 1")[version, "85"]
    raw = T.readable(root, "stub")
    return (raw["versions"][version] if version else raw["editions"])["85"], aside


def _owed(root, programs):
    """What the stub's record at 85 owes when the tests' programs are `programs`, by version and edition."""
    return T.owed_runs(T.load_all(root), {"85": programs}, {}, {}, {}).get("stub", {})


def _raises(call):
    try:
        call()
    except ValueError:
        return True
    return False


def _entry(root, edition, test):
    """The file of `test` at `edition` in the stub's measurement under `root`, parsed."""
    return json.loads((T.path_of(root, "stub") / edition / f"{test}.json").read_text(encoding="utf-8"))


def _plant(root, edition, test, entry):
    """Write `entry` as the file of `test` at `edition` in the stub's measurement under `root`."""
    path = T.path_of(root, "stub") / edition / f"{test}.json"
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(entry) + "\n", encoding="utf-8", newline="\n")


def case_01_each_failure_kind_has_its_bucket(expect):
    expect.equal("a compile failure is bucketed by its first diagnostic", T.bucket_of(_res("a", "FAIL", COMPILE_FAIL)),
                 "compile: COMMUNICATION SECTION is not implemented [-Wpending]")
    fortify = ("it did not translate (exit 1): <command-line>: warning: ‘_FORTIFY_SOURCE’ redefined | "
               "<command-line>: note: this is the location | t.cob:7: error: 'FOO' redefined 3 times")
    expect.equal("a driver note is not the first diagnostic; names and numbers are normalised",
                 T.bucket_of(_res("a", "FAIL", fortify)), "compile: 'N' redefined # times")
    garbled = ("it did not translate (exit 1): 2H\x1fÿþ_:26: error: syntax error, unexpected end of file, "
               "expecting == or Word or Literal")
    expect.equal("a garbled source name (cobc 3.2.0, unclosed pseudo-text) is no part of the bucket, so a re-record "
                 "keeps the adjudication", T.bucket_of(_res("a", "FAIL", garbled)),
                 "compile: syntax error, unexpected end of file, expecting == or Word or Literal")
    colon = ("it did not translate (exit 1): 2H:x_:26: error: syntax error, unexpected end of file, "
             "expecting == or Word or Literal")
    expect.equal("a garbled source name holding a colon is no part of the bucket either: the diagnostic is found by its "
                 "line and tag, never by the characters of the name", T.bucket_of(_res("a", "FAIL", colon)),
                 "compile: syntax error, unexpected end of file, expecting == or Word or Literal")
    expect.equal("a line and column location is a location", T.bucket_of(_res("a", "FAIL",
                 "it did not translate (exit 1): t.cob:7:12: error: 'FOO' undefined")), "compile: 'N' undefined")
    expect.equal("an output difference is bucketed by clause folder",
                 T.bucket_of(_res("a", "FAIL", "the output differs from x at line 2", "IX.4.5@1985-READ")),
                 "output: IX.4.5@1985-READ")
    expect("a hang has its own bucket",
           T.bucket_of(_res("a", "NO VERDICT", "the program exceeded the hang guard (600 s)")).startswith("hang"))
    expect("a crash has its own bucket",
           T.bucket_of(_res("a", "NO VERDICT", "the compiler crashed (exit -6)")).startswith("abend"))
    expect("a program that wrote past the harness's output limit has its own bucket (PB6562)",
           T.bucket_of(_res("a", "NO VERDICT", "the program wrote more than 64 MiB (a runaway)")).startswith("runaway"))


def case_02_a_result_of_no_known_kind_is_refused(expect):
    for verdict, reason in (("PASS", ""), ("FAIL", "something new"), ("NO VERDICT", "unknown")):
        expect(f"a {verdict} of no known kind is refused", _raises(lambda: T.bucket_of(_res("a", verdict, reason))))


def case_03_only_a_failure_is_bucketed_and_an_adjudicated_cause_is_kept(expect):
    first = T.record_results([_res("a", "PASS"), _res("b", "FAIL", COMPILE_FAIL), _res("c", "NOT APPLICABLE")], {})
    expect("only a failure is bucketed, unclassified",
           list(first["failures"]) == ["b"] and first["failures"]["b"]["cause"] == T.UNCLASSIFIED, str(first))
    first["failures"]["b"] = {"bucket": first["failures"]["b"]["bucket"], "cause": "non-portable-test"}
    again = T.record_results([_res("b", "FAIL", COMPILE_FAIL)], T.judgements([first]))
    expect.equal("a re-record keeps the cause adjudicated for the same bucket", again["failures"]["b"]["cause"],
                 "non-portable-test")
    moved = T.record_results([_res("b", "FAIL", "the output differs", "Z")], T.judgements([first]))
    expect.equal("a test whose bucket moved is unclassified again", moved["failures"]["b"]["cause"], T.UNCLASSIFIED)


def case_04_a_recorded_measurement_loads_feeds_the_baseline_and_is_counted(expect):
    root = scratch_dir("measure-")
    (root / "baselines").mkdir()
    results = root / "results.json"
    results.write_text(json.dumps({"tests": [_res("a", "PASS"), _res("b", "FAIL", COMPILE_FAIL)]}), encoding="utf-8",
                       newline="\n")
    _record(root, {"a", "b", "c"}, {"a"}, results)
    raw, problems = T.load(root, "stub")
    expect("a recorded measurement loads clean", raw is not None and not problems, str(problems))
    expect.equal("each test is one file: its verdict, and a failure's bucket and cause",
                 (_entry(root, "85", "a"), _entry(root, "85", "b")),
                 ({"verdict": "PASS", "program": "p1"}, {"verdict": "FAIL", "bucket": T.bucket_of(_res("b", "FAIL", COMPILE_FAIL)),
                                                         "cause": T.UNCLASSIFIED, "program": "p1"}))
    expect.equal("and the header holds the version, the editions complete and the owed count, which the first record sets",
                 json.loads((T.path_of(root, "stub") / T.HEADER).read_text(encoding="utf-8")),
                 {"version": "stub 1", "complete": [], "owed": {"85": 1}})
    baseline = T.config.load_baseline(root, "stub")[0]
    expect("the cleared test's verdict reaches the baseline, and no other", baseline == {"85": {"a": "PASS"}},
           str(baseline))
    _record(root, {"a", "b", "c"}, {"z"}, results)
    expect("a test the suite no longer holds (withdrawn at the edition) leaves the baseline",
           T.config.load_baseline(root, "stub")[0] in (None, {}, {"85": {}}), str(T.config.load_baseline(root, "stub")[0]))
    _record(root, {"a", "b", "c"}, {"a"}, results)
    expect.equal("the second-compiler term counts the unrecorded and the unclassified",
                 T.unmet(root, "stub", "85", {"a", "b", "c"}), {"population": 3, "unrecorded": 1, "unclassified": 1})
    expect.equal("no measurement leaves every test unrecorded", T.unmet(root, "none", "85", {"a", "b"}),
                 {"population": 2, "unrecorded": 2, "unclassified": 0})
    measured = T.load_all(root)
    expect.equal("a test outside the population is no refusal of the tree", T.check_tree(measured, {"85": {"a"}}), [])
    expect.equal("but a stale record, which `record` drops (kb/Work PB6900)", T.stale_records(measured, {"85": {"a"}}),
                 [("measurements/stub/85/b.json", "85 b: no test of the 85 population has this id")])
    narrow, aside = _record(root, {"a"}, set(), results)
    expect.equal("a whole run's result outside the population is set aside, counted and not recorded (PB6903)",
                 (sorted(narrow["verdicts"]), sorted(narrow["failures"]), aside), (["a"], [], 1))


def case_05_a_run_of_some_tests_re_measures_those_and_keeps_the_others(expect):
    root = scratch_dir("measure-partial-")
    (root / "baselines").mkdir()
    first = root / "first.json"
    first.write_text(json.dumps({"tests": [_res("a", "PASS"), _res("b", "FAIL", COMPILE_FAIL), _res("c", "PASS")]}),
                     encoding="utf-8", newline="\n")
    _record(root, {"a", "b", "c"}, set(), first)
    rerun = root / "rerun.json"
    rerun.write_text(json.dumps({"tests": [_res("a", "FAIL", COMPILE_FAIL)]}), encoding="utf-8", newline="\n")
    body, _ = _record(root, {"a", "b"}, set(), rerun)
    expect.equal("the re-run test is re-measured, the other kept, and a test that left the population goes",
                 body["verdicts"], {"a": "FAIL", "b": "FAIL"})
    expect("the kept failure keeps its bucket and the re-run failure has one", set(body["failures"]) == {"a", "b"},
           str(body["failures"]))


def case_06_a_malformed_measurement_is_refused(expect):
    root = scratch_dir("measure-bad-")
    (root / "baselines").mkdir()
    results = root / "results.json"
    results.write_text(json.dumps({"tests": [_res("a", "PASS"), _res("b", "FAIL", COMPILE_FAIL)]}), encoding="utf-8",
                       newline="\n")
    _record(root, {"a", "b"}, set(), results)
    a, b = _entry(root, "85", "a"), _entry(root, "85", "b")
    cases = (
        ("a verdict outside the vocabulary", "a", dict(a, verdict="MAYBE")),
        ("a failure with no bucket", "b", {"verdict": "FAIL"}),
        ("a bucket for a test that did not fail", "a", dict(a, bucket="output: x", cause=T.UNCLASSIFIED)),
        ("a field no entry holds", "a", dict(a, compiler="stub")),
        ("a cause outside the vocabulary", "b", dict(b, cause="bad luck")),
        ("a citation without the conformance cause", "b", dict(b, citation="§1985:I.1")),
        ("a conformance cause without a citation", "b", dict(b, cause="gnucobol-nonconformance")),
        ("a citation of no edition", "b", dict(b, cause="gnucobol-nonconformance", citation="p. 3")),
        ("an unclaimed edition's facility without a citation", "b", dict(b, cause=T.EDITION_UNCLAIMED)),
        ("a link on a failure with no cause", "b", dict(b, defects=["PB1"])),
        ("a link that is no list", "b", dict(b, cause=T.NONCONFORMANCE, citation="§1985:II.1", defects="PB1")),
        ("an empty list of links", "b", dict(b, cause=T.NONCONFORMANCE, citation="§1985:II.1", defects=[])),
        ("a link that is no kb/Work id", "b", dict(b, cause=T.NONCONFORMANCE, citation="§1985:II.1", defects=["bug 7"])),
        ("links out of number order", "b", dict(b, cause=T.NONCONFORMANCE, citation="§1985:II.1", defects=["PB10", "PB9"])))
    for what, test, entry in cases:
        _plant(root, "85", test, entry)
        problems = T.load(root, "stub")[1]
        expect(f"{what} is refused, at the test's file", [p for p, _ in problems] == [f"measurements/stub/85/{test}.json"],
               f"{what}: {problems}")
        _plant(root, "85", "a", a)
        _plant(root, "85", "b", b)
    expect.equal("the planted record is whole again", T.load(root, "stub")[1], [])
    _plant(root, "85", "b", dict(b, cause="gnucobol-nonconformance", citation="§1985:II.1"))
    expect("a conformance cause with a 1985 citation is accepted", not T.load(root, "stub")[1])
    _plant(root, "85", "b", dict(b, cause="gnucobol-nonconformance", citation="§1989:A.2.9.1"))
    expect("so is one of the 1989 amendment, part of the 85 edition's text", not T.load(root, "stub")[1])
    # Each edition's failure cites that edition's own text (kb/Work PB6903: the 2002 measurement had no citation to give).
    _plant(root, "2002", "b", dict(b, cause="gnucobol-nonconformance", citation="§2002:11.8.4.2 GR2"))
    expect("a 2002 failure cites the 2002 text", not T.load(root, "stub")[1], str(T.load(root, "stub")[1]))
    _plant(root, "2002", "b", dict(b, cause="gnucobol-nonconformance", citation="§1985:II.1"))
    expect("a 2002 failure citing the 1985 text is refused", bool(T.load(root, "stub")[1]))
    _plant(root, "2002", "b", dict(b, cause="gnucobol-nonconformance", citation="§2002:11.8.4.2 GR2"))
    _plant(root, "85", "b", dict(b, cause="gnucobol-nonconformance", citation="§2002:11.8.4.2 GR2"))
    expect("and an 85 failure citing the 2002 text is refused", bool(T.load(root, "stub")[1]))
    _plant(root, "85", "b", b)
    header = T.path_of(root, "stub") / T.HEADER
    for what, text in (("a header that is not JSON", "{"), ("a header with no version", '{"complete": []}'),
                       ("a header naming an edition the record does not hold", '{"version": "stub 1", "complete": ["2014"]}'),
                       ("a header whose owed count is no number", '{"version": "stub 1", "complete": [], "owed": {"85": "2"}}'),
                       ("a header owing for an edition the record does not hold",
                        '{"version": "stub 1", "complete": [], "owed": {"2014": 2}}')):
        header.write_text(text + "\n", encoding="utf-8", newline="\n")
        problems = T.load(root, "stub")[1]
        expect(f"{what} is refused, at the header", bool(problems) and {p for p, _ in problems} == {"measurements/stub/record.json"},
               f"{what}: {problems}")
    header.unlink()
    expect("a record with no header is refused", [p for p, _ in T.load(root, "stub")[1]] == ["measurements/stub/record.json"])
    (T.path_of(root, "stub") / "stray.txt").write_text("x\n", encoding="utf-8", newline="\n")
    expect("anything in a record but its editions' directories and its header is refused",
           "measurements/stub/stray.txt" in [p for p, _ in T.load(root, "stub")[1]])


def case_07_the_population_is_the_tests_naming_a_row_of_the_editions_catalog(expect):
    class Case:
        def __init__(self, test_id, accept, rules, tree="cases"):
            self.test_id, self.accept, self.rules, self.tree = test_id, accept, rules, tree

    cases = [Case("t85", ["85"], ["1985-GR-VI.1.2-p2"]), Case("t89", ["85"], ["1989-AR-A.2.2-p4"]),
             Case("t23", ["85", "2023"], ["GR-14.7.6-3"]), Case("other", ["2023"], ["1985-GR-VI.1.2-p2"]),
             Case("own", ["85"], ["1989-AR-A.2.2-p4"], tree="wiseowl")]
    rows = {"1985-GR-VI.1.2-p2", "1989-AR-A.2.2-p4"}
    expect.equal("a test naming a 1989-amendment row of the 85 catalog is in the 85 population (PB6843 review R1-4); "
                 "a test naming only a 2023 row, accepting no 85, or outside cases/ is not",
                 T.population(cases, "85", rows), ["t85", "t89"])


def case_08_a_complete_record_reports_a_test_added_without_a_verdict(expect):
    root = scratch_dir("measure-complete-")
    (root / "baselines").mkdir()
    results = root / "results.json"
    results.write_text(json.dumps({"tests": [_res("a", "PASS"), _res("b", "PASS")]}), encoding="utf-8", newline="\n")
    partial, _ = _record(root, {"a", "b", "c"}, set(), results)
    expect("a record short of the population is not complete, and reports nothing",
           T.COMPLETE not in partial and _owed(root, dict.fromkeys("abc", "p1")) == {}, str(partial))
    header = T.path_of(root, "stub") / T.HEADER
    before = header.stat().st_mtime_ns
    _record(root, {"a", "b", "c"}, set(), results)
    expect("a record that changes neither the version nor the editions complete leaves the header as it is",
           header.stat().st_mtime_ns == before)
    whole, _ = _record(root, {"a", "b"}, set(), results)
    expect("a record that covers the population is complete", whole.get(T.COMPLETE) is True, str(whole))
    expect.equal("and says so in its header", json.loads(header.read_text(encoding="utf-8")),
                 {"version": "stub 1", "complete": ["85"], "owed": {"85": 0}})
    expect("and loads clean", T.load(root, "stub")[1] == [], str(T.load(root, "stub")[1]))
    measured = T.load_all(root)
    expect.equal("a complete record over its population owes nothing", _owed(root, dict.fromkeys("ab", "p1")), {})
    expect.equal("and is no refusal of its shape either", T.check_tree(measured, {"85": {"a", "b", "new"}}), [])
    grown = _owed(root, {"a": "p1", "b": "p1", "new": "p1"})
    refusals = T.owed_reports(measured, {"stub": grown})
    expect("a test added to a complete edition without a verdict is reported, naming the file it lacks and the command",
           len(refusals) == 1 and refusals[0][0] == "measurements/stub/85/new.json"
           and "85 new: no recorded verdict (stub 1)" in refusals[0][1] and "bring_current.py" in refusals[0][1], str(refusals))
    again, _ = _record(root, {"a", "b", "new"}, set(), results)
    expect("a later record keeps the claim even when the population has grown", again.get(T.COMPLETE) is True, str(again))
    header.write_text(json.dumps({"version": "stub 1", "complete": "85"}) + "\n", encoding="utf-8", newline="\n")
    expect("complete is a list of editions", bool(T.load(root, "stub")[1]))


def case_09_a_cleared_test_recorded_non_portable_is_refused(expect):
    class Case:
        def __init__(self, test_id, accept, in_suite, withdrawn_at=frozenset()):
            self.test_id, self.accept, self.in_suite, self.withdrawn_at = test_id, accept, in_suite, withdrawn_at

        def cleared_at(self, edition):
            return self.in_suite and edition not in self.withdrawn_at

    root = scratch_dir("measure-nonportable-")
    (root / "baselines").mkdir()
    non_portable = {"bucket": "compile: x", "cause": "non-portable-test"}
    gap = {"bucket": "compile: x", "cause": "gnucobol-nonconformance", "citation": "§1985:IV.1.1 GR1"}
    recorded = {"85": {"cleared": non_portable, "withdrawn": non_portable, "gap": gap, "failed-here": non_portable},
                "2002": {"elsewhere": non_portable}}
    T.write(root, "stub", "stub 1", {e: {"verdicts": {t: "FAIL" for t in failures}, "failures": failures}
                                      for e, failures in recorded.items()})
    cases = [Case("cleared", ["85"], True), Case("withdrawn", ["85"], False), Case("gap", ["85"], True),
             Case("elsewhere", ["85"], True), Case("failed-here", ["85"], True, frozenset({"85"}))]
    found = T.cleared_non_portable(T.load_all(root), cases)
    expect.equal("a test cleared at the edition it is recorded `non-portable-test` at is refused against its own record file; "
                 "a withdrawn test, a cleared test of another cause, a test cleared at another edition and a test WiseOwl fails "
                 "at the edition (not cleared there, kb/Work PB7226) are not",
                 [path for path, _ in found], ["measurements/stub/85/cleared.json"])
    expect("the message names the edition, the test and the two ways out",
           "85 cleared:" in found[0][1] and "withdraw the test" in found[0][1] and "correct the recorded cause" in found[0][1],
           found[0][1])



# ── WiseOwl's own failures (kb/Work PB7194, PB7195) ──────────────────────────────────────────────────────────────────────

OWN = "wiseowl"
FLAG_FAIL = "no diagnostic at the marked line 9 (no diagnostic reported)"
DIFFERS = "the output differs from x at line 2"


def _own(i, verdict, reason="", clause="c", expect="accept"):
    return {**_res(i, verdict, reason, clause), "expect": expect}


def _results(root, *tests):
    path = root / "results.json"
    path.write_text(json.dumps({"tests": list(tests)}), encoding="utf-8", newline="\n")
    return path


def _own_entry(root, test):
    return json.loads((T.path_of(root, OWN) / "85" / f"{test}.json").read_text(encoding="utf-8"))


def _plant_own(root, test, entry, edition="85"):
    path = T.path_of(root, OWN) / edition / f"{test}.json"
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(entry) + "\n", encoding="utf-8", newline="\n")


def case_10_wiseowl_is_judged_against_each_tests_own_expectation(expect):
    expect.equal("a positive test WiseOwl refuses is refused-legal, by its first diagnostic",
                 T.bucket_of(_own("a", "FAIL", COMPILE_FAIL), own=True),
                 "refused-legal: COMMUNICATION SECTION is not implemented [-Wpending]")
    expect.equal("a positive test whose output differs is output-differs, by clause",
                 T.bucket_of(_own("a", "FAIL", DIFFERS, "IX.4.5@1985-READ"), own=True), "output-differs: IX.4.5@1985-READ")
    expect.equal("a negative test fails only when WiseOwl accepts what it must reject",
                 T.bucket_of(_own("a", "FAIL", FLAG_FAIL, "VI.6@1985-MOVE", expect="flag"), own=True),
                 "accepted-must-reject: VI.6@1985-MOVE")
    expect("a crash and a hang are the kinds they are, for either kind of test",
           T.bucket_of(_own("a", "NO VERDICT", "the compiler crashed (exit -6)", expect="flag"), own=True).startswith("abend")
           and T.bucket_of(_own("a", "NO VERDICT", "the program exceeded the hang guard (600 s)"), own=True).startswith("hang"))
    expect("a flagged FAIL of no known kind is refused",
           _raises(lambda: T.bucket_of(_own("a", "FAIL", "something new", expect="flag"), own=True)))
    expect("the other compiler's buckets are unchanged", T.bucket_of(_own("a", "FAIL", COMPILE_FAIL)).startswith("compile: "))
    expect.equal("a second compiler that accepts a flagged test fails it with the same bucket as WiseOwl's",
                 T.bucket_of(_own("a", "FAIL", FLAG_FAIL, "VI.6@1985-MOVE", expect="flag")), "accepted-must-reject: VI.6@1985-MOVE")


def case_11_only_a_failure_has_a_file_and_it_is_written_by_the_run(expect):
    root = scratch_dir("measure-own-")
    run = _results(root, _own("pass", "PASS"), _own("refused", "FAIL", COMPILE_FAIL),
                   _own("neg", "FAIL", FLAG_FAIL, "VI.6@1985-MOVE", expect="flag"), _own("na", "NOT APPLICABLE"))
    ids = {"pass", "refused", "neg", "na", "unrun"}
    body, aside = T.record_failures(root, OWN, "85", [run], ids)
    expect.equal("the failing tests only", sorted(body["failures"]), ["neg", "refused"])
    expect("a test WiseOwl passes has no file", not (T.path_of(root, OWN) / "85" / "pass.json").exists()
           and not (T.path_of(root, OWN) / "85" / "na.json").exists())
    expect.equal("a file holds the verdict, bucket and the default cause", _own_entry(root, "neg"),
                 {"verdict": "FAIL", "bucket": "accepted-must-reject: VI.6@1985-MOVE", "cause": "unclassified"})
    expect("the record has no header file", not (T.path_of(root, OWN) / T.HEADER).exists())
    counts = T.failure_counts(root, OWN, "85")
    expect.equal("the count says how many fail and how many are unclassified", (counts["failures"], counts["unclassified"]), (2, 2))
    expect.equal("a failure in translation is the unparsed one; a must-reject that was accepted is not", counts["unparsed"], {"refused"})
    _plant_own(root, "refused", {"verdict": "FAIL", "bucket": _own_entry(root, "refused")["bucket"],
                                 "cause": "wiseowl-defect", "note": "PB7195"})
    again = _results(root, _own("refused", "FAIL", COMPILE_FAIL), _own("neg", "PASS"))
    body, _ = T.record_failures(root, OWN, "85", [again], ids)
    expect("a test that now passes loses its file and a failing test keeps its adjudication",
           sorted(body["failures"]) == ["refused"] and body["failures"]["refused"]["cause"] == "wiseowl-defect"
           and not (T.path_of(root, OWN) / "85" / "neg.json").exists(), str(body))
    gone, _ = T.record_failures(root, OWN, "85", [again], {"refused"})
    expect("a test that left the population goes", sorted(gone["failures"]) == ["refused"])
    none, _ = T.record_failures(root, OWN, "85", [_results(root, _own("refused", "PASS"))], ids)
    expect("the last file goes with its edition's directory", none["failures"] == {} and not T.path_of(root, OWN).exists())


def case_12_a_malformed_failure_file_is_refused(expect):
    good = {"verdict": "FAIL", "bucket": "refused-legal: x", "cause": "unclassified"}
    for what, entry in (("a PASS", {**good, "verdict": "PASS"}), ("no cause", {k: v for k, v in good.items() if k != "cause"}),
                        ("a cause the other compiler uses", {**good, "cause": "non-portable-test"}),
                        ("a citation", {**good, "citation": "§1985:IV.1 GR1"}),
                        ("a defect with no note", {**good, "cause": "wiseowl-defect"}),
                        ("a note on another cause", {**good, "note": "PB1"}),
                        ("a note that is no id", {**good, "cause": "wiseowl-defect", "note": "x"}),
                        ("an empty bucket", {**good, "bucket": ""}),
                        ("a bucket of no known kind", {**good, "bucket": "output: x"})):
        root = scratch_dir("measure-own-bad-")
        _plant_own(root, "t", entry)
        expect(f"{what} is refused", bool(T.load(root, OWN)[1]), str(T.load(root, OWN)))
    root = scratch_dir("measure-own-good-")
    _plant_own(root, "t", {**good, "cause": "wiseowl-defect", "note": "PB7195"})
    _plant_own(root, "u", {**good, "cause": "test-defect"})
    expect("a defect naming a note, and a test-defect, load clean", T.load(root, OWN)[1] == [], str(T.load(root, OWN)[1]))
    (T.path_of(root, OWN) / T.HEADER).write_text("{}", encoding="utf-8", newline="\n")
    expect("a header file is no part of this record", bool(T.load(root, OWN)[1]))


def case_13_a_failure_file_withdraws_its_test_at_its_edition_and_one_on_no_test_is_stale(expect):
    class Flag:
        at = ["85"]

    class Case:
        def __init__(self, test_id, accept, in_suite, flag=None):
            self.test_id, self.accept, self.in_suite, self.tree, self.flag = test_id, accept, in_suite, "cases", flag
            self.withdrawn_at = frozenset()

        def cleared_at(self, edition):
            return self.in_suite and edition not in self.withdrawn_at

    root = scratch_dir("measure-own-check-")
    fail = {"verdict": "FAIL", "bucket": "refused-legal: x", "cause": "unclassified"}
    for t, entry in (("cleared", fail), ("withdrawn", fail), ("gone", fail),
                     ("defect", {**fail, "cause": "wiseowl-defect", "note": "PB1"}),
                     ("negative", {**fail, "bucket": "accepted-must-reject: c"})):
        _plant_own(root, t, entry)
    _plant_own(root, "later", fail, edition="2002")
    cases = [Case("cleared", ["85"], True), Case("withdrawn", ["85"], False), Case("defect", ["85"], False),
             Case("negative", [], False, Flag()), Case("later", ["85", "2002"], True)]
    measured = T.load_all(root)
    expect.equal("the population is the tests accepted or flagged at the edition",
                 sorted(T.failure_population(cases, "85")), ["cleared", "defect", "later", "negative", "withdrawn"])
    expect.equal("a file on a test no test of the edition has is stale, not refused, and a file on a cleared test is no refusal",
                 [r[0] for r in T.failure_records(measured, cases)], ["measurements/wiseowl/85/gone.json"])
    T.withdraw(measured, cases)
    expect.equal("a record withdraws its test at the edition it is recorded at, by the pair test and edition: a test accepted at 85 "
                 "and 2002 with a 2002 record is withdrawn at 2002 only",
                 {c.test_id: sorted(c.withdrawn_at) for c in cases if c.withdrawn_at},
                 {"cleared": ["85"], "withdrawn": ["85"], "defect": ["85"], "negative": ["85"], "later": ["2002"]})
    expect("the other compiler's population checks pass the record by", T.stale_records(measured, {"85": set()}) == []
           and T.owed_runs(measured, {"85": {"x": "p1"}}, {}, {}, {}) == {} and T.cleared_non_portable(measured, cases) == [])


def case_14_verify_names_each_test_a_run_and_the_files_disagree_on(expect):
    root = scratch_dir("measure-own-verify-")
    ids = {"a", "b", "c", "d"}
    first = _results(root, _own("a", "FAIL", COMPILE_FAIL), _own("b", "PASS"), _own("c", "PASS"), _own("d", "PASS"))
    T.record_failures(root, OWN, "85", [first], ids)
    disagree, covered = T.verify(root, OWN, "85", [first], ids)
    expect("a run the files were recorded from agrees", disagree == [] and covered == 4, str(disagree))
    later = _results(root, _own("a", "PASS"), _own("b", "FAIL", COMPILE_FAIL), _own("c", "FAIL", DIFFERS, "k"), _own("d", "PASS"))
    disagree, _ = T.verify(root, OWN, "85", [later], ids)
    expect.equal("a test that now passes but keeps a file, and a failing test with no file, are each named",
                 [p for p, _ in disagree], [f"measurements/wiseowl/85/{t}.json" for t in "abc"])
    expect("each message says which", "keeps a file" in disagree[0][1] and "has no file" in disagree[1][1], str(disagree))
    shifted = _results(root, _own("a", "FAIL", DIFFERS, "k"))
    disagree, _ = T.verify(root, OWN, "85", [shifted], ids)
    expect("a file whose bucket is not the run's is named", len(disagree) == 1 and "bucket" in disagree[0][1], str(disagree))


def case_15_the_record_is_read_as_the_manifest_and_the_cli_carry_it(expect):
    root = scratch_dir("measure-own-read-")
    _plant_own(root, "a", {"verdict": "FAIL", "bucket": "refused-legal: x", "cause": "wiseowl-defect", "note": "PB1"})
    _plant_own(root, "b", {"verdict": "NO VERDICT", "bucket": "hang: the program exceeded the hang guard", "cause": "unclassified"})
    measured = T.load_all(root)
    expect.equal("every file is one test's entry under its edition, its verdict beside the rest of it", T.recorded_failures(measured),
                 {"85": {"a": {"verdict": "FAIL", "bucket": "refused-legal: x", "cause": "wiseowl-defect", "note": "PB1"},
                         "b": {"verdict": "NO VERDICT", "bucket": "hang: the program exceeded the hang guard", "cause": "unclassified"}}})
    expect("a record that is not loadable holds none, and a compiler with no record holds none",
           T.recorded_failures({OWN: (None, [("p", "w")])}) == {} and T.recorded_failures({}) == {})
    run = subprocess.run([sys.executable, str(T.HERE / "measurements.py"), "read", "--root", str(root)], capture_output=True, text=True,
                         encoding="utf-8", check=False)
    read = json.loads(run.stdout) if run.returncode == 0 else {}
    expect("the `read` command prints the record, its problems and the kinds a bucket may open with",
           read.get("failures") == T.recorded_failures(measured) and read.get("problems") == [] and read.get("kinds") == list(T.FAILURE_KINDS),
           run.stdout + run.stderr)


def case_16_a_whole_population_edition_holds_every_test_judged_there(expect):
    class Flag:
        at = ["2002"]

    class Case:
        def __init__(self, test_id, accept, rules, flag=None, tree="cases"):
            self.test_id, self.accept, self.rules, self.flag, self.tree = test_id, accept, rules, flag, tree

    cases = [Case("named", ["85", "2002"], ["2002-GR-14.1-1"]), Case("shared85", ["85", "2002"], ["1985-GR-VI.1.2-p2"]),
             Case("twin", [], ["2002-GR-14.1-1"], flag=Flag()), Case("only85", ["85"], ["1985-GR-VI.1.2-p2"]),
             Case("own", ["2002"], [], tree="wiseowl")]
    expect.equal("at 2002 a test shared from 85 and a flagged twin are in the population beside the test naming a row; a test not judged "
                 "there and a test outside cases/ are not",
                 T.population(cases, "2002", {"2002-GR-14.1-1"}), ["named", "shared85", "twin"])
    expect.equal("at 85 the population stays the tests naming a row of the catalog",
                 T.population(cases, "85", {"1985-GR-VI.1.2-p2"}), ["only85", "shared85"])


def case_17_wiseowl_records_its_failures_at_the_newest_edition_too(expect):
    class Ed:
        def __init__(self, spelling, held):
            self.spelling, self.held = spelling, held

    class Schema:
        all_editions = [Ed("85", True), Ed("2002", True), Ed("2014", False), Ed("2023", True)]

    own = T.failure_editions(Schema())
    expect.equal("a failures-only compiler records at every held edition, the newest included", own,
                 frozenset({"85", "2002", "2023"}))
    root = scratch_dir("measure-own-newest-")
    _plant_own(root, "a", {"verdict": "FAIL", "bucket": "output-differs: c", "cause": "wiseowl-defect", "note": "PB1"},
               edition="2023")
    measured = T.load_all(root)
    expect.equal("WiseOwl's failure at the newest edition is no refusal of the tree", T.check_tree(measured, {"85": set()}, own), [])
    expect("while a second compiler's record at an edition with no measured population still is",
           [m for _, m in T.check_tree({"stub": ({"editions": {"2023": {"verdicts": {}}}}, [])}, {"85": set()}, own)]
           == ["edition '2023' has no population"])


def case_18_the_second_compiler_is_measured_at_every_held_edition_the_newest_included(expect):
    class Ed:
        def __init__(self, spelling, held, rows):
            self.spelling, self.held, self._rows = spelling, held, rows

        def rules(self):
            return [{"id": r} for r in self._rows]

    class Schema:
        all_editions = [Ed("85", True, ["1985-GR-1"]), Ed("2002", True, []), Ed("2014", False, []), Ed("2023", True, ["GR-1"])]

    def case(id, accept, rules):
        return SimpleNamespace(test_id=id, tree="cases", accept=tuple(accept), rules=tuple(rules), flag=None)
    cases = [case("new23", ["2023"], ["GR-1"]), case("from85", ["85", "2002", "2014", "2023"], ["1985-GR-1"]),
             case("only85", ["85"], ["1985-GR-1"])]
    pops = T.populations(cases, Schema())
    expect.equal("every held edition has a population, the newest (2023) included; an unheld one (2014) none",
                 sorted(pops), ["2002", "2023", "85"])
    expect.equal("at 2023 every test judged there, as at 2002 (WHOLE_POPULATION): an 85 test placed through 2023 is owed a "
                 "verdict there", sorted(pops["2023"]), ["from85", "new23"])


LINKED = {"cause": "gnucobol-nonconformance", "citation": "§1985:II.1", "defects": ["PB9", "PB10"]}


def _recorded(name, *tests):
    """A stub's first measurement at 85, of `tests`, the whole population."""
    root = scratch_dir(name)
    (root / "baselines").mkdir()
    _record(root, {t["id"] for t in tests}, set(), _results(root, *tests))
    return root


def _again(root, *tests):
    """The stub's measurement at 85 with `tests` measured again, or for the first time."""
    results = _results(root, *tests)
    _record(root, {"a", "b", "c", *(t["id"] for t in tests)}, set(), results)


def case_19_a_link_follows_its_cause_and_goes_when_the_bucket_moves(expect):
    root = _recorded("measure-link-", _res("a", "PASS"), _res("b", "FAIL", COMPILE_FAIL))
    changed = T.judge(root, "stub", [{"edition": "85", "test": "b", **LINKED}])
    expect.equal("a judgement writes the cause, the citation and the links",
                 (changed, {k: _entry(root, "85", "b").get(k) for k in LINKED}), (1, LINKED))
    _again(root, _res("b", "FAIL", COMPILE_FAIL))
    expect.equal("a re-measure in the same bucket keeps the link", _entry(root, "85", "b").get("defects"), ["PB9", "PB10"])
    _again(root, _res("b", "FAIL", "the output differs", "Z"))
    expect.equal("a failure of another bucket is another failure: unclassified, no link",
                 (_entry(root, "85", "b")["cause"], "defects" in _entry(root, "85", "b")), (T.UNCLASSIFIED, False))
    _again(root, _res("b", "PASS"))
    expect.equal("a test that passes shows no defect", _entry(root, "85", "b"), {"verdict": "PASS", "program": "p1"})


def case_20_a_judgement_that_does_not_fit_the_record_writes_nothing(expect):
    root = _recorded("measure-judge-", _res("a", "PASS"), _res("b", "FAIL", COMPILE_FAIL), _res("c", "FAIL", COMPILE_FAIL))
    good = {"edition": "85", "test": "c", **LINKED}
    for what, bad in (("a test that did not fail", {"edition": "85", "test": "a", **LINKED}),
                      ("another bucket than the recorded one", {"edition": "85", "test": "b", "bucket": "output: Z", **LINKED}),
                      ("a cause that lacks its citation", {"edition": "85", "test": "b", "cause": T.NONCONFORMANCE}),
                      ("links on a failure left with no cause", {"edition": "85", "test": "b", "defects": ["PB9"]}),
                      ("a field no judgement holds", {"edition": "85", "test": "b", "defect": "PB9"}),
                      ("one test twice", good)):
        expect(f"{what} is refused", _raises(lambda: T.judge(root, "stub", [good, bad])))
        expect.equal(f"{what}: the judgement beside it is not written either", _entry(root, "85", "c")["cause"], T.UNCLASSIFIED)
    T.judge(root, "stub", [good])
    T.judge(root, "stub", [{"edition": "85", "test": "c", "defects": ["PB9"]}])
    expect.equal("a judgement that states links alone keeps the cause and the citation",
                 {k: _entry(root, "85", "c").get(k) for k in LINKED}, {**LINKED, "defects": ["PB9"]})
    T.judge(root, "stub", [{"edition": "85", "test": "c", "cause": "non-portable-test"}])
    expect.equal("a judgement that states a cause replaces the whole adjudication",
                 set(_entry(root, "85", "c")), {"verdict", "bucket", "cause", "program"})


def case_21_the_owed_failures_may_only_fall(expect):
    root = _recorded("measure-owed-", _res("a", "FAIL", COMPILE_FAIL), _res("b", "FAIL", COMPILE_FAIL))

    def count():
        return json.loads((T.path_of(root, "stub") / T.HEADER).read_text(encoding="utf-8")).get("owed")

    def owed():
        return T.owed(T.load(root, "stub")[0]["editions"]["85"])

    T.judge(root, "stub", [{"edition": "85", "test": "a", "cause": T.NONCONFORMANCE, "citation": "§1985:II.1"}])
    expect.equal("a failure with no cause and one with no link are both owed", owed(), (["b"], ["a"]))
    expect.equal("within the stored count nothing is reported", (T.over_ceiling(T.load_all(root)), count()), ([], {"85": 2}))
    _again(root, _res("c", "FAIL", COMPILE_FAIL))
    over = T.over_ceiling(T.load_all(root))
    expect("a new failure recorded with no cause passes the count, which `record` does not raise",
           [p for p, _ in over] == ["measurements/stub/record.json"] and count() == {"85": 2}, str(over))
    expect.equal("and `lower` does not raise it either", (T.lower(root, "stub"), count()), ({"85": (2, 2)}, {"85": 2}))
    T.judge(root, "stub", [{"edition": "85", "test": t, **LINKED} for t in ("a", "c")])
    expect("with the new failure and an old one linked the record is under its count, and says so",
           not T.over_ceiling(T.load_all(root)) and len(T.below_ceiling(T.load_all(root))) == 1)
    expect.equal("`lower` takes the room away", (T.lower(root, "stub"), count(), T.below_ceiling(T.load_all(root))),
                 ({"85": (2, 1)}, {"85": 1}, []))
    T.judge(root, "stub", [{"edition": "85", "test": "b", "cause": T.EDITION_UNCLAIMED, "citation": "§1985:II.1"}])
    expect.equal("a facility of an unclaimed edition is owed its link too", owed(), ([], ["b"]))
    T.judge(root, "stub", [{"edition": "85", "test": "b", "cause": "non-portable-test"}])
    expect.equal("a fault of the test is owed none", owed(), ([], []))
    T.config.write_entry(T.path_of(root, "stub") / T.HEADER, {"version": "stub 1", "complete": []})
    expect("a header that names no count allows none", not T.over_ceiling(T.load_all(root)))
    T.judge(root, "stub", [{"edition": "85", "test": "b", "cause": T.UNCLASSIFIED}])
    expect("so one owed failure is over it", len(T.over_ceiling(T.load_all(root))) == 1)


DEV, TRUNK = "3.3-dev r5751", "4.0-dev r5800"


def case_22_another_version_stands_beside_the_record_and_shares_its_judgements(expect):
    """One file holds a test's result on every version; a failure judged on one version is judged on each that fails alike."""
    root, ids = scratch_dir("measure-versions-"), {"a", "b", "c", "d"}
    (root / "baselines").mkdir()
    _record(root, ids, set(), _results(root, _res("a", "FAIL", COMPILE_FAIL), _res("b", "FAIL", COMPILE_FAIL),
                                                     _res("c", "PASS"), _res("d", "PASS")))
    T.judge(root, "stub", [{"edition": "85", "test": t, "cause": T.NONCONFORMANCE, "citation": "§1985:II.1", "defects": ["PB1"]}
                           for t in "ab"])
    differs = "the output differs from x"
    run = _results(root, _res("a", "FAIL", COMPILE_FAIL), _res("b", "PASS"), _res("c", "FAIL", differs, "k"), _res("zz", "PASS"))
    body, aside = _record(root, ids, set(), run, version=DEV)
    expect("a result of a test the record does not hold is set aside", aside == 1 and "zz" not in body["verdicts"], str(body))
    expect.equal("the same failure is written once and stays judged", _entry(root, "85", "a"),
                 {"verdict": "FAIL", "bucket": T.bucket_of(_res("a", "FAIL", COMPILE_FAIL)), "cause": T.NONCONFORMANCE,
                  "citation": "§1985:II.1", "defects": ["PB1"], "program": "p1",
                  "versions": {DEV: {"verdict": "FAIL", "bucket": T.bucket_of(_res("a", "FAIL", COMPILE_FAIL))}}})
    expect.equal("a test fixed there says so", _entry(root, "85", "b")["versions"], {DEV: {"verdict": "PASS"}})
    expect.equal("a failure of that version alone has its own judgement", _entry(root, "85", "c"),
                 {"verdict": "PASS", "program": "p1", "versions": {DEV: {"verdict": "FAIL", "bucket": "output: k"}},
                  "judged": {"output: k": {"cause": "unclassified"}}})
    expect("a test the version was not run on has no entry for it", "versions" not in _entry(root, "85", "d"))
    header = json.loads((T.path_of(root, "stub") / T.HEADER).read_text(encoding="utf-8"))
    expect.equal("each version has its own count and its state: test d has no result there, so its first measurement goes on",
                 (header["owed"], header["versions"]), ({"85": 2}, {DEV: {"complete": [], "owed": {"85": 1}}}))
    _record(root, ids, set(), _results(root, _res("c", "FAIL", differs, "k"), _res("a", "FAIL", differs, "z")), version=TRUNK)
    T.judge(root, "stub", [{"edition": "85", "test": "c", "bucket": "output: k", "cause": T.NONCONFORMANCE, "citation": "§1985:II.1",
                            "defects": ["PB2"]}])
    raw = T.readable(root, "stub")
    expect("a judgement of a bucket reaches every version that shows it, and no other",
           all(raw["versions"][v]["85"]["failures"]["c"]["defects"] == ["PB2"] for v in (DEV, TRUNK))
           and raw["versions"][TRUNK]["85"]["failures"]["a"]["cause"] == T.UNCLASSIFIED
           and raw["editions"]["85"]["failures"]["a"]["defects"] == ["PB1"], str(raw))
    expect.equal("the counts fall for each version by itself", T.lower(root, "stub"),
                 {"85": (2, 0), f"{DEV} at 85": (1, 0), f"{TRUNK} at 85": (2, 1)})
    T.judge(root, "stub", [{"edition": "85", "test": "a", "bucket": "output: z", "cause": "non-portable-test"}])
    expect("nothing is over its count", T.over_ceiling(T.load_all(root)) == [], str(T.over_ceiling(T.load_all(root))))
    # the record's own version moves into the bucket trunk has: the judgement is there already, and the old one stays with DEV
    _record(root, ids, set(), _results(root, _res("a", "FAIL", differs, "z")))
    moved = _entry(root, "85", "a")
    expect("a bucket judged on another version arrives judged, and the judgement that version keeps moves beside it",
           moved["cause"] == "non-portable-test" and moved["judged"] == {moved["versions"][DEV]["bucket"]: {
               "cause": T.NONCONFORMANCE, "citation": "§1985:II.1", "defects": ["PB1"]}}, str(moved))
    expect("a name that is no one build is refused", _raises(lambda: _record(root, ids, set(), run, version="3.3-dev")))
    expect("a judgement of a bucket no version has is refused", _raises(lambda: T.judge(
        root, "stub", [{"edition": "85", "test": "c", "bucket": "output: q", "cause": "non-portable-test"}])))


def case_23_a_malformed_entry_of_another_version_is_refused(expect):
    fail = {"verdict": "FAIL", "bucket": "output: k"}
    for what, versions, judged in (("a version the header does not name", {"9.9.9": {"verdict": "PASS"}}, {}),
                                   ("a failure with no judgement", {DEV: fail}, {}),
                                   ("a pass with a bucket", {DEV: {**fail, "verdict": "PASS"}}, {}),
                                   ("a judgement of no version's bucket", {DEV: {"verdict": "PASS"}}, {"output: k": {"cause": "unclassified"}}),
                                   ("a cause of no known kind", {DEV: fail}, {"output: k": {"cause": "x"}}),
                                   ("", {DEV: fail}, {"output: k": {"cause": "unclassified"}})):
        root = _recorded("measure-versions-bad-", _res("c", "PASS"))
        _record(root, {"c"}, set(), _results(root, _res("c", "PASS")), version=DEV)
        _plant(root, "85", "c", {"verdict": "PASS", "versions": versions, **({"judged": judged} if judged else {})})
        problems = T.load(root, "stub")[1]
        expect(f"{what or 'a judged failure'}: {'refused' if what else 'loads'}", bool(problems) == bool(what), str(problems))


def case_24_a_versions_count_may_rise_until_its_first_measurement_is_complete(expect):
    root, ids = scratch_dir("measure-states-"), {"a", "b", "c"}
    (root / "baselines").mkdir()
    _record(root, ids, set(), _results(root, *(_res(t, "PASS") for t in sorted(ids))))

    def part(*results):
        _record(root, ids, set(), _results(root, *results), version=DEV)
        return json.loads((T.path_of(root, "stub") / T.HEADER).read_text(encoding="utf-8"))["versions"][DEV]

    expect.equal("a part of the first measurement writes what it owes",
                 part(_res("a", "FAIL", COMPILE_FAIL), _res("b", "PASS")), {"complete": [], "owed": {"85": 1}})
    expect.equal("the part that measures the last test completes it, and adds what that test owes",
                 part(_res("c", "FAIL", COMPILE_FAIL)), {"complete": ["85"], "owed": {"85": 2}})
    expect("nothing is over the count", T.over_ceiling(T.load_all(root)) == [], str(T.over_ceiling(T.load_all(root))))
    expect.equal("after that a new failure does not raise it", part(_res("b", "FAIL", COMPILE_FAIL)),
                 {"complete": ["85"], "owed": {"85": 2}})
    expect("and is over the count", [p for p, _ in T.over_ceiling(T.load_all(root))] == ["measurements/stub/record.json"])
    _record(root, ids | {"d"}, set(), _results(root, _res("d", "PASS")))
    ids.add("d")
    expect.equal("nor does a failure of a test that landed later", part(_res("d", "FAIL", COMPILE_FAIL)),
                 {"complete": ["85"], "owed": {"85": 2}})
    T.lower(root, "stub")
    T.judge(root, "stub", [{"edition": "85", "test": t, "cause": "non-portable-test"} for t in "abcd"])
    expect.equal("`lower` takes it down", T.lower(root, "stub")[f"{DEV} at 85"], (2, 0))
    for what, header in (("no state", {"owed": {"85": 0}}), ("a complete edition with no count", {"complete": ["85"], "owed": {}}),
                         ("counts alone", {"85": 0})):
        T.config.write_entry(T.path_of(root, "stub") / T.HEADER, {"version": "stub 1", "complete": ["85"], "versions": {DEV: header}})
        expect(f"a version's header with {what} is refused", bool(T.load(root, "stub")[1]))


def case_25_a_verdict_that_disagrees_with_the_profile_is_reported(expect):
    """`requires` and the profile decide whether a test applies, so a change of either makes a recorded verdict wrong."""
    root = _recorded("measure-applies-", _res("a", "PASS"), _res("b", "NOT APPLICABLE"), _res("c", "NOT APPLICABLE"), _res("d", "PASS"),
                     _res("e", "NOT APPLICABLE"), _res("f", "PASS"), _res("g", "PASS"))
    profile = T.config.Profile("stub", ("85",), {"A.4.11": "x"}, {}, {}, {}, {"85": frozenset({"EXTRA"})}, root)
    entries = {"85": [{"id": "a", "requires": ["A.4.12"], "words": []}, {"id": "b", "requires": ["A.4.11"], "words": []},
                      {"id": "c", "requires": [], "words": ["EXTRA"]}, {"id": "d", "requires": ["A.4.11"], "words": []},
                      {"id": "e", "requires": [], "words": [], "flagged": True},
                      {"id": "f", "requires": [], "words": [], "implementor-names": ["SUITE-LOCALE"]},
                      {"id": "g", "requires": [], "words": [], "implementor-names": ["SUITE-SWITCH"]}]}
    entries["85"] = [{"flagged": False, **entry} for entry in entries["85"]]
    measured = T.load_all(root)
    found = T.owed_reports(measured, T.owed_runs(measured, {"85": dict.fromkeys("abcdefg", "p1")}, {"stub": profile},
                                                 {"stub": {"SUITE-SWITCH": "SW1"}}, entries))
    expect.equal("a PASS of a test the profile declines or whose name the adapter lacks, and a NOT APPLICABLE of one that applies, but not "
                 "of a flagged one",
                 [p for p, _ in found], ["measurements/stub/85/a.json", "measurements/stub/85/b.json", "measurements/stub/85/f.json"])
    later = T.config.replace(profile, versions={"3.3": {"A.4.12": "measured"}})
    expect.equal("a claim of a release line is one of its builds and releases, and of no other version",
                 [later.at(v).claims("A.4.12") for v in ("3.3-dev r5825", "3.3.0", "3.30.1", "4.0-early-dev r5825", "")],
                 [True, True, False, False, False])
    expect("each says why", "requires A.4.12, which the profile does not claim" in found[0][1] and "applies" in found[1][1], str(found))


def _versions(name, own, dev):
    """A stub's complete record at 85 of the runs `own` and, of version DEV, `dev`; and its population."""
    root, ids = _recorded(name, *own), {t["id"] for t in own}
    _record(root, ids, set(), _results(root, *dev), version=DEV)
    return root, ids


def case_26_a_version_complete_at_an_edition_owes_a_verdict_of_every_test_of_it(expect):
    """One rule for every version the header names (kb/Work PB9079): the record's own version is one of them."""
    root, ids = _versions("measure-owed-versions-", [_res("a", "PASS"), _res("b", "PASS")], [_res("a", "PASS"), _res("b", "PASS")])
    now = {"a": "p1", "b": "p1"}
    expect.equal("each version has its verdict of each test's program: nothing is owed", _owed(root, now), {})
    _plant(root, "85", "b", {"verdict": "PASS", "program": "p1"})
    owed = _owed(root, now)
    expect.equal("a test with no verdict of a version complete at the edition is owed on that version alone", owed,
                 {(DEV, "85"): {"b": "no recorded verdict"}})
    reports = T.owed_reports(T.load_all(root), {"stub": owed})
    expect("the report names the test, the version and the command", len(reports) == 1 and reports[0][0] == "measurements/stub/85/b.json"
           and f"85 b: no recorded verdict (stub {DEV})" in reports[0][1] and "bring_current.py --scratch DIR" in reports[0][1], str(reports))
    _record(root, ids | {"c"}, set(), _results(root, _res("c", "PASS")))
    expect.equal("a test that landed on the record's own version is owed on the other", _owed(root, {**now, "c": "p1"}),
                 {(DEV, "85"): {"b": "no recorded verdict", "c": "no recorded verdict"}})
    header = T.path_of(root, "stub") / T.HEADER
    state = json.loads(header.read_text(encoding="utf-8"))
    state["versions"][DEV]["complete"] = []
    T.config.write_entry(header, state)
    expect.equal("a version whose first measurement goes on owes none of them", _owed(root, {**now, "c": "p1"}), {})


def case_27_a_verdict_names_the_program_it_is_of(expect):
    """So what a merge brings needs no history: a file of a merge parent holds the digest of the program that ran."""
    root, ids = _versions("measure-program-", [_res("a", "PASS"), _res("b", "PASS")], [_res("a", "PASS"), _res("b", "PASS")])
    now = {"a": "p1", "b": "p2"}   # b's program came from the other merge parent, its record from this one
    expect.equal("a program that is not the one that ran is owed on every version; the test beside it is not", _owed(root, now),
                 {("", "85"): {"b": "a verdict of another program"}, (DEV, "85"): {"b": "a verdict of another program"}})
    _record(root, ids, set(), _results(root, _res("b", "PASS", program="p2")))
    expect.equal("measured again on one version, it is owed on the other still, which keeps its verdict and its program",
                 (_owed(root, now), _entry(root, "85", "b")),
                 ({(DEV, "85"): {"b": "a verdict of another program"}},
                  {"verdict": "PASS", "program": "p2", "versions": {DEV: {"verdict": "PASS", "program": "p1"}}}))
    _record(root, ids, set(), _results(root, _res("b", "PASS", program="p2")), version=DEV)
    expect.equal("and on the other: each names it, once", (_owed(root, now), _entry(root, "85", "b")),
                 ({}, {"verdict": "PASS", "program": "p2", "versions": {DEV: {"verdict": "PASS"}}}))
    for version in ("", DEV):
        expect("results that name no program are refused, and nothing is written", _raises(lambda: _record(
            root, ids, set(), _results(root, _res("b", "FAIL", COMPILE_FAIL, program=None)), version=version))
            and _entry(root, "85", "b")["verdict"] == "PASS")
    _plant(root, "85", "a", {"verdict": "PASS", "versions": {DEV: {"verdict": "PASS"}}})
    expect.equal("an entry that names no program is of none", _owed(root, now),
                 {(v, "85"): {"a": "a verdict that names no program"} for v in ("", DEV)})
    _record(root, ids, set(), _results(root, _res("a", "PASS")))
    expect.equal("and what is not known of one version is not taken from another", (_owed(root, now), _entry(root, "85", "a")["versions"]),
                 ({(DEV, "85"): {"a": "a verdict that names no program"}}, {DEV: {"verdict": "PASS", "program": None}}))
    _plant(root, "85", "a", {"verdict": "PASS", "program": 7})
    expect("a digest that is no text is refused", [p for p, _ in T.load(root, "stub")[1]] == ["measurements/stub/85/a.json"])


def case_28_a_judgement_survives_a_measurement_in_the_same_bucket_on_every_version(expect):
    differs = "the output differs from x"
    fails = [_res("a", "FAIL", COMPILE_FAIL), _res("b", "PASS")]
    root, ids = _versions("measure-survives-", fails, [_res("a", "FAIL", differs, "k"), _res("b", "FAIL", differs, "k")])
    known = {"cause": T.NONCONFORMANCE, "citation": "§1985:II.1"}
    T.judge(root, "stub", [{"edition": "85", "test": "a", **known, "defects": ["PB1"]},
                           {"edition": "85", "test": "a", "bucket": "output: k", **known, "defects": ["PB2"]},
                           {"edition": "85", "test": "b", "bucket": "output: k", **known, "defects": ["PB3"]}])
    before = {t: _entry(root, "85", t) for t in "ab"}

    def again(own, dev):
        runs = {("", "85"): root / "own.json", (DEV, "85"): root / "dev.json"}
        for path, tests in zip(runs.values(), (own, dev)):
            path.write_text(json.dumps({"tests": tests}), encoding="utf-8", newline="\n")
        T.record(root, "stub", {k: [p] for k, p in runs.items()}, {"85": ids}, {"85": set()})
        return {t: _entry(root, "85", t) for t in "ab"}

    changed = [_res("a", "FAIL", COMPILE_FAIL, program="p2"), _res("b", "PASS", program="p2")]
    after = again(changed, [_res("a", "FAIL", differs, "k", "p2"), _res("b", "FAIL", differs, "k", "p2")])
    expect.equal("the program changed and each version fails as it did: every cause, citation and link stands",
                 after, {t: {**e, "program": "p2"} for t, e in before.items()})
    swapped = again([_res("a", "FAIL", differs, "k", "p3"), _res("b", "FAIL", differs, "k", "p3")],
                    [_res("a", "FAIL", COMPILE_FAIL, program="p3"), _res("b", "PASS", program="p3")])
    expect.equal("the versions change places in one recording: a judgement is found by its bucket, whichever version showed it",
                 (swapped["a"]["defects"], swapped["a"]["judged"][T.bucket_of(changed[0])]["defects"], swapped["b"]["defects"]),
                 (["PB2"], ["PB1"], ["PB3"]))
    moved = again([_res("a", "FAIL", differs, "z", "p4"), _res("b", "PASS", program="p4")], [_res(t, "PASS", program="p4") for t in "ab"])
    expect.equal("a failure in a new bucket is another failure, unclassified", (moved["a"]["cause"], "judged" in moved["a"]),
                 (T.UNCLASSIFIED, False))


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
