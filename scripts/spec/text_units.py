#!/usr/bin/env python3
"""THE UNITS OF UNNUMBERED TEXT, for every edition (decision PB5448).

A numbered rule is a row of the rule catalog; the standard also states rules as prose with no number, as a rule
block's lead-in, and in tables. Decision PB5448 makes the MARGIN PARAGRAPH the unit of that text, a table's unit
follow its kind, and a numbered item of a prose clause a unit by its printed number. This module is the ONE
segmentation of a clause's unnumbered text into those units: the ISO reader (`extract_rule_catalog.py`, 2002 and 2023)
and the 1985 reader (`rule_catalog_1985.py`) each hand it the clause's lines with their own page furniture removed,
and every reader downstream (the catalogs' pending count, `cite.py`'s pending answer, the dispositions audit) reads
what it returns. Design: "Phase A, continued", section 3 of docs/rearchitecture/DESIGN-spec-conformance-review.md.

THE SEGMENTATION (design point 1):
  - Blank lines separate candidate paragraphs. A sentence ends in `.`, `?` or `!`, optionally followed by closing
    brackets or quotes (§2023:8.4.2.1's second paragraph ends "(See 8.4.6, Scope of names.)"). A candidate CONTINUES the
    unit before it when that unit ends no sentence and the candidate opens in lowercase (`CONTINUES`; a capital opens a
    sentence, a continuation word's included): the 2023 text breaks 42 sentences across a blank line that way
    (`data/paragraph-joins-2023.json`, the join's self-test population).
  - A dash or lettered list item belongs to the unit before it (a unit ending in a colon owns its list); a candidate
    after the list that continues by the rule above is that unit's closing tail (§2023:14.7.5).
  - A numbered item of a prose clause is a unit of its own, keyed by its printed number; its lettered items and indented
    lines are its text. An item starts at its own marker, after a blank line or on the line after the item before it
    when its number is the list's next (the 1985 PDF prints a list one item per line, page 152). A
    clause's first list labels its items by number; its m-th list by `L<m>.<n>`, the form a rule block's later list
    has. A tail after a numbered list joins the colon unit that leads the list, never the last item.
  - A NOTE or an EXAMPLE stays inside the unit it follows, except one printed after a table, which is a unit of its own
    labelled after every other paragraph; a general format and code (`<pre>`, a fence) are no unit,
    and neither is a figure's caption ("Figure 1 — Fixed-form reference format", `FIGURE_CAPTION`). A DATA DISPLAY,
    a display that holds values and no word (§2002:D.2.1's `(<U0041>,<U0061>);` pairs, printed in a fixed-pitch face),
    is text: the text of the item or paragraph it is printed under, or a unit of its own (`data_display`).
  - A table is never paragraph text. Its kind is proposed by `table_kind` (entries, matrix, data): an entries table or a
    matrix has one unit per body row (`T<t>.<r>`), a data table is one unit (`T<t>`). A table's number is the one its
    caption prints (`citation.TABLE_NUMBER`: `12`, an annex's `A.1`), else its position in the clause. A header printed
    on two rows (a head spanning columns over the heads below it, §2002:8.8.4.2.3 Table 6) is read as one, and a NOTE
    printed across a table's width is no row (`table_units`).
  - A TABLE PRINTED ACROSS PAGES is ONE table: a part with the number and the header of a
    table already read continues it, its rows numbered on (§1989:A.2.4's Table 1); so does a part with no caption of its
    own printed right after the table on a later page (nothing but blank lines between) under the same header or under
    none (the transcription's empty header row: §2002:6.1.1, 8.9, 8.10, C.2.1). A row the page break cuts, its first
    cell empty on the new page where the table's names column has none, is the row before it printed on (C.2.1's Greek
    row). The reader passes the page of each line (`segment`'s `page`); a text that keeps no pages has no such part.
  - A paragraph a page break cuts is one unit: a candidate on a later page continues a paragraph that ends no sentence
    and leads no list, whatever it opens with (§2002:8.8.4.2.3, "... is 'NOT', 'AND'," / page 158 "'OR'. ...").
  - No two units of a clause share a label (their row ids would collide): `segment` refuses such a clause.

THE KEY (design point 3): a unit's disposition is keyed by its clause, the digest of the `cite.norm` form of its WHOLE
text (`digest`) and, among units of one clause whose digests are equal, their order. A repair anywhere in the text
changes the digest, so an old disposition can never be carried to changed text.

    Its cases: scripts/selftests/spec/text_units/test_text_units.py (PYTHONPATH=scripts python <it>).
"""
from __future__ import annotations

import dataclasses
import hashlib
import html
import itertools
import json
import pathlib
import re
import sys
from collections import Counter
from collections.abc import Callable

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import citation  # noqa: E402  — the one grammar of a table's printed number (TABLE_NUMBER)
import cite  # noqa: E402  — the symbols and dashes `exact_form` reads
from cite import norm  # noqa: E402  — ONE notion of "the same words" as the citation checker's

REPO = pathlib.Path(__file__).resolve().parents[2]

#: Where a sentence ends: a stop, then any closing brackets or quotes (§2023:8.4.2.1 "(See 8.4.6, Scope of names.)").
SENTENCE_END = re.compile(r"[.?!][)\]\"'’”*]*\s*$")
#: A unit that leads a list: it ends in a colon (closing emphasis allowed).
LEADS = re.compile(r":[*\s]*$")
#: A continuation opens in lowercase (design point 1): `and`, `or`, `unless`, `where` and every other word that carries
#: a broken sentence on. A capital opens a sentence, even a continuation word's ("Unless otherwise specified, item
#: identification is done ..." after the list item "reference modification", §2002:14.5.4: a paragraph the page prints
#: at the block's margin, which a case-blind test joined to the item and so hid from the margin measurement).
CONTINUES = re.compile(r"^[a-z]")
#: A dash list item ("— a STOP statement"), and a lettered item ("a)", "a.", "b\\)").
DASH_ITEM = re.compile(r"^\s*[—–-]\s+\S")
LETTERED_ITEM = re.compile(r"^\s*[a-z]\\?[.)]\s")
#: A numbered item at the margin: ISO's `1)` / `1.` (the transcription may escape the parenthesis), 1985's `(1)`.
NUMBERED_ITEM = re.compile(r"^(?:\\?\((?P<p>\d+)\\?\)|(?P<n>\d+)\\?[.)])\s+\S")
#: The mark of a paragraph that is a NOTE printed after a table (`segment`).
AFTER_TABLE = "after-table"
#: An informative NOTE or EXAMPLE: it stays inside the unit it follows (but a table's).
INFORMATIVE = re.compile(r"^\s*(?:\*\*)?(?:NOTE|EXAMPLE)S?\b")
#: A table line, and the caption that names a table ("**Table 12 — Procedural statements**").
TABLE_LINE = re.compile(r"^\s*\|")
TABLE_RULE = re.compile(r"^\s*\|(?:\s*:?-{3,}:?\s*\|)+\s*$")
CAPTION = re.compile(rf"^\s*(?:\*\*)?Table\s+(?P<t>{citation.TABLE_NUMBER})\b")
#: A figure's caption ("Figure 1 — Fixed-form reference format", an annex's "Figure E.3 — ..."): a short title with no
#: sentence stop, no text of any unit (§2002:6.2's is no paragraph p2). The one reading, which
#: the prose-holes measure also takes (catalog_prose_holes.NO_PROSE "caption").
FIGURE_CAPTION = re.compile(r"^\s*(?:\*\*)?Figure\s+(?:[A-Z]\.)?\d+\s+[—–-]\s+[^.]*$")
#: A table the transcription holds in HTML markup (the 1985 text prints sixteen so): `<table>` to
#: `</table>`, each `<tr>` a row and each `<td>`/`<th>` a cell. It is read as a `|` table is (`html_rows`), so the two
#: markups have ONE table reading.
HTML_TABLE_OPEN, HTML_TABLE_CLOSE = re.compile(r"^\s*<table\b"), re.compile(r"</table>\s*$")
HTML_ROW = re.compile(r"<tr\b[^>]*>(?P<row>.*?)</tr>", re.S)
HTML_CELL = re.compile(r"<t[dh]\b[^>]*>(?P<cell>.*?)</t[dh]>", re.S)
#: Markup that is no text: an anchor, an HTML comment line, an image.
MARKUP = re.compile(r"^\s*(?:<a\s+id=\"[^\"]*\"></a>|<!--.*-->|!\[)\s*$")
#: A general format or code: `<pre …>` … `</pre>`, or a ``` fence.
PRE_OPEN, PRE_CLOSE = re.compile(r"^\s*>?\s*<pre\b"), re.compile(r"</pre>\s*$")
FENCE = re.compile(r"^\s*>?\s*```")


