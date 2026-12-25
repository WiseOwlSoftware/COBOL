#!/usr/bin/env python3
"""The store of program readings (program_reading.py): a kept reading is the reading, every fact a reading depends on is in its key, and
a store that cannot be used changes nothing but the time."""
import contextlib
import dataclasses
import io
import sys

import selftest_cases
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

T = selftest_cases.subject(__file__)   # conformance-suite/harness/program_reading.py

TEXT = "\n".join(["       IDENTIFICATION DIVISION.", "       PROGRAM-ID. P.", "       DATA DIVISION.",
                  "       WORKING-STORAGE SECTION.", "       COPY BOOK.", "       COPY GONE.", "       01 N PIC S9.",
                  "       PROCEDURE DIVISION.", "           ACCEPT N.", "           DISPLAY N.", ""])
PROGRAM = T.Program(path="cases/F/p.cob", text=TEXT, source_format="fixed", header_end=0, flag_line=None, accept=("2002",),
                    requires=(), in_suite=True, files=(T.Declared("BOOK.cpy", "cases/F/BOOK.cpy", b"       01 B PIC X.\n"),))


def case_00_a_kept_reading_is_the_reading(expect):
    path = scratch_dir("readings-") / "s.sqlite"
    first, plain = T.Store(path), T.read(PROGRAM)
    made = first.reading(PROGRAM)
    first.close()
    second = T.Store(path)
    kept = second.reading(PROGRAM)
    second.close()
    expect.equal("the program draws refusals (the undeclared COPY, the DISPLAY of a signed item)", len(plain.refusals) >= 2, True)
    expect.equal("the first run reads it", (first.found, first.made, made), (0, 1, plain))
    expect.equal("the second finds it, field for field", (second.found, second.made, kept), (1, 0, plain))


def case_01_every_fact_is_in_the_key(expect):
    book = PROGRAM.files[0]
    others = {"path": "cases/F/q.cob", "text": TEXT + " ", "source_format": "free", "header_end": 1, "flag_line": 1,
              "accept": ("2014",), "requires": ("A.4.9",), "in_suite": False,
              "files": (dataclasses.replace(book, content=b"       01 C PIC X.\n"),), "units": ("BOOK.cpy",), "stdin": book}
    expect.equal("each field of a program is tried", set(others), {f.name for f in dataclasses.fields(T.Program)})
    for name, value in others.items():
        expect.equal(f"another {name} is another key", dataclasses.replace(PROGRAM, **{name: value}).key() != PROGRAM.key(), True)
    for name, value in (("name", "B2.cpy"), ("path", "cases/G/BOOK.cpy"), ("content", None)):
        other = dataclasses.replace(PROGRAM, files=(dataclasses.replace(book, **{name: value}),))
        expect.equal(f"another {name} of a declared file is another key", other.key() != PROGRAM.key(), True)


def case_02_other_reader_code_finds_nothing(expect):
    path = scratch_dir("readings-") / "s.sqlite"
    first = T.Store(path)
    first.reading(PROGRAM)
    first.close()
    second = T.Store(path)
    second._readers = b"other code"
    second.reading(PROGRAM)
    expect.equal("a reading made by other code is not found", (second.found, second.made), (0, 1))
    second.close()


def case_04_a_refused_program_shows_nothing(expect):
    text = ("       IDENTIFICATION DIVISION.\n       PROGRAM-ID. P.\n       PROCEDURE DIVISION.\n"
            "           DISPLAY 'A' UPON M.\n           STOP RUN.\n")
    def refused(accept):
        return [m for _, _, m in T.read(T.Program(
            path="P.cob", text=text, source_format="fixed", header_end=0, flag_line=None, accept=accept, requires=(), in_suite=True,
            files=())).refusals if "UPON" in m]
    expect.equal("an accepted program's DISPLAY UPON is refused", len(refused(("2002",))), 1)
    expect.equal("a program refused at every edition is not judged by what it displays", refused(()), [])


