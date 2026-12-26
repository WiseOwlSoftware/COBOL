#!/usr/bin/env python3
"""The text the lint reads after COPY REPLACING and REPLACE (DESIGN-conformance-suite.md section 3.3, kb/Work PB3178): a
separator period inside pseudo-text does not end the statement (§1985:XII.2.2 format; pseudo-text holds any text words)."""
import json
import sys
from pathlib import Path

import selftest_cases
from standard_streams import ensure_utf8

T = selftest_cases.subject(__file__)   # conformance-suite/harness/cobol_source.py
import cobol_text  # noqa: E402  (this directory's: the reference format, tokens, COPY and REPLACE text)

HEAD = ["       DATA DIVISION.", "       WORKING-STORAGE SECTION.", "       01 N PIC 9.", "       PROCEDURE DIVISION.",
        "       P1."]


def _toks(*lines):
    return cobol_text.tokenize(cobol_text.read_lines("\n".join(lines), "fixed"))


def _operands(tokens):
    return [i.operand for i in T.display_issues(tokens)]

def _issues(data, *shows, environment=()):
    """The operands refused in a one-unit program with `data` and one DISPLAY per `shows` item."""
    return _operands(_toks("       IDENTIFICATION DIVISION.", "       PROGRAM-ID. P.", *environment, "       DATA DIVISION.",
                           *data, "       PROCEDURE DIVISION.", *("           DISPLAY " + s for s in shows),
                           "           STOP RUN."))


def _order_reads(tokens):
    """The operands of every read of an order the lint refuses, a function's or a statement's, in the order they are written."""
    return [i.operand for i in sorted(T.collating_issues(tokens) + T.ordering_issues(tokens), key=lambda i: i.line)]


def _data(*lines):
    return [t for u in T.source_units(_toks("       IDENTIFICATION DIVISION.", "       PROGRAM-ID. P.",
                                            "       DATA DIVISION.", "       WORKING-STORAGE SECTION.", *lines)) for t in u.data]



def case_char_reads_the_characters_a_placeholder_promises(expect):
    """A program that writes a placeholder whose promise is about the characters CHAR gives reads them by CHAR; ORD there, and CHAR
    beside any other placeholder, read a place the program does not fix."""
    def found(placeholder, statement):
        return [i.operand for i in T.collating_issues(_toks(
            "       IDENTIFICATION DIVISION.", "       PROGRAM-ID. P.", "       ENVIRONMENT DIVISION.",
            "       CONFIGURATION SECTION.", "       SPECIAL-NAMES.", f"           LOCALE LP IS {placeholder}.", "       DATA DIVISION.",
            "       WORKING-STORAGE SECTION.", "       01 C PIC X.", "       01 R PIC 9(9).", "       PROCEDURE DIVISION.",
            f"           {statement}.", "           STOP RUN."))]
    expect.equal("CHAR beside the placeholder, ORD beside it, and CHAR beside another",
                 [found("SUITE-PARTIAL-LC-COLLATE", "MOVE FUNCTION CHAR (R) TO C"),
                  found("SUITE-PARTIAL-LC-COLLATE", "MOVE FUNCTION ORD (C) TO R"),
                  found("SUITE-LOCALE", "MOVE FUNCTION CHAR (R) TO C")], [[], ["FUNCTION ORD"], ["FUNCTION CHAR"]])


def case_a_concatenation_expression_is_judged_operand_by_operand(expect):
    data = ("       WORKING-STORAGE SECTION.", "       01 X PIC X.")
    expect.equal("alphanumeric operands and figurative constants pass", _issues(data, '"A" & "B" & SPACE X.', 'N"A" & N"B".'),
                 ['N"A"', 'N"B"'])


def case_a_constant_name_is_judged_by_its_literal(expect):
    """§2002:13.9.3 GR1, GR2."""
    data = ("       WORKING-STORAGE SECTION.", '       01 A CONSTANT AS "A" & "B".', "       01 B CONSTANT GLOBAL AS A.",
            "       01 N CONSTANT AS 5 + 1.", "       01 L CONSTANT AS LENGTH OF X.", "       01 F CONSTANT FROM CV.",
            '       01 T CONSTANT AS B"1".', "       01 X PIC X.")
    expect.equal("an alphanumeric literal, itself or through another constant-name, is portable",
                 _issues(data, "A.", "B.", "N.", "L.", "F.", "T."), ["N", "L", "F", "T"])


def case_a_copy_statement_names_the_library_its_of_or_in_phrase_gives(expect):
    # §1985:XII.2.2: COPY text-name-1 [{OF|IN} library-name-1] [REPLACING ...]
    cp = _toks(*HEAD, "           COPY T1 OF LIBA.", "           COPY T2 IN LIBB REPLACING ==X== BY ==Y==.", "           COPY T3.",
               "           STOP RUN.")
    got = [(c.name, c.library, c.replacing) for c in cobol_text.copy_statements(cp)]
    expect.equal("OF and IN give the library as written, a COPY with neither gives none", got,
                 [("T1", "LIBA", False), ("T2", "LIBB", True), ("T3", None, False)])


def case_a_directive_line_is_no_program_text(expect):
    toks = T.without_directives(_toks("       DATA DIVISION.", "       WORKING-STORAGE SECTION.", "       >>LISTING OFF",
                                      '       01 X PIC X VALUE "A".', "       PROCEDURE DIVISION.", "           DISPLAY X."))
    expect.equal("the entry after a directive keeps its description", _operands(toks), [])


def case_a_floating_debug_indicator_begins_a_debugging_line(expect):
    """§2002:6.3.4 p1: `>>D` is an indicator, so what follows it is the program text of a debugging line, a COPY among it."""
    toks = _toks("       >>D COPY T1.", "       >>DEFINE K AS 1")
    expect.equal("the indicator is no token", [t.text for t in toks], ["COPY", "T1", ".", "DEFINE", "K", "AS", "1"])
    expect.equal("its COPY is a COPY statement", [c.name for c in cobol_text.copy_statements(toks)], ["T1"])


def case_a_function_the_repository_names_needs_no_function_word(expect):
    """§2002:12.2.7.3 GR13."""
    data = ("       WORKING-STORAGE SECTION.", "       01 X PIC X.")
    repository = ("       ENVIRONMENT DIVISION.", "       CONFIGURATION SECTION.", "       REPOSITORY.")
    shows = ("UPPER-CASE (X).", "LENGTH (X).", "MAX (1 2).")
    expect.equal("ALL INTRINSIC", _issues(data, *shows, environment=(*repository, "           FUNCTION ALL INTRINSIC.")),
                 ["FUNCTION LENGTH", "FUNCTION MAX"])
    expect.equal("the named ones alone", _issues(data, *shows, environment=(
        *repository, "           FUNCTION F1 FUNCTION UPPER-CASE LENGTH INTRINSIC.")), ["FUNCTION LENGTH", "MAX"])
    expect.equal("none without a specifier", _issues(data, *shows), ["UPPER-CASE", "LENGTH", "MAX"])


def case_a_kept_reference_format_comes_back(expect):
    """§2023:7.3.22, §2023:7.3.20: PUSH SOURCE keeps the reference format and POP SOURCE gives it back; §2002:7.2.18.2 GR3: a
    library text begins in the format in effect at its COPY statement."""
    text = "       >>PUSH SOURCE\n       >>SOURCE FORMAT FREE\nDISPLAY X.\n>>POP SOURCE\n      *no text\n"
    expect.equal("the lines after the POP are fixed form again",
                 [ln.kind for ln in cobol_text.read_lines(text, "fixed")][3:5], ["comment", "comment"])
    expect.equal("the format at each line", [cobol_text.format_at(text, cobol_text.ReferenceFormat("fixed"), n).name for n in (1, 3, 5)], ["fixed", "free", "fixed"])


def case_a_literal_continued_with_a_floating_indicator_is_one_literal(expect):
    """§2002:6.1.2, 6.2.4 SR2, 6.3.1 p2: the hyphen after the closing quotation symbol continues the literal, across comment
    and blank lines (6.2.4 p8, 6.3.1 p4), in both forms, and never reads as an operator."""
    fixed = _toks(*HEAD, '           DISPLAY "AB"-  ', "      * a comment", "", '               "CD"-', "      *> another",
                  '      D        "EF" "G"', "           STOP RUN.")
    expect.equal("fixed form", [t.text for t in fixed if t.kind == cobol_text.ALPHANUMERIC], ['"ABCDEF"', '"G"'])
    expect.equal("no operand of the DISPLAY is refused", _operands(fixed), [])
    free = cobol_text.tokenize(cobol_text.read_lines(
        "PROCEDURE DIVISION.\nDISPLAY 'IT'-\n\n*> between\n  'S' N'X'-\n'Y'\nSTOP RUN.\n", "free"))
    expect.equal("free form, a national literal too", [t.text for t in free if t.text[-1] == "'"], ["'ITS'", "N'XY'"])
    held = _toks('           DISPLAY "A', "", '      -    "B".')
    expect.equal("a blank line leaves a fixed-form literal open", [t.text for t in held], ["DISPLAY", '"AB"', "."])


def case_a_portable_computer_name_is_the_suite_placeholder(expect):
    # PB7151: the formation of a computer-name is the implementor's at every edition, so a portable test writes the one
    # word every adapter declares a name for, and any other word in the slot is refused.
    expect.equal("a computer-name of the test's own is refused in both paragraphs",
                 _system_issues(("85",), _CONFIGURATION, "       SOURCE-COMPUTER. IBM-370.",
                                "       OBJECT-COMPUTER. IBM-370 MEMORY SIZE 8 WORDS."),
                 [("SOURCE-COMPUTER IBM-370", 5), ("OBJECT-COMPUTER IBM-370", 6)])
    expect.equal("the placeholder, in any case, is accepted",
                 _system_issues(("85",), _CONFIGURATION, "       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.",
                                "       OBJECT-COMPUTER. suite-computer."), [])
    expect.equal("at 85 a later paragraph's name in the slot is a computer-name",
                 _system_issues(("85",), _CONFIGURATION, "       SOURCE-COMPUTER. REPOSITORY."),
                 [("SOURCE-COMPUTER REPOSITORY", 5)])
    expect.equal("from 2002 the computer-name may be omitted", _system_issues(
        ("2002", "2014", "2023"), _CONFIGURATION, "       SOURCE-COMPUTER. WITH DEBUGGING MODE.",
        "       OBJECT-COMPUTER. PROGRAM COLLATING SEQUENCE IS NATIVE."), [])
    expect.equal("the placeholder anywhere but the slot is refused",
                 _system_issues(("85",), data=("       WORKING-STORAGE SECTION.", "       01 SUITE-COMPUTER PIC X.")),
                 [("SUITE-COMPUTER", 6)])
    both = (_CONFIGURATION, "       SOURCE-COMPUTER. SUITE-COMPUTER.")
    data = ("       WORKING-STORAGE SECTION.", "       01 SUITE-COMPUTER PIC X.")
    expect.equal("the word may also be a user-defined word (§1985:IV.4.2.2.1 SR1b, §2002:8.3.1.1 SR4)",
                 [_system_issues(editions, *both, data=data) for editions in (("85",), ("2002",), ("85", "2002"))], [[], [], []])


def case_a_relation_of_literals_is_judged_at_the_oldest_edition_held(expect):
    # §2002:8.8.4.1.1, §2014:8.8.4.1.1, §2023:8.8.4.2.1: "A relation condition shall contain at least one reference to an
    # operand that is not a literal"; an arithmetic expression is an operand that is not a literal.
    def cited(editions, statement):
        toks, _ = _relation_program(statement)
        return [i.why.split('" (')[1].split(")")[0] for i in T.relation_of_literals_issues(toks, editions)]
    literal = "           IF 1 = 1" + _Y
    expect.equal("1985 gives the 1985 sentence even when later editions are held too",
                 cited(("85", "2002", "2023"), literal), ["§1985:VI.6.3.1.1"])
    for edition, clause in (("2002", "§2002:8.8.4.1.1"), ("2014", "§2014:8.8.4.1.1"), ("2023", "§2023:8.8.4.2.1")):
        expect.equal(f"{edition} gives its own sentence", cited((edition,), literal), [clause])
    expect.equal("from 2002 an arithmetic expression of literals is an operand that is not a literal",
                 cited(("2002", "2014", "2023"), "           IF 2 * 2 = 4" + _Y), [])
    expect.equal("a test accepted at no edition is judged at none", cited((), literal), [])

def case_a_relation_of_literals_is_no_1985_program(expect):
    # §1985:VI.6.3.1.1: "The relation condition must contain at least one reference to a variable."
    rel, none = "relation condition", []
    expect.equal("two literals, a figurative constant and a literal, two figuratives, ALL and a signed number",
                 _relation_issues(("85",), "           IF 1 = 1" + _Y, '           IF "A" = SPACE' + _Y,
                                  "           IF ZERO = ZERO" + _Y, '           IF ALL "AB" NOT = "ABAB"' + _Y,
                                  "           IF -1 < +2" + _Y, "           IF 1 IS LESS THAN OR EQUAL TO 2" + _Y,
                                  "           PERFORM UNTIL 1 = 1 STOP RUN END-PERFORM."),
                 [(1, rel), (2, rel), (3, rel), (4, rel), (5, rel), (6, rel), (7, rel)])
    expect.equal("at 1985 an arithmetic expression of literals references no variable, with or without parentheses",
                 _relation_issues(("85",), "           IF 2 * 2 = 4" + _Y, "           IF (1 + 1) = 2" + _Y),
                 [(1, rel), (2, rel)])
    expect.equal("a data item, a subscripted item, a reference-modified item or a function on either side is a variable",
                 _relation_issues(("85",), "           IF N = 1" + _Y, "           IF 1 = N" + _Y,
                                  "           IF TE (1) = 1" + _Y, '           IF TX (1:2) = "AB"' + _Y,
                                  "           IF 1 = FUNCTION LENGTH (TX)" + _Y, "           IF N + 1 > 2 AND < 4" + _Y,
                                  "           COMPUTE N = 1 + 1."), none)
    expect.equal("an abbreviated condition's inserted subject is a literal when the written one is",
                 _relation_issues(("85",), "           IF 1 = N OR 2" + _Y, "           IF N = 1 OR 2" + _Y),
                 [(1, "abbreviated relation condition")])
    expect.equal("a symbolic-character is a figurative constant, in either operand",
                 _relation_issues(("85",), '           IF SB = "B"' + _Y, "           IF N = SB" + _Y,
                                  environment=("       ENVIRONMENT DIVISION.", "       CONFIGURATION SECTION.",
                                               "       SPECIAL-NAMES.", "           SYMBOLIC CHARACTERS SB IS 67.")),
                 [(1, rel)])
    expect.equal("the statements a run does not execute are read too",
                 _relation_issues(("85",), "           STOP RUN.", "           IF 1 = 2" + _Y), [(2, rel)])

def case_a_sign_condition_of_literals_is_no_1985_program(expect):
    # §1985:VI.6.3.1.5: "Arithmetic-expression-1 must contain at least one reference to a variable."
    sign = "sign condition"
    expect.equal("a literal and an arithmetic expression of literals, with IS and NOT",
                 _relation_issues(("85",), "           IF 3 IS POSITIVE" + _Y, "           IF 0 IS NOT ZERO" + _Y,
                                  "           IF 2 * 2 NEGATIVE" + _Y), [(1, sign), (2, sign), (3, sign)])
    expect.equal("an item, a class condition and a relation to ZERO are no sign condition of literals",
                 _relation_issues(("85",), "           IF N IS POSITIVE" + _Y, "           IF N IS NOT ZERO" + _Y,
                                  "           IF TX IS NUMERIC" + _Y, "           IF N = ZERO" + _Y), [])
    expect.equal("the later editions have no sign-condition sentence",
                 _relation_issues(("2002", "2014", "2023"), "           IF 3 IS POSITIVE" + _Y), [])


def case_blank_when_zero_makes_a_numeric_item_numeric_edited(expect):
    # §1985:VI.5.4.4 GR2: "the category of the item is considered to be numeric edited"; §2023:13.18.8.4 GR2: "defines the item as numeric-edited"
    ws = ["       WORKING-STORAGE SECTION.", "       01 B1 PIC 9(3) BLANK WHEN ZERO.", "       01 B2 PIC 99V9 BLANK ZERO.",
          "       01 B3 PIC S99 SIGN LEADING SEPARATE BLANK WHEN ZERO.", "       01 N PIC 999."]
    expect.equal("only the item without the clause is refused", _issues(ws, "B1", "B2", "B3", "N"), ["N"])
    expect.equal("no BLANK WHEN ZERO item is offered to the rewrite", sorted(T.editable_items(
        [t for u in T.source_units(_toks("       IDENTIFICATION DIVISION.", "       PROGRAM-ID. P.",
                                         "       DATA DIVISION.", *ws)) for t in u.data])), ["N"])


def case_cd_clauses_define_items_with_the_standard_pictures(expect):
    cd = ["       COMMUNICATION SECTION.", "       CD C FOR INPUT", "           SYMBOLIC QUEUE IS Q", "           MESSAGE COUNT IS MC",
          "           STATUS KEY IS SK", "           TEXT LENGTH IS TL.", "       CD O FOR OUTPUT", "           ERROR KEY IS EK",
          "           SYMBOLIC DESTINATION IS SD."]
    expect.equal("XIV.2.2.4 pictures: X(12), 9(6), XX, 9(4), X, X(12): only the counts are numeric",
                 _issues(cd, "Q", "MC", "SK", "TL", "EK", "SD"), ["MC", "TL"])


def case_cd_second_option_names_follow_the_implicit_order(expect):
    cd = ["       COMMUNICATION SECTION.", "       CD C FOR INITIAL I-O MD MT ST TL EK SK."]
    expect.equal("an I-O CD's series is date, time, terminal, text length, end key, status key",
                 _issues(cd, "MD", "MT", "ST", "TL", "EK", "SK"), ["MD", "MT", "TL"])


def case_class_clause_range_of_characters_is_the_native_sets(expect):
    # §1985:VI.4.5.4 GR10: a THRU range of a CLASS clause is "the contiguous characters in the native character set", which no
    # PROGRAM COLLATING SEQUENCE changes; a range inside one run ASCII and EBCDIC keep side by side (section 3.3) holds the same ones.
    def found(*clause):
        got = _toks("       IDENTIFICATION DIVISION.", "       PROGRAM-ID. P.", "       ENVIRONMENT DIVISION.",
                    "       CONFIGURATION SECTION.", "       SPECIAL-NAMES.", *clause, "       DATA DIVISION.",
                    "       PROCEDURE DIVISION.", "           STOP RUN.")
        return [i.operand for i in T.ordering_issues(got)]

    expect.equal("digits and a run of letters are the same characters in ASCII and in EBCDIC", found(
        "           CLASS HEX IS '0' THRU '9' 'A' THRU 'F'."), [])
    expect.equal("A THRU Z spans the EBCDIC gaps, and so does a range across runs or a multi-character bound", found(
        "           CLASS UP IS 'A' THRU 'Z' CLASS MIX IS 'A' THRU 'K'",
        "           CLASS WIDE IS 'AB' THRU 'CD'",
        "           CURRENCY SIGN IS '$'."),
        ["a CLASS clause's THRU range of alphanumeric literals"] * 3)
    expect.equal("an alphabet's THRU range is no CLASS clause's", found(
        "           ALPHABET AL IS 'A' THRU 'Z'."), [])


def case_collating_constants_exclude_items_the_input_output_statements_write(expect):
    # PB6853 R4-1: a FILE STATUS item is written by OPEN, READ, WRITE and CLOSE without being named, so a tie with it is no tie.
    def found(status):
        got = _toks("       IDENTIFICATION DIVISION.", "       PROGRAM-ID. P.", "       ENVIRONMENT DIVISION.",
                    "       INPUT-OUTPUT SECTION.", "       FILE-CONTROL.", "           SELECT F ASSIGN TO 'F'" + status,
                    "       DATA DIVISION.", "       FILE SECTION.", "       FD F.", "       01 R PIC X.",
                    "       WORKING-STORAGE SECTION.", "       01 FS PIC XX VALUE '00'.", "       PROCEDURE DIVISION.",
                    "           OPEN INPUT F", "           MOVE FUNCTION ORD-MAX (FS '00') TO RETURN-CODE", "           STOP RUN.")
        return _order_reads(got)

    expect.equal("an item only its VALUE clause sets is a constant", found("."), [])
    expect.equal("a FILE STATUS item is not", found(" FILE STATUS IS FS."), ["FUNCTION ORD-MAX"])


def case_ord_of_a_national_literal_is_portable_only_under_a_national_alphabet_that_lists_it(expect):
    # "If the class of argument-1 is national, the returned value is the ordinal position of argument-1 in the current
    # national program collating sequence" (§2002:15.57.3 RV2).
    def found(sequence, alphabet):
        got = _toks("       IDENTIFICATION DIVISION.", "       PROGRAM-ID. P.", "       ENVIRONMENT DIVISION.",
                    "       CONFIGURATION SECTION.", "       OBJECT-COMPUTER. X PROGRAM COLLATING SEQUENCE", sequence,
                    "       SPECIAL-NAMES.", *alphabet, "       DATA DIVISION.", "       WORKING-STORAGE SECTION.",
                    "       01 E PIC Z9.", "       PROCEDURE DIVISION.", '           MOVE FUNCTION ORD (N"A") TO E',
                    '           MOVE FUNCTION ORD (N"Z") TO E.', "           STOP RUN.")
        return len(T.collating_issues(got))

    national = '           ALPHABET NL FOR NATIONAL IS N"C" ALSO N"B" N"A".'
    expect.equal("a listed character passes, an unlisted one follows in native order",
                 found("           FOR ALPHANUMERIC IS AL FOR NATIONAL IS NL.",
                       ['           ALPHABET AL IS "C" "B" "A"', national]), 1)
    expect.equal("the alphanumeric alphabet settles no national argument",
                 found("           IS AL.", ['           ALPHABET AL IS "Z" "A".']), 2)
    expect.equal("a THRU range places its characters by the native set, all but its first bound, which has the first place",
                 found("           FOR NATIONAL IS NL.", ['           ALPHABET NL FOR NATIONAL IS N"A" THRU N"Z".']), 1)


def case_an_invalid_key_phrase_after_a_display_is_no_operand(expect):
    got = [i.operand for i in T.display_issues(_toks(
        "       IDENTIFICATION DIVISION.", "       PROGRAM-ID. P1.", "       PROCEDURE DIVISION.",
        "           WRITE R NOT INVALID KEY DISPLAY 'NOT'", "               INVALID KEY DISPLAY 'INV' END-WRITE.",
        "           STOP RUN."))]
    expect.equal("the phrases in either order (§2023:14.9.51.2)", got, [])


