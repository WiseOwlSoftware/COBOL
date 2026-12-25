#!/usr/bin/env python3
"""requires.py: the optional and processor-dependent elements a test's program text uses, read from the text at each edition,
and the `requires` header field that names them (DESIGN-conformance-suite.md §3.1 `requires`, §5).

    python conformance-suite/harness/requires.py [--edition 2023] [--apply] [--report FILE]
        run at the repository root

A test names in `requires` each optional or processor-dependent element it needs, and a profile that does not claim one
gets NOT APPLICABLE for the test (run.py). ISO §2023:A.4.1: "An implementation shall accept the syntax and provide the
functionality for an optional element only when support for that language element is claimed by the implementor", and
"Any associated syntax rules, general rules, other rules, exception conditions, and I-O status values are also optional".
A test that uses such an element without naming it would be FAIL, never NOT APPLICABLE, on a conforming compiler that does
not claim it, so `generate.py` refuses it. A test that uses the element only incidentally, where another form would show
the same rule, names it too.

What is optional or processor-dependent differs between the editions, and so does the number of an element in the annexes.
An element has ONE name in every header, its 2023 annex name (`A.4.<n>`, `A.3-<n>`), or, for an element the 2023 annexes do
not name, the id of its construct row, whose `optionalIn` lists the editions (`CONSTRUCTS`). `ANNEX` says, for
each 2023 name, at which editions the element is optional or processor-dependent and which item of that edition's own text
says so. A name applies at those editions only: the RESUME statement (A.4.12) is optional from 2014 and required at 2002, so
a test accepted at 2002 and 2023 that names A.4.12 needs the claim at 2023 and none at 2002 (`applies`).

Each element is found by its syntax, in the text as the generator reads it (`Case.stream`: the COPY statements expanded, the
REPLACE statements applied, literals and pictures as stand-ins, so a word inside a literal is never a use): a reserved word
or a phrase that belongs to the element alone, read in the statement or the division that gives it the element's meaning
(LOCK in a CLOSE statement is the core CLOSE ... WITH LOCK phrase, not record locking; DYNAMIC after ACCESS MODE is the
access mode). An element no syntax shows is not read, and the test's author names it: A.3-5 (BLOCK CONTAINS has no effect
where the environment has none), -7 and -11 (a device, an authority), -24 (the positioning of a DISPLAY), -38 (a device that
shows national characters), -42 (a key sequence that differs from the primary key's), -44 (the indication of an abnormal
termination) and -45 (method resolution under parametric polymorphism, whose syntax is A.4.10). A word the program defines
(`Case.defined`) is a name wherever it stands and no element's word.

WHAT THE IMPLEMENTOR DEFINES AND A TEST ASSUMES has a name of the same kind (`ASSUMED`): `A.1-159`, the logical record structure of a
report file, for a test that reads one back. No edition says how the print lines stand in the file, so a test that opens it under a
second file description entry, or has the harness compare it (`output-file`), assumes a form. The claim of the name is that form,
and a profile makes it from a measurement. The program text shows the reading back (`_reads_back`), so it is found and refused
like an element's syntax. `A.1-84`, the representation the FORMAT clause produces, is found the same way: a test that reads such a file
under an entry with no FORMAT clause sees the medium, of which the rules fix the sign alone (§2023:13.18.24.4 GR8, GR10). `A.1-159-page`, the form feed that ends a page, is the author's to state: many programs skip a form feed, or
end a line at one, and depend on none, and only the expected result shows whether a form feed marks a page.

`A.3-37-line`, the form a line advance has in a printed file, is found the same way: the file has a LINAGE clause or a WRITE statement
with the ADVANCING phrase, and "If the physical file does not support vertical positioning, the ADVANCING and END-OF-PAGE phrases are
ignored" (§2023:14.9.51.4 GR25), so what an advance leaves in a file on a disk is the implementor's. It is a name of its own because a
compiler can promise one form and not the other: GnuCOBOL 4.0 writes a report file as lines and ignores ADVANCING for a record
sequential file. `A.3-37-page` is the page advance of a WRITE statement (ADVANCING PAGE, no LINAGE clause).

`A.3-17-quad` is the usage FLOAT-BINARY-128, one of the three of A.3 item 17. It is a name of its own because the item makes each depend on
the processor, and a compiler can provide FLOAT-BINARY-32 and FLOAT-BINARY-64 without it.

`A.1-129`, the fixed file attributes that OPEN validates, is the author's to state too: a test that reads a file under another code
set than the one it was written with assumes that the code set is not among them (§2023:14.9.27.4 GR10).

A.3-46, the ability to detect a level-3 exception condition, is no phrase's: a test needs it when its expected result does.
`checked` reads the conditions a program enables checking for, and `generate.py` refuses a cleared test that enables any of
them, runs where the element applies, and neither names A.3-46 nor stands in `conditions-not-detected.json` under the reason
its result needs no condition detected (`detection_problems`). This tool prints no such test: the choice is the author's.

A.3-44, the ability to indicate how a run unit ended, is no phrase's either: the test's own `termination` field needs it (`omitted`).

The tool reads every test of `cases/` at each edition it is placed at, or at the one `--edition` names, and prints each test
whose header omits an element its text uses. `--apply` writes the merged list into the header (the `requires:` line
replaced, or inserted before `source-format:`) and changes nothing else. Exit status 0; 1 on an input it cannot read.
"""
from __future__ import annotations

import argparse
import functools
import json
import re
import sys
from pathlib import Path
from typing import Any, Callable, Iterable, Mapping

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.append(str(Path(__file__).resolve().parents[2] / "scripts"))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402
import config  # noqa: E402  (this directory's: the element a declared termination needs)

import cobol_text  # noqa: E402  (this directory's: the reader of source text)

