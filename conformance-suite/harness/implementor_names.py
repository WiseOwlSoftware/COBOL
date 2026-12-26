"""The names only the implementor gives, as a portable test writes them (DESIGN-conformance-suite.md §3.3; kb/Work PB9168).

A computer-name, a switch-name, a feature-name, a device-name, a code-name, an entry-convention-name and the operands of a LOCALE, an ORDER
TABLE and a RECORD DELIMITER clause are the implementor's: the text says which places of a program hold one, and leaves to
each implementation which ones it accepts
(§1985:C.2 items 8, 9 and 12; §2002:12.2.6.2 SR8 and 12.2.6.3 GR5, GR17; §2014:12.3.6.2 SR8 and 12.3.6.3 GR5, GR17;
§2023:12.3.7.3 SR8 and 12.3.7.4 GR5, GR17). So no test that writes one out is a program every implementation accepts. A test
writes a PLACEHOLDER instead, and the harness writes the name the compiler's adapter supplies (`implementor-names`) over it
before the test is compiled. An adapter supplies what its compiler has: a test that writes a placeholder without a value is NOT
APPLICABLE to that compiler (`missing`), as a test of an optional element the profile does not claim is.

What a test may expect of a name is what the edition's text says of EVERY such name, and what `PLACEHOLDERS` says the adapter
promises of its value; never the content of one locale or one ordering table.

The names are written over the placeholders of the test's program, of the library texts and separate units it declares, each read in the
reference format it begins in, and of its other declared files, which are data (`DATA`): the manifest names each declared file that
holds one, with how it is read (`placeholders-in`), and every other file is staged byte for byte.

The substitution exists in two languages by nature: `substitute` here, which every script that compiles a test calls through
`staged` (run.py's `stage` first), and SuiteImplementorNames in tests/_shared, which SuiteSource, the one reader of a test's program there, calls. Both are held to
implementor-names-fixture.json.

Standard library only: the harness runs wherever Python 3 does (§5).
"""
from __future__ import annotations

import re
from dataclasses import dataclass
from typing import Iterable, Mapping

from cobol_text import FIXED_TEXT_END, SEQUENCE_AREA, SOURCE_FORMAT

SUITE_COMPUTER = "SUITE-COMPUTER"
SUITE_SWITCH = "SUITE-SWITCH"
SUITE_SWITCH_2 = "SUITE-SWITCH-2"
SUITE_FEATURE = "SUITE-FEATURE"
SUITE_DISPLAY_DEVICE = "SUITE-DISPLAY-DEVICE"
SUITE_ACCEPT_DEVICE = "SUITE-ACCEPT-DEVICE"
SUITE_LOCALE = "SUITE-LOCALE"
SUITE_LOCALE_2 = "SUITE-LOCALE-2"
SUITE_OTHER_LC_TIME = "SUITE-OTHER-LC-TIME"
SUITE_OTHER_LC_COLLATE = "SUITE-OTHER-LC-COLLATE"
SUITE_OTHER_LC_CTYPE = "SUITE-OTHER-LC-CTYPE"
SUITE_OTHER_LC_MONETARY = "SUITE-OTHER-LC-MONETARY"
SUITE_OTHER_LC_MONETARY_SIGN = "SUITE-OTHER-LC-MONETARY-SIGN"
SUITE_OTHER_LC_MONETARY_GROUP = "SUITE-OTHER-LC-MONETARY-GROUP"
SUITE_LOCALE_CURRENCY = "SUITE-LOCALE-CURRENCY"
SUITE_WIDER_LC_CTYPE = "SUITE-WIDER-LC-CTYPE"
SUITE_DISTINCT_LC_NUMERIC = "SUITE-DISTINCT-LC-NUMERIC"
SUITE_LOCALE_NAME = "SUITE-LOCALE-NAME"
SUITE_LOCALE_MISSING = "SUITE-LOCALE-MISSING"
SUITE_LOCALE_INCOMPLETE = "SUITE-LOCALE-INCOMPLETE"
SUITE_ORDER_TABLE = "SUITE-ORDER-TABLE"
SUITE_ORDER_TABLE_MISSING = "SUITE-ORDER-TABLE-MISSING"
SUITE_OTHER_ORDER_TABLE = "SUITE-OTHER-ORDER-TABLE"
SUITE_RECORD_DELIMITER = "SUITE-RECORD-DELIMITER"
SUITE_ENTRY_CONVENTION = "SUITE-ENTRY-CONVENTION"
SUITE_SEND_FEATURE = "SUITE-SEND-FEATURE"
SUITE_LONGER_LC_TIME = "SUITE-LONGER-LC-TIME"
SUITE_PARTIAL_LC_COLLATE = "SUITE-PARTIAL-LC-COLLATE"
SUITE_LOCALE_NATIONAL = "SUITE-LOCALE-NATIONAL"
SUITE_ORDER_TABLE_NATIONAL = "SUITE-ORDER-TABLE-NATIONAL"
SUITE_CODE_NAME = "SUITE-CODE-NAME"
SUITE_LABEL_ITEM = "SUITE-LABEL-ITEM"
SUITE_LABEL_ITEM_2 = "SUITE-LABEL-ITEM-2"