def case_collating_functions_are_portable_only_under_a_fixed_sequence(expect):
    # R2-2: ORD, CHAR, and ORD-MAX, ORD-MIN, MAX, MIN of arguments not all numeric read the program collating sequence,
    # the native one unless the program fixes it (§1985:VI.4.4.4 GR6; §1985:C.2 item 83; §1989:A.2.31.4 RV1).
    data = ["       WORKING-STORAGE SECTION.", "       01 W PIC X.", "       01 N PIC 99.", "       01 E PIC ZZ9."]
    statements = ["MOVE FUNCTION ORD ('D') TO E", "DISPLAY FUNCTION CHAR (67)",
                  "DISPLAY FUNCTION UPPER-CASE (FUNCTION CHAR (67))", "MOVE FUNCTION ORD-MAX ('A' W) TO E",
                  "IF FUNCTION MIN ('A' 'B') = 'A' DISPLAY 'Y'.", "MOVE FUNCTION ORD-MIN (N 4) TO E",
                  "MOVE FUNCTION MAX (N 3) TO E", "DISPLAY FUNCTION UPPER-CASE (W)"]
    refused = ["FUNCTION ORD", "FUNCTION CHAR", "FUNCTION CHAR", "FUNCTION ORD-MAX", "FUNCTION MIN"]

    def found(*environment, shown=statements):
        got = _toks("       IDENTIFICATION DIVISION.", "       PROGRAM-ID. P.", *environment, "       DATA DIVISION.", *data,
                    "       PROCEDURE DIVISION.", *("           " + x for x in shown), "           STOP RUN.")
        return _order_reads(got)

    config = ["       ENVIRONMENT DIVISION.", "       CONFIGURATION SECTION."]
    expect.equal("no PROGRAM COLLATING SEQUENCE: each result that reads the sequence is refused wherever it goes; "
                 "numeric arguments compare by value", found(), refused)
    expect.equal("a sequence that is STANDARD-1 fixes each (§2023:12.3.7.4 GR7c)", found(
        *config, "       OBJECT-COMPUTER. X PROGRAM COLLATING SEQUENCE IS S1.",
        "       SPECIAL-NAMES. ALPHABET S1 IS STANDARD-1."), [])
    expect.equal("a THRU range places its characters by the native set (§1985:VI.4.5.4 GR4d), above its first bound", found(
        *config, "       OBJECT-COMPUTER. X PROGRAM COLLATING SEQUENCE IS S1.",
        "       SPECIAL-NAMES. ALPHABET S1 IS 'A' THRU 'Z'."), refused[:-1])
    literal = ["       OBJECT-COMPUTER. X PROGRAM COLLATING SEQUENCE IS AL.",
               "       SPECIAL-NAMES. ALPHABET AL IS 'C' 'B' 'A'."]
    listed = ["MOVE FUNCTION ORD ('B') TO E", "MOVE FUNCTION CHAR (3) TO W", "MOVE FUNCTION MAX ('A' 'C') TO W",
              "MOVE FUNCTION ORD-MIN ('A' 'B') TO E"]
    expect.equal("the ordinals of characters an alphabet of literals lists, CHAR of a place it fills, a comparison of "
                 "listed literals (§1989:A.2.31.4 RV1)", found(*config, *literal, shown=listed), [])
    unlisted = ["MOVE FUNCTION ORD ('D') TO E", "MOVE FUNCTION ORD (W) TO E", "MOVE FUNCTION CHAR (4) TO W",
                "MOVE FUNCTION MAX ('A' W) TO W"]
    expect.equal("an unlisted character follows in native order, and an item a statement may change is not read",
                 found(*config, *literal, shown=unlisted), ["FUNCTION ORD", "FUNCTION ORD", "FUNCTION CHAR", "FUNCTION MAX"])
    constant = ["       01 K PIC X VALUE 'B'.", "       01 L PIC X VALUE 'D'."]
    got = _toks("       IDENTIFICATION DIVISION.", "       PROGRAM-ID. P.", *config, *literal, "       DATA DIVISION.",
                *data, *constant, "       PROCEDURE DIVISION.", "           MOVE FUNCTION ORD (K) TO E",
                "           MOVE FUNCTION ORD (L) TO E", "           MOVE FUNCTION MAX (K 'A') TO W", "           STOP RUN.")
    expect.equal("an item only its VALUE clause sets is read as its literal: a listed one passes, an unlisted one does "
                 "not (g85_bf03_08)", _order_reads(got), ["FUNCTION ORD"])
    expect.equal("the FOR ALPHANUMERIC form names it too", found(
        *config, "       OBJECT-COMPUTER. X PROGRAM COLLATING SEQUENCE",
        "           FOR NATIONAL IS N1 FOR ALPHANUMERIC S1.",
        "       SPECIAL-NAMES. ALPHABET S1 FOR ALPHANUMERIC IS STANDARD-2."), [])
    expect.equal("a NATIVE alphabet, and a fixed one the clause does not name, leave it the implementor's", found(
        *config, "       OBJECT-COMPUTER. X PROGRAM COLLATING SEQUENCE IS S2.",
        "       SPECIAL-NAMES. ALPHABET S1 IS STANDARD-1 ALPHABET S2 IS NATIVE."), refused)
    expect.equal("the DISPLAY lint shows CHAR's result as the alphanumeric item it is",
                 [i.operand for i in T.display_issues(_toks(
                     "       IDENTIFICATION DIVISION.", "       PROGRAM-ID. P.", "       DATA DIVISION.", *data,
                     "       PROCEDURE DIVISION.", "           DISPLAY FUNCTION CHAR (67) FUNCTION MAX (W 'A').",
                     "           STOP RUN."))], [])


def case_collating_functions_pass_results_no_sequence_changes(expect):
    # R3-1: a result no collating sequence can change passes under the native one: ORD of CHAR and CHAR of ORD
    # (§1989:A.2.9.1 p1, §1989:A.2.31.4 RV1), a comparing function of one argument or of arguments equal once the
    # shorter is space extended (§1989:A.2.32.4 RV3, §1985:VI.6.3.1.1.2 GRL2.2), and one whose arguments are all
    # numeric, a nested numeric function's result among them (§1989:A.2.3 GR2, GR3).
    data = ["       WORKING-STORAGE SECTION.", "       01 C PIC X.", "       01 R PIC 999.",
            "       01 X PIC X(4) VALUE 'AB'.", "       01 Y PIC X(4) VALUE 'AB'.", "       01 Z PIC X(4) VALUE 'CD'.",
            "       01 T.", "           05 TE PIC X OCCURS 3."]

    def found(*shown):
        got = _toks("       IDENTIFICATION DIVISION.", "       PROGRAM-ID. P.", "       DATA DIVISION.", *data,
                    "       PROCEDURE DIVISION.", *("           " + x for x in shown), "           STOP RUN.")
        return _order_reads(got)

    expect.equal("under the native sequence ORD (CHAR (1)) reads no place: a sequence holds a position one",
                 found("COMPUTE R = FUNCTION ORD (FUNCTION CHAR (1))"), [])
    expect.equal("R4-2: under the native sequence the number of positions and CHAR's value are the implementor's "
                 "(§1989:A.2.9.3 AR2, §1989:A.2.9.4 RV2), so a larger n, an n that is no literal and CHAR (ORD (c)) read it",
                 found("COMPUTE R = FUNCTION ORD (FUNCTION CHAR (34))",
                       "COMPUTE R = FUNCTION ORD (FUNCTION CHAR (66 / 2 + 1))",
                       "MOVE FUNCTION CHAR (FUNCTION ORD ('A')) TO C"),
                 ["FUNCTION ORD", "FUNCTION CHAR", "FUNCTION ORD", "FUNCTION CHAR", "FUNCTION CHAR", "FUNCTION ORD"])
    expect.equal("one argument: a literal, an identifier, a function", found(
        "COMPUTE R = FUNCTION ORD-MAX ('Q')", "MOVE FUNCTION MAX ('Q') TO C", "MOVE FUNCTION MIN (Z) TO C",
        "COMPUTE R = FUNCTION ORD-MIN (TE (2))"), [])
    expect.equal("arguments equal once space extended, literals or items only their VALUE clause sets (a tie is the "
                 "leftmost)", found("COMPUTE R = FUNCTION ORD-MAX (X 'AB')", "COMPUTE R = FUNCTION ORD-MIN (X Y 'AB ')",
                                    "MOVE FUNCTION MAX ('AB ' 'AB') TO C"), [])
    expect.equal("all numeric, a nested numeric function's result among them", found(
        "COMPUTE R = FUNCTION MAX (FUNCTION MAX (1 9) 4)", "COMPUTE R = FUNCTION MIN (FUNCTION ORD-MAX (3 1) R)",
        "COMPUTE R = FUNCTION ORD-MAX (FUNCTION LENGTH (X) 2)"), [])
    expect.equal("still refused: ORD of a literal, CHAR shown, letters that differ, a pair the inner one does not "
                 "fill, ORD (CHAR (ORD ('A'))) beyond its pair, an ALL subscript, a written item", found(
        "COMPUTE R = FUNCTION ORD ('A')", "DISPLAY FUNCTION CHAR (66)", "MOVE FUNCTION MAX ('A' 'B') TO C",
        "COMPUTE R = FUNCTION ORD-MAX (X Z)", "COMPUTE R = FUNCTION ORD (FUNCTION CHAR (66) (1:1))",
        "COMPUTE R = FUNCTION ORD (FUNCTION CHAR (FUNCTION ORD ('A')))", "COMPUTE R = FUNCTION ORD-MAX (TE (ALL))",
        "MOVE 'CD' TO Y", "COMPUTE R = FUNCTION ORD-MAX (Y 'AB')", "MOVE FUNCTION MAX ('A' FUNCTION CHAR (66)) TO C"),
        ["FUNCTION ORD", "FUNCTION CHAR", "FUNCTION MAX", "FUNCTION ORD-MAX", "FUNCTION ORD", "FUNCTION CHAR",
         "FUNCTION ORD", "FUNCTION CHAR", "FUNCTION ORD", "FUNCTION ORD-MAX", "FUNCTION ORD-MAX", "FUNCTION CHAR",
         "FUNCTION MAX"])


def case_collating_round_trips_hold_under_a_sequence_that_fixes_their_places(expect):
    # R4-2: ORD (CHAR (n)) is n for n within the positions of the sequence (§1989:A.2.9.3 AR2), CHAR (ORD (c)) is c where
    # no two characters share a position (§1989:A.2.9.4 RV1) and the sequence is not the native one (§1989:A.2.9.4 RV2).
    data = ["       WORKING-STORAGE SECTION.", "       01 C PIC X.", "       01 R PIC 999."]

    def found(alphabet, *shown):
        got = _toks("       IDENTIFICATION DIVISION.", "       PROGRAM-ID. P.", "       ENVIRONMENT DIVISION.",
                    "       CONFIGURATION SECTION.", "       OBJECT-COMPUTER. X PROGRAM COLLATING SEQUENCE IS AL.",
                    "       SPECIAL-NAMES. ALPHABET AL IS " + alphabet + ".", "       DATA DIVISION.", *data,
                    "       PROCEDURE DIVISION.", *("           " + x for x in shown), "           STOP RUN.")
        return _order_reads(got)

    expect.equal("an alphabet of three literals: n up to 3 and CHAR (ORD ('A')) cancel", found(
        "'C' 'B' 'A'", "COMPUTE R = FUNCTION ORD (FUNCTION CHAR (3))", "MOVE FUNCTION CHAR (FUNCTION ORD ('A')) TO C"), [])
    expect.equal("n beyond the three places is outside the sequence", found(
        "'C' 'B' 'A'", "COMPUTE R = FUNCTION ORD (FUNCTION CHAR (4))"), ["FUNCTION ORD", "FUNCTION CHAR"])
    expect.equal("an ALSO phrase gives two characters one position: CHAR returns the first literal", found(
        "'C' 'B' ALSO 'A'", "MOVE FUNCTION CHAR (FUNCTION ORD ('A')) TO C"), ["FUNCTION CHAR"])


def case_comment_paragraph_line_counts_its_entry_lines(expect):
    # §1985:IV.6.1.3.1: the comment-entry of AUTHOR, INSTALLATION, DATE-WRITTEN, DATE-COMPILED and SECURITY is any text, on the
    # header line and on the lines that follow it; the reference-format conversion drops it from the tokens, the line keeps its count.
    lines = cobol_text.read_lines("\n".join(["       IDENTIFICATION DIVISION.", "       PROGRAM-ID. P.", "       AUTHOR. ME",
                                    "           AND YOU.", "       DATE-COMPILED.", "       PROCEDURE DIVISION."]), "fixed")
    expect.equal("the header carries its entry's lines (its own and the continuation); a header with none carries none",
                 [x.entry for x in lines], [0, 0, 2, 0, 0, 0])


def case_contained_program_reads_its_containers_special_names(expect):
    # §1985:VI.4.2 and §1985:VI.4.5.4 GR1: the containing program's Configuration Section applies to a contained one
    env = ["       ENVIRONMENT DIVISION.", "       CONFIGURATION SECTION.", "       SPECIAL-NAMES.",
           '           CURRENCY SIGN IS "N"', "           SYMBOLIC CHARACTERS SA IS 66", "           CONSOLE IS CON."]

    def group(*inner_env):
        return _toks("       IDENTIFICATION DIVISION.", "       PROGRAM-ID. P.", *env, "       DATA DIVISION.",
                     "       WORKING-STORAGE SECTION.", "       01 W0 PIC N9.", "       PROCEDURE DIVISION.",
                     "           DISPLAY W0.", "       IDENTIFICATION DIVISION.", "       PROGRAM-ID. Q.", *inner_env,
                     "       DATA DIVISION.", "       WORKING-STORAGE SECTION.", "       01 W1 PIC N99.",
                     "       PROCEDURE DIVISION.", "           DISPLAY W1 SA.", "           ACCEPT W1 FROM CON.",
                     "       END PROGRAM Q.", "       END PROGRAM P.")

    tokens = group()
    expect.equal("Q is contained in P", [u.container for u in T.source_units(tokens)], [None, 0])
    expect.equal("W1 is numeric-edited under P's currency sign; P's symbolic character is still refused in Q",
                 _operands(tokens), ["SA"])
    expect.equal("an ACCEPT FROM P's mnemonic for CONSOLE reads standard input in Q",
                 [t.line for t in T.device_accepts(tokens)], [21])
    seq = _toks("       IDENTIFICATION DIVISION.", "       PROGRAM-ID. P.", *env, "       PROCEDURE DIVISION.",
                "           STOP RUN.", "       END PROGRAM P.", "       IDENTIFICATION DIVISION.", "       PROGRAM-ID. Q.",
                "       DATA DIVISION.", "       WORKING-STORAGE SECTION.", "       01 W1 PIC N99.",
                "       PROCEDURE DIVISION.", "           DISPLAY W1.")
    expect.equal("a program after P's end marker is no contained program: its PIC N99 stays national",
                 _operands(seq), ["W1"])


def case_copy_replacing_period_in_pseudo_text(expect):
    lib = _toks("           SHOW.")
    cp = _toks(*HEAD, "           COPY LIB REPLACING ==SHOW== BY ==DISPLAY N==",
               "               ==Q== BY ==P2. CONTINUE==.",
               "           STOP RUN.")
    expect.equal("the pair before the period-holding operand still replaces", _operands(cobol_text.expand_copies(cp, lambda n: lib)), ["N"])
    expect("the COPY is seen as REPLACING", cobol_text.copy_statements(cp)[0].replacing)


def case_copy_replacing_reaches_a_word_inside_picture_parentheses(expect):
    # §1985:III.2 GRL4.1: parentheses are always text words, so LEN in X(LEN) is a text word
    lib = _toks("       01 A PIC X(LEN).", "       01 B PIC 9(LEN)V9(LEN).", "       01 C PIC X(2).")
    cp = _toks(*HEAD, "           COPY LIB REPLACING ==LEN== BY ==3==.", "           STOP RUN.")
    got = [t.text for t in cobol_text.expand_copies(cp, lambda n: lib) if t.kind == cobol_text.PICTURE]
    expect.equal("each picture holds the replacement, the untouched one stays", got[1:], ["X(3)", "9(3)V9(3)", "X(2)"])


def case_currency_symbol_is_no_national_picture_symbol(expect):
    # §1985:VI.4.5.4 GR11: literal-6 may be any character the clause does not exclude, and "N" is not excluded at 85
    env = ["       ENVIRONMENT DIVISION.", "       CONFIGURATION SECTION.", "       SPECIAL-NAMES.",
           '           CURRENCY SIGN IS "N".']
    ws = ["       WORKING-STORAGE SECTION.", "       01 W1 PIC N99.", "       01 W2 PIC NNN9.99."]
    expect.equal("with CURRENCY SIGN IS N the pictures are numeric-edited", _issues(ws, "W1", "W2", environment=env), [])
    expect.equal("without it PIC N is national", _issues(ws, "W1", "W2"), ["W1", "W2"])
    national = env[:3] + ['           CURRENCY SIGN IS N"$" WITH PICTURE SYMBOL N"F".']
    expect.equal("a national literal names the symbol too", _issues(
        ["       WORKING-STORAGE SECTION.", "       01 W1 PIC F99."], "W1", environment=national), [])


def case_function_results_are_judged_by_their_standard_type(expect):
    data = ["       WORKING-STORAGE SECTION.", "       01 W PIC X(3).", "       01 N PIC 99.", "       01 NN PIC N(3).",
            "       01 E PIC ZZ9."]
    shown = ['FUNCTION UPPER-CASE (W)', 'FUNCTION UPPER-CASE ("abc")', "FUNCTION REVERSE (W)", "FUNCTION MAX (W W)",
             "FUNCTION CHAR (67)", "FUNCTION UPPER-CASE (W) (2:2)", "FUNCTION UPPER-CASE (FUNCTION REVERSE (W))",
             "FUNCTION MAX (N N)", "FUNCTION LENGTH (W)", "FUNCTION UPPER-CASE (N)", "FUNCTION MIN (W 4)",
             "FUNCTION EXCEPTION-STATUS", "FUNCTION TRIM (W)", "FUNCTION TRIM (W LEADING)", "FUNCTION TRIM (N)",
             "FUNCTION EXCEPTION-LOCATION"]
    expect.equal("an alphanumeric result passes (§2023:15.97.1, EXCEPTION-STATUS §2023:15.33.3, TRIM of an alphanumeric "
                 "argument §2023:15.96), CHAR's and MAX's of alphanumeric arguments with it (which character they choose "
                 "is collating_issues'); a numeric result, a mixed argument list and a function whose value is the "
                 "implementor's (EXCEPTION-LOCATION) are refused", _issues(data, *shown),
                 ["FUNCTION MAX", "FUNCTION LENGTH", "FUNCTION UPPER-CASE", "FUNCTION MIN", "FUNCTION TRIM",
                  "FUNCTION EXCEPTION-LOCATION"])
    # PB7273: the type column of the table of functions (§2002:15.5 Table 22) types every function, not only the few the
    # lint once listed.
    expect.equal("an alphanumeric function of no arguments passes: EXCEPTION-STATUS, EXCEPTION-FILE, CURRENT-DATE,"
                 " WHEN-COMPILED, STANDARD-COMPARE", _issues(
                     data, "FUNCTION EXCEPTION-STATUS", "FUNCTION EXCEPTION-FILE",
                     "FUNCTION CURRENT-DATE (1:8)", "FUNCTION WHEN-COMPILED", "FUNCTION STANDARD-COMPARE (W W)"), [])
    expect.equal("a national function is refused: EXCEPTION-FILE-N, CHAR-NATIONAL, NATIONAL-OF, and an argument-typed "
                 "one of a national argument-1", _issues(
                     data, "FUNCTION EXCEPTION-FILE-N", "FUNCTION CHAR-NATIONAL (66)", "FUNCTION NATIONAL-OF (W)",
                     "FUNCTION UPPER-CASE (NN)", 'FUNCTION TRIM (N"ab" LEADING)', "FUNCTION REVERSE (NN (1:2))"),
                 ["FUNCTION EXCEPTION-FILE-N", "FUNCTION CHAR-NATIONAL", "FUNCTION NATIONAL-OF", "FUNCTION UPPER-CASE",
                  "FUNCTION TRIM", "FUNCTION REVERSE"])
    expect.equal("a numeric or integer function is refused whatever its arguments: ABS, SUM, BYTE-LENGTH, ORD, "
                 "NUMVAL, SQRT, MEDIAN, RANDOM", _issues(
                     data, "FUNCTION ABS (N)", "FUNCTION SUM (N 1)", "FUNCTION BYTE-LENGTH (W)", "FUNCTION ORD (W)",
                     "FUNCTION NUMVAL (W)", "FUNCTION SQRT (N)", "FUNCTION MEDIAN (N 2 3)", "FUNCTION RANDOM"),
                 ["FUNCTION ABS", "FUNCTION SUM", "FUNCTION BYTE-LENGTH", "FUNCTION ORD", "FUNCTION NUMVAL",
                  "FUNCTION SQRT", "FUNCTION MEDIAN", "FUNCTION RANDOM"])
    expect.equal("a boolean function is refused", _issues(data, "FUNCTION BOOLEAN-OF-INTEGER (5 3)"),
                 ["FUNCTION BOOLEAN-OF-INTEGER"])
    expect.equal("an argument-typed function follows argument-1 alone, past its keywords and later arguments: TRIM, "
                 "LOWER-CASE, FORMATTED-DATE, SUBSTITUTE, CONCAT, a numeric-edited argument-1 among them", _issues(
                     data, "FUNCTION TRIM (W TRAILING)", "FUNCTION LOWER-CASE (W)", 'FUNCTION FORMATTED-DATE ("YYYYMMDD" N)',
                     'FUNCTION SUBSTITUTE (W "a" "b")', 'FUNCTION CONCAT (W N"x")', "FUNCTION UPPER-CASE (E)"), [])
    expect.equal("CONVERT follows its destination format and shows a representation, the implementor's", [
        T.function_class("CONVERT", cobol_text.tokenize(cobol_text.read_lines(f"       W {formats}", "fixed")),
                         lambda *_: {T.ALPHANUMERIC_CLASS}) for formats in ("ANUM NAT", "NAT ANUM HEX", "HEX BYTE")],
                 [T.NATIONAL_CLASS, T.ALPHANUMERIC_CLASS, T.ALPHANUMERIC_CLASS])
    why = {i.operand: i.why for i in T.display_issues(_toks(
        "       IDENTIFICATION DIVISION.", "       PROGRAM-ID. P.", "       DATA DIVISION.", *data,
        "       PROCEDURE DIVISION.", "           DISPLAY FUNCTION EXCEPTION-LOCATION FUNCTION DISPLAY-OF (NN)",
        "               FUNCTION LOCALE-DATE ('20240101') FUNCTION MYFN (W)",
        "               FUNCTION EXCEPTION-STATEMENT",
        "               FUNCTION MAX (W NN) FUNCTION LENGTH (W).",
        "           STOP RUN."))}
    expect("an alphanumeric function whose characters the standard leaves to the implementor is refused, with the rule: "
           "EXCEPTION-LOCATION, DISPLAY-OF, LOCALE-DATE, EXCEPTION-STATEMENT",
           "§2002:15.25.2 RV2b.3" in why.get("FUNCTION EXCEPTION-LOCATION", "")
           and "§2002:15.21.3 RV1" in why.get("FUNCTION DISPLAY-OF", "") and "§2002:8.2 p5" in why.get(
               "FUNCTION LOCALE-DATE", "") and "§2002:7.2.19.3 GR5" in why.get("FUNCTION EXCEPTION-STATEMENT", ""))
    expect.equal("a user-defined function, an argument list that settles no type and a numeric result each say why", (
        why.get("FUNCTION MYFN"), why.get("FUNCTION MAX"), why.get("FUNCTION LENGTH")), (
        "the result of a user-defined function, whose type is its RETURNING item's",
        "a function result of type Anum or Ind or Int or Num or Nat, which its arguments do not settle",
        "a function result: numeric"))


def case_an_alphanumeric_function_result_in_an_ordering_relation_reads_the_sequence(expect):
    # §1985:VI.6.3.1.1.2 p1: a nonnumeric comparison is made "with respect to a specified collating sequence"; an
    # alphanumeric function result makes the comparison nonnumeric as an alphanumeric item does (§2002:15.5 Table 22).
    got = _toks("       IDENTIFICATION DIVISION.", "       PROGRAM-ID. P.", "       DATA DIVISION.",
                "       WORKING-STORAGE SECTION.", "       01 N PIC 99.", "       PROCEDURE DIVISION.",
                "           IF FUNCTION EXCEPTION-STATUS < 'EC' DISPLAY 'A'.",
                "           IF FUNCTION BYTE-LENGTH (N) < 3 DISPLAY 'A'.", "           STOP RUN.")
    expect.equal("the alphanumeric result is refused, the integer one is not", [i.line for i in T.ordering_issues(got)],
                 [7])


_TABLES = {  # each edition's table of functions: the transcription, and the text that opens and the text that ends it
    "85": ("ANSI_COBOL_1985.md", "Table 1 on pages A-30 through A-32", "### 2.5 THE ACOS FUNCTION"),
    "2002": ("ISO_COBOL_2002.md", "Table 22 — Table of functions", "#### 15.6 ABS function"),
    "2014": ("ISO_COBOL_2014.md", "Table 22 — Table of functions", "#### 15.7 ABS function"),
    "2023": ("ISO_COBOL_2023.md", '<a id="table-21"></a>', "### 15.7 ABS function"),
}
#: The 2014 table prints LOCALE-TIME-FROM-SECONDS as LOCAL-TIME-FROM-SECONDS; its clause, §2014:15.50, is the former
#: (the 2023 transcription corrects the same misprint in place).
_MISPRINTS = {"LOCAL-TIME-FROM-SECONDS": "LOCALE-TIME-FROM-SECONDS"}


def _function_table(edition):
    """{function-name: Type column} of one edition's table of functions, read from its transcription."""
    import re
    from pathlib import Path
    name, opens, ends = _TABLES[edition]
    text = (Path(T.__file__).resolve().parents[2] / "specs" / name).read_text(encoding="utf-8")
    start = text.index(opens)
    rows = {}
    for line in text[start:text.index(ends, start)].splitlines():
        cells = [c.strip() for c in line.strip().strip("|").split("|")] if line.startswith("|") else []
        if len(cells) < 3:
            continue
        function = cells[0].replace("<br>", "").replace("*", "").strip()
        if re.fullmatch(r"[A-Z][A-Z0-9-]*", function) and function != "FUNCTION-NAME":
            rows[_MISPRINTS.get(function, function)] = re.sub(r"\s+", " ", cells[2].replace("<br>", " ")).strip()
    return rows


