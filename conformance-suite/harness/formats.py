#!/usr/bin/env python3
"""A printed general format read into the tree of its alternatives (DESIGN-conformance-suite.md section 3.4, kb/Work PB6050).

The 1985 text's general formats are drawn in the transcription's house style (spec-reconciliation/FIGURE-STYLE.md): box
drawing for the multi-row brackets and braces, typed `[ ] { }` for the one-row ones, `<u>` for the underlined (required)
words, `...` for the ellipsis. A figure is the page's decided figure (kb/Work PB4849, `figures-1985/`: the written block
is the batch's drawing where the refuter agreed and the refuter's own where it did not). This module reads one figure
into a tree of five node kinds and nothing else, so what the notation of the standard means is written once:

    word      a required word: an underlined keyword, a number, a punctuation mark (section 5.2.2: required)
    optional  a keyword printed without underlining: an optional word (section 5.2.3)
    operand   a lower-case metavariable (`identifier-1`): matches one item of an operand's kind, never a keyword
    seq       a sequence
    alt       a brace (section 5.2.6.3: exactly one), a bracket of stacked rows (section 5.2.6.2: at most one),
              or a choice-indicator pair (section 5.2.6.4: any, in any order)
    opt       a bracket (section 5.2.6.2: that portion may be omitted)
    rep       a portion and the ellipsis after it (section 5.2.7: written one or more times)

The ISO 1989:2023 notation clauses are the model: 1985's own notation is its section II.2.1, the same marks. WHERE THE
STRUCTURE COMES FROM, measured from the drawing: a multi-row delimiter pair (`figure_reading.enclosures`) holds the words
between its two glyph columns; a pair set as typed text across lines (`figure_reading.spans`, kb/Work PB4929) holds the
text between its two glyphs in reading order. Inside a bracket, a brace or a pair of choice indicators, rows that do not
share a line are STACKED alternatives (section 5.2.6.1), an alternative holding every item that shares a row with one of
its items; at the top of a format and inside a level-2 box nothing is stacked, a line that wraps continues the format.

Its cases are `selftests/formats/test_formats.py`.
"""
from __future__ import annotations

import re
import sys
from dataclasses import dataclass, field
from pathlib import Path
from typing import Iterable

HERE = Path(__file__).resolve().parent
REPO = HERE.parent.parent
sys.path.insert(0, str(REPO / "scripts" / "spec"))
sys.path.append(str(REPO / "scripts"))  # scripts/, for standard_streams
import figure_reading as fr  # noqa: E402

WORD, OPTIONAL, OPERAND, SEQ, ALT, OPT, REP, BAR = "word", "optional", "operand", "seq", "alt", "opt", "rep", "bar"
ELLIPSES = ("…", "...", "¼")
#: A format's own label inside its figure (`Format 4:`), which no token of the program corresponds to.
LABEL = re.compile(r"^Format\s*\d+:?$")


@dataclass
class Node:
    kind: str
    text: str = ""
    kids: list["Node"] = field(default_factory=list)
    underlined: bool = False

    def words(self) -> Iterable[str]:
        """The required and optional words of this subtree in reading order."""
        if self.kind in (WORD, OPTIONAL):
            yield self.text
        for k in self.kids:
            yield from k.words()

    def as_json(self) -> list:
        """`[kind, text, kids...]`, the shape the catalog stores."""
        out: list = [self.kind]
        if self.kind in (WORD, OPTIONAL, OPERAND):
            out.append(self.text)
        out.extend(k.as_json() for k in self.kids)
        return out


def from_json(j: list) -> Node:
    kind = j[0]
    if kind in (WORD, OPTIONAL, OPERAND):
        return Node(kind, j[1])
    return Node(kind, kids=[from_json(k) for k in j[1:]])


class Unreadable(Exception):
    """A figure whose notation this reading cannot resolve: a delimiter with no partner, an operand-less group. Raised, never
    guessed past: a catalog built over a misread figure would count points that are not there."""


@dataclass
class Item:
    top: int
    bottom: int
    left: int
    node: Node | None = None          # a word item
    region: "Region | None" = None    # a region item
    ellipsis: bool = False


@dataclass
class Region:
    family: str                       # bracket, brace, bar, paren, box, top
    top: int
    bottom: int
    left: int
    right: int
    span: tuple[int, int, int, int] | None = None   # (open_bottom, open_col, close_top, close_col): a typed pair across lines
    words: set[int] = field(default_factory=set)
    parent: "Region | None" = None
    children: list["Region"] = field(default_factory=list)
    own: list[int] = field(default_factory=list)    # words whose innermost region this is

    def holds(self, r: int, c: int, end: int | None = None) -> bool:
        if self.span is not None:
            ob, oc, ct, cc = self.span
            return (r, c) > (ob, oc) and (r, c) < (ct, cc)
        return self.top <= r <= self.bottom and self.left < c and (end if end is not None else c) <= self.right

    def corners(self) -> tuple[tuple[int, int], tuple[int, int]]:
        if self.span is not None:
            return (self.top, self.left), (self.bottom, self.right)
        return (self.top, self.left + 1), (self.bottom, self.right - 1)

    def size(self) -> tuple[int, int]:
        if self.span is not None:
            return (len(self.words), (self.bottom - self.top + 1) * 1000 + (self.right - self.left))
        return (len(self.words), (self.bottom - self.top + 1) * (self.right - self.left + 1))