#: 2023 name -> {edition: the item of that edition's own text that makes the element optional or processor-dependent}. An
#: edition a name does not list either requires the element or does not have it. 85: the optional modules (§1985:I.1.5.1) and
#: the Hardware Dependent Language Element List (§1985:p.XVII-94); 2002: the processor-dependent list (§2002:B.3), the
#: communications facility being that edition's one optional element (§2002:A); 2014: the lists §2014:A.3 and §2014:A.4;
#: 2023: §2023:A.3 and §2023:A.4.
ANNEX: dict[str, dict[str, str]] = {
    "A.1-84": {"2002": "B.1 item 64", "2014": "A.1 item 77", "2023": "A.1 item 84"},
    "A.1-129": {"2002": "B.1 item 102", "2014": "A.1 item 118", "2023": "A.1 item 129"},
    "A.1-159": {"85": "p.XVII-92 item 73", "2002": "B.1 item 126", "2014": "A.1 item 140", "2023": "A.1 item 159"},
    "A.1-159-page": {"85": "p.XVII-92 item 73", "2002": "B.1 item 126", "2014": "A.1 item 140", "2023": "A.1 item 159"},
    "A.3-1": {"2014": "A.3 item 1", "2023": "A.3 item 1"},
    "A.3-2": {"2014": "A.3 item 2", "2023": "A.3 item 2"},
    "A.3-3": {"2014": "A.3 item 3", "2023": "A.3 item 3"},
    "A.3-4": {"2023": "A.3 item 4"},
    "A.3-5": {"2023": "A.3 item 5"},
    "A.3-6": {"2023": "A.3 item 6"},
    "A.3-7": {"2023": "A.3 item 7"},
    "A.3-8": {"2023": "A.3 item 8"},
    "A.3-9": {"2014": "A.3 item 4", "2023": "A.3 item 9"},
    "A.3-10": {"2014": "A.3 item 5", "2023": "A.3 item 10"},
    "A.3-11": {"2023": "A.3 item 11"},
    "A.3-12": {"2014": "A.3 item 6", "2023": "A.3 item 12"},
    "A.3-13": {"2014": "A.3 item 7", "2023": "A.3 item 13"},
    "A.3-14": {"2014": "A.3 item 8", "2023": "A.3 item 14"},
    "A.3-15": {"85": "p.XVII-94 item 2", "2002": "B.3 item 3", "2014": "A.3 item 9", "2023": "A.3 item 15"},
    "A.3-16": {"2002": "B.3 item 4", "2014": "A.3 item 10", "2023": "A.3 item 16"},
    "A.3-17": {"2014": "A.3 item 11", "2023": "A.3 item 17"},
    "A.3-17-quad": {"2014": "A.3 item 11", "2023": "A.3 item 17"},
    "A.3-18": {"2014": "A.3 item 12", "2023": "A.3 item 18"},
    "A.3-19": {"2014": "A.3 item 13", "2023": "A.3 item 19"},
    "A.3-20": {"2014": "A.3 item 14", "2023": "A.3 item 20"},
    "A.3-21": {"2014": "A.3 item 15", "2023": "A.3 item 21"},
    "A.3-22": {"2002": "B.3 item 5", "2014": "A.3 item 16", "2023": "A.3 item 22"},
    "A.3-23": {"85": "p.XVII-94 item 3", "2002": "B.3 item 6", "2014": "A.3 item 17", "2023": "A.3 item 23"},
    "A.3-24": {"85": "p.XVII-94 item 4", "2002": "B.3 item 7", "2014": "A.3 item 18", "2023": "A.3 item 24"},
    "A.3-25": {"2002": "B.3 item 8", "2014": "A.3 item 19", "2023": "A.3 item 25"},
    "A.3-26": {"85": "p.XVII-94 item 6", "2002": "B.3 item 10", "2014": "A.3 item 20", "2023": "A.3 item 26"},
    "A.3-27": {"85": "p.XVII-94 item 8", "2002": "B.3 item 11", "2014": "A.3 item 21", "2023": "A.3 item 27"},
    "A.3-28": {"85": "p.XVII-94 item 9", "2002": "B.3 item 12", "2014": "A.3 item 22", "2023": "A.3 item 28"},
    "A.3-29": {"85": "p.XVII-94 item 10", "2002": "B.3 item 13", "2014": "A.3 item 23", "2023": "A.3 item 29"},
    "A.3-30": {"85": "p.XVII-94 item 11", "2002": "B.3 item 14", "2014": "A.3 item 24", "2023": "A.3 item 30"},
    "A.3-31": {"85": "p.XVII-94 item 12", "2002": "B.3 item 15", "2014": "A.3 item 25", "2023": "A.3 item 31"},
    "A.3-32": {"85": "p.XVII-94 item 13", "2002": "B.3 item 16", "2014": "A.3 item 26", "2023": "A.3 item 32"},
    "A.3-33": {"85": "p.XVII-94 item 15", "2002": "B.3 item 17", "2014": "A.3 item 27", "2023": "A.3 item 33"},
    "A.3-34": {"85": "p.XVII-95 item 16", "2002": "B.3 item 18", "2014": "A.3 item 28", "2023": "A.3 item 34"},
    "A.3-35": {"85": "p.XVII-95 item 17", "2002": "B.3 item 19", "2014": "A.3 item 29", "2023": "A.3 item 35"},
    "A.3-36": {"85": "p.XVII-95 item 18", "2002": "B.3 item 20", "2014": "A.3 item 30", "2023": "A.3 item 36"},
    "A.3-37": {"85": "p.XVII-95 item 19", "2002": "B.3 item 21", "2014": "A.3 item 31", "2023": "A.3 item 37"},
    "A.3-37-line": {"85": "p.XVII-95 item 19", "2002": "B.3 item 21", "2014": "A.3 item 31", "2023": "A.3 item 37"},
    "A.3-37-page": {"85": "p.XVII-95 item 19", "2002": "B.3 item 21", "2014": "A.3 item 31", "2023": "A.3 item 37"},
    "A.3-38": {"2002": "B.3 item 23", "2014": "A.3 item 32", "2023": "A.3 item 38"},
    "A.3-39": {"2002": "B.3 item 25", "2014": "A.3 item 33", "2023": "A.3 item 39"},
    "A.3-40": {"2002": "B.3 item 26", "2014": "A.3 item 34", "2023": "A.3 item 40"},
    "A.3-41": {"2002": "B.3 item 27", "2014": "A.3 item 35", "2023": "A.3 item 41"},
    "A.3-42": {"2002": "B.3 item 29", "2014": "A.3 item 36", "2023": "A.3 item 42"},
    "A.3-43": {"2002": "B.3 item 30", "2014": "A.3 item 37", "2023": "A.3 item 43"},
    "A.3-44": {"2002": "B.3 item 31", "2014": "A.3 item 38", "2023": "A.3 item 44"},
    "A.3-45": {"2014": "A.3 item 39", "2023": "A.3 item 45"},
    "A.3-46": {"2014": "A.3 item 40", "2023": "A.3 item 46"},
    "A.4.2": {"2002": "B.3 items 1 and 2", "2014": "A.4.1", "2023": "A.4.2"},
    "A.4.3": {"2023": "A.4.3"},
    "A.4.4": {"2014": "A.4.3", "2023": "A.4.4"},
    "A.4.5": {"2014": "A.4.4", "2023": "A.4.5"},
    "A.4.6": {"2014": "A.4.5", "2023": "A.4.6"},
    "A.4.7": {"2002": "B.3 items 24 and 28", "2014": "A.4.6", "2023": "A.4.7"},
    "A.4.8": {"2014": "A.4.7", "2023": "A.4.8"},
    "A.4.9": {"2014": "A.4.8", "2023": "A.4.9"},
    "A.4.10": {"2014": "A.4.9", "2023": "A.4.10"},
    "A.4.11": {"85": "I.1.5.1", "2014": "A.4.10", "2023": "A.4.11"},
    "A.4.12": {"2014": "A.4.11", "2023": "A.4.12"},
    "A.4.13": {"2014": "A.4.12", "2023": "A.4.13"},
    "A.4.14": {"2014": "A.4.13", "2023": "A.4.14"},
}