def case_every_function_of_every_edition_has_its_tables_type(expect):
    # PB7273: INTRINSIC_FUNCTIONS is held to the Type column of §1989:A.2.4 Table 1, §2002:15.5 Table 22, §2014:15.6
    # Table 22 and §2023:15.6 Table 21: each edition's functions are exactly the ones the lint lists at that edition,
    # each with that edition's type.
    order = ["85", "2002", "2014", "2023"]
    plain = {"N": "Num", "I": "Int", "X": "Anum", "Int Num": "Int or Num"}
    for edition in order:
        table = _function_table(edition)
        listed = {n for n, f in T.INTRINSIC_FUNCTIONS.items() if order.index(f.since) <= order.index(edition)}
        expect.equal(f"{edition}: the lint lists the table's functions, no more and no fewer", sorted(listed),
                     sorted(table))
        wrong = []
        for function, printed in table.items():
            fn = T.INTRINSIC_FUNCTIONS.get(function)
            if fn is None:
                continue
            printed = plain.get(printed, printed)
            if printed.startswith("Depends upon"):  # 2002, 2014, and 85's MAX, MIN, RANGE and SUM: more than one type
                ok = " or " in fn.type
            elif printed == "Anum" and edition == "85":  # 85's X: UPPER-CASE, LOWER-CASE, REVERSE of A or X arguments
                ok = fn.type == "Anum" or (fn.follows == T.ARGUMENT_1 and "Anum" in fn.type.split(" or "))
            else:
                ok = fn.type == printed
            if not ok:
                wrong.append((function, printed, fn.type))
        expect.equal(f"{edition}: each function has the table's type", wrong, [])


def case_an_item_with_a_value_and_no_picture_is_alphanumeric(expect):
    """§2002:8.5.2.2 GR2."""
    data = ("       WORKING-STORAGE SECTION.", '       01 X VALUE "AB".', '       01 Y VALUE IS N"AB".')
    expect.equal("an alphanumeric literal's item passes", _issues(data, "X.", "Y."), ["Y"])


def case_index_name_spelled_object_is_no_object_reference(expect):
    # §1985:IV.4.2.2.1.1 p1 (a user-defined word): OBJECT is no reserved word at 85, so INDEXED BY OBJECT names an index
    ws = ["       WORKING-STORAGE SECTION.", "       01 T.", "           05 S PIC X OCCURS 3 INDEXED BY OBJECT.",
          "       01 U PIC X USAGE OBJECT REFERENCE."]
    expect.equal("the item is alphanumeric; USAGE OBJECT REFERENCE still is not", _issues(ws, "S (1)", "U"), ["U"])


def case_initialization_reads_of_an_item_nothing_sets_are_refused(expect):
    # §1985:VI.5.2.4: "The initial value of any index data item or any data item not associated with a VALUE clause is
    # undefined", so a read of an item no VALUE clause and no statement sets shows the implementor's initial content.
    def found(data, *shown):
        got = _toks("       IDENTIFICATION DIVISION.", "       PROGRAM-ID. P.", "       ENVIRONMENT DIVISION.",
                    "       INPUT-OUTPUT SECTION.", "       FILE-CONTROL.", "           SELECT F ASSIGN TO 'F'",
                    "               FILE STATUS IS FS.", "       DATA DIVISION.", "       FILE SECTION.", "       FD F.",
                    "       01 R PIC X.", "       WORKING-STORAGE SECTION.", "       01 FS PIC XX.", *data,
                    "       PROCEDURE DIVISION.", *("           " + x for x in shown), "           STOP RUN.")
        return [i.operand for i in T.initialization_issues(got)]

    expect.equal("a DISPLAY and a MOVE sender read the item", found(
        ["       01 W PIC X(3).", "       01 V PIC X(3)."], "DISPLAY W", "MOVE V TO FS"), ["W", "V"])
    expect.equal("a VALUE clause, a writing statement, a SET of a condition-name, a FILE STATUS item, a function argument"
                 " and a renamed span are not judged", found(
        ["       01 A PIC X VALUE 'A'.", "       01 B PIC X.", "       01 C PIC X.", "           88 C-ON VALUE 'Y'.",
         "       01 D PIC X(2).", "       01 E1 PIC X.", "       01 E2 PIC X.", "       66 E-ALL RENAMES E1 THRU E2."],
        "DISPLAY A", "MOVE 'X' TO B", "DISPLAY B", "SET C-ON TO TRUE", "DISPLAY C", "DISPLAY FS",
        "MOVE FUNCTION LENGTH (D) TO FS", "MOVE 'Z' TO E-ALL", "DISPLAY E1"), [])
    expect.equal("a constant entry is no data item, a constant record's content is the standard's, a type declaration has no "
                 "storage and VALIDATE writes a VALIDATE-STATUS item (§2014:13.18.15.3 GR1, 13.18.58.3 GR2, 13.18.62.3 GR4)", found(
        ["       01 K CONSTANT AS 5.", "       01 CR CONSTANT RECORD.", "          05 C1 PIC ZZ9.", "       01 T TYPEDEF.",
         "          05 T1 PIC X.", "       01 S PIC X VALIDATE-STATUS 'E' WHEN ERROR FOR FS.", "       01 W PIC X."],
        "DISPLAY K", "DISPLAY C1", "DISPLAY T1", "DISPLAY S", "DISPLAY W"), ["W"])
    expect.equal("a group's VALUE covers the items below it, a group's write too", found(
        ["       01 G VALUE 'AB'.", "          05 G1 PIC X.", "          05 G2 PIC X.", "       01 H.",
         "          05 H1 PIC X."], "DISPLAY G1", "MOVE SPACE TO H", "DISPLAY H1"), [])


def case_initialization_a_constant_and_a_types_items_are_no_uninitialized_items(expect):
    """§2002:13.9.3 GR1: a constant-name is a literal; §2002:13.16.56.3 GR1: a type declaration has no storage."""
    toks = _toks("       DATA DIVISION.", "       WORKING-STORAGE SECTION.", '       01 K CONSTANT AS "A".',
                 "       01 T TYPEDEF.", "          02 TA PIC X.", '       01 S PIC X VALUE "S".', "       01 V TYPE T.",
                 "       01 W SAME AS S.", "       01 U PIC X.", "       PROCEDURE DIVISION.", "           MOVE SPACES TO V.",
                 "           DISPLAY K TA OF V W U.")
    expect.equal("only the item with no value", [i.operand for i in T.initialization_issues(toks)], ["U"])


def case_a_read_of_a_locales_sequence_is_settled_by_locale_compare_of_the_same_operands(expect):
    def reads(sequence, *statements, clause="ALPHABET LOC IS LOCALE"):
        got = cobol_text.tokenize(cobol_text.read_lines("\n".join([
            "ENVIRONMENT DIVISION.", "CONFIGURATION SECTION.", f"OBJECT-COMPUTER. PROGRAM COLLATING SEQUENCE IS {sequence}.",
            "SPECIAL-NAMES.", "    LOCALE FR IS \"fr_FR\"", f"    {clause}.",
            "DATA DIVISION.", "FILE SECTION.", "SD SW.", "01 K PIC X(2).", "WORKING-STORAGE SECTION.",
            "01 T.", "   05 E OCCURS 9 ASCENDING KEY X INDEXED BY I.", "      10 X PIC X(2).", "      10 Y PIC X(2).",
            "01 P PIC X(2).", "01 C PIC X.", "PROCEDURE DIVISION.", "P1.", *statements]), "free"))
        return [(i.operand, "the current locale" if "of the current locale" in i.why else "FR" if "of FR," in i.why
                 else "native" if "the native sequence's" in i.why else "?") for i in T.ordering_issues(got, ["2002"])]

    relation = "IF X (I) < Y (I) DISPLAY \"L\"."
    search = "SEARCH ALL E AT END DISPLAY \"N\" WHEN X (I) = P DISPLAY \"F\" END-SEARCH."
    sort = "SORT SW ON ASCENDING KEY K USING F1 GIVING F2."
    ordering, table, sorting = "an ordering relation condition", "a SEARCH ALL of a nonnumeric key", "a SORT on a nonnumeric key"
    judge = "MOVE FUNCTION LOCALE-COMPARE (X (I) Y (I)) TO C."
    expect.equal("a relation, a SEARCH ALL and a SORT read the locale's sequence, and the reason names the locale",
                 [reads("LOC", relation), reads("LOC", search), reads("LOC", sort),
                  reads("LOC", relation, clause="ALPHABET LOC FOR ALPHANUMERIC IS LOCALE FR")],
                 [[(ordering, "the current locale")], [(table, "the current locale")], [(sorting, "the current locale")],
                  [(ordering, "FR")]])
    expect.equal("each is settled by a LOCALE-COMPARE of what it compares, in either order of the operands",
                 [reads("LOC", relation, judge), reads("LOC", relation, "MOVE FUNCTION LOCALE-COMPARE (Y (I) X (I)) TO C."),
                  reads("LOC", search, "MOVE FUNCTION LOCALE-COMPARE (X (I) P) TO C."),
                  reads("LOC", sort, "MOVE FUNCTION LOCALE-COMPARE (P K) TO C.")], [[], [], [], []])
    expect.equal("a SORT whose own phrase names the locale's alphabet is judged by that locale",
                 [reads("NATIVE", sort.replace("USING", "COLLATING SEQUENCE IS LOC USING"), *more)
                  for more in ((), ("MOVE FUNCTION LOCALE-COMPARE (P K) TO C.",))], [[(sorting, "the current locale")], []])
    expect.equal("a LOCALE-COMPARE of other operands, or of an operand's part, settles nothing",
                 [reads("LOC", relation, "MOVE FUNCTION LOCALE-COMPARE (X (I) P) TO C."),
                  reads("LOC", relation, "MOVE FUNCTION LOCALE-COMPARE (X (I) Y (I) (1:1)) TO C."),
                  reads("LOC", sort, "MOVE FUNCTION LOCALE-COMPARE (P C) TO C.")],
                 [[(ordering, "the current locale")], [(ordering, "the current locale")], [(sorting, "the current locale")]])
    named = "MOVE FUNCTION LOCALE-COMPARE (X (I) Y (I) FR) TO C."
    of_fr = "ALPHABET LOC IS LOCALE FR"
    expect.equal("the function and the sequence use the same locale",
                 [reads("LOC", relation, named, clause=of_fr), reads("LOC", relation, named), reads("LOC", relation, judge, clause=of_fr)],
                 [[], [(ordering, "the current locale")], [(ordering, "FR")]])
    expect.equal("the native sequence is no locale's: LOCALE-COMPARE does not settle a read of it",
                 [reads("NATIVE", relation, judge), reads("NATIVE", sort, "MOVE FUNCTION LOCALE-COMPARE (P K) TO C.")],
                 [[(ordering, "native")], [(sorting, "native")]])


def case_a_range_in_a_locales_sequence_is_read_when_the_condition_is_tested(expect):
    """No syntax rule orders the literals of a range in a locale's sequence (§2023:13.18.63.3 SR26b), so only a run that tests the
    condition reads it."""
    def reads(alphabet, *statements):
        got = cobol_text.tokenize(cobol_text.read_lines("\n".join([
            "ENVIRONMENT DIVISION.", "CONFIGURATION SECTION.", "SPECIAL-NAMES.", f"    ALPHABET LOC IS {alphabet}.",
            "DATA DIVISION.", "WORKING-STORAGE SECTION.", "01 X PIC X.", "88 C VALUE \"Z\" THRU \"A\" IN LOC WHEN SET TO FALSE \"B\".",
            "01 V PIC X.", "88 VALUES \"Z\" THRU \"A\" IN LOC VALID.", "PROCEDURE DIVISION.", "P1.", *statements]), "free"))
        return len(T.ordering_issues(got, ["2002"]))

    expect.equal("a SET stores the FALSE value and reads no range; a condition reads its own; VALIDATE reads every one",
                 [reads("LOCALE", *s) for s in ((), ("SET C TO FALSE.",), ("IF C DISPLAY \"Y\".",), ("SET C TO FALSE.", "IF C DISPLAY \"Y\"."),
                                                ("VALIDATE V.",))], [0, 0, 1, 1, 2])
    expect.equal("the native sequence is known when the program is compiled", reads("NATIVE"), 2)


def case_a_set_of_a_screen_attribute_stores_nothing(expect):
    """§2002:14.8.35.1 format 6 (SET screen-name-1 ATTRIBUTE ...) turns attributes of the item on or off; the item's content is
    what the operator keys, so the ACCEPT of the same screen reads no bytes written another way."""
    def found(statement):
        source = ["IDENTIFICATION DIVISION.", "PROGRAM-ID. P.", "DATA DIVISION.", "WORKING-STORAGE SECTION.", "01 WS-T PIC X(3).",
                  "SCREEN SECTION.", "01 S1.", "   05 F1 LINE 1 COLUMN 5 PIC X(3) BELL TO WS-T.", "PROCEDURE DIVISION.", "MAIN-P.",
                  statement, "ACCEPT S1", "DISPLAY WS-T", "STOP RUN."]
        return [i.operand for i in T.storage_issues(cobol_text.tokenize(cobol_text.read_lines("\n".join(source), "free")))]

    expect.equal("one attribute, and a list of them", [found("SET F1 ATTRIBUTE BELL OFF"), found("SET F1 ATTRIBUTE BELL ON HIGHLIGHT OFF")], [[]] * 2)


def case_a_screen_display_is_not_judged_by_the_device_form_of_its_items(expect):
    def operands(*statements):
        return _operands(cobol_text.tokenize(cobol_text.read_lines("\n".join([
            "DATA DIVISION.", "WORKING-STORAGE SECTION.", "01 N PIC S9.", "SCREEN SECTION.", "01 S-A.",
            "   05 LINE 1 COLUMN 1 PIC S9 FROM N.", "   05 S-B LINE 2 VALUE \"A\".", "PROCEDURE DIVISION.", "P1.", *statements]), "free")))

    expect.equal("the screen format of DISPLAY names a screen item, a group or an elementary one",
                 operands("DISPLAY S-A.", "DISPLAY S-B AT LINE 3 ON EXCEPTION CONTINUE."), [])
    expect.equal("the statement after it is judged", operands("DISPLAY S-A DISPLAY N."), ["N"])


def case_literal_alphabet_fixes_the_orderings_its_places_decide(expect):
    # §1985:VI.4.5.4 GR4d: the literals of an ALPHABET clause take ascending places (GR4d.2), ALSO characters share one
    # (GR4d.6) and a character the clause does not list sits above every listed one (GR4d.3); a THROUGH phrase's contiguous
    # characters are the native set's (GR4d.5), so a character it leaves unlisted may fall below its end.
    def found(*statements, data=(), program="REV", alphabets=('ALPHABET REV IS "Z" "B" "A" "K" ALSO "Q" "M"',)):
        clause = [f"       OBJECT-COMPUTER. X PROGRAM COLLATING SEQUENCE IS {program}."] if program else []
        files = ["       INPUT-OUTPUT SECTION.", "       FILE-CONTROL.", "           SELECT F ASSIGN TO 'F'.",
                 "           SELECT U ASSIGN TO 'U'.", "           SELECT V ASSIGN TO 'V'.",
                 "       DATA DIVISION.", "       FILE SECTION.", "       SD F.", "       01 R.", "           05 RK PIC X.",
                 "       FD U.", "       01 UR PIC X.", "       FD V.", "       01 VR PIC X."]
        got = _toks("       IDENTIFICATION DIVISION.", "       PROGRAM-ID. P.", "       ENVIRONMENT DIVISION.",
                    "       CONFIGURATION SECTION.", *clause, "       SPECIAL-NAMES.",
                    *("           " + a for a in alphabets[:-1]), "           " + alphabets[-1] + ".", *files,
                    "       WORKING-STORAGE SECTION.",
                    "       01 WA PIC X VALUE 'A'.", "       01 WB PIC X VALUE 'B'.", "       01 WD PIC X VALUE 'D'.",
                    "       01 WE PIC X VALUE 'E'.", "       01 WK PIC X VALUE 'K'.", "       01 WM PIC X VALUE 'M'.",
                    "       01 WQ PIC X VALUE 'Q'.", "       01 WZ PIC X VALUE 'Z'.", "       01 WW PIC XX VALUE 'AB'.",
                    "       01 WN PIC X.", *data, "       PROCEDURE DIVISION.", *("           " + s for s in statements),
                    "           STOP RUN.")
        return [i.operand for i in T.ordering_issues(got)]

    relation = "an ordering relation condition"
    expect.equal("two listed characters, ALSO characters at one place, a listed one against an unlisted one, a SPACE "
                 "against a listed character, an item of two characters padded with spaces", found(
                     "IF WA > WB DISPLAY 'Y'.", "IF WZ < WA DISPLAY 'Y'.", "IF WQ > WA DISPLAY 'Y'.",
                     "IF WK NOT < WQ DISPLAY 'Y'.", "IF WK <= WQ DISPLAY 'Y'.", "IF WD > WM DISPLAY 'Y'.",
                     "IF WM < WD DISPLAY 'Y'.", "IF WA > SPACE DISPLAY 'Y'.", "IF WW > WA DISPLAY 'Y'.",
                     "IF WA < WB AND > WZ DISPLAY 'Y'."), [])
    expect.equal("two different unlisted characters: their order is the native one's", found(
        "IF WD < WE DISPLAY 'Y'.", "IF WD NOT > WE DISPLAY 'Y'."), [relation] * 2)
    expect.equal("an item moved a literal carries each literal it is moved, the listed ones pass, an unlisted second "
                 "value against an unlisted operand does not", found(
                     "MOVE 'B' TO WZ.", "IF WZ < WA DISPLAY 'Y'.", "MOVE 'M' TO WZ.", "IF WZ > WK DISPLAY 'Y'.",
                     "MOVE 'E' TO WB.", "IF WB < WD DISPLAY 'Y'."), [relation])
    expect.equal("the native sequence, or an alphabet that lists nothing (NATIVE), fixes no place", found(
        "IF WA > WB DISPLAY 'Y'.", program=None), [relation])
    expect.equal("an item another statement may write is no literal: a MOVE from an item, ACCEPT, a CALL, STRING, READ INTO, "
                 "an item without a VALUE clause", found(
                     "MOVE WB TO WA.", "IF WA > WZ DISPLAY 'Y'.", "ACCEPT WB.", "IF WB > WZ DISPLAY 'Y'.",
                     "CALL 'C' USING WD.", "IF WD > WM DISPLAY 'Y'.", "STRING 'A' DELIMITED BY SIZE INTO WK.",
                     "IF WK > WZ DISPLAY 'Y'.", "READ F INTO WQ.", "IF WQ > WZ DISPLAY 'Y'.", "IF WN > WA DISPLAY 'Y'."),
                 [relation] * 6)
    expect.equal("an item in a group that another entry redefines, an item that redefines, and a name declared twice are "
                 "no literal's", found(
                     "IF GA > WZ DISPLAY 'Y'.", "IF GB > WZ DISPLAY 'Y'.", "IF WA > WZ DISPLAY 'Y'.",
                     data=["       01 G.", "           05 GA PIC X VALUE 'A'.", "       01 H REDEFINES G.",
                           "           05 GB PIC X.", "       01 WA PIC X VALUE 'B'."]), [relation] * 3)
    asc = ["ALPHABET T IS 'A' THRU 'C' 'X'"]
    expect.equal("a THROUGH phrase's end, and the characters listed after it, may lie above an unlisted character", found(
        "IF WA < WD DISPLAY 'Y'.", "IF WA < WB DISPLAY 'Y'.", "IF WE > WA DISPLAY 'Y'.", program="T", alphabets=asc), [])
    expect.equal("an unlisted character against the range's end, or against what is listed after it", found(
        "IF WC > WA DISPLAY 'Y'.", "IF WC < WD DISPLAY 'Y'.", "IF WX > WD DISPLAY 'Y'.",
        data=["       01 WC PIC X VALUE 'C'.", "       01 WX PIC X VALUE 'X'."], program="T", alphabets=asc), [relation] * 2)
    just = ["       01 WJ PIC X JUSTIFIED RIGHT VALUE 'A'.", "       01 WR PIC XX JUST VALUE 'D'."]
    # §1985:VI.5.6.4 GR1: a MOVE to a JUSTIFIED item truncates its leftmost characters and space-fills on the left;
    # §1985:VI.5.15.4 GR1c: its VALUE clause is not affected, so WR starts as 'D ' and a MOVE of 'A' leaves ' A'.
    expect.equal("a MOVE to a JUSTIFIED item keeps the literal's rightmost characters: 'DA' leaves the listed "
                 "'A'", found("MOVE 'DA' TO WJ.", "IF WJ < WE DISPLAY 'Y'.", data=just), [])
    expect.equal("a MOVE of 'AD' to a JUSTIFIED item of one character leaves the unlisted 'D'", found(
        "MOVE 'AD' TO WJ.", "IF WJ < WE DISPLAY 'Y'.", data=just), [relation])
    expect.equal("a short literal is space-filled on the left of a JUSTIFIED item, its VALUE on the right", found(
        "MOVE 'A' TO WR.", "IF WR < WD DISPLAY 'Y'.", data=just), [relation])
    expect.equal("a figurative constant fills a JUSTIFIED item as any other", found(
        "MOVE SPACES TO WJ.", "IF WJ < WA DISPLAY 'Y'.", data=just), [])
    expect.equal("a character the clause lists twice has no place the standard gives", found(
        "IF WA > WZ DISPLAY 'Y'.", "IF WA > WB DISPLAY 'Y'.", "IF WB > WZ DISPLAY 'Y'.",
        alphabets=['ALPHABET REV IS "Z" "B" "A" "B"']), [relation] * 2)

    thru = "a THRU range of nonnumeric literals"
    range_a_c = ["       01 WL PIC X VALUE 'Z'.", "       88 AC-RANGE VALUE 'A' THRU 'C'."]
    expect.equal("a condition-name range whose item holds characters listed below the unlisted upper bound, or the bound "
                 "itself, is in or out the same under every sequence", found(
                     "MOVE 'B' TO WL.", "IF AC-RANGE DISPLAY 'Y'.", "MOVE 'K' TO WL.", "IF AC-RANGE DISPLAY 'Y'.",
                     "MOVE 'C' TO WL.", "IF AC-RANGE DISPLAY 'Y'.", data=range_a_c), [])
    expect.equal("a condition-name range an unlisted value may fall inside or outside of", found(
                     "MOVE 'D' TO WL.", "IF AC-RANGE DISPLAY 'Y'.", data=range_a_c), [thru])
    expect.equal("an item that may hold anything gives a range no settled membership", found(
        "IF AC-RANGE DISPLAY 'Y'.", data=["       01 WL PIC X.", "       88 AC-RANGE VALUE 'A' THRU 'C'."]), [thru])
    expect.equal("an EVALUATE range of one subject is judged by the values the subject holds; several subjects, a subject "
                 "that is no item and a subject that may hold anything are not", found(
                     "EVALUATE WZ WHEN 'A' THRU 'C' DISPLAY 'Y' END-EVALUATE.",
                     "EVALUATE WZ ALSO WA WHEN 'A' THRU 'C' ALSO 'A' DISPLAY 'Y' END-EVALUATE.",
                     "EVALUATE TRUE WHEN 'A' THRU 'C' DISPLAY 'Y' END-EVALUATE.",
                     "EVALUATE WN WHEN 'A' THRU 'C' DISPLAY 'Y' END-EVALUATE."), [thru] * 3)
    # an item of known size, whatever it holds: a character the clause does not list is above every listed one (§2023:12.3.7.4 GR7k3)
    ranged = lambda pic, bounds: [f"       01 WL PIC {pic}.", f"       88 AC-RANGE VALUE {bounds}."]  # noqa: E731
    expect.equal("a range between two characters the clause lists is settled for every value of a one-character item, in a "
                 "condition-name and in an EVALUATE", found(
                     "ACCEPT WL.", "IF AC-RANGE DISPLAY 'Y'.", "EVALUATE WN WHEN 'Z' THRU 'A' DISPLAY 'Y' END-EVALUATE.",
                     data=ranged("X", "'Z' THRU 'A'")), [])
    expect.equal("a longer item compares the bound's spaces too, which the clause has to list", [found(
        "ACCEPT WL.", data=ranged("X(2)", "'Z' THRU 'A'"), alphabets=[f'ALPHABET REV IS "Z" "B" "A"{more}'])
        for more in ("", ' " "')], [[thru], []])
    expect.equal("the end of a THROUGH phrase and a character listed twice have no place to bound such a range", [found(
        "ACCEPT WL.", data=ranged("X", "'A' THRU 'C'"), alphabets=[a])
        for a in ("ALPHABET REV IS 'A' THRU 'C'", "ALPHABET REV IS 'A' 'B' 'C' 'B'")], [[thru], [thru]])
    expect.equal("an item whose size the picture does not give in characters", found(
        "ACCEPT WL.", data=ranged("XBX", "'Z' THRU 'A'")), [thru])
    expect.equal("an unlisted bound against an unlisted value", found(
        "EVALUATE WD WHEN 'A' THRU 'B' DISPLAY 'Y' END-EVALUATE.", program="T", alphabets=asc), [thru])

    sort = "a SORT on a nonnumeric key"
    keys = ("MOVE 'M' TO RK.", "RELEASE R.", "MOVE 'A' TO RK.", "RELEASE R.", "MOVE 'Z' TO RK.", "RELEASE R.")
    one = "SORT F ON ASCENDING KEY RK INPUT PROCEDURE IS IP OUTPUT PROCEDURE IS OP."
    expect.equal("a sort whose records the program builds, with at most one unlisted key value", found(*keys, one), [])
    expect.equal("a second unlisted key value", found(*keys, "MOVE 'D' TO RK.", "MOVE 'E' TO RK.", one), [sort])
    expect.equal("the COLLATING SEQUENCE phrase's alphabet orders the keys: FWD lists A and Z, so M is the one unlisted key",
                 found(*keys, "SORT F ON ASCENDING KEY RK COLLATING SEQUENCE IS FWD INPUT PROCEDURE IS IP OUTPUT PROCEDURE "
                       "IS OP.", alphabets=['ALPHABET REV IS "Z" "B" "A" "K" ALSO "Q" "M"', 'ALPHABET FWD IS "A" "B" "Z"']), [])
    expect.equal("a NATIVE alphabet lists no key value", found(
        *keys, "SORT F ON ASCENDING KEY RK COLLATING SEQUENCE IS NAT INPUT PROCEDURE IS IP OUTPUT PROCEDURE IS OP.",
        alphabets=['ALPHABET REV IS "Z" "B" "A" "K" ALSO "Q" "M"', "ALPHABET NAT IS NATIVE"]), [sort])
    expect.equal("a key moved an item's value holds what the program gives the item", found("MOVE WA TO RK.", one), [])
    expect.equal("a key moved the value of an item that may hold anything", found("ACCEPT WN.", "MOVE WN TO RK.", one), [sort])
    built = ("OPEN OUTPUT U.", "MOVE 'M' TO UR.", "WRITE UR.", "MOVE 'Z' TO UR.", "WRITE UR.", "CLOSE U.")
    using = "ON ASCENDING KEY RK USING U GIVING V."
    expect.equal("a USING file the program writes brings the key values it writes (§2002:14.8.36.3 GR11)", [
        found(*built, "SORT F " + using), found(*built, "MERGE F " + using)], [[], []])
    expect.equal("two unlisted ones among them", [
        found(*built, "MOVE 'D' TO UR.", "WRITE UR.", "MOVE 'E' TO UR.", "WRITE UR.", x + " F " + using)
        for x in ("SORT", "MERGE")], [[sort], ["a MERGE on a nonnumeric key"]])
    expect.equal("a USING file the program does not write brings any", [
        found(*keys, x + " F " + using) for x in ("SORT", "MERGE")], [[sort], ["a MERGE on a nonnumeric key"]])
    expect.equal("no value ever moved to the key", found(one), [sort])
    expect.equal("RELEASE FROM puts an item's value in the record: one unlisted value, and two", [
        found(*keys, "RELEASE R FROM WD.", one), found(*keys, "RELEASE R FROM WD.", "RELEASE R FROM WE.", one)], [[], [sort]])
    expect.equal("two different key values at one place come back in no fixed order, unless DUPLICATES IN ORDER fixes it",
                 found("MOVE 'K' TO RK.", "RELEASE R.", "MOVE 'Q' TO RK.", "RELEASE R.", one,
                       "SORT F ON ASCENDING KEY RK WITH DUPLICATES IN ORDER INPUT PROCEDURE IS IP OUTPUT PROCEDURE IS OP."),
                 [sort])
    expect.equal("a sequence that is STANDARD-1 fixes every key", found(
        *keys, "MOVE 'D' TO RK.", "MOVE WA TO RK.", one, alphabets=["ALPHABET REV IS STANDARD-1"]), [])


