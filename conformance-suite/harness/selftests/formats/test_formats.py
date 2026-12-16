#!/usr/bin/env python3
"""A printed general format read into the tree of its alternatives (DESIGN-conformance-suite.md section 3.4, kb/Work PB6050):
each mark of the notation planted on its own in a drawing, and the hand-read figures held to the words of their drawing."""
import sys

import selftest_cases
from standard_streams import ensure_utf8

T = selftest_cases.subject(__file__)   # conformance-suite/harness/formats.py


def _tree(*lines):
    return T.read(list(lines)).as_json()


def case_01_a_required_word_and_an_operand(expect):
    expect.equal("the tree", _tree("<u>CONTINUE</u> identifier-1"), [T.SEQ, [T.WORD, "CONTINUE"], [T.OPERAND, "identifier"]])


def case_02_a_one_row_bracket_holds_an_optional_word(expect):
    expect.equal("the tree", _tree("<u>EXIT</u> [ NEXT ]"), [T.SEQ, [T.WORD, "EXIT"], [T.OPT, [T.OPTIONAL, "NEXT"]]])


def case_03_a_brace_of_stacked_rows_is_an_alternation(expect):
    expect.equal("the tree", _tree("<u>ADD</u> ╭ identifier-1 ╮", "    ┤              ├", "    ╰ literal-1    ╯"),
                 [T.SEQ, [T.WORD, "ADD"], [T.ALT, [T.OPERAND, "identifier"], [T.OPERAND, "literal"]]])


def case_04_an_ellipsis_repeats_the_group_before_it(expect):
    expect.equal("the tree", _tree("<u>GO</u> { procedure-name-1 } ..."),
                 [T.SEQ, [T.WORD, "GO"], [T.REP, [T.OPERAND, "procedure-name"]]])


def case_05_a_bracket_of_stacked_rows_is_at_most_one_of_them(expect):
    expect.equal("the tree", _tree("┌ <u>AREA</u>  ┐", "│       │", "└ <u>AREAS</u> ┘"), [T.OPT, [T.ALT, [T.WORD, "AREA"], [T.WORD, "AREAS"]]])


def case_06_a_bracket_spanning_rows_round_a_sequence_and_a_brace(expect):
    expect.equal("the tree",
                 _tree("┌           ╭ <u>BEFORE</u> ╮ ┐", "│ WITH <u>TEST</u> ┤        ├ │", "└           ╰ <u>AFTER</u>  ╯ ┘"),
                 [T.OPT, [T.SEQ, [T.OPTIONAL, "WITH"], [T.WORD, "TEST"], [T.ALT, [T.WORD, "BEFORE"], [T.WORD, "AFTER"]]]])


def case_07_a_typed_bracket_across_lines_holds_the_rows_between(expect):
    expect.equal("the tree", _tree("<u>OBJECT-COMPUTER</u>. [ computer-name", "", "[ <u>WORDS</u> ] . ]"),
                 [T.SEQ, [T.WORD, "OBJECT-COMPUTER"], [T.OPT, [T.SEQ, [T.OPERAND, "computer-name"], [T.OPT, [T.WORD, "WORDS"]]]]])


def case_08_a_bracket_whose_rows_begin_in_different_columns_is_one_wrapped_phrase(expect):
    got = _tree("┌ <u>AFTER</u> identifier-1 ┐", "│" + " " * 20 + "│", "└    <u>BY</u> literal-1    ┘")
    expect("a sequence, not two alternatives", got[1][0] == T.SEQ, str(got))


def case_09_a_brace_is_alternatives_whatever_the_columns(expect):
    got = _tree("╭ <u>INPUT</u> file-name-1    ╮", "┤" + " " * 22 + "├", "╰   <u>OUTPUT</u> file-name-2 ╯")
    expect("an alternation", got[0] == T.ALT, str(got))


def case_10_a_level_2_box_holding_only_an_ellipsis_repeats_the_portion_before_it(expect):
    expect.equal("the tree", _tree("{ identifier-1 } ║ … ║"), [T.REP, [T.OPERAND, "identifier"]])


def case_11_a_delimiter_with_no_partner_is_refused_not_guessed_past(expect):
    try:
        _tree("<u>OPEN</u> ┌ file-name-1")
        expect("an unpaired bracket glyph is refused", False, "no error")
    except T.Unreadable:
        expect("an unpaired bracket glyph is refused", True)


def case_12_a_decided_reading_must_carry_the_words_of_its_figure(expect):
    reading = T.from_json(T.DECIDED_READINGS[("1985-FMT-XIII.3.17.2", 1)])
    figure = ["[<u>SIGN</u> IS]  {<u>LEADING</u>  } <u>SEPARATE</u> CHARACTER", "         { <u>TRAILING</u> }"]
    expect("the report group SIGN clause's reading agrees with its drawing", T.agrees(figure, reading))
    expect("a figure with another word is refused", not T.agrees([figure[0].replace("LEADING", "HEADING"), figure[1]], reading))


def _bracket(*rows):
    """The rows between a drawn bracket's corners, padded to one width."""
    width = max(len(r.replace("<u>", "").replace("</u>", "")) for r in rows)
    pad = [r + " " * (width - len(r.replace("<u>", "").replace("</u>", ""))) for r in rows]
    return [("┌" if i == 0 else "└" if i == len(pad) - 1 else "│") + r + ("┐" if i == 0 else "┘" if i == len(pad) - 1 else "│")
            for i, r in enumerate(pad)]