#: The names whose item is the implementor's to define (§2023:A.1, §2014:A.1, §2002:B.1, §1985:p.XVII-87), or whose element
#: depends on a device that a file on a disk stands for (A.3-37): name -> the form a
#: test that names it assumes, which is what a profile's claim says of the compiler. An item whose values the standard
#: enumerates is no such name: `implementor-defined.json` has an expected output for each (§3.3).
READ_BACK, PAGE_MARK, FORMATTED, CODE_SET = "A.1-159", "A.1-159-page", "A.1-84", "A.1-129"
LINE_ADVANCE, PAGE_ADVANCE = "A.3-37-line", "A.3-37-page"
QUAD = "A.3-17-quad"
ASSUMED: dict[str, str] = {
    QUAD: "the usage FLOAT-BINARY-128 is among the usages of A.3 item 17 that the compiler provides",
    READ_BACK: "a report file is its print lines as text, each line's characters from column 1 and a line end at each line "
               "advance, and a program reads it as a sequential file",
    PAGE_MARK: "a page of a report file ends at a form feed",
    LINE_ADVANCE: "a file with a LINAGE clause, or that a WRITE statement with the ADVANCING phrase writes, is its records as text with "
                  "n line ends for an advance of n lines, the lines of the margins of a logical page included; CLOSE writes one line end "
                  "where the line of the last record is not ended, and nothing for the rest of the page; a line end is LF or CR LF, "
                  "ordinals 11 and 14 of the native alphanumeric coded character set as in ISO/IEC 646 (ASCII); and a program reads "
                  "the file as a sequential file",
    PAGE_ADVANCE: "ADVANCING PAGE of a WRITE statement leaves one form feed in the file, where it has no LINAGE clause: directly before "
                  "the record for AFTER, directly after it for BEFORE; nothing else writes one, CLOSE included; it is FF, ordinal 13 of "
                  "the native alphanumeric coded character set as in ISO/IEC 646",
    FORMATTED: "a signed numeric item the FORMAT clause selects is characters on the medium, its sign and then its digits, and a "
               "program reads them under a file description entry with no FORMAT clause",
    CODE_SET: "OPEN does not validate the code set of a file, so a file written under a CODE-SET clause is read under an entry without one",
}

#: An element the 2023 annexes do not name: its construct row (whose `optionalIn` lists the editions) -> the phrases that
#: use it, as stream words.
CONSTRUCTS: dict[str, tuple[str, ...]] = {
    "communication-facility-removed-2014": (
        r"COMMUNICATION SECTION", r"MESSAGE COUNT", r"(?:ENABLE|DISABLE) (?:INPUT|OUTPUT|I-O)", r"SEND", r"RECEIVE", r"PURGE"),
    "padding-character-removed-2014": (r"PADDING",),
    "arithmetic-standard-2002": (r"ARITHMETIC (?:IS )?STANDARD",),
    "multiple-file-tape-removed-2002": (r"MULTIPLE FILE",),
    "open-reversed-removed-2002": (r"REVERSED",),
    "use-for-debugging-removed-2002": (
        r"USE (?:FOR )?DEBUGGING", r"DEBUG-(?:ITEM|LINE|NAME|CONTENTS|SUB-[123])"),
    "segment-numbers-removed-2002": (r"SECTION <#:\d+>",),
    "segment-limit-removed-2002": (r"SEGMENT-LIMIT",),
    "intrinsic-function-module": (r"FUNCTION",),
}
#: The items of the 2002 and 2014 lists that are no element of 2023: {edition: {item: the construct row of `CONSTRUCTS`}}. The
#: BEFORE and AFTER ADVANCING phrases of SEND (§2002:B.3 item 22, §1985:p.XVII-95 item 20) stand under the communication
#: facility's row: the phrase is part of that facility's one statement, so no test uses it without the facility.
OLDER_ONLY: dict[str, dict[str, str]] = {
    "2002": {"B.3-9": "padding-character-removed-2014", "B.3-22": "communication-facility-removed-2014"},
    "2014": {"A.4.2": "arithmetic-standard-2002"},
}
_CONSTRUCTS = [(name, re.compile(r"(?<![^ ])(?:" + "|".join(ps) + r")(?![^ ])")) for name, ps in CONSTRUCTS.items()]


def applies(name: str, edition: str, optional: Mapping[str, Iterable[str]]) -> bool:
    """Is the element `name` optional, processor-dependent or (`ASSUMED`) the implementor's to define at `edition`? `optional` is the construct rows' `optionalIn`
    (`generate.optional_constructs`)."""
    return edition in ANNEX[name] if name in ANNEX else edition in optional.get(name, ())


def older_names(edition: str) -> dict[str, str]:
    """Each element of the 2002 or 2014 text's own lists, by its item there (`B.3-9`, `A.3-6`, `A.4.10`), and its one name."""
    out = dict(OLDER_ONLY[edition])
    for name, at in ((n, at) for n, at in ANNEX.items() if n not in ASSUMED):
        if where := at.get(edition):
            clause, _, items = where.partition(" item")
            out.update({f"{clause}-{n}": name for n in re.findall(r"[0-9]+", items)} if items else {clause: name})
    return out


#: The statement verbs a phrase is read against (the nearest one before it, or a period, closes the lookback).
VERBS = cobol_text.VERBS

