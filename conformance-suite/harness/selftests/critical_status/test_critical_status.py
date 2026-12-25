#!/usr/bin/env python3
"""Whether a portable test goes on past a critical I-O status, read from the run's trace (DESIGN-conformance-suite.md section 3.3,
kb/Work PB6883): what the implementor leaves open after a critical status (§1985:IX.1.3.4, §1985:C.2 item 43; §2002:9.1.12,
§2014:9.1.12, §2023:9.1.13.1) is what a portable test must not pin; the record and the refusal that keeps such a test out."""
import json
import sys
from pathlib import Path

import selftest_cases
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

T = selftest_cases.subject(__file__)   # conformance-suite/harness/critical_status.py

F = "run/f.dat"
G = "run/g.dat"


def _trace(*lines):
    return T.parse("\n".join("\t".join(str(p) for p in line) for line in lines) + "\n")


def _status(told, critical, depth=0, file=F):
    return ("status", file, told, 1 if critical else 0, depth)


def _use(depth=0, file=F):
    """The file's USE procedure, selected at `depth` by the I-O hook's status and started at depth + 1."""
    return ("enter", depth + 1, file)


def _verdict(*lines):
    flat = []
    for line in lines:
        flat.extend(line if isinstance(line[0], tuple) else [line])
    return T.verdict_of(_trace(*flat))[0]


def case_01_a_run_unit_that_goes_on_past_a_critical_status_continues(expect):
    expect.equal("a status shown and the run goes on to its end (the program DISPLAYs the status, then ends)",
                 _verdict(_status("46", True), ("end", 0)), T.CONTINUES)
    expect.equal("a status only counted by a USE procedure that returns (PB6883 item 1: the READ after AT END)",
                 _verdict(_status("10", False), _use(), ("leave", 0), _status("46", True), _use(), ("leave", 0), _status("00", False), ("end", 0)), T.CONTINUES)
    expect.equal("a USE procedure left by EXIT PROGRAM, and the run goes on (item 2): the leave arrives, then the caller's statements",
                 _verdict(_status("46", True), _use(), ("leave", 0), ("end", 0)), T.CONTINUES)
    expect.equal("another input-output statement outside a USE procedure after the status",
                 _verdict(_status("35", True), _status("00", False), ("stop", 0), ("end", 0)), T.CONTINUES)
    expect.equal("the program displays something and STOP RUN follows, outside any USE procedure",
                 _verdict(_status("42", True), ("display",), ("stop", 0), ("end", 0)), T.CONTINUES)
    expect.equal("a 9x the runtime calls critical is critical too",
                 _verdict(_status("92", True), ("end", 0)), T.CONTINUES)
    expect.equal("the run unit ends abnormally inside the USE procedure that was running (no STOP RUN begins there)",
                 _verdict(_status("46", True), _use(), ("end", 1)), T.CONTINUES)
    why = T.classify(_trace(_status("46", True), _use(), ("leave", 0), ("end", 0)))[1]
    expect("the reason names the status, the file and what followed", "46 on f.dat" in why and "USE procedure returns" in why, why)


def case_02_a_use_procedure_that_ends_the_run_unit_leaves_nothing_to_the_implementor(expect):
    expect.equal("USE procedure, then STOP RUN inside it",
                 _verdict(_status("46", True), _use(), ("stop", 1), ("leave", 0), ("end", 0)), T.USE_ENDS_RUN)
    expect.equal("chained USE procedures, the second raised by a critical status inside the first, ending in STOP RUN",
                 _verdict(_status("46", True), _use(), _status("42", True, 1, G), _use(1, G), ("stop", 2), ("leave", 1), ("leave", 0), ("end", 0)), T.USE_ENDS_RUN)
    expect.equal("the first USE procedure does its own input-output (a CLOSE, status 00) before STOP RUN",
                 _verdict(_status("46", True), _use(), _status("00", False, 1, G), ("stop", 1), ("leave", 0), ("end", 0)), T.USE_ENDS_RUN)
    expect.equal("a non-critical status's USE procedure that returns, then a critical status whose USE procedure ends the run",
                 _verdict(_status("10", False), _use(), ("leave", 0), _status("46", True), _use(), ("stop", 1), ("end", 0)), T.USE_ENDS_RUN)


