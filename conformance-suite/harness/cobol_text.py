"""COBOL source text as the conformance-suite harness reads it, below the level of a program (DESIGN-conformance-suite.md
§3): the reference format (each physical line classified, with the program text it contributes), the tokens of that
text, and the COPY and REPLACE text. The source units, data descriptions and portability lint built on the tokens are
cobol_source.py's. The coverage measure (coverage.py, text_frames.py) reads source only through this module, so this
module, and not the lint, is in a points record's key (coverage.measure_sources).

Standard library only: the harness runs wherever Python 3 does (§5).

THE REFERENCE FORMAT (ISO 6.3, 6.4). Fixed form: columns 1-6 are the sequence number area, whose content "is defined by
the user and may consist of any character in the computer's coded character set" (§6.3.2); column 7 is the indicator
area; the program-text area begins in column 8 and ends at margin R, "a fixed position defined by the implementor"
(§6.3.1). This reader ends it at column 72, the 85 position; the lint refuses program text past column 72 in a portable
test and in the library text it copies, so no portable test depends on the choice. Free form (2002 on) has neither
area. In both, `*>` begins a floating comment outside a literal, `>>D` a debugging line, and a literal whose closing
quotation symbol a hyphen follows at the end of the line is continued on the next line that is no comment and not blank
(the floating indicators, §2002:6.1.2, 6.2.4 SR2, 6.3.1 p2). A comment-entry (the 85 edition's AUTHOR,
INSTALLATION, DATE-WRITTEN, DATE-COMPILED and SECURITY paragraphs, fixed form) is no program text: a COPY in it is part
of it (§1985:XII.2.3 SR10), so it is read as a comment from its paragraph header to the next line with a word in area A.
"""
from __future__ import annotations

import re
from dataclasses import dataclass, replace
from functools import cached_property
from typing import Callable, Iterable

#: The last column of the fixed-form program-text area this reader uses (the 85 margin R; §2023:6.3.1 makes it the
#: implementor's at 2002 on, which is why the lint refuses text past it in a portable test).
FIXED_TEXT_END = 72
SEQUENCE_AREA = 6

#: A token: its kind, its text (a literal's text includes its prefix and quotes), the physical line it starts on and the
#: library text it came from (None for the test's own file), so a refusal names the file that holds the line.
WORD, ALPHANUMERIC, NATIONAL, BOOLEAN, NUMBER, PICTURE, PERIOD, PUNCT, DIRECTIVE, COMMENT_TEXT = (
    "word", "alphanumeric-literal", "national-literal", "boolean-literal", "numeric-literal", "picture", "period",
    "punct", "directive", "comment-text")


@dataclass(frozen=True)
class Token:
    kind: str
    text: str
    line: int
    source: str | None = None

    @cached_property
    def upper(self) -> str:
        """The text in upper case, computed once: every reader asks it of every token, many times over. A comment-text is no
        word whatever it spells, so it gives none."""
        return "" if self.kind == COMMENT_TEXT else self.text.upper()


@dataclass(frozen=True)
class SourceLine:
    """One physical line: its number, its kind and the program text it contributes (comments removed)."""

    number: int
    raw: str
    kind: str  # "code", "comment", "continuation", "blank"
    text: str
    #: A comment-entry paragraph's header line (AUTHOR, INSTALLATION, DATE-WRITTEN, DATE-COMPILED, SECURITY): the number of lines
    #: of comment-entry the paragraph writes, on this line after the header and on the lines below it, which `text` and the
    #: tokens leave out.
    entry: int = 0


#: The byte-order marks a library text may open with, longest first (a UTF-32LE mark begins with UTF-16LE's), and
#: the encoding each names. A text without one is UTF-8.
_BOMS = ((b"\x00\x00\xfe\xff", "utf-32-be"), (b"\xff\xfe\x00\x00", "utf-32-le"), (b"\xef\xbb\xbf", "utf-8"),
         (b"\xfe\xff", "utf-16-be"), (b"\xff\xfe", "utf-16-le"))


def decode(data: bytes) -> str:
    """A program or library text's characters: the encoding its byte-order mark names (the mark dropped), else UTF-8.
    A test's library text may be stored in UTF-16 or UTF-32 to witness the compiler's reading of it.

    This reader only finds the text's STRUCTURE (its COPY statements, its DISPLAY operands), so it never fails on a
    text that is not well-formed: a library text a test stores to witness a compiler's reading of malformed bytes
    (Annex A.1 item 25) is read leniently here, byte for byte as ISO/IEC 8859-1 when it has no mark and with each
    undecodable sequence replaced when its mark names an encoding it is not well-formed in. The structure of such a
    text is ASCII, which every one of these readings leaves intact; what the compiler under test makes of the bytes
    is the test's own expectation, never this reader's."""
    for mark, encoding in _BOMS:
        if data.startswith(mark):
            return data[len(mark):].decode(encoding, errors="replace")
    try:
        return data.decode("utf-8")
    except UnicodeDecodeError:
        return data.decode("latin-1")


# ── reference format ─────────────────────────────────────────────────────────────────────────────────────────────────

