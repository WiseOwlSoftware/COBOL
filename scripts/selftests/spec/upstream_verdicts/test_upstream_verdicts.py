#!/usr/bin/env python3
"""The application of the judges' verdict files (scripts/spec/upstream_verdicts.py): what refuses a set of files, the cause, links
and citation each run gets, the record a new key gets, and a second application that changes nothing. Every case builds its own
slices, measurements and records; none reads kb, the suite or the committed measurements."""
import contextlib
import copy
import io
import json
import sys

import selftest_cases
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

V = selftest_cases.subject(__file__)   # scripts/spec/upstream_verdicts.py
AT = "2023"
FIRST = 8600   # the number of the first record a case writes
NEW = {"key": "thing-refused", "title": "THING is refused", "class": "rejects-legal-source", "rule": "§2023:14.9.29.1",
       "quote": "The RAISE statement causes a specified exception condition to be raised",
       "program": "IDENTIFICATION DIVISION.\nPROGRAM-ID. P.\nPROCEDURE DIVISION.\n    STOP RUN.\n",
       "v320": "syntax error, unexpected THING", "v33dev": "the same (r5751)"}


def _run(test, category, **more):
    return {"edition": AT, "test": test, "category": category, "why": "read", **more}


def _files(runs, new=(), slice_tests=None):
    """`(verdicts, slices)` of one judged slice, as `read` returns them."""
    tests = {(AT, t) for t in slice_tests} if slice_tests is not None else {(r["edition"], r["test"]) for r in runs}
    return {"slice-01.json": {"slice": 1, "runs": list(runs), "new": list(new)}}, {"slice-01.json": tests}


def case_01_every_gap_in_the_files_is_named(expect):
    good = _run("a", "new", key="thing-refused")
    for what, runs, new, tests, want in (
            ("a complete slice", [good], [NEW], None, ""),
            ("a run with no verdict", [good], [NEW], ["a", "b"], "1 run(s) of the slice have no verdict, the first 2023 b"),
            ("a run the slice does not hold", [good, _run("b", "known", note="PB1")], [NEW], ["a"], "that the slice does not hold"),
            ("a run judged twice alike", [good, good], [NEW], None, ""),
            ("a run judged twice otherwise", [good, _run("a", "known", note="PB1")], [NEW], None, "judges it new ['thing-refused']"),
            ("an unknown category", [_run("a", "fine")], [], None, "category 'fine' is not one of"),
            ("a verdict with no reason", [{**good, "why": " "}], [NEW], None, "no why"),
            ("a known defect with no note", [_run("a", "known")], [], None, "known with no note"),
            ("a new defect with no key", [_run("a", "new")], [], None, "new with no key"),
            ("a facility not claimed with no record yet", [_run("a", "not-claimed")], [], None, ""),
            ("a record for a failure that is not the compiler's", [_run("a", "test-nonportable", note="PB1")], [], None, "names a record"),
            ("our error with no second reader", [_run("a", "our-error")], [], None, "our-error with no refuted_by"),
            ("our error with one", [_run("a", "our-error", refuted_by="§2023:8.1 stands")], [], None, ""),
            ("a key nobody describes", [good], [], None, "no entry of `new`, and no record has it"),
            ("an entry nobody shows", [_run("a", "known", note="PB1")], [NEW], None, "no run names it"),
            ("an entry with no program", [good], [{**NEW, "program": ""}], None, "no program"),
            ("an unknown class", [good], [{**NEW, "class": "odd"}], None, "class 'odd' is not one of"),
            ("a wrong answer with no second reader", [good], [{**NEW, "class": "wrong-output"}], None, "wrong-output with no refuted_by"),
            ("a wrong answer with one", [good], [{**NEW, "class": "wrong-output", "refuted_by": "no clause allows it"}], None, ""),
            ("no word on the development build", [good], [{**NEW, "v33dev": "another message"}], None, "in_v33dev is not stated"),
            ("the word stated", [good], [{**NEW, "v33dev": "prints 5", "in_v33dev": False}], None, ""),
            ("a program that is not the smallest", [good], [{**NEW, "program": "*\n" * 80}], None, "no smallest program"),
            ("a key that is no name", [_run("a", "new", key="a b")], [{**NEW, "key": "a b"}], None, "a key is of letters")):
        problems = V.problems_of(*_files(runs, new, tests), quotes=False)
        expect(f"{what}: {want or 'no problem'}", len(problems) == 1 and want in problems[0] if want else not problems, str(problems))
    expect.equal("a key whose record an earlier application wrote needs no entry",
                 V.problems_of(*_files([good]), recorded=frozenset({"thing-refused"}), quotes=False), [])
    two, slices = _files([good], [NEW])
    two["slice-02.json"], slices["slice-02.json"] = copy.deepcopy(two["slice-01.json"]), slices["slice-01.json"]
    expect.equal("two slices may hold the same key and run alike", V.problems_of(two, slices, quotes=False), [])
    two["slice-02.json"]["new"][0]["title"] = "another"
    expect("and not a key of two meanings", "slice-01.json defines the key otherwise" in str(V.problems_of(two, slices, quotes=False)))