def _tokens(lines: list[str]) -> list[tuple[str, int, int, bool]]:
    """(text, row, column, underlined) of every word of the drawing, a trailing `.` or `:` split off as its own word."""
    stop = fr.COLUMN_GLYPHS | fr.RULE_GLYPHS | set(fr.ONE_ROW) | {fr.BAR, " "}
    out = []
    for r, line in enumerate(lines):
        text, under = fr.plain_row(line)
        for m in re.finditer(r"[^" + re.escape("".join(sorted(stop))) + r"]+", text):
            a, w = m.start(), m.group(0)
            tail = []
            while len(w) > 1 and w[-1] in ".:," and not all(ch == "." for ch in w):
                tail.append((w[-1], a + len(w) - 1))
                w = w[:-1]
            # a word underlined in part is two words, the underlined one required and the rest not (the 2002 text prints
            # `<u>GREATER</u>THAN`, §2002:8.7.5.1): the underlining is what marks a word required (§2002:5.1.1, §2002:5.1.2)
            cut = [a + k for k in range(1, len(w)) if ((a + k) in under) != ((a + k - 1) in under) and w[k - 1].isalnum() and w[k].isalnum()]
            edges = [a, *cut, a + len(w)]
            for lo, hi in zip(edges, edges[1:]):
                out.append((w[lo - a:hi - a], r, lo, any(i in under for i in range(lo, hi))))
            out.extend((t, r, c, False) for t, c in reversed(tail))
    return _pseudo_text_operands(out)


def _pseudo_text_operands(toks: list[tuple[str, int, int, bool]]) -> list[tuple[str, int, int, bool]]:
    """The 2002 text prints a pseudo-text operand with its delimiters apart (`== pseudo-text-1 ==`), where the 1985 text prints it as
    one word (`==pseudo-text-1==`): the delimiters set off the operand's text (§2002:7.1.3.2 SR3: "Pseudo-text-1 shall contain one or more
    text-words"), so each such triple is one word, as it is at 1985."""
    out: list[tuple[str, int, int, bool]] = []
    for tok in toks:
        if (len(out) >= 2 and tok[0] == "==" and out[-2][0] == "==" and out[-2][1] == tok[1] == out[-1][1]
                and any(ch.islower() for ch in out[-1][0])):
            mid = out.pop()
            first = out.pop()
            out.append((f"=={mid[0]}==", first[1], first[2], False))
            continue
        out.append(tok)
    return out


def _regions(lines: list[str]) -> list[Region]:
    out = []
    for e in fr.enclosures(lines):
        out.append(Region(e.family, e.top, e.bottom, e.left, e.right))
    for s in fr.spans(lines):
        out.append(Region(s.family, s.open_top, s.close_bottom, s.open_col, s.close_col,
                          span=(s.open_bottom, s.open_col, s.close_top, s.close_col)))
    return out


def _contains(q: Region, r: Region) -> bool:
    """Whether `q` holds `r`. A drawn pair holds a pair whose columns lie strictly inside its own and whose rows it covers by at
    least half: the printed page sets a tall brace one row above the bracket it belongs to (PERFORM's AFTER phrase, page 342)."""
    if (q.top, q.left, q.bottom, q.right, q.span) == (r.top, r.left, r.bottom, r.right, r.span):
        return False
    if q.span is None and r.span is None:
        overlap = min(q.bottom, r.bottom) - max(q.top, r.top) + 1
        return q.left < r.left and r.right < q.right and 2 * overlap >= (r.bottom - r.top + 1)
    (r0, c0), (r1, c1) = r.corners()
    return q.holds(r0, c0) and q.holds(r1, c1)


def _w(text: str) -> list:
    return [WORD, text]


def _o(text: str) -> list:
    return [OPTIONAL, text]


def _x(stem: str) -> list:
    return [OPERAND, stem]


def _alt(*kids: list) -> list:
    return [ALT, *kids]


def _opt(*kids: list) -> list:
    return [OPT, kids[0] if len(kids) == 1 else [SEQ, *kids]]


def _seq(*kids: list) -> list:
    return [SEQ, *kids]


def _rep(kid: list) -> list:
    return [REP, kid]


def _bar(*kids: list) -> list:
    """A pair of choice indicators holding `kids` (§2002:5.1.5.3): each at most once, in any order."""
    return [BAR, *kids]


def _alphabet_or_for(first: str, second: str) -> list:
    """`{ IS first [second] | { | FOR ALPHANUMERIC IS first | | FOR NATIONAL IS second | } }`, the brace the 2002 OBJECT-COMPUTER
    paragraph sets under CHARACTER CLASSIFICATION (locale-phrases) and PROGRAM COLLATING SEQUENCE (alphabet-names)."""
    return _alt(_seq(_o("IS"), _x(first), _opt(_x(second))),
                _bar(_seq(_o("FOR"), _w("ALPHANUMERIC"), _o("IS"), _x(first)), _seq(_o("FOR"), _w("NATIONAL"), _o("IS"), _x(second))))


def _sentences_and_paragraphs() -> list:
    """`[ sentence ] ... [ paragraph-name-1. [ sentence ] ... ] ...`, the body of a section in 2002 14.1.1 Format 1."""
    return _seq(_rep(_opt(_x("sentence"))), _rep(_opt(_x("paragraph-name"), _rep(_opt(_x("sentence"))))))


def _evaluate_object() -> list:
    """One selection object of a WHEN phrase: ANY, a condition, TRUE, FALSE, or [NOT] an operand with an optional THROUGH range."""
    operand = _alt(_x("identifier"), _x("literal"), _x("arithmetic-expression"))
    return _alt(_w("ANY"), _x("condition"), _w("TRUE"), _w("FALSE"),
                _seq(_opt(_w("NOT")), operand, _opt(_alt(_w("THROUGH"), _w("THRU")), operand)))