def case_name_declared_in_an_edited_and_in_another_form_is_never_guessed(expect):
    data = _data("       01 G1.", "          05 NI PIC 9(5).", "       01 G2.", "          05 NI PIC A(5).")
    expect.equal("the unqualified name maps to None", T.editable_items(data), {"NI": None})
    expect.equal("each entry has its own form, by the groups that hold it",
                 {x.holders: x.edited is not None for x in T.data_items(data)["NI"]},
                 {frozenset({"G1"}): True, frozenset({"G2"}): False})


def case_names_a_clause_takes_are_user_words(expect):
    # §1985:IV.4.2.2.1.1 p1: OBJECT and NATIONAL are no reserved words at 85, so in a name slot of the OCCURS,
    # REDEFINES or RENAMES clause (§1985:VI.5.2 format) each is a data-name or index-name, not a USAGE
    ws = ["       WORKING-STORAGE SECTION.", "       01 OBJECT PIC 9.", "       01 G.", "           05 NATIONAL PIC 9.",
          "       01 T1.", "           05 S1 PIC X OCCURS 1 TO 3 DEPENDING ON OBJECT.",
          "       01 T2.", "           05 S2 PIC X OCCURS 1 TO 3 DEPENDING NATIONAL OF G.",
          "       01 T3.", "           05 E3 OCCURS 3 ASCENDING KEY IS OBJECT INDEXED BY I3.",
          "              10 OBJECT PIC X.",
          "       01 T4.", "           05 E4 OCCURS 3 DESCENDING OBJECT INDEXED NATIONAL.",
          "              10 OBJECT PIC X.",
          "       01 U PIC X USAGE OBJECT REFERENCE.", "       01 V PIC N USAGE NATIONAL."]
    expect.equal("only the items whose USAGE says so are refused", _issues(ws, "S1 (1)", "S2 (1)", "E3 (1)", "E4 (1)",
                                                                          "U", "V"), ["U", "V"])


def case_ordering_reads_of_national_operands_follow_the_national_sequence(expect):
    """§2002:8.8.4.1.1.5 p1, §2002:8.8.4.1.1.8 p1."""
    def refused(alphabet, condition):
        return len(T.ordering_issues(_toks(
            "       ENVIRONMENT DIVISION.", "       CONFIGURATION SECTION.", "       OBJECT-COMPUTER. SUITE-COMPUTER",
            "           COLLATING SEQUENCE FOR NATIONAL IS NS.", "       SPECIAL-NAMES.",
            f"           ALPHABET NS FOR NATIONAL IS {alphabet}.", "       DATA DIVISION.", "       WORKING-STORAGE SECTION.",
            "       01 N PIC N.", "       01 X PIC X.", "       PROCEDURE DIVISION.",
            f"           IF {condition} STOP RUN.")))
    expect.equal("a sequence ISO/IEC 10646-1 gives settles a comparison with a national operand",
                 [refused("UCS-4", c) for c in ('N < N"A"', "X > N")], [0, 0])
    expect.equal("not one of two alphanumeric operands", refused("UCS-4", 'X < "A"'), 1)
    expect.equal("and no other alphabet does", [refused(a, "N < X") for a in ("NATIVE", "LOCALE")], [1, 1])


def case_a_range_of_characters_follows_the_sequence_of_its_class_and_of_its_in_phrase(expect):
    """§2002:13.16.61.1, §2002:14.8.13.1: `VALUE literal THRU literal IN alphabet-name`, `WHEN a THRU b IN alphabet-name`."""
    def lines(computer, *conditions, evaluate='N"A" THRU N"C"', editions=()):
        toks = _toks("       ENVIRONMENT DIVISION.", "       CONFIGURATION SECTION.",
                     f"       OBJECT-COMPUTER. SUITE-COMPUTER", f"           {computer}.", "       SPECIAL-NAMES.",
                     "           ALPHABET ISO-SEQ IS STANDARD-1",
                     "           ALPHABET UCS FOR NATIONAL IS UCS-4",
                     '           ALPHABET NREV FOR NATIONAL IS N"CBA".', "       DATA DIVISION.",
                     "       WORKING-STORAGE SECTION.", '       01 N PIC N VALUE N"B".', *conditions,
                     "       PROCEDURE DIVISION.", f"           EVALUATE N WHEN {evaluate} STOP RUN.")
        return [i.operand for i in T.ordering_issues(toks, editions)]
    thru = "a THRU range of nonnumeric literals"
    both = "COLLATING SEQUENCE ISO-SEQ UCS"
    level_88 = '       88 IN-RANGE VALUE N"A" THRU N"C".'
    expect.equal("a national range in the native national sequence, though the alphanumeric one is fixed",
                 lines("COLLATING SEQUENCE ISO-SEQ", level_88), [thru] * 2)
    expect.equal("the national sequence named second, or after FOR NATIONAL, settles it",
                 [lines(both, level_88), lines("COLLATING SEQUENCE FOR ALPHANUMERIC ISO-SEQ FOR NATIONAL UCS", level_88)],
                 [[], []])
    expect.equal("the IN phrase's own alphabet settles its range", lines(
        "", '       88 IN-RANGE VALUE N"C" THRU N"A" IN NREV.', evaluate='N"C" THRU N"A" IN NREV'), [])
    # IN is an optional word of each format that has the phrase (§2023:13.18.63.2 formats 3 and 5; §2023:14.9.13.2)
    expect.equal("the phrase's alphabet settles its range without the word IN too, with the FALSE phrase and in a content-validation entry", lines(
        "", '       88 IN-RANGE VALUE N"C" THRU N"A" NREV WHEN SET TO FALSE N"Q".',
        '       88 VALUES N"C" THRU N"A" NREV ARE VALID WHEN N = N"B".', evaluate='N"C" THRU N"A" NREV', editions=["2002"]), [])
    expect.equal("a word that is no alphabet-name settles nothing", lines(
        "", '       88 VALUES N"A" THRU N"C" VALID WHEN N IN N-REC = N"B".', evaluate='N"A" THRU N"C" MOVE N"A" TO N', editions=["2002"]), [thru] * 2)
    expect.equal("a bound the IN phrase's alphabet lists nowhere has no settled place, whatever the program's sequence",
                 lines(both, '       01 M PIC N.', '       88 IN-RANGE VALUE N"C" THRU N"Q" IN NREV.'), [thru])
    # §2002:14.6.7 GR2: "When there is no IN alphabet-name phrase specified for the range, the collating sequence is defined
    # by the implementor", so no program collating sequence settles such a range from 2002
    expect.equal("a range without the phrase is settled by the program's sequence at 1985 only",
                 [lines(both, level_88, editions=e) for e in (["85"], ["2002"], ["85", "2002"], ["2014", "2023"])],
                 [[], [thru] * 2, [thru] * 2, [thru] * 2])
    expect.equal("the phrase settles it at 2002", lines(
        both, '       88 IN-RANGE VALUE N"C" THRU N"A" IN NREV.', evaluate='N"C" THRU N"A" IN NREV', editions=["2002"]), [])


def case_ordering_reads_of_the_native_sequence_are_refused_unless_the_program_fixes_it(expect):
    # PB6853: a nonnumeric ordering relation, a SORT or MERGE key, a SEARCH ALL key and a THRU range of alphanumeric
    # literals decide their outcome by the program collating sequence (§1985:VI.4.4.4 GR7, GR8), the native one unless the
    # program fixes it (§1985:VI.4.4.4 GR6).
    data = ["       WORKING-STORAGE SECTION.", "       01 X PIC X(3).", "       01 Y PIC X(3).", "       01 N PIC 99.",
            "       01 M PIC 99.", "       01 E PIC ZZ9.", "       01 G.", "           05 GA PIC XX.",
            "       01 T.", "           05 TE OCCURS 3 ASCENDING KEY IS TK INDEXED BY TI.", "              10 TK PIC X.",
            "              10 TN PIC 9."]
    condition = ["       01 V PIC X.", "           88 V-LOW VALUE 'A' THRU 'C'.", "           88 V-ONE VALUE 'A'."]
    file = ["       ENVIRONMENT DIVISION.", "       INPUT-OUTPUT SECTION.", "       FILE-CONTROL.",
            "           SELECT F ASSIGN TO 'F'.", "       DATA DIVISION.", "       FILE SECTION.", "       SD F.",
            "       01 R.", "           05 RK PIC X(2).", "           05 RN PIC 99."]

    def found(*shown, environment=(), declared=data):
        got = _toks("       IDENTIFICATION DIVISION.", "       PROGRAM-ID. P.", *environment, "       DATA DIVISION.", *declared,
                    "       PROCEDURE DIVISION.", *("           " + x for x in shown), "           STOP RUN.")
        return [i.operand for i in T.ordering_issues(got)]

    relation = "an ordering relation condition"
    expect.equal("an ordering relation with a nonnumeric operand: items, a literal, a group, a reference-modified item, "
                 "SPACE", found("IF X < Y DISPLAY 'A'.", "IF X NOT > 'AB' DISPLAY 'A'.", "IF GA >= X DISPLAY 'A'.",
                                "IF X (1:1) IS LESS THAN OR EQUAL TO 'A' DISPLAY 'A'.", "IF X IS GREATER THAN SPACE DISPLAY 'A'."),
                 [relation] * 5)
    expect.equal("an abbreviated condition compares the omitted subject", found("IF X > 'A' AND < 'Z' DISPLAY 'A'."), [relation] * 2)
    expect.equal("numeric operands, equality, HIGH-VALUE and LOW-VALUE (an end of every sequence) read no place",
                 found("IF N < M DISPLAY 'A'.", "IF N > 5 AND N + 1 < M * 2 DISPLAY 'A'.", "IF X = Y DISPLAY 'A'.",
                       "IF X < HIGH-VALUE DISPLAY 'A'.", "IF LOW-VALUES NOT > X DISPLAY 'A'.",
                       "IF FUNCTION LENGTH (X) > N DISPLAY 'A'.", "IF N < M + 1 DISPLAY 'A'."), [])
    expect.equal("a START statement's KEY relation is no relation condition", found(
        "START F KEY IS NOT LESS THAN X."), [])
    expect.equal("a sequence that is STANDARD-1 fixes each (§1985:VI.4.4.4 GR4)", found(
        "IF X < Y DISPLAY 'A'.", "SORT F ON ASCENDING KEY RK USING F GIVING F.", "SEARCH ALL TE WHEN TK (TI) = 'A' DISPLAY 'A'.",
        environment=["       ENVIRONMENT DIVISION.", "       CONFIGURATION SECTION.",
                     "       OBJECT-COMPUTER. X PROGRAM COLLATING SEQUENCE IS S1.",
                     "       SPECIAL-NAMES. ALPHABET S1 IS STANDARD-1."]), [])
    expect.equal("an alphabet of literals passes a relation between literals it lists, not an item", found(
        "IF 'A' < 'C' DISPLAY 'A'.", "IF X < 'A' DISPLAY 'A'.",
        environment=["       ENVIRONMENT DIVISION.", "       CONFIGURATION SECTION.",
                     "       OBJECT-COMPUTER. X PROGRAM COLLATING SEQUENCE IS AL.",
                     "       SPECIAL-NAMES. ALPHABET AL IS 'C' 'B' 'A'."]), [relation])
    sort = "a SORT on a nonnumeric key"
    expect.equal("a SORT or MERGE on a nonnumeric key with no fixed COLLATING SEQUENCE; a numeric key reads no place",
                 found("SORT F ON ASCENDING KEY RK USING F GIVING F.", "MERGE F ON DESCENDING KEY RK USING F GIVING F.",
                       "SORT F ON ASCENDING KEY RN USING F GIVING F.", declared=file + data[:0]),
                 [sort, "a MERGE on a nonnumeric key"])
    alphabets = ["       ENVIRONMENT DIVISION.", "       CONFIGURATION SECTION.", "       SPECIAL-NAMES.",
                 "           ALPHABET S1 IS STANDARD-1 ALPHABET AL IS 'C' 'B' 'A'."]
    expect.equal("the word COLLATING is optional (§2002:14.8.36.1): SEQUENCE ends the list of keys",
                 found("SORT F ON ASCENDING KEY RK SEQUENCE IS S1 USING F GIVING F.",
                       "MERGE F ON ASCENDING KEY RK SEQUENCE S1 USING F GIVING F.",
                       environment=alphabets[:4] + ["       INPUT-OUTPUT SECTION.", "       FILE-CONTROL.",
                                                    "           SELECT F ASSIGN TO 'F'."], declared=file[4:]), [])
    expect.equal("a COLLATING SEQUENCE phrase naming STANDARD-1 fixes the key; one naming an alphabet of literals does not",
                 found("SORT F ON ASCENDING KEY RK COLLATING SEQUENCE IS S1 USING F GIVING F.",
                       "SORT F ON ASCENDING KEY RK COLLATING SEQUENCE IS AL USING F GIVING F.",
                       environment=alphabets[:3] + ["           ALPHABET S1 IS STANDARD-1 ALPHABET AL IS 'C' 'B' 'A'.",
                                                    "       INPUT-OUTPUT SECTION.", "       FILE-CONTROL.",
                                                    "           SELECT F ASSIGN TO 'F'."], declared=file[4:]), [sort])
    expect.equal("a SEARCH ALL of a table whose ASCENDING KEY is nonnumeric; a numeric key reads no place", found(
        "SEARCH ALL TE WHEN TK (TI) = 'A' DISPLAY 'A'.", "SEARCH TE WHEN TK (TI) = 'A' DISPLAY 'A'."),
        ["a SEARCH ALL of a nonnumeric key"])
    listed = ["       ENVIRONMENT DIVISION.", "       CONFIGURATION SECTION.",
              "       OBJECT-COMPUTER. X PROGRAM COLLATING SEQUENCE IS AL.",
              "       SPECIAL-NAMES. ALPHABET AL IS 'C' 'B' 'A'."]
    fill = ["MOVE 'C' TO TK (1).", "MOVE 'B' TO TK (2).", "MOVE 'A' TO TK (3)."]
    search = "SEARCH ALL TE AT END DISPLAY 'N' WHEN TK (TI) = 'A' DISPLAY 'A'."
    expect.equal("a SEARCH ALL is settled when the program's alphabet lists every value the key's occurrences hold and the "
                 "operand they are compared with", found(*fill, search, environment=listed), [])
    unsettled = ["a SEARCH ALL of a nonnumeric key"]
    expect.equal("not in the native sequence", found(*fill, search), unsettled)
    expect.equal("not with an occurrence the program does not fill", found(*fill[:2], search, environment=listed), unsettled)
    expect.equal("not with two values the alphabet does not list", found(
        "MOVE 'D' TO TK (1).", "MOVE 'E' TO TK (2).", fill[2], search, environment=listed), unsettled)
    expect.equal("not with an operand whose value the program does not give", found(
        *fill, search.replace("= 'A'", "= X"), environment=listed), unsettled)
    expect.equal("not when an index names the occurrence filled", found(
        *fill, "MOVE 'A' TO TK (TI).", search, environment=listed), unsettled)
    expect.equal("not when a statement writes the table's group", found(
        *fill, "MOVE 'ABC' TO T.", search, environment=listed), unsettled)
    thru = "a THRU range of nonnumeric literals"
    expect.equal("a condition-name VALUE and an EVALUATE WHEN range between different alphanumeric literals; equal "
                 "bounds, numeric bounds and a PERFORM THRU read no place", found(
                     "EVALUATE X WHEN 'A' THRU 'C' DISPLAY 'A' WHEN 'D' THROUGH 'D' DISPLAY 'B' END-EVALUATE.",
                     "EVALUATE N WHEN 1 THRU 3 DISPLAY 'A' END-EVALUATE.", "PERFORM P1 THRU P2.", declared=data + condition),
        [thru, thru])


def case_period_before_closing_pseudo_text_is_a_period(expect):
    toks = _toks(*HEAD, '       REPLACE ==XXX== BY ==DISPLAY "B".', '           DISPLAY "D".==.', "           XXX",
                 '           DISPLAY "C".', "           STOP RUN.")
    expect.equal("the replaced DISPLAYs hold literals only", _operands(cobol_text.apply_replace_statements(toks)), [])


def case_picture_comma_is_a_symbol_unless_a_space_follows_it(expect):
    data = ["       WORKING-STORAGE SECTION.", "       01 E PIC ,999.", "       01 F PICTURE , 9(2).",
            "       01 G PIC IS; 99.", "       01 H PIC 999,."]
    expect.equal("`PIC ,999` is a numeric-edited picture (§1985:IV.4.2.1 SR2); a comma or semicolon and a space is a separator, a final comma before the period a symbol",
                 _issues(data, "E", "F", "G", "H"), ["F", "G"])


def case_a_word_with_an_extended_letter_is_one_word_and_the_implementors(expect):
    """§2002:8.1.2.1 GR4a."""
    data = ["       WORKING-STORAGE SECTION.", "       01 ITEM-\u0663 PIC X.", "       01 CEL\u00b7LA PIC X.", '       01 W PIC X.']
    expect.equal("the DISPLAY of such an item is read as any other", _issues(data, "ITEM-\u0663", "CEL\u00b7LA"), [])
    toks = _toks("       DATA DIVISION.", *data, "       PROCEDURE DIVISION.", "           DISPLAY CEL\u00b7LA W '\u03b1'.")
    expect.equal("each such word is refused once, a literal and an ASCII word never",
                 [(i.operand, i.line) for i in T.extended_letter_issues(toks)],
                 [("the user-defined word ITEM-\u0663", 3), ("the user-defined word CEL\u00b7LA", 4)])


def case_a_source_format_directive_first_in_library_text_is_in_either_form(expect):
    """§2002:7.2.18.2 GR4."""
    text = '>>SOURCE FORMAT IS FREE\nDISPLAY "A"\n'
    expect.equal("a directive in column 1 of the first line switches a text that begins in fixed form",
                 [t.text for t in cobol_text.tokenize(cobol_text.read_lines(text, "fixed"), "L.cpy")], ["DISPLAY", '"A"'])
    late = '      * A COMMENT\n' + text
    expect.equal("on a later line of fixed form its first columns are the sequence area",
                 [k.kind for k in cobol_text.read_lines(late, "fixed")][1] == "comment", False)


def case_the_words_program_and_collating_are_optional_in_the_object_computer(expect):
    """§2002:12.2.5.1."""
    def found(clause):
        return [i.operand for i in T.ordering_issues(_toks(
            "       IDENTIFICATION DIVISION.", "       PROGRAM-ID. P.", "       ENVIRONMENT DIVISION.",
            "       CONFIGURATION SECTION.", "       OBJECT-COMPUTER. X " + clause + ".",
            "       SPECIAL-NAMES. ALPHABET AL IS 'C' 'B' 'A'", "           ALPHABET NL FOR NATIONAL IS N'C' N'B' N'A'.",
            "       DATA DIVISION.", "       WORKING-STORAGE SECTION.", "       01 C PIC X VALUE 'A'.",
            "       01 N PIC N VALUE N'A'.", "       PROCEDURE DIVISION.", "           IF C > 'B' DISPLAY 'Y' END-IF",
            "           IF N > N'B' DISPLAY 'Y' END-IF", "           STOP RUN."))]
    expect.equal("SEQUENCE alone, each class by its FOR phrase", found("SEQUENCE FOR NATIONAL NL FOR ALPHANUMERIC AL"), [])
    expect.equal("the national order is the implementor's without its phrase", len(found("COLLATING SEQUENCE IS AL")), 1)


def case_a_count_over_the_whole_character_set_reads_no_place(expect):
    """§2002:12.2.6.3 GR6, GR9."""
    def found(*shown):
        return [i.operand for i in T.collating_issues(_toks(
            "       IDENTIFICATION DIVISION.", "       PROGRAM-ID. P.", "       DATA DIVISION.",
            "       WORKING-STORAGE SECTION.", "       01 C PIC X.", "       01 M PIC N.", "       01 I PIC 9(9).",
            "       01 L PIC 9(9).", "       01 K PIC 9(5).", "       PROCEDURE DIVISION.",
            *("           " + x for x in shown), "           STOP RUN."))]
    head = ("COMPUTE L = FUNCTION ORD (HIGH-VALUE)", "PERFORM VARYING I FROM 1 BY 1 UNTIL I > L")
    count = ("MOVE FUNCTION CHAR (I) TO C", "IF C IS ALPHABETIC", "ADD 1 TO K", "END-IF", "END-PERFORM")
    expect.equal("a count of the characters of a class", found(*head, *count, "DISPLAY K"), [])
    expect.equal("a count of the positions that are not their character's, over the national set", found(
        "MOVE HIGH-VALUE TO M", "COMPUTE L = FUNCTION ORD (M)", head[1],
        "IF FUNCTION ORD (FUNCTION CHAR-NATIONAL (I)) NOT = I", "ADD 1 TO K", "END-IF", "END-PERFORM"), [])
    expect.equal("a count of the characters a case function changes that are not of the class", found(
        *head, count[0], "IF FUNCTION LOWER-CASE (C) NOT = C", "AND C IS NOT ALPHABETIC-UPPER", *count[2:]), [])
    expect.equal("the function takes another item than the one compared", found(
        *head, count[0], "IF FUNCTION LOWER-CASE (C) NOT = D", "AND C IS NOT ALPHABETIC-UPPER", *count[2:]),
        ["FUNCTION ORD", "FUNCTION CHAR"])
    expect.equal("the number of positions is shown", found(*head, *count, "DISPLAY L"), ["FUNCTION ORD", "FUNCTION CHAR"])
    expect.equal("the characters are shown in their order", found(
        *head, "MOVE FUNCTION CHAR (I) TO C", "DISPLAY C", "END-PERFORM"), ["FUNCTION ORD", "FUNCTION CHAR"])
    expect.equal("the walk ends at a place of the program's choice", found(
        "MOVE 90 TO L", head[1], *count), ["FUNCTION CHAR"])
    expect.equal("the position of LOW-VALUE is 1, of another character the implementor's", found(
        "IF FUNCTION ORD (LOW-VALUE) = 1", "DISPLAY K", "END-IF", "MOVE LOW-VALUE TO M", "IF FUNCTION ORD (M) = 1",
        "DISPLAY K", "END-IF", "MOVE 'A' TO C", "IF FUNCTION ORD (C) = 1", "DISPLAY K", "END-IF"), ["FUNCTION ORD"])


