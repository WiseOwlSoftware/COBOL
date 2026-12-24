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
                 "no PROGRAM-ID, FUNCTION-ID, METHOD-ID or CLASS-ID paragraph")
    refmod = T.rewrite(_prog(["01  A PIC 99.", "01  B PIC 99."], ["DISPLAY A (1:1) B."]))
    expect("a reference-modified item of usage display is alphanumeric (§2023:8.4.3.3.4 GR2): left as written, the whole one edited",
           "DISPLAY A (1:1) B-E." in refmod and "A-E" not in refmod, refmod)
    expect.equal("no numeric operand", _skipped(_prog(["01  A PIC X."], ['DISPLAY "X".'])), "no numeric operand or computer-name found")
    expect.equal("a numeric-edited item is displayed as it is, so there is no operand",
                 _skipped(_prog(["01  A PIC 99.9."], ["DISPLAY A."])), "no numeric operand or computer-name found")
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
    line, new, outs = T.verdict(case, root / "work", lambda program, std, beside, stdin: "  7\n" if std == "85" else None)
    expect.equal("a zero-suppressed output proves the rewrite", [line, list(outs.values())], [f"OK   t.cob", ["  7"]])
    T.apply(case, new, outs)
    expect.equal("applied: the test and its expected output are the rewritten ones, the final newline kept",
                 [case.read_text(encoding="utf-8").count("CNT-E"), case.with_suffix(".out").read_text(encoding="utf-8")],
                 [3, "  7\n"])
    case.write_text(src, encoding="utf-8", newline="")
    case.with_suffix(".out").write_text("007\n", encoding="utf-8", newline="")
    line2, new2, _ = T.verdict(case, root / "work", lambda program, std, beside, stdin: "  9\n")
    expect("a different digit is DIFF and nothing is returned to write", line2.startswith("DIFF") and new2 is None, line2)
    def refused(program, std, beside, stdin):
        raise T.ProbeFailed("run_probe exit 2 left no standard output: run_probe: REFUSED: no compiler")
    line3, _, _ = T.verdict(case, root / "work", refused)
    expect.equal("a run that could not be made is FAIL and quotes run_probe's reason",
                 line3, "FAIL t.cob: run_probe exit 2 left no standard output: run_probe: REFUSED: no compiler")
    case.write_text("*> build: [{self}]\n" + src, encoding="utf-8", newline="")
    line4, _, _ = T.verdict(case, root / "work", lambda program, std, beside, stdin: "x")
    expect("a test that declares a build is skipped", line4.startswith("SKIP") and "build" in line4, line4)
    free = ("*> source-format: free\nIDENTIFICATION DIVISION.\nPROGRAM-ID. P1.\nDATA DIVISION.\nWORKING-STORAGE SECTION.\n"
            "01 CNT PIC 9(3) VALUE 7.\nPROCEDURE DIVISION.\nDISPLAY CNT.\nSTOP RUN.\n")
    case.write_text(free, encoding="utf-8", newline="")
    case.with_suffix(".out").write_text("007\n", encoding="utf-8", newline="")
    line5, new5, _ = T.verdict(case, root / "work", lambda program, std, beside, stdin: "  7\n")
    expect("a free-form test is rewritten in its own form and proved by a run", line5.startswith("OK") and new5 is not None
           and "\nMOVE CNT TO CNT-E\nDISPLAY CNT-E.\n" in new5 and "\n01  CNT-E PIC ZZ9.\nPROCEDURE DIVISION." in new5, new5)


