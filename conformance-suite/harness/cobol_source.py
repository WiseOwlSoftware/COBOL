"""COBOL source text as the conformance-suite generator reads it (DESIGN-conformance-suite.md §3, §4).

The generator (`generate.py`, the ONE reader of test headers) needs four facts from a test's PROGRAM text, never a
compilation of it: which COPY statements it writes (an undeclared copybook is refused), whether it observes an
exception condition (a run-time expectation is refused at 85), which operands its DISPLAY statements name, and what
the storage of each data item those operands reference holds, judged in the item's own source unit (the portability
lint, §3.3). This module computes exactly those, from the reference format to the tokens to the source units and their
data descriptions, and nothing a compiler would need beyond them: it is not a
COBOL parser, and a construct it cannot classify is reported as unclassifiable (the lint then refuses it) rather than
guessed.

Standard library only: the harness runs wherever Python 3 does (§5).

THE REFERENCE FORMAT, the tokens and the COPY and REPLACE text are read by cobol_text.py; this module
builds the source units, the data descriptions and the lint on its tokens.
"""
from __future__ import annotations

import itertools
import re
from dataclasses import dataclass, field, replace
from functools import lru_cache, partial
from typing import Callable, Iterable, Mapping

from cobol_text import (ALPHANUMERIC, BOOLEAN, DIRECTIVE, FIXED_TEXT_END, NATIONAL, NUMBER, PERIOD, PICTURE, PUNCT,
                        SEQUENCE_AREA, Token, WORD, SOURCE_FORMAT, skip_parens)
from implementor_names import (DEFAULT_LOCALES, PLACEHOLDERS, PROMISES_OF_CHAR, SUITE_ACCEPT_DEVICE, SUITE_CODE_NAME,
                               SUITE_COMPUTER, SUITE_DISPLAY_DEVICE, SUITE_ENTRY_CONVENTION, SUITE_FEATURE, SUITE_LABEL_ITEM, SUITE_LABEL_ITEM_2,
                               SUITE_LOCALE_CURRENCY, SUITE_LOCALE_INCOMPLETE, SUITE_LOCALE_MISSING, SUITE_LOCALE_NAME, SUITE_LOCALE_NATIONAL,
                               SUITE_ORDER_TABLE, SUITE_ORDER_TABLE_MISSING, SUITE_ORDER_TABLE_NATIONAL, SUITE_OTHER_ORDER_TABLE,
                               SUITE_RECORD_DELIMITER, SUITE_SEND_FEATURE,
                               SUITE_SWITCH, SUITE_SWITCH_2, SYSTEM_NAME)

# ── the names a program defines ──────────────────────────────────────────────────────────────────────────────────────

#: The words whose next word is a name the program defines: a file (FD, SD, RD, CD, SELECT [OPTIONAL]) or a source
#: unit (PROGRAM-ID and its siblings).
_DEFINERS = frozenset({"FD", "SD", "RD", "CD", "SELECT", "PROGRAM-ID", "CLASS-ID", "FUNCTION-ID", "INTERFACE-ID",
                       "METHOD-ID"})
#: The level numbers 01-49 (written with or without the leading zero), 66, 77 and 88: a data description entry's
#: name follows its level number.
_LEVELS = frozenset({*(f"{n:02d}" for n in range(1, 50)), *(str(n) for n in range(1, 10)), "66", "77", "88"})


def defined_names(tokens: list[Token]) -> set[str]:
    """The user-defined words the program DEFINES (upper case): its data names and condition-names (the word after a
    level number that opens an entry), its file and source-unit names, and its paragraph and section names (a word
    opening a sentence of the Procedure Division and followed by a period or SECTION). A word a compiler reserves
    beyond the standard (ISO 4.2.10) stops a program from translating only where the program uses it as a
    user-defined word, and a user-defined word is defined in the program that uses it; a standard keyword, a
    context-sensitive word in its context included, is no such use. Not a parser: a name this misses is a test a
    runner judges rather than marks NOT APPLICABLE."""
    names: set[str] = set()
    procedure = False
    for i, tok in enumerate(tokens):
        prev = tokens[i - 1] if i else None
        nxt = tokens[i + 1] if i + 1 < len(tokens) else None
        if tok.kind == WORD and tok.upper == "PROCEDURE" and nxt is not None and nxt.upper == "DIVISION":
            procedure = True
        if nxt is None:
            continue
        if not procedure and tok.kind == NUMBER and tok.text in _LEVELS and (prev is None or prev.kind == PERIOD):
            if nxt.kind == WORD and nxt.upper != "FILLER":
                names.add(nxt.upper)
        elif tok.kind == WORD and tok.upper in _DEFINERS:
            j = i + 1
            while j < len(tokens) and (tokens[j].kind == PERIOD or tokens[j].upper == "OPTIONAL"):
                j += 1
            if j < len(tokens) and tokens[j].kind == WORD:
                names.add(tokens[j].upper)
        elif (procedure and tok.kind == WORD and prev is not None and prev.kind == PERIOD
              and (nxt.kind == PERIOD or nxt.upper == "SECTION")):
            names.add(tok.upper)
    return names


# ── run-time expectations ────────────────────────────────────────────────────────────────────────────────────────────

def observes_exception(tokens: list[Token]) -> Token | None:
    """The first token at which the program observes an exception condition (a TURN directive, an exception-name or an
    exception function), or None. §3.2: run-time violations are judged only where a program can observe them, from
    2002 on, by turning checking on and trapping the condition."""
    for tok in tokens:
        if tok.kind == DIRECTIVE and tok.text == "TURN":
            return tok
        if tok.kind == WORD and (tok.upper.startswith("EC-") or tok.upper in EXCEPTION_FUNCTIONS):
            return tok
    return None


# ── source units ─────────────────────────────────────────────────────────────────────────────────────────────────────

#: The paragraphs that open a source unit (ISO 11.2.1: the IDENTIFICATION DIVISION header is optional, so a unit
#: begins at its paragraph, never at the header). FACTORY and OBJECT open one only as a paragraph of their own.
_UNIT_IDS = frozenset({"PROGRAM-ID", "FUNCTION-ID", "CLASS-ID", "METHOD-ID", "INTERFACE-ID"})
_UNIT_PARAGRAPHS = frozenset({"FACTORY", "OBJECT"})
#: The words after END in an end marker (END PROGRAM, END METHOD, ...).
_UNIT_ENDS = frozenset({"PROGRAM", "FUNCTION", "METHOD", "CLASS", "FACTORY", "OBJECT", "INTERFACE"})
_DIVISIONS = {"ENVIRONMENT": "environment", "DATA": "data", "PROCEDURE": "procedure"}


@dataclass
class SourceUnit:
    """One source unit of a compilation group (a program, function, class, factory, object, method or interface
    definition): the tokens of its environment, data and procedure divisions, each without its header."""

    environment: list[Token] = field(default_factory=list)
    data: list[Token] = field(default_factory=list)
    procedure: list[Token] = field(default_factory=list)
    container: int | None = None  # the index, in `source_units`' list, of the unit that directly contains this one
    name: str | None = None  # the name its PROGRAM-ID (or other unit) paragraph gives it, as a CALL names it
    types: list[Token] = field(default_factory=list)  # the GLOBAL type declarations of the units that contain it, nearest first
    #: The phrases its OPTIONS paragraph, or that of a unit that contains it, implies for the FLOAT-BINARY and the FLOAT-DECIMAL usages.
    float_defaults: dict[str, frozenset[str]] = field(default_factory=dict)


def source_units(tokens: list[Token]) -> list[SourceUnit]:
    """The source units of `tokens` (COPY already expanded), in order. A contained program is a unit of its own (it
    follows its container's procedure division, and its end marker ends it), and its `container` names the unit it
    sits in: a unit opened before the open units' end markers is contained in the innermost of them. Text before any
    unit paragraph, such as a fragment that is only a division, forms one unit. The units of the last token list asked
    are kept: each lint of one program asks for them in turn, and none changes them."""
    global _last_units
    if _last_units is None or _last_units[0] is not tokens or _last_units[1] != len(tokens):
        _last_units = (tokens, len(tokens), _source_units(tokens))
    return list(_last_units[2])


#: The token list `source_units` was last asked for, its length then, and its units.
_last_units: tuple[list[Token], int, list[SourceUnit]] | None = None


def _source_units(tokens: list[Token]) -> list[SourceUnit]:
    units = [SourceUnit()]
    open_units: list[int] = []  # the units opened and not yet ended by their end marker, innermost last
    division: str | None = None
    i = 0
    while i < len(tokens):
        tok = tokens[i]
        nxt = tokens[i + 1] if i + 1 < len(tokens) else None
        if tok.kind == WORD and nxt is not None and nxt.kind == WORD and nxt.upper == "DIVISION":
            division = _DIVISIONS.get(tok.upper)  # IDENTIFICATION / ID DIVISION holds no unit's data or statements
            i += 2
            continue
        opens = tok.kind == WORD and (tok.upper in _UNIT_IDS or (
            tok.upper in _UNIT_PARAGRAPHS and nxt is not None and nxt.kind == PERIOD
            and (i == 0 or tokens[i - 1].kind == PERIOD)))
        if opens:
            last = units[-1]
            if last.environment or last.data or last.procedure:
                units.append(SourceUnit())
            elif open_units and open_units[-1] == len(units) - 1:
                open_units.pop()  # a unit with no division of its own contains none: this one takes its place
            units[-1].container = open_units[-1] if open_units else None
            units[-1].float_defaults = {}
            named = tokens[i + 2] if i + 2 < len(tokens) and nxt is not None and nxt.kind == PERIOD else None
            if named is not None and named.kind in (WORD, ALPHANUMERIC):
                units[-1].name = named.text.strip("'\"").upper() if named.kind == ALPHANUMERIC else named.upper
            open_units.append(len(units) - 1)
            division = None
            i += 1
            continue
        if tok.kind == WORD and tok.upper == "END" and nxt is not None and nxt.upper in _UNIT_ENDS:
            if open_units:
                open_units.pop()
            division = None
            i += 2
            continue
        if division is not None:
            getattr(units[-1], division).append(tok)
        elif tok.kind == WORD and tok.upper == "OPTIONS" and nxt is not None and nxt.kind == PERIOD:
            units[-1].float_defaults = _float_defaults(list(itertools.takewhile(lambda t: t.kind != PERIOD, tokens[i + 2:])))
        i += 1
    for k, unit in enumerate(units):
        if names := _repository_functions(configuration_environment(units, k)):
            unit.procedure = _with_function_words(unit.procedure, names)
        if unit.container is not None:   # a container stands before what it contains
            unit.types = _global_types(units[unit.container].data) + units[unit.container].types
            # "all source elements contained in that source element unless overridden by a clause" of their own (§2023:11.9.4 GR1)
            unit.float_defaults = units[unit.container].float_defaults | unit.float_defaults
    return units


#: The phrases of a standard floating-point usage (§2014:13.18.60.1): the byte order of an item, and the encoding of a decimal one.
_ENDIANNESS = frozenset({"HIGH-ORDER-LEFT", "HIGH-ORDER-RIGHT"})
_ENCODING = frozenset({"BINARY-ENCODING", "DECIMAL-ENCODING"})


def _float_defaults(options: list[Token]) -> dict[str, frozenset[str]]:
    """What the FLOAT-BINARY and the FLOAT-DECIMAL clause of the OPTIONS paragraph `options` imply for a usage that does not say it
    (§2023:11.9.8.3 SR2, SR3; §2023:11.9.9.3 SR1, SR2, SR4, SR5)."""
    found: dict[str, frozenset[str]] = {}
    for i, t in enumerate(options):
        if t.upper in ("FLOAT-BINARY", "FLOAT-DECIMAL"):
            phrases = itertools.takewhile(lambda w: w in _ENDIANNESS | _ENCODING,
                                          (w.upper for w in options[i + 1:] if w.upper not in ("DEFAULT", "IS")))
            found[t.upper] = frozenset(phrases)
    return found


def _global_types(data: list[Token]) -> list[Token]:
    """The type declarations of the data division `data` with a GLOBAL clause, each with its subordinate entries: "A global
    name may be referenced in the source element in which it is declared or in any source elements that are directly or indirectly
    contained within that source element" (§2023:8.4.6.2.1 p2)."""
    found: list[Token] = []
    held = False
    for sentence in _sentences(data):
        level = _level(sentence)
        if level is None or level == 1 or level == 77:
            words = {t.upper for t in sentence if t.kind == WORD}
            held = level == 1 and {"TYPEDEF", "GLOBAL"} <= words
        if held:
            found += [*sentence, Token(PERIOD, ".", sentence[-1].line, sentence[-1].source)]
    return found


def _repository_functions(environment: list[Token]) -> frozenset[str]:
    """The intrinsic functions the REPOSITORY paragraph of `environment` names in a function-specifier (`FUNCTION ALL INTRINSIC`,
    `FUNCTION f ... INTRINSIC`): each "may be
    specified in a function-identifier without being preceded by the word FUNCTION" (§2002:12.2.7.3 GR13)."""
    names: set[str] = set()
    i = 0
    while i < len(environment):
        if environment[i].kind == WORD and environment[i].upper == "FUNCTION":
            end = next((j for j in range(i + 1, len(environment)) if environment[j].kind == PERIOD
                        or environment[j].upper in ("FUNCTION", "CLASS", "INTERFACE", "PROGRAM", "PROPERTY", "INTRINSIC")), len(environment))
            if end < len(environment) and environment[end].upper == "INTRINSIC":
                named = {t.upper for t in environment[i + 1:end]}
                names |= set(INTRINSIC_FUNCTIONS) if named == {"ALL"} else named & set(INTRINSIC_FUNCTIONS)
            i = end
        else:
            i += 1
    return frozenset(names)


def _with_function_words(procedure: list[Token], names: frozenset[str]) -> list[Token]:
    """`procedure` with the word FUNCTION written before each reference to a function of `names` that leaves it out, so every
    reader of a function-identifier meets one form."""
    out: list[Token] = []
    for i, t in enumerate(procedure):
        if t.kind == WORD and t.upper in names and not (i and procedure[i - 1].upper == "FUNCTION") and not (
                i + 1 < len(procedure) and procedure[i + 1].upper == "OF"):
            out.append(Token(WORD, "FUNCTION", t.line, t.source))
        out.append(t)
    return out


def without_directives(tokens: list[Token]) -> list[Token]:
    """`tokens` without the compiler directives: a directive "shall be specified on one
    line" (§2002:7.2.2 SR1), and none of its words is
    program text. Every branch of a conditional directive stays, since the lint judges any text a run may hold."""
    lines = {(t.source, t.line) for t in tokens if t.kind == DIRECTIVE}
    return [t for t in tokens if (t.source, t.line) not in lines] if lines else tokens


def same_record_areas(environment: list[Token]) -> list[list[str]]:
    """The file-names of each record-area format SAME clause (SAME RECORD AREA FOR f1 f2 ...) in an environment
    division's tokens. ISO 12.4.6.4.4 GR 2: sharing the record area "is equivalent to an implicit redefinition of the
    area with records aligned on the leftmost byte position"."""
    groups = []
    for i, tok in enumerate(environment):
        if not (tok.kind == WORD and tok.upper == "SAME" and i + 1 < len(environment)
                and environment[i + 1].upper == "RECORD"):
            continue
        names = []
        j = i + 2
        while j < len(environment) and environment[j].kind == WORD and environment[j].upper not in (
                "SAME", "MULTIPLE", "APPLY"):
            if environment[j].upper not in ("AREA", "FOR"):
                names.append(environment[j].upper)
            j += 1
        groups.append(names)
    return groups


# ── data descriptions ────────────────────────────────────────────────────────────────────────────────────────────────

#: The classes the portability lint distinguishes. Only ALPHANUMERIC_CLASS and NUMERIC_EDITED_CLASS may be DISPLAYed by
#: a portable test (§3.3).
ALPHANUMERIC_CLASS = "alphanumeric"
NUMERIC_EDITED_CLASS = "numeric-edited"
NUMERIC_DISPLAY_CLASS = "numeric"
#: A signed numeric display item no SIGN SEPARATE clause applies to: "The implementor shall specify the position and
#: representation of the operational sign" (ISO 13.18.52.4 GR 4; GR 5 b for SIGN without SEPARATE).
NUMERIC_SIGNED_CLASS = "numeric (signed, its operational sign not separate)"
NUMERIC_COMPUTATIONAL_CLASS = "numeric (computational usage)"
NATIONAL_CLASS = "national"
#: A numeric item of usage national: its class is numeric (§2023:8.5.2.1 Table 2), so an order of its values is the algebraic one.
NUMERIC_NATIONAL_CLASS = "numeric (usage national)"
BOOLEAN_CLASS = "boolean"
#: An index data item (USAGE INDEX), whose value for an occurrence number is the implementor's, and an index-name, which is
#: compared by the occurrence number itself (§2002:8.8.4.1.1.10).
INDEX_CLASS = "index"
INDEX_NAME_CLASS = "index-name"
POINTER_CLASS = "pointer"
OBJECT_CLASS = "object reference"
SCREEN_CLASS = "screen item"
UNKNOWN_CLASS = "unclassifiable"
PORTABLE_CLASSES = frozenset({ALPHANUMERIC_CLASS, NUMERIC_EDITED_CLASS})
#: The classes whose storage holds only characters whose representation the standard fixes: an unsigned or separately
#: signed numeric display item holds digits and the basic special characters '+' and '-' (ISO 13.18.52.4 GR 6 b).
#: A DISPLAY of a group, or of an item sharing storage with another, shows that storage character for character.
_PORTABLE_STORAGE = frozenset({ALPHANUMERIC_CLASS, NUMERIC_EDITED_CLASS, NUMERIC_DISPLAY_CLASS})
#: The storage a SYNCHRONIZED item adds to a group: "The effect of this clause is defined by the implementor" (ISO
#: 13.18.55.4 GR 9), so the alignment and the unused bytes a group then holds are the implementor's.
_SYNCHRONIZED_STORAGE = "a SYNCHRONIZED item (alignment and slack bytes are the implementor's, ISO 13.18.55.4 GR 9)"
#: The prefixes of the composite descriptions: what a group holds, and what an item shares its storage with.
_HOLDING, _SHARING = "holding ", "sharing storage with "

#: The computational usages (ISO 13.18.60 USAGE clause, with the COMP-n spellings implementations add). Each is a
#: reserved word, so no data-name can match it.
_COMPUTATIONAL = re.compile(r"^(COMP(UTATIONAL)?(-[1-5X])?|BINARY(-(CHAR|SHORT|LONG|DOUBLE))?|PACKED-DECIMAL"
                            r"|FLOAT-(SHORT|LONG|EXTENDED|BINARY-(32|64|128)|DECIMAL-(16|34)))$")
#: The implementor's computational usage words: COMP-1 to COMP-5, COMP-X and COMPUTATIONAL-n. No edition's USAGE clause
#: names one (kb/Work PB6852), so `usage_issues` reads them as usage words that no edition's format holds.
_IMPLEMENTOR_USAGE = re.compile(r"^COMP(UTATIONAL)?-[1-5X]$")
#: What each held edition's USAGE format names: the one table of the portability lint's usage reader (kb/Work PB6880), each
#: row read once from the edition's general format. §1985:VI.5.14.2 names BINARY, COMPUTATIONAL, COMP, DISPLAY, INDEX and
#: PACKED-DECIMAL; §2002:13.16.58.1 adds the sized binaries, BIT, FLOAT-SHORT, FLOAT-LONG, FLOAT-EXTENDED, NATIONAL, OBJECT
#: (REFERENCE), POINTER and PROGRAM-POINTER; §2014:13.18.60.1 adds the FLOAT-BINARY and FLOAT-DECIMAL usages and
#: FUNCTION-POINTER; §2023:13.18.60.2 adds MESSAGE-TAG. SIGNED, UNSIGNED and the endianness and encoding phrases are phrases
#: of a usage, no usage.
_USAGES_1985 = frozenset({"BINARY", "COMPUTATIONAL", "COMP", "DISPLAY", "INDEX", "PACKED-DECIMAL"})
_USAGES_2002 = _USAGES_1985 | {"BINARY-CHAR", "BINARY-SHORT", "BINARY-LONG", "BINARY-DOUBLE", "BIT", "FLOAT-SHORT", "FLOAT-LONG",
                               "FLOAT-EXTENDED", "NATIONAL", "OBJECT", "POINTER", "PROGRAM-POINTER"}
_USAGES_2014 = _USAGES_2002 | {"FLOAT-BINARY-32", "FLOAT-BINARY-64", "FLOAT-BINARY-128", "FLOAT-DECIMAL-16",
                               "FLOAT-DECIMAL-34", "FUNCTION-POINTER"}
#: edition spelling -> (its year, the citation of its USAGE format, the usage words the format names).
USAGE_FORMATS: dict[str, tuple[str, str, frozenset[str]]] = {
    "85": ("1985", "§1985:VI.5.14.2", _USAGES_1985), "2002": ("2002", "§2002:13.16.58.1", _USAGES_2002),
    "2014": ("2014", "§2014:13.18.60.1", _USAGES_2014),
    "2023": ("2023", "§2023:13.18.60.2", _USAGES_2014 | {"MESSAGE-TAG"}),
}
#: Every word some edition's format names as a usage: a word in a clause position of an entry is a usage word when it is
#: one of these or an implementor's (`_IMPLEMENTOR_USAGE`).
_USAGE_WORDS = frozenset().union(*(words for _, _, words in USAGE_FORMATS.values()))
_POINTER_USAGES = frozenset({"POINTER", "PROGRAM-POINTER", "FUNCTION-POINTER"})
_SECTIONS = frozenset({"FILE", "WORKING-STORAGE", "LOCAL-STORAGE", "LINKAGE", "REPORT", "SCREEN", "COMMUNICATION"})
#: An explicit USAGE DISPLAY: it decides the item's usage (no group usage is inherited past it) without a class of
#: its own.
_USAGE_DISPLAY = "display"


def picture_class(picture: str, currency: frozenset[str] = frozenset()) -> str:
    """The class a PICTURE character-string gives (ISO 13.18.40): national, alphanumeric, boolean, numeric or
    numeric-edited. Repetition counts, integers or constant-names (§2002:13.16.38.2 SR7), are irrelevant to the class and are
    removed first, and so is a currency symbol
    the unit's CURRENCY SIGN clause names: the 1985 text lets literal-6 be any character but the digits, ten
    uppercase letters, the lowercase letters, the space and twelve special characters (§1985:VI.4.5.4 GR11), so
    "N" is a currency symbol there and no national picture symbol (kb/Work PB6844)."""
    symbols = set(re.sub(r"\([^()]*\)", "", picture.upper()))
    edited = bool(symbols & currency)  # a currency symbol makes the picture numeric-edited (§1985:VI.5.9.4 GR6)
    symbols -= currency
    if "N" in symbols:
        return NATIONAL_CLASS
    if symbols & {"X", "A"}:
        return ALPHANUMERIC_CLASS
    if symbols and symbols <= {"1"}:
        return BOOLEAN_CLASS
    if symbols and symbols <= set("9SVP") and not edited:
        return NUMERIC_DISPLAY_CLASS
    return NUMERIC_EDITED_CLASS


def _usage_class(words: list[str]) -> str | None:
    """The class a USAGE clause decides, read from the entry's words with the names other clauses take already
    removed (`_entry`): an index-name or a REDEFINES subject spelled OBJECT is a name, no USAGE OBJECT REFERENCE."""
    for w in words:
        if w == "NATIONAL":
            return NATIONAL_CLASS
        if w == "INDEX":
            return INDEX_CLASS
        if w in _POINTER_USAGES:
            return POINTER_CLASS
        if w == "OBJECT":
            return OBJECT_CLASS
        if w == "BIT":
            return BOOLEAN_CLASS
        if _COMPUTATIONAL.match(w):
            return NUMERIC_COMPUTATIONAL_CLASS
        if w == "DISPLAY":
            return _USAGE_DISPLAY
    return None


@dataclass
class _Entry:
    level: int
    name: str | None
    picture: str | None = None
    usage: str | None = None  # the class a USAGE clause decides (or _USAGE_DISPLAY), if any
    group_usage: str | None = None
    constant: str | None = None  # the class of a constant entry's literal
    renames: bool = False
    rename_from: str | None = None  # the data-name-2 of a RENAMES clause, and data-name-3 (THRU) when written
    rename_thru: str | None = None
    screen: bool = False
    sign: str | None = None  # "separate" or "embedded": the SIGN clause of this entry, if any
    synchronized: bool = False
    blank_when_zero: bool = False
    sum_counter: bool = False  # a SUM clause makes the entry a sum counter
    sign_position: str | None = None  # "LEADING" or "TRAILING": the SIGN clause of this entry, if any
    is_global: bool = False
    redefines: str | None = None
    record_area: str | None = None  # the file-name of the FD or SD a level-1 record is subordinate to
    selected: bool = False  # a record with a SELECT WHEN clause, of a file with a CODE-SET or FORMAT clause
    indexes: list[str] = field(default_factory=list)
    occurs: tuple[str, ...] = ()  # the words of an OCCURS clause's integers and DEPENDING phrase, which a layout compares
    value: bool = False  # a VALUE clause gives the item its initial content
    usage_word: str | None = None  # the usage its USAGE clause names (COMP, BINARY, PACKED-DECIMAL, ...), which a layout compares
    usage_phrases: frozenset[str] = frozenset()  # the endianness and encoding phrases of its USAGE clause
    usage_words: tuple[Token, ...] = ()  # the tokens of the usage words (COMP, NATIONAL, COMP-3, ...) its clauses write
    value_class: str | None = None  # the class of the literal its VALUE clause names, which decides one with no PICTURE clause
    described_by: tuple[str, ...] = ()  # the name a SAME AS or TYPE clause takes the description from, then its qualifiers
    typedef: bool = False  # a type declaration, which has no storage (§2002:13.16.56.3 GR2)
    strong: bool = False  # a type declaration with the STRONG phrase, or an item a TYPE clause describes by one


def _entries(tokens: list[Token], described: bool = True, types: list[Token] = ()) -> list[_Entry]:
    """The data description entries of one data division's tokens (COPY already expanded, the header excluded), each SAME AS
    and TYPE clause carried out (`_with_descriptions`) unless `described` is false. `types` are the type declarations a TYPE clause
    may name besides those of the division (`SourceUnit.types`)."""
    entries: list[_Entry] = []
    section = ""
    record_area: str | None = None
    converted = False
    sentence: list[Token] = []
    for tok in tokens + [Token(PERIOD, ".", 0)]:
        if tok.kind != PERIOD:
            sentence.append(tok)
            continue
        words = [t.upper for t in sentence]
        if len(words) == 2 and words[1] == "SECTION" and words[0] in _SECTIONS:
            section, record_area = words[0], None
        elif words[:1] in (["FD"], ["SD"]) and len(words) > 1:
            record_area, converted = words[1], bool({"CODE-SET", "FORMAT"} & set(words))
        elif words[:1] == ["RD"]:
            record_area = None  # a report's level-1 groups do not redefine one another (ISO 13.18.33.4 GR 3)
        elif words[:1] == ["CD"]:
            record_area = None
            entries.extend(_communication_items(sentence))
        elif sentence and sentence[0].kind == NUMBER and sentence[0].text.isdigit():
            e = _entry(sentence, section == "SCREEN")
            if e.level == 1:
                e.record_area = record_area
                e.selected = converted and record_area is not None and ("SELECT", "WHEN") in zip(words, words[1:])
            if e.constant == _NAMED_CONSTANT:
                e.constant = next((o.constant for o in reversed(entries) if o.constant and o.name == e.described_by[0]), UNKNOWN_CLASS)
                e.described_by = ()
            entries.append(e)
        sentence = []
    return _with_descriptions(entries, _entries(types, described=False) if types else []) if described else entries


#: The class of a constant entry whose value is another constant-name, until `_entries` finds that one.
_NAMED_CONSTANT = "another constant"
#: What an entry takes with a description it does not write itself: "as though the data description identified by data-name-1
#: had been coded in place of the SAME AS clause, excluding the level-number, name, and the EXTERNAL, GLOBAL, REDEFINES, and
#: SELECT WHEN clauses" (§2002:13.16.47.3 GR1; a TYPE clause's: §2002:13.16.55.3 GR1).
_DESCRIPTION = ("picture", "usage", "group_usage", "sign", "sign_position", "synchronized", "blank_when_zero", "usage_word", "usage_phrases",
                "indexes", "occurs", "strong")


def _with_descriptions(declared: list[_Entry], types: list[_Entry]) -> list[_Entry]:
    """The entries `declared` with every SAME AS and TYPE clause carried out: the subject takes the description of the entry it names,
    the usage and sign that entry's groups pass to it included, and a group's subordinate entries follow the subject
    (§2002:13.16.47.3 GR1, GR2; §2002:13.16.55.3 GR1, GR2), looked for in the division first and then among `types`. An entry whose
    name is declared in neither keeps no description, and so stays unclassifiable. The words of a usage stay with the entry that
    writes them."""
    if not any(e.described_by for e in declared):
        return declared
    entries = declared + types

    def described(i: int, active: frozenset[int]) -> list[_Entry]:
        e = entries[i]
        source = _described_entry(entries, e.described_by) if e.described_by and i not in active else None
        if source is None:   # its own description, a name declared elsewhere, or a circular reference (a refusal's test)
            return [e]
        inner = described(source, active | {i})
        taken = replace(e, **{f: getattr(inner[0], f) for f in _DESCRIPTION if not getattr(e, f)}, value=e.value or inner[0].value)
        for j in _groups_above(entries, source):
            taken.usage = taken.group_usage or taken.usage or entries[j].group_usage or entries[j].usage
            if taken.sign is None:
                taken.sign, taken.sign_position = entries[j].sign, entries[j].sign_position
            taken.synchronized |= entries[j].synchronized
        out = [taken, *(replace(k, level=k.level if k.level == 88 else e.level + k.level - inner[0].level) for k in inner[1:])]
        base = entries[source].level
        for j in range(source + 1, len(entries)):
            if entries[j].level != 88 and not base < entries[j].level <= 49:
                break
            out += [replace(k, level=k.level if k.level == 88 else e.level + k.level - base, usage_words=())
                    for k in described(j, active | {i})]
        taken.value |= any(k.value for k in out)
        return out

    return [k for i in range(len(declared)) for k in described(i, frozenset())]


def _groups_above(entries: list[_Entry], i: int) -> list[int]:
    """The groups that hold entry `i`, innermost first."""
    out, level = [], entries[i].level
    for j in range(i - 1, -1, -1):
        if 1 <= level <= 49 and 1 <= entries[j].level < level:
            out.append(j)
            level = entries[j].level
        if level == 1:
            break
    return out


def _described_entry(entries: list[_Entry], name: tuple[str, ...]) -> int | None:
    """The entry the name of a SAME AS or TYPE clause (with its qualifiers) names: the one whose groups hold every qualifier."""
    for i, e in enumerate(entries):
        if e.name == name[0] and e.level != 88:
            holders = {entries[j].name for j in _groups_above(entries, i)} | {e.record_area}
            if set(name[1:]) <= holders:
                return i
    return None


def _entry(sentence: list[Token], screen: bool) -> _Entry:
    level = int(sentence[0].text)
    rest = sentence[1:]
    name = None
    if rest and rest[0].kind == WORD and rest[0].upper not in ("FILLER",) and not _is_clause_word([t.upper for t in rest], 0):
        name = rest[0].upper
        rest = rest[1:]
    elif rest and rest[0].upper == "FILLER":
        rest = rest[1:]
    e = _Entry(level, name, screen=screen)
    words = [t.upper for t in rest]
    operands = _name_operands(rest, screen)  # the positions of words that are names a clause takes, not clause words
    for i, tok in enumerate(rest):
        w = words[i]
        if i in operands:
            continue
        if tok.kind == PICTURE:
            e.picture = tok.text
        elif w == "RENAMES":
            e.renames = True
            e.rename_from = words[i + 1] if i + 1 < len(words) else None
            thru = [j for j in range(i + 2, len(words)) if words[j] in ("THRU", "THROUGH")]
            e.rename_thru = words[thru[0] + 1] if thru and thru[0] + 1 < len(words) else None
        elif w == "REDEFINES" and i + 1 < len(words):
            e.redefines = words[i + 1]
        elif w in ("SYNC", "SYNCHRONIZED"):
            e.synchronized = True
        elif w in ("LEADING", "TRAILING") and e.sign is None:
            e.sign = "embedded"
            e.sign_position = w
        elif w == "SEPARATE":
            e.sign = "separate"
        elif w == "CONSTANT":
            k = next((k for k in range(i + 1, len(rest)) if words[k] not in ("AS", "IS", "GLOBAL")), None)
            e.constant = UNKNOWN_CLASS if k is None else _constant_class(rest[k:])
            if e.constant == _NAMED_CONSTANT:
                e.described_by = (words[k],)
            break
        elif w in ("SAME", "TYPE") and not screen and (at := [j for j in _slot_names(rest, i, screen)]):
            e.described_by = tuple(words[j] for j in at)
        elif w == "GROUP-USAGE" and i + 1 < len(words):
            j = i + 2 if words[i + 1] == "IS" and i + 2 < len(words) else i + 1
            e.group_usage = NATIONAL_CLASS if words[j] == "NATIONAL" else BOOLEAN_CLASS if words[j] == "BIT" else None
        elif w == "INDEXED":
            e.indexes.extend(words[j] for j in _slot_names(rest, i, screen))
        elif w == "OCCURS":
            e.occurs = tuple(x for x in words[i + 1:i + 6] if x.isdigit() or x in ("TO", "DEPENDING")) or tuple(words[i + 1:i + 2])
    clause_words = [w for i, w in enumerate(words) if i not in operands]
    e.blank_when_zero = "BLANK" in clause_words
    e.sum_counter = "SUM" in clause_words
    e.is_global = "GLOBAL" in clause_words
    e.typedef, e.strong = "TYPEDEF" in clause_words, "STRONG" in clause_words
    e.value = level != 88 and bool({"VALUE", "VALUES"} & set(clause_words))
    if e.value and (at := next((i for i, w in enumerate(words) if w == "VALUE" and i not in operands), None)) is not None:
        e.value_class = _constant_class([t for t in rest[at + 1:at + 3] if t.upper != "IS"][:1])
    e.usage = _usage_class([w for w in clause_words if w not in ("USAGE", "IS")])
    e.usage_word = next((w for w in clause_words if w not in ("USAGE", "IS") and _usage_class([w]) is not None), None)
    e.usage_phrases = (_ENDIANNESS | _ENCODING) & set(clause_words)
    group_usage_operand = {i + 2 if words[i + 1:i + 2] == ["IS"] else i + 1 for i, w in enumerate(words) if w == "GROUP-USAGE"}
    e.usage_words = tuple(tok for i, tok in enumerate(rest)
                          if i not in operands and i not in group_usage_operand
                          and (words[i] in _USAGE_WORDS or _IMPLEMENTOR_USAGE.match(words[i])))
    return e


def _constant_class(value: list[Token]) -> str:
    """The class of the literal a constant-name stands for (§2002:13.9.3 GR1), from the words after AS: a literal's own, or a
    concatenation expression's (its operands are of one class, §2002:8.8.3.2 SR1); a number for a LENGTH or BYTE-LENGTH phrase
    and for an arithmetic expression; another constant-name's when it is the whole value. A value taken from a compilation
    variable (the FROM phrase) is in no entry, so it is unclassifiable."""
    first = value[0]
    literal = {ALPHANUMERIC: ALPHANUMERIC_CLASS, NATIONAL: NATIONAL_CLASS, BOOLEAN: BOOLEAN_CLASS,
               NUMBER: NUMERIC_DISPLAY_CLASS}.get(first.kind)
    if literal is not None:
        return literal
    if first.upper == "FROM":
        return UNKNOWN_CLASS
    if first.kind == WORD and first.upper not in ("LENGTH", "BYTE-LENGTH") and (len(value) == 1 or value[1].text == "&"):
        return _NAMED_CONSTANT
    return NUMERIC_DISPLAY_CLASS


#: The data items a communication description entry's clauses define, each with the PICTURE the standard gives its
#: implicit description (§1985:XIV.2.2.4 GR 2, 16 and 24 (an input, output and input-output CD), carried forward by the 2002 communication module): the
#: clause's words, then the PICTURE.
_CD_CLAUSES: dict[tuple[str, ...], str] = {
    ("SYMBOLIC", "QUEUE"): "X(12)", ("SYMBOLIC", "SUB-QUEUE-1"): "X(12)", ("SYMBOLIC", "SUB-QUEUE-2"): "X(12)",
    ("SYMBOLIC", "SUB-QUEUE-3"): "X(12)", ("SYMBOLIC", "SOURCE"): "X(12)", ("SYMBOLIC", "TERMINAL"): "X(12)",
    ("SYMBOLIC", "DESTINATION"): "X(12)", ("MESSAGE", "DATE"): "9(6)", ("MESSAGE", "TIME"): "9(8)",
    ("MESSAGE", "COUNT"): "9(6)", ("TEXT", "LENGTH"): "9(4)", ("END", "KEY"): "X", ("STATUS", "KEY"): "XX",
    ("DESTINATION", "COUNT"): "9(4)", ("ERROR", "KEY"): "X",
}
#: The implicit descriptions' order, which the second option (a series of data-names) follows, by the CD's kind.
_CD_ORDER = {
    "INPUT": [("SYMBOLIC", "QUEUE"), ("SYMBOLIC", "SUB-QUEUE-1"), ("SYMBOLIC", "SUB-QUEUE-2"),
              ("SYMBOLIC", "SUB-QUEUE-3"), ("MESSAGE", "DATE"), ("MESSAGE", "TIME"), ("SYMBOLIC", "SOURCE"),
              ("TEXT", "LENGTH"), ("END", "KEY"), ("STATUS", "KEY"), ("MESSAGE", "COUNT")],
    "OUTPUT": [("DESTINATION", "COUNT"), ("TEXT", "LENGTH"), ("STATUS", "KEY"), ("ERROR", "KEY"),
               ("SYMBOLIC", "DESTINATION")],
    "I-O": [("MESSAGE", "DATE"), ("MESSAGE", "TIME"), ("SYMBOLIC", "TERMINAL"), ("TEXT", "LENGTH"), ("END", "KEY"),
            ("STATUS", "KEY")],
}


def _communication_items(sentence: list[Token]) -> list[_Entry]:
    """The data items one CD entry's sentence defines (§1985:XIV.2.2.4 GR 2, 16, 24): a clause `STATUS KEY IS name`
    names an elementary item whose PICTURE the standard fixes, and the second option's series of data-names takes the
    implicit descriptions in order. A name neither gives stays undefined, and so unclassifiable."""
    words = [t.upper for t in sentence]
    kind = next((k for k in _CD_ORDER if k in words[2:]), None)
    items: list[_Entry] = []
    i = 2
    while i < len(words):
        key = next((c for c in _CD_CLAUSES if tuple(words[i:i + len(c)]) == c), None)
        if key is None:
            i += 1
            continue
        j = i + len(key)
        if j < len(words) and words[j] == "IS":
            j += 1
        if j < len(words):
            items.append(_Entry(77, words[j], picture=_CD_CLAUSES[key]))
        i = j + 1
    if not items and kind is not None:
        tail = [w for w in words[words.index(kind, 2) + 1:] if w not in ("INITIAL", "TERMINAL")]
        items = [_Entry(77, name, picture=_CD_CLAUSES[key]) for key, name in zip(_CD_ORDER[kind], tail)]
    return items


_CLAUSE_WORDS = frozenset({
    "PIC", "PICTURE", "USAGE", "VALUE", "VALUES", "OCCURS", "REDEFINES", "RENAMES", "JUST", "JUSTIFIED", "BLANK",
    "SIGN", "SYNC", "SYNCHRONIZED", "EXTERNAL", "GLOBAL", "CONSTANT", "GROUP-USAGE", "TYPEDEF", "TYPE", "BASED",
    "ANY", "DYNAMIC", "ALIGNED", "PROPERTY", "SAME", "SELECT", "VALIDATE", "DEFAULT", "DESTINATION", "INVALID",
    "PRESENT", "CLASS", "INDEXED", "ASCENDING", "DESCENDING", "KEY", "DEPENDING", "TIMES", "TO", "ON", "BY", "IS",
    "LEADING", "TRAILING", "SEPARATE", "CHARACTER", "ZERO", "WHEN", "THRU", "THROUGH", "FALSE", "TRUE",
})


#: The phrases of a data description entry whose operand is a name (§1985:VI.5.2 general format; the 2002 and later
#: formats add their own): the phrase's leading word, the optional words that may follow it, and whether a list of
#: names follows. A word in such a slot is a user-defined word wherever it sits, though it spells a clause word at
#: another edition: `INDEXED BY NATIONAL` names an index at 85, where NATIONAL is no reserved word
#: (§1985:IV.4.2.2.1.1 p1).
_NAME_SLOTS: dict[str, tuple[frozenset[str], bool]] = {
    "REDEFINES": (frozenset(), False),
    "RENAMES": (frozenset(), False),
    "THRU": (frozenset(), False), "THROUGH": (frozenset(), False),  # RENAMES ... THRU data-name-3
    "DEPENDING": (frozenset({"ON"}), False),  # OCCURS ... DEPENDING ON data-name-1
    "ASCENDING": (frozenset({"KEY", "IS"}), True), "DESCENDING": (frozenset({"KEY", "IS"}), True),
    "INDEXED": (frozenset({"BY"}), True),
    "SOURCE": (frozenset({"IS"}), False),  # report section (§1985:XIII report group description entry)
    "SUM": (frozenset(), True),
    "UPON": (frozenset(), True),
    "RESET": (frozenset({"ON"}), False),
    "TYPE": (frozenset({"IS", "TO"}), False),  # the 2002 TYPE clause names a type
    "SAME": (frozenset({"AS"}), False),
    "LENGTH": (frozenset({"OF"}), False), "BYTE-LENGTH": (frozenset({"OF"}), False),  # CONSTANT AS LENGTH OF name
    "VARYING": (frozenset(), False),  # the 2002 report VARYING clause
    "DESTINATION": (frozenset({"IS"}), True),  # the 2014 data validation DESTINATION clause
}
#: In a screen description entry FROM, TO and USING take an identifier (§2002:13.16.40 format).
_SCREEN_NAME_SLOTS: dict[str, tuple[frozenset[str], bool]] = {
    "FROM": (frozenset(), False), "TO": (frozenset(), False), "USING": (frozenset(), False),
}


def _slot_names(rest: list[Token], i: int, screen: bool) -> list[int]:
    """The positions of the names the phrase that `rest[i]` leads takes (`_NAME_SLOTS`), qualifiers included, or none
    when `rest[i]` leads no such phrase. The first word after the phrase's optional words is a name whatever it
    spells; a list continues while the next word is no clause word. A qualifier (IN or OF and a name) belongs to the
    name it follows."""
    slots = _SCREEN_NAME_SLOTS if screen and rest[i].upper in _SCREEN_NAME_SLOTS else _NAME_SLOTS
    slot = slots.get(rest[i].upper)
    if slot is None:
        return []
    noise, listed = slot
    words = [t.upper for t in rest]
    j = i + 1
    while j < len(rest) and words[j] in noise:
        j += 1
    names: list[int] = []
    while j < len(rest) and rest[j].kind == WORD and (not names or (listed and not _is_clause_word(words, j))):
        names.append(j)
        j += 1
        while j + 1 < len(rest) and words[j] in ("IN", "OF") and rest[j + 1].kind == WORD:
            names.append(j + 1)
            j += 2
    return names


def _name_operands(rest: list[Token], screen: bool) -> set[int]:
    """The positions in an entry's words (after its data-name) of every name a clause takes (`_slot_names`), so that
    no such name is read as a clause word: an OCCURS DEPENDING ON OBJECT or a KEY IS NATIONAL names a data item. A word
    that is itself such a name leads no phrase."""
    operands: set[int] = set()
    for i in range(len(rest)):
        if i not in operands:
            operands.update(_slot_names(rest, i, screen))
    return operands


def _is_clause_word(words: list[str], j: int) -> bool:
    """Is `words[j]` a word of a data description clause rather than a user-defined name? OBJECT begins a clause only
    as OBJECT REFERENCE (§2023:13.18.60 USAGE clause); alone it is a user word at 85 (§1985:IV.4.2.2.1.1 p1)."""
    word = words[j]
    if word == "OBJECT":
        return words[j + 1:j + 2] == ["REFERENCE"]
    return word in _CLAUSE_WORDS or bool(_COMPUTATIONAL.match(word)) or word in _POINTER_USAGES or word in (
        "DISPLAY", "NATIONAL", "INDEX", "BIT")


class _Tree:
    """The data description entries of one data division as the hierarchy their level-numbers make, with the usage,
    SIGN and SYNCHRONIZED clauses a group passes to its items (ISO 13.18.60.4 GR 1 "If the USAGE clause is specified
    or implied at a group level, it applies only to each elementary item in the group"; 13.18.52.4 GR 1-3; 13.18.55.4
    GR 1) and the storage areas the entries share."""

    def __init__(self, entries: list[_Entry], shared_record_areas: Iterable[Iterable[str]],
                 currency: frozenset[str] = frozenset(), float_defaults: Mapping[str, frozenset[str]] | None = None) -> None:
        self.entries = entries
        self.currency = currency
        self.float_defaults = float_defaults or {}
        n = len(entries)
        self.parent: list[int | None] = [None] * n
        self.kids: list[list[int]] = [[] for _ in range(n)]
        stack: list[int] = []
        for i, e in enumerate(entries):
            if e.level == 88:
                continue  # a condition-name holds no storage of its own
            if not 1 <= e.level <= 49:
                stack = []  # 66, 77 and 78 are no group's items, and end the record before them
                continue
            while stack and entries[stack[-1]].level >= e.level:
                stack.pop()
            if stack:
                self.parent[i] = stack[-1]
                self.kids[stack[-1]].append(i)
            stack.append(i)
        self.usage: list[str | None] = [None] * n
        self.sign: list[str | None] = [None] * n
        self.sign_position: list[str | None] = [None] * n
        self.is_global = [False] * n
        self.synchronized = [False] * n
        self.typed_group = [False] * n
        self.strong = [False] * n  # strongly typed: described by a type with the STRONG phrase, or held by such an item
        self.declaration = [False] * n  # a type declaration, or an entry of one
        for i, e in enumerate(entries):  # a parent precedes its items
            p = self.parent[i]
            # A bit or national group, or a group within one (§2002:13.14.3 GR1, GR2 imply the GROUP-USAGE of its
            # container), "is treated as though it were an elementary data item" (§2002:13.16.27.3 GR1b, GR2b).
            self.typed_group[i] = bool(self.kids[i]) and (e.group_usage is not None or (p is not None and self.typed_group[p]))
            self.strong[i] = e.strong or (p is not None and self.strong[p])
            self.declaration[i] = e.typedef or (p is not None and self.declaration[p])
            self.usage[i] = e.group_usage or e.usage or (self.usage[p] if p is not None else None)
            self.sign[i] = e.sign or (self.sign[p] if p is not None else None)
            self.sign_position[i] = e.sign_position or (self.sign_position[p] if p is not None else None)
            self.is_global[i] = e.is_global or (p is not None and self.is_global[p])  # a GLOBAL group makes its items global
            self.synchronized[i] = e.synchronized or (p is not None and self.synchronized[p])
        self.storage = [self._own_storage(i) for i in range(n)]
        for i in range(n - 1, -1, -1):  # an item follows its group
            for k in self.kids[i]:
                self.storage[i] |= self.storage[k]
        self.shared: list[set[str]] = [set() for _ in range(n)]
        self._share(shared_record_areas)

    def is_group(self, i: int) -> bool:
        return bool(self.kids[i])

    def compared_classes(self, i: int) -> set[str] | None:
        """What a comparison of entry `i` compares: what a DISPLAY of it shows, but for a strongly-typed group the class of each
        elementary item, since "each elementary item of the first operand is compared with the corresponding elementary item of
        the second operand, in accordance with the rules for comparison of elementary items" (§2023:8.8.4.2.12 p2)."""
        if not (self.strong[i] and self.is_group(i)):
            return self.display_classes(i)
        return {self.elementary_class(j) for j in self._subtree(i) if not self.kids[j] and self.entries[j].level not in (66, 88)}

    def holders(self, i: int) -> frozenset[str]:
        """The names of the groups that hold entry `i`: what a qualifier, `A OF G`, can name for it (§1985:IV.4.2)."""
        names: set[str] = set()
        j = self.parent[i]
        while j is not None:
            if self.entries[j].name is not None:
                names.add(self.entries[j].name)
            j = self.parent[j]
        return frozenset(names)

    def elementary_class(self, i: int) -> str:
        """The class of entry `i` as an elementary item, with the usage and SIGN clause its groups pass to it."""
        e = self.entries[i]
        if e.screen:
            return SCREEN_CLASS
        if e.renames or e.level in (66, 78):
            return UNKNOWN_CLASS
        if e.constant is not None:
            return e.constant
        usage = self.usage[i]
        if e.picture is None:
            if usage not in (None, _USAGE_DISPLAY):
                return usage
            # "An elementary data item described with a VALUE clause containing an alphanumeric literal, and without a
            # PICTURE clause" is alphanumeric (§2002:8.5.2.2 GR2)
            return ALPHANUMERIC_CLASS if e.value_class == ALPHANUMERIC_CLASS else UNKNOWN_CLASS
        pic = picture_class(e.picture, self.currency)
        if usage == NATIONAL_CLASS and pic == NUMERIC_DISPLAY_CLASS and not e.blank_when_zero:
            return NUMERIC_NATIONAL_CLASS
        if usage == NATIONAL_CLASS or pic == NATIONAL_CLASS:
            return NATIONAL_CLASS
        if usage not in (None, _USAGE_DISPLAY):
            return usage
        if pic == NUMERIC_DISPLAY_CLASS and ("S" in e.picture.upper() and self.sign[i] != "separate" or e.sum_counter):
            return NUMERIC_SIGNED_CLASS  # "a compiler-generated numeric data item with an operational sign" (§1985:XIII.3.19.4 GR1)
        if pic == NUMERIC_DISPLAY_CLASS and e.blank_when_zero:
            # "When the BLANK WHEN ZERO clause is used for an item whose PICTURE is numeric, the category of the item is
            # considered to be numeric edited" (§1985:VI.5.4.4 GR2; in 2023 "the BLANK WHEN ZERO clause defines the item as
            # numeric-edited", §2023:13.18.8.4 GR2): its display form is fixed
            return NUMERIC_EDITED_CLASS
        return pic

    def _interchange_format(self, i: int) -> str | None:
        """The usage, FLOAT-BINARY or FLOAT-DECIMAL, of an elementary item whose bytes the standard fixes: "a floating-point data item in
        64-bit basic binary interchange format" of ISO/IEC 60559 (§2023:13.18.60.4 GR14 to GR18; §2014:13.18.60.4 GR13 to GR17) whose
        entry, group or OPTIONS paragraph says its byte order (§2023:13.18.60.4 GR19) and, for a decimal one, its encoding (GR20).
        Where none says them the implementor does (§2023:11.9.8.3 SR1, §2023:11.9.9.3 SR3, SR6)."""
        held = next((self.entries[a] for a in self.lineage(i) if self.entries[a].usage_word), None)
        if self.kids[i] or held is None or not (m := re.match(r"(FLOAT-BINARY|FLOAT-DECIMAL)-", held.usage_word or "")):
            return None
        said = held.usage_phrases, self.float_defaults.get(m.group(1), frozenset())
        needed = (_ENDIANNESS,) if m.group(1) == "FLOAT-BINARY" else (_ENDIANNESS, _ENCODING)
        return m.group(1) if all(any(phrases & kind for phrases in said) for kind in needed) else None

    def interchanged(self, i: int) -> str | None:
        """`_interchange_format` of an item whose place in its record the standard fixes too: each other item of the record has a
        representation the standard gives, and none is SYNCHRONIZED, a clause that can add positions of the implementor's."""
        usage = self._interchange_format(i)
        if usage is None:
            return None
        record = [j for j in self._subtree(self.lineage(i)[-1]) if not self.kids[j] and self.entries[j].level not in (66, 88)]
        fixed = all(not self.synchronized[j] and not self.entries[j].described_by
                    and (self.elementary_class(j) in _PORTABLE_STORAGE or self._interchange_format(j)) for j in record)
        return usage if fixed else None

    def _own_storage(self, i: int) -> set[str]:
        """The descriptions of the storage entry `i` holds itself whose representation is the implementor's."""
        if self.entries[i].level == 88 or self.kids[i]:
            return set()
        cls = self.elementary_class(i)
        found = set() if cls in _PORTABLE_STORAGE else {f"a {cls} item"}
        if self.synchronized[i]:
            found.add(_SYNCHRONIZED_STORAGE)
        return found

    def _subtree(self, i: int) -> list[int]:
        out, todo = [], [i]
        while todo:
            j = todo.pop()
            out.append(j)
            todo.extend(self.kids[j])
        return out

    def _share(self, shared_record_areas: Iterable[Iterable[str]]) -> None:
        """Mark every item whose storage another entry also describes with that entry's storage: a REDEFINES (ISO
        13.18.44.4 GR 2 "When the same storage area is defined by more than one data description entry, the
        data-name associated with any of those data description entries may be used to reference that storage
        area"), the level-1 records of one FD or SD (13.18.33.4 GR 3) and the files of one SAME RECORD AREA clause
        (12.4.6.4.4 GR 2)."""
        entries = self.entries
        root = list(range(len(entries)))

        def find(x: int) -> int:
            while root[x] != x:
                root[x] = root[root[x]]
                x = root[x]
            return x

        for i, e in enumerate(entries):
            if e.redefines is None:
                continue
            for j in range(i - 1, -1, -1):  # the redefined entry: the last earlier entry at this level
                o = entries[j]
                if o.level == 88 or (1 <= o.level <= 49 and o.level > e.level):
                    continue
                if o.level == e.level and o.name == e.redefines:
                    root[find(i)] = find(j)
                elif o.level == e.level and o.redefines == e.redefines:
                    continue  # an earlier redefinition of the same area
                break
        file_root: dict[str, str] = {}

        def file_of(name: str) -> str:
            while file_root.get(name, name) != name:
                name = file_root[name]
            return name

        for files in shared_record_areas:
            names = [f.upper() for f in files]
            for other in names[1:]:
                if file_of(other) != file_of(names[0]):
                    file_root[file_of(other)] = file_of(names[0])
        first_record: dict[str, int] = {}
        for i, e in enumerate(entries):
            if e.level == 1 and e.record_area is not None:
                area = file_of(e.record_area)
                if area in first_record:
                    root[find(i)] = find(first_record[area])
                else:
                    first_record[area] = i
        areas: dict[int, list[int]] = {}
        for i in range(len(entries)):
            areas.setdefault(find(i), []).append(i)
        self.area = [find(i) for i in range(len(entries))]
        self.area_shared = [len(areas[self.area[i]]) > 1 for i in range(len(entries))]
        for members in areas.values():
            for m in members:
                others = set().union(*(self.storage[o] for o in members if o != m))
                for j in self._subtree(m):
                    self.shared[j] |= {_SHARING + d for d in others}
        for i in range(len(entries) - 1, -1, -1):  # a group shows the storage its items share
            for k in self.kids[i]:
                self.shared[i] |= self.shared[k]

    def _renamed(self, before: int, name: str | None) -> int | None:
        """The entry `name` names in the record above entry `before`: the last earlier one of that name."""
        for j in range(before - 1, -1, -1):
            if self.entries[j].name == name and 1 <= self.entries[j].level <= 49:
                return j
        return None

    def _renamed_classes(self, i: int) -> set[str]:
        """What a DISPLAY of the 66-level entry `i` shows: without THRU "all of the data attributes of data-name-2
        become the data attributes for data-name-1", with it a group holding the elementary items from data-name-2
        through data-name-3 (§1985:VI.5.11.4 GR2, GR1), so what that storage holds."""
        e = self.entries[i]
        first = self._renamed(i, e.rename_from)
        if first is None:
            return {UNKNOWN_CLASS}
        if e.rename_thru is None:
            return self.display_classes(first) or {UNKNOWN_CLASS}
        span = self.renamed_span(i)
        if span is None:
            return {UNKNOWN_CLASS}
        held = set().union(*(self._own_storage(k) for k in span))
        return {_HOLDING + d for d in held} or {ALPHANUMERIC_CLASS}

    def renamed_span(self, i: int) -> list[int] | None:
        """The entries the storage of the 66-level entry `i` covers: with THRU every entry from data-name-2 through
        data-name-3 and the items data-name-3 holds (§1985:VI.5.11.4 GR1), without it data-name-2 and the items it holds
        (GR2); None when a name it renames is not in the record above it."""
        e = self.entries[i]
        first = self._renamed(i, e.rename_from)
        if first is None:
            return None
        if e.rename_thru is None:
            return sorted(self._subtree(first))
        last = self._renamed(i, e.rename_thru)
        if last is None:
            return None
        end = last
        while end + 1 < len(self.entries) and (self.entries[end + 1].level == 88 or
                                               self.entries[end + 1].level > self.entries[last].level
                                               and self.entries[end + 1].level <= 49):
            end += 1
        return list(range(first, end + 1))

    def lineage(self, i: int) -> list[int]:
        """Entry `i` and the groups that hold it, innermost first."""
        out = [i]
        while self.parent[out[-1]] is not None:
            out.append(self.parent[out[-1]])
        return out

    def may_overlap(self, i: int, j: int) -> bool:
        """May the storage of entries `i` and `j`, two different entries, share a part: one holds the other, or each is
        (or is held by) one of two entries that describe one storage area (`_share`: REDEFINES, a file's records, SAME
        RECORD AREA). Read from the declarations, without the sizes of the items, so two redefinitions of one area may
        overlap whatever their offsets."""
        if i == j:
            return False
        a, b = self.lineage(i), self.lineage(j)
        if i in b or j in a:
            return True
        areas = {self.area[x]: x for x in a if self.area_shared[x]}
        return any(self.area[y] in areas and areas[self.area[y]] != y for y in b if self.area_shared[y])

    def display_classes(self, i: int) -> set[str] | None:
        """What a DISPLAY of entry `i` shows: its class, or for a group (ISO 13.18.29.4 GR 3: alphanumeric unless a
        GROUP-USAGE clause applies) what its storage holds; with what the storage it shares holds. A screen item, a group
        too, is of the one class of its own. None for a condition-name."""
        e = self.entries[i]
        if e.level == 88:
            return None
        if e.screen:
            return {SCREEN_CLASS}
        if e.level == 66:
            return self._renamed_classes(i)
        if self.is_group(i):
            if e.group_usage is not None:
                found = {e.group_usage}
            elif self.storage[i]:
                found = {_HOLDING + d for d in self.storage[i]}
            else:
                found = {ALPHANUMERIC_CLASS}
        else:
            found = {self.elementary_class(i)}
        return found | self.shared[i]


def data_classes(tokens: list[Token], shared_record_areas: Iterable[Iterable[str]] = (),
                 currency: frozenset[str] = frozenset()) -> dict[str, set[str]]:
    """`{data-name -> what a DISPLAY of each entry declaring it shows}` for one data division's tokens (COPY already
    expanded, the header excluded); `shared_record_areas` are the file-names of its unit's SAME RECORD AREA clauses and `currency` the symbols its
    CURRENCY SIGN clause names (`currency_symbols`), which are no picture symbols of their own.

    An elementary item's class comes from its PICTURE and from its own USAGE and SIGN clauses or those its groups
    pass to it; a signed numeric display item no SIGN SEPARATE clause applies to is classed apart, because its sign is
    the implementor's. A group is alphanumeric unless a GROUP-USAGE clause applies, and a DISPLAY of it shows its
    items' storage, so it is judged by what it holds. An item sharing storage (REDEFINES, a file's records, SAME
    RECORD AREA) is also judged by what the other descriptions of that storage hold. An index-name has a class of its own. A
    name declared twice keeps the classes of both, so an unqualified reference the lint cannot tie to one entry is
    judged by the worst of them."""
    classes: dict[str, set[str]] = {}
    for name, entries in data_class_entries(tokens, shared_record_areas, currency).items():
        classes[name] = set().union(*(found for _, found in entries))
    return classes


def data_class_entries(tokens: list[Token], shared_record_areas: Iterable[Iterable[str]] = (),
                       currency: frozenset[str] = frozenset(), compared: bool = False,
                       types: list[Token] = ()) -> dict[str, list[tuple[frozenset[str], set[str]]]]:
    """`{data-name -> (the groups that hold it, what a DISPLAY of it shows) of each entry declaring it}`: `data_classes`
    by entry, so a qualified reference (`NI OF G2`) is judged by the entry it names (§1985:IV.4.2) and not by every
    entry of that name. With `compared` what a comparison of it compares (`_Tree.compared_classes`). `types` as `_entries`'."""
    tree = _Tree(_entries(tokens, types=types), shared_record_areas, currency)
    entries: dict[str, list[tuple[frozenset[str], set[str]]]] = {}
    for i, e in enumerate(tree.entries):
        for idx in e.indexes:
            entries.setdefault(idx, []).append((tree.holders(i), {INDEX_NAME_CLASS}))
        found = tree.compared_classes(i) if compared else tree.display_classes(i)
        if e.name and found is not None:
            entries.setdefault(e.name, []).append((tree.holders(i), found))
    return entries


@dataclass(frozen=True)
class EditableItem:
    """A numeric display item a numeric-edited item can show character for character: the PICTURE of that edited item
    and whether the item is GLOBAL. An item with a BLANK WHEN ZERO clause is numeric-edited already (`_Tree.elementary_class`),
    never one of these."""

    picture: str
    is_global: bool


#: The classes of a numeric item whose VALUE a numeric-edited item shows: the display form of the last two is the
#: implementor's (§3.3), the value is not.
_EDITABLE_CLASSES = frozenset({NUMERIC_DISPLAY_CLASS, NUMERIC_SIGNED_CLASS, NUMERIC_COMPUTATIONAL_CLASS})
#: The numeric PICTUREs a value is read from: an optional `S`, then the digits with an optional `V` (group 2, 3), digits
#: scaled by `P` positions to the right of them (4, 5: `99PP`, an integer) or `P` positions between the assumed point and
#: the digits (6, 7: `VPP9`, a fraction).
_NUMERIC_PICTURE = re.compile(r"^(S)?(?:(9+)(?:V(9*))?|(9+)(P+)V?|V?(P+)(9+))$")


def edited_picture(picture: str, sign: str | None, position: str | None, operational: bool = False) -> str | None:
    """The numeric-edited PICTURE that shows the VALUE of an item of PICTURE `picture` as the item's own characters do:
    an unsigned item through zero suppression (`Z` positions and a final `9`, its decimal point shown as the insertion
    `.`; one digit and no decimal point through `X`, an alphanumeric item an integer moves to, §1985:VI.6.19.4 GR3e), an
    item with a SIGN SEPARATE clause through the fixed insertion sign `+` ahead of its digits (LEADING) or after them
    (TRAILING), the sign and the digits as the item holds them (a separate sign is "+" or "-", §1985:VI.5.12.4 GR6c), and
    a signed item whose sign is not separate (an `S` in the PICTURE, or `operational` for a sum counter, which has an
    operational sign, §1985:XIII.3.19.4 GR1) through the same `+` ahead of its digits: where the item keeps its sign is the
    implementor's, so what is shown is the value, its sign the sign character of a move to a numeric-edited item.
    A scaled item (`99PP`, `VPP9`) is shown by its value, the `P` positions being digit positions of the value that the
    item does not store: "the algebraic value of the data item is used rather than the actual character representation" in an
    elementary MOVE from it (§1985:VI.5.9.4 GR8, the symbol P). None for any other shape."""
    expanded = re.sub(r"([9P])\((\d+)\)", lambda m: m.group(1) * int(m.group(2)), picture.upper())
    m = _NUMERIC_PICTURE.match(expanded)
    if m is None or (sign == "separate" and m.group(1) is None):
        return None
    if m.group(2):
        integer, fraction = len(m.group(2)), len(m.group(3) or "")
    elif m.group(4):
        integer, fraction = len(m.group(4)) + len(m.group(5)), 0
    else:
        integer, fraction = 0, len(m.group(6)) + len(m.group(7))
    decimal = "." + "9" * fraction if fraction else ""
    if m.group(1) or operational:
        if sign != "separate" or position == "LEADING":
            return "+" + "9" * integer + decimal
        return "9" * integer + decimal + "+" if position == "TRAILING" else None
    if integer == 0:
        return decimal
    if integer == 1 and not fraction:
        return "X"
    # as many digit positions as the item has: one more would pass the 31 a numeric-edited item may hold (§2023:13.18.40.3
    # SR14) for a 9V9(30) item, and shows the same digits
    return "Z" * (integer - 1) + "9" + decimal


@dataclass(frozen=True)
class DataItem:
    """One data description entry a reference by name may mean: the names of the groups that hold it (what a qualifier,
    `A OF G`, can name, §1985:IV.4.2) and the edited item that shows it, None when no edited item does."""

    holders: frozenset[str]
    edited: EditableItem | None


def data_items(tokens: list[Token], procedure: list[Token] = ()) -> dict[str, list[DataItem]]:
    """`{data-name -> every entry of that name}` of the data division `tokens` (one source unit, COPY already expanded), in
    declaration order, each with the edited item that shows it as it shows its value (`edited_picture`) or None: items of
    usage display, or computational with a PICTURE (binary and packed; the float usages have none), with a PICTURE of `9`
    positions, an optional `V` (shown by an inserted `.`) and an optional `S`, and a sum counter; the items of a
    communication description entry (§1985:XIV.2.2.4) and a 66-level entry renaming one such item alone
    (§1985:VI.5.11.4 GR2), which a qualifier names by the groups of the item it renames. An item whose value may be read
    from bytes written through another description (`_StorageFlow`, over the statements of `procedure`) has none: its
    value is not portable, however it is shown."""
    tree = _Tree(_entries(tokens), ())
    unit = SourceUnit(data=tokens, procedure=list(procedure))
    flow = _StorageFlow(tree, [unit.procedure], _Files(unit, tree))
    _settle(flow.transfers)
    foreign = flow.foreign
    found: dict[str, list[DataItem]] = {}

    def edited(i: int) -> EditableItem | None:
        e = tree.entries[i]
        if (e.level in (66, 88) or tree.is_group(i) or e.picture is None or i in foreign
                or tree.elementary_class(i) not in _EDITABLE_CLASSES):
            return None
        pic = edited_picture(e.picture, tree.sign[i], tree.sign_position[i], e.sum_counter)
        return None if pic is None else EditableItem(pic, tree.is_global[i])

    for i, e in enumerate(tree.entries):
        if e.name is None or e.level == 88:
            continue
        if e.level == 66:
            target = tree._renamed(i, e.rename_from) if e.rename_thru is None else None
            found.setdefault(e.name, []).append(
                DataItem(tree.holders(target) if target is not None else frozenset(), edited(target) if target is not None else None))
        else:
            found.setdefault(e.name, []).append(DataItem(tree.holders(i), edited(i)))
    return found


def editable_items(tokens: list[Token], procedure: list[Token] = ()) -> dict[str, EditableItem | None]:
    """`{data-name -> its edited form}` of the names of the data division `tokens` that a numeric-edited item shows as the
    item shows its value (`data_items`). A name declared twice, in two forms or one of them none an edited item shows,
    maps to None, so a reference to it that no qualifier settles is never guessed."""
    out: dict[str, EditableItem | None] = {}
    for name, items in data_items(tokens, procedure).items():
        forms = {x.edited for x in items}
        if forms != {None}:
            out[name] = next(iter(forms)) if len(forms) == 1 else None
    return out


def global_names(tokens: list[Token]) -> set[str]:
    """The data-names of the data division `tokens` (one source unit, COPY already expanded) that are global, in any form:
    an entry with a GLOBAL clause and every item a GLOBAL group holds; each "may be referenced in the program in which it
    is declared or in any programs which are directly or indirectly contained within that program" (§1985:X.1.3.8.2)."""
    tree = _Tree(_entries(tokens), ())
    return {e.name for i, e in enumerate(tree.entries) if e.name is not None and tree.is_global[i]}


# ── storage written another way ──────────────────────────────────────────────────────────────────────────────────────

#: The words that end a list of receiving operands besides a statement (`_DISPLAY_STOP`): the phrases that follow the
#: operands of the input-output and INSPECT statements.
_OPERANDS_END = frozenset({"INVALID", "FROM", "INTO", "BY", "TALLYING", "REPLACING", "CONVERTING", "BEFORE", "AFTER",
                           "KEY", "NEXT", "RECORD", "TO", "GIVING", "CORRESPONDING", "CORR"})
#: The words of `_DISPLAY_STOP` that are phrases of a statement, not the start of the next one.
_PHRASE_WORDS = frozenset({"UPON", "WITH", "NO", "ON", "NOT", "AT", "LINE", "COLUMN", "COL", "WHEN", "FINALLY", "THEN", "OTHER",
                           "ALSO", "INVALID"})


@dataclass(frozen=True)
class _Operand:
    """An identifier in a procedure division: its data-name, the qualifiers written after it, whether it is reference
    modified, its token and the index past it."""

    name: str
    qualifiers: tuple[str, ...]
    refmod: bool
    token: Token
    end: int


def _operand(tokens: list[Token], j: int) -> _Operand | None:
    """The identifier at `tokens[j]`, or None when no user word is there."""
    if j >= len(tokens) or tokens[j].kind != WORD:
        return None
    t = tokens[j]
    if t.upper in _DISPLAY_STOP or t.upper in _OPERANDS_END or t.upper.startswith("END-") or t.upper in _FIGURATIVES:
        return None
    k = j + 1
    qualifiers: list[str] = []
    while k + 1 < len(tokens) and tokens[k].upper in ("OF", "IN") and tokens[k + 1].kind == WORD:
        qualifiers.append(tokens[k + 1].upper)
        k += 2
    k, refmod = skip_parens(tokens, k)
    return _Operand(t.upper, tuple(qualifiers), refmod, t, k)


def _operand_list(tokens: list[Token], j: int) -> list[_Operand]:
    """The identifiers from `tokens[j]` to the first token that begins none (a phrase, a statement, a period)."""
    found: list[_Operand] = []
    while (op := _operand(tokens, j)) is not None:
        found.append(op)
        j = op.end
        while j < len(tokens) and tokens[j].kind == PUNCT and tokens[j].text == ",":
            j += 1
    return found


def _statement_words(tokens: list[Token], j: int) -> list[str | None]:
    """The words of the statement whose verb is `tokens[j]`, to the period or the next statement's verb (None for a
    token that is no word)."""
    k = j + 1
    while k < len(tokens) and tokens[k].kind not in (PERIOD, DIRECTIVE) and not (
            tokens[k].kind == WORD and tokens[k].upper in _DISPLAY_STOP and tokens[k].upper not in _PHRASE_WORDS):
        k += 1
    return [x.upper if x.kind == WORD else None for x in tokens[j:k]]


@dataclass(frozen=True)
class _Cell:
    """One elementary item in a layout (`_StorageFlow.layout`): the view of the storage it stands in, the run that holds it, and
    the first position and the size it takes there. The items of a table that is one opaque cell share its run; `inner` numbers
    them, so two such tables of one description pair item with item."""

    entry: int
    view: int
    run: int
    at: int
    size: int
    inner: int = 0


#: A run of a layout: what its positions hold, and how many there are. Items of one kind of character that follow one another make one
#: run, for "The number of bytes used in the memory of the computer to represent characters in the national coded character set
#: shall be the same for all characters in that coded character set" (§2002:8.1.1 GR2); every other item is a run of its own, whose
#: kind is its whole description.
_Run = tuple[object, int]


@dataclass(frozen=True)
class _Layout:
    """The storage of some entries: its views, each the runs from the first byte (one view, and one for each REDEFINES entry
    inside), and the cells its elementary items take in them. `fill` is the kind of the spaces a copy to longer storage puts after
    its last run: alphanumeric ones for a group (§1985:VI.6.19.4 GR5), and national ones for the national record of a file that a
    SORT or MERGE reads (§2002:14.8.23.3 GR2)."""

    views: list[list[_Run]]
    cells: list[_Cell]
    fill: object = ALPHANUMERIC_CLASS

    def beyond(self, cell: _Cell, other: "_Layout") -> bool:
        """Whether `other`, another description of the storage this layout begins, ends in the same representation before `cell` ends:
        what is beyond its end no store through it changes."""
        mine = self.views[cell.view]
        return all(theirs and len(theirs) <= cell.run + 1 and theirs[:-1] == mine[:len(theirs) - 1]
                   and theirs[-1][0] == mine[len(theirs) - 1][0] and theirs[-1][1] <= mine[len(theirs) - 1][1]
                   for theirs in other.views)

    def filled(self, cell: _Cell, other: "_Layout") -> bool:
        """Whether a copy of `other` to this storage gives `cell` nothing but spaces of its own representation: `other` ends before
        it, in a run of the kind of those spaces, and the storage has the same runs up to that end."""
        mine = self.views[cell.view]
        return any(theirs and len(theirs) == cell.run + 1 and theirs[:-1] == mine[:cell.run]
                   and theirs[-1][0] == mine[cell.run][0] == other.fill and theirs[-1][1] <= cell.at for theirs in other.views)

    def alike(self, cell: _Cell, other: "_Layout") -> list[_Cell]:
        """The cells of `other` that hold the storage of this layout's `cell` in the same representation, both beginning at one
        byte: a view of `other` has the same runs before it and a run of the same kind that covers it. An opaque run gives the one
        item in the same place of it, a run of characters every item that shares a position with the cell."""
        mine = self.views[cell.view]
        kind = mine[cell.run][0]
        found: list[_Cell] = []
        for v, theirs in enumerate(other.views):
            if len(theirs) <= cell.run or theirs[:cell.run] != mine[:cell.run] or theirs[cell.run][0] != kind:
                continue
            if cell.at + cell.size <= theirs[cell.run][1] or cell.run == len(theirs) - 1 and kind == other.fill:
                found += [c for c in other.cells if c.view == v and c.run == cell.run and c.inner == cell.inner
                          and c.at < cell.at + cell.size and cell.at < c.at + c.size]
        return found


@dataclass(frozen=True)
class _Transfer:
    """A copy of bytes with no conversion into the storage of `target` (a flow and the entries it names): from the
    storage of `source`, or from characters no description holds (None: a literal, a figurative constant, an ACCEPT, an
    INSPECT). `whole` when the source's bytes fill the target from its first byte, so an item of the target that the source holds
    in the same place and the same representation (`_Layout.alike`) keeps its value; `into` is why an item of the target whose
    representation is the implementor's then holds another description's bytes, `out` why any item of the target holds bytes of
    such an item. `of_file` when a SORT or MERGE copies the record of a file, which it fills by the rule of its own; `shared` when
    the source is another description of the target's storage, which copies nothing and fills nothing."""

    source: tuple["_StorageFlow", tuple[int, ...]] | None
    target: tuple["_StorageFlow", tuple[int, ...]]
    into: str
    out: str
    whole: bool = True
    of_file: bool = False
    shared: bool = False


#: Why a statement's move writes characters with no conversion.
_NO_CONVERSION = "(§1985:VI.6.19.4 GR5; §2023:14.9.25.4 GR4)"


class _Names:
    """What the names of a procedure division stand for among the entries of one data division (`_Tree`). Without
    `declarations` a name is none of a type declaration's, which "has no storage associated with it" (§2014:13.18.58.3 GR2):
    the entries are then those of the items the TYPE clauses describe."""

    def __init__(self, tree: _Tree, declarations: bool = True) -> None:
        self.tree = tree
        self.by_name: dict[str, list[int]] = {}
        for i, e in enumerate(tree.entries):
            if e.name is not None and e.level != 88 and (declarations or not tree.declaration[i]):
                self.by_name.setdefault(e.name, []).append(i)

    def named(self, op: "_Operand | int") -> list[int]:
        """The entries of `op`'s name its qualifiers settle, or every entry of that name; `op` itself when it is an entry."""
        if isinstance(op, int):
            return [op]
        named = self.by_name.get(op.name, [])
        if op.qualifiers:
            named = [i for i in named if set(op.qualifiers) <= self.tree.holders(i)] or named
        return named

    def storage(self, op: "_Operand | int") -> list[int]:
        """The entries whose storage `op` names: its own, a 66-level entry's the entries it covers."""
        out: list[int] = []
        for i in self.named(op):
            out.extend(self.tree.renamed_span(i) or [] if self.tree.entries[i].level == 66 else [i])
        return out

    def overlaps(self, tokens: list[Token]) -> list[PortabilityIssue]:
        """The MOVE statements of `tokens` (one procedure division) whose sender and a receiver may share storage and are
        not one entry: "the result of the execution of such a statement is undefined" (§1985:VI.6.4.5)."""
        issues: list[PortabilityIssue] = []
        for j, t in enumerate(tokens):
            if not (t.kind == WORD and t.upper == "MOVE"):
                continue
            words = _statement_words(tokens, j)
            sender = _operand(tokens, j + 1)
            if sender is None or "TO" not in words or sender.end != j + words.index("TO"):
                continue
            sent = self.storage(sender)
            for r in _operand_list(tokens, sender.end + 1):
                if any(self.tree.may_overlap(s, x) for s in sent for x in self.storage(r)):
                    issues.append(PortabilityIssue(t.line, t.source, f"MOVE {sender.name} TO {r.name}",
                                                   "its operands share storage and are not one entry: the result is "
                                                   "undefined (§1985:VI.6.4.5; §2023:14.6.10 GR1)"))
        return issues


class _StorageFlow:
    """The entries of one data division (`_Tree`) whose value may be read from bytes another description wrote, and the
    MOVE statements whose operands share storage.

    An item whose representation is the implementor's (computational, binary, packed, a sign that is not separate:
    §1985:VI.5.14.4 GR3 "Each implementor specifies the precise effect of the USAGE IS BINARY clause upon the alignment
    and representation of the data item in the storage of the computer", GR4 the same of COMPUTATIONAL) has a portable
    value only while its own description writes it, and its bytes are portable nowhere else. So the flow follows bytes
    both ways through every copy that makes no conversion (a `_Transfer`), and one rule says which move of a statement
    (`_writes`) is one: a move with an operand whose bytes it takes as they are (`as_bytes`), a group above all, which "is
    treated exactly as if it were an alphanumeric to alphanumeric elementary move, except that there is no conversion of data"
    (§1985:VI.6.19.4 GR5). Every other move is between elementary items, a reference-modified one among them (§2002:8.4.2.3.3
    GR6), and stores by the receiver's description. The rule is the same for a MOVE, the implied move of a READ or RETURN INTO and
    of a WRITE, REWRITE or RELEASE FROM, a STRING, an UNSTRING, an INSPECT and a MOVE CORRESPONDING pair; the data of a
    device and the record of a RECORD VARYING file are bytes whatever takes them. A copy is also a CALL whose callee describes
    an argument (`storage_issues`)
    and another entry describing the same storage (REDEFINES, the records of one file, SAME RECORD AREA) that the program
    writes: by a VALUE clause, by naming an item of it, or, for a file's records, by reading the file. A copy into an item
    whose representation is the implementor's from another description makes its value foreign; a copy of such an item's
    bytes, or of a foreign item's, into any other description makes that item's value foreign too. An item both layouts hold in
    the same place and the same representation (`_Layout.alike`) keeps it (§1985:VI.5.14.4 GR8: "no conversion of the index data
    item takes place"), so only a foreign value passes over: the items of two like groups, or the national item at the head of two
    records of one file.
    An item in an interchange format of ISO/IEC 60559 whose byte order the program states (`_Tree.interchanged`) has the bytes the
    standard gives, so its value may be read from bytes the program wrote; and a binary one's bytes may be read, since a value has one
    representation there, where a decimal value can have several.
    INITIALIZE writes each elementary item by its own description, "as if a series of MOVE statements had been written,
    each of which has an elementary item as its receiving field" (§1985:VI.6.17.4 GR2), and so does a MOVE CORRESPONDING
    pair of two elementary items.

    A file with a FORMAT or CODE-SET clause whose records each have a SELECT WHEN clause gives each READ and WRITE one of
    them, "selected for use with the CODE-SET and FORMAT clauses" (§2002:13.16.49.3 GR3), so none of them holds another's
    bytes; a file with a FORMAT clause and no record is read by the description of the INTO operand
    (§2002:13.16.22.3 GR2), whose items "are restored to the same internal representation" (GR11).

    The statements are read in `procedures`, every procedure division of the compilation group, so a contained program's
    write of a GLOBAL group counts; a name the division does not declare is none of its storage. `_settle` carries the
    transfers to their fixed point."""

    def __init__(self, tree: _Tree, procedures: Iterable[list[Token]], files: "_Files") -> None:
        self.tree = tree
        self.files = files
        self.names = _Names(tree)
        self.by_name = self.names.by_name
        self.foreign: dict[int, str] = {}
        #: The items a foreign value holds the bytes of (None: another program's or a description this one does not hold).
        self.origins: dict[int, set[tuple[int, int] | None]] = {}
        self.transfers: list[_Transfer] = []
        self.receiving: set[int] = set()  # the id of each token naming the receiver of a transfer: a write, no read
        self.read_files: set[str] = set()
        procedures = [list(p) for p in procedures]
        for procedure in procedures:
            self._statements(procedure)
        self._areas({t.upper for p in procedures for t in p if t.kind == WORD})

    def representation(self, i: int) -> bool:
        """Is entry `i` an elementary item whose representation is the implementor's?"""
        e = self.tree.entries[i]
        return (e.level not in (66, 88) and not self.tree.is_group(i) and not e.described_by
                and self.tree.elementary_class(i) not in _PORTABLE_STORAGE)

    def _named(self, op: "_Operand | int") -> list[int]:
        return self.names.named(op)

    def storage(self, op: "_Operand | int") -> list[int]:
        return self.names.storage(op)

    def arrives_as_described(self, w: "_Write") -> bool:
        """Is `w` a move into a strongly-typed group from an item this division does not declare? The sender "shall be specified and
        be described as a group item of the same type" (§2023:14.9.25.3 SR2), so each item gets the value of one described as it is."""
        return (isinstance(w.sender, _Operand) and not self.by_name.get(w.sender.name) and self.is_group(w.receiver)
                and all(self.tree.strong[i] for i in self._named(w.receiver)))

    def is_group(self, op: "_Operand | int") -> bool:
        """Does `op` name a group, or a 66-level entry of more than one entry (a group item, §1985:VI.5.11.4 GR1)? A bit
        or national group is not one here: a statement treats it as an elementary item of its class (§2002:13.16.27.3
        GR1b, GR2b), so a MOVE to or from it converts, and its items sit where the standard places them."""
        return any((self.tree.is_group(i) and not self.tree.typed_group[i]) or (self.tree.entries[i].level == 66 and len(self.tree.renamed_span(i) or []) > 1)
                   for i in self._named(op))

    def as_bytes(self, op: "_Operand | int") -> bool:
        """Does a move take the bytes of `op` as they are, or fill it with bytes: a group, reference modified or not, or a
        reference-modified item whose characters show the implementor's representation (an operational sign that is not
        separate)? Any other reference-modified item is an elementary one of its own class: "as if it were redefined as a data item
        of class and category national" when its usage is national, else alphanumeric (§2002:8.4.2.3.3 GR2, GR3), a boolean one
        boolean (GR6)."""
        if self.is_group(op):
            return True
        return isinstance(op, _Operand) and op.refmod and any(
            self.representation(i) and not self.tree.typed_group[i] and self.kind(i) not in (NATIONAL_CLASS,)
            and self.tree.elementary_class(i) != BOOLEAN_CLASS for i in self.storage(op))

    def kind(self, i: int) -> str | None:
        """The characters the elementary item `i` holds position by position, alphanumeric or national ones, or None for an item
        whose representation is the implementor's as a whole."""
        e, cls = self.tree.entries[i], self.tree.elementary_class(i)
        if self.tree.synchronized[i]:
            return None
        if cls in _PORTABLE_STORAGE or cls == BOOLEAN_CLASS and self.tree.usage[i] in (None, _USAGE_DISPLAY):
            return ALPHANUMERIC_CLASS   # "Each boolean character may be represented in storage as a bit, an alphanumeric
            # character, or a national character" (§2002:4, 4.20), by its usage
        signed = "S" in (e.picture or "").upper() and self.tree.sign[i] != "separate"
        return NATIONAL_CLASS if cls == NATIONAL_CLASS or cls == NUMERIC_NATIONAL_CLASS and not signed else None

    def value_read(self, op: _Operand) -> tuple[int, str] | None:
        """The entry and why the value a reference `op` to an elementary item reads may be another description's
        bytes, or None."""
        if self.is_group(op):
            return None
        return next(((i, self.foreign[i]) for i in self.storage(op) if i in self.foreign), None)

    def layout(self, roots: Iterable[int], of_file: bool = False) -> _Layout:
        """The storage of `roots`, in order (`_Layout`). An item of characters takes the positions its PICTURE counts; any other item
        is one opaque cell, and what decides its bytes is its PICTURE (repetitions written out), usage, SIGN and SYNCHRONIZED
        clauses and BLANK WHEN ZERO. A table of a fixed number of occurrences that holds characters of one kind takes that many
        times its positions; any other table is one opaque cell, of its OCCURS clause and all it holds. `of_file` when a SORT or
        MERGE takes the records of a file, whose `_Layout.fill` is the national space for a national item or group."""
        tree, roots = self.tree, list(roots)
        held = set(roots)
        whole = NATIONAL_CLASS if len(roots) == 1 and tree.entries[roots[0]].group_usage == NATIONAL_CLASS else (
            self.kind(roots[0]) if len(roots) == 1 and not tree.kids[roots[0]] else None)
        fill = NATIONAL_CLASS if of_file and whole == NATIONAL_CLASS else ALPHANUMERIC_CLASS
        views: list[list[_Run]] = [[]]
        cells: list[_Cell] = []

        def usage(j: int) -> str | None:  # COMP abbreviates COMPUTATIONAL, COMP-n COMPUTATIONAL-n
            word = next((tree.entries[a].usage_word for a in tree.lineage(j) if tree.entries[a].usage_word), None)
            return re.sub(r"^COMP(?=-|$)", "COMPUTATIONAL", word) if word else None

        def add(view: int, kind: object, size: int) -> tuple[int, int]:
            runs = views[view]
            if runs and runs[-1][0] == kind and kind in (ALPHANUMERIC_CLASS, NATIONAL_CLASS):
                runs[-1] = (kind, runs[-1][1] + size)
                return len(runs) - 1, runs[-1][1] - size
            runs.append((kind, size))
            return len(runs) - 1, 0

        def item(j: int) -> _Run:
            """What the elementary item `j` holds, one occurrence of it: a kind of character and a size, or its description and 1."""
            kind, size = self.kind(j), _positions(tree, j)
            if kind is not None and size is not None:
                return kind, size
            e = tree.entries[j]
            return ((_written_out(e.picture or ""), usage(j), tree.sign[j], tree.sign_position[j], tree.synchronized[j],
                     e.blank_when_zero, tree.elementary_class(j)), 1)

        def flat(j: int) -> list[tuple[int, _Run]] | None:
            """The items under `j` in order with what each holds, or None when a REDEFINES entry or a table stands among them."""
            out: list[tuple[int, _Run]] = []
            for k in tree.kids[j] or [j]:
                if k != j and (tree.entries[k].redefines or tree.entries[k].occurs):
                    return None
                below = flat(k) if tree.kids[k] else [(k, item(k))]
                if below is None:
                    return None
                out += below
            return out

        def described(j: int) -> tuple:
            """The whole description of a table: the OCCURS clause and what each entry under it holds."""
            e = tree.entries[j]
            return (e.occurs, bool(e.redefines), *(described(k) for k in tree.kids[j])) if tree.kids[j] else (
                e.occurs, bool(e.redefines), item(j))

        def table(j: int, view: int) -> None:
            occurs, inside = tree.entries[j].occurs, flat(j)
            if len(occurs) == 1 and occurs[0].isdigit() and inside is not None and len({r[0] for _, r in inside}) == 1 \
                    and inside[0][1][0] in (ALPHANUMERIC_CLASS, NATIONAL_CLASS):
                stride = sum(r[1] for _, r in inside)
                run, at = add(view, inside[0][1][0], stride * int(occurs[0]))
                for k, (_, size) in inside:  # from its first occurrence to its last
                    cells.append(_Cell(k, view, run, at, stride * (int(occurs[0]) - 1) + size))
                    at += size
                return
            run, _ = add(view, described(j), 1)
            leaves = sorted(k for k in tree._subtree(j) if not tree.kids[k] and tree.entries[k].level not in (66, 88))
            cells.extend(_Cell(k, view, run, 0, 1, n) for n, k in enumerate(leaves))

        def walk(j: int, view: int, root: bool) -> None:
            if tree.entries[j].level in (66, 88):
                return
            if tree.entries[j].occurs and not root:
                table(j, view)
            elif tree.kids[j]:
                begins: dict[str | None, list[_Run]] = {}
                for k in tree.kids[j]:
                    over = tree.entries[k].redefines
                    if over is not None and over in begins:   # another view of the same storage, from the same byte
                        views.append(list(begins[over]))
                        begins[tree.entries[k].name] = list(begins[over])
                        walk(k, len(views) - 1, False)
                        continue
                    begins[tree.entries[k].name] = list(views[view])
                    walk(k, view, False)
            else:
                kind, size = item(j)
                run, at = add(view, kind, size)
                cells.append(_Cell(j, view, run, at, size))

        for r in roots:
            if not any(a in held for a in tree.lineage(r)[1:]):
                walk(r, 0, True)
        return _Layout(views, cells, fill)

    def _mark(self, i: int, why: str, origins: Iterable[tuple[int, int] | None] = (None,)) -> bool:
        """Mark entry `i` as holding a foreign value with bytes of `origins`; whether that says anything new."""
        known, self.foreign[i] = self.origins.setdefault(i, set()), self.foreign.get(i, why)
        before = len(known)
        known.update(origins)
        return len(known) > before

    def sends(self, i: int) -> set[tuple[int, int] | None]:
        """The items whose own representation a copy of the bytes of entry `i` passes on: the ones its foreign value holds, and itself
        where the standard does not fix its bytes."""
        own = self.representation(i) and self.tree.interchanged(i) != "FLOAT-BINARY" or self.tree.synchronized[i]
        return self.origins.get(i, set()) | ({(id(self), i)} if own else set())

    def _transfer(self, source: Iterable[int] | None, target: Iterable[int], at: str, how: str, whole: bool = True,
                  of_file: bool = False, shared: bool = False) -> None:
        source, target = tuple(source or ()), tuple(target)
        if target:
            self.transfers.append(_Transfer(
                (self, source) if source else None, (self, target), f"{at} {how} {_NO_CONVERSION}",
                f"{at} copies into it, with no conversion, bytes of an item whose representation is the implementor's "
                f"{_NO_CONVERSION}", whole, of_file, shared))

    def _statements(self, tokens: list[Token]) -> None:
        """The transfers the moves of `tokens` make (`_writes`)."""
        self.read_files |= {tokens[j + 1].upper for j, t in enumerate(tokens[:-1])
                            if t.kind == WORD and t.upper in ("READ", "RETURN")}
        for w in _writes(tokens, self.files):
            if w.corresponding:
                self._corresponding(w)
            elif w.copies:
                operands = [x for x in (w.receiver, w.sender) if x is not None]
                copy = w.unconverted or any(self.as_bytes(x) for x in operands) and not self.arrives_as_described(w)
                if isinstance(w.receiver, _Operand) and (copy or not w.keeps):
                    self.receiving.add(id(w.receiver.token))  # it writes its receiver, whatever it held before
                if copy:
                    refmod = any(isinstance(x, _Operand) and x.refmod for x in operands)
                    self._transfer(self.storage(w.sender) if w.sender is not None else None, self.storage(w.receiver), w.at,
                                   w.how, w.whole and not refmod, w.statement is not None)

    def _corresponding(self, w: "_Write") -> None:
        """The transfers of MOVE CORRESPONDING: each pair of items of one name and the same qualifiers below the two
        groups, one of them a group, is a group move (§1985:VI.6.4.3 GR2: "at least one of the data items is an
        elementary data item"); a pair of elementary items converts."""
        if w.sender is None:
            return
        tree = self.tree
        if isinstance(w.receiver, _Operand):
            self.receiving.add(id(w.receiver.token))

        def paths(root: int) -> dict[tuple[str, ...], int]:
            found: dict[tuple[str, ...], int] = {}
            for j in tree._subtree(root):
                if j == root or tree.entries[j].level in (66, 88):
                    continue
                names = tuple(tree.entries[a].name for a in tree.lineage(j)[:tree.lineage(j).index(root)])
                if None not in names:
                    found[names] = j
            return found

        for s_root in self._named(w.sender):
            for r_root in self._named(w.receiver):
                theirs = paths(r_root)
                for path, s in paths(s_root).items():
                    r = theirs.get(path)
                    if r is not None and tree.is_group(s) != tree.is_group(r):
                        self._transfer([s], [r], w.at, w.how)

    def _areas(self, used: set[str]) -> None:
        """The transfers between the entries that describe one storage area (`_Tree._share`): from each one the program
        writes (a VALUE clause, a name it holds that a procedure division names, a READ of its file) to each other one, aligned at the
        area's first byte (§1985:VI.5.10.3 SR8 "Multiple redefinitions of the same character positions are permitted"; §1985:VI.5.3.4 GR3 "represent implicit redefinitions of the same area")."""
        tree = self.tree
        areas: dict[int, list[int]] = {}
        for i in range(len(tree.entries)):
            if tree.area_shared[i]:
                areas.setdefault(tree.area[i], []).append(i)
        for members in areas.values():
            for o in members:
                held = [tree.entries[j] for j in tree._subtree(o)]
                writer = next((f"the VALUE clause of {e.name or 'FILLER'}" for e in held if e.value), None) or next(
                    (f"the program names {e.name}" for e in held if e.name in used), None) or (
                    f"a READ of {tree.entries[o].record_area}" if tree.entries[o].record_area in self.read_files else None)
                if writer is None:
                    continue
                name = tree.entries[o].name or "FILLER"
                for m in members:
                    if m != o and not (tree.entries[o].selected and tree.entries[m].selected):
                        self._transfer([o], [m], f"{name} describes its storage too (REDEFINES, the records of one file, "
                                       f"SAME RECORD AREA) and {writer}", "writes it", shared=True)


def _carry(t: _Transfer) -> bool:
    """Apply one transfer to the foreign values of its target; whether it marked a new one."""
    flow, roots = t.target
    got = flow.layout(roots)
    if t.source is None:
        return any([flow._mark(c.entry, t.into) for c in got.cells if flow.representation(c.entry) and not flow.tree.interchanged(c.entry)])
    sflow, sroots = t.source
    sent = sflow.layout(sroots, t.of_file)
    changed = False
    others: list[_Cell] = []
    for c in got.cells:
        if t.shared and got.beyond(c, sent) or t.whole and not t.shared and got.filled(c, sent):
            continue
        twins = got.alike(c, sent) if t.whole else []
        if twins:
            passing = [sflow.foreign.get(s.entry) for s in twins]
            if None not in passing:
                changed |= flow._mark(c.entry, passing[0], set().union(*(sflow.origins[s.entry] for s in twins)))
        elif flow.representation(c.entry) and not flow.tree.interchanged(c.entry):
            changed |= flow._mark(c.entry, t.into)
        else:
            others.append(c)
    passed = set().union(*(sflow.sends(s.entry) for s in sent.cells if not (t.whole and sent.alike(s, got))))
    for c in others:
        # An item in an interchange format reads back the bytes its own description wrote.
        from_others = passed - {(id(flow), c.entry)} if flow.representation(c.entry) else passed
        if from_others:
            changed |= flow._mark(c.entry, t.out, from_others)
    return changed


def _settle(transfers: list[_Transfer]) -> None:
    """Carry `transfers` until none marks a new foreign value (a copy of a copy is followed however the statements are
    ordered: the flow is read from the text, not from one execution)."""
    while any([_carry(t) for t in transfers]):
        pass


def _call_operands(tokens: list[Token], j: int) -> list[tuple[_Operand, bool]]:
    """The identifiers of a USING phrase from `tokens[j]`, each with whether it is passed BY REFERENCE (the default;
    §1985:X.5.2.2 CALL format): a BY CONTENT or BY VALUE phrase holds until the next BY phrase."""
    found: list[tuple[_Operand, bool]] = []
    by_reference = True
    while j < len(tokens):
        w = tokens[j].upper if tokens[j].kind == WORD else None
        if w == "BY":
            j += 1
            continue
        if w in ("REFERENCE", "CONTENT", "VALUE"):
            by_reference = w == "REFERENCE"
            j += 1
            continue
        op = _operand(tokens, j)
        if op is None or op.name in ("RETURNING", "GIVING"):
            break
        found.append((op, by_reference))
        j = op.end
        while j < len(tokens) and tokens[j].kind == PUNCT and tokens[j].text == ",":
            j += 1
    return found


def _call_transfers(units: list[SourceUnit], flows: list[_StorageFlow]) -> list[_Transfer]:
    """The transfers of every CALL of a literal program-name that names a unit of the compilation group: each argument's
    storage to the callee's parameter in its place, and back again BY REFERENCE, where "the corresponding data item in the
    called program occupies the same storage area as the data item in the calling program" (§1985:X.5.2.4 GR13). A callee
    outside the compilation group describes nothing the lint can read."""
    by_name = {u.name: k for k, u in enumerate(units) if u.name is not None}
    found: list[_Transfer] = []
    for k, unit in enumerate(units):
        proc = unit.procedure
        for j, t in enumerate(proc):
            if not (t.kind == WORD and t.upper == "CALL" and j + 2 < len(proc) and proc[j + 1].kind == ALPHANUMERIC
                    and proc[j + 2].upper == "USING"):
                continue
            callee = by_name.get(proc[j + 1].text.strip("'\"").upper())
            params = units[callee].procedure if callee is not None else []
            if not params or params[0].upper != "USING":
                continue
            for (arg, by_reference), (param, _) in zip(_call_operands(proc, j + 3), _call_operands(params, 1)):
                mine, theirs = flows[k].storage(arg), flows[callee].storage(param)
                if not (mine and theirs):
                    continue
                at = f"the CALL at line {t.line}"
                pairs = [((flows[k], mine), (flows[callee], theirs))]
                if by_reference:
                    pairs.append(((flows[callee], theirs), (flows[k], mine)))
                for source, target in pairs:
                    found.append(_Transfer(
                        (source[0], tuple(source[1])), (target[0], tuple(target[1])),
                        f"{at} shares it with an entry that describes it another way {_NO_CONVERSION}",
                        f"{at} shares it with an item whose representation is the implementor's {_NO_CONVERSION}",
                        whole=not arg.refmod))
    return found


#: Why a reference is refused: an item whose representation is the implementor's, or any item holding such bytes.
_READ_FOREIGN = "an item whose representation is the implementor's, its value read from bytes written another way"
_HOLDS_FOREIGN = "an item holding bytes whose representation is the implementor's"


def storage_issues(tokens: list[Token]) -> list[PortabilityIssue]:
    """Every reference in the procedure divisions of `tokens` (a compilation group, COPY already expanded) the
    portability lint refuses because what it observes is not the standard's (§3.3): a reference reading an item whose
    value may be another description's bytes (`_StorageFlow`), however the program shows the value (a DISPLAY through an
    edited item, a comparison, a subscript, ORD), and a MOVE whose operands share storage. The receiver of a copy is
    written, not read, there. The bytes of an item a SAME AS or TYPE clause describes are not followed. A name a unit does
    not declare is judged by every unit's entries of it (a GLOBAL item of a
    container)."""
    units = source_units(tokens)
    procedures = [u.procedure for u in units]
    trees = [_Tree(_entries(u.data, described=False), same_record_areas(u.environment),
                   currency_symbols(configuration_environment(units, k)), u.float_defaults) for k, u in enumerate(units)]
    placed = [_Names(_Tree(_entries(u.data, types=u.types), same_record_areas(u.environment)), declarations=False)
              if any(e.described_by for e in t.entries) else _Names(t, declarations=False) for u, t in zip(units, trees)]
    flows = [_StorageFlow(tree, procedures, _Files(u, tree)) for u, tree in zip(units, trees)]
    _settle([t for f in flows for t in f.transfers] + _call_transfers(units, flows))
    receiving = set().union(*(f.receiving for f in flows))
    issues: list[PortabilityIssue] = []
    for unit, flow, names in zip(units, flows, placed):
        issues.extend(names.overlaps(unit.procedure))
        proc = unit.procedure
        for j, t in enumerate(proc):
            if (t.kind != WORD or (j > 0 and proc[j - 1].upper in ("OF", "IN")) or id(t) in receiving
                    or (j > 0 and proc[j - 1].upper == "SET" and _sets_attributes(_statement_words(proc, j - 1)))
                    or (op := _operand(proc, j)) is None):
                continue
            judges = [flow] if op.name in flow.by_name else [f for f in flows if op.name in f.by_name]
            found = next(((f, r) for f in judges if (r := f.value_read(op)) is not None), None)
            if found is not None:
                f, (i, why) = found
                what = _READ_FOREIGN if f.representation(i) else _HOLDS_FOREIGN
                issues.append(PortabilityIssue(t.line, t.source, op.name, f"{what}: {why} (§1985:VI.5.14.4 GR3, GR4; "
                                                                          f"§2023:13.18.60.4 GR4, GR6)"))
    return issues


# ── DISPLAY operands ─────────────────────────────────────────────────────────────────────────────────────────────────

#: Words that end a DISPLAY statement's operand list: its own phrases (ISO 14.9.11.2) and the statements and scope
#: words that can follow it.
_DISPLAY_STOP = frozenset({
    "UPON", "WITH", "NO", "END-DISPLAY", "ON", "NOT", "AT", "LINE", "COLUMN", "COL",
    "ACCEPT", "ADD", "ALLOCATE", "CALL", "CANCEL", "CLOSE", "COMMIT", "COMPUTE", "CONTINUE", "DELETE", "DISABLE",
    "DISPLAY", "DIVIDE", "ENABLE", "ENTER", "EVALUATE", "EXIT", "FREE", "GENERATE", "GO", "GOBACK", "IF",
    "INITIALIZE", "INITIATE", "INSPECT", "INVOKE", "MERGE", "MOVE", "MULTIPLY", "OPEN", "PERFORM", "PURGE", "RAISE",
    "READ", "RECEIVE", "RELEASE", "RESUME", "RETURN", "REWRITE", "ROLLBACK", "SEARCH", "SEND", "SET", "SORT", "START",
    "STOP", "STRING", "SUBTRACT", "SUPPRESS", "TERMINATE", "UNLOCK", "UNSTRING", "USE", "VALIDATE", "WRITE", "ELSE",
    "WHEN", "FINALLY", "THEN", "OTHER", "ALSO",
    "INVALID",   # INVALID KEY after a DISPLAY in the NOT INVALID KEY phrase before it
    "LOCK",      # LOCK after a DISPLAY in a WRITE statement's AT END-OF-PAGE phrase before it, as RETRY (`_is_retry_phrase`)
})
#: Figurative constants DISPLAY shows as their alphanumeric representation (ISO 14.9.11.4 GR 3).
_FIGURATIVES = frozenset({"SPACE", "SPACES", "QUOTE", "QUOTES", "HIGH-VALUE", "HIGH-VALUES", "LOW-VALUE",
                          "LOW-VALUES", "ZERO", "ZEROS", "ZEROES"})


#: The special registers a program names without declaring, and the class the standard gives each: DEBUG-ITEM's
#: subordinates (§1985:XV.3.2.4 GR10: DEBUG-LINE X(6), DEBUG-NAME X(30), DEBUG-SUB-1..3 S9999 SIGN IS LEADING SEPARATE,
#: DEBUG-CONTENTS X(n), moved to as an alphanumeric item) and the counters, unsigned integers whose usage the
#: implementor defines (§1985:VII.1.3.7 LINAGE-COUNTER; §1985:XIII.1.2.2 PAGE-COUNTER, and LINE-COUNTER beside it). A
#: program's own declaration of the name decides first.
#: "The content of DEBUG-LINE is the implementor-defined means of identifying a particular source statement"
#: (§1985:XV.3.2.4 GR12), so what a DISPLAY of it shows is the implementor's whatever its PICTURE.
DEBUG_LINE_CLASS = "DEBUG-LINE (its content is the implementor's, §1985:XV.3.2.4 GR12)"
SPECIAL_REGISTERS: dict[str, set[str]] = {
    "DEBUG-LINE": {DEBUG_LINE_CLASS},
    **{name: {ALPHANUMERIC_CLASS} for name in ("DEBUG-NAME", "DEBUG-CONTENTS")},
    **{f"DEBUG-SUB-{n}": {NUMERIC_DISPLAY_CLASS} for n in (1, 2, 3)},
    **{name: {NUMERIC_DISPLAY_CLASS} for name in ("LINAGE-COUNTER", "LINE-COUNTER", "PAGE-COUNTER")},
}


@dataclass(frozen=True)
class PortabilityIssue:
    """A DISPLAY operand (or phrase) a portable test may not write, with why; `source` as its token's."""

    line: int
    source: str | None
    operand: str
    why: str




def _why(bad: list[str]) -> str:
    """The reason a DISPLAY operand is refused, from the descriptions of what it shows."""
    return "a data item " + " / ".join(d if d.startswith((_HOLDING, _SHARING)) else "of class " + d for d in bad)


def display_issues(tokens: list[Token]) -> list[PortabilityIssue]:
    """Every DISPLAY operand of the procedure divisions in `tokens` (a compilation group, COPY already expanded) the
    portability lint refuses (§3.3).

    ISO 14.9.11.4 GR 1 makes "any conversion of data required between literal-1 or the data item referenced by
    identifier-1 and the device" the implementor's, so a portable test DISPLAYs only alphanumeric literals,
    alphanumeric items and numeric-edited items, and a group only when every item it holds is one of those or an
    unsigned or separately signed numeric display item. A reference-modified numeric or numeric-edited item of usage
    display is alphanumeric (§8.4.3.3.4 GR 6 c), so it may be DISPLAYed unless its sign is the implementor's; one of
    computational usage shows its storage and may not. UPON names an implementor-defined device (14.9.11.3 SR 2),
    whose output no expected stdout can hold. UPON the mnemonic-name of
    the placeholder SUITE-DISPLAY-DEVICE is passed, for that device is the standard display device
    (`implementor_names.PLACEHOLDERS`). Each source unit's DISPLAY statements are judged by that unit's own
    data descriptions; a name the unit does not declare (a GLOBAL or EXTERNAL item of another) by every unit's. A name
    qualified by the groups that hold it (`NI OF G2`) is judged by the entries of that name those groups hold; a
    qualifier that settles no entry leaves the name judged by every entry of it. The screen format of the statement is not
    judged: a test that has it is compared by its result lines (§3.3). Only a DISPLAY a run can execute is
    judged (`reachable_procedure`): one no run reaches transfers nothing to the device."""
    units = source_units(tokens)
    issues: list[PortabilityIssue] = []
    for unit, (lookup, environment) in zip(units, _unit_lookups(units)):
        issues.extend(_unit_display_issues(reachable_procedure(unit.procedure), lookup, _mnemonics_of({SUITE_DISPLAY_DEVICE}, environment)))
    return issues


def _mnemonics_of(placeholders: set[str], environment: list[Token]) -> frozenset[str]:
    """The mnemonic-names the SPECIAL-NAMES entries of `environment` give these placeholders (`placeholder [IS] mnemonic-name`)."""
    words = [t.upper if t.kind == WORD else "" for t in environment]
    found = set()
    for k, w in enumerate(words):
        if w in placeholders:
            found.add(next((x for x in words[k + 1:k + 3] if x != "IS"), ""))
    return frozenset(found - {""})


def _unit_lookups(units: list[SourceUnit], compared: bool = False) -> list[tuple[Callable[..., set[str] | None], list[Token]]]:
    """For each unit, a lookup of a data-name's classes (with the qualifiers written after it) and the configuration
    environment that applies to it (`configuration_environment`): the unit's own entries of the name, those its
    qualifiers settle first, then every unit's (a GLOBAL or EXTERNAL item of another), a symbolic-character, a special
    register. The lookups of the last program asked are kept, as `source_units` keeps its units. With `compared` a name's classes
    are those a comparison of it compares (`_Tree.compared_classes`)."""
    if compared:
        return _lookups(units, compared=True)
    global _last_lookups
    if _last_lookups is None or len(_last_lookups[0]) != len(units) or any(
            a is not b for a, b in zip(_last_lookups[0], units)):
        _last_lookups = (list(units), _lookups(units))
    return list(_last_lookups[1])


def declared_classes(tokens: list[Token]) -> dict[str, set[str]]:
    """What a comparison of each name the compilation group `tokens` declares compares, by every unit that declares it: a data-name as its
    entry says (a group as alphanumeric), whatever the program moves to it, and a symbolic-character as SYMBOLIC_CLASS."""
    units, out = source_units(tokens), {}
    for k, u in enumerate(units):
        environment = configuration_environment(units, k)
        for name, held in data_class_entries(u.data, same_record_areas(u.environment), currency_symbols(environment), True, u.types).items():
            out.setdefault(name, set()).update(*(found for _, found in held))
        for name in _symbolic_names(environment):
            out.setdefault(name, set()).add(SYMBOLIC_CLASS)
    return out


#: The units `_unit_lookups` was last asked for, and their lookups.
_last_lookups: tuple[list[SourceUnit], list[tuple[Callable[..., set[str] | None], list[Token]]]] | None = None


def _lookups(units: list[SourceUnit], compared: bool = False) -> list[tuple[Callable[..., set[str] | None], list[Token]]]:
    configuration = [configuration_environment(units, k) for k in range(len(units))]
    entries = [data_class_entries(u.data, same_record_areas(u.environment), currency_symbols(configuration[k]), compared, u.types)
               for k, u in enumerate(units)]
    own = [{name: set().union(*(found for _, found in held)) for name, held in by_name.items()} for by_name in entries]
    every: dict[str, set[str]] = {}
    for classes in own:
        for name, found in classes.items():
            every.setdefault(name, set()).update(found)
    found: list[tuple[Callable[..., set[str] | None], list[Token]]] = []
    for unit, classes, by_name, environment in zip(units, own, entries, configuration):
        symbolic = symbolic_characters(environment)
        fixed = _symbolic_names(environment) - symbolic  # each stands for a character its alphabet names
        holding = _symbolic_holders(unit.procedure, symbolic)

        def lookup(name: str, qualifiers: tuple[str, ...] = (), c=classes, y=symbolic, held=by_name,
                   h=holding, f=fixed) -> set[str] | None:
            if name in h:
                return {SYMBOLIC_CLASS}
            settled = [found for groups, found in held.get(name, ()) if set(qualifiers) <= groups] if qualifiers else []
            if settled:
                return set().union(*settled)
            return c.get(name) or every.get(name) or ({SYMBOLIC_CLASS} if name in y else {ALPHANUMERIC_CLASS} if name in f
                                                      else SPECIAL_REGISTERS.get(name))

        found.append((lookup, environment))
    return found


#: The clauses of an entry whose content no read finds undefined, or whose storage another description may write: VALUE;
#: REDEFINES, EXTERNAL, OCCURS and GLOBAL; CONSTANT, a constant entry, which is no data item, or a constant record, whose
#: content "is as though the clause had been omitted and the record had been the subject of an INITIALIZE statement"
#: (§2014:13.18.15.3 GR1); TYPEDEF, since "A type declaration has no storage associated with it" (§2014:13.18.58.3 GR2); and
#: VALIDATE-STATUS, whose item the VALIDATE statement sets "by executing an implicit MOVE statement" (§2014:13.18.62.3 GR4).
_CONTENT_CLAUSES = frozenset({"VALUE", "REDEFINES", "EXTERNAL", "OCCURS", "GLOBAL", "CONSTANT", "TYPEDEF", "VALIDATE-STATUS",
                              "VAL-STATUS"})


def initialization_issues(tokens: list[Token]) -> list[PortabilityIssue]:
    """Every elementary WORKING-STORAGE item of the compilation group `tokens` (COPY already expanded) that the program
    reads and never writes, though no VALUE clause gives it, or a group above it, an initial value: its content is the
    implementor's: "The initial value of any index data item or any data item not associated with a VALUE clause is
    undefined" (§1985:VI.5.2.4 p1). A read is an operand of a DISPLAY or the sending operand of a MOVE; any other mention of the item,
    or of a group that holds it, may write it (a receiver, an argument, an INITIALIZE, a READ INTO, an ALLOCATE with the
    INITIALIZED phrase, which gives it its VALUE or its default: §2002:14.8.3.3 GR7) and is not judged. An ALLOCATE without
    that phrase leaves "the content of the other data items in the allocated storage" undefined (§2002:14.8.3.3 GR9), so it, like a
    FREE, writes nothing, and the VALUE clause of a BASED item gives no content by itself; from 2023 the INITIALIZE clause of an
    OPTIONS paragraph may fill that storage, and no ALLOCATE is judged in such a program. An
    item an entry redefines, or that redefines, or that a clause of `_CONTENT_CLAUSES` describes, is not judged. The statements are read in text order only for the reads and writes they hold, not their
    run order: an item written only in a paragraph that runs after the read is not caught."""
    issues: list[PortabilityIssue] = []
    words = " ".join(t.upper for t in tokens)
    filled = re.search(r"(?<!\S)OPTIONS \. (?:(?!\S+ DIVISION(?!\S)).)*?(?<!\S)INITIALIZE(?!\S)", words) is not None
    for unit in source_units(tokens):
        proc = unit.procedure
        reads: set[int] = set()
        idle: set[int] = set()   # the mentions that neither read nor write
        for j, t in enumerate(proc):
            if not (t.kind == WORD and t.upper in ("DISPLAY", "MOVE")):
                continue
            end = _statement_after(proc, j)
            stop = next((k for k in range(j + 1, end) if proc[k].kind == WORD and proc[k].upper == (
                "UPON" if t.upper == "DISPLAY" else "TO")), end)
            if t.upper == "MOVE" and any(w.kind == WORD and w.upper in ("CORRESPONDING", "CORR") for w in proc[j + 1:stop]):
                continue
            reads.update(k for k in range(j + 1, stop) if proc[k].kind == WORD)
        for j, t in enumerate(proc):  # an argument of a function is no read of the item's content (FUNCTION LENGTH)
            if t.kind == WORD and t.upper == "FUNCTION" and j + 2 < len(proc) and proc[j + 2].text == "(":
                reads.difference_update(range(j + 3, _function_span(proc, j)[0]))
            if t.kind == WORD and not filled and j + 1 < len(proc) and (
                    t.upper == "FREE" or t.upper == "ALLOCATE" and "INITIALIZED" not in _statement_words(proc, j)):
                idle.add(j + 1)
        mentions: dict[str, list[int]] = {}
        for k, t in enumerate(proc):
            if t.kind == WORD:
                mentions.setdefault(t.upper, []).append(k)
        redefined = {s[s.index(next(w for w in s if w.upper == "REDEFINES")) + 1].upper
                     for s in _sentences(unit.data) if any(w.upper == "REDEFINES" for w in s)
                     and s.index(next(w for w in s if w.upper == "REDEFINES")) + 1 < len(s)}
        for sentence in _sentences(unit.data):  # a renamed span is written through its 66-level name
            names = [t.upper for t in sentence]
            if len(names) > 2 and _level(sentence) == 66:
                redefined.update(w for w in names[2:] if w not in ("RENAMES", "THRU", "THROUGH"))
        for i, w in enumerate(unit.environment[:-2]):
            # an item the input-output statements write without naming it (`_constant_values`)
            if w.kind == WORD and w.upper in ("STATUS", "KEY") and unit.environment[i - 1].upper in ("FILE", "RELATIVE"):
                at = i + 1 + (unit.environment[i + 1].upper == "IS")
                if at < len(unit.environment):
                    redefined.add(unit.environment[at].upper)
        for i, w in enumerate(unit.data[:-2]):
            if w.kind == WORD and w.upper == "DEPENDING":  # the object of an OCCURS or RECORD ... DEPENDING ON is set by I/O
                redefined.add(unit.data[i + 2].upper if unit.data[i + 1].upper == "ON" else unit.data[i + 1].upper)
        # A VALUE clause taken along with a SAME AS or TYPE clause's description (§2002:13.16.47.3 GR1, §2002:13.16.55.3 GR1).
        described_with_value = {e.name for e in _entries(unit.data, types=unit.types) if e.described_by and e.value}
        section, based = "", False
        stack: list[tuple[int, str | None, bool]] = []  # level, name, whether it or its ancestors is described otherwise
        sentences = _sentences(unit.data)
        for n, sentence in enumerate(sentences):
            words = [t.upper for t in sentence]
            if len(words) == 2 and words[1] == "SECTION":
                section, stack = words[0], []
                continue
            level = _level(sentence)
            if level is None or section != "WORKING-STORAGE" or level in (66, 88):
                continue
            while stack and stack[-1][0] >= level:
                stack.pop()
            name = words[1] if len(sentence) > 1 and sentence[1].kind == WORD and words[1] != "FILLER" else None
            based = "BASED" in words or based and bool(stack)
            other = (bool(_CONTENT_CLAUSES - ({"VALUE"} if based else set()) & set(words))
                     or (name is not None and name in described_with_value)
                     or (name is not None and name in redefined) or any(o for _, _, o in stack))
            stack.append((level, name, other))
            following = next((x for x in sentences[n + 1:] if _level(x) is not None), None)
            if name is None or other or (following is not None and _level(following) not in (66, 88)
                                         and _level(following) > level):
                continue  # unnamed, described another way, or a group
            conditions = []  # SET condition-name TO TRUE writes the item its level-88 entries follow
            for x in sentences[n + 1:]:
                if _level(x) != 88:
                    break
                conditions.append(x[1].upper)
            family = {name, *conditions} | {a for _, a, _ in stack[:-1] if a}
            own = [k for k in mentions.get(name, []) if k not in idle]
            if own and all(k in reads or k in idle for m in family for k in mentions.get(m, [])):
                first = proc[own[0]]
                issues.append(PortabilityIssue(first.line, first.source, name, (
                    "an item of a BASED record the program reads and never writes: its content is undefined "
                    "(§2002:14.8.3.3 GR9)") if based else (
                    "an item the program reads and never writes, with no VALUE clause: its initial value is undefined "
                    "(§1985:VI.5.2.4 p1)")))
    return issues


#: The statements `occurrence_issues` reads past: each runs once where it stands and changes only the items it names.
_PLAIN_STATEMENTS = frozenset({"MOVE", "DISPLAY", "ADD", "SUBTRACT", "MULTIPLY", "DIVIDE", "COMPUTE", "INITIALIZE", "SET",
                               "STRING", "UNSTRING", "INSPECT"})


def occurrence_issues(tokens: list[Token]) -> list[PortabilityIssue]:
    """Every DISPLAY of a table element, or of a group with the table, whose content the program made undefined by lowering
    the DEPENDING ON item: "The content of a data item whose occurrence number exceeds the value of the data item
    referenced by data-name-1 is undefined" (§2023:13.18.38.4 GR7, §1985:VI.5.8.4 GR2 the same), so the elements above the
    lower count stay undefined when a later statement raises it, until one stores them.

    Judged is only what no run can make otherwise: within one paragraph, a MOVE of a numeric literal gives the item one
    value, a later one a higher value, and a DISPLAY that names the group, or an element by a literal subscript, follows with
    no statement between them that names the table, an item of it or a group above it, except as the sending operand of
    a MOVE or in another DISPLAY. A statement that is not one of `_PLAIN_STATEMENTS` (a condition, a loop, a CALL) or
    that names the item in another way ends the reading, and so does one that stores into a group holding the item."""
    issues: list[PortabilityIssue] = []
    for unit in source_units(tokens):
        rows = _data_rows(unit)
        proc = reachable_procedure(unit.procedure)
        for n, row in enumerate(rows):
            words = [t.upper for t in row.sentence]
            at = words.index("DEPENDING") + 1 if "OCCURS" in words and "DEPENDING" in words else 0
            if not at or at + 1 >= len(words):
                continue
            at += words[at] == "ON"
            count = words[at]
            if at + 1 < len(words) and words[at + 1] in ("(", "OF", "IN"):
                continue
            above = {g.name for g in row.groups if g.name}
            table = {r.name for r in rows[n:] if r.name and (r is row or row in r.groups)}
            holders = {g.name for r in rows if r.name == count for g in r.groups if g.name}
            written = above | table | {c for r in rows if r.name in above | table for c in r.conditions}
            if row.section not in ("WORKING-STORAGE", "LOCAL-STORAGE"):  # its records may share the storage of others
                written |= {r.name for r in rows if r.name and r.section == row.section}
            issues.extend(_undefined_occurrences(proc, count, above, table, written, holders))
    return issues


def _undefined_occurrences(proc: list[Token], count: str, above: set[str], table: set[str], written: set[str],
                           holders: set[str]) -> list[PortabilityIssue]:
    """The DISPLAY operands of `proc` that `occurrence_issues` refuses for one table: `count` is its DEPENDING ON item, `above`
    the groups that hold it, `table` its own name and those of its items, `written` every name through which a statement may
    store them, `holders` the groups that hold `count`."""
    issues: list[PortabilityIssue] = []
    value: int | None = None     # what `count` holds, when a MOVE of a literal gave it
    defined = 0                  # the elements up to this one can hold what a statement stored
    j = 0
    while j < len(proc):
        t = proc[j]
        if t.kind == PERIOD:
            j += 1
            continue
        end = _statement_after(proc, j)
        names = [k for k in range(j + 1, end) if proc[k].kind == WORD]
        verb = t.upper if t.kind == WORD else ""
        words = {proc[k].upper for k in names}
        if verb not in _PLAIN_STATEMENTS or words & {"OVERFLOW", "ERROR", "CORRESPONDING", "CORR"}:
            value = None         # a paragraph header, a conditional statement, or one that leaves the text's order
            j = end
            continue
        to = next((k for k in names if proc[k].upper == "TO"), end) if verb == "MOVE" else end
        if verb == "DISPLAY":
            if value is not None and value > defined:
                skipped: set[int] = set()
                for k in names:  # an argument of a function shows no content (FUNCTION LENGTH)
                    if proc[k].upper == "FUNCTION" and k + 2 < end and proc[k + 2].text == "(":
                        skipped.update(range(k, _function_span(proc, k)[0]))
                for k in names:
                    name = proc[k].upper
                    subscripted = k + 1 < end and proc[k + 1].text == "("
                    if k in skipped or proc[k - 1].upper in ("OF", "IN"):
                        continue
                    if name in above and not subscripted or name in table and subscripted and k + 3 < end \
                            and proc[k + 3].text == ")" and proc[k + 2].text.isdigit() and defined < int(proc[k + 2].text) <= value:
                        issues.append(PortabilityIssue(proc[k].line, proc[k].source, proc[k].upper, (
                            f"an occurrence above {defined} is undefined since {count} was {defined}: its content is what no "
                            "statement stored after the count grew (§2023:13.18.38.4 GR7)")))
        else:
            stored = {proc[k].upper for k in names if k > to} if verb == "MOVE" else words
            sent = proc[j + 1].text if to == j + 2 and proc[j + 1].kind == NUMBER else ""
            if count in stored and sent.isdigit() and not stored & (written | holders):
                defined = int(sent) if value is None else min(defined, int(sent))
                value = int(sent)
            elif stored & (holders | {count}):
                value = None
            elif value is not None and stored & written:
                defined = value
        if words & {"ELSE", "WHEN"} or any(w.startswith("END-") and w != f"END-{verb}" for w in words):
            value = None         # another branch, or the end of a conditional statement or loop, follows
        j = end
    return issues


def _symbolic_holders(proc: list[Token], symbolic: set[str]) -> set[str]:
    """The data-names that receive a symbolic-character, or what holds one, in `proc`: the receiver of a MOVE whose sender
    is one, of a STRING with one among its senders, of an INSPECT ... REPLACING or CONVERTING that puts one in, of an
    INITIALIZE ... REPLACING that does. A symbolic-character is a character "in the native character set" by its ordinal
    position (§1985:VI.4.5.4 GR8), so the item holding it shows the implementor's character wherever it is DISPLAYed,
    and is judged as the symbolic-character itself (`SYMBOLIC_CLASS`). Where a name is received more than once the
    statements are read to a fixed point, one that overwrites the item later is not followed."""
    holders: set[str] = set()
    if not symbolic:
        return holders

    def holds(words: list[Token]) -> bool:
        return any(w.kind == WORD and (w.upper in symbolic or w.upper in holders) for w in words)

    changed = True
    while changed:
        changed = False
        for j, t in enumerate(proc):
            if not (t.kind == WORD and t.upper in ("MOVE", "STRING", "INSPECT", "INITIALIZE")):
                continue
            statement = proc[j:_statement_after(proc, j)]
            words = [w.upper if w.kind == WORD else None for w in statement]
            receivers: list[_Operand] = []
            if t.upper == "MOVE" and "TO" in words:
                to = words.index("TO")
                if holds(statement[1:to]):
                    receivers = _operand_list(statement, to + 1)
            elif t.upper == "STRING" and "INTO" in words:
                into = words.index("INTO")
                if holds(statement[1:into]):
                    receivers = _operand_list(statement, into + 1)[:1]
            elif t.upper == "INSPECT":
                put = [k for k, w in enumerate(words) if w in ("BY", "TO") and k > 1]
                if put and holds(statement[put[0]:]):
                    receivers = _operand_list(statement, 1)[:1]
            elif t.upper == "INITIALIZE" and "BY" in words:
                if holds(statement[words.index("BY"):]):
                    receivers = _operand_list(statement, 1)
            for r in receivers:
                if r.name not in holders and r.name not in symbolic:
                    holders.add(r.name)
                    changed = True
    return holders


#: The functions whose result is a place of the program collating sequence, or the character at one: ORD, "the ordinal position of
#: argument-1 in the collating sequence for the program" (§1989:A.2.31.4 RV1), and CHAR, the character "having the ordinal position
#: equal to the value of argument-1" (§1989:A.2.9.1 p1). Without a PROGRAM COLLATING SEQUENCE clause "the program collating sequence is the native collating sequence" (§1985:VI.4.4.4 GR6), the
#: implementor's: "If the current program collating sequence was not specified by the ALPHABET clause, the
#: implementor determines the value" (§1985:C.2 item 83).
_ORDINAL_FUNCTIONS = frozenset({"ORD", "CHAR"})
#: The functions that compare their arguments "according to the rules for simple conditions" (§1989:A.2.23.4 RV1), so are reads of
#: an order as a relation condition is (`_function_reads`).
_COMPARING_ARGUMENT_FUNCTIONS = frozenset({"ORD-MAX", "ORD-MIN", "MAX", "MIN"})
#: The classes compared by algebraic value, and the index-name, by its occurrence number: no sequence orders them.
_UNSEQUENCED_ARGUMENTS = frozenset({NUMERIC_DISPLAY_CLASS, NUMERIC_SIGNED_CLASS, NUMERIC_COMPUTATIONAL_CLASS,
                                    NUMERIC_NATIONAL_CLASS, INDEX_NAME_CLASS})
#: ORD and CHAR are inverses where the sequence fixes the places they name: ORD (CHAR (n)) is n for an integer n "greater
#: than zero and less than or equal to the number of positions in the collating sequence" (§1989:A.2.9.3 AR2), and CHAR
#: (ORD (c)) is c where no two characters share a position and the sequence is not the native one, whose CHAR value "the
#: implementor determines" (§1989:A.2.9.4 RV2); where characters share a position CHAR returns "the first literal
#: specified for that character position in the ALPHABET clause" (§1989:A.2.9.4 RV1), so an ALSO phrase breaks the
#: round trip. A pair, the inner the outer's whole argument, reads no place only when `_round_trip_holds` says so.
_INVERSE = {"ORD": ("CHAR", "CHAR-NATIONAL"), "CHAR": ("ORD",)}
_QUOTES = "\"'"


def extended_letter_issues(tokens: list[Token]) -> list[PortabilityIssue]:
    """The first use of each user-defined word of `tokens` that holds an extended letter. "A character in Annex C is
    included in the set of extended letters if it exists in the implementor-defined compile-time coded character set"
    (§2002:8.1.2.1 GR4a), so an implementation without the character refuses the program. The test names the optional element A.4.6 in
    `requires` where an edition has it (§2023:A.4.6, §2014:A.4.5) and is not read then. Only an accepted program is judged:
    one every implementation refuses is refused without the character too, and the marked line of a flagged test is diagnosed
    without it too (`program_reading`)."""
    first: dict[str, Token] = {}
    for t in tokens:
        if t.kind == WORD and not t.text.isascii():
            first.setdefault(t.text, t)
    return [PortabilityIssue(t.line, t.source, f"the user-defined word {t.text}",
                             "its extended letters exist only where the implementor-defined compile-time coded character set "
                             "holds them (§2002:8.1.2.1 GR4a)") for t in first.values()]


def usage_issues(tokens: list[Token], editions: Iterable[str]) -> list[PortabilityIssue]:
    """Every data description entry in the data divisions of `tokens` (a compilation group, COPY already expanded) that
    writes a usage word outside the USAGE format of an edition in `editions`, the editions the test is accepted at
    (`USAGE_FORMATS`: one table, read once from each edition's general format; §3.3, kb/Work PB6852, PB6880). A program
    naming a usage its edition's format lacks is no program of that edition, and a second compiler at the edition's own
    dialect refuses it; COMP-1 to COMP-5, COMP-X and COMPUTATIONAL-n are in no edition's format. The message names the
    first accepted edition whose format lacks the word. A word in a name slot of another clause (an index-name, a REDEFINES
    subject) is a user word and is no usage (`_name_operands`), and so is the word a GROUP-USAGE clause names."""
    accepted = set(editions)
    held = [e for e in USAGE_FORMATS if e in accepted]  # oldest first
    issues: list[PortabilityIssue] = []
    for unit in source_units(tokens):
        for e in _entries(unit.data):
            for t in e.usage_words:
                lacking = next((ed for ed in held if t.upper not in USAGE_FORMATS[ed][2]), None)
                if lacking is not None:
                    year, cite, _ = USAGE_FORMATS[lacking]
                    issues.append(PortabilityIssue(
                        t.line, t.source, f"USAGE {t.upper}",
                        f"{t.upper} is no usage of the {year} USAGE format ({cite}), an edition this test is accepted at"))
    return issues


def _round_trip_holds(outer: str, inner_args: list[Token], places: "_Places", environment: list[Token]) -> bool:
    """Whether `outer (FUNCTION inner (inner_args))` of ORD and CHAR returns what its inner argument names, whatever the
    sequence is beyond the `places` the program fixes (`_INVERSE`). ORD (CHAR (n)) does for a literal integer n from 1 to the
    places fixed (at least one, a sequence holds a character), and ORD (CHAR-NATIONAL (n)) likewise in the national sequence; CHAR
    (ORD (c)) only where the program's alphabet of literals gives no two characters one position (no ALSO phrase) and so is not
    the native sequence, whose CHAR value the implementor determines (§1989:A.2.9.3 AR2, §1989:A.2.9.4 RV1, RV2)."""
    if outer == "ORD":
        return _literal_place(inner_args, max(places.fixed(), 1))
    return bool(places.rank) and not any(t.upper == "ALSO" for t in environment)


def _literal_place(args: list[Token], last: int) -> bool:
    """Whether a function's argument list is one literal integer from 1 to `last`."""
    return len(args) == 1 and args[0].kind == NUMBER and args[0].text.isdecimal() and 1 <= int(args[0].text) <= last


#: An item of the walk below, and the statements its body may hold: CHAR of the position to an item, a counter raised where a
#: class condition on that item holds, where a case function changes it and a class condition on it holds, and where a
#: position is not the one its character is taken from.
_CHARACTER_OF = r"FUNCTION (?:CHAR|CHAR-NATIONAL) \( (?P=at) \)"
_WALK = re.compile(
    r"(?<!\S)(?:MOVE HIGH-VALUES? TO (?P<top>\S+) )?COMPUTE (?P<last>\S+) = FUNCTION ORD \( (?:HIGH-VALUES?|(?P=top)) \) "
    r"PERFORM VARYING (?P<at>\S+) FROM 1 BY 1 UNTIL (?P=at) > (?P=last) "
    rf"(?:MOVE {_CHARACTER_OF} TO \S+ |IF \S+ (?:IS )?(?:NOT )?ALPHABETIC(?:-UPPER|-LOWER)? ADD 1 TO \S+ END-IF "
    r"|IF FUNCTION (?:LOWER-CASE|UPPER-CASE) \( (?P<case>\S+) \) (?:IS )?NOT = (?P=case) AND (?P=case) (?:IS )?(?:NOT )?"
    r"ALPHABETIC(?:-UPPER|-LOWER)? ADD 1 TO \S+ END-IF "
    rf"|IF FUNCTION ORD \( {_CHARACTER_OF} \) (?:IS )?NOT = (?P=at) ADD 1 TO \S+ END-IF )+END-PERFORM(?!\S)")
#: ORD of LOW-VALUE, or of an item in the statement after the MOVE of it: 1, "the character that has the lowest ordinal
#: position" (§2002:12.2.6.3 GR9).
_FIRST_POSITION = re.compile(r"(?<!\S)(?:MOVE LOW-VALUES? TO (?P<low>\S+) IF )?FUNCTION ORD \( (?:LOW-VALUES?|(?P=low)) \)")


def _whole_set_reads(proc: list[Token]) -> set[int]:
    """The indexes in `proc` of the words FUNCTION whose reference reads a native position without an effect on the
    program's results: in a walk over the whole set, from position 1 to ORD of HIGH-VALUE, that only counts characters
    (`_WALK`: the order of the positions is lost in the sum), and ORD of LOW-VALUE (`_FIRST_POSITION`). The position and
    the number of positions are the implementor's, so the items that hold them stand in such walks only."""
    starts: list[int] = []
    text = ""
    for t in proc:
        starts.append(len(text))
        text += (t.upper if t.kind == WORD else t.text) + " "
    spans = [m.span() for m in _FIRST_POSITION.finditer(text)]
    walks = list(_WALK.finditer(text))
    inside = [m.span() for m in walks]
    held = {m[g] for m in walks for g in ("last", "at")}
    if not any(t.upper in held and not any(a <= starts[i] < b for a, b in inside) for i, t in enumerate(proc)) and \
            not any(re.search(rf" TO {re.escape(h)} ", m[0]) for m in walks for h in held):
        spans += inside
    return {i for i, t in enumerate(proc) if t.upper == "FUNCTION" and any(a <= starts[i] < b for a, b in spans)}


def collating_issues(tokens: list[Token]) -> list[PortabilityIssue]:
    """Every reference to ORD or CHAR (`_ORDINAL_FUNCTIONS`) in the procedure divisions of `tokens` (a compilation
    group, COPY already expanded) that reads a place the program does not fix, wherever the result goes: a DISPLAY, a MOVE, a
    comparison. The sequence is the program collating sequence of the argument's class (`program_sequences`): ORD of a national
    argument reads the national one (§2002:15.57.3 RV2). A reference passes when the sequence fixes every place
    (`_Sequences`), when the pair of ORD and CHAR cancels (`_INVERSE`; what the inner one's argument reads is judged by itself),
    when each character ORD reads is known (a literal's, or a data-name's `_constant_values` holds) and has a fixed place, and
    when CHAR's argument is the literal integer of one (`_Places.place`). The lint reads an identifier's value only when its VALUE clause
    alone sets it, so any other reference to one is refused. CHAR passes too in a group that writes a placeholder whose promise is about
    the characters it gives (`implementor_names.PROMISES_OF_CHAR`). Only a reference a run can execute is judged
    (`reachable_procedure`)."""
    units = source_units(tokens)
    issues: list[PortabilityIssue] = []
    promised = any(t.upper in PROMISES_OF_CHAR for t in tokens)
    for k, (unit, (lookup, environment)) in enumerate(zip(units, _unit_lookups(units))):
        program = program_sequences(environment)
        constants = _constant_values(units, k)
        proc = reachable_procedure(unit.procedure)
        cancelled = _whole_set_reads(proc)
        for j, t in enumerate(proc[:-1]):
            name = proc[j + 1].upper
            if t.kind != WORD or t.upper != "FUNCTION" or name not in _ORDINAL_FUNCTIONS or j in cancelled:
                continue
            if name == "CHAR" and promised:
                continue
            args = _function_arguments(proc, j)
            national = name == "ORD" and _is_national(_argument_classes(args, lookup))
            places = program.of(national)
            if places is None:
                continue
            if _sole_function(args) in _INVERSE[name]:
                inner = _function_arguments(proc, j + 3)
                one_class = name == "ORD" or not _is_national(_argument_classes(inner, lookup))
                if one_class and _round_trip_holds(name, inner, places, environment):
                    cancelled.add(j + 3)  # the inner FUNCTION, past this one's FUNCTION, name and "("
                    continue
            if name == "ORD":
                read = _fixed_operand(args[0], constants) if _single_argument(args) else None   # or a part of the item
                fixed = read is not None and all(places.place(c) is not None for c in read)
            else:
                fixed = _literal_place(args, places.fixed())
            if not fixed:
                issues.append(PortabilityIssue(t.line, t.source, f"FUNCTION {name}",
                                               "its result reads a place in the program collating sequence that the "
                                               "program does not fix, the native sequence's "
                                               "(§1985:VI.4.4.4 GR6; §1985:VI.4.5.4 GR4d; §1985:C.2 item 83; "
                                               "§1989:A.2.31.4 RV1)"))
    return issues


# ── System-names: the computer-name and the implementor-names (kb/Work PB7151) ──────────────────────────────────────────

#: Per held edition, oldest first: its year, the rule that gives the formation of a system-name to the implementor, and the
#: rules that make STANDARD-1 in the RECORD DELIMITER clause a magnetic tape's. A computer-name and an implementor-name are
#: system-names, so a conforming implementation may refuse one it does not define, at every edition.
_SYSTEM_NAME_RULES = {
    "85": ("1985", "§1985:IV.4.2.2.1.2 p1", "§1985:VII.2.8.3 SR2; §1985:I.1.5.2.5.1"),
    "2002": ("2002", "§2002:8.3.1.1.2 p1", "§2002:12.3.4.11.3 GR2"),
    "2014": ("2014", "§2014:8.3.1.1.2", "§2014:12.4.4.10.3 GR2"),
    "2023": ("2023", "§2023:8.3.2.3.1 p1", "§2023:12.4.5.11.4 GR2"),
}
#: The words that may follow the period of a SOURCE-COMPUTER or OBJECT-COMPUTER paragraph header without being its
#: computer-name in a program of 1985, where every clause of the two paragraphs follows a computer-name (§1985:VI.4.3.2,
#: §1985:VI.4.4.2): the next paragraph or section of the Environment Division. A word reserved only from 2002, such as
#: REPOSITORY or INTERFACE-ID, is a computer-name there.
_NOT_COMPUTER_NAMES_85 = frozenset({"SOURCE-COMPUTER", "OBJECT-COMPUTER", "SPECIAL-NAMES", "INPUT-OUTPUT", "FILE-CONTROL",
                                    "I-O-CONTROL", "CONFIGURATION"})
#: ... and in a program of a later edition only: the REPOSITORY paragraph, the clauses that need no computer-name from
#: 2002, and the reserved words that begin the paragraph after a class definition's environment division (§2002:10.5.1).
NOT_COMPUTER_NAMES = _NOT_COMPUTER_NAMES_85 | frozenset({
    "FACTORY", "OBJECT", "METHOD-ID", "PROGRAM-ID", "FUNCTION-ID", "CLASS-ID", "INTERFACE-ID", "OPTIONS",
    "REPOSITORY", "WITH", "DEBUGGING", "MEMORY", "PROGRAM", "SEGMENT-LIMIT", "CHARACTER", "CLASSIFICATION", "SEQUENCE",
    "COLLATING"})
#: The headers that end a SPECIAL-NAMES paragraph.
_AFTER_SPECIAL_NAMES = frozenset({"REPOSITORY", "INPUT-OUTPUT", "FILE-CONTROL", "I-O-CONTROL", "SOURCE-COMPUTER",
                                  "OBJECT-COMPUTER"})
#: The words that open a SPECIAL-NAMES clause the standard defines (§1985:VI.4.5.2 format; from 2002 the CRT STATUS,
#: CURSOR and LOCALE clauses, and the DYNAMIC LENGTH STRUCTURE and ORDER TABLE clauses of §2023:12.3.7.2). Any other word
#: opening an entry is implementor-name-1.
_SPECIAL_NAMES_CLAUSES_STANDARD = frozenset({"ALPHABET", "SYMBOLIC", "CLASS", "CURRENCY", "DECIMAL-POINT", "CRT", "CURSOR",
                                            "LOCALE", "DYNAMIC", "ORDER"})
#: The words a DYNAMIC LENGTH STRUCTURE clause may write after IS (§2023:12.3.7.2).
_DYNAMIC_LENGTH_WORDS = frozenset({"SIGNED", "SHORT", "PREFIXED", "DELIMITED"})
#: The words of a literal phrase (an ALPHABET or CLASS clause's) besides its literals and integers.
_LITERAL_PHRASE_WORDS = frozenset({"THRU", "THROUGH", "ALSO"})
#: What an ALPHABET clause may name after IS besides an implementor-name: the character sets the standard names.
_STANDARD_ALPHABETS = frozenset({"STANDARD-1", "STANDARD-2", "NATIVE", "LOCALE", "UCS-4", "UTF-8", "UTF-16"})


#: The processor-dependent element STANDARD-1 of the RECORD DELIMITER clause is (requires.py): §2023:A.3 item 26, §2014:A.3 item 20,
#: §2002:B.3 item 10.
TAPE_DELIMITER_ELEMENT = "A.3-26"


def system_name_issues(tokens: list[Token], editions: Iterable[str], requires: Iterable[str] = ()) -> list[PortabilityIssue]:
    """Every system-name a portable test may not write in `tokens` (a compilation group, COPY already expanded), judged at
    the oldest of `editions`, the editions the test is accepted at (§3.3, kb/Work PB7151), given the elements its header
    names in `requires`. The formation of a system-name
    is the implementor's (§1985:IV.4.2.2.1.2 p1; from 2002 the implementor may add restrictions), so a conforming
    implementation may refuse any one it does not define:
    - a computer-name in a SOURCE-COMPUTER or OBJECT-COMPUTER paragraph other than SUITE_COMPUTER, the placeholder the
      harness replaces with each compiler's own name (§1985:C.2 item 8, item 9);
    - a SPECIAL-NAMES entry `implementor-name IS mnemonic-name`, or its ON STATUS and OFF STATUS form, other than of the
      placeholders SUITE_SWITCH, SUITE_SWITCH_2, SUITE_FEATURE, SUITE_SEND_FEATURE, SUITE_DISPLAY_DEVICE and SUITE_ACCEPT_DEVICE (§1985:C.2 item
      12), and an ALPHABET clause naming an implementor-name (§1985:C.2 item 14) other than the placeholder SUITE_CODE_NAME, which
      promises a code-name of an alphanumeric alphabet and none of a national one;
    - a placeholder anywhere but in the one
      place of the general format that holds its name, since every whole word of it is replaced (`implementor_names.py`);
      a program that writes a system-name's placeholder there may also use the word as its own (§1985:IV.4.2.2.1 SR1b,
      §2002:8.3.1.1 SR4).
      The operands of a LOCALE and an ORDER TABLE clause are judged by `written_out_names`;
    - an ENTRY-CONVENTION clause of any name but the placeholder SUITE_ENTRY_CONVENTION, whose meaning and existence are the
      implementor's (§2002:B.1 item 44), or COBOL where every accepted edition's format prints it (from 2014, §2014:11.9.6.1);
    - a RECORD DELIMITER clause of any operand but the placeholder SUITE_RECORD_DELIMITER: implementor-name-1 (from 2002
      feature-name-1) is the implementor's (§1985:C.2 item 53, §2002:12.3.4.11.2 SR2), and STANDARD-1 is a magnetic
      tape file's (§1985:VII.2.8.3 SR2), a hardware element an implementation need not implement (§1985:I.1.5.2.5.1). From
      2002 that element is on the list of processor-dependent elements, so a test whose `requires` names it
      (`TAPE_DELIMITER_ELEMENT`) may write STANDARD-1, a word of the format and no implementor's name: an implementation
      that claims the element accepts it, and the test is NOT APPLICABLE to any other;
    - a VALUE OF clause of any implementor-name but the placeholders of `_LABEL_ITEMS` (§1985:C.2 item 59).
    SUITE_LOCALE_CURRENCY, characters of a locale, stands as the literal of a VALUE clause."""
    accepted = set(editions)
    held = [e for e in _SYSTEM_NAME_RULES if e in accepted]  # oldest first
    if not held:
        return []
    year, formation, tape = _SYSTEM_NAME_RULES[held[0]]
    at85 = held[0] == "85"
    tape_required = not at85 and TAPE_DELIMITER_ELEMENT in set(requires)

    def cite(item: int) -> str:
        return f"§1985:C.2 item {item}; {formation}" if at85 else formation

    not_names = _NOT_COMPUTER_NAMES_85 if at85 else NOT_COMPUTER_NAMES
    issues: list[PortabilityIssue] = []
    slots: set[int] = set()
    for env in _environment_divisions(tokens):
        n = len(env)
        for i, t in enumerate(env):
            if not (t.kind == WORD and t.upper in ("SOURCE-COMPUTER", "OBJECT-COMPUTER") and i + 2 < n
                    and env[i + 1].kind == PERIOD):
                continue
            name = env[i + 2]
            if name.kind != WORD or name.upper in not_names:
                continue
            slots.add(id(name))
            if name.upper != SUITE_COMPUTER:
                issues.append(PortabilityIssue(
                    name.line, name.source, f"{t.upper} {name.upper}",
                    f"the formation of a computer-name is the implementor's, and a conforming {year} implementation "
                    f"may refuse one it does not define ({cite(8 if t.upper == 'SOURCE-COMPUTER' else 9)}); a portable "
                    f"test writes {SUITE_COMPUTER}, which the harness replaces with each compiler's declared name"))
        entries = _special_names(env)
        issues += _special_names_issues(entries, year, cite)
        slots |= {id(e.name) for e in entries if e.name.upper in _PLACEHOLDERS_OF.get(e.what, ())}
        for i, t in enumerate(env):
            if not (t.kind == WORD and t.upper == "RECORD" and i + 1 < n and env[i + 1].upper == "DELIMITER"):
                continue
            j = i + 2 + (i + 2 < n and env[i + 2].upper == "IS")
            if j < n and env[j].kind == WORD:
                word = env[j].upper
                if word == SUITE_RECORD_DELIMITER:
                    slots.add(id(env[j]))
                    continue
                if word == "STANDARD-1" and tape_required:
                    continue
                why = (f"STANDARD-1 is a magnetic tape file's method ({tape}), an element of a hardware component an "
                       f"implementation need not support, which `requires` names from 2002" if word == "STANDARD-1"
                       else f"{word} is an implementor-name, which a conforming {year} implementation need not define "
                            f"({cite(53)})")
                issues.append(PortabilityIssue(env[j].line, env[j].source, f"RECORD DELIMITER {word}", why))
    for name in _entry_conventions(tokens):
        if name.upper == SUITE_ENTRY_CONVENTION:
            slots.add(id(name))
        elif name.upper != "COBOL" or held[0] in ("85", "2002"):
            issues.append(PortabilityIssue(
                name.line, name.source, f"ENTRY-CONVENTION {name.upper}",
                f"{name.upper} is an entry-convention-name, which a conforming {year} implementation need not define "
                f"(§2002:B.1 item 44); a portable test writes {SUITE_ENTRY_CONVENTION}, which the harness replaces with a name of "
                f"the compiler's own"))
    for name in _label_items(tokens):
        if name.upper in _LABEL_ITEMS:
            slots.add(id(name))
        else:
            issues.append(PortabilityIssue(
                name.line, name.source, f"VALUE OF {name.upper}",
                f"{name.upper} is an implementor-name, which a conforming {year} implementation need not define (§1985:C.2 item 59); "
                f"a portable test writes {' or '.join(_LABEL_ITEMS)}, which the harness replaces with a name of the compiler's own"))
    # Characters of a locale, which stand where any alphanumeric literal of a VALUE clause does.
    for a, b, c in zip(tokens, tokens[1:], tokens[2:]):
        operand = c if b.upper == "IS" else b
        if a.kind == WORD and a.upper == "VALUE" and operand.upper == SUITE_LOCALE_CURRENCY:
            slots.add(id(operand))
    in_place = {t.upper for t in tokens if id(t) in slots}
    for t in tokens:
        if t.kind != WORD or t.upper not in PLACEHOLDERS:
            continue
        if id(t) not in slots and not (t.upper in in_place and PLACEHOLDERS[t.upper].form is SYSTEM_NAME):
            # "The same COBOL word may be used as a function-name, as a system-name, and as a user-defined word"
            # (§1985:IV.4.2.2.1 SR1b; §2002:8.3.1.1 SR4), so a program that writes the placeholder in its place may give the
            # word its other use too: the harness replaces both.
            issues.append(PortabilityIssue(
                t.line, t.source, t.upper,
                f"{t.upper} is a placeholder, which the harness replaces wherever it is written with "
                f"{PLACEHOLDERS[t.upper].promise}; the test writes it where the general format holds no such name"))
    return issues


#: What a SPECIAL-NAMES entry holds a name of, with the placeholders a portable test writes there.
_ENTRY, _SWITCH_ENTRY, _CODE_NAME, _LOCALE_OPERAND, _ORDER_OPERAND = "entry", "switch entry", "code-name", "LOCALE", "ORDER TABLE"
_NATIONAL_CODE_NAME = "national code-name"
_PLACEHOLDERS_OF = {_ENTRY: (SUITE_SWITCH, SUITE_SWITCH_2, SUITE_FEATURE, SUITE_SEND_FEATURE, SUITE_DISPLAY_DEVICE, SUITE_ACCEPT_DEVICE),
                    _SWITCH_ENTRY: (SUITE_SWITCH, SUITE_SWITCH_2),
                    _CODE_NAME: (SUITE_CODE_NAME,),
                    _LOCALE_OPERAND: (*DEFAULT_LOCALES, SUITE_LOCALE_NATIONAL, SUITE_LOCALE_NAME,
                                      SUITE_LOCALE_MISSING, SUITE_LOCALE_INCOMPLETE),
                    _ORDER_OPERAND: (SUITE_ORDER_TABLE, SUITE_ORDER_TABLE_MISSING, SUITE_ORDER_TABLE_NATIONAL, SUITE_OTHER_ORDER_TABLE)}

#: The text of an alphanumeric or national literal of no characters.
_NO_CHARACTERS = re.compile(r"""^[A-Za-z]*(?:""|'')$""")


def written_out_names(tokens: list[Token]) -> list[PortabilityIssue]:
    """Each LOCALE clause and ORDER TABLE clause of `tokens` whose operand is a name written out, an external-locale-name or an
    alphanumeric or national literal, where a portable test writes a placeholder (`implementor_names.py`): "The implementor
    specifies the allowable external-locale-names and the allowable content of literal-4" (§2023:12.3.7.4 GR5) and "The
    implementor specifies the allowable content of literal-9" (GR17; the same two rules at §2014:12.3.6.3 and §2002:12.2.6.3), so
    a conforming implementation may refuse any one of them. An operand the syntax rules refuse everywhere is no such name: a
    literal of another class (§2023:12.3.7.3 SR10), one of no characters and a figurative constant (SR11)."""
    issues: list[PortabilityIssue] = []
    for env in _environment_divisions(tokens):
        for entry in _special_names(env):
            t, held = entry.name, _PLACEHOLDERS_OF.get(entry.what, ())
            if entry.what not in (_LOCALE_OPERAND, _ORDER_OPERAND) or t.upper in held:
                continue
            literal = t.kind in (ALPHANUMERIC, NATIONAL) and not _NO_CHARACTERS.match(t.text)
            if literal or (t.kind == WORD and t.upper not in _FIGURATIVES | {"ALL"}):
                issues.append(PortabilityIssue(
                    t.line, t.source, f"{entry.what} IS {t.text}",
                    f"which {'literals' if literal else 'names'} the {entry.what} clause accepts is the implementor's "
                    f"({'§2023:12.3.7.4 GR5' if entry.what == _LOCALE_OPERAND else '§2023:12.3.7.4 GR17'}); a portable test writes "
                    f"{' or '.join(held)}, which the harness replaces with a name of the compiler's own"))
    return issues


#: The placeholders of the implementor-names of a VALUE OF clause.
_LABEL_ITEMS = (SUITE_LABEL_ITEM, SUITE_LABEL_ITEM_2)
#: The first words of the clauses that may follow a VALUE OF clause in a file description entry (§1985:VII.3.2.2, X.4.2.2, XIII.3.2.2).
_AFTER_VALUE_OF = frozenset({"IS", "EXTERNAL", "GLOBAL", "BLOCK", "RECORD", "LABEL", "DATA", "LINAGE", "CODE-SET", "REPORT", "REPORTS"})


def _label_items(tokens: list[Token]) -> list[Token]:
    """Each implementor-name of a VALUE OF clause: `VALUE OF {implementor-name-1 [IS] {data-name-1 | literal-1}} ...`
    (§1985:VII.3.9.2), whose data-name may be qualified (§1985:VII.3.9.3 SR1)."""
    found: list[Token] = []
    n = len(tokens)
    for i in range(n - 2):
        if not (tokens[i].kind == WORD and tokens[i].upper == "VALUE" and tokens[i + 1].kind == WORD and tokens[i + 1].upper == "OF"):
            continue
        j = i + 2
        while j < n and tokens[j].kind == WORD and tokens[j].upper not in _AFTER_VALUE_OF:
            found.append(tokens[j])
            j += 1 + (j + 1 < n and tokens[j + 1].upper == "IS")
            j += 1  # the data-name or the literal
            while j < n and tokens[j].kind == WORD and tokens[j].upper in ("OF", "IN"):
                j += 2
            j, _ = skip_parens(tokens, j)  # a subscript, which SR1 refuses: a test of that refusal writes it
    return found


def _entry_conventions(tokens: list[Token]) -> list[Token]:
    """The operand of each ENTRY-CONVENTION clause: the word after `ENTRY-CONVENTION [IS]` in the one sentence an OPTIONS
    paragraph is (§2002:11.8.1). The clause's word is context-sensitive, so elsewhere it may be the program's own."""
    found: list[Token] = []
    for i, t in enumerate(tokens):
        if not (t.kind == WORD and t.upper == "OPTIONS" and i + 1 < len(tokens) and tokens[i + 1].kind == PERIOD):
            continue
        sentence = list(itertools.takewhile(lambda s: s.kind != PERIOD, tokens[i + 2:]))
        for j, word in enumerate(sentence):
            if word.kind == WORD and word.upper == "ENTRY-CONVENTION":
                operand = next((s for s in sentence[j + 1:] if s.upper != "IS"), None)
                if operand is not None and operand.kind == WORD:
                    found.append(operand)
    return found


def _environment_divisions(tokens: list[Token]) -> list[list[Token]]:
    """The tokens of each Environment Division in `tokens`, from its header to the next division header or end marker.
    Read from the text alone, never from `source_units`: a 1985 computer-name may be a word a later edition reserves as a
    unit's paragraph (`SOURCE-COMPUTER. INTERFACE-ID.`), which opens no unit there."""
    divisions: list[list[Token]] = []
    current: list[Token] | None = None
    i = 0
    while i < len(tokens):
        tok = tokens[i]
        nxt = tokens[i + 1] if i + 1 < len(tokens) else None
        header = tok.kind == WORD and nxt is not None and nxt.kind == WORD and nxt.upper == "DIVISION"
        if header or (tok.kind == WORD and tok.upper == "END" and nxt is not None and nxt.upper in _UNIT_ENDS):
            if current is not None:
                divisions.append(current)
            current = [] if header and tok.upper == "ENVIRONMENT" else None
            i += 2
            continue
        if current is not None:
            current.append(tok)
        i += 1
    if current is not None:
        divisions.append(current)
    return divisions


@dataclass(frozen=True)
class SpecialName:
    """A name of the implementor's in a SPECIAL-NAMES paragraph: what holds it (`_ENTRY` and its siblings) and its token."""

    what: str
    name: Token


def _special_names_issues(entries: list[SpecialName], year: str, cite: Callable[[int], str]) -> list[PortabilityIssue]:
    """The implementor-names among `entries` that a portable test may not write: each entry `implementor-name-1 [IS]
    mnemonic-name` or its ON STATUS and OFF STATUS form, and each ALPHABET clause naming an implementor-name, but those of a
    placeholder."""
    issues: list[PortabilityIssue] = []
    for entry in entries:
        t = entry.name
        if t.upper in _PLACEHOLDERS_OF.get(entry.what, ()):
            continue
        if entry.what in (_CODE_NAME, _NATIONAL_CODE_NAME):
            issues.append(PortabilityIssue(
                t.line, t.source, f"ALPHABET IS {t.upper}",
                f"{t.upper} is an implementor-name, whose character set a conforming {year} implementation "
                f"need not define ({cite(14)}); a portable test writes {SUITE_CODE_NAME} for a code-name of an alphanumeric alphabet"))
        elif entry.what in (_ENTRY, _SWITCH_ENTRY):
            issues.append(PortabilityIssue(
                t.line, t.source, f"SPECIAL-NAMES {t.upper}",
                f"{t.upper} is an implementor-name, which a conforming {year} implementation need not define "
                f"({cite(12)}); its mnemonic-name and status condition-names reach the device or switch only "
                f"through it, so a portable test writes {SUITE_SWITCH}, {SUITE_FEATURE}, "
                f"{SUITE_DISPLAY_DEVICE} or {SUITE_ACCEPT_DEVICE}"))
    return issues


def _special_names(env: list[Token]) -> list[SpecialName]:
    """The implementor's names of the SPECIAL-NAMES paragraphs in `env` (one Environment Division's tokens), read clause by
    clause from the 1985 general format (§1985:VI.4.5.2) and the later editions' clauses: each entry `implementor-name-1 [IS]
    mnemonic-name` or its ON STATUS and OFF STATUS form, each ALPHABET clause naming an implementor-name, and the operand of each
    LOCALE and ORDER TABLE clause. A clause the standard defines is skipped as a whole, so a name it declares (an alphabet-,
    class- or symbolic-character name) is never read as an implementor-name."""
    found: list[SpecialName] = []
    n = len(env)

    def word(k: int) -> str:
        return env[k].upper if k < n and env[k].kind == WORD else ""

    def literal_phrase(k: int) -> int:
        while k < n and (env[k].kind in (ALPHANUMERIC, NATIONAL, NUMBER)
                         or word(k) in _LITERAL_PHRASE_WORDS | _FIGURATIVES | {"ALL"}):
            k += 1
        return k

    def in_alphabet(k: int) -> int:
        return k + 2 if word(k) == "IN" else k

    def for_phrase(k: int) -> int:
        """Past `[FOR] {ALPHANUMERIC | NATIONAL}`: FOR is an optional word (§2023:12.3.7.2)."""
        at = k + (word(k) == "FOR")
        return at + 1 if word(at) in ("ALPHANUMERIC", "NATIONAL") else k

    i = 0
    while i < n:
        if not (word(i) == "SPECIAL-NAMES" and i + 1 < n and env[i + 1].kind == PERIOD):
            i += 1
            continue
        i += 2
        while i < n and word(i) not in _AFTER_SPECIAL_NAMES:
            w = word(i)
            if not w:
                i += 1
            elif w == "ALPHABET":
                j = for_phrase(i + 2)
                national = word(j - 1) == "NATIONAL"
                j += word(j) == "IS"
                if word(j) in _STANDARD_ALPHABETS:
                    j += 1
                elif word(j) and word(j) not in _FIGURATIVES | {"ALL"}:
                    found.append(SpecialName(_NATIONAL_CODE_NAME if national else _CODE_NAME, env[j]))
                    j += 1
                i = literal_phrase(j)
            elif w == "SYMBOLIC":
                j = for_phrase(i + 1 + (word(i + 1) == "CHARACTERS"))
                while True:  # a group: names, an optional IS or ARE, integers, and an optional IN phrase
                    k = j
                    while word(k) and word(k) not in {"IS", "ARE"} | _SPECIAL_NAMES_CLAUSES_STANDARD:
                        k += 1
                    named = k > j
                    k += word(k) in ("IS", "ARE")
                    if not (named and k < n and env[k].kind == NUMBER):
                        break
                    while k < n and env[k].kind == NUMBER:
                        k += 1
                    j = in_alphabet(k)
                i = j
            elif w == "CLASS":
                j = for_phrase(i + 2)
                j += word(j) == "IS"
                i = in_alphabet(literal_phrase(j))
            elif w == "CURRENCY":
                j = i + 1 + (word(i + 1) == "SIGN")
                j += word(j) == "IS"
                j += j < n and env[j].kind in (ALPHANUMERIC, NATIONAL)
                if word(j) in ("WITH", "PICTURE"):
                    j += 1 + (word(j) == "WITH")
                    j += word(j) == "SYMBOL"
                    j += j < n and env[j].kind in (ALPHANUMERIC, NATIONAL)
                i = j
            elif w == "DECIMAL-POINT":
                j = i + 1 + (word(i + 1) == "IS")
                i = j + (word(j) == "COMMA")
            elif w in ("CRT", "CURSOR"):  # CRT STATUS IS data-name-2, CURSOR IS data-name-1
                j = i + 1 + (w == "CRT" and word(i + 1) == "STATUS")
                i = j + (word(j) == "IS") + 1
            elif w in ("LOCALE", "ORDER"):  # LOCALE locale-name-1 IS name-or-literal, ORDER TABLE ordering-name-1 IS literal-9
                j = i + 2 + (w == "ORDER")
                j += word(j) == "IS"
                if j < n and env[j].kind != PERIOD:
                    found.append(SpecialName(_LOCALE_OPERAND if w == "LOCALE" else _ORDER_OPERAND, env[j]))
                i = j + 1
            elif w == "DYNAMIC":  # DYNAMIC LENGTH STRUCTURE name IS {[SIGNED] [SHORT] PREFIXED | DELIMITED | name}
                j = i + 1 + (word(i + 1) == "LENGTH")
                j += (word(j) == "STRUCTURE") + 1
                j += word(j) == "IS"
                if word(j) in _DYNAMIC_LENGTH_WORDS:
                    while word(j) in _DYNAMIC_LENGTH_WORDS:
                        j += 1
                else:
                    j += 1
                i = j
            else:
                j = i + 1 + (word(i + 1) == "IS")
                named = bool(word(j)) and word(j) not in {"ON", "OFF"} | _SPECIAL_NAMES_CLAUSES_STANDARD
                j += named
                status = word(j) in ("ON", "OFF")
                while word(j) in ("ON", "OFF"):
                    j += 1
                    j += word(j) == "STATUS"
                    j += word(j) == "IS"
                    j += 1
                if named or status:
                    found.append(SpecialName(_SWITCH_ENTRY if status else _ENTRY, env[i]))
                i = max(j, i + 1)
    return found


# ── Reads of the native collating order beyond the intrinsic functions (kb/Work PB6853) ─────────────────────────────────

#: The words that begin a statement, so end the one before: a SORT or MERGE statement's phrases hold none of them.
_VERBS = frozenset(_DISPLAY_STOP - {"UPON", "WITH", "NO", "ON", "NOT", "AT", "LINE", "COLUMN", "COL", "END-DISPLAY",
                                     "LOCK", "ELSE", "WHEN", "THEN", "OTHER", "ALSO"})
#: The words after ASCENDING or DESCENDING KEY that end a key list: the next phrase of a SORT or MERGE statement or the
#: next clause of an OCCURS clause.
_KEY_LIST_END = frozenset({"ASCENDING", "DESCENDING", "ON", "WITH", "DUPLICATES", "COLLATING", "SEQUENCE", "USING", "GIVING",
                           "INPUT", "OUTPUT", "INDEXED", "DEPENDING", "VALUE", "PICTURE", "PIC", "USAGE"})
_HIGH_LOW = frozenset({"HIGH-VALUE", "HIGH-VALUES", "LOW-VALUE", "LOW-VALUES"})
_CHARACTER_FIGURATIVES = _HIGH_LOW | {"SPACE", "SPACES", "QUOTE", "QUOTES"}
_ARITHMETIC = frozenset("+-*/")
_THRU = frozenset({"THRU", "THROUGH"})
#: Words that end an operand's token run without being one: a condition's connectives and the words of a relational
#: operator.
_NOT_OPERANDS = frozenset({"AND", "OR", "NOT", "IS", "IF", "UNTIL", "WHEN", "ELSE", "THEN", "THAN", "TO", "EQUAL"})


def _is_nonnumeric_class(classes: set[str] | None) -> bool:
    """Whether an operand of these classes makes a comparison nonnumeric: a comparison is numeric only when both operands
    are numeric (§1985:VI.6.3.1.1.1 p1), so a group, an alphanumeric, a numeric-edited or a national item makes it
    nonnumeric, and so does a symbolic character."""
    return bool(classes) and any(c in (ALPHANUMERIC_CLASS, NUMERIC_EDITED_CLASS, NATIONAL_CLASS, SYMBOLIC_CLASS)
                                 or c.startswith(_HOLDING) for c in classes)


def _is_national(classes: set[str] | None) -> bool:
    """Whether an operand of these classes is of class national, so the national sequence orders it (§2002:8.8.4.1.1.8 p1)."""
    return NATIONAL_CLASS in (classes or ())


@dataclass(frozen=True)
class _Read:
    """One operand of a relation condition, read from the tokens: whether it is nonnumeric, whether it is HIGH-VALUE or
    LOW-VALUE (the highest and lowest place of whatever the sequence is, so its order against any character is the same
    in every sequence), the characters of an alphanumeric literal, the character SPACE or QUOTE repeats (`figurative`) and
    the name of an unqualified, unsubscripted data item (`name`). `national` is an operand of class national, `index` an index
    data item. `mixed` is a strongly-typed group of both national and other nonnumeric items, whose order is each sequence's.
    `operand` is what the program writes: the literal, or the data-name without its qualifiers and subscripts."""

    nonnumeric: bool
    end_of_sequence: bool = False
    mixed: bool = False
    literal: str | None = None
    figurative: str | None = None
    name: str | None = None
    national: bool = False
    operand: str | None = None
    index: bool = False


@dataclass(frozen=True)
class _SequenceRead:
    """A read of an order that the program does not settle: the token to report, what reads it, the places the order fixes
    (`_Places`, which says whether the sequence is a locale's and why the read is refused), and what it compares: for each
    comparison the two operands the program writes, or for each sort key the names of the items that hold its values
    (`_RecordContents.carried`), none for a read whose operands no function can take. `silent` for the condition of an IF
    statement that displays nothing (`_displays_nothing`). `held` is every value the operands or the keys can hold, None when the
    program does not say (`_judged_by_the_code_name`)."""

    token: Token
    what: str
    sequence: _Places
    compared: tuple[frozenset[str], ...] = ()
    keys: bool = False
    silent: bool = False
    held: frozenset[str] | None = None


def _qualified_start(tokens: list[Token], e: int) -> int:
    """The index of the data-name that starts the `name OF qualifier` chain ending at `tokens[e]`."""
    while e >= 2 and tokens[e - 1].kind == WORD and tokens[e - 1].upper in ("OF", "IN") and tokens[e - 2].kind == WORD:
        e -= 2
    return e


def _qualifiers(tokens: list[Token], start: int, end: int) -> tuple[str, ...]:
    """The qualifiers written after the data-name at `tokens[start]`, up to `tokens[end]`."""
    return tuple(tokens[m].upper for m in range(start + 2, end + 1, 2) if tokens[m].kind == WORD)


def _read_operand_ending(tokens: list[Token], e: int, lookup: Callable[..., set[str] | None]) -> _Read | None:
    """The operand of a relation condition whose last token is `tokens[e]`, or None when that token is no operand (the
    subject of an abbreviated condition is omitted)."""
    if e < 0:
        return None
    t = tokens[e]
    if e > 0 and tokens[e - 1].kind == PUNCT and tokens[e - 1].text in _ARITHMETIC and (
            t.kind in (NUMBER, WORD) or (t.kind == PUNCT and t.text == ")")):
        return _Read(False)   # the end of an arithmetic expression
    if t.kind in (ALPHANUMERIC, NATIONAL, BOOLEAN):
        if e > 0 and tokens[e - 1].kind == WORD and tokens[e - 1].upper == "ALL":
            return _Read(True, national=t.kind == NATIONAL)
        return _Read(True, literal=_characters(t),
                     national=t.kind == NATIONAL, operand=t.text)
    if t.kind == NUMBER:
        return _Read(False)
    if t.kind == PUNCT and t.text == ")":
        depth, k = 0, e
        while k >= 0:
            if tokens[k].kind == PUNCT and tokens[k].text == ")":
                depth += 1
            elif tokens[k].kind == PUNCT and tokens[k].text == "(":
                depth -= 1
                if depth == 0:
                    break
            k -= 1
        if k <= 0 or tokens[k - 1].kind != WORD:
            return _Read(False)   # a parenthesized arithmetic expression
        if k >= 2 and tokens[k - 2].kind == WORD and tokens[k - 2].upper == "FUNCTION":
            result, _ = _function_result(tokens, k - 2, lookup)
            return _Read(result in (ALPHANUMERIC_CLASS, NATIONAL_CLASS), national=result == NATIONAL_CLASS)
        start = _qualified_start(tokens, k - 1)
        classes = lookup(tokens[start].upper, _qualifiers(tokens, start, k - 1))
        if any(tokens[m].kind == PUNCT and tokens[m].text == ":" for m in range(k, e)):
            # a reference-modified item is of class national when its usage is, else alphanumeric (§2002:8.4.2.3.3 GR2, GR3)
            return _Read(True, national=_is_national(_reference_modified(classes or set())))
        return _Read(_is_nonnumeric_class(classes), national=_is_national(classes), operand=tokens[start].upper,
                     index=INDEX_CLASS in (classes or ()))
    if t.kind == WORD:
        word = t.upper
        if word in _CHARACTER_FIGURATIVES:
            return _Read(True, end_of_sequence=word in _HIGH_LOW,
                         figurative={"SPACE": " ", "SPACES": " ", "QUOTE": '"', "QUOTES": '"'}.get(word))
        if word in ("ZERO", "ZEROS", "ZEROES"):
            return _Read(False)
        if word in _NOT_OPERANDS:
            return None
        if e > 0 and tokens[e - 1].kind == WORD and tokens[e - 1].upper == "FUNCTION":
            result, _ = _function_result(tokens, e - 1, lookup)
            return _Read(result in (ALPHANUMERIC_CLASS, NATIONAL_CLASS), national=result == NATIONAL_CLASS)
        start = _qualified_start(tokens, e)
        classes = lookup(tokens[start].upper, _qualifiers(tokens, start, e))
        return _Read(_is_nonnumeric_class(classes), name=word if start == e else None, national=_is_national(classes),
                     operand=tokens[start].upper, index=INDEX_CLASS in (classes or ()),
                     mixed=_is_national(classes) and _is_nonnumeric_class((classes or set()) - {NATIONAL_CLASS}))
    return None


def _read_operand_starting(tokens: list[Token], j: int, lookup: Callable[..., set[str] | None]) -> _Read | None:
    """The operand of a relation condition whose first token is `tokens[j]`."""
    if j >= len(tokens):
        return None
    t = tokens[j]
    if t.kind == PUNCT and t.text in "+-(":
        return _Read(False)   # a signed number or a parenthesized arithmetic expression
    if t.kind == WORD and t.upper == "ALL" and j + 1 < len(tokens):
        return _Read(True, national=tokens[j + 1].kind == NATIONAL)
    if t.kind == WORD and t.upper == "FUNCTION" and j + 1 < len(tokens):
        end, _, _ = _function_span(tokens, j)
        if end < len(tokens) and tokens[end].kind == PUNCT and tokens[end].text in _ARITHMETIC:
            return _Read(False)
        result, _ = _function_result(tokens, j, lookup)
        return _Read(result in (ALPHANUMERIC_CLASS, NATIONAL_CLASS), national=result == NATIONAL_CLASS)
    if t.kind in (ALPHANUMERIC, NATIONAL, BOOLEAN, NUMBER) or (t.kind == WORD and t.upper not in _NOT_OPERANDS):
        k = j
        while k + 2 < len(tokens) and tokens[k + 1].kind == WORD and tokens[k + 1].upper in ("OF", "IN") and tokens[k + 2].kind == WORD:
            k += 2
        k, _ = skip_parens(tokens, k + 1)
        if k < len(tokens) and tokens[k].kind == PUNCT and tokens[k].text in _ARITHMETIC:
            return _Read(False)
        return _read_operand_ending(tokens, k - 1, lookup)
    return None


def _relation_operators(proc: list[Token]) -> list[tuple[int, int]]:
    """For each ordering relational operator of `proc` (`<`, `>`, `<=`, `>=`, GREATER, LESS, with an optional IS and NOT
    before it and THAN, OR EQUAL TO after it: §1985:VI.6.3.1.1 general format) the index of its first token and the index
    past its last."""
    found: list[tuple[int, int]] = []
    j = 0
    while j < len(proc):
        t = proc[j]
        if (t.kind == PUNCT and t.text in "<>") or (t.kind == WORD and t.upper in ("GREATER", "LESS")):
            start = j
            while start > 0 and proc[start - 1].kind == WORD and proc[start - 1].upper in ("IS", "NOT"):
                start -= 1
            if start > 0 and proc[start - 1].kind == WORD and proc[start - 1].upper == "KEY":
                j += 1   # a START statement's KEY phrase is no relation condition (§1985:VI.4.4.4 GR7 lists conditions only)
                continue
            end = j + 1
            while end < len(proc) and ((proc[end].kind == PUNCT and proc[end].text == "=")
                                       or (proc[end].kind == WORD and proc[end].upper in ("THAN", "OR", "EQUAL", "TO"))):
                end += 1
            found.append((start, end))
            j = end
            continue
        j += 1
    return found


def _operand_values(read: _Read, values: Callable[[str], list[str] | None]) -> list[str] | None:
    """The characters an operand of a relation condition can hold when the program says: an alphanumeric literal's, a
    data item's (`_literal_values`); None when it can hold others, or when it is a figurative constant, whose size is the
    other operand's."""
    if read.literal is not None:
        return [read.literal]
    return values(read.name) if read.name is not None else None


def _relation_settled(left: _Read, right: _Read, places: _Places, values: Callable[[str], list[str] | None]) -> bool:
    """Whether a relation condition of `left` and `right` has the same outcome under every program collating sequence the
    standard allows `places` to stand for: every pair of values its operands can hold (`_operand_values`) compares to a
    definite order (`_Places.compare_values`). A figurative SPACE or QUOTE compared with an operand "is repeated character
    by character on the right until the size of the resultant string is greater than or equal to the number of character
    positions in the associated data item" (§1985:IV.4.2.2.2.3 GRL2.1), so it is judged as that many characters."""
    xs, ys = _operand_values(left, values), _operand_values(right, values)
    if left.figurative is not None and ys is not None:
        xs = [left.figurative * len(y) for y in ys]
    if right.figurative is not None and xs is not None:
        ys = [right.figurative * len(x) for x in xs]
    if xs is None or ys is None:
        return False
    return all(places.compare_values(x, y) is not None for x in xs for y in ys)


def _ordering_relations(proc: list[Token], lookup: Callable[..., set[str] | None], program: _Sequences,
                        values: Callable[[str], list[str] | None]) -> list[_SequenceRead]:
    """The ordering relation conditions of `proc` that read the program collating sequence, each at its first token: a
    relation with a nonnumeric operand ("a comparison is made with respect to a specified collating sequence of
    characters", §1985:VI.6.3.1.1.2 p1), unless one operand is HIGH-VALUE or LOW-VALUE (the highest and lowest place of
    every sequence; two strongly-typed groups are compared item by item, `_Tree.compared_classes`) or the places the sequence fixes order every pair of values the operands can hold (`_relation_settled`; None
    fixes every character's): the national one of `program` when an operand is of class national (§2002:8.8.4.1.1.5 p1,
    §2002:8.8.4.1.1.8 p1), the alphanumeric one otherwise. A relation with an index data item orders the implementor's values
    (`_INDEX_ORDER`)."""
    found: list[_SequenceRead] = []
    subject: _Read | None = None
    for start, end in _relation_operators(proc):
        left = _read_operand_ending(proc, start - 1, lookup)
        if left is None:
            left = subject   # an abbreviated condition: `A > B AND < C` compares A with C
        right = _read_operand_starting(proc, end, lookup)
        if left is None or right is None:
            continue
        subject = left
        operands = (left.operand, right.operand)
        compared = () if None in operands else (frozenset(operands),)
        if left.index or right.index:
            found.append(_SequenceRead(proc[start], "an ordering relation condition", _INDEX_ORDER, compared,
                                       silent=_displays_nothing(proc, start)))
            continue
        if not (left.nonnumeric or right.nonnumeric) or left.end_of_sequence or right.end_of_sequence:
            continue
        fixed = program.of(left.national or right.national)
        if fixed is None and left.mixed and right.mixed:
            fixed = program.of(False)
        if fixed is None or _relation_settled(left, right, fixed, values):
            continue
        xs, ys = _operand_values(left, values), _operand_values(right, values)
        found.append(_SequenceRead(proc[start], "an ordering relation condition", fixed, compared,
                                   silent=_displays_nothing(proc, start),
                                   held=None if xs is None or ys is None else frozenset(xs + ys)))
    return found


def _displays_nothing(proc: list[Token], at: int) -> bool:
    """Whether `proc[at]` is in the condition of an IF statement none of whose statements is a DISPLAY."""
    start = next((k for k in range(at, -1, -1) if proc[k].kind == PERIOD or proc[k].kind == WORD and proc[k].upper in _VERBS), None)
    if start is None or proc[start].upper != "IF":
        return False
    depth = 0
    for t in proc[start:]:
        depth += (t.upper == "IF") - (t.upper == "END-IF")
        if t.kind == PERIOD or depth == 0:
            return True
        if t.kind == WORD and t.upper == "DISPLAY":
            return False
    return True


def _sole_item(tokens: list[Token], i: int, lookup: Callable[..., set[str] | None]) -> str | None:
    """The unqualified, unsubscripted data item that is every argument of the MAX, MIN, ORD-MAX or ORD-MIN reference at `tokens[i]`,
    whose result is then the same in every order, MAX's and MIN's that item; None otherwise."""
    if tokens[i].kind != WORD or tokens[i].upper != "FUNCTION" or tokens[i + 1].upper not in _COMPARING_ARGUMENT_FUNCTIONS:
        return None
    args, k = _function_arguments(tokens, i), 0
    names: set[str | None] = set()
    while k < len(args):
        read = _read_operand_starting(args, k, lookup)
        names.add(_sole_item(args, k, lookup) if args[k].upper == "FUNCTION" else read.name if read is not None else None)
        k = _operand_classes(args, k, lookup)[1]
    return next(iter(names)) if len(names) == 1 else None


def _function_reads(proc: list[Token], lookup: Callable[..., set[str] | None], program: _Sequences,
                    values: Callable[[str], list[str] | None], constants: dict[str, str]) -> list[_SequenceRead]:
    """The references of `proc` to MAX, MIN, ORD-MAX and ORD-MIN whose outcome the program does not settle: they compare their
    arguments "according to the rules for simple conditions" (§1989:A.2.23.4 RV1), so each two of them are judged as the operands of
    an ordering relation are, by the national sequence of `program` when they are national, and index data items by the
    implementor's values (`_INDEX_ORDER`). One argument is compared with nothing, and numeric ones algebraically
    (`_UNSEQUENCED_ARGUMENTS`). The values are `values`' or, for an item that only the arguments of functions name, `constants`'."""
    found: list[_SequenceRead] = []
    for j, t in enumerate(proc[:-1]):
        name = proc[j + 1].upper
        if t.kind != WORD or t.upper != "FUNCTION" or name not in _COMPARING_ARGUMENT_FUNCTIONS:
            continue
        args = _function_arguments(proc, j)
        classes = _argument_classes(args, lookup)
        if _single_argument(args) or classes and classes <= _UNSEQUENCED_ARGUMENTS:
            continue
        places = _INDEX_ORDER if INDEX_CLASS in classes else program.of(_is_national(classes))
        if places is None:
            continue
        held: list[str] | None = []
        operands: list[str | None] = []
        i = 0
        while i < len(args):
            one = _sole_item(args, i, lookup)
            read = replace(_Read(False), name=one, operand=one) if one is not None else _read_operand_starting(args, i, lookup)
            _, i = _operand_classes(args, i, lookup)
            given = None
            if read is not None:
                given = [constants[read.name]] if read.name in constants else _operand_values(read, values)
            operands.append(read.operand if read is not None else None)
            held = None if held is None or given is None else held + given
        if _sole_item(proc, j, lookup) is not None:
            continue   # one item, given twice, equals itself
        if held is None or not places.orders(held):
            compared = () if None in operands else tuple(
                frozenset((a, b)) for n, a in enumerate(operands) for b in operands[n + 1:])
            found.append(_SequenceRead(t, f"FUNCTION {name}", places, compared))
    return found


def _display_sizes(tree: _Tree) -> list[int | None]:
    """The size in character positions of each entry of `tree` that holds alphanumeric characters alone, or national ones
    alone, and no OCCURS clause repeats, or None: an elementary item's is `_positions`, a group sums its items, a REDEFINES entry
    among them adding nothing."""
    sizes: list[int | None] = [None] * len(tree.entries)
    for i in range(len(tree.entries) - 1, -1, -1):  # an item follows its group
        e = tree.entries[i]
        if e.level in (66, 88) or e.occurs:
            continue
        if tree.kids[i]:
            held = [sizes[k] for k in tree.kids[i] if tree.entries[k].redefines is None]
            leaves = [k for k in tree._subtree(i) if not tree.kids[k] and tree.entries[k].level != 88]
            one_kind = len({_is_national({tree.elementary_class(k)}) for k in leaves}) == 1
            sizes[i] = sum(held) if one_kind and None not in held else None
        elif e.picture and tree.usage[i] in (None, _USAGE_DISPLAY, NATIONAL_CLASS):
            sizes[i] = _positions(tree, i)
    return sizes


def _written_out(picture: str) -> str:
    """A PICTURE character-string with its repetitions written out."""
    return re.sub(r"(.)\((\d+)\)", lambda m: m.group(1) * int(m.group(2)), picture.upper())


def _positions(tree: _Tree, i: int) -> int | None:
    """The character positions the PICTURE of the elementary entry `i` counts, all but V and P, and S only with SIGN SEPARATE; None
    for an entry with no PICTURE clause, or one repeated a number of times that a constant-name gives."""
    pic = _written_out(tree.entries[i].picture or "")
    if not pic or "(" in pic:
        return None
    return sum(ch not in "VP" for ch in pic) - (pic.count("S") if tree.sign[i] != "separate" else 0)


def _offsets(tree: _Tree, sizes: list[int | None]) -> list[int | None]:
    """The position of each entry of `tree` in the record that holds it (a level-1 or level-77 entry at 0), or None when
    an item before it has no size (`_display_sizes`); a REDEFINES entry begins where the entry it redefines begins."""
    offsets: list[int | None] = [None] * len(tree.entries)
    for i, e in enumerate(tree.entries):  # a group precedes its items
        p = tree.parent[i]
        if p is None:
            offsets[i] = 0 if 1 <= e.level <= 49 or e.level == 77 else None
            continue
        if offsets[p] is None:
            continue
        before = tree.kids[p][:tree.kids[p].index(i)]
        if e.redefines is not None:
            offsets[i] = next((offsets[k] for k in reversed(before) if tree.entries[k].name == e.redefines), None)
            continue
        held = [sizes[k] for k in before if tree.entries[k].redefines is None]
        offsets[i] = None if None in held else offsets[p] + sum(held)
    return offsets


def _shared_files(environment: list[Token]) -> list[list[str]]:
    """The file-names of the SELECT entries that ASSIGN one name: one external file, so a record one of them writes is a
    record another reads, aligned at its first character as the records of one SAME RECORD AREA are."""
    by_target: dict[str, list[str]] = {}
    for i, t in enumerate(environment):
        if t.kind == WORD and t.upper == "SELECT" and i + 2 < len(environment):
            name = environment[i + 2] if environment[i + 1].upper == "OPTIONAL" else environment[i + 1]
            end = next((k for k in range(i, len(environment)) if environment[k].kind == PERIOD), len(environment))
            assign = next((k for k in range(i, end) if environment[k].kind == WORD and environment[k].upper == "ASSIGN"),
                          None)
            if assign is None:
                continue
            k = assign + 1 + (assign + 1 < end and environment[assign + 1].upper == "TO")
            if k < end:
                by_target.setdefault(environment[k].text.upper(), []).append(name.upper)
    return [files for files in by_target.values() if len(files) > 1]


def _sent_literal(tokens: list[Token], j: int) -> tuple[Token, ...] | None:
    """The literal or figurative constant at `tokens[j]`, with the word ALL before it, that a MOVE, a VALUE clause or a STRING
    sends; None for anything else."""
    if j < len(tokens) and (tokens[j].kind in (ALPHANUMERIC, NATIONAL, BOOLEAN, NUMBER) or (
            tokens[j].kind == WORD and tokens[j].upper in _FIGURATIVES)):
        return (tokens[j],)
    if j + 1 < len(tokens) and tokens[j].kind == WORD and tokens[j].upper == "ALL" and (rest := _sent_literal(tokens, j + 1)):
        return (tokens[j], *rest)
    return None


@dataclass(frozen=True)
class _Write:
    """What one statement puts in the storage of `receiver` (an identifier, or the entry of a file's record): the content of
    `sender`, the `literal`, any digits (`digits`), or, with none of the three, characters the program's text does not tell.
    `whole` when it fills the receiver from its first character, `corresponding` for each item of the two groups by itself.

    `copies` says whether it is a move, whose receiver may take the bytes of the sender as they are (`_StorageFlow`), or a
    store by the receiver's own description (an arithmetic result, INITIALIZE); `unconverted` a move that converts nothing
    whatever its operands are (a device's data, a record of a RECORD VARYING file); `keeps` that the statement reads the
    receiver or leaves a part of it (INSPECT, STRING); `statement` where a SORT or MERGE that copies a file's records begins; `untold` that the content of `sender`, a
    file's record, is none the program gives it. `at`
    names the statement and `how` what it does, for a refusal."""

    receiver: "_Operand | int"
    sender: "_Operand | int | None" = None
    literal: tuple[Token, ...] | None = None
    digits: bool = False
    whole: bool = True
    corresponding: bool = False
    copies: bool = True
    unconverted: bool = False
    keeps: bool = False
    statement: int | None = None
    untold: bool = False
    at: str = ""
    how: str = "writes it as characters"


class _Files:
    """The files of one unit: their records among the entries of its data division, the words of their file description entries, and
    which of them the program writes itself."""

    def __init__(self, unit: SourceUnit, tree: _Tree) -> None:
        self._entries = tree.entries
        self._records: dict[str, list[int]] = {}
        for i, e in enumerate(tree.entries):
            if e.level == 1 and e.record_area is not None:
                self._records.setdefault(e.record_area, []).append(i)
        self._clauses = {s[1].upper: frozenset(t.upper for t in s[2:]) for s in _sentences(unit.data)
                         if len(s) > 1 and s[0].upper in ("FD", "SD")}
        self._unit = unit

    def records(self, file: str) -> list[int]:
        return self._records.get(file, [])

    def read(self, file: str) -> list[int]:
        """The records of `file` a read of it may bring: those a WRITE or REWRITE of the program names, when it names one, for the
        others describe no record of the file, else every one."""
        proc = self._unit.procedure
        written = {proc[j + 1].upper for j, t in enumerate(proc[:-1]) if t.kind == WORD and t.upper in ("WRITE", "REWRITE")}
        records = self.records(file)
        return [i for i in records if self._entries[i].name in written] or records

    def has(self, file: str, clause: str) -> bool:
        return clause in self._clauses.get(file, ())

    def written(self, file: str) -> bool:
        """Does the program open `file`, or another file ASSIGNed to its name, to write it, or give it a SORT's or MERGE's records?"""
        proc = self._unit.procedure
        same = {file}.union(*(files for files in _shared_files(self._unit.environment) if file in files))
        mode = ""
        for j, t in enumerate(proc):
            if t.kind != WORD:
                mode = "" if t.kind == PERIOD else mode
            elif t.upper in ("OUTPUT", "EXTEND", "I-O") and mode in ("OPEN", "INPUT", "WRITES"):
                mode = "WRITES"
            elif t.upper == "INPUT" and mode in ("OPEN", "WRITES"):
                mode = "INPUT"
            elif t.upper in ("OPEN", "GIVING"):
                mode = "OPEN" if t.upper == "OPEN" else "WRITES"
            elif t.upper in _VERBS:
                mode = ""
            elif mode == "WRITES" and t.upper in same:
                return True
        return False


#: The statements that store by the receiver's own description, a numeric result: digits, wherever they go.
_ARITHMETIC_VERBS = frozenset({"ADD", "SUBTRACT", "MULTIPLY", "DIVIDE", "COMPUTE"})
#: The conceptual items an ACCEPT statement moves "according to the rules for the MOVE statement" (§1985:VI.6.5.4 GR6,
#: §2002:14.8.1.3 GR6).
_CLOCK_ITEMS = frozenset({"DATE", "DAY", "DAY-OF-WEEK", "TIME"})


def _sets_attributes(words: list[str]) -> bool:
    """Whether the statement of `words` is a SET of attributes of a screen item (§2002:14.8.35.1 format 6, SET screen-name-1
    ATTRIBUTE ...), which neither reads nor writes the item's content."""
    return words[0] == "SET" and "ATTRIBUTE" in words[2:] and "TO" not in words


def _writes(proc: list[Token], files: _Files) -> list[_Write]:
    """The writes of a procedure division, the one reading of what its statements store: a MOVE, the implied MOVE of a WRITE,
    REWRITE or RELEASE FROM and of a READ or RETURN INTO ("according to the rules for the MOVE statement without the
    CORRESPONDING phrase", and with a RECORD VARYING clause "an alphanumeric group move": §2002:14.8.29.3 GR4b, §2002:14.8.32.3
    GR5b), the records a SORT or MERGE takes from its USING files and gives its GIVING files, an ACCEPT, the operands a STRING
    joins, the sender an UNSTRING splits, the literals an INSPECT puts in, an INITIALIZE, an arithmetic statement, an ALLOCATE
    with the INITIALIZED phrase, and the arguments of a CALL or INVOKE. An item a SET (but not one of a
    screen item's attributes), a RECEIVE or a PERFORM VARYING names is written too."""
    found: list[_Write] = []
    for j, t in enumerate(proc):
        if not (t.kind == WORD and t.upper in _VERBS):
            continue
        verb = t.upper
        words = _statement_words(proc, j)
        at = f"the {verb} at line {t.line}"
        if verb == "MOVE" and "TO" in words:
            to = j + words.index("TO")
            corresponding = words[1] in ("CORRESPONDING", "CORR")
            sender = _operand(proc, j + 1 + corresponding)
            if sender is not None and sender.end != to:
                sender = None   # a function or an expression
            literal = _sent_literal(proc, j + 1)
            found += [_Write(r, sender, literal, corresponding=corresponding, whole=not corresponding, at=at)
                      for r in _operand_list(proc, to + 1)]
        elif verb in ("WRITE", "REWRITE", "RELEASE") and "FROM" in words and (r := _operand(proc, j + 1)) is not None:
            start = j + words.index("FROM") + 1
            into = files.records(words[2]) if words[1] == "FILE" and verb != "RELEASE" else [r]   # `WRITE FILE file-name-1 FROM`
            found += [_Write(x, _operand(proc, start), _sent_literal(proc, start), at=f"the {verb} FROM at line {t.line}",
                             how="moves a group to its record as characters") for x in into]
        elif verb in ("READ", "RETURN") and "INTO" in words and j + 1 < len(proc):
            file = proc[j + 1].upper
            records = files.read(file)
            if not records and files.has(file, "FORMAT"):
                continue   # the record is read by the description of the INTO operand (`_StorageFlow`)
            found += [_Write(r, record, unconverted=record is None or files.has(file, "VARYING"),
                             at=f"the {verb} INTO at line {t.line}", how="moves a record to it as characters")
                      for r in _operand_list(proc, j + words.index("INTO") + 1) for record in records or [None]]
        elif verb in ("SORT", "MERGE") and j + 1 < len(proc):
            for phrase, sends in (("USING", False), ("GIVING", True)):
                named = _operand_list(proc, j + words.index(phrase) + 1) if phrase in words else []
                for mine in files.records(proc[j + 1].upper):
                    for file in named:
                        told = sends or files.written(file.name)
                        found += [_Write(theirs if sends else mine, mine if sends else theirs, untold=not told,
                                         unconverted=True, statement=j, at=f"the {verb} {phrase} at line {t.line}",
                                         how="copies a record to it as characters")
                                  for theirs in (files.records if sends else files.read)(file.name)]
        elif verb == "ACCEPT" and (r := _operand(proc, j + 1)) is not None:
            clock = "FROM" in words[:-1] and words[words.index("FROM") + 1] in _CLOCK_ITEMS
            found.append(_Write(r, digits=clock, unconverted=not clock, at=at))
        elif verb == "STRING" and "INTO" in words and (r := _operand(proc, j + words.index("INTO") + 1)) is not None:
            k, into = j + 1, j + words.index("INTO")
            while k < into:
                op, literal = _operand(proc, k), _sent_literal(proc, k)
                delimiter = proc[k - 1].upper == "BY"   # compared, not copied
                if op is not None and op.name not in ("DELIMITED", "SIZE", "ALL"):
                    if not delimiter:
                        found.append(_Write(r, op, whole=False, keeps=True, at=at))
                    k = op.end
                elif literal is not None:
                    if not delimiter:
                        found.append(_Write(r, literal=literal, whole=False, keeps=True, at=at))
                    k += len(literal)
                else:
                    k += 1
        elif verb == "UNSTRING" and "INTO" in words and (sender := _operand(proc, j + 1)) is not None:
            found += [_Write(r, sender, whole=False, at=at)
                      for r in _unstring_receivers(proc, j + words.index("INTO") + 1)]
        elif verb == "INSPECT" and (r := _operand(proc, j + 1)) is not None:
            if "REPLACING" in words or "CONVERTING" in words:
                puts = [k + 1 for k in range(j + 2, j + len(words) - 1) if proc[k].kind == WORD and proc[k].upper in ("BY", "TO")]
                found += [_Write(r, _operand(proc, k), _sent_literal(proc, k), whole=False, keeps=True, at=at,
                                 how="replaces its characters") for k in puts]
        elif verb == "INITIALIZE" or (verb == "ALLOCATE" and "INITIALIZED" in words):
            space = (Token(WORD, "SPACE", t.line),)
            found += [_Write(r, literal=None if "REPLACING" in words or "VALUE" in words else space, copies=False, at=at)
                      for r in _operand_list(proc, j + 1)]
        elif verb in _ARITHMETIC_VERBS or verb == "PERFORM" and "VARYING" in words:
            found += [_Write(op, digits=True, copies=False, at=at) for op in _operands_among(proc, j + 1, j + len(words))]
        elif _sets_attributes(words):
            continue
        elif verb in ("CALL", "INVOKE", "SET", "RECEIVE"):
            found += [_Write(op, copies=False, at=at) for op in _operands_among(proc, j + 1, j + len(words))]
    return found


def _operands_among(tokens: list[Token], j: int, end: int) -> list[_Operand]:
    """The identifiers among `tokens[j:end]`, wherever they stand."""
    found: list[_Operand] = []
    while j < end:
        op = _operand(tokens, j)
        if op is not None:
            found.append(op)
        j = op.end if op is not None else j + 1
    return found


def _unstring_receivers(tokens: list[Token], j: int) -> list[_Operand]:
    """The receivers of an UNSTRING from the word after INTO: each identifier but those of DELIMITER IN and COUNT
    IN (§1985:VI.6.27.2 format)."""
    found: list[_Operand] = []
    while (op := _operand(tokens, j)) is not None and op.name not in ("POINTER", "TALLYING", "OVERFLOW"):
        if op.name in ("DELIMITER", "COUNT"):
            j = op.end  # `_operand` read IN and the item as a qualifier of the phrase word
            if not op.qualifiers:
                skipped = _operand(tokens, j)
                j = skipped.end if skipped is not None else j + 1
            continue
        found.append(op)
        j = op.end
        while j < len(tokens) and tokens[j].kind == PUNCT and tokens[j].text == ",":
            j += 1
    return found


class _RecordContents:
    """What a program puts in the items of its records, read from its text: the literals, figurative constants and VALUE clauses
    that reach an item through every write into its storage (`_writes`) and every entry that shares a part of it
    (`_Tree.may_overlap`: a group above it, an item in it, a REDEFINES, the records of one file, of one SAME RECORD AREA or of the
    files one ASSIGN names). They are the only evidence a program gives of what its files hold."""

    def __init__(self, unit: SourceUnit) -> None:
        self.tree = tree = _Tree(_entries(unit.data, types=unit.types), same_record_areas(unit.environment) + _shared_files(unit.environment))
        self.sizes = _display_sizes(tree)
        self.offsets = _offsets(tree, self.sizes)
        self.files = _Files(unit, tree)
        self.writes = _writes(unit.procedure, self.files)
        self.base = [tree.area[tree.lineage(i)[-1]] for i in range(len(tree.entries))]
        self.initial: dict[int, tuple[Token, ...]] = {}
        self.justified: set[int] = set()
        self.by_name: dict[str, list[int]] = {}
        for i, e in enumerate(tree.entries):
            if e.name is not None and e.level not in (66, 88):
                self.by_name.setdefault(e.name, []).append(i)
        for sentence in _sentences(unit.data):
            if _level(sentence) in (None, 88) or sentence[1].kind != WORD:
                continue
            words = [w.upper for w in sentence]
            for i in self.by_name.get(words[1], ()):
                if {"JUSTIFIED", "JUST"} & set(words):
                    self.justified.add(i)
                for k in (k + 1 for k, w in enumerate(words) if w in ("VALUE", "VALUES")):
                    if (literal := _sent_literal(sentence, k + (words[k:k + 1] in (["IS"], ["ARE"])))) is not None:
                        self.initial[i] = literal

    def named(self, x: "_Operand | int") -> list[int]:
        """The entries an operand names, those its qualifiers settle first."""
        if isinstance(x, int):
            return [x]
        found = self.by_name.get(x.name, [])
        settled = [i for i in found if set(x.qualifiers) <= self.tree.holders(i) | {self.tree.entries[self.tree.lineage(i)[-1]].record_area}
                   ] if x.qualifiers else []
        return settled or found

    def _filled(self, literal: tuple[Token, ...], i: int, moved: bool) -> str | None:
        """The characters entry `i` holds after `literal` is `moved` to it or is its VALUE; None for HIGH-VALUE and LOW-VALUE, the
        highest and lowest place of every sequence."""
        size = self.sizes[i]
        if literal[-1].kind == NUMBER:
            digits = "".join(ch for ch in literal[-1].text if ch.isdigit())
            picture = set() if self.tree.is_group(i) else set(_written_out(self.tree.entries[i].picture or ""))
            if size is None or not picture or picture & set("XAN1"):
                return digits if size is None else digits.ljust(size)[:size]
            shown = digits.rjust(size, "0")[-size:]
            blank = len(shown) - len(shown.lstrip("0")) if "Z" in picture else 0
            return " " * blank + shown[blank:]
        if size is None:
            t = literal[-1]
            return _FIGURATIVE_FILL.get(t.upper) if t.kind == WORD else _characters(t)
        return _fill(list(literal), size, moved and i in self.justified)

    def width(self, item: _Operand) -> int | None:
        """The size of `item` in characters, None when its description does not tell it."""
        found = {self.sizes[i] for i in self.named(item)}
        return found.pop() if len(found) == 1 else None

    def values(self, item: _Operand, statement: int | None = None) -> list[str] | None:
        """The values the program puts in `item`, each cut to its size: every two of them are to be compared (`_Places.orders`).
        A literal that reaches a part of it stands in each value, and in place of what else reaches that part (`_built`). When some
        reach it at a position the text does not tell, every character it receives, one by one, and the space, for any of
        them may stand at any position. Empty when it puts nothing in, None when it puts in something the text does not tell. For
        the key of the SORT or MERGE at `statement`, the records another such statement takes from its USING files are none
        of its."""
        tree, sizes, offsets = self.tree, self.sizes, self.offsets
        items, width = self.named(item), self.width(item)
        sorted_records = {r for i in items if statement is not None and (area := tree.entries[tree.lineage(i)[-1]].record_area)
                          for r in self.files.records(area)}
        reached: set[tuple[int, int | None, bool]] = set()
        todo: list[tuple[int, int | None, bool]] = [(i, 0, False) for i in items]
        parts: dict[tuple[int, int], list[str]] = {}   # by where the part begins in the item and its size, the literals
        loose = ""

        while todo:
            # an entry, where the item begins in it (before it, when negative; None when that is not followed), and whether the entry is
            # moved to the item, so spaces follow its last character
            i, at, moved = todo.pop()
            if (i, at, moved) in reached:
                continue
            reached.add((i, at, moved))
            puts = [(self._filled(self.initial[i], i, False), at)] if i in self.initial else []
            for y in range(len(tree.entries)):
                if tree.entries[y].level in (66, 88) or not tree.may_overlap(i, y):
                    continue
                there = None
                if at is not None and self.base[i] == self.base[y] and offsets[i] is not None and offsets[y] is not None:
                    there = offsets[i] + at - offsets[y]  # where the item begins in entry y
                    if width is None:
                        there = there if there >= 0 else None
                    elif there + width <= 0 or sizes[y] is not None and there >= sizes[y]:
                        continue  # y holds none of the item
                todo.append((y, there, False))
            for w in self.writes:
                if i not in self.named(w.receiver) or i in sorted_records and w.statement not in (None, statement):
                    continue
                refmod = any(isinstance(x, _Operand) and x.refmod for x in (w.receiver, w.sender))
                there = at if w.whole and not refmod else None
                if w.untold:
                    return None
                if w.sender is not None:
                    todo.extend((s, there, there is not None) for s in self.named(w.sender))
                elif w.literal is not None:
                    puts.append((self._filled(w.literal, i, True), there))
                elif w.digits:
                    puts += [(d * (sizes[i] or 1), there) for d in "0123456789"]
                else:
                    return None
            for value, where in puts:
                if value is None:
                    continue
                if where is None or width is None and where < 0:
                    loose += value
                    continue
                part = value[max(where, 0):] if width is None else value[max(where, 0):where + width]
                if moved and width is not None and where >= 0:
                    part = part.ljust(width)
                parts.setdefault((max(-where, 0), len(part)), []).append(part)
        built = None if loose else _built(parts, width)
        if built is None:
            return sorted({" ", *loose, *(c for found in parts.values() for part in found for c in part)})
        return built

    def carried(self, item: _Operand) -> frozenset[str]:
        """The names of the items that hold the values of `item`: it, each that takes its place in a copy of the storage it is
        in, and each whose storage it is."""
        reached: set[tuple[int, int]] = set()
        todo = [(i, 0) for i in self.named(item)]
        while todo:
            i, at = todo.pop()   # an entry, and where the values begin in it
            if (i, at) in reached:
                continue
            reached.add((i, at))
            for y in range(len(self.tree.entries)):
                if self.tree.may_overlap(i, y) and self.base[i] == self.base[y] and self.offsets[i] is not None and (
                        self.offsets[y] is not None):
                    there = self.offsets[i] + at - self.offsets[y]
                    if there >= 0 and (self.sizes[y] is None or there < self.sizes[y]):
                        todo.append((y, there))
            for w in self.writes:
                if w.whole and w.sender is not None and i in self.named(w.sender):
                    todo += [(r, at) for r in self.named(w.receiver)]
        return frozenset({item.name} | {name for i, at in reached if at == 0 and (name := self.tree.entries[i].name) is not None})

    def leads(self, part: _Operand, key: _Operand) -> bool:
        """Does `part` begin at the first character of `key`?"""
        return any(self.base[a] == self.base[b] and self.offsets[a] is not None and self.offsets[a] == self.offsets[b]
                   for a in self.named(part) for b in self.named(key))


#: The most values `_built` makes of one item, whose every two are then compared.
_MOST_VALUES = 256


def _built(parts: dict[tuple[int, int], list[str]], width: int | None) -> list[str] | None:
    """The values of an item of `width` characters that each of `parts` reaches, by where the part begins and its size: those that fill
    it, each with every choice of the smaller parts in its place, on spaces when none fills it; None when they are too many."""
    whole = [p for (at, size), found in parts.items() if at == 0 and (width is None or size == width) for p in found]
    values = list(dict.fromkeys(whole))
    smaller = {k: list(dict.fromkeys(found)) for k, found in parts.items() if width is not None and k != (0, width) and k[1]}
    if smaller and not values:
        values = [" " * width]
    for (at, size), found in smaller.items():
        values = list(dict.fromkeys(v[:at] + p + v[at + size:] for v in values for p in (v[at:at + size], *found)))
        if len(values) > _MOST_VALUES:
            return None
    return values if len(values) <= _MOST_VALUES else None


#: The words that begin a clause of a file control entry, or belong to one, so none is a data-name of the clause before it.
_FILE_CONTROL_WORDS = frozenset({"IS", "ALTERNATE", "ACCESS", "ASSIGN", "COLLATING", "DUPLICATES", "FILE", "INDEXED", "LOCK", "MODE", "ORGANIZATION",
                                 "PADDING", "RECORD", "RESERVE", "SEQUENCE", "SHARING", "SOURCE", "STATUS", "SUPPRESS", "WITH"})


class _IndexedFile:
    """The file control entry `sentence` of an indexed file: its record keys, the prime one first, each with the items it is made of
    (itself, or those of its SOURCE phrase, §2002:12.3.4.12.1), whether its access mode is sequential, and the sequence each key
    follows: its file's COLLATING SEQUENCE clause's, or the native one the implementor defines (§2002:12.3.4.6.3 GR2 to GR6)."""

    def __init__(self, sentence: list[Token], environment: list[Token]) -> None:
        words = [t.upper if t.kind == WORD else "" for t in sentence]
        self.keys: dict[str, list[_Operand]] = {}
        self.sequential = not {"RANDOM", "DYNAMIC"} & set(words)
        self.sequences = _NATIVE_FILE
        self.own: dict[str, _Places | None] = {}

        def operands(k: int) -> list[_Operand]:
            found: list[_Operand] = []
            while k < len(words) and words[k] not in _FILE_CONTROL_WORDS and (op := _operand(sentence, k)) is not None:
                found.append(op)
                k = op.end
            return found

        for i, w in enumerate(words):
            if w == "RECORD":
                k = i + 1
                while words[k:k + 1] in (["KEY"], ["IS"]):
                    k += 1
                if words[k:k + 1] == ["DELIMITER"] or not (named := operands(k)[:1]):
                    continue
                end = named[0].end
                source = words[end:end + 1] == ["SOURCE"]
                prime = words[i - 1] != "ALTERNATE"
                made_of = operands(end + 1 + (words[end + 1:end + 2] == ["IS"])) if source else named
                self.keys = {named[0].name: made_of, **self.keys} if prime else {**self.keys, named[0].name: made_of}
            elif w == "SEQUENCE" and words[i + 1:i + 2] == ["OF"]:
                named = operands(i + 2)
                end = named[-1].end if named else i + 2
                k = end + (words[end:end + 1] == ["IS"])
                for op in named:
                    self.own[op.name] = alphabet_places(environment, words[k]) if k < len(words) else _Places({})
            elif w == "SEQUENCE":
                self.sequences = _NATIVE_FILE.named(sentence, i + 1, environment)
        for places in (self.sequences.alphanumeric, self.sequences.national, *self.own.values()):
            if places is not None and places.locale is None:
                places.why = _FILE_ORDER

    def sequence(self, key: str, national: bool) -> _Places | None:
        """The places of the sequence `key` follows; those of the file's native one for an alphabet that is NATIVE, or that lists
        nothing the lint reads."""
        places = self.own[key] if key in self.own else self.sequences.of(national)
        return _NATIVE_FILE.of(national) if places is not None and not places.rank and places.locale is None else places


def _indexed_files(environment: list[Token], configuration: list[Token]) -> dict[str, _IndexedFile]:
    """The indexed files of an environment division, by file-name; `configuration` defines their alphabets."""
    found: dict[str, _IndexedFile] = {}
    for sentence in _sentences(environment):
        words = [t.upper for t in sentence]
        if "SELECT" in words and "INDEXED" in words:
            sentence, words = sentence[words.index("SELECT") + 1:], words[words.index("SELECT") + 1:]
            found[words[words[0] == "OPTIONAL"]] = _IndexedFile(sentence, configuration)
    return found


def _file_order_reads(unit: SourceUnit, lookup: Callable[..., set[str] | None], environment: list[Token],
                      contents: Callable[[], _RecordContents]) -> list[_SequenceRead]:
    """The START statements of `unit` that follow the order of an indexed file's nonnumeric key. A START sets the position
    of the first record, in the order of the key of reference, whose key satisfies the comparison, both cut to the length of its
    operand or of the LENGTH phrase (§2002:14.8.37.3 GR13, GR16, GR17c; "according to the collating sequence of the file", §1985:IX.4.7.4
    GR4), so the order says which record it finds: among all of them for an ordering relation, FIRST and LAST, and for EQUAL (or no
    KEY phrase) among those whose keys begin with the same characters of that length, which are none when it is the whole key's.
    The order is the file's (`_IndexedFile.sequence`), which no PROGRAM COLLATING SEQUENCE clause changes, and it is settled when
    it orders every two such values the program puts in the key (`_RecordContents.values`); the native alphanumeric one by the order
    ASCII and EBCDIC share (`_SharedOrder`)."""
    files = _indexed_files(unit.environment, environment)
    proc = unit.procedure
    found: list[_SequenceRead] = []

    def unsettled(name: str, file: _IndexedFile, key: str, alike: int | None) -> _Places | None:
        """The places that do not settle the order of the records of `name` whose `key` begins with the same `alike` characters, all
        of them when that is None."""
        for item in file.keys.get(key, ()):
            classes, width = lookup(item.name, item.qualifiers), contents().width(item)
            if alike is None or width is None or alike < width:
                places = file.sequence(key, _is_national(classes)) if _is_nonnumeric_class(classes) else None
                held = contents().values(item) if places is not None else []
                if places is not None and (held is None or not places.orders(held, alike or 0)
                                           or not held and not contents().files.written(name)):
                    return places
            alike = max(alike - width, 0) if alike is not None and width is not None else alike
        return None

    for j, t in enumerate(proc[:-1]):
        file = files.get(proc[j + 1].upper) if t.kind == WORD and t.upper == "START" else None
        if file is None or not file.keys:
            continue
        statement = proc[j:_statement_after(proc, j)]
        words = [w.upper for w in statement]
        key, alike = next(iter(file.keys)), None
        if not {"FIRST", "LAST"} & set(words):
            k = words.index("KEY") + 1 if "KEY" in words else len(words)
            relation = set()
            while k < len(words) and (statement[k].kind == PUNCT or words[k] in _RELATION_WORDS):
                relation.add(words[k])
                k += 1
            operand = _operand(statement, k)
            if operand is None or words[k - 1] == "INVALID":
                continue   # no KEY phrase: EQUAL to the whole prime key (§2002:14.8.37.3 GR15)
            if operand.name in file.keys:
                key = operand.name
                sizes = [contents().width(item) for item in file.keys[key]]
                length = sum(sizes) if None not in sizes else None
            else:
                key = next((name for name, items in file.keys.items() if items and contents().leads(operand, items[0])), key)
                length = contents().width(operand)
            whole = operand.name in file.keys and "LENGTH" not in words
            if "LENGTH" in words:
                given = statement[words.index("LENGTH") + 1:][:1]
                length = int(given[0].text) if given and given[0].text.isdecimal() else 0
            if relation <= {"IS", "=", "EQUAL", "TO"}:
                if whole:
                    continue
                alike = length or 0
        if (places := unsettled(proc[j + 1].upper, file, key, alike)) is not None:
            found.append(_SequenceRead(t, "a START on an indexed file that follows the order of a nonnumeric key", places))
    return found


#: The words of the relational operator of a START statement's KEY phrase (§2002:14.8.37.1).
_RELATION_WORDS = frozenset({"IS", "NOT", "EQUAL", "TO", "GREATER", "LESS", "THAN", "OR"})


def _statement_after(proc: list[Token], j: int) -> int:
    """The index past the statement that begins at `proc[j]`: at the next period or the next statement's verb."""
    k = j + 1
    while k < len(proc) and proc[k].kind != PERIOD and not (proc[k].kind == WORD and proc[k].upper in _VERBS):
        k += 1
    return k


def _qualifiers_at(tokens: list[Token], i: int) -> tuple[str, ...]:
    """The qualifiers written from `tokens[i]` on."""
    end = _past_qualifiers(tokens, i)
    return tuple(t.upper for t in tokens[i + 1:end:2])


def _key_names(tokens: list[Token]) -> list[tuple[str, tuple[str, ...]]]:
    """The keys the ASCENDING and DESCENDING KEY phrases of `tokens` (a SORT or MERGE statement, or an OCCURS entry) name,
    each with the qualifiers written after it."""
    keys: list[tuple[str, tuple[str, ...]]] = []
    i = 0
    while i < len(tokens):
        if not (tokens[i].kind == WORD and tokens[i].upper in ("ASCENDING", "DESCENDING")):
            i += 1
            continue
        i += 1
        while i < len(tokens) and tokens[i].kind == WORD and tokens[i].upper in ("KEY", "IS"):
            i += 1
        while i < len(tokens) and tokens[i].kind == WORD and tokens[i].upper not in _KEY_LIST_END:
            if tokens[i].upper == "IN" and i + 1 < len(tokens) and tokens[i + 1].upper == "ORDER":
                break
            name, qualifiers = tokens[i].upper, []
            i += 1
            while i + 1 < len(tokens) and tokens[i].upper in ("OF", "IN") and tokens[i + 1].kind == WORD:
                qualifiers.append(tokens[i + 1].upper)
                i += 2
            i, _ = skip_parens(tokens, i)
            keys.append((name, tuple(qualifiers)))
    return keys


def _sort_reads(unit: SourceUnit, j: int, lookup: Callable[..., set[str] | None], environment: list[Token],
                program: _Sequences, values: Callable[..., list[str] | None],
                contents: Callable[[], "_RecordContents"]) -> list[_SequenceRead]:
    """The reads of the SORT or MERGE statement at `unit.procedure[j]` that order a nonnumeric key by a sequence that does not
    settle the order of the values the key can hold: "The program collating sequence established in the OBJECT-COMPUTER
    paragraph is applied to any nonnumeric merge or sort keys unless the COLLATING SEQUENCE phrase is specified in the
    respective SORT or MERGE statement" (§1985:VI.4.4.4 GR8), whose word COLLATING is optional (§2002:14.8.36.1), and from 2002
    each class of key has its own sequence (`_Sequences.named`). A key the lint cannot class is a nonnumeric one. The order of the
    records is settled when the places the sequence fixes order every two values the key can hold: a table's (`_literal_values`), or
    a sort file's, which the program releases or a USING file it writes brings (`_RecordContents`). A SORT without a DUPLICATES phrase
    also needs that no two different values stand at one place: the records of equal keys come back in an undefined order
    (§1985:XI.4.4.4 GR4), where a MERGE "Follows the order of the associated input files" (§2002:14.8.23.3 GR4a)."""
    statement = unit.procedure[j:_statement_after(unit.procedure, j)]
    words = [t.upper for t in statement]
    ordering = program
    if "SEQUENCE" in words:
        ordering = program.named(statement, words.index("SEQUENCE") + 1, environment)
    ties = words[0] == "MERGE" or "DUPLICATES" in words

    def key_values(name: str, q: tuple[str, ...]) -> list[str] | None:
        if contents().files.records(words[1]):
            return contents().values(_Operand(name, q, False, statement[0], j), j)
        return values(name, table=True)

    def settled(name: str, q: tuple[str, ...], places: _Places) -> bool:
        held = key_values(name, q)
        return bool(held) and places.orders(held) and (
            ties or all(places.compare_values(x, y) for i, x in enumerate(held) for y in held[i + 1:]))

    keys = _key_names(statement)
    if not keys and not contents().files.records(words[1]):
        # "If data-name-1 is omitted, the data item referenced by data-name-2 is the key data item" (§2002:14.8.36.3 GR22), and with
        # no KEY phrase the table's own says the sequence (GR20)
        table = next((s for s in _sentences(unit.data) if _level(s) is not None and s[1].upper == words[1]), [])
        keys = [(words[1], _qualifiers_at(statement, 2))] if {"ASCENDING", "DESCENDING"} & set(words) else _key_names(table)

    unsettled: dict[bool, list[str]] = {}
    for name, q in keys:
        classes = lookup(name, q)
        national = _is_national(classes)
        if (_is_nonnumeric_class(classes) or not classes) and (places := ordering.of(national)) is not None and not settled(
                name, q, places):
            unsettled.setdefault(national, []).append(name)
    def carried(name: str) -> frozenset[str]:
        return frozenset().union(*(contents().carried(_Operand(n, q, False, statement[0], j)) for n, q in keys if n == name))

    def held_by(names: list[str]) -> frozenset[str] | None:
        held = [key_values(n, q) for n, q in keys if n in names]
        return None if None in held else frozenset().union(*held)

    return [_SequenceRead(statement[0], f"a {words[0]} on a nonnumeric key", ordering.of(national),
                          tuple(carried(name) for name in names), keys=True, held=held_by(names))
            for national, names in unsettled.items()]


def _range_settled(places: _Places, low: str, high: str, held: list[str] | None) -> bool:
    """Whether a THRU range of the alphanumeric literals `low` and `high` holds a value of `held` (what its item can hold,
    `_literal_values`) or not the same way under every program collating sequence the places `places` stand for. "The
    range of values includes all permissible values of the selection subject that are greater than or equal to the first
    operand and less than or equal to the second operand according to the rules for comparison" (§1985:VI.6.13.4 GR1g) and
    a conditional variable "is tested to determine whether or not its value falls in this range, including the end
    values" (§1985:VI.6.3.1.3 p2): a
    value is out when it is below `low` or above `high`, in when it is neither below the one nor above the other, and either
    answer is fixed when the places that decide it are."""
    if held is None:
        return False
    for v in held:
        below, above = places.compare_values(v, low), places.compare_values(v, high)
        if below == -1 or above == 1:
            continue   # out of the range, whatever the other bound's place is
        if below is None or above is None:
            return False
    return True


def _range_settled_for_any_value(places: _Places, low: str, high: str, width: int | None) -> bool:
    """Whether the places `places` stand for say of every value of an item of `width` characters that it is in the THRU range
    from `low` to `high` or that it is not, whatever the program puts in the item. They do when each character of the two
    bounds, extended with spaces to the item's size, has a fixed place: a listed character compares with it by the clause,
    and an unlisted one is "greater than any of the explicitly specified characters" (§1985:VI.4.5.4 GR4d.3;
    §2023:12.3.7.4 GR7k3). A character the clause lists twice (`unsure`) has no place a value could be held to."""
    if width is None or places.unsure:
        return False
    size = max(width, len(low), len(high))
    return all(places.place(c) is not None for c in low.ljust(size) + high.ljust(size))


def _thru_ranges_of_characters(tokens: list[Token], bounds: _Sequences, held: Callable[[int], list[str] | None],
                               width: Callable[[int], int | None], environment: list[Token]) -> list[_SequenceRead]:
    """The reads at the THRU and THROUGH words of `tokens` between two different alphanumeric or national literals whose range is not
    settled for the values `held` gives for the word at an index (`_range_settled`), nor for every value of an item of the size
    `width` gives for it (`_range_settled_for_any_value`): the values they bound are the
    characters between the two in the sequence of the operands' class among `bounds`, or
    of the alphabet named after the range (`_sequence_named`)."""
    def unsettled(j: int) -> _Places | None:
        low, high = _characters(tokens[j - 1]), _characters(tokens[j + 1])
        fixed = bounds.of(tokens[j - 1].kind == NATIONAL)
        if (own := _sequence_named(tokens[j + 2:j + 4], environment)) is not None:
            fixed = alphabet_places(environment, own)
        settled = fixed is None or low is not None and high is not None and (
            _range_settled(fixed, low, high, held(j)) or _range_settled_for_any_value(fixed, low, high, width(j)))
        return None if settled else fixed

    return [_SequenceRead(t, "a THRU range of nonnumeric literals", sequence) for j, t in enumerate(tokens)
            if t.kind == WORD and t.upper in _THRU and 0 < j < len(tokens) - 1
            and tokens[j - 1].kind in (ALPHANUMERIC, NATIONAL) and tokens[j + 1].kind == tokens[j - 1].kind
            and tokens[j - 1].text != tokens[j + 1].text and (sequence := unsettled(j)) is not None]


def _sequence_named(phrase: list[Token], environment: list[Token]) -> str | None:
    """The alphabet-name-1 of `phrase`, a condition-name's or a content-validation entry's VALUE clause (§2002:13.16.61.1,
    §2014:13.18.63.1, §2023:13.18.63.2, formats 3 and 5) or the words after the range of an EVALUATE's WHEN (§2002:14.8.13.1,
    §2014:14.9.13.1, §2023:14.9.13.2), whose sequence bounds the range in place of the implementor's, or None. Each format
    prints `[ IN alphabet-name-1 ]` with IN an optional word, so the name is known by the ALPHABET clause that defines it and
    not by the word before it: no other operand of these formats may be an alphabet-name."""
    return next((t.upper for t in phrase if t.kind == WORD and _alphabet_start(environment, t.upper) is not None), None)


def _of_evaluate_subject[T](proc: list[Token], j: int, known: Callable[[str], T | None]) -> T | None:
    """What `known` says of the one subject of the EVALUATE statement that holds `proc[j]`, by its data-name (the values it can
    hold, `_literal_values`; its size, `_character_sizes`), or None for a statement of several subjects (an ALSO phrase before `j`), a subject that is not one unqualified data-name, or a
    word outside an EVALUATE."""
    depth = 0
    for e in range(j - 1, -1, -1):
        t = proc[e]
        if t.kind == PERIOD:
            return None
        if t.kind == WORD and t.upper == "END-EVALUATE":
            depth += 1
        elif t.kind == WORD and t.upper == "EVALUATE":
            if depth:
                depth -= 1
                continue
            when = next((k for k in range(e + 1, j) if proc[k].kind == WORD and proc[k].upper == "WHEN"), None)
            if when is None or when != e + 2 or any(proc[k].kind == WORD and proc[k].upper == "ALSO" for k in range(e, j)):
                return None
            subject = proc[e + 1]
            return known(subject.upper) if subject.kind == WORD and subject.upper not in ("TRUE", "FALSE") else None
    return None


#: The runs of characters that sit side by side in the ASCII and in the EBCDIC native character set, so a CLASS clause's
#: THRU range inside one holds the same characters in each: the digits and each case's three runs of letters
#: (DESIGN-conformance-suite.md section 3.3: the 1985 standard makes no character contiguous).
_CONTIGUOUS_IN_ASCII_AND_EBCDIC = ("0123456789", "ABCDEFGHI", "JKLMNOPQR", "STUVWXYZ", "abcdefghi", "jklmnopqr", "stuvwxyz")


def _class_ranges_of_characters(environment: list[Token]) -> list[Token]:
    """The THRU and THROUGH words of the CLASS clauses of a SPECIAL-NAMES paragraph (`environment`) between two different
    alphanumeric literals that do not lie in one run of characters the ASCII and the EBCDIC native character sets keep
    side by side (`_CONTIGUOUS_IN_ASCII_AND_EBCDIC`). "The contiguous characters in the native character set beginning with the character
    specified by the value of literal-4, and ending with the character specified by the value of literal-5, are included"
    (§1985:VI.4.5.4 GR10), so the characters of a range are the native character set's, and no PROGRAM COLLATING SEQUENCE
    changes them. A CLASS clause ends at the next clause of the paragraph or at its period."""
    found: list[Token] = []
    in_class = False
    for j, t in enumerate(environment):
        if t.kind == PERIOD:
            in_class = False
        elif t.kind == WORD and t.upper in _SPECIAL_NAMES_CLAUSES:
            in_class = t.upper == "CLASS"
        elif in_class and t.kind == WORD and t.upper in _THRU and 0 < j < len(environment) - 1:
            before, after = environment[j - 1], environment[j + 1]
            if before.kind == ALPHANUMERIC and after.kind == ALPHANUMERIC and before.text != after.text:
                low, high = before.text[1:-1], after.text[1:-1]
                if not any(len(low) == len(high) == 1 and low in run and high in run for run in _CONTIGUOUS_IN_ASCII_AND_EBCDIC):
                    found.append(t)
    return found


def _search_all_reads(unit: SourceUnit, lookup: Callable[..., set[str] | None], program: _Sequences,
                      values: Callable[..., list[str] | None]) -> list[_SequenceRead]:
    """The SEARCH ALL statements of `unit` that name a table's nonnumeric key whose order the program does not settle. Its
    results are predictable only when "The data in the table is ordered in the same manner as described in the KEY IS phrase"
    (§1985:VI.6.22.4 GR3a), and the order of a nonnumeric key is the program collating sequence's, so what the search finds is
    the sequence's. It is settled when the places the sequence of the key's class fixes order every two values the occurrences
    of the key hold (`_literal_values`, `table`) and each of them against the operand it is compared with."""
    proc = unit.procedure
    keys = {name for sentence in _sentences(unit.data) for name, q in _key_names(sentence)
            if _is_nonnumeric_class(lookup(name, q))}

    def sequence(b: int) -> _Places | None:
        key = _read_operand_starting(proc, b, lookup)
        return program.of(key is not None and key.national)

    def settled(b: int, places: _Places) -> bool:
        held = values(proc[b].upper, table=True)
        k, _ = skip_parens(proc, b + 1)
        while k < len(proc) and proc[k].text.upper() in ("IS", "EQUAL", "TO", "="):
            k += 1
        operand = _read_operand_starting(proc, k, lookup)
        given = _operand_values(operand, values) if operand is not None else None
        return held is not None and given is not None and places.orders(held) and all(
            places.compare_values(x, y) is not None for x in held for y in given)

    found: list[_SequenceRead] = []
    for j, t in enumerate(proc[:-1]):
        if t.kind == WORD and t.upper == "SEARCH" and proc[j + 1].kind == WORD and proc[j + 1].upper == "ALL":
            end = j + 2
            while end < len(proc) and proc[end].kind != PERIOD and not (proc[end].kind == WORD and proc[end].upper == "END-SEARCH"):
                end += 1
            unsettled = {name: places for b in range(j, end) if proc[b].kind == WORD and (name := proc[b].upper) in keys
                         and (places := sequence(b)) is not None and not settled(b, places)}
            if unsettled:
                found.append(_SequenceRead(t, "a SEARCH ALL of a nonnumeric key", next(iter(unsettled.values())),
                                           tuple(frozenset({name}) for name in sorted(unsettled))))
    return found


def _locale_comparisons(proc: list[Token]) -> list[tuple[str, frozenset[str]]]:
    """For each FUNCTION LOCALE-COMPARE of `proc` the locale it uses, the one its third argument names or the current one
    (`_CURRENT_LOCALE`), and the two operands it compares as the program writes them (`_SequenceRead.compared`)."""
    found: list[tuple[str, frozenset[str]]] = []
    for j, t in enumerate(proc[:-1]):
        if not (t.kind == WORD and t.upper == "FUNCTION" and proc[j + 1].upper == "LOCALE-COMPARE"):
            continue
        args, k, operands = _function_arguments(proc, j), 0, []
        while k < len(args):
            a = args[k]
            if a.kind == WORD and a.upper == "FUNCTION":
                operands.append("")   # a result, which no other statement of the program names
                k = _function_span(args, k)[0]
                continue
            if a.kind in (WORD, ALPHANUMERIC, NATIONAL):
                operands.append(a.upper if a.kind == WORD else a.text)
            k += 1
            while k + 1 < len(args) and args[k].kind == WORD and args[k].upper in ("OF", "IN"):
                k += 2
            k, refmod = skip_parens(args, k) if a.kind == WORD else (k, False)
            if refmod:
                operands[-1] = ""
        found.append((operands[2] if len(operands) > 2 else _CURRENT_LOCALE, frozenset(operands[:2])))
    return found


def _judged_by_a_relation(read: _SequenceRead, reads: list[_SequenceRead]) -> bool:
    """Whether `read` orders index data items and the program asks for that order twice, by an ordering relation condition and by a
    function, so that it can judge the one by the other: the functions compare "according to the rules for simple conditions"
    (§1989:A.2.23.4 RV1), so the two agree whatever the values are. The relation is the condition of an IF that displays nothing;
    one that does shows the implementor's order itself."""
    if read.sequence is not _INDEX_ORDER or not read.compared:
        return False
    relation = "relation" in read.what
    others = {pair for r in reads if r.sequence is _INDEX_ORDER and ("relation" in r.what) != relation and (relation or r.silent)
              for pair in r.compared}
    return (read.silent or not relation) and set(read.compared) <= others


def _judged_by_the_locale(read: _SequenceRead, comparisons: list[tuple[str, frozenset[str]]]) -> bool:
    """Whether the sequence of `read` is a locale's and the program compares what `read` compares by FUNCTION LOCALE-COMPARE in
    the same locale. Both use category LC_COLLATE of it (§2002:14.5.6 GR4, GR5, GR7), so the two agree whatever the order
    of the locale is."""
    return bool(read.sequence.locale is not None and read.compared) and all(
        any(locale == read.sequence.locale and (operands & pair if read.keys else pair <= operands)
            for locale, operands in comparisons) for pair in read.compared)


#: The two characters SUITE_CODE_NAME's sequence puts in the other order than NATIVE does (`implementor_names.PLACEHOLDERS`).
_CODE_NAME_PAIR = frozenset({"A", "0"})


def _judged_by_the_code_name(read: _SequenceRead, reads: list[_SequenceRead]) -> bool:
    """Whether `read` orders the two characters of `_CODE_NAME_PAIR` and no others, by the native sequence or by the one of an
    alphabet that IS SUITE_CODE_NAME, in a program that sorts them by both: the adapter promises that the two orders differ, and two
    reads by one sequence agree, so the program can judge the one by the other, whichever each is. A relation is the condition of an
    IF that displays nothing; one that does shows the order itself."""
    def sequence(r: _SequenceRead) -> str | None:
        if r.held != _CODE_NAME_PAIR:
            return None
        return "code-name" if r.sequence.code_name else "native" if r.sequence.native else None

    return (sequence(read) is not None and (read.keys or read.silent)
            and {"code-name", "native"} <= {sequence(r) for r in reads if r.keys})


#: The editions at which a program collating sequence bounds a THRU range that has no IN phrase. From 2002 "when there is no IN
#: alphabet-name phrase specified for the range, the collating sequence is defined by the implementor" (§2002:14.6.7 GR2,
#: §2014:14.7.7 GR2, §2023:14.7.8 GR2).
_RANGE_IN_PROGRAM_SEQUENCE = frozenset({"85"})


def _condition_is_tested(proc: list[Token], entry: list[Token]) -> bool:
    """Whether a run of `proc` tests an item against the values of the level 88 `entry`: a VALIDATE statement does, and any mention of
    its condition-name except as the operand of a SET statement, which stores a value and reads no range."""
    name = entry[1].upper if entry[1].kind == WORD and entry[1].upper not in ("VALUE", "VALUES") else None
    j = 0
    while j < len(proc):
        t = proc[j]
        if t.kind == WORD and t.upper == "SET":
            j = _statement_after(proc, j)
            continue
        if t.kind == WORD and t.upper in ("VALIDATE", name):
            return True
        j += 1
    return False


def ordering_issues(tokens: list[Token], editions: Iterable[str] = (), runs: bool = True) -> list[PortabilityIssue]:
    """Every read of an order in the compilation group `tokens` (COPY already expanded) whose outcome the program's own text does
    not settle: an ordering relation condition of a nonnumeric operand or an index data item (`_ordering_relations`), the
    functions MAX, MIN, ORD-MAX and ORD-MIN (`_function_reads`), a SORT or MERGE statement with a nonnumeric key (`_sort_reads`),
    a SEARCH ALL of a nonnumeric key (`_search_all_reads`), a THRU range of nonnumeric literals in a condition-name's VALUE clause
    or an EVALUATE's WHEN (`_thru_ranges_of_characters`), and the key order of an indexed file (`_file_order_reads`). One rule
    judges them all: a read names the sequence of its operands' class, alphanumeric or national (`_Sequences`), and is settled
    when the places that sequence fixes order every two values it compares. "If the PROGRAM COLLATING SEQUENCE clause is not
    specified, the program collating sequence is the native collating sequence" (§1985:VI.4.4.4 GR6), "the
    implementor-defined collating sequence associated with the computer" (§1985:III.2 p180). The values are known when they are
    literals, or those of items only literals reach (`_literal_values`, `_RecordContents`); a sequence that fixes every character
    (STANDARD-1 or STANDARD-2) settles every read of its class. No
    character's place is fixed by a sequence that is a locale's (an alphabet that IS LOCALE); a read of it is settled when
    the program judges what it compares by FUNCTION LOCALE-COMPARE (`_judged_by_the_locale`), one of index data items when a relation and a function judge each
    other (`_judged_by_a_relation`), and one of a code-name's sequence when the native one judges it (`_judged_by_the_code_name`). A THRU
    range that names no alphabet is read by the implementor's sequence, whatever the program's is, when one of `editions`, those
    the test is accepted at, is 2002 or later (`_RANGE_IN_PROGRAM_SEQUENCE`).
    A CLASS clause's THRU range of alphanumeric literals (`_class_ranges_of_characters`) is the native character set's, which no
    PROGRAM COLLATING SEQUENCE clause changes. Only the statements a run can execute are judged
    (`reachable_procedure`). Of a program that never `runs` only the THRU ranges are: every other read has its outcome in a run, and the
    order of a range's two literals is a syntax rule "when ... the runtime collating sequence is known" (§2023:13.18.63.3 SR26b), so
    the sequence decides whether the program violates it. A range IN an alphabet of a locale, whose sequence is unknown, is read only when the
    run tests the condition (`_condition_is_tested`)."""
    issues: list[PortabilityIssue] = []
    own_range = set(editions) <= _RANGE_IN_PROGRAM_SEQUENCE
    units = source_units(tokens)
    for k, (unit, (lookup, environment)) in enumerate(zip(units, _unit_lookups(units, compared=True))):
        program = program_sequences(environment)
        bounds = program if own_range else _Sequences(_Places({}), _Places({}))
        values = _literal_values(units, k)
        proc = reachable_procedure(unit.procedure)
        run = replace(unit, procedure=proc)
        contents = lru_cache(maxsize=1)(partial(_RecordContents, run))
        reads: list[_SequenceRead] = []
        if runs:
            reads += _ordering_relations(proc, lookup, program, values)
            reads += _function_reads(proc, lookup, program, values, _constant_values(units, k))
        size = _character_sizes(unit)
        reads += _thru_ranges_of_characters(proc, bounds, lambda j: _of_evaluate_subject(proc, j, values),
                                            lambda j: _of_evaluate_subject(proc, j, size), environment)
        owner: str | None = None
        for s in _sentences(unit.data):
            if (level := _level(s)) is not None and level != 88:
                owner = s[1].upper if s[1].kind == WORD else None
            elif level == 88:
                own = _sequence_named(s, environment)
                of_name = _Sequences(*(alphabet_places(environment, own),) * 2) if own else bounds
                if (places := of_name.of(False)) is not None and places.locale is not None and not _condition_is_tested(proc, s):
                    continue   # no run reads the range, and no syntax rule orders it: a locale's sequence is unknown (SR26b)
                reads += _thru_ranges_of_characters(
                    s, of_name, lambda j, o=owner: values(o) if o is not None else None,
                    lambda j, o=owner: size(o) if o is not None else None, environment)
        if runs:
            reads += _search_all_reads(run, lookup, program, values)
            for j, t in enumerate(proc):
                if t.kind == WORD and t.upper in ("SORT", "MERGE") and j + 1 < len(proc) and proc[j + 1].kind == WORD:
                    reads += _sort_reads(run, j, lookup, environment, program, values, contents)
            reads += _file_order_reads(run, lookup, environment, contents)
        comparisons = _locale_comparisons(proc)
        class_why = ("its THRU range holds the characters between two literals in the native character set, which the "
                     "program does not fix (§1985:VI.4.5.4 GR10)")
        issues += [PortabilityIssue(t.line, t.source, "a CLASS clause's THRU range of alphanumeric literals", class_why)
                   for t in _class_ranges_of_characters(environment) if runs]
        issues += [PortabilityIssue(r.token.line, r.token.source, r.what, r.sequence.why) for r in reads
                   if not _judged_by_the_locale(r, comparisons) and not _judged_by_a_relation(r, reads)
                   and not _judged_by_the_code_name(r, reads)]
    return issues


def _sole_function(args: list[Token]) -> str | None:
    """The name of the function-identifier, not reference modified, that is the whole of an argument list, or None."""
    if len(args) > 1 and args[0].kind == WORD and args[0].upper == "FUNCTION":
        end, refmod, _ = _function_span(args, 0)
        if end == len(args) and not refmod:
            return args[1].upper
    return None


def _single_argument(args: list[Token]) -> bool:
    """Whether an argument list is one argument: a literal, a function-identifier, or an identifier (qualified,
    subscripted, reference modified) none of whose subscripts is ALL, which names every element of a table
    (§1989:A.2.2)."""
    if len(args) == 1:
        return args[0].kind in (ALPHANUMERIC, NUMBER, NATIONAL, BOOLEAN) or (
            args[0].kind == WORD and args[0].upper != "FUNCTION")
    if not args or args[0].kind != WORD:
        return False
    if args[0].upper == "FUNCTION":
        end, _, _ = _function_span(args, 0)
        return end == len(args)
    k = 1
    while k + 1 < len(args) and args[k].upper in ("OF", "IN") and args[k + 1].kind == WORD:
        k += 2
    end, _ = skip_parens(args, k)
    return end == len(args) and not any(a.kind == WORD and a.upper == "ALL" for a in args[k:])


def _fixed_operand(t: Token, constants: dict[str, str]) -> str | None:
    """The characters an argument reads when the lint can know them: an alphanumeric or national literal's own
    (`_characters`), or the VALUE literal of a data-name `constants` holds (no statement changes it); else None."""
    return constants.get(t.upper) if t.kind == WORD else _characters(t)


def _characters(t: Token) -> str | None:
    """The characters an alphanumeric, a national or a boolean literal token writes, None for a hexadecimal one or another token."""
    if t.kind == ALPHANUMERIC and t.text[:1] in _QUOTES:
        return _literal_value(t)
    if t.kind in (NATIONAL, BOOLEAN) and t.text[1:2] in _QUOTES and t.text[:1] in "NnBb":
        return t.text[2:-1].replace(t.text[1] * 2, t.text[1])
    return None


def _literal_value(t: Token) -> str:
    """The characters of an alphanumeric literal token, its quotes removed and a doubled quote read as one."""
    quote = t.text[0]
    return t.text[1:-1].replace(quote * 2, quote)


def _aliased_names(units: list[SourceUnit]) -> set[str]:
    """The data-names whose storage another name reaches or the input-output statements write without naming them: the
    operand of a REDEFINES, RENAMES or THRU, the item of a FILE STATUS clause ("the I-O status ... is moved to" it) and a
    RELATIVE KEY item, which a READ or WRITE sets."""
    names: set[str] = set()
    for unit in units:
        for sentence in _sentences(unit.data):
            words = [t.upper for t in sentence]
            names.update(words[i + 1] for i, w in enumerate(words[:-1]) if w in ("REDEFINES", "RENAMES", "THRU", "THROUGH"))
        env = unit.environment
        for i, w in enumerate(env[:-2]):
            if w.kind == WORD and w.upper in ("STATUS", "KEY") and env[i - 1].upper in ("FILE", "RELATIVE"):
                at = i + 1 + (env[i + 1].upper == "IS")
                if at < len(env):
                    names.add(env[at].upper)
    return names


def _constant_values(units: list[SourceUnit], k: int) -> dict[str, str]:
    """The data-names of `units[k]` whose value is the alphanumeric or national literal of their VALUE clause throughout the run: a
    level-1 or level-77 elementary item of the WORKING-STORAGE SECTION, neither EXTERNAL, GLOBAL, OCCURS, redefined nor
    renamed, declared once among the units, and named in no procedure division except inside a function's argument
    list (an argument is never a receiving operand), so no statement changes it, and named by no FILE STATUS or RELATIVE KEY
    clause (the input-output statements write such an item without naming it)."""
    declared: dict[str, int] = {}
    for unit in units:
        for name in _entry_names(unit.data):
            declared[name] = declared.get(name, 0) + 1
    found: dict[str, str] = {}
    section = ""
    sentences = _sentences(units[k].data)
    for n, sentence in enumerate(sentences):
        words = [t.upper for t in sentence]
        if len(words) == 2 and words[1] == "SECTION":
            section = words[0]
            continue
        if not (section == "WORKING-STORAGE" and _level(sentence) in (1, 77) and sentence[1].kind == WORD):
            continue
        following = next((s for s in sentences[n + 1:] if _level(s) is not None), None)
        if following is not None and _level(following) not in (1, 77):
            continue  # a group, or an item with condition-names or a renaming entry after it
        name = words[1]
        value = [i for i, w in enumerate(words) if w == "VALUE"]
        if declared.get(name) != 1 or {"EXTERNAL", "GLOBAL", "REDEFINES", "OCCURS"} & set(words) or len(value) != 1:
            continue
        at = value[0] + 1 + (value[0] + 1 < len(words) and words[value[0] + 1] == "IS")
        if at < len(sentence) and (value_read := _characters(sentence[at])) is not None:
            found[name] = value_read
    for name in _aliased_names(units):
        found.pop(name, None)
    for unit in units:
        proc = unit.procedure
        inside: set[int] = set()
        for j, t in enumerate(proc):
            if t.kind == WORD and t.upper == "FUNCTION" and j + 2 < len(proc) and proc[j + 2].text == "(":
                inside.update(range(j + 3, _function_span(proc, j)[0]))
        for j, t in enumerate(proc):
            if t.kind == WORD and t.upper in found and j not in inside:
                del found[t.upper]
    return found


@dataclass
class _Row:
    """A data description entry of one data division with its place in it: its sentence (the `at`th of the division's
    `_sentences`), its level, its name, the section and the SD it is a record of (`file`), the groups above it and its
    condition-names; `elementary` says no entry sits under it."""

    at: int
    sentence: list[Token]
    level: int
    name: str | None
    section: str
    file: str | None
    groups: tuple["_Row", ...]
    conditions: list[str] = field(default_factory=list)
    elementary: bool = True


def _data_rows(unit: SourceUnit) -> list[_Row]:
    """The entries of `unit`'s data division in order, but for its level-66 and level-88 entries (a condition-name is kept
    in `_Row.conditions` of the entry it follows) and the file, report and communication descriptions."""
    rows: list[_Row] = []
    section = ""
    file: str | None = None
    stack: list[_Row] = []
    for at, sentence in enumerate(_sentences(unit.data)):
        words = [t.upper for t in sentence]
        if len(words) == 2 and words[1] == "SECTION":
            section, file, stack = words[0], None, []
        elif words[0] in ("FD", "SD", "RD", "CD") and len(words) > 1:
            file, stack = (words[1] if words[0] == "SD" else None), []
        elif (level := _level(sentence)) is not None:
            if level == 88:
                if rows:
                    rows[-1].conditions.append(words[1])
            elif level != 66:
                level = 1 if level == 77 else level
                while stack and stack[-1].level >= level:
                    stack.pop()
                if stack:
                    stack[-1].elementary = False
                named = sentence[1].kind == WORD and words[1] != "FILLER" and not _is_clause_word(words[1:], 0)
                rows.append(_Row(at, sentence, level, words[1] if named else None, section, file, tuple(stack)))
                stack.append(rows[-1])
    return rows


_STORAGE_SHARING_WORDS = frozenset({"EXTERNAL", "GLOBAL", "REDEFINES", "OCCURS", "RENAMES"})
_FIGURATIVE_FILL = {"SPACE": " ", "SPACES": " ", "ZERO": "0", "ZEROS": "0", "ZEROES": "0", "QUOTE": '"', "QUOTES": '"'}


def _fill(tokens: list[Token], width: int, justified: bool = False) -> str | None:
    """The `width` characters an alphanumeric item holds after a MOVE (or VALUE) of the alphanumeric literal or figurative
    constant `tokens`: the literal "aligned at the leftmost character position in the data item with space fill or
    truncation to the right" (§1985:IV.4.3.6 GR3), or, when `justified` (a MOVE to an item with the JUSTIFIED clause),
    aligned at the rightmost position with the leftmost characters truncated (§1985:VI.5.6.4 GR1); a figurative constant
    or ALL literal "repeated character by character on the right" to the size of the item, which is done "prior to and
    independent of the application of any JUSTIFIED clause" (§1985:IV.4.2.2.2.3 GRL2.1). A VALUE clause passes no
    `justified`: "Initialization is not affected by any BLANK WHEN ZERO or JUSTIFIED clause" (§1985:VI.5.15.4 GR1c).
    None for anything else (HIGH-VALUE, LOW-VALUE, an identifier, a numeric literal)."""
    def unit_of(t: Token) -> str | None:
        return _FIGURATIVE_FILL.get(t.upper) if t.kind == WORD else _characters(t)

    if len(tokens) == 1 and tokens[0].kind in (ALPHANUMERIC, NATIONAL):
        text = unit_of(tokens[0])
        if text is None:
            return None
        return text.rjust(width)[-width:] if justified else text.ljust(width)[:width]
    if len(tokens) == 1 and (text := unit_of(tokens[0])) is not None:
        return (text * width)[:width]
    if len(tokens) == 2 and tokens[0].kind == WORD and tokens[0].upper == "ALL" and (text := unit_of(tokens[1])):
        return (text * width)[:width]
    return None


def _character_picture(row: _Row) -> str | None:
    """The picture of the entry `row` with its repetitions written out when it describes characters alone (`X` and `A`, or
    `N`), else None."""
    picture = next((t.text for t in row.sentence if t.kind == PICTURE), "")
    expanded = re.sub(r"(.)\((\d+)\)", lambda m: m.group(1) * int(m.group(2)), picture.upper())
    return expanded if expanded and (not set(expanded) - {"X", "A"} or set(expanded) == {"N"}) else None


def _character_sizes(unit: SourceUnit) -> Callable[[str], int | None]:
    """A function giving, for a data-name of `unit`, the size in characters of the one elementary item it names whose picture
    describes characters alone (`_character_picture`); None for any other name."""
    named: dict[str, list[_Row]] = {}
    for row in _data_rows(unit):
        if row.name is not None:
            named.setdefault(row.name, []).append(row)

    def size(name: str) -> int | None:
        rows = named.get(name, [])
        picture = _character_picture(rows[0]) if len(rows) == 1 and rows[0].elementary else None
        return len(picture) if picture is not None else None

    return size


def _literal_values(units: list[SourceUnit], k: int) -> Callable[..., list[str] | None]:
    """A function giving, for a data-name of `units[k]`, every value the item can hold when the text of the program says so:
    its VALUE clause's and each literal MOVEd to it, each as the item's whole `width` characters (`_fill`); None for any
    other name. The item is an elementary alphanumeric (`X` or `A` picture) or national (`N`) entry declared once in the unit, of the
    WORKING-STORAGE SECTION with a VALUE clause, or the one record of a sort file (no initial value: what is moved in is
    its content), with no EXTERNAL, GLOBAL, REDEFINES, OCCURS or RENAMES clause on it or a group above it, no entry that
    redefines or renames it, none a FILE STATUS or RELATIVE KEY clause names (`_aliased_names`), and no mention in the
    environment division or in the data division outside its own entries. Every mention of it, of its condition-names and
    of a group above it in the procedure division must be a read (`_moved_values`) or a MOVE of such a literal to it by its
    own name; any other statement may write it (ACCEPT, CALL USING, STRING, READ INTO, SET, ...). A sort file's item also
    needs every SORT and MERGE of the file to be a SORT with no USING, so the records released are the ones the program
    builds. The values are all the item can hold; the order the statements run in is not followed. With `table`, the item
    is one of the occurrences of a table of one dimension and a fixed size instead (an OCCURS clause without DEPENDING on
    it or on one group above it): each MOVE to it then names its occurrence by a literal, and with no VALUE clause every
    occurrence has one, so none holds a value the program does not give."""
    unit = units[k]
    rows = _data_rows(unit)
    sentences = _sentences(unit.data)
    declared: dict[str | None, int] = {}
    for r in rows:
        declared[r.name] = declared.get(r.name, 0) + 1
    aliased = _aliased_names(units)
    proc = unit.procedure
    cache: dict[tuple[str, bool], list[str] | None] = {}

    def clean(r: _Row, table: bool) -> bool:
        shares = _STORAGE_SHARING_WORDS - {"OCCURS"} if table else _STORAGE_SHARING_WORDS
        return not (shares & {t.upper for t in r.sentence}) and r.name not in aliased

    def occurrences(path: tuple[_Row, ...]) -> int | None:
        """The number of occurrences of the one table on `path`, when its OCCURS clause fixes it, else None."""
        tables = [r for r in path if any(t.kind == WORD and t.upper == "OCCURS" for t in r.sentence)]
        if len(tables) != 1:
            return None
        words = [t.upper for t in tables[0].sentence]
        size = words[words.index("OCCURS") + 1]
        return int(size) if size.isdigit() and not {"DEPENDING", "TO"} & set(words) else None

    def sorts_build_their_records(file: str) -> bool:
        for j, t in enumerate(proc):
            if t.kind == WORD and t.upper in ("SORT", "MERGE") and j + 1 < len(proc) and proc[j + 1].upper == file:
                if t.upper == "MERGE" or "USING" in _statement_words(proc, j):
                    return False
        return True

    def of(name: str, table: bool) -> list[str] | None:
        row = next((r for r in rows if r.name == name), None)
        if row is None or declared[name] != 1 or not row.elementary or not all(
                clean(r, table) for r in (row, *row.groups)):
            return None
        size = occurrences((row, *row.groups)) if table else 0
        if size is None:
            return None
        sort_record = (row.section == "FILE" and row.file is not None
                       and sum(r.file == row.file and r.level == 1 for r in rows) == 1
                       and sorts_build_their_records(row.file))
        if row.section != "WORKING-STORAGE" and not sort_record:
            return None
        if (picture := _character_picture(row)) is None:
            return None
        width = len(picture)
        words = [t.upper for t in row.sentence]
        value = [i for i, w in enumerate(words) if w == "VALUE"]
        initial: list[str] = []
        if sort_record:
            if value:
                return None
        else:
            grouped = any(t.kind == WORD and t.upper == "VALUE" for g in row.groups for t in g.sentence)
            if len(value) != 1 and not (table and not value and not grouped):
                return None
            for v in value:
                at = v + 1 + (words[v + 1:v + 2] == ["IS"])
                if (filled := _fill(row.sentence[at:], width)) is None:
                    return None
                initial.append(filled)
        family = {name, *row.conditions} | {g.name for g in row.groups if g.name}
        owned = {r.at for r in (row, *row.groups)}
        owned |= {n for n, s in enumerate(sentences) if _level(s) == 88 and s[1].upper in row.conditions}
        if any(t.kind == WORD and t.upper in family for t in unit.environment) or any(
                t.kind == WORD and t.upper in family for n, s in enumerate(sentences) if n not in owned for t in s):
            return None
        justified = any(t.kind == WORD and t.upper in ("JUSTIFIED", "JUST") for t in row.sentence)
        given: set[int] | None = set() if table else None
        moved = _moved_values(proc, family, name, width, justified, given)
        if moved is None or (not initial and not moved):
            return None
        if given is not None and not initial and not given >= set(range(1, size + 1)):
            return None
        return list(dict.fromkeys(initial + moved))

    def values(name: str, table: bool = False) -> list[str] | None:
        if (name, table) not in cache:
            cache[name, table] = of(name, table)
        return cache[name, table]

    return values


def _moved_values(proc: list[Token], family: set[str], name: str, width: int, justified: bool,
                  occurrences: set[int] | None = None) -> list[str] | None:
    """The values the statements of `proc` MOVE to the item `name` of `width` characters, `justified` when it has the
    JUSTIFIED clause (`_literal_values`, `_fill`), or None when
    a statement that mentions it, a condition-name of it or a group above it (`family`) is none of: a DISPLAY, IF,
    EVALUATE or SORT (which only read), an ALLOCATE with the INITIALIZED phrase, a PERFORM without VARYING, a RELEASE with no FROM phrase or the sender of its
    FROM phrase, or a MOVE that sends the mention or receives a literal into the item by its own name. For a table's item
    `occurrences` is given: a SEARCH without VARYING only reads it, each receiving mention has one integer literal as its
    subscript, and the occurrences so filled are added to the set."""
    moved: list[str] = []
    for m, t in enumerate(proc):
        if not (t.kind == WORD and t.upper in family) or (m > 0 and proc[m - 1].kind == WORD and proc[m - 1].upper in ("OF", "IN")):
            continue
        j = m
        while j > 0 and proc[j].kind != PERIOD and not (proc[j].kind == WORD and proc[j].upper in _VERBS):
            j -= 1
        if proc[j].kind != WORD or proc[j].upper not in _VERBS:
            return None
        verb = proc[j].upper
        statement = proc[j:_statement_after(proc, j)]
        words = [x.upper if x.kind == WORD else None for x in statement]
        if verb in ("DISPLAY", "IF", "EVALUATE", "SORT") or (verb == "PERFORM" and "VARYING" not in words):
            continue
        if verb == "SEARCH" and occurrences is not None and "VARYING" not in words:
            continue
        if verb == "ALLOCATE" and "INITIALIZED" in words and m == j + 1:
            continue   # it gives the item its VALUE (§2002:14.8.3.3 GR7)
        if verb == "RELEASE" and ("FROM" not in words or m - j > words.index("FROM")):
            continue
        if verb != "MOVE" or "TO" not in words:
            return None
        to = words.index("TO")
        if m - j < to:
            continue   # the sending operand is read
        after = m + 1
        if occurrences is not None:
            subscript = [x.text for x in proc[after:after + 3]]
            if len(subscript) != 3 or subscript[::2] != ["(", ")"] or not subscript[1].isdigit():
                return None
            occurrences.add(int(subscript[1]))
            after += 3
        follows = proc[after] if after < len(proc) else None
        if (t.upper != name or words[1] in ("CORRESPONDING", "CORR")
                or (follows is not None and (follows.text == "(" or follows.upper in ("OF", "IN")))
                or (value := _fill(statement[1:to], width, justified)) is None):
            return None
        moved.append(value)
    return moved


def _level(sentence: list[Token]) -> int | None:
    """The level-number of a data description entry's sentence, or None for another sentence."""
    if len(sentence) > 1 and sentence[0].kind == NUMBER and sentence[0].text.isdigit():
        return int(sentence[0].text)
    return None


#: The statements after which control never falls into the next paragraph, when one ends a sentence that holds no
#: conditional word (`_CONDITIONAL`), so its statements run in order to it: STOP RUN and GO TO of one procedure-name
#: (§1985:VI.6.24.4 GR1, §1985:VI.6.15.4 GR1). Not EXIT PROGRAM: in a program no CALL entered, "the EXIT PROGRAM
#: statement causes execution of the program to continue with the next executable statement" (§1985:X.5.4.4 GR1), and a
#: suite test runs as the main program.
_TRANSFERS = (("STOP", "RUN"),)
#: Words that make a statement of a sentence run on a condition: IF, EVALUATE, SEARCH, GO TO DEPENDING, and the
#: conditional phrases, each of whose leading words may be omitted: [AT] END, INVALID [KEY], [ON] SIZE ERROR,
#: [ON] OVERFLOW, [ON] EXCEPTION, [AT] {END-OF-PAGE | EOP}, NO DATA, [WITH] DATA, and their NOT forms. A sentence holding
#: one may end before its last statement runs. A scope terminator (END-...) closes a conditional statement, so every
#: word that opens with END- counts too. A word wrongly counted only keeps a paragraph judged.
_CONDITIONAL = frozenset({"IF", "ELSE", "EVALUATE", "WHEN", "SEARCH", "AT", "INVALID", "ON", "NOT", "END", "ERROR",
                          "SIZE", "OVERFLOW", "EXCEPTION", "DEPENDING", "EOP", "NO", "DATA", "KEY"})


def _procedure_headers(proc: list[Token]) -> list[tuple[int, int, str]]:
    """(start, end, name) of each paragraph or section header of a procedure division: a name that opens a sentence and
    is followed by its period, or by SECTION, an optional segment number and the period. A one-word sentence whose word
    is a statement or scope word (`EXIT.`, `CONTINUE.`, `END-IF.`) is no header: a procedure-name is a user-defined word,
    never a reserved one. `end` is the index after the header's period."""
    headers: list[tuple[int, int, str]] = []
    for i, t in enumerate(proc):
        if t.kind not in (WORD, NUMBER) or (i > 0 and proc[i - 1].kind != PERIOD) or i + 1 >= len(proc):
            continue
        j = i + 1
        if proc[j].kind == WORD and proc[j].upper == "SECTION":
            j += 1
            if j < len(proc) and proc[j].kind == NUMBER:
                j += 1
        statement_word = t.upper in _DISPLAY_STOP or t.upper.startswith("END-") or t.upper == "DECLARATIVES"
        if j < len(proc) and proc[j].kind == PERIOD and (j > i + 1 or not statement_word):
            headers.append((i, j + 1, t.upper))
    return headers


def reachable_procedure(proc: list[Token]) -> list[Token]:
    """The tokens of a procedure division that a run can execute: every token but those of a paragraph or section no
    run can enter. A procedure no run can enter is one whose name no other token of the division names (no PERFORM,
    GO TO, ALTER or other reference: any word equal to the name counts, which errs toward reachable) and into which
    control cannot fall, because the procedure before it is one no run can enter or its last sentence is one
    unconditional transfer (`_TRANSFERS`, or GO TO one procedure-name). The DECLARATIVES are always reachable (a USE
    procedure runs when its event occurs: the USE statement "merely defines the conditions calling for the execution of the
    USE procedures", §1985:VII.4.6.3 SR2), and so are the statements before the first header. What such a
    procedure holds is still compiled, so a test may put a legal form there to show it is accepted without running it:
    no output depends on a statement no run executes."""
    headers = _procedure_headers(proc)
    if not headers:
        return proc
    declaratives = {i for i, t in enumerate(proc) if t.kind == WORD and t.upper == "DECLARATIVES"}
    in_declaratives = (min(declaratives), max(declaratives)) if len(declaratives) >= 2 else None
    words = [t.upper for t in proc if t.kind in (WORD, NUMBER)]
    dropped: list[tuple[int, int]] = []
    previous_unreachable = False
    for k, (start, end, name) in enumerate(headers):
        stop = headers[k + 1][0] if k + 1 < len(headers) else len(proc)
        body = proc[end:stop]
        before = proc[headers[k - 1][1]:start] if k else proc[:start]
        last = _sentences(before)[-1] if _sentences(before) else []
        lands = [t.upper for t in last]
        transfers = not _CONDITIONAL.intersection(lands) and not any(w.startswith("END-") for w in lands) and (
            tuple(lands[-2:]) in _TRANSFERS or (len(lands) >= 3 and lands[-3:-1] == ["GO", "TO"]))
        referenced = words.count(name) > 1
        declarative = in_declaratives is not None and in_declaratives[0] < start < in_declaratives[1]
        unreachable = k > 0 and not referenced and not declarative and (previous_unreachable or transfers)
        if unreachable:
            dropped.append((start, stop))
        previous_unreachable = unreachable
    keep = [True] * len(proc)
    for start, stop in dropped:
        for i in range(start, stop):
            keep[i] = False
    return [t for t, k in zip(proc, keep) if k]


def executed(tokens: list[Token]) -> list[Token]:
    """`tokens` (a compilation group, COPY already expanded) without the statements no run can execute (`reachable_procedure`): what
    a run may show."""
    idle: set[int] = set()
    for unit in source_units(tokens):
        kept = {id(t) for t in reachable_procedure(unit.procedure)}
        idle.update(id(t) for t in unit.procedure if id(t) not in kept)
    return [t for t in tokens if id(t) not in idle]


def _sentences(tokens: list[Token]) -> list[list[Token]]:
    """The tokens of a division split at its separator periods, each sentence without its period."""
    sentences: list[list[Token]] = [[]]
    for t in tokens:
        if t.kind == PERIOD:
            sentences.append([])
        else:
            sentences[-1].append(t)
    return [s for s in sentences if s]


def _entry_names(data: list[Token]) -> list[str]:
    """The data-names a data division declares, one per entry that names one."""
    return [s[1].upper for s in _sentences(data)
            if _level(s) is not None and s[1].kind == WORD and s[1].upper != "FILLER"]


def configuration_environment(units: list[SourceUnit], k: int) -> list[Token]:
    """The environment division tokens whose configuration entries apply to `units[k]`: those of every unit that
    contains it, outermost first, then its own. "The entries explicitly or implicitly stated in the Configuration
    Section of a program which contains other programs apply to each contained program" (§1985:VI.4.2), and "All
    clauses specified in the SPECIAL-NAMES paragraph for a program also apply to programs contained within that
    program" (§1985:VI.4.5.4 GR1), so a contained program's PICTURE reads its container's CURRENCY SIGN and its
    DISPLAY its container's symbolic characters."""
    chain: list[int] = []
    j: int | None = k
    while j is not None:
        chain.append(j)
        j = units[j].container
    return [t for j in reversed(chain) for t in units[j].environment]


def currency_symbols(environment: list[Token]) -> frozenset[str]:
    """The currency symbols a unit's SPECIAL-NAMES paragraph names: the alphanumeric (from 2002 also
    national) literal after CURRENCY SIGN IS (§1985:VI.4.5.2 format), or after WITH PICTURE SYMBOL from 2002 (the last literal written), one character, as a PICTURE character-string
    holds it (§1985:VI.4.5.4 GR11)."""
    symbols: set[str] = set()
    for i, tok in enumerate(environment):
        if tok.upper == "CURRENCY":
            literals: list[str] = []
            for t in environment[i + 1:i + 8]:
                if t.kind in (ALPHANUMERIC, NATIONAL):
                    literals.append(t.text.lstrip("Nn"))
                elif t.upper not in ("SIGN", "IS", "WITH", "PICTURE", "SYMBOL"):
                    break
            if literals and len(literals[-1]) == 3:  # the picture symbol is the last literal written
                symbols.add(literals[-1][1].upper())
    return frozenset(symbols)


#: A symbolic-character: a figurative constant for "the character whose ordinal position in the native character set is
#: specified by integer-1" (§1985:VI.4.5.4 GR8), so the character DISPLAY shows is the implementor's.
SYMBOLIC_CLASS = "symbolic-character (the native character set is the implementor's, §1985:VI.4.5.4 GR8)"


def symbolic_characters(environment: list[Token]) -> set[str]:
    """The symbolic-characters a unit's SPECIAL-NAMES paragraph defines whose character is the native set's: in each
    `SYMBOLIC CHARACTERS` clause the names before IS or ARE (§1985:VI.4.5.2 format), each group followed by its integers
    and an optional IN phrase. Without the IN phrase "symbolic-character-1 represents the character whose ordinal
    position in the native character set is specified by integer-1"; with it "integer-1 specifies the ordinal position of
    the character that is represented in the character set named by alphabet-name-2" (§1985:VI.4.5.4 GR8), so a group
    whose alphabet is STANDARD-1 or STANDARD-2, or one of literals that lists every one of its integers' places, names
    characters the program fixes and is left out."""
    names: set[str] = set()
    n = len(environment)
    for start in range(n - 1):
        if not (environment[start].upper == "SYMBOLIC" and environment[start + 1].upper == "CHARACTERS"):
            continue
        i = start + 2
        while i < n and environment[i].kind != PERIOD:
            group: list[str] = []
            while i < n and environment[i].kind == WORD and environment[i].upper not in ("IS", "ARE"):
                group.append(environment[i].upper)
                i += 1
            if not (i < n and environment[i].upper in ("IS", "ARE")) or _SPECIAL_NAMES_CLAUSES & set(group):
                break
            i += 1
            integers: list[int] = []
            while i < n and environment[i].kind == NUMBER:
                integers.append(int(float(environment[i].text)) if environment[i].text.replace(".", "", 1).isdecimal() else 0)
                i += 1
            fixed_by_alphabet = False
            if i + 1 < n and environment[i].upper == "IN":
                places = alphabet_places(environment, environment[i + 1].upper)
                fixed_by_alphabet = places is None or all(1 <= k <= places.fixed() for k in integers)
                i += 2
            if not fixed_by_alphabet:
                names.update(group)
    return names


#: The words that begin another SPECIAL-NAMES clause, so a name group holding one is no symbolic-character group.
_SPECIAL_NAMES_CLAUSES = frozenset({"CLASS", "ALPHABET", "CURRENCY", "DECIMAL-POINT", "SYMBOLIC", "ON", "OFF"})


# ── Intrinsic functions: the type each edition's table of functions gives (kb/Work PB7273) ───────────────────────────

#: What settles a function's type among the ones its Type column names: nothing (one type), argument-1 alone
#: ("The type of this function depends on the type of argument-1", §2023:15.57.1 LOWER-CASE function; CONCAT's
#: "If argument-1 is of class or usage national, the function will return a national value", §2023:15.18.4 RV2), every
#: argument (MAX and MIN: "The type of this function depends upon the argument types", §2023:15.59.1), or the keywords
#: of the destination format (CONVERT: "The type of this function depends upon the keywords in the destination format
#: list", §2023:15.19.1).
FIXED, ARGUMENT_1, ARGUMENTS, DESTINATION = "fixed", "argument-1", "arguments", "destination"


@dataclass(frozen=True)
class IntrinsicFunction:
    """One intrinsic function as the standards' tables of functions give it: its Type column in the 2023 table
    (`Anum`, `Nat`, `Int`, `Num`, `Bool`, `Ind`, alternatives joined by ` or `), the first edition whose table lists it,
    what settles its type when the column names more than one, and, when the standard leaves the characters of its
    returned value to the implementor, why (a DISPLAY of it shows the implementor's text whatever its type)."""

    type: str
    since: str
    follows: str = FIXED
    content: str | None = None


_EXCEPTION_LOCATION = ("its source-line identifier is the implementor's: \"An implementor-defined identifier of the "
                       "source line that contains the beginning of the statement is then appended\" (§2002:{} RV2b.3)")
_LOCALE = ("its value follows a locale, the run unit's current one (\"the current runtime locale is set to the user "
           "default locale\", §2002:8.2 p5) or one an external-locale-name names (\"The implementor specifies the "
           "allowable external-locale-names\", §2002:12.2.6.3 GR5)")

#: Every intrinsic function of every edition and its type: the table of functions of §1989:A.2.4 (Table 1; 1985 with
#: its 1989 amendment), §2002:15.5 (Table 22), §2014:15.6 (Table 22) and §2023:15.6 (Table 21). A function keeps its
#: type from the edition that introduces it on: the 1985 table's `X` (alphanumeric) for UPPER-CASE, LOWER-CASE and
#: REVERSE is the alphanumeric case of the later `Anum or Nat`, their only arguments there being alphabetic or
#: alphanumeric ("A function that has only alphabetic arguments is type alphanumeric", §2002:15.5 Table 22 row 77), and
#: the 2002 and 2014 tables' "Depends upon argument" is what the 2023 table spells out. A self-test of the lint reads
#: the four tables from `specs/` and holds this one to them. A name no table lists is a user-defined function, whose
#: type is its RETURNING item's.
INTRINSIC_FUNCTIONS: dict[str, IntrinsicFunction] = {
    # §1989:A.2.4 Table 1
    "ACOS": IntrinsicFunction("Num", "85"),
    "ANNUITY": IntrinsicFunction("Num", "85"),
    "ASIN": IntrinsicFunction("Num", "85"),
    "ATAN": IntrinsicFunction("Num", "85"),
    "CHAR": IntrinsicFunction("Anum", "85"),
    "COS": IntrinsicFunction("Num", "85"),
    "CURRENT-DATE": IntrinsicFunction("Anum", "85"),
    "DATE-OF-INTEGER": IntrinsicFunction("Int", "85"),
    "DAY-OF-INTEGER": IntrinsicFunction("Int", "85"),
    "FACTORIAL": IntrinsicFunction("Int", "85"),
    "INTEGER": IntrinsicFunction("Int", "85"),
    "INTEGER-OF-DATE": IntrinsicFunction("Int", "85"),
    "INTEGER-OF-DAY": IntrinsicFunction("Int", "85"),
    "INTEGER-PART": IntrinsicFunction("Int", "85"),
    "LENGTH": IntrinsicFunction("Int", "85"),
    "LOG": IntrinsicFunction("Num", "85"),
    "LOG10": IntrinsicFunction("Num", "85"),
    "LOWER-CASE": IntrinsicFunction("Anum or Nat", "85", ARGUMENT_1),
    "MAX": IntrinsicFunction("Anum or Ind or Int or Num or Nat", "85", ARGUMENTS),
    "MEAN": IntrinsicFunction("Num", "85"),
    "MEDIAN": IntrinsicFunction("Num", "85"),
    "MIDRANGE": IntrinsicFunction("Num", "85"),
    "MIN": IntrinsicFunction("Anum or Ind or Int or Num or Nat", "85", ARGUMENTS),
    "MOD": IntrinsicFunction("Int", "85"),
    "NUMVAL": IntrinsicFunction("Num", "85"),
    "NUMVAL-C": IntrinsicFunction("Num", "85"),
    "ORD": IntrinsicFunction("Int", "85"),
    "ORD-MAX": IntrinsicFunction("Int", "85"),
    "ORD-MIN": IntrinsicFunction("Int", "85"),
    "PRESENT-VALUE": IntrinsicFunction("Num", "85"),
    "RANDOM": IntrinsicFunction("Num", "85"),
    "RANGE": IntrinsicFunction("Int or Num", "85"),
    "REM": IntrinsicFunction("Num", "85"),
    "REVERSE": IntrinsicFunction("Anum or Nat", "85", ARGUMENT_1),
    "SIN": IntrinsicFunction("Num", "85"),
    "SQRT": IntrinsicFunction("Num", "85"),
    "STANDARD-DEVIATION": IntrinsicFunction("Num", "85"),
    "SUM": IntrinsicFunction("Int or Num", "85"),
    "TAN": IntrinsicFunction("Num", "85"),
    "UPPER-CASE": IntrinsicFunction("Anum or Nat", "85", ARGUMENT_1),
    "VARIANCE": IntrinsicFunction("Num", "85"),
    "WHEN-COMPILED": IntrinsicFunction("Anum", "85"),
    # §2002:15.5 Table 22
    "ABS": IntrinsicFunction("Int or Num", "2002"),
    "BOOLEAN-OF-INTEGER": IntrinsicFunction("Bool", "2002"),
    "BYTE-LENGTH": IntrinsicFunction("Int", "2002"),
    "CHAR-NATIONAL": IntrinsicFunction("Nat", "2002"),
    "DATE-TO-YYYYMMDD": IntrinsicFunction("Int", "2002"),
    "DAY-TO-YYYYDDD": IntrinsicFunction("Int", "2002"),
    "DISPLAY-OF": IntrinsicFunction("Anum", "2002", content=(
        "the national-to-alphanumeric correspondence is the implementor's: \"The implementor shall define the "
        "correspondence of characters between the alphanumeric character set and the national character set for "
        "purposes of conversion with the DISPLAY-OF function\" (§2002:15.21.3 RV1)")),
    "E": IntrinsicFunction("Num", "2002"),
    "EXCEPTION-FILE": IntrinsicFunction("Anum", "2002"),
    "EXCEPTION-FILE-N": IntrinsicFunction("Nat", "2002"),
    "EXCEPTION-LOCATION": IntrinsicFunction("Anum", "2002", content=_EXCEPTION_LOCATION.format("15.25.2")),
    "EXCEPTION-LOCATION-N": IntrinsicFunction("Nat", "2002", content=_EXCEPTION_LOCATION.format("15.26.2")),
    "EXCEPTION-STATEMENT": IntrinsicFunction("Anum", "2002", content=(
        "without the LOCATION option it returns spaces only when \"the implementor does not save the location "
        "information\" (§2002:15.27.2 RV1), and whether it is saved is the implementor's: \"If the LOCATION phrase is "
        "not specified, the implementor shall specify whether this information is made available or not\" "
        "(§2002:7.2.19.3 GR5)")),
    "EXCEPTION-STATUS": IntrinsicFunction("Anum", "2002"),
    "EXP": IntrinsicFunction("Num", "2002"),
    "EXP10": IntrinsicFunction("Num", "2002"),
    "FRACTION-PART": IntrinsicFunction("Num", "2002"),
    "HIGHEST-ALGEBRAIC": IntrinsicFunction("Int or Num", "2002"),
    "INTEGER-OF-BOOLEAN": IntrinsicFunction("Int", "2002"),
    "LOCALE-COMPARE": IntrinsicFunction("Anum", "2002", content=_LOCALE),
    "LOCALE-DATE": IntrinsicFunction("Anum", "2002", content=_LOCALE),
    "LOCALE-TIME": IntrinsicFunction("Anum", "2002", content=_LOCALE),
    "LOWEST-ALGEBRAIC": IntrinsicFunction("Int or Num", "2002"),
    "NATIONAL-OF": IntrinsicFunction("Nat", "2002", content=(
        "the alphanumeric-to-national correspondence is the implementor's: \"The implementor defines the "
        "correspondence of characters\" (§2002:15.53.3 RV1)")),
    "NUMVAL-F": IntrinsicFunction("Num", "2002"),
    "PI": IntrinsicFunction("Num", "2002"),
    "SIGN": IntrinsicFunction("Int", "2002"),
    "STANDARD-COMPARE": IntrinsicFunction("Anum", "2002"),
    "TEST-DATE-YYYYMMDD": IntrinsicFunction("Int", "2002"),
    "TEST-DAY-YYYYDDD": IntrinsicFunction("Int", "2002"),
    "TEST-NUMVAL": IntrinsicFunction("Int", "2002"),
    "TEST-NUMVAL-C": IntrinsicFunction("Int", "2002"),
    "TEST-NUMVAL-F": IntrinsicFunction("Int", "2002"),
    "YEAR-TO-YYYY": IntrinsicFunction("Int", "2002"),
    # §2014:15.6 Table 22 (which prints LOCALE-TIME-FROM-SECONDS as LOCAL-TIME-FROM-SECONDS; its clause is §2014:15.50)
    "COMBINED-DATETIME": IntrinsicFunction("Num", "2014"),
    "FORMATTED-CURRENT-DATE": IntrinsicFunction("Anum or Nat", "2014", ARGUMENT_1),
    "FORMATTED-DATE": IntrinsicFunction("Anum or Nat", "2014", ARGUMENT_1),
    "FORMATTED-DATETIME": IntrinsicFunction("Anum or Nat", "2014", ARGUMENT_1),
    "FORMATTED-TIME": IntrinsicFunction("Anum or Nat", "2014", ARGUMENT_1),
    "INTEGER-OF-FORMATTED-DATE": IntrinsicFunction("Int", "2014"),
    "LOCALE-TIME-FROM-SECONDS": IntrinsicFunction("Anum", "2014", content=_LOCALE),
    "SECONDS-FROM-FORMATTED-TIME": IntrinsicFunction("Num", "2014"),
    "SECONDS-PAST-MIDNIGHT": IntrinsicFunction("Num", "2014"),
    "TEST-FORMATTED-DATETIME": IntrinsicFunction("Int", "2014"),
    "TRIM": IntrinsicFunction("Anum or Nat", "2014", ARGUMENT_1),
    # §2023:15.6 Table 21
    "BASECONVERT": IntrinsicFunction("Anum or Nat", "2023", ARGUMENT_1),
    "CONCAT": IntrinsicFunction("Anum or Nat", "2023", ARGUMENT_1),
    "CONVERT": IntrinsicFunction("Anum or Nat", "2023", DESTINATION, content=(
        "it returns the representation of argument-1 in a coded character set, the \"coded character set that the "
        "implementor has designated for representation of data items of usage display\" (§2023:3.10)")),
    "FIND-STRING": IntrinsicFunction("Int", "2023"),
    "MODULE-NAME": IntrinsicFunction("Anum", "2023"),
    "SMALLEST-ALGEBRAIC": IntrinsicFunction("Int or Num", "2023"),
    "SUBSTITUTE": IntrinsicFunction("Anum or Nat", "2023", ARGUMENT_1),
}
#: The intrinsic functions that report the last exception status (§2002:15.23 to 15.28, EXCEPTION-FILE to
#: EXCEPTION-STATUS), read from the one table.
EXCEPTION_FUNCTIONS = frozenset(name for name in INTRINSIC_FUNCTIONS if name.startswith("EXCEPTION-"))
#: The lint's class of each type the tables name: integer and numeric functions are both "of the class and category
#: numeric" (§1989:A.2.3).
_FUNCTION_TYPE_CLASSES = {"Anum": ALPHANUMERIC_CLASS, "Nat": NATIONAL_CLASS, "Int": NUMERIC_DISPLAY_CLASS,
                          "Num": NUMERIC_DISPLAY_CLASS, "Bool": BOOLEAN_CLASS, "Ind": INDEX_CLASS}
#: The words of CONVERT's source and destination formats, and those that make its destination national
#: (§2023:15.19.1: "NATIONAL alone", "NATIONAL and HEX"; "NATIONAL and NAT are equivalent", §2023:15.19.3 AR2).
_CONVERT_FORMATS = frozenset({"ANY", "ALPHANUMERIC", "ANUM", "HEX", "NAT", "NATIONAL", "BYTE"})
_CONVERT_NATIONAL = frozenset({"NAT", "NATIONAL"})


def _program_sequence_phrase(environment: list[Token]) -> int | None:
    """The index after the word SEQUENCE of an OBJECT-COMPUTER paragraph's PROGRAM COLLATING SEQUENCE clause, whose words
    PROGRAM and COLLATING are optional (§2002:12.2.5.1), or None when the unit has no such clause."""
    words = [t.upper for t in environment]
    if "OBJECT-COMPUTER" not in words:
        return None
    for k in range(words.index("OBJECT-COMPUTER") + 1, len(words)):
        if words[k] in ("SPECIAL-NAMES", "REPOSITORY", "INPUT-OUTPUT"):
            return None
        if words[k] == "SEQUENCE":
            return k + 1
    return None


def _named_alphabets(tokens: list[Token], i: int, environment: list[Token]) -> dict[bool, str]:
    """The alphabet-names of a COLLATING SEQUENCE clause or phrase, read from the token after the word SEQUENCE, by whether each
    orders national operands: `[IS] alphabet-name-1 [alphabet-name-2]` or `FOR {ALPHANUMERIC | NATIONAL} [IS] alphabet-name` in
    any order (§2002:12.2.5.1, §2002:12.3.4.6.1, §2002:14.8.36.1). A second name counts only when `environment` defines it."""
    words = [t.upper for t in tokens]
    named: dict[bool, str] = {}
    i += words[i:i + 1] == ["IS"]
    while i < len(words) and tokens[i].kind == WORD:
        if words[i] == "FOR" and i + 2 < len(words):
            at = i + 2 + (words[i + 2] == "IS")
            if at < len(words):
                named[words[i + 1] == "NATIONAL"] = words[at]
            i = at + 1
        elif not named or (set(named) == {False} and _alphabet_start(environment, words[i]) is not None):
            named[bool(named)] = words[i]
            i += 1
        else:
            break
    return named


@dataclass(frozen=True)
class _Sequences:
    """The collating sequences a read may follow: the one of alphanumeric operands and the one of national operands, each as the
    places it fixes, None for a sequence that fixes every character's (`alphabet_places`)."""

    alphanumeric: "_Places | None"
    national: "_Places | None"

    def of(self, national: bool) -> "_Places | None":
        return self.national if national else self.alphanumeric

    def named(self, tokens: list[Token], i: int, environment: list[Token]) -> "_Sequences":
        """These sequences with those the COLLATING SEQUENCE clause or phrase at `tokens[i]` names in place of them
        (`_named_alphabets`), each class by itself: a SORT or MERGE statement follows its phrase, and "Second, the collating
        sequences established as the program collating sequences" (§2002:14.8.36.3 GR5b)."""
        names = _named_alphabets(tokens, i, environment)
        return _Sequences(*(alphabet_places(environment, names[n]) if n in names else self.of(n) for n in (False, True)))


def program_sequences(environment: list[Token]) -> _Sequences:
    """The program collating sequences of a unit: "When alphabet-name-1 is not specified, the initial alphanumeric program
    collating sequence is the native alphanumeric collating sequence; when alphabet-name-2 is not specified, the initial
    national program collating sequence is the native national collating sequence" (§2002:12.2.5.3 GR9; §1985:VI.4.4.4
    GR6), the implementor's, of which no place is fixed."""
    native = _Sequences(_Places({}), _Places({}))
    after = _program_sequence_phrase(environment)
    return native if after is None else native.named(environment, after, environment)


def _alphabet_start(environment: list[Token], named: str) -> int | None:
    """The index of the first token after `ALPHABET named [FOR {ALPHANUMERIC | NATIONAL}] [IS]` in a SPECIAL-NAMES paragraph, or None
    when the unit defines no such alphabet."""
    words = [t.upper for t in environment]
    for k in range(len(words) - 2):
        if words[k] == "ALPHABET" and words[k + 1] == named:
            i = k + 2
            while i < len(words) and words[i] in ("FOR", "ALPHANUMERIC", "NATIONAL", "IS"):
                i += 1
            return i
    return None


#: The locale of an alphabet that is LOCALE, and of a FUNCTION LOCALE-COMPARE, that names none.
_CURRENT_LOCALE = "the current locale"


class _Places:
    """The relative order of characters under one alphabet of literals, as far as the standard fixes it. "The order in
    which the literals appear in the ALPHABET clause specifies, in ascending sequence, the ordinal number of the character
    within the collating sequence being specified" (§1985:VI.4.5.4 GR4d.2), "any characters within the native collating
    sequence, which are not explicitly specified in the literal phrase, assume a position ... greater than any of the
    explicitly specified characters" (GR4d.3), the characters of a literal and of a THROUGH phrase take "successive
    ascending" positions (GR4d.1, GR4d.5) and those of an ALSO phrase "the same ordinal position" (GR4d.6). `rank` gives
    each listed character its place; `open_above` holds the characters that sit at or above a THROUGH phrase's end, which
    an unlisted character may fall below: the contiguous characters between the phrase's bounds are the native set's
    (GR4d.5), so where one of them falls is not fixed. `unsure` holds a character the clause lists twice, whose place the
    standard does not give. `locale` is the locale whose sequence the alphabet is, its locale-name or `_CURRENT_LOCALE`, None
    for a sequence that is no locale's; it fixes no place. `code_name` marks the alphabet that IS SUITE_CODE_NAME, whose places are
    the implementor's. `why` says why a read these places do not settle is refused."""

    def __init__(self, rank: dict[str, int], open_above: frozenset[str] = frozenset(),
                 unsure: frozenset[str] = frozenset(), locale: str | None = None, why: str | None = None,
                 code_name: bool = False) -> None:
        self.rank = rank
        self.open_above = open_above
        self.unsure = unsure
        self.locale = locale
        self.code_name = code_name
        #: The native sequence, of which the standard fixes no place.
        self.native = not (rank or unsure or code_name) and locale is None and why is None
        self.why = why or (_NATIVE_ORDER if locale is None else (
            f"it reads the collating sequence of {locale}, category LC_COLLATE, whose order no program can know, and no "
            f"FUNCTION LOCALE-COMPARE in that locale compares the same operands (§2002:14.5.6 GR4, GR5, GR7)"))

    def place(self, c: str) -> int | None:
        """The ordinal position of `c`, from 1, when it is the same in every sequence that follows the standard, else None."""
        return self.rank[c] + 1 if c in self.rank and c not in self.open_above else None

    def fixed(self) -> int:
        """How many places, from the first, hold a character the standard fixes."""
        return max((p for c in self.rank if (p := self.place(c)) is not None), default=0)

    def compare(self, a: str, b: str) -> int | None:
        """-1, 0 or 1 as the character `a` is below, at the place of or above `b` in every sequence that follows the
        standard, or None when some such sequence orders them either way."""
        if a == b:
            return 0
        if a in self.unsure or b in self.unsure:
            return None
        if a in self.rank and b in self.rank:
            return (self.rank[a] > self.rank[b]) - (self.rank[a] < self.rank[b])
        if a in self.rank and b not in self.rank:
            return None if a in self.open_above else -1
        if b in self.rank:
            return None if b in self.open_above else 1
        return None   # two unlisted characters: their order is the native one's

    def compare_values(self, x: str, y: str) -> int | None:
        """The order of two nonnumeric operands the same way: "the shorter operand [is] extended on the right by sufficient
        spaces" (§1985:VI.6.3.1.1.2 GR2), and the first pair of unequal characters decides (§1985:VI.6.3.1.1.2 GR1); two
        characters at one place are not unequal in the sequence."""
        width = max(len(x), len(y))
        for a, b in zip(x.ljust(width), y.ljust(width)):
            order = self.compare(a, b)
            if order != 0:
                return order
        return 0

    def orders(self, values: list[str], alike: int = 0) -> bool:
        """Whether every two of `values` whose first `alike` characters are the same compare to an order these places fix."""
        return all(self.compare_values(x, y) is not None for i, x in enumerate(values) for y in values[i + 1:]
                   if x[:alike] == y[:alike])


class _SharedOrder(_Places):
    """The order the ASCII and the EBCDIC character set share, the two native sets the suite's portability convention holds a
    test to where no sequence the program names reaches (DESIGN-conformance-suite.md section 3.3; no edition orders the
    native characters): the space is lowest, and the digits, the upper case letters and the lower case letters each ascend. A
    digit against a letter, a letter of one case against the other, and any other character are where the sets part."""

    def compare(self, a: str, b: str) -> int | None:
        if a == b:
            return 0
        if " " in (a, b):
            return -1 if a == " " else 1
        alike = a.isascii() and b.isascii() and (
            a.isdigit() and b.isdigit() or a.isupper() and b.isupper() or a.islower() and b.islower())
        return ((a > b) - (a < b)) if alike else None


#: Why a read of an order no clause of the program settles is refused, by whose order it is.
_NATIVE_ORDER = ("it reads the program collating sequence in a way the program does not settle, the native sequence's "
                 "(§1985:VI.4.4.4 GR6, GR8; §1985:VI.6.3.1.1.2 p1; §1985:C.2 item 83)")
_FILE_ORDER = ("it compares by the collating sequence of the file, the implementor's where no COLLATING SEQUENCE clause of the "
               "file names one, which no program collating sequence changes, and the values the program puts in the key do not "
               "sort alike in ASCII and EBCDIC, or are national (§1985:IX.4.7.4 GR4; §2002:12.3.4.6.3 GR4, GR5)")
#: The values of index data items: "The actual values are compared without conversion" (§2002:8.8.4.1.1.10 GR3) and "the
#: actual value assigned for any given occurrence number" is the implementor's (§2002:13.16.58.3 GR9). Two index-names compare
#: by occurrence number (GR1).
_INDEX_ORDER = _Places({}, why="it orders the values of index data items, and the implementor specifies the actual value of an "
                               "occurrence number (§2002:8.8.4.1.1.10 GR3; §2002:13.16.58.3 GR9)")
#: The native sequences a file's record keys follow with no COLLATING SEQUENCE clause (§2002:12.3.4.6.3 GR4, GR5).
_NATIVE_FILE = _Sequences(_SharedOrder({}, why=_FILE_ORDER), _Places({}, why=_FILE_ORDER))


def alphabet_places(environment: list[Token], named: str | None) -> _Places | None:
    """The places the SPECIAL-NAMES ALPHABET clause of `named` fixes (`_Places`), None for a STANDARD-1 or STANDARD-2
    alphabet (or a UCS-4, UTF-8 or UTF-16 one, §2002:12.2.6.3 GR8), which fixes every character's, and no place for NATIVE, an
    implementor-name, an alphabet the unit does not define, no name, or an alphabet that is LOCALE, whose locale it gives. The clause is read to its first element this reading does not follow: a numeric literal (the
    native set's ordinal position, whose character the implementor gives), a figurative constant other than SPACE, a
    THROUGH phrase or ALSO group with a multi-character literal (one character each: §1985:VI.4.5.3 SR4b), or a
    THROUGH phrase and an ALSO phrase together. Characters listed after that element are left to the unlisted, above
    all the listed ones."""
    if named is None or (start := _alphabet_start(environment, named)) is None:
        return _Places({})
    if start < len(environment) and environment[start].upper in ("STANDARD-1", "STANDARD-2", "UCS-4", "UTF-8", "UTF-16"):
        return None
    if start < len(environment) and environment[start].upper == "LOCALE":
        name = environment[start + 1] if start + 1 < len(environment) else None
        named_one = name is not None and name.kind == WORD and name.upper not in _SPECIAL_NAMES_CLAUSES_STANDARD | _AFTER_SPECIAL_NAMES
        return _Places({}, locale=name.upper if named_one else _CURRENT_LOCALE)
    if start < len(environment) and environment[start].upper == SUITE_CODE_NAME:
        return _Places({}, code_name=True)
    body = environment[start:]

    def literal(k: int) -> str | None:
        if k >= len(body):
            return None
        t = body[k]
        return " " if t.kind == WORD and t.upper in ("SPACE", "SPACES") else _characters(t)

    rank: dict[str, int] = {}
    open_above: set[str] = set()
    unsure: set[str] = set()
    place = 0
    opened = False

    def put(c: str, at: int) -> None:
        if c in rank or c in unsure:
            rank.pop(c, None)
            unsure.add(c)
        else:
            rank[c] = at
            if opened:
                open_above.add(c)

    i = 0
    while (first := literal(i)) is not None:
        word = body[i + 1].upper if i + 1 < len(body) and body[i + 1].kind == WORD else None
        if word in _THRU:
            last = literal(i + 2)
            if len(first) != 1 or last is None or len(last) != 1:
                break
            put(first, place)
            place += 1
            if last != first:
                opened = True
                put(last, place)
                place += 1
            i += 3
        elif word == "ALSO":
            group, k = [first], i + 1
            while k < len(body) and body[k].kind == WORD and body[k].upper == "ALSO" and literal(k + 1) is not None:
                group.append(literal(k + 1))
                k += 2
            if any(len(g) != 1 for g in group) or (k < len(body) and body[k].kind == WORD and body[k].upper == "ALSO"):
                break
            for c in group:
                put(c, place)
            place += 1
            i = k
        else:
            for c in first:
                put(c, place)
                place += 1
            i += 1
    return _Places(rank, frozenset(open_above), frozenset(unsure))


def _reference_modified(classes: set[str]) -> set[str]:
    """The classes of a reference-modified item of these classes: one of usage display, numeric or numeric-edited, is
    alphanumeric ("the categories numeric and numeric-edited are considered class and category national if the usage is
    national; otherwise they are considered class and category alphanumeric", §2023:8.4.3.3.4 GR6c); a national one
    stays national, and an item whose display form is the implementor's (a sign not separate, computational storage)
    keeps that description."""
    return {ALPHANUMERIC_CLASS if c in (NUMERIC_DISPLAY_CLASS, NUMERIC_EDITED_CLASS) else c for c in classes}


def _operand_classes(args: list[Token], i: int, lookup: Callable[..., set[str] | None]) -> tuple[set[str], int]:
    """The classes of the one operand of a function's arguments that begins at `args[i]`, and the index past it: a
    literal's, an identifier's (with its qualifiers, subscripts and reference modification), a nested function's
    result; an operator or a parenthesis is part of an arithmetic expression, numeric."""
    t = args[i]
    literal = {ALPHANUMERIC: ALPHANUMERIC_CLASS, NUMBER: NUMERIC_DISPLAY_CLASS, NATIONAL: NATIONAL_CLASS,
               BOOLEAN: BOOLEAN_CLASS}.get(t.kind)
    if literal is not None:
        return {literal}, i + 1
    if t.kind == WORD and t.upper == "FUNCTION":
        result, end = _function_result(args, i, lookup)
        return {result}, end
    if t.kind == WORD:
        k = i + 1
        qualifiers: list[str] = []
        while k + 1 < len(args) and args[k].upper in ("OF", "IN") and args[k + 1].kind == WORD:
            qualifiers.append(args[k + 1].upper)
            k += 2
        k, refmod = skip_parens(args, k)
        found = lookup(t.upper, tuple(qualifiers)) or {UNKNOWN_CLASS}
        return (_reference_modified(found) if refmod else found), k
    return {NUMERIC_DISPLAY_CLASS}, i + 1


def _argument_classes(args: list[Token], lookup: Callable[..., set[str] | None]) -> set[str]:
    """The classes of every argument of one function (`_operand_classes`)."""
    classes: set[str] = set()
    i = 0
    while i < len(args):
        found, i = _operand_classes(args, i, lookup)
        classes |= found
    return classes


def _first_argument_classes(args: list[Token], lookup: Callable[..., set[str] | None]) -> set[str]:
    """The classes of argument-1 of one function: its first operand's, numeric when an arithmetic operator follows it."""
    if not args:
        return set()
    found, end = _operand_classes(args, 0, lookup)
    if end < len(args) and args[end].kind == PUNCT and args[end].text in _ARITHMETIC:
        return {NUMERIC_DISPLAY_CLASS}
    return found


def _one_character_class(classes: set[str]) -> str | None:
    """The one character class of a function's arguments: alphanumeric when each is alphanumeric or numeric-edited
    (class alphanumeric; the lint reads an alphabetic item as alphanumeric), national when each is national, else
    None."""
    if classes and classes <= {ALPHANUMERIC_CLASS, NUMERIC_EDITED_CLASS}:
        return ALPHANUMERIC_CLASS
    if classes and classes <= {NATIONAL_CLASS, NUMERIC_NATIONAL_CLASS}:
        return NATIONAL_CLASS
    return None


def _function_span(tokens: list[Token], j: int) -> tuple[int, bool, list[Token]]:
    """The index past the function-identifier at `tokens[j]` (the word FUNCTION) and its reference modification, whether
    it is reference modified, and the tokens of its arguments."""
    if j + 2 < len(tokens) and tokens[j + 2].kind == PUNCT and tokens[j + 2].text == "(":
        end, refmod = skip_parens(tokens, j + 2)
        close = j + 2
        depth = 0
        while close < end:  # the closing parenthesis of the argument list
            depth += 1 if tokens[close].text == "(" and tokens[close].kind == PUNCT else 0
            depth -= 1 if tokens[close].text == ")" and tokens[close].kind == PUNCT else 0
            close += 1
            if depth == 0:
                break
        return end, refmod, tokens[j + 3:close - 1]
    return j + 2, False, []


def _function_arguments(tokens: list[Token], j: int) -> list[Token]:
    return _function_span(tokens, j)[2]


def function_class(name: str, args: list[Token], lookup: Callable[..., set[str] | None]) -> str:
    """The class of what the function `name` returns for the argument tokens `args` (`INTRINSIC_FUNCTIONS`): the one
    type its table entry names, or, of the types it names, the one its argument-1, its arguments or its destination
    format settles. UNKNOWN_CLASS when the arguments settle none of them (an argument the lint cannot class, a mix of
    classes) and for a user-defined function, whose type is its RETURNING item's."""
    fn = INTRINSIC_FUNCTIONS.get(name)
    if fn is None:
        return UNKNOWN_CLASS
    types = {_FUNCTION_TYPE_CLASSES[t] for t in fn.type.split(" or ")}
    if len(types) == 1:
        return next(iter(types))
    found: str | None = None
    if fn.follows == ARGUMENT_1:
        found = _one_character_class(_first_argument_classes(args, lookup))
    elif fn.follows == ARGUMENTS:
        classes = _argument_classes(args, lookup)
        found = _one_character_class(classes) or (
            NUMERIC_DISPLAY_CLASS if classes and classes <= _UNSEQUENCED_ARGUMENTS else
            INDEX_CLASS if classes == {INDEX_CLASS} else None)
    elif fn.follows == DESTINATION:
        k = len(args)
        while k > 0 and args[k - 1].kind == WORD and args[k - 1].upper in _CONVERT_FORMATS:
            k -= 1
        destination = {t.upper for t in args[k + 1:]}  # the formats after the one source-format word
        found = (NATIONAL_CLASS if destination & _CONVERT_NATIONAL else ALPHANUMERIC_CLASS) if destination else None
    return found if found in types else UNKNOWN_CLASS


def _function_result(tokens: list[Token], j: int, lookup: Callable[..., set[str] | None]) -> tuple[str, int]:
    """The class a function-identifier at `tokens[j]` (the word FUNCTION) returns (`function_class`), and the index past
    it and its reference modification, which leaves an alphanumeric or national result of its class."""
    name = tokens[j + 1].upper if j + 1 < len(tokens) else ""
    end, _, args = _function_span(tokens, j)
    return function_class(name, args, lookup), end


#: What leaves a function of more than one type untyped, as a refusal says it.
_UNSETTLED = {ARGUMENT_1: "its argument-1 does", ARGUMENTS: "its arguments do", DESTINATION: "its destination format does"}


def _function_issue(t: Token, name: str, result: str) -> PortabilityIssue | None:
    """Why a DISPLAY of a function-identifier whose class is `result` is refused, or None: a result that is not
    alphanumeric (a numeric, national or boolean one, one whose arguments settle no type, a user-defined function's),
    or an alphanumeric one whose characters the standard leaves to the implementor."""
    fn = INTRINSIC_FUNCTIONS.get(name.upper())
    if result in PORTABLE_CLASSES:
        return None if fn is None or fn.content is None else PortabilityIssue(
            t.line, t.source, f"FUNCTION {name}", f"a function result whose content is the implementor's: {fn.content}")
    if fn is None:
        why = "the result of a user-defined function, whose type is its RETURNING item's"
    elif result == UNKNOWN_CLASS:
        why = f"a function result of type {fn.type}, which {_UNSETTLED[fn.follows]} not settle"
    else:
        why = f"a function result: {result}"
    return PortabilityIssue(t.line, t.source, f"FUNCTION {name}", why)


def _display_operands(tokens: list[Token], i: int) -> tuple[list[list[int]], int]:
    """The operands of the DISPLAY statement at `tokens[i]`, and the index of the token that ends them. An operand is the
    indexes its terms start at: one, or one for each literal of a concatenation expression, which is one operand of literals
    (§2002:8.8.3.3 GR1)."""
    operands: list[list[int]] = []
    j = i + 1
    while j < len(tokens) and (end := _display_term(tokens, j)) is not None:
        operands.append([j])
        j = end
        while j + 1 < len(tokens) and tokens[j].text == "&" and (end := _display_term(tokens, j + 1)) is not None:
            operands[-1].append(j + 1)
            j = end
    return operands, j


def _is_retry_phrase(tokens: list[Token], j: int) -> bool:
    """Whether `tokens[j]` begins a RETRY phrase, `RETRY {arithmetic-expression-1 TIMES | FOR arithmetic-expression-2 SECONDS |
    FOREVER}` (§2002:14.6.8.1), of the statement whose phrase the DISPLAY before it stands in; RETRY is a data-name at 85."""
    if tokens[j].upper != "RETRY" or j + 1 == len(tokens):
        return False
    phrase = [t.upper for t in tokens[j + 1:_statement_after(tokens, j)]]
    return phrase[:1] in (["FOR"], ["FOREVER"]) or "TIMES" in phrase


def _display_term(tokens: list[Token], j: int) -> int | None:
    """The index past the literal or identifier at `tokens[j]`, a data-name with its qualifiers, subscripts and reference
    modification, or None where none starts."""
    t = tokens[j]
    if t.kind in (ALPHANUMERIC, NATIONAL, BOOLEAN, NUMBER):
        return j + 1
    if t.kind != WORD or t.upper in _DISPLAY_STOP or t.upper.startswith("END-") or _is_retry_phrase(tokens, j):
        return None
    if t.upper == "ALL" and j + 1 < len(tokens):
        return j + 2
    if t.upper in _FIGURATIVES or t.upper in ("NULL", "NULLS"):
        return j + 1
    if t.upper == "FUNCTION":
        return _function_span(tokens, j)[0]
    return skip_parens(tokens, _past_qualifiers(tokens, j + 1))[0]


def _past_qualifiers(tokens: list[Token], k: int) -> int:
    """The index past the qualifiers (`OF G`, `IN G`) at `tokens[k]`."""
    while k + 1 < len(tokens) and tokens[k].upper in ("OF", "IN") and tokens[k + 1].kind == WORD:
        k += 2
    return k


def _unit_display_issues(tokens: list[Token], lookup: Callable[..., set[str] | None],
                         passed: frozenset[str]) -> list[PortabilityIssue]:
    """The refused DISPLAY operands of one procedure division's tokens, `lookup` giving a data-name's classes and
    `passed` the mnemonic-names UPON may name."""
    issues: list[PortabilityIssue] = []
    i = 0
    while i < len(tokens):
        if not (tokens[i].kind == WORD and tokens[i].upper == "DISPLAY"):
            i += 1
            continue
        operands, i = _display_operands(tokens, i)
        terms = [j for operand in operands for j in operand]
        if any(_term_classes(tokens, j, lookup) == {SCREEN_CLASS} for j in terms):
            continue   # the screen format of the statement: what it shows is not compared (`requires.comparison`)
        issues.extend(issue for j in terms if (issue := _display_term_issue(tokens, j, lookup)) is not None)
        if i < len(tokens) and (t := tokens[i]).kind not in (PERIOD, DIRECTIVE):
            if t.kind != WORD:
                issues.append(PortabilityIssue(t.line, t.source, t.text, "not a literal or an identifier (an expression?)"))
            elif t.upper == "UPON":
                device = tokens[i + 1].upper if i + 1 < len(tokens) and tokens[i + 1].kind == WORD else None
                if device in passed:
                    continue
                issues.append(PortabilityIssue(t.line, t.source, "UPON",
                                               "an implementor-defined device, not the standard display device"))
    return issues


def _term_classes(tokens: list[Token], j: int, lookup: Callable[..., set[str] | None]) -> set[str]:
    """The classes of what the data-name at `tokens[j]` shows; the empty set for a literal, a figurative constant and a
    function-identifier."""
    t = tokens[j]
    if t.kind != WORD or t.upper in _FIGURATIVES or t.upper in ("ALL", "NULL", "NULLS", "FUNCTION"):
        return set()
    k = _past_qualifiers(tokens, j + 1)
    found = lookup(t.upper, tuple(q.upper for q in tokens[j + 2:k:2])) or {UNKNOWN_CLASS}
    return _reference_modified(found) if skip_parens(tokens, k)[1] else found


def _display_term_issue(tokens: list[Token], j: int, lookup: Callable[..., set[str] | None]) -> PortabilityIssue | None:
    """Why the literal or identifier at `tokens[j]` may not stand in a portable DISPLAY, or None."""
    t = tokens[j]
    if t.kind in (NATIONAL, BOOLEAN, NUMBER):
        return PortabilityIssue(t.line, t.source, t.text, f"a {t.kind}")
    if t.kind != WORD:
        return None
    if t.upper == "ALL" and j + 1 < len(tokens):
        lit = tokens[j + 1]
        return None if lit.kind == ALPHANUMERIC else PortabilityIssue(
            lit.line, lit.source, "ALL " + lit.text, "the ALL form of a " + lit.kind)
    if t.upper in ("NULL", "NULLS"):
        return PortabilityIssue(t.line, t.source, t.text, "a pointer figurative constant")
    if t.upper == "FUNCTION":
        name = tokens[j + 1].text if j + 1 < len(tokens) else ""
        return _function_issue(t, name, _function_result(tokens, j, lookup)[0])
    bad = sorted(c for c in _term_classes(tokens, j, lookup) if c not in PORTABLE_CLASSES)
    return PortabilityIssue(t.line, t.source, t.text, _why(bad)) if bad else None


#: The item whose DISPLAY stands before each result line of a test that shows a screen (`result_line_issues`).
RESULT_GAP = "RESULT-GAP"


def result_line_issues(tokens: list[Token]) -> list[tuple[Token, str]]:
    """How the procedure divisions in `tokens` (a compilation group, COPY already expanded) of a test that shows a screen write
    a result line that a terminal may not show whole, each with its DISPLAY (§3.3, kb/Work PB9019). A result line is ONE
    operand, and the statement before it is `DISPLAY RESULT-GAP`, a line of a character no result line has: a terminal's
    driver sends only the characters that change, so a line written where another one stands comes out whole only when
    every character of it differs. The screen format of DISPLAY writes no result line."""
    issues: list[tuple[Token, str]] = []
    units = source_units(tokens)
    for unit, (lookup, _) in zip(units, _unit_lookups(units)):
        proc = unit.procedure
        for i, t in enumerate(proc):
            if not (t.kind == WORD and t.upper == "DISPLAY"):
                continue
            operands = _display_operands(proc, i)[0]
            if len(operands) > 1:
                issues.append((t, f"a DISPLAY of {len(operands)} operands: a result line is ONE operand, so build the line in an "
                                  f"alphanumeric item (STRING ... INTO RESULT-LINE) and DISPLAY that item"))
            elif operands and proc[i + 1].upper != RESULT_GAP and _term_classes(proc, i + 1, lookup) != {SCREEN_CLASS} and (
                    [x.upper for x in proc[max(i - 2, 0):i]] != ["DISPLAY", RESULT_GAP]):
                issues.append((t, f"a result line with no DISPLAY {RESULT_GAP} directly before it: the terminal may then send "
                                  f"only the characters in which the line differs from the one it replaces"))
    return issues


# ── ACCEPT from standard input ───────────────────────────────────────────────────────────────────────────────────────

#: The device-names WiseOwl binds to standard input, and so what an ACCEPT FROM one of them (or from a mnemonic-name
#: SPECIAL-NAMES binds to one) reads: the rows of `src/WiseOwl.Cobol.Editions/ImplementorNames.cs` whose capability
#: includes input (ISO §2023:14.9.1.4 GR5: "The implementor shall specify the device that is used if the FROM phrase is
#: not specified"; docs/conformance/7/DOC-A.1-2.md). A self-test of `generate.py` reads that table and holds this set to it.
STDIN_DEVICES = frozenset({"CONSOLE", "SYSIN"})


def device_accepts(tokens: list[Token]) -> list[Token]:
    """The ACCEPT tokens of the procedure divisions in `tokens` (a compilation group, COPY already expanded) that begin a
    statement reading standard input: an ACCEPT with no FROM phrase, or FROM a device-name of `STDIN_DEVICES` or a
    mnemonic-name its unit's SPECIAL-NAMES, or a containing unit's (`configuration_environment`), binds to one. An
    ACCEPT of a screen item, or FROM DATE, DAY, TIME, DAY-OF-WEEK or any other source, reads no standard input."""
    found: list[Token] = []
    units = source_units(tokens)
    for k, unit in enumerate(units):
        mnemonics: set[str] = set()
        env = configuration_environment(units, k)
        for k, tok in enumerate(env):
            if tok.kind == WORD and tok.upper in STDIN_DEVICES:
                j = k + 1
                if j < len(env) and env[j].kind == WORD and env[j].upper == "IS":
                    j += 1
                if j < len(env) and env[j].kind == WORD:
                    mnemonics.add(env[j].upper)
        screens = {name for name, classes in data_classes(unit.data).items() if SCREEN_CLASS in classes}
        proc = unit.procedure
        for i, tok in enumerate(proc):
            if not (tok.kind == WORD and tok.upper == "ACCEPT") or i + 1 >= len(proc) or proc[i + 1].kind != WORD:
                continue
            target = proc[i + 1].upper
            j = i + 2
            while j + 1 < len(proc) and proc[j].upper in ("OF", "IN") and proc[j + 1].kind == WORD:
                j += 2
            j, _ = skip_parens(proc, j)
            if j < len(proc) and proc[j].kind == WORD and proc[j].upper == "FROM":
                source = proc[j + 1].upper if j + 1 < len(proc) else ""
                if source in STDIN_DEVICES or source in mnemonics:
                    found.append(tok)
            elif target not in screens:
                found.append(tok)
    return found


#: The sentence of each edition that makes a relation of literals only no program of it, oldest first: the clause and its text.
#: At 1985 the operand must be "a variable", so an arithmetic expression of literals is no reference to one; at 2002 and later
#: the operand must be "not a literal", which an arithmetic expression is (§3.3).
RELATION_OF_LITERALS: dict[str, tuple[str, str]] = {
    "85": ("§1985:VI.6.3.1.1", "The relation condition must contain at least one reference to a variable."),
    "2002": ("§2002:8.8.4.1.1", "A relation condition shall contain at least one reference to an operand that is not a literal"),
    "2014": ("§2014:8.8.4.1.1", "A relation condition shall contain at least one reference to an operand that is not a literal"),
    "2023": ("§2023:8.8.4.2.1", "A relation condition shall contain at least one reference to an operand that is not a literal"),
}
_SIGN_OF_LITERAL = ("§1985:VI.6.3.1.5", "Arithmetic-expression-1 must contain at least one reference to a variable")
_FIGURATIVE_OPERANDS = _CHARACTER_FIGURATIVES | {"ZERO", "ZEROS", "ZEROES"}
_LITERAL_KINDS = (NUMBER, ALPHANUMERIC, NATIONAL, BOOLEAN)
_COMPARISON_SIGNS = ("=", "<", ">")
#: Words that end the operand run on the left of a relational operator: the keyword a condition follows, a connective or a
#: clause word.
_LEFT_BOUNDARY = _NOT_OPERANDS | {"PERFORM", "AFTER", "VARYING", "BY", "FROM", "OTHER", "ALSO", "TRUE", "FALSE", "SEARCH",
                                  "EVALUATE", "END-IF", "END-PERFORM", "END-SEARCH", "END-EVALUATE"}


def _is_arithmetic_sign(t: Token) -> bool:
    return t.kind == PUNCT and bool(t.text) and all(c in "+-*/" for c in t.text)


def _symbolic_names(environment: list[Token]) -> frozenset[str]:
    """Every symbolic-character the SPECIAL-NAMES paragraph defines (§1985:VI.4.5.2 format: the names before each IS or ARE,
    the integers after it and an optional IN phrase): "a user-defined figurative constant" (§2023:8.3.2.2.29), a literal
    to a relation condition whatever character it stands for."""
    names: set[str] = set()
    n = len(environment)
    for start in range(n - 1):
        if not (environment[start].upper == "SYMBOLIC" and environment[start + 1].upper in ("CHARACTERS", "CHARACTER")):
            continue
        i, group = start + 2, True
        while i < n and environment[i].kind != PERIOD:
            t = environment[i]
            if t.kind == WORD and t.upper in ("IS", "ARE"):
                group = False
            elif t.kind == WORD and t.upper == "IN":
                i += 1   # the alphabet-name that follows is no symbolic-character
                group = False
            elif t.kind == WORD and t.upper in _SPECIAL_NAMES_CLAUSES:
                break
            elif t.kind == WORD:
                if i > 0 and environment[i - 1].kind == NUMBER:
                    group = True
                if group:
                    names.add(t.upper)
            i += 1
    return frozenset(names)


def _literal_run_left(tokens: list[Token], e: int, figuratives: frozenset[str]) -> tuple[str, bool]:
    """The run of operand tokens ending at `tokens[e]`, read back to the keyword or connective that opens the operand:
    ("literal", arithmetic) when every token is a literal, a figurative constant (`figuratives` the program's symbolic-characters
    too), an arithmetic sign or a parenthesis, ("variable", _) when a word that is none of these is in it, ("empty", _) when
    there is no operand (the omitted subject of an abbreviated condition). `arithmetic` says whether a sign or a parenthesis
    is in it."""
    depth, count, arithmetic, j = 0, 0, False, e
    while j >= 0:
        t = tokens[j]
        if t.kind == PUNCT:
            if t.text == ")":
                depth += 1
                arithmetic = True
            elif t.text == "(":
                if depth == 0:
                    break
                depth -= 1
            elif _is_arithmetic_sign(t):
                arithmetic = True
            elif depth:
                return "variable", arithmetic   # a reference modifier's colon or a subscript's comma
            else:
                break
        elif t.kind == WORD:
            if t.upper in _LEFT_BOUNDARY:
                break
            if t.upper not in _FIGURATIVE_OPERANDS and t.upper not in figuratives and t.upper != "ALL":
                return "variable", arithmetic
        elif t.kind not in _LITERAL_KINDS:
            break
        count += 1
        j -= 1
    return ("literal", arithmetic) if count else ("empty", False)


def _skip_parenthesized(tokens: list[Token], j: int) -> int:
    """The index past the balanced parentheses that start at `tokens[j]`, or `j` when none start there."""
    if not (j < len(tokens) and tokens[j].kind == PUNCT and tokens[j].text == "("):
        return j
    depth = 0
    while j < len(tokens):
        if tokens[j].kind == PUNCT and tokens[j].text in "()":
            depth += 1 if tokens[j].text == "(" else -1
            if depth == 0:
                return j + 1
        j += 1
    return j


def _operand_run_right(tokens: list[Token], start: int, figuratives: frozenset[str]) -> tuple[str, bool, int]:
    """The arithmetic expression or operand that starts at `tokens[start]`: ("literal", arithmetic, the index past it) when it
    is literals, figurative constants and signs only, ("variable", arithmetic, the index past it) when a data item or a
    function is in it (a qualification, a subscript, a reference modifier and a function's arguments are part of it),
    ("empty", _, start) when no operand starts there."""
    depth, consumed, arithmetic, expecting, variable, j = 0, 0, False, True, False, start
    while j < len(tokens):
        t = tokens[j]
        if expecting:
            if t.kind == PUNCT and t.text in ("+", "-"):
                arithmetic = arithmetic or j > start
            elif t.kind == PUNCT and t.text == "(":
                depth += 1
                arithmetic = True
            elif t.kind in _LITERAL_KINDS or (t.kind == WORD and (t.upper in _FIGURATIVE_OPERANDS or t.upper in figuratives)):
                consumed += 1
                expecting = False
            elif t.kind == WORD and t.upper == "ALL":
                pass
            elif t.kind == WORD and t.upper not in _LEFT_BOUNDARY:
                consumed += 1
                expecting, variable = False, True
                if t.upper == "FUNCTION" and j + 1 < len(tokens):
                    j += 1
                while j + 2 < len(tokens) and tokens[j + 1].kind == WORD and tokens[j + 1].upper in ("OF", "IN"):
                    j += 2
                j = _skip_parenthesized(tokens, j + 1) - 1
                j = _skip_parenthesized(tokens, j + 1) - 1   # a subscript or function arguments, then a reference modifier
            else:
                return "empty", arithmetic, start
        elif t.kind == PUNCT and t.text == ")" and depth:
            depth -= 1
        elif _is_arithmetic_sign(t):
            expecting, arithmetic = True, True
        else:
            break
        j += 1
    if consumed and not expecting and not depth:
        return ("variable" if variable else "literal"), arithmetic, j
    return "empty", arithmetic, start


def _relation_operator_end(tokens: list[Token], j: int) -> int | None:
    """The index past the relational operator that starts at `tokens[j]` (an optional IS, an optional NOT, then a sign or
    EQUAL, GREATER or LESS with its THAN, TO and OR EQUAL), or None when none starts there."""
    k = j
    for word in ("IS", "NOT"):
        if k < len(tokens) and tokens[k].kind == WORD and tokens[k].upper == word:
            k += 1
    if k >= len(tokens):
        return None
    t = tokens[k]
    if t.kind == PUNCT and t.text in _COMPARISON_SIGNS:
        while k < len(tokens) and tokens[k].kind == PUNCT and tokens[k].text in _COMPARISON_SIGNS:
            k += 1
        return k
    if t.kind == WORD and t.upper in ("EQUAL", "GREATER", "LESS"):
        k += 1
        while k < len(tokens) and tokens[k].kind == WORD and (tokens[k].upper in ("THAN", "TO", "EQUAL") or (
                tokens[k].upper == "OR" and k + 1 < len(tokens) and tokens[k + 1].upper in ("EQUAL", "GREATER", "LESS"))):
            k += 1
        return k
    return None


def relation_of_literals_issues(tokens: list[Token], editions: Iterable[str]) -> list[PortabilityIssue]:
    """Every relation condition of the compilation group `tokens` (COPY already expanded) whose operands are all literals or
    figurative constants (a symbolic-character is one, §2023:8.3.2.2.29; at 1985 an arithmetic expression of them too): no
    program of an edition that bars it. "The relation condition must contain at least one reference to a variable"
    (§1985:VI.6.3.1.1), "A relation condition shall contain at least one reference to an operand that is not a literal"
    (§2002:8.8.4.1.1, §2014:8.8.4.1.1, §2023:8.8.4.2.1; `RELATION_OF_LITERALS`), and a sign condition's
    "Arithmetic-expression-1 must contain at least one reference to a variable" (§1985:VI.6.3.1.5; the later editions have
    no such sentence). The omitted subject of an abbreviated condition stands for the subject written before it, and an
    abbreviated object (`AND|OR [NOT] operand`) is a relation of that subject. The oldest edition `editions` holds gives the
    sentence cited; an arithmetic expression of literals is no variable at 1985 but is an operand that is not a literal at
    2002 and later, so it is judged only when 1985 is held. A function-identifier is the data item its function
    represents (§1985:III.2, Function-Identifier), so it is an operand that references more than a literal. WiseOwl accepts
    such a relation as its own extension (docs/conformance/3/D-RELLITERAL.md); a portable test does not write it. Every
    statement is read, the ones a run does not execute too: the source is illegal wherever it is."""
    held = [e for e in RELATION_OF_LITERALS if e in set(editions)]
    if not held:
        return []
    at85 = held[0] == "85"
    cite, text = RELATION_OF_LITERALS[held[0]]
    issues: list[PortabilityIssue] = []

    def literal(kind: str, arithmetic: bool) -> bool:
        return kind == "literal" and (at85 or not arithmetic)

    for unit in source_units(tokens):
        proc = unit.procedure
        symbolic = _symbolic_names(unit.environment)
        subject: bool | None = None  # whether the subject of the condition being read is literals only
        read_to = 0   # the index past the relational operator last read: its own words start no operator
        for j, t in enumerate(proc):
            if j < read_to:
                continue
            if t.kind == PERIOD or (t.kind == WORD and t.upper in ("IF", "UNTIL", "WHEN")):
                subject = None
            if j > 0 and proc[j - 1].kind == WORD and proc[j - 1].upper in ("IS", "NOT"):
                continue   # the operator that starts at the IS or NOT before this token has been read from there
            if at85 and t.kind == WORD and t.upper in ("IS", "NOT", "POSITIVE", "NEGATIVE"):
                k = j
                while k < len(proc) and proc[k].kind == WORD and proc[k].upper in ("IS", "NOT"):
                    k += 1
                if k < len(proc) and proc[k].kind == WORD and proc[k].upper in (
                        "POSITIVE", "NEGATIVE", "ZERO", "ZEROS", "ZEROES"):
                    if _literal_run_left(proc, j - 1, symbolic)[0] == "literal":
                        issues.append(PortabilityIssue(
                            t.line, t.source, "sign condition",
                            f"its operand is a literal: \"{_SIGN_OF_LITERAL[1]}\" ({_SIGN_OF_LITERAL[0]}), so it is "
                            f"no 1985 program; a data item holds the value"))
                    continue
            end = _relation_operator_end(proc, j)
            if end is None or (j > 0 and proc[j - 1].kind == WORD and proc[j - 1].upper == "KEY"):
                continue   # a KEY phrase is no relation condition
            read_to = end
            left_kind, left_arithmetic = _literal_run_left(proc, j - 1, symbolic)
            right_kind, right_arithmetic, after = _operand_run_right(proc, end, symbolic)
            if left_kind != "empty":
                subject = literal(left_kind, left_arithmetic)
            if subject and literal(right_kind, right_arithmetic):
                issues.append(PortabilityIssue(
                    t.line, t.source, "relation condition",
                    f"every operand is a literal: \"{text}\" ({cite}), so it is no program of the edition the test is "
                    f"accepted at; a data item holds the value"))
            k = after if right_kind in ("literal", "variable") else len(proc)
            while k < len(proc) and proc[k].kind == WORD and proc[k].upper in ("AND", "OR"):
                k += 1
                if k < len(proc) and proc[k].kind == WORD and proc[k].upper == "NOT":
                    k += 1
                kind, arithmetic, past = _operand_run_right(proc, k, symbolic)
                if kind == "empty" or (past < len(proc) and _relation_operator_end(proc, past) is not None):
                    break   # a relation of its own, read at its operator
                if subject and literal(kind, arithmetic):
                    issues.append(PortabilityIssue(
                        proc[k].line, proc[k].source, "abbreviated relation condition",
                        f"its inserted subject and its object are literals: \"{text}\" ({cite}), so it is no program of "
                        f"the edition the test is accepted at; a data item holds the value"))
                k = past
    return issues