#: A word of an element alone: the element is used wherever the word is (a word, never a literal's text: `Case.stream`).
WORDS: dict[str, str] = {
    # A.4.2 ACCEPT and DISPLAY screen handling (the SPECIAL-NAMES CURSOR and CRT STATUS clauses, A.4.2 item 25)
    "CURSOR": "A.4.2",
    # A.4.3 Commit and Rollback (items 4, 5)
    "COMMIT": "A.4.3", "ROLLBACK": "A.4.3",
    # A.4.7 File sharing and record locking (the UNLOCK statement and the RETRY phrase are record locking, 9.1.16)
    "SHARING": "A.4.7", "UNLOCK": "A.4.7", "RETRY": "A.4.7",
    # A.4.9 Locale support and related functions
    "LOCALE": "A.4.9", "LOCALE-COMPARE": "A.4.9", "LOCALE-DATE": "A.4.9", "LOCALE-TIME": "A.4.9",
    "LOCALE-TIME-FROM-SECONDS": "A.4.9",
    # A.4.11 Report Writer (items 1-25; LINAGE is item 10 at 2023)
    "INITIATE": "A.4.11", "GENERATE": "A.4.11", "TERMINATE": "A.4.11", "LINAGE": "A.4.11", "LINAGE-COUNTER": "A.4.11",
    "PAGE-COUNTER": "A.4.11", "LINE-COUNTER": "A.4.11",
    # A.4.12 RESUME statement
    "RESUME": "A.4.12",
    # A.4.14 VALIDATE (items 3, 6, 9; `_VALIDATION` has the clauses whose words have other uses)
    "VALIDATE": "A.4.14", "VALIDATE-STATUS": "A.4.14", "VAL-STATUS": "A.4.14", "DESTINATION": "A.4.14",
    # A.3 processor-dependent elements
    "STANDARD-BINARY": "A.3-2", "STANDARD-DECIMAL": "A.3-3",
    "SEND": "A.3-4", "RECEIVE": "A.3-4", "MESSAGE-TAG": "A.3-4",
    "FLOAT-BINARY": "A.3-12", "FLOAT-DECIMAL": "A.3-13",
    "BINARY": "A.3-15",
    "BINARY-CHAR": "A.3-16", "BINARY-SHORT": "A.3-16", "BINARY-LONG": "A.3-16", "BINARY-DOUBLE": "A.3-16",
    "FLOAT-BINARY-32": "A.3-17", "FLOAT-BINARY-64": "A.3-17", "FLOAT-BINARY-128": QUAD,
    "FLOAT-DECIMAL-16": "A.3-19", "FLOAT-DECIMAL-34": "A.3-19",
    "FLOAT-SHORT": "A.3-22", "FLOAT-LONG": "A.3-22", "FLOAT-EXTENDED": "A.3-22",
    "PACKED-DECIMAL": "A.3-23",
    "STANDARD-COMPARE": "A.3-25",
    "CODE-SET": "A.3-27",
    "REEL": "A.3-28", "UNIT": "A.3-28", "REMOVAL": "A.3-29",
    "DELETE": "A.3-31", "REWRITE": "A.3-35",
}

#: What follows BINARY in the fill-character of an INITIALIZE clause (§2023:11.9.10, §2023:14.9.3.4), which is no USAGE clause.
_ZERO_WORDS = (["ZERO"], ["ZEROS"], ["ZEROES"])

#: The words of the clauses of a validation entry (§2023:13.16, format 4: A.4.14 items 1, 4, 5, 7, 8) in a data description: the
#: CLASS, INVALID, PRESENT WHEN and VARYING clauses and the content-validation VALUE clause (... IS VALID, IS INVALID).
_VALIDATION = frozenset(("CLASS", "INVALID", "VALID", "PRESENT", "VARYING"))

#: An exception-condition name of an optional module (A.4.n item "EC-... exception conditions"), by its prefix.
EXCEPTIONS: tuple[tuple[str, tuple[str, ...]], ...] = (
    ("EC-SCREEN", ("A.4.2",)),
    ("EC-FLOW-APPLY-COMMIT", ("A.4.3",)), ("EC-FLOW-COMMIT", ("A.4.3",)), ("EC-FLOW-ROLLBACK", ("A.4.3",)),
    ("EC-BOUND-OVERFLOW", ("A.4.4",)), ("EC-BOUND-SET", ("A.4.4",)), ("EC-BOUND-TABLE-LIMIT", ("A.4.4",)),
    ("EC-FLOW-SEARCH", ("A.4.4",)),
    ("EC-I-O-FILE-SHARING", ("A.4.7",)),
    ("EC-LOCALE", ("A.4.9",)), ("EC-ORDER-NOT-SUPPORTED", ("A.4.9", "A.3-25")),
    ("EC-REPORT", ("A.4.11",)), ("EC-FLOW-REPORT", ("A.4.11",)),
    ("EC-VALIDATE", ("A.4.14",)),
    ("EC-MCS", ("A.3-4",)),
)

#: A phrase of an element alone, as stream words (a numeric literal is `<#:v>`).
PHRASES: tuple[tuple[str, tuple[str, ...]], ...] = (
    (r"SCREEN SECTION", ("A.4.2",)), (r"CRT STATUS", ("A.4.2",)),
    (r"APPLY COMMIT", ("A.4.3",)),
    (r"OCCURS DYNAMIC", ("A.4.4",)),
    (r"LOCK MODE", ("A.4.7",)),
    (r"FORMAT (?:BIT|CHARACTER|NUMERIC)", ("A.4.8",)), (r"SELECT WHEN", ("A.4.8",)),
    (r"CHARACTER CLASSIFICATION", ("A.4.9",)),
    (r"REPORT SECTION", ("A.4.11",)),
    (r"(?:REWRITE|WRITE) FILE", ("A.4.13",)),
    (r"INVALID WHEN", ("A.4.14",)),
    (r"DEFAULT ROUNDED", ("A.3-9",)), (r"INTERMEDIATE ROUNDING", ("A.3-10",)), (r"(?<!DEFAULT )ROUNDED MODE", ("A.3-14",)),  # a statement's ROUNDED phrase, not the DEFAULT ROUNDED clause
    (r"ORDER TABLE", ("A.3-25",)),
    (r"DELIMITER (?:IS )?STANDARD-1", ("A.3-26",)),
)
#: The words of Report Writer other than those of the LINAGE clause.
_REPORT_WRITER = re.compile(r"(?<![^ ])(?:REPORT SECTION|INITIATE|GENERATE|TERMINATE|PAGE-COUNTER|LINE-COUNTER|SUPPRESS PRINTING|REPORTS? (?:IS|ARE))(?![^ ])")
_PHRASES = [(re.compile(r"(?<![^ ])" + p + r"(?![^ ])"), ids) for p, ids in PHRASES]

#: The ability to detect a level-3 exception condition (§2023:A.3 item 46, §2014:A.3 item 40; no item of §2002:B.3).
DETECTION = "A.3-46"
#: The conditions "raised based on the resulting I-O status value" (§2023:14.6.13.1.1): every implementation sets the I-O
#: status, so they are no matter of detection. §2023:9.1.13 gives each its first digit.
FROM_IO_STATUS = frozenset("EC-I-O-" + n for n in (
    "AT-END", "FILE-SHARING", "IMP", "INVALID-KEY", "LOGIC-ERROR", "PERMANENT-ERROR", "RECORD-CONTENT", "RECORD-OPERATION", "WARNING"))
#: The EC-I-O conditions no I-O status gives. They exist only for a file with a LINAGE clause.
OF_LINAGE = frozenset(("EC-I-O-EOP", "EC-I-O-EOP-OVERFLOW", "EC-I-O-LINAGE"))
_ENABLED = re.compile(r"(?<![^ ])<D:TURN> ([^<]*?)CHECKING(?: (OFF)(?![^ ]))?(?![^ ])")
_WHEN = re.compile(r"(?<![^ ])WHEN ((?:EC-[A-Z0-9-]+ )+)")
_DEFINED = re.compile(r"(?<![^ ])<D:DEFINE> ([^ <]+)")
_RAISED = re.compile(r"(?<![^ ])(?:RAISE|RAISING) EXCEPTION (EC-[A-Z0-9-]+)")