def case_08z_a_display_ends_where_the_next_statement_or_scope_terminator_begins(expect):
    got = T.rewrite(_prog(["01  N PIC 99."], ["DISPLAY N", 'INVOKE OBJ "BUMP" USING N', "DISPLAY N", "END-DISPLAY",
                                              "STOP RUN."]))
    expect("an INVOKE or an END- word on the next line is no DISPLAY operand: its N stays as written",
           'INVOKE OBJ "BUMP" USING N\n' in got and "END-DISPLAY" in got and got.count("MOVE N TO N-E") == 2, got)
    func = T.rewrite("       IDENTIFICATION DIVISION.\n       FUNCTION-ID. F1.\n       DATA DIVISION.\n"
                     "       WORKING-STORAGE SECTION.\n       01  N PIC 99.\n       LINKAGE SECTION.\n       01  R PIC X.\n"
                     "       PROCEDURE DIVISION RETURNING R.\n           DISPLAY N.\n       END FUNCTION F1.\n")
    expect("a FUNCTION-ID paragraph is a unit with its own edited item", "01  N-E PIC Z9.\n       LINKAGE SECTION." in func
           and "MOVE N TO N-E" in func, func)
    cls = T.rewrite("       IDENTIFICATION DIVISION.\n       PROGRAM-ID. P1.\n       PROCEDURE DIVISION.\n"
                    "           STOP RUN.\n       END PROGRAM P1.\n       IDENTIFICATION DIVISION.\n       CLASS-ID. C1.\n"
                    "       IDENTIFICATION DIVISION.\n       OBJECT.\n       DATA DIVISION.\n       WORKING-STORAGE SECTION.\n"
                    "       01  FC PIC 99.\n       PROCEDURE DIVISION.\n       METHOD-ID. SHOW.\n       PROCEDURE DIVISION.\n"
                    "           DISPLAY FC.\n       END METHOD SHOW.\n       METHOD-ID. MINE.\n       DATA DIVISION.\n"
                    "       LOCAL-STORAGE SECTION.\n       01  FC PIC X(2).\n       PROCEDURE DIVISION.\n           DISPLAY FC.\n"
                    "       END METHOD MINE.\n       END OBJECT.\n       END CLASS C1.\n")
    expect("a method sees its object's numeric item and gets its edited item in a local-storage section of its own",
           "       METHOD-ID. SHOW.\n       DATA DIVISION.\n       LOCAL-STORAGE SECTION.\n       01  FC-E PIC Z9.\n"
           "       PROCEDURE DIVISION.\n           MOVE FC TO FC-E\n           DISPLAY FC-E." in cls, cls)
    expect("a method's own item of the name hides the object's number: its DISPLAY stays as written",
           "       01  FC PIC X(2).\n       PROCEDURE DIVISION.\n           DISPLAY FC.\n" in cls, cls)
    expect("the object's own data division gets no edited item", cls.count("FC-E PIC") == 1, cls)


def case_09a_a_free_form_program_is_read_and_written_in_free_form(expect):
    head = "*> source-format: free\nIDENTIFICATION DIVISION.\nPROGRAM-ID. P1.\nDATA DIVISION.\nWORKING-STORAGE SECTION.\n"
    long_literal = '"' + "L" * 80 + '"'
    got = T.rewrite(head + "01 A PIC 99 VALUE 5.\n01 B PIC 999 VALUE 12.\nPROCEDURE DIVISION.\n"
                    f"  MOVE 1 TO A. DISPLAY {long_literal} A *> shows A\n"
                    '    " B=" B.\n  STOP RUN.\n')
    expect("the DISPLAY after a statement moves to its own line, a line past column 72 is not broken, the floating comment "
           "stays after the program text, and the next line's operand is edited too", all(x in got for x in (
               "  MOVE 1 TO A.\n", "  MOVE A TO A-E\n", "  MOVE B TO B-E\n", f"  DISPLAY {long_literal} A-E *> shows A\n",
               '    " B=" B-E.\n', "01  A-E PIC Z9.\n01  B-E PIC ZZ9.\nPROCEDURE DIVISION.")), got)
    comment_only = T.rewrite(head + "01 A PIC 99.\nPROCEDURE DIVISION.\n*> DISPLAY A\nDISPLAY A.\n")
    expect("a comment line is no statement: only the program text's DISPLAY is rewritten",
           "*> DISPLAY A\nMOVE A TO A-E\nDISPLAY A-E.\n" in comment_only, comment_only)
    try:
        T.rewrite(head + "01 A PIC 99.\nPROCEDURE DIVISION.\nDISPLAY " + '"' + "X" * 250 + '"' + " A.\n")
        too_long = None
    except T.Skip as e:
        too_long = str(e)
    expect("a line the rewrite would carry past the free form's 255 positions is skipped, never broken by guess",
           too_long is not None and "255" in too_long, too_long)
    fixed_free = T.rewrite("      *> source-format: free\n" + head[len("*> source-format: free\n"):]
                           + "01 A PIC 99.\nPROCEDURE DIVISION.\nDISPLAY A.\n")
    expect("a header written in the fixed form's columns still names free form", "\nMOVE A TO A-E\nDISPLAY A-E.\n" in fixed_free,
           fixed_free)


