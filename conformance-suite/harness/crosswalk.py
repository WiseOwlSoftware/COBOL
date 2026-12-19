#!/usr/bin/env python3
"""The NIST-85 crosswalk: each CCVS85 unit and its mechanical map to the 1985 catalog's rows (DESIGN-conformance-suite.md
section 6.3, kb/Work PB6049).

    python conformance-suite/harness/crosswalk.py             # the map's counts, one verdict line
    python conformance-suite/harness/crosswalk.py --build     # write tests/nist/crosswalk/<program>.json for every program,
                                                              # every adjudicated entry kept verbatim
    python conformance-suite/harness/crosswalk.py --check     # the audit: every file agrees with its program and the catalog

THE UNIT is NIST's own test (section 6.3): one paragraph-name test (a distinct literal the program moves to its test-name
field, `PAR-NAME` or OBIC1A's and OBIC2A's `PARAGRAPH-NAME`, blanks trimmed; in NC110M, which declares no such field, a
`<name>-TEST` paragraph) and one expected flag (a `Message expected for above statement:` comment) of the flagging
programs. A paragraph move the tool cannot read as a literal (a table-driven name) is listed `unenumerated` and owed,
never dropped; an adjudicated site (`basis: "adjudicated: <reason>"`, and the `rows` its table-driven units carry) is a unit of
those rows, kept verbatim by `--build` and refused by `--check` when its line, text or reason no longer holds. The 17 FIPS programs (the ones whose flags expect NON-CONFORMING STANDARD, decision 11) hold only flags,
every one `excluded` with the reason `fips-pub-21-1`. A program is its file's own source program: a later separately
compiled program of the file that is a corpus program of its own (a chain's ST102A in ST101A.cob) is read in its own file
alone (`own_program`).

THE MAP is mechanical and says so (`basis: "mechanical"`): NIST's references seed it and never decide it (section 6.3).
An entry whose basis is `adjudicated: <reason>` is an ADJUDICATION (Stage 4, PB4696; any other basis is refused): `--build` merges by unit name and keeps it verbatim,
and reports it when a program fact it was decided on (its lines, FEATURE, ANSI-REFERENCE or flag) no longer holds or the
program no longer has its unit; `--check` refuses a file in which a rebuild would change an adjudicated entry (kb/Work
PB6131). A unit's `ANSI-REFERENCE` is the last one its program moved before the unit's `PAR-NAME` move, read as page and section
tokens (`VI-106 6.19.4 GR1`) and resolved to the catalog's rows by the section's locator. NIST's numbering is not the held
text's after the ENTER statement, which the held text prints as VI.6.12 and NIST's numbering omits, so a section the
renumbering table names is first carried to the held text's number (`held`: NIST's MULTIPLY 6.19.4 is `VI.6.20.4`). A rule
named with its kind (`GR10`, `SR5&6`) is that kind's rule even where NIST typed another subsection (`6.20.2 GR10` is the
held PERFORM's GR10, in `6.21.4`); a parenthesised number (`4.6.4(5)`) takes the subsection's kind. A
reference is believed only when it also agrees with the unit's own words: the FEATURE and paragraph-name words must
begin or continue a word of the cited section's subject. A unit is

    rows         every cited section resolves to the rule it names, and the section's subject agrees with the unit: its rows
                 (a format-keyed name `MPY-TEST-F1-n` adds the statement's FMT row)
    open         anything else, `resolution` `ambiguous` (candidate rows from the literal reference or from the one section
                 whose subject names the unit) or `unmapped` (none); Stage 4 (PB4696) adjudicates it with a refuter
    excluded     with a reason (`EXCLUSIONS`): a FIPS flag, CCVS's own machinery, a test NIST ships deleted; a test number
                 the program reserves and never writes (`MOVE "NOT USED" TO RE-MARK`, its `PAR-NAME` move and the
                 PRINT-DETAIL that lists it, nothing between) is CCVS's own machinery whatever its reference says, and
                 `--check` refuses an entry that disposes of it otherwise

A flag unit maps through Appendix C.1: the catalog marks each obsolete row `obsolete: C.1(n)`, and the flagged statement
names the element n. An element with one row maps to it; one with several is `ambiguous`.

`unmet(edition)` is the NIST term of `suite_status.py`: the units that need an authored witness (`open`, an
`unenumerated` site, and a `rows` unit with an observable row no cleared test, determination or derivation witnesses: row
level only, since the coverage points are PB6050's). `awaiting(edition)` is the status line's own term for the `rows`
units whose only unmet rows are documented non-support that waits on work (a closed departure is met, kb/Work PB7229): no test can be authored for them, so they are not in `unmet`, and
the suite is not COMPLETE while one remains.
"""
from __future__ import annotations

import argparse
import bisect
import json
import re
import sys
from dataclasses import dataclass, field
from pathlib import Path
from typing import Any, Iterable

HERE = Path(__file__).resolve().parent
SUITE = HERE.parent
REPO = SUITE.parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(REPO / "scripts" / "spec"))
sys.path.append(str(REPO / "scripts"))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402

VERDICT = "=== CROSSWALK 85: "
NIST = REPO / "tests" / "nist"
PROGRAMS = NIST / "programs"
CROSSWALK = NIST / "crosswalk"
EDITION = "85"
BASIS = "mechanical"
#: the reasons a unit may be excluded (design 6.3); a reason this table lacks is refused
EXCLUSIONS = {"fips-pub-21-1": "FIPS PUB 21-1 subset flagging (decision 11): a US federal layer with no ISO text",
              "ccvs-scaffolding": "CCVS's own machinery",
              "nist-deleted": "a test NIST ships deleted: its golden reports it TEST DELETED, or control never reaches it, "
                              "so it checks no statement"}
#: the rows a `rows` unit is subsumed by: a cleared test, a determination, or a standing derivation settles the row, or
#: the row is a closed departure (`closed-departures.json`: a landed owner decision settles it for good, kb/Work PB7229), or
#: the row is ruled implementor-only (`obligations.py`): what the unit checks is the implementor's choice, which WiseOwl's
#: own accepted test of the row pins, and no portable test can check it
MET = frozenset({"suite", "determination", "derivation", "implementor-only", "closed-departure"})
#: the witness of a row whose verdict is DOCUMENTED-NON-SUPPORT (`obligations.py`): no program can observe it until WiseOwl
#: implements it, so no test can be authored and it is in no way MET. A unit whose every unmet row is of this kind is
#: `awaiting` the implementation (design 6.3, "Units on documented-non-support rows"): never subsumed, never owed an authored test
NON_SUPPORT = "non-support"
#: the documented-non-support rows no CCVS85 unit can observe, each with the reason (design 6.3, "Units on documented-non-support
#: rows"). Every one acts on a condition WiseOwl's environment never produces, so no unit's test can reach what it requires: a
#: unit never maps to one, however wide the clause its reference cites. A non-support row a unit can observe (a program that
#: uses the unsupported construct, a value the determination departs from) is not here: its unit stays `awaiting`. A row is
#: added only after its text is read against every unit that would name it
UNREACHABLE_ROWS = {
    "1985-GR-VII.4.4.4-9": "§1985:VII.4.4.4 GR9 acts on the end of a reel/unit during READ; no reel or unit device is supported "
                           "(docs/conformance/9.1/1985-GR-VII.4.4.4-9.md), every file being one host path, so no test reaches it",
    "1985-GR-VII.4.7.4-15": "§1985:VII.4.7.4 GR15 acts on the end of a reel/unit during WRITE; no reel or unit device is supported "
                            "(docs/conformance/9.1/1985-GR-VII.4.7.4-15.md), every file being one host path, so no test reaches it",
}
DISPOSITIONS = ("rows", "open", "excluded")
RESOLUTIONS = ("ambiguous", "unmapped")


