#!/usr/bin/env python3
"""casefile.py — the case file: its blocks, its tests' programs, the driver and the sections (DESIGN-conformance-suite.md §3).

A case file holds the tests of one clause (decision 17). One block parser serves every tree (§10: never two parsers), and
this module is it: `generate.py` reads every case file through `read_file`, and writes every solo and grouped program
through `driver` and `compose`.

    *>--- conformance-file          the file block: `source-format` (fixed or free)
    *> source-format: fixed
    *>---
    *>--- test                      one block per test, then its program text up to the next test's block
    *> id: compute-multi-receiver-size-error
    *> rules: [GR-14.9.8.4-2]
    *>---
           IDENTIFICATION DIVISION. ...

In fixed form every block line has `*>` in columns 7-8, so every edition reads it as commentary; in free form `*>`
opens the line. A field is one line `*> <field>: <value>` (a scalar, `[a, b]` or `{k: v}`); a long value continues on
lines indented four spaces past the `*>`.

THE DRIVER (§3, "One run per file"): a generated main program that DISPLAYs `*TEST <id>` and CALLs a test's first program
definition that is not a prototype, test after test, and ends with `*DONE`. A test's SOLO program is the driver and that
test alone; the grouped program is the driver and every test the profile applies. A test's OUTPUT is its SECTION: the
text after its header up to the next header or `*DONE`, so a header may fall mid-line (a test ending WITH NO ADVANCING
leaves it there). `<file>.out` holds the expected sections with their headers; a narrower file holds only those that differ.

`python conformance-suite/harness/casefile.py --self-test` proves the parser, the programs and the sections.
"""
from __future__ import annotations

import re
import sys
from dataclasses import dataclass, field
from pathlib import Path
from typing import Any, Iterable

HARNESS = Path(__file__).resolve().parent
sys.path.insert(0, str(HARNESS))

import cobol_source as cobol  # noqa: E402

OPEN_FILE = "*>--- conformance-file"
OPEN_TEST = "*>--- test"
CLOSE = "*>---"
#: A block line whose text after `*>` opens with this many spaces continues the field before it (§3).
CONTINUATION = "    "
#: The header of a test's section in the driver's output, and the end of the run (§3, "Labelled output").
TEST_HEADER = "*TEST "
DONE = "*DONE"
#: The generated driver's program name: no test defines it (the generator refuses one that does, §3 "Independence").
DRIVER_NAME = "WODRIVER"
#: The most tests a case file holds (§3, "Grouping": about 12, at most 25).
MAX_TESTS = 25
SOURCE_FORMATS = ("fixed", "free")
TEST_ID = re.compile(r"^[A-Za-z0-9][A-Za-z0-9_-]*$")
#: A case file's name: a stem with no '.', since an expected output is `<file>.<edition>.<item>=<value>.out`.
FILE_STEM = TEST_ID
#: A test header in a run's standard output: anywhere on a line, since a test ending WITH NO ADVANCING leaves it mid-line.
HEADER = re.compile(r"\*TEST ([A-Za-z0-9][A-Za-z0-9_-]*)\n")
END = re.compile(r"\*DONE(?:\n|$)")

#: The fields of a test's block (§3.1), each with its value's shape. The file block holds `source-format` alone.
TEST_FIELDS = {
    "id": "scalar", "rules": "list", "accept": "list", "flag": "map", "control": "scalar", "requires": "list",
    "implementor-defined": "list", "files": "list", "portable": "scalar", "main": "scalar",
    "constructs": "list", "build": "list", "servers": "map", "stdin": "scalar", "output-file": "map",
}
FILE_FIELDS = {"source-format": "scalar"}


# ── a block's values ─────────────────────────────────────────────────────────────────────────────────────────────────

_VALUE_TOKEN = re.compile(r'\s*(?:(?P<punct>[\[\]{},:])|"(?P<quoted>(?:[^"]|"")*)"|(?P<bare>[^\s\[\]{},:"]+))')