def _words(stream: str) -> list[str]:
    return stream.split(" ") if stream else []


@functools.cache
def _exception_elements(word: str) -> frozenset[str]:
    """The elements of `EXCEPTIONS` the word names: an exception-name, or the text of a directive that holds one."""
    return frozenset(name for prefix, ids in EXCEPTIONS
                     if word == prefix or word.startswith(prefix + "-") or (word.startswith("<D:") and prefix in word) for name in ids)


def _statement(words: list[str], i: int) -> list[str]:
    """The words of the statement whose verb is at `i`, up to the next verb or period."""
    out = []
    for w in words[i + 1:]:
        if w == "." or w in VERBS:
            break
        out.append(w)
    return out


def _division(words: list[str], name: str) -> tuple[int, int]:
    """The word span of the first `<name> DIVISION` header to the next division header (or the end)."""
    start = next((i for i in range(len(words) - 1) if words[i] == name and words[i + 1] == "DIVISION"), None)
    if start is None:
        return 0, 0
    end = next((i for i in range(start + 2, len(words) - 1) if words[i + 1] == "DIVISION"
                and words[i] in ("IDENTIFICATION", "ID", "ENVIRONMENT", "DATA", "PROCEDURE")), len(words))
    return start, end


def _places(words: list[str]) -> list[tuple[str, str]]:
    """For each word, the division it stands in and, in a data division, the section (each '' before the first header)."""
    out: list[tuple[str, str]] = []
    division = section = ""
    for w, after in zip(words, [*words[1:], ""]):
        if after == "DIVISION":
            division, section = {"ID": "IDENTIFICATION"}.get(w, w), ""
        elif w == "END" and after in ("PROGRAM", "CLASS", "FACTORY", "OBJECT", "METHOD", "INTERFACE", "FUNCTION"):
            division = section = ""                               # an end marker
        elif after == "SECTION" and division == "DATA":
            section = w
        out.append((division, section))
    return out


def _entry_after(words: list[str], i: int) -> list[str]:
    """The words after `i` up to the period that ends its entry."""
    out = []
    for w in words[i + 1:]:
        if w == ".":
            break
        out.append(w)
    return out


def _fraction_digits(literal: str) -> int:
    m = re.fullmatch(r"<#:[+-]?\d*[.,](\d+)>", literal)
    return len(m.group(1)) if m else 0


#: How a runner compares an accepted test's output with its `.out` (DESIGN-conformance-suite.md §3.3, kb/Work PB9019): the whole text,
#: or its lines among the controls of a terminal.
EXACT, RESULT_LINES = "exact", "result-lines"
#: A screen description entry's name: the user-defined word after its level-number.
_SCREEN_NAME = re.compile(r"(?<![^ ])<#:0*(?:[1-9]|[1-4]\d)> ([A-Z0-9][^ ]*)(?= )")


def comparison(stream: str) -> str:
    """The comparison of a test whose program text, without the statements no run can execute (`cobol_source.executed`), is
    `stream`: RESULT_LINES where the program holds the screen format of the
    ACCEPT or DISPLAY statement (its operand is a name of the SCREEN SECTION), since the standard display device a result line
    goes to (§2002:14.8.10.3 GR7) may then be the terminal the screen is drawn on; EXACT for every other test."""
    names: set[str] = set()
    for section in re.findall(r"(?<![^ ])SCREEN SECTION \.(.*?)(?= (?:PROCEDURE DIVISION|END PROGRAM|IDENTIFICATION DIVISION)(?![^ ])|$)", stream):
        names.update(_SCREEN_NAME.findall(section + " "))
    words = _words(stream)
    return RESULT_LINES if any(w in ("ACCEPT", "DISPLAY") and n in names for w, n in zip(words, words[1:])) else EXACT


def needs(stream: str, edition: str, optional: Mapping[str, Iterable[str]], defined: frozenset[str] = frozenset(),
          compared: str | None = None, used: Iterable[str] | None = None) -> list[str]:
    """The names of the elements the program text `stream` (a test's `Case.stream`) uses that are optional or
    processor-dependent at `edition`, or whose form it assumes, in annex order. `defined` is the user-defined words the program
    defines, `compared` the file the harness compares after the run (`output-file`), `used` what `uses` says of the text where it is known
    (a kept reading holds it)."""
    found = set(uses(stream, defined) if used is None else used)
    words = _words(stream)
    for name, entries in _assumed_forms(words).items():
        if _reads_back(words, entries, compared):
            found.add(name)
    if edition == "85" and not _REPORT_WRITER.search(" " + stream + " "):
        found.discard("A.4.11")   # LINAGE is the Sequential I-O module's at 85 (§1985:VII.3.7), Report Writer's from 2014 (§2014:A.4.10)
    return sorted((n for n in found if applies(n, edition, optional)), key=annex_order)


