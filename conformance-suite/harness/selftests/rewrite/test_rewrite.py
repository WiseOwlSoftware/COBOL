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
    expect.equal("a program with no PROGRAM-ID paragraph", _skipped("       PROCEDURE DIVISION.\n"),
                 "no PROGRAM-ID paragraph")
    expect("a reference modification of the numeric item",
           "reference modification" in (_skipped(_prog(["01  A PIC 99."], ["DISPLAY A (1:1)."])) or ""))
    expect.equal("no numeric operand", _skipped(_prog(["01  A PIC X."], ['DISPLAY "X".'])), "no numeric operand found")
    expect.equal("a signed item is not recognized, so there is no operand",
                 _skipped(_prog(["01  A PIC S99."], ["DISPLAY A."])), "no numeric operand found")
    expect("an edited name the program already uses", "already used" in (_skipped(_prog(
        ["01  A PIC 99.", "01  A-E PIC X."], ["DISPLAY A."])) or ""))
    try:
        T.fit("       " + chr(34) + "X" * 80 + chr(34))
        unbreakable = None
    except T.Skip as e:
        unbreakable = str(e)
    expect.equal("a line with no space outside a literal cannot be broken", unbreakable,
                 "a line that cannot be broken before column 72")
    expect("a continuation line inside the DISPLAY", "continuation" in (_skipped(
        HEAD + "       01  A PIC 99.\n       PROCEDURE DIVISION.\n           DISPLAY A\n      -    \"X\".\n") or ""))


def case_06_a_display_upon_is_left_as_it_is(expect):
    text = _prog(["01  A PIC 99.", "01  B PIC 99."], ["DISPLAY A UPON CONSOLE.", "DISPLAY B."])
    got = T.rewrite(text)
    expect("the UPON statement is unchanged, the other is rewritten", "DISPLAY A UPON CONSOLE." in got
           and "DISPLAY B-E." in got and "A-E" not in got, got)


def case_07_a_display_after_another_statement_on_its_line_moves_to_a_line_of_its_own(expect):
    got = T.rewrite(_prog(["01  K PIC 99."], ["COMPUTE K = 5. DISPLAY K.", "STOP RUN."]))
    expect("the MOVE comes after the COMPUTE and before the DISPLAY, both on lines of their own", all(s in got for s in (
        "COMPUTE K = 5.\n", "MOVE K TO K-E\n", "DISPLAY K-E.\n")) and got.index("COMPUTE") < got.index("MOVE K"), got)
    text = ["       01  A PIC X VALUE \"DISPLAY\".", "       PROCEDURE DIVISION.", "           MOVE \"X DISPLAY Y\" TO A."]
    expect.equal("a DISPLAY in a literal or before the PROCEDURE DIVISION is not moved",
                 T.split_displays(text, T.Numerics(text, {}))[0], text)


def case_07b_only_a_display_the_rewrite_routes_is_moved(expect):
    # kb/Work PB6841 review R1-2: `DISPLAY "P1".    DISPLAY "P2".` witnesses a period and spaces ending one sentence
    # with the next on the same line (§2023:8.3.5 SR1); a DISPLAY the rewrite does not change keeps the test's layout
    text = _prog(["01  K PIC 99."], ['DISPLAY "P1".    DISPLAY "P2".', 'MOVE 1 TO K. DISPLAY "K=" K.', "STOP RUN."])
    got = T.rewrite(text)
    expect("the two literal DISPLAYs stay on their one line", '           DISPLAY "P1".    DISPLAY "P2".\n' in got, got)
    expect("the numeric one is moved, its MOVE between", "MOVE 1 TO K.\n" in got and "MOVE K TO K-E\n" in got
           and 'DISPLAY "K=" K-E.' in got and got.index("MOVE 1 TO K.") < got.index("MOVE K TO K-E"), got)
    spans = _prog(["01  K PIC 99."], ['MOVE 1 TO K. DISPLAY "K="', "    K.", "STOP RUN."])
    got = T.rewrite(spans)
    expect("a DISPLAY whose numeric operand is on the next line is moved", "MOVE K TO K-E\n" in got
           and 'MOVE 1 TO K.\n' in got and "    K-E." in got, got)


