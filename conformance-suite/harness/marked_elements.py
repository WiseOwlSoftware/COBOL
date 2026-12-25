#!/usr/bin/env python3
"""The archaic and obsolete elements a marked line holds, at each edition (DESIGN-conformance-suite.md section 3.2).

A compiler indicates the use of an archaic or obsolete element (§2023:4.2.12, §2023:4.2.13; §1985:I.1.5.2.3), so where a flagged
test marks a line that holds one, a diagnostic there does not say that the violation was seen. The control of such a test marks the
same place, and what the compiler reports there does not count.

`holds` reads the entry or statement the marked line is part of, because a compiler reports an element at the word, at the entry or
at the statement. An element is named as the catalogs name it, `obsolete: F.2(5)`: the lists of `spec-element-standing-<year>.json`.
A declared receiver of a MOVE whose class the entry does not tell is taken for numeric: the control then marks a line more
than it had to, which costs a test nothing. `NOT_WRITTEN` says why an entry of a list has no pattern.
"""
from __future__ import annotations

import re
from collections.abc import Collection, Iterable

import cobol_source
import cobol_text
import reach

_CONTINUED = "a continued line"        # the fixed indicator of a line, no word of the program
_CONTINUED_WORD = "a continued word"
_DEBUGGING = "a debugging line"
_VALIDATION = "a clause of a validation entry"
_SYMBOLIC = "a MOVE of a symbolic character"

_NEXT_SENTENCE = r"NEXT SENTENCE"
_CALL_OVERFLOW = r"CALL (?:.* )?OVERFLOW"
_COPY_TEXT = r"COPY (?:.* )?(?:REPLACING|BY) (?!= =|<|LEADING |TRAILING )\S+"
#: The operand of a MOVE that is a figurative constant and not numeric: "ALL symbolic-character" is the ALL of another word.
_FIGURATIVE = r"(?:ALL )?(?:HIGH-VALUES?|LOW-VALUES?|SPACES?)|ALL <A:[^>]*>|ALL (?!ZERO|QUOTE)[A-Z0-9-]+"


def _directive(name: str) -> str:
    """A compiler directive as the reader spells it, one that follows PICTURE too (the reader takes it for a character-string)."""
    return rf"<(?:D:|P:>>){name}>|<D:(?:PUSH|POP)> {name}"