class CrosswalkError(Exception):
    """An input the tool cannot resolve: a count over it would be no measure, so it fails loudly."""


# ── the program text ─────────────────────────────────────────────────────────────────────────────────────────────────

_SENTENCE_FLAG = re.compile(r"message expected for (?:above|following) statement:\s*(?P<kind>OBSOLETE|NON-CONFORMING)", re.I)
#: the test-name field a CCVS85 program moves each test's name to: `PAR-NAME`, or `PARAGRAPH-NAME` in OBIC1A and OBIC2A,
#: which hand it to OBIC3A for printing (kb/Work PB7189). A whole word: `PARAGRAPH-NAME-11` (NC210A) is another item
_NAME_FIELD = r"(?:PAR-NAME|PARAGRAPH-NAME)(?![\w-])"
#: the feature field beside it: `FEATURE`, or `FEATURE-TESTED` in OBIC1A and OBIC2A
_FEATURE_FIELD = r"(?:FEATURE|FEATURE-TESTED)(?![\w-])"
_PAR_LITERAL = re.compile(rf'MOVE\s+"(?P<name>[^"]+)"\s+TO\s+(?:{_FEATURE_FIELD}\s*,\s*)?{_NAME_FIELD}', re.I)
_PAR_OTHER = re.compile(rf"MOVE\s+(?P<src>[^\s\"]+(?:\s*\([^)]*\))?)\s+TO\s+{_NAME_FIELD}", re.I)
_FEATURE = re.compile(rf'MOVE\s+"(?P<text>[^"]*)"\s+TO\s+{_FEATURE_FIELD}', re.I)
#: a data description entry of a test-name field: a program declaring none names its tests by no field (NC110M)
_NAME_FIELD_ENTRY = re.compile(rf"^\s*\d\d\s+{_NAME_FIELD}", re.I | re.M)
#: a test's result reported: a PERFORM of CCVS's PASS or FAIL paragraph, or a PASS or FAIL literal moved to the result a
#: called program prints (OBIC1A's `MOVE "FAIL " TO PASS-OR-FAIL`). The PASS and FAIL paragraphs' own `MOVE "PASS " TO
#: P-OR-F`, in every CCVS program, report no test of their own
_REPORTS = re.compile(r'PERFORM\s+(?:PASS|FAIL)(?![\w-])|MOVE\s+"(?:PASS|FAIL)\s*"\s+TO\s+(?!P-OR-F(?![\w-]))', re.I)
#: the LINKAGE SECTION's data description entries: a test-name move from one relays the name a caller moved (OBIC3A)
_LINKAGE = re.compile(r"\bLINKAGE\s+SECTION\s*\.(?P<entries>.*?)(?=\bPROCEDURE\s+DIVISION\b|\Z)", re.I | re.S)
_ENTRY_NAME = re.compile(r"^\s*\d\d\s+(?P<name>[A-Z0-9][A-Z0-9-]*)", re.I | re.M)
#: a test paragraph of a program declaring no test-name field (NC110M's GO-TEST and PERFORM-TEST), and the report line it
#: displays: its FEATURE column (CCVS's ` FEATURE     RESULTS AND` heading, the literal's first 12 characters) is the feature
_TEST_PARAGRAPH = re.compile(r"^(?P<name>[A-Z0-9][A-Z0-9-]*-TEST)\.[ ]*$", re.I | re.M)
_DISPLAY_LITERAL = re.compile(r'DISPLAY\s+"(?P<text>[^"]*)"', re.I)
_REFERENCE = re.compile(r'MOVE\s+"(?P<text>[^"]*)"\s+TO\s+ANSI-REFERENCE\b', re.I)
#: CCVS's own reset of the name (`IF REC-CT EQUAL TO ZERO MOVE SPACE TO PAR-NAME`): no unit
_RESETS = frozenset({"SPACE", "SPACES"})
#: a test number the program reserves and never writes: the report line CCVS prints NOT USED, with no statement of the test
#: between (NC250A's IF--TEST-44 and 45). Its `move` group starts where `_PAR_LITERAL`'s match of the same move does
_NOT_USED = re.compile(r'MOVE\s+"NOT USED"\s+TO\s+RE-MARK\s*\.?\s*(?P<move>MOVE\s+"[^"]+"\s+TO\s+(?:FEATURE\s*,\s*)?PAR-NAME\b)'
                       r'\s*\.?\s*PERFORM\s+PRINT-DETAIL\b', re.I)
#: a paragraph header (columns 8-72, the name alone on its line): the unit's own test paragraph ends the init paragraph
_PARAGRAPH = re.compile(r"^[A-Z0-9][A-Z0-9-]*\.[ ]*$", re.I | re.M)
_FORMAT_KEYED = re.compile(r"-F(?P<format>\d+)(?:-|$)")


@dataclass(frozen=True)
class SourceLine:
    number: int
    area: str       # columns 8-72: the text a compiler reads
    comment: bool


def source_lines(text: str) -> list[SourceLine]:
    """The fixed-form lines of a CCVS program: sequence area dropped, columns 8-72 kept, a `*` or `/` in column 7 a comment."""
    out = []
    for n, raw in enumerate(text.splitlines(), 1):
        indicator = raw[6] if len(raw) > 6 else " "
        out.append(SourceLine(n, raw[7:72] if len(raw) > 7 else "", indicator in "*/"))
    return out


@dataclass
class Program:
    name: str
    #: name -> (lines, feature, ansi-reference or None); in first-appearance order
    units: dict[str, tuple[list[int], str, str | None]] = field(default_factory=dict)
    #: (line, kind, flagged statement) in file order
    flags: list[tuple[int, str, str]] = field(default_factory=list)
    #: (line, text) of a PAR-NAME move that names no literal
    unenumerated: list[tuple[int, str]] = field(default_factory=list)
    #: (line, text) of a test-name move from a LINKAGE SECTION item: the name a caller moved, a unit of the caller
    relayed: list[tuple[int, str]] = field(default_factory=list)
    #: the program reports a test's result (`_REPORTS`); one that does and holds no unit, flag, site or relay names its
    #: tests in a way the enumeration does not read (`unread_problems`)
    reports: bool = False
    #: the units every one of whose PAR-NAME moves is a reserved number's NOT USED line (`_NOT_USED`)
    reserved: set[str] = field(default_factory=set)


_PROGRAM_ID = re.compile(r"\bPROGRAM-ID\s*\.\s*(?P<name>[A-Z0-9][A-Z0-9-]*)", re.I)


def separate_programs(lines: list[SourceLine]) -> list[tuple[str | None, int, int]]:
    """The separately compiled programs of a file as (program-name, first line, last line). A file is a sequence of them,
    each but the last ended by the end program header naming it (§1985:VI.2.3.3 GR2), the last by the end of the file
    (§1985:VI.2.3.3 GR1c); a program one contains lies before its container's header and is part of it. A file naming no
    program is one entry named None."""
    code = [ln for ln in lines if not ln.comment]
    out: list[tuple[str | None, int, int]] = []
    first, at = 1, 0
    while at < len(code):
        named = _PROGRAM_ID.search("\n".join(ln.area for ln in code[at:]))
        if not named:
            break
        end = re.compile(rf"\bEND\s+PROGRAM\s+{re.escape(named.group('name'))}\s*\.", re.I)
        close = next((i for i in range(at, len(code)) if end.search(code[i].area)), len(code) - 1)
        out.append((named.group("name").upper(), first, code[close].number))
        first, at = code[close].number + 1, close + 1
    if not out:
        return [(None, 1, lines[-1].number if lines else 0)]
    name, start, _ = out[-1]
    out[-1] = (name, start, lines[-1].number)    # the lines after the last header (blank, comment) are the last program's
    return out


