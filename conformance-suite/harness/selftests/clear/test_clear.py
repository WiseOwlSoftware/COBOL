#!/usr/bin/env python3
"""The clearing tool on planted case folders (DESIGN-conformance-suite.md section 8, Stage 2; kb/Work PB6562): which tests
are candidates at an edition, the second compiler's record that holds a test back, the mark's removal, the restore of each test the check refuses (its own, or through a library text), the
loud failure on a refusal it cannot place, and the report files."""
import sys
from pathlib import Path
from types import SimpleNamespace

import selftest_cases
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

T = selftest_cases.subject(__file__)   # conformance-suite/harness/clear.py

HEAD = "*>--- conformance-case\n*> id: {id}\n*> rules: [SR-1.1-1]\n*> accept: {accept}\n*> portable: unverified\n*>---\n"
FIXED_HEAD = HEAD.replace("*>", "      *>")


def _suite(files):
    root = scratch_dir("clear-")
    for rel, text in files.items():
        p = root / rel
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_text(text, encoding="utf-8", newline="")
    return root


def _case(id, accept, portable=False, tree="cases", folder="F"):
    return SimpleNamespace(test_id=id, accept=tuple(accept), portable=portable, tree=tree, folder=folder,
                           path=f"{tree}/{folder}/{id}.cob")


def case_00_the_candidates_are_the_marked_tests_accepted_at_the_edition(expect):
    cases = [_case("a", ["85", "2002"]), _case("b", ["85"]), _case("c", ["2002"]), _case("d", ["85"], portable=True),
             _case("e", ["85", "2002", "2014", "2023"]), _case("f", ["2002", "2014", "2023"]),
             _case("g", ["2002"], tree="wiseowl"), _case("h", ["2002"], folder="_unassigned"), _case("i", ["2002"], folder="G")]
    expect.equal("at 85: a marked test of cases/ accepted at 85 (the Case's editions, as generate.py expands the header)",
                 [c.test_id for c in T.candidates(cases, "85")], ["a", "b", "e"])
    expect.equal("at 2002 the same rule: a wiseowl/ test, an unassigned test and a portable test are no candidates",
                 [c.test_id for c in T.candidates(cases, "2002")], ["a", "c", "e", "f", "i"])
    expect.equal("named folders narrow the candidates", [c.test_id for c in T.candidates(cases, "2002", ["G"])], ["i"])
    expect.equal("the mark's removal takes its one line and nothing else",
                 T.strip_mark(HEAD.format(id="a", accept="[85]") + "body\n"),
                 HEAD.format(id="a", accept="[85]").replace("*> portable: unverified\n", "") + "body\n")


def case_00b_a_second_compilers_record_holds_back_what_it_does_not_carry(expect):
    def body(verdicts, failures, complete=True):
        return {"verdicts": verdicts, "failures": failures, **({"complete": True} if complete else {})}
    nc = {"bucket": "compile: x", "cause": "gnucobol-nonconformance", "citation": "§2002:8.1 SR1"}
    measured = {
        "gnucobol": ({"version": "3.2.0", "editions": {
            "85": body({"both": "PASS"}, {}),
            "2002": body({"pass": "PASS", "na": "NOT APPLICABLE", "nc": "FAIL", "nv": "NO VERDICT", "un": "FAIL",
                          "np": "FAIL", "xd": "FAIL", "both": "FAIL"},
                         {"nc": nc, "nv": dict(nc, bucket="abend: the compiler crashed"),
                          "un": {"bucket": "output: F", "cause": "unclassified"},
                          "np": {"bucket": "output: F", "cause": "non-portable-test"},
                          "xd": {"bucket": "output: F", "cause": "wiseowl-expectation-defect"},
                          "both": {"bucket": "output: F", "cause": "unclassified"}})}}, []),
        "wiseowl": ({"editions": {"2002": body({"pass": "FAIL"}, {"pass": {"bucket": "output-differs: F",
                                                                           "cause": "unclassified"}}, False)}}, []),
    }
    ids = ["pass", "na", "nc", "nv", "un", "np", "xd", "missing", "outside", "both"]
    cases = [_case(i, ["2002"]) for i in ids[:-1]] + [_case("both", ["85", "2002"])]
    populations = {"85": {"both"}, "2002": set(ids) - {"outside"}}
    held = T.held_back(cases, measured, populations)
    expect.equal("a PASS, NOT APPLICABLE or an adjudicated nonconformance (FAIL or NO VERDICT) carries the test; "
                 "unclassified, non-portable, an expectation defect and a missing verdict of the population hold it "
                 "back; a test outside the population owes no verdict; WiseOwl's own record is no second compiler",
                 sorted(Path(p).stem for p in held), ["both", "missing", "np", "un", "xd"])
    expect.equal("a test accepted at two editions is held by the edition whose record does not carry it, with the reason",
                 held["cases/F/both.cob"], "gnucobol at 2002: FAIL recorded `unclassified`")