def uses(stream: str, defined: frozenset[str] = frozenset()) -> frozenset[str]:
    """Every element of `ANNEX` and `CONSTRUCTS` the program text uses, at any edition, `DETECTION` apart (`checked`)."""
    words = _words(stream)
    found: set[str] = set()
    padded = " " + stream + " "
    for rx, ids in _PHRASES:
        if rx.search(padded):
            found.update(ids)
    found.update(name for name, rx in _CONSTRUCTS if rx.search(padded))
    env = _division(words, "ENVIRONMENT")
    places = _places(words)
    defined = defined | set(_DEFINED.findall(padded))             # a compilation variable is a name too
    of_sentence: str | None = None                                # the last statement verb of the sentence so far
    for i, w in enumerate(words):
        verb = of_sentence
        if w == ".":
            of_sentence = None
        elif w in VERBS:
            of_sentence = w
        if w.startswith("<"):
            continue
        if not w.isascii():
            found.add("A.4.6")                                    # an extended letter in a word (8.1.3)
        if w in defined:
            continue
        if w in WORDS and not (w == "BINARY" and words[i + 1:i + 2] in _ZERO_WORDS):
            found.add(WORDS[w])
        found |= _exception_elements(w)
        division, section = places[i]
        if w == "STANDARD-COMPARE":
            found.add("A.4.9")                                    # A.4.9 item 11, besides A.3 item 25
        if w == "LOCK" and verb not in ("CLOSE",):                # CLOSE ... WITH LOCK is the core CLOSE phrase
            found.add("A.4.7")
        if w == "SUPPRESS" and i + 1 < len(words) and words[i + 1] == "PRINTING":
            found.add("A.4.11")                                   # the SUPPRESS statement (14.9.45), not SUPPRESS WHEN of a key
        if w == "DYNAMIC" and (i == 0 or words[i - 1] not in ("OCCURS", "MODE", "ACCESS", "IS")):
            found.add("A.4.5")                                    # DYNAMIC [LENGTH] (13.18.19); not the access mode
        if w == "DEFAULT" and division == "DATA" and (i + 1 >= len(words) or words[i + 1] != "ROUNDED"):
            found.add("A.4.14")                                   # the DEFAULT clause of a data description (13.18.17)
        if w in _VALIDATION and division == "DATA" and section != "REPORT" and not (
                w == "VARYING" and words[i - 1] in ("RECORD", "IS")):  # RECORD IS VARYING is the core RECORD clause
            found.add("A.4.14")
        if w == "SOURCE" and division == "ENVIRONMENT":
            found.add("A.3-40")                                   # RECORD KEY ... SOURCE (12.4.5.13, 12.4.5.3)
        if w == "REWIND":
            found.add({"CLOSE": "A.3-30", "OPEN": "A.3-33"}.get(verb or "", "A.3-30"))
        if w == "I-O" and verb in ("OPEN", "USE"):
            found.add("A.3-32" if verb == "OPEN" else "A.3-36")
        if w == "EXTEND" and verb == "OPEN":
            found.add("A.3-34")
        if w == "PREVIOUS" and verb == "READ":
            found.add("A.3-39")
        if w == "WRITE" and any(x in ("BEFORE", "AFTER") for x in _statement(words, i)):
            found.add("A.3-37")
        if w == "START":
            stmt = _statement(words, i)
            pairs = list(zip(["START"] + stmt, stmt))                # (the word before, the word)
            if any(b == "<=" or (b in ("LESS", "<") and a != "NOT") or (a == "NOT" and b in ("GREATER", ">"))
                   for a, b in pairs):
                found.add("A.3-39")                               # LESS, NOT GREATER, LESS OR EQUAL; NOT LESS is core
        if w == "CONTINUE" and i + 2 < len(words) and words[i + 1] == "AFTER" and _fraction_digits(words[i + 2]) > 2:
            found.add("A.3-8")
        if w in ("FLOAT-BINARY-32", "FLOAT-BINARY-64", "FLOAT-BINARY-128", "FLOAT-DECIMAL-16", "FLOAT-DECIMAL-34"):
            rest = _entry_after(words, i)
            decimal = w.startswith("FLOAT-DECIMAL")
            if any(x in ("HIGH-ORDER-LEFT", "HIGH-ORDER-RIGHT") for x in rest):
                found.add("A.3-21" if decimal else "A.3-18")
            if decimal and any(x in ("BINARY-ENCODING", "DECIMAL-ENCODING") for x in rest):
                found.add("A.3-20")
        if w in ("CLASS-ID", "INTERFACE-ID"):
            para = _entry_after(words, i + 1) if i + 1 < len(words) and words[i + 1] == "." else _entry_after(words, i)
            if "USING" in para:
                found.add("A.4.10")                               # parametric polymorphism (9.3.5.3)
            if "INHERITS" in para:
                k = para.index("INHERITS") + 1
                names = [x for x in para[k:] if x not in ("FROM",)]
                names = names[:names.index("USING")] if "USING" in names else names
                if len(names) > 1:
                    found.add("A.4.10")                           # multiple inheritance (11.3, 11.6)
        if w in ("REPORT", "REPORTS") and division == "DATA" and _in_fd(words, i):
            found.add("A.4.11")                                   # the FD REPORT clause (13.18.46)
        if w in ("COMMIT", "ROLLBACK") or (w.startswith("EC-FLOW-") and ("COMMIT" in w or "ROLLBACK" in w)):
            found.add("A.3-6")                                    # the commit and rollback facility (A.3 item 6)
    if "A.4.3" in found:
        found.add("A.3-6")
    if _long_float(words):
        found.add("A.3-1")                                        # A.3 item 1: >31 significand or >3 exponent digits
    if _key_collating_by_literals(words, env):
        found.add("A.3-41")                                       # A.3 item 41: a key collating sequence by literals or LOCALE
    if re.search(r"(?<![^ ])RECORD (?:IS )?VARYING (?:IN )?(?:SIZE )?(?:FROM )?<#:0>(?![^ ])", padded) or re.search(
            r"(?<![^ ])RECORD (?:CONTAINS )?<#:0> TO(?![^ ])", padded):
        found.add("A.3-43")                                       # a zero-length record (A.3 item 43)
    return frozenset(found)


def _file_name(word: str) -> str:
    """An operand of an ASSIGN clause as a file name: a literal's text (`<A:n:text>`) or the word, upper case."""
    m = re.fullmatch(r"<A:\d+:(.*)>", word)
    return (m.group(1) if m else word).upper()


def _external_names(words: list[str], select: int) -> set[str]:
    """What the ASSIGN clause of the file control entry at `select` names the physical file by, upper case: its first literal or
    word, or for ASSIGN USING the data item and each literal the program gives it (a VALUE clause, a MOVE statement)."""
    entry = _entry_after(words, select)
    operands = [w for w in entry[entry.index("ASSIGN") + 1:] if w != "TO"] if "ASSIGN" in entry else []
    if "USING" not in operands[:2]:
        return {_file_name(w) for w in operands[:1]}
    item = operands[operands.index("USING") + 1:][:1]
    text = " ".join(words)
    given = [v for w in item for v in re.findall(
        rf"(?<![^ ])(?:MOVE (?=<A:[^ ]+ TO {re.escape(w)}(?![^ ]))|<#:\d+> {re.escape(w)} [^.]*?VALUE (?:IS )?)(<A:[^ ]+)", text)]
    return {_file_name(w) for w in item + given}


def _assumed_forms(words: list[str]) -> dict[str, set[int]]:
    """The name of each form that a test which reads the file assumes (`ASSUMED`) -> where the file description entries stand whose
    files have it: with a REPORT clause; with a FORMAT clause; with a LINAGE clause, or a record of the file in a WRITE statement
    with the ADVANCING phrase; with such a record, the PAGE phrase and no LINAGE clause. A record-name and a file-name belong to the
    nearest entry before the statement."""
    forms: dict[str, set[int]] = {READ_BACK: set(), FORMATTED: set(), LINE_ADVANCE: set(), PAGE_ADVANCE: set()}
    entries: dict[str, int] = {}                                  # file-name -> its nearest file description entry
    records: dict[str, int] = {}                                  # record-name -> the entry it is a record of
    linage: set[int] = set()
    current: int | None = None                                    # the entry whose record description entries follow
    for i, w in enumerate(words[:-2]):
        if w == "FD":
            entries[words[i + 1]] = current = i
            clauses = set(_entry_after(words, i))
            if clauses & {"REPORT", "REPORTS"}:
                forms[READ_BACK].add(i)
            if "FORMAT" in clauses:
                forms[FORMATTED].add(i)
            if "LINAGE" in clauses:
                linage.add(i)
                forms[LINE_ADVANCE].add(i)
        elif w == "SD" or words[i + 1] in ("SECTION", "DIVISION"):
            current = None
        elif current is not None and re.fullmatch(r"<#:0*1>", w):
            records[words[i + 1]] = current
        elif w == "WRITE":
            statement = [*_statement(words, i), "", ""]
            if "BEFORE" in statement or "AFTER" in statement:
                of_file = 1 if statement[0] == "FILE" else 2 if statement[1] in ("OF", "IN") else 0
                entry = entries.get(statement[of_file]) if of_file else records.get(statement[0])
                if entry is not None:
                    forms[LINE_ADVANCE].add(entry)
                    if "PAGE" in statement and entry not in linage:
                        forms[PAGE_ADVANCE].add(entry)
    return forms