def case_09b_a_listing_shows_an_item_the_reader_cannot_class(expect):
    program = _free(["01  K CONSTANT AS 7.", "01  B PIC 1(4)."], ['DISPLAY "K=" K.', "DISPLAY B.", "STOP RUN."])
    given = T.given_items("t1 K X\nt1 B X(4)\n\nt2 K Z9\n")
    expect.equal("a listing is read by test", sorted((t, n, v.picture) for t, g in given.items() for n, v in g.items()),
                 [("t1", "B", "X(4)"), ("t1", "K", "X"), ("t2", "K", "Z9")])
    got = T.rewrite(program, given=given["t1"])
    expect("each listed item goes through its item", all(x in got for x in (
        "MOVE K TO K-E", 'DISPLAY "K=" K-E.', "MOVE B TO B-E", "DISPLAY B-E.", "01  K-E PIC X.", "01  B-E PIC X(4).")), got)
    shown = T.rewrite(_free(["01  N PIC 9."], ['DISPLAY "D=" FUNCTION DBL (N) FUNCTION OTHER (N).', "STOP RUN."]),
                      given=T.given_items("t3 FUNCTION.DBL Z9\n")["t3"])
    expect("a listed function's result goes through its item, another function stays", "MOVE FUNCTION DBL (N) TO FN-DBL-E1" in shown
           and 'DISPLAY "D=" FN-DBL-E1 FUNCTION OTHER (N).' in shown and "FN-DBL-E1 PIC Z9." in shown, shown)
    try:
        T.given_items("t1 K\n")
        said = None
    except ValueError as e:
        said = str(e)
    expect("a line of another shape is refused by its number", said is not None and "line 1" in said, said)


def _free(data, proc):
    """A free-form program: its header names the format, its text starts in column 1."""
    return ("*> source-format: free\nIDENTIFICATION DIVISION.\nPROGRAM-ID. P1.\nDATA DIVISION.\nWORKING-STORAGE SECTION.\n"
            + "".join(f"{d}\n" for d in data) + "PROCEDURE DIVISION.\n" + "".join(f"    {p}\n" for p in proc))


def case_09a_free_form_is_read_and_written_as_free_form(expect):
    got = T.rewrite(_free(["01  CNT PIC 9(3) VALUE 7."], ['DISPLAY "N=" CNT.', "STOP RUN."]))
    expect.equal("the edited item ends WORKING-STORAGE at column 1, the MOVE precedes the DISPLAY at its indent",
                 got, _free(["01  CNT PIC 9(3) VALUE 7.", "01  CNT-E PIC ZZ9."],
                            ["MOVE CNT TO CNT-E", 'DISPLAY "N=" CNT-E.', "STOP RUN."]))
    long_line = "DISPLAY " + " ".join(['"' + "X" * 70 + '"'] * 3) + " CNT."
    got = T.rewrite(_free(["01  CNT PIC 9(3) VALUE 7."], [long_line]))
    expect("a free-form line past column 72 is program text, never cut there",
           ("    " + long_line.replace(" CNT.", " CNT-E.")) in got.split("\n"), got)
    got = T.rewrite(_free(["01  CNT PIC 9(3) VALUE 7.", "01  TOT PIC 99 VALUE 3."], ["DISPLAY CNT", "   TOT.", "STOP RUN."]))
    expect("a DISPLAY whose last operand stands alone with its period goes on to it: no paragraph follows an open sentence",
           "    MOVE TOT TO TOT-E" in got and "   TOT-E." in got, got)
    got = T.rewrite(_free(["01  CNT PIC 9(3) VALUE 7."], ["DISPLAY CNT", "INVOKE SELF \"M\" USING CNT.", "STOP RUN."]))
    expect("a DISPLAY ends where an INVOKE statement begins: the INVOKE's operand stays as written",
           "INVOKE SELF \"M\" USING CNT." in got and "DISPLAY CNT-E" in got, got)
    expect("a free-form comment line holding DISPLAY is never rewritten",
           "*> DISPLAY CNT" in T.rewrite(_free(["01  CNT PIC 9(3) VALUE 7."], ["*> DISPLAY CNT", "DISPLAY CNT."])))
    expect.equal("a SOURCE FORMAT directive is skipped with its reason",
                 _skipped(_free(["01  CNT PIC 9(3) VALUE 7."], [">>SOURCE FORMAT FIXED", "DISPLAY CNT."])),
                 "a SOURCE FORMAT directive changes the reference format, which one form cannot follow")
    expect("a free-form debugging line (>>D, §2002:6.1.2) inside the DISPLAY is skipped with its reason",
           "debugging line" in (_skipped(_free(["01  CNT PIC 9(3) VALUE 7."], ["DISPLAY CNT", ">>D   CNT.", "STOP RUN."]))
                                or ""))
    ended = T.rewrite(_free(["01  CNT PIC 9(3) VALUE 7."], ["DISPLAY CNT"]) + "END PROGRAM P1.\n")
    expect("an end marker ends a free-form DISPLAY that has no period, as area A does in fixed form",
           "    MOVE CNT TO CNT-E\n    DISPLAY CNT-E\nEND PROGRAM P1.\n" in ended, ended)