def _record_clause() -> list:
    """The RECORD clause bracket of a file or sort-merge description entry, folios X-16 (PDF page 532) and XI-7 (PDF page 559): the
    brace's second row is `IS VARYING IN SIZE [[FROM integer] [TO integer] CHARACTERS]` with `[DEPENDING ON data-name-1]` printed
    indented under it, one alternative (the RECORD clause's own format 2, §1985:VII.3.2.2's figure, boxes the two lines as one)."""
    return _opt(_w("RECORD"), _alt(
        _seq(_o("CONTAINS"), _x("integer"), _o("CHARACTERS")),
        _seq(_seq(_o("IS"), _w("VARYING"), _o("IN"), _o("SIZE"),
                  _opt(_opt(_o("FROM"), _x("integer")), _opt(_w("TO"), _x("integer")), _o("CHARACTERS"))),
             _opt(_w("DEPENDING"), _o("ON"), _x("data-name"))),
        _seq(_o("CONTAINS"), _x("integer"), _w("TO"), _x("integer"), _o("CHARACTERS"))))


def _cd_series(count: int) -> list:
    """The series of data-names that replaces a communication description entry's clauses (§1985:XIV.2.2.4 GR2): one per clause,
    set in a box of its own as the second row of the bracket round the clauses."""
    return _opt(*(_x("data-name") for _ in range(count)))


def _cd_input_or_io(final: str, clauses: list[list]) -> list:
    """Formats 1 and 3 of the communication description entry (folios XIV-3 and XIV-4, PDF pages 661 and 662): `CD cd-name-1 FOR
    [INITIAL] INPUT|I-O`, then a bracket of two stacked rows, the clauses (each in its own bracket, the group in one more) or, as
    the page's second row, the series of data-names that replaces them. The two rows are alternatives (section 5.2.6.2)."""
    return _seq(_seq(_w("CD"), _x("cd-name")),
                _seq(_o("FOR"), _opt(_w("INITIAL")), _w(final)),
                _opt(_alt(_opt(*clauses), _cd_series(len(clauses)))))


def _cd_clause(*items: list) -> list:
    return _opt(*items)


def _advancing_phrase() -> list:
    """The ADVANCING bracket of the SEND statement, folio XIV-26 (PDF page 684), and the REPLACING LINE phrase after it."""
    return _seq(
        _opt(_alt(_w("BEFORE"), _w("AFTER")), _o("ADVANCING"),
             _alt(_seq(_alt(_x("identifier"), _x("integer")), _opt(_alt(_o("LINE"), _o("LINES")))),
                  _alt(_x("mnemonic-name"), _w("PAGE")))),
        _opt(_w("REPLACING"), _o("LINE")))


def _fd_head() -> list:
    """`FD file-name-1 [IS EXTERNAL] [IS GLOBAL] [BLOCK CONTAINS ...]`, the start of each Inter-Program Communication FD format."""
    return [_seq(_w("FD"), _x("file-name")),
            _seq(_opt(_o("IS"), _w("EXTERNAL")), _opt(_o("IS"), _w("GLOBAL"))),
            _opt(_w("BLOCK"), _o("CONTAINS"), _opt(_x("integer"), _w("TO")), _x("integer"), _alt(_w("RECORDS"), _o("CHARACTERS")))]


def _label_value_data(data: bool) -> list:
    """The LABEL RECORDS, VALUE OF and (when `data`) DATA RECORDS brackets of an FD format."""
    out = [_opt(_w("LABEL"), _alt(_seq(_w("RECORD"), _o("IS")), _seq(_w("RECORDS"), _o("ARE"))), _alt(_w("STANDARD"), _w("OMITTED"))),
           _opt(_w("VALUE"), _w("OF"), _rep(_seq(_x("implementor-name"), _o("IS"), _alt(_x("data-name"), _x("literal")))))]
    if data:
        out.append(_opt(_w("DATA"), _alt(_seq(_w("RECORD"), _o("IS")), _seq(_w("RECORDS"), _o("ARE"))), _rep(_x("data-name"))))
    return out


