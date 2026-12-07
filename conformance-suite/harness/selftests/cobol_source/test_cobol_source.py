#!/usr/bin/env python3
"""The text the lint reads after COPY REPLACING and REPLACE (DESIGN-conformance-suite.md section 3.3, kb/Work PB3178): a
separator period inside pseudo-text does not end the statement (§1985:XII.2.2 format; pseudo-text holds any text words)."""
import sys

import selftest_cases
from standard_streams import ensure_utf8

T = selftest_cases.subject(__file__)   # conformance-suite/harness/cobol_source.py

HEAD = ["       DATA DIVISION.", "       WORKING-STORAGE SECTION.", "       01 N PIC 9.", "       PROCEDURE DIVISION.",
        "       P1."]


def _toks(*lines):
    return T.tokenize(T.read_lines("\n".join(lines), "fixed"))


def _operands(tokens):
    return [i.operand for i in T.display_issues(tokens)]

def _issues(data, *shows, environment=()):
    """The operands refused in a one-unit program with `data` and one DISPLAY per `shows` item."""
    return _operands(_toks("       IDENTIFICATION DIVISION.", "       PROGRAM-ID. P.", *environment, "       DATA DIVISION.",
                           *data, "       PROCEDURE DIVISION.", *("           DISPLAY " + s for s in shows),
                           "           STOP RUN."))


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


def case_collated_results_are_portable_only_under_standard_1(expect):
    data = ["       WORKING-STORAGE SECTION.", "       01 W PIC X."]
    shown = ["FUNCTION CHAR (67)", "FUNCTION UPPER-CASE (FUNCTION CHAR (67))", 'FUNCTION MAX ("A" W)',
             'FUNCTION MIN ("A" "B") (1:1)', "FUNCTION MAX (FUNCTION CHAR (67) W)"]
    refused = [(f"FUNCTION {n}", "a function result: " + T.COLLATED_CLASS) for n in ("CHAR", "UPPER-CASE", "MAX", "MIN", "MAX")]

    def why(*environment):
        got = _toks("       IDENTIFICATION DIVISION.", "       PROGRAM-ID. P.", *environment, "       DATA DIVISION.", *data,
                    "       PROCEDURE DIVISION.", *("           DISPLAY " + x for x in shown), "           STOP RUN.")
        return [(i.operand, i.why) for i in T.display_issues(got)]

    config = ["       ENVIRONMENT DIVISION.", "       CONFIGURATION SECTION."]
    expect.equal("no PROGRAM COLLATING SEQUENCE: the character CHAR, MAX and MIN choose is the implementor's "
                 "(§1989:A.2.9.4 RV2, §2023:15.59.4 RV1), and so is a function of one", why(), refused)
    expect.equal("a sequence that is STANDARD-1 fixes each (§2023:12.3.7.4 GR7c)", why(
        *config, "       OBJECT-COMPUTER. X PROGRAM COLLATING SEQUENCE IS S1.",
        "       SPECIAL-NAMES. ALPHABET S1 IS STANDARD-1."), [])
    expect.equal("the FOR ALPHANUMERIC form names it too", why(
        *config, "       OBJECT-COMPUTER. X PROGRAM COLLATING SEQUENCE",
        "           FOR NATIONAL IS N1 FOR ALPHANUMERIC S1.",
        "       SPECIAL-NAMES. ALPHABET S1 FOR ALPHANUMERIC IS STANDARD-1."), [])
    expect.equal("a NATIVE alphabet, and a STANDARD-1 one the clause does not name, leave it the implementor's", why(
        *config, "       OBJECT-COMPUTER. X PROGRAM COLLATING SEQUENCE IS S2.",
        "       SPECIAL-NAMES. ALPHABET S1 IS STANDARD-1 ALPHABET S2 IS NATIVE."), refused)


def case_copy_replacing_period_in_pseudo_text(expect):
    lib = _toks("           SHOW.")
    cp = _toks(*HEAD, "           COPY LIB REPLACING ==SHOW== BY ==DISPLAY N==",
               "               ==Q== BY ==P2. CONTINUE==.",
               "           STOP RUN.")
    expect.equal("the pair before the period-holding operand still replaces", _operands(T.expand_copies(cp, lambda n: lib)), ["N"])
    expect("the COPY is seen as REPLACING", T.copy_statements(cp)[0].replacing)


def case_function_results_are_judged_by_their_standard_type(expect):
    data = ["       WORKING-STORAGE SECTION.", "       01 W PIC X(3).", "       01 N PIC 99."]
    shown = ['FUNCTION UPPER-CASE (W)', 'FUNCTION UPPER-CASE ("abc")', "FUNCTION REVERSE (W)", "FUNCTION MAX (W W)",
             "FUNCTION CHAR (67)", "FUNCTION UPPER-CASE (W) (2:2)", "FUNCTION UPPER-CASE (FUNCTION REVERSE (W))",
             "FUNCTION MAX (N N)", "FUNCTION LENGTH (W)", "FUNCTION UPPER-CASE (N)", "FUNCTION MIN (W 4)"]
    expect.equal("an alphanumeric result passes (§2023:15.97.1); a collated one (MAX of alphanumeric arguments, CHAR), "
                 "a numeric result, an unlisted function and a mixed argument list are refused", _issues(data, *shown),
                 ["FUNCTION MAX", "FUNCTION CHAR", "FUNCTION MAX", "FUNCTION LENGTH", "FUNCTION UPPER-CASE",
                  "FUNCTION MIN"])