def case_07c_a_display_in_pseudo_text_is_neither_moved_nor_rewritten(expect):
    text = _prog(["01  K PIC 99."], ["REPLACE == XXQ == BY == DISPLAY ==.", 'XXQ "RP=OK".', "REPLACE OFF.",
                                     "REPLACE == YYQ == BY ==", "DISPLAY K ==.", "DISPLAY K."])
    got = T.rewrite(text)
    expect("the one-line REPLACE keeps its pseudo-text", "REPLACE == XXQ == BY == DISPLAY ==." in got, got)
    expect("a DISPLAY that begins a line inside pseudo-text is not rewritten", "           DISPLAY K ==." in got, got)
    expect("the DISPLAY after the pseudo-text is", "           DISPLAY K-E." in got, got)


def case_08_the_output_may_change_only_by_zero_suppression(expect):
    expect("leading zeros of a run become spaces", T.zero_suppressed("N=007\nA 00", "N=  7\nA  0"))
    expect("an identical output is accepted", T.zero_suppressed("N=7", "N=7"))
    expect("a blank inserted beside a blank that leads a digit (Z9.9 for 9V9)", T.zero_suppressed("C2 0.3 OK", "C2  0.3 OK"))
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
    def refused(program, std, beside):
        raise T.ProbeFailed("run_probe exit 2 left no standard output: run_probe: REFUSED: no compiler")
    line3, _, _ = T.verdict(case, root / "work", refused)
    expect.equal("a run that could not be made is FAIL and quotes run_probe's reason",
                 line3, "FAIL t.cob: run_probe exit 2 left no standard output: run_probe: REFUSED: no compiler")
    case.write_text("*> stdin: in.txt\n" + src, encoding="utf-8", newline="")
    line4, _, _ = T.verdict(case, root / "work", lambda program, std, beside: "x")
    expect("a test that declares stdin is skipped", line4.startswith("SKIP") and "stdin" in line4, line4)


def case_09b_a_refusing_run_probe_is_reported_by_its_own_reason(expect):
    root = scratch_dir("rewrite-probe-")
    refusing = root / "refusing_probe.py"
    refusing.write_text("import sys\nprint('run_probe: REFUSED: no compiler at x (build the checkout first)', file=sys.stderr)\n"
                        "sys.exit(2)\n", encoding="utf-8", newline="\n")
    program = root / "t.cob"
    program.write_text("x", encoding="utf-8", newline="")
    try:
        T.probe_runner(root / "work", refusing)(program, "85", [])
    except T.ProbeFailed as e:
        expect.equal("the refusal, its exit status and no claim about the program's output", str(e),
                     "run_probe exit 2 left no standard output: run_probe: REFUSED: no compiler at x (build the checkout first)")
    else:
        raise AssertionError("a refused run returned an output")
    quiet = root / "quiet_probe.py"
    quiet.write_text("import sys\nsys.exit(0)\n", encoding="utf-8", newline="\n")
    try:
        T.probe_runner(root / "work", quiet)(program, "85", [])
    except T.ProbeFailed as e:
        expect("a probe that prints nothing says so", str(e).endswith("it printed nothing"), str(e))
    else:
        raise AssertionError("a run with no stdout.txt returned an output")


def case_10_a_qualified_name_keeps_its_qualification_in_the_move(expect):
    got = T.rewrite(_prog(["01  G.", "    05 A PIC 99.", "01  H.", "    05 A PIC 99."], ["DISPLAY A OF G A IN H."]))
    expect("each qualified reference has its own edited item, the qualifiers kept in the MOVE", all(s in got for s in (
        "MOVE A OF G TO A-E1", "MOVE A IN H TO A-E2", "DISPLAY A-E1 A-E2.")), got)
    expect("a name declared twice with different digit counts is never guessed",
           "not one number" in (_skipped(_prog(["01  G.", "    05 A PIC 99.", "01  H.", "    05 A PIC 999."],
                                               ["DISPLAY A OF G."])) or ""))