#: Figures whose drawing the reading above cannot take (a typed brace or bracket opened on one line and closed many lines below, set
#: beside drawn strokes), read by hand from the printed page and checked against the drawing's words (`agrees`): `(rule id, format
#: number) -> the tree`. The page is the authority (CLAUDE.md rule 1); each entry names the folio it was read from.
DECIDED_READINGS: dict[tuple[str, int], list] = {
    # EVALUATE, folios VI-83 and VI-84 (PDF page 316): the subjects with their ALSO bracket repeated, then the repeated WHEN groups
    # (each a WHEN phrase with its own ALSO bracket repeated, then imperative-statement-1), WHEN OTHER and END-EVALUATE.
    ("1985-FMT-VI.6.13.2", 1): _seq(
        _w("EVALUATE"),
        _alt(_x("identifier"), _x("literal"), _x("expression"), _w("TRUE"), _w("FALSE")),
        _rep(_opt(_w("ALSO"), _alt(_x("identifier"), _x("literal"), _x("expression"), _w("TRUE"), _w("FALSE")))),
        _rep(_seq(_rep(_seq(_w("WHEN"), _evaluate_object(),
                            _rep(_opt(_w("ALSO"), _evaluate_object())))),
                  _x("imperative-statement"))),
        _opt(_w("WHEN"), _w("OTHER"), _x("imperative-statement")),
        _opt(_w("END-EVALUATE"))),
    # The report group SIGN clause, folio XIII-25 (PDF page 631): the brace's two rows are typed `{LEADING  }` and `{ TRAILING }`.
    ("1985-FMT-XIII.3.17.2", 1): _seq(_opt(_w("SIGN"), _o("IS")), _alt(_w("LEADING"), _w("TRAILING")), _w("SEPARATE"), _o("CHARACTER")),
    # The ACCESS MODE clause of a relative file, folio VIII-5 (PDF page 440): the outer brace's two rows are `SEQUENTIAL [RELATIVE KEY IS
    # data-name-1]` and a pair of its own, `{RANDOM | DYNAMIC}` followed by the required `RELATIVE KEY IS data-name-1`.
    ("1985-FMT-VIII.2.4.2", 1): _seq(
        _w("ACCESS"), _o("MODE"), _o("IS"),
        _alt(_seq(_w("SEQUENTIAL"), _opt(_w("RELATIVE"), _o("KEY"), _o("IS"), _x("data-name"))),
             _seq(_alt(_w("RANDOM"), _w("DYNAMIC")), _w("RELATIVE"), _o("KEY"), _o("IS"), _x("data-name")))),
    # The report group description entry, format 3, folio XIII-21 (PDF page 603): the brace's third row is the SUM clause, its
    # `{SUM ...} ...` repetition with the RESET phrase set under it, inside the same row (the SUM clause's own format prints the RESET phrase under its SUM phrase).
    ("1985-FMT-XIII.3.9.2", 3): _seq(
        _seq(_x("level-number"), _opt(_x("data-name"))),
        _seq(_alt(_w("PICTURE"), _w("PIC")), _o("IS"), _x("character-string")),
        _opt(_opt(_w("USAGE"), _o("IS")), _w("DISPLAY")),
        _opt(_opt(_w("SIGN"), _o("IS")), _alt(_w("LEADING"), _w("TRAILING")), _w("SEPARATE"), _o("CHARACTER")),
        _opt(_alt(_w("JUSTIFIED"), _w("JUST")), _o("RIGHT")),
        _opt(_w("BLANK"), _o("WHEN"), _w("ZERO")),
        _opt(_w("LINE"), _o("NUMBER"), _o("IS"),
             _alt(_seq(_x("integer"), _opt(_o("ON"), _w("NEXT"), _w("PAGE"))), _seq(_w("PLUS"), _x("integer")))),
        _opt(_w("COLUMN"), _o("NUMBER"), _o("IS"), _x("integer")),
        _alt(_seq(_w("SOURCE"), _o("IS"), _x("identifier")),
             _seq(_w("VALUE"), _o("IS"), _x("literal")),
             _seq(_rep(_seq(_w("SUM"), _rep(_x("identifier")), _opt(_w("UPON"), _rep(_x("data-name"))))),
                  _opt(_w("RESET"), _o("ON"), _alt(_x("data-name"), _w("FINAL"))))),
        _opt(_w("GROUP"), _o("INDICATE"))),
    # The file description entry formats of Inter-Program Communication (format 2 is folio X-16, PDF page 532) and the sort-merge
    # file description entry (PDF page 559): the RECORD clause's DEPENDING row is printed indented under its VARYING row, which the
    # reading takes for a fourth alternative (`_record_clause`).
    ("1985-FMT-X.4.2.2", 1): _seq(
        *_fd_head(), _record_clause(), *_label_value_data(data=True),
        _opt(_seq(_w("LINAGE"), _o("IS"), _alt(_x("data-name"), _x("integer")), _o("LINES"),
                  _opt(_o("WITH"), _w("FOOTING"), _o("AT"), _alt(_x("data-name"), _x("integer")))),
             _seq(_opt(_o("LINES"), _o("AT"), _w("TOP"), _alt(_x("data-name"), _x("integer"))),
                  _opt(_o("LINES"), _o("AT"), _w("BOTTOM"), _alt(_x("data-name"), _x("integer"))))),
        _opt(_w("CODE-SET"), _o("IS"), _x("alphabet-name"))),
    ("1985-FMT-X.4.2.2", 2): _seq(*_fd_head(), _record_clause(), *_label_value_data(data=True)),
    ("1985-FMT-X.4.2.2", 3): _seq(
        *_fd_head(), _record_clause(), *_label_value_data(data=False),
        _opt(_w("CODE-SET"), _o("IS"), _x("alphabet-name")),
        _seq(_alt(_seq(_w("REPORT"), _o("IS")), _seq(_w("REPORTS"), _o("ARE"))), _rep(_x("report-name")))),
    ("1985-FMT-XI.3.2.2", 1): _seq(
        _seq(_w("SD"), _x("file-name")), _record_clause(),
        _opt(_w("DATA"), _alt(_seq(_w("RECORD"), _o("IS")), _seq(_w("RECORDS"), _o("ARE"))), _rep(_x("data-name")))),
    # The communication description entry, folios XIV-3 and XIV-4 (PDF pages 661 and 662): formats 1 and 3 are drawn with typed
    # brackets opened and closed many rows apart round a column of clauses, beside the `FOR [INITIAL] INPUT` words and over the box of
    # the series of data-names, a figure the reading cannot take; format 2's INDEXED BY phrase is printed under its TABLE OCCURS clause.
    ("1985-FMT-XIV.2.2.2", 1): _cd_input_or_io("INPUT", [
        _cd_clause(_o("SYMBOLIC"), _w("QUEUE"), _o("IS"), _x("data-name")),
        _cd_clause(_o("SYMBOLIC"), _w("SUB-QUEUE-1"), _o("IS"), _x("data-name")),
        _cd_clause(_o("SYMBOLIC"), _w("SUB-QUEUE-2"), _o("IS"), _x("data-name")),
        _cd_clause(_o("SYMBOLIC"), _w("SUB-QUEUE-3"), _o("IS"), _x("data-name")),
        _cd_clause(_w("MESSAGE"), _w("DATE"), _o("IS"), _x("data-name")),
        _cd_clause(_w("MESSAGE"), _w("TIME"), _o("IS"), _x("data-name")),
        _cd_clause(_o("SYMBOLIC"), _w("SOURCE"), _o("IS"), _x("data-name")),
        _cd_clause(_w("TEXT"), _w("LENGTH"), _o("IS"), _x("data-name")),
        _cd_clause(_w("END"), _w("KEY"), _o("IS"), _x("data-name")),
        _cd_clause(_w("STATUS"), _w("KEY"), _o("IS"), _x("data-name")),
        _cd_clause(_o("MESSAGE"), _w("COUNT"), _o("IS"), _x("data-name"))]),
    ("1985-FMT-XIV.2.2.2", 2): _seq(
        _seq(_w("CD"), _x("cd-name"), _o("FOR"), _w("OUTPUT")),
        _cd_clause(_w("DESTINATION"), _w("COUNT"), _o("IS"), _x("data-name")),
        _cd_clause(_w("TEXT"), _w("LENGTH"), _o("IS"), _x("data-name")),
        _cd_clause(_w("STATUS"), _w("KEY"), _o("IS"), _x("data-name")),
        _cd_clause(_w("DESTINATION"), _w("TABLE"), _w("OCCURS"), _x("integer"), _o("TIMES"),
                   _opt(_w("INDEXED"), _o("BY"), _rep(_x("index-name")))),
        _cd_clause(_w("ERROR"), _w("KEY"), _o("IS"), _x("data-name")),
        _cd_clause(_o("SYMBOLIC"), _w("DESTINATION"), _o("IS"), _x("data-name"))),
    ("1985-FMT-XIV.2.2.2", 3): _cd_input_or_io("I-O", [
        _cd_clause(_w("MESSAGE"), _w("DATE"), _o("IS"), _x("data-name")),
        _cd_clause(_w("MESSAGE"), _w("TIME"), _o("IS"), _x("data-name")),
        _cd_clause(_o("SYMBOLIC"), _w("TERMINAL"), _o("IS"), _x("data-name")),
        _cd_clause(_w("TEXT"), _w("LENGTH"), _o("IS"), _x("data-name")),
        _cd_clause(_w("END"), _w("KEY"), _o("IS"), _x("data-name")),
        _cd_clause(_w("STATUS"), _w("KEY"), _o("IS"), _x("data-name"))]),
    # SEND format 2, folio XIV-26 (PDF page 684): the brace holds four rows, the first two boxed as one in the drawing; the
    # ADVANCING bracket and the REPLACING LINE phrase follow it.
    ("1985-FMT-XIV.3.6.2", 2): _seq(
        _w("SEND"), _x("cd-name"), _opt(_w("FROM"), _x("identifier")),
        _alt(_seq(_o("WITH"), _x("identifier")), _seq(_o("WITH"), _w("ESI")), _seq(_o("WITH"), _w("EMI")), _seq(_o("WITH"), _w("EGI"))),
        _advancing_phrase()),
    # The SPECIAL-NAMES paragraph, folio VI-13 (PDF page 245): each implementor-name-1 is followed by one of the brace's four rows
    # (the brace is inside the bracket that the ellipsis repeats), the ALPHABET clause's brace holds its four words and the literal
    # phrase (a brace of one row, repeated), and the SYMBOLIC CHARACTERS and CLASS clauses are brackets repeated.
    ("1985-FMT-VI.4.5.2", 1): _seq(
        _w("SPECIAL-NAMES"),
        _opt(
            _rep(_opt(_x("implementor-name"), _alt(
                _seq(_o("IS"), _x("mnemonic-name"),
                     _opt(_w("ON"), _o("STATUS"), _o("IS"), _x("condition-name"),
                          _opt(_w("OFF"), _o("STATUS"), _o("IS"), _x("condition-name")))),
                _seq(_o("IS"), _x("mnemonic-name"),
                     _opt(_w("OFF"), _o("STATUS"), _o("IS"), _x("condition-name"),
                          _opt(_w("ON"), _o("STATUS"), _o("IS"), _x("condition-name")))),
                _seq(_w("ON"), _o("STATUS"), _o("IS"), _x("condition-name"),
                     _opt(_w("OFF"), _o("STATUS"), _o("IS"), _x("condition-name"))),
                _seq(_w("OFF"), _o("STATUS"), _o("IS"), _x("condition-name"),
                     _opt(_w("ON"), _o("STATUS"), _o("IS"), _x("condition-name")))))),
            _rep(_opt(_w("ALPHABET"), _x("alphabet-name"), _o("IS"), _alt(
                _w("STANDARD-1"), _w("STANDARD-2"), _w("NATIVE"), _x("implementor-name"),
                _rep(_seq(_x("literal"),
                          _opt(_alt(_seq(_alt(_w("THROUGH"), _w("THRU")), _x("literal")),
                                    _rep(_seq(_w("ALSO"), _x("literal")))))))))),
            _rep(_opt(_w("SYMBOLIC"), _o("CHARACTERS"),
                      _rep(_seq(_rep(_x("symbolic-character")), _alt(_o("IS"), _o("ARE")), _rep(_x("integer")))),
                      _opt(_w("IN"), _x("alphabet-name")))),
            _rep(_opt(_w("CLASS"), _x("class-name"), _o("IS"),
                      _rep(_seq(_x("literal"), _opt(_alt(_w("THROUGH"), _w("THRU")), _x("literal")))))),
            _opt(_w("CURRENCY"), _o("SIGN"), _o("IS"), _x("literal")),
            _opt(_w("DECIMAL-POINT"), _o("IS"), _w("COMMA")))),
    # Subscripting, folio IV-33 (PDF page 167): the parentheses are drawn as the pair round the brace, which the brace's own
    # point (`(┤`) fuses with the word `(`; the brace holds ALL, an integer, a data-name or index-name with its bracketed offset.
    ("1985-FMT-IV.4.3.8.2.2", 1): _seq(
        _alt(_x("condition-name"), _x("data-name")), _w("("),
        _rep(_alt(_w("ALL"), _x("integer"),
                  _seq(_x("data-name"), _opt(_alt(_w("+"), _w("-")), _x("integer"))),
                  _seq(_x("index-name"), _opt(_alt(_w("+"), _w("-")), _x("integer"))))),
        _w(")")),
    # RECORD DELIMITER, folio VII-17 (PDF page 387): the brace's point is drawn one column right of its corners.
    ("1985-FMT-VII.2.8.2", 1): _seq(_w("RECORD"), _w("DELIMITER"), _o("IS"), _alt(_w("STANDARD-1"), _x("implementor-name"))),
    # 2002 14.1.1 Format 1 (folio 377, PDF page 399): the printed second bracket group closes one `]` too many (`[ paragraph-name-1. ] [ sentence ] ... ] ...`), so the page is read as its first group is: a paragraph-name with its sentences, repeated, inside the section-name braces.
    # 2002 12.2.5.1 (folio 191, PDF page 213): CHARACTER CLASSIFICATION and PROGRAM COLLATING SEQUENCE are the two rows of one pair of
    # choice indicators inside the bracket, each followed by its own brace
    ("2002-FMT-12.2.5.1", 1): _seq(_w("OBJECT-COMPUTER"), _opt(_x("computer-name")),
                                   _opt(_bar(_seq(_o("CHARACTER"), _w("CLASSIFICATION"), _alphabet_or_for("locale-phrase", "locale-phrase")),
                                             _seq(_o("PROGRAM"), _o("COLLATING"), _w("SEQUENCE"), _alphabet_or_for("alphabet-name", "alphabet-name"))))),
    # 2002 13.12.1 (folio 248, PDF page 270): the PAGE clause's bracket holds its rows stacked, each row a bracket or brace of its own, and
    # the rows are the phrases of the one clause, written in this order: the HEADING phrase, the FIRST phrase, the LAST CH phrase, the
    # LAST DE phrase with the FOOTING phrase after it.
    ("2002-FMT-13.12.1", 1): _seq(
        _seq(_w("RD"), _x("report-name")),
        _opt(_o("IS"), _w("GLOBAL")),
        _opt(_w("CODE"), _o("IS"), _alt(_x("identifier"), _x("literal"))),
        _opt(_alt(_seq(_w("CONTROL"), _o("IS")), _seq(_w("CONTROLS"), _o("ARE"))),
             _alt(_rep(_x("data-name")), _seq(_w("FINAL"), _rep(_opt(_x("data-name")))))),
        _opt(_w("PAGE"),
             _opt(_alt(_seq(_o("LIMIT"), _o("IS")), _seq(_o("LIMITS"), _o("ARE")))),
             _alt(_x("integer"),
                  _seq(_opt(_x("integer"), _alt(_w("LINE"), _w("LINES"))),
                       _opt(_x("integer"), _alt(_w("COLS"), _w("COLUMNS"))))),
             _opt(_w("HEADING"), _o("IS"), _x("integer")),
             _opt(_w("FIRST"), _alt(_w("DE"), _w("DETAIL")), _o("IS"), _x("integer")),
             _opt(_w("LAST"), _alt(_w("CH"), _seq(_w("CONTROL"), _w("HEADING"))), _o("IS"), _x("integer")),
             _opt(_w("LAST"), _alt(_w("DE"), _w("DETAIL")), _o("IS"), _x("integer")),
             _opt(_w("FOOTING"), _o("IS"), _x("integer")))),
    # 2002 13.3.4.1 format 1 (folio 234, PDF page 256): the LINAGE bracket's stacked rows are the phrases of the one clause, the FOOTING
    # phrase on the clause's own row and the TOP and BOTTOM phrases on the row below it.
    ("2002-FMT-13.3.4.1", 1): _seq(
        _seq(_w("FD"), _x("file-name")),
        _opt(_o("IS"), _w("EXTERNAL"), _opt(_w("AS"), _x("literal"))),
        _opt(_o("IS"), _w("GLOBAL")),
        _opt(_w("FORMAT"), _bar(_w("BIT"), _w("CHARACTER"), _w("NUMERIC")), _o("DATA")),
        _opt(_w("BLOCK"), _o("CONTAINS"), _opt(_x("integer"), _w("TO")), _x("integer"), _alt(_o("CHARACTERS"), _w("RECORDS"))),
        _opt(_x("record-clause")),
        _opt(_w("LINAGE"), _o("IS"), _alt(_x("data-name"), _x("integer")), _o("LINES"),
             _opt(_o("WITH"), _w("FOOTING"), _o("AT"), _alt(_x("data-name"), _x("integer"))),
             _opt(_o("LINES"), _o("AT"), _w("TOP"), _alt(_x("data-name"), _x("integer"))),
             _opt(_o("LINES"), _o("AT"), _w("BOTTOM"), _alt(_x("data-name"), _x("integer")))),
        _opt(_w("CODE-SET"), _alphabet_or_for("alphabet-name", "alphabet-name"))),
    # 2002 8.4.2.4.1 (folio 94, PDF page 116): the brace of five rows is the repeated argument, the ellipsis printed beside its middle row.
    ("2002-FMT-8.4.2.4.1", 1): _seq(
        _alt(_x("class-name"), _x("identifier")), _w(":"), _w(":"), _x("literal"),
        _opt(_w("("),
             _rep(_alt(_x("arithmetic-expression"), _x("boolean-expression"), _x("identifier"), _x("literal"), _w("OMITTED"))),
             _w(")"))),
    # 2002 13.3.5.1 (folio 237, PDF page 259): the brace holds three rows, the DEPENDING phrase printed indented under the VARYING row it follows.
    ("2002-FMT-13.3.5.1", 1): _seq(
        _seq(_w("SD"), _x("file-name")),
        _opt(_w("RECORD"),
             _alt(_seq(_o("CONTAINS"), _x("integer"), _o("CHARACTERS")),
                  _seq(_o("IS"), _w("VARYING"), _o("IN"), _o("SIZE"),
                       _opt(_opt(_o("FROM"), _x("integer")), _opt(_w("TO"), _x("integer")), _o("CHARACTERS")),
                       _opt(_w("DEPENDING"), _o("ON"), _x("data-name"))),
                  _seq(_o("CONTAINS"), _x("integer"), _w("TO"), _x("integer"), _o("CHARACTERS"))))),
    # 2002 15.55.1 and 15.76.1 (PDF pages 646 and 668): the bracket holds the LOCALE phrase or argument-2, and the ANYCASE bracket follows it
    # inside the parentheses.
    ("2002-FMT-15.55.1", 1): _seq(_w("FUNCTION"), _w("NUMVAL-C"), _w("("), _x("argument"),
                                  _opt(_alt(_seq(_w("LOCALE"), _opt(_x("locale-name"))), _x("argument"))), _opt(_w("ANYCASE")), _w(")")),
    ("2002-FMT-15.76.1", 1): _seq(_w("FUNCTION"), _w("TEST-NUMVAL-C"), _w("("), _x("argument"),
                                  _opt(_alt(_seq(_w("LOCALE"), _opt(_x("locale-name"))), _x("argument"))), _opt(_w("ANYCASE")), _w(")")),
    ("2002-FMT-14.1.1", 1): _seq(_x("procedure-division-header"),
                                 _opt(_w("DECLARATIVES"), _rep(_seq(_x("section-name"), _w("SECTION"), _x("use-statement"), _sentences_and_paragraphs())),
                                      _w("END"), _w("DECLARATIVES")),
                                 _opt(_rep(_seq(_x("section-name"), _w("SECTION"), _sentences_and_paragraphs())))),
}