def case_03_a_run_with_no_critical_status_pins_nothing(expect):
    expect.equal("successful statements, an AT END and an INVALID KEY (1x, 2x: not critical)",
                 _verdict(_status("00", False), _status("10", False), _status("23", False), _status("21", False), ("stop", 0), ("end", 0)), T.NONE)
    expect.equal("no statement at all", _verdict(("end", 0)), T.NONE)
    expect.equal("a USE procedure for a status that is not critical returns", _verdict(_status("10", False), _use(), ("leave", 0), ("end", 0)), T.NONE)


def case_03b_the_status_of_an_operands_exception_condition_opens_no_obligation(expect):
    """'9B' (D-IO-EVALUATED-CONDITION): the operand's condition ends the statement, and its rules, not an implementor's action
    after an I-O status, say what the run unit does next."""
    ec = ("enter", 1, "-")
    expect.equal("an EC declarative that returns, and the run unit ends abnormally (§2023:14.6.13.1: the condition's rule)",
                 _verdict(_status("9B", True), ec, ("leave", 0), ("end", 0), _status("00", False)), T.NONE)
    expect.equal("a critical status before it is still judged",
                 _verdict(_status("46", True), _status("9B", True), ("end", 0)), T.CONTINUES)
    expect.equal("a critical status of a later statement is still judged",
                 _verdict(_status("9B", True), ec, ("resume", 1), ("leave", 0), _status("35", True), ("end", 0)), T.CONTINUES)


def case_04_a_resume_is_a_transfer_the_standard_defines(expect):
    expect.equal("RESUME in the USE procedure (§2023:14.9.33.4 GR2): the run goes on by a rule of the standard, not the implementor",
                 _verdict(_status("46", True), _use(), ("resume", 1), ("leave", 0), _status("00", False), ("end", 0)), T.RESUME)
    expect.equal("a status after the RESUME is judged afresh",
                 _verdict(_status("46", True), _use(), ("resume", 1), ("leave", 0), _status("35", True), ("end", 0)), T.CONTINUES)


def case_05_a_run_that_never_ends_has_no_verdict(expect):
    expect.equal("no run-unit end in the trace", _verdict(_status("00", False)), T.UNRUN)
    expect.equal("a USE procedure that ends the run unit needs no run-unit end in the trace", _verdict(_status("46", True), _use(), ("stop", 1)), T.USE_ENDS_RUN)
    expect.equal("a critical status whose USE procedure runs, the trace cut off", _verdict(_status("46", True), _use()), T.UNRUN)


