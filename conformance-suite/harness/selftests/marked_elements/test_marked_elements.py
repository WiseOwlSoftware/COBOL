#!/usr/bin/env python3
"""The archaic and obsolete elements of a marked line (marked_elements.py): every entry of the four standing lists is written or its
absence explained, each is found where it stands, and a word of the same spelling elsewhere is none."""
import json
import sys
from pathlib import Path

import selftest_cases
from standard_streams import ensure_utf8

T = selftest_cases.subject(__file__)   # conformance-suite/harness/marked_elements.py

HEAD = ["IDENTIFICATION DIVISION.", "PROGRAM-ID. P."]


def _held(*text, form="free"):
    """The elements of the lines of `text` that open with `<<`."""
    marked = [i for i, ln in enumerate(text, 1) if ln.startswith("<<")]
    lines = T.cobol_text.read_lines("\n".join("  " + ln[2:] if ln.startswith("<<") else ln for ln in text), form)
    return T.holds(lines, T.cobol_text.tokenize(lines), marked, range(1, len(text) + 1) if form == "fixed" else ())


def _data(*entry):
    return _held(*HEAD, "DATA DIVISION.", "WORKING-STORAGE SECTION.", *entry, "PROCEDURE DIVISION.", "STOP RUN.")


def _run(*statement):
    return _held(*HEAD, "PROCEDURE DIVISION.", *statement, "STOP RUN.")


def case_01_every_entry_of_the_lists_is_answered_for(expect):
    docs = Path(T.__file__).resolve().parents[2] / "docs" / "rearchitecture"
    for edition, year in (("85", 1985), ("2002", 2002), ("2014", 2014), ("2023", 2023)):
        lists = json.loads((docs / f"spec-element-standing-{year}.json").read_text(encoding="utf-8"))["lists"]
        named = {f"{of['standing']}: {of['list']}({e['n']})" for of in lists for e in of["entries"]}
        expect.equal(f"{edition}", set(T.ELEMENTS[edition]) | {n for e, n in T.NOT_WRITTEN if e == edition}, named)


def case_02_the_validate_facility_is_obsolete_at_2023_alone(expect):
    facility = {"2023": ["obsolete: F.2(5)"]}
    for clause in ("CLASS IS NUMERIC", "DEFAULT IS 1", "DESTINATION IS B", "INVALID WHEN A = 1", "PRESENT WHEN B = 1", "VAL-STATUS IS B"):
        expect.equal(clause, _data(f"<<01 A PIC 9 {clause}.", "01 B PIC 9."), facility)
    expect.equal("a content-validation entry", _data("01 A PIC 9.", "<<88 C VALUE 1 IS VALID."), facility)
    expect.equal("a clause on another line of the marked entry", _data("<<01 A PIC 9", "   DEFAULT IS 1."), facility)
    expect.equal("the entry beside it", _data("<<01 A PIC 9.", "01 B PIC 9 DEFAULT IS 1."), {})
    expect.equal("the statement", _run("<<VALIDATE A"), facility)
    expect.equal("a class of SPECIAL-NAMES", _held(*HEAD, "ENVIRONMENT DIVISION.", "CONFIGURATION SECTION.", "SPECIAL-NAMES.",
                                                   "<<    CLASS C IS \"A\"."), {})
    expect.equal("INVALID KEY of a READ", _run("<<READ F INVALID KEY CONTINUE"), {})
    expect.equal("PRESENT WHEN of a report", _held(*HEAD, "DATA DIVISION.", "REPORT SECTION.", "<<01 A PIC 9 PRESENT WHEN B = 1."), {})