def display_mask(lines: list[str]) -> list[bool]:
    """THE DISPLAYS OF A TEXT, ONE READING: for each line, whether it lies in a display that holds no
    unit text, its opening and closing lines included: a general format or code (`<pre …>` … `</pre>`, or a ``` fence,
    either closed by `</pre>` or a bare fence, as `segment` reads them) or an HTML table (`<table>` … `</table>`). A
    DATA DISPLAY's lines between its opening and closing lines are text (`data_display`). The readers that must agree
    with `segment` on what is no unit text read it here: the 1985 unit spans (rule_catalog_1985._spans) and the
    prose-holes measure (catalog_prose_holes.prose), so a printed code line is never a hole the segmentation cannot make
    a unit of."""
    out: list[bool] = []
    close: re.Pattern[str] | None = None
    for line in lines:
        if close is HTML_TABLE_CLOSE:
            out.append(True)
            close = None if HTML_TABLE_CLOSE.search(line) else close
            continue
        if close is not None:
            out.append(True)
            if PRE_CLOSE.search(line) or (FENCE.match(line) and not PRE_OPEN.match(line)):
                close = None
            continue
        if HTML_TABLE_OPEN.match(line):
            close = None if HTML_TABLE_CLOSE.search(line) else HTML_TABLE_CLOSE
        elif PRE_OPEN.match(line):
            close = None if PRE_CLOSE.search(line) else PRE_CLOSE
        elif FENCE.match(line):
            close = FENCE
        else:
            out.append(False)
            continue
        out.append(True)
    for i in data_display(lines):
        out[i] = False
    return out


#: A word: a token of two letters or more and no digit (a value such as `<U00CA>` or `0041-005A` holds none).
WORD = re.compile(r"\b[A-Za-z]{2,}\b")


def data_display(lines: list[str]) -> set[int]:
    """THE DATA DISPLAYS of a text: the 0-based indexes of the lines between the opening and closing
    lines of each `<pre>` or fenced display that holds values and no word (`WORD`, its character references decoded):
    §2002:D.2.1 and D.2.2 print their case mappings, `(<U0041>,<U0061>);(<U0042>,<U0062>);`, in a fixed-pitch face, the
    normative data of the clause, never a general format, code or a figure (each of which holds a word). Their lines are
    the text of the unit they are printed in (`segment`), as the transcription writes them: a unit's text is the
    transcription's characters, character references included, as an HTML table's cells (`html_rows`) and cite.py's
    quotation search (`cite.norm` over the transcription's lines) read them."""
    out: set[int] = set()
    i = 0
    while i < len(lines):
        line = lines[i]
        pre = PRE_OPEN.match(line) is not None
        if not (pre or FENCE.match(line)) or (pre and PRE_CLOSE.search(line)):
            i += 1
            continue
        j = i + 1   # the display closes as `display_mask` and `segment` close it
        while j < len(lines) and not (PRE_CLOSE.search(lines[j]) or (FENCE.match(lines[j])
                                                                       and not PRE_OPEN.match(lines[j]))):
            j += 1
        inner = [k for k in range(i + 1, min(j, len(lines))) if lines[k].strip()]
        if inner and not any(WORD.search(html.unescape(lines[k])) for k in inner):
            out.update(inner)
        i = j + 1
    return out

#: The three kinds of table (design point 1): `entries` (each body row states a determination about the subject its
#: first cell names), `matrix` (both axes are categories, the cells take a few values), `data` (values a rule consumes).
TABLE_KINDS = ("entries", "matrix", "data")
#: The most distinct values a matrix's cells take ("Yes", "No", "X", blank ...).
MATRIX_VALUES = 6


@dataclasses.dataclass(frozen=True)
class Unit:
    """One unit of a clause's unnumbered text: a margin paragraph (`p<n>`), a numbered item of a prose clause (its printed
    number), a body row of an entries table or a matrix (`T<t>.<r>`) or a whole data table (`T<t>`)."""
    label: str
    shape: str                 # "paragraph", "item", "table-row" or "table"
    text: str
    line: int                  # the 1-based line its text starts on
    table: str = ""            # the table's number (printed, `citation.TABLE_NUMBER`, or its position when it prints none)
    table_kind: str = ""       # entries, matrix or data (a table unit's)
    #: Every 1-based line whose text the unit holds (its own lines, never a display or a held list among them): where a
    #: measure finds the unit a printed line is in (catalog_prose_holes). Not part of its identity.
    lines: tuple[int, ...] = dataclasses.field(default=(), compare=False)
    #: Keyed on its `exact_form` (`mark_exact`: another unit of its clause has its words and not its symbols or case).
    exact: bool = dataclasses.field(default=False, compare=False)
    #: A NOTE printed after a table (`segment`): the paragraph is no margin paragraph of a rule's text.
    after_table: bool = dataclasses.field(default=False, compare=False)

    @property
    def digest(self) -> str:
        return digest(self.text, self.exact)

    @property
    def ordinal(self) -> int:
        """The `ordinal` of the unit's row: its paragraph number, its item's printed number, its table row's position,
        0 for a whole table."""
        return int(re.sub(rf"^(?:p|T{citation.TABLE_NUMBER}\.?|L\d+\.)", "", self.label) or 0)

    @property
    def sublist(self) -> int:
        """The `sublist` of the unit's row: an item's list (`L<m>.<n>` is list m), 1 for every other unit."""
        return int(m[1]) if (m := re.match(r"L(\d+)\.", self.label)) else 1


def exact_form(text: str) -> str:
    """A unit's text with its symbols and its case, only typography gone: the escaping backslash and the
    underline markup dropped, a dash folded to `-`, spacing squashed. What `cite.norm` cannot say of a row of symbols
    (§2002:13.16.38.5 Table 12 row 4, `+ | | | | |`) or of two rows that differ by a symbol or a letter's case."""
    return re.sub(r"\s+", " ", cite._UNDERLINE.sub(" ", text.replace("\\", "")).translate(cite._DASHES)).strip()


def digest(text: str, exact: bool = False) -> str:
    """The key of a unit's text: the digest of its `cite.norm` form, so typography and spacing never move it and any
    change of words does (design point 3). A unit whose text holds no word (`norm` is empty) is keyed on its
    `exact_form` as is a unit flagged `exact` (`mark_exact`): the digest of the empty string said nothing about the
    text."""
    form = norm(text.replace("\\", ""))
    if exact or not form:
        return hashlib.sha1(exact_form(text).encode("utf-8")).hexdigest()[:12]
    return hashlib.sha1(form.encode("utf-8")).hexdigest()[:12]


def mark_exact(units: list[Unit]) -> list[Unit]:
    """The units of one clause with `exact` set on each whose `cite.norm` digest another unit of the clause shares with a
    DIFFERENT text: two table rows that differ by a symbol (§2002:8.7.1's `+` and `-` rows, whose words
    are the same) or a letter's case (§2002:6.1.1's `D` and `d` indicators) took one key, told apart by their order alone.
    A unit with no such partner keeps its `norm` digest, as does a text repeated verbatim (its order tells its copies
    apart), so no other stored key moves."""
    forms: dict[str, set[str]] = {}
    for u in units:
        forms.setdefault(digest(u.text), set()).add(exact_form(u.text))
    return [dataclasses.replace(u, exact=True) if len(forms[digest(u.text)]) > 1 else u for u in units]


def keyed(units: list[Unit]) -> list[tuple[Unit, int]]:
    """Each unit with its ORDER among the clause's units of equal digest (0 for the first): the third part of its key."""
    seen: Counter[str] = Counter()
    out = []
    for u in units:
        out.append((u, seen[u.digest]))
        seen[u.digest] += 1
    return out


def ends_sentence(text: str) -> bool:
    return bool(SENTENCE_END.search(text))


def caption_number(line: str) -> str | None:
    """THE ONE READING OF A TABLE CAPTION: the number of the table `line` captions ("**Table 12 -
    Procedural statements**", "Table 2: Error Key Values", an annex's "Table A.1 — Communication status key conditions":
    `citation.TABLE_NUMBER`, so "12" or "A.1"), or None. A caption is a short title, never a sentence: the
    prose that names a table ("Table 2 shown below points to the appropriate presentation rules ...") is no caption, so
    a citation's `Table <n>` is held to the caption the page prints (cite.py#_resolve_table), as the segmentation is.
    A 1985 caption inside a level-2 box ("║Table 1: Combinations of Conditions, ...║") is a caption too: the box marks
    the level, not the text."""
    s = line.strip().strip("║").strip()
    c = CAPTION.match(s)
    if c is None or len(s.split()) > 16 or ends_sentence(s.rstrip("*")):
        return None
    return c.group("t")


def figure_caption(line: str) -> bool:
    """Is `line` a figure's caption (`FIGURE_CAPTION`)? No unit holds it, as no unit holds a table's caption."""
    return FIGURE_CAPTION.match(line.strip().strip("║").strip()) is not None


#: The mark a caption carries on each later part of a table printed across pages ("Table 1: Table of Functions
#: (Continued)", 1985 Annex A; "Table 22 — Table of functions (Continued)", 2002 and 2014).
CONTINUED = re.compile(r"\(continued\)[*\s]*$", re.I)


def continued_caption(line: str) -> bool:
    """Does caption `line` (`caption_number` reads one) caption a later part of a table printed before it? A table
    continued across pages repeats its caption with "(Continued)" on each part, and every part is the one table
    (cite.py#_resolve_table)."""
    return caption_number(line) is not None and CONTINUED.search(line.strip().strip("║").strip()) is not None