#: Edition -> element -> what it is written with: a pattern of the entry or statement as `reach.stream` spells it, or a fact of its lines.
ELEMENTS: dict[str, dict[str, str]] = {
    "85": {
        "obsolete: C.1(2)": r"^(?!INSPECT |UNSTRING )(?:.* )?ALL <A:(?!1:)[^>]*>",   # there ALL is a word of the statement's format
        "obsolete: C.1(3)": r"(?:AUTHOR|INSTALLATION|DATE-WRITTEN|DATE-COMPILED|SECURITY)",
        "obsolete: C.1(4)": r"MEMORY (?:SIZE )?<#:",
        "obsolete: C.1(5)": r"RERUN",
        "obsolete: C.1(6)": r"MULTIPLE FILE",
        "obsolete: C.1(7)": r"LABEL RECORDS?",
        "obsolete: C.1(8)": r"FD (?:.* )?VALUE OF",
        "obsolete: C.1(9)": r"DATA RECORDS?",
        "obsolete: C.1(10)": r"ALTER",
        "obsolete: C.1(11)": r"DISABLE (?:.* )?KEY",
        "obsolete: C.1(12)": r"ENABLE (?:.* )?KEY",
        "obsolete: C.1(13)": r"ENTER",
        "obsolete: C.1(14)": r"GO(?: TO)?$",
        "obsolete: C.1(15)": r"REVERSED",
        "obsolete: C.1(16)": r"STOP (?!RUN(?!\S)|\.)\S+",
        "obsolete: C.1(17)": r"SEGMENT-LIMIT|SECTION <#:",
        "obsolete: C.1(18)": rf"(?:FOR|WITH) DEBUGGING|DEBUGGING MODE|DEBUG-[A-Z0-9-]+|{_DEBUGGING}",
    },
    "2002": {
        "archaic: G.1(1)": _CONTINUED_WORD,
        "archaic: G.1(2)": rf"MOVE (?:{_FIGURATIVE}|(?:ALL )?QUOTES?)|{_SYMBOLIC}",
        "archaic: G.1(3)": _NEXT_SENTENCE,
        "archaic: G.1(4)": _CALL_OVERFLOW,
        "archaic: G.1(5)": _COPY_TEXT,
        "obsolete: G.2(1)": r"COMMUNICATION SECTION|^(?:CD|ENABLE|DISABLE|PURGE|SEND|RECEIVE)|ACCEPT \S+ (?:MESSAGE )?COUNT",
        "obsolete: G.2(2)": rf"DEBUGGING MODE|{_DEBUGGING}",
        "obsolete: G.2(3)": r"PADDING",
    },
    "2014": {
        "archaic: F.1(1)": _CONTINUED_WORD,
        "archaic: F.1(2)": rf"MOVE (?:{_FIGURATIVE}|ALL <N>)|{_SYMBOLIC}",
        "archaic: F.1(3)": _NEXT_SENTENCE,
        "archaic: F.1(4)": _CALL_OVERFLOW,
        "archaic: F.1(5)": _COPY_TEXT,
        "obsolete: F.2(1)": _directive("FLAG-85"),
        "obsolete: F.2(2)": r"ARITHMETIC (?:IS )?STANDARD",
        "obsolete: F.2(3)": r"MOVE (?:ALL )?QUOTES?",
    },
    "2023": {
        "archaic: F.1(1)": r"EXIT PROGRAM",
        "archaic: F.1(2)": _NEXT_SENTENCE,
        "obsolete: F.2(1)": _directive("FLAG-02"),
        "obsolete: F.2(2)": rf"MOVE ALL (?:<A:\d+:\d+>|(?!ZERO|SPACE|QUOTE|HIGH-|LOW-)[A-Z0-9-]+)",
        "obsolete: F.2(3)": r"STANDARD-BINARY|SBIDI",
        "obsolete: F.2(4)": _CONTINUED,
        "obsolete: F.2(5)": rf"VALIDATE|VALIDATE-STATUS|VAL-STATUS|EC-VALIDATE\S*|{_VALIDATION}",
    },
}
#: An entry of a list that no pattern names, and why.
NOT_WRITTEN: dict[tuple[str, str], str] = {
    ("85", "obsolete: C.1(1)"): "a substitution of double characters is of the implementor's character set, which no test writes",
}
_PATTERNS = {e: {name: re.compile(rf"(?<!\S)(?:{p})(?!\S)" if not p.endswith(("<", "<#:")) else rf"(?<!\S)(?:{p})")
                 for name, p in of.items()} for e, of in ELEMENTS.items()}
#: The elements that are a MOVE "to numeric items": an entry of an alphanumeric receiver alone holds none.
_TO_NUMERIC = {("2002", "archaic: G.1(2)"), ("2014", "archaic: F.1(2)"), ("2014", "obsolete: F.2(3)"), ("2023", "obsolete: F.2(2)")}
#: The element that a MOVE holds only with a receiver "that is numeric or numeric edited" (§1985:IV.4.2.2.2.3).
_TO_NUMERIC_OR_EDITED = {("85", "obsolete: C.1(2)")}
#: The indicator wherever it stands outside a literal: a line that breaks the rule of its place holds it after other text.
_FLOATING_DEBUGGING = re.compile(r"""(?:[^"']|"[^"]*"|'[^']*')*?(?<!\S)>>D(?:\s|$)""", re.I)
#: The clauses that only a validation entry has (§2023:13.16, format 4), in a data description of any section, and those a report
#: description has too.
_VALIDATION_CLAUSES = frozenset({"CLASS", "DEFAULT", "DESTINATION", "INVALID", "VALID"})
_REPORT_TOO = frozenset({"PRESENT", "VARYING"})
_LEVEL = re.compile(r"\d{1,2}")


def _segments(tokens: Iterable[cobol_text.Token]) -> list[tuple[str, str, list[cobol_text.Token]]]:
    """The program's entries and statements, `(division, section of the data division, tokens)`: a period ends one, and in the procedure
    division so does the verb of the next statement."""
    out: list[tuple[str, str, list[cobol_text.Token]]] = []
    division = section = ""
    now: list[cobol_text.Token] = []

    def end() -> None:
        nonlocal now, division, section
        words = [t.upper for t in now]
        if "DIVISION" in words[1:2]:
            division, section = words[0], ""
        elif division == "DATA" and words[1:2] == ["SECTION"]:
            section = words[0]
        if now:
            out.append((division, section, now))
        now = []

    for t in tokens:
        if t.kind == cobol_text.PERIOD:
            end()
            continue
        if division == "PROCEDURE" and t.kind == cobol_text.WORD and t.upper in cobol_text.VERBS:
            end()
        now.append(t)
    end()
    return out