def agrees(lines: list[str], tree: Node) -> bool:
    """Whether a hand-read tree carries the words of the figure it stands for: the same required and optional words and the same
    operand stems, each as often, so a figure that changes under a decided reading refuses it instead of being read past."""
    figure: list[str] = []
    for text, _row, _col, underlined in _drop_label(_tokens(lines)):
        if text in ELLIPSES or set(text) <= set("."):
            continue
        node = _word_node(text, underlined)
        if node.kind in (WORD, OPTIONAL, OPERAND):
            figure.append(f"{node.kind}:{node.text}")
    mine: list[str] = []

    def walk(n: Node) -> None:
        if n.kind in (WORD, OPTIONAL, OPERAND) and n.text not in ("(", ")"):      # a drawn pair of parentheses is read as the two marks
            mine.append(f"{n.kind}:{n.text}")
        for k in n.kids:
            walk(k)
    walk(tree)
    return sorted(figure) == sorted(mine)


def read(lines: list[str]) -> Node:
    """The tree of one figure's lines. Raises `Unreadable` for a delimiter that pairs with nothing."""
    toks = [t for t in _tokens(lines) if not (t[1] == 0 and LABEL.match(t[0]))]
    toks = _drop_label(toks)
    loose = [s for s in fr.strays(lines)]
    spans = fr.spans(lines)
    # every stray delimiter must have been paired into a span; one that is not is a misread figure
    spanned = 2 * len(spans)
    strays_n = len([d for d in loose if d[0] in ("bracket", "brace")])
    other = [d for d in loose if d[0] not in ("bracket", "brace", "bar", "box")]
    if strays_n != spanned or other:
        raise Unreadable(f"{strays_n - spanned} delimiter(s) pair with nothing: {loose[:6]}")
    regions = _regions(lines)
    for q in regions:
        for k, (_, r, c, _u) in enumerate(toks):
            end = c + len(toks[k][0])
            if q.holds(r, c, end):
                q.words.add(k)
    for q in regions:
        cands = [p for p in regions if p is not q and _contains(p, q)]
        q.parent = min(cands, key=lambda p: p.size(), default=None)
        if q.parent is not None:
            q.parent.children.append(q)
    top = Region("top", 0, max(len(lines) - 1, 0), -1, 10**6)
    for q in regions:
        if q.parent is None:
            q.parent = top
            top.children.append(q)
    for k, (_, r, c, _u) in enumerate(toks):
        end = c + len(toks[k][0])
        inner = [q for q in regions if q.holds(r, c, end)]
        (min(inner, key=lambda p: p.size(), default=top)).own.append(k)
    _dissolve_ellipsis_boxes(regions, toks)
    return simplify(_build(top, toks, lines))