#: The three forms of a value: a system-name, a COBOL word of the basic letters, digits and hyphens, at most 30 long, neither
#: beginning nor ending with a hyphen and holding a letter (the shape every edition gives one before the implementor's own rules
#: restrict it), or an alphanumeric literal of 1 to 40 printing characters, its delimiters included in the value, or a
#: national literal of such characters.
SYSTEM_NAME = re.compile(r"^(?=.{1,30}$)(?=[A-Za-z0-9-]*[A-Za-z])[A-Za-z0-9](?:[A-Za-z0-9-]*[A-Za-z0-9])?$")
LITERAL = re.compile(r"""^(?:"[ !#-~]{1,40}"|'[ -&(-~]{1,40}')$""")
NATIONAL_LITERAL = re.compile(r"""^[Nn](?:"[ !#-~]{1,40}"|'[ -&(-~]{1,40}')$""")


@dataclass(frozen=True)
class Placeholder:
    """One name of the table: what form its value has, and what the adapter that supplies one promises of it."""

    form: re.Pattern[str]
    promise: str


#: The table. A value is written over the placeholder wherever the test's program text writes it, so a placeholder stands in the
#: one place of the general format that holds such a name and nowhere else (`cobol_source.system_name_issues`).
PLACEHOLDERS: dict[str, Placeholder] = {
    SUITE_COMPUTER: Placeholder(SYSTEM_NAME, "a computer-name the compiler accepts in SOURCE-COMPUTER and OBJECT-COMPUTER"),
    SUITE_SWITCH: Placeholder(SYSTEM_NAME, "a switch-name of an external switch that a SET statement may reference"),
    SUITE_SWITCH_2: Placeholder(SYSTEM_NAME, "the same for another external switch: the status of one is not that of the other"),
    SUITE_FEATURE: Placeholder(SYSTEM_NAME, "a feature-name whose mnemonic-name WRITE ADVANCING accepts for a sequential file"),
    SUITE_DISPLAY_DEVICE: Placeholder(SYSTEM_NAME, "a device-name of the standard display device: DISPLAY UPON its mnemonic-name "
                                                   "writes where DISPLAY without UPON does"),
    SUITE_ACCEPT_DEVICE: Placeholder(SYSTEM_NAME, "a device-name of the standard input device: ACCEPT FROM its mnemonic-name reads "
                                                  "where ACCEPT without FROM does"),
    SUITE_LOCALE: Placeholder(LITERAL, "a literal the LOCALE clause accepts, of a locale available when the program runs, whose text "
                                       "of a date (LOCALE-DATE) shows the year, the month and the day, whose text of a time "
                                       "(LOCALE-TIME) shows the hour, the minute and the second, and which gives each basic letter "
                                       "but i and I its own counterpart in UPPER-CASE and in LOWER-CASE; that it has a currency "
                                       "string, a separator or a sign is not promised"),
    SUITE_LOCALE_2: Placeholder(LITERAL, "the same for another locale; that a result differs between the two is not promised"),
    SUITE_OTHER_LC_TIME: Placeholder(LITERAL, "the same for a locale that writes the date 2002-12-31 (LOCALE-DATE) and the time "
                                              "13:45:07 (LOCALE-TIME, LOCALE-TIME-FROM-SECONDS) in another way than SUITE-LOCALE's"),
    SUITE_OTHER_LC_COLLATE: Placeholder(LITERAL, "the same for a locale that puts the letters i and I in the other order than "
                                                 "SUITE-LOCALE's, and gives a single space another place than no character "
                                                 "(LOCALE-COMPARE)"),
    SUITE_OTHER_LC_CTYPE: Placeholder(LITERAL, "the same for a locale that maps the letters i and I in another way than SUITE-LOCALE's, "
                                               "both in UPPER-CASE and in LOWER-CASE, and the other basic letters in the same way; each "
                                               "of the two gives an uppercase and a lowercase letter, and one of them, in either "
                                               "function, a letter that is none of A to Z, a to z"),
    SUITE_OTHER_LC_MONETARY: Placeholder(LITERAL, "the same for a locale that edits the amount 12 by the picture $Z9 in another way "
                                                  "than SUITE-LOCALE's, and gives TEST-NUMVAL-C another result for 1,234.50, for the "
                                                  "two have other separators, and neither takes the other's text of "
                                                  "1234567.89 edited by Z(6)9.99; each has a currency string, a decimal separator, two decimals and a sign "
                                                  "of a negative amount; the currency code of the locale is three capital "
                                                  "letters, none of them I, and is not its currency_symbol, whatever the "
                                                  "case of the letters"),
    SUITE_OTHER_LC_MONETARY_SIGN: Placeholder(LITERAL, "the same for a locale that edits a negative amount by a picture with the symbol + in "
                                                       "another way than SUITE-LOCALE's; each has a sign of a negative amount; the locale has a "
                                                       "currency string and writes it after a positive and after a negative amount"),
    SUITE_OTHER_LC_MONETARY_GROUP: Placeholder(LITERAL, "the same for a locale that edits the amount 1234567 with more than one digit before the "
                                                        "first separator, and with another number of them than SUITE-LOCALE's, which has a "
                                                        "separator there too"),
    SUITE_LOCALE_CURRENCY: Placeholder(LITERAL, "three letters, the first three characters of int_curr_symbol of SUITE-LOCALE and not its "
                                                "currency_symbol: TEST-NUMVAL-C accepts them, a space and an amount with SUITE-LOCALE, which "
                                                "has the currency string before the amount, so NUMVAL-C does not take an "
                                                "amount, a space and them with it, and TEST-NUMVAL-C does not accept the "
                                                "first form with SUITE-OTHER-LC-MONETARY, which has another int_curr_symbol and "
                                                "currency_symbol"),
    SUITE_WIDER_LC_CTYPE: Placeholder(LITERAL, "a literal of a locale whose LC_CTYPE identifies as alphabetic at least one character that "
                                               "CHAR gives under the native alphanumeric collating sequence and that is none of A to Z, a "
                                               "to z and the space"),
    SUITE_DISTINCT_LC_NUMERIC: Placeholder(LITERAL, "a literal of a locale whose LC_NUMERIC has another decimal_point than the period and "
                                                    "another thousands_sep than the comma"),
    SUITE_LOCALE_NAME: Placeholder(SYSTEM_NAME, "an external-locale-name, a word, of the locale SUITE-LOCALE gives, whose characters "
                                                 "are those of the value of SUITE-LOCALE"),
    SUITE_LOCALE_MISSING: Placeholder(LITERAL, "a literal the LOCALE clause accepts though no locale of it is available when the "
                                               "program runs"),
    SUITE_LOCALE_INCOMPLETE: Placeholder(LITERAL, "a literal of a locale that is available when the program runs and has no complete "
                                                  "LC_TIME content, so an operation that needs its dates or times sets "
                                                  "EC-LOCALE-INVALID"),
    SUITE_ORDER_TABLE: Placeholder(LITERAL, "a literal of an ORDER TABLE clause that names an ordering table the compiler has, in "
                                            "which the letters o and U+00F8 are equal at level 1"),
    SUITE_ORDER_TABLE_MISSING: Placeholder(LITERAL, "a literal the ORDER TABLE clause accepts though no ordering table of it is available "
                                                    "when the program runs"),
    SUITE_OTHER_ORDER_TABLE: Placeholder(LITERAL, "a literal the ORDER TABLE clause accepts, of an ordering table that is available "
                                                  "when the program runs and, at its highest level, puts a^b before a-b, which the "
                                                  "default table of STANDARD-COMPARE at 2023 puts after it, and at level 1 puts the letter "
                                                  "o before U+00F8"),
    SUITE_RECORD_DELIMITER: Placeholder(SYSTEM_NAME, "a feature-name the RECORD DELIMITER clause accepts for a sequential file of "
                                                     "variable-length records, whose program may write and read the file; its "
                                                     "method of determining a record's length is not the one of a file control "
                                                     "entry without the clause, so an entry without it does not get the records "
                                                     "written under the name"),
    SUITE_ENTRY_CONVENTION: Placeholder(SYSTEM_NAME, "an entry-convention-name under which a COBOL program activates a program or a "
                                                     "function as it does without the ENTRY-CONVENTION clause"),
    SUITE_SEND_FEATURE: Placeholder(SYSTEM_NAME, "a feature-name whose mnemonic-name the ADVANCING phrase of SEND accepts"),
    SUITE_LONGER_LC_TIME: Placeholder(LITERAL, "a literal of a locale whose text of the date 2002-12-31 (LOCALE-DATE) and whose text "
                                               "of the time 13:45:07 (LOCALE-TIME) each have more characters than SUITE-LOCALE's"),
    SUITE_PARTIAL_LC_COLLATE: Placeholder(LITERAL, "a literal of a locale whose LC_COLLATE orders the letters A and B and does not "
                                                   "order at least one of the characters CHAR gives under the native "
                                                   "alphanumeric collating sequence and at least one of those CHAR-NATIONAL "
                                                   "gives under the native national one"),
    SUITE_LOCALE_NATIONAL: Placeholder(NATIONAL_LITERAL, "a national literal the LOCALE clause accepts, of the locale SUITE-LOCALE "
                                                         "gives"),
    SUITE_ORDER_TABLE_NATIONAL: Placeholder(NATIONAL_LITERAL, "a national literal the ORDER TABLE clause accepts, of the table "
                                                              "SUITE-ORDER-TABLE names"),
    SUITE_CODE_NAME: Placeholder(SYSTEM_NAME, "a code-name the ALPHABET clause accepts for an alphanumeric alphabet, whose collating "
                                              "sequence puts the letter A and the digit 0 in the other order than NATIVE does, and whose "
                                              "coded character set represents each of A, B, 1 to 4, + and - by another character code "
                                              "than the native set"),
    SUITE_LABEL_ITEM: Placeholder(SYSTEM_NAME, "an implementor-name the VALUE OF clause of a sequential file accepts with an "
                                               "alphanumeric literal"),
    SUITE_LABEL_ITEM_2: Placeholder(SYSTEM_NAME, "another implementor-name than SUITE-LABEL-ITEM's that the same clause accepts, with an "
                                                 "alphanumeric literal or a data-name"),
}