def case_period_before_closing_pseudo_text_is_a_period(expect):
    toks = _toks(*HEAD, '       REPLACE ==XXX== BY ==DISPLAY "B".', '           DISPLAY "D".==.', "           XXX",
                 '           DISPLAY "C".', "           STOP RUN.")
    expect.equal("the replaced DISPLAYs hold literals only", _operands(T.apply_replace_statements(toks)), [])


def case_picture_comma_is_a_symbol_unless_a_space_follows_it(expect):
    data = ["       WORKING-STORAGE SECTION.", "       01 E PIC ,999.", "       01 F PICTURE , 9(2).",
            "       01 G PIC IS; 99.", "       01 H PIC 999,."]
    expect.equal("`PIC ,999` is a numeric-edited picture (§1985:IV.4.2.1 SR2); a comma or semicolon and a space is a separator, a final comma before the period a symbol",
                 _issues(data, "E", "F", "G", "H"), ["F", "G"])


def case_renames_takes_the_class_of_what_it_renames(expect):
    data = ["       WORKING-STORAGE SECTION.", "       01 G.", "          05 A PIC XX.", "          05 B PIC S99.",
            "          05 C PIC X.", "       66 R1 RENAMES A.", "       66 R2 RENAMES B.", "       66 R3 RENAMES A THRU C.",
            "       66 R4 RENAMES C THRU C."]
    expect.equal("one item: its own class; THRU: a group holding what the range holds; a missing name stays unclassifiable",
                 _issues(data, "R1", "R2", "R3", "R4"), ["R2", "R3"])


def case_replace_period_in_pseudo_text(expect):
    plain = _toks(*HEAD, "       REPLACE ==SHOW== BY ==DISPLAY N==.", "           SHOW.", "           STOP RUN.")
    holds = _toks(*HEAD, "       REPLACE ==SHOW== BY ==DISPLAY N==", "           ==Q== BY ==P2. CONTINUE==.", "           SHOW.",
                  "           STOP RUN.")
    expect.equal("no period inside the pseudo-text", _operands(T.apply_replace_statements(plain)), ["N"])
    expect.equal("a period inside the second pair's pseudo-text", _operands(T.apply_replace_statements(holds)), ["N"])


def case_replacing_operands_may_be_the_word_by_and_a_function_identifier(expect):
    lib = _toks('           DISPLAY "A" BY.', "           DISPLAY FUNCTION LENGTH (N).")
    by_word = _toks(*HEAD, '           COPY LIB REPLACING BY BY "B"', '               FUNCTION LENGTH (N) BY "7".',
                    "           STOP RUN.")
    expand = T.expand_copies(by_word, lambda n: lib)
    expect.equal("BY is the first operand and the function-identifier the second: both replaced, nothing left refused",
                 _operands(expand), [])
    expect.equal("the replaced text holds the literals", [t.text for t in expand if t.kind == T.ALPHANUMERIC],
                 ['"A"', '"B"', '"7"'])


def case_special_registers_have_the_class_the_standard_gives(expect):
    shown = ["DEBUG-LINE", "DEBUG-NAME", "DEBUG-CONTENTS", "DEBUG-SUB-1", "LINAGE-COUNTER"]
    expect.equal("DEBUG-NAME and DEBUG-CONTENTS pass; DEBUG-LINE is the implementor's, the numeric ones are numeric",
                 _issues([], *shown), ["DEBUG-LINE", "DEBUG-SUB-1", "LINAGE-COUNTER"])
    expect.equal("a declaration of the name decides before the special register",
                 _issues(["       WORKING-STORAGE SECTION.", "       01 DEBUG-NAME PIC 9."], "DEBUG-NAME"), ["DEBUG-NAME"])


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


def _data(*lines):
    return [t for u in T.source_units(_toks("       IDENTIFICATION DIVISION.", "       PROGRAM-ID. P.",
                                            "       DATA DIVISION.", "       WORKING-STORAGE SECTION.", *lines)) for t in u.data]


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


def case_a_name_declared_in_an_edited_and_in_another_form_is_never_guessed(expect):
    data = _data("       01 G1.", "          05 NI PIC 9(5).", "       01 G2.", "          05 NI PIC A(5).")
    expect.equal("the unqualified name maps to None", T.editable_items(data), {"NI": None})
    expect.equal("each entry has its own form, by the groups that hold it",
                 {x.holders: x.edited is not None for x in T.data_items(data)["NI"]},
                 {frozenset({"G1"}): True, frozenset({"G2"}): False})


def case_a_qualified_display_is_judged_by_the_entry_the_qualifier_names(expect):
    data = ["       WORKING-STORAGE SECTION.", "       01 G1.", "          05 NI PIC 9(5).", "       01 G2.",
            "          05 NI PIC A(5)."]
    expect.equal("NI OF G2 is alphabetic: nothing is refused", _issues(data, "NI OF G2"), [])
    expect.equal("NI OF G1 is numeric: refused", _issues(data, "NI OF G1"), ["NI"])
    expect.equal("the bare name is judged by every entry of it: refused", _issues(data, "NI"), ["NI"])
    expect.equal("a qualifier that names no holder settles nothing: refused", _issues(data, "NI OF G3"), ["NI"])


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