def own_program(lines: list[SourceLine], corpus: frozenset[str]) -> list[SourceLine]:
    """The lines of the file's own source program. A NIST file of a chain (ST101A.cob holds ST101A, ST102A and ST103A;
    IC101A.cob holds IC101A and the IC102A it calls) is a sequence of separately compiled programs (`separate_programs`),
    and a later one that is a program of the corpus (`corpus`: the names of the corpus's programs, its files' stems) is
    that file's, so its units and flags are read there alone. The file's own lines are its first program's, with each
    later program the corpus holds no file of (IC222A's IC222A-1, a program IC222A calls)."""
    programs = separate_programs(lines)
    kept = [(start, end) for i, (name, start, end) in enumerate(programs) if i == 0 or name not in corpus]
    return [ln for ln in lines if any(start <= ln.number <= end for start, end in kept)]


def parse_program(name: str, text: str, corpus: frozenset[str]) -> Program:
    """The units and flags of the program `name`, whose file's text is `text`, in the corpus of the programs `corpus`."""
    lines = own_program(source_lines(text), corpus)
    code = [ln for ln in lines if not ln.comment]
    body = "\n".join(ln.area for ln in code)
    starts, pos = [], 0
    for ln in code:
        starts.append(pos)
        pos += len(ln.area) + 1

    def line_at(offset: int) -> int:
        return code[bisect.bisect_right(starts, offset) - 1].number

    events = []
    for kind, pattern in (("feature", _FEATURE), ("reference", _REFERENCE), ("unit", _PAR_LITERAL), ("other", _PAR_OTHER),
                          ("paragraph", _PARAGRAPH)):
        events += [(m.start(), kind, m) for m in pattern.finditer(body)]
    events.sort(key=lambda e: e[0])
    placeholders = {m.start("move") for m in _NOT_USED.finditer(body)}
    linkage = {e.group("name").upper() for s in _LINKAGE.finditer(body) for e in _ENTRY_NAME.finditer(s.group("entries"))}
    written: set[str] = set()      # a unit one of whose PAR-NAME moves is not a NOT USED line
    prog = Program(name)
    feature, reference = "", None
    #: the unit named in the init paragraph now being read: a CCVS init paragraph moves PAR-NAME, ANSI-REFERENCE and
    #: FEATURE in either order, so a unit's own move of each may come before or after its PAR-NAME move.
    #: A slot a move since the last boundary (a paragraph header or the previous unit's PAR-NAME move) already filled is
    #: that unit's own; for a slot none filled, the FIRST move after the PAR-NAME move and before the next paragraph
    #: header is; every later move is the NEXT unit's (a second print line, a failure branch's FEATURE) and never
    #: replaces a bound one (kb/Work PB6110)
    pending: str | None = None
    moved = {"feature": False, "reference": False}       # a move of the slot since the last boundary
    awaits = {"feature": False, "reference": False}      # the pending unit's slot still awaits its own move
    for offset, kind, m in events:
        if kind == "paragraph":
            pending = None
            moved = dict.fromkeys(moved, False)
        elif kind in ("feature", "reference"):
            text = m.group("text").strip()
            if kind == "feature":
                feature = text
            else:
                reference = text or None
            if pending and awaits[kind]:
                awaits[kind] = False
                at, f, r = prog.units[pending]
                prog.units[pending] = (at, feature, r) if kind == "feature" else (at, f, reference)
            else:
                moved[kind] = True
        elif kind == "unit":
            unit = m.group("name").strip()
            if offset not in placeholders:
                written.add(unit)
            if unit in prog.units:
                prog.units[unit][0].append(line_at(offset))
            else:
                prog.units[unit] = ([line_at(offset)], feature, reference)
                pending = unit
                awaits = {k: not v for k, v in moved.items()}
            moved = dict.fromkeys(moved, False)
        elif kind == "other" and m.group("src").upper() not in _RESETS:
            site = (line_at(offset), re.sub(r"\s+", " ", m.group(0)))
            relay = re.split(r"[\s(]", m.group("src"), maxsplit=1)[0].upper() in linkage
            (prog.relayed if relay else prog.unenumerated).append(site)
    prog.reserved = set(prog.units) - written
    prog.reports = bool(_REPORTS.search(body))
    if prog.reports and not _NAME_FIELD_ENTRY.search(body):
        # no test-name field: each test is a paragraph whose report line DISPLAYs its feature (NC110M)
        for m in _TEST_PARAGRAPH.finditer(body):
            shown = _DISPLAY_LITERAL.search(body, m.end())
            following = _PARAGRAPH.search(body, m.end())
            own = shown and (following is None or shown.start() < following.start())
            prog.units.setdefault(m.group("name").upper(), ([line_at(m.start())], shown.group("text")[:12].strip() if own else "", None))
    statement: list[str] = []
    for ln in lines:
        if not ln.comment:
            if ln.area.strip():
                statement.append(ln.area.strip())
            continue
        f = _SENTENCE_FLAG.search(ln.area)
        if f:
            prog.flags.append((ln.number, f.group("kind").upper(), flagged_statement(statement)))
            statement = []
    return prog


def flagged_statement(code: list[str]) -> str:
    """The statement a flag comment follows: the last two sentences of the code since the previous flag."""
    sentences = [s.strip() for s in " ".join(code).split(".") if s.strip()]
    return " ".join(sentences[-2:]).upper()


# ── the ANSI-REFERENCE ───────────────────────────────────────────────────────────────────────────────────────────────

_REF_TOKEN = re.compile(r"""
    (?P<page>(?P<rom>[IVX1]+|[A-C])-(?P<pg>\d+)(?:/\d+)?)
  | (?P<sec>\d+(?:\.\d+)+)
  | (?P<rule>(?P<kind>[GS]R)\s*(?P<numbers>\d+[A-Z]?(?:\s*[-,&]\s*\d+[A-Z]?(?![\d.]))*))
  | (?P<par>\((?P<parnumbers>\d+(?:\s*[,&]\s*\d+)*)\))
  | (?P<alt>[/+](?P<altn>\d+))
    """, re.X)
#: a rule list's separators (`GR1,2`, `GR 5 & 5B`, `(3,4)`) and one range (`GR1-5`)
_RULE_SEPARATOR = re.compile(r"\s*[,&]\s*")
_RULE_RANGE = re.compile(r"(\d+)[A-Z]?(?:\s*-\s*(\d+))?")


def rule_numbers(text: str) -> list[int]:
    """The rule numbers of a list: `1,2`, `9, 10`, `5 & 5B` (a lettered sub-rule is its rule), `1-5` a range."""
    out: list[int] = []
    for part in _RULE_SEPARATOR.split(text.strip()):
        m = _RULE_RANGE.fullmatch(part.strip())
        if m:
            out += [n for n in range(int(m.group(1)), int(m.group(2) or m.group(1)) + 1) if n not in out]
    return out


@dataclass
class Cite:
    roman: str
    page: int | None = None
    section: str | None = None
    #: rule numbers the reference names (GR1, SR5&6, (5))
    rules: list[int] = field(default_factory=list)
    #: the kind the reference names its rules by (`GR`, `SR`), else None and the section's last component decides
    kind: str | None = None

    @property
    def locator(self) -> str | None:
        return f"{self.roman}.{self.section}" if self.section else None