def case_09c_a_method_gets_its_own_edited_items(expect):
    cls = ["       IDENTIFICATION DIVISION.", "       CLASS-ID. C1.", "       IDENTIFICATION DIVISION.", "       OBJECT.",
           "       PROCEDURE DIVISION.", "       IDENTIFICATION DIVISION.", "       METHOD-ID. M1.", "       DATA DIVISION.",
           "       LINKAGE SECTION.", "       01  LN PIC 9(8).", "       PROCEDURE DIVISION USING LN.",
           '           DISPLAY "M1:" LN.', "       END METHOD M1.", "       END OBJECT.", "       END CLASS C1."]
    got = T.rewrite("\n".join(cls) + "\n").split("\n")
    at = got.index("       LOCAL-STORAGE SECTION.")
    expect("the method's edited item is declared in a LOCAL-STORAGE of the method's own (a method has no WORKING-STORAGE, "
           "§2023:13.5.3 SR1), before its LINKAGE SECTION",
           got.index("       METHOD-ID. M1.") < at < got.index("       LINKAGE SECTION.")
           and got[at + 1] == "       01  LN-E PIC ZZZZZZZ9." and "           MOVE LN TO LN-E" in got
           and "       WORKING-STORAGE SECTION." not in got, "\n".join(got))
    with_ls = cls[:8] + ["       LOCAL-STORAGE SECTION.", "       01  K PIC X."] + cls[8:]
    got = T.rewrite("\n".join(with_ls) + "\n").split("\n")
    at = got.index("       01  K PIC X.")
    expect("an existing LOCAL-STORAGE SECTION of the method takes the edited item at its end",
           got[at + 1] == "       01  LN-E PIC ZZZZZZZ9." and got[at + 2] == "       LINKAGE SECTION.", "\n".join(got))


def case_09b_a_refusing_run_probe_is_reported_by_its_own_reason(expect):
    root = scratch_dir("rewrite-probe-")
    refusing = root / "refusing_probe.py"
    refusing.write_text("import sys\nprint('run_probe: REFUSED: no compiler at x (build the checkout first)', file=sys.stderr)\n"
                        "sys.exit(2)\n", encoding="utf-8", newline="\n")
    program = root / "t.cob"
    program.write_text("x", encoding="utf-8", newline="")
    try:
        T.probe_runner(root / "work", refusing)(program, "85", [], None)
    except T.ProbeFailed as e:
        expect.equal("the refusal, its exit status and no claim about the program's output", str(e),
                     "run_probe exit 2 made no run: run_probe: REFUSED: no compiler at x (build the checkout first)")
    else:
        raise AssertionError("a refused run returned an output")
    # A run directory run_probe made (P17: a new one per run) and what it printed, as the real one prints it.
    maker = ("import sys, pathlib\nroot = pathlib.Path(sys.argv[sys.argv.index('--root') + 1])\n"
             "d = root / 't-{n:03d}'.format(n=len(list(root.glob('t-*'))) + 1 if root.is_dir() else 1)\n"
             "d.mkdir(parents=True)\n(d / 'stdout.txt').write_bytes(OUT.encode())\n"
             "(d / 'stderr.txt').write_bytes(ERR.encode())\n"
             "print('RUN DIRECTORY: ' + str(d))\nprint('EXIT: ' + str(CODE))\nsys.exit(CODE)\n")
    good = root / "good_probe.py"
    good.write_text("OUT, ERR, CODE = 'HELLO\\n', '', 0\n" + maker, encoding="utf-8", newline="\n")
    work = root / "work2"
    expect.equal("a run's own output", T.probe_runner(work, good)(program, "85", [], None), "HELLO\n")
    echo = root / "echo_probe.py"
    echo.write_text("OUT, ERR, CODE = ' '.join(__import__('sys').argv[1:]), '', 0\n" + maker, encoding="utf-8", newline="\n")
    free_program = root / "f.cob"
    free_program.write_text("*> source-format: free\nx", encoding="utf-8", newline="")
    expect("a free-form program's form is left to run_probe, which reads it from the header", T.probe_runner(work, echo)(free_program, "2002", [], None)
           .endswith("f.cob"), T.probe_runner(work, echo)(free_program, "2002", [], None))
    expect("a fixed-form program is compiled as the compiler's default, fixed form",
           T.probe_runner(work, echo)(program, "85", [], None).endswith("t.cob"),
           T.probe_runner(work, echo)(program, "85", [], None))
    try:
        T.probe_runner(work, refusing)(program, "85", [], None)
    except T.ProbeFailed as e:
        expect("a refused run after a good one in the same --work never returns the earlier run's output (R1-2)",
               str(e).startswith("run_probe exit 2 made no run: run_probe: REFUSED"), str(e))
    else:
        raise AssertionError("a refused run returned the earlier run's output")
    failing = root / "failing_probe.py"
    failing.write_text("OUT, ERR, CODE = '', 'cobol: compiling t.cob\\nt.cob:3: error: X is not defined\\n', 65\n" + maker,
                       encoding="utf-8", newline="\n")
    try:
        T.probe_runner(work, failing)(program, "85", [], None)
    except T.ProbeFailed as e:
        expect.equal("a compile failure quotes the compiler's first diagnostic, not the RUN DIRECTORY line", str(e),
                     "run_probe exit 65 left no standard output: t.cob:3: error: X is not defined")
    else:
        raise AssertionError("a failed compile returned an output")
    for code, what in ((124, "a timeout"), (134, "a run-time abend")):
        partial = root / f"partial_{code}_probe.py"
        partial.write_text(f"OUT, ERR, CODE = 'P3=[-014]\\n', '', {code}\n" + maker, encoding="utf-8", newline="\n")
        try:
            T.probe_runner(work, partial)(program, "85", [], None)
        except T.ProbeFailed as e:
            expect.equal(f"{what} after partial output fails with its status (R2-6)", str(e),
                         f"run_probe exit {code} after partial standard output (last line: 'P3=[-014]')")
        else:
            raise AssertionError(f"{what} returned its partial output")
    quiet = root / "quiet_probe.py"
    quiet.write_text("import sys\nsys.exit(0)\n", encoding="utf-8", newline="\n")
    try:
        T.probe_runner(root / "work", quiet)(program, "85", [], None)
    except T.ProbeFailed as e:
        expect("a probe that prints nothing says so", str(e).endswith("it printed nothing"), str(e))
    else:
        raise AssertionError("a run with no stdout.txt returned an output")