def _strip_floating(text: str, quote: str | None) -> tuple[str, str | None]:
    """`text` up to a floating comment indicator outside a literal, and the quote still open at its end (or None).

    `quote` is the literal open when the text begins (a fixed-form continuation of a literal)."""
    if quote is None and '"' not in text and "'" not in text:   # most lines: no literal to hide an indicator in
        return text.partition("*>")[0], None
    out = []
    i = 0
    while i < len(text):
        ch = text[i]
        if quote:
            out.append(ch)
            if ch == quote:
                if i + 1 < len(text) and text[i + 1] == quote:
                    out.append(text[i + 1])
                    i += 2
                    continue
                quote = None
            i += 1
            continue
        if ch in "\"'":
            quote = ch
            out.append(ch)
            i += 1
            continue
        if text.startswith("*>", i):
            break
        out.append(ch)
        i += 1
    return "".join(out), quote


#: A floating debug indicator at the start of a line's program text (§2002:6.1.2, §2002:6.3.4 p1): the rest is a debugging line.
_FLOATING_DEBUG = re.compile(r"\s*>>D(?=\s|$)", re.IGNORECASE)
#: The end of a line whose literal goes on: its closing quotation symbol and the floating literal continuation indicator, which
#: "may optionally be followed by one or more spaces" (§2002:6.3.1 p2).
_CONTINUED_LITERAL = re.compile(r"([\"'])-\s*$")


def _floating(code: str, quote: str | None) -> tuple[str, str | None]:
    """`code` (one line's program text, its floating comment gone) without a floating debug indicator, and the quotation
    symbol of the literal a floating continuation indicator leaves open at its end: "The continuation indicator and any
    following characters are logically discarded" (§2002:6.4 GR4), and so is the quotation symbol before it, since the
    literal goes on. `quote` is the literal the line itself leaves open (None: the last quotation symbol closes one)."""
    if quote is None and (m := _CONTINUED_LITERAL.search(code)) is not None:
        code, quote = code[:m.start()], m.group(1)
    else:
        quote = None
    if (m := _FLOATING_DEBUG.match(code)) is not None:
        code = code[m.end():]
    return code, quote


def floating_comment(text: str) -> tuple[str, str | None, str | None]:
    """`text` (a line of free-form program text) split at its floating comment indicator outside a literal: the program
    text before it, the comment from `*>` on (None when the line has none), and the quote still open at the end of the
    program text (None when every literal closes on the line). The free-form converter (reformat.py) moves the comment
    and refuses an open literal."""
    code, quote = _strip_floating(text, None)
    rest = text[len(code):]
    return code, (rest if rest.startswith("*>") else None), quote


#: Area A of the fixed form: "character positions 8, 9, 10, and 11" (§1985:IV.7.2), the start of the program-text area.
AREA_A_WIDTH = 4
#: A division header at the start of a line's program text, and the division it names.
_DIVISION_HEADER = re.compile(r"\s*(IDENTIFICATION|ID|ENVIRONMENT|DATA|PROCEDURE)\s+DIVISION\b", re.IGNORECASE)
#: A paragraph header of the Identification Division whose paragraph is a comment-entry (§1985:VI.3.2.1.1's general
#: format: AUTHOR, INSTALLATION, DATE-WRITTEN, DATE-COMPILED, SECURITY), up to and including its period.
_COMMENT_ENTRY_PARAGRAPH = re.compile(r"\s*(?:AUTHOR|INSTALLATION|DATE-WRITTEN|DATE-COMPILED|SECURITY)\s*\.",
                                      re.IGNORECASE)

#: A SOURCE FORMAT directive (ISO 7.3.24): `>>SOURCE [FORMAT] [IS] {FIXED | FREE}`.
SOURCE_FORMAT = re.compile(r"^>>\s*SOURCE(?:\s+FORMAT)?(?:\s+IS)?\s+(FIXED|FREE)\b", re.IGNORECASE)


#: A PUSH or POP directive that saves or restores the reference format (§2023:7.3.22, §2023:7.3.20).
_FORMAT_STACK = re.compile(r"^>>\s*(PUSH|POP)\s+(?:SOURCE(?:\s+FORMAT)?|ALL)\b", re.IGNORECASE)


#: The words a line has to hold to change the format without a directive of its own (`ReferenceFormat._statements`).
_FORMAT_WORDS = re.compile(r"\b(?:PERFORM|WHEN|COPY)\b", re.IGNORECASE)
#: What follows PERFORM where the statement is one with an END-PERFORM phrase, besides a verb: a phrase of format 2 or 3
#: (§2023:14.9.28.2); after a procedure-name it is format 1, which has none, and an operand before TIMES is format 2's.
_INLINE_PHRASES = frozenset({"UNTIL", "VARYING", "WITH", "TEST", "LOCATION"})