def parse_reference(text: str) -> list[Cite]:
    """The page and section tokens of a NIST reference, in order. NIST's typing is repaired where a digit stands for a
    letter of a Roman numeral (`V1-89`, `1V-41`); a token the grammar does not know is skipped, never guessed."""
    cites: list[Cite] = []
    for m in _REF_TOKEN.finditer(text.upper()):
        if m.group("page"):
            cites.append(Cite(m.group("rom").replace("1", "I"), int(m.group("pg"))))
        elif m.group("sec"):
            if cites and cites[-1].section is None:
                cites[-1].section = m.group("sec")
            else:
                cites.append(Cite(cites[-1].roman if cites else "", None, m.group("sec")))
        elif not cites:
            continue
        elif m.group("rule"):
            if cites[-1].kind not in (None, m.group("kind")):
                cites.append(Cite(cites[-1].roman, None, cites[-1].section))
            cites[-1].kind = m.group("kind")
            cites[-1].rules += [n for n in rule_numbers(m.group("numbers")) if n not in cites[-1].rules]
        elif m.group("par"):
            cites[-1].rules += [n for n in rule_numbers(m.group("parnumbers")) if n not in cites[-1].rules]
        elif m.group("alt") and cites[-1].section:
            head, _, _ = cites[-1].section.rpartition(".")
            cites.append(Cite(cites[-1].roman, None, f"{head}.{m.group('altn')}"))
    return [c for c in cites if c.roman]


#: NIST's section numbers that are not the held text's (design section 6.3, kb/Work PB4696): (chapter, section) to the
#: first subsection NIST numbers one short. CCVS85 numbers the Nucleus statements of chapter VI without the ENTER
#: statement, which the held text prints as VI.6.12 (§1985:VI.6.12.1 p1, "The ENTER statement provides a means of
#: allowing the use of more than one language in the same program"), so NIST's 6.12 is the held EVALUATE 6.13, its MOVE
#: 6.18 the held 6.19 and its UNSTRING 6.26 the held 6.27. Measured over every NIST unit citing VI 6.n with n >= 12 (main
#: 31e24061f4): 696 units' words name the held 6.(n+1), and the only four that name the held 6.n are INSPECT units citing
#: 6.17, whose phrase INITIAL begins the held 6.17's INITIALIZE. Below 6.12 a unit's words name the section it cites (194
#: units, none naming 6.(n+1)), and no other chapter shows the shift (the eleven that name the next section, ten of
#: chapter VII and one of VI.5, cite a rule of their own section that their test also exercises: an OPEN test's CLOSE rule).
RENUMBERED: dict[tuple[str, str], int] = {("VI", "6"): 12}


def held(cite: Cite) -> Cite:
    """`cite` in the held text's numbering: a section the renumbering table names is moved one on; any other is itself."""
    if not cite.section:
        return cite
    head, _, rest = cite.section.partition(".")
    number, dot, tail = rest.partition(".")
    first = RENUMBERED.get((cite.roman, head))
    if first is None or not number.isdigit() or int(number) < first:
        return cite
    return Cite(cite.roman, cite.page, f"{head}.{int(number) + 1}{dot}{tail}", list(cite.rules), cite.kind)


# ── the catalog ──────────────────────────────────────────────────────────────────────────────────────────────────────

_C1_ITEM = re.compile(r"C\.1\((\d+)\)")
#: a row of an unnumbered paragraph (`1985-GR-VI.6.4.4-p1`): its ordinal is its place, never a rule's number
_PARAGRAPH_ROW = re.compile(r"-p\d+$")
_STOP = frozenset("THE STATEMENT CLAUSE PARAGRAPH ENTRY MODULE IN OF AND DIVISION SECTION TO FOR INTRODUCTION COMMON "
                  "OPTIONS RULES STATEMENTS LANGUAGE CONCEPTS TEST INIT COMP LEVEL FORMAT".split())
#: the SPELLING of the element each Appendix C.1 flag names, in the order a flagged statement is tried
OBSOLETE_ELEMENTS = (
    (6, re.compile(r"\bMULTIPLE\s+FILE\b")), (4, re.compile(r"\bMEMORY\s+SIZE\b")),
    (7, re.compile(r"\bLABEL\s+RECORDS?\b")), (8, re.compile(r"\bVALUE\s+OF\b")), (9, re.compile(r"\bDATA\s+RECORDS?\b")),
    (10, re.compile(r"\bALTER\b")), (11, re.compile(r"\bDISABLE\b")), (12, re.compile(r"\bENABLE\b")),
    (13, re.compile(r"\bENTER\b")), (16, re.compile(r'\bSTOP\s+"')), (15, re.compile(r"\bREVERSED\b")),
    (14, re.compile(r"\bGO\s+TO\b")), (18, re.compile(r"\bUSE\s+FOR\s+DEBUGGING\b")),
    (17, re.compile(r"\bSEGMENT-LIMIT\b|\bSECTION\s+\d+\b")),
    (3, re.compile(r"\b(?:AUTHOR|INSTALLATION|DATE-WRITTEN|DATE-COMPILED|SECURITY)\b")),
    (5, re.compile(r"\bI-O-CONTROL\b")),
)
#: What Appendix C.1's heading of each item the table above names must say, read back from the transcription by
#: `audit_elements` (the table's item numbers are the catalog's `obsolete: C.1(n)` statuses, which the heading confirms)
C1_HEADINGS = {3: "AUTHOR, INSTALLATION", 4: "MEMORY SIZE", 5: "RERUN", 6: "MULTIPLE FILE TAPE", 7: "LABEL RECORDS",
               8: "VALUE OF", 9: "DATA RECORDS", 10: "ALTER", 11: "DISABLE", 12: "ENABLE", 13: "ENTER", 14: "GO TO",
               15: "REVERSED", 16: "STOP literal", 17: "Segmentation", 18: "Debug"}
SPEC_1985 = REPO / "specs" / "ANSI_COBOL_1985.md"
_C1_ITEM_HEADING = re.compile(r"^\((\d+)\) <u>(.+?)</u>", re.M)


class Catalog:
    """The rows of one edition, indexed the ways a reference reaches them."""

    def __init__(self, rows: Iterable[dict[str, Any]]):
        self.rows = {r["rule-id"]: r for r in rows}
        self.by_locator: dict[str, list[dict[str, Any]]] = {}
        self.by_folio: dict[str, list[dict[str, Any]]] = {}
        self.obsolete: dict[int, list[str]] = {}
        for r in self.rows.values():
            self.by_locator.setdefault(r["locator"], []).append(r)
            self.by_folio.setdefault(r.get("folio") or "", []).append(r)
            for item in _C1_ITEM.findall(r.get("status") or ""):
                self.obsolete.setdefault(int(item), []).append(r["rule-id"])
        self.subjects: dict[str, str] = {}
        for r in self.rows.values():
            self.subjects.setdefault(".".join(r["locator"].split(".")[:3]), r["subject"])

    def under(self, locator: str) -> list[dict[str, Any]]:
        """The rows of a locator together with every row filed beneath it (a clause's lead paragraphs, and the format,
        syntax rules and general rules of its subclauses)."""
        return [r for loc, rs in self.by_locator.items() if loc == locator or loc.startswith(locator + ".") for r in rs]


def words(text: str) -> set[str]:
    return {w for w in re.findall(r"[A-Z]{3,}", text.upper()) if w not in _STOP}


def agrees(unit_words: set[str], subject: str) -> bool:
    """Does a word of the unit begin or continue a word of the subject (SYNC, SYNCHRONIZED)? Four letters at least."""
    return any(len(u) >= 4 and len(s) >= 4 and (u.startswith(s) or s.startswith(u))
               for u in unit_words for s in words(subject))