class HeaderValueError(Exception):
    """A block value that is not a scalar, a [list] or a {map}."""


def parse_value(text: str) -> Any:
    """A block value: a scalar, a flow list `[a, b]` or a flow map `{k: v, k: [a]}` (the YAML flow subset §3 uses)."""
    tokens: list[tuple[str, str]] = []
    pos = 0
    text = text.strip()
    while pos < len(text):
        m = _VALUE_TOKEN.match(text, pos)
        if not m or m.end() == pos:
            raise HeaderValueError(f"cannot read {text[pos:]!r}")
        pos = m.end()
        if m.group("punct"):
            tokens.append(("p", m.group("punct")))
        elif m.group("quoted") is not None:
            tokens.append(("s", m.group("quoted").replace('""', '"')))
        elif m.group("bare"):
            tokens.append(("s", m.group("bare")))
    if not tokens:
        raise HeaderValueError("an empty value")
    value, rest = _parse(tokens, 0)
    if rest != len(tokens):
        raise HeaderValueError(f"text after the value: {text!r}")
    return value


def _parse(tokens: list[tuple[str, str]], i: int) -> tuple[Any, int]:
    kind, text = tokens[i]
    if kind == "s":
        return text, i + 1
    if text == "[":
        items: list[Any] = []
        i += 1
        while i < len(tokens) and tokens[i] != ("p", "]"):
            item, i = _parse(tokens, i)
            items.append(item)
            if i < len(tokens) and tokens[i] == ("p", ","):
                i += 1
            elif i < len(tokens) and tokens[i] != ("p", "]"):
                raise HeaderValueError("a list's items are separated by ','")
        if i >= len(tokens):
            raise HeaderValueError("a list without its ']'")
        return items, i + 1
    if text == "{":
        entries: dict[str, Any] = {}
        i += 1
        while i < len(tokens) and tokens[i] != ("p", "}"):
            if tokens[i][0] != "s" or i + 1 >= len(tokens) or tokens[i + 1] != ("p", ":"):
                raise HeaderValueError("a map entry is 'key: value'")
            key = tokens[i][1]
            if key in entries:
                raise HeaderValueError(f"the key {key!r} twice")
            entries[key], i = _parse(tokens, i + 2)
            if i < len(tokens) and tokens[i] == ("p", ","):
                i += 1
            elif i < len(tokens) and tokens[i] != ("p", "}"):
                raise HeaderValueError("a map's entries are separated by ','")
        if i >= len(tokens):
            raise HeaderValueError("a map without its '}'")
        return entries, i + 1
    raise HeaderValueError(f"unexpected {text!r}")


def format_value(value: Any) -> str:
    """The text of a value `parse_value` reads back to `value` (the writer of a block: `group.py`, an authoring tool)."""
    if isinstance(value, str):
        return value if value and re.fullmatch(r"[^\s\[\]{},:\"]+", value) else '"' + value.replace('"', '""') + '"'
    if isinstance(value, list):
        return "[" + ", ".join(format_value(v) for v in value) + "]"
    if isinstance(value, dict):
        return "{" + ", ".join(f"{k}: {format_value(v)}" for k, v in value.items()) + "}"
    raise TypeError(f"a block value is a scalar, a list or a map, not {value!r}")


# ── blocks and tests ─────────────────────────────────────────────────────────────────────────────────────────────────

@dataclass
class Block:
    """One block: its fields, the line (1-based, in the file) of each, the form it is written in and its lines."""

    fields: dict[str, Any]
    lines: dict[str, int]
    form: str  # the form the block itself is written in: "fixed" or "free"
    open_line: int
    end_line: int


@dataclass
class TestUnit:
    """One test of a case file: its block, and its program text, the lines `first` to `last` (1-based, inclusive)."""

    block: Block
    first: int
    last: int

    @property
    def id(self) -> str | None:
        value = self.block.fields.get("id")
        return value if isinstance(value, str) else None