class ReferenceFormat:
    """The reference format as a text's lines go by, which begins in `name` ("fixed" or "free"). `directive` reads one line
    and says whether it is a SOURCE FORMAT directive, or a PUSH or POP directive that keeps or gives back the format. "A
    SOURCE FORMAT directive that is the first line of a compilation group or library text may be in either fixed form or
    free form" (§2002:7.2.18.2 GR4).

    The formats PUSH keeps are one stack for the compilation group: "The PUSH directive is used to save the state of a directive
    so that its status might be restored by a subsequent POP directive" (§2023:7.3.22.1), in library text or after it. So a COPY
    statement's text, which `library` gives by its name, is read here for what it keeps and gives back, though the format itself
    reverts at its end (§2023:7.3.24.3 GR5). An exception-checking PERFORM keeps and gives back the format too: "An implicit PUSH
    ALL followed by TURN OFF ALL is assumed at the end of imperative-statement-1. Immediately preceding the END PERFORM phrase,
    there is an implicit POP ALL" (§2023:14.9.28.4 GR14), so the line of that phrase is one of the format kept."""

    def __init__(self, name: str, library: Callable[[str], str | None] | None = None) -> None:
        self.name = name
        self.library = library
        self._kept: list[str] = []
        self._first = True
        self._handlers: list[int] = []   # for each open exception-checking PERFORM past its first WHEN: the PERFORMs open inside
        self._after = ""                 # WHEN, PERFORM, COPY or PERFORM's first operand: the word the next one tells about
        self._copying: tuple[str, ...] = ()

    def directive(self, raw: str) -> bool:
        text = (raw[SEQUENCE_AREA + 1:FIXED_TEXT_END] if self.name == "fixed" else raw).strip()
        first, self._first = self._first, False
        if found := SOURCE_FORMAT.match(text) or (SOURCE_FORMAT.match(raw.strip()) if first else None):
            self.name = found.group(1).lower()
        elif found := _FORMAT_STACK.match(text):
            if found.group(1).upper() == "PUSH":
                self._kept.append(self.name)
            elif self._kept:
                self.name = self._kept.pop()
        else:
            self._statements(raw)
        return found is not None

    def at_copy(self, name: str) -> "ReferenceFormat":
        """The format the library text `name` begins in: "the reference format that was in effect for the COPY statement that
        resulted in processing of this library text" (§2023:7.3.24.3 GR3), with the same formats kept."""
        inside = ReferenceFormat(self.name, self.library)
        inside._kept, inside._handlers, inside._copying = self._kept, self._handlers, (*self._copying, name)
        return inside

    def copy(self) -> "ReferenceFormat":
        """This state, which reading on does not change."""
        other = self.at_copy("")
        other._kept, other._handlers, other._first = list(self._kept), list(self._handlers), self._first
        other._after, other._copying = self._after, self._copying
        return other

    def _words(self, raw: str, form: str) -> list[str]:
        """The words of the line `raw` read in `form`, a literal as its quotation symbols and no word of a comment or directive."""
        if form == "fixed":
            if raw[SEQUENCE_AREA:SEQUENCE_AREA + 1] in ("*", "/"):
                return []
            raw = raw[SEQUENCE_AREA + 1:FIXED_TEXT_END]
        if raw.lstrip().startswith(">>"):
            return []
        text = _LITERAL.sub('""', raw).split("*>")[0]
        return [w.strip(".,;").upper() for w in text.split()]

    def _statements(self, raw: str) -> None:
        """Follow the COPY statements and the exception-checking PERFORM statements of a line that is no directive."""
        if not self._after and _FORMAT_WORDS.search(raw) is None:
            return
        if self._handlers and self._handlers[-1] == 0 and self._words(raw, self._kept[-1])[:1] == ["END-PERFORM"]:
            self.name = self._kept[-1]
        for word in self._words(raw, self.name):
            after, self._after = self._after, ""
            if after == "COPY":
                self._library_text(word.strip("\"'"), raw)
            elif after == "WHEN" and (word.startswith("EC-") or word in ("EXCEPTION", "COMMON")):
                if not (self._handlers and self._handlers[-1] == 0):   # the first WHEN: the end of imperative-statement-1
                    self._kept.append(self.name)
                    self._handlers.append(0)
            elif after == "PERFORM" and word not in _INLINE_PHRASES and word not in VERBS:
                self._after = "OPERAND"
                continue
            elif after == "PERFORM" or after == "OPERAND" and word == "TIMES":
                if self._handlers:
                    self._handlers[-1] += 1
            if word in ("COPY", "WHEN", "PERFORM"):
                self._after = word
            elif word == "END-PERFORM" and self._handlers:
                if self._handlers[-1]:
                    self._handlers[-1] -= 1
                    continue
                self._handlers.pop()
                self.name = self._kept.pop()
                if self._handlers and self._handlers[-1]:   # the statement was itself inside a handler
                    self._handlers[-1] -= 1

    def _library_text(self, word: str, raw: str) -> None:
        name = m.group(1) or m.group(2) or m.group(3) if (m := COPY_NAME.search(raw)) else word
        text = self.library(name) if self.library is not None and name not in self._copying else None
        if text is not None:
            inside = self.at_copy(name)
            for line in text.split("\n"):
                inside.directive(line.rstrip("\r"))