#: the kind of rule a statement's numbered subsection holds (`6.20.2` its format, `.3` syntax rules, `.4` general rules)
_SUBSECTION_KIND = {"4": "GR", "3": "SR", "2": "FMT"}
_KIND_SUBSECTION = {"GR": "4", "SR": "3"}


def rule_rows(catalog: Catalog, cite: Cite) -> tuple[list[dict[str, Any]], bool]:
    """The rows a section cite names, and whether they are exactly the rules it names (a section alone is not exact)."""
    rows = catalog.under(cite.locator)
    if not cite.rules:
        # a section alone is exact when its one lead row names it; the rows beneath it ride with that row
        return rows, len(catalog.by_locator.get(cite.locator) or rows) == 1
    head, _, last = cite.section.rpartition(".")
    kind = cite.kind or _SUBSECTION_KIND.get(last)
    # a rule number is a number within the cited subsection's own rows; with none of its own it is read beneath it
    scope = catalog.by_locator.get(cite.locator) or rows
    if cite.kind and rows and all(r["kind"] != cite.kind for r in rows):
        # a kinded rule on another kind's subsection (`6.20.2 GR10`) names that statement's rule (design section 6.3)
        scope = catalog.by_locator.get(f"{cite.roman}.{head}.{_KIND_SUBSECTION[cite.kind]}", [])
    picked = [r for r in scope if r.get("ordinal") in cite.rules and kind in (None, r["kind"])
              and not _PARAGRAPH_ROW.search(r["rule-id"])]
    return (picked, True) if picked else (rows, False)


def resolve(catalog: Catalog, reference: str | None, unit_words: set[str]) -> dict[str, Any]:
    """Resolve a reference to {rows, exact, agrees, candidates}: the rows the literal reference names, whether every cite
    named its rules and found them, whether the cited sections' subjects agree with the unit's words, and (with no
    agreement) the one section whose subject names the unit, were there exactly one."""
    cites = [held(c) for c in parse_reference(reference or "")]
    ids: list[str] = []
    exact = bool(cites)
    subjects: list[str] = []
    for cite in cites:
        if cite.section:
            rows, named = rule_rows(catalog, cite)
            exact &= named
        else:
            rows, exact = catalog.by_folio.get(f"{cite.roman}-{cite.page}", []), False
        for r in rows:
            if r["rule-id"] not in ids:
                ids.append(r["rule-id"])
            subjects.append(r["subject"])
    if exact and not ids:
        exact = False
    return {"ids": ids, "exact": exact, "agrees": any(agrees(unit_words, s) for s in subjects), "cites": cites}


def by_name(catalog: Catalog, cites: list[Cite], unit_words: set[str]) -> list[str]:
    """The rows of the one section, in a cited chapter, whose subject names the unit, the cite's rule numbers applied to
    it: a reference whose held section (`held`) the unit's words do not name may still mean the section they do."""
    found: dict[str, str] = {}
    for cite in cites:
        if not cite.section:
            continue
        for locator, subject in catalog.subjects.items():
            if locator.startswith(cite.roman + ".") and agrees(unit_words, subject):
                found[locator] = subject
    if len(found) != 1:
        return []
    locator = next(iter(found))
    out: list[str] = []
    for cite in cites:
        if cite.section and cite.section.count(".") >= 2:
            roman, _, section = locator.partition(".")
            moved = Cite(roman, None, f"{section}.{cite.section.rsplit('.', 1)[-1]}", list(cite.rules), cite.kind)
            out += [r["rule-id"] for r in rule_rows(catalog, moved)[0] if r["rule-id"] not in out]
    return out


# ── one program's file ───────────────────────────────────────────────────────────────────────────────────────────────

def unit_words_of(name: str, feature: str) -> set[str]:
    return words(feature) | words(re.sub(r"[-\d]+", " ", name))


def map_unit(catalog: Catalog, name: str, lines: list[int], feature: str, reference: str | None,
             reserved: bool = False) -> dict[str, Any]:
    unit: dict[str, Any] = {"unit": name, "lines": lines, "feature": feature, "ansi": reference}
    if reserved:
        return unit | {"disposition": "excluded", "reason": "ccvs-scaffolding", "basis": BASIS}
    uw = unit_words_of(name, feature)
    got = resolve(catalog, reference, uw)
    if got["exact"] and got["agrees"]:
        rows = list(got["ids"])
        fmt = _FORMAT_KEYED.search(name)
        if fmt:
            for cite in got["cites"]:
                head = cite.section.rpartition(".")[0] if cite.section else ""
                rows += [r["rule-id"] for r in catalog.by_locator.get(f"{cite.roman}.{head}.2", [])
                         if r["kind"] == "FMT" and r["rule-id"] not in rows]
        rows = [r for r in rows if r not in UNREACHABLE_ROWS]
        if rows:
            if fmt:
                unit["format"] = int(fmt.group("format"))
            unit.update(disposition="rows", rows=rows, basis=BASIS)
            return unit
    candidates = by_name(catalog, got["cites"], uw)
    unit["disposition"] = "open"
    unit["resolution"] = "ambiguous" if got["ids"] or candidates else "unmapped"
    if got["ids"]:
        unit["literal"] = got["ids"]
        unit["literal-agrees"] = got["agrees"]
    if candidates:
        unit["by-name"] = candidates
    unit["basis"] = BASIS
    return unit


def obsolete_element(statement: str) -> int | None:
    return next((item for item, pattern in OBSOLETE_ELEMENTS if pattern.search(statement)), None)


def map_flag(catalog: Catalog, line: int, kind: str, statement: str, fips: bool) -> dict[str, Any]:
    unit: dict[str, Any] = {"unit": f"{kind}@{line}", "lines": [line], "flag": kind, "statement": statement}
    if fips:
        return unit | {"disposition": "excluded", "reason": "fips-pub-21-1", "basis": BASIS}
    item = obsolete_element(statement)
    rows = catalog.obsolete.get(item, []) if item else []
    unit["element"] = f"C.1({item})" if item else None
    if len(rows) == 1:
        return unit | {"disposition": "rows", "rows": rows, "basis": BASIS}
    unit["disposition"] = "open"
    unit["resolution"] = "ambiguous" if rows else "unmapped"
    if rows:
        unit["candidates"] = rows
    unit["basis"] = BASIS
    return unit


def build_program(catalog: Catalog, name: str, text: str, corpus: frozenset[str]) -> dict[str, Any]:
    return program_entry(catalog, parse_program(name, text, corpus))


def program_entry(catalog: Catalog, prog: Program) -> dict[str, Any]:
    """The crosswalk file of one parsed program."""
    name = prog.name
    fips = any(kind == "NON-CONFORMING" for _, kind, _ in prog.flags)
    out: dict[str, Any] = {"program": name, "edition": EDITION}
    units = [map_unit(catalog, n, *rest, reserved=n in prog.reserved) for n, rest in prog.units.items()]
    units += [map_flag(catalog, *f, fips) for f in prog.flags]
    out["units"] = units
    if prog.unenumerated:
        out["unenumerated"] = [{"line": n, "text": t, "reason": "a PAR-NAME move naming no literal: its units are owed"}
                               for n, t in prog.unenumerated]
    return out


def dump(obj: dict[str, Any]) -> str:
    return json.dumps(obj, indent=1, ensure_ascii=False) + "\n"


def write_file(path: Path, obj: dict[str, Any]) -> None:
    """A crosswalk file: UTF-8 with LF line ends on every host, written as bytes so that no text-mode newline translation
    can turn `\n` into CRLF on Windows (kb/Work PB6131)."""
    path.write_bytes(dump(obj).encode("utf-8"))


