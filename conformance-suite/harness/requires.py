#!/usr/bin/env python3
"""requires.py — the optional and processor-dependent elements a test's program text uses, read from the text, and the
`requires` header field that names them (DESIGN-conformance-suite.md §3.1 `requires`, §5).

    python conformance-suite/harness/requires.py --edition 2014 [--all] [--apply] [--report FILE]
    python conformance-suite/harness/requires.py --prune-baseline [--apply]
        run at the repository root

A test names in `requires` each optional or processor-dependent element it needs, and a profile that does not claim one
gets NOT APPLICABLE for the test (run.py) at each edition whose text lists the element. ISO §2023:A.4.1: "An implementation
shall accept the syntax and provide the functionality for an optional element only when support for that language element is
claimed by the implementor", and "Any associated syntax rules, general rules, other rules, exception conditions, and I-O
status values are also optional". A test that uses such an element without naming it would be FAIL, never NOT APPLICABLE, on
a conforming compiler that does not claim it. This tool reads each test's program text as the generator reads it
(`Case.stream`: the COPY statements expanded, the REPLACE statements applied, literals and pictures as stand-ins, so a word
inside a literal is never a use) and names the elements the text uses that the header does not.

THE NAMES are annex_elements.py's: `needs` finds the 2023 elements (`A.4.<n>`, `A.3-<n>`), the ones only an older edition
lists (`2014-A.4.2`) and which part of a 2023 module an older edition lists on its own (`2002-B.3-24`), and `named` turns
them into the names the header of a test judged at the given editions holds. Each element is found by its syntax: a reserved
word or a phrase that belongs to the element alone, read in the statement or the division that gives it the element's
meaning (LOCK in a CLOSE statement is the core CLOSE ... WITH LOCK phrase, not record locking; DYNAMIC after ACCESS MODE is
the access mode), and never a word the program defines as its own name. An element no syntax shows (A.3-5, -11, -24, -38,
-42, -44, -45: an I-O status a program receives, a device's behaviour) is not read; the test's author names it.

THE DETECTION OF EXCEPTION CONDITIONS (A.3-46; §2014:A.3 item 40) is "The ability to detect any specific level-3 exception
condition". The text shows only that a test enables checking (`checked`), not that a condition then exists. A test that
enables checking for a condition of the element's scope is therefore taken to need the element, unless
conditions-not-detected.json lists it with the reason why its expected result needs no detection. The 2002 list has no such
item, so a test judged at 2002 alone names nothing. generate.py refuses a cleared test that neither names the element nor is
listed, and a listed test that need not be (`detection_problems`).

A CLEARED TEST NAMES EVERY ELEMENT ITS TEXT USES: generate.py refuses one that does not (`naming_problems`). A flagged test does
too: the syntax rules of an optional element are optional with it, and a compiler that does not support the element does not
accept the test's control. requires-baseline.json holds the tests that do not yet, with the names each omits. An entry that is
not exactly what the test omits is refused, so the list only shrinks; `--prune-baseline` takes out what is named by now, and with `--apply` it first writes the names into
the headers.

By default the tool reads the tests an edition judges that are not yet cleared (`portable: unverified`, clear.py's
candidates), and with `--all` every test of `cases/` it judges, the cleared ones included. It prints each test whose header omits an element its text
uses; `--apply` writes the merged list into the header (the `requires:` line replaced, or inserted before `source-format:`)
and changes nothing else. Exit status 0; 1 on an input it cannot read.
"""
from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path
from typing import Any, Callable, Iterable

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.append(str(Path(__file__).resolve().parents[2] / "scripts"))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402

import annex_elements  # noqa: E402  (this directory's: the elements each edition lists and their names)