def case_02_the_quotation_is_checked_in_the_standard(expect):
    expect.equal("a quotation of its rule", V.quotation_problem(NEW["rule"], NEW["quote"]), None)
    expect("one the standard does not have", V.quotation_problem(NEW["rule"], "The RAISE statement causes nothing at all to be raised"))
    expect("a rule that is no citation", "is no citation" in V.quotation_problem("clause 14", NEW["quote"]))


def case_03_each_run_gets_its_cause_links_and_citation(expect):
    runs = [_run("own", "known", note="PB7", citation="§2023:1.1"), _run("held", "new", key="thing-refused", note=["PB9", "PB7"]),
            _run("rule", "known", note="PB7"), _run("entry", "new", key="thing-refused"), _run("none", "known", note="PB7"),
            _run("request", "not-claimed"), _run("test", "test-nonportable"), _run("ours", "our-error"), _run("later", "undecided")]
    verdicts, _ = _files(runs, [NEW])
    record = {"editions": {AT: {"failures": {"held": {"citation": "§2023:2.2"}, "own": {"citation": "§2023:2.2"}}}}}
    rows = {AT: {"R1": {"id": "SR-3.3-1", "section": "3.3", "kind": "SR", "ordinal": 1}}}
    judged, uncited = V.judgements(verdicts, record, {"thing-refused": "PB8500"}, {"rule": ("R0", "R1"), "request": ("R1",)}, rows)
    by = {j["test"]: j for j in judged}
    expect.equal("the cause of each category", {t: j["cause"] for t, j in by.items()},
                 {"own": "gnucobol-nonconformance", "held": "gnucobol-nonconformance", "rule": "gnucobol-nonconformance",
                  "entry": "gnucobol-nonconformance", "none": "gnucobol-nonconformance", "request": "gnucobol-edition-unclaimed",
                  "test": "non-portable-test", "ours": "wiseowl-expectation-defect"})
    expect.equal("the citation: stated, held, the test's rule, the new record's rule",
                 [by[t]["citation"] for t in ("own", "held", "rule", "entry")], ["§2023:1.1", "§2023:2.2", "§2023:3.3 SR1", "§2023:14.9.29.1"])
    expect.equal("the links: the notes and the key's record, in order", by["held"]["defects"], ["PB7", "PB9", "PB8500"])
    expect("a run nothing cites is named", len(uncited) == 1 and "none" in uncited[0], str(uncited))
    expect("a failure that is not the compiler's has no link", "defects" not in by["test"] and "citation" not in by["ours"])


def case_04_a_record_meets_the_registers_bar(expect):
    at = scratch_dir("upstream-verdicts-notes-")
    for n, (new, request) in enumerate((({**NEW}, False), ({**NEW, "class": "feature-missing"}, True),
                                        ({**NEW, "v33dev": "compiles", "in_v33dev": False, "class": "crash", "refuted_by": "read again"}, False),
                                        ({**NEW, "v33dev": "not tried", "title": 'THING "x": y'}, False)), FIRST):
        (at / f"PB{n}.md").write_text(V.record_text(f"PB{n}", new, {("2002", "t1"), (AT, "t2")}, f"from here, key k{n}", request, "2026-01-01"), encoding="utf-8", newline="\n")
    notes = V.work.load(at)
    expect.equal("four notes", len(notes), 4)
    for note in notes:
        expect.equal(f"{note['id']} meets the bar", V.gnucobol_register.record_problems(note), [])
    same, request, gone, untried = notes
    expect.equal("the versions of a defect that is still there", (same["upstream_in"], same["upstream_not_in"]), ([V.RELEASE, V.DEVELOPMENT], []))
    expect.equal("the editions: those of the runs that show it, the rule's and the one it is filed under", same["editions"], ["2002", "2014", "2023"])
    expect.equal("a request is one of the 2023 edition", (request["upstream_edition"], same["upstream_edition"]), ("2023", "2014"))
    expect.equal("one the development build does not show is fixed upstream", (gone["upstream_status"], gone["upstream_not_in"]),
                 ("fixed-upstream", [V.DEVELOPMENT]))
    expect.equal("one not tried there says nothing of it", (untried["upstream_in"], untried["upstream_not_in"]), ([V.RELEASE], []))
    expect.equal("the keys are read back", V.recorded_keys(notes), {f"k{FIRST + i}": f"PB{FIRST + i}" for i in range(4)})