# ── adjudications survive a rebuild ──────────────────────────────────────────────────────────────────────────────────

#: the program's facts an entry records; a mechanical entry and an adjudicated one alike are held to them
FACTS = ("lines", "feature", "ansi", "flag")


#: the one form of an adjudication's basis (design 6.3): the word, a colon, a space and the reason it was decided on
ADJUDICATED = "adjudicated: "


def adjudicated(entry: dict[str, Any]) -> bool:
    """An entry the tool does not reproduce: its basis is `adjudicated: <reason>`, a decision a rebuild keeps."""
    basis = entry.get("basis")
    return isinstance(basis, str) and basis.startswith(ADJUDICATED) and bool(basis[len(ADJUDICATED):].strip())


#: the facts of a PAR-NAME move naming no literal that an adjudication of the site is decided on
SITE_FACTS = ("line", "text", "reason")


def site_facts(sites: list[dict[str, Any]]) -> list[dict[str, Any]]:
    return [{k: s.get(k) for k in SITE_FACTS} for s in sites]


def open_sites(obj: dict[str, Any]) -> list[dict[str, Any]]:
    """The sites of a program's file no adjudication has dispositioned: each still owes the units of its table."""
    return [s for s in obj.get("unenumerated", []) if "basis" not in s]


def adjudicated_sites(obj: dict[str, Any]) -> list[dict[str, Any]]:
    """The sites a decision has given the rows their table-driven units carry: each is a unit of those rows."""
    return [s for s in obj.get("unenumerated", []) if "basis" in s]


def site_problems(catalog: "Catalog", program: str, site: dict[str, Any]) -> list[str]:
    """What is wrong with an adjudicated site: a basis that is no adjudication, or no row, or a row the catalog lacks."""
    where = f"{program}:{site.get('line')}"
    problems = basis_problems(where, site) if site.get("basis") != BASIS else [f"{where}: a site is adjudicated, never {BASIS!r}"]
    rows = site.get("rows")
    if not isinstance(rows, list) or not rows:
        return problems + [f"{where}: an adjudicated site names no row"]
    return (problems + [f"{where}: row {r} is no row of the 1985 catalog" for r in rows if r not in catalog.rows]
            + unobservable_problems(where, rows))


def unobservable_problems(where: str, rows: list[str]) -> list[str]:
    """A unit never names a row in `UNREACHABLE_ROWS`: its test cannot observe what the row requires."""
    return [f"{where}: row {r} is unobservable by any unit ({UNREACHABLE_ROWS[r]})" for r in rows if r in UNREACHABLE_ROWS]


def basis_problems(where: str, entry: dict[str, Any]) -> list[str]:
    """An entry's basis is exactly `mechanical` or `adjudicated: <reason>`; any other (missing, `Mechanical`, a trailing
    blank, `adjudicated` with no reason) is a broken record, refused loudly by `--build` and `--check` alike (kb/Work
    PB6131 review R1-1), never read as either."""
    if entry.get("basis") == BASIS or adjudicated(entry):
        return []
    return [f"{where}: basis {entry.get('basis')!r} is neither {BASIS!r} nor {ADJUDICATED!r} and a reason"]


def fact_problems(where: str, want: dict[str, Any], have: dict[str, Any]) -> list[str]:
    """Each fact of the program an entry records that the program now contradicts."""
    return [f"{where}: {k} is {have.get(k)!r}, the program says {want.get(k)!r}" for k in FACTS if have.get(k) != want.get(k)]


def merge(fresh: dict[str, Any], stored: dict[str, Any] | None) -> tuple[dict[str, Any], int, list[str]]:
    """The file a rebuild writes: the fresh mechanical map with each adjudicated entry of the stored file, verbatim, in
    place of its unit's mechanical one. Returns (file, adjudicated entries kept, conflicts). A conflict is a kept
    adjudication whose program facts no longer hold, or whose unit the program no longer has (kept after the program's
    units, so the decision is never lost, and `--check` names it), or a stored entry whose basis is neither form
    (`basis_problems`): it is kept too, since it may be a decision written wrong, and never silently replaced. A unit
    kept twice fails loudly: neither entry can be told to be the decision."""
    program = fresh["program"]
    kept: dict[str, dict[str, Any]] = {}
    conflicts: list[str] = []
    for u in (stored or {}).get("units", []):
        if u.get("basis") != BASIS:
            conflicts += [f"{p} (entry kept: correct its basis)" for p in basis_problems(f"{program}:{u.get('unit')}", u)]
            if u.get("unit") in kept:
                raise CrosswalkError(f"{program}: unit {u.get('unit')} is adjudicated twice; resolve it by hand")
            kept[u.get("unit")] = u
    sites = merge_sites(program, fresh.get("unenumerated", []), (stored or {}).get("unenumerated", []), conflicts)
    units = []
    for u in fresh["units"]:
        have = kept.pop(u["unit"], None)
        if have is not None:
            conflicts += [f"{p} (adjudicated entry kept: re-adjudicate it)"
                          for p in fact_problems(f"{program}:{u['unit']}", u, have)]
        units.append(have if have is not None else u)
    for name, have in kept.items():
        conflicts.append(f"{program}:{name}: an adjudicated entry of no unit of the program (kept: re-adjudicate it)")
        units.append(have)
    merged = fresh | {"units": units}
    if sites:
        merged["unenumerated"] = sites
    return merged, sum(1 for u in units if adjudicated(u)) + sum(1 for t in sites if "basis" in t), conflicts


def merge_sites(program: str, fresh: list[dict[str, Any]], stored: list[dict[str, Any]], conflicts: list[str]) -> list[dict[str, Any]]:
    """The fresh sites with each stored adjudicated site, verbatim, in place of its mechanical one (same line and text). A stored
    adjudicated site whose program facts no longer hold, or that the program no longer has, is kept and reported."""
    kept = {(t.get("line"), t.get("text")): t for t in stored if "basis" in t}
    sites = []
    for t in fresh:
        have = kept.pop((t["line"], t["text"]), None)
        if have is not None:
            conflicts += [f"{program}:{t['line']}: {k} is {have.get(k)!r}, the program says {t[k]!r} (adjudicated site kept: re-adjudicate it)"
                          for k in SITE_FACTS if have.get(k) != t[k]]
        sites.append(have if have is not None else t)
    for (line, _), have in kept.items():
        conflicts.append(f"{program}:{line}: an adjudicated site of no PAR-NAME move of the program (kept: re-adjudicate it)")
        sites.append(have)
    return sites


def read_programs(directory: Path = PROGRAMS) -> dict[str, str]:
    return {p.stem: p.read_text(encoding="latin-1") for p in sorted(directory.glob("*.cob"))}


def parse_all(programs: dict[str, str]) -> dict[str, Program]:
    corpus = frozenset(n.upper() for n in programs)
    return {n: parse_program(n, t, corpus) for n, t in programs.items()}


def build_all(catalog: Catalog, programs: dict[str, str]) -> dict[str, dict[str, Any]]:
    return {n: program_entry(catalog, p) for n, p in parse_all(programs).items()}


def unread_problems(parsed: dict[str, Program]) -> list[str]:
    """Each program that reports a test's result but holds no unit, flag, unenumerated site or relayed name: its tests are
    named in a way the enumeration does not read, so the NIST term would count none of them (kb/Work PB7189)."""
    return [f"{n}: reports a test's result but names no test the enumeration reads (a test-name field it does not know)"
            for n, p in sorted(parsed.items())
            if p.reports and not (p.units or p.flags or p.unenumerated or p.relayed)]