def case_ord_of_char_national_of_one_reads_no_place(expect):
    """A national sequence holds a first position as the alphanumeric one does (§2002:15.14.2 AR2)."""
    def found(shown):
        return [i.operand for i in T.collating_issues(_toks(
            "       IDENTIFICATION DIVISION.", "       PROGRAM-ID. P.", "       DATA DIVISION.",
            "       WORKING-STORAGE SECTION.", "       01 R PIC 999.", "       PROCEDURE DIVISION.",
            "           " + shown, "           STOP RUN."))]
    expect.equal("ORD (CHAR-NATIONAL (1)) is 1", found("COMPUTE R = FUNCTION ORD (FUNCTION CHAR-NATIONAL (1))"), [])
    expect.equal("a later place is the implementor's", found("COMPUTE R = FUNCTION ORD (FUNCTION CHAR-NATIONAL (40))"),
                 ["FUNCTION ORD"])


def case_a_constant_name_repeats_a_picture_symbol(expect):
    """§2002:13.16.38.2 SR7: the parentheses of a PICTURE may hold a constant-name."""
    data = ["       WORKING-STORAGE SECTION.", "       01 LEN CONSTANT AS 4.", "       01 WX PIC X(LEN).",
            "       01 WN PIC N(LEN).", "       01 W9 PIC 9(LEN)."]
    expect.equal("X(LEN) is alphanumeric, N(LEN) national, 9(LEN) numeric", _issues(data, "WX", "WN", "W9"), ["WN", "W9"])


def case_qualified_display_is_judged_by_the_entry_the_qualifier_names(expect):
    data = ["       WORKING-STORAGE SECTION.", "       01 G1.", "          05 NI PIC 9(5).", "       01 G2.",
            "          05 NI PIC A(5)."]
    expect.equal("NI OF G2 is alphabetic: nothing is refused", _issues(data, "NI OF G2"), [])
    expect.equal("NI OF G1 is numeric: refused", _issues(data, "NI OF G1"), ["NI"])
    expect.equal("the bare name is judged by every entry of it: refused", _issues(data, "NI"), ["NI"])
    expect.equal("a qualifier that names no holder settles nothing: refused", _issues(data, "NI OF G3"), ["NI"])


def case_record_delimiter_names_the_implementor_or_a_tape(expect):
    got = _system_issues(("85",), "       INPUT-OUTPUT SECTION.", "       FILE-CONTROL.",
                         "           SELECT F ASSIGN TO \"F\" RECORD DELIMITER IS STANDARD-1.",
                         "           SELECT G ASSIGN TO \"G\" RECORD DELIMITER LINE-SEQUENTIAL.",
                         "           SELECT H ASSIGN TO \"H\".")
    expect.equal("STANDARD-1 and an implementor-name are refused, a file with no clause is not",
                 got, [("RECORD DELIMITER STANDARD-1", 6), ("RECORD DELIMITER LINE-SEQUENTIAL", 7)])


def case_an_agreement_with_locale_compare_needs_no_order(expect):
    """§2002:14.5.6 GR7, §2002:12.2.6.3 GR7e."""
    def found(alphabet="ALPHABET CUR IS LOCALE CLASS LT IS '<'.", names="A B"):
        return [i.operand for i in T.ordering_issues(_toks(
            "       IDENTIFICATION DIVISION.", "       PROGRAM-ID. P.", "       ENVIRONMENT DIVISION.",
            "       CONFIGURATION SECTION.", "       OBJECT-COMPUTER.", "           PROGRAM COLLATING SEQUENCE IS CUR.",
            "       SPECIAL-NAMES.", "           " + alphabet, "       DATA DIVISION.",
            "       WORKING-STORAGE SECTION.", "       01 A PIC X.", "       01 B PIC X.", "       01 R PIC X.",
            "       01 V PIC X(3).", "       PROCEDURE DIVISION.", "           ACCEPT A.", "           ACCEPT B.",
            f"           MOVE FUNCTION LOCALE-COMPARE ({names}) TO R", "           EVALUATE TRUE",
            f"               WHEN A < B IF R NOT LT MOVE 'NO' TO V END-IF",
            f"               WHEN A > B IF R NOT GT MOVE 'NO' TO V END-IF",
            f"               WHEN OTHER IF R NOT EQ MOVE 'NO' TO V END-IF",
            "           END-EVALUATE.", "           STOP RUN."))]
    two = ["an ordering relation condition"] * 2
    expect.equal("the function and the conditions read the current locale", found(), [])
    expect.equal("the function has other operands", found(names="A R"), two)
    expect.equal("the program's sequence is another: a named locale's, the native one", [
        found("ALPHABET CUR IS LOCALE LOC-1."), found("ALPHABET CUR IS NATIVE.")], [two, two])


def case_a_test_that_requires_the_tape_element_may_write_standard_1(expect):
    """§2023:A.3 item 26, §2014:A.3 item 20, §2002:B.3 item 10."""
    def found(editions, *requires):
        return [o for o, _line in _system_issues(
            editions, "       INPUT-OUTPUT SECTION.", "       FILE-CONTROL.",
            "           SELECT F ASSIGN TO \"F\" RECORD DELIMITER IS STANDARD-1.",
            "           SELECT G ASSIGN TO \"G\" RECORD DELIMITER BINARY-SEQUENTIAL.", requires=requires)]
    name, tape = "RECORD DELIMITER BINARY-SEQUENTIAL", "RECORD DELIMITER STANDARD-1"
    expect.equal("STANDARD-1 passes from 2002 by the name of the element, an implementor-name never does",
                 [found(("2002", "2014", "2023"), "A.3-26"), found(("2014",), "A.3-26"), found(("2002",), "A.3-26")],
                 [[name], [name], [name]])
    expect.equal("another element does not name it", found(("2002", "2014", "2023"), "A.3-25"), [tape, name])
    expect.equal("1985 has no list of processor-dependent elements", found(("85", "2002"), "A.3-26"), [tape, name])


def case_renames_takes_the_class_of_what_it_renames(expect):
    data = ["       WORKING-STORAGE SECTION.", "       01 G.", "          05 A PIC XX.", "          05 B PIC S99.",
            "          05 C PIC X.", "       66 R1 RENAMES A.", "       66 R2 RENAMES B.", "       66 R3 RENAMES A THRU C.",
            "       66 R4 RENAMES C THRU C."]
    expect.equal("one item: its own class; THRU: a group holding what the range holds; a missing name stays unclassifiable",
                 _issues(data, "R1", "R2", "R3", "R4"), ["R2", "R3"])


def case_replace_also_and_last_off_keep_the_statement_before(expect):
    """§2002:7.1.3.3 GR6, GR7."""
    toks = _toks("       REPLACE ==A== BY ==P==.", "       A B.", "       REPLACE ALSO ==B== BY ==Q== ==A== BY ==R==.",
                 "       A B.", "       REPLACE LAST OFF.", "       A B.", "       REPLACE ALSO ==B== BY ==S==.",
                 "       REPLACE OFF.", "       A B.", "       REPLACE LAST OFF.", "       A B.")
    expect.equal("the words each statement in effect leaves", " ".join(t.text for t in cobol_text.apply_replace_statements(toks)),
                 "P B . R Q . P B . A B . A B .")


def case_replace_period_in_pseudo_text(expect):
    plain = _toks(*HEAD, "       REPLACE ==SHOW== BY ==DISPLAY N==.", "           SHOW.", "           STOP RUN.")
    holds = _toks(*HEAD, "       REPLACE ==SHOW== BY ==DISPLAY N==", "           ==Q== BY ==P2. CONTINUE==.", "           SHOW.",
                  "           STOP RUN.")
    expect.equal("no period inside the pseudo-text", _operands(cobol_text.apply_replace_statements(plain)), ["N"])
    expect.equal("a period inside the second pair's pseudo-text", _operands(cobol_text.apply_replace_statements(holds)), ["N"])


def case_replacing_operands_may_be_the_word_by_and_a_function_identifier(expect):
    lib = _toks('           DISPLAY "A" BY.', "           DISPLAY FUNCTION LENGTH (N).")
    by_word = _toks(*HEAD, '           COPY LIB REPLACING BY BY "B"', '               FUNCTION LENGTH (N) BY "7".',
                    "           STOP RUN.")
    expand = cobol_text.expand_copies(by_word, lambda n: lib)
    expect.equal("BY is the first operand and the function-identifier the second: both replaced, nothing left refused",
                 _operands(expand), [])
    expect.equal("the replaced text holds the literals", [t.text for t in expand if t.kind == cobol_text.ALPHANUMERIC],
                 ['"A"', '"B"', '"7"'])


def case_same_as_and_type_take_the_description_they_name(expect):
    """§2002:13.16.47.3 GR1, GR2; §2002:13.16.55.3 GR1, GR2."""
    data = ("       WORKING-STORAGE SECTION.", "       01 T TYPEDEF.", "          02 TA PIC X.", "          02 TB COMP PIC 9.",
            "       01 X PIC X(3).", "       01 N PIC 99.", "       01 G USAGE NATIONAL.", "          02 GI PIC 9.",
            "       01 V TYPE T.", "       01 W SAME AS X.", "       01 M SAME AS N.", "       01 I SAME AS GI OF G.",
            "       01 R.", "          02 RV TYPE TO T.", "          02 RX SAME X.", "       01 L SAME AS NOWHERE.",
            "       01 C.", "          02 CC SAME AS C.")
    expect.equal("a group holds the subordinate items, an item has the class, a group's usage is taken along",
                 _issues(data, "V.", "TA OF V.", "TB OF V.", "W.", "M.", "I.", "R.", "RX.", "TA OF RV.", "L."),
                 ["V", "TB", "M", "I", "R", "L"])


def case_signed_binary_packed_and_scaled_items_are_offered_with_their_value_pictures(expect):
    # kb/Work PB6843: the form of each is the implementor's (§3.3), the value is not; the sign is shown by a leading `+`
    got = T.editable_items(_data(
        "       01 A PIC S9(4).", "       01 B PIC S99V9 SIGN IS TRAILING.", "       01 C PIC 9(3) COMP.",
        "       01 D PIC S9(4) COMP-3.", "       01 E PIC 99PP.", "       01 F PIC VPP9.", "       01 G PIC S99 SIGN LEADING SEPARATE.",
        "       01 H COMP-1.", "       01 K.", "          05 L PIC S9(4) COMP."))
    expect.equal("each name's edited picture", {k: v.picture for k, v in got.items()},
                 {"A": "+9999", "B": "+99.9", "C": "ZZ9", "D": "+9999", "E": "ZZZ9", "F": ".999", "G": "+99", "L": "+9999"})
    expect.equal("the shapes it cannot show stay out", [T.edited_picture(p, None, None) for p in ("9P9", "PP9P", "S9PV9")],
                 [None, None, None])


def case_special_names_implementor_names_are_refused_and_standard_clauses_are_not(expect):
    expect.equal("each implementor-name entry is refused, with or without its mnemonic-name", _system_issues(
        ("85",), _CONFIGURATION, "       SPECIAL-NAMES.", "           SWITCH-1 IS SW1 ON STATUS IS S1-ON",
        "           SWITCH-2 ON C21 OFF STATUS IS C22", "           SWITCH-3 M3 OFF C31",
        "           SYSOUT IS OUT-DEV."),
        [("SPECIAL-NAMES SWITCH-1", 6), ("SPECIAL-NAMES SWITCH-2", 7), ("SPECIAL-NAMES SWITCH-3", 8),
         ("SPECIAL-NAMES SYSOUT", 9)])
    expect.equal("the standard's own clauses are not", _system_issues(
        ("85",), _CONFIGURATION, "       SPECIAL-NAMES.", "           ALPHABET A1 IS STANDARD-1",
        "           ALPHABET A2 NATIVE", "           ALPHABET A3 IS \"A\" THRU \"Z\" ALSO \"a\"",
        "           SYMBOLIC CHARACTERS SYM1 SYM2 IS 5 6 SYM3 ARE 7", "           CLASS CL1 IS \"A\" THRU \"C\" \"X\"",
        "           CURRENCY SIGN IS \"#\"", "           DECIMAL-POINT IS COMMA."), [])
    expect.equal("nor are the national literals of a CURRENCY SIGN clause and its PICTURE SYMBOL phrase", _system_issues(
        ("2014",), _CONFIGURATION, "       SPECIAL-NAMES.", "           CURRENCY SIGN IS N\"$\" WITH PICTURE SYMBOL \"F\"",
        "           CURRENCY SIGN IS \"EU\" WITH PICTURE SYMBOL N\"U\"."), [])
    expect.equal("an ALPHABET clause naming an implementor's code is refused",
                 _system_issues(("85",), _CONFIGURATION, "       SPECIAL-NAMES.", "           ALPHABET A1 IS EBCDIC."),
                 [("ALPHABET IS EBCDIC", 6)])
    expect.equal("SUITE-CODE-NAME stands for a code-name of an alphanumeric alphabet", [_system_issues(
        ("2002",), _CONFIGURATION, "       SPECIAL-NAMES.", f"           ALPHABET A1 {phrase}SUITE-CODE-NAME.")
        for phrase in ("IS ", "", "FOR ALPHANUMERIC IS ")], [[], [], []])
    expect.equal("and for none of a national one, nor for an alphabet-name", [_system_issues(
        ("2002",), _CONFIGURATION, "       SPECIAL-NAMES.", clause) for clause in (
            "           ALPHABET A1 FOR NATIONAL IS SUITE-CODE-NAME.", "           ALPHABET SUITE-CODE-NAME IS NATIVE.")],
        [[("ALPHABET IS SUITE-CODE-NAME", 6), ("SUITE-CODE-NAME", 6)], [("SUITE-CODE-NAME", 6)]])


def case_the_order_of_a_code_name_is_judged_by_the_native_one(expect):
    def reads(*body, letter="A", computer="C"):
        return [i.operand for i in T.ordering_issues(_toks(
            "       IDENTIFICATION DIVISION.", "       PROGRAM-ID. P.", "       ENVIRONMENT DIVISION.",
            "       CONFIGURATION SECTION.", f"       OBJECT-COMPUTER. PROGRAM COLLATING SEQUENCE IS {computer}.", "       SPECIAL-NAMES.",
            "           ALPHABET C IS SUITE-CODE-NAME", "           ALPHABET N IS NATIVE.",
            "       DATA DIVISION.", "       FILE SECTION.", "       SD SF.", "       01 SR PIC X.", "       WORKING-STORAGE SECTION.",
            f"       01 A PIC X VALUE \"{letter}\".", "       01 D PIC X VALUE \"0\".", "       01 L PIC X VALUE SPACE.",
            "       PROCEDURE DIVISION.", "       M.", *(f"           {b}" for b in body), "           STOP RUN.",
            "       FEED.", "           MOVE A TO SR RELEASE SR MOVE D TO SR RELEASE SR.",
            "       TAKE.", "           RETURN SF AT END CONTINUE END-RETURN."), ("2002",))]

    by = "SORT SF ON ASCENDING KEY SR SEQUENCE IS {} INPUT PROCEDURE IS FEED OUTPUT PROCEDURE IS TAKE"
    both = (by.format("C"), by.format("N"))
    silent = "IF A < D MOVE A TO L ELSE MOVE D TO L END-IF"
    sort, relation = "a SORT on a nonnumeric key", "an ordering relation condition"
    expect.equal("sorts of A and 0 by the code-name and by NATIVE judge each other, and a silent relation by either",
                 [reads(*both), reads(*both, silent), reads(*both, silent, computer="N")], [[], [], []])
    expect.equal("one of the two sorts shows an order no adapter promises", [reads(both[0], silent), reads(both[1])],
                 [[relation, sort], [sort]])
    expect.equal("a relation that displays the order is refused", reads(*both, "IF A < D DISPLAY \"LESS\" END-IF"), [relation])
    expect.equal("other characters than the promised two are refused", reads(*both, silent, letter="B"), [relation, sort, sort])


def case_entry_convention_and_record_delimiter_names_are_placeholders(expect):
    head = ("       IDENTIFICATION DIVISION.", "       PROGRAM-ID. P.", "       OPTIONS.")

    def issues(editions, *lines):
        return [(i.operand, i.line) for i in T.system_name_issues(_toks(*lines), editions)]

    clause = "           ENTRY-CONVENTION IS {}."
    expect.equal("the placeholder is the operand of the clause, with IS or without it",
                 [issues(("2002",), *head, clause.format("SUITE-ENTRY-CONVENTION")),
                  issues(("2002",), *head, "           ENTRY-CONVENTION SUITE-ENTRY-CONVENTION.")], [[], []])
    expect.equal("a name written out is refused, COBOL too where 2002 has it as a name",
                 [issues(("2002",), *head, clause.format(n)) for n in ("STDCALL", "COBOL")],
                 [[("ENTRY-CONVENTION STDCALL", 4)], [("ENTRY-CONVENTION COBOL", 4)]])
    expect.equal("from 2014 COBOL is a word of the format",
                 [issues(("2014", "2023"), *head, clause.format(n)) for n in ("COBOL", "STDCALL")],
                 [[], [("ENTRY-CONVENTION STDCALL", 4)]])
    expect.equal("the placeholder anywhere else is refused",
                 issues(("2002",), *head, "           ARITHMETIC IS SUITE-ENTRY-CONVENTION."),
                 [("SUITE-ENTRY-CONVENTION", 4)])
    delimiter = "           SELECT F ASSIGN \"F\" RECORD DELIMITER {}."
    files = ("       ENVIRONMENT DIVISION.", "       INPUT-OUTPUT SECTION.", "       FILE-CONTROL.")
    expect.equal("the RECORD DELIMITER clause takes its placeholder at every edition, and no other name",
                 [issues((e,), *files, delimiter.format(n)) for e, n in
                  (("85", "SUITE-RECORD-DELIMITER"), ("2002", "SUITE-RECORD-DELIMITER"), ("2002", "BINARY-SEQUENTIAL"))],
                 [[], [], [("RECORD DELIMITER BINARY-SEQUENTIAL", 4)]])
    label = ("       DATA DIVISION.", "       FILE SECTION.", "       FD  F")
    expect.equal("the VALUE OF clause takes its placeholder, and no other implementor-name (§1985:C.2 item 59)",
                 [issues(("85",), *label, f"           VALUE OF {n} IS \"A\".") for n in ("SUITE-LABEL-ITEM", "FILE-ID")],
                 [[], [("VALUE OF FILE-ID", 4)]])
    expect.equal("each implementor-name of a series in the VALUE OF clause is judged, and no word of an operand or a later clause",
                 [issues(("85",), *label, "           VALUE OF SUITE-LABEL-ITEM IS N OF G (1)", f"           {n} \"A\" DATA RECORD R.")
                  for n in ("SUITE-LABEL-ITEM-2", "OWNER")],
                 [[], [("VALUE OF OWNER", 5)]])
    expect.equal("the name of a VALUE OF clause is refused as any other name",
                 issues(("85",), *label, "           DATA RECORD IS SUITE-LABEL-ITEM."), [("SUITE-LABEL-ITEM", 4)])


def case_the_currency_of_a_locale_is_the_literal_of_a_value_clause(expect):
    def issues(line):
        return [(i.operand, i.line) for i in T.system_name_issues(
            _toks("       DATA DIVISION.", "       WORKING-STORAGE SECTION.", line), ("2002",))]
    expect.equal("with IS or without it", [issues(f"       01 C PIC X(3) VALUE {n}SUITE-LOCALE-CURRENCY.") for n in ("", "IS ")], [[], []])
    expect.equal("anywhere else it is refused", issues("       01 SUITE-LOCALE-CURRENCY PIC X(3)."), [("SUITE-LOCALE-CURRENCY", 3)])


def case_special_registers_have_the_class_the_standard_gives(expect):
    shown = ["DEBUG-LINE", "DEBUG-NAME", "DEBUG-CONTENTS", "DEBUG-SUB-1", "LINAGE-COUNTER"]
    expect.equal("DEBUG-NAME and DEBUG-CONTENTS pass; DEBUG-LINE is the implementor's, the numeric ones are numeric",
                 _issues([], *shown), ["DEBUG-LINE", "DEBUG-SUB-1", "LINAGE-COUNTER"])
    expect.equal("a declaration of the name decides before the special register",
                 _issues(["       WORKING-STORAGE SECTION.", "       01 DEBUG-NAME PIC 9."], "DEBUG-NAME"), ["DEBUG-NAME"])


def _storage(data, *statements):
    """The (operand, the start of why) of each storage issue of a one-unit program with WORKING-STORAGE `data`, a group
    holding the edited item E-ED, and `statements`."""
    toks = _toks("       IDENTIFICATION DIVISION.", "       PROGRAM-ID. P.", "       DATA DIVISION.",
                 "       WORKING-STORAGE SECTION.", *data, "       01 E-ED PIC +9999.", "       PROCEDURE DIVISION.",
                 *("           " + s for s in statements), "           STOP RUN.")
    return sorted({(i.operand, i.why.split(":")[0]) for i in T.storage_issues(toks)})


def _offered(data, *statements):
    """The names the rewrite may route through an edited item (`editable_items`) in that program."""
    toks = _toks("       IDENTIFICATION DIVISION.", "       PROGRAM-ID. P.", "       DATA DIVISION.",
                 "       WORKING-STORAGE SECTION.", *data, "       PROCEDURE DIVISION.",
                 *("           " + s for s in statements), "           STOP RUN.")
    units = T.source_units(toks)
    return sorted(k for k, v in T.editable_items([t for u in units for t in u.data],
                                                 [t for u in units for t in u.procedure]).items() if v is not None)


READ = "an item whose representation is the implementor's, its value read from bytes written another way"
OVERLAP = "its operands share storage and are not one entry"
HOLDS = "an item holding bytes whose representation is the implementor's"


def case_start_by_ordering_relation_reads_the_files_collating_sequence(expect):
    # §1985:IX.4.7.4 GR4: "The comparison is made on the ascending key of reference according to the collating sequence of the
    # file", the implementor's; literals the sets order alike (a digit against a digit, a capital against a capital) find
    # the same record in each.
    def found(*statements, values=("'A1'", "'B2'")):
        got = _toks("       IDENTIFICATION DIVISION.", "       PROGRAM-ID. P.", "       ENVIRONMENT DIVISION.",
                    "       INPUT-OUTPUT SECTION.", "       FILE-CONTROL.", "           SELECT F ASSIGN TO 'F'",
                    "               ORGANIZATION IS INDEXED RECORD KEY IS K.", "           SELECT S ASSIGN TO 'S'",
                    "               ORGANIZATION IS RELATIVE RELATIVE KEY IS RK.", "       DATA DIVISION.",
                    "       FILE SECTION.", "       FD F.", "       01 R.", "           05 K PIC X(2).", "       FD S.",
                    "       01 SR PIC X.", "       WORKING-STORAGE SECTION.", "       01 RK PIC 9.", "       01 N PIC 99.",
                    "       PROCEDURE DIVISION.", *("           MOVE " + v + " TO K" for v in values),
                    *("           " + x for x in statements), "           STOP RUN.")
        return [i.operand for i in T.ordering_issues(got)]

    start = "a START on an indexed file that follows the order of a nonnumeric key"
    expect.equal("capitals then digits at one position, the same order in ASCII and EBCDIC", found(
        "START F KEY IS > K"), [])
    expect.equal("a digit against a letter at the first position they differ in", found(
        "START F KEY IS NOT LESS THAN K", values=("'A1'", "'1A'")), [start])
    expect.equal("a capital against a small letter", found("START F KEY IS >= K", values=("'AB'", "'Ab'")), [start])
    expect.equal("an equal START, and a START with no KEY phrase, find the key whatever the order", found(
        "START F KEY IS = K", "START F KEY IS EQUAL TO K", "START F", values=("'A1'", "'1A'")), [])
    expect.equal("a relative file's START is by number", found("START S KEY IS > RK", values=("'A1'", "'1A'")), [])

    # The key's values are what reaches its storage, from any item, any literal kind and any record over it.
    def keyed(data, *statements, files=()):
        got = _toks("       IDENTIFICATION DIVISION.", "       PROGRAM-ID. P.", "       ENVIRONMENT DIVISION.",
                    "       INPUT-OUTPUT SECTION.", "       FILE-CONTROL.", "           SELECT F ASSIGN TO 'F'",
                    "               ORGANIZATION IS INDEXED RECORD KEY IS K.", *files, "       DATA DIVISION.",
                    "       FILE SECTION.", "       FD F.", "       01 R.", "           05 K PIC X(3).",
                    "           05 D PIC X(4).", *data, "       PROCEDURE DIVISION.",
                    *("           " + x for x in statements), "           START F KEY IS > K.", "           STOP RUN.")
        return [i.operand for i in T.ordering_issues(got)]

    ws = ["       WORKING-STORAGE SECTION.", "       01 K1 PIC X(3) VALUE 'AAA'.", "       01 K2 PIC X(3) VALUE '111'."]
    expect.equal("two items, each with its own VALUE, moved into the key pool their values", keyed(
        ws, "MOVE K2 TO K", "WRITE R", "MOVE K1 TO K", "WRITE R"), [start])
    expect.equal("items whose values sort alike pass", keyed(
        ["       WORKING-STORAGE SECTION.", "       01 K1 PIC X(3) VALUE 'AAA'.", "       01 K2 PIC X(3) VALUE 'ABA'."],
        "MOVE K2 TO K", "WRITE R", "MOVE K1 TO K"), [])
    expect.equal("a numeric literal puts its digits in the key", keyed(
        ws, "MOVE 111 TO K", "WRITE R", "MOVE 'AAA' TO K"), [start])
    expect.equal("a key the program puts nothing in gives no evidence", keyed([]), [start])
    expect.equal("a record literal gives the key its first positions, the rest goes to D", keyed(
        [], "MOVE '001ZZZZ' TO R", "WRITE R", "MOVE '002AAAA' TO R", "WRITE R", "MOVE '001' TO K"), [])
    expect.equal("a record literal whose key positions part the sets", keyed(
        [], "MOVE '001ZZZZ' TO R", "WRITE R", "MOVE 'A02AAAA' TO R", "WRITE R", "MOVE '001' TO K"), [start])
    expect.equal("a WRITE FROM carries the sender's key positions", keyed(
        ["       WORKING-STORAGE SECTION.", "       01 W.", "           05 WK PIC X(3) VALUE 'A01'.",
         "           05 WD PIC X(4) VALUE '1234'."], "WRITE R FROM W", "MOVE '1AA' TO K"), [start])
    other = ["       FD G.", "       01 G2.", "           05 GK PIC X(3).", "           05 GD PIC X(4)."]
    for target, refused in (("'F'", [start]), ("'G'", [])):
        expect.equal(f"a record of another file ASSIGNed to {target} writes the key's file when the name is the same",
                     keyed(other, "MOVE 'B01' TO K", "MOVE '1A0XXXX' TO G2", "WRITE G2",
                           files=[f"           SELECT G ASSIGN TO {target} ORGANIZATION IS INDEXED RECORD KEY IS GK."]),
                     refused)
    expect.equal("a STRING into the key puts its operands at a position the lint does not follow", keyed(
        [], "MOVE 'AAA' TO K", "STRING '1' 'A' DELIMITED BY SIZE INTO K"), [start])