def open_at_end(text: str) -> bool:
    """Does `text` stop where no paragraph can, inside a parenthesis it opened and did not close? The 1985 text breaks a
    sentence there across a page ("... (see page VI-127," / page 247: "The SET Statement). The implementor defines
    ...").
    A trailing comma alone is no such stop: Annex B.3's data lines of 2023 end in one at every wrap."""
    return text.count("(") > text.count(")")


def continues(prev: str, line: str) -> bool:
    """Does a candidate opening with `line` continue a unit whose text is `prev` (design point 1)? It does when `prev`
    ends no sentence and leads no list, and the candidate opens in lowercase (`CONTINUES`), or `prev` stops where no
    paragraph can (`open_at_end`), whatever the candidate opens with."""
    return (not ends_sentence(prev) and not LEADS.search(prev)
            and (bool(CONTINUES.match(line.strip())) or open_at_end(prev)))


def cut_paragraph(body: list[str]) -> bool:
    """Is a paragraph whose lines are `body`, printed last on its page, cut by the page break? It is
    when its own running text stops there: it ends no sentence, leads no list and its last line is no list item (a dash
    list ends without a stop, §2002:7.1's "— constant entries specifying a FROM phrase" before page 52). The candidate on
    the next page continues it, whatever it opens with (§2002:8.8.4.2.3's "The order of precedence of logical operators
    is 'NOT', 'AND'," / page 158 "'OR'. ...")."""
    text = " ".join(body)
    return (not ends_sentence(text) and not LEADS.search(text)
            and not (DASH_ITEM.match(body[-1]) or LETTERED_ITEM.match(body[-1])))


def _cells(line: str) -> list[str]:
    return [c.strip() for c in line.strip().strip("|").split("|")]


def _continues(whole: list[tuple[int, str]], part: list[tuple[int, str]]) -> bool:
    """Does table `part`, printed on the page after table `whole` with nothing but blank lines between and no caption
    of its own, continue it? It does under the same header, or under none: the transcription writes a page's part
    whose header the page does not print again under an empty header row of as many cells."""
    head = _rows(part)[0][1] if _rows(part) else ""
    cells = _cells(head)
    return _header(part) == _header(whole) or (not any(cells) and len(cells) == len(_cells(_rows(whole)[0][1])))


def _carry_on(whole: list[tuple[int, str]], part: list[tuple[int, str]], cut: dict[int, list[int]]) -> None:
    """Append the body rows of `part` to the table `whole` it continues (`_continues`). A first row whose first cell is
    empty, where every row of `whole` names its subject in that cell, is the last row of `whole` cut by the page break
    (§2002:C.2.1's Greek row): its cells join that row's, and `cut` records the line it is printed on."""
    rows = _rows(part)[1:]
    body = _rows(whole)[1:]
    if rows and body and not _cells(rows[0][1])[0] and all(_cells(ln)[0] for _, ln in body):
        (no, last), (more, cont) = body[-1], rows[0]
        joined = [f"{a} {b}".strip() for a, b in itertools.zip_longest(_cells(last), _cells(cont), fillvalue="")]
        whole[whole.index(body[-1])] = (no, "| " + " | ".join(joined) + " |")
        cut.setdefault(no, []).append(more)
        rows = rows[1:]
    whole.extend(rows)


def table_kind(header: list[str], body: list[list[str]]) -> str:
    """The kind a table's SHAPE proposes (its disposition confirms it): a MATRIX when both axes are categories (its
    first header cell is an empty corner, or half its column heads are also row names) and its cells beyond the first
    column take at most `MATRIX_VALUES` distinct values; ENTRIES when its first column's cells are distinct names;
    otherwise DATA."""
    if not body:
        return "data"
    values = {c for row in body for c in row[1:]}
    first = [row[0] for row in body if row]
    columns = [h.strip("* ") for h in header[1:]]
    shared = sum(c in {f.strip("* ") for f in first} for c in columns) * 2 >= len(columns)
    if len(header) > 2 and (not header[0].strip("* ") or shared) and len(values) <= MATRIX_VALUES:
        return "matrix"
    if all(first) and len(set(first)) == len(first) and len(header) > 1:
        return "entries"
    return "data"


def html_rows(block: list[tuple[int, str]]) -> list[tuple[int, str]]:
    """An HTML table's rows as `|` table lines, each on the line its `<tr>` opens: the one table reading of both markups.
   Its first row is its header, as a `|` table's is; a cell's inner markup is kept, as a `|` cell's."""
    text, starts, at = "", [], 0
    for no, line in block:
        starts.append((at, no))
        text += line + "\n"
        at = len(text)
    out = []
    for m in HTML_ROW.finditer(text):
        no = max(n for off, n in starts if off <= m.start())
        cells = [re.sub(r"\s+", " ", c["cell"]).strip() for c in HTML_CELL.finditer(m["row"])]
        out.append((no, "| " + " | ".join(cells) + " |"))
    return out