def case_06_the_format_a_perform_or_a_library_text_gives_back(expect):
    """§2023:14.9.28.4 GR14, §2023:7.3.20.4 GR1, §2023:7.3.24.3 GR5: the literals of the program text, a sequence number none of them."""
    def shown(lines, book="", form="fixed"):
        tokens = T.cobol_text.tokenize(T.cobol_text.read_lines("\n".join(lines), T._reference_format(T.Program(
            path="P.cob", text="\n".join(lines), source_format=form, header_end=0, flag_line=None, accept=("2023",), requires=(), in_suite=True,
            files=(T.Declared("BOOK.cpy", "BOOK.cpy", book.encode()),)))))
        return [t.text for t in tokens if t.kind in (T.cobol_text.NUMBER, T.cobol_text.ALPHANUMERIC)]
    free, perform = "       >>SOURCE FORMAT IS FREE", ["000100     PERFORM", "000200         DISPLAY 'A'", "000300     WHEN EC-SIZE"]
    after = ["      * A comment line.", "000600     DISPLAY 'D'."]
    expect.equal("END-PERFORM gives back the format its WHEN phrase kept", shown([*perform, free, "DISPLAY 'B'", "000500     END-PERFORM", *after]),
                 ["'A'", "'B'", "'D'"])
    expect.equal("the END-PERFORM of a PERFORM inside the handler does not", shown(
        [*perform, free, "PERFORM 2 TIMES", "DISPLAY 'B'", "END-PERFORM", "PERFORM P", "DISPLAY 'C'", "000500     END-PERFORM", *after]),
                 ["'A'", "2", "'B'", "'C'", "'D'"])
    expect.equal("nor one inside its library text, though the phrase of library text does", [
        shown([*perform, free, "COPY BOOK.", "DISPLAY 'C'", "000500     END-PERFORM", *after], "PERFORM UNTIL B\nCONTINUE\nEND-PERFORM\n"),
        shown([*perform, free, "COPY BOOK.", "       >>SOURCE FORMAT IS FIXED", *after], "           END-PERFORM\n")],
                 [["'A'", "'C'", "'D'"], ["'A'", "'D'"]])
    expect.equal("a POP after the COPY statement whose text has the PUSH", shown(
        ["           COPY BOOK.", free, "DISPLAY 'B'", ">>POP SOURCE FORMAT", *after], "       >>PUSH SOURCE FORMAT\n"), ["'B'", "'D'"])
    expect.equal("the WHEN phrases of an EVALUATE keep nothing", shown(
        ["           EVALUATE A WHEN 1", free, "DISPLAY 'B'", "END-EVALUATE", "PERFORM UNTIL B", "CONTINUE", "END-PERFORM", "DISPLAY 'C'"]),
                 ["1", "'B'", "'C'"])


