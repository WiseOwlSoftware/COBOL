#!/usr/bin/env python3
"""Page-by-page word diff of an edition's PDF text layer against its Markdown transcription (kb/Work PB6135): 1985
(specs/ANSI_COBOL_1985.md) and 2002 (specs/ISO_COBOL_2002.md), one row each of `RUNS`, the per-edition table.

WHY. PB6051 (1985 Markdown accuracy) closed on "a full reading pass finds nothing", and each full agent pass found a new
handful on pages earlier passes had passed. A reader misses at random; a script does not. The 1985 PDF carries a text layer
on all 976 pages. It is OCR text with its own errors (`file-name-l` for `file-name-1`, `lS` for `IS`), so a difference may be
the layer's damage or the transcription's. The 2002 PDF carries a true (typeset, not OCR) text layer on all 882 pages, the
layer its Markdown was converted from (text_layer.py); it is read as that converter read it, its running header and
footer dropped by the converter's own rule (`Run.converted`). This script aligns the words of each page's text layer with the words of that
page's slice of the Markdown (`## Page N` to the next) and classifies every residual difference.

THE TOLERANCE IS ASYMMETRIC (review R1-1, R1-2). The alignment key of a word is only its letters and digits, lower case: no
OCR confusion is folded away at that level, so `file-name-l` against `file-name-1` is a difference to explain. A difference
is OCR-NOISE only when the PDF word is the garbled side and the Markdown word is the well-formed reading:

  * the Markdown word is KNOWN: a reserved word of the standard (tests/version-matrix/reserved-words.json), or a word the
    Markdown itself spells at least twice, or a digit-suffixed form whose stem it spells at least twice (`data-name-3`),
    and it is not MALFORMED (a hyphenated word ending in a lone `l`, `i`, `o`, `s`, `z`, a digit inside a letter run);
  * the PDF word is ABSENT from the Markdown (and is no reserved word): a damaged form no transcriber wrote; and
  * the two differ only by the OCR confusions (l/1/I/|, O/0, rn/m, Z/2, S/5, ligatures) or by one confusable letter or one
    stray mark of a word of four letters or more with no digit.

A Markdown word that is itself malformed or unknown (`identifier-i`, `comer`, `date-name-1` where `data-name-1` is the
document's form), a PDF word the document also uses, and two real words of different spelling (`of`/`or`, `B-1`/`B-2`) are
never noise: they are UNEXPLAINED.

  OCR-NOISE   the asymmetric reading above; a stray text-layer mark of no word (`q~7`); a word split or joined by an OCR
              layer's spacing (`FILE - CONTROL` / `FILE-CONTROL`; a typeset layer's spacing is the print's, so there it is a
              difference) or a line-end hyphen; a run of two or more words that the
              layer reads in another order (two columns), moved as a matched block;
  CORRECTION  a recorded deliberate difference: a LEDGER-<edition>.json claim or sweep `was`/`now` pair, or a `> ⚠ Corrected` note,
              OF THAT PAGE, accounts for THIS hunk: the Markdown words lie in the entry's `now` text and the PDF words in
              its `was` text (or the note quotes both), as one contiguous run with its neighbouring word (a hunk of three
              words or more, or the whole entry, needs no neighbour). No page-wide bag of words;
  AMENDMENT-APPLIED  a `> ⚠ **CORRECTED` note says an Amendment's change was applied in place, and the hunk lies in the
              block it governs: the layer's words are a run of what the note says the standard printed, and the
              Markdown's words a run of the amended text, which is the note's own quotes and the text of the ONE change it
              names (`entry_text`), read from the Markdown's transcription of the Amendment's change list
              (`amendment_entries`, `Run.amendments`). That transcription is a page of this diff like any other, checked
              against its own print; the OCR layer of those pages is too damaged to find a change in (`rep1ace the
              def1n1t10n5`: 93 of 300 notes were not located there, kb/Work PB6135). A note whose change is not located
              is counted (`amendment entry not located`) and left for a reader;
  TABLE-HEADER  a header row's words the layer reads in another order than the Markdown's cells (a header cell that wraps is
              read line by line across the columns, `2ND 3RD ELEMENT STD STD` for `ELEMENT | 2ND STD | 3RD STD`): the
              words left over beside the header row's place are the same words, as a bag, as the header row's words left
              over in the Markdown (`table_header_groups`, kb/Work PB6135), and the header's whole reading holds the
              printed layout of the Markdown's cells (`header_layout_holds`, kb/Work PB6209): each layer word placed in
              one cell of the header's grid (rowspan and colspan counted), each cell's words in its order as the page reads
              them, and every two cells where the grid puts them on the page (left of, or above, by each word's printed
              box). A swap of two cells is the same bag and no reading. A `<td>` row is no header: the transcription marks
              a printed header `<th>`;
  FOOTNOTE-RENUMBERED  a marker (`(3)`, `8.`) the transcription numbers higher than the print, with the words either
              side of it equal on the print and the Markdown, whose whole series proves it (`proven_renumberings`, kb/Work
              PB6209): the Markdown's line-leading markers of its shape consecutive from the series' 1 across every page,
              the print numbering the same text (its next words), and the offset rising only across a marker the print
              does not number (an Amendment inserted a footnote or a rule before it, so every later one moves). In-page
              evidence alone is none of it: a renumbering wrong on the page after the insertion reads the same there;
  FIGURE      the difference lies inside a `<pre>` figure: the box and bracket glyphs have no text-layer words, so the
              confidence is lower and it is reported apart;
  LIGATURE, LEADER, LINE-END-HYPHEN  the words are the same letters and digits and one mechanical rule makes the PDF word
              the Markdown's (`explain_spelling`, each its own class so a reader can audit it): a compatibility ligature
              (U+FB00-U+FB06) whose NFKC form is the Markdown's letters; a dot leader run into the word or its page number
              (`.149`, `Association..`); a hyphen printed at a line end that the Markdown keeps where a soft hyphen cannot
              stand (`kept_hyphen`: beside a digit, a hyphenated form the Markdown spells twice and more often than the
              joined one, or a compound spelled once whose joined form it never spells and whose continuation is a word);
  PUNCT, CASE the words are the same letters and digits and differ in punctuation or in letter case in a way no rule above
              explains: neither is folded away, both are counted and left for a reader;
  UNCOVERED   Markdown words with no text-layer counterpart (the layer omits a table, a figure's labels, a block of prose,
              or the Markdown adds them) that the second reading does not confirm either: counted and named in the
              verdict line, for a reader of the page;
  OCR-ARBITRATED, LIKELY-ERROR  the second reading (`--arbitrate`, tesseract 5 on the 300 dpi render, `--psm 4`) of each
              UNEXPLAINED row. It must hold the hunk's words in order beside the neighbouring word (positional, never a page
              bag): the Markdown's words and not the layer's make OCR-ARBITRATED; the layer's and not the Markdown's make
              LIKELY-ERROR (two independent readings against the transcription: the strongest signal, counted with the
              unexplained by `--require-zero`); both or neither stay UNEXPLAINED. Each UNCOVERED row is weighed the same way:
              the second reading holding the Markdown's words at that place makes it OCR-ARBITRATED (the layer dropped
              printed text a second reader sees), the second reading's neighbouring words touching without them make it
              LIKELY-ERROR (two readings without words the Markdown adds), and otherwise it stays UNCOVERED;
  UNEXPLAINED anything else, including a word the PDF has and the Markdown dropped, a moved single word, and a different
              word;
  INDENT, INDENT-UNMEASURED  a row of a table that sets its hierarchy by indent (`table_indents`: a first cell opening
              with `&nbsp;`, one printed column each; the summary tables) printed at another indent than the Markdown's
              (`indent_rows`: the left edge of the layer word the diff aligned with the row's first word, against the
              column grid fitted from the table's own rows): INDENT, left for a reader (kb/Work PB6135's table-row indent
              check). A row the layer gives no left edge for, or a table it gives no grid for, is INDENT-UNMEASURED:
              counted and named in the verdict line, never passed as agreeing, and not gated (kb/Work PB6809 says what
              covers it);
  READ-EXPLAINED  a PUNCT, CASE, LIKELY-ERROR, UNEXPLAINED or UNCOVERED row of an arbitrated measure that a reader judged
              against the rendered page (`<edition>/TEXT-LAYER-RESIDUAL-VERDICTS.json`, `apply_verdicts`): the print agrees with the
              Markdown (LAYER-ERROR, ORDER, TABLE/FIGURE, AMENDMENT with its C-numbers, STRUCTURE, SOURCE). The row keeps its
              old class as `read_class` and carries the verdict and its evidence. A verdict is keyed to the row's content (its
              page and a digest of its text-layer and Markdown words, `row_key`), never to an index or a line, and judges
              a stated number of rows: a verdict that matches another number (STALE), or a repaired Markdown error (MD-ERROR)
              measured again, stops the measure, which writes nothing until the verdict is re-keyed or re-read.

What is LEFT FOR A READER is every row of PUNCT, CASE, UNCOVERED, LIKELY-ERROR and UNEXPLAINED, and every Amendment entry a
note names that was not located: the verdict line counts it, and `--require-zero` exits non-zero on any of it.

THE MARKDOWN IS READ AS IT RENDERS (`words_of_markdown`): character references decoded, an inline tag (`<u>`, `<sub>`) no
space and a block tag a space, an asterisk emphasis only with its closing run, a figure (`<pre>`, a fence) an HTML block
where Markdown is not read, and an HTML comment no text. A 2002 page is read in rows whose spans are joined where the page
sets no space (`PRINTED_GAP`), so a comma set as a span of its own stays on its word.

Each edition's result is committed (docs/rearchitecture/spec-reconciliation/TEXT-LAYER-DIFF-<edition>.json) with the
SHA-256 of the inputs it was measured from (the Markdown, the ledger LEDGER-<edition>.json, the readers' verdicts, this
script and, for 2002, text_layer.py whose rules read the page). `--check` needs no licensed PDF: it fails (the gate's TEXT
LAYER DIFF <edition> audit) when one of them changed since the JSON was written, and names the command that re-measures.
`--edition` is required: no edition is the default.

    python scripts/spec/text_layer_diff.py --edition 1985                # measure all pages, write the JSON, print the verdict
    python scripts/spec/text_layer_diff.py --edition 1985 --arbitrate    # the committed result: measure, then the second reading
    python scripts/spec/text_layer_diff.py --edition 2002 --pages 30-40  # a range, printed only
    python scripts/spec/text_layer_diff.py --edition 2002 --check        # the gate: the JSON is current; prints the verdict
    python scripts/spec/text_layer_diff.py --edition 1985 --check --require-zero   # PB6051's close: nothing left for a reader
"""
from __future__ import annotations

import argparse
import collections
import dataclasses
import hashlib
import html
import json
import os
import pathlib
import re
import shutil
import subprocess
import sys
import unicodedata
from concurrent.futures import ThreadPoolExecutor

HERE = pathlib.Path(__file__).resolve().parent
REPO = HERE.parents[1]
sys.path.insert(0, str(HERE))
sys.path.append(str(HERE.parent))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402
import spec_pdf  # noqa: E402
import text_layer  # noqa: E402  (the page furniture rule of the converter that made 2002's Markdown)
import comment_history  # noqa: E402  (code_only: a result is bound to the code it ran, not its comments)

RECONCILIATION = REPO / "docs" / "rearchitecture" / "spec-reconciliation"
RESERVED = REPO / "tests" / "version-matrix" / "reserved-words.json"
CLASSES = ("OCR-NOISE", "OCR-ARBITRATED", "CORRECTION", "AMENDMENT-APPLIED", "TABLE-HEADER", "FOOTNOTE-RENUMBERED", "FIGURE",
           "LIGATURE", "LEADER", "LINE-END-HYPHEN", "READ-EXPLAINED", "PUNCT", "CASE", "UNCOVERED", "LIKELY-ERROR", "UNEXPLAINED",
           "INDENT", "INDENT-UNMEASURED")


@dataclasses.dataclass(frozen=True)
class Run:
    """One edition's measurement. Its PDF and Markdown are spec_pdf.EDITIONS' (the one table of the files); a transcription
    that keeps its pages opens PDF page N with `## Page N` (spec_pdf.PAGE_HEADING), so page N of the one is page N of the
    other in every edition here. The rest is this row:
      converted  the Markdown was converted from this text layer by text_layer.py (2002, kb/Work PB4813), so the page is
                 read as that converter read it (`converted_words`: its words, its rows top to bottom, a two-column page
                 column by column, the running header and the footer dropped by its rule, which the Markdown never
                 holds); False reads the layer's words in their stream order, every word kept (1985: an OCR layer of a
                 scan, whose Markdown keeps its folios and running heads as page text);
      removed    the PDF pages whose printed content the transcription deliberately holds elsewhere (1985: the base index,
                 pages 807 to 819, replaced by Amendment 2's, Errata C337): their text-layer words are CORRECTION;
      amendments the PDF pages of the Amendments' change lists (1985: Amendment 1's, pages 831 to 856, and Amendment 2's,
                 913 to 960), where a `> ⚠ **CORRECTED` note's named change is read (`amendment_entries`)."""
    edition: int
    converted: bool
    removed: range = range(0)
    amendments: tuple[range, ...] = ()

    @property
    def markdown(self) -> pathlib.Path:
        return spec_pdf.markdown(self.edition)

    @property
    def pdf(self) -> pathlib.Path | None:
        return spec_pdf.path(self.edition)  # None when the private submodule is not checked out

    @property
    def ledger(self) -> pathlib.Path:
        return RECONCILIATION / f"LEDGER-{self.edition}.json"

    @property
    def result(self) -> pathlib.Path:
        return RECONCILIATION / f"TEXT-LAYER-DIFF-{self.edition}.json"

    @property
    def verdicts(self) -> pathlib.Path:
        """The readers' verdicts on the rows no rule explains (`read_verdicts`); absent until a reader has judged a row."""
        return RECONCILIATION / str(self.edition) / "TEXT-LAYER-RESIDUAL-VERDICTS.json"

    @property
    def ocr_cache(self) -> pathlib.Path:
        return REPO / "TestResults" / f"text-layer-ocr-{self.edition}"  # gitignored, per worktree

    @property
    def rerun(self) -> str:
        return f"python scripts/spec/text_layer_diff.py --edition {self.edition} --arbitrate"


