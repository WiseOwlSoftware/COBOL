#!/usr/bin/env python3
"""The numeric-DISPLAY rewrite on planted programs (DESIGN-conformance-suite.md section 3.3, 8; kb/Work PB6562): a plain
item, a subscripted table item, a multi-line DISPLAY, a one-digit item, each refusal by its reason, the zero-suppression
comparison, and the verdict of a proven and of a differing run (the program runner is planted)."""
import sys

import selftest_cases
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

T = selftest_cases.subject(__file__)   # conformance-suite/harness/rewrite.py

HEAD = ("       IDENTIFICATION DIVISION.\n       PROGRAM-ID. P1.\n       DATA DIVISION.\n"
        "       WORKING-STORAGE SECTION.\n")


def _prog(data, proc):
    return HEAD + "".join(f"       {d}\n" for d in data) + "       PROCEDURE DIVISION.\n" + "".join(
        f"           {p}\n" for p in proc)


def _skipped(text):
    try:
        T.rewrite(text)
    except T.Skip as s:
        return str(s)
    return None


def case_00_a_plain_item_goes_through_an_edited_item(expect):
    got = T.rewrite(_prog(["01  CNT PIC 9(3) VALUE 7."], ['DISPLAY "N=" CNT.', "STOP RUN."]))
    expect.equal("the edited item ends WORKING-STORAGE, the MOVE precedes the DISPLAY, the operand is the edited item",
                 got, _prog(["01  CNT PIC 9(3) VALUE 7.", "01  CNT-E PIC ZZ9."],
                            ["MOVE CNT TO CNT-E", 'DISPLAY "N=" CNT-E.', "STOP RUN."]))


def case_01_a_subscripted_table_item_has_an_edited_item_per_reference(expect):
    got = T.rewrite(_prog(["01  T.", "    05 CNT PIC 99 OCCURS 3."], ["DISPLAY CNT (1) CNT (2)."]))
    expect("each distinct subscripted reference is moved to its own edited item", all(s in got for s in (
        "MOVE CNT (1) TO CNT-E1", "MOVE CNT (2) TO CNT-E2", "DISPLAY CNT-E1 CNT-E2.", "01  CNT-E1 PIC Z9.",
        "01  CNT-E2 PIC Z9.")), got)
    own = T.rewrite(_prog(["01  CNT PIC 99 OCCURS 3 TIMES."], ["DISPLAY CNT ( I )."]))
    expect("a table item with its own OCCURS, the subscript's spacing normalized", "MOVE CNT (I) TO CNT-E1" in own, own)


def case_02_a_multi_line_display_is_rewritten_across_its_lines(expect):
    got = T.rewrite(_prog(["01  A PIC 99.", "01  B PIC 999."], ['DISPLAY "A=" A', '        " B=" B', "MOVE 1 TO A."]))
    expect("both operands are moved before the statement and replaced on their own lines", all(s in got for s in (
        "MOVE A TO A-E", "MOVE B TO B-E", 'DISPLAY "A=" A-E', '" B=" B-E')) and "MOVE 1 TO A." in got, got)


def case_03_a_name_inside_a_subscript_or_reference_modification_stays(expect):
    got = T.rewrite(_prog(["01  N PIC 99.", "01  LINE-X PIC X(10).", "01  I PIC 99."],
                          ["DISPLAY N LINE-X (1:I)."]))
    expect("N is edited and the I of the reference modification is untouched",
           "DISPLAY N-E LINE-X (1:I)." in got and "I-E" not in got, got)


def case_04_a_one_digit_item_goes_through_a_one_character_alphanumeric_item(expect):
    got = T.rewrite(_prog(["01  D PIC 9."], ["DISPLAY D."]))
    expect("PIC 9 cannot be edited and stay one digit: its edited item is PIC X (the moved digit is the output)",
           "01  D-E PIC X." in got and "MOVE D TO D-E" in got, got)


def case_05_each_case_it_does_not_reach_is_skipped_with_its_reason(expect):
    expect.equal("a program of two units", _skipped(_prog(["01  A PIC 99."], ["DISPLAY A."]) + HEAD + (
        "       PROCEDURE DIVISION.\n")), "not a one-unit program")
    expect("a qualified name", "qualified" in (_skipped(_prog(["01  A PIC 99."], ["DISPLAY A OF G."])) or ""))
    expect("a reference modification of the numeric item",
           "reference modification" in (_skipped(_prog(["01  A PIC 99."], ["DISPLAY A (1:1)."])) or ""))
    expect.equal("no numeric operand", _skipped(_prog(["01  A PIC X."], ['DISPLAY "X".'])), "no numeric operand found")
    expect.equal("a signed item is not recognized, so there is no operand",
                 _skipped(_prog(["01  A PIC S99."], ["DISPLAY A."])), "no numeric operand found")
    expect("an edited name the program already uses", "already used" in (_skipped(_prog(
        ["01  A PIC 99.", "01  A-E PIC X."], ["DISPLAY A."])) or ""))
    expect("a line that would pass column 72", "column 72" in (_skipped(_prog(
        ["01  AB PIC 99."], ['DISPLAY "' + "X" * 46 + '" AB.'])) or ""))
    expect("a continuation line inside the DISPLAY", "continuation" in (_skipped(
        HEAD + "       01  A PIC 99.\n       PROCEDURE DIVISION.\n           DISPLAY A\n      -    \"X\".\n") or ""))
    expect.equal("a numeric item and no WORKING-STORAGE SECTION (a FILE SECTION record)", _skipped(
        "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. P1.\n       DATA DIVISION.\n       FILE SECTION.\n"
        "       01  A PIC 99.\n       PROCEDURE DIVISION.\n           DISPLAY A.\n"), "no WORKING-STORAGE SECTION")