def case_05_a_result_line_after_a_screen_is_one_operand_after_a_gap(expect):
    def refused(shown, screen="DISPLAY S-A", accept=("2002",), in_suite=False):
        text = "\n".join(["IDENTIFICATION DIVISION.", "PROGRAM-ID. P.", "DATA DIVISION.", "WORKING-STORAGE SECTION.",
                          "01 G.", "   05 R PIC X(3) VALUE 'ABC'.", "01 RESULT-LINE PIC X(60).",
                          "01 RESULT-GAP PIC X(60) VALUE ALL '*'.", "SCREEN SECTION.", "01 S-A.",
                          "   05 LINE 1 COLUMN 1 VALUE 'X'.", "PROCEDURE DIVISION.", screen, shown, "STOP RUN.", ""])
        return [(line, m.split(":")[0]) for _, line, m in T.read(T.Program(
            path="P.cob", text=text, source_format="free", header_end=0, flag_line=None, accept=accept, requires=(), in_suite=in_suite,
            files=())).refusals if "result line" in m]
    gap = "DISPLAY RESULT-GAP "
    two, three = [(14, "a DISPLAY of 2 operands")], [(14, "a DISPLAY of 3 operands")]
    bare = [(14, "a result line with no DISPLAY RESULT-GAP directly before it")]
    expect.equal("a line of a literal and an item is refused, in a test that is not in a suite and in one that is",
                 [refused(gap + "DISPLAY 'LINE ' R"), refused(gap + "DISPLAY 'LINE ' R", in_suite=True)], [two, two])
    expect.equal("... after an ACCEPT of a screen, and with a phrase after the operands",
                 [refused(gap + "DISPLAY 'LINE ' R", "ACCEPT S-A"), refused(gap + "DISPLAY '[' R ']' WITH NO ADVANCING")], [two, three])
    expect.equal("... whatever the operands are", [refused(gap + "DISPLAY " + o) for o in (
        "R OF G R", "R (1:2) R", "FUNCTION TRIM (R) R", "ALL 'A' R", "SPACE R", "5 R", "'A' & 'B' R")], [two] * 7)
    expect.equal("a line of one operand that no gap comes before is refused: the first one, the second of two after one gap, and one "
                 "with a statement between the gap and it",
                 [refused("DISPLAY R"), refused(gap + "DISPLAY R DISPLAY 'OK'"), refused(gap + "MOVE 'A' TO R DISPLAY R")], [bare] * 3)
    expect.equal("one operand after a gap is not: a literal, an item, a qualified or reference-modified name, a function, a "
                 "concatenation expression, the item a line is built in, and each of two lines",
                 [refused(s) for s in (
                     *(gap + "DISPLAY " + o for o in ("'OK'", "R", "R OF G", "R (1:2)", "FUNCTION TRIM (R)", "'A' & 'B'")),
                     "MOVE SPACES TO RESULT-LINE STRING 'LINE ' R DELIMITED BY SIZE INTO RESULT-LINE " + gap + "DISPLAY RESULT-LINE",
                     gap + "DISPLAY R. " + gap + "DISPLAY R")], [[]] * 8)
    expect.equal("the screen format of DISPLAY, with its phrases, writes no result line",
                 [refused("DISPLAY S-A AT LINE 1 COLUMN 2 END-DISPLAY"), refused("DISPLAY S-A")], [[], []])
    expect.equal("a test that shows no screen, and one refused at every edition, may write a line of several operands and no gap",
                 [refused("DISPLAY 'LINE ' R DISPLAY R", "CONTINUE"), refused("DISPLAY 'LINE ' R DISPLAY R", accept=())], [[], []])


def case_06_a_screen_no_run_displays_changes_no_comparison(expect):
    def read(screen):
        text = "\n".join(["IDENTIFICATION DIVISION.", "PROGRAM-ID. P.", "DATA DIVISION.", "SCREEN SECTION.", "01 S-A.",
                          "   05 LINE 1 COLUMN 1 VALUE 'X'.", "PROCEDURE DIVISION.", "MAIN-P.", "DISPLAY 'A' 'B'.", screen, ""])
        r = T.read(T.Program(path="P.cob", text=text, source_format="free", header_end=0, flag_line=None, accept=("2002",),
                             requires=(), in_suite=True, files=()))
        return r.comparison, ["result line" in m for _, _, m in r.refusals].count(True)
    expect.equal("a DISPLAY of a screen in a paragraph no run enters: the output is compared whole and its lines are free",
                 read("STOP RUN. NEVER-P. DISPLAY S-A."), (T.requires.EXACT, 0))
    expect.equal("the same DISPLAY where a run comes to it", read("DISPLAY S-A. STOP RUN."), (T.requires.RESULT_LINES, 1))