def case_06_only_a_use_procedure_that_applies_to_the_status_takes_it(expect):
    """kb/Work PB6883 review R1-1: the depth a critical status arose at, and the procedure it invoked, decide; not depth 0 and not
    any declarative that happens to run later."""
    expect.equal("(a) p2.cob at 85: inside FA's USE procedure a CLOSE of FB (not open) is 42 with no USE procedure for FB; the "
                 "procedure DISPLAYs and STOPs RUN at the depth the 42 arose at",
                 _verdict(_status("10", False), _use(), _status("42", True, 1, G), ("display",), ("stop", 1), ("leave", 0), ("end", 0)), T.CONTINUES)
    expect.equal("(b) p1.cob at 2023: an OPEN's 35 with no USE procedure; the program goes on, and a later EC-SIZE declarative RESUMEs",
                 _verdict(_status("35", True), ("enter", 1, "-"), ("resume", 1), ("leave", 0), ("stop", 0), ("end", 0)), T.CONTINUES)
    why = T.classify(_trace(_status("35", True), ("enter", 1, "-"), ("resume", 1), ("leave", 0), ("stop", 0), ("end", 0)))[1]
    expect("(b) says no USE procedure applies", "35 on f.dat" in why and "no USE procedure that applies to it is executed" in why, why)
    expect.equal("another file's USE procedure selected after the status is not its own",
                 _verdict(_status("46", True), _use(0, G), ("stop", 1), ("end", 0)), T.CONTINUES)
    expect.equal("the selected USE procedure is not executed (GR2: it is already active), and the run goes on",
                 _verdict(_status("46", True), _status("00", False), ("end", 0)), T.CONTINUES)
    expect.equal("m10.cob at 2023 (review R2-1): inside FA's USE procedure a READ of FA is 46; FA's procedure is selected but already "
                 "active (§2023:14.9.49.4 GR2), so it is not entered; an EC-SIZE declarative then starts at depth 2 and STOPs RUN",
                 _verdict(_status("10", False), _use(), _status("46", True, 1), ("enter", 2, "-"), ("stop", 2), ("end", 0)), T.CONTINUES)
    expect.equal("the same, had the EC-SIZE declarative named some other file's status: still not the 46's own procedure",
                 _verdict(_status("46", True, 1), ("enter", 2, G), ("stop", 2), ("end", 0)), T.CONTINUES)
    expect.equal("a nested critical status whose USE procedure returns, after which the outer procedure STOPs RUN: what follows the "
                 "return of an applicable USE procedure is the implementor's (§1985:C.2 item 43)",
                 _verdict(_status("46", True), _use(), _status("42", True, 1, G), _use(1, G), ("leave", 1), ("stop", 1), ("leave", 0), ("end", 0)), T.CONTINUES)
    expect.equal("a RESUME in a declarative nested inside the USE procedure does not take the outer status; the procedure then returns",
                 _verdict(_status("46", True), _use(), ("enter", 2, "-"), ("resume", 2), ("leave", 1), ("leave", 0), ("end", 0)), T.CONTINUES)
    expect.equal("a RESUME takes the nested status; the outer USE procedure then STOPs RUN",
                 _verdict(_status("46", True), _use(), _status("42", True, 1, G), _use(1, G), ("resume", 2), ("leave", 1), ("stop", 1), ("end", 0)), T.USE_ENDS_RUN)


def case_06b_a_stop_run_that_comes_next_shows_nothing_of_the_implementors_action(expect):
    expect.equal("the statement after the unsuccessful OPEN is STOP RUN, and no USE procedure applies",
                 _verdict(("display",), _status("35", True), ("stop", 0), ("end", 0)), T.STOP_NEXT)
    expect.equal("the same inside a USE procedure that took the status before it",
                 _verdict(_status("46", True), _use(), ("display",), _status("42", True, 1, G), ("stop", 1), ("end", 0)), T.STOP_NEXT)
    expect.equal("another status between them", _verdict(_status("35", True), _status("42", True), ("stop", 0), ("end", 0)), T.CONTINUES)
    expect.equal("an earlier critical status the run went on past",
                 _verdict(_status("35", True), ("display",), _status("42", True), ("stop", 0), ("end", 0)), T.CONTINUES)
    expect.equal("a USE procedure that applies returns, and STOP RUN follows",
                 _verdict(_status("35", True), _use(), ("leave", 0), ("stop", 0), ("end", 0)), T.CONTINUES)
    expect.equal("the run unit ends with no STOP RUN", _verdict(_status("35", True), ("end", 0)), T.CONTINUES)
    expect.equal("a STOP RUN after a status that is not critical", _verdict(_status("35", True), _use(), ("leave", 0), _status("00", False), ("stop", 0)), T.CONTINUES)
    expect("the verdict names a reading of its own", T.reading(T.STOP_NEXT) != T.reading() == T.reading(T.USE_ENDS_RUN))