def case_13_a_bracket_whose_rows_begin_at_the_margin_twice_is_two_alternatives(expect):
    """The OCCURS bracket (page 252, page 536): each clause begins at the margin and its KEY and INDEXED phrases are set in under it."""
    got = _tree(*_bracket("<u>OCCURS</u> integer-2 TIMES", "      [<u>INDEXED</u> BY index-name-1]",
                          "<u>OCCURS</u> integer-1 <u>TO</u> integer-3", "      [<u>BLANK</u> BY index-name-2]"))
    expect("an optional choice of two", got[0] == T.OPT and got[1][0] == T.ALT and len(got[1]) == 3, str(got))
    expect("each alternative holds its indented phrase", all(a[0] == T.SEQ for a in got[1][1:]), str(got))


def case_14_a_row_set_in_from_the_margin_continues_the_row_above(expect):
    got = _tree(*_bracket("<u>PAGE</u> integer-1", "      [<u>HEADING</u> integer-2]", "      [<u>FOOTING</u> integer-3]"))
    expect("one wrapped phrase, no alternation", got[0] == T.OPT and got[1][0] == T.SEQ, str(got))


def case_15_the_decided_communication_entry_is_the_clauses_or_the_series(expect):
    """§1985:XIV.2.2.4 GR2 (folio XIV-6): the series of data-names replaces the clauses, so the bracket holds two alternatives."""
    for number, names, last in ((1, 11, "INPUT"), (3, 6, "I-O")):
        tree = T.from_json(T.DECIDED_READINGS[("1985-FMT-XIV.2.2.2", number)])
        bracket = tree.kids[2]
        expect(f"format {number}: an optional choice", bracket.kind == T.OPT and bracket.kids[0].kind == T.ALT, bracket.as_json().__repr__()[:80])
        clauses, series = bracket.kids[0].kids
        expect.equal(f"format {number}: the series is one data-name per clause", len(series.kids[0].kids), names)
        expect.equal(f"format {number}: the clauses", len(clauses.kids[0].kids), names)
        expect.equal(f"format {number}: the word before the bracket", tree.kids[1].kids[-1].text, last)


def case_16_the_decided_special_names_reading_puts_implementor_name_before_each_row(expect):
    """§1985:VI.4.5.2 (folio VI-13): every row of the brace follows an implementor-name-1, and the ellipsis repeats that pair."""
    tree = T.from_json(T.DECIDED_READINGS[("1985-FMT-VI.4.5.2", 1)])
    portion = tree.kids[1].kids[0].kids[0].kids[0].kids[0]            # opt(seq(rep(opt(seq(implementor-name, alt)))...))
    expect.equal("the first portion's first word", [portion.kids[0].kind, portion.kids[0].text], [T.OPERAND, "implementor-name"])
    expect.equal("the brace's rows", [portion.kids[1].kind, len(portion.kids[1].kids)], [T.ALT, 4])


def case_17_the_decided_subscript_reading_holds_the_brace_between_its_parentheses(expect):
    """§1985:IV.4.3.8.2.2: `( {ALL | integer-1 | ...} ... )`, the two parentheses the format's only words."""
    tree = T.from_json(T.DECIDED_READINGS[("1985-FMT-IV.4.3.8.2.2", 1)])
    expect.equal("the words in order", [w for w in tree.words()], ["(", "ALL", "+", "-", "+", "-", ")"])


def case_18_a_word_underlined_in_part_is_a_required_word_and_an_optional_one(expect):
    """§2002:5.1.1 and §2002:5.1.2: the 2002 text prints `<u>GREATER</u>THAN` (§2002:8.7.5.1), one run of letters, two kinds of word."""
    expect.equal("the tree", _tree("<u>GREATER</u>THAN identifier-1"),
                 [T.SEQ, [T.WORD, "GREATER"], [T.OPTIONAL, "THAN"], [T.OPERAND, "identifier"]])


def case_19_pseudo_text_set_off_by_its_delimiters_is_one_operand_as_at_1985(expect):
    """§2002:7.1.3.2 SR3: `== pseudo-text-1 ==` is the operand the 1985 text prints as `==pseudo-text-1==`."""
    expect.equal("the tree", _tree("<u>REPLACE</u> == pseudo-text-1 == <u>BY</u> == pseudo-text-2 =="),
                 [T.SEQ, [T.WORD, "REPLACE"], [T.OPERAND, "==pseudo-text-1=="], [T.WORD, "BY"], [T.OPERAND, "==pseudo-text-2=="]])
    expect.equal("the 1985 spelling is the same operand", _tree("<u>REPLACE</u> ==pseudo-text-1== <u>BY</u> ==pseudo-text-2=="),
                 _tree("<u>REPLACE</u> == pseudo-text-1 == <u>BY</u> == pseudo-text-2 =="))


def case_20_the_opening_delimiter_of_a_literal_is_required_though_not_underlined(expect):
    """§2002:5.1.8: separators that appear in formats, although not underlined, are required; `X"` opens a hexadecimal literal."""
    expect.equal("the opening delimiter is a required word", T._word_node('X"', False).kind, T.WORD)
    expect.equal("an optional word is still optional", T._word_node("THAN", False).kind, T.OPTIONAL)


def case_21_the_decided_page_clause_holds_its_phrases_in_one_sequence(expect):
    """§2002:13.12.1 (folio 248): the PAGE clause's rows are the phrases of the one clause, written after its limits."""
    tree = T.from_json(T.DECIDED_READINGS[("2002-FMT-13.12.1", 1)])
    page = next(k for k in tree.kids if k.kind == T.OPT and next(iter(k.words()), "") == "PAGE")
    expect.equal("the clause's phrases in order",
                 [next(iter(k.words()), "") for k in page.kids[0].kids], ["PAGE", "LIMIT", "LINE", "HEADING", "FIRST", "LAST", "LAST", "FOOTING"])


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