def case_07_an_extended_letter_is_free_on_the_marked_line_of_a_flagged_test(expect):
    """§2002:8.1.2.1 GR4a: a compiler without the letter diagnoses the word, at its line."""
    def refused(entry, flag_line=None, accept=(), requires=(), more="01 D PIC X."):
        text = "\n".join(["IDENTIFICATION DIVISION.", "PROGRAM-ID. P.", "DATA DIVISION.", "WORKING-STORAGE SECTION.", entry, more,
                          "PROCEDURE DIVISION.", "MAIN-P.", "STOP RUN.", ""])
        r = T.read(T.Program(path="P.cob", text=text, source_format="free", header_end=0, flag_line=flag_line, accept=accept,
                             requires=requires, in_suite=True, files=()))
        return [line for _, line, m in r.refusals if "extended letters" in m]
    pair = "01 CAF\u00c9 PIC X EXTERNAL. 01 caf\u00e9 PIC X EXTERNAL."
    expect.equal("on the marked line", refused(pair + " *> <<", flag_line=1), [])
    expect.equal("on another line of the flagged test", refused(pair + " *> <<", flag_line=1, more="01 \u00c9 PIC X."), [6])
    expect.equal("in an accepted test, once for each word", refused(pair, accept=("2002",)), [5, 5])
    expect.equal("in an accepted test that requires A.4.6", refused(pair, accept=("2014",), requires=("A.4.6",)), [])


def case_08_a_mark_is_spelled_for_the_format_in_effect_at_its_line(expect):
    def read(*lines, form="fixed", book=None):
        files = () if book is None else (T.Declared("B.cpy", "B.cpy", book.encode()),)
        r = T.read(T.Program(path="P.cob", text="\n".join(lines), source_format=form, header_end=0, flag_line=1, accept=(), requires=(),
                             in_suite=False, files=files))
        return r.marked_lines, [line for _, line, why in r.refusals if "where free form is in effect" in why]

    top, free, fixed = "       PROCEDURE DIVISION.", "       >>SOURCE FORMAT IS FREE", ">>SOURCE FORMAT IS FIXED"
    expect.equal("the fixed form's, in fixed form", read(top, "<<         STOP RUN."), ((2,), []))
    expect.equal("the fixed form's, where the text went over to free form", read(top, free, "<<         STOP RUN."), ((), [3]))
    expect.equal("the free form's there", read(top, free, "stop run. *> <<"), ((3,), []))
    expect.equal("on the directive's own line, which is still in fixed form", read(top, "<<     >>SOURCE FORMAT IS FREE"), ((2,), []))
    expect.equal("after the text went back", read(top, free, fixed, "<<         STOP RUN."), ((4,), []))
    expect.equal("after a POP gave the fixed form back", read(top, "       >>PUSH SOURCE FORMAT", free, ">>POP SOURCE FORMAT",
                                                              "<<         STOP RUN."), ((5,), []))
    expect.equal("after a library text in free form, whose format ends with it", read(top, "       COPY B.", "<<         STOP RUN.",
                                                                                   book="       >>SOURCE FORMAT IS FREE\ncontinue\n"), ((3,), []))
    expect.equal("a text that begins in free form", read("procedure division.", "<< stop run.", form="free"), ((), [2]))


def _read(text, *files, form="fixed", accept=(), flag_line=1, in_suite=False, units=(), stdin=None):
    return T.read(T.Program(path="F/P.cob", text=text, source_format=form, header_end=0, flag_line=flag_line, accept=accept, requires=(),
                            in_suite=in_suite, files=tuple(T.Declared(n, "F/" + n, c if isinstance(c, bytes) else c.encode()) for n, c in files),
                            units=units, stdin=stdin))