def case_11_each_source_unit_gets_its_own_edited_items(expect):
    first = _prog(["01  A PIC 99."], ["DISPLAY A.", "END PROGRAM P1."])
    second = _prog(["01  B PIC 999."], ["DISPLAY B."]).replace("P1", "P2")
    got = T.rewrite(first + second)
    expect("the first unit edits A, the second B, each with its item in its own WORKING-STORAGE",
           got.index("A-E PIC Z9") < got.index("PROGRAM-ID. P2") < got.index("B-E PIC ZZ9"), got)


def case_12_a_communication_item_and_a_linage_counter_are_numeric(expect):
    got = T.rewrite(_prog(["01  F-REC PIC X.", "COMMUNICATION SECTION.", "CD  C FOR INPUT", "    MESSAGE COUNT IS MC",
                           "    STATUS KEY IS SK."], ["DISPLAY MC SK."]))
    expect("the MESSAGE COUNT item has 6 digits (§1985:XIV.2.2.4 GR 2), the STATUS KEY item is not numeric",
           "MOVE MC TO MC-E" in got and "01  MC-E PIC ZZZZZ9." in got and "SK-E" not in got, got)
    file_section = ("       IDENTIFICATION DIVISION.\n       PROGRAM-ID. P1.\n       DATA DIVISION.\n       FILE SECTION.\n"
                    "       FD  F1 LINAGE IS 10 LINES.\n       01  R1 PIC X.\n       WORKING-STORAGE SECTION.\n"
                    "       PROCEDURE DIVISION.\n           DISPLAY LINAGE-COUNTER IN F1.\n")
    lc = T.rewrite(file_section)
    expect("LINAGE-COUNTER has the digits of the LINAGE integer, here 2",
           "MOVE LINAGE-COUNTER IN F1 TO LINAGE-COUNTER-E1" in lc and "LINAGE-COUNTER-E1 PIC Z9." in lc, lc)


def case_13_a_line_past_column_72_is_broken_between_words(expect):
    got = T.rewrite(_prog(["01  AB PIC 99."], ['DISPLAY "' + "X" * 46 + '" AB.']))
    expect("every line ends by column 72 and the operand moved to a continuation line",
           all(len(x) <= 72 for x in got.split("\n")) and "AB-E." in got, got)


def case_14_a_program_without_working_storage_gets_one(expect):
    got = T.rewrite("       IDENTIFICATION DIVISION.\n       PROGRAM-ID. P1.\n       DATA DIVISION.\n       FILE SECTION.\n"
                    "       01  A PIC 99.\n       PROCEDURE DIVISION.\n           DISPLAY A.\n")
    expect("the section follows the FILE SECTION and holds the edited item",
           "       WORKING-STORAGE SECTION.\n       01  A-E PIC Z9.\n       PROCEDURE DIVISION." in got, got)
    local = T.rewrite("       IDENTIFICATION DIVISION.\n       PROGRAM-ID. P1.\n       DATA DIVISION.\n"
                      "       LOCAL-STORAGE SECTION.\n       01  A PIC 99.\n       PROCEDURE DIVISION.\n           DISPLAY A.\n")
    expect("WORKING-STORAGE precedes LOCAL-STORAGE", local.index("WORKING-STORAGE") < local.index("LOCAL-STORAGE"), local)


def case_15_a_separate_sign_and_a_decimal_point_are_kept_by_the_edited_picture(expect):
    lead = T.rewrite(_prog(["01  S PIC S9(4) SIGN LEADING SEPARATE."], ["DISPLAY S."]))
    expect("a leading separate sign: the fixed insertion `+` and every digit (the item's own characters)",
           "01  S-E PIC +9999." in lead, lead)
    trail = T.rewrite(_prog(["01  S PIC S99V9 SIGN IS TRAILING SEPARATE CHARACTER."], ["DISPLAY S."]))
    expect("a trailing separate sign and the decimal point", "01  S-E PIC 99.9+." in trail, trail)
    dec = T.rewrite(_prog(["01  D PIC 9(3)V99.", "01  E PIC 9V9."], ["DISPLAY D E."]))
    expect("an unsigned decimal item shows its point and suppresses the leading zeros of its integer part",
           "01  D-E PIC ZZ9.99." in dec and "01  E-E PIC Z9.9." in dec, dec)
    expect.equal("an embedded sign is the implementor's and no edited picture shows it",
                 _skipped(_prog(["01  A PIC S9(4)."], ["DISPLAY A."])), "no numeric operand found")