def case_storage_a_computational_item_written_only_by_its_own_description(expect):
    # The must-accept arm: §1985:VI.5.14.4 GR3 makes the representation the implementor's, not the value a program
    # gives the item through its own description; INITIALIZE writes each elementary item by its own description
    # (§1985:VI.6.17.4 GR2) and so does MOVE CORRESPONDING.
    data = ["       01 G.", "          05 B PIC S9(4) COMP.", "          05 P PIC 9(3) PACKED-DECIMAL.",
            "       01 H.", "          05 B PIC S9(4) COMP.", "       66 BR RENAMES P."]
    stmts = ["MOVE 12 TO B OF G", "ADD 3 TO B OF G", "COMPUTE P = B OF G * 2", "INITIALIZE G",
             "MOVE CORRESPONDING G TO H", "MOVE B OF G TO E-ED", "IF P = 30 DISPLAY 'P30'."]
    expect.equal("no issue", _storage(data, *stmts), [])
    expect.equal("both items are offered to the rewrite, a RENAMES of one item alone with them", _offered(data, *stmts),
                 ["B", "BR", "P"])


def case_storage_the_bytes_of_an_interchange_format_are_the_standards(expect):
    """§2023:13.18.60.4 GR14 to GR19: FLOAT-BINARY-64 HIGH-ORDER-LEFT is binary64 of ISO/IEC 60559, its high-order byte first; GR20: a
    decimal format has an encoding too; GR21: "The representation and length of a data item described with USAGE ... FLOAT-LONG ...
    is implementor-defined"."""
    def read(usage, *more):
        return _storage(["       01 X PIC X(8).", "       01 F REDEFINES X", f"          USAGE {usage}.", *more], 'MOVE X"8000000000000000" TO X',
                        'IF F IS NEGATIVE DISPLAY "NEG" END-IF')

    def written(usage):
        return _storage(["       01 X PIC X(8).", "       01 F REDEFINES X", f"          USAGE {usage}."], "MOVE 1 TO F", 'IF X = "A" DISPLAY "A" END-IF')

    for usage in ("FLOAT-BINARY-64 HIGH-ORDER-LEFT", "FLOAT-BINARY-32 HIGH-ORDER-RIGHT"):
        expect.equal(f"{usage}: its value is read from bytes, and its bytes are read", (read(usage), written(usage)), ([], []))
    for usage in ("FLOAT-BINARY-64", "FLOAT-LONG", "FLOAT-DECIMAL-16 HIGH-ORDER-LEFT", "FLOAT-DECIMAL-16 DECIMAL-ENCODING", "COMP"):
        expect.equal(f"{usage}: the implementor's", (read(usage), written(usage)), ([("F", READ)], [("X", HOLDS)]))
    decimal = "FLOAT-DECIMAL-16 DECIMAL-ENCODING HIGH-ORDER-LEFT"
    expect.equal("a decimal value is read from bytes, and has several representations", (read(decimal), written(decimal)), ([], [("X", HOLDS)]))
    in_group = ["       01 G.", "          05 X PIC X(8).", "          05 F REDEFINES X USAGE FLOAT-BINARY-64 HIGH-ORDER-LEFT."]
    use = ('MOVE X"80" TO X', 'IF F IS NEGATIVE DISPLAY "NEG" END-IF')
    expect.equal("in a record of items whose size is the standard's", _storage([*in_group, "          05 N PIC 9(4)."], *use), [])
    expect.equal("beside one whose size is the implementor's", _storage([*in_group, "          05 N PIC 9(4) COMP."], *use), [("F", READ)])
    expect.equal("synchronized", read("FLOAT-BINARY-64 HIGH-ORDER-LEFT SYNC"), [("F", READ)])

    def implied(outer, inner):
        toks = _toks("       IDENTIFICATION DIVISION.", "       PROGRAM-ID. P.", *outer, "       PROCEDURE DIVISION.", "           STOP RUN.",
                     "       IDENTIFICATION DIVISION.", "       PROGRAM-ID. Q.", *inner, "       DATA DIVISION.",
                     "       WORKING-STORAGE SECTION.", "       01 X PIC X(8).", "       01 F REDEFINES X USAGE FLOAT-BINARY-64.",
                     "       PROCEDURE DIVISION.", '           MOVE X"80" TO X', '           IF F IS NEGATIVE DISPLAY "NEG" END-IF.',
                     "       END PROGRAM Q.", "       END PROGRAM P.")
        return [i.operand for i in T.storage_issues(toks)]

    clause = ["       OPTIONS.", "           FLOAT-BINARY DEFAULT IS HIGH-ORDER-LEFT."]
    expect.equal("the OPTIONS paragraph says the order, for the programs it contains too (§2023:11.9.4 GR1)",
                 (implied([], []), implied([], clause), implied(clause, [])), (["F"], [], []))


def case_storage_a_bit_group_is_an_elementary_item(expect):
    # §2002:13.16.27.3 GR1b: a bit group "is treated as though it were an elementary data item of usage bit"; its
    # items sit at the bit positions §2002:8.5.1.5.3 gives, and a group within it is a bit group too (§2002:13.14.3
    # GR1). A MOVE to or from it is a boolean move, not one of characters. An alphanumeric group of bit items is not.
    data = ["       01 WG GROUP-USAGE BIT.", "          05 WA PIC 1(3).", "          05 WS.",
            "             10 WC PIC 1(5).", "       01 T8 PIC 1(8) USAGE BIT.", "       01 AG.",
            "          05 AA PIC 1(3) USAGE BIT.", "          05 AB PIC 1(5) USAGE BIT."]
    expect.equal("a literal moved to the bit group, its items and the group read",
                 _storage(data, 'MOVE B"101" TO WG', 'IF WA = B"101" AND WC = B"00000" DISPLAY "OK".',
                          "MOVE WG TO T8", 'MOVE T8 TO WS', 'IF T8 = WG DISPLAY "OK".'), [])
    expect.equal("an alphanumeric group of bit items written as characters",
                 _storage(data, 'MOVE "AB" TO AG', 'IF AA = B"101" DISPLAY "OK".'), [("AA", READ)])


def case_storage_bytes_flow_out_of_a_representation(expect):
    # R2-1: §1985:VI.6.19.4 GR5 moves a group's bytes with no conversion, so the receiver holds the implementor's
    # representation of the items the sender holds, whatever its own description.
    data = ["       01 G.", "          05 GX PIC X.", "          05 GB PIC S9(4) COMP.", "       01 X PIC X(3).",
            "       01 S3 PIC S9(3).", "       01 T.", "          05 T1 PIC X.", "          05 T2 PIC XX.",
            "       01 H.", "          05 HX PIC X.", "          05 HB PIC S9(4) COMP.", "       01 U PIC X(3)."]
    expect.equal("a group holding a COMP item moved to an alphanumeric item",
                 _storage(data, "MOVE 5 TO GB", "MOVE G TO X", "DISPLAY X"), [("X", HOLDS)])
    expect.equal("a signed display item moved to a group of alphanumeric items",
                 _storage(data, "MOVE -12 TO S3", "MOVE S3 TO T", "DISPLAY T1 T2"), [("T1", HOLDS), ("T2", HOLDS)])
    expect.equal("a copy of a copy is followed, in either order of the statements",
                 _storage(data, "MOVE T TO U", "DISPLAY U", "MOVE S3 TO T"), [("U", HOLDS)])
    expect.equal("an elementary copy of such an item is refused where it reads it",
                 _storage(data, "MOVE G TO X", "MOVE X TO U"), [("X", HOLDS)])
    expect.equal("a group moved to a group of the same layout is an item-for-item copy (R2-3, §1985:VI.5.14.4 GR8)",
                 _storage(data, "MOVE 1 TO GB", "MOVE G TO H", "MOVE HB TO E-ED", "DISPLAY HX"), [])
    expect.equal("and carries a foreign value across",
                 _storage(data, "MOVE SPACES TO G", "MOVE G TO H", "MOVE HB TO E-ED"), [("HB", READ)])
    expect.equal("the receiver of the copy is written there, not read", _storage(data, "MOVE G TO X"), [])


def case_storage_of_a_file_whose_records_a_select_when_clause_selects(expect):
    """§2002:13.16.49.3 GR3, §2002:13.16.22.3 GR2 and GR11."""
    def refused(clause, select):
        return sorted(i.operand for i in T.storage_issues(_toks(
            "       IDENTIFICATION DIVISION.", "       PROGRAM-ID. P.", "       ENVIRONMENT DIVISION.",
            "       INPUT-OUTPUT SECTION.", "       FILE-CONTROL.", "           SELECT F ASSIGN TO 'F'.",
            "       DATA DIVISION.", "       FILE SECTION.", f"       FD F {clause}.",
            f"       01 FR {select}.", "          05 FC PIC X(4).", f"       01 FN {select}.",
            "          05 FB PIC S9(4) COMP.", "       PROCEDURE DIVISION.", "           READ F.",
            "           DISPLAY 'X' FB.")))
    when = "SELECT WHEN OTHER"
    expect.equal("records of a CODE-SET or a FORMAT file with SELECT WHEN clauses do not hold each other's bytes",
                 [refused("CODE-SET IS A", when), refused("FORMAT CHARACTER", when)], [[], []])
    expect.equal("the same records without the clause, or of a file without the conversion, do",
                 [refused("CODE-SET IS A", ""), refused("", when)], [["FB"]] * 2)


def case_storage_file_records(expect):
    toks = _toks("       IDENTIFICATION DIVISION.", "       PROGRAM-ID. P.", "       ENVIRONMENT DIVISION.",
                 "       INPUT-OUTPUT SECTION.", "       FILE-CONTROL.", "           SELECT F ASSIGN TO 'F'.",
                 "           SELECT K ASSIGN TO 'K'.", "       DATA DIVISION.", "       FILE SECTION.", "       FD F.",
                 "       01 FR PIC X(4).", "       01 FN.", "          05 FB PIC S9(4) COMP.", "       FD K.",
                 "       01 KR.", "          05 KB PIC S9(4) COMP.", "       WORKING-STORAGE SECTION.", "       01 W.",
                 "          05 WB PIC S9(4) COMP.", "       01 V.", "          05 VB PIC S9(4) COMP.",
                 "          05 VX PIC X.",
                 "       PROCEDURE DIVISION.", "           READ F INTO W.", "           READ K.",
                 "           WRITE KR FROM V.", "           DISPLAY 'X' FB WB KB VB.")
    expect.equal("two records of one file share storage and a READ writes both; READ INTO moves the one of another layout as "
                 "characters, and WRITE FROM leaves the item that stands first in both groups its value", sorted(i.operand for i in T.storage_issues(toks)), ["FB", "WB"])


def case_storage_other_copies(expect):
    # R2-5: an UNSTRING into a group, a MOVE CORRESPONDING pair with a group in it, a CALL whose callee describes the
    # argument another way.
    data = ["       01 S PIC X(6).", "       01 G.", "          05 GB PIC S9(4) COMP.", "       01 G1.",
            "          05 K PIC XX.", "       01 G2.", "          05 K.", "             10 KB PIC S9(4) COMP.",
            "       01 G3.", "          05 K.", "             10 KX PIC XX."]
    expect.equal("UNSTRING INTO a group", _storage(data, "UNSTRING S DELIMITED BY ',' INTO G", "MOVE GB TO E-ED"),
                 [("GB", READ)])
    expect.equal("an UNSTRING into elementary items with DELIMITER IN and COUNT IN phrases writes none as characters",
                 _storage(data, "UNSTRING S DELIMITED BY ',' INTO S DELIMITER IN S COUNT IN GB", "MOVE GB TO E-ED"), [])
    expect.equal("MOVE CORRESPONDING whose receiving pair is a group",
                 _storage(data, "MOVE CORRESPONDING G1 TO G2", "MOVE KB TO E-ED"), [("KB", READ)])
    expect.equal("and whose sending pair is one",
                 _storage(data, "MOVE 3 TO KB", "MOVE CORR G2 TO G1", "DISPLAY K OF G1"), [("K", HOLDS)])
    expect.equal("a pair of two groups is no CORRESPONDING pair of a MOVE (§1985:VI.6.4.3 GR2)",
                 _storage(data, "MOVE CORR G2 TO G3", "DISPLAY KX"), [])

    def call(callee_linkage, *callee):
        toks = _toks("       IDENTIFICATION DIVISION.", "       PROGRAM-ID. P.", "       DATA DIVISION.",
                     "       WORKING-STORAGE SECTION.", *data, "       01 E-ED PIC +9999.", "       PROCEDURE DIVISION.",
                     "           CALL 'SUB' USING G.", "           MOVE GB TO E-ED.", "           STOP RUN.",
                     "       IDENTIFICATION DIVISION.", "       PROGRAM-ID. SUB.", "       DATA DIVISION.",
                     "       LINKAGE SECTION.", *callee_linkage, "       PROCEDURE DIVISION USING L.",
                     *("           " + c for c in callee), "           EXIT PROGRAM.", "       END PROGRAM SUB.",
                     "       END PROGRAM P.")
        return sorted({(i.operand, i.why.split(":")[0]) for i in T.storage_issues(toks)})

    expect.equal("a CALL BY REFERENCE whose callee describes the argument another way",
                 call(["       01 L PIC XX."], "MOVE 'AB' TO L.", "DISPLAY L."), [("GB", READ), ("L", HOLDS)])
    expect.equal("a callee that describes it alike", call(["       01 L.", "          05 LB PIC S9(4) COMP."],
                                                          "ADD 1 TO LB."), [])


def case_storage_overlapping_move(expect):
    data = ["       01 A1.", "          05 AD PIC 9(6) VALUE 123456.", "       01 A2 REDEFINES A1.",
            "          05 FILLER PIC X.", "          05 AN PIC 9(4).", "       01 W.", "          05 W1 PIC X(3).",
            "          05 W2 PIC X(3).", "       01 T.", "          05 TX PIC X OCCURS 3."]
    expect.equal("a MOVE between redefinitions or into an item of its own sender is undefined (§1985:VI.6.4.5); "
                 "two items of one record that hold no one another and one entry are not",
                 _storage(data, "MOVE AD TO AN", "MOVE W TO W2", "MOVE W1 TO W2", "MOVE TX (1) TO TX (2)"),
                 [("MOVE AD TO AN", OVERLAP), ("MOVE W TO W2", OVERLAP)])


def case_storage_redefines_either_way(expect):
    data = ["       01 A1.", "          05 AD PIC 9(4) VALUE 1234.", "       01 A2 REDEFINES A1.",
            "          05 AB PIC 9(4) COMP.", "       01 C1 PIC S9(4) COMP.", "       01 C2 REDEFINES C1 PIC XX."]
    expect.equal("a computational item whose area another description writes (a VALUE, a name the program uses) is "
                 "refused", _storage(data, "MOVE AB TO E-ED", "MOVE 'AB' TO C2", "IF C1 = 0 DISPLAY 'Z'."),
                 [("AB", READ), ("C1", READ)])
    expect.equal("one written only through its own description is not (R2-3)",
                 _storage(data, "MOVE 7 TO C1", "MOVE C1 TO E-ED"), [])
    expect.equal("the display item redefined by a named computational one holds its bytes; an unwritten redefinition "
                 "leaves C1 offered", _offered(data, "DISPLAY AB C1"), ["C1"])
    expect.equal("a display item sharing storage with an unwritten view is not refused", _storage(data, "DISPLAY AD"),
                 [])
    expect.equal("a display item whose area a computational view writes is (its bytes are the implementor's)",
                 _storage(data, "MOVE 5 TO AB", "DISPLAY AD"), [("AD", HOLDS)])
    expect.equal("an item of a signed display redefinition is (its sign is the implementor's)",
                 _storage(["       01 S1 PIC S9(3).", "       01 S2 REDEFINES S1 PIC X(3)."], "MOVE 'ABC' TO S2",
                          "MOVE S1 TO E-ED"), [("S1", READ)])


def case_storage_renames_span(expect):
    data = ["       01 R.", "          05 RA PIC XX.", "          05 RB PIC 9(4) BINARY.", "          05 RC PIC X.",
            "       66 RM RENAMES RA THRU RB.", "       01 Q.", "          05 QG.", "             10 QB PIC 9(4) BINARY.",
            "       66 QR RENAMES QG.", "       01 X4 PIC X(4)."]
    expect.equal("an item a THRU span or a RENAMES of its group writes as characters is refused, and so is what the "
                 "span is copied to", _storage(data, "MOVE 'ABCD' TO RM", "MOVE SPACES TO QR", "MOVE RB TO E-ED",
                                               "MOVE QB TO E-ED", "MOVE QR TO X4", "DISPLAY X4"),
                 [("QB", READ), ("RB", READ), ("X4", HOLDS)])
    expect.equal("a span the program never writes leaves its items their own (§1985:VI.5.11.4 GR1)",
                 _storage(data, "MOVE 1 TO RB QB", "MOVE RB TO E-ED", "MOVE QB TO E-ED"), [])


def case_storage_written_as_characters(expect):
    data = ["       01 G.", "          05 GX PIC X.", "          05 GB PIC S9(4) COMP.", "       01 S PIC X(3).",
            "       01 B2 PIC S9(4) COMP.", "       01 B3 PIC S9(4) COMP.", "       01 B4 PIC S9(4) COMP."]
    for stmt in ("MOVE HIGH-VALUES TO G", "MOVE SPACE TO G", "MOVE S TO G", "MOVE ZERO TO G", "MOVE 'AB' TO GX G",
                 "ACCEPT G", "INSPECT G REPLACING ALL 'A' BY 'B'", "MOVE G(1:2) TO S", "MOVE S TO G(1:2)"):
        want = [] if stmt == "MOVE G(1:2) TO S" else [("GB", READ)]
        expect.equal(f"{stmt}: a group receiving characters", _storage(data, stmt, "MOVE GB TO E-ED"), want)
    expect.equal("a group sent to an elementary computational item; an ACCEPT of one",
                 _storage(data, "MOVE G TO B2", "ACCEPT B3", "MOVE B2 TO E-ED", "IF B3 = 1 DISPLAY 'Y'.", "ADD 1 TO B4",
                          "MOVE B4 TO E-ED"), [("B2", READ), ("B3", READ)])
    expect.equal("the reason names the statement", [i.why.split(": ")[1].split(" (")[0] for i in T.storage_issues(_toks(
        "       IDENTIFICATION DIVISION.", "       PROGRAM-ID. P.", "       DATA DIVISION.", "       WORKING-STORAGE SECTION.",
        *data, "       PROCEDURE DIVISION.", "           MOVE SPACE TO G.", "           DISPLAY GB."))],
                 ["the MOVE at line 13 writes it as characters"])


def case_sum_counter_has_an_operational_sign(expect):
    toks = _toks("       IDENTIFICATION DIVISION.", "       PROGRAM-ID. P.", "       DATA DIVISION.",
                 "       REPORT SECTION.", "       RD R.", "       01 TYPE DETAIL.", "          02 SK COLUMN 3 PIC 999 SUM A.",
                 "       PROCEDURE DIVISION.", "           DISPLAY SK.")
    expect("a SUM clause's counter is numeric with an operational sign (§1985:XIII.3.19.4 GR1), its display the implementor's",
           [i.why for i in T.display_issues(toks)] == ["a data item of class numeric (signed, its operational sign not separate)"])


def case_symbolic_characters_are_the_implementors(expect):
    env = ["       ENVIRONMENT DIVISION.", "       CONFIGURATION SECTION.", "       SPECIAL-NAMES.",
           "           SYMBOLIC CHARACTERS S1 S2 ARE 1 2 IN AL2 S3 IS 66", "           CLASS C1 IS 'A'.", ]
    data = ["       WORKING-STORAGE SECTION.", "       01 W PIC X."]
    got = _toks("       IDENTIFICATION DIVISION.", "       PROGRAM-ID. P.", *env, "       DATA DIVISION.", *data,
                "       PROCEDURE DIVISION.", "           DISPLAY S1 S3 W C1.")
    expect.equal("each symbolic-character is named, a CLASS name after them is not", sorted(
        T.symbolic_characters([t for u in T.source_units(got) for t in u.environment])), ["S1", "S2", "S3"])
    expect.equal("a DISPLAY of one is refused as a symbolic-character, not as unclassifiable",
                 [i.why for i in T.display_issues(got)][:2], ["a data item of class " + T.SYMBOLIC_CLASS] * 2 + [])


def case_symbolic_characters_of_an_alphabet_of_literals_are_fixed(expect):
    """§2002:8.3.1.2.5.3 GR9: the character is the one the named alphabet gives the ordinal position."""
    env = ("       ENVIRONMENT DIVISION.", "       CONFIGURATION SECTION.", "       SPECIAL-NAMES.",
           '           ALPHABET AL IS "A" "B"', "           SYMBOLIC CHARACTERS S-B IS 2 IN AL S-N IS 3.")
    data = ("       WORKING-STORAGE SECTION.", "       01 X PIC X.")
    expect.equal("the one the native set decides is refused", _issues(data, "S-B.", "S-N.", environment=env), ["S-N"])


def case_symbolic_holders_show_the_native_characters_too(expect):
    # §1985:VI.4.5.4 GR8: without an IN phrase the character is the native set's; the item a MOVE, a STRING, an INSPECT or an
    # INITIALIZE puts it in shows the same character. An IN phrase naming an alphabet of literals that lists the place fixes it.
    def found(clause, *shown):
        got = _toks("       IDENTIFICATION DIVISION.", "       PROGRAM-ID. P.", "       ENVIRONMENT DIVISION.",
                    "       CONFIGURATION SECTION.", "       SPECIAL-NAMES.", *clause, "       DATA DIVISION.",
                    "       WORKING-STORAGE SECTION.", "       01 X PIC X(2).", "       01 Y PIC X(2).",
                    "       01 Z PIC X(2).", "       01 W PIC X(2).", "       PROCEDURE DIVISION.", *shown, "           STOP RUN.")
        return [i.operand for i in T.display_issues(got)]

    native = ["           SYMBOLIC CHARACTERS BANG IS 34."]
    expect.equal("a MOVE, and a MOVE of what it filled", found(
        native, "           MOVE BANG TO X", "           MOVE X TO Y", "           DISPLAY X Y"), ["X", "Y"])
    expect.equal("a STRING, an INSPECT and an INITIALIZE", found(
        native, "           STRING BANG DELIMITED BY SIZE INTO X", "           INSPECT Y REPLACING ALL ' ' BY BANG",
        "           INITIALIZE Z REPLACING ALPHANUMERIC DATA BY BANG", "           DISPLAY X Y Z W"), ["X", "Y", "Z"])
    expect.equal("a literal item beside them is shown", found(native, "           MOVE 'A' TO X", "           DISPLAY X"), [])
    expect.equal("the IN phrase of an alphabet of literals that lists the place fixes the character", found(
        ["           ALPHABET PUNCT IS '*' '-'", "           SYMBOLIC CHARACTERS STAR IS 1 IN PUNCT."],
        "           MOVE STAR TO X", "           DISPLAY X"), [])
    expect.equal("a place the alphabet does not list is the native set's", found(
        ["           ALPHABET PUNCT IS '*' '-'", "           SYMBOLIC CHARACTERS STAR IS 3 IN PUNCT."],
        "           MOVE STAR TO X", "           DISPLAY X"), ["X"])