def _is_validation(division: str, section: str, segment: list[cobol_text.Token]) -> bool:
    if division != "DATA" or not segment or not _LEVEL.fullmatch(segment[0].text):
        return False
    words = {t.upper for t in segment if t.kind == cobol_text.WORD}
    return bool(words & (_VALIDATION_CLAUSES if section == "REPORT" else _VALIDATION_CLAUSES | _REPORT_TOO))


def _line_facts(lines: list[cobol_text.SourceLine], marked: Iterable[int], fixed: Collection[int]) -> list[str]:
    """What the indicator areas say of the marked lines, of which the `fixed` ones are in fixed form and have one: a continuation
    begins below the line it continues."""
    by_number = {ln.number: ln for ln in lines}
    facts = []
    for number in marked:
        for here, before in ((number, number - 1), (number + 1, number)):
            if (ln := by_number.get(here)) is not None and here in fixed and ln.raw[6:7] == "-":
                facts.append(_CONTINUED)
                text = by_number[before].text.rstrip() if before in by_number else ""
                if text.count('"') % 2 == 0 and text.count("'") % 2 == 0 and text[-1:].isalnum() and ln.raw[7:].lstrip()[:1].isalnum():
                    facts.append(_CONTINUED_WORD)
        if (ln := by_number.get(number)) is not None and (
                number in fixed and ln.raw[6:7] in ("D", "d")
                or _FLOATING_DEBUGGING.match(ln.raw[7:] if number in fixed else ln.raw)):
            facts.append(_DEBUGGING)
    return facts


def _move(segment: list[cobol_text.Token], classes: dict[str, set[str]]) -> tuple[bool, bool, bool]:
    """Of a MOVE statement: is its operand a symbolic character, can one of its receivers be numeric, and can one be numeric or numeric
    edited (a declared name of unknown class can)?"""
    words = [t.upper if t.kind == cobol_text.WORD else "" for t in segment]
    if words[:1] != ["MOVE"] or "TO" not in words:
        return False, False, False
    after = words[words.index("TO"):]
    receivers = [w for before, w in zip(after, after[1:]) if w and not {before, w} & {"OF", "IN"}]
    of_receivers = {c for w in receivers for c in classes.get(w, ()) if c == cobol_source.UNKNOWN_CLASS or c.startswith("numeric")}
    return (cobol_source.SYMBOLIC_CLASS in classes.get(words[1], ()), bool(of_receivers - {cobol_source.NUMERIC_EDITED_CLASS}),
            bool(of_receivers))


def entries(tokens: Iterable[cobol_text.Token], marked: Iterable[int], source: str | None = None) -> int:
    """How many entries and statements the `marked` lines of `source` (a library text the `tokens` hold, None for the program's own
    text) are part of, each line counted by the first one on it."""
    segments = _segments(tokens)
    return len({next((i for i, s in enumerate(segments) if any(t.source == source and t.line == number for t in s[2])), -number)
                for number in marked})


def holds(lines: list[cobol_text.SourceLine], tokens: Iterable[cobol_text.Token], marked: Iterable[int], fixed: Collection[int],
          source: str | None = None) -> dict[str, list[str]]:
    """Edition -> the archaic and obsolete elements in the entries and statements of the `marked` lines of `source`, as `entries` reads
    them, for the editions that have one; `lines` is that text."""
    marked, tokens = tuple(marked), list(tokens)
    touched = [s for s in _segments(tokens) if any(t.source == source and t.line in marked for t in s[2])]
    texts = [reach.stream(segment) for _, _, segment in touched] + _line_facts(lines, marked, fixed)
    texts += [_VALIDATION for s in touched if _is_validation(*s)]
    moves = [s[2] for s in touched if s[2][0].upper == "MOVE"]
    classes = cobol_source.declared_classes(tokens) if moves else {}
    of_moves = [_move(m, classes) for m in moves]
    texts += [_SYMBOLIC for symbolic, _, _ in of_moves if symbolic]
    absent = set() if any(numeric for _, numeric, _ in of_moves) else set(_TO_NUMERIC)
    if len(moves) == len(touched) and not any(either for _, _, either in of_moves):
        absent |= _TO_NUMERIC_OR_EDITED
    found = {e: [name for name, p in of.items() if (e, name) not in absent and any(p.search(t) for t in texts)]
             for e, of in _PATTERNS.items()}
    return {e: names for e, names in found.items() if names}