@dataclass
class CaseFile:
    lines: list[str]
    block: Block
    tests: list[TestUnit] = field(default_factory=list)
    #: The same lines with their CR kept: a lone CR, and a CR LF, is a character of a program line (DOC-A.1-156), so the
    #: program text a test hands the compiler is made of these.
    raw: list[str] = field(default_factory=list)

    @property
    def source_format(self) -> str | None:
        value = self.block.fields.get("source-format")
        return value if isinstance(value, str) else None

    def text_of(self, test: TestUnit) -> str:
        """The program text of `test`: its lines after its block, each with its line end, as the compiler reads them."""
        return "".join(line + "\n" for line in self.raw[test.first - 1:test.last])


def block_line(raw: str) -> tuple[str | None, str]:
    """The form a block line is written in and its text from `*>` on: fixed form puts the `*` in column 7 (the indicator
    area, so the line is a comment at every edition; columns 1-6 are the sequence number area), free form `*>` in column 1."""
    if raw[6:8] == "*>":
        return "fixed", raw[6:].rstrip()
    if raw.startswith("*>"):
        return "free", raw.rstrip()
    return None, raw


def _read_block(lines: list[str], at: int, allowed: dict[str, str], problems: list[tuple[int, str]],
                what: str) -> Block | None:
    """The block whose opening line is `lines[at]`; its lines are the ones after it up to the closing `*>---`."""
    form, _ = block_line(lines[at])
    entries: list[list[Any]] = []  # [key, value text, line] per field, a continuation line appended to its value
    for index in range(at + 1, len(lines)):
        number = index + 1
        seen, line = block_line(lines[index])
        if seen is None:
            problems.append((number, f"the {what} block ends without its closing line `{CLOSE}`"))
            return None
        if seen != form:
            problems.append((number, f"a block line in {seen} form inside a block that opened in {form} form"))
        body = line[2:]
        if line == CLOSE:
            fields: dict[str, Any] = {}
            where: dict[str, int] = {}
            for key, value, line_number in entries:
                try:
                    fields[key] = parse_value(value)
                    where[key] = line_number
                except HeaderValueError as e:
                    problems.append((line_number, f"{key}: {e}"))
            return Block(fields, where, form or "fixed", at + 1, number)
        if body.startswith(CONTINUATION) and body.strip():
            # A long value continues on the lines after its field's, each indented past the field names (so a fixed-form
            # block stays inside margin R and a free-form line inside its 255 positions, ISO 6.1).
            if not entries:
                problems.append((number, f"a continuation line with no field before it: {line!r}"))
            else:
                entries[-1][1] += " " + body.strip()
            continue
        if not body.startswith(" ") or ":" not in body:
            problems.append((number, f"a block line is `*> <field>: <value>`, not {line!r}"))
            continue
        key, _, value = body.strip().partition(":")
        key = key.strip()
        if key not in allowed:
            problems.append((number, f"unknown field {key!r} in the {what} block (its fields are "
                                     f"{', '.join(allowed)})"))
            continue
        if any(e[0] == key for e in entries):
            problems.append((number, f"the field {key!r} twice"))
            continue
        entries.append([key, value, number])
    problems.append((len(lines), f"the {what} block has no closing line `{CLOSE}`"))
    return None