#: A COPY statement's word and the text-name or literal after it, as one line of a text writes them.
COPY_NAME = re.compile(r"""(?i)\bCOPY\s+(?:"([^"]+)"|'([^']+)'|([A-Z0-9_-]+))""")


def read_lines(text: str, source_format: str | ReferenceFormat) -> list[SourceLine]:
    """Every physical line of `text`, starting in `source_format` ("fixed" or "free", or the state a COPY statement leaves),
    classified, with its program text. A SOURCE FORMAT directive switches the form of the lines after it: "the source text or library text following
    the directive ... shall be treated as fixed form if FIXED is specified, or as free form if FREE is specified" (ISO
    7.3.24.3 GR 1)."""
    lines: list[SourceLine] = []
    form = source_format if isinstance(source_format, ReferenceFormat) else ReferenceFormat(source_format)
    quote: str | None = None
    floating: str | None = None     # the quotation symbol of a literal a floating continuation indicator left open
    #: inside the Identification Division, and inside a comment-entry there (fixed form: the 85 edition's, the only one
    #: whose Identification Division has comment-entries)
    identification = comment_entry = False
    header_at: int | None = None    # the index in `lines` of the open comment-entry paragraph's header line
    for number, raw in enumerate(text.split("\n"), start=1):
        raw = raw.rstrip("\r")
        entry_here = 0
        if form.directive(raw):
            lines.append(SourceLine(number, raw, "comment", ""))
            quote = None
            continue
        source_format = form.name
        if source_format == "fixed":
            indicator = raw[SEQUENCE_AREA] if len(raw) > SEQUENCE_AREA else " "
            area = raw[SEQUENCE_AREA + 1:FIXED_TEXT_END]
        else:
            indicator, area = " ", raw
        if indicator in "*/":
            lines.append(SourceLine(number, raw, "comment", ""))
            continue
        if (quote or floating) and not area.strip():
            # "Comment lines and blank lines may be interspersed among lines containing the parts of a literal"
            # (§2002:6.2.4 p8, 6.3.1 p4).
            lines.append(SourceLine(number, raw, "blank", ""))
            continue
        if floating and not area.lstrip().startswith("*>"):
            # The text after the line's initial quotation symbol goes on from the last character of the continued line
            # (§2002:6.4 GR9).
            code, quote = _strip_floating(area.lstrip().removeprefix(floating), floating)
            code, floating = _floating(code, quote)
            quote = None
            lines.append(SourceLine(number, raw, "continuation", code))
            continue
        if source_format == "fixed":
            if indicator == "-":
                body = area.lstrip()
                if quote and body[:1] == quote:
                    body = body[1:]  # a continued literal resumes after its continuation quote (§6.3.3, 6.2.2)
                code, quote = _strip_floating(body, quote)
                code, floating = _floating(code, quote)
                lines.append(SourceLine(number, raw, "continuation", code))
                continue
            if (quote or floating) and area.lstrip().startswith("*>"):
                lines.append(SourceLine(number, raw, "comment", ""))
                continue
            code, quote = _strip_floating(area, None)
            code, floating = _floating(code, quote)
            area_a = area[:AREA_A_WIDTH]
            if area_a.strip():
                # A word in area A begins a header, so it ends a comment-entry (§1985:IV.7.3.3: an entry of a paragraph
                # begins "on the same line as the paragraph header or paragraph-name or in area B of the next nonblank
                # line"); a division header opens or closes the Identification Division, the only place a
                # comment-entry is written.
                comment_entry = False
                if (division := _DIVISION_HEADER.match(code)) is not None:
                    identification = division.group(1).upper() in ("IDENTIFICATION", "ID")
                elif identification and (opened := _COMMENT_ENTRY_PARAGRAPH.match(code)) is not None:
                    # The rest of the line after the paragraph header is the comment-entry, and so is every line after
                    # it whose area A is blank: "the comment-entry may be contained on one or more lines"
                    # (§1985:VI.3.2.1.2 SR1), and "if the word COPY appears in a comment-entry ... it is considered part of the
                    # comment-entry" (§1985:XII.2.3 SR10).
                    header_at = len(lines)
                    entry_here = 1 if code[opened.end():].strip() else 0
                    code, comment_entry = opened.group(0), True
            elif comment_entry and code.strip():
                lines.append(SourceLine(number, raw, "comment", ""))
                if header_at is not None:
                    lines[header_at] = replace(lines[header_at], entry=lines[header_at].entry + 1)
                continue
        else:
            stripped = raw.lstrip()
            if stripped.startswith("*>"):
                lines.append(SourceLine(number, raw, "comment", ""))
                continue
            code, quote = _strip_floating(raw, None)
            code, floating = _floating(code, quote)
            # A free-form literal does not continue across lines without a continuation indicator.
            quote = None
        lines.append(SourceLine(number, raw, "code" if code.strip() else "blank", code, entry=entry_here))
    return lines