def case_05_the_files_are_applied_once_and_a_second_time_change_nothing(expect):
    root = scratch_dir("upstream-verdicts-")
    suite, ours, notes, judge = root / "suite", root / "Work", root / "GnuCOBOL" / "records", root / "judge"
    held = suite / "measurements" / "gnucobol"
    for made in (held / AT, ours, notes, judge / "verdicts"):
        made.mkdir(parents=True)
    (held / "record.json").write_text(json.dumps({"version": "cobc (GnuCOBOL) 3.2.0", "complete": [], "owed": {AT: 3}}), encoding="utf-8", newline="\n")
    for test in ("a", "b", "c"):
        (held / AT / f"{test}.json").write_text(json.dumps({"verdict": "FAIL", "bucket": "compile: x", "cause": "unclassified"}), encoding="utf-8", newline="\n")
    (notes / f"PB{FIRST}.md").write_text(V.record_text(f"PB{FIRST}", NEW, {(AT, "z")}, "by hand", False, "2026-01-01"), encoding="utf-8", newline="\n")
    (ours / f"PB{FIRST + 5}.md").write_text("a note of our own", encoding="utf-8", newline="\n")
    (judge / "slice-01.json").write_text(json.dumps({"clusters": [{"tests": [{"edition": AT, "test": t} for t in "abc"]}]}), encoding="utf-8", newline="\n")
    runs = [_run("a", "new", key="thing-refused"), _run("b", "known", note=f"PB{FIRST}", citation="§2023:8.1"), _run("c", "undecided")]
    verdicts = judge / "verdicts" / "slice-01.json"
    verdicts.write_text(json.dumps({"slice": 1, "runs": runs, "new": [{**NEW, "edition": "2023", "class": "feature-missing"}]}), encoding="utf-8", newline="\n")

    def apply(*options):
        kept, said = (V.gnucobol_register.SUITE, V.work.WORK, V.work.GNUCOBOL_RECORDS, V.suite_rules), io.StringIO()
        V.gnucobol_register.SUITE, V.work.WORK, V.work.GNUCOBOL_RECORDS, V.suite_rules = suite, ours, notes, lambda: ({}, {AT: {}})
        try:
            with contextlib.redirect_stdout(said):
                return V.main([str(judge), *options]), said.getvalue()
        finally:
            V.gnucobol_register.SUITE, V.work.WORK, V.work.GNUCOBOL_RECORDS, V.suite_rules = kept

    before = {p: p.read_bytes() for p in root.rglob("*") if p.is_file()}
    code, said = apply("--dry-run")
    expect("a dry run says what it would do and writes nothing",
           code == 0 and "WOULD APPLY" in said and before == {p: p.read_bytes() for p in root.rglob("*") if p.is_file()}, said)
    code, said = apply()
    expect("the files are applied, and the undecided run is listed", code == 0 and "2 judged, 1 undecided; 1 new record(s), 2 meas" in said
           and "undecided: 2023 c" in said, said)
    a, b, c = (json.loads((held / AT / f"{t}.json").read_text(encoding="utf-8")) for t in "abc")
    expect.equal("the new record takes the number after the highest of both registers", a["defects"], [f"PB{FIRST + 6}"])
    [made] = [n for n in V.work.load(notes) if n["id"] == f"PB{FIRST + 6}"]
    expect("the register of each edition lists it", f"records/PB{FIRST + 6}.md" in (notes.parent / f"{AT}.md").read_text(encoding="utf-8"))
    expect.equal("an entry of the edition 2023 is a request, whatever its runs show beside it", made["upstream_edition"], "2023")
    expect.equal("the known defect is linked, the undecided run is as it was", (b["defects"], c["cause"]), ([f"PB{FIRST}"], "unclassified"))
    after = {p: p.read_bytes() for p in root.rglob("*") if p.is_file()}
    code, said = apply()
    expect("a second application changes nothing", code == 0 and "0 new record(s), 0 measurement(s) changed" in said
           and after == {p: p.read_bytes() for p in root.rglob("*") if p.is_file()}, said)
    runs[1]["note"] = "PB1"
    verdicts.write_text(json.dumps({"slice": 1, "runs": runs, "new": [NEW]}), encoding="utf-8", newline="\n")
    code, said = apply()
    expect("a note that is no record of the compiler refuses the whole set", code == 1 and "PB1 is no record of gnucobol" in said
           and "nothing written" in said, said)