EVERY_EDITION = ("85", "2002", "2014", "2023")


def _usage_issues(editions, *ws):
    toks = _toks("       IDENTIFICATION DIVISION.", "       PROGRAM-ID. P.", "       DATA DIVISION.",
                 "       WORKING-STORAGE SECTION.", *ws, "       PROCEDURE DIVISION.", "           STOP RUN.")
    return T.usage_issues(toks, editions)


def _usages(editions, *ws):
    return [i.operand for i in _usage_issues(editions, *ws)]


def case_system_name_issues_cite_the_oldest_accepted_edition(expect):
    def why(editions):
        toks = _toks(*_SYSTEM_HEAD, _CONFIGURATION, "       SOURCE-COMPUTER. HOST.", "       PROCEDURE DIVISION.")
        return [i.why for i in T.system_name_issues(toks, editions)]

    expect("a test accepted at 85 cites Annex C item 8 and the formation rule",
                all("(§1985:C.2 item 8; §1985:IV.4.2.2.1.2 p1)" in w for w in why(("85", "2002"))) and why(("85",)))
    expect("a test accepted from 2002 cites 2002's formation rule and no 1985 clause",
                why(("2002", "2014")) and all("§2002:8.3.1.1.2 p1" in w and "§1985" not in w for w in why(("2002", "2014"))))
    expect.equal("an edition the table does not hold refuses nothing", why(("2099",)), [])


def _environment(*lines):
    """The tokens of a one-unit program whose SPECIAL-NAMES paragraph holds `lines`."""
    return _toks(*_SYSTEM_HEAD, _CONFIGURATION, "       SPECIAL-NAMES.", *("           " + x for x in lines),
                 "       PROCEDURE DIVISION.", "           STOP RUN.")


def case_a_placeholder_stands_for_a_name_of_its_own_kind_alone(expect):
    # PB9168. "The implementor shall specify the names that are available for switch-name-1, feature-name-1, and device-name-1"
    # (§2014:12.3.6.2 SR8), so an entry is portable only with the placeholder of its kind.
    def system(*entries):
        return [i.operand for i in T.system_name_issues(_environment(*entries), ("2014",), ())]
    expect.equal("a switch, a feature and a device by their placeholders, in any case", system(
        "SUITE-SWITCH IS SW ON STATUS IS SW-ON OFF STATUS IS SW-OFF", "suite-feature IS TOP-LINE", "SUITE-DISPLAY-DEVICE DEV",
        "SUITE-ACCEPT-DEVICE IS KEYS."), [])
    expect.equal("the placeholder of a device or a feature has no status", system(
        "SUITE-DISPLAY-DEVICE IS DEV ON STATUS IS D-ON", "SUITE-FEATURE IS F OFF STATUS IS F-OFF."),
        ["SPECIAL-NAMES SUITE-DISPLAY-DEVICE", "SPECIAL-NAMES SUITE-FEATURE", "SUITE-DISPLAY-DEVICE", "SUITE-FEATURE"])
    expect.equal("a placeholder of a locale is refused where a switch-name stands", system("SUITE-LOCALE IS SW."),
                 ["SPECIAL-NAMES SUITE-LOCALE", "SUITE-LOCALE"])
    expect.equal("a placeholder used as a data-name is refused",
                 _system_issues(("2014",), data=("       WORKING-STORAGE SECTION.", "       01 SUITE-SWITCH PIC X.")),
                 [("SUITE-SWITCH", 6)])


def case_a_locale_or_an_ordering_table_written_out_is_refused(expect):
    # "The implementor specifies the allowable external-locale-names and the allowable content of literal-4"
    # (§2023:12.3.7.4 GR5); "The implementor specifies the allowable content of literal-9" (GR17).
    def written(*clauses):
        return [i.operand for i in T.written_out_names(_environment(*clauses))]
    expect.equal("the placeholders pass", written(
        "LOCALE L1 IS SUITE-LOCALE", "LOCALE L2 SUITE-LOCALE-2", "LOCALE L3 IS SUITE-LOCALE-NAME",
        "LOCALE L4 IS SUITE-LOCALE-MISSING", "LOCALE L5 IS SUITE-LOCALE-INCOMPLETE",
        "ORDER TABLE O2 IS SUITE-ORDER-TABLE-MISSING",
        "ORDER TABLE O3 IS SUITE-OTHER-ORDER-TABLE",
        "ORDER TABLE OT IS SUITE-ORDER-TABLE."), [])
    expect.equal("nor are the placeholders of the national literals and of a partial order", written(
        "LOCALE L1 IS SUITE-LOCALE-NATIONAL", "LOCALE L2 IS SUITE-PARTIAL-LC-COLLATE", "LOCALE L3 IS SUITE-LONGER-LC-TIME",
        "ORDER TABLE OT IS SUITE-ORDER-TABLE-NATIONAL."), [])
    expect.equal("nor those of a locale that differs in one thing", written(
        "LOCALE L1 IS SUITE-WIDER-LC-CTYPE", "LOCALE L2 IS SUITE-DISTINCT-LC-NUMERIC", "LOCALE L3 IS SUITE-OTHER-LC-MONETARY-SIGN",
        "LOCALE L4 IS SUITE-OTHER-LC-MONETARY-GROUP."), [])
    expect.equal("the currency of a locale names no locale", written("LOCALE L1 IS SUITE-LOCALE-CURRENCY."),
                 ["LOCALE IS SUITE-LOCALE-CURRENCY"])
    expect.equal("a literal, a national literal, a word and an ordering table's literal are refused", written(
        'LOCALE L1 IS "en-US"', 'LOCALE L2 IS N"C"', "LOCALE L3 IS TR", 'ORDER TABLE OT IS "ISO14651_2010_TABLE1".'),
        ['LOCALE IS "en-US"', 'LOCALE IS N"C"', "LOCALE IS TR", 'ORDER TABLE IS "ISO14651_2010_TABLE1"'])
    expect.equal("the placeholder of the other clause is refused", written("LOCALE L1 IS SUITE-ORDER-TABLE."),
                 ["LOCALE IS SUITE-ORDER-TABLE"])
    expect.equal("what the syntax rules refuse everywhere is no written-out name (SR10, SR11)", written(
        "LOCALE L1 IS 5", 'LOCALE L2 IS B"1"', 'LOCALE L3 IS ""', "ORDER TABLE OT IS SPACES."), [])


def case_upon_the_mnemonic_name_of_a_placeholder(expect):
    def upon(name):
        toks = _toks(*_SYSTEM_HEAD, _CONFIGURATION, "       SPECIAL-NAMES.", "           SUITE-DISPLAY-DEVICE IS DEV",
                     "           SUITE-SWITCH SW", "           SUITE-ACCEPT-DEVICE IS KEYS", "           SUITE-FEATURE IS TOP-LINE.", "       PROCEDURE DIVISION.",
                     f"           DISPLAY \"A\" UPON {name}.", "           STOP RUN.")
        return [i.operand for i in T.display_issues(toks)]
    expect.equal("the placeholder's device is the standard display device", upon("DEV"), [])
    expect.equal("a switch, a feature, an input device and a name no paragraph specifies are not",
                 [upon(n) for n in ("SW", "TOP-LINE", "KEYS", "NOWHERE-NAMED")], [["UPON"]] * 4)


def case_a_numeric_sort_key_of_usage_national_is_numeric(expect):
    # §2023:8.5.2.1 Table 2: an item of category numeric is of class numeric whatever its usage, so no collating sequence
    # orders the key (§2014:14.9.36.3 GR4a: the rules for comparison of operands in a relation condition).
    def reads(picture):
        toks = _toks("       IDENTIFICATION DIVISION.", "       PROGRAM-ID. P.", "       DATA DIVISION.", "       FILE SECTION.",
                     "       SD SW.", f"       01 K PIC {picture} USAGE NATIONAL.", "       PROCEDURE DIVISION.",
                     "           SORT SW ASCENDING KEY K USING F GIVING G.", "           STOP RUN.")
        return [i.operand for i in T.ordering_issues(toks)]
    expect.equal("a digit item is no nonnumeric key, a character item is one", [reads("9"), len(reads("N"))], [[], 1])


def case_the_free_form_part_of_a_fixed_form_text_has_no_margin(expect):
    long = " " * 80 + "DISPLAY X."
    expect.equal("the lines a SOURCE FORMAT directive puts in free form are not judged", cobol_text.program_text_past_margin(
        "\n".join(["       >>SOURCE FORMAT IS FREE", long, ">>SOURCE FIXED", long])), [4])


def case_the_partial_word_phrases_replace_the_end_of_a_text_word(expect):
    """§2002:7.1.2.3 GR10, §2002:7.1.3.3 GR8b, GR8f."""
    lib = _toks("       XX-A OLD-XX XX.")
    copy = _toks("       COPY T REPLACING LEADING ==XX== BY ==YY==", "           TRAILING ==-XX== BY == ==.")
    expect.equal("LEADING and TRAILING, a partial-word-2 of no text word deleting the match",
                 [t.text for t in cobol_text.expand_copies(copy, lambda n: lib)], ["YY-A", "OLD", "YY", "."])
    named = _toks("       REPLACE LEADING BY TRAILING. LEADING-A LEADING.")
    expect.equal("LEADING with no pseudo-text delimiters is a word", [t.text for t in cobol_text.apply_replace_statements(named)],
                 ["LEADING-A", "TRAILING", "."])


def case_usage_a_later_edition_usage_is_refused_below_it(expect):
    # PB6880: the 2002 format adds the sized binaries, BIT, FLOAT-SHORT, FLOAT-LONG, FLOAT-EXTENDED, NATIONAL, OBJECT
    # REFERENCE, POINTER and PROGRAM-POINTER (§2002:13.16.58.1); the 2014 format the FLOAT-BINARY and FLOAT-DECIMAL
    # usages and FUNCTION-POINTER (§2014:13.18.60.1); the 2023 format MESSAGE-TAG (§2023:13.18.60.2). A test is held to
    # the format of every edition it is accepted at.
    added = {"2002": ("BINARY-CHAR", "BINARY-SHORT UNSIGNED", "BINARY-LONG", "BINARY-DOUBLE", "FLOAT-SHORT", "FLOAT-LONG",
                      "FLOAT-EXTENDED", "NATIONAL", "BIT", "POINTER", "PROGRAM-POINTER", "OBJECT REFERENCE"),
             "2014": ("FLOAT-BINARY-32", "FLOAT-BINARY-64", "FLOAT-BINARY-128", "FLOAT-DECIMAL-16", "FLOAT-DECIMAL-34",
                      "FUNCTION-POINTER TO P"),
             "2023": ("MESSAGE-TAG",)}
    for since, texts in added.items():
        for text in texts:
            word = text.split()[0]
            entry = f"       01 A USAGE IS {text}."
            for ed in EVERY_EDITION:
                below = EVERY_EDITION.index(ed) < EVERY_EDITION.index(since)
                expect.equal(f"{word} at {ed} (named from {since})", _usages((ed,), entry), [f"USAGE {word}"] if below else [])
            expect.equal(f"{word} in a test accepted at 85 and {since}: the 85 format lacks it",
                         _usages(("85", since), entry), [f"USAGE {word}"])


def case_usage_an_implementor_usage_is_refused_at_every_edition(expect):
    # PB6852: no edition's USAGE format (§1985:VI.5.14.2, §2002:13.16.58.1, §2014:13.18.60.1, §2023:13.18.60.2) names
    # COMP-1 to COMP-5, COMP-X or COMPUTATIONAL-n: they are the implementor's.
    for word in ("COMP-1", "COMP-2", "COMP-3", "COMP-4", "COMP-5", "COMP-X", "COMPUTATIONAL-3"):
        for ed in EVERY_EDITION:
            expect.equal(f"{word} is no {ed} usage", _usages((ed,), f"       01 A PIC S9(4) {word}."), [f"USAGE {word}"])
        expect.equal(f"USAGE IS {word} in a group's subordinate entry",
                     _usages(("85",), "       01 G.", f"          05 B PIC 9 USAGE IS {word}."), [f"USAGE {word}"])
    expect.equal("the usages every format names are not refused at any edition",
                 _usages(EVERY_EDITION, "       01 A PIC S9(4) COMP.", "       01 B PIC S9(4) COMPUTATIONAL.",
                         "       01 C PIC S9(4) BINARY.", "       01 D PIC S9(4) PACKED-DECIMAL.",
                         "       01 E PIC X USAGE DISPLAY.", "       01 F USAGE INDEX."), [])
    expect.equal("a word in a name slot is a user word, no usage",
                 _usages(("85",), "       01 T.", "          05 TX PIC X OCCURS 3 INDEXED BY COMP-3."), [])
    expect.equal("an index-name spelled as a later edition's usage is a user word",
                 _usages(("85",), "       01 T.", "          05 TX PIC X OCCURS 3 INDEXED BY POINTER."), [])
    expect.equal("the word a GROUP-USAGE clause names is that clause's, no usage",
                 _usages(("85",), "       01 G GROUP-USAGE IS NATIONAL."), [])
    expect.equal("an edition the table does not hold refuses nothing", _usages(("2099",), "       01 A PIC 9 COMP-3."), [])
    expect.equal("the line is the entry's own",
                 [i.line for i in _usage_issues(("85",), "       01 A PIC X.", "       01 B PIC 9 COMP-3.")], [6])


def case_usage_message_cites_the_format_of_the_accepted_edition(expect):
    # PB6880: the message cites the USAGE format (§1985:VI.5.14.2), not a syntax rule, and names an edition the test is
    # accepted at: pb3538 is accepted from 2002 on, so it is never said to be wrong "in 1985".
    why = lambda editions, entry: [i.why for i in _usage_issues(editions, entry)]
    expect.equal("a 1985 test", why(("85",), "       01 A USAGE NATIONAL."),
                 ["NATIONAL is no usage of the 1985 USAGE format (§1985:VI.5.14.2), an edition this test is accepted at"])
    expect.equal("a test accepted from 2002 on is judged at 2002 and never at 1985",
                 why(("2002", "2014", "2023"), "       01 A PIC 9 COMP-5."),
                 ["COMP-5 is no usage of the 2002 USAGE format (§2002:13.16.58.1), an edition this test is accepted at"])
    expect.equal("the oldest accepted edition whose format lacks the word is named", why(("2014", "2023"), "       01 A MESSAGE-TAG."),
                 ["MESSAGE-TAG is no usage of the 2014 USAGE format (§2014:13.18.60.1), an edition this test is accepted at"])
    expect.equal("a format a test is accepted at that names the word refuses nothing",
                 why(("2002", "2014", "2023"), "       01 A PIC N USAGE NATIONAL."), [])


_RELATION_DATA = ["       DATA DIVISION.", "       WORKING-STORAGE SECTION.", "       01 N PIC 9 VALUE 1.",
                  "       01 TB.", "          05 TE PIC 9 OCCURS 3 TIMES INDEXED BY IX.", "       01 TX PIC X(4)."]
_Y = ' DISPLAY "Y".'


def _relation_program(*statements, environment=()):
    """A one-unit program that runs `statements`, and the line before its first statement."""
    head = ["       IDENTIFICATION DIVISION.", "       PROGRAM-ID. P.", *environment, *_RELATION_DATA,
            "       PROCEDURE DIVISION.", "       P1."]
    return _toks(*head, *statements, "           STOP RUN."), len(head)


def _relation_issues(editions, *statements, environment=()):
    """(statement number, operand) of each relation-of-literals issue of `statements`, numbered from 1 by line."""
    toks, before = _relation_program(*statements, environment=environment)
    return [(i.line - before, i.operand) for i in T.relation_of_literals_issues(toks, editions)]


_SYSTEM_HEAD = ["       IDENTIFICATION DIVISION.", "       PROGRAM-ID. P.", "       ENVIRONMENT DIVISION."]
_CONFIGURATION = "       CONFIGURATION SECTION."


def _system_issues(editions, *environment, data=(), requires=()):
    """(operand, line) of each system-name issue of a one-unit program with `environment` and Data Division `data`."""
    toks = _toks(*_SYSTEM_HEAD, *environment, "       DATA DIVISION.", *data, "       PROCEDURE DIVISION.",
                 "           STOP RUN.")
    return [(i.operand, i.line) for i in T.system_name_issues(toks, editions, requires)]


def _refusals(statements, data="", special="ALPHABET S1 IS STANDARD-1", sequence="", files="", control="", editions=("2002",)):
    """The operands a program is refused for by the checks that judge what a run may show, each once, in no order. Free form: `special`
    is its SPECIAL-NAMES entries, `sequence` its OBJECT-COMPUTER clauses, `data`, `files` and `control` the entries of its
    WORKING-STORAGE and FILE SECTION and FILE-CONTROL paragraph."""
    toks = cobol_text.tokenize(cobol_text.read_lines("\n".join([
        "IDENTIFICATION DIVISION.", "PROGRAM-ID. P.", "ENVIRONMENT DIVISION.", "CONFIGURATION SECTION.",
        f"OBJECT-COMPUTER. SUITE-COMPUTER {sequence}.", f"SPECIAL-NAMES. {special}.", "INPUT-OUTPUT SECTION.", "FILE-CONTROL.", control,
        "DATA DIVISION.", "FILE SECTION.", files, "WORKING-STORAGE SECTION.", data, "PROCEDURE DIVISION.", "MAIN-P.", statements,
        "STOP RUN.", ""]), "free"))
    return sorted({i.operand for check in (T.display_issues, T.storage_issues, T.initialization_issues, T.collating_issues,
                                           lambda t: T.ordering_issues(t, editions)) for i in check(toks)})


BY_S1 = "PROGRAM COLLATING SEQUENCE IS S1"
NATIONAL_SEQUENCE = 'ALPHABET S1 IS STANDARD-1 ALPHABET NS FOR NATIONAL IS N"C" N"B" N"A"'
RELATION = "an ordering relation condition"


def case_the_order_of_index_data_items_is_the_implementors(expect):
    """§2002:8.8.4.1.1.10 GR1, GR3; §2002:13.16.58.3 GR9; §2002:15.47.3 RV1."""
    data = "01 I1 USAGE INDEX. 01 I2 USAGE INDEX. 01 T. 05 E PIC X VALUE 'A' OCCURS 5 INDEXED BY X1 X2. 01 N PIC Z9."

    def refused(statements):
        return _refusals(statements, data, sequence=BY_S1)
    expect.equal("a function that returns or names the greater or lesser of two, whatever the program collating sequence is",
                 [refused("SET X1 TO FUNCTION MAX (I1 I2) DISPLAY E (X1)"), refused("SET X1 TO FUNCTION MIN (I1 I2) DISPLAY E (X1)"),
                  refused("MOVE FUNCTION ORD-MAX (I1 I2) TO N DISPLAY N"), refused("MOVE FUNCTION ORD-MIN (I1 I2) TO N DISPLAY N")],
                 [["FUNCTION MAX"], ["FUNCTION MIN"], ["FUNCTION ORD-MAX"], ["FUNCTION ORD-MIN"]])
    expect.equal("a relation of one with another, or with an index-name", [
        refused("IF I1 < I2 DISPLAY 'Y'"), refused("IF I1 > X1 DISPLAY 'Y'")], [[RELATION]] * 2)
    expect.equal("equality needs no order, and two index-names compare by occurrence number", [
        refused("IF I1 = I2 DISPLAY 'Y'"), refused("IF X1 < X2 DISPLAY 'Y'")], [[], []])
    expect.equal("one argument, or one item given twice, itself or by another function, has one value in every order", [
        refused("SET X1 TO FUNCTION MAX (I1)"), refused("SET X1 TO FUNCTION MAX (I1 I1)"),
        refused("MOVE FUNCTION ORD-MAX (I1 I1) TO N"), refused("SET X1 TO FUNCTION MAX (FUNCTION MIN (I1 I1) I1)")], [[]] * 4)


def case_a_relation_and_a_function_judge_each_other_on_index_data_items(expect):
    """§1989:A.2.23.4 RV1, §2002:15.47.3 RV1: the function compares "according to the rules for simple conditions"."""
    data = ("01 I1 USAGE INDEX. 01 I2 USAGE INDEX. 01 I3 USAGE INDEX. 01 HI USAGE INDEX.")
    says = "IF I1 > I2 SET HI TO I1 ELSE SET HI TO I2 END-IF "

    def refused(statements):
        return _refusals(statements, data, sequence=BY_S1)
    expect.equal("the relation says which is the greater and the function must agree", [
        refused(says + "IF FUNCTION MAX (I1 I2) = HI DISPLAY 'Y' END-IF"), refused(says + "IF FUNCTION MAX (I2 I1) = HI DISPLAY 'Y' END-IF"),
        refused(says + "IF FUNCTION MAX (FUNCTION MIN (I2 I2) I1) = HI DISPLAY 'Y' END-IF")], [[]] * 3)
    expect.equal("the relation is of other items", refused(says + "IF FUNCTION MAX (I1 I3) = HI DISPLAY 'Y' END-IF"),
                 ["FUNCTION MAX", RELATION])
    expect.equal("the relation shows the order itself, or no function judges it", [
        refused("IF I1 > I2 DISPLAY 'GREATER' END-IF IF FUNCTION MAX (I1 I2) = I1 DISPLAY 'Y' END-IF"), refused(says)],
        [["FUNCTION MAX", RELATION], [RELATION]])


def case_an_order_of_national_characters_needs_a_national_alphabet(expect):
    """§2002:8.8.4.1.1.8.1 GR1, §2002:12.2.5.3 GR9: without one the national sequence is the native one, the implementor's
    (§2002:4, 4.133)."""
    data = '01 A PIC N VALUE N"A". 01 B PIC N VALUE N"B". 01 G PIC N(3) VALUE N"ABC". 01 O PIC 9(5).'
    table = '01 T. 05 E PIC N OCCURS 2 VALUE N"A".'
    reads = ("IF A < B DISPLAY 'Y'", 'IF A < ALL N"B" DISPLAY "Y"', "IF G (1:1) < G (2:1) DISPLAY 'Y'",
             'MOVE FUNCTION MAX (N"A" N"B") TO A', 'MOVE FUNCTION MAX (G (1:1) N"B") TO A', 'COMPUTE O = FUNCTION ORD (N"A")')
    expect.equal("only an alphanumeric alphabet is named", [_refusals(s, data, sequence=BY_S1) for s in reads],
                 [[RELATION]] * 3 + [["FUNCTION MAX"]] * 2 + [["FUNCTION ORD"]])
    expect.equal("... a table's SORT", _refusals('MOVE N"B" TO E (1) SORT E ASCENDING KEY E', table, sequence=BY_S1),
                 ["a SORT on a nonnumeric key"])
    for clause in (BY_S1 + " NS", "PROGRAM COLLATING SEQUENCE FOR NATIONAL IS NS", "SEQUENCE FOR NATIONAL IS NS"):
        expect.equal(f"{clause} fixes the characters the alphabet lists", [
            _refusals(s, data, NATIONAL_SEQUENCE, clause) for s in (reads[0], reads[3], reads[5])], [[]] * 3)
    expect.equal("a condition-name's THRU range", _refusals(
        "IF C DISPLAY 'Y'", '01 A PIC N VALUE N"A". 88 C VALUE N"A" THRU N"C".', sequence=BY_S1), ["a THRU range of nonnumeric literals"])


def _started(kind, keys, start, clause="", special="ALPHABET S1 IS STANDARD-1"):
    """What a START of an indexed file is refused for whose records have `keys`, of PICTURE `kind`(3)."""
    letter = "N" if kind == "N" else ""
    return _refusals(
        "OPEN OUTPUT F " + " ".join(f'MOVE {letter}"{k}" TO K WRITE R' for k in keys)
        + f" CLOSE F OPEN INPUT F START F {start} READ F NEXT", "01 E PIC X.", special, BY_S1, f"FD F. 01 R. 05 K PIC {kind}(3). 05 D PIC X.",
        f'SELECT F ASSIGN TO "F" ORGANIZATION IS INDEXED ACCESS DYNAMIC RECORD KEY IS K {clause}.')