def segment(lines: list[tuple[int, str]], held: re.Pattern[str] | None = None,
            page: Callable[[int], int] | None = None) -> list[Unit]:
    """The units of a clause's unnumbered text. `lines` is (line number, text) of the clause's body, its page furniture
    already removed by the edition's reader (a removed line is simply absent). `held`: the item marker of the numbered
    lists that are no unit, or None when every numbered item at the margin is a unit of its own (a prose clause's,
    design point 1). A list is held PER LIST, by its marker, never per clause: a content-keyed block
    disposition holds the list its scan measured (the edition's rule ordinal), and another list of the clause, printed
    in another marker, is units; a rule's own text holds every list (`after_rule`, `NUMBERED_ITEM`). `page(line)`: the
    PDF page a line is printed on, where the edition's text keeps its pages: a table part or a
    paragraph a page break cuts is read on across it (module docstring); None reads no page break."""
    paras: list[list] = []         # [kind, first line, [text lines], number or table data, [line numbers]]
    lead: int | None = None        # the paragraph that leads the open numbered list
    in_item = False                # inside a numbered item (its lettered items and indented lines are its text)
    is_held = False                # inside a numbered item that is no unit (its marker is `held`)
    number = 0                     # the printed number of the last numbered item
    lists = 0                      # the clause's numbered lists so far (an item of the m-th is `L<m>.<n>`, m > 1)
    fresh = True
    table: list[tuple[int, str]] = []
    html_lines: list[tuple[int, str]] | None = None   # the lines of an open HTML table
    caption: tuple[str, int] | None = None   # (table number, line) of the caption naming the next table
    tables = 0
    uncaptioned: list | None = None  # the table just closed with no caption above it: a caption right below names it
    below = False                  # caption was printed below the table before it
    verbatim = False               # inside a <pre> or a fence: no text
    adjacent: list | None = None   # the table just closed, nothing but blank lines after it: a part may continue it
    cut: dict[int, list[int]] = {}  # a row a page break cut: its first line => the lines it is printed on after it
    data = data_display([ln for _, ln in lines])

    def broken(a: int, b: int) -> bool:
        """Is a page break between lines `a` and `b`?"""
        return page is not None and page(a) != page(b)

    def close_table() -> None:
        nonlocal table, caption, tables, uncaptioned, below, adjacent
        if table:
            if caption is None and adjacent is not None and broken(adjacent[2][-1][0], table[0][0]) \
                    and _continues(adjacent[2], table):
                # A part printed on the next page with no caption, under the same header or none: the table printed
                # on (module docstring; §2002:6.1.1, 8.9, 8.10, C.2.1).
                _carry_on(adjacent[2], table, cut)
                table, below = [], False
                return
            t = caption[0] if caption else str(tables + 1)
            whole = next((p for p in paras if p[0] == "table" and p[3] == t), None)
            if below and whole is not None and _header(whole[2]) != _header(table):
                # The caption below the table before named THAT table; this one, under another header, is not its
                # part printed on, and is numbered by its position.
                t, whole = str(tables + 1), None
            # A part with the number and header of a table already read is that table printed on: its rows follow.
            if whole is not None and _header(whole[2]) == _header(table):
                whole[2].extend(_rows(table)[1:])
                uncaptioned = None
                adjacent = whole
            else:
                tables += 1
                paras.append(["table", table[0][0], table, t, [no for no, _ in table]])
                uncaptioned = None if caption else paras[-1]
                adjacent = paras[-1]
            table, caption, below = [], None, False

    for i, (no, line) in enumerate(lines):
        if as_text := i in data:
            # A data display's line is text, read as an indented line of the unit it is printed in (`data_display`).
            line = "   " + line.strip()
        s = line.strip()
        if html_lines is not None:
            html_lines.append((no, line))
            if HTML_TABLE_CLOSE.search(line):
                table, html_lines = html_rows(html_lines), None
                close_table()
            continue
        if HTML_TABLE_OPEN.match(line):
            close_table()
            html_lines = [(no, line)]
            if HTML_TABLE_CLOSE.search(line):
                table, html_lines = html_rows(html_lines), None
                close_table()
            fresh = True
            continue
        if verbatim and not as_text:
            if PRE_CLOSE.search(line) or (FENCE.match(line) and not PRE_OPEN.match(line)):
                verbatim = False
            fresh = True
            continue
        if PRE_OPEN.match(line):
            verbatim = not PRE_CLOSE.search(line)
            fresh, adjacent = True, None
            continue
        if FENCE.match(line):
            verbatim = True
            fresh, adjacent = True, None
            continue
        if TABLE_LINE.match(line):
            table.append((no, line))
            fresh = True
            continue
        close_table()
        if not s or MARKUP.match(line):
            fresh = True
            continue
        adjacent = None
        if figure_caption(line):
            fresh = True
            continue
        if (t := caption_number(line)) is not None:
            # A caption printed right below a table that had none above names it (the 1985 text captions its tables
            # below them: "Table 2: Page Heading Group Presentation Rules Table"), unless another table
            # of the clause has that number; it is still the caption of a part printed after it (a table continued
            # across pages, its caption below each part: §1989:A.2.4).
            if uncaptioned is not None and paras and paras[-1] is uncaptioned \
                    and not any(p[0] == "table" and p[3] == t for p in paras if p is not uncaptioned):
                uncaptioned[3] = t
                below = True
            else:
                below = False
            uncaptioned = None
            caption = (t, no)
            fresh = True
            continue
        uncaptioned = None
        n = NUMBERED_ITEM.match(line)
        at = int(n.group("p") or n.group("n")) if n else 0
        if n and (fresh or (in_item and at == number + 1)):
            # An item starts at its own marker: after a blank line, or on the next line when its number is the open
            # list's next (the 1985 PDF prints a list one item per line, page 152).
            if not lists or at != number + 1:
                lists += 1
            in_item, fresh, number = True, False, at
            if paras and paras[-1][0] == "paragraph" and lead is None and LEADS.search(" ".join(paras[-1][2])):
                lead = len(paras) - 1
            is_held = held is not None and held.match(line) is not None
            if not is_held:
                paras.append(["item", no, [s], str(at) if lists == 1 else f"L{lists}.{at}", [no]])
            continue
        if fresh:
            prev = paras[-1] if paras else None
            joins_list = DASH_ITEM.match(line) or LETTERED_ITEM.match(line) or line.startswith((" ", "\t"))
            if in_item and joins_list:
                if not is_held:
                    prev[2].append(s)
                    prev[4].append(no)
                fresh = False
                continue
            if in_item and not is_held and continues(" ".join(prev[2]), s):
                # The list's closing tail belongs to the unit that leads the list, never to its last item (design
                # point 1, §2023:14.7.5); an item with no lead keeps its own continuation.
                owner = paras[lead if lead is not None else -1]
                owner[2].append(s)
                owner[4].append(no)
                fresh = False
                continue
            if is_held and joins_list:
                fresh = False
                continue
            in_item, is_held = False, False
            if prev and prev[0] == "paragraph" and (
                    INFORMATIVE.match(line) or joins_list or continues(" ".join(prev[2]), s)
                    or (broken(prev[4][-1], no) and cut_paragraph(prev[2]))):
                prev[2].append(s)
                prev[4].append(no)
                fresh = False
                continue
            if INFORMATIVE.match(line) and prev and prev[0] != "table":
                prev[2].append(s)
                prev[4].append(no)
                fresh = False
                continue
            # A NOTE after a table is no text of the table (a row takes none): it is a paragraph of its own, so some
            # unit holds it. Its label is numbered after every other paragraph's, so that no
            # paragraph's label, which keys its row id, shifts.
            lead = None
            paras.append(["paragraph", no, [s], AFTER_TABLE if INFORMATIVE.match(line) and prev else None, [no]])
            fresh = False
            continue
        if is_held:
            continue
        if paras and paras[-1][0] != "table":
            paras[-1][2].append(s)
            paras[-1][4].append(no)
    close_table()

    units: list[Unit] = []
    p = sum(kind == "paragraph" and extra is None for kind, _, _, extra, _ in paras)
    q = 0
    for kind, no, body, extra, nos in paras:
        if kind == "paragraph":
            if extra == AFTER_TABLE:
                p += 1
                label = f"p{p}"
            else:
                q += 1
                label = f"p{q}"
            units.append(Unit(label, "paragraph", _text(body), no, lines=tuple(nos), after_table=extra == AFTER_TABLE))
        elif kind == "item":
            units.append(Unit(extra, "item", _text(body), no, lines=tuple(nos)))
        else:
            units += table_units(extra, body, cut)
    if twice := sorted(lab for lab, k in Counter(u.label for u in units).items() if k > 1):
        # Two units of one label would mint one row id twice: an unresolvable segmentation fails.
        raise ValueError(f"units of one clause share the labels {', '.join(twice)} (text from line {lines[0][0]}): "
                         "two tables of one number with different headers, or a list the segmentation cannot number")
    return mark_exact(units)


def after_rule(lines: list[tuple[int, str]]) -> list[Unit]:
    """THE CANDIDATE MARGIN PARAGRAPHS a numbered rule's text holds (design point 4). `lines` is the
    rule's text as `segment` takes it, its first line the rule's opening with its ordinal removed. The rule's own
    paragraph is the first that `segment` returns, its lettered and dash items, indented lines, NOTEs and continuations
    included by the segmentation's own rules; every LATER paragraph is a candidate (its label is provisional), whose
    printed level, measured on the PDF (`measure_margin_levels.py`), says whether it continues the rule (a level below
    the margin) or is a margin paragraph of the clause (level 0, a unit). A table or a numbered item in a rule's text
    stays the rule's: every list is held (`NUMBERED_ITEM`), and so is a NOTE printed after a table (informative, never a
    margin paragraph)."""
    return [u for u in segment(lines, held=NUMBERED_ITEM) if u.shape == "paragraph" and not u.after_table][1:]


@dataclasses.dataclass(frozen=True)
class BlockParagraph:
    """A paragraph of a rule block that is no numbered rule, in every edition's reader: a LEAD-IN,
    before the block's first rule (`follows` empty), or a paragraph after a rule, inside the text the catalog gives that
    rule (`follows` names it: 1985's `(9)` or `L2.(3)`, an ISO edition's `SR9` or `GRL2.3`). `order` keys it among the
    clause's paragraphs after a rule whose digest is equal, as a unit is keyed (`keyed`); `page` is the PDF page its
    first line is on. The margin-level measurement (`measure_margin_levels.py`) records each paragraph after a rule by
    `key`, and calibrates on the lead-ins."""
    clause: str
    follows: str
    unit: Unit
    order: int
    page: int

    @property
    def key(self) -> tuple[str, str, int]:
        """The key the margin-level data records it under: its clause, its text's digest and its order."""
        return self.clause, self.unit.digest, self.order


def lead_paragraphs(clause: str, units: list[Unit], page) -> list[BlockParagraph]:
    """The LEAD-IN paragraphs of a rule block among `units` (its lead-in's units), keyed, each on the PDF page
    `page(line)` gives: the margin-level measurement's calibration (a lead-in prints at the block's margin)."""
    return [BlockParagraph(clause, "", u, order, page(u.line))
            for u, order in keyed([u for u in units if u.shape == "paragraph"])]


def paragraphs_after(clause: str, rules: list[tuple[str, list[tuple[int, str]]]], page) -> list[BlockParagraph]:
    """THE PARAGRAPHS AFTER A RULE of one clause, every edition's (design point 4): for each of its numbered rules,
    `(follows, the rule's lines as after_rule takes them)` in text order, every later paragraph its text holds
    (`after_rule`), keyed among the clause's paragraphs after a rule, each on the PDF page `page(line)` gives."""
    found = [(follows, u) for follows, rule in rules for u in after_rule(rule)]
    return [BlockParagraph(clause, follows, u, order, page(u.line))
            for (follows, _), (u, order) in zip(found, keyed([u for _, u in found]))]


def numbered_on(units: list[Unit], margin: list[Unit]) -> list[Unit]:
    """A clause's units with its MARGIN PARAGRAPHS after a rule (the level-0 paragraphs of `paragraphs_after`) appended,
    each a unit `p<n>` numbered on after the clause's own paragraphs (decision PB5448 point 2: `n` counts every margin
    paragraph of the clause), whatever the edition."""
    p = sum(u.shape == "paragraph" for u in units)
    return units + [dataclasses.replace(u, label=f"p{p + i}") for i, u in enumerate(margin, start=1)]


def _text(body: list[str]) -> str:
    return re.sub(r"\s+", " ", " ".join(body)).strip()


def _rows(table: list[tuple[int, str]]) -> list[tuple[int, str]]:
    """A table's `|` lines but the rule line under its header: the header first, then the body rows."""
    return [(no, ln) for no, ln in table if not TABLE_RULE.match(ln)]


def _header(table: list[tuple[int, str]]) -> list[str]:
    """A table's header cells (normalized, so a page's reprint of the header compares equal)."""
    rows = _rows(table)
    return [norm(c) for c in _cells(rows[0][1])] if rows else []


def second_header(header: list[str], row: list[str]) -> bool:
    """Is `row`, a table's first body row, the second row of its header? A head spanning columns over
    heads printed below it leaves the cells after it empty in the transcription's one header row, and the column a
    head spans down both rows ("Given the following element:", §2002:8.8.4.2.3 Table 6) leaves the second row's first
    cell empty: a header whose first cell is printed and a later one empty, over a row whose first cell is empty."""
    return bool(header and header[0] and "" in header[1:] and row and not row[0] and any(row[1:]))