def case_10_a_site_in_a_library_text(expect):
    """§3.2: a site in a library text is found at that file's line or at the line of the COPY statement that brings it in."""
    head = ("       IDENTIFICATION DIVISION.\n       PROGRAM-ID. P.\n       DATA DIVISION.\n       WORKING-STORAGE SECTION.\n"
            "       01 N PIC 99.\n       PROCEDURE DIVISION.\n")
    text = head + "           COPY A.\n           COPY PLAIN.\n           COPY A.\n           STOP RUN.\n"
    inner = "<<         MOVE ALL \"12\" TO N.\n"
    r = _read(text, ("A.cpy", "           DISPLAY 1.\n           COPY B.\n"), ("B.cpy", inner), ("PLAIN.cpy", "           CONTINUE.\n"))
    expect.equal("the marked line of the text, and each COPY statement on the way to it",
                 (r.marked_lines, r.library_marks, r.copied_at, r.refusals), ((), {"B.cpy": [1]}, {"": [7, 9], "A.cpy": [2]}, []))
    expect.equal("the site is one statement, and holds the element the library line holds",
                 (r.marked_entries, r.marked_elements.get("2023")), (1, ["obsolete: F.2(2)"]))
    free = _read("procedure division.\ncopy a.\nstop run.\n", ("a.cpy", "continue\ndisplay 1 *> <<\n"), form="free")
    expect.equal("the mark is the one of the format in effect at the COPY statement", (free.library_marks, free.copied_at), ({"a.cpy": [2]}, {"": [2]}))
    wrong = _read("procedure division.\ncopy a.\nstop run.\n", ("a.cpy", "<< display 1\n"), form="free")
    expect.equal("the fixed form's mark in a text in free form is refused at its line, and marks nothing",
                 [(p, n) for p, n, _ in wrong.refusals], [("F/a.cpy", 1), ("F/P.cob", 1)])
    unused = _read(head + "           STOP RUN.\n", ("B.cpy", inner))
    expect("a mark in a text the program does not copy marks nothing", [m for _, _, m in unused.refusals if "it marks no line" in m], unused.refusals)
    letter = _read("identification division.\nprogram-id. p.\ndata division.\nworking-storage section.\ncopy a.\nprocedure division.\nstop run.\n",
                   ("a.cpy", "01 \u00c9 pic x. *> <<\n01 \u00c8 pic x.\n"), form="free", in_suite=True)
    expect.equal("an extended letter is free on the marked line of a library text", [n for _, n, m in letter.refusals if "extended letters" in m], [2])


def case_12_a_mark_for_a_line_that_holds_no_comment(expect):
    """§3.2: a comment line that is a mark marks the next line, which can end with a floating literal continuation indicator."""
    head = "data division.\nworking-storage section.\n"
    r = _read(head + "*> <<\n01 y pic x(4) value \"\"-\n    \"ABCD\".\n", form="free")
    expect.equal("the line after it, one entry", (r.marked_lines, r.marked_entries, r.refusals), ((4,), 1, []))
    for name, after in (("a blank line", "\n"), ("a comment line", "*> text\n"), ("the end", "")):
        r = _read(head + "*> <<\n" + after, form="free")
        expect(f"followed by {name} it is refused", [n for _, n, m in r.refusals if "of its own" in m] == [3] and not r.marked_lines, r.refusals)
    fixed = _read("       DATA DIVISION.\n      *> <<\n       01 Y PIC X.\n")
    expect.equal("in fixed form a comment is no mark", fixed.marked_lines, ())


def case_11_the_placeholders_of_the_declared_files(expect):
    """§3.3: each declared file that holds a placeholder is staged as the text it is."""
    text = ("       IDENTIFICATION DIVISION.\n       PROGRAM-ID. P.\n       ENVIRONMENT DIVISION.\n       CONFIGURATION SECTION.\n"
            "       SPECIAL-NAMES.\n           COPY NAMES.\n       PROCEDURE DIVISION.\n           STOP RUN.\n")
    names = "           LOCALE L IS SUITE-LOCALE. *> SUITE-SWITCH\n"
    r = _read(text, ("NAMES.cpy", names), ("UNIT.cob", names), ("D.dat", "SUITE-SWITCH"), ("E.dat", "SUITE-SWITCHES"), ("N.dat", b"\xff\x00"),
              units=("UNIT.cob",), stdin=T.Declared("IN.txt", "F/IN.txt", b"suite-locale"), accept=("2002",), flag_line=None, in_suite=True)
    expect.equal("a library text in its format, a separate unit in the test's, any other file and the standard input as data", r.placeholders_in,
                 {"NAMES.cpy": ["fixed", "SUITE-LOCALE"], "UNIT.cob": ["fixed", "SUITE-LOCALE"], "D.dat": ["data", "SUITE-SWITCH"],
                  "IN.txt": ["data", "SUITE-LOCALE"]})
    expect.equal("the lint accepts a placeholder in its place in a library text", r.refusals, [])
    after = _read("       >>SOURCE FREE\ncopy names.\n", ("names.cpy", "locale l is suite-locale\n"))
    expect.equal("the format is the one in effect at the COPY statement", after.placeholders_in, {"names.cpy": ["free", "SUITE-LOCALE"]})
    wide = _read(text, ("NAMES.cpy", names.encode("utf-16")))
    expect.equal("a placeholder in a UTF-16 text is refused", [p for p, _, m in wide.refusals if "UTF-16" in m], ["F/NAMES.cpy"])