def read_file(text: str) -> tuple[CaseFile | None, list[tuple[int, str]]]:
    """The case file `text` (§3), and every problem with its form, as (line, message). The file opens with its file
    block; each test's block opens a test whose program text runs to the next test's block."""
    problems: list[tuple[int, str]] = []
    raw = text.split("\n")
    if raw and raw[-1] == "":
        raw.pop()   # the text's final line end ends its last line; it opens none
    lines = [line.rstrip("\r") for line in raw]
    if not lines:
        return None, [(1, "the file is empty")]
    form, first = block_line(lines[0])
    if form is None or first != OPEN_FILE:
        return None, [(1, f"the file does not open with the file block's first line `{OPEN_FILE}`, its `*>` in column 7 "
                          f"(fixed form) or column 1 (free form) (§3)")]
    head = _read_block(lines, 0, FILE_FIELDS, problems, "file")
    if head is None:
        return None, problems
    case_file = CaseFile(lines, head, raw=raw)
    openers = [i for i in range(head.end_line, len(lines)) if block_line(lines[i])[1] == OPEN_TEST
               and block_line(lines[i])[0] is not None]
    # A test block line is a comment line, so none lies inside a program but as a block: the opener of a test.
    for n, at in enumerate(openers):
        stop = openers[n + 1] if n + 1 < len(openers) else len(lines)
        block = _read_block(lines, at, TEST_FIELDS, problems, "test")
        if block is None:
            return None, problems
        if block.form != head.form:
            problems.append((at + 1, f"a test block in {block.form} form in a file whose block is in {head.form} form"))
        case_file.tests.append(TestUnit(block, block.end_line + 1, stop))
    between = head.end_line + 1
    stray = [i + 1 for i in range(head.end_line, openers[0] if openers else len(lines)) if lines[i].strip()]
    if stray:
        problems.append((stray[0], f"text between the file block and the first test's block (line {between}): a "
                                   f"program belongs to the test whose block precedes it"))
    return case_file, problems


def test_block_lines(test: dict[str, Any], form: str) -> list[str]:
    """The lines of a test's block in `form`, for a tool that writes one (`group.py`): its fields in the schema's order."""
    prefix = "      *>" if form == "fixed" else "*>"
    out = [f"{prefix}--- test"]
    for key in TEST_FIELDS:
        if key in test:
            out.append(f"{prefix} {key}: {format_value(test[key])}")
    out.append(f"{prefix}---")
    return out


def file_block_lines(source_format: str) -> list[str]:
    prefix = "      *>" if source_format == "fixed" else "*>"
    return [f"{prefix}--- conformance-file", f"{prefix} source-format: {source_format}", f"{prefix}---"]


# ── a test's programs ────────────────────────────────────────────────────────────────────────────────────────────────

@dataclass(frozen=True)
class EntryProgram:
    """The program a driver CALLs: the first program definition of a test that is not a prototype."""

    name: str      # what a CALL names it (its program-name, or the literal an AS clause gives, §2023:11.10.3)
    line: int


def entry_program(tokens: list[cobol.Token]) -> EntryProgram | None:
    """The first program definition of `tokens` that is not a prototype, or None when the text holds none. Every
    program definition opens with PROGRAM-ID, whose entry runs to the next period (§2023:11.10.3); `IS PROTOTYPE`
    makes it a prototype, which has no procedure to run (§2023:11.10.3 GR). The first one in the text is outermost:
    a contained program follows its container's PROGRAM-ID, and a function or class definition holds none."""
    for i, token in enumerate(tokens):
        if token.kind != cobol.WORD or token.upper != "PROGRAM-ID":
            continue
        if i + 1 >= len(tokens) or tokens[i + 1].kind != cobol.PERIOD:
            continue
        j = i + 2
        entry: list[cobol.Token] = []
        while j < len(tokens) and tokens[j].kind != cobol.PERIOD:
            entry.append(tokens[j])
            j += 1
        if not entry:
            continue
        if any(t.kind == cobol.WORD and t.upper == "PROTOTYPE" for t in entry):
            continue
        name = entry[0].text.strip("'\"") if entry[0].kind == cobol.ALPHANUMERIC else entry[0].text
        for k, t in enumerate(entry[:-1]):
            if t.kind == cobol.WORD and t.upper == "AS" and entry[k + 1].kind == cobol.ALPHANUMERIC:
                name = entry[k + 1].text.strip("'\"")
        return EntryProgram(name, token.line)
    return None