def _dissolve_ellipsis_boxes(regions: list[Region], toks) -> None:
    """A level-2 box that holds only an ellipsis (`║ … ║`, the 1985 page's way of marking the repetition level 2 adds) groups
    and chooses nothing: its ellipsis is an item of the region round the box, where it repeats the portion before it."""
    for q in regions:
        if q.family == "box" and not q.children and q.own and all(toks[k][0] in ELLIPSES for k in q.own):
            q.parent.own.extend(q.own)
            q.parent.children.remove(q)
            q.own = []


def simplify(n: Node) -> Node:
    """Drop the empty sequences a period leaves, and a sequence of one item is that item."""
    n.kids = [simplify(k) for k in n.kids]
    if n.kind == SEQ:
        n.kids = [k for k in n.kids if not (k.kind == SEQ and not k.kids)]
        if len(n.kids) == 1:
            return n.kids[0]
    return n


def _drop_label(toks):
    """A box's first row carries `Format 4:` as two words: drop the pair wherever the label's words stand."""
    out, i = [], 0
    while i < len(toks):
        t = toks[i]
        if t[0].lower() == "format" and i + 1 < len(toks) and re.fullmatch(r"\d+:?", toks[i + 1][0]) and toks[i + 1][1] == t[1]:
            i += 2
            if i < len(toks) and toks[i - 1][0].endswith(":") is False and toks[i][0] == ":":
                i += 1
            continue
        out.append(t)
        i += 1
    return out