def note_row(cells: list[str]) -> bool:
    """Is a table row a NOTE printed across the table's width (its first cell a NOTE, the rest empty: §2002:8.8.4.2.3
    Table 6's)? It is no row of an entries table or a matrix: informative, as a NOTE after a table is no text of it
    (`segment`). A footnote or a key printed so is text, and stays a row (a table's footnote may state a requirement:
    §2002:15.5 Table 22's "A function that has only alphabetic arguments is type alphanumeric.")."""
    return len(cells) > 1 and INFORMATIVE.match(cells[0]) is not None and not any(cells[1:])


def table_units(t: str, rows: list[tuple[int, str]], cut: dict[int, list[int]] | None = None) -> list[Unit]:
    """The units of table `t` (its `|` lines): one per body row of an entries table or a matrix, one for a data table.
    The header is the first row (and the second, `second_header`), and the rule line under it is no row; a NOTE across
    the table's width is no row (`note_row`). `cut`: a row a page break cut, by its first line, the lines it is
    printed on after it (`segment`)."""
    cut = cut or {}
    body_lines = _rows(rows)
    if not body_lines:
        return []
    header, body = _cells(body_lines[0][1]), body_lines[1:]
    if body and second_header(header, _cells(body[0][1])):
        header = [f"{a} {b}".strip() for a, b in itertools.zip_longest(header, _cells(body[0][1]), fillvalue="")]
        body = body[1:]
    body = [(no, ln) for no, ln in body if not note_row(_cells(ln))]
    kind = table_kind(header, [_cells(ln) for _, ln in body])
    if kind == "data" or not body:
        text = " ".join(" ".join(_cells(ln)) for _, ln in body_lines)
        lines = tuple(sorted({n for no, _ in body_lines for n in (no, *cut.get(no, ()))}))
        return [Unit(f"T{t}", "table", _text([text]), body_lines[0][0], t, kind, lines)]
    return [Unit(f"T{t}.{r}", "table-row", _text([" | ".join(_cells(ln))]), no, t, kind, (no, *cut.get(no, ())))
            for r, (no, ln) in enumerate(body, start=1)]


def tables_named(text: str) -> set[str]:
    """The printed table numbers a row's text names ("Table 16", "table 16 ... specifies", "Table A.1"), each as
    `citation.TABLE_NUMBER` reads it."""
    return set(re.findall(rf"\btables?\s+({citation.TABLE_NUMBER})\b", text, re.I))


# ── THE DISPOSITIONS (decision PB5448 point 3): the content-keyed manifest's `paragraph-blocks` ─────────────────────
#
# Keyed by clause (as the manifest's `blocks` are), each clause holding its units: `{"unit": "p3", "digest": "…",
# "order": 0, "disposition": "pending"}`. `unit` is the unit's label when it was entered; the KEY is (digest, order), so a
# repair that renumbers paragraphs is seen as a move, and a repair of a unit's words as an undisposed unit beside an
# orphaned disposition, never as the old disposition carried to new text.

#: A disposition that makes the unit a ROW of its kind (§2023:5.3.1: syntax and general rules, argument and returned-value
#: rules in an intrinsic function's clause; DOC for an implementor-documentation item, as A.1's rows are).
ROW_KINDS = ("SR", "GR", "AR", "RV", "DOC")
PENDING, RESTATES, NOT_A_RULE = "pending", "restates", "not-a-rule"
#: The closed vocabulary of `not-a-rule`, each with a mechanical test (decision PB5448 point 3). `informative` (kb/Work
#: PB6840) is a NOTE or EXAMPLE that is a unit of its own (a NOTE printed after a table).
NOT_A_RULE_CLASSES = ("lead-in", "cross-reference", "data", "informative")
#: The one verbal form an `informative` unit is NOT guarded on (kb/Work PB6840): in a NOTE or EXAMPLE "may" says what can
#: happen ("the actual color ... may be affected by"), never a permission, since ISO/IEC Directives Part 2 keeps
#: requirements and permissions out of notes and examples. Every other verbal form ("shall", "is required", "is
#: undefined", ...) still refuses one: a NOTE that states a requirement is a rule the reader must row.
INFORMATIVE_UNGUARDED = r"\bmay\b"
DISPOSITIONS = ROW_KINDS + (PENDING, RESTATES, NOT_A_RULE)


#: THE BLOCK DISPOSITION that decides a content-keyed clause UNIT BY UNIT: neither `rules` (its
#: numbered list admitted whole) nor `not-rules` (its list kept out whole), but its whole text, every list included,
#: segmented into units wherever the clause lies, each disposed in `paragraph-blocks` like any other. It is the block a
#: refuter overturned whose rule sentences are no item of its list (§1985:III.2's glossary) or whose list holds both
#: restatements and rules (§1985:B.2.1 item 9).
UNITS = "units"


def entries_of(blocks: dict[str, dict]) -> dict[str, list[dict]]:
    """The disposition entries of a `paragraph-blocks` map, by clause (a `_comment` key documents the map)."""
    return {clause: info.get("units", []) for clause, info in blocks.items() if not clause.startswith("_")}


def decided(blocks: dict[str, dict]) -> dict[str, dict[tuple[str, int], dict]]:
    """The disposition entries of a `paragraph-blocks` map by clause and key (digest, order)."""
    return {clause: {(e.get("digest"), e.get("order", 0)): e for e in es} for clause, es in entries_of(blocks).items()}


def carved_lines(units: dict[str, list[Unit]], margin: list[BlockParagraph], blocks: dict[str, dict],
                 span) -> frozenset[int]:
    """THE CARVE, every edition's (decision PB5448 point 4): the
    1-based lines of every DECIDED margin paragraph, a unit of `units` that `margin` (the paragraphs after a rule printed
    at the block's margin) holds and whose disposition in `blocks` (a `paragraph-blocks` map) is not pending. Those lines
    leave the text of the rule they follow, so the paragraph's words are counted once: in its own row, or nowhere when it
    is `restates` or `not-a-rule`. A pending one stays in its rule's text. `span(clause, unit)` gives the lines a unit's
    text lies on, as the edition's reader knows them (1985's `_spans`, which reads past its box sides; an ISO unit's own
    `lines`)."""
    entries = decided(blocks)
    glued = {(p.clause, p.unit.line) for p in margin}
    out: set[int] = set()
    for clause, us in units.items():
        for u, order in keyed(us):
            e = entries.get(clause, {}).get((u.digest, order))
            if (clause, u.line) in glued and e is not None and e.get("disposition") != PENDING:
                out.update(span(clause, u))
    return frozenset(out)


#: The outcome a refuter record must carry for a disposition to stand (the refuter tried to state
#: the obligation the unit imposes that the named rules, or nothing, do not, and failed).
UPHELD = "UPHELD"
#: The closed pointer grammar of a `cross-reference` unit: every sentence is "See <target>." or "<subject> is/are
#: specified/described/defined in <target>." (decision PB5448 point 3). A target is an ISO locator with an optional title
#: ("8.4.6, Scope of names"), or, as the 1985 text points, one or more printed pages each with the title of what it
#: names ("page VI-11, The OBJECT-COMPUTER Paragraph, and page VI-13, The SPECIAL-NAMES Paragraph").
#: The 1985 text's own phrasings of a page target are part of the grammar (every one read in the 1985
#: units its refuters upheld as pure pointers): a paragraph named before its page ("See paragraph 4.4.2, Explicit and
#: Implicit Transfers of Control, page IV-25."), a part named by where it begins ("defined in the glossary beginning on
#: page III-1"), a footnote's marker before "See" and its purpose after the target ("\* See page XIII-25, LINE NUMBER
#: Clause Notation, for a description of the abbreviations used in column 1."), the verb "located" ("Information
#: concerning the File Section is located on page VII-21.": a page with no title is named by the sentence's subject),
#: and a sentence that says the subject is "explained elsewhere in these specifications", whose target another
#: sentence of the unit gives. Page 585 prints a stray second stop after "page VII-6." (rendered), which the
#: transcription keeps: a doubled stop ends such a sentence.
FOLIO = r"(?:[IVX]+|[A-F])-\d+"
_PAGE_TARGET = rf"(?:paragraph [\d.]+, [^.;()]+?, |the [\w -]+? beginning on )?page {FOLIO}(?:, [^.;()]+?)?"
_TARGETS = rf"(?:{_PAGE_TARGET}(?:(?:,? and |; ){_PAGE_TARGET})*|[A-Z0-9][\w.]*(?:,[^.]*?)?)"
POINTER = re.compile(rf"^(?:(?:\\?\*\s*)?\(?[Ss]ee (?P<see>{_TARGETS})(?:, for [^.()]+)?\)?\.\)?"
                     rf"|(?:Information concerning )?(?P<subject>[^.]*?) (?:is|are) "
                     rf"(?:specified|described|defined|located) (?:in|on) (?P<in>{_TARGETS})\.\.?"
                     rf"|[^.]*? (?:is|are) (?:specified|described|defined|explained) elsewhere in these specifications\.)$")