def case_03_statements(expect):
    expect.equal("NEXT SENTENCE", _run("<<IF A = 1 NEXT SENTENCE END-IF"),
                 {"2002": ["archaic: G.1(3)"], "2014": ["archaic: F.1(3)"], "2023": ["archaic: F.1(2)"]})
    expect.equal("EXIT PROGRAM", _run("<<EXIT PROGRAM"), {"2023": ["archaic: F.1(1)"]})
    expect.equal("the statement before it on the marked line's own", _run("<<CONTINUE", "EXIT PROGRAM"), {})
    expect.equal("ON OVERFLOW of CALL", _run("<<CALL \"X\" ON OVERFLOW CONTINUE"), {"2002": ["archaic: G.1(4)"], "2014": ["archaic: F.1(4)"]})
    expect.equal("ON OVERFLOW of STRING", _run("<<STRING A DELIMITED BY SIZE INTO B ON OVERFLOW CONTINUE"), {})
    expect.equal("STOP with a literal", _run("<<STOP \"A\""), {"85": ["obsolete: C.1(16)"]})
    for literal in ("1", "-1", "+1", "ALL \"X\"", "ALL ZERO", "SPACE", "QUOTE"):
        expect.equal(f"STOP {literal}", _run(f"<<STOP {literal}")["85"], ["obsolete: C.1(16)"])
    expect.equal("STOP RUN", _run("<<STOP RUN"), {})
    expect.equal("STOP RUN in a sentence of its own", _run("<<STOP RUN."), {})
    expect.equal("GO TO without a procedure-name", _run("<<GO TO."), {"85": ["obsolete: C.1(14)"]})
    expect.equal("GO TO with one", _run("<<GO TO P-1."), {})
    expect.equal("ALL digits", _data("01 A PIC 99.", "PROCEDURE DIVISION.", "<<MOVE ALL \"12\" TO A."), 
                 {"85": ["obsolete: C.1(2)"], "2002": ["archaic: G.1(2)"], "2014": ["archaic: F.1(2)"], "2023": ["obsolete: F.2(2)"]})
    expect.equal("QUOTE", _data("01 A PIC 99.", "PROCEDURE DIVISION.", "<<MOVE QUOTE TO A."), {"2002": ["archaic: G.1(2)"], "2014": ["obsolete: F.2(3)"]})
    expect.equal("the FLAG-02 directive, after PICTURE too", (_run("<<>>FLAG-02 OFF"), _data("01 A PIC", "<<>>FLAG-02 OFF", "X.")),
                 ({"2023": ["obsolete: F.2(1)"]},) * 2)


def case_04_text_manipulation(expect):
    words = {"2002": ["archaic: G.1(5)"], "2014": ["archaic: F.1(5)"]}
    expect.equal("a word in the REPLACING phrase", _data("<<COPY C REPLACING A BY ==B==."), words)
    expect.equal("a word after BY", _data("<<COPY C REPLACING ==A== BY B."), words)
    expect.equal("pseudo-text and literals", _data("<<COPY C REPLACING ==A== BY ==B== \"C\" BY \"D\"."), {})
    expect.equal("a word of the communication facility inside pseudo-text", _data("<<REPLACE LEADING ==A== BY ==CD==."), {})


def case_05_the_indicator_area(expect):
    top = ["       " + ln for ln in (*HEAD, "PROCEDURE DIVISION.")]
    literal = {"2023": ["obsolete: F.2(4)"]}
    expect.equal("a continued literal", _held(*top, "           DISPLAY \"AB", "<<    -    \"CD\".", form="fixed"), literal)
    expect.equal("the line it continues", _held(*top, "<<         DISPLAY \"AB", "      -    \"CD\".", form="fixed"), literal)
    expect.equal("a continued word", _held(*top, "           DISP", "<<    -    LAY A.", form="fixed"),
                 {"2002": ["archaic: G.1(1)"], "2014": ["archaic: F.1(1)"], **literal})
    expect.equal("a debugging line", _held(*top, "<<    D    DISPLAY A.", form="fixed"),
                 {"85": ["obsolete: C.1(18)"], "2002": ["obsolete: G.2(2)"]})
    floating = {"2002": ["obsolete: G.2(2)"]}
    for name, held in (("free form", _run("<<  >>D DISPLAY A")), ("fixed form", _held(*top, "<<         >>d DISPLAY A.", form="fixed"))):
        expect.equal(f"a floating debugging indicator in {name}", {e: n for e, n in held.items() if e != "85"}, floating)
    after_text = _held(*top, '<<         DISPLAY "A" >>D DISPLAY "B".', form="fixed")
    expect.equal("a floating debugging indicator after text", {e: n for e, n in after_text.items() if e != "85"}, floating)
    expect.equal("its characters in a literal", _held(*top, '<<         DISPLAY "A >>D B".', form="fixed"), {})
    expect.equal("another directive", _run("<<>>DEFINE A AS 1"), {})