def case_09_a_test_that_runs_nowhere_has_no_output_to_judge(expect):
    """§3.3: a flagged test accepted at no edition is refused for its text and never for what a run would show."""
    def refused(data, statement, accept=(), environment=()):
        text = "\n".join(["IDENTIFICATION DIVISION.", "PROGRAM-ID. P.", *environment, "DATA DIVISION.", "WORKING-STORAGE SECTION.",
                          *data, "PROCEDURE DIVISION.", "P1.", f"{statement} *> <<", "STOP RUN.", ""])
        r = T.read(T.Program(path="P.cob", text=text, source_format="free", header_end=0, flag_line=1, accept=accept, requires=(),
                             in_suite=True, files=()))
        return [m for _, _, m in r.refusals + r.written_out]

    x, y, g = "01 X PIC X(3) VALUE 'ABC'.", "01 Y PIC X(3) VALUE 'ABD'.", "01 G. 02 C PIC S9(4) COMP. 02 R REDEFINES C PIC XX."
    runs = {
        "DISPLAY of a pointer": (["01 P USAGE POINTER."], "DISPLAY P"),
        "DISPLAY of an object reference": (["01 O USAGE OBJECT REFERENCE."], "DISPLAY O"),
        "DISPLAY of a number": (["01 N PIC S9 VALUE 1."], "DISPLAY N"),
        "DISPLAY UPON a name no paragraph specifies": ([x], "DISPLAY X UPON NOWHERE-NAMED"),
        "the bytes of another description": ([g, x], "MOVE 'AB' TO R MOVE C TO X"),
        "a place in the native sequence": (["01 N PIC 9(3)."], "MOVE FUNCTION ORD('A') TO N"),
        "an order of the native sequence": ([x, y], "IF X < Y CONTINUE END-IF"),
        "an item nothing gave a value": (["01 U PIC X.", x], "MOVE U TO X"),
    }
    for name, (data, statement) in runs.items():
        expect(f"{name}: an accepted test is refused", len(refused(data, statement, ("2002",))) > 0, name)
        expect.equal(f"{name}: a test that runs nowhere is not", refused(data, statement), [])
    special = ("ENVIRONMENT DIVISION.", "CONFIGURATION SECTION.", "SPECIAL-NAMES.")
    expect.equal("a CLASS clause's range of the native character set, in the two", [len(refused([x], "CONTINUE", a, (
        *special, "CLASS C IS '0' THRU 'Z'."))) for a in (("2002",), ())], [1, 0])
    rules_of_the_text = {
        "a name of the implementor's written out": ([x], "CONTINUE", (*special, "LOCALE L IS 'en-US'.")),
        "an extended letter": (["01 \u00c9 PIC X."], "CONTINUE", ()),
        "a THRU range, whose order is a syntax rule": (["01 V PIC X.", "88 V-A VALUE 'a' THRU '1'."], "CONTINUE", ()),
    }
    for name, (data, statement, environment) in rules_of_the_text.items():
        expect.equal(f"{name}: refused in both", [len(refused(data, statement, a, environment)) for a in (("2002",), ())], [1, 1])


def case_03_an_unusable_store_changes_only_the_time(expect):
    path = scratch_dir("readings-") / "s.sqlite"
    path.write_bytes(b"this is no database, whatever its name says" * 40)
    said = io.StringIO()
    with contextlib.redirect_stderr(said):
        store = T.Store(path)
        read = store.reading(PROGRAM)
        store.close()
    expect.equal("the program is read", read, T.read(PROGRAM))
    expect.equal("the store's failure is said", "not usable" in said.getvalue(), True)


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