#: THE PER-EDITION TABLE: the editions this diff measures (an edition that keeps its pages and has a PDF text layer).
RUNS: dict[int, Run] = {
    1985: Run(1985, converted=False, removed=range(807, 820), amendments=(range(831, 857), range(913, 961))),
    2002: Run(2002, converted=True),
}

PAGE_HEADING = re.compile(r"^## Page (\d+)\s*$")
TAG = re.compile(r"</?[A-Za-z][^>]*>")
BOX = re.compile(r"[─-╿▀-▟║]")
LIGATURES = {"ﬀ": "ff", "ﬁ": "fi", "ﬂ": "fl", "ﬃ": "ffi", "ﬄ": "ffl"}
QUOTES = str.maketrans({"‘": "'", "’": "'", "“": '"', "”": '"', "–": "-", "—": "-",
                        "−": "-", "­": "-", "‐": "-", "‑": "-", " ": " "})


def _plain(word: str) -> str:
    """The word with ligatures expanded, accents dropped and the typographic quotes and dashes made plain."""
    for lig, rep in LIGATURES.items():
        word = word.replace(lig, rep)
    word = unicodedata.normalize("NFKD", word.translate(QUOTES))
    return "".join(c for c in word if not unicodedata.combining(c))


def lite(word: str) -> str:
    """The ALIGNMENT key of a word: its letters and digits, lower case. No OCR confusion is folded here, so a changed
    letter is a difference; a changed comma or capital is the same key and is looked at separately (PUNCT, CASE)."""
    return re.sub(r"[^a-z0-9]", "", _plain(word).lower())


def fold(word: str) -> str:
    """The key of a word under the OCR's known confusions (l, I, 1, | one letter; O to 0; Z to 2; S to 5; rn to m). Used
    only to ask whether a PDF word that is not the Markdown's could be the layer's damaged reading of it, never to align."""
    word = _plain(word).lower().replace("rn", "m")
    word = re.sub(r"[l1i|!]", "1", word)
    word = word.replace("o", "0").replace("z", "2").replace("s", "5")
    return re.sub(r"[^a-z0-9]", "", word)


def lexkey(word: str) -> str:
    """A word as the document spells it: lower case, hyphens and digits kept, the punctuation around it stripped."""
    return _plain(word).lower().strip(",.;:()[]{}<>\"'`")


# ---------------------------------------------------------------- the Markdown side

def markdown_pages(text: str) -> dict[int, list[tuple[str, bool, int]]]:
    """page -> [(word, in_figure, line)] with the Markdown markup, box glyphs and the transcription's own notes dropped. An
    HTML comment (`<!-- ... -->`, 1985's blank-page and duplicate-scan notes) renders nothing: its words are no page text."""
    pages: dict[int, list[tuple[str, bool, int]]] = {}
    page = None
    in_pre = False
    in_fence = False
    in_comment = False
    for no, line in enumerate(text.splitlines(), 1):
        m = PAGE_HEADING.match(line)
        if m and not in_comment:
            page = int(m.group(1))
            pages[page] = []
            in_pre = False
            continue
        if in_comment:
            if "-->" not in line:
                continue
            line, in_comment = line.split("-->", 1)[1], False
        line = COMMENT.sub(" ", line)
        if "<!--" in line:
            line, in_comment = line.split("<!--", 1)[0], True
        if page is None:
            continue
        if line.startswith("# Errata"):  # the publisher's errata section follows the last page: not a page of the standard
            break
        if line.lstrip().startswith("> ⚠"):  # the transcription's own correction note, not page text
            continue
        if line.lstrip().startswith("```"):
            in_fence = not in_fence
            continue
        was_pre = in_pre or in_fence
        if re.search(r"<pre\b", line):
            in_pre = True
        if "</pre>" in line:
            in_pre = False
        figure = was_pre or in_pre or in_fence or "</pre>" in line
        pages[page].extend((w, figure, no) for w in words_of_markdown(line, figure))
    return pages


def words_of_markdown(line: str, figure: bool = False) -> list[str]:
    """A Markdown line's words as the page renders them: every HTML character reference decoded (`&emsp;`, 2002's indent,
    is a space, not part of the word it stands before; `&#42;` is `*`), an inline tag no space (`<u>SECTION</u>.` is
    `SECTION.`, `>><u>WHEN</u>` is `>>WHEN`) and a block tag (`<br>`, a cell) a space, a hard line break (a line ending in
    `\\`) no part of its last word, a backslash escape the character it escapes (`-2\\*\\*7` is the printed `-2**7`, never
    `-2 7`: `ESCAPE`), and an asterisk emphasis only when it has its closing run (`*&gt;The`, a comment marker, is the
    printed `*>The`: `EMPHASIS`). A line of a figure (`figure`: inside `<pre>` or a fence) is an HTML block, where Markdown
    is not read: only its tags and character references are, so `>>compiler-instruction` is no block quote and `*` no
    emphasis there."""
    if not figure:
        line = re.sub(r"(?<!\\)\\\s*$", "", line)
        line = ESCAPE.sub(lambda m: chr(HOLD + ord(m.group(1))), line)
    line = REFERENCE.sub(lambda m: "".join(chr(HOLD + ord(c)) if c in MARKUP else c for c in html.unescape(m.group(0))), line)
    line = TAG.sub(lambda m: "" if INLINE_TAG.match(m.group(0)) else " ", line)
    line = BOX.sub(" ", line)
    if not figure:
        line = re.sub(r"^\s*#{1,6}\s+", "", line)
        line = re.sub(r"^\s*>\s?", "", line)
        line = re.sub(r"^\s*\|?(\s*:?-{2,}:?\s*\|)+\s*$", " ", line)  # a table's rule row
        line = line.replace("|", " ").replace("`", "")
        while (plain := EMPHASIS.sub(lambda m: m.group(2), line)) != line:  # `**a *b* c**`: the outer pair, then the inner
            line = plain
    line = HELD.sub(lambda m: chr(ord(m.group(0)) - HOLD), line)
    return [w for w in line.translate(QUOTES).split() if any(c.isalnum() for c in w) or len(w) == 1]


#: An HTML comment renders nothing (a multi-line one is followed by `markdown_pages`).
COMMENT = re.compile(r"<!--.*?-->")
#: The tags that mark up a run of text inside a line: no space where they stand (`<u>SECTION</u>.` is `SECTION.`,
#: `operand-1<sub>n</sub>` the printed `operand-1n`, as 2002's layer sets it). Every other tag (`<br>`, `<td>`, `<pre>`)
#: separates what stands either side of it.
INLINE_TAG = re.compile(r"</?(?:u|a|b|i|em|strong|sub|sup|span|s|del|ins|small|code|mark)\b[^>]*>", re.I)
#: Emphasis: a run of one to three asterisks that opens before a non-space and closes, with the same run, after one. An
#: asterisk with no closing run is the printed asterisk (CommonMark's delimiter rule, which matches the pair).
EMPHASIS = re.compile(r"(\*{1,3})(?=[^\s*])(.*?[^\s*])\1(?!\*)")


#: A backslash escape (`\*\*` for the printed `**`, `\|` in a table cell) is the character it escapes, and no markup: it is
#: held apart (shifted to a private plane) while the markup is stripped, then given back.
ESCAPE = re.compile(r"\\([\\`*_{}\[\]()#+.!|<>~&-])")
HOLD = 0xF0000
HELD = re.compile("[\U000F0000-\U000F00FF]")
#: An HTML character reference is text the same way: `&lt;U1EA8&gt;` is the printed `<U1EA8>`, never a tag, and `&#42;` a
#: printed `*`, never emphasis; the markup characters it decodes to are held like an escape's.
REFERENCE = re.compile(r"&(?:#\d+|#[xX][0-9A-Fa-f]+|[A-Za-z][A-Za-z0-9]*);")
MARKUP = set("<>*|`\\#&")


# ---------------------------------------------------------------- the PDF side

class Word(str):
    """A text-layer word with the box the page prints it in, `(x0, y0, x1, y1)` in points: the layout a table header's
    reading is checked against (`header_layout_holds`). A word made by joining two (`join_leaders`,
    `join_line_end_hyphens`) is a plain `str`: it has no one box, and a rule that needs one fails closed on it."""

    box: tuple[float, float, float, float]

    def __new__(cls, text: str, box: tuple[float, float, float, float]) -> "Word":
        word = super().__new__(cls, text)
        word.box = box
        return word


def box_of(word: str) -> tuple[float, float, float, float] | None:
    return getattr(word, "box", None)


def pdf_pages(run: Run, pages: list[int]) -> dict[int, list[str]]:
    import pymupdf  # noqa: PLC0415  (only the measurement needs it)
    out = {}
    with pymupdf.open(run.pdf) as doc:
        for n in pages:
            page = doc[n - 1]
            if run.converted:
                words = converted_words(text_layer.read_spans(page)[0], page.rect.width, page.rect.height)
            else:
                words = [Word(x, tuple(w[:4])) for w in page.get_text("words") for x in w[4].translate(QUOTES).split()]
            out[n] = drop_licence_stamp(words)
    return out


def converted_words(spans: list, width: float, height: float) -> list[str]:
    """A page's words as text_layer.py's converter read them into the Markdown: its words (`read_spans`) in its printed
    rows (`rows_of`) top to bottom, each row's spans joined where the page sets no space between them (`set_apart` at
    `PRINTED_GAP`: a comma or a colon set as a span of its own is part of its word), a two-column page column by
    column (`two_columns`, `split_columns`), the page furniture
    dropped by its rule (`is_header`, `footer_of`; the stamp's row is set aside first, as the converter does, so the lowest
    printed row is the page's own). The stream order of the layer would put a general format's words at the page's end."""
    rows = [r for r in text_layer.rows_of(s for s in spans if s.text.strip())
            if not STAMP.search(" ".join(s.text for s in r.spans))]
    lowest = max(rows, key=lambda r: r.y0) if rows else None
    body = [s for r in rows if not (text_layer.is_header(r, height) or text_layer.footer_of(r, height, r is lowest))
            for s in r.spans]
    columns = text_layer.split_columns(body, width) if text_layer.two_columns(body, width) else [body]
    return [w for column in columns for r in text_layer.rows_of(column) for w in placed_words(r.spans)]


def placed_words(spans: list) -> list[Word]:
    """A printed row's words as `text_layer.set_apart` reads them (`PRINTED_GAP`), each with its box: the spans' own boxes,
    a word's horizontal edges taken at its characters' share of the span they stand in. set_apart's text is the spans' texts
    in order with a space set between two only, so each span is found at the cursor, after one such space at most; a row
    that does not read so is a fault of this reading, never a guess."""
    text = text_layer.set_apart(spans, PRINTED_GAP).translate(QUOTES)  # QUOTES maps one character to one
    at: list[tuple[float, float, float, float] | None] = []
    for s in spans:
        if not text[len(at):].startswith(s.text.translate(QUOTES)):
            if text[len(at):len(at) + 1] != " ":
                raise AssertionError(f"set_apart's row does not hold its span {s.text!r} at {len(at)}: {text!r}")
            at.append(None)
        step = (s.x1 - s.x0) / max(len(s.text), 1)
        at.extend((s.x0 + step * k, s.y0, s.x0 + step * (k + 1), s.y1) for k in range(len(s.text)))
    words: list[Word] = []
    for m in re.finditer(r"\S+", text):
        boxes = [b for b in at[m.start():m.end()] if b is not None]
        words.append(Word(m.group(0), (min(b[0] for b in boxes), min(b[1] for b in boxes),
                                       max(b[2] for b in boxes), max(b[3] for b in boxes))))
    return words


#: The gap, in font sizes, over which the diff reads a space between two spans of a row: finer than the converter's
#: (`text_layer.WORD_GAP`, 0.15), whose missed spaces (`thatTYPEDEF`: a gap of 0.098 on 2002 p105) must stay differences.
#: A comma, a colon or `>>` set as a span of its own touches its word (a gap of 0.01 or less: p21, p31, p62).
PRINTED_GAP = 0.05


STAMP = re.compile(r"Copyright by INCITS\..*?Copying and networking prohibited\.")