def read_file(path: Path) -> dict[str, Any] | None:
    return json.loads(path.read_text(encoding="utf-8")) if path.is_file() else None


def build(catalog: Catalog, programs: dict[str, str], directory: Path) -> tuple[int, int, list[str]]:
    """`--build`: write every program's file, its adjudicated entries kept (`merge`). Every file is merged before any is
    written, so a file `merge` refuses leaves the directory as it was. Returns (files, adjudicated kept, conflicts)."""
    merged = {n: merge(obj, read_file(directory / f"{n}.json")) for n, obj in build_all(catalog, programs).items()}
    directory.mkdir(parents=True, exist_ok=True)
    for name, (obj, _, _) in merged.items():
        write_file(directory / f"{name}.json", obj)
    return len(merged), sum(k for _, k, _ in merged.values()), [c for _, _, cs in merged.values() for c in cs]


# ── the audit and the term ───────────────────────────────────────────────────────────────────────────────────────────

def audit(catalog: Catalog, programs: dict[str, str], directory: Path) -> list[str]:
    """Every problem of the files in `directory` against the programs and the catalog (empty when it is sound)."""
    parsed = parse_all(programs)
    problems: list[str] = unread_problems(parsed)
    fresh = {n: program_entry(catalog, p) for n, p in parsed.items()}
    on_disk = {p.stem for p in directory.glob("*.json")} if directory.is_dir() else set()
    problems += [f"{n}: no crosswalk file" for n in sorted(set(programs) - on_disk)]
    problems += [f"{n}: a crosswalk file of no program" for n in sorted(on_disk - set(programs))]
    for name in sorted(set(programs) & on_disk):
        stored = json.loads((directory / f"{name}.json").read_text(encoding="utf-8"))
        want = {u["unit"]: u for u in fresh[name]["units"]}
        have: dict[str, dict[str, Any]] = {}
        for u in stored.get("units", []):
            if u.get("unit") in have:
                problems.append(f"{name}: unit {u['unit']} is listed twice")
            have[u.get("unit")] = u
        problems += [f"{name}: unit {n} (line {want[n]['lines'][0]}) has no entry" for n in sorted(set(want) - set(have))]
        problems += [f"{name}: entry {n} is no unit of the program" for n in sorted(set(have) - set(want))]
        if site_facts(stored.get("unenumerated", [])) != site_facts(fresh[name].get("unenumerated", [])):
            problems.append(f"{name}: the unenumerated sites disagree with the program")
        problems += [p for site in adjudicated_sites(stored) for p in site_problems(catalog, name, site)]
        lines = source_lines(programs[name])
        for n in sorted(set(want) & set(have)):
            problems += audit_unit(catalog, name, want[n], have[n])
            problems += statement_problems(catalog, f"{name}:{n}", lines, have[n])
        problems += rebuild_problems(fresh[name], stored)
    return problems


def rebuild_problems(fresh: dict[str, Any], stored: dict[str, Any]) -> list[str]:
    """Each adjudicated entry of a stored file that the rebuild (`merge`, the one `--build` writes through) would not
    write back verbatim (kb/Work PB6131). A stale adjudication `merge` keeps and reports is `audit_unit`'s to name."""
    try:
        rebuilt = merge(fresh, stored)[0]
    except CrosswalkError as e:
        return [str(e)]
    problems = [f"{fresh['program']}:{u.get('unit')}: a rebuild would change this adjudicated entry"
                for u in stored.get("units", []) if adjudicated(u) and u not in rebuilt["units"]]
    return problems + [f"{fresh['program']}:{t.get('line')}: a rebuild would change this adjudicated site"
                       for t in adjudicated_sites(stored) if t not in rebuilt.get("unenumerated", [])]


def audit_elements(spec: str) -> list[str]:
    """The element table against Appendix C.1 of the 1985 text: the table and `C1_HEADINGS` name the same items, and each
    item's heading says the element (the heading's own number is the catalog's `obsolete: C.1(n)`)."""
    problems = [f"element table item {n} has no heading words" for n, _ in OBSOLETE_ELEMENTS if n not in C1_HEADINGS]
    problems += [f"heading words of item {n} name no element of the table" for n in C1_HEADINGS if n not in dict(OBSOLETE_ELEMENTS)]
    start = spec.find("OBSOLETE LANGUAGE ELEMENT LIST")
    end = spec.find("\n## 2.", start)
    if start < 0 or end < 0:
        return problems + ["Appendix C.1 (OBSOLETE LANGUAGE ELEMENT LIST) is not in the 1985 transcription"]
    headings: dict[int, str] = {}
    for number, heading in _C1_ITEM_HEADING.findall(spec[start:end]):
        headings.setdefault(int(number), heading)
    for item, words_ in sorted(C1_HEADINGS.items()):
        if words_.lower() not in headings.get(item, "").lower():
            problems.append(f"Appendix C.1 item {item} is {headings.get(item)!r}, not an item naming {words_!r}")
    return problems


def audit_unit(catalog: Catalog, program: str, want: dict[str, Any], have: dict[str, Any]) -> list[str]:
    where = f"{program}:{have['unit']}"
    problems = fact_problems(where, want, have) + basis_problems(where, have)
    disposition = have.get("disposition")
    if disposition not in DISPOSITIONS:
        return problems + [f"{where}: disposition {disposition!r} is none of {', '.join(DISPOSITIONS)}"]
    if have.get("basis") == BASIS and have != want:
        problems.append(f"{where}: a mechanical entry differs from what the tool now maps (rerun --build)")
    if want.get("disposition") == "excluded" and want.get("reason") == "ccvs-scaffolding" and disposition != "excluded":
        problems.append(f"{where}: the program writes this test number NOT USED, so it is excluded (ccvs-scaffolding), "
                        f"never {disposition!r}")
    if disposition == "excluded" and have.get("reason") not in EXCLUSIONS:
        problems.append(f"{where}: exclusion reason {have.get('reason')!r} is unknown")
    if disposition == "open" and have.get("resolution") not in RESOLUTIONS:
        problems.append(f"{where}: an open unit names no resolution")
    named = have.get("rows", []) if disposition == "rows" else have.get("literal", []) + have.get("by-name", []) + have.get("candidates", [])
    if disposition == "rows" and not named:
        problems.append(f"{where}: a rows unit names no row")
    problems += [f"{where}: row {r} is no row of the 1985 catalog" for r in named if r not in catalog.rows]
    if disposition == "rows":
        problems += unobservable_problems(where, named)
    return problems


#: a file I-O statement that takes a conditional phrase, at the start of a line as CCVS writes it
_IO_STATEMENT = re.compile(r"^\s*(?P<verb>READ|WRITE|REWRITE|DELETE|START|RETURN)\s+(?P<operand>[A-Z0-9][A-Z0-9-]*)", re.I)
_CONDITIONAL_PHRASE = re.compile(r"\b(?:INVALID|AT\s+END|END-OF-PAGE|EOP)\b", re.I)


def enclosing_statement(lines: list[SourceLine], line: int) -> tuple[str, str, int] | None:
    """The verb, operand and line of the file I-O statement in whose conditional phrase line `line` sits (a CCVS failure
    branch, `REWRITE R INVALID KEY MOVE "X" TO PAR-NAME ...`), else None. The walk back stops at the sentence's start: a
    line ending in a period or a paragraph header."""
    seen_phrase = False
    for ln in reversed(lines[:line - 1]):
        if ln.comment:
            continue
        text = ln.area.strip()
        if text.endswith(".") or _PARAGRAPH.fullmatch(text):
            return None
        seen_phrase = seen_phrase or bool(_CONDITIONAL_PHRASE.search(text))
        m = _IO_STATEMENT.match(text)
        if m:
            return (m.group("verb").upper(), m.group("operand").upper(), ln.number) if seen_phrase else None
    return None