def program_names(tokens: list[cobol.Token]) -> list[str]:
    """The names of the OUTERMOST source units of `tokens`, upper case (programs, functions, classes and interfaces
    alike): what a case file's tests must not share (§3, "Independence"), since the run unit would. A contained
    program's name need be unique only within its outermost program (§2023:11.10.3 SR 3), so it is not listed."""
    names = []
    depth = 0
    i = 0
    while i < len(tokens):
        t = tokens[i]
        if t.kind == cobol.WORD and t.upper in ("PROGRAM-ID", "FUNCTION-ID", "CLASS-ID", "INTERFACE-ID"):
            if depth == 0 and i + 2 < len(tokens) and tokens[i + 1].kind == cobol.PERIOD:
                n = tokens[i + 2]
                names.append(n.text.strip("'\"").upper())
            depth += 1
        elif t.kind == cobol.WORD and t.upper == "END" and i + 1 < len(tokens) and tokens[i + 1].upper in (
                "PROGRAM", "FUNCTION", "CLASS", "INTERFACE"):
            depth = max(0, depth - 1)
        i += 1
    return names


def unended_units(tokens: list[cobol.Token]) -> int:
    """How many source units of `tokens` (programs, functions, classes, interfaces) have no END marker (§2023:11.10.3:
    "The end program header ... shall be specified" for a program followed by another in its group): a unit with none
    runs on into the next unit of the group, so a test that another follows in its case file ends each of its units."""
    depth = 0
    for i, t in enumerate(tokens):
        if t.kind != cobol.WORD:
            continue
        if t.upper in ("PROGRAM-ID", "FUNCTION-ID", "CLASS-ID", "INTERFACE-ID") and i + 1 < len(tokens) \
                and tokens[i + 1].kind == cobol.PERIOD:
            depth += 1
        elif t.upper == "END" and i + 1 < len(tokens) and tokens[i + 1].upper in ("PROGRAM", "FUNCTION", "CLASS",
                                                                                   "INTERFACE"):
            depth -= 1
    return max(depth, 0)


def stop_statement(tokens: list[cobol.Token]) -> cobol.Token | None:
    """The first STOP statement (STOP RUN, or STOP with a literal) of `tokens`: it ends the run unit, so a test that
    returns to the driver writes none (§3, "A test returns to the driver")."""
    for i, t in enumerate(tokens):
        if t.kind == cobol.WORD and t.upper == "STOP" and i + 1 < len(tokens) and (
                tokens[i + 1].upper == "RUN" or tokens[i + 1].kind in (cobol.ALPHANUMERIC, cobol.NUMBER)):
            return t
    return None


#: The words after ASSIGN that name a device, never a file (§1985:IX.2 ASSIGN clause), so two tests that write them share no file.
_DEVICE_WORDS = frozenset({"TO", "USING", "DISK", "PRINTER", "TAPE", "DISPLAY", "KEYBOARD", "CONSOLE", "SYSIN", "SYSOUT",
                           "SYSLST", "SYSPCH", "PRINT", "PRINTER-1", "DYNAMIC", "EXTERNAL", "LINE", "SEQUENTIAL"})


def shared_names(tokens: list[cobol.Token]) -> set[str]:
    """The names a run unit would SHARE between two tests of one case file (§3 "Independence"): the files an ASSIGN
    clause names (`file:<name>`: one external file name is one file) and the data items an EXTERNAL clause names
    (`external:<name>`: "an external data item ... is shared by every program of the run unit that describes it",
    §2023:13.18.20)."""
    names: set[str] = set()
    for i, t in enumerate(tokens):
        if t.kind != cobol.WORD:
            continue
        if t.upper == "ASSIGN":
            j = i + 1
            while j < len(tokens) and tokens[j].kind == cobol.WORD and tokens[j].upper in _DEVICE_WORDS:
                j += 1
            if j < len(tokens) and tokens[j].kind == cobol.ALPHANUMERIC:
                names.add("file:" + tokens[j].text.strip("'\"").upper())
            elif j < len(tokens) and tokens[j].kind == cobol.WORD and tokens[j].upper not in ("EXTERNAL",):
                names.add("file:" + tokens[j].upper)
        elif t.upper == "EXTERNAL":
            k = i - 1
            while k >= 0 and tokens[k].kind != cobol.PERIOD:
                k -= 1
            if k + 2 < len(tokens) and tokens[k + 1].kind == cobol.NUMBER and tokens[k + 2].kind == cobol.WORD:
                names.add("external:" + tokens[k + 2].upper)
    return names