LICENCE_WORDS = re.compile(r"licen[cs]ed|downloaded|copyright by|networking|single.user|ANSI order|X_\d", re.I)


def drop_licence_stamp(words: list[str]) -> list[str]:
    """The purchaser's stamp on every page (`Copyright by INCITS. Licensed to ... prohibited.`) is no page text. The words
    outside it are kept as they are (a `Word` keeps its box); a word the stamp cuts keeps its part outside, as text."""
    text = " ".join(words)
    cuts = [m.span() for m in STAMP.finditer(text)]
    if not cuts:
        return list(words)
    out: list[str] = []
    start = 0
    for w in words:
        end = start + len(w)
        inside = [(max(s, start), min(e, end)) for s, e in cuts if s < end and e > start]
        if not inside:
            out.append(w)
        else:
            kept, cur = [], start
            for s, e in inside:
                kept.append(text[cur:s])
                cur = e
            kept.append(text[cur:end])
            out.extend(" ".join(kept).split())
        start = end + 1
    return out


# ---------------------------------------------------------------- the lexicon (which side of a difference is well-formed)

MALFORMED = re.compile(r"-[lioszj|]$|[a-z][01][a-z]|^0[a-z]")
STEM = re.compile(r"\d+$")
#: letters the OCR takes for one another (both directions), for a damaged letter that is no fold of the confusions above
CONFUSABLE = {frozenset(p) for p in ("ce", "hb", "nu", "ao", "ft", "vy", "il", "ij", "tl", "cl", "ec")}
STRAY_MARKS = set(".,'`~^;:-_*")
#: glyphs the layer reads where a letter is printed
GLYPHS = set(".,'`~^;:-_*[]{}|!?/")


@dataclasses.dataclass
class Lexicon:
    """What the Markdown itself spells, and the standard's reserved words: the evidence that a Markdown word is the
    well-formed reading and a PDF word is the damaged one (and never the other way round)."""
    count: collections.Counter
    stems: collections.Counter
    reserved: frozenset

    @classmethod
    def of(cls, words: list[str], reserved: frozenset = frozenset()) -> "Lexicon":
        count = collections.Counter(lexkey(w) for w in words)
        stems = collections.Counter()
        for k, n in count.items():
            if STEM.search(k) and STEM.sub("", k):
                stems[STEM.sub("", k)] += n
        return cls(count, stems, reserved)

    def present(self, key: str) -> bool:
        """A word the document (or the standard's word list) spells at all: no transcriber-free damage."""
        return self.count[key] >= 1 or key in self.reserved

    def known(self, key: str) -> bool:
        """The well-formed reading: spelled at least twice, reserved, or a digit suffix on a stem spelled at least twice
        (`data-name-3`); and never a malformed form (`file-name-l`, `identifier-i`)."""
        if not key or MALFORMED.search(key):
            return False
        if self.count[key] >= 2 or key in self.reserved:
            return True
        stem = STEM.sub("", key)
        return stem != key and bool(stem) and self.stems[stem] >= 2


def reserved_words() -> frozenset:
    data = json.loads(RESERVED.read_text(encoding="utf-8"))
    return frozenset(w["word"].lower() for w in data["words"])


def one_edit(damaged: str, printed: str) -> bool:
    """`damaged` is `printed` with one letter swapped for a confusable letter or a stray glyph, one letter lost, or one stray
    mark added: a printed word of four letters or more with no digit (a short word differs from its neighbours by one
    letter: `of` and `or` are two words, never one word damaged)."""
    if len(printed) < 4 or re.search(r"\d", damaged + printed):
        return False
    if len(damaged) == len(printed):
        diff = [(x, y) for x, y in zip(damaged, printed) if x != y]
        return len(diff) == 1 and (frozenset(diff[0]) in CONFUSABLE or diff[0][0] in GLYPHS)
    if len(damaged) == len(printed) - 1 and len(printed) >= 5:  # the layer lost a letter
        return any(printed[:i] + printed[i + 1:] == damaged for i in range(len(printed)))
    if len(damaged) == len(printed) + 1:  # the layer added a stray mark
        return any(damaged[:i] + damaged[i + 1:] == printed and c in STRAY_MARKS for i, c in enumerate(damaged))
    return False


def is_noise_pair(pdf_word: str, md_word: str, lex: Lexicon) -> bool:
    """The PDF word is the layer's damaged reading of the Markdown's well-formed word (never the reverse)."""
    pk, mk = lexkey(pdf_word), lexkey(md_word)
    if pk == mk or not lex.known(mk) or lex.present(pk):
        return False
    return fold(pk) == fold(mk) or one_edit(pk, mk)


def is_stray(word: str, lex: Lexicon) -> bool:
    """A text-layer mark no transcriber wrote and no word is made of: a glyph of no letter, or a short fragment with no
    digit (a number the document does not spell is a different number, never a mark)."""
    if lex.present(lexkey(word)):
        return False
    if re.search(r"[^A-Za-z0-9\-.,;:()'\"/]", word):
        return not re.search(r"\d{2}", word)
    return len(lite(word)) <= 3 and not re.search(r"\d", word)


# ---------------------------------------------------------------- the ledger's explanations

Entry = tuple[list[list[str]], list[list[str]]]  # (the texts the PDF side may lie in, the texts the Markdown side may lie in)


def _keys(text: str) -> list[str]:
    return [k for k in (fold(w) for w in words_of_markdown(text)) if k]


def ledger_entries(ledger: pathlib.Path) -> dict[int, list[Entry]]:
    """page -> its recorded was/now pairs (each a deliberate difference of the Markdown from the printed page)."""
    data = json.loads(ledger.read_text(encoding="utf-8"))
    out: dict[int, list[Entry]] = {}

    def add(page: int, was: str | None, now: str | None) -> None:
        if was or now:
            out.setdefault(page, []).append(([_keys(was or "")], [_keys(now or "")]))

    for c in data["claims"]:
        for e in c.get("edits", []) or []:
            add(c["page"], e.get("was"), e.get("now"))
    for s in data["sweeps"]:
        add(s["page"], s.get("was"), s.get("now"))
    return out


def note_entries(text: str) -> dict[int, list[Entry]]:
    """page -> its `> ⚠ Corrected` notes, each an entry whose texts are the note's backticked quotes (the whole line when it
    quotes nothing): a note accounts for a hunk whose two sides it quotes."""
    out: dict[int, list[Entry]] = {}
    page = None
    for line in text.splitlines():
        m = PAGE_HEADING.match(line)
        if m:
            page = int(m.group(1))
        elif page and line.lstrip().startswith("> ⚠"):
            quotes = re.findall(r"`([^`]+)`", line) or [line]
            segs = [k for k in (_keys(q) for q in quotes) if k]
            out.setdefault(page, []).append((segs, segs))
    return out


Change = tuple[int, str, list[str]]  # (the PDF page of the Amendment, the page cell's first word, the instruction's words)
Block = tuple[int, int]  # the first and last Markdown line of the block a note governs
Amendment = tuple[list[list[str]], list[list[str]], Change | None, Block | None]  # (what the note says the standard printed,
# the amended text it quotes, the Amendment entry the note names: its page, its page cell and the instruction it quotes; the
# block of the Markdown the note governs, None when there is none)
CHANGE = re.compile(r'its change for page (.+?) \(page (\d+), folio [AB]-\d+\)(?:.*?)applied in place(?:: "(.*?)")?')
MATCHED = 8     # words of a note's quoted instruction that must open its change, when it quotes more


def amendment_notes(text: str) -> dict[int, list[Amendment]]:
    """page -> its amendment notes: the `> ⚠ **CORRECTED` notes that say an Amendment's text was `applied in place`.
   A note's first backticked quote is what the standard prints; its other quotes are the amended text it
    was corrected to; `its change for page P (page N, folio A-n): "instruction"` names the Amendment's entry for it. The
    markup is the whole rule: a note of another kind (`a damaged letter on the printed page`) is no amendment.

    A note governs the block it is attached to: the nearest block of the page above it, past any other note
    (the transcription writes a note after the paragraph, list item, heading, table or figure it corrects). A block is a run
    of non-blank lines; a `<pre>` or fenced figure is one block, blank lines and all. A note with no block above it on its
    page governs nothing (None): its differences stay unexplained."""
    out: dict[int, list[Amendment]] = {}
    page = None
    block: Block | None = None   # the last block of the page above this line
    open_at: int | None = None   # the first line of the block being read
    in_figure = False
    for no, line in enumerate(text.splitlines(), 1):
        m = PAGE_HEADING.match(line)
        if m:
            page, block, open_at, in_figure = int(m.group(1)), None, None, False
            continue
        note = line.lstrip().startswith("> ⚠")
        if not in_figure and (not line.strip() or note):
            if open_at is not None:
                block, open_at = (open_at, no - 1), None
        elif not note:
            if open_at is None:
                open_at = no
            if line.lstrip().startswith("```"):
                in_figure = not in_figure
            elif re.search(r"<pre\b", line) or "</pre>" in line:
                in_figure = bool(re.search(r"<pre\b", line)) and "</pre>" not in line
        if page and line.lstrip().startswith("> ⚠ **CORRECTED") and "Amendment" in line and "applied in place" in line:
            quotes = [_keys(q) for q in re.findall(r"`([^`]+)`", line)]
            printed, amended = [k for k in quotes[:1] if k], [k for k in quotes[1:] if k]
            c = CHANGE.search(line)
            change = (int(c.group(2)), (_keys(c.group(1)) or [""])[0], _keys(c.group(3) or "")) if c else None
            if printed:
                out.setdefault(page, []).append((printed, amended, change, block))
    return out


FOLIO = r"(?:[IVXL]+-\d+|[ivxl]+|\([AB]-\d+\)|Preface)(?:\s*\((?:T|[AB]-\d+)\))*"
#: the page cell of an Amendment's change: the page or pages of the standard it changes (`IV-21`, `I-12 (T)`, `xi (A-1)`,
#: `III-1 thru III-26`, `Preface`), or, in Amendment 2, the page of Amendment 1 it changes (`(A-27)`)
PAGE_CELL = re.compile(rf"^{FOLIO}(?:\s+thru\s+{FOLIO})?$")
#: a change written as a paragraph, its page cell in bold before the instruction (`**IV-21** Paragraph 4.3.8.2.2, ...`)
BOLD_CELL = re.compile(r"^\*\*(.+?)\*\*\s+\S")
#: a line of the change list's own furniture: its column header, a table's rule row, a running head or a folio
FURNITURE = re.compile(r"Page No\.|^\s*\|?(\s*:?-{2,}:?\s*\|)+\s*$|^ANSI X3\.23b-1993$|^[AB]-\d+$")
AmendmentEntry = tuple[frozenset[int], str, list[str]]  # (the PDF pages it is printed on, its page cell's first word, the
# words of its instruction and of the text it gives, folded)


def _cell(raw: str) -> str:
    return " ".join(TAG.sub(" ", raw).split())


def amendment_entries(text: str, lists: tuple[range, ...]) -> list[AmendmentEntry]:
    """Every change of the Amendments' change lists (`Run.amendments`, the PDF pages they are printed on), read from the
    Markdown's own transcription of those pages, which this diff checks against their print like every other page (kb/Work
    PB6135, decision 2026-12-05). A change opens at its page cell, a table row's first cell or a paragraph's bold lead
    (`PAGE_CELL`), and runs to the next change's page cell, across a page break when it does (the definitions that page 838
    opens run on through page 839; the diagram `shown on the next page of this addendum` is page 833). The list's furniture
    (`FURNITURE`) is no word of a change. The words are the diff's own reading of the page (`words_of_markdown`)."""
    pages = {p for span in lists for p in span}
    out: list[tuple[set[int], str, list[str]]] = []
    page = None
    in_list = False  # a change is open: it runs on until the next page cell or the end of its list
    bare = False     # it opened on a page cell set on a line of its own, and no word of it is read yet
    for line in text.splitlines():
        m = PAGE_HEADING.match(line)
        if m:
            page = int(m.group(1))
            in_list = in_list and page in pages and page - 1 in pages  # a change never runs on past its list
            continue
        if page not in pages or line.lstrip().startswith("> ⚠") or FURNITURE.search(line.strip()) or not line.strip():
            continue
        cell, rest = None, line
        if line.startswith("|"):
            cells = line.strip().strip("|").split("|")
            if PAGE_CELL.match(_cell(cells[0])):
                cell, rest = _cell(cells[0]), " ".join(cells[1:])
        elif (b := BOLD_CELL.match(line)) and PAGE_CELL.match(_cell(b.group(1))):
            cell, rest = _cell(b.group(1)), line[b.end(1) + 2:]
        elif PAGE_CELL.match(_cell(line)):  # `XVII-93` and `(A-24)` on lines of their own, the instruction below them
            if bare:
                continue  # the cell's second line
            cell, rest = _cell(line), ""
        if cell is not None:
            out.append(({page}, (_keys(cell) or [""])[0], []))
            in_list = True
        bare = cell is not None and not rest.strip()
        words = [k for k in (fold(w) for w in words_of_markdown(rest)) if k] if in_list else []
        if words:
            out[-1][0].add(page)
            out[-1][2].extend(words)
    return [(frozenset(p), c, w) for p, c, w in out]