def format_at(text: str, form: ReferenceFormat, line: int) -> ReferenceFormat:
    """The reference format in effect at `line` of `text`, which begins in the state `form`: the last SOURCE FORMAT directive
    before it, or a format given back. A COPY statement there gives it to its library text, whose own directives end with it
    (§2002:7.2.18.2 GR3, GR5)."""
    form = form.copy()
    for raw in text.split("\n")[:line - 1]:
        form.directive(raw.rstrip("\r"))
    return form


def program_text_past_margin(text: str) -> list[int]:
    """The physical fixed-form lines of `text`, which begins in fixed form, holding program text past column FIXED_TEXT_END
    (§6.3.1). A comment line is no program text: wherever margin R lies, the rest of it is comment or outside the
    program-text area; and the lines a SOURCE FORMAT directive puts in free form have no margin R."""
    found = []
    form = ReferenceFormat("fixed")
    for number, raw in enumerate(text.split("\n"), start=1):
        raw = raw.rstrip("\r")
        if form.directive(raw) or form.name == "free":
            continue
        if len(raw) > SEQUENCE_AREA and raw[SEQUENCE_AREA] in "*/":
            continue
        if len(raw) > FIXED_TEXT_END and raw[FIXED_TEXT_END:].strip():
            found.append(number)
    return found


# ── tokens ───────────────────────────────────────────────────────────────────────────────────────────────────────────

_LITERAL = re.compile(r"""(?i)(NX|BX|UX|N|X|Z|B|U)?("(?:[^"]|"")*"|'(?:[^']|'')*')""")
#: A COBOL word: basic letters, digits, hyphen and underscore, and the extended letters: "The set of extended letters consists
#: of characters from the repertoire specified in Annex B, Characters permitted in user-defined words" (§2014:8.1.2.1 GR4), which
#: are letters, digits and combining marks of other scripts. The ranges are the blocks of those scripts, without the
#: punctuation, symbol and space blocks between them.
_EXTENDED = r"\u00AA-\u02FF\u0300-\u1FFF\u2C00-\u2DFF\u3005-\u3007\u3021-\uD7FF\uF900-\uFDFF\uFE70-\uFEFC\uFF10-\uFFDC\U00010000-\U0002FFFF"
_WORD = re.compile(f"[A-Za-z0-9{_EXTENDED}](?:[A-Za-z0-9_{_EXTENDED}-]*[A-Za-z0-9_{_EXTENDED}])?")
_DECIMAL = re.compile(r"[0-9]+[.,][0-9]+(?:E[+-]?[0-9]+)?", re.IGNORECASE)
_DIRECTIVE = re.compile(r">>\s*([A-Za-z][A-Za-z0-9-]*)")
#: The words that begin a statement.
VERBS = frozenset("""ACCEPT ADD ALLOCATE CALL CANCEL CLOSE COMMIT COMPUTE CONTINUE DELETE DISABLE DISPLAY DIVIDE ENABLE ENTER
EVALUATE EXIT FREE GENERATE GO GOBACK IF INITIALIZE INITIATE INSPECT INVOKE MERGE MOVE MULTIPLY OPEN PERFORM PURGE RAISE READ
RECEIVE RELEASE RESUME RETURN REWRITE ROLLBACK SEARCH SEND SET SORT START STOP STRING SUBTRACT SUPPRESS TERMINATE UNLOCK
UNSTRING USE VALIDATE WRITE""".split())
_LITERAL_KIND = {"N": NATIONAL, "NX": NATIONAL, "B": BOOLEAN, "BX": BOOLEAN}


def _join(lines: Iterable[SourceLine]) -> list[tuple[int, str]]:
    """Logical text runs: each code line, with a fixed-form continuation appended to the run it continues."""
    runs: list[tuple[int, str]] = []
    for line in lines:
        if line.kind == "continuation" and runs:
            number, text = runs[-1]
            runs[-1] = (number, text + line.text)
        elif line.kind in ("code", "continuation"):
            runs.append((line.number, line.text))
    return runs