def case_start_by_equal_reads_an_order_where_several_keys_match(expect):
    """§2002:14.8.37.3 GR17e.1: the START selects "the first logical record whose key satisfies the comparison", the first in the
    file's collating sequence (§1985:IX.4.7.4 GR4), which is the native one with no clause (§2002:12.3.4.6.3 GR5)."""
    order = ["a START on an indexed file that follows the order of a nonnumeric key"]
    expect.equal("national keys alike in the length compared", _started("N", ["ABC", "ABD"], "KEY IS = K WITH LENGTH 2"), order)
    expect.equal("one key matches: of the length compared, or whole", [
        _started("N", ["ABC", "BBD"], "KEY IS = K WITH LENGTH 2"), _started("N", ["ABC", "ABD"], "KEY IS = K")], [[], []])
    expect.equal("a greater key, and the first of the file, are the sequence's", [
        _started("N", ["ABC", "ABD"], "KEY IS > K"), _started("N", ["ABC", "ABD"], "FIRST")], [order, order])
    expect.equal("the file's COLLATING SEQUENCE clause names a national alphabet", [
        _started("N", ["ABC", "ABB"], "KEY IS > K", "COLLATING SEQUENCE FOR NATIONAL IS NS", NATIONAL_SEQUENCE),
        _started("N", ["ABC", "ABB"], "KEY IS = K WITH LENGTH 2", "COLLATING SEQUENCE S1 NS", NATIONAL_SEQUENCE)], [[], []])
    expect.equal("alphanumeric keys of a file with no clause sort alike in ASCII and EBCDIC, or do not", [
        _started("X", ["ABC", "ABD"], "KEY IS = K WITH LENGTH 2"), _started("X", ["AB1", "ABD"], "KEY IS = K WITH LENGTH 2")],
        [[], order])


def _read_file(statements, records, data="01 V PIC N(4). 01 W PIC N(4)."):
    return _refusals(statements, data, files=records, control='SELECT F ASSIGN TO "F".')


def case_a_move_of_a_national_item_keeps_its_characters(expect):
    """§2002:14.8.29.3 GR4b and §2002:14.8.32.3 GR5b: INTO follows the rules of MOVE, an elementary one between national items,
    unless the record is a group's or a RECORD VARYING clause makes the move a group move."""
    two = "01 R1 PIC N(4). 01 R2 PIC N(2)."
    expect.equal("READ INTO and RETURN INTO of a file with two national records", [
        _read_file("READ F INTO W MOVE W TO V", "FD F. " + two), _read_file("RETURN F INTO W MOVE W TO V", "SD F. " + two)], [[], []])
    expect.equal("a record of characters of two kinds, and one of a varying size", [
        _read_file("READ F INTO W MOVE W TO V", "FD F. 01 R1 PIC N(4). 01 R2. 05 A PIC N(2). 05 B PIC X(4)."),
        _read_file("READ F INTO W MOVE W TO V", "FD F RECORD IS VARYING IN SIZE. 01 R1 PIC N(4). 01 R2 PIC X(2).")], [["W"], ["W"]])


def case_records_that_hold_one_item_at_one_place_share_it(expect):
    """§1985:VI.5.3.4 GR3: the records of a file "represent implicit redefinitions of the same area"; each reads its own representation where the other has it."""
    def shared(second, statements="READ F MOVE A2 TO V"):
        return _read_file(statements, f"FD F. 01 R1. 05 A1 PIC N(2). 05 B1 PIC X. 01 R2. {second}")
    expect.equal("the same national item at the same position", shared("05 A2 PIC N(2). 05 B2 PIC XXX."), [])
    expect.equal("at another position", shared("05 B2 PIC XXX. 05 A2 PIC N(2)."), ["A2"])
    expect.equal("after the same number of alphanumeric characters", _read_file(
        "READ F MOVE A2 TO V", "FD F. 01 R1. 05 X1 PIC XX. 05 A1 PIC N(2). 01 R2. 05 B2 PIC X. 05 C2 PIC X. 05 A2 PIC N(2)."), [])
    expect.equal("a shorter item that redefines one of its kind, and one of another", [
        _refusals('MOVE N"ABCD" TO A MOVE B TO V', "01 V PIC N(2). 01 A PIC N(4). 01 B REDEFINES A PIC N(2)."),
        _refusals('MOVE "ABCD" TO A MOVE B TO V', "01 V PIC N(2). 01 A PIC X(4). 01 B REDEFINES A PIC N(2).")], [[], ["B"]])


def case_a_reference_modified_national_item_is_national(expect):
    """§2002:8.4.2.3.3 GR3: "as if it were redefined as a data item of class and category national"."""
    data = '01 D PIC N(3) NATIONAL VALUE N"ABA". 01 D1 PIC N NATIONAL. 01 V PIC N(3).'
    expect.equal("as a sending operand and as a receiving one", [
        _refusals("MOVE D (1:1) TO D1 MOVE D1 TO V", data), _refusals('MOVE N"X" TO D (2:1) MOVE D TO V', data)], [[], []])
    expect.equal("INSPECT writes its characters in its own representation", [
        _refusals('INSPECT D REPLACING ALL N"A" BY N"C" MOVE D TO V', data),
        _refusals('INSPECT D CONVERTING N"AB" TO N"CD" MOVE D TO V', data)], [[], []])
    expect.equal("a digit of a national numeric item is a national character", _refusals(
        "MOVE 123 TO D MOVE D (1:1) TO D1 MOVE D1 TO V", "01 D PIC 9(3) NATIONAL. 01 D1 PIC N NATIONAL. 01 V PIC N."), [])
    expect.equal("a part of a group that holds one is alphanumeric, and so is what an INSPECT of a group writes", [
        _refusals('MOVE N"ABC" TO D MOVE G (1:1) TO D1 MOVE D1 TO V', "01 G. 05 D PIC N(3) NATIONAL. 01 D1 PIC N NATIONAL. 01 V PIC N."),
        _refusals('INSPECT G REPLACING ALL "A" BY "C" MOVE A TO E', "01 G. 05 A PIC 9(3) COMP. 01 E PIC 999.")], [["D1"], ["A"]])
    signed = "01 A PIC S9(3) VALUE 1. 01 E PIC -999."
    expect.equal("INSPECT of a signed item leaves its sign (§1985:VI.6.18.4 GR3c), and a reference to its last character does not", [
        _refusals('INSPECT A REPLACING ALL "1" BY "2" MOVE A TO E', signed), _refusals('MOVE "2" TO A (3:1) MOVE A TO E', signed)],
        [[], ["A"]])


def case_a_thru_range_in_an_alphabet_clause_after_a_standard_alphabet(expect):
    """§1985:VI.4.5.4 GR4: the clause defines a sequence; only what reads it is judged."""
    expect.equal("THRU and THROUGH", [_refusals("DISPLAY 'X'", special=f'ALPHABET S1 IS STANDARD-1 ALPHABET A2 IS "A" {w} "Z"', sequence=BY_S1)
                                      for w in ("THRU", "THROUGH")], [[], []])
    expect.equal("a CLASS clause's range is the native character set's (§1985:VI.4.5.4 GR10)", _refusals(
        "IF A IS C DISPLAY 'X'", "01 A PIC X VALUE 'A'.", 'ALPHABET S1 IS STANDARD-1 CLASS C IS "A" THRU "Z"', BY_S1),
        ["a CLASS clause's THRU range of alphanumeric literals"])


def case_the_phrases_of_an_input_output_statement_are_no_display_operands(expect):
    """§2002:14.8.29.1 and §2002:14.8.47.1 general formats; §2002:14.6.8.1."""
    def refused(statement):
        return _refusals(statement, files="FD F. 01 R. 05 K PIC X.", control=(
            'SELECT F ASSIGN TO "F" ORGANIZATION IS INDEXED ACCESS DYNAMIC RECORD KEY IS K.'))
    expect.equal("INVALID KEY and NOT INVALID KEY after a DISPLAY", [
        refused("READ F INVALID KEY DISPLAY 'A' NOT INVALID KEY DISPLAY 'B' END-READ"),
        refused("DELETE F RECORD INVALID KEY DISPLAY 'A' NOT INVALID DISPLAY 'C' END-DELETE")], [[], []])
    expect.equal("RETRY in each of its forms, and LOCK", [
        refused(f"WRITE R AT EOP DISPLAY 'E' {w} WITH LOCK") for w in ("RETRY 3 TIMES", "RETRY FOR 2 SECONDS", "RETRY FOREVER", "")], [[]] * 4)
    expect.equal("RETRY is a data-name where no phrase follows it", [
        _refusals("DISPLAY 'E' RETRY", "01 RETRY PIC X VALUE 'A'."), _refusals("DISPLAY 'E' RETRY", "01 RETRY PIC 9 VALUE 1.")],
        [[], ["RETRY"]])


def case_allocate_with_initialized_is_a_store(expect):
    """§2002:14.8.3.3 GR7: INITIALIZED gives the item its VALUE, or its default; GR9: without it "the content of the other data
    items in the allocated storage is undefined"."""
    data = '01 B BASED. 05 K PIC X VALUE "B". 05 M PIC X.'
    letters = 'ALPHABET S1 IS "A" "B" "C"'
    expect.equal("INITIALIZED, of a group and of an item", [
        _refusals("ALLOCATE B INITIALIZED DISPLAY K M", data), _refusals("ALLOCATE B INITIALIZED DISPLAY B", "01 B PIC X(3) BASED."),
        _refusals('ALLOCATE B INITIALIZED IF K < "C" DISPLAY K', data, letters, BY_S1)], [[]] * 3)
    expect.equal("no INITIALIZED: an item with no VALUE clause, and one with it", [
        _refusals("ALLOCATE B DISPLAY M", data), _refusals("ALLOCATE B DISPLAY K", data),
        _refusals("ALLOCATE B DISPLAY B", "01 B PIC X(3) BASED.")], [["M"], ["K"], ["B"]])
    expect.equal("... until a statement writes it", [
        _refusals('ALLOCATE B MOVE "A" TO M DISPLAY M', data), _refusals("ALLOCATE B INITIALIZE B DISPLAY B", "01 B PIC X(3) BASED.")],
        [[], []])
    expect.equal("an item the program only allocates and frees is never read", _refusals(
        "ALLOCATE B FREE ADDRESS OF B", "01 B PIC X(3) BASED."), [])


SORT_FILES = 'SELECT U ASSIGN TO "U". SELECT V ASSIGN TO "V". SELECT W ASSIGN TO "W". SELECT S ASSIGN TO "S".'


def _sorted(statement, kind="X", special="ALPHABET S1 IS STANDARD-1", sequence="", data="", first=""):
    return _refusals(first + statement, data, special, sequence, " ".join(
        f"{d} {n}. 01 {n}R PIC {kind}." for d, n in (("FD", "U"), ("FD", "V"), ("FD", "W"), ("SD", "S"))), SORT_FILES)


def case_the_sequence_of_a_sort_or_merge(expect):
    """§2002:14.8.36.3 GR5 and §2002:14.8.23.3 GR5: the statement's own sequence, else the program's; the word COLLATING is optional
    (§2002:14.8.36.1)."""
    sort, merge = ["a SORT on a nonnumeric key"], ["a MERGE on a nonnumeric key"]
    expect.equal("SEQUENCE with and without COLLATING", [
        _sorted("SORT S ASCENDING KEY SR SEQUENCE IS S1 USING U GIVING V"),
        _sorted("SORT S ASCENDING KEY SR COLLATING SEQUENCE IS S1 USING U GIVING V"),
        _sorted("MERGE S ASCENDING KEY SR SEQUENCE S1 USING U V GIVING W")], [[]] * 3)
    expect.equal("none", [_sorted("SORT S ASCENDING KEY SR USING U GIVING V"), _sorted("MERGE S ASCENDING KEY SR USING U V GIVING W")],
                 [sort, merge])
    ucs = "ALPHABET S1 IS STANDARD-1 ALPHABET N4 FOR NATIONAL IS UCS-4"
    plain = "SORT S ASCENDING KEY SR USING U GIVING V"
    expect.equal("FOR NATIONAL alone orders a national key, in the statement and in the program", [
        _sorted("SORT S ASCENDING KEY SR COLLATING SEQUENCE FOR NATIONAL IS N4 USING U GIVING V", "N", ucs),
        _sorted(plain, "N", ucs, "PROGRAM COLLATING SEQUENCE FOR NATIONAL IS N4")], [[], []])
    expect.equal("... and FOR ALPHANUMERIC alone does not", _sorted(
        "SORT S ASCENDING KEY SR COLLATING SEQUENCE FOR ALPHANUMERIC IS S1 USING U GIVING V", "N", ucs), sort)
    wrote = ('OPEN OUTPUT U MOVE "A" TO UR WRITE UR MOVE "B" TO UR WRITE UR CLOSE U OPEN OUTPUT V MOVE "C" TO VR WRITE VR CLOSE V ')
    joined = "MERGE S ASCENDING KEY SR USING U V GIVING W"
    expect.equal("a program sequence of literals that lists every key of the files, and one that does not", [
        _sorted(joined, special='ALPHABET L IS "C" "B" "A"', sequence="SEQUENCE IS L", first=wrote),
        _sorted(joined, special='ALPHABET L IS "C"', sequence="SEQUENCE IS L", first=wrote)], [[], merge])
    expect.equal("... of files another program wrote", _sorted(joined, special='ALPHABET L IS "C" "B" "A"', sequence="SEQUENCE IS L"), merge)


def case_the_key_of_a_table_sort_without_a_data_name(expect):
    """§2002:14.8.36.3 GR22: "If data-name-1 is omitted, the data item referenced by data-name-2 is the key data item"; GR20: with no
    KEY phrase, the KEY phrase of the table's OCCURS clause gives the order."""
    data = "01 T. 05 E PIC X VALUE 'A' OCCURS 3."
    keyed = "01 T. 05 E OCCURS 3 ASCENDING KEY IS K. 10 K PIC X VALUE 'A'."
    sort = ["a SORT on a nonnumeric key"]
    expect.equal("the table itself", [_refusals("SORT E DESCENDING", data.replace(" VALUE 'A'", "")), _refusals("SORT E DESCENDING SEQUENCE S1", data)],
                 [sort, []])
    expect.equal("the OCCURS clause's key", [_refusals("SORT E", keyed.replace(" VALUE 'A'", "")),
                                             _refusals("SORT E", keyed, sequence=BY_S1)], [sort, []])


def case_a_locales_sequence_of_a_sort_judged_by_locale_compare(expect):
    """§2002:14.5.6 GR4, GR5, GR7: both use category LC_COLLATE of the locale."""
    special = "LOCALE L1 IS SUITE-LOCALE ALPHABET LA IS LOCALE L1"
    sort = "SORT S ASCENDING KEY SR COLLATING SEQUENCE LA USING U GIVING V "

    def refused(judged, statement=sort, data=""):
        return _sorted(statement + judged, special=special, data=data)

    def judges(a, b, locale=" L1"):
        return f"IF FUNCTION LOCALE-COMPARE ({a} {b}{locale}) = '<' DISPLAY 'Y'"
    expect.equal("the sort's key, or an item that holds what was sorted, against the one before", [
        refused(judges("SR", "'A'")), refused("READ V MOVE VR TO P1 READ V " + judges("P1", "VR"), data="01 P1 PIC X."),
        refused(judges("SR", "'A'"), "MERGE S ASCENDING KEY SR COLLATING SEQUENCE LA USING U V GIVING W "),
        refused(judges("E (1)", "E (2)"), "SORT E COLLATING SEQUENCE LA ASCENDING ", "01 T. 05 E PIC X VALUE 'A' OCCURS 3.")], [[]] * 4)
    no = ["a SORT on a nonnumeric key"]
    expect.equal("nothing judges it, or by another locale, or of an item no record reaches", [
        refused(""), refused(judges("SR", "'A'", "")), refused(judges("P1", "P2"), data="01 P1 PIC X VALUE 'A'. 01 P2 PIC X VALUE 'B'.")],
        [no] * 3)


def case_the_spaces_after_a_short_record_of_a_sort_or_merge(expect):
    """§2002:14.8.23.3 GR2, §2002:14.8.36.3 GR6: a national record is filled with national spaces, another one with
    alphanumeric ones."""
    def refused(record):
        return _refusals("SORT S ASCENDING KEY SK USING U OUTPUT PROCEDURE IS MAIN-P MOVE SN TO V", "01 V PIC N(2).",
                         "ALPHABET N4 FOR NATIONAL IS UCS-4", "PROGRAM COLLATING SEQUENCE FOR NATIONAL IS N4",
                         f"FD U. {record} SD S. 01 SR. 05 SK PIC N(2). 05 SN PIC N(2).", 'SELECT U ASSIGN TO "U". SELECT S ASSIGN TO "S".')
    expect.equal("the record is a national item", refused("01 UR PIC N(2)."), [])
    expect.equal("the record is a group", refused("01 UR. 05 UK PIC N(2)."), ["SN"])


def _typed(data, *statements, inner=""):
    """A program with the data `data` and the statements `statements`, and one it contains of the entries and statements `inner`."""
    head = "IDENTIFICATION DIVISION. PROGRAM-ID. {}. DATA DIVISION. WORKING-STORAGE SECTION. "
    text = (head.format("P") + data + "PROCEDURE DIVISION. M. " + " ".join(statements) + " STOP RUN. "
            + (head.format("Q") + inner + " GOBACK. END PROGRAM Q. " if inner else "") + "END PROGRAM P.")
    return cobol_text.tokenize(cobol_text.read_lines(text.replace(". ", ".\n"), "free"))


T1 = "01 T1 TYPEDEF STRONG. 05 GA. 10 N1 PIC 9(3). 10 N2 PIC 9(3) BINARY. 05 GB. 10 X1 PIC X(3). "


def case_the_order_of_strongly_typed_groups_is_that_of_their_items(expect):
    """§2023:8.8.4.2.12 p2."""
    data = T1 + "01 T2 TYPEDEF STRONG. 05 N3 PIC 9. 05 N4 PIC 9. 01 T3 TYPEDEF. 05 N5 PIC 9. 05 N6 PIC 9. " \
        "01 G1 TYPE T1. 01 G2 TYPE T1. 01 H1 TYPE T2. 01 H2 TYPE T2. 01 W1 TYPE T3. 01 W2 TYPE T3. "

    def refused(a, b):
        return len(T.ordering_issues(_typed(data, f"IF {a} < {b} DISPLAY 'L' END-IF")))
    expect.equal("groups whose items are all numeric are compared by algebraic value, one with characters by the sequence",
                 [refused("GA OF G1", "GA OF G2"), refused("H1", "H2"), refused("GB OF G1", "GB OF G2"), refused("G1", "G2")], [0, 0, 1, 1])
    expect.equal("a group that is not strongly typed is compared as characters", refused("W1", "W2"), 1)


def case_a_move_between_strongly_typed_groups(expect):
    """§2023:14.9.25.3 SR2; a type declaration has no storage (§2002:13.16.56.3 GR2)."""
    data = "01 T1 TYPEDEF STRONG. 05 GA. 10 GB. 15 N2 PIC 9(3) BINARY. 01 G1 TYPE T1 GLOBAL. 01 G2 TYPE T1. 01 E PIC ZZ9. "

    def refused(*statements, inner=""):
        return [i.operand for i in T.storage_issues(_typed(data, *statements, inner=inner))]
    expect.equal("items of two records share no storage, those of one record do", [
        refused("MOVE GA OF G1 TO GB OF G2"), refused("MOVE GA OF G1 TO GB OF G1")], [[], ["MOVE GA TO GB"]])
    called = ("01 T1 TYPEDEF {}. 05 SA. 10 M2 PIC 9(3) BINARY. 01 S1 TYPE T1. 01 E PIC ZZ9. PROCEDURE DIVISION. M. "
              "MOVE GA OF G1 TO SA OF S1 MOVE M2 OF S1 TO E.")
    expect.equal("from an item of the containing program to one of an equivalent type every item keeps its description",
                 refused("CALL 'Q'", inner=called.format("STRONG")), [])
    expect.equal("a group that is not strongly typed takes characters", refused("CALL 'Q'", inner=called.format("")), ["M2"])


def case_an_item_of_a_global_type_of_a_containing_program(expect):
    """§2023:8.4.6.2.1 p2: its class and its VALUE clause are the declaration's."""
    def refused(declaration):
        toks = _typed(declaration, "CALL 'Q'", inner="01 I TYPE T9. PROCEDURE DIVISION. M. DISPLAY I.")
        return len(T.display_issues(toks)), len(T.initialization_issues(toks))
    expect.equal("a GLOBAL type with a VALUE clause, one without it, and one that is not GLOBAL", [
        refused("01 T9 TYPEDEF GLOBAL PIC X(3) VALUE 'ABC'. "), refused("01 T9 TYPEDEF GLOBAL PIC X(3). "),
        refused("01 T9 TYPEDEF PIC X(3) VALUE 'ABC'. ")], [(0, 0), (0, 1), (1, 1)])


def case_a_reserved_word_after_an_empty_computer_paragraph(expect):
    """From 2002 FACTORY is reserved, so it begins the factory definition; at 85 it is a computer-name."""
    toks = _toks("       CLASS-ID. C.", "       ENVIRONMENT DIVISION.", "       CONFIGURATION SECTION.", "       SOURCE-COMPUTER.", "       FACTORY.",
                 "       OBJECT-COMPUTER.", "       OBJECT.")
    expect.equal("no computer-name at 2023, two at 85", [len(T.system_name_issues(toks, (e,))) for e in ("2023", "85")], [0, 2])


def case_an_occurrence_above_a_lowered_count_is_not_displayed(expect):
    """§2023:13.18.38.4 GR7 (§1985:VI.5.8.4 GR2): the content of an occurrence above the count is undefined, and stays so when
    the count grows, until a statement stores it."""
    def found(*statements):
        toks = _toks("       IDENTIFICATION DIVISION.", "       PROGRAM-ID. P.", "       DATA DIVISION.", "       WORKING-STORAGE SECTION.",
                     "       01 N PIC 9.", "       01 M PIC 9.", "       01 X PIC X(6).", "       01 G.",
                     "          05 E PIC X OCCURS 0 TO 5 DEPENDING ON N.", "       01 H.", "          05 C PIC 9.",
                     "          05 F PIC X OCCURS 1 TO 5 DEPENDING ON C.", "       01 K.", "          88 K-ON VALUE 'ABCDE'.",
                     "          05 L PIC X OCCURS 1 TO 5 DEPENDING ON N.", "       PROCEDURE DIVISION.", "       A-P.",
                     *("           " + x for x in statements), "           STOP RUN.")
        return [i.operand for i in T.occurrence_issues(toks)]

    full, low, high = ("MOVE 5 TO N", "MOVE 'ABCDE' TO G"), "MOVE 2 TO N", "MOVE 5 TO N"
    expect.equal("the group, an element above the lower count, the count among other receivers", [
        found(*full, low, high, "DISPLAY G"), found(*full, low, high, "DISPLAY E (4)"), found(*full, low, "MOVE 5 TO M N", "DISPLAY G"),
        found(*full, low, "MOVE 'XY' TO G", high, "DISPLAY G"), found("MOVE 5 TO C.", "MOVE '5ABCDE' TO H.", "MOVE 1 TO C.",
                                                                    "MOVE 5 TO C.", "DISPLAY H.")],
        [["G"], ["E"], ["G"], ["G"], ["H"]])
    expect.equal("a store after the count grew, an element below the lower count, a length, a count that only falls", [
        found(*full, low, high, "MOVE 'VWXYZ' TO G", "DISPLAY G"), found(*full, low, high, "MOVE 'Z' TO E (3)", "DISPLAY G"),
        found(*full, low, high, "DISPLAY E (2)"), found(*full, low, high, "DISPLAY FUNCTION LENGTH (G)"), found(*full, low, "DISPLAY G"),
        found(*full, low, high, "DISPLAY E (M)"), found(low, high, "SET K-ON TO TRUE", "DISPLAY K")], [[]] * 7)
    expect.equal("a statement that may store or change the order ends the reading", [
        found(*full, low, high, "CALL 'Q' USING G", "DISPLAY G"), found(*full, low, "IF M = 1", "MOVE 5 TO N", "END-IF", "DISPLAY G"),
        found(*full, low, ".", "       B-P.", high, "DISPLAY G"), found("MOVE 1 TO C", "MOVE '5ABCDE' TO H", "MOVE 5 TO C", "DISPLAY H"),
        found(*full, low, "ADD 1 TO N", high, "DISPLAY G"),
        found(*full, "IF M = 1", low, "END-IF", high, "DISPLAY G"), found(*full, "IF M = 1", low, "ELSE", high, "DISPLAY G", "END-IF")],
        [[]] * 7)


def case_the_executed_statements_of_a_program(expect):
    """A statement no run can execute shows nothing (`reachable_procedure`)."""
    toks = _toks("       IDENTIFICATION DIVISION.", "       PROGRAM-ID. P.", "       DATA DIVISION.", "       SCREEN SECTION.", "       01 S.",
                 "          05 LINE 1 COLUMN 1 VALUE 'X'.", "       PROCEDURE DIVISION.", "       MAIN-P.", "           DISPLAY 'A'.",
                 "           STOP RUN.", "       NEVER-P.", "           DISPLAY S.")
    words = [t.upper for t in T.executed(toks)]
    expect.equal("the DISPLAY of the screen is dropped and the data division kept", [words.count("DISPLAY"), words.count("S"), "NEVER-P" in words],
                 [1, 1, False])


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