#: The placeholders whose promise is about the characters CHAR gives under the native sequence. A program that writes one may read
#: them by CHAR (`cobol_source.collating_issues`): what it expects of them is the promise, not the place of one of them.
PROMISES_OF_CHAR = frozenset({SUITE_PARTIAL_LC_COLLATE, SUITE_WIDER_LC_CTYPE})

#: The characters of a COBOL word (letters, digits, hyphen and, from 2002, underscore); a run of them is one word to the
#: substitution, which therefore never replaces part of a longer word such as SUITE-COMPUTER-2.
_WORD_CHARACTERS = frozenset("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_")
#: The width of the fixed-form program-text area, columns 8 through FIXED_TEXT_END.
_FIXED_AREA_WIDTH = FIXED_TEXT_END - SEQUENCE_AREA - 1


#: How a declared file that is no COBOL text is read: it has no comment, literal or reference format, so every whole word that is a
#: placeholder is one.
DATA = "data"

#: The placeholders that promise another locale than SUITE-LOCALE's.
OTHER_LOCALES = (SUITE_LOCALE_2, SUITE_OTHER_LC_TIME, SUITE_OTHER_LC_COLLATE, SUITE_OTHER_LC_CTYPE, SUITE_OTHER_LC_MONETARY,
                 SUITE_OTHER_LC_MONETARY_SIGN, SUITE_OTHER_LC_MONETARY_GROUP, SUITE_LONGER_LC_TIME)