def tokenize(lines: Iterable[SourceLine], source: str | None = None) -> list[Token]:
    """The tokens of the program text, in order, each naming `source` (the library text they come from, or None). A
    PICTURE character-string after PIC/PICTURE [IS] is one token. The rest of a PAGE directive's line is comment-text, which
    "shall serve only as documentation" (§2023:7.3.19.4 GR1), so it is one token of its own kind and no word of it is one."""
    tokens: list[Token] = []
    for number, text in _join(lines):
        i = 0
        while i < len(text):
            ch = text[i]
            last = tokens[-1].upper if tokens else ""
            in_picture = last in ("PIC", "PICTURE") or (
                last == "IS" and len(tokens) > 1 and tokens[-2].upper in ("PIC", "PICTURE"))
            # A comma or semicolon is a separator only when a space follows it (§1985:IV.4.2.1 SR2), so after
            # PIC the `,` of `PIC ,999` is the first symbol of the character-string and `PIC , 9(2)` has a separator.
            if ch.isspace() or (ch in ",;" and not (in_picture and i + 1 < len(text) and not text[i + 1].isspace())):
                i += 1
                continue
            if in_picture:
                if not (text[i:i + 2].upper() == "IS" and (i + 2 == len(text) or text[i + 2].isspace())):
                    end = i
                    while end < len(text) and not text[end].isspace():
                        end += 1
                    pic = text[i:end]
                    trailing_period = pic.endswith(".")
                    if trailing_period:
                        pic = pic[:-1]
                    pic = pic.rstrip(";")
                    if not trailing_period:
                        pic = pic.rstrip(",")  # `PIC 99, VALUE 1`: a comma and a space is a separator; `PIC 999,.` ends in a symbol
                    tokens.append(Token(PICTURE, pic, number))
                    if trailing_period:
                        tokens.append(Token(PERIOD, ".", number))
                    i = end
                    continue
            if m := _DIRECTIVE.match(text, i):
                tokens.append(Token(DIRECTIVE, m.group(1).upper(), number))
                i = m.end()
                if tokens[-1].text == "PAGE":
                    if comment := text[i:].strip():
                        tokens.append(Token(COMMENT_TEXT, comment, number))
                    i = len(text)
                continue
            if m := _LITERAL.match(text, i):
                prefix = (m.group(1) or "").upper()
                tokens.append(Token(_LITERAL_KIND.get(prefix, ALPHANUMERIC), m.group(0), number))
                i = m.end()
                continue
            if m := _DECIMAL.match(text, i):
                if not (m.end() < len(text) and (text[m.end()].isalnum() or text[m.end()] == "-")):
                    tokens.append(Token(NUMBER, m.group(0), number))
                    i = m.end()
                    continue
            if m := _WORD.match(text, i):
                word = m.group(0)
                tokens.append(Token(NUMBER if word.isdigit() else WORD, word, number))
                i = m.end()
                continue
            if ch == "." and (i + 1 == len(text) or text[i + 1].isspace() or text.startswith("==", i + 1)):  # a period closing pseudo-text
                tokens.append(Token(PERIOD, ".", number))
                i += 1
                continue
            if text.startswith("**", i):
                tokens.append(Token(PUNCT, "**", number))
                i += 2
                continue
            tokens.append(Token(PUNCT, ch, number))
            i += 1
    return tokens if source is None else [Token(t.kind, t.text, t.line, source) for t in tokens]


# ── COPY ─────────────────────────────────────────────────────────────────────────────────────────────────────────────

@dataclass(frozen=True)
class CopyStatement:
    """A COPY statement: the library text it names (a text-name, or a literal's content), its line and the library
    text holding it (None for the test's own file)."""

    name: str
    line: int
    replacing: bool
    source: str | None = None
    #: The library-name of an OF or IN phrase as written, None for a COPY of the default library.
    library: str | None = None


def copy_statements(tokens: list[Token]) -> list[CopyStatement]:
    """Every COPY statement in `tokens` (ISO 7.2.3: COPY {text-name-1 | literal-1} [{OF|IN} ...] ...). A COPY after a
    directive on its line is no COPY statement: it is that compiler directive's text."""
    found = []
    directive_lines = {(t.source, t.line) for t in tokens if t.kind == DIRECTIVE}
    for i, tok in enumerate(tokens):
        if tok.kind != WORD or tok.upper != "COPY" or i + 1 >= len(tokens):
            continue
        if (tok.source, tok.line) in directive_lines:
            continue
        target = tokens[i + 1]
        if target.kind == ALPHANUMERIC:
            name = target.text[1:-1]
        elif target.kind in (WORD, NUMBER):
            name = target.text
        else:
            continue
        end = statement_end(tokens, i + 2)
        replacing = any(t.kind == WORD and t.upper == "REPLACING" for t in tokens[i + 2:end])
        qualifier = tokens[i + 2:i + 4]
        library = qualifier[1].text if (len(qualifier) == 2 and qualifier[0].kind == WORD and qualifier[0].upper in ("OF", "IN")
                                        and qualifier[1].kind in (WORD, NUMBER)) else None
        found.append(CopyStatement(name, tok.line, replacing, tok.source, library))
    return found


def expand_copies(tokens: list[Token], library: Callable[[str], list[Token] | None], depth: int = 0) -> list[Token]:
    """`tokens` with each COPY statement replaced by its library text's tokens, recursively, the REPLACING phrase
    applied to the text it copies (ISO 7.2.3.4 GR 3 onward; §1985:XII.2.4 GR3-GR5): the lint judges the program text
    the compiler reads, so a name or a statement the phrase introduces is classified, never guessed.

    `library(name)` returns the library text's tokens or None when the text is not available (the refusal of an
    undeclared COPY is the caller's)."""
    out: list[Token] = []
    i = 0
    while i < len(tokens):
        tok = tokens[i]
        if tok.kind == WORD and tok.upper == "COPY" and i + 1 < len(tokens) and depth < 16:
            target = tokens[i + 1]
            name = target.text[1:-1] if target.kind == ALPHANUMERIC else target.text
            j = statement_end(tokens, i + 2)
            included = library(name)
            if included is not None:
                copied = expand_copies(included, library, depth + 1)
                phrase = next((k for k in range(i + 2, j) if tokens[k].kind == WORD and tokens[k].upper == "REPLACING"), None)
                if phrase is not None:
                    copied = replace_text(copied, _split_on_by(tokens[phrase + 1:j]) or [])
                out.extend(copied)
            i = j + 1
            continue
        out.append(tok)
        i += 1
    return out