def case_10_a_qualified_name_keeps_its_qualification_in_the_move(expect):
    got = T.rewrite(_prog(["01  G.", "    05 A PIC 99.", "01  H.", "    05 A PIC 99."], ["DISPLAY A OF G A IN H."]))
    expect("each qualified reference has its own edited item, the qualifiers kept in the MOVE", all(s in got for s in (
        "MOVE A OF G TO A-E1", "MOVE A IN H TO A-E2", "DISPLAY A-E1 A-E2.")), got)
    twice = ["01  G.", "    05 A PIC 99.", "01  H.", "    05 A PIC 999."]
    expect("a name declared twice with different digit counts is never guessed when no qualifier settles it",
           "not one number" in (_skipped(_prog(twice, ["DISPLAY A."])) or ""))
    settled = T.rewrite(_prog(twice, ["DISPLAY A OF G A OF H."]))
    expect("a qualifier settles it: each reference has the edited item of the entry it names",
           "01  A-E1 PIC Z9." in settled and "01  A-E2 PIC ZZ9." in settled, settled)
    mixed = T.rewrite(_prog(["01  G.", "    05 N PIC 9(5).", "01  H.", "    05 N PIC A(5)."], ["DISPLAY N OF G N OF H."]))
    expect("a reference to the entry no edited item shows is left as written", "DISPLAY N-E1 N OF H." in mixed
           and "MOVE N OF G TO N-E1" in mixed, mixed)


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
    dec = T.rewrite(_prog(["01  D PIC 9(3)V99.", "01  E PIC 9V9.", "01  F PIC 9V9(30)."], ["DISPLAY D E F."]))
    expect("an unsigned decimal item shows its point and suppresses the leading zeros of its integer part, with as many "
           "digit positions as the item (31 at most, §2023:13.18.40.3 SR14)",
           "01  D-E PIC ZZ9.99." in dec and "01  E-E PIC 9.9." in dec and "01  F-E PIC 9." + "9" * 30 + "." in dec, dec)
    signed = T.rewrite(_prog(["01  A PIC S9(4) VALUE -12.", "01  B PIC S9V9 SIGN IS TRAILING."], ["DISPLAY A B."]))
    expect("a signed item whose sign is not separate shows its value through a leading `+`, where it keeps its sign being "
           "the implementor's", "01  A-E PIC +9999." in signed and "01  B-E PIC +9.9." in signed, signed)


def case_16_an_item_with_blank_when_zero_is_numeric_edited_and_left_alone(expect):
    # §1985:VI.5.4.4 GR2: the item is numeric edited, so its DISPLAY is portable as written, and a MOVE of it to another
    # numeric-edited item is a move §1985:VI.6.19.4 GR3d forbids (kb/Work PB6841 review R1-1)
    for clause in ("BLANK WHEN ZERO", "BLANK ZERO"):
        for pic in ("9(3)", "9", "99V9"):
            expect.equal(f"PIC {pic} {clause} is not rewritten",
                         _skipped(_prog([f"01  W PIC {pic} {clause}."], ["DISPLAY W."])), "no numeric operand or computer-name found")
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
    got = T.rewrite(mixed + middle + inner + "       END PROGRAM P2.\n       END PROGRAM P1.\n")
    expect("the nearest container's global G of another form hides the outer number: only P1's own DISPLAY is edited",
           got.count("MOVE G TO G-E") == 1 and got.count("DISPLAY G.") == 2, got)
    both = _prog(["01  G PIC 99 GLOBAL.", "01  G PIC X GLOBAL."], ["DISPLAY G."])
    twice = _prog(["01  Q PIC X."], ["DISPLAY G.", "END PROGRAM P2."]).replace("P1", "P2")
    expect.equal("a global G declared in two forms is not guessed at",
                 _skipped(both + twice + "       END PROGRAM P1.\n"), "G at line 8 is not one number of known size")