def entry_text(entries: list[AmendmentEntry], change: Change) -> list[str] | None:
    """The words of the ONE change the note names, or None (fail closed): a change printed on the note's Amendment page,
    under the note's page cell, whose instruction the note's quoted instruction opens. The note's words must open the
    instruction for all its length or for MATCHED words at least (a note may quote on past the instruction into the text
    it gives), and the change opened by more of them than any other is the note's; two opened alike, or a note that quotes
    no instruction, name no one change."""
    page, token, instr = change
    if not instr:
        return None

    def opened(words: list[str]) -> int:
        n = 0
        while n < min(len(words), len(instr)) and words[n] == instr[n]:
            n += 1
        return n

    scored = [(opened(w), w) for pages, cell, w in entries if page in pages and cell == token]
    scored = [(n, w) for n, w in scored if n >= min(MATCHED, len(instr))]
    best = max((n for n, _ in scored), default=0)
    hits = [w for n, w in scored if n == best]
    return hits[0] if len(hits) == 1 else None


def with_cited_text(notes: dict[int, list[Amendment]],
                    entries: list[AmendmentEntry]) -> tuple[dict[int, list[Amendment]], int]:
    """Each note's amended text, extended by the change of the Amendment it names (most notes say `the text above` and
    quote nothing): the Markdown's side of a difference is then checked against the Amendment's own text of THIS change,
    never the whole page and never the block the note governs. A note whose change is not located gets no such text (its
    rows stay unexplained); the count of those notes is returned."""
    missing = 0
    out: dict[int, list[Amendment]] = {}
    for pg, ns in notes.items():
        for pr, am, change, governed in ns:
            entry = entry_text(entries, change) if change is not None else None
            missing += entry is None
            out.setdefault(pg, []).append((pr, am + ([entry] if entry else []), change, governed))
    return out, missing


ANCHOR = 3  # words on each side of a gap that must stand around it in the amended text


def _stands_between(hunk: list[str], texts: list[list[str]], before: list[str], after: list[str]) -> bool:
    """The page's ANCHOR words on each side of the hunk stand consecutively around it in one text: `before`, the hunk's
    words, `after`. With an empty hunk this is a drop (the words around the gap are consecutive); with a Markdown-only hunk
    it is an insertion anchored at its place. One neighbour a side is no place inside a block of tens of lines (kb/Work
    PB6204: `is` and `a` stand around `not` wherever the block says `is a`), so the anchor is the Amendment entry's own
    printed run, ANCHOR words a side. A side with fewer words on the page (its edge) or in the text (the hunk flush with
    the entry's edge) is never anchored: the row stays open for the page review."""
    if len(before) < ANCHOR or len(after) < ANCHOR:
        return False
    window = [*before[-ANCHOR:], *hunk, *after[:ANCHOR]]
    return any(t[i:i + len(window)] == window for t in texts for i in range(len(t) - len(window) + 1))


def _inside(governed: Block | None, md_at: tuple[list[int], int | None, int | None]) -> bool:
    """The difference lies in the block the note governs: every Markdown word of it on the block's lines, or, when the
    Markdown has no word of it (a drop), the gap on the block's edge or inside it (a word beside the gap on its lines)."""
    if governed is None:
        return False
    lo, hi = governed
    lines, before, after = md_at
    if lines:
        return all(lo <= n <= hi for n in lines)
    return any(n is not None and lo <= n <= hi for n in (before, after))


def amendment_accounts_for(notes: list[Amendment], pdf_hunk: list[str], md_hunk: list[str],
                           pdf_ctx: tuple[str | None, str | None], md_ctx: tuple[str | None, str | None],
                           md_at: tuple[list[int], int | None, int | None],
                           md_around: tuple[list[str], list[str]]) -> bool:
    """An amendment note of this page governs the hunk on BOTH sides: the layer's words are a run of what the note says the
    standard printed, and the Markdown's words are a run of the amended text the note says it was corrected to. A run needs
    a neighbouring word or three words (`_run_in`): no page-wide bag of words, and a Markdown word the note does not give
    (`13` for `12`) is no amendment. A side with no words is checked at its place (`_stands_between`): words the Markdown
    dropped need the Markdown's words around the gap consecutive in the amended text, and words the Markdown alone has
    (the printed side empty, so nothing else locates them) need the Markdown's words on each side to stand around them
    there: an inserted run found elsewhere in the entry, or beside its edge, is no amendment. Each side
    of a gap is ANCHOR words (`md_around`), not one neighbour. Before all of it,
    the difference must lie in the block of the Markdown the note governs (`_inside`; `md_at` is the Markdown lines of the
    hunk's words and of the words beside it): a note excuses nothing outside the text it is attached to."""
    for printed, amended, _, governed in notes:
        if not _inside(governed, md_at):
            continue
        if not pdf_hunk:
            if md_hunk and _stands_between(md_hunk, amended, *md_around):
                return True
            continue
        if not _run_in(pdf_hunk, printed, *pdf_ctx):
            continue
        if md_hunk and _run_in(md_hunk, amended, *md_ctx):
            return True
        if not md_hunk and _stands_between([], amended, *md_around):
            return True
    return False


def _run_in(hunk: list[str], texts: list[list[str]], before: str | None, after: str | None) -> bool:
    """The hunk's words are a contiguous run of one text, with a neighbouring word of the page beside it (a text that is
    the hunk itself, or a hunk of three words or more, is specific enough alone)."""
    for t in texts:
        if t == hunk:
            return True
        for i in range(len(t) - len(hunk) + 1):
            if t[i:i + len(hunk)] != hunk:
                continue
            if len(hunk) >= 3:
                return True
            if (before is not None and i > 0 and t[i - 1] == before) or \
               (after is not None and i + len(hunk) < len(t) and t[i + len(hunk)] == after):
                return True
    return False


def entry_accounts_for(entry: Entry, pdf_hunk: list[str], md_hunk: list[str],
                       pdf_ctx: tuple[str | None, str | None], md_ctx: tuple[str | None, str | None]) -> bool:
    """One recorded entry accounts for this hunk: each non-empty side is a run of the entry's own text for that side."""
    if not pdf_hunk and not md_hunk:
        return False
    was, now = entry
    return (not pdf_hunk or _run_in(pdf_hunk, was, *pdf_ctx)) and (not md_hunk or _run_in(md_hunk, now, *md_ctx))


# ---------------------------------------------------------------- table headers and numbered markers (kb/Work PB6135)

HEADER_CELL = re.compile(r"<th[\s>]")
TAG_ONLY = re.compile(r"^</?(?:tr|thead)>$")
SEPARATOR = re.compile(r"^\s*\|\s*:?-")
MARKER = re.compile(r"^(?:\((\d{1,3})\)|(\d{1,3})\.)$")


@dataclasses.dataclass(frozen=True)
class Cell:
    """One header cell as the Markdown places it in the header's grid (rows and columns half-open, a `rowspan` and a
    `colspan` counted) and the alignment keys of its words, in its order."""
    rows: tuple[int, int]
    cols: tuple[int, int]
    keys: tuple[str, ...]


@dataclasses.dataclass(frozen=True)
class HeaderGroup:
    """The Markdown lines `lo` to `hi` of one table header and its cells (`header_cells`; None when its lines do not read
    as a grid of cells, and then no reading of it is excused)."""
    lo: int
    hi: int
    cells: tuple[Cell, ...] | None


def table_header_groups(text: str) -> dict[int, list[HeaderGroup]]:
    """page -> each table header of the page: a run of header lines (a pipe row that the separator row follows, or a line
    with a `<th>` cell), the lines between them only `<tr>`, `</tr>`, `<thead>` tags, with its cells (`header_cells`). A
    header that wraps over several rows is one group: the layer reads a wrapped cell line by line across the columns. A
    `<td>` row is a body row, wherever it stands: the transcription marks a printed header `<th>`."""
    spans: dict[int, list[list[int]]] = {}
    lines = text.splitlines()
    page = None
    open_group: list[int] | None = None
    for no, line in enumerate(lines, 1):
        m = PAGE_HEADING.match(line)
        if m:
            page, open_group = int(m.group(1)), None
            continue
        s = line.strip()
        header = bool(HEADER_CELL.search(s)) or (s.startswith("|") and no < len(lines) and bool(SEPARATOR.match(lines[no])))
        if header and page:
            if open_group is None:
                open_group = [no, no]
                spans.setdefault(page, []).append(open_group)
            else:
                open_group[1] = no
        elif s and not TAG_ONLY.match(s):
            open_group = None
    return {p: [HeaderGroup(lo, hi, header_cells(lines[lo - 1:hi])) for lo, hi in groups] for p, groups in spans.items()}


HTML_CELL = re.compile(r"<(t[hd])\b([^>]*)>(.*?)</\1\s*>", re.S | re.I)
ROW_TAG = re.compile(r"</?tr\b[^>]*>", re.I)
SPAN_ATTR = re.compile(r"""\b(rowspan|colspan)\s*=\s*["']?(\d+)""", re.I)


def header_cells(lines: list[str]) -> tuple[Cell, ...] | None:
    """The cells of a header's Markdown lines placed in their grid: a pipe row is one grid row, its cells split at the pipes;
    HTML rows are split at `<tr>`/`</tr>`, each `<th>`/`<td>` cell taking the next free column of its row and holding the
    rows and columns its `rowspan` and `colspan` name (the HTML table model). None when the lines mix the two forms or hold
    text outside a cell: the header's grid is then not known."""
    if all(line.strip().startswith("|") for line in lines):
        cells = []
        for r, line in enumerate(lines):
            parts = line.strip().strip("|").split("|")
            cells.extend(Cell((r, r + 1), (c, c + 1), tuple(_cell_keys(p))) for c, p in enumerate(parts))
        return tuple(cells)
    text = "\n".join(lines)
    if "|" in HTML_CELL.sub("", text) or words_of_markdown(ROW_TAG.sub(" ", HTML_CELL.sub(" ", text))):
        return None
    rows: list[list[tuple[int, int, list[str]]]] = [[]]
    for piece in re.split(r"(</?tr\b[^>]*>)", text, flags=re.I):
        if ROW_TAG.fullmatch(piece.strip()) and piece.strip():
            if rows[-1]:
                rows.append([])
            continue
        for m in HTML_CELL.finditer(piece):
            spans = {k.lower(): int(v) for k, v in SPAN_ATTR.findall(m.group(2))}
            rows[-1].append((spans.get("rowspan", 1), spans.get("colspan", 1), _cell_keys(m.group(3))))
    taken: set[tuple[int, int]] = set()
    cells: list[Cell] = []
    for r, row in enumerate(rows):
        c = 0
        for rowspan, colspan, keys in row:
            while (r, c) in taken:
                c += 1
            taken.update((r + dr, c + dc) for dr in range(rowspan) for dc in range(colspan))
            cells.append(Cell((r, r + rowspan), (c, c + colspan), tuple(keys)))
            c += colspan
    return tuple(cells)


def _cell_keys(content: str) -> list[str]:
    return [k for k in (lite(w) for w in words_of_markdown(content)) if k]


def _header_reading(blocks: list[list], a: list[tuple[str, str]], b: list[tuple[str, str]], line: list[int],
                    groups: list[HeaderGroup], opcodes: list, boxes: list, damaged: dict) -> list[tuple[list, list, int]]:
    """The leftover words that are one table header read in another order. For each header group of the page, the Markdown
    words of the group's lines still unexplained and the text-layer words still unexplained at the group's place (a block
    whose Markdown position lies in the group, or just after it) must be the same words as a bag, and both non-empty. That is
    necessary, not enough: a bag passes any permutation, so a swap of two header cells would pass. The
    header's whole reading must also hold its printed layout (`header_layout_holds`): every word of the header in the layer
    (the leftovers, the words aligned with the header's own words, and the layer's damaged reading of one, `damaged`: the
    Markdown word's id -> the layer word paired with it as OCR-NOISE, read at the Markdown's key) is placed in one cell of the Markdown's grid, each
    cell's words in its order, and the cells where the grid puts them on the page. Then they are one reading of the header
    (a wrapped cell read line by line across the columns). Words are taken from the blocks; the groups found are returned as
    (layer words, Markdown words, Markdown position). Anything less is no reading: the words stay where they were."""
    where = {id(item): n for n, item in enumerate(b)}
    index = {id(item): n for n, item in enumerate(a)}
    aligned = {j1 + k: i1 + k for tag, i1, i2, j1, j2 in opcodes if tag == "equal" for k in range(j2 - j1)}
    found: list[tuple[list, list, int]] = []
    for g in groups:
        place = [n for n in range(len(b)) if g.lo <= line[n] <= g.hi]
        if not place or g.cells is None:
            continue
        first, last = place[0], place[-1]
        md_words = [x for bl in blocks for x in bl[1] if g.lo <= line[where[id(x)]] <= g.hi]
        pdf_words = [x for bl in blocks if first <= bl[3] <= last + 1 for x in bl[0]]
        if not md_words or not pdf_words or collections.Counter(k for _, k in md_words) != collections.Counter(k for _, k in pdf_words):
            continue
        if [k for c in g.cells for k in c.keys] != [b[n][1] for n in place]:
            continue  # the cells do not hold the header's words as the page reads them: no grid to check against
        reading = [(a[index[id(x)]][1], boxes[index[id(x)]]) for x in pdf_words] + \
                  [(a[aligned[n]][1], boxes[aligned[n]]) for n in place if n in aligned] + \
                  [(b[n][1], boxes[index[id(damaged[id(b[n])])]]) for n in place if id(b[n]) in damaged]
        if not header_layout_holds(g.cells, reading):
            continue
        gone_md, gone_pdf = {id(x) for x in md_words}, {id(x) for x in pdf_words}
        for bl in blocks:
            bl[0] = [x for x in bl[0] if id(x) not in gone_pdf]
            bl[1] = [x for x in bl[1] if id(x) not in gone_md]
        found.append((pdf_words, md_words, first))
    return found