# ── REPLACE and the REPLACING phrase ─────────────────────────────────────────────────────────────────────────────────

#: What a pair's first operand is matched with: text words whole, or the leading or trailing characters of one text word
#: (the LEADING and TRAILING phrases of 2002: §2002:7.1.2.1, §2002:7.1.3.1).
WHOLE, LEADING, TRAILING = "whole", "leading", "trailing"


@dataclass(frozen=True)
class Pair:
    old: list[Token]
    new: list[Token]
    part: str = WHOLE

    def applied(self, tokens: list[Token], i: int) -> tuple[list[Token], int] | None:
        """The text that takes the place of the words of `tokens` this pair matches at `i`, and the index past them; None
        when it matches none there. A partial-word is compared with "an equal number of contiguous characters" at its end of
        the text word, and the matched characters are "either replaced by partial-word-2 or deleted when partial-word-2
        consists of zero text-words" (§2002:7.1.3.3 GR8b, GR8f; COPY: §2002:7.1.2.3 GR10)."""
        at = tokens[i]
        if self.part == WHOLE:
            n = len(self.old)
            if n and i + n <= len(tokens) and all(_same_word(tokens[i + k], self.old[k]) for k in range(n)):
                return [Token(t.kind, t.text, at.line, at.source) for t in self.new], i + n
            return None
        old, new = ("".join(t.text for t in side) for side in (self.old, self.new))
        if at.kind not in (WORD, NUMBER) or not old:
            return None
        if self.part == LEADING and at.upper.startswith(old.upper()):
            word = new + at.text[len(old):]
        elif self.part == TRAILING and at.upper.endswith(old.upper()):
            word = at.text[:-len(old)] + new
        else:
            return None
        return ([Token(NUMBER if word.isdigit() else WORD, word, at.line, at.source)] if word else []), i + 1


def statement_end(tokens: list[Token], start: int) -> int:
    """The index of the separator period that ends the COPY or REPLACE statement whose operands begin at `start`
    (len(tokens) when it has none). A period inside pseudo-text is text of the pseudo-text, not the statement's
    terminator: pseudo-text holds any text words (§1985:XII.2.2 format, pseudo-text-1 and pseudo-text-2;
    §2023:7.2.3.2), so the scan steps over each `==` ... `==` span whole."""
    i = start
    while i < len(tokens):
        tok = tokens[i]
        if tok.kind == PERIOD:
            return i
        if tok.text == "=" and i + 1 < len(tokens) and tokens[i + 1].text == "=":
            close = next((k for k in range(i + 2, len(tokens) - 1) if tokens[k].text == "=" and tokens[k + 1].text == "="), None)
            if close is None:
                return len(tokens)
            i = close + 2
            continue
        i += 1
    return len(tokens)


def skip_parens(tokens: list[Token], j: int) -> tuple[int, bool]:
    """Past the balanced parenthesized groups at `j`; whether one held a ':' at its own depth (reference
    modification, ISO 8.4.3.3)."""
    refmod = False
    while j < len(tokens) and tokens[j].kind == PUNCT and tokens[j].text == "(":
        depth = 0
        while j < len(tokens):
            t = tokens[j]
            if t.kind == PUNCT and t.text == "(":
                depth += 1
            elif t.kind == PUNCT and t.text == ")":
                depth -= 1
                if depth == 0:
                    j += 1
                    break
            elif t.kind == PUNCT and t.text == ":" and depth == 1:
                refmod = True
            j += 1
    return j, refmod


def replacing_operand(tokens: list[Token], i: int) -> tuple[list[Token], int] | None:
    """The operand of a REPLACING phrase or REPLACE statement that begins at `tokens[i]` and the index past it: the
    tokens between a pair of `==` delimiters (pseudo-text), or one word or literal, or an identifier (a data-name with
    its qualifiers, subscripts and reference modification) or a function-identifier (§1985:XII.2.2 format, ISO 7.2.3.2:
    "identifier-1", "word-1", "literal-1"); None when a pseudo-text is not closed."""
    tok = tokens[i]
    if tok.kind == PUNCT and tok.text == "=" and i + 1 < len(tokens) and tokens[i + 1].text == "=":
        close = next((k for k in range(i + 2, len(tokens) - 1) if tokens[k].text == "=" and tokens[k + 1].text == "="), None)
        return None if close is None else (tokens[i + 2:close], close + 2)
    j = i + 1
    if tok.kind == WORD:
        if tok.upper == "FUNCTION" and j < len(tokens):
            j += 1
        while j + 1 < len(tokens) and tokens[j].kind == WORD and tokens[j].upper in ("OF", "IN") and tokens[j + 1].kind == WORD:
            j += 2
        j, _ = skip_parens(tokens, j)
    return tokens[i:j], j