#: The placeholders a test may ask to have as a default locale of its run (`default-locales`, §3.1): each names a locale that is there.
DEFAULT_LOCALES = (SUITE_LOCALE, *OTHER_LOCALES, SUITE_PARTIAL_LC_COLLATE, SUITE_WIDER_LC_CTYPE, SUITE_DISTINCT_LC_NUMERIC)


def problems(names: object) -> list[str]:
    """What is wrong with an adapter's `implementor-names`, nothing when it is well formed."""
    if not isinstance(names, dict) or not all(isinstance(v, str) for v in names.values()):
        return ["implementor-names maps each placeholder the compiler has a name for to that name"]
    out = [f"implementor-names: {k!r} is none of the suite's placeholders ({', '.join(PLACEHOLDERS)})"
           for k in sorted(set(names) - set(PLACEHOLDERS))]
    for k in sorted(set(names) & set(PLACEHOLDERS)):
        if not PLACEHOLDERS[k].form.match(names[k]):
            form = ("a COBOL word of letters, digits and inner hyphens, at most 30 long, holding a letter"
                    if PLACEHOLDERS[k].form is SYSTEM_NAME else
                    f"{'a national' if PLACEHOLDERS[k].form is NATIONAL_LITERAL else 'an alphanumeric'} literal with its quotation "
                    "marks, of 1 to 40 printing characters")
            out.append(f"implementor-names: {k} is {PLACEHOLDERS[k].promise} ({form}), not {names[k]!r}")
    first = names.get(SUITE_LOCALE)
    for k in OTHER_LOCALES:
        if first is not None and k in names and first[1:-1].casefold() == names[k][1:-1].casefold():
            out.append(f"implementor-names: {SUITE_LOCALE} and {k} name two different locales")
    if SUITE_SWITCH in names and names[SUITE_SWITCH].casefold() == names.get(SUITE_SWITCH_2, "").casefold():
        out.append(f"implementor-names: {SUITE_SWITCH} and {SUITE_SWITCH_2} name two different switches")
    if SUITE_LABEL_ITEM in names and names[SUITE_LABEL_ITEM].casefold() == names.get(SUITE_LABEL_ITEM_2, "").casefold():
        out.append(f"implementor-names: {SUITE_LABEL_ITEM} and {SUITE_LABEL_ITEM_2} are two different implementor-names")
    return out