#: The statement verbs a phrase is read against (the nearest one before it, or a period, closes the lookback).
VERBS = frozenset("""ACCEPT ADD ALLOCATE CALL CANCEL CLOSE COMMIT COMPUTE CONTINUE DELETE DISABLE DISPLAY DIVIDE ENABLE ENTER
EVALUATE EXIT FREE GENERATE GO GOBACK IF INITIALIZE INITIATE INSPECT INVOKE MERGE MOVE MULTIPLY OPEN PERFORM PURGE RAISE READ
RECEIVE RELEASE RESUME RETURN REWRITE ROLLBACK SEARCH SEND SET SORT START STOP STRING SUBTRACT SUPPRESS TERMINATE UNLOCK
UNSTRING USE VALIDATE WRITE""".split())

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
    "FLOAT-BINARY-32": "A.3-17", "FLOAT-BINARY-64": "A.3-17", "FLOAT-BINARY-128": "A.3-17",
    "FLOAT-DECIMAL-16": "A.3-19", "FLOAT-DECIMAL-34": "A.3-19",
    "FLOAT-SHORT": "A.3-22", "FLOAT-LONG": "A.3-22", "FLOAT-EXTENDED": "A.3-22",
    "PACKED-DECIMAL": "A.3-23",
    "STANDARD-COMPARE": "A.3-25",
    "CODE-SET": "A.3-27",
    "REEL": "A.3-28", "UNIT": "A.3-28", "REMOVAL": "A.3-29",
    "DELETE": "A.3-31", "REWRITE": "A.3-35",
    # an element only an older edition lists: the PADDING CHARACTER clause
    "PADDING": "2002-B.3-9",
}

#: The words of the clauses of a validation entry (§2023:13.16, format 4: A.4.14 items 1, 4, 5, 7, 8) in a data description: the
#: CLASS, INVALID, PRESENT WHEN and VARYING clauses and the content-validation VALUE clause (... IS VALID, IS INVALID).
_VALIDATION = frozenset(("CLASS", "INVALID", "VALID", "PRESENT", "VARYING"))

#: The words that say which item of an older list a use of a 2023 module is: 2002 lists screen handling as the screen section
#: and formats (B.3 item 1) and the attributes a terminal renders (item 2), and file sharing (item 24) apart from record
#: locking (item 28).
PARTS: dict[str, str] = {
    "SHARING": "2002-B.3-24", "UNLOCK": "2002-B.3-28", "RETRY": "2002-B.3-28",
    **{w: "2002-B.3-1" for w in ("CURSOR", "CRT", "SCREEN", "EC-SCREEN")},
    **{w: "2002-B.3-2" for w in ("BACKGROUND-COLOR", "BELL", "BLINK", "FOREGROUND-COLOR", "HIGHLIGHT", "LOWLIGHT",
                                 "REVERSE-VIDEO", "UNDERLINE")},
}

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
    (r"ARITHMETIC (?:IS )?STANDARD", ("2014-A.4.2",)),
)
_PHRASES = [(re.compile(r"(?<![^ ])" + p + r"(?![^ ])"), ids) for p, ids in PHRASES]


#: The ability to detect a level-3 exception condition (§2023:A.3 item 46, §2014:A.3 item 40).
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


def _verb_before(words: list[str], i: int) -> str | None:
    """The statement verb the word at `i` belongs to: the nearest verb before it in the same sentence, or None."""
    for j in range(i - 1, -1, -1):
        if words[j] == ".":
            return None
        if words[j] in VERBS:
            return words[j]
    return None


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