#: The most placements `header_layout_holds` tries before it gives up (fails closed): a header is a few dozen words.
LAYOUT_BUDGET = 200_000


def header_layout_holds(cells: tuple[Cell, ...], reading: list[tuple[str, tuple | None]]) -> bool:
    """The layer's words of a header, each (key, box), are the Markdown's cells as printed: each word is
    placed in one cell so that
      * each cell's words, in the page's reading order (printed line by printed line, top to bottom, each line left to
        right), are the cell's words in the cell's order: the layer's reading is an interleaving of the cells' word runs,
        every printed line taking them in column order;
      * two cells the grid puts in columns that do not overlap stand in that order on the page: each word of the left one
        left of each word of the right one (their horizontal centres);
      * two cells whose columns overlap stand in their rows' order: each word of the upper one above each word of the lower.
    A word with no box (a word the reading joined) fails it, as does a search past `LAYOUT_BUDGET`. So a swap of two cells,
    a word of one cell read in another, or a cell's words in another order is no reading of the header."""
    if any(box is None for _, box in reading) or sum(len(c.keys) for c in cells) != len(reading):
        return False
    lines = printed_lines([box for _, box in reading])
    order = sorted(range(len(reading)), key=lambda i: (lines[i], reading[i][1][0]))
    xc = [(box[0] + box[2]) / 2 for _, box in reading]
    yc = [(box[1] + box[3]) / 2 for _, box in reading]
    placed: list[list[int]] = [[] for _ in cells]
    budget = [LAYOUT_BUDGET]

    def fits(c: int, i: int) -> bool:
        for d, words in enumerate(placed):
            if d == c or not words:
                continue
            p, q = cells[c], cells[d]
            if p.cols[1] <= q.cols[0]:
                ok = all(xc[i] < xc[j] for j in words)
            elif q.cols[1] <= p.cols[0]:
                ok = all(xc[j] < xc[i] for j in words)
            elif p.rows[1] <= q.rows[0]:
                ok = all(yc[i] < yc[j] for j in words)
            elif q.rows[1] <= p.rows[0]:
                ok = all(yc[j] < yc[i] for j in words)
            else:
                ok = False  # two cells of one grid place: no grid
            if not ok:
                return False
        return True

    def place(n: int) -> bool:
        budget[0] -= 1
        if budget[0] < 0:
            return False
        if n == len(order):
            return True
        i = order[n]
        for c, cell in enumerate(cells):
            k = len(placed[c])
            if k < len(cell.keys) and cell.keys[k] == reading[i][0] and fits(c, i):
                placed[c].append(i)
                if place(n + 1):
                    return True
                placed[c].pop()
        return False

    return place(0)


def printed_lines(boxes: list[tuple[float, float, float, float]]) -> list[int]:
    """The printed line of each box, numbered top to bottom: boxes whose vertical centres lie within half a word's height
    of the line's first box are one line (an OCR layer's baseline jitters by a point or two; a line is twelve)."""
    order = sorted(range(len(boxes)), key=lambda i: (boxes[i][1] + boxes[i][3]) / 2)
    out = [0] * len(boxes)
    line, top = -1, None
    for i in order:
        y, h = (boxes[i][1] + boxes[i][3]) / 2, boxes[i][3] - boxes[i][1]
        if top is None or y - top > h / 2:
            line, top = line + 1, y
        out[i] = line
    return out


#: Words after a marker that must be the same on the print and the Markdown for the two to number the same text.
NUMBERED_TEXT = 3


def proven_renumberings(md: dict[int, list[tuple[str, bool, int]]], pdf: dict[int, list[str]]) -> dict[int, tuple[int, int]]:
    """Markdown line of a rule or footnote marker -> (its number, the number the print gives the text it numbers), for each
    marker whose higher number the whole series proves is a renumbering (kb/Work PB6209: the evidence runs across pages,
    not within one).

    A marker is the first word of a Markdown line outside a figure, of the shape `(n)` or `n.` (`_marker`). The markers of a
    shape form a series in the document's order; a marker numbered 1 starts one. A marker is proven when
      * its series is consecutive from its 1 to it, across every page between (a marker that is not the one before it plus
        one breaks the series until the next 1: no later number of it is evidence);
      * the print numbers the same text (`_counterpart`: the one print marker of the page followed by the Markdown's next
        `NUMBERED_TEXT` words) by a number lower than the Markdown's;
      * its offset (Markdown number less print number) is at least the offset of the series' last marker with a print
        counterpart (0 at the series' 1, where the print's series starts too), and exceeds it by no more than the series'
        markers between the two that have none: an Amendment's insertion is a marker the print does not number, and each
        one moves every later marker up by one.
    The Markdown's number is then its place in the series and the print's its place in the print: the difference is the
    insertions, whose own text other rows explain. A page the measure did not read gives no counterpart."""
    proven: dict[int, tuple[int, int]] = {}
    series: dict[str, dict] = {}
    for page in sorted(md):
        words = [(w, f, ln) for w, f, ln in md[page] if lite(w)]
        layer = [w for w in pdf.get(page, []) if lite(w)]
        seen_lines: set[int] = set()
        for n, (w, figure, ln) in enumerate(words):
            if ln in seen_lines:
                continue
            seen_lines.add(ln)
            mark = None if figure else _marker(w)
            if mark is None:
                continue
            shape, number = mark
            s = series.get(shape)
            if number == 1:
                s = series[shape] = {"md": 1, "offset": 0, "between": 0, "broken": False}
            elif s is None or s["broken"] or number != s["md"] + 1:
                series[shape] = {"md": number, "offset": None, "between": 0, "broken": True}
                continue
            s["md"] = number
            printed_no = _counterpart(shape, [fold(x) for x, _, _ in words[n + 1:n + 1 + NUMBERED_TEXT]], layer)
            if printed_no is None:
                s["between"] += 1
                continue
            offset = number - printed_no
            if offset > 0 and s["offset"] is not None and s["offset"] <= offset <= s["offset"] + s["between"]:
                proven[ln] = (number, printed_no)
            s["offset"], s["between"] = offset, 0
    return proven


def _counterpart(shape: str, numbered: list[str], layer: list[str]) -> int | None:
    """The number of the one print marker of `shape` whose next words are `numbered` (the Markdown's next `NUMBERED_TEXT`
    words, each compared under the OCR's known confusions, `fold`: the print's `identifier-l,` is the Markdown's
    `identifier-1,`), or None when no print marker, or more than one, numbers that text."""
    if len(numbered) < NUMBERED_TEXT:
        return None
    found = [m[1] for i, w in enumerate(layer) if (m := _marker(w)) is not None and m[0] == shape
             and [fold(x) for x in layer[i + 1:i + 1 + NUMBERED_TEXT]] == numbered]
    return found[0] if len(found) == 1 else None


def _renumbered_hunks(opcodes: list, a: list[tuple[str, str]], b: list[tuple[str, str]], line: list[int], lex: Lexicon,
                      proven: dict[int, tuple[int, int]]) -> dict[int, int]:
    """opcode index -> the offset, for each hunk of the page that is renumbered markers (`_renumbering`) with the words on
    each side of it (the aligned word before and after) equal on the print and the Markdown, and every marker of it proven
    by its series (`proven_renumberings`: the Markdown marker's line is proven, at the print number this hunk reads). The
    in-page evidence alone (one offset, seen twice on the page) is no proof: a renumbering that is wrong on the page after
    an Amendment's insertion reads the same on its own page."""
    found: dict[int, int] = {}
    for n, (tag, i1, i2, j1, j2) in enumerate(opcodes):
        if tag != "replace":
            continue
        shapes = _renumbering(a[i1:i2], b[j1:j2], lex)
        sides = (a[i1 - 1][1] if i1 > 0 else None, a[i2][1] if i2 < len(a) else None)
        around = (b[j1 - 1][1] if j1 > 0 else None, b[j2][1] if j2 < len(b) else None)
        if not shapes or None in sides or sides != around:
            continue
        pairs = [((_marker(m[0])[1], _marker(p[0])[1]), line[j1 + k]) for k, (p, m) in enumerate(zip(a[i1:i2], b[j1:j2]))
                 if _marker(m[0])]
        if all(proven.get(ln) == numbers for numbers, ln in pairs):
            found[n] = max(shapes.values())
    return found


def _marker(word: str) -> tuple[str, int] | None:
    """A numbered marker as printed: (its shape, its number); `(3)` is ("()", 3) and `8.` is (".", 8)."""
    m = MARKER.match(word)
    if m is None:
        return None
    return ("()", int(m.group(1))) if m.group(1) is not None else (".", int(m.group(2)))


def _renumbering(pa: list[tuple[str, str]], mb: list[tuple[str, str]], lex: Lexicon) -> dict[str, int] | None:
    """shape -> the one positive offset by which the Markdown's markers exceed the print's, when the hunk is markers and
    nothing else but the layer's damage of a well-formed word: the same count of words on both sides, in order, each pair a
    marker of the same shape (the Markdown's number higher, by the same amount for the shape) or an OCR-NOISE pair
    (`literal-l.` for `literal-1.`). None otherwise: a word that is another word is a different difference."""
    if not pa or len(pa) != len(mb):
        return None
    offsets: dict[str, set[int]] = {}
    for (pw, _), (mw, _) in zip(pa, mb):
        p, m = _marker(pw), _marker(mw)
        if p is None and m is None:
            if is_noise_pair(pw, mw, lex):
                continue
            return None
        if p is None or m is None or p[0] != m[0]:
            return None
        offsets.setdefault(p[0], set()).add(m[1] - p[1])
    if not offsets or any(len(d) != 1 or min(d) <= 0 for d in offsets.values()):
        return None
    return {shape: next(iter(d)) for shape, d in offsets.items()}


# ---------------------------------------------------------------- the printed indent of a table row (kb/Work PB6135)

INDENT_UNIT = "&nbsp;"
#: The printed columns a row's measured indent may differ from its Markdown indent and still be the same column: half
#: of one (the OCR's word edges jitter by a point or two; a column of these tables is five to six points).
INDENT_TOLERANCE = 0.5
#: The column widths, in points, a table's fit may find: outside them the fit read no column grid (a few rows at one
#: indent, or a word the alignment placed in another table), and the table's rows are not measured.
PITCH = (4.0, 9.0)


