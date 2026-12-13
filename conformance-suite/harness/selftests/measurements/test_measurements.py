#!/usr/bin/env python3
"""A second compiler's measurement on planted results (DESIGN-conformance-suite.md section 5, kb/Work PB6054): the bucket of
each failure kind, the record and its checks, the baseline it feeds and the counts the status line reads."""
import json
import sys

import selftest_cases
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

T = selftest_cases.subject(__file__)   # conformance-suite/harness/measurements.py
COMPILE_FAIL = ("it did not translate (exit 1): t.cob:34: warning: COMMUNICATION SECTION is not implemented "
                "[-Wpending] | 32 |  01 X PIC 9.")


def _res(i, verdict, reason="", clause="c"):
    return {"edition": "85", "id": i, "clause": clause, "verdict": verdict, "reason": reason, "expect": "accept"}


def _raises(call):
    try:
        call()
    except ValueError:
        return True
    return False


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
    first = T.record_results([_res("a", "PASS"), _res("b", "FAIL", COMPILE_FAIL), _res("c", "NOT APPLICABLE")], None)
    expect("only a failure is bucketed, unclassified",
           list(first["failures"]) == ["b"] and first["failures"]["b"]["cause"] == T.UNCLASSIFIED, str(first))
    first["failures"]["b"] = {"bucket": first["failures"]["b"]["bucket"], "cause": "non-portable-test"}
    again = T.record_results([_res("b", "FAIL", COMPILE_FAIL)], first)
    expect.equal("a re-record keeps the cause adjudicated for the same bucket", again["failures"]["b"]["cause"],
                 "non-portable-test")
    moved = T.record_results([_res("b", "FAIL", "the output differs", "Z")], first)
    expect.equal("a test whose bucket moved is unclassified again", moved["failures"]["b"]["cause"], T.UNCLASSIFIED)


def case_04_a_recorded_measurement_loads_feeds_the_baseline_and_is_counted(expect):
    root = scratch_dir("measure-")
    (root / "baselines").mkdir()
    results = root / "results.json"
    results.write_text(json.dumps({"tests": [_res("a", "PASS"), _res("b", "FAIL", COMPILE_FAIL)]}), encoding="utf-8",
                       newline="\n")
    _, written, _ = T.record(root, "stub", "85", "stub 1", [results], {"a", "b", "c"}, {"a"})
    raw, problems = T.load(T.path_of(root, "stub"))
    expect("a recorded measurement loads clean", raw is not None and not problems, str(problems))
    baseline = T.config.load_baseline(root / "baselines" / "stub.json")[0]
    expect("the cleared test's verdict reaches the baseline, and no other", written == 1 and baseline == {"85": {"a": "PASS"}},
           str(baseline))
    expect.equal("the second-compiler term counts the unrecorded and the unclassified",
                 T.unmet(root, "stub", "85", {"a", "b", "c"}), {"population": 3, "unrecorded": 1, "unclassified": 1})
    expect.equal("no measurement leaves every test unrecorded", T.unmet(root, "none", "85", {"a", "b"}),
                 {"population": 2, "unrecorded": 2, "unclassified": 0})
    expect.equal("a test outside the population is no refusal of the tree", T.check_tree(root, {"85": {"a"}}), [])
    expect.equal("but a stale record, which `record` drops (kb/Work PB6900)", T.stale_records(root, {"85": {"a"}}),
                 [("measurements/stub.json", "85 b: no test of the 85 population has this id")])
    narrow, _, aside = T.record(root, "stub", "85", "stub 1", [results], {"a"}, set())
    expect.equal("a whole run's result outside the population is set aside, counted and not recorded (PB6903)",
                 (sorted(narrow["verdicts"]), sorted(narrow["failures"]), aside), (["a"], [], 1))