def _split_on_by(tokens: list[Token]) -> list[Pair] | None:
    """The `operand BY operand` pairs of a REPLACING phrase or a REPLACE statement's operands (§1985:XII.2.2 format, ISO
    7.2.3.2), each with its LEADING or TRAILING phrase; None when the tokens are not of that shape, and the lint then
    classifies the text unreplaced, never guessed. The word BY is an operand where an operand stands: `REPLACING BY BY "B"`
    replaces the word BY; and LEADING or TRAILING is a phrase only where pseudo-text delimiters follow it."""
    pairs: list[Pair] = []
    i = 0
    while i < len(tokens):
        part = WHOLE
        if tokens[i].kind == WORD and tokens[i].upper in ("LEADING", "TRAILING") and [t.text for t in tokens[i + 1:i + 3]] == ["=", "="]:
            part = tokens[i].text.lower()
            i += 1
        old = replacing_operand(tokens, i)
        if old is None or old[1] >= len(tokens) or not (tokens[old[1]].kind == WORD and tokens[old[1]].upper == "BY"):
            return None
        new = replacing_operand(tokens, old[1] + 1) if old[1] + 1 < len(tokens) else None
        if new is None:
            return None
        pairs.append(Pair(old[0], new[0], part))
        i = new[1]
    return pairs


def _same_word(a: Token, b: Token) -> bool:
    """§1985:XII.2.4 GR5b: text words match character for character, a lowercase letter equal to its uppercase."""
    return a.kind == b.kind and (a.upper == b.upper if a.kind in (WORD, NUMBER, PICTURE) else a.text == b.text)


def replace_text(tokens: list[Token], pairs: list[Pair]) -> list[Token]:
    """`tokens` with each match of a pair's first operand replaced by its second, by the comparison cycle of
    §1985:XII.2.4 GR5 (a REPLACE statement's: §1985:XII.3.4 GR6, whose GR6b equates a separator comma, semicolon and
    space): at each leftmost word the pairs are tried in order, the first match is replaced and the cycle
    resumes after the matched words, and a word no pair matches is copied."""
    if not pairs:
        return tokens
    out: list[Token] = []
    i = 0
    while i < len(tokens):
        for pair in pairs:
            if (match := pair.applied(tokens, i)) is not None:
                out.extend(match[0])
                i = match[1]
                break
        else:
            out.append(_replace_in_picture(tokens[i], pairs))
            i += 1
    return out


_PICTURE_PART = re.compile(r"[()]|[^()]+")


def _replace_in_picture(token: Token, pairs: list[Pair]) -> Token:
    """`token`, when it is a PICTURE holding a parenthesis, with each of its text words a one-word pair matches
    replaced: "The right parenthesis and left parenthesis characters, regardless of context within the library,
    source program, or pseudo-text, are always considered text words" (§1985:III.2 GRL4.1), so in `X(LEN)` the
    word LEN is a text word a REPLACING operand may match (§1985:XII.2.4 GR5). The words are joined again with no
    space, as the library text had none."""
    if token.kind != PICTURE or "(" not in token.text:
        return token
    parts = []
    for part in _PICTURE_PART.findall(token.text):
        word = Token(PUNCT if part in "()" else NUMBER if part.isdigit() else WORD, part, token.line, token.source)
        match = next((m for pair in pairs if (m := pair.applied([word], 0)) is not None), None)
        parts.append(part if match is None else "".join(t.text for t in match[0]))
    return Token(PICTURE, "".join(parts), token.line, token.source)


def apply_replace_statements(tokens: list[Token]) -> list[Token]:
    """`tokens` after the REPLACE statements, which are processed after every COPY statement (§1985:XII.3.4 GR4): each
    `REPLACE ==x== BY ==y== ... .` is in effect from there to the next REPLACE statement (`REPLACE OFF.` ends it,
    §1985:XII.3.4 GR2, GR3), and the statement itself leaves the text. From 2002 `REPLACE ALSO` puts its operands before those of
    the statement in effect, which waits in a last-in first-out queue, and `REPLACE LAST OFF` puts that one in effect again
    (§2002:7.1.3.3 GR6, GR7)."""
    out: list[Token] = []
    pairs: list[Pair] = []
    waiting: list[list[Pair]] = []
    segment: list[Token] = []

    def flush() -> None:
        out.extend(replace_text(segment, pairs))
        segment.clear()

    i = 0
    while i < len(tokens):
        tok = tokens[i]
        if tok.kind == WORD and tok.upper == "REPLACE" and i + 1 < len(tokens) and tokens[i + 1].kind != PERIOD:
            j = statement_end(tokens, i + 1)
            flush()
            operands = tokens[i + 1:j]
            words = [t.upper for t in operands]
            if words == ["LAST", "OFF"]:
                pairs = waiting.pop() if waiting else []
            elif words[0] == "ALSO" and words[1:2] != ["BY"]:
                waiting.append(pairs)
                pairs = (_split_on_by(operands[1:]) or []) + pairs
            else:
                waiting.clear()
                pairs = [] if words == ["OFF"] else (_split_on_by(operands) or [])
            i = j + 1
            continue
        segment.append(tok)
        i += 1
    flush()
    return out