def needs(stream: str, defined: frozenset[str] = frozenset()) -> list[str]:
    """The elements the program text `stream` (`reach.stream`, a test's `Case.stream`) uses, in annex order: each 2023 element,
    each only an older edition lists, and each part of a 2023 module an older edition lists on its own (`PARTS`). `defined`
    is the user-defined words the program defines (`Case.defined`): one is a name wherever it stands, no element's word."""
    words = _words(stream)
    found: set[str] = set()
    padded = " " + stream + " "
    defined = defined | set(_DEFINED.findall(padded))             # a compilation variable is a name too
    for rx, ids in _PHRASES:
        if rx.search(padded):
            found.update(ids)
    env = _division(words, "ENVIRONMENT")
    places = _places(words)
    for i, w in enumerate(words):
        if w.startswith("<"):
            continue
        if any(ord(ch) > 127 for ch in w):
            found.add("A.4.6")                                    # an extended letter in a word (8.1.3)
        if w in defined:
            continue
        if w in WORDS:
            found.add(WORDS[w])
        if w in PARTS:
            found.add(PARTS[w])
        for prefix, ids in EXCEPTIONS:
            if w == prefix or w.startswith(prefix + "-") or (w.startswith("<D:") and prefix in w):
                found.update(ids)
        verb = _verb_before(words, i)
        division, section = places[i]
        if w == "STANDARD-COMPARE":
            found.add("A.4.9")                                    # A.4.9 item 11, besides A.3 item 25
        if w == "LOCK" and verb not in ("CLOSE",):                # CLOSE ... WITH LOCK is the core CLOSE phrase
            found.update(("A.4.7", "2002-B.3-28"))
        if w == "SEND" and any(x in ("BEFORE", "AFTER") for x in _statement(words, i)):
            found.add("2002-B.3-22")                              # SEND ... ADVANCING of the communication facility (§2002:A.2.6)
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
    return sorted(found, key=annex_elements.order)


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


def detection_names(case: Any, elements: annex_elements.Elements) -> list[str]:
    """The names by which `case` would name `DETECTION`: none unless it enables checking for a condition in its scope and runs
    at an edition whose list has the element."""
    runs = [e for e in case.accept if e == annex_elements.NEWEST or (e in elements.older and elements.at(DETECTION, e))]
    if case.tree != "cases" or not runs or case.stream is None or not checked(case.stream, case.defined):
        return []
    return named([DETECTION], judged_at(case), elements)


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


def detection_problems(cases: Iterable[Any], elements: annex_elements.Elements,
                       listed: dict[str, str]) -> list[tuple[Any, str]]:
    """Each cleared test of `cases/` that enables checking for a condition in the scope of `DETECTION`, does not name the
    element and is not `listed` (`load_not_detected`), and each listed test whose entry is wrong. The case is None for a listed
    test that does not exist."""
    out: list[tuple[Any, str]] = []
    seen = set()
    for c in cases:
        seen.add(c.test_id)
        names = detection_names(c, elements)
        has = [n for n in names if n in c.requires]
        if c.test_id in listed:
            if not names:
                out.append((c, f"{NOT_DETECTED.name} lists this test, which needs no entry: it enables checking for no condition in "
                               f"the scope of {DETECTION}, or runs at no edition that lists the element"))
            elif has:
                out.append((c, f"requires names {has[0]}, but {NOT_DETECTED.name} says that its result needs no condition detected"))
        elif c.portable and names and not has:
            out.append((c, f"it enables checking for {', '.join(sorted(checked(c.stream, c.defined)))}: name {names[0]} in requires "
                           f"(§2023:A.3 item 46, §2014:A.3 item 40) if its expected result needs the condition to be detected, "
                           f"else list the test in {NOT_DETECTED.name} under the reason"))
    return out + [(None, f"{i!r} is listed but is no test") for i in sorted(set(listed) - seen)]


def named(found: Iterable[str], judged: Iterable[str], elements: annex_elements.Elements) -> list[str]:
    """The names the header of a test judged at `judged` holds for the elements `found` (`needs`), in order: at 2023 each 2023
    element by its 2023 name; at no 2023 each by the lists of the test's own editions; and at either an element 2023 does not
    list by its own edition's. A part (`PARTS`) says which element of an older list the 2023 module in `found` is."""
    found, judged = set(found), set(judged)
    parts = {n for n in found if annex_elements.edition_of(n) != annex_elements.NEWEST}
    names = {n for n in parts if n in elements.claimable and annex_elements.edition_of(n) in judged}
    for n in found - parts:
        if annex_elements.NEWEST in judged:
            names.add(n)
            continue
        for edition in judged & set(elements.older):
            own = elements.at(n, edition)
            names.update([x for x in own if x in parts] or own)
    return sorted(names, key=annex_elements.order)


def _expand(picture: str) -> str:
    """A PICTURE character-string with each `c(n)` written out as n of `c`."""
    return re.sub(r"(.)\((\d+)\)", lambda m: m.group(1) * int(m.group(2)), picture)