def case_06_the_entries_of_marked_lines(expect):
    def count(*marked):
        lines = T.cobol_text.read_lines("\n".join([*HEAD, "DATA DIVISION.", "WORKING-STORAGE SECTION.", "01 A", "PIC X.", "01 B PIC X."]), "free")
        return T.entries(T.cobol_text.tokenize(lines), marked)
    expect.equal("two lines of one entry; two entries", (count(5, 6), count(5, 7)), (1, 2))


def case_07_a_move_of_a_figurative_constant_to_a_numeric_item(expect):
    def move(operand, to="N"):
        return _held(*HEAD, "ENVIRONMENT DIVISION.", "CONFIGURATION SECTION.", "SPECIAL-NAMES.", "    SYMBOLIC CHARACTERS SC IS 49.",
                     "DATA DIVISION.", "WORKING-STORAGE SECTION.", "01 N PIC 9V9.", "01 X PIC X(4).", "01 G.", "   02 E PIC Z9.",
                     "PROCEDURE DIVISION.", f"<<MOVE {operand} TO {to}", "STOP RUN.")
    archaic = {"2002": ["archaic: G.1(2)"], "2014": ["archaic: F.1(2)"]}
    for operand in ("SPACE", "SPACES", "ALL SPACES", "HIGH-VALUE", "ALL LOW-VALUES", "SC"):
        expect.equal(operand, move(operand), archaic)
    expect.equal("ALL of a literal", move("ALL \"AB\""), {"85": ["obsolete: C.1(2)"], **archaic})
    expect.equal("ALL of a symbolic character", move("ALL SC"), {**archaic, "2023": ["obsolete: F.2(2)"]})
    expect.equal("ALL in INSPECT and UNSTRING, a word of the format", [_run(s) for s in (
        "<<INSPECT X REPLACING ALL \"AB\" BY \"CD\"", "<<UNSTRING X DELIMITED BY ALL \"AB\" INTO Y")], [{}, {}])
    expect.equal("QUOTES", move("QUOTES"), {"2002": ["archaic: G.1(2)"], "2014": ["obsolete: F.2(3)"]})
    for operand in ("ZERO", "ALL ZEROS", "X", "\"AB\""):
        expect.equal(f"{operand} is none", move(operand), {})
    for operand in ("SPACES", "QUOTE", "ALL SC"):
        expect.equal(f"{operand} to items that are not numeric", move(operand, "X G E OF G"), {})
    expect.equal("SPACES to a name nothing declares", move("SPACES", "Q"), {})
    for to, held in (("X", {}), ("X E", {"85": ["obsolete: C.1(2)"]}), ("G", {})):
        expect.equal(f"ALL of a literal to {to}", move("ALL \"AB\"", to), held)
    expect.equal("one numeric receiver of several", move("SPACES", "X N"), archaic)


def case_08_the_communication_facility(expect):
    obsolete = {"2002": ["obsolete: G.2(1)"]}
    for statement in ("ACCEPT C-1 MESSAGE COUNT", "ACCEPT C-1 COUNT", "ENABLE INPUT C-1", "RECEIVE C-1 MESSAGE INTO A"):
        expect.equal(statement, _run("<<" + statement), obsolete)
    expect.equal("an ACCEPT that is none", _run("<<ACCEPT A FROM DATE"), {})


def case_09_directives(expect):
    for word in ("PUSH", "POP"):
        expect.equal(f"{word} of FLAG-02", _run(f"<<>>{word} FLAG-02"), {"2023": ["obsolete: F.2(1)"]})
        expect.equal(f"{word} of another", _run(f"<<>>{word} TURN"), {})


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