def case_00c_a_listing_names_existing_tests_alone(expect):
    root = _suite({"cases/F/a.cob": HEAD.format(id="a", accept="[85]"), "list.txt": "cases/F/a.cob\n\n",
                   "wrong.txt": "cases/F/a.cob\ncases/F/none.cob\n"})
    expect.equal("a line is a path, an empty line is nothing",
                 T.listed_files(root / "list.txt", root), {(root / "cases/F/a.cob").resolve()})
    try:
        T.listed_files(root / "wrong.txt", root)
        expect("a name with no file is an error, not a shorter list", False)
    except FileNotFoundError as e:
        expect("a name with no file is an error naming it", "none.cob" in str(e))


def case_01_a_refused_test_is_restored_and_the_others_stay_cleared(expect):
    root = _suite({
        "cases/F/ok.cob": HEAD.format(id="ok", accept="[85]") + "ok\n",
        "cases/F/bad.cob": HEAD.format(id="bad", accept="[85]") + "bad\n",
    })
    files = sorted((root / "cases/F").glob("*.cob"))
    bad = root / "cases/F/bad.cob"
    before = bad.read_bytes()

    def check():
        return ("REFUSED conformance-suite/cases/F/bad.cob:9: portability lint: DISPLAY N: a data item of class numeric"
                if "portable: unverified" not in bad.read_text(encoding="utf-8") else "=== GREEN ===")

    cleared, reasons = T.clear(files, root, check)
    expect.equal("the refused test is restored byte for byte", bad.read_bytes(), before)
    expect.equal("the clean test is cleared and has lost its mark",
                 ["ok.cob", "portable: unverified" in (root / "cases/F/ok.cob").read_text(encoding="utf-8")],
                 [cleared[0].name, False])
    expect.equal("the lint's own reason is kept for the refused test", list(reasons.values()),
                 ["portability lint: DISPLAY N: a data item of class numeric"])


def case_02_a_refusal_in_a_library_text_restores_the_tests_that_name_it(expect):
    root = _suite({
        "cases/F/uses.cob": HEAD.format(id="uses", accept="[85]") + "COPY LIB1.\n",
        "cases/F/other.cob": HEAD.format(id="other", accept="[85]") + "nothing\n",
        "cases/F/LIB1.cpy": "01 X PIC 9.\n",
    })
    files = sorted((root / "cases/F").glob("*.cob"))
    uses = root / "cases/F/uses.cob"

    def check():
        return ("REFUSED conformance-suite/cases/F/LIB1.cpy:1: portability lint: DISPLAY X: a data item of class numeric"
                if "portable: unverified" not in uses.read_text(encoding="utf-8") else "=== GREEN ===")

    cleared, reasons = T.clear(files, root, check)
    expect.equal("the test that copies the library text is restored, the other one stays cleared",
                 [[p.name for p in cleared], [p.name for p in reasons]], [["other.cob"], ["uses.cob"]])


def case_03_a_refusal_it_cannot_place_fails_loudly(expect):
    root = _suite({"cases/F/a.cob": HEAD.format(id="a", accept="[85]") + "a\n"})
    files = sorted((root / "cases/F").glob("*.cob"))
    try:
        T.clear(files, root, lambda: "REFUSED conformance-suite/cases/G/zzz.cob:3: anything")
        expect("a refusal naming no cleared test is an error", False)
    except RuntimeError as e:
        expect("a refusal naming no cleared test is an error that shows the generator's text", "zzz.cob" in str(e))
    try:
        T.clear(files, root, lambda: "  REFUSED measurements/gnucobol/2002/a.json:1: 2002 a: the failure is recorded")
        expect("a refusal outside cases/ (a record the run made stale) is an error", False)
    except RuntimeError as e:
        expect("a refusal outside cases/ is an error that names it, never a half-reported GREEN", "a.json" in str(e))