def case_16_an_item_with_blank_when_zero_is_numeric_edited_and_left_alone(expect):
    # §1985:VI.5.4.4 GR2: the item is numeric edited, so its DISPLAY is portable as written, and a MOVE of it to another
    # numeric-edited item is a move §1985:VI.6.19.4 GR3d forbids (kb/Work PB6841 review R1-1)
    for clause in ("BLANK WHEN ZERO", "BLANK ZERO"):
        for pic in ("9(3)", "9", "99V9"):
            expect.equal(f"PIC {pic} {clause} is not rewritten",
                         _skipped(_prog([f"01  W PIC {pic} {clause}."], ["DISPLAY W."])), "no numeric operand found")
    got = T.rewrite(_prog(["01  W PIC 9(3) BLANK WHEN ZERO.", "01  N PIC 99."], ["DISPLAY W N."]))
    expect("beside a plain numeric item only the plain item is routed", "DISPLAY W N-E." in got and "W-E" not in got, got)


def case_17_a_global_item_is_edited_in_the_contained_program(expect):
    outer = _prog(["01  G PIC 99 GLOBAL."], ["DISPLAY G."])
    inner = _prog(["01  Q PIC X."], ["DISPLAY G.", "END PROGRAM P2."]).replace("P1", "P2")
    got = T.rewrite(outer + inner + "       END PROGRAM P1.\n")
    expect("each unit gets its own edited item of G", got.count("01  G-E PIC Z9.") == 2, got)



def case_18_a_broken_line_keeps_its_text_out_of_the_sequence_and_indicator_areas(expect):
    long = '001200     DISPLAY "THE VALUE OF THE COUNTER ITEM IS NOW EXACTLY " CNT-E " UNITS"'
    got = T.fit(long)
    expect.equal("the rest starts past column 7, four further than the program text's own indent",
                 got, ['001200     DISPLAY "THE VALUE OF THE COUNTER ITEM IS NOW EXACTLY " CNT-E', '               " UNITS"'])
    debug = T.fit("000100D" + long[7:])
    expect.equal("a debugging line's rest is a debugging line", [x[6] for x in debug], ["D", "D"])


def case_19_a_global_item_is_seen_only_where_the_standard_says(expect):
    outer = _prog(["01  G PIC 99 GLOBAL."], ["DISPLAY G."])
    shadow = _prog(["01  G PIC XX VALUE \"12\"."], ["DISPLAY G.", "END PROGRAM P2."]).replace("P1", "P2")
    got = T.rewrite(outer + shadow + "       END PROGRAM P1.\n")
    expect("the contained program's own alphanumeric G hides the global one: one edited item, in P1 only",
           got.count("01  G-E PIC Z9.") == 1 and got.count("MOVE G TO G-E") == 1, got)
    sibling = _prog(["01  Q PIC X."], ["DISPLAY G.", "END PROGRAM P2."]).replace("P1", "P2")
    got = T.rewrite(outer + "       END PROGRAM P1.\n" + sibling)
    expect("a sibling program does not see P1's global G", got.count("01  G-E PIC Z9.") == 1, got)
    mixed = _prog(["01  G PIC 99 GLOBAL."], ["DISPLAY G."])
    middle = _prog(["01  G PIC XX GLOBAL."], ["DISPLAY G."]).replace("P1", "P2")
    inner = _prog(["01  Q PIC X."], ["DISPLAY G.", "END PROGRAM P3."]).replace("P1", "P3")
    expect.equal("the nearest container's global G of another form is not guessed at",
                 _skipped(mixed + middle + inner + "       END PROGRAM P2.\n       END PROGRAM P1.\n"),
                 "G at line 21 is not one number of known size")


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