def _long_float(words: list[str]) -> bool:
    """A floating-point literal or floating-point numeric-edited PICTURE whose significand is longer than 31 digits or whose
    exponent is longer than 3 (A.3 item 1 a-d)."""
    for w in words:
        if m := re.fullmatch(r"<#:[+-]?([0-9.,]+)E[+-]?([0-9]+)>", w):
            if sum(ch.isdigit() for ch in m.group(1)) > 31 or len(m.group(2)) > 3:
                return True
        elif w.startswith("<P:") and "E" in w:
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


# ── the header ───────────────────────────────────────────────────────────────────────────────────────────────────────

_REQUIRES = re.compile(r"^(?P<lead>(?:      )?\*> )requires: \[(?P<names>[^\]]*)\][ \t]*(?P<eol>\r?\n)", re.M)
_FORMAT = re.compile(r"^(?P<lead>(?:      )?\*> )source-format:", re.M)


def with_requires(text: str, names: Iterable[str]) -> str:
    """The test text with its header's `requires` holding `names` in order and nothing else: the line replaced, or inserted
    before the `source-format:` line, its lead (`      *> ` or `*> `) copied from that line; with no name, no line."""
    listed = ", ".join(sorted(set(names), key=annex_elements.order))
    m = _REQUIRES.search(text)
    if m:
        return text[:m.start()] + (f"{m.group('lead')}requires: [{listed}]{m.group('eol')}" if listed else "") + text[m.end():]
    if not listed:
        return text
    f = _FORMAT.search(text)
    if f is None:
        raise ValueError("the header has no source-format line to insert requires before")
    eol = "\r\n" if text[f.start():].split("\n", 1)[0].endswith("\r") else "\n"
    return text[:f.start()] + f"{f.group('lead')}requires: [{listed}]{eol}" + text[f.start():]


# ── the tests ────────────────────────────────────────────────────────────────────────────────────────────────────────

def judged_at(case: Any) -> list[str]:
    """The editions whose suites judge a test: those it is accepted or flagged at."""
    return [*case.accept, *(e for e in (case.flag.at if case.flag is not None else ()) if e not in case.accept)]


def omitted(case: Any, elements: annex_elements.Elements) -> list[str]:
    """The names of the elements the program text of a test of `cases/` uses that its `requires` does not hold, `DETECTION`
    apart (`detection_names`)."""
    if case.tree != "cases" or case.stream is None:
        return []
    return [n for n in named(needs(case.stream, case.defined), judged_at(case), elements) if n not in case.requires]


def omissions(cases: Iterable[Any], edition: str, elements: annex_elements.Elements,
              every: bool = False, not_detected: Iterable[str] = ()) -> list[tuple[Any, list[str]]]:
    """Each test of `cases/` judged at `edition` (only the marked ones unless `every`) whose program text uses an element its
    header's `requires` does not name, with the names it omits. A test of `not_detected` does not omit `DETECTION`."""
    out: list[tuple[Any, list[str]]] = []
    for c in cases:
        if edition not in judged_at(c) or (c.portable and not every):
            continue
        detection = [] if c.test_id in not_detected else detection_names(c, elements)
        missing = sorted({*omitted(c, elements), *(n for n in detection if n not in c.requires)}, key=annex_elements.order)
        if missing:
            out.append((c, missing))
    return sorted(out, key=lambda cm: Path(cm[0].path).as_posix())


#: The cleared tests that do not yet name every element their text uses: {test id: [names omitted]}. It only shrinks.
BASELINE = HERE / "requires-baseline.json"


def load_baseline(path: Path = BASELINE) -> dict[str, list[str]]:
    """`BASELINE`, or nothing where there is no such file."""
    return json.loads(path.read_text(encoding="utf-8")) if path.is_file() else {}