#: One page target of a pointer: its folio and the title it gives (or the paragraph or part it names before the page).
PAGE_TARGET = re.compile(rf"(?:paragraph [\d.]+, (?P<before>[^.;()]+?), |the (?P<part>[\w -]+?) beginning on )?"
                         rf"page (?P<folio>{FOLIO})(?:, (?P<title>[^.;()]+?))?"
                         rf"(?=(?:,? and |; )(?:paragraph |the |page )|$)")
#: Where one sentence of a unit ends and the next begins.
SENTENCE_BREAK = re.compile(r"(?<=[.?!])[)\]\"'’”]*\s+(?=[A-Z(])")
#: How many normalized words of a sentence's opening the SHAPE guard compares (decision PB5448 point 3).
SHAPE_WORDS = 5
#: How many words a label-shaped lead-in may hold (a label with no sentence stop: "The following are reserved words").
LABEL_WORDS = 10


def sentences(text: str) -> list[str]:
    """The sentences of a unit's text, NOTEs included (a NOTE is informative, but the guards read the whole unit)."""
    return [s.strip() for s in SENTENCE_BREAK.split(text) if s.strip()]


def openings(texts) -> set[str]:
    """THE SHAPE GUARD's set: the first `SHAPE_WORDS` normalized words of every sentence of every text in `texts` (every
    row's text, numbered and paragraph rows alike), derived at every audit so a row minted today guards tomorrow."""
    return {" ".join(norm(s).split()[:SHAPE_WORDS]) for t in texts for s in sentences(t)
            if len(norm(s).split()) >= SHAPE_WORDS}


@dataclasses.dataclass
class Context:
    """What the audit reads besides the units and their entries, each from the edition it audits (decision PB5448 point
    3): the catalog's row ids (a `restates` names existing rules); the shape set (`openings` of every row's text); the
    edition's verbal forms (`verbal_forms`); whether a catalog row's text names a unit's clause or table (a `data` unit is
    a row's input only when one does); whether a cross-reference's target resolves (a locator; a printed page only when
    it prints the title the pointer gives); and the refuter records a file holds (`records(path)`, JSON
    lines, None when the tree has no such file)."""
    row_ids: set[str]
    shapes: set[str]
    verbal: list[re.Pattern[str]]
    named: object        # (clause, Unit) -> bool
    resolves: object     # (locator, title) -> bool
    records: object      # (path) -> list[dict] | None
    #: What a `same-as` entry is checked against: `source(edition)` reads the other edition (`Source`), and `words` gives
    #: the digest of each of this edition's rows' text.
    source: object = None    # (edition) -> Source | None
    words: dict[str, str] = dataclasses.field(default_factory=dict)
    #: Each row's clause, and why a clause of another edition is not this edition's clause (`clause_identity.refusal`):
    #: `clause_refusal(clause, edition, theirs)`.
    sections: dict[str, str] = dataclasses.field(default_factory=dict)
    clause_refusal: object = None
    #: Does the manifest say its reading-decided `restates` and `not-a-rule` entries still await their refuter
    #: (`extract_rule_catalog.AWAITING_REFUTER`)? Then one without a record stands on the reader's stated `why`.
    awaiting: bool = False


#: The edition's verbal forms, as data beside the manifests (decision PB5448 point 3): a `not-a-rule` unit holding one
#: is refused.
VERBAL_FORMS = REPO / "scripts" / "spec" / "data" / "verbal-forms.json"


def verbal_forms(edition: int) -> list[re.Pattern[str]]:
    """The verbal forms of `edition` (`VERBAL_FORMS`): its own list and the list every edition shares."""
    data = json.loads(VERBAL_FORMS.read_text(encoding="utf-8"))
    return [re.compile(p, re.I) for p in data["every edition"] + data.get(str(edition), [])]


def pointer_targets(sentence: str) -> list[tuple[str, str]] | None:
    """The targets of a sentence of the pointer grammar (`POINTER`), each (locator, title) in order, or None when the
    sentence is no pointer. A page target's locator is the page's citable locator (`p.VI-13`, `§1985:p.VI-13`); its
    title is the one it gives, the paragraph or part it names before the page, or else the sentence's subject ("the File
    Section is located on page VII-21"); "" when it names none. A sentence that points "elsewhere in these
    specifications" has no target of its own ([])."""
    m = POINTER.match(sentence.strip())
    if m is None:
        return None
    target = m["see"] or m["in"]
    if target is None:
        return []
    if PAGE_TARGET.match(target):
        subject = re.sub(r"^the ", "", (m["subject"] or "").strip(), flags=re.I)
        return [(f"p.{t['folio']}", (t["title"] or t["before"] or t["part"] or subject).strip())
                for t in PAGE_TARGET.finditer(target)]
    locator, _, title = target.partition(",")
    return [(locator.rstrip("."), title.strip())]


#: THE FIELD OF A DISPOSITION DECIDED BY IDENTITY: `{"edition", "clause", "digest", "order"}`, the unit of another
#: edition whose words are this unit's and whose disposition this entry takes (`same_as_refusal`). An entry without it
#: was decided by reading; one so decided that awaits its refuter carries the reader's reason as `why`.
SAME_AS = "same-as"


@dataclasses.dataclass(frozen=True)
class Source:
    """An edition a `same-as` entry may name (`extract_rule_catalog.source_of`): its decided unit entries by clause and
    key, its content-keyed blocks, and the words of each of its catalog rows (id => digest of its text) and its clause."""
    entries: dict[str, dict[tuple[str, int], dict]]
    blocks: dict[str, dict]
    words: dict[str, str]
    sections: dict[str, str]


def same_as_refusal(e: dict, clause: str, ctx: Context) -> str | None:
    """Why the entry `e` of `clause` does not stand on the unit its `same-as` names, or None. IDENTITY IS MECHANICAL, never a
    judgment: the named unit has the words of this one (the same digest) in the same clause (`Context.clause_refusal`) and
    is disposed the same way in its own edition; a `restates` names rules whose words and clauses are those of the rules the
    other edition's entry names; and a `restates` or
    `not-a-rule` stands on that edition's own UPHELD refuter record, which judged the same words."""
    s = e[SAME_AS]
    if (src := ctx.source(s["edition"]) if ctx.source else None) is None:
        return f"its {SAME_AS} names {s.get('edition')}, whose dispositions cannot be read"
    if s.get("digest") != e.get("digest"):
        return f"its {SAME_AS} names a unit of other words (digest {s.get('digest')})"
    named = src.entries.get(s["clause"], {}).get((s["digest"], s.get("order", 0)))
    where = f"§{s['edition']}:{s['clause']}"
    if named is None or named.get("disposition") == PENDING:
        return f"its {SAME_AS} names no decided unit of {where}"
    if why := ctx.clause_refusal(clause, s["edition"], s["clause"]):
        return why
    if (named["disposition"], named.get("class")) != (e.get("disposition"), e.get("class")):
        return f"{where} disposes the same words {named['disposition']} {named.get('class') or ''}".rstrip()
    if e["disposition"] == RESTATES:
        mine = {ctx.words.get(r) for r in e.get("rules") or ()}
        theirs = named.get("rules") or ()
        if mine != {src.words.get(r) for r in theirs} or None in mine:
            return f"the rules it names are not the words of the rules {where} restates: decide it by reading"
        for r in e["rules"]:
            whys = [ctx.clause_refusal(ctx.sections[r], s["edition"], src.sections[q])
                    for q in theirs if src.words[q] == ctx.words[r]]
            if all(whys):
                return f"it names {r} for a rule {where} restates: {whys[0]}"
    if e["disposition"] in (RESTATES, NOT_A_RULE) and (why := record_refusal(named, None, s["clause"], ctx.records)):
        return f"{where}'s own disposition does not stand: {why}"
    return None


def awaits_refuter(e: dict) -> bool:
    """Is `e` a `restates` or `not-a-rule` decided by reading that no refuter has judged yet: neither a record of its
    own nor another edition's upheld one (`same-as`)? Allowed only in a manifest that says so (`Context.awaiting`), and
    counted wherever the edition's count is printed."""
    return e.get("disposition") in (RESTATES, NOT_A_RULE) and not e.get("refuted") and SAME_AS not in e


def awaiting(blocks: dict[str, dict]) -> int:
    """How many units of a `paragraph-blocks` map await their refuter (`awaits_refuter`)."""
    return sum(awaits_refuter(e) for es in entries_of(blocks).values() for e in es)