def table_indents(text: str) -> dict[int, dict[int, tuple[int, int]]]:
    """page -> Markdown line -> (its table, its indent), for each body row of a pipe table that sets its hierarchy by
    indent: a table any body row of which opens its first cell with `&nbsp;` (the transcription's one printed column;
    the summary-of-elements and summary-of-differences tables, kb/Work PB6051). The header row (the one the separator row
    follows) and a row whose first cell holds no word are none of it. A table's id is its first line."""
    out: dict[int, dict[int, tuple[int, int]]] = {}
    lines = text.splitlines()
    page, table, rows = None, None, []

    def close():
        if rows and any(n > 0 for _, n in rows):
            out.setdefault(page, {}).update((no, (table, n)) for no, n in rows)
        rows.clear()

    for no, line in enumerate(lines, 1):
        m = PAGE_HEADING.match(line)
        if m or not line.startswith("|"):
            close()
            table = None
            if m:
                page = int(m.group(1))
            continue
        if table is None:
            table = no
        if SEPARATOR.match(line) or (no < len(lines) and SEPARATOR.match(lines[no])):
            continue
        cell = line[1:].split("|")[0]
        lead = re.match(r"\s*((?:&nbsp;)*)", cell).group(1)
        words = words_of_markdown(cell)
        if any(lite(w) for w in words):
            # a row whose cell opens with a mark of no letter or digit (`" ( ) . , ; space`, `: (colon)`) has no aligned
            # word at its left edge: its indent is not measured (a negative indent says so)
            rows.append((no, len(lead) // len(INDENT_UNIT) if lite(words[0]) else -1))
    close()
    return out


def indent_rows(indents: dict[int, tuple[int, int]], b: list, line: list[int], placed: dict[int, tuple]) -> list[dict]:
    """The rows of this page's indented tables (`table_indents`) whose printed indent is not their Markdown indent. A row's
    printed left edge is the box of the layer word the diff aligned with the row's first Markdown word (`placed`: Markdown
    word index -> its layer word's box; a word the layer damaged is placed at its damaged reading). Per table, the column
    grid is fitted from the rows themselves (the median slope over every two rows of different indent, the median offset:
    one row read wrong moves neither), and a row more than `INDENT_TOLERANCE` columns from its Markdown indent is an INDENT
    row, for a reader of the page. A table with fewer than three measured rows, or one indent only, or a fitted column
    outside `PITCH` is not measured; its rows are counted (`INDENT-UNMEASURED` rows), never passed as agreeing."""
    first: dict[int, int] = {}
    for j, ln in enumerate(line):
        if ln in indents and ln not in first:
            first[ln] = j
    tables: dict[int, list[tuple[int, int, float | None, int]]] = {}
    for ln, (table, n) in indents.items():
        j = first.get(ln)
        box = placed.get(j) if j is not None and n >= 0 else None
        tables.setdefault(table, []).append((ln, n, box[0] if box else None, j if j is not None else -1))
    out: list[dict] = []

    def row(cls: str, reason: str, ln: int, j: int, printed_: str, n: int) -> dict:
        words = " ".join(w for w, _ in b[j:j + 3]) if j >= 0 else ""
        return {"class": cls, "reason": reason, "pdf": f"{printed_}: {words}", "md": f"column {n}: {words}", "line": ln,
                "words": [0, 0]}

    for rows in tables.values():
        pts = [(n, x) for _, n, x, _ in rows if x is not None]
        slopes = [(x2 - x1) / (n2 - n1) for k, (n1, x1) in enumerate(pts) for n2, x2 in pts[k + 1:] if n2 != n1]
        pitch = sorted(slopes)[len(slopes) // 2] if slopes else 0.0
        if len(pts) < 3 or not PITCH[0] <= pitch <= PITCH[1]:
            out.extend(row("INDENT-UNMEASURED", "an indented table whose column grid the layer gives no fit for", ln, j,
                           "not measured", n) for ln, n, _, j in rows)
            continue
        offsets = sorted(x - n * pitch for n, x in pts)
        base = offsets[len(offsets) // 2]
        for ln, n, x, j in rows:
            if x is None:
                out.append(row("INDENT-UNMEASURED", "the row's first word has no aligned layer word (or the row opens "
                               "with a mark of no letter)", ln, j, "not measured", n))
            elif abs((x - base) / pitch - n) > INDENT_TOLERANCE:
                out.append(row("INDENT", "the row's printed indent is not its Markdown indent", ln, j,
                               f"column {round((x - base) / pitch)}", n))
    return out


# ---------------------------------------------------------------- the diff

def clip(text: str, limit: int = 120) -> str:
    """A record keeps the head of a long difference; `words` carries its full size."""
    return text if len(text) <= limit else text[:limit] + " ..."


#: Where `join_line_end_hyphens` joined a printed line end's hyphen to the next line's word: the join is no letter or digit
#: (the alignment key never sees it), and `explain_spelling` reads it as the hyphen kept or dropped.
JOIN = "\U000F0200"


def join_line_end_hyphens(words: list[str], keys: set[str]) -> list[str]:
    """`copy-` `ing` at a line end is the Markdown's `copying` (or its `data-name-` `1` the Markdown's `data-name-1`): join
    the two when the joined word is one the page has, the printed hyphen held as `JOIN`, so the joined word is the
    Markdown's word with the hyphen dropped (a soft hyphen) or kept (`LINE-END-HYPHEN`), never a hyphen silently lost."""
    out: list[str] = []
    i = 0
    while i < len(words):
        w = words[i]
        if w.endswith("-") and len(w) > 2 and i + 1 < len(words) and lite(w[:-1] + words[i + 1]) in keys:
            out.append(w[:-1] + JOIN + words[i + 1])
            i += 2
        else:
            out.append(w)
            i += 1
    return out


def join_leaders(words: list[str]) -> list[str]:
    """A dot leader whose first dot the layer reads on the word before it (`Function.` `.....`, `Association.` `.` `.`):
    the leader's words of dots only are joined to that word, so its dots meet the `LEADER` rule there instead of leaving
    the word with one dot the print sets as no period. A leader after a word that took none of its dots (`Function`
    `.....`) stays apart: words of no letter or digit are never aligned, and the word is the Markdown's as it stands."""
    out: list[str] = []
    for w in words:
        if out and set(w) == {"."} and out[-1].endswith(".") and any(c.isalnum() for c in out[-1]):
            out[-1] += w
        else:
            out.append(w)
    return out


def printed(word: str) -> str:
    """A text-layer word as the page prints it: a line-end join shows its hyphen."""
    return word.replace(JOIN, "-")


def _alnum(word: str) -> str:
    return re.sub(r"[^A-Za-z0-9]", "", _plain(word))


#: The Unicode compatibility ligatures (U+FB00 to U+FB06: ff, fi, fl, ffi, ffl, long st, st) a typeset layer prints as one
#: glyph; their NFKC form is the letters.
LIGATURE_GLYPHS = re.compile("[ﬀ-ﬆ]")
#: A page reference an index or contents line ends in (`149`, `149,`).
PAGE_NUMBER = re.compile(r"^\d+[,.;]?$")

#: The explained spellings, each its own class so a reader can audit it (kb/Work PB6135), most specific first: a
#: word that needs two rules takes the class of the first listed and names both in its reason.
SPELLING_RULES = {
    "LINE-END-HYPHEN": "a hyphen printed at a line end, kept by the Markdown where a soft hyphen cannot stand: beside a digit, "
                       "or in a word of the Markdown's own vocabulary (the hyphenated form spelled at least twice and more "
                       "often than the joined form, or a compound whose joined form the Markdown never spells and whose "
                       "continuation is a word of its own)",
    "LEADER": "a dot leader run into the word (an index or contents line's dots against its page number or its entry)",
    "LIGATURE": "a compatibility ligature (U+FB00 to U+FB06) whose NFKC form is the Markdown's letters",
}


def explain_spelling(p: str, m: str, lex: Lexicon | None) -> tuple[str, str] | None:
    """(class, reason) for an aligned pair spelled differently, or None when they are the same word as printed (a soft
    hyphen the layer joined). The class is one of `SPELLING_RULES` when those rules alone make the PDF word the Markdown's,
    else PUNCT (punctuation) or CASE (letter case), which no rule explains:
      LIGATURE         each U+FB00-U+FB06 glyph of the PDF word replaced by its NFKC letters;
      LINE-END-HYPHEN  the PDF word's line-end join (`JOIN`) read as the hyphen it prints, where the Markdown keeps it and a
                       soft hyphen cannot stand there (`kept_hyphen`); the join read as no hyphen (a soft hyphen) is the
                       same word, as before this rule;
      LEADER           a run of dots on one edge of one side only: two dots or more (`Association..`, 1985's leaders), or
                       dots before a page number (`.149`, 2002's index: the leader's last dot touches the number)."""
    rules: list[str] = []
    q = LIGATURE_GLYPHS.sub(lambda g: unicodedata.normalize("NFKC", g.group(0)), p)
    if q != p:
        rules.append("LIGATURE")
    if JOIN in q:
        soft, hard = q.replace(JOIN, ""), q.replace(JOIN, "-")
        if hard == m and hard != soft and lex is not None and kept_hyphen(q, lex):
            q = hard
            rules.append("LINE-END-HYPHEN")
        else:
            q = soft
    if q != m and _leader(q, m):
        q = m
        rules.append("LEADER")
    if q == m:
        if not rules:
            return None
        cls = next(c for c in SPELLING_RULES if c in rules)
        return cls, "; ".join(SPELLING_RULES[c] for c in SPELLING_RULES if c in rules)
    if _alnum(q) != _alnum(m):
        return "CASE", "same letters, different case"
    if JOIN in p and printed(LIGATURE_GLYPHS.sub(lambda g: unicodedata.normalize("NFKC", g.group(0)), p)) == m:
        return "PUNCT", "a hyphen printed at a line end the Markdown keeps, in a word its vocabulary does not hold"
    return "PUNCT", "same letters, different punctuation"


def kept_hyphen(q: str, lex: Lexicon) -> bool:
    """A line-end hyphen (`JOIN` in `q`) the Markdown keeps is the printed hyphen, not a soft one, when a soft hyphen cannot
    stand there (kb/Work PB6764: the 2002 PUNCT/CASE page review's TOOL rows):
      * a digit on either side of it: a typesetter hyphenates a word of letters only, so `0250-` `02A8,` (a code-point
        range) and `data-name-` `1` keep their hyphen;
      * the Markdown spells the hyphenated word at least twice and more often than the joined word (`file-name-1` 248
        times, the print's own `filename-1` twice);
      * a compound the Markdown spells once: the joined word never spelled, and the continuation a word of three letters
        or more the Markdown spells on its own (`general-` `purpose`, `cross-` `reference`). A soft hyphen splits a word
        whose joined form is a word (`char-` `acter`, `character` spelled 1,425 times), so it never meets this."""
    before, _, after = q.partition(JOIN)
    if before[-1:].isdigit() or after[:1].isdigit():
        return True
    hard, soft = lexkey(q.replace(JOIN, "-")), lexkey(q.replace(JOIN, ""))
    if lex.count[hard] >= 2 and lex.count[hard] > lex.count[soft]:
        return True
    continuation = lexkey(after).split("-")[0]
    return lex.count[soft] == 0 and len(continuation) >= 3 and continuation.isalpha() and lex.present(continuation)


def _leader(q: str, m: str) -> bool:
    for x, y in ((q, m), (m, q)):
        if len(x) <= len(y):
            continue
        extra = len(x) - len(y)
        if x.endswith(y) and set(x[:extra]) == {"."} and (extra >= 2 or PAGE_NUMBER.match(y)):
            return True
        if x.startswith(y) and set(x[len(y):]) == {"."} and extra >= 2:
            return True
    return False


def exact_differences(pw: list[str], mw: list[str], line: list[int], lex: Lexicon | None = None) -> list[dict]:
    """The words that align (same letters and digits) and are not spelled the same: an explained spelling (`explain_spelling`:
    LIGATURE, LEADER, LINE-END-HYPHEN), or punctuation (PUNCT) or letter case (CASE) no rule explains. Consecutive words of
    one class and one reason on one line are one record."""
    rows: list[dict] = []
    for p, m, ln in zip(pw, mw, line):
        if p == m:
            continue
        explained = explain_spelling(p, m, lex)
        if explained is None:
            continue
        cls, reason = explained
        if rows and rows[-1]["class"] == cls and rows[-1]["reason"] == reason and rows[-1]["line"] == ln:
            rows[-1]["pdf"] += " " + printed(p)
            rows[-1]["md"] += " " + m
            rows[-1]["words"] = [rows[-1]["words"][0] + 1, rows[-1]["words"][1] + 1]
        else:
            rows.append({"class": cls, "reason": reason, "pdf": printed(p), "md": m, "line": ln, "words": [1, 1]})
    for r in rows:
        r["pdf"], r["md"] = clip(r["pdf"]), clip(r["md"])
    return rows


def _longest_run(x: list[str], y: list[str]) -> tuple[int, int, int]:
    """The longest contiguous run of equal items of x and y: (length, start in x, start in y)."""
    best = (0, 0, 0)
    for i in range(len(x)):
        for j in range(len(y)):
            n = 0
            while i + n < len(x) and j + n < len(y) and x[i + n] == y[j + n]:
                n += 1
            if n > best[0]:
                best = (n, i, j)
    return best


def classify_page(pdf: list[str], md: list[tuple[str, bool, int]], entries: list[Entry], lex: Lexicon,
                  removed: bool = False, amendments: list[Amendment] | None = None,
                  headers: list[HeaderGroup] | None = None, typeset: bool = False,
                  proven: dict[int, tuple[int, int]] | None = None,
                  indents: dict[int, tuple[int, int]] | None = None) -> list[dict]:
    """The residual differences of one page, each a record {class, reason, pdf, md, line, words}.

    `typeset` is a page whose layer is typeset, not OCR (`Run.converted`): its spacing is the print's, so words the
    Markdown joins or splits against it (`thatTYPEDEF` for the printed `that TYPEDEF`, 2002 p105) are a difference, never
    the layer's spacing noise.
    `amendments` is the page's `amendment_notes`: a hunk one of them governs is AMENDMENT-APPLIED.
    `headers` is the page's `table_header_groups`: header words the layer reads in another order, as the header's printed
    layout holds them, are TABLE-HEADER.
    `proven` is the document's `proven_renumberings`: a marker hunk it proves is FOOTNOTE-RENUMBERED.
    `indents` is the page's `table_indents`: a row printed at another indent is INDENT (`indent_rows`).
    `removed` is a page whose printed content the transcription deliberately holds elsewhere (the base index, PDF pages
    807 to 819, replaced by Amendment 2's: Errata C337): its text-layer words are CORRECTION."""
    import difflib  # noqa: PLC0415
    md_keys = {lite(w) for w, _, _ in md}
    joined = [w for w in join_line_end_hyphens(join_leaders(pdf), md_keys) if lite(w)]
    a = [(w.replace(JOIN, ""), lite(w)) for w in joined]  # a line-end join read as a soft hyphen, except by the spelling rules
    boxes = [box_of(w) for w in joined]
    keep = [i for i, (w, _, _) in enumerate(md) if lite(w)]
    b = [(md[i][0], lite(md[i][0])) for i in keep]
    figure = [md[i][1] for i in keep]
    line = [md[i][2] for i in keep]
    sm = difflib.SequenceMatcher(None, [k for _, k in a], [k for _, k in b], autojunk=False)
    rows: list[dict] = []

    def emit(cls: str, reason: str, pw: list[tuple[str, str]], mw: list[tuple[str, str]], j: int, src=None, shown=None) -> None:
        ln = line[min(j, len(line) - 1)] if line else 0
        sp, sm_ = shown if shown is not None else (pw, mw)  # the excerpt is the whole aligned block, not what is left of it
        row = {"class": cls, "reason": reason, "pdf": clip(" ".join(w for w, _ in sp)),
               "md": clip(" ".join(w for w, _ in sm_)), "line": ln, "words": [len(pw), len(mw)]}
        if src is not None:
            row["_src"] = src  # the whole differing block with its neighbours, for the second reading (arbitrate_rows)
        rows.append(row)

    blocks: list[list] = []  # [left_p, left_m, figure, j]: what a differing block still owes after the tolerated readings
    damaged: dict[int, tuple[str, str]] = {}  # a Markdown word's id -> the layer word paired with it as its damaged reading
    opcodes = sm.get_opcodes()
    renumbered = _renumbered_hunks(opcodes, a, b, line, lex, proven or {})
    for op, (tag, i1, i2, j1, j2) in enumerate(opcodes):
        if tag == "equal":
            rows.extend(exact_differences(joined[i1:i2], [w for w, _ in b[j1:j2]], line[j1:j2], lex))
            continue
        pa, mb = list(a[i1:i2]), list(b[j1:j2])
        src = ([k for _, k in pa], [k for _, k in mb], [k for _, k in a[max(0, i1 - 2):i1]], [k for _, k in a[i2:i2 + 2]],
               [k for _, k in b[max(0, j1 - 2):j1]], [k for _, k in b[j2:j2 + 2]])
        fig = any(figure[j1:j2]) or (j2 == j1 and j1 < len(figure) and figure[j1])
        if removed and pa and not mb:
            emit("CORRECTION", "printed content held elsewhere by a recorded correction", pa, mb, j1)
            continue
        pdf_hunk, md_hunk = [fold(w) for w, _ in pa], [fold(w) for w, _ in mb]
        pdf_ctx = (fold(a[i1 - 1][0]) if i1 > 0 else None, fold(a[i2][0]) if i2 < len(a) else None)
        md_ctx = (fold(b[j1 - 1][0]) if j1 > 0 else None, fold(b[j2][0]) if j2 < len(b) else None)
        if any(entry_accounts_for(e, pdf_hunk, md_hunk, pdf_ctx, md_ctx) for e in entries):
            emit("CORRECTION", "a ledger pair or correction note of this page accounts for this hunk", pa, mb, j1)
            continue
        md_at = (line[j1:j2], line[j1 - 1] if j1 > 0 else None, line[j2] if j2 < len(line) else None)
        md_around = ([fold(w) for w, _ in b[max(0, j1 - ANCHOR):j1]], [fold(w) for w, _ in b[j2:j2 + ANCHOR]])
        if amendments and amendment_accounts_for(amendments, pdf_hunk, md_hunk, pdf_ctx, md_ctx, md_at, md_around):
            emit("AMENDMENT-APPLIED", "an Amendment's text applied in place (the page's CORRECTED note quotes the printed words)", pa, mb, j1)
            continue
        if op in renumbered:
            emit("FOOTNOTE-RENUMBERED", f"the Markdown numbers the marker {renumbered[op]} higher than the print, the words beside it equal", pa, mb, j1)
            continue
        left_p, left_m, paired = list(pa), list(mb), []
        for item in list(pa):  # the asymmetric pairing: the PDF word damaged, the Markdown word well-formed
            for cand in left_m:
                if is_noise_pair(item[0], cand[0], lex):
                    left_p.remove(item)
                    left_m.remove(cand)
                    paired.append((item, cand))
                    break
        damaged.update((id(m), p) for p, m in paired)
        if paired:
            emit("OCR-NOISE", "the layer's damaged reading of a well-formed word", [p for p, _ in paired], [m for _, m in paired], j1)
        strays = [x for x in left_p if is_stray(x[0], lex)]
        if strays:
            emit("OCR-NOISE", "stray text-layer mark", strays, [], j1)
            left_p = [x for x in left_p if x not in strays]
        if not typeset and left_p and left_m and "".join(k for _, k in left_p) == "".join(k for _, k in left_m):
            emit("OCR-NOISE", "joined or split by the layer's spacing", left_p, left_m, j1)
            continue
        if left_p or left_m:
            blocks.append([left_p, left_m, fig, j1, src, (pa, mb)])

    # a table header read in another order is that reading, whole, before the generic moved-run pairing sees part of it
    for pw, mw, at in _header_reading(blocks, a, b, line, headers or [], opcodes, boxes, damaged):
        emit("TABLE-HEADER", "the header's words, read by the layer in another order than the Markdown's cells", pw, mw, at)

    # words that moved as a matched block: a run of two or more words left over on both sides, in another place (two
    # columns, a table read by column). A single word that is gone in one place and appears in another is not a move:
    # it is two differences (a dropped `not` against a gained one).
    while True:
        best = (1, None, None, 0, 0)
        for x, bx in enumerate(blocks):
            for y, by in enumerate(blocks):
                n, i, j = _longest_run([k for _, k in bx[0]], [k for _, k in by[1]])
                if n > best[0]:
                    best = (n, x, y, i, j)
        n, x, y, i, j = best
        if x is None:
            break
        moved_p, moved_m = blocks[x][0][i:i + n], blocks[y][1][j:j + n]
        blocks[x][0] = blocks[x][0][:i] + blocks[x][0][i + n:]
        blocks[y][1] = blocks[y][1][:j] + blocks[y][1][j + n:]
        emit("OCR-NOISE", "a run the layer reads in another order", moved_p, moved_m, blocks[y][3])

    pdf_only = collections.Counter(k for left_p, _, _, _, _, _ in blocks for _, k in left_p)
    for left_p, left_m, fig, j, src, shown in blocks:
        if not left_p and not left_m:
            continue
        if fig:
            emit("FIGURE", "inside a drawn figure", left_p, left_m, j, shown=shown)
        elif not left_p and all(pdf_only[k] for _, k in left_m):
            emit("UNEXPLAINED", "a single word moved: gone at one place, present at another", left_p, left_m, j, src, shown=shown)
        elif not left_p:
            emit("UNCOVERED", "Markdown words the text layer lacks", left_p, left_m, j, src, shown=shown)
        elif not left_m:
            emit("UNEXPLAINED", "text layer has words the Markdown lacks", left_p, left_m, j, src, shown=shown)
        else:
            emit("UNEXPLAINED", "a different word", left_p, left_m, j, src, shown=shown)
    if indents:
        index = {id(item): n for n, item in enumerate(a)}
        placed = {j1 + k: boxes[i1 + k] for tag, i1, i2, j1, j2 in opcodes if tag == "equal" for k in range(j2 - j1)}
        placed.update((j, boxes[index[id(damaged[id(item)])]]) for j, item in enumerate(b) if id(item) in damaged)
        rows.extend(indent_rows(indents, b, line, {j: x for j, x in placed.items() if x is not None}))
    return rows


# ---------------------------------------------------------------- the second reading (tesseract)

TESSERACT_DEFAULT = "C:/Program Files/Tesseract-OCR/tesseract.exe"
OCR_DPI = 300


def tesseract_exe() -> str:
    found = os.environ.get("WISEOWL_COBOL_TESSERACT") or shutil.which("tesseract") or TESSERACT_DEFAULT
    if not pathlib.Path(found).is_file():
        sys.exit(f"FATAL: tesseract not found ({found}): install Tesseract 5 or set WISEOWL_COBOL_TESSERACT")
    return found


def tesseract_version(exe: str) -> str:
    out = subprocess.run([exe, "--version"], capture_output=True, text=True, encoding="utf-8")
    return (out.stdout or out.stderr).splitlines()[0].strip()


def tesseract_text(pdf: pathlib.Path, page: int, cache: pathlib.Path, exe: str) -> str:
    """Tesseract's reading of the rendered PDF page (300 dpi, --psm 4), cached per page in `cache` (never committed)."""
    import pymupdf  # noqa: PLC0415
    txt = cache / f"p{page}.txt"
    if txt.is_file():
        return txt.read_text(encoding="utf-8")
    cache.mkdir(parents=True, exist_ok=True)
    png = cache / f"p{page}.png"
    with pymupdf.open(pdf) as doc:
        doc[page - 1].get_pixmap(dpi=OCR_DPI).save(png)
    low = getattr(subprocess, "BELOW_NORMAL_PRIORITY_CLASS", 0)
    out = subprocess.run([exe, str(png), "-", "--psm", "4"], capture_output=True, text=True, encoding="utf-8", creationflags=low)
    if out.returncode != 0:
        sys.exit(f"FATAL: tesseract failed on page {page}: {out.stderr.strip()[:300]}")
    png.unlink()
    txt.write_text(out.stdout, encoding="utf-8", newline="\n")
    return out.stdout


def _supports(hunk: list[str], before: list[str], after: list[str], t: list[str]) -> bool:
    """The second reading holds this reading AT THIS PLACE: the hunk's words in order, with the word before or after it
    beside them (a side with no words holds when its two neighbours touch). Positional, never a bag of the page's words."""
    n = len(hunk)
    if n == 0:
        return bool(before and after) and any(t[i] == before[-1] and t[i + 1] == after[0] for i in range(len(t) - 1))
    for i in range(len(t) - n + 1):
        if t[i:i + n] == hunk and ((before and i > 0 and t[i - 1] == before[-1]) or
                                   (after and i + n < len(t) and t[i + n] == after[0])):
            return True
    return False


def _occurs(hunk: list[str], t: list[str]) -> bool:
    return bool(hunk) and any(t[i:i + len(hunk)] == hunk for i in range(len(t) - len(hunk) + 1))


def zero_read_as_o(pdf_hunk: list[str], md_hunk: list[str]) -> bool:
    """The Markdown's number of two or more digits holding a zero (`100`) against the same word with the letter O for each
    zero (`1OO`): a letter inside a run of digits is no word. A lone `0` against `O` is never decided here, by context or
    otherwise: a typewriter face prints the zero and the letter alike, `'Z', '0', '9'` and `'Z', 'O', '9'` read the same, and
    only the glyph tells them apart (the row stays LIKELY-ERROR for a reader of the page)."""
    if len(pdf_hunk) != 1 or len(md_hunk) != 1:
        return False
    pk, mk = pdf_hunk[0], md_hunk[0]
    if not mk.isdigit() or "0" not in mk or pk != mk.replace("0", "o"):
        return False
    return len(mk) >= 2


def arbitrate_rows(rows: list[dict], tess_text: str) -> None:
    """Reclassify the page's UNEXPLAINED and UNCOVERED rows (Markdown words the layer lacks) by a second, independent
    reading (tesseract) of the same page:
      the second reading holds the Markdown's words at that place and not the layer's  -> OCR-ARBITRATED;
      it holds the layer's words and not the Markdown's                                  -> LIKELY-ERROR (the strongest signal;
                                                                for an UNCOVERED row: the second reading, too, has the
                                                                neighbouring words touching, without the Markdown's);
      both or neither                                                                    -> the row keeps its class.
    A reading-order difference is no witness for the layer (a moved single word; Markdown words the layer lacks that the
    second reading has elsewhere on the page): the row keeps its class.
    The row carries the second reading's words around the place as `tesseract`."""
    raw = [w for w in drop_licence_stamp(tess_text.split()) if lite(w)]
    t = [lite(w) for w in raw]
    for r in rows:
        src = r.pop("_src", None)
        if r["class"] not in ("UNEXPLAINED", "UNCOVERED") or src is None:
            continue
        pdf_hunk, md_hunk, pdf_before, pdf_after, md_before, md_after = src
        md_ok = _supports(md_hunk, md_before, md_after, t)
        pdf_ok = _supports(pdf_hunk, pdf_before, pdf_after, t)
        anchor = next((i for i, k in enumerate(t) if md_before and k == md_before[-1]), None)
        if anchor is None:
            anchor = next((i for i, k in enumerate(t) if md_after and k == md_after[0]), None)
        if pdf_ok and not md_ok and (r["reason"].startswith("a single word moved") or
                                     (not pdf_hunk and _occurs(md_hunk, t))):
            pdf_ok = md_ok  # a reading-order difference, not a second witness: the layer's words are absent and the Markdown's
            # are on the page elsewhere (a table read by column); the row keeps its class
        if pdf_ok and not md_ok and zero_read_as_o(pdf_hunk, md_hunk):
            r["class"] = "OCR-NOISE"  # both readers give the letter O for a digit zero of a digit context: the typeface's confusion
            r["reason"] = "both readings give the letter O where the Markdown has the digit zero in a digit context"
        elif md_ok != pdf_ok:
            r["class"] = "OCR-ARBITRATED" if md_ok else "LIKELY-ERROR"
            r["reason"] = ("a second OCR (tesseract) reads the Markdown's words at this place, not the text layer's" if md_ok else
                           "a second OCR (tesseract) reads the text layer's words at this place, not the Markdown's")
        if anchor is not None:
            evidence = " ".join(raw[max(0, anchor - 1):anchor + max(len(md_hunk), len(pdf_hunk)) + 3])
            if not LICENCE_WORDS.search(evidence):  # the purchaser's stamp, however the OCR spelled it, is never kept
                r["tesseract"] = clip(evidence)


# ---------------------------------------------------------------- the readers' verdicts (kb/Work PB6135)

#: The classes a reader's verdict may explain: the rows no rule of this script explains and `--arbitrate` leaves open (every
#: `OPEN` class: the punctuation and case rows were read page by page too, kb/Work PB6135, PB6764).
READ_CLASSES = ("PUNCT", "CASE", "LIKELY-ERROR", "UNEXPLAINED", "UNCOVERED", "INDENT")
#: The verdicts that explain a row: the print agrees with the Markdown and the difference is the layer's or the reading's.
EXPLAINING = {
    "LAYER-ERROR": "the print agrees with the Markdown; the text layer misread it",
    "ORDER": "the same words, read by the layer in another order",
    "TABLE/FIGURE": "a table or figure rendered by design; the printed content is the same",
    "AMENDMENT": "an Amendment or Errata change applied in place under its CORRECTED note",
    "STRUCTURE": "the transcription's own structure or markup, by design (a part heading, a divider, a general format's "
                 "or a table's rendering of the printed words)",
    "SOURCE": "printed content the transcription takes from another recorded source",
}
#: A row a reader found to be a Markdown error: repaired in the Markdown, so it must never be measured again.
REPAIRED = "MD-ERROR"


def row_key(row: dict) -> str:
    """A row's identity for a verdict: a digest of its text-layer words and its Markdown words (the row's own content, as
    recorded). Never its index on the page or its Markdown line, which every edit above it moves."""
    return hashlib.sha256(f"{row['pdf']}\x1f{row['md']}".encode("utf-8")).hexdigest()[:16]


def read_verdicts(path: pathlib.Path) -> list[dict]:
    """The verdict records of an edition: each {page, key, pdf, md, rows, verdict, evidence[, c_numbers]}, `key` the
    `row_key` of the `rows` rows of that page it judges (rows of one content on one page take one verdict). An unknown
    verdict is fatal: a word the script does not know never explains a row."""
    if not path.is_file():
        return []
    records = json.loads(path.read_text(encoding="utf-8"))["records"]
    twice = [k for k, n in collections.Counter((r["page"], r["key"]) for r in records).items() if n > 1]
    if twice:
        sys.exit(f"FATAL: {path.relative_to(REPO)}: one row content judged by two records: {twice[:5]}")
    for r in records:
        if r["verdict"] not in EXPLAINING and r["verdict"] != REPAIRED:
            sys.exit(f"FATAL: {path.relative_to(REPO)}: p{r['page']} key {r['key']}: unknown verdict {r['verdict']!r}")
        if r["verdict"] == "AMENDMENT" and not r.get("c_numbers"):
            sys.exit(f"FATAL: {path.relative_to(REPO)}: p{r['page']} key {r['key']}: an AMENDMENT verdict names no C-number")
    return records


def apply_verdicts(measured: dict[int, list[dict]], records: list[dict]) -> list[str]:
    """Each verdict on a measured page explains the rows it judged: its `rows` rows of the page in a `READ_CLASSES` class
    whose `row_key` is its key become READ-EXPLAINED, carrying the verdict, its evidence (and C-numbers) and the class they
    had (`read_class`). Returned, never dropped: a verdict that matches another number of rows than it judged (a STALE
    verdict: the row changed, went away or multiplied since it was read), and a repaired Markdown error (`REPAIRED`)
    whose row is measured again. A page not measured (`--pages`) checks none of its verdicts."""
    problems: list[str] = []
    for v in records:
        rows = measured.get(v["page"])
        if rows is None:
            continue
        hits = [r for r in rows if r["class"] in READ_CLASSES and row_key(r) == v["key"]]
        if v["verdict"] == REPAIRED:
            if hits:
                problems.append(f"p{v['page']} key {v['key']}: a repaired Markdown error is measured again: "
                                f"pdf=[{v['pdf']}] md=[{v['md']}]")
            continue
        if len(hits) != v["rows"]:
            problems.append(f"p{v['page']} key {v['key']}: STALE verdict {v['verdict']} judged {v['rows']} row(s), the page "
                            f"now has {len(hits)}: pdf=[{v['pdf']}] md=[{v['md']}]")
            continue
        for r in hits:
            r["read_class"], r["class"] = r["class"], "READ-EXPLAINED"
            r["reason"] = f"read against the rendered page: {v['verdict']} ({EXPLAINING[v['verdict']]})"
            r["verdict"], r["evidence"] = v["verdict"], v["evidence"]
            if v.get("c_numbers"):
                r["c_numbers"] = v["c_numbers"]
    return problems


def parse_pages(spec: str, total: int) -> list[int]:
    out: list[int] = []
    for part in spec.split(","):
        lo, _, hi = part.partition("-")
        out.extend(range(int(lo), int(hi or lo) + 1))
    return [p for p in out if 1 <= p <= total]


# ---------------------------------------------------------------- the verdict and the binding to the inputs

def digest(path: pathlib.Path) -> str:
    return hashlib.sha256(path.read_bytes().replace(b"\r\n", b"\n")).hexdigest()


def code_digest(path: pathlib.Path) -> str:
    """The digest of a Python source's CODE, its comments and docstrings removed (comment_history.code_only): what the
    result depends on, so a comment edit leaves the result current."""
    return hashlib.sha256(comment_history.code_only(path, path.read_text(encoding="utf-8")).encode("utf-8")).hexdigest()


def inputs(run: Run) -> dict[str, str]:
    out = {"markdown_sha256": digest(run.markdown), "ledger_sha256": digest(run.ledger),
           "script_sha256": code_digest(pathlib.Path(__file__))}
    if run.converted:  # the page is read by the converter's own rules (text_layer.py): a change there changes the reading
        out["reader_sha256"] = code_digest(pathlib.Path(text_layer.__file__))
    if run.verdicts.is_file():
        out["verdicts_sha256"] = digest(run.verdicts)
    return out


def stale(run: Run, result: dict) -> list[str]:
    """The inputs that changed since the result was written, by name."""
    recorded = result.get("inputs", {})
    return [k.removesuffix("_sha256") for k, v in inputs(run).items() if recorded.get(k) != v]


#: The classes a reader still owes: the rows neither a rule nor a reader's verdict explains (`--require-zero`).
OPEN = ("PUNCT", "CASE", "UNCOVERED", "LIKELY-ERROR", "UNEXPLAINED", "INDENT")


def class_totals(result: dict) -> dict[str, int]:
    """The rows of each class over every measured page of a result."""
    return {c: sum(p["counts"].get(c, 0) for p in result["pages"].values()) for c in CLASSES}


def left_for_a_reader(result: dict) -> int:
    """What a result leaves for a reader: every row of an `OPEN` class and every Amendment entry a note names that was not
    located (its rows have nothing to be checked against). The one count `--require-zero` and the SUITE 85 line's
    transcription term (conformance-suite/harness/suite_status.py, kb/Work PB6791) read."""
    totals = class_totals(result)
    return sum(totals[c] for c in OPEN) + result.get("amendment_entries_not_located", 0)


def verdict(result: dict) -> int:
    """Print the class counts and the verdict line; return `left_for_a_reader(result)`."""
    pages = result["pages"]
    totals = class_totals(result)
    on = sum(1 for p in pages.values() if any(p["counts"].get(c, 0) for c in OPEN))
    print("  " + "  ".join(f"{c}={totals[c]}" for c in CLASSES))
    not_located = result.get("amendment_entries_not_located", 0)
    left = left_for_a_reader(result)
    print(f"=== TEXT LAYER DIFF {result['edition']}: {totals['LIKELY-ERROR']} likely error(s) · {totals['UNEXPLAINED']} "
          f"unexplained · {totals['UNCOVERED']} uncovered · {totals['PUNCT'] + totals['CASE']} punctuation/case no rule "
          f"explains · {totals['INDENT']} indent(s) not as printed ({totals['INDENT-UNMEASURED']} row(s) unmeasured) · "
          f"amendment entry not located: {not_located} · {totals['READ-EXPLAINED']} read-explained · "
          f"left for a reader: {left}, the rows on {on} page(s) ===")
    return left


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--edition", type=int, choices=sorted(RUNS), required=True, help="which edition's transcription to measure")
    ap.add_argument("--pages",help="a range such as 30-40,200: measure these only and print, write nothing")
    ap.add_argument("--check", action="store_true", help="the gate: the committed result is current for its inputs (no PDF needed)")
    ap.add_argument("--require-zero", action="store_true", help="also exit non-zero when anything is left for a reader (a row of an OPEN class, or an Amendment entry "
                         "not located): PB6051's close")
    ap.add_argument("--arbitrate", action="store_true",
                    help="second reading of every UNEXPLAINED and UNCOVERED row by tesseract (needs the PDF and tesseract); the committed result is arbitrated")
    ap.add_argument("--ocr-cache", type=pathlib.Path,
                    help="where tesseract's per-page text is cached (never committed; default TestResults/text-layer-ocr-<edition>)")
    ap.add_argument("--likely", action="store_true", help="with --check: print each LIKELY-ERROR row (page: pdf / md / tesseract)")
    ap.add_argument("--verbose", action="store_true", help="print each UNEXPLAINED record")
    ap.add_argument("--all", action="store_true", help="print every record, not only UNEXPLAINED")
    args = ap.parse_args()
    run = RUNS[args.edition]
    if args.check:
        result = json.loads(run.result.read_text(encoding="utf-8"))
        changed = stale(run, result)
        unexplained = verdict(result)
        if args.likely:
            for pg, page in result["pages"].items():
                for r in page["differences"]:
                    if r["class"] == "LIKELY-ERROR":
                        print(f"p{pg} L{r['line']}: pdf=[{r['pdf']}] md=[{r['md']}] tesseract=[{r.get('tesseract', '')}]")
        if changed:
            print(f"=== TEXT LAYER DIFF {run.edition} STALE: {', '.join(changed)} changed since {run.result.name} was "
                  f"measured; re-run: {run.rerun} ===")
            return 1
        return 1 if (unexplained and args.require_zero) else 0
    if run.pdf is None:
        sys.exit(spec_pdf.absent_message(run.edition))
    text = run.markdown.read_text(encoding="utf-8")
    md = markdown_pages(text)
    total = max(md)
    pages = parse_pages(args.pages, total) if args.pages else list(range(1, total + 1))
    pdf = pdf_pages(run, pages)
    ledger, notes, amended = ledger_entries(run.ledger), note_entries(text), amendment_notes(text)
    headers = table_header_groups(text)
    amended, not_located = with_cited_text(amended, amendment_entries(text, run.amendments))
    lex = Lexicon.of([w for words in md.values() for w, _, _ in words], reserved_words())
    proven = proven_renumberings(md, pdf)
    indents = table_indents(text)
    result = {"edition": run.edition, "pdf_pages": total, "inputs": inputs(run), "classes": list(CLASSES),
              "amendment_entries_not_located": not_located, "pages": {}}
    measured = {n: classify_page(pdf[n], md[n], ledger.get(n, []) + notes.get(n, []), lex, n in run.removed,
                                  amended.get(n), headers.get(n), run.converted, proven, indents.get(n)) for n in pages}
    if args.arbitrate:
        exe = tesseract_exe()
        result["inputs"]["tesseract"] = tesseract_version(exe)
        cache = args.ocr_cache or run.ocr_cache
        todo = [n for n, rows in measured.items() if any(r["class"] in ("UNEXPLAINED", "UNCOVERED") for r in rows)]
        with ThreadPoolExecutor(max_workers=6) as pool:
            texts = dict(zip(todo, pool.map(lambda n: tesseract_text(run.pdf, n, cache, exe), todo)))
        for n in todo:
            arbitrate_rows(measured[n], texts[n])
        # the readers judged arbitrated rows: their verdicts explain the rows of an arbitrated measure only
        problems = apply_verdicts(measured, read_verdicts(run.verdicts))
        if problems:
            for p in problems:
                print(f"  {p}")
            print(f"=== TEXT LAYER DIFF {run.edition}: {len(problems)} verdict(s) of {run.verdicts.relative_to(REPO)} no longer "
                  "match the rows they judged: re-key or re-read them; nothing written ===")
            return 1
    for n, rows in measured.items():
        for r in rows:
            r.pop("_src", None)
        counts: dict[str, int] = {}
        for r in rows:
            counts[r["class"]] = counts.get(r["class"], 0) + 1
        if rows:
            result["pages"][str(n)] = {"counts": counts, "differences": rows}
        for r in rows:
            if args.all or (r["class"] in ("UNEXPLAINED", "LIKELY-ERROR") and (args.verbose or args.pages)):
                print(f"p{n} L{r['line']} {r['class']}/{r['reason']}: pdf=[{r['pdf']}] md=[{r['md']}] tesseract=[{r.get('tesseract', '')}]")
    if not args.pages:
        run.result.write_text(json.dumps(result, ensure_ascii=False, indent=1) + "\n", encoding="utf-8", newline="\n")
        print(f"wrote {run.result.relative_to(REPO)}")
    unexplained = verdict(result)
    return 1 if (unexplained and args.require_zero) else 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