def case_06_a_run_that_is_no_failure_any_more_is_left_out(expect):
    verdicts, _ = _files([_run("a", "new", key="thing-refused"), _run("b", "new", key="gone"), _run("c", "known", note="PB1"),
                          _run("d", "known", note="PB1")], [NEW, {**NEW, "key": "gone"}])
    record = {"editions": {AT: {"verdicts": {"a": "FAIL", "b": "NOT APPLICABLE", "c": "NOT APPLICABLE", "d": "PASS"},
                                "failures": {"a": {"bucket": "x", "cause": "unclassified"}}}}}
    kept, gone, left = V.standing(verdicts, record)
    body = kept["slice-01.json"]
    expect.equal("the failing run and its key stay", ([r["test"] for r in body["runs"]], [n["key"] for n in body["new"]]),
                 (["a"], ["thing-refused"]))
    expect.equal("the others are counted by their verdict, and the key nothing shows is named", (dict(gone), left),
                 ({"NOT APPLICABLE": 2, "PASS": 1}, ["gone"]))
    record["versions"] = {"3.3-dev r5751": {AT: {"verdicts": {"d": "FAIL"}, "failures": {"d": {"bucket": "y", "cause": "unclassified"}}}}}
    expect.equal("a failure of another version stands", [r["test"] for r in V.standing(verdicts, record)[0]["slice-01.json"]["runs"]], ["a", "d"])


def case_07_an_entry_no_run_shows_gets_its_record_too(expect):
    root = scratch_dir("upstream-verdicts-extra-")
    (root / "verdicts").mkdir()
    (root / "slice-01.json").write_text(json.dumps({"clusters": [{"tests": [{"edition": AT, "test": "a"}]}]}), encoding="utf-8", newline="\n")
    (root / "verdicts" / "slice-01.json").write_text(json.dumps({"runs": [_run("a", "known", note="PB1")], "new": []}), encoding="utf-8", newline="\n")
    only = {**NEW, "key": "dev-only", "v320": "prints 1, as expected", "v33dev": "Different: prints 5", "in_v33dev": "different"}
    fixed = {**NEW, "key": "mended", "v33dev": "right", "in_v33dev": "fixed"}
    (root / V.EXTRA).write_text(json.dumps([only, fixed]), encoding="utf-8", newline="\n")
    verdicts, slices = V.read(root)
    expect.equal("an entry of the extra file needs no run", V.problems_of(verdicts, slices, quotes=False), [])
    expect("but it needs its fields", "no program" in str(V.problems_of({V.EXTRA: {"new": [{**only, "program": ""}]}}, {V.EXTRA: set()}, quotes=False)))
    record = {"editions": {AT: {"verdicts": {"a": "PASS"}, "failures": {}}}}
    kept, _, left = V.standing(verdicts, record)
    expect.equal("it stays when no run fails", ([n["key"] for n in kept[V.EXTRA]["new"]], left), (["dev-only", "mended"], []))
    notes = scratch_dir("upstream-verdicts-extra-notes-")
    for n, new in enumerate((only, fixed), FIRST):
        (notes / f"PB{n}.md").write_text(V.record_text(f"PB{n}", new, set(), f"x, key {new['key']}", False, "2026-01-01"), encoding="utf-8", newline="\n")
    dev, mended = V.work.load(notes)
    expect.equal("both records meet the bar", [V.gnucobol_register.record_problems(n) for n in (dev, mended)], [[], []])
    expect.equal("a defect of the development build alone", (dev["upstream_version"], dev["upstream_in"], dev["upstream_not_in"]),
                 (V.DEVELOPMENT, [V.DEVELOPMENT], [V.RELEASE]))
    expect.equal("and one it mended", (mended["upstream_in"], mended["upstream_not_in"]), ([V.RELEASE], [V.DEVELOPMENT]))


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