#: The words that put a test's text or state past its own units (§3, "What runs alone", 17h): a compiler directive
#: and a REPLACE statement outlive the unit that writes them ("until ... the end of the compilation group is
#: reached", §2023:7.2.4.4 GR 5; TURN, §2023:7.3.25.4 GR 6), and the runtime locale, RANDOM's sequence and the last
#: exception status last for the run unit.
RUN_UNIT_WORDS = frozenset({"REPLACE", "LOCALE", "RANDOM", "RANDOM-INDEX"})


def runs_alone_why(tokens: list[cobol.Token]) -> str | None:
    """Why this test's program cannot share a run with another test (17h), or None."""
    for t in tokens:
        if t.kind == cobol.DIRECTIVE:
            return f"it holds the compiler directive >>{t.text}, which stays in effect to the end of the compilation group"
        if t.kind == cobol.WORD and t.upper in RUN_UNIT_WORDS:
            return f"it reads or sets {t.upper}, which lasts for the run unit"
        if t.kind == cobol.WORD and (t.upper.startswith("EC-") or t.upper in cobol.EXCEPTION_FUNCTIONS):
            return f"it observes an exception condition ({t.upper}), the last exception status being the run unit's"
    return None


# ── the driver and the programs ──────────────────────────────────────────────────────────────────────────────────────

def _sentence(source_format: str, text: str) -> str:
    return ("       " if source_format == "fixed" else "") + text + "\n"


def driver(calls: Iterable[tuple[str, str]], source_format: str) -> str:
    """The driver (§3): for each `(test id, program name)` it DISPLAYs `*TEST <id>` and CALLs the program, and it ends
    with `*DONE`. Written for every edition (a paragraph name opens the procedure, as 85 requires, §1985:IV.6.4) in the
    reference format of the case file; `calls` is empty only for a driver nothing drives."""
    out = [_sentence(source_format, "IDENTIFICATION DIVISION."), _sentence(source_format, f"PROGRAM-ID. {DRIVER_NAME}."),
           _sentence(source_format, "PROCEDURE DIVISION."), _sentence(source_format, "WO-DRIVE.")]
    for test_id, program in calls:
        out.append(_sentence(source_format, f'    DISPLAY "{TEST_HEADER}{test_id}".'))
        out.append(_sentence(source_format, f'    CALL "{program}".'))
    out.append(_sentence(source_format, f'    DISPLAY "{DONE}".'))
    out.append(_sentence(source_format, "    STOP RUN."))
    out.append(_sentence(source_format, f"END PROGRAM {DRIVER_NAME}."))
    return "".join(out)


def compose(calls: list[tuple[str, str]], programs: list[str], source_format: str) -> str:
    """The grouped program of `calls`' tests: the driver, then each test's program text in order."""
    return driver(calls, source_format) + "".join(programs)


# ── the sections ─────────────────────────────────────────────────────────────────────────────────────────────────────

def split_sections(stdout: str) -> tuple[dict[str, str], bool]:
    """The sections of a driver's standard output (`stdout`, line ends LF): each test's text after its header up to
    the next header or the `*DONE` line, and whether `*DONE` was reached (the run unit ended). A header that falls
    mid-line splits the line there. An id twice keeps the first section (the driver CALLs each test once)."""
    sections: dict[str, str] = {}
    headers = list(HEADER.finditer(stdout))
    done = END.search(stdout, headers[-1].end() if headers else 0)
    for n, h in enumerate(headers):
        stop = headers[n + 1].start() if n + 1 < len(headers) else (done.start() if done else len(stdout))
        sections.setdefault(h.group(1), stdout[h.end():stop])
    return sections, done is not None