def case_20_a_computational_item_with_a_picture_shows_its_value(expect):
    # kb/Work PB6843: the display form of a binary or packed item is the implementor's (§3.3), its value is not
    got = T.rewrite(_prog(["01  B PIC S9(4) COMP.", "01  P PIC 9(3) COMP-3.", "01  Q PIC S99V99 PACKED-DECIMAL."],
                          ["DISPLAY B P Q."]))
    expect("binary and packed items are shown through a signed or zero-suppressed edited item", all(s in got for s in (
        "01  B-E PIC +9999.", "01  P-E PIC ZZ9.", "01  Q-E PIC +99.99.")), got)
    floating = _skipped(_prog(["01  F COMP-1.", "01  G COMP-2."], ["DISPLAY F G."]))
    expect.equal("a floating-point item has no PICTURE to edit and stays", floating, "no numeric operand or computer-name found")
    group = _skipped(_prog(["01  G.", "    05 N PIC S9(4) COMP."], ["DISPLAY G."]))
    expect.equal("a group holding a signed item is not one numeric item and stays", group, "no numeric operand or computer-name found")
    counter = T.rewrite(_prog(["01  C PIC 9(4) COMP."], ["DISPLAY C."]))
    expect("an unsigned binary item is zero-suppressed like a display item", "01  C-E PIC ZZZ9." in counter, counter)


def case_20b_a_scaled_item_shows_its_algebraic_value(expect):
    # §1985:VI.5.9.4 GR8 (symbol P): an elementary MOVE from a scaled item uses "the algebraic value of the data item"
    got = T.rewrite(_prog(["01  R PIC 99PP.", "01  F PIC VPP9.", "01  S PIC S9(3)PP."], ["DISPLAY R F S."]))
    expect("trailing P positions are integer digits of the value, leading ones fraction digits", all(s in got for s in (
        "01  R-E PIC ZZZ9.", "01  F-E PIC .999.", "01  S-E PIC +99999.")), got)


def case_21_a_comma_for_the_decimal_point_is_the_edited_pictures_too(expect):
    # §1985:VI.5.9.4 GR8d: with DECIMAL-POINT IS COMMA the functions of comma and period are exchanged in a PICTURE
    head = ("       IDENTIFICATION DIVISION.\n       PROGRAM-ID. P1.\n       ENVIRONMENT DIVISION.\n"
            "       CONFIGURATION SECTION.\n       SPECIAL-NAMES.\n           DECIMAL-POINT IS COMMA.\n"
            "       DATA DIVISION.\n       WORKING-STORAGE SECTION.\n")
    got = T.rewrite(head + "       01  R PIC S9(3)V99.\n       01  U PIC 9V9.\n       PROCEDURE DIVISION.\n"
                    "           DISPLAY R U.\n")
    expect("the point is a comma in the edited pictures", "01  R-E PIC +999,99." in got and "01  U-E PIC 9,9." in got, got)


def case_22_an_expected_output_that_differs_by_edition_is_proved_by_its_own_run(expect):
    root = scratch_dir("rewrite-editions-")
    case = root / "cases" / "t.cob"
    case.parent.mkdir(parents=True)
    src = "*> accept: [85, 2002, 2023]\n" + _prog(["01  CNT PIC 9(3) VALUE 7."], ["DISPLAY CNT."])
    case.write_text(src, encoding="utf-8", newline="")
    case.with_suffix(".out").write_text("008\n", encoding="utf-8", newline="")
    case.with_suffix(".85.out").write_text("007\n", encoding="utf-8", newline="")
    ran = []

    def run(program, std, beside, stdin):
        ran.append(std)
        return "  7\n" if std == "85" else "  8\n"
    line, new, outs = T.verdict(case, root / "work", run)
    expect.equal("85 reads its own file and 2002 the base file: each is proved at its first edition",
                 [line, ran, sorted(p.name for p in outs)], ["OK   t.cob", ["85", "2002"], ["t.85.out", "t.out"]])
    T.apply(case, new, outs)
    expect.equal("each expected output is rewritten", [case.with_suffix(".out").read_text(encoding="utf-8"),
                                                       case.with_suffix(".85.out").read_text(encoding="utf-8")],
                 ["  8\n", "  7\n"])
    case.write_text(src.replace("accept: [85, 2002, 2023]", "accept: {from: 85}"), encoding="utf-8", newline="")
    ran.clear()
    T.verdict(case, root / "work", run)
    expect.equal("`accept: {from: 85}` is 85 and every later edition (design section 3.5): the first two are run",
                 ran[:2], ["85", "2002"])
    case.write_text(src.replace("accept: [85, 2002, 2023]", "accept: [2002]"), encoding="utf-8", newline="")
    case.with_suffix(".85.out").unlink()
    ran.clear()
    line3, _, _ = T.verdict(case, root / "work", run)
    expect.equal("a test accepted at 2002 alone is proved at 2002 and never run at 85", [line3, ran], ["OK   t.cob", ["2002"]])
    case.write_text(src, encoding="utf-8", newline="")
    case.with_name("t.9=one.out").write_text("1\n", encoding="utf-8", newline="")
    line2, _, _ = T.verdict(case, root / "work", run)
    expect("an expected output named by an item is not run", line2.startswith("SKIP") and "named item" in line2, line2)