def case_06_a_display_upon_is_left_as_it_is(expect):
    text = _prog(["01  A PIC 99.", "01  B PIC 99."], ["DISPLAY A UPON CONSOLE.", "DISPLAY B."])
    got = T.rewrite(text)
    expect("the UPON statement is unchanged, the other is rewritten", "DISPLAY A UPON CONSOLE." in got
           and "DISPLAY B-E." in got and "A-E" not in got, got)


def case_07_a_display_after_another_statement_on_its_line_moves_to_a_line_of_its_own(expect):
    got = T.rewrite(_prog(["01  K PIC 99."], ["COMPUTE K = 5. DISPLAY K.", "STOP RUN."]))
    expect("the MOVE comes after the COMPUTE and before the DISPLAY, both on lines of their own", all(s in got for s in (
        "COMPUTE K = 5.\n", "MOVE K TO K-E\n", "DISPLAY K-E.\n")) and got.index("COMPUTE") < got.index("MOVE K"), got)
    expect.equal("a DISPLAY in a literal or before the PROCEDURE DIVISION is not moved",
                 T.split_displays(["       01  A PIC X VALUE \"DISPLAY\".", "       PROCEDURE DIVISION.",
                                   "           MOVE \"X DISPLAY Y\" TO A."]),
                 ["       01  A PIC X VALUE \"DISPLAY\".", "       PROCEDURE DIVISION.",
                  "           MOVE \"X DISPLAY Y\" TO A."])


def case_08_the_output_may_change_only_by_zero_suppression(expect):
    expect("leading zeros of a run become spaces", T.zero_suppressed("N=007\nA 00", "N=  7\nA  0"))
    expect("an identical output is accepted", T.zero_suppressed("N=7", "N=7"))
    expect("a digit changed", not T.zero_suppressed("N=007", "N=  8"))
    expect("a zero inside the number is not suppressed", not T.zero_suppressed("N=070", "N= 7 "))
    expect("a different line count", not T.zero_suppressed("A\nB", "A"))
    expect("a space where a zero is not followed by a digit", not T.zero_suppressed("N=0 ", "N=  "))


def case_09_a_proven_rewrite_is_written_and_a_differing_one_is_not(expect):
    root = scratch_dir("rewrite-")
    case = root / "cases" / "t.cob"
    case.parent.mkdir(parents=True)
    src = "*> accept: [85]\n" + _prog(["01  CNT PIC 9(3) VALUE 7."], ["DISPLAY CNT."])
    case.write_text(src, encoding="utf-8", newline="")
    case.with_suffix(".out").write_text("007\n", encoding="utf-8", newline="")
    line, new, newout = T.verdict(case, root / "work", lambda program, std, beside: "  7\n" if std == "85" else None)
    expect.equal("a zero-suppressed output proves the rewrite", [line, newout], [f"OK   t.cob", "  7"])
    T.apply(case, new, newout)
    expect.equal("applied: the test and its expected output are the rewritten ones, the final newline kept",
                 [case.read_text(encoding="utf-8").count("CNT-E"), case.with_suffix(".out").read_text(encoding="utf-8")],
                 [3, "  7\n"])
    case.write_text(src, encoding="utf-8", newline="")
    case.with_suffix(".out").write_text("007\n", encoding="utf-8", newline="")
    line2, new2, _ = T.verdict(case, root / "work", lambda program, std, beside: "  9\n")
    expect("a different digit is DIFF and nothing is returned to write", line2.startswith("DIFF") and new2 is None, line2)
    line3, _, _ = T.verdict(case, root / "work", lambda program, std, beside: None)
    expect("a run with no output is FAIL", line3.startswith("FAIL"), line3)
    case.write_text("*> stdin: in.txt\n" + src, encoding="utf-8", newline="")
    line4, _, _ = T.verdict(case, root / "work", lambda program, std, beside: "x")
    expect("a test that declares stdin is skipped", line4.startswith("SKIP") and "stdin" in line4, line4)


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