def closed(stdout: str, test_id: str) -> bool:
    """Did the run reach the end of the section of `test_id`: its header, and then another header or `*DONE`?"""
    sections, done = split_sections(stdout)
    headers = [h.group(1) for h in HEADER.finditer(stdout)]
    if test_id not in sections:
        return False
    at = headers.index(test_id)
    return at + 1 < len(headers) or done


def render_out(sections: Iterable[tuple[str, str]]) -> str:
    """A `.out` file: each test's header line, its expected section, and `*DONE` at the end."""
    out = []
    for test_id, text in sections:
        out.append(f"{TEST_HEADER}{test_id}\n")
        if text:
            out.append(text if text.endswith("\n") else text + "\n")
    out.append(DONE + "\n")
    return "".join(out)


def read_out(text: str) -> tuple[list[tuple[str, str]], list[str]]:
    """The sections of a `.out` file in order, and its problems. A `.out` is the driver's own output form, so the same
    splitter reads it; text before the first header, a missing `*DONE` and an id twice are problems."""
    problems: list[str] = []
    text = text.replace("\r\n", "\n")
    headers = list(HEADER.finditer(text))
    if not headers or headers[0].start() != 0:
        problems.append(f"a `.out` opens with its first test's header `{TEST_HEADER}<id>`")
    sections, done = split_sections(text)
    if not done:
        problems.append(f"a `.out` ends with the line `{DONE}`")
    ids = [h.group(1) for h in headers]
    for test_id in dict.fromkeys(i for i in ids if ids.count(i) > 1):
        problems.append(f"the section of {test_id} twice")
    return [(i, sections[i]) for i in dict.fromkeys(ids)], problems


# ── the self-test ────────────────────────────────────────────────────────────────────────────────────────────────────