def statement_problems(catalog: Catalog, where: str, lines: list[SourceLine], entry: dict[str, Any]) -> list[str]:
    """A `rows` unit whose PAR-NAME move sits in the conditional phrase of a file I-O statement exists for that statement,
    so its rows hold one of the statement's own (a row whose subject names the verb) (kb/Work PB4696 review R1-1: a region
    built from the paragraphs after the statement left IX106A's REWRITE-TEST-GF-01 with no REWRITE row)."""
    if entry.get("disposition") != "rows":
        return []
    subjects = {catalog.rows[r]["subject"].upper() for r in entry.get("rows", []) if r in catalog.rows}
    problems = []
    for line in entry.get("lines", []):
        found = enclosing_statement(lines, line)
        if found and not any(re.search(rf"\b{found[0]}\b", s) for s in subjects):
            problems.append(f"{where}: line {line} is in the conditional phrase of {found[0]} {found[1]} (line {found[2]}), "
                            f"and no row names the {found[0]} statement")
    return problems


def load_crosswalk(directory: Path, programs: dict[str, str]) -> dict[str, dict[str, Any]]:
    missing = sorted(set(programs) - {p.stem for p in directory.glob("*.json")}) if directory.is_dir() else sorted(programs)
    if missing:
        raise CrosswalkError(f"{len(missing)} program(s) have no crosswalk file (run crosswalk.py --build): {', '.join(missing[:5])}")
    return {n: json.loads((directory / f"{n}.json").read_text(encoding="utf-8")) for n in sorted(programs)}


def owed(crosswalk: dict[str, dict[str, Any]], witness: dict[str, str]) -> dict[str, int]:
    """The units still owed, by kind: open units, unenumerated sites, and rows units with an observable row no met witness
    holds (`unsubsumed`: an authoring obligation); and, apart, the `awaiting` units, whose every unmet row is
    documented non-support: no test can be authored for them, so they are never in the term (`unmet`), and never subsumed."""
    c = {"open": 0, "unenumerated": 0, "unsubsumed": 0, "awaiting": 0}
    for obj in crosswalk.values():
        c["unenumerated"] += len(open_sites(obj))
        c["open"] += sum(1 for u in obj["units"] if u["disposition"] == "open")
        by_rows = [(f"{obj['program']}:{u['unit']}", u["rows"]) for u in obj["units"] if u["disposition"] == "rows"]
        by_rows += [(f"{obj['program']}:{t['line']}", t["rows"]) for t in adjudicated_sites(obj)]
        for where, rows in by_rows:
            unknown = [r for r in rows if r not in witness]
            if unknown:
                raise CrosswalkError(f"{where} names rows the 1985 catalog lacks: {', '.join(unknown)}")
            unmet_rows = [witness[r] for r in rows if witness[r] not in MET]
            if any(w != NON_SUPPORT for w in unmet_rows):
                c["unsubsumed"] += 1
            elif unmet_rows:
                c["awaiting"] += 1
    return c


def authoring_owed(c: dict[str, int]) -> int:
    """The NIST term of the status line: the units that need an authored witness (every kind of `owed` but `awaiting`)."""
    return sum(n for kind, n in c.items() if kind != "awaiting")


def applies(edition: str) -> bool:
    """Is NIST a term of `edition`'s suite? CCVS85 tests the 1985 standard (kb/Work PB6049): the crosswalk maps it to that
    edition's rows alone, so the status line of any other edition prints the term as not applicable."""
    return str(edition) == EDITION


def unmet(edition: str) -> int:
    """The NIST term of the status line: the units neither dispositioned nor subsumed, those awaiting an implementation apart."""
    if str(edition) != EDITION:
        raise CrosswalkError(f"the crosswalk maps NIST CCVS85 and no edition but {EDITION} (asked for {edition})")
    import obligations
    facts, _, _ = obligations.facts_of_repository(EDITION)
    return authoring_owed(owed(load_crosswalk(CROSSWALK, read_programs()), {f.rule_id: f.witness for f in facts}))


def awaiting(edition: str) -> int:
    """The `awaiting` term of the status line: the units that wait for an implementation of a documented non-support row no landed decision closes."""
    if str(edition) != EDITION:
        raise CrosswalkError(f"the crosswalk maps NIST CCVS85 and no edition but {EDITION} (asked for {edition})")
    import obligations
    facts, _, _ = obligations.facts_of_repository(EDITION)
    return owed(load_crosswalk(CROSSWALK, read_programs()), {f.rule_id: f.witness for f in facts})["awaiting"]


def summary(crosswalk: dict[str, dict[str, Any]]) -> dict[str, int]:
    c = dict.fromkeys(("programs", "units", "rows", "ambiguous", "unmapped", "excluded", "unenumerated"), 0)
    c["programs"] = len(crosswalk)
    for obj in crosswalk.values():
        c["unenumerated"] += len(open_sites(obj))
        c["units"] += len(adjudicated_sites(obj))
        c["rows"] += len(adjudicated_sites(obj))
        for u in obj["units"]:
            c["units"] += 1
            if u["disposition"] == "open":
                c[u["resolution"]] += 1
            else:
                c[u["disposition"]] += 1
    return c


def verdict_line(c: dict[str, int], owed_units: int, awaiting: int) -> str:
    return (f"{VERDICT}{owed_units} of {c['units'] - c['excluded'] + c['unenumerated']} ISO-language units owed ({c['units']} units in "
            f"{c['programs']} programs: mapped {c['rows']}, ambiguous {c['ambiguous']}, unmapped {c['unmapped']}, "
            f"excluded {c['excluded']}; {c['unenumerated']} unenumerated sites; {awaiting} more awaiting "
            f"an implementation) ===")


def main(argv: list[str]) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    mode = ap.add_mutually_exclusive_group()
    mode.add_argument("--build", action="store_true", help="write tests/nist/crosswalk/<program>.json for every program")
    mode.add_argument("--check", action="store_true", help="the audit: every file against its program and the catalog")
    args = ap.parse_args(argv)
    import inventory_view
    catalog = Catalog(inventory_view.inventory(1985))
    programs = read_programs()
    try:
        if args.build:
            files, kept, conflicts = build(catalog, programs, CROSSWALK)
            for c in conflicts:
                print(f"  {c}")
            print(f"{VERDICT}BUILD {'RED' if conflicts else 'GREEN'}: wrote {files} file(s) to "
                  f"{CROSSWALK.relative_to(REPO).as_posix()}, {kept} adjudicated entr{'y' if kept == 1 else 'ies'} kept "
                  f"verbatim, {len(conflicts)} conflict(s) ===")
            return 1 if conflicts else 0
        if args.check:
            problems = audit_elements(SPEC_1985.read_text(encoding="utf-8")) + audit(catalog, programs, CROSSWALK)
            for p in problems[:50]:
                print(f"  {p}")
            print(f"{VERDICT}{'RED' if problems else 'GREEN'}: {len(problems)} problem(s) over {len(programs)} programs ===")
            return 1 if problems else 0
        import obligations
        facts, _, _ = obligations.facts_of_repository(EDITION)
        crosswalk = load_crosswalk(CROSSWALK, programs)
        c = summary(crosswalk)
        got = owed(crosswalk, {f.rule_id: f.witness for f in facts})
        print(verdict_line(c, authoring_owed(got), got["awaiting"]))
        return 0
    except CrosswalkError as e:
        print(f"{VERDICT}ERROR: {e} ===")
        return 2


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main(sys.argv[1:]))