def naming_problems(cases: Iterable[Any], elements: annex_elements.Elements,
                    baseline: dict[str, list[str]]) -> list[tuple[Any, str]]:
    """Each cleared test whose text uses an element it does not name, unless `baseline` holds exactly the names it omits, and
    each entry of `baseline` that is not exactly that. The case is None for an entry of no cleared test."""
    out: list[tuple[Any, str]] = []
    seen = set()
    for c in cases:
        if not c.portable:
            continue
        seen.add(c.test_id)
        missing, known = omitted(c, elements), baseline.get(c.test_id, [])
        if new := [n for n in missing if n not in known]:
            out.append((c, f"its program text uses {', '.join(new)}, which requires does not name: an implementation that does "
                           f"not claim the element does not accept the test (requires.py)"))
        if gone := [n for n in known if n not in missing]:
            out.append((c, f"{BASELINE.name} says that requires omits {', '.join(gone)}, which it does not: run "
                           f"requires.py --prune-baseline"))
    return out + [(None, f"{i!r} is listed but is no cleared test: run requires.py --prune-baseline")
                  for i in sorted(set(baseline) - seen)]


def pruned(cases: Iterable[Any], elements: annex_elements.Elements, baseline: dict[str, list[str]]) -> dict[str, list[str]]:
    """`baseline` without what is no longer omitted."""
    left = {c.test_id: [n for n in omitted(c, elements) if n in baseline[c.test_id]]
            for c in cases if c.portable and c.test_id in baseline}
    return {i: names for i, names in sorted(left.items()) if names}


def _repository() -> tuple[list[Any], annex_elements.Elements]:
    import generate as g
    inputs, problems = g.repository_inputs()
    _, reader = g.generate(g.SUITE, inputs, problems, None, echo=False, report=False)
    return reader.cases, inputs.elements


def _write_names(path: Path, names: Iterable[str]) -> None:
    path.write_bytes(with_requires(path.read_bytes().decode("utf-8"), names).encode("utf-8"))


def main(argv: list[str] | None = None, repository: Callable[[], tuple[list[Any], annex_elements.Elements]] = _repository,
         suite: Path | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    what = ap.add_mutually_exclusive_group(required=True)
    what.add_argument("--edition", choices=sorted(annex_elements.LISTS), help="the edition whose tests are read")
    what.add_argument("--prune-baseline", action="store_true", help=f"take out of {BASELINE.name} what the tests name by now")
    ap.add_argument("--all", action="store_true", help="every test the edition judges, cleared or not")
    ap.add_argument("--apply", action="store_true", help="write the merged requires into each header")
    ap.add_argument("--report", type=Path, metavar="FILE", help="write {test id: [names omitted]} as JSON here")
    args = ap.parse_args(argv)
    suite = suite or Path(".").resolve() / "conformance-suite"
    cases, elements = repository()
    if args.prune_baseline:
        path = suite / "harness" / BASELINE.name
        before = load_baseline(path)
        left = pruned(cases, elements, before)
        if args.apply:
            for c in cases:
                if c.test_id in left:
                    _write_names(suite / c.path, [*c.requires, *left[c.test_id]])
            left = {}
        path.write_bytes((json.dumps(left, indent=1) + "\n").encode("utf-8"))
        print(f"{path.name}: {len(left)} test(s), {len(before) - len(left)} taken out")
        return 0
    found = omissions(cases, args.edition, elements, args.all, load_not_detected())
    tally: dict[str, int] = {}
    for c, missing in found:
        print(f"{Path(c.path).as_posix()}: requires omits {', '.join(missing)}")
        for n in missing:
            tally[n] = tally.get(n, 0) + 1
        if args.apply:
            _write_names(suite / c.path, [*c.requires, *missing])
    counts = ", ".join(f"{n} {k}" for n, k in sorted(tally.items(), key=lambda kv: annex_elements.order(kv[0])))
    print(f"{args.edition}: {len(found)} test(s) omit a required element" + (f" ({counts})" if tally else "")
          + ("; headers written" if args.apply and found else ""))
    if args.report:
        args.report.write_text(json.dumps({c.test_id: m for c, m in found}, indent=1, sort_keys=True),
                               encoding="utf-8", newline="\n")
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