def case_03c_a_run_that_stops_leaves_the_tree_as_it_was_and_still_reports(expect):
    root = _suite({
        "cases/F/ok.cob": HEAD.format(id="ok", accept="[2002]") + "ok\n",
        "cases/F/bad.cob": HEAD.format(id="bad", accept="[2002]") + "bad\n",
        "wiseowl/diagnostics/ok.json": '["(9,1)"]\n',
        "wiseowl/status-reads/2002/old.json": "old\n",
    })
    files = sorted((root / "cases/F").glob("*.cob"))
    tree = lambda: {p.relative_to(root).as_posix(): p.read_bytes() for p in root.rglob("*") if p.is_file()}  # noqa: E731
    before = tree()
    rounds = iter([
        "  REFUSED cases/F/ok.cob:1: ok has no current status reading at 2002 (wiseowl/status-reads/2002/); run x",
        "  REFUSED cases/F/bad.cob:9: portability lint: DISPLAY N",
        "  REFUSED measurements/gnucobol/record.json:1: 2023: 13 failure(s) with no cause"])
    changed = []

    def measure(edition):
        (root / "wiseowl/status-reads/2002/ok.json").write_text("new\n", encoding="utf-8")
        (root / "wiseowl/status-reads/2002/old.json").write_text("changed\n", encoding="utf-8")

    def check():
        changed.append(sum(tree().get(path) != text for path, text in before.items()))
        return next(rounds)

    try:
        T.clear(files, root, check, measure)
        expect("a refusal of no test of the run stops it", False)
    except T.Stopped as e:
        expect.equal("the two tests, the moved sidecar and then the status reading were changed, the refused test was put back, "
                     "and at the end every file is as it was, the new reading gone",
                     [changed, tree() == before], [[3, 4, 3], True])
        T.write_report(root / "report", root, [], e.reasons)
        expect.equal("the report names no cleared test, the lint's reason for the test it refused, and the stopping refusal for "
                     "the other", [(root / "report/cleared.txt").read_text(encoding="utf-8"),
                                   (root / "report/refused.txt").read_text(encoding="utf-8").split("\n")],
                     ["", ["cases/F/bad.cob\tportability lint: DISPLAY N",
                           "cases/F/ok.cob\tthe run stopped on a refusal of no test it cleared: "
                           "measurements/gnucobol/record.json:1: 2023: 13 failure(s) with no cause"]])


def case_03a_a_second_compilers_verdict_another_test_owes_holds_nothing_back(expect):
    root = _suite({"cases/F/a.cob": HEAD.format(id="a", accept="[2002]")})
    owed = ("  REFUSED measurements/gnucobol/2002/new.json:1: 2002 new: no recorded verdict, and the 2002 record is "
            "complete: run the test\n")
    a = root / "cases/F/a.cob"
    cleared, reasons = T.clear([a], root, lambda: owed)
    expect.equal("a new test's missing verdict is no refusal of a cleared one", (cleared, reasons), ([a], {}))


def case_03b_an_owed_status_reading_is_recorded_inside_the_loop(expect):
    root = _suite({
        "cases/F/io.cob": HEAD.format(id="io", accept="[2002]") + "SELECT F\n",
        "cases/F/goes_on.cob": HEAD.format(id="goes_on", accept="[2002]") + "SELECT G\n",
    })
    files = sorted((root / "cases/F").glob("*.cob"))
    state = {"recorded": [], "reading": set()}
    goes_on = root / "cases/F/goes_on.cob"

    def measure(edition):
        state["recorded"].append(edition)
        state["reading"] = {p.stem for p in files if "portable: unverified" not in p.read_text(encoding="utf-8")}

    def check():
        cleared = {p.stem for p in files if "portable: unverified" not in p.read_text(encoding="utf-8")}
        lines = [f"  REFUSED cases/F/{t}.cob:1: {t} has no current status reading at 2002 (wiseowl/status-reads/2002/); run x"
                 for t in sorted(cleared - state["reading"])]
        lines += [f"  REFUSED wiseowl/status-reads/2002/{t}.json:1: 2002 {t}: an entry for a test that is not a portable test"
                  for t in sorted(state["reading"] - cleared)]
        if "goes_on" in cleared and "goes_on" in state["reading"]:
            lines.append("  REFUSED cases/F/goes_on.cob:1: portable test goes on past a critical I-O status at 2002: x")
        return "\n".join(lines) or "=== GREEN ==="

    cleared, reasons = T.clear(files, root, check, measure)
    expect.equal("the reading is recorded once the marks are off, again after a restore leaves an entry for an "
                 "unverified test, and the test whose reading refuses it is restored with that reason",
                 [state["recorded"], [p.name for p in cleared], list(reasons.values()),
                  "portable: unverified" in goes_on.read_text(encoding="utf-8")],
                 [["2002", "2002"], ["io.cob"], ["portable test goes on past a critical I-O status at 2002: x"], True])


def case_04_the_refusal_lines_of_the_generator_are_read_with_either_slash(expect):
    out = ("noise\nREFUSED conformance-suite\\cases\\F\\a.cob:12: first\n"
           "  REFUSED cases/F/LIB.cpy:3: second: with a colon\n")
    expect.equal("path, line and reason of each refusal", T.refusals(out),
                 [("cases/F/a.cob", 12, "first"), ("cases/F/LIB.cpy", 3, "second: with a colon")])


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