def case_23_adjacent_fields_are_proved_field_by_field(expect):
    # `0707` is two adjacent PIC 99 fields: zero suppression gives `07 7`, which no digit-run rule can tell from a broken
    # digit, so a second run with `*` for each `Z` marks every suppressed position (kb/Work PB6842)
    expect("the digit-run rule refuses it", not T.zero_suppressed("L=0707", "L=07 7"))
    expect("the marked run proves it", T.field_suppressed("L=0707", "L=07 7", "L=07*7"))
    expect("a digit that really changed is not proved", not T.field_suppressed("L=0707", "L=07 8", "L=07*8"))
    expect("an output with a `*` of its own is not proved", not T.field_suppressed("L=*707", "L=* 7", "L=**7"))
    root = scratch_dir("rewrite-fields-")
    case = root / "cases" / "t.cob"
    case.parent.mkdir(parents=True)
    case.write_text("*> accept: [85]\n" + _prog(["01  A PIC 99 VALUE 7.", "01  B PIC 99 VALUE 7."], ["DISPLAY A B."]),
                    encoding="utf-8", newline="")
    case.with_suffix(".out").write_text("0707\n", encoding="utf-8", newline="")
    seen = []

    def run(program, std, beside, stdin):
        seen.append(program.parent.name)
        return "07*7\n" if program.parent.name == "filled" else "07 7\n"
    line, _, outs = T.verdict(case, root / "work", run)
    expect.equal("the Z-run differs by the digit-run rule and the `*` run proves it",
                 [line, seen, list(outs.values())], ["OK   t.cob", ["rw", "filled"], ["07 7"]])
    star = T.rewrite("*> x\n" + _prog(["01  A PIC 99."], ["DISPLAY A."]), "*")
    expect("the marked program suppresses with `*`", "01  A-E PIC *9." in star, star)


def case_24_a_declared_stdin_reaches_the_run(expect):
    root = scratch_dir("rewrite-stdin-")
    case = root / "cases" / "t.cob"
    case.parent.mkdir(parents=True)
    case.write_text("*> accept: [85]\n*> stdin: t.in\n" + _prog(["01  CNT PIC 9(3) VALUE 7."], ["DISPLAY CNT."]),
                    encoding="utf-8", newline="")
    case.with_suffix(".out").write_text("007\n", encoding="utf-8", newline="")
    got = []
    T.verdict(case, root / "work", lambda program, std, beside, stdin: got.append(stdin) or "  7\n")
    expect.equal("the program is run with the test's own input file", got, [case.parent / "t.in"])


def case_25_a_computer_name_becomes_the_suite_placeholder(expect):
    env = ("       IDENTIFICATION DIVISION.\n       PROGRAM-ID. P1.\n       ENVIRONMENT DIVISION.\n"
           "       CONFIGURATION SECTION.\n       SOURCE-COMPUTER. MY-BOX.\n       OBJECT-COMPUTER.\n"
           "           MY-BOX PROGRAM COLLATING SEQUENCE IS NATIVE.\n       DATA DIVISION.\n"
           "       WORKING-STORAGE SECTION.\n       01  A PIC X.\n       PROCEDURE DIVISION.\n"
           "           DISPLAY \"MY-BOX\".\n")
    got = T.rewrite(env)
    expect("each computer-name, on its paragraph's line or the next, is the placeholder; the literal is kept",
           "SOURCE-COMPUTER. SUITE-COMPUTER.\n" in got and "           SUITE-COMPUTER PROGRAM COLLATING" in got
           and 'DISPLAY "MY-BOX".' in got, got)
    expect("a computer-name alone is enough to rewrite: the numeric pass found nothing", "PIC X." in got, got)
    clause = env.replace("SOURCE-COMPUTER. MY-BOX.", "SOURCE-COMPUTER. WITH DEBUGGING MODE.")
    expect("a clause word after the period is no computer-name", "WITH DEBUGGING MODE." in T.rewrite(clause))
    placeholder = env.replace("MY-BOX", "SUITE-COMPUTER").replace('DISPLAY "SUITE-COMPUTER"', 'DISPLAY "X"')
    expect.equal("the placeholder already written is left alone", _skipped(placeholder),
                 "no numeric operand or computer-name found")
    reused = env.replace("01  A PIC X.", "01  MY-BOX PIC X.")
    expect("a computer-name the program also writes as another word is skipped",
           "also written outside the computer paragraphs" in (_skipped(reused) or ""))
    wide = env.replace("SOURCE-COMPUTER. MY-BOX.", "SOURCE-COMPUTER. MY-BOX" + " " * 22 + "WITH DEBUGGING MODE.")
    assert max(len(x) for x in wide.split("\n")) == 72
    expect("a line the placeholder carries past column 72 is skipped", "past column 72" in (_skipped(wide) or ""))