def _reads_back(words: list[str], entries: set[int], compared: str | None = None) -> bool:
    """Is a file that a file description entry at one of `entries` describes read as something else: opened INPUT or I-O, or
    named in the USING phrase of a SORT or MERGE statement, under a file-name of the same physical file whose entry is none of
    them, or compared by the harness (`compared`)? An entry goes with the nearest file
    control entry of its file-name before it, so each program of a compilation group is read by its own."""
    if not entries:
        return False
    assigned: dict[str, set[str]] = {}                            # file-name -> its physical file, of the nearest SELECT
    described: set[str] = set()                                   # the physical files of `entries`
    others: dict[str, set[str]] = {}                              # file-name of any other entry -> its physical files
    read: set[str] = set()                                        # the words that name a file read
    for i, w in enumerate(words[:-2]):
        if w == "SELECT":
            assigned[words[i + 2 if words[i + 1] == "OPTIONAL" else i + 1]] = _external_names(words, i)
        elif w == "FD":
            files = assigned.get(words[i + 1], set())
            if i in entries:
                described |= files
            else:
                others.setdefault(words[i + 1], set()).update(files)
        elif w == "OPEN":
            mode = ""
            for x in _statement(words, i):
                mode = x if x in ("INPUT", "OUTPUT", "I-O", "EXTEND") else mode
                if mode in ("INPUT", "I-O"):
                    read.add(x)
        elif w in ("SORT", "MERGE"):
            rest = _statement(words, i)
            read.update(rest[rest.index("USING"):rest.index("GIVING") if "GIVING" in rest else None] if "USING" in rest else ())
    return bool(described & {f for n in read for f in others.get(n, ())}) or (compared is not None and compared.upper() in described)


def checked(stream: str, defined: frozenset[str] = frozenset()) -> set[str]:
    """The exception-names the program text enables checking for, by a TURN directive or a WHEN phrase of an exception-checking
    PERFORM (§2023:14.9.28.4 GR14), that are in the scope of `DETECTION`. Not in it:
      - a name a RAISE statement or a RAISING phrase of the program raises, and EC-OO-EXCEPTION (an exception object no RAISING
        phrase announces is raised "as if EXCEPTION EC-OO-EXCEPTION were specified in the RAISING phrase", §2023:14.6.13.1.5);
      - EC-USER, which "may be raised only by" those statements (§2023:14.6.13.1.1), and the implementor's own conditions
        (EC-IMP and each -IMP name), which no portable test can cause;
      - the conditions an I-O status gives (`FROM_IO_STATUS`): EC-I-O counts only in a program with a LINAGE clause."""
    padded = stream + " "
    names = {w.rstrip(",;") for m in _ENABLED.finditer(padded) if m.group(2) is None for w in m.group(1).split()}
    names |= {w for m in _WHEN.finditer(padded) for w in m.group(1).split()}
    names = {w for w in names if w.startswith("EC-") and w not in defined}
    if "LINAGE" not in _words(stream):
        names -= OF_LINAGE | {"EC-I-O"}
    return {w for w in names - FROM_IO_STATUS - set(_RAISED.findall(padded)) - {"EC-OO-EXCEPTION"}
            if not w.startswith(("EC-USER", "EC-IMP")) and not w.endswith("-IMP")}


def may_need_detection(case: Any) -> bool:
    """Does the test run where `DETECTION` applies and enable checking for a condition in its scope?"""
    return (case.tree == "cases" and case.stream is not None and any(e in ANNEX[DETECTION] for e in case.accept)
            and bool(checked(case.stream, case.defined)))


#: The tests that enable checking and whose expected result needs no condition to be detected: {reason: [test id, ...]}.
NOT_DETECTED = HERE / "conditions-not-detected.json"


def load_not_detected(path: Path = NOT_DETECTED) -> dict[str, str]:
    """`NOT_DETECTED` as test id to reason. ValueError on a test listed twice."""
    out: dict[str, str] = {}
    for reason, ids in json.loads(path.read_text(encoding="utf-8")).items():
        for i in ids:
            if i in out:
                raise ValueError(f"{path.name} lists {i!r} twice")
            out[i] = reason
    return out


def detection_problems(cases: Iterable[Any], listed: Mapping[str, str]) -> list[tuple[Any, str]]:
    """Each cleared test of `cases/` that enables checking for a condition in the scope of `DETECTION`, does not name the
    element and is not `listed` (`load_not_detected`), and each listed test whose entry is wrong. The case is None for a listed
    test that does not exist."""
    out: list[tuple[Any, str]] = []
    seen = set()
    for c in cases:
        seen.add(c.test_id)
        needed, has = may_need_detection(c), DETECTION in c.requires
        if c.test_id in listed:
            if not needed:
                out.append((c, f"{NOT_DETECTED.name} lists this test, which needs no entry: it enables checking for no condition in "
                               f"the scope of {DETECTION}, or runs at no edition where the element applies"))
            elif has:
                out.append((c, f"requires names {DETECTION}, but {NOT_DETECTED.name} says that its result needs no condition detected"))
        elif c.portable and needed and not has:
            out.append((c, f"it enables checking for {', '.join(sorted(checked(c.stream, c.defined)))}: name {DETECTION} in requires "
                           f"(§2023:A.3 item 46, §2014:A.3 item 40) if its expected result needs the condition to be detected, "
                           f"else list the test in {NOT_DETECTED.name} under the reason"))
    return out + [(None, f"{i!r} is listed but is no test") for i in sorted(set(listed) - seen)]


def _expand(picture: str) -> str:
    """A PICTURE character-string with each `c(n)` written out as n of `c`."""
    return re.sub(r"(.)\((\d+)\)", lambda m: m.group(1) * int(m.group(2)), picture)


def _long_float(words: list[str]) -> bool:
    """A floating-point literal or floating-point numeric-edited PICTURE whose significand is longer than 31 digits or whose
    exponent is longer than 3 (A.3 item 1 a-d)."""
    for w in words:
        if not w.startswith(("<#:", "<P:")) or "E" not in w:
            continue
        if m := re.fullmatch(r"<#:[+-]?([0-9.,]+)E[+-]?([0-9]+)>", w):
            if sum(ch.isdigit() for ch in m.group(1)) > 31 or len(m.group(2)) > 3:
                return True
        elif w.startswith("<P:"):
            significand, _, exponent = _expand(w[3:-1]).partition("E")
            if significand.count("9") > 31 or exponent.count("9") > 3:
                return True
    return False