#: Words the printed standard misprints in a general format, read as the word the format means (the printed page is the
#: authority for the figure and for its error): format 2 of the SEARCH statement prints `1S EQUAL TO` for `IS EQUAL TO` in its
#: AND phrase (folio VI-122, PDF page 354), the same phrase the WHEN phrase above it prints `IS EQUAL TO`.
PRINTED_MISPRINTS = {"1S": "IS"}


def _word_node(text: str, underlined: bool) -> Node:
    if text in ELLIPSES:
        raise AssertionError("an ellipsis is not a word")
    text = PRINTED_MISPRINTS.get(text, text)
    if any(ch.islower() for ch in text):
        return Node(OPERAND, re.sub(r"-\d+$", "", text.lower()))
    if set(text) == {"."}:
        return Node(SEQ)                          # the sentence's own period (a drawn `. .`): no token of a statement's text
    # the opening delimiter of a hexadecimal, boolean or national literal (`X"`, `B'`, `NX"`) is a separator the format prints, and "separators
    # that appear in formats, although not underlined, are required" (§2002:5.1.8)
    if underlined or not re.search(r"[A-Z]", text) or text[-1] in "\"'":
        return Node(WORD, text, underlined=underlined)
    return Node(OPTIONAL, text)


def _items(region: Region, toks, lines) -> list[Item]:
    items = []
    for k in region.own:
        text, r, c, u = toks[k]
        if text in ELLIPSES:
            items.append(Item(r, r, c, ellipsis=True))
        else:
            items.append(Item(r, r, c, node=_word_node(text, u)))
    for q in region.children:
        items.append(Item(q.top, q.bottom, q.left, region=q))
    return items