class _Case:
    termination = output_file = None

    def __init__(self, test_id, accept=("85",), words=("SELECT",), in_suite=True, files=(), stdin=None):
        self.test_id, self.accept, self.words, self.in_suite = test_id, list(accept), frozenset(words), in_suite
        self.path, self.files, self.stdin = Path("cases/c") / f"{test_id}.cob", tuple(files), stdin


def _tree(root, cases, entries, reading=None):
    """The sources of `cases` as first written, and the 85 status reads of `entries`, one file per test, each made by
    `reading` (the current reading when None)."""
    for c in cases:
        (root / c.path).parent.mkdir(parents=True, exist_ok=True)
        (root / c.path).write_text(f"       PROGRAM-ID. {c.test_id}.\n", encoding="utf-8", newline="\n")
    T.config.write_sidecars(T.path_of(root, "85"), {t: T.entry_of(e["inputs"], reading or T.reading(e["verdict"]), e["verdict"], e["why"])
                                                    for t, e in entries.items()})


def _entry(root, case, verdict, why=""):
    return {"inputs": T.case_inputs(root, case), "verdict": verdict, "why": why}


def case_07_the_record_keeps_a_test_that_goes_on_out_of_the_portable_suite(expect):
    root = scratch_dir("status-reads-record")
    ok, bad, blind = _Case("ok"), _Case("bad"), _Case("nofile", words=("DISPLAY",))
    unverified, later = _Case("unverified", in_suite=False), _Case("later", accept=("2002",))
    cases = [ok, bad, blind, unverified, later]
    _tree(root, cases, {})
    entries = {"ok": _entry(root, ok, T.USE_ENDS_RUN), "bad": _entry(root, bad, T.CONTINUES, "46 on f.dat, then STOP RUN outside any USE procedure")}
    _tree(root, cases, entries)
    expect.equal("the population is the portable tests of the edition that declare a file",
                 [c.test_id for c in T.population(cases, "85")], ["bad", "ok"])
    expect.equal("each test's reading is one file: its inputs, the reading that made it, its verdict and why",
                 json.loads((T.path_of(root, "85") / "bad.json").read_text(encoding="utf-8")),
                 {"inputs": entries["bad"]["inputs"], "reading": T.reading(), "verdict": T.CONTINUES,
                  "why": "46 on f.dat, then STOP RUN outside any USE procedure"})
    found = T.check_tree(root, cases, ["85"])
    expect.equal("one refusal: the test that goes on, at its own path", [p for p, _ in found], ["cases/c/bad.cob"])
    expect("the refusal names the status, the rule of each edition and the way out",
           all(w in found[0][1] for w in ("46 on f.dat", "§1985:IX.1.3.4", "§2002:9.1.12", "§2023:9.1.13.1", "portable: unverified")), found[0][1])
    stops = {"ok": entries["ok"], "bad": _entry(root, bad, T.STOP_NEXT)}
    _tree(root, cases, stops)
    expect.equal("a STOP RUN that comes next keeps a test portable", T.check_tree(root, cases, ["85"]), [])
    for name, value in (("termination", "error"), ("output_file", ("P", "p.out"))):
        setattr(bad, name, value)
        found = T.check_tree(root, cases, ["85"])
        expect(f"but not one that expects its {name}", len(found) == 1 and "the implementor's action may change" in found[0][1], found)
        delattr(bad, name)
    _tree(root, cases, stops, reading=T.reading())
    expect("an entry that names the classifier alone did not give that verdict", "another reading" in str(T.check_tree(root, cases, ["85"])))
    _tree(root, cases, {"ok": entries["ok"]})
    found = T.check_tree(root, cases, ["85"])
    expect("a portable test with no entry is refused, so a new test must be read", [p for p, _ in found] == ["cases/c/bad.cob"]
           and "no current status reading" in found[0][1], found)
    (root / ok.path).write_text("       PROGRAM-ID. changed.\n", encoding="utf-8", newline="\n")
    found = T.check_tree(root, cases, ["85"])
    expect("a changed source makes its entry stale", sorted(p for p, _ in found) == ["cases/c/bad.cob", "cases/c/ok.cob"], found)
    _tree(root, cases, {})   # the sources as first written
    _tree(root, cases, {"ok": _entry(root, ok, T.NONE), "bad": _entry(root, bad, T.NONE), "gone": _entry(root, ok, T.NONE),
                        "unverified": _entry(root, unverified, T.NONE)})
    found = T.check_tree(root, cases, ["85"])
    expect("an entry for a test that is withdrawn (not portable) or does not exist is refused", sorted(m.split(":")[0] for _, m in found) == ["85 gone", "85 unverified"], found)
    _tree(root, cases, {"ok": _entry(root, ok, T.UNRUN, "the hang guard"), "bad": _entry(root, bad, T.NONE)})
    found = T.check_tree(root, cases, ["85"])
    expect("a run with no verdict is refused", len(found) == 1 and "no verdict" in found[0][1], found)
    _tree(root, cases, {"ok": _entry(root, ok, T.NONE), "bad": _entry(root, bad, T.NONE)}, reading="000000000000")
    found = T.check_tree(root, cases, ["85"])
    expect("a record made by another reading is refused whole", len(found) == 1 and "another reading" in found[0][1], found)
    _tree(root, cases, {"ok": _entry(root, ok, T.NONE)})
    T.config.write_sidecars(T.path_of(root, "85"), {
        "ok": T.entry_of(_entry(root, ok, T.NONE)["inputs"], T.reading(), T.NONE),
        "bad": T.entry_of(_entry(root, bad, T.NONE)["inputs"], "000000000000", T.NONE)})
    found = T.check_tree(root, cases, ["85"])
    expect("one entry made by another reading, beside current ones, is refused by its test", len(found) == 1
           and found[0][0] == "wiseowl/status-reads/85" and "another reading" in found[0][1] and "(bad)" in found[0][1], found)
    (T.path_of(root, "85") / "bad.json").write_text('{"verdict": "none"}\n', encoding="utf-8", newline="\n")
    found = T.check_tree(root, cases, ["85"])
    expect("a malformed entry is refused at its file", ("wiseowl/status-reads/85/bad.json",
           "an entry is {inputs, reading, verdict[, why]}, each a text") in found, found)
    (T.path_of(root, "85") / "bad.json").unlink()
    (root / "wiseowl/status-reads/2002.json").write_text('{"tests": {}}\n', encoding="utf-8", newline="\n")
    found = T.check_tree(root, cases, ["85"])
    expect("a record of one file per edition is refused", [p for p, _ in found if p.endswith(".json")]
           == ["wiseowl/status-reads/2002.json"], found)
    (root / "wiseowl/status-reads/2002.json").unlink()
    expect("an edition with no record is refused at its first test", len(T.check_tree(root, cases, ["2002"])) == 1)


def case_08_a_declared_file_and_the_standard_input_are_inputs_of_the_reading(expect):
    root = scratch_dir("status-reads-inputs")
    case = _Case("with", files=("data.dat",), stdin="in.txt")
    (root / "cases/c").mkdir(parents=True)
    (root / case.path).write_text("source\n", encoding="utf-8", newline="\n")
    (root / "cases/c/data.dat").write_text("one\n", encoding="utf-8", newline="\n")
    (root / "cases/c/in.txt").write_text("in\n", encoding="utf-8", newline="\n")
    first = T.case_inputs(root, case)
    (root / "cases/c/data.dat").write_text("two\n", encoding="utf-8", newline="\n")
    expect("a declared file's content changes the digest", T.case_inputs(root, case) != first)
    (root / "cases/c/data.dat").write_text("one\n", encoding="utf-8", newline="\n")
    (root / "cases/c/in.txt").write_text("other\n", encoding="utf-8", newline="\n")
    expect("so does the standard input", T.case_inputs(root, case) != first)


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