def case_26_an_unsigned_integer_function_result_goes_through_an_edited_item(expect):
    got = T.rewrite(_prog(["01  W PIC X(5)."], ['DISPLAY "L=" FUNCTION LENGTH ( W ) " O=" FUNCTION ORD (W).']))
    expect("each function-identifier is moved to its own nine-position edited item and replaced by it", all(s in got for s in (
        "MOVE FUNCTION LENGTH (W) TO FN-LENGTH-E1", "MOVE FUNCTION ORD (W) TO FN-ORD-E1",
        'DISPLAY "L=" FN-LENGTH-E1 " O=" FN-ORD-E1.', "01  FN-LENGTH-E1 PIC ZZZZZZZZ9.",
        "01  FN-ORD-E1 PIC ZZZZZZZZ9.")), got)
    nested = T.rewrite(_prog(["01  W PIC X(5).", "01  I PIC 99."], ["DISPLAY FUNCTION LENGTH (W (I:2))."]))
    expect("an argument list with parentheses of its own is kept whole",
           "MOVE FUNCTION LENGTH (W (I:2)) TO FN-LENGTH-E1" in nested and "I-E" not in nested, nested)
    other = T.rewrite(_prog(["01  N PIC 99."], ["DISPLAY FUNCTION MOD (N 7) N."]))
    expect("a function that may return a negative or fractional value is left as written, and so is its argument",
           "FUNCTION MOD (N 7)" in other and "MOVE FUNCTION MOD" not in other and "MOVE N TO N-E" in other, other)
    lit = T.rewrite(_prog([], ['DISPLAY FUNCTION LENGTH ( "A  )B" ) FUNCTION LENGTH (\'X\').']))
    expect("an argument that is a literal is kept as written, its spaces and parentheses included",
           all(x in lit for x in ('MOVE FUNCTION LENGTH ("A  )B") TO FN-LENGTH-E1', "MOVE FUNCTION LENGTH ('X') TO FN-LENGTH-E2",
                                  "DISPLAY FN-LENGTH-E1 FN-LENGTH-E2.")), lit)
    expect.equal("an argument list that does not close on its line is left as written",
                 _skipped(_prog([], ["DISPLAY FUNCTION LENGTH (", '    "AB").'])),
                 "no numeric operand or computer-name found")


def case_27_a_subscript_with_parentheses_of_its_own_is_kept_whole(expect):
    got = T.rewrite(_prog(["01  T.", "    05 DOG PIC 99 OCCURS 9.", "01  X PIC 9.", "01  Y PIC 9."],
                          ["DISPLAY \"N=\" DOG (X (- Y + 3)) \" END\"."]))
    expect("the whole subscript, its inner parentheses included, is the reference moved",
           "MOVE DOG (X (- Y + 3)) TO DOG-E1" in got and 'DISPLAY "N=" DOG-E1 " END".' in got, got)
    sep = T.rewrite(_prog(["01  T.", "    05 EL PIC 99 OCCURS 9.", "01  J PIC 9."], ["DISPLAY EL (J **, 1 -, 1;  )."]))
    expect("a comma or semicolon that ends the subscript keeps the space that makes it a separator",
           "MOVE EL (J **, 1 -, 1; ) TO EL-E1" in sep, sep)
    arg = T.rewrite(_prog(["01  W PIC X(5)."], ['DISPLAY FUNCTION LENGTH (W "A") FUNCTION LENGTH ("A"W).']))
    expect("the space between an argument and a literal stays; none is added where the test wrote none",
           'MOVE FUNCTION LENGTH (W "A") TO FN-LENGTH-E1' in arg and 'MOVE FUNCTION LENGTH ("A"W) TO FN-LENGTH-E2' in arg, arg)


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