def used(words: Iterable[str]) -> list[str]:
    """The placeholders among the words of a program (upper case), in the order of the table: an entry's `implementor-names`."""
    held = set(words)
    return [p for p in PLACEHOLDERS if p in held]


def missing(wanted: Iterable[str], names: Mapping[str, str]) -> list[str]:
    """The placeholders of `wanted` the adapter's `names` give no value."""
    return [p for p in wanted if p not in names]


class _Written(dict[str, str]):
    """An adapter that has every name and keeps every word, and notes the placeholders it was asked for."""

    def __contains__(self, key: object) -> bool:
        return key in PLACEHOLDERS

    def __missing__(self, key: str) -> str:
        self[key] = key
        return key


def written(text: str, source_format: str) -> list[str]:
    """The placeholders `substitute` would write a name over in `text`, in the order of the table."""
    seen = _Written()
    substitute(text, source_format, seen)
    return used(dict.keys(seen))


def _replace(code: str, quote: str | None, names: Mapping[str, str], data: bool = False) -> tuple[str, str | None]:
    """`code` with every whole word that is a placeholder, outside a literal and before a floating comment, replaced by its
    value, and the quote still open at its end (`quote`: the literal open when it begins). A word is matched without regard to
    case, in the basic letters alone, so no other character's case folding can make one; a value that is the placeholder keeps
    the word as the test writes it. In `data` a quotation symbol and `*>` are characters like any other."""
    out: list[str] = []
    i = 0
    while i < len(code):
        ch = code[i]
        if quote:
            out.append(ch)
            if ch == quote:
                if i + 1 < len(code) and code[i + 1] == quote:
                    out.append(code[i + 1])
                    i += 2
                    continue
                quote = None
            i += 1
            continue
        if not data and ch in "\"'":
            quote = ch
            out.append(ch)
            i += 1
            continue
        if not data and code.startswith("*>", i):
            out.append(code[i:])
            break
        if ch in _WORD_CHARACTERS:
            j = i
            while j < len(code) and code[j] in _WORD_CHARACTERS:
                j += 1
            word = code[i:j]
            key = word.upper()
            if key in PLACEHOLDERS:
                if key not in names:
                    raise ValueError(f"the adapter supplies no name for {key}")
                if names[key].upper() != key:
                    word = names[key]
            out.append(word)
            i = j
            continue
        out.append(ch)
        i += 1
    return "".join(out), quote