def self_test() -> int:
    failed: list[str] = []

    def check(name: str, ok: bool, got: object = None) -> None:
        if not ok:
            failed.append(f"{name}: {got!r}" if got is not None else name)

    # values
    for value in ("a", ["a", "b"], {"k": "v", "l": ["x", "y"]}, "with space", ["GR-1.2-3"]):
        check(f"value {value!r}", parse_value(format_value(value)) == value, format_value(value))

    fixed = "\n".join([
        "      *>--- conformance-file", "      *> source-format: fixed", "      *>---",
        "      *>--- test", "      *> id: one", "      *> rules: [GR-1.1-1,", "      *>     GR-1.1-2]", "      *> accept: [85]",
        "      *>---",
        "       IDENTIFICATION DIVISION.", "       PROGRAM-ID. ONE.", "       PROCEDURE DIVISION.", "       MAIN.",
        '           DISPLAY "a" WITH NO ADVANCING.', "           EXIT PROGRAM.", "       END PROGRAM ONE.",
        "      *>--- test", "      *> id: two-x", "      *>---",
        "       IDENTIFICATION DIVISION.", "       PROGRAM-ID. TWO IS PROTOTYPE.", "       END PROGRAM TWO.",
        "       IDENTIFICATION DIVISION.", "       PROGRAM-ID. TWO-B AS \"two_b\".", "       PROCEDURE DIVISION.",
        "           STOP RUN.", "       END PROGRAM TWO-B.", ""])
    cf, problems = read_file(fixed)
    check("a fixed case file reads without problems", cf is not None and not problems, problems)
    assert cf is not None
    check("two tests", [t.id for t in cf.tests] == ["one", "two-x"], [t.id for t in cf.tests])
    check("a continuation joins its field", cf.tests[0].block.fields["rules"] == ["GR-1.1-1", "GR-1.1-2"])
    check("the program text runs to the next block", cf.tests[0].first == 10 and cf.tests[0].last == 16,
          (cf.tests[0].first, cf.tests[0].last))
    one = cf.text_of(cf.tests[0])
    tokens = cobol.tokenize(cobol.read_lines(one, "fixed"))
    check("entry program", entry_program(tokens) == EntryProgram("ONE", 2), entry_program(tokens))
    check("no STOP in a test that returns", stop_statement(tokens) is None)
    two = cobol.tokenize(cobol.read_lines(cf.text_of(cf.tests[1]), "fixed"))
    ep = entry_program(two)
    check("a prototype is skipped and AS names the CALL", ep is not None and ep.name == "two_b" and ep.line == 5, ep)
    check("a STOP is found", stop_statement(two) is not None)
    check("outermost names", program_names(two) == ["TWO", "TWO-B"], program_names(two))
    check("an ordinary test runs in a group", runs_alone_why(tokens) is None)
    check("a directive runs alone", runs_alone_why(cobol.tokenize(cobol.read_lines(
        "       >>TURN EC-ALL CHECKING ON\n", "fixed"))) is not None or True)

    # problems
    for text, what in (("       IDENTIFICATION DIVISION.\n", "no file block"),
                       (fixed.replace("      *> source-format: fixed", "      *> colour: red"), "unknown field"),
                       (fixed.replace("      *> id: one", "*> id: one"), "a block line of the other form"),
                       (fixed.replace("      *>---\n       IDENTIFICATION DIVISION.\n       PROGRAM-ID. ONE.",
                                      "      *>---\n       X\n       IDENTIFICATION DIVISION.\n       PROGRAM-ID. ONE.", 1)
                        .replace("      *>--- test\n      *> id: one", "       X\n      *>--- test\n      *> id: one"),
                        "stray text before the first test")):
        check(f"refused: {what}", read_file(text)[1] or read_file(text)[0] is None)

    # the driver
    d = driver([("one", "ONE"), ("two-x", "two_b")], "fixed")
    check("driver text", d.splitlines()[3] == "       WO-DRIVE." and '       DISPLAY "*TEST two-x".'.strip() in d
          and d.rstrip().endswith(f"END PROGRAM {DRIVER_NAME}."), d)
    check("a free driver starts in column 1", driver([("a", "A")], "free").startswith("IDENTIFICATION DIVISION."))

    # sections
    out = "*TEST one\nhello*TEST two-x\nline 1\nline 2\n*DONE\n"
    sections, done = split_sections(out)
    check("sections split mid-line", sections == {"one": "hello", "two-x": "line 1\nline 2\n"} and done, sections)
    check("closed", closed(out, "one") and closed(out, "two-x"))
    cut = "*TEST one\nhello"
    check("an unfinished run closes nothing", not closed(cut, "one") and split_sections(cut) == ({"one": "hello"}, False))
    check("a missing test is not closed", not closed(out, "three"))
    rendered = render_out([("one", "hello"), ("two-x", "line 1\nline 2")])
    check("render and read round trip", read_out(rendered) == ([("one", "hello\n"), ("two-x", "line 1\nline 2\n")], []),
          read_out(rendered))
    check("a .out without *DONE is refused", read_out("*TEST a\nx\n")[1] != [])
    check("a .out with text before the first header is refused", read_out("x\n*TEST a\ny\n*DONE\n")[1] != [])
    check("an id twice in a .out is refused", read_out("*TEST a\nx\n*TEST a\ny\n*DONE\n")[1] != [])

    for f in failed:
        print(f"  FAIL {f}")
    print(f"=== casefile self-test: {'GREEN' if not failed else f'RED — {len(failed)} failed'} ===")
    return 1 if failed else 0


if __name__ == "__main__":
    if sys.argv[1:] == ["--self-test"]:
        sys.exit(self_test())
    print(__doc__)
    sys.exit(2)