def class_refusal(cls: str, u: Unit, clause: str, ctx: Context) -> str | None:
    """Why unit `u` fails the mechanical test of the `not-a-rule` class `cls` (decision PB5448 point 3), or None."""
    words = norm(u.text).split()
    if cls == "lead-in":
        if LEADS.search(u.text) or (len(words) <= LABEL_WORDS and not ends_sentence(u.text)):
            return None
        return "a lead-in ends in a colon, or is a label of at most ten words with no sentence stop"
    if cls == "cross-reference":
        named = 0
        for s in sentences(u.text):
            if (targets := pointer_targets(s)) is None:
                return (f"the sentence {s[:60]!r} is no pointer (\"See <locator>.\", \"See page <folio>, <title>.\", "
                        "\"<subject> is specified in <locator>.\")")
            named += len(targets)
            for locator, title in targets:
                if not ctx.resolves(locator, title):
                    return f"its locator {locator}{f', {title},' if title else ''} resolves to no clause"
        return None if named else "it names no target (\"elsewhere in these specifications\" needs a sentence that does)"
    if cls == "data":
        if u.shape != "table" and any(ends_sentence(s) for s in sentences(u.text)):
            return "a data unit holds no sentence (list or table lines of values)"
        if not ctx.named(clause, u):
            return "no row's text names its clause or table: data no row consumes is a row itself (-T<t> or -C)"
        return None
    if cls == "informative":
        if not INFORMATIVE.match(u.text):
            return "an informative unit opens with NOTE or EXAMPLE (the standard's informative marker)"
        return None
    return f"class {cls!r} is not one of {', '.join(NOT_A_RULE_CLASSES)}"


def _bare_see(sentence: str) -> bool:
    """Is `sentence` a pointer of the "See <target>." form (no subject of its own)?"""
    return (m := POINTER.match(sentence.strip())) is not None and m["see"] is not None


def guard_refusal(u: Unit, ctx: Context, cls: str = "") -> str | None:
    """THE TWO GUARDS on a `not-a-rule` whose class test passed (a lead-in excepted, its words carried by its list): a
    verbal form of the edition, or a sentence opening like a row's (the SHAPE guard). An `informative` unit is not
    guarded on `INFORMATIVE_UNGUARDED` (kb/Work PB6840)."""
    verbal = [f for f in ctx.verbal if not (cls == "informative" and f.pattern == INFORMATIVE_UNGUARDED)]
    for s in sentences(u.text):
        if form := next((f for f in verbal if f.search(s)), None):
            return f"the sentence {s[:60]!r} holds the verbal form /{form.pattern}/"
        if " ".join(norm(s).split()[:SHAPE_WORDS]) in ctx.shapes and not _bare_see(s):
            # A bare "See <target>." states nothing, whatever row's text holds the same pointer; a "<subject> is
            # specified in <locator>." still can open as a row does (§2023:14.5.2's shape) and stays guarded.
            return f"the sentence {s[:60]!r} opens as a row's sentence does (the shape guard)"
    return None


def keyed_to(r: dict, clause: str, e: dict) -> bool:
    """Is refuter record `r` a record of the entry `e` of `clause`? By THE KEY (design point 3): its clause, its digest and
    its order (a record that states none read the first unit of its text, order 0), never by the unit's label, which a
    repair before it in the clause moves (§1985:XIII.3.10.7's p3 is p2 once its HTML table is a
    table unit, its words and its record unchanged). A block's record names its clause as its `unit`."""
    return (r.get("clause", r.get("unit")) == clause and r.get("digest") == e.get("digest")
            and r.get("order", 0) == e.get("order", 0))


#: A row id as a disposition spells it ("restates 1985-GR-VI.6.18.4-7,1985-GR-VI.6.18.5-p1").
ROW_ID = re.compile(r"\b(?:\d{4}-)?(?:SR|GR|AR|RV|DOC|FMT)-[\w.]+(?:-[\w.]+)?")


def spelled(text: str) -> tuple[str, str, frozenset[str]]:
    """A disposition as a record spells it ("GR", "restates <ids>", "not-a-rule lead-in", "not-a-rule/data", "repair"):
    its kind, its `not-a-rule` class ("" for any other kind) and the row ids it names."""
    t = str(text or "").strip()
    kind = re.split(r"[\s/]", t, maxsplit=1)[0] if t else ""
    rest = t[len(kind):].strip(" /")
    return kind, rest if kind == NOT_A_RULE else "", frozenset(ROW_ID.findall(rest))


def judged(r: dict) -> tuple[str, str, frozenset[str]]:
    """THE DISPOSITION A REFUTER RECORD JUDGED: its kind, class and rules, from the record's own `class` and `rules` (the
    import writes the reader record's beside an UPHELD record that spells only the kind) or else as its
    `disposition` spells them (`spelled`)."""
    kind, cls, rules = spelled(r.get("disposition", ""))
    return kind, r.get("class") or cls, frozenset(r.get("rules") or ()) or rules


def disposition_refusal(e: dict, r: dict) -> str | None:
    """Why the UPHELD refuter record `r` does not uphold the disposition entry `e` states, or None: an UPHELD record
    upholds one disposition, so an entry edited after its refutation (another kind, another `not-a-rule` class, another
    `restates` rule list) stands on no record until it is refuted again. A `restates` the import resolved through a chain
    (`restated_via`: a named unit that itself restates rules) keeps every id its record named but the replaced ones, and
    the replaced ones are the record's; the rules they brought in are the restated unit's own entry's, refuted there."""
    kind, cls, rules = judged(r)
    d = e.get("disposition")
    if kind != d:
        return f"its refuter record upheld {kind or 'no disposition'!r}, not {d}: refute the entry's disposition"
    if d == NOT_A_RULE and cls != e.get("class", ""):
        return f"its refuter record upheld class {cls or 'none'!r}, not {e.get('class', '')!r}: refute the new class"
    if d == RESTATES:
        named, via = set(e.get("rules") or ()), set(e.get("restated_via") or ())
        if not rules:
            return "its refuter record states no rule it upheld (`rules`)"
        held = via <= rules and rules - via <= named if via else rules == named
        if not held:
            return (f"its refuter record upheld restates {', '.join(sorted(rules))}, not {', '.join(sorted(named))}"
                    + (f" (via {', '.join(sorted(via))})" if via else "") + ": refute the edited rule list")
    return None


def record_refusal(e: dict, u: Unit | None, clause: str, records) -> str | None:
    """Why the refuter record a `restates` or `not-a-rule` entry `e` of `clause` names does not let it stand, or None: the
    entry names no record file, the file or the record of this unit (`keyed_to`) is missing, its outcome is not UPHELD,
    the digest it read is not the unit's, or the disposition it upheld is not the entry's (`disposition_refusal`; a
    `not-rules` block's entry states none). `records(path)` reads a record file (`Context.records`)."""
    path = e.get("refuted")
    if not path:
        return "it names no refuter record (`refuted`: the JSON-lines file of an independent refuter's pass)"
    recs = records(path)
    if recs is None:
        return f"its refuter record file {path} is not in the tree"
    mine = [r for r in recs if keyed_to(r, clause, e)]
    if not mine:
        return f"{path} holds no record of this unit at digest {e.get('digest')}"
    if mine[-1].get("outcome") != UPHELD:
        return f"its refuter record is {mine[-1].get('outcome')!r}, not {UPHELD}"
    if u is not None and mine[-1]["digest"] != u.digest:
        return "its refuter record read other text"
    if e.get("disposition") in (RESTATES, NOT_A_RULE):
        return disposition_refusal(e, mine[-1])
    return None


def audit(units: dict[str, list[Unit]], blocks: dict[str, dict], label, kinds, ctx: Context | None = None) -> list[str]:
    """THE DISPOSITIONS AUDIT of one edition: every refusal of `units` (the segmentation, by clause) against `blocks` (its
    manifest's `paragraph-blocks`). `label(clause)` prints a clause; `kinds(clause)` is the set of row kinds a unit of that
    clause may take; `ctx` is what the decided dispositions are checked against (`Context`; None refuses every
    `restates` and `not-a-rule`, which have nothing to be checked against). Refused (decision PB5448 points 3 and 4):
      - a unit with no entry; an entry no unit has (its text changed or left the clause); an entry whose unit's label
        moved; two entries for one unit;
      - a disposition outside the vocabulary; a row kind the clause does not take;
      - a `restates` that names no rule or a rule the catalog lacks; a `not-a-rule` whose class fails its test or, but for
        a lead-in, whose text holds a verbal form or opens like a row (the two guards);
      - either, without an UPHELD refuter record of its digest (`record_refusal`), its own or, for an entry decided by
        identity, the other edition's (`same_as_refusal`); in a manifest that awaits its refuter (`ctx.awaiting`) one
        decided by reading needs the reader's `why` instead;
      - any entry whose `same-as` does not name the same words disposed the same way."""
    out: list[str] = []
    entries = entries_of(blocks)
    for clause in sorted(units.keys() | entries.keys()):
        have = {(u.digest, order): u for u, order in keyed(units.get(clause, []))}
        seen: set[tuple[str, int]] = set()
        for e in entries.get(clause, []):
            key = (e.get("digest", ""), e.get("order", 0))
            where = f"{label(clause)} {e.get('unit', '?')}"
            d = e.get("disposition")
            if key in seen:
                out.append(f"{where}: two entries for one unit (digest {key[0]}, order {key[1]})")
            seen.add(key)
            if (u := have.get(key)) is None:
                out.append(f"{where}: an entry no unit has (digest {key[0]}): its text changed or left the clause; "
                           "decide the unit again")
            elif u.label != e.get("unit"):
                out.append(f"{where}: the unit moved to {u.label}; regenerate the catalog, which relabels the manifest "
                           "and writes the move batch of a decided row for record_verdicts.py (text_units.moves)")
            if d not in DISPOSITIONS:
                out.append(f"{where}: disposition {d!r} is not one of {', '.join(DISPOSITIONS)}")
            elif d in ROW_KINDS and d not in kinds(clause):
                out.append(f"{where}: kind {d} is not a kind of this clause ({', '.join(sorted(kinds(clause)))}; "
                           "§2023:5.3.1)")
            elif d in (RESTATES, NOT_A_RULE):
                if ctx is None:
                    out.append(f"{where}: {d} is checked against the catalog and its refuter record, and none was given")
                    continue
                if d == RESTATES:
                    named = e.get("rules") or []
                    if not named or (missing := [r for r in named if r not in ctx.row_ids]):
                        out.append(f"{where}: restates names " + (f"rules the catalog lacks: {', '.join(missing)}"
                                                                  if named else "no rule"))
                elif u is not None:
                    cls = e.get("class", "")
                    why = class_refusal(cls, u, clause, ctx) or (guard_refusal(u, ctx, cls) if cls != "lead-in" else None)
                    if why:
                        out.append(f"{where}: not-a-rule ({cls}) refused: {why}")
                if awaits_refuter(e) and ctx.awaiting:
                    if not e.get("why"):
                        out.append(f"{where}: {d} awaits its refuter and states no `why`")
                elif (SAME_AS not in e or e.get("refuted")) and (why := record_refusal(e, u, clause, ctx.records)):
                    out.append(f"{where}: {d} refused: {why}")
            if SAME_AS in e and ctx is not None and (why := same_as_refusal(e, clause, ctx)):
                out.append(f"{where}: {d} refused: {why}")
        out += [f"{label(clause)} {u.label}: a unit with no disposition entry (digest {u.digest}); regenerate the "
                f"manifest, which enters it pending"
                for (dg, order), u in have.items() if (dg, order) not in seen]
    if ctx is not None:
        out += [f"not-a-rule ({cls}): {n} disposition(s) and {k} UPHELD record(s) keyed to them; the two are equal"
                for cls, (n, k) in class_counts(blocks, ctx).items() if n != k]
    return out