def staged(source: bytes, source_format: str, names: Mapping[str, str]) -> bytes:
    """The bytes a compiler is given for a test's program: `substitute` over the file read byte for byte (Latin-1), so no
    other byte of it changes. ValueError as `substitute`."""
    return substitute(source.decode("latin-1"), source_format, names).encode("latin-1")


def substitute(text: str, source_format: str, names: Mapping[str, str]) -> str:
    """`text` (a test's source, starting in `source_format`, or `DATA`) with every whole word of its program text that is a placeholder
    replaced by the value `names` gives it. Comment lines, floating comments and literals are left alone, and the reference
    format is read as `cobol_text.read_lines` reads it: the fixed form's sequence number area, indicator area and the columns
    past FIXED_TEXT_END are kept, a continued literal stays open across its continuation line, and a SOURCE FORMAT directive
    switches the form of the lines after it. A line whose program text does not change is kept byte for byte. ValueError: a
    placeholder without a value, and a fixed-form line whose program text a longer value would carry past FIXED_TEXT_END, margin
    R, since moving text across it changes the program."""
    if source_format == DATA:
        return _replace(text, None, names, data=True)[0]
    out: list[str] = []
    quote: str | None = None
    for number, raw in enumerate(text.split("\n"), start=1):
        body = raw.rstrip("\r")
        ending = raw[len(body):]
        directive = SOURCE_FORMAT.match((body[SEQUENCE_AREA + 1:FIXED_TEXT_END] if source_format == "fixed"
                                          else body).strip())
        if directive:
            source_format = directive.group(1).lower()
            quote = None
            out.append(raw)
            continue
        if source_format == "fixed":
            indicator = body[SEQUENCE_AREA] if len(body) > SEQUENCE_AREA else " "
            if indicator in "*/":
                out.append(raw)
                continue
            area, tail = body[SEQUENCE_AREA + 1:FIXED_TEXT_END], body[FIXED_TEXT_END:]
            lead = ""
            if indicator == "-":
                start = len(area) - len(area.lstrip())
                if quote and area[start:start + 1] == quote:
                    start += 1  # a continued literal resumes after its continuation quote, as read_lines reads it
                    lead, area = area[:start], area[start:]
            else:
                quote = None
            replaced, quote = _replace(area, quote, names)
            if replaced == area:
                out.append(raw)
                continue
            replaced = lead + replaced
            if len(replaced) > _FIXED_AREA_WIDTH:
                if replaced[_FIXED_AREA_WIDTH:].strip():
                    raise ValueError(f"line {number}: the name the adapter supplies carries program text past column "
                                     f"{FIXED_TEXT_END}, margin R")
                replaced = replaced[:_FIXED_AREA_WIDTH]
            elif tail:
                replaced = replaced.ljust(_FIXED_AREA_WIDTH)
            out.append(body[:SEQUENCE_AREA + 1] + replaced + tail + ending)
        else:
            if body.lstrip().startswith("*>"):
                out.append(raw)
                continue
            replaced, _ = _replace(body, None, names)
            quote = None
            out.append(raw if replaced == body else replaced + ending)
    return "\n".join(out)