def _clusters(items: list[Item]) -> list[list[Item]]:
    """Group items whose rows overlap; each group in column order."""
    out: list[list[Item]] = []
    bottom = -1
    for it in sorted(items, key=lambda i: (i.top, i.left)):
        if out and it.top <= bottom:
            out[-1].append(it)
            bottom = max(bottom, it.bottom)
        else:
            out.append([it])
            bottom = it.bottom
    return [sorted(c, key=lambda i: (i.left, i.top)) for c in out]


def _cluster_seq(cluster: list[Item], toks, lines) -> Node:
    """One cluster as a sequence; an ellipsis repeats the item before it (section 5.2.7)."""
    kids: list[Node] = []
    for it in cluster:
        if it.ellipsis:
            if not kids:
                raise Unreadable("an ellipsis with no portion before it")
            kids[-1] = Node(REP, kids=[kids[-1]])
        elif it.node is not None:
            kids.append(it.node)
        else:
            kids.append(_region(it.region, toks, lines))
    return kids[0] if len(kids) == 1 else Node(SEQ, kids=kids)


def _sequence_of_clusters(items: list[Item], toks, lines) -> Node:
    """Clusters in reading order as one sequence, a cluster of only ellipses repeating the item before it."""
    kids: list[Node] = []
    for cl in _clusters(items):
        if all(i.ellipsis for i in cl):
            if not kids:
                raise Unreadable("an ellipsis with no portion before it")
            kids[-1] = Node(REP, kids=[kids[-1]])
            continue
        kids.append(_cluster_seq(cl, toks, lines))
    return kids[0] if len(kids) == 1 else Node(SEQ, kids=kids)


def _text_left(it: Item, toks) -> int:
    """The column an item's text begins at: a word's own, and for a drawn pair the first word inside it (the glyph column is the
    pair's edge, which a box and a bracket set one column apart over the same text)."""
    if it.region is not None and it.region.words:
        return min(toks[k][2] for k in it.region.words)
    return it.left


def _alternatives(items: list[Item], toks, lines, stacked_only: bool) -> Node:
    """Clusters as alternatives (section 5.2.6.1: vertically stacked). A brace's rows are alternatives whatever their columns (section
    5.2.6.3: exactly one of them). In a bracket or between choice indicators a row that begins where the leftmost row begins starts
    an alternative, and a row set in from it continues the alternative above (a phrase wrapped over lines): the OCCURS bracket's two
    clauses each begin at the margin with their KEY and INDEXED phrases set in under them (page 252). A cluster of only ellipses
    repeats the one before."""
    alts: list[Node] = []
    starts: list[int] = []
    glyphs: list[int | None] = []
    for cl in _clusters(items):
        if all(i.ellipsis for i in cl):
            if not alts:
                raise Unreadable("an ellipsis with no portion before it")
            alts[-1] = Node(REP, kids=[alts[-1]])
            continue
        alts.append(_cluster_seq(cl, toks, lines))
        starts.append(_text_left(cl[0], toks))
        glyphs.append(cl[0].left if cl[0].region is not None else None)
    if stacked_only and len(set(starts)) > 1:
        margin = min(starts)
        # a row that opens with a drawn pair (`╭ COLUMN ╮`) begins at its glyph: a pair whose glyph stands on the margin, with its
        # words set in beside it, starts an alternative as a bare word on the margin does
        starts = [g if g is not None and margin <= g < s else s for g, s in zip(glyphs, starts)]
        groups: list[list[Node]] = []
        for alt, start in zip(alts, starts):
            if start == margin or not groups:
                groups.append([alt])
            else:
                groups[-1].append(alt)
        alts = [g[0] if len(g) == 1 else Node(SEQ, kids=g) for g in groups]
    return alts[0] if len(alts) == 1 else Node(ALT, kids=alts)


def _build(region: Region, toks, lines) -> Node:
    items = _items(region, toks, lines)
    if not items:
        return Node(SEQ)
    if region.family in ("top", "box", "paren") or region.span is not None:
        body = _sequence_of_clusters(items, toks, lines)
    else:
        body = _alternatives(items, toks, lines, stacked_only=region.family != "brace")
    if region.family == "bracket":
        return Node(OPT, kids=[body])
    if region.family == "bar":
        return Node(BAR, kids=body.kids if body.kind == ALT else [body])
    if region.family == "paren":
        return Node(SEQ, kids=[Node(WORD, "("), body, Node(WORD, ")")])
    return body


def _region(q: Region, toks, lines) -> Node:
    return _build(q, toks, lines)