def class_counts(blocks: dict[str, dict], ctx: Context) -> dict[str, tuple[int, int]]:
    """Per `not-a-rule` class, (dispositions, UPHELD records keyed to them): the audit holds the two equal (decision
    PB5448 point 3), so a record can never stand for two units nor a unit for none. An entry decided by identity stands on
    the other edition's record; one that awaits its refuter is counted by `awaiting`, not here."""
    out: dict[str, list[int]] = {c: [0, 0] for c in NOT_A_RULE_CLASSES}
    for clause, es in entries_of(blocks).items():
        for e in es:
            if e.get("disposition") == NOT_A_RULE and e.get("class") in out and not (ctx.awaiting and awaits_refuter(e)):
                out[e["class"]][0] += 1
                on, at = e, clause
                if SAME_AS in e and not e.get("refuted"):   # it stands on the other edition's record
                    s = e[SAME_AS]
                    src = ctx.source(s["edition"]) if ctx.source else None
                    at = s["clause"]
                    on = src.entries.get(at, {}).get((s["digest"], s.get("order", 0)), {}) if src else {}
                recs = ctx.records(on.get("refuted") or "") or []
                out[e["class"]][1] += any(keyed_to(r, at, on) and r.get("outcome") == UPHELD for r in recs)
    return {c: (n, k) for c, (n, k) in out.items()}


def block_refusals(declared: dict[str, dict], ctx: Context, required: bool,
                   measured: dict[str, dict] | None = None, label=str) -> list[str]:
    """The same question one level up (decision PB5448 point 3): a content-keyed `blocks` entry disposed `not-rules` (a
    whole numbered list kept out of the denominator) names an UPHELD refuter record of its clause (`refuted`, keyed by
    `unit` = the clause and `digest` = the entry's `digest`). `required` is the manifest's own `not-rules-refuted`:
    false until the step that refutes the edition's blocks (2023 PB5450, 1985) sets it, so a record already
    given is held to its form and a missing one is refused only from then on. `measured` is the content-keyed scan's
    reading of the text (clause => {..., digest}): an entry whose `digest` is not the one the text has now was refuted
    against other text, and is refused. Every edition's scan keeps that digest, the BLOCK KEY (an ISO
    edition's `extract_rule_catalog.unharvested_rule_blocks`). `declared` is keyed as the manifest keys
    a clause, the key its records name (an ISO edition's bare clause number); `label(clause)` prints it. An entry decided by
    identity (`same-as`) is held to the block it names: the same digest, disposition and kind; a `not-rules` one stands on
    that block's own refuter record, which the source edition's audit holds."""
    out = []
    for clause, info in declared.items():
        if s := info.get(SAME_AS):
            src = ctx.source(s["edition"]) if ctx.source else None
            named = src.blocks.get(s["clause"], {}) if src else {}
            now = (measured or {}).get(clause, {}).get("digest", info.get("digest"))
            if (any(named.get(k) != info.get(k) for k in ("disposition", "kind"))
                    or not s.get("digest") == info.get("digest") == now):
                out.append(f"{label(clause)}: its {SAME_AS} (§{s['edition']}:{s['clause']}) is not a block of the same "
                           "words, disposition and kind")
            elif why := ctx.clause_refusal(clause, s["edition"], s["clause"]):
                out.append(f"{label(clause)}: its {SAME_AS}: {why}")
            elif named.get("refuted"):
                continue
        if info.get("disposition") != "not-rules" or (not required and not info.get("refuted")):
            continue
        if why := block_refusal(clause, info, ctx.records, (measured or {}).get(clause, {}).get("digest")):
            out.append(f"{label(clause)}: not-rules refused: {why}")
    return out


def block_refusal(clause: str, info: dict, records, now: str | None) -> str | None:
    """Why the `not-rules` block `info` of `clause` does not stand on its refuter record, or None: the record is missing or
    not UPHELD (`record_refusal`, the record keyed by the clause and the block's digest), or the text now digests to
    `now`, not the digest its record read. THE ONE TEST of a block's record: the dispositions audit (`block_refusals`)
    and the prose-holes measure (catalog_prose_holes) both ask it."""
    why = record_refusal({"unit": clause, "digest": info.get("digest"), "refuted": info.get("refuted")}, None, clause,
                         records)
    if why is None and now is not None and now != info.get("digest"):
        why = f"its text now digests to {now}, not the {info.get('digest')} its record read: refute it again"
    return why

def regenerated(units: dict[str, list[Unit]], blocks: dict[str, dict], title) -> dict[str, dict]:
    """`blocks` (a `paragraph-blocks` map) after a regeneration over `units`: every unit with no entry is entered
    `pending`, a pending entry that matches no unit leaves, every entry takes its unit's current label, and a DECIDED
    entry that matches no unit is KEPT, so the audit refuses it until a person decides the changed text again. Clauses
    keep the manifest's order; a new clause follows in the segmentation's order. `title(clause)` names a new clause."""
    out: dict[str, dict] = {k: v for k, v in blocks.items() if k.startswith("_")}
    entries = entries_of(blocks)
    for clause in list(entries) + [c for c in units if c not in entries]:
        old = {(e.get("digest"), e.get("order", 0)): e for e in entries.get(clause, [])}
        new, used = [], set()
        for u, order in keyed(units.get(clause, [])):
            e = old.get((u.digest, order))
            used.add((u.digest, order))
            new.append({**(e or {}), "unit": u.label, "digest": u.digest, "order": order,
                        "disposition": (e or {}).get("disposition", PENDING)})
        new += [e for k, e in old.items() if k not in used and e.get("disposition") != PENDING]
        if not new:
            continue
        info = {k: v for k, v in blocks.get(clause, {"title": title(clause)}).items() if k != "units"}
        out[clause] = {**info, "units": new}
    return out


def moves(units: dict[str, list[Unit]], blocks: dict[str, dict], row_id) -> list[tuple[str, str]]:
    """THE MOVES of a regeneration (decision PB5448 point 4), read BEFORE `regenerated` relabels
    `blocks`: for every DECIDED row unit (a `ROW_KINDS` disposition) whose text is where it was (its digest and order)
    and whose label moved, because a repair split, joined or re-levelled a paragraph before it, (its row's old id, its
    new id), in the order of the manifest. `row_id(kind, clause, label)` spells the edition's id. The regeneration hands
    them to `rule_moves.write_move_batch`, and the view refuses the moved records until `record_verdicts.py` applies it."""
    out = []
    for clause, es in entries_of(blocks).items():
        have = {(u.digest, order): u for u, order in keyed(units.get(clause, []))}
        for e in es:
            u = have.get((e.get("digest"), e.get("order", 0)))
            if (d := e.get("disposition")) in ROW_KINDS and u is not None and u.label != e.get("unit"):
                out.append((row_id(d, clause, e.get("unit")), row_id(d, clause, u.label)))
    return out


def pending(blocks: dict[str, dict]) -> int:
    """How many units of a `paragraph-blocks` map await a disposition: outside the denominator, counted."""
    return sum(e.get("disposition") == PENDING for es in entries_of(blocks).values() for e in es)