def _key_collating_by_literals(words: list[str], env: tuple[int, int]) -> bool:
    """A file-control COLLATING SEQUENCE clause (12.4.5.7) naming an alphabet the SPECIAL-NAMES paragraph defines with
    literals or with the LOCALE phrase (A.3 item 41)."""
    by_literals: set[str] = set()
    for i in range(env[0], env[1] - 2):
        if words[i] == "ALPHABET":
            j = i + 2
            while j < env[1] and words[j] in ("FOR", "ALPHANUMERIC", "NATIONAL", "IS"):
                j += 1
            if j < env[1] and (words[j].startswith("<A:") or words[j].startswith("<#:") or words[j] in ("<N>", "LOCALE")):
                by_literals.add(words[i + 1])
    if not by_literals:
        return False
    control = next((i for i in range(env[0], env[1]) if words[i] == "FILE-CONTROL"), None)
    if control is None:
        return False
    for i in range(control, env[1] - 1):
        if words[i] == "COLLATING" and words[i + 1] == "SEQUENCE":
            for w in words[i + 2:]:
                if w == "." or w in ("SELECT", "RECORD", "ALTERNATE", "ACCESS", "ORGANIZATION", "FILE", "STATUS",
                                     "LOCK", "SHARING", "RESERVE", "ASSIGN", "COLLATING"):
                    break
                if w in by_literals:
                    return True
    return False


def _in_fd(words: list[str], i: int) -> bool:
    """Is the word at `i` inside a file description entry (FD ... up to its period)?"""
    for j in range(i - 1, -1, -1):
        if words[j] == ".":
            return False
        if words[j] in ("FD",):
            return True
    return False


def annex_order(name: str) -> tuple[int, int, str]:
    """A.1 items, A.3 elements and A.4 modules, each by its number (the annex's order), then the construct rows by name."""
    if m := re.fullmatch(r"A\.([13])-(\d+)(?:-([a-z]+))?", name):
        return (int(m.group(1)), int(m.group(2)), m.group(3) or "")
    if name.startswith("A.4."):
        return (4, int(name.split(".")[2]), "")
    return (5, 0, name)


# ── the header ───────────────────────────────────────────────────────────────────────────────────────────────────────

_REQUIRES = re.compile(r"^(?P<lead>(?:      )?\*> )requires: \[(?P<names>[^\]]*)\][ \t]*(?P<eol>\r?\n)", re.M)
_FORMAT = re.compile(r"^(?P<lead>(?:      )?\*> )source-format:", re.M)


def with_requires(text: str, names: Iterable[str]) -> str:
    """The test text with its header's `requires` holding `names` and what it held, in annex order: the line replaced, or
    inserted before the `source-format:` line, its lead (`      *> ` or `*> `) copied from that line."""
    m = _REQUIRES.search(text)
    held = [n.strip() for n in m.group("names").split(",") if n.strip()] if m else []
    merged = sorted(set(held) | set(names), key=annex_order)
    if m:
        return text[:m.start()] + f"{m.group('lead')}requires: [{', '.join(merged)}]{m.group('eol')}" + text[m.end():]
    f = _FORMAT.search(text)
    if f is None:
        raise ValueError("the header has no source-format line to insert requires before")
    eol = "\r\n" if text[f.start():].split("\n", 1)[0].endswith("\r") else "\n"
    return text[:f.start()] + f"{f.group('lead')}requires: [{', '.join(merged)}]{eol}" + text[f.start():]


# ── the tests ────────────────────────────────────────────────────────────────────────────────────────────────────────

def omitted(case: Any, optional: Mapping[str, Iterable[str]], editions: Iterable[str] | None = None) -> list[str]:
    """The elements the program of the test `case` uses that its header's `requires` does not name, at the editions the test
    is placed at (accepted at or flagged at), or at those of them in `editions`; `DETECTION` is `detection_problems`'s."""
    placed = {*case.accept, *(case.flag.at if case.flag is not None else ())}
    chosen = placed if editions is None else placed & set(editions)
    compared = case.output_file[0] if case.output_file is not None else None
    used = {n for e in chosen for n in needs(case.stream or "", e, optional, case.defined, compared, case.uses)}
    if case.termination is not None:   # the test's expectation, not its program, needs the indication (§3.2)
        used |= {config.TERMINATION_ELEMENT for e in chosen if applies(config.TERMINATION_ELEMENT, e, optional)}
    missing = used - set(case.requires)
    return sorted(missing, key=annex_order)


def omissions(cases: Iterable[Any], optional: Mapping[str, Iterable[str]],
              editions: Iterable[str] | None = None) -> list[tuple[Any, list[str]]]:
    """Each test of `cases/` whose header omits an element its program uses, with the names it omits, in path order. A
    `wiseowl/` test is no other compiler's, so its header claims nothing."""
    found = [(c, omitted(c, optional, editions)) for c in cases if c.tree == "cases"]
    return sorted(((c, m) for c, m in found if m), key=lambda cm: Path(cm[0].path).as_posix())


def _repository() -> tuple[list[Any], dict[str, Any]]:
    import generate as g
    inputs, problems = g.repository_inputs()
    _, reader = g.generate(g.SUITE, inputs, problems, None, echo=False, report=False)
    return reader.cases, dict(inputs.optional)


def main(argv: list[str] | None = None, read: Callable[[], tuple[list[Any], dict[str, Any]]] = _repository,
         suite: Path | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--edition", help="read the tests at this edition only (default: at every edition)")
    ap.add_argument("--apply", action="store_true", help="write the merged requires into each header")
    ap.add_argument("--report", type=Path, metavar="FILE", help="write {test id: [names omitted]} as JSON here")
    args = ap.parse_args(argv)
    suite = suite or Path(".").resolve() / "conformance-suite"
    cases, optional = read()
    found = omissions(cases, optional, [args.edition] if args.edition else None)
    tally: dict[str, int] = {}
    for c, missing in found:
        print(f"{Path(c.path).as_posix()}: requires omits {', '.join(missing)}")
        for n in missing:
            tally[n] = tally.get(n, 0) + 1
        if args.apply:
            path = suite / c.path
            text = path.read_bytes().decode("utf-8")
            path.write_bytes(with_requires(text, missing).encode("utf-8"))
    print(f"{args.edition or 'every edition'}: {len(found)} test(s) omit a required element"
          + (f" ({', '.join(f'{n} {k}' for n, k in sorted(tally.items(), key=lambda kv: annex_order(kv[0])))})" if tally else "")
          + ("; headers written" if args.apply and found else ""))
    if args.report:
        args.report.write_text(json.dumps({c.test_id: m for c, m in found}, indent=1, sort_keys=True),
                               encoding="utf-8", newline="\n")
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