def case_05_a_run_of_some_tests_re_measures_those_and_keeps_the_others(expect):
    root = scratch_dir("measure-partial-")
    (root / "baselines").mkdir()
    first = root / "first.json"
    first.write_text(json.dumps({"tests": [_res("a", "PASS"), _res("b", "FAIL", COMPILE_FAIL), _res("c", "PASS")]}),
                     encoding="utf-8", newline="\n")
    T.record(root, "stub", "85", "stub 1", [first], {"a", "b", "c"}, set())
    rerun = root / "rerun.json"
    rerun.write_text(json.dumps({"tests": [_res("a", "FAIL", COMPILE_FAIL)]}), encoding="utf-8", newline="\n")
    body, _, _ = T.record(root, "stub", "85", "stub 1", [rerun], {"a", "b"}, set())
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
    T.record(root, "stub", "85", "stub 1", [results], {"a", "b"}, set())
    good = T.path_of(root, "stub").read_text(encoding="utf-8")
    planted = root / "planted"
    planted.mkdir()
    cases = (
        ("a verdict outside the vocabulary", lambda b: b["verdicts"].__setitem__("a", "MAYBE")),
        ("a failure with no bucket", lambda b: b["failures"].pop("b")),
        ("a cause outside the three", lambda b: b["failures"]["b"].__setitem__("cause", "bad luck")),
        ("a citation without the conformance cause", lambda b: b["failures"]["b"].__setitem__("citation", "§1985:I.1")),
        ("a conformance cause without a citation",
         lambda b: b["failures"]["b"].__setitem__("cause", "gnucobol-nonconformance")),
        ("a citation of no edition",
         lambda b: b["failures"]["b"].update(cause="gnucobol-nonconformance", citation="p. 3")))
    for what, mutate in cases:
        fresh = json.loads(good)
        mutate(fresh["editions"]["85"])
        bad = planted / "stub.json"
        bad.write_text(json.dumps(fresh), encoding="utf-8", newline="\n")
        expect(f"{what} is refused", bool(T.load(bad)[1]), what)
    ok = json.loads(good)
    ok["editions"]["85"]["failures"]["b"].update(cause="gnucobol-nonconformance", citation="§1985:II.1")
    (planted / "stub.json").write_text(json.dumps(ok), encoding="utf-8", newline="\n")
    expect("a conformance cause with a 1985 citation is accepted", not T.load(planted / "stub.json")[1])
    ok["editions"]["85"]["failures"]["b"].update(citation="§1989:A.2.9.1")
    (planted / "stub.json").write_text(json.dumps(ok), encoding="utf-8", newline="\n")
    expect("so is one of the 1989 amendment, part of the 85 edition's text", not T.load(planted / "stub.json")[1])
    # Each edition's failure cites that edition's own text (kb/Work PB6903: the 2002 measurement had no citation to give).
    ok["editions"]["2002"] = json.loads(json.dumps(ok["editions"]["85"]))
    ok["editions"]["2002"]["failures"]["b"].update(citation="§2002:11.8.4.2 GR2")
    (planted / "stub.json").write_text(json.dumps(ok), encoding="utf-8", newline="\n")
    expect("a 2002 failure cites the 2002 text", not T.load(planted / "stub.json")[1], str(T.load(planted / "stub.json")[1]))
    ok["editions"]["2002"]["failures"]["b"].update(citation="§1985:II.1")
    (planted / "stub.json").write_text(json.dumps(ok), encoding="utf-8", newline="\n")
    expect("a 2002 failure citing the 1985 text is refused", bool(T.load(planted / "stub.json")[1]))
    ok["editions"]["2002"]["failures"]["b"].update(citation="§2002:11.8.4.2 GR2")
    ok["editions"]["85"]["failures"]["b"].update(citation="§2002:11.8.4.2 GR2")
    (planted / "stub.json").write_text(json.dumps(ok), encoding="utf-8", newline="\n")
    expect("and an 85 failure citing the 2002 text is refused", bool(T.load(planted / "stub.json")[1]))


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
    partial, _, _ = T.record(root, "stub", "85", "stub 1", [results], {"a", "b", "c"}, set())
    expect("a record short of the population is not complete, and reports nothing",
           T.COMPLETE not in partial and T.unrecorded_verdicts(root, {"85": {"a", "b", "c"}}) == [], str(partial))
    whole, _, _ = T.record(root, "stub", "85", "stub 1", [results], {"a", "b"}, set())
    expect("a record that covers the population is complete", whole.get(T.COMPLETE) is True, str(whole))
    expect("and loads clean", T.load(T.path_of(root, "stub"))[1] == [], str(T.load(T.path_of(root, "stub"))[1]))
    expect.equal("a complete record over its population holds no unrecorded test",
                 T.unrecorded_verdicts(root, {"85": {"a", "b"}}), [])
    expect.equal("and is no refusal of its shape either", T.check_tree(root, {"85": {"a", "b", "new"}}), [])
    refusals = T.unrecorded_verdicts(root, {"85": {"a", "b", "new"}})
    expect("a test added to a complete edition without a verdict is reported, naming the test and the command to run",
           len(refusals) == 1 and refusals[0][0] == "measurements/stub.json"
           and "85 new: no recorded verdict" in refusals[0][1] and "measurements.py record" in refusals[0][1], str(refusals))
    again, _, _ = T.record(root, "stub", "85", "stub 1", [results], {"a", "b", "new"}, set())
    expect("a later record keeps the claim even when the population has grown", again.get(T.COMPLETE) is True, str(again))
    planted = root / "planted"
    planted.mkdir()
    bad = json.loads(T.path_of(root, "stub").read_text(encoding="utf-8"))
    bad["editions"]["85"][T.COMPLETE] = False
    (planted / "stub.json").write_text(json.dumps(bad), encoding="utf-8", newline="\n")
    expect("complete is true or absent", bool(T.load(planted / "stub.json")[1]))


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
