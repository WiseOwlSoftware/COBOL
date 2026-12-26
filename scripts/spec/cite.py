#!/usr/bin/env python3
"""Validate a spec citation against the transcription of the edition it names — the mechanical check for CLAUDE.md
rule 1. `--check` takes a WHOLE citation in the format `scripts/spec/citation.py` specifies
(`§<edition>:<locator>[ <rule>]`) and a quotation of the standard; `--find` searches the transcription `--edition` names (default 2023), printing for each hit the citation `--check` accepts for that hit's text, with the printed label path beside it.

WHY THIS EXISTS. Rule 1 requires the exact §/GR for any semantics question, and the failure mode is not
inventing a citation — it is INHERITING one. A fix-queue entry or design doc carries "§8.4.1.2 GR2", the text
it quotes really does say what it claims, and the clause NUMBER is never re-derived; it then propagates into
code comments, goldens and DEVLOG entries as though it had been checked. Two of the CA10 citations were wrong
this way (the real clauses are §2023:8.4.2.3.4 GR2 and §2023:13.18.38.4 GR7) and nothing would have caught them.

    python scripts/spec/cite.py --check "§2023:8.4.2.3.4 GR1" "EC-BOUND-SUBSCRIPT exception condition is set to exist"
    python scripts/spec/cite.py --check "§1985:XI.4.4.4 GR6b" "The file referenced by file-name-1 is sequenced"
    python scripts/spec/cite.py --find  "shall fall within the bounds from integer-1"

⛔ EVERY PART OF THE CITATION IS CHECKED, IN EVERY EDITION, OR THE CHECK FAILS NAMING THE PART ("If it cannot be
resolved, there is a problem/bug"). A 1985 citation's rule number is compared like any other (the nonexistent
`§1985:XI.4.4.4 GR99` fails whatever quotation from the paragraph it carries) and a one-character quotation is refused
because it would match almost any clause. `--check` answers OK only when ALL of these hold, and otherwise prints
`FAIL [<kind>]` naming the first part that failed (`FAILURE_KINDS`) and, where the checker can find it, the designator
the text really sits under:

  1. the edition's transcription is in the tree (`edition-not-held`);
  2. the locator names a region of it (`no-clause`; citation.validate);
  3. the quotation carries at least MIN_WORDS real words (`quote-too-short`): the comparison is on words after `norm`
     (punctuation, underline markup and spacing are typography), and a shorter quotation occurs in almost any clause;
     the one exception is a quotation that EQUALS the whole normalized text of the one unit its
     designator names (a rule or sub-item, an item, `p<n>`, a table row: `§2002:8.1.2 Table 2 row 2` "Basic digits |
     0, 1, ... 9 | digits"), its printed label optional, which cannot match by accident; a short quotation of part of
     a unit, or against a clause, a `Format n` or a captioned `Table n`, still fails;
  4. with a rule designator, the clause has a rule list of that kind (`no-rule-list`; when a subclause has it, the
     suggestion names the subclause: `§2023:14.9.39 SR17` is `§2023:14.9.39.3 SR17`), that list has a rule with the (citation-audit: example)
     ordinal (`no-ordinal`, with the count), and the rule has the sub-item the designator names (`no-sub-item`, with
     the sub-items it has); a `Format n` names a general format the clause or its general-format subclause prints
     (`no-format`), a `Table n` a table captioned in the clause or under it (`no-table`), an `item n` an item the
     clause prints that no numbered rule holds (`no-item`; `item-is-a-rule`, naming the rule that holds it);
  5. the quotation lies INSIDE the cited unit: the sub-item when one is named, else the rule, else the format or the
     table, else the clause (`text-not-in-rule`, naming the rule or sub-item it IS in; `text-not-in-clause`, naming the
     clause; `text-not-found`).

THE DESIGNATOR FORMS IT UNDERSTANDS (`DESIGNATOR`), and any other FAILS by name (`designator-not-understood`):
`SRn` `GRn` `ARn` `RVn` (a rule of the block's first numbered list); `GRLm.n` (rule n of the block's m-th list, a list
that restarts its numbering: citation.rule_designator); either followed by a glued SUB-ITEM PATH of single letters and
numbers, each optionally after a `.` (`GR6c`, `GR6d.2`, `GR3a1`, `GR6d.2.b`), read level by level against the printed
labels of the rule (`LABELS`: ISO `6)` `d)` `2.` `b.`; 1985 `(6)` `a.` `1)`); `Format n`; `Table n`; a unit of
unnumbered text `p<n>`, `Table <t> row <r>`; a list item `item n`, `item Lm.n`, its sub-item path glued as a rule's
(`ITEM`, `RuleBook.printed_items`).

⛔ WHERE A RULE STARTS AND ENDS IS THE RULE CATALOG'S READING, NOT A SECOND PARSER (`rule_book`). For an edition whose
inventory schema names a rule catalog (`inventory_schema.EDITIONS`, `catalog`: 2023 and 1985 today), each catalog row
(its locator, kind, list and ordinal, the extractor's decision: `extract_rule_catalog.py`, `rule_catalog_1985.py`) is
ANCHORED to the transcription line that opens it (its printed ordinal and the first words of its text, by the
extractor's own `ORDINAL`), and runs to the next row's anchor in the same clause: those lines and the row's own text
are the rule. A row that cannot be anchored is a drift of the catalog from the transcription and FAILS the citation
that names it (`unanchored`; the self-test anchors every row of every held catalog). The committed catalogs are the
extractor's current output (the RULE CATALOG audits fail on a stale one), so the boundaries are the extractor's.
An edition with NO catalog is checked in LABEL MODE (no held edition is; the self-test plants one): its rule
blocks are the clauses the catalog's own kind table types by their heading (`extract_rule_catalog.kind_of`), its
rules run from one column-0 rule label to the next (`LABELS`, the reader of sub-items in every edition), and every
verdict reached that way carries `LABEL_MODE_MARK`: it is never a silent fall back to checking the clause alone.
Sub-items are folded into their rule by every catalog (THE RULE IS THE UNIT), so a sub-item's extent is
read inside the rule's lines from the printed labels (`label_path`): in an ISO edition by indentation and label style;
in the 1985 transcription, which keeps no indentation, by label style alone, an unlabelled paragraph belonging to the
label above it.

⛔ A CHECK THAT CANNOT BE VALID FAILS, IT NEVER ANSWERS OK. A quotation made entirely of punctuation
normalizes to the EMPTY string, which is a substring of everything; one of fewer than MIN_WORDS real words is nearly
as weak. The first is refused before anything is compared; the second too, unless its designator names one unit, and
then it passes only as that unit's whole text.

THE CORRECTED TEXT AND THE PRINTED TEXT BOTH PASS (R66, specs/README.md "Corrections"). Where the transcription
corrects a defect of the printed standard, the corrected line is followed by a `> ⚠ **CORRECTED — see the
Addendum (Cn).**` note (`Errata` in 1985: verify_publishable.CORRECTIONS_SECTION) that quotes the PRINTED line verbatim,
so a quotation of either form is found inside the same rule: the note lies in the rule's lines, and `label_path` gives it
the corrected line's path.

A RECONSTRUCTION PASSES, MARKED. Where the scan lacks printed pages, the transcription holds an
editorial reconstruction between a `> ⚠ **RECONSTRUCTED — not printed in our copy (folios ...).**` note and its
`> ⚠ **END RECONSTRUCTED ...**` note (`RECONSTRUCTED`). A quotation found there (or in a rule the catalog marks
`provisional`) is reported with `RECONSTRUCTED_MARK`: the citation names the standard's locator, but the text it was
checked against is the transcription's, not the standard's.

`resolve` is the one checker; `check` is its CLI form, and the citation audits call `resolve` in-process
(`audit_code_citations.py` RESOLVE, `audit_doc_citations.py`). Run `--self-test` for every arm, in every edition.
"""
from __future__ import annotations

import argparse
import dataclasses
import functools
import json
import pathlib
import re
import sys
import tempfile
import types
from typing import NamedTuple
sys.path.append(str(pathlib.Path(__file__).resolve().parents[1]))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402

import spec_pdf  # noqa: E402  (scripts/spec: the one edition table)
import citation  # noqa: E402  (scripts/spec: the one citation format and its parser)
import inventory_schema  # noqa: E402  (each edition's rule catalog: the schema's `editions.of`, the one home)
from spec_headings import GENERAL_FORMAT_TITLE  # noqa: E402  (THE spelling of a general-format heading)

# The citation itself — its edition, its locator and the regions of each edition's transcription a locator names — is
# `citation.py`'s: `--check` takes a WHOLE citation and checks its text inside that edition's region.
# The transcription escapes a rule label's delimiter (`1\)`) so Markdown does not eat it as a list — see
# repairs/rule_numbering.py. Match both forms so this works on any revision.
TOP = re.compile(r"^(\d+)\\?\)\s")
#: A lettered item: indented under its rule, or at column 0 where the transcription flattened the list (§2023:14.9.23.4
#: rule 7's a) to d)); its depth is still (indentation, style level), so it nests under the rule either way.
SUB = re.compile(r"^(\s*)([a-z])\\?\)\s")
SUBSUB = re.compile(r"^(\s{2,})(\d+)\\?\.\s")
SUBSUBSUB = re.compile(r"^(\s*)([a-z])\\?\.\s")
#: The 1985 transcription's labels: a rule `(6)` at column 0 (a boxed rule opens with the box's side,
#: spec_pdf.BOX_SIDE), its lettered items `a.` and their numbered items `1)`, all at column 0.
_BOX = re.escape(spec_pdf.BOX_SIDE)
TOP_85 = re.compile(rf"^{_BOX}?\\?\((\d+)\\?\)\s")
SUB_85 = re.compile(rf"^{_BOX}?([a-z])\\?\.\s")
SUBSUB_85 = re.compile(rf"^{_BOX}?(\d+)\\?\)\s")
#: An editorial note on a correction (R66): the paragraph belongs to the line ABOVE it, so a quotation found in
#: the note reports that line's rule path.
CORRECTION_NOTE = re.compile(r"^>\s*⚠\s*\*\*CORRECTED")
#: ⛔ A RECONSTRUCTION IS NOT THE STANDARD'S TEXT (owner decision). Where the scan of a printed standard
#: lacks pages, the transcription fills the gap with EDITORIAL text between an opening note, which names the folios it
#: stands for, its sources and its confidence, and a closing note naming the same folios, until the printed pages are
#: obtained and their verbatim text replaces it. Every reader that takes text from there says so: the rule catalog marks
#: the rows `provisional`, `--check` marks a citation it verifies there, the figure sweep has no printed drawing to read.
RECONSTRUCTED = re.compile(r"^>\s*⚠\s*\*\*RECONSTRUCTED — not printed in our copy \(folios? (?P<folios>[^)]+)\)\.\*\*")
RECONSTRUCTED_END = re.compile(r"^>\s*⚠\s*\*\*END RECONSTRUCTED \(folios? (?P<folios>[^)]+)\)\.\*\*")
#: ⛔ PRINTED PAGES OUR SCAN LACKS, TRANSCRIBED FROM ANOTHER SCAN. Where our copy lacks printed
#: pages and another printing supplies them, their verbatim text stands where the gap is, after a note that names the
#: folios, the other scan and its pages; the text runs to the last folio it names. It is the standard's text, read like
#: any other: only the note is editorial. `verify_publishable.check_reconstructions` counts the folios it names as printed.
SOURCE = re.compile(r"^>\s*⚠\s*\*\*SOURCE — folios? (?P<folios>.+?), not in our copy\.\*\*")
#: An editorial note of any kind: never rule text, and a blockquote paragraph that ends at its blank line.
EDITORIAL_NOTE = re.compile(r"^>\s*⚠\s*\*\*(?:CORRECTED|RECONSTRUCTED — |END RECONSTRUCTED |SOURCE — )")
#: The mark `--check` and `--find` print on a quotation found inside a reconstruction.
RECONSTRUCTED_MARK = "[RECONSTRUCTED: editorial text, not the standard's; kb/Work PB4952]"


class Reconstruction(NamedTuple):
    """One reconstruction: the line of its opening note, the line of its closing note (None while unclosed), and the
    folios each note names (`folios XIII-30 and XIII-31`)."""
    start: int
    end: int | None
    folios: str
    closing: str | None


def folios_of(named: str) -> list[str]:
    """The folios a note names: `XIII-30 and XIII-31` is two, `XIII-54` one."""
    return re.findall(r"(?:[IVX]+|[A-F])-\d+", named)


def reconstructions(lines: list[str]) -> list[Reconstruction]:
    """Every reconstruction of `lines`, in order. A closing note with no opening one is a Reconstruction whose `start`
    is -1; `verify_publishable.check_reconstructions` refuses both that and an unclosed one."""
    out: list[Reconstruction] = []
    open_at: tuple[int, str] | None = None
    for i, line in enumerate(lines):
        if (m := RECONSTRUCTED.match(line)) is not None:
            if open_at is not None:
                out.append(Reconstruction(open_at[0], None, open_at[1], None))
            open_at = (i, m["folios"])
        elif (m := RECONSTRUCTED_END.match(line)) is not None:
            if open_at is None:
                out.append(Reconstruction(-1, i, "", m["folios"]))
            else:
                out.append(Reconstruction(open_at[0], i, open_at[1], m["folios"]))
            open_at = None
    if open_at is not None:
        out.append(Reconstruction(open_at[0], None, open_at[1], None))
    return out


def in_reconstruction(lines: list[str], at: int) -> bool:
    """Whether line `at` lies inside a reconstruction: the nearest note above it (or on it) is an opening one."""
    for k in range(at, -1, -1):
        if "RECONSTRUCTED" in lines[k]:   # (a substring test first: the walk back reads tens of thousands of lines)
            if RECONSTRUCTED.match(lines[k]):
                return True
            if RECONSTRUCTED_END.match(lines[k]):
                return k == at
    return False


def reconstructed(lines: list[str]) -> list[str | None]:
    """For each line of `lines`, the first folio of the reconstruction it lies inside (its notes included), or None
    outside every one: one pass, read by index. A rule that opens inside one is on that folio, not the PDF page's."""
    folio: list[str | None] = [None] * len(lines)
    for r in reconstructions(lines):
        if r.start >= 0:
            first = next(iter(folios_of(r.folios)), r.folios)
            for i in range(r.start, len(lines) if r.end is None else r.end + 1):
                folio[i] = first
    return folio


def sourced(lines: list[str]) -> list[str | None]:
    """For each line of `lines`, the first folio a SOURCE note names for the span it lies inside,
    or None outside every one: one pass, read by index. A span runs from its note to the line that is the last folio the
    note names (`XIII-55`), the folio line itself included: the printed pages our scan lacks, transcribed from another
    scan, so no page of OUR PDF carries their ink. A note whose last folio never follows is a ValueError, never a span
    running to the end of the file."""
    folio: list[str | None] = [None] * len(lines)
    i = 0
    while i < len(lines):
        m = SOURCE.match(lines[i])
        if m is None:
            i += 1
            continue
        named = folios_of(m["folios"])
        if not named:
            raise ValueError(f"line {i + 1}: a SOURCE note names no folio: {lines[i][:80]!r}")
        end = next((j for j in range(i + 1, len(lines)) if lines[j].strip() == named[-1]), None)
        if end is None:
            raise ValueError(f"line {i + 1}: the SOURCE note's last folio {named[-1]} never follows it")
        for k in range(i, end + 1):
            folio[k] = named[0]
        i = end + 1
    return folio


EMPTY_NEEDLE = "quotation carries no word characters (letters, digits, underscore); nothing to match"
#: The fewest REAL words (a word carrying a letter, after `norm`) a quotation must have to be checked at all:
#: "x" is found in §1985:XI.4.4.4 and "input procedure" is in dozens of clauses, so a shorter quotation proves
#: nothing about where it was taken from. One rule for every edition; `--find` (a search, not a check) is not bound by it.
MIN_WORDS = 4


def real_words(needle: str) -> list[str]:
    """The REAL words of a normalized quotation: two characters or more, at least one a letter (`x`, `9`, `5` are not)."""
    return [w for w in needle.split() if len(w) >= 2 and re.search(r"[^\W\d_]", w)]


# ⛔ A WHOLE SHORT UNIT IS NO ACCIDENT. MIN_WORDS stops a short quotation matching by accident somewhere
# in a clause. A unit that is itself shorter (a table row `| Basic digits | 0, 1, ... 9 | digits |`, §2002:8.1.2 Table 2
# row 2; a one-line rule or item) could then never be quoted at all. So a quotation of fewer than MIN_WORDS real words
# passes exactly when the designator names ONE unit (a rule or its sub-item, an item, a paragraph `p<n>`, a table row)
# and the quotation EQUALS that unit's whole normalized text, its own printed label optional; any other short quotation
# (part of a unit, or against a clause, a `Format n`, a captioned `Table n`) still fails `quote-too-short`.

def _names_one_unit(book: "RuleBook", cited: citation.Citation) -> bool:
    """Does the designator of `cited` name one unit whose whole text a short quotation can equal: a numbered rule
    (`GR2`, `GR6d.2`), an item (`item 3`), a unit of unnumbered text (`p3`, `Table 1 row 2`) or a data table's row cited
    `Table <t>`? A clause, a `Format n` and a captioned `Table n` name more than one."""
    d = cited.rule
    return d is not None and bool(ITEM.fullmatch(d) or UNIT_DESIGNATOR.fullmatch(d) or DESIGNATOR.fullmatch(d)
                                  or any(r.unit and r.designator == d for r in book.rules.get(cited.locator, ())))


def quoted(needle: str, texts: list[str], short: bool, label: str = "") -> bool:
    """Is the normalized quotation `needle` the cited unit's, whose normalized texts are `texts`? One of MIN_WORDS real
    words or more lies inside one of them; a shorter one (`short`) IS one of them whole, or one of them after the unit's
    own printed `label` (`3` of `(3)`, `a` of `a)`) that opens it."""
    if not short:
        return any(needle in t for t in texts)
    return any(needle == t or (label and t.startswith(label + " ") and needle == t[len(label) + 1:]) for t in texts)


def _too_short(text: str, needle: str, unit: str | None = None) -> Verdict:
    """The refusal of a quotation of fewer than MIN_WORDS real words: against `unit` (one unit), because it is not that
    unit's whole text; else because the designator names no single unit."""
    n = len(real_words(needle))
    why = (f"it is not the whole text of {unit}, and a shorter quotation is checked only as the whole text of the one "
           f"unit it cites" if unit else "a shorter one occurs in almost any clause, and is checked only as the whole "
           "text of the one unit (rule, item, p<n>, table row) its designator names")
    return Verdict("quote-too-short", f"{text!r} has {n} real word(s); a quotation is checked on at least {MIN_WORDS}: "
                                      f"{why}")


def _held_by(short: bool, unit: str) -> str:
    """The OK answer's words for where the quotation lies: inside `unit`, or (a short one) its whole text."""
    return f"the text is the whole of {unit}" if short else f"the text is in {unit}"

#: The mark on a verdict reached in an edition with no rule catalog (see the module docstring, LABEL MODE).
LABEL_MODE_MARK = "[LABEL MODE: no rule catalog for this edition; rule boundaries read from the printed labels]"

#: THE FAILURE KINDS of `resolve`, the vocabulary `--check`, the RESOLVE audit and its baseline share.
FAILURE_KINDS = {
    "edition-not-held": "the edition's transcription is not in the tree: nothing can be checked",
    "no-clause": "the locator names no region of the edition's transcription",
    "designator-not-understood": "the rule designator is in no form the checker reads (DESIGNATOR)",
    "designator-not-canonical": "a designator in no form the citation parser reads follows the citation, unread "
                                "(`GR1 b)`, `rule 2`, `item (1)`, `1)`; citation.loose_designator, kb/Work PB4976)",
    "no-rule-list": "the clause has no rule list of the cited kind",
    "no-ordinal": "the cited list has no rule with that ordinal",
    "no-sub-item": "the rule has no sub-item with that path",
    "no-format": "the clause prints no general format with that number",
    "no-table": "no table with that number is captioned in the clause or under it",
    "no-unit": "the clause has no unit of unnumbered text with that designator (p<n>, Table <t> row <r>)",
    "no-item": "the clause prints no numbered list item with that designator (item <n>, item L<m>.<n>)",
    "item-is-a-rule": "the cited item is a numbered rule of the catalog, cited by that rule's designator (GR2, SRL2.1)",
    "unanchored": "the catalog row the citation names was not found in the transcription (a drift of the catalog)",
    "quote-too-short": f"the quotation has fewer than {MIN_WORDS} real words and is not the whole text of the one unit "
                       "its designator names",
    "text-not-in-rule": "the quotation is in the clause, but not inside the cited rule, sub-item, format or table",
    "text-not-in-clause": "the quotation is in the standard, but in another clause",
    "text-not-found": "the quotation is nowhere in the edition's transcription",
}
#: The rule kinds a designator names, as a reader says them.
KIND_NAMES = {"SR": "syntax rule", "GR": "general rule", "AR": "argument rule", "RV": "returned-value rule"}
#: A numbered rule designator: its kind, the restarted list it names (`GRL2.1`) or its ordinal, and its glued sub-item
#: path (`GR6d.2`, `GRL2.4d.1`). The parser's own grammar (`citation.NUMBERED_DESIGNATOR`), never a copy.
DESIGNATOR = re.compile(citation.NUMBERED_DESIGNATOR)
FORMAT_DESIGNATOR = re.compile(r"Format (\d+)")
#: A table by its printed number, a body table's or an annex's (`Table 12`, `Table A.1`): `citation.TABLE_NUMBER`.
TABLE_DESIGNATOR = re.compile(rf"Table ({citation.TABLE_NUMBER})")
#: A unit of unnumbered text (citation.UNIT_RULE): a margin paragraph, a table's body row, a prose item.
UNIT_DESIGNATOR = re.compile(citation.UNIT_RULE)
#: The answer for a quotation in unnumbered text no row holds yet: it names the clause
#: and never the rule above the text.
PENDING_MARK = "(unnumbered prose, pending)"
#: A general format's own label inside its text (`Format 2:`, `<u>Format 2</u>:`).
FORMAT_LABEL = re.compile(r"(?:<u>)?\bFormat\s+(\d+)\b")


@functools.lru_cache(maxsize=1 << 17)  # > the transcription's ~47,500 lines
def norm(s: str) -> str:
    """Compare on words only — dashes, quotes and spacing are typography, not content.

    Memoized, because an in-process caller checks many quotations against ONE loaded standard: `find` normalizes
    every line of the spec per call, and `audit_doc_citations.py` spent 25 of its 33 s re-running
    these two regular expressions over the same ~47,500 lines for 59 `find` calls.

    THE UNDERLINE IS NOT CONTENT EITHER (kb/Work PB5256): the underline of a key word (`<u>FUNCTION</u> <u>ABS</u>`) left
    its tag's letter behind as a word ("u function u u abs u"), so no quotation of two underlined words, in a general
    format or a rule, could ever be found. Only the underline tag goes: the standard's own angle-bracketed words, the
    domain of a definition in clause 3 (`<for classes>`, §2023:3.103), are content."""
    return re.sub(r"\s+", " ", re.sub(r"[^\w\s]", " ", _UNDERLINE.sub(" ", s))).strip().lower()


@functools.lru_cache(maxsize=1 << 17)
def quotable(s: str) -> str:
    """`norm`, with the relational operators of two characters kept as words: what a quotation is compared on.
    "<> is an abbreviation for NOT EQUAL" (§2023:8.7.5.2 SR11) without its `<>` is also the end of SR8, "NOT = is an
    abbreviation for NOT EQUAL". The digests of the catalog and the inventory are taken of `norm`."""
    return re.sub(r"\s+", " ", _TYPOGRAPHY.sub(lambda m: f" {_RELATION.get(m[1], m[1] or '')} ",
                                              _UNDERLINE.sub(" ", s))).strip().lower()


#: What `quotable` drops, and in group 1 what it keeps of it: the relational operators of two characters,
#: which an edition may print as one sign (`1 <= j` of §2023:15.78.4 RV1 is `1 ≤ j` in §2014:15.73.3 RV1).
_TYPOGRAPHY = re.compile(r"(<>|<=|>=|[≠≤≥])|[^\w\s]")
_RELATION = {"≠": "<>", "≤": "<=", "≥": ">="}

#: The transcription's underline markup (`<u>`, `</u>`): typography, never words.
_UNDERLINE = re.compile(r"</?u>")
#: The dashes the transcriptions print for one minus sign (§2002:8.7.1's en dash where §2023's is `-`).
_DASHES = str.maketrans({"\u2013": "-", "\u2014": "-", "\u2212": "-", "\u2010": "-"})


def symbol_form(s: str) -> str:
    """THE SYMBOLS OF A TEXT: what `norm` drops, cell by cell. `norm` keeps words only, so a table row of
    symbols (§2002:13.16.38.5 Table 12 row 4, `| + |  |  |  |  |  |`) normalizes to nothing and no quotation of it could
    be checked. Its symbol form keeps each cell's punctuation and symbols (a dash folded to `-`; the escaping backslash,
    the underline markup and spacing dropped), the cells that hold any joined by one space: "+" for that row."""
    cells = ("".join(c for c in _UNDERLINE.sub(" ", cell).replace("\\", "").translate(_DASHES)
                     if not c.isalnum() and c != "_" and not c.isspace()) for cell in s.split("|"))
    return " ".join(c for c in cells if c)


def _indent(line: str) -> int:
    return len(line) - len(line.lstrip(" "))


# ── THE PRINTED LABELS OF A RULE AND ITS SUB-ITEMS ───────────────────────────────────────────────────────────────────

@dataclasses.dataclass(frozen=True)
class LabelStyles:
    """An edition's printed rule labels, outermost first: each a pattern whose LAST group is the label's token, and its
    printed form. `indented`: the transcription keeps each level's indentation (ISO), so an unlabelled paragraph at a
    label's own indentation is its parent's; where it does not (1985), an unlabelled paragraph is the label's above."""
    levels: tuple[tuple[re.Pattern[str], str], ...]
    indented: bool


#: The ISO editions': a rule `6)`, its lettered items `d)`, their `2.` items, and their `b.` items.
ISO_LABELS = LabelStyles(((TOP, "{})"), (SUB, "{})"), (SUBSUB, "{}."), (SUBSUBSUB, "{}.")), True)
#: ANSI X3.23-1985's and its amendments': a rule `(6)`, its items `a.`, their items `1)`.
ANSI_LABELS = LabelStyles(((TOP_85, "({})"), (SUB_85, "{}."), (SUBSUB_85, "{})")), False)
#: By the edition's locator shape (citation.EDITIONS): no code names a year.
LABELS = {"clause": ISO_LABELS, "section": ANSI_LABELS, "own": ANSI_LABELS}


def labels_of(edition: int) -> LabelStyles:
    return LABELS[citation.EDITIONS[edition].locator]


def _label(line: str, styles: LabelStyles = ISO_LABELS):
    """(indent, level, token, printed label) for a rule-label line, else None."""
    for level, (pattern, form) in enumerate(styles.levels, start=1):
        if m := pattern.match(line):
            token = m.groups()[-1]
            return _indent(line), level, token, form.format(token)
    return None


def label_path(lines, at, start, styles: LabelStyles = ISO_LABELS) -> list[tuple[int, str, str]]:
    """The PRINTED label path of the line at `at` — e.g. [(1, '6', '6)'), (2, 'd', 'd)'), (3, '2', '2.')] — by walking
    back to each level, no further than `start`.

    Two lines are not what their position suggests, and each would report a sub-item it is not in if read by position:
      · an editorial note on a correction belongs to the line above it, so it takes that line's path;
      · in an indented transcription, an UNLETTERED paragraph at the sub-items' own indentation (or shallower) is a
        trailing paragraph of the PARENT rule — §2023:14.7.7 SR2's "The composite of operands is a hypothetical data
        item…" follows its sub-items a) and b) at their indent and is neither — so it reports the bare rule.
    A paragraph INSIDE a sub-item sits deeper than its label, which is how the two are told apart.

    ⛔ A LABEL ABOVE IS AN ANCESTOR ONLY IF ITS LEVEL IS SHALLOWER THAN EVERYTHING ACCEPTED SO FAR. A nested `N.` list is transcribed at the SAME indentation
    as the lettered items around it (§2023:7.2.3.4 GR9c's 1.–6. sit at the indent of a)–f)), so the nearest `N.` above `d)` belongs to the EARLIER letter `c)`, and
    taking it reported the impossible `9) 6. d)`. A label's depth is its STYLE LEVEL (`styles.levels` order: ISO `N)`
    `x)` `N.` `x.`, 1985 `(N)` `x.` `N)`), never its indentation: the transcription flattens some
    nested lists onto column 0 (§2023:14.9.39.4 GR2's `a.` items under `1.`, §2023:14.9.23.4 GR7's `a)` to `d)`),
    and an indentation-first depth read a flattened `a.` as shallower than the `1.` it belongs to. Walking back, a
    label whose level is not strictly below the last one accepted is a sibling or a sibling's descendant, never an
    ancestor, and is skipped. Indentation decides only who owns an UNLABELLED line (above); a flattened label (column 0,
    below the rule) owns the column-0 lines after it, there being no indentation to say otherwise."""
    if lines[at].startswith(">"):
        top = at
        while top > start and lines[top - 1].startswith(">"):
            top -= 1
        if CORRECTION_NOTE.match(lines[top]):
            at = top
    while at > start and CORRECTION_NOTE.match(lines[at]):
        at -= 1
        while at > start and not lines[at].strip():
            at -= 1
    own = lines[at]
    is_label = _label(own, styles) is not None
    own_indent = _indent(own)
    path = []
    bound = len(styles.levels) + 1   # an unlabelled line is deeper than every label style
    owned = False
    for k in range(at, start - 1, -1):
        hit = _label(lines[k], styles)
        if hit is None:
            continue
        indent, level, token, printed = hit
        if level >= bound:
            continue  # a sibling, or inside one: not on this line's path
        if level == 1:  # the rule itself ends the walk
            path.append((level, token, printed))
            break
        if is_label or owned or own_indent > indent or not styles.indented or indent == 0:
            path.append((level, token, printed))
            owned = True   # inside this label, so inside each of its ancestors
        bound = level
    return list(reversed(path))


def rule_path(lines, at, start, styles: LabelStyles = ISO_LABELS) -> str:
    """The printed rule path of the line at `at`, as the standard prints it: `6) d) 2.`, `(6) b.`."""
    return " ".join(printed for _level, _token, printed in label_path(lines, at, start, styles))


def render_path(tokens: tuple[str, ...]) -> str:
    """A sub-item path in the designator's glued form: ('d', '2') -> 'd.2', ('c',) -> 'c', and a path that opens with a
    number takes a `.` so it is not read as the ordinal's digits: ('1',) -> '.1' (`GR6.1`, never `GR61`)."""
    return ("." if tokens and tokens[0].isdigit() else "") + ".".join(tokens)


# ── THE RULES OF EACH EDITION: THE CATALOG'S BOUNDARIES, ANCHORED IN THE TRANSCRIPTION ───────────────────────────────

@dataclasses.dataclass(frozen=True)
class Rule:
    """One rule: its locator, kind, list and ordinal, the transcription lines it spans, its text, and whether any of its
    text is a reconstruction (`provisional`). `lines` is empty for a catalog row that could not be anchored."""
    edition: int
    locator: str
    kind: str
    ordinal: int
    sublist: int
    lines: tuple[int, ...]
    text: str
    provisional: bool
    #: The unit label of a row of unnumbered text (`p3`, `T12.2`, `25`: its id's last part), "" for a
    #: numbered rule.
    unit: str = ""

    @property
    def designator(self) -> str:
        """The rule's citation designator: a numbered rule's (`GR2`, `GRL2.1`), which is also an item ROW's (its id is a
        numbered rule's: `§1985:IV.4.2.2.1.1 GR1`, `cited_by_number`), a paragraph's or table row's unit designator
        (`p3`, `Table 1 row 2`), and for an item no row holds (a `printed_items` entry, kind "") `item <n>`."""
        if self.unit and (self.kind == "" or not ITEM_LABEL.fullmatch(self.unit)):
            return unit_designator(self.unit)
        return citation.rule_designator(self.kind, self.ordinal, self.sublist)


#: The label of a numbered list item: `25`, or `L2.3` for an item of a clause's second list.
ITEM_LABEL = re.compile(r"\d+|L(\d+)\.(\d+)")
#: The item designator (citation.ITEM_DESIGNATOR): `item 25`, `item L2.3c`.
ITEM = re.compile(citation.ITEM_DESIGNATOR)


def item_key(label: str) -> tuple[int, int]:
    """(list, ordinal) of an item label: `25` -> (1, 25), `L2.3` -> (2, 3)."""
    m = ITEM_LABEL.fullmatch(label)
    return (int(m[1]), int(m[2])) if m[1] else (1, int(label))


def item_label(sublist: int, n: int) -> str:
    """The label of item `n` of a clause's `sublist`-th list: `item_key`'s inverse."""
    return str(n) if sublist == 1 else f"L{sublist}.{n}"


def unit_designator(label: str) -> str:
    """The citation designator of a unit of unnumbered text from its label (decision PB5448 point 5): `p3` is `p3`, a
    table row `T12.2` is `Table 12 row 2`, a whole table `T1` is `Table 1`, a numbered prose item `25` is `item 25` and
    an item of a clause's second list `L2.3` is `item L2.3` (the item form names an item no row holds:
    a row is cited by its numbered designator, `Rule.designator`)."""
    if m := re.fullmatch(rf"T({citation.TABLE_NUMBER})\.(\d+)", label):
        return f"Table {m[1]} row {m[2]}"
    if m := re.fullmatch(rf"T({citation.TABLE_NUMBER})", label):
        return f"Table {m[1]}"
    return f"item {label}" if re.fullmatch(r"\d+|L\d+\.\d+", label) else label


def unit_label(designator: str) -> str:
    """The label of the unit a designator names (`unit_designator`'s inverse)."""
    if m := re.fullmatch(rf"Table ({citation.TABLE_NUMBER}) row (\d+)", designator):
        return f"T{m[1]}.{m[2]}"
    return designator.removeprefix("item ")


@dataclasses.dataclass
class RuleBook:
    """An edition's rules and general formats by locator, and where their boundaries come from: `catalog` (the rule
    catalog's path) or None (LABEL MODE)."""
    edition: int
    catalog: pathlib.Path | None
    lines: list[str]
    regions: list[tuple[str, str, int, int]]
    rules: dict[str, list[Rule]]
    formats: dict[str, str]    # general-format locator -> its text in the transcription
    unanchored: list[str]
    #: Each clause's units of unnumbered text, by label, and the 0-based lines each holds: a unit row's
    #: extent, and the extent a quotation of a unit with no row is held to.
    units: dict[str, dict[str, tuple[int, ...]]] = dataclasses.field(default_factory=dict)
    _items: dict = dataclasses.field(default_factory=dict)
    _by_locator: dict = dataclasses.field(default_factory=dict)
    _printed: dict = dataclasses.field(default_factory=dict)

    def regions_of(self, locator: str) -> list[tuple[str, str, int, int]]:
        """Every region `locator` names (a 1985 section the transcription heads twice owns two), indexed once."""
        if not self._by_locator:
            for r in self.regions:
                self._by_locator.setdefault(r[0], []).append(r)
        return self._by_locator.get(locator, [])

    @property
    def styles(self) -> LabelStyles:
        return labels_of(self.edition)

    def rule_at(self, locator: str, line: int) -> Rule | None:
        return next((r for r in self.rules.get(locator, ()) if line in r.lines), None)

    def items(self, rule: Rule) -> list[tuple[int, tuple[str, ...], bool]]:
        """(line, sub-item path, is the line that sub-item's label) of every text line of `rule`."""
        if rule not in self._items:
            out = []
            if rule.lines:
                for i in rule.lines:
                    if not self.lines[i].strip() or _furniture(self.lines, i, self.edition):
                        continue
                    path = label_path(self.lines, i, rule.lines[0], self.styles)
                    tokens = tuple(t for level, t, _p in path if level > 1)
                    hit = _label(self.lines[i], self.styles)
                    out.append((i, tokens, hit is not None and hit[1] > 1 and bool(tokens) and tokens[-1] == hit[2]))
            self._items[rule] = out
        return self._items[rule]

    def item_paths(self, rule: Rule) -> list[tuple[str, ...]]:
        """Every sub-item path `rule` prints, in order. A paragraph or a table row is cited whole (`citation.UNIT_RULE`
        carries no path), so a list lettered inside one (`§2014:7.2 p7`) gives none."""
        if rule.unit and not ITEM_LABEL.fullmatch(rule.unit):
            return []
        return list(dict.fromkeys(t for _i, t, is_label in self.items(rule) if is_label))

    def text_of(self, rule: Rule, path: tuple[str, ...] = ()) -> list[str]:
        """The normalized texts a quotation of `rule` (or of its sub-item `path`) is looked for in: the catalog's text
        of the rule and its own lines (which carry a correction's printed form), or the sub-item's lines."""
        if path:
            return [quotable(" ".join(self.lines[i] for i, t, _l in self.items(rule) if t[:len(path)] == path))]
        own = quotable(" ".join(self.lines[i] for i in rule.lines if not _furniture(self.lines, i, self.edition)))
        return [quotable(rule.text), own]

    def where(self, locator: str, needle: str) -> str | None:
        """The designator (with the deepest sub-item path) of the rule of `locator` whose text holds `needle`."""
        for rule in self.rules.get(locator, ()):
            if any(needle in t for t in self.text_of(rule)):
                for path in sorted(self.item_paths(rule), key=len, reverse=True):
                    if needle in self.text_of(rule, path)[0]:
                        return rule.designator + render_path(path)
                return rule.designator
        return None

    def unit_holding(self, locator: str, needle: str) -> str | None:
        """The designator of the unit of `locator` with no row whose own lines hold `needle`, or None.
        Only a designator a citation can carry is named (`p3`, `Table 2`, `Table 2 row 1`, `item 3`, `item L2.1`); in a
        clause whose lists the segmentation numbers no item of, the printed item that holds it (`printed_items`:
        `item 48` of §1985:C.2)."""
        rowed = {r.unit for r in self.rules.get(locator, ()) if r.unit}
        held = next((d for label, extent in self.units.get(locator, {}).items()
                     if label not in rowed and (UNIT_DESIGNATOR.fullmatch(d := unit_designator(label))
                                                or TABLE_DESIGNATOR.fullmatch(d) or ITEM.fullmatch(d))
                     and needle in quotable(" ".join(self.lines[i] for i in extent))), None)
        if held is not None:
            return held
        # A clause whose list the segmentation numbers no item of (an appendix's list, a printed page): the item.
        return next((item.designator + render_path(path) for item in self.printed_items(locator)
                     if not item.kind and any(needle in t for t in self.text_of(item))
                     for path in [next((p for p in sorted(self.item_paths(item), key=len, reverse=True)
                                        if needle in self.text_of(item, p)[0]), ())]), None)

    def printed_items(self, locator: str) -> list[Rule]:
        """EVERY NUMBERED ITEM `locator` PRINTS, the one reading an item designator resolves against,
        each with its list and ordinal: the clause's rows cited by number (a rule block's rules, an item row,
        a numbered rule of an admitted prose paragraph), then its numbered-item units with no row (their extent the
        segmentation's), each list numbered as the segmentation numbers it (decision PB5448's `L<m>.<n>`). A clause with
        neither (no list there is a row or an item unit: an appendix's list, a printed page, 2023's Annex A.1, whose list
        the segmentation holds as no unit) is read from its printed labels:
        each item runs from its top-level label (`labels_of`: 1985 `(n)`, ISO `n)`) to the next, a label that does not
        continue the run opening the next list, as LABEL MODE reads a rule block. An entry no row holds has kind ""."""
        if locator not in self._printed:
            rows = [r for r in self.rules.get(locator, ()) if cited_by_number(r)]
            rowed = {(r.sublist, r.ordinal) for r in rows}
            units = [Rule(self.edition, locator, "", n, m, extent, " ".join(self.lines[i] for i in extent), False, label)
                     for label, extent in self.units.get(locator, {}).items()
                     if ITEM_LABEL.fullmatch(label) and (m_n := item_key(label)) not in rowed
                     for m, n in [m_n]]
            self._printed[locator] = rows + units if rows or units else self._label_items(locator)
        return self._printed[locator]

    def _label_items(self, locator: str) -> list[Rule]:
        top = self.styles.levels[0][0]
        out: list[Rule] = []
        for _loc, _t, s, e in self.regions_of(locator):
            labels = [(i, int(m.groups()[-1])) for i in range(s + 1, e)
                      if (m := top.match(self.lines[i])) and not _furniture(self.lines, i, self.edition)]
            sublist, last = (out[-1].sublist if out else 1), (out[-1].ordinal if out else 0)
            for k, (i, n) in enumerate(labels):
                if n != last + 1 and (k or out):
                    sublist += 1
                last = n
                ids = tuple(range(i, labels[k + 1][0] if k + 1 < len(labels) else e))
                text = " ".join(self.lines[j] for j in ids if not _furniture(self.lines, j, self.edition))
                out.append(Rule(self.edition, locator, "", n, sublist, ids, text,
                                any(in_reconstruction(self.lines, j) for j in ids[:1]), item_label(sublist, n)))
        return out

    def item_of(self, locator: str, sublist: int, n: int) -> Rule | None:
        """Item `n` of `locator`'s `sublist`-th list (`printed_items`), or None."""
        return next((r for r in self.printed_items(locator) if (r.sublist, r.ordinal) == (sublist, n)), None)


def _text_units():
    """The segmentation module, imported on first use: it imports this module's `norm`."""
    import text_units  # noqa: PLC0415
    return text_units


def _extractors():
    """The rule catalog's two extractors, imported on first use: each imports this module's note shapes."""
    import extract_rule_catalog  # noqa: PLC0415
    import rule_catalog_1985  # noqa: PLC0415
    return extract_rule_catalog, rule_catalog_1985


@functools.lru_cache(maxsize=None)
def _iso_furniture(edition: int) -> tuple[re.Pattern[str], re.Pattern[str]]:
    """The ISO extractor's page furniture and running header for `edition`'s year (kb/Work PB5256 made them a function of
    the year). The 1985 transcription's own header is `rule_catalog_1985`'s; it takes the arms with no year (separators,
    anchors, the licence footer) from 2023's, whose year-bearing arms match no 1985 line."""
    erc, _rc85 = _extractors()
    year = edition if citation.EDITIONS[edition].locator == "clause" else 2023
    return erc.furniture(year), erc.running_header(year)


_FURNITURE_85: dict[int, tuple[list[str], list[str | None]]] = {}


def _furniture_85(lines: list[str]) -> list[str | None]:
    """The 1985 transcription's furniture, read once per transcription by THE ONE reader of it,
    `rule_catalog_1985.furniture`: per line, the kind of furniture it is, else None. The entry
    keeps `lines` alive, so its id is never reused."""
    held = _FURNITURE_85.get(id(lines))
    if held is None:
        _erc, rc85 = _extractors()
        held = _FURNITURE_85[id(lines)] = (lines, rc85.furniture(lines))
    return held[1]


def _furniture(lines: list[str], i: int, edition: int) -> bool:
    """Page-break furniture inside a rule (a page marker, an anchor, a folio, a running header or footer): never text.
    The extractor's shapes (`furniture(year)`, `running_header(year)`, `PAGE`; the arms with no year serve 1985
    too) and, for 1985, `rule_catalog_1985.furniture`'s, the reader the catalog's own walks use, so a quotation reads
    the lines the catalog does, across a folio or a reconstruction's boundary as across any page break."""
    erc, _rc85 = _extractors()
    furniture, running_header = _iso_furniture(edition)
    line = lines[i]
    if furniture.match(line) or running_header.match(line) or erc.PAGE.match(line):
        return True
    return citation.EDITIONS[edition].locator != "clause" and _furniture_85(lines)[i] is not None


def catalog_path(edition: int, repo: pathlib.Path = spec_pdf.REPO) -> pathlib.Path | None:
    """The rule catalog of `edition` (an amendment's is its base standard's), as the inventory schema names it, or None
    while the schema names none (LABEL MODE). A catalog the schema names and the tree lacks is a broken tree: exit."""
    source = citation.SOURCE_EDITION.get(edition, edition)
    named = next((e.catalog for e in inventory_schema.EDITIONS if e.year == source and e.catalog), None)
    if named is None:
        return None
    path = repo / named
    if not path.is_file():
        sys.exit(f"FATAL: the {source} rule catalog {named} the inventory schema names is not in this tree")
    return path


@functools.lru_cache(maxsize=None)
def rule_book(edition: int, repo: pathlib.Path = spec_pdf.REPO, catalog: pathlib.Path | bool | None = None) -> RuleBook:
    """THE rules of `edition` (module docstring): the catalog's rows anchored in the transcription, or, with no catalog,
    LABEL MODE. `catalog` overrides the schema's: a path (a planted catalog in the self-test), or False for LABEL MODE."""
    lines, regions = load(edition, repo)
    if catalog is None:
        catalog = catalog_path(edition, repo)
    if not catalog:
        return _label_book(edition, lines, regions)
    erc, rc85 = _extractors()
    ordinal = erc.ORDINAL if citation.EDITIONS[edition].locator == "clause" else rc85.ORDINAL
    source = citation.SOURCE_EDITION.get(edition, edition)
    rows = [r for r in json.loads(catalog.read_text(encoding="utf-8"))["rules"]
            if (citation.parse(r["citation"]).edition if "citation" in r else source) == edition]
    spans: dict[str, list[int]] = {}
    for loc, _t, s, e in regions:
        spans.setdefault(loc, []).extend(range(s, e))
    rules: dict[str, list[Rule]] = {}
    formats: dict[str, str] = {}
    unanchored: list[str] = []
    by_loc: dict[str, list[dict]] = {}
    for r in rows:
        loc = r.get("locator") or r["section"]
        if r["kind"] == "FMT":
            # The catalog decides which clause prints a general format; its text is read whole from the transcription
            # (the row's `text` is cut at 4,000 characters, and its `formats` count misses a bold `**Format n**` label).
            formats[loc] = "\n".join(lines[i] for i in spans.get(loc, []))
        elif r["kind"] in KIND_NAMES:
            by_loc.setdefault(loc, []).append(r)
    # THE EXTENT OF A ROW. A row minted from a unit of unnumbered text holds its unit's lines and no
    # other; a numbered rule holds the lines from its number to the next row's, less every line a unit of the clause
    # holds. Read from the units the catalog's own mint segments (extract_rule_catalog.units_by_locator): an extent that
    # ran on to the next row's anchor swallowed every later unit with no row (a lead-in disposed `not-a-rule`, a
    # `restates`, a pending unit), so a quotation of one answered "it lies in" the row printed before it.
    unit_lines = {loc: {u.label: tuple(i - 1 for i in u.lines) for u in us}
                  for loc, us in erc.units_by_locator(edition, lines, repo).items()}
    for loc, rs in by_loc.items():
        ids = spans.get(loc, [])
        own = unit_lines.get(loc, {})
        held = {i for extent in own.values() for i in extent}
        anchors: list[tuple[int, dict]] = []
        placed: dict[str, Rule] = {}
        pos = 0
        for r in rs:
            unit = _unit_of(r)
            if unit:
                # A unit row is placed by its unit, never by a text search in catalog order: since an edition's mint a
                # rule block holds its margin paragraphs' rows AFTER its numbered rules in the catalog (the
                # 2002 mint), so a search from the last numbered rule's line cannot find a paragraph printed
                # before it. A unit the segmentation does not yield is the catalog's drift (the drift test).
                if unit not in own:
                    unanchored.append(r["id"])
                placed[r["id"]] = Rule(edition, loc, r["kind"], r["ordinal"], r["sublist"], own.get(unit, ()),
                                       r["text"], r.get("provisional", "none") != "none", unit)
                continue
            at = _anchor(lines, ids, pos, r, ordinal)
            if at is None:
                unanchored.append(r["id"])
                placed[r["id"]] = Rule(edition, loc, r["kind"], r["ordinal"], r["sublist"], (), r["text"],
                                       r.get("provisional", "none") != "none", "")
                continue
            anchors.append((at, r))
            pos = at + 1
        for k, (at, r) in enumerate(anchors):
            end = anchors[k + 1][0] if k + 1 < len(anchors) else len(ids)
            extent = tuple(i for i in ids[at:end] if i not in held)
            placed[r["id"]] = Rule(edition, loc, r["kind"], r["ordinal"], r["sublist"], extent, r["text"],
                                   r.get("provisional", "none") != "none", "")
        rules[loc] = [placed[r["id"]] for r in rs]   # the catalog's order
    return RuleBook(edition, catalog, lines, regions, rules, formats, unanchored, units=unit_lines)


def _unit_of(row: dict) -> str:
    """The unit label of a catalog row of unnumbered text (its id's last part: `GR-9.1.16-p3` is `p3`), "" for a rule."""
    return row["id"].rsplit("-", 1)[1] if row.get("shape") else ""


@functools.lru_cache(maxsize=None)
def pending_units(edition: int, repo: pathlib.Path = spec_pdf.REPO) -> dict[str, dict[str, str]]:
    """The units of unnumbered text of `edition` and their dispositions, by locator then unit label: the
    content-keyed manifest's `paragraph-blocks`, keyed by bare clause (ISO) or by citation (1985, `§1989:` for
    Amendment 1's Section A). Empty for an edition with no manifest."""
    erc, _rc85 = _extractors()
    source = citation.SOURCE_EDITION.get(edition, edition)
    manifest = erc.UNHARVESTED_OF.get(source)
    if manifest is None:
        return {}
    path = repo / manifest.relative_to(spec_pdf.REPO)
    if not path.is_file():
        return {}
    blocks = json.loads(path.read_text(encoding="utf-8")).get(erc.PARAGRAPH_BLOCKS, {})
    out: dict[str, dict[str, str]] = {}
    for clause, units in erc.text_units.entries_of(blocks).items():
        if clause.startswith("§"):
            cited = citation.parse(clause)
            if cited.edition != edition:
                continue
            clause = cited.locator
        out[clause] = {u["unit"]: u["disposition"] for u in units}
    return out


def _anchor(lines: list[str], ids: list[int], pos: int, row: dict, ordinal: re.Pattern[str]) -> int | None:
    """The position in `ids` (a clause's lines) of the line that opens catalog row `row`, from `pos` on: the line the
    extractor's `ordinal` reads as that rule's number with the row's first words; else, for a row of a prose clause's
    paragraphs (no printed number), the unlabelled line its text opens with."""
    head = quotable(row["text"]).split()[:6]
    for j in range(pos, len(ids)):
        m = ordinal.match(lines[ids[j]])
        if m and int(m["n"]) == row["ordinal"]:
            # A row's text opens after its number (a numbered rule) or with it (a unit row of a `(n)` list item, minted
            # from its unit's whole text): either reading of the line anchors it.
            for words, least in ((quotable(m["text"]).split(), 0), (quotable(lines[ids[j]]).split(), min(3, len(head)))):
                k = min(len(words), len(head))
                if k >= least and words[:k] == head[:k]:
                    return j
    for j in range(pos, len(ids)):
        line = lines[ids[j]]
        words = quotable(line).split()
        k = min(len(words), len(head))
        if k >= min(3, len(head)) and words[:k] == head[:k] and not ordinal.match(line):
            return j
    return None


def _label_book(edition: int, lines: list[str], regions) -> RuleBook:
    """LABEL MODE (module docstring): a clause the catalog's kind table types by its heading is a rule block, its rules
    run from one column-0 rule label to the next, a label that does not continue the run opens the next list, and a
    clause headed as a general format is one."""
    erc, _rc85 = _extractors()
    top = labels_of(edition).levels[0][0]
    rules: dict[str, list[Rule]] = {}
    formats: dict[str, str] = {}
    for loc, title, s, e in regions:
        if GENERAL_FORMAT_TITLE.fullmatch(title.strip()):
            formats[loc] = "\n".join(lines[s + 1:e])
        kind = erc.kind_of(title)
        if kind is None:
            continue
        labels = [(i, int(m.groups()[-1])) for i in range(s + 1, e) if (m := top.match(lines[i]))]
        sublist, last = 1, 0
        for k, (i, n) in enumerate(labels):
            if n != last + 1 and k:
                sublist += 1
            last = n
            end = labels[k + 1][0] if k + 1 < len(labels) else e
            ids = tuple(range(i, end))
            text = " ".join(lines[j] for j in ids if not _furniture(lines, j, edition))
            rules.setdefault(loc, []).append(Rule(edition, loc, kind, n, sublist, ids, text,
                                                  any(in_reconstruction(lines, j) for j in ids[:1])))
    return RuleBook(edition, None, lines, list(regions), rules, formats, [])


# ── THE ONE CHECKER ──────────────────────────────────────────────────────────────────────────────────────────────────

@dataclasses.dataclass(frozen=True)
class Verdict:
    """`kind` is "ok" or a FAILURE_KINDS key; `suggestion` the citation the text (or the rule) really is, when found."""
    kind: str
    message: str
    suggestion: str | None = None
    excerpt: str = ""

    @property
    def ok(self) -> bool:
        return self.kind == "ok"


@functools.lru_cache(maxsize=None)
def _held(edition: int, repo: pathlib.Path) -> pathlib.Path | None:
    """`citation.transcription`, asked of the disk once per edition: the audits resolve citations by the ten thousand."""
    return citation.transcription(edition, repo)


def _hit(lines: list[str], regions, needle: str) -> int | None:
    """The first line of `regions` holding `needle`, or, for a quotation that runs across lines, the line it opens on."""
    for _n, _t, s, e in regions:
        for i in range(s, e):
            if needle in quotable(lines[i]):
                return i
    for _n, _t, s, e in regions:
        joined = [(i, quotable(lines[i])) for i in range(s, e) if lines[i].strip()]
        whole = " ".join(t for _i, t in joined)
        at = whole.find(needle)
        if at >= 0:
            seen = 0
            for i, t in joined:
                seen += len(t) + 1
                if seen > at:
                    return i
    return None


def _elsewhere(book: RuleBook, cited: citation.Citation, needle: str, text: str) -> Verdict:
    """The quotation is not where the citation says: where in the edition it is, if anywhere."""
    shown = citation.render(cited)
    for loc, _t, s, e in book.regions:
        if loc == cited.locator or loc.startswith("p."):
            continue
        at = _hit(book.lines, [(loc, _t, s, e)], needle)
        if at is not None:
            rule = book.rule_at(loc, at)
            where = f"§{cited.edition}:{loc}" + (f" {book.where(loc, needle) or rule.designator}" if rule else "")
            return Verdict("text-not-in-clause", f"{shown}: {text!r} is not in that clause; it is in {where}", where)
    return Verdict("text-not-found", f"{shown}: {text!r} is nowhere in the {cited.edition} transcription "
                                     "(run --find on a fragment of it)")


def resolve(cited: citation.Citation, text: str | None = None, repo: pathlib.Path = spec_pdf.REPO,
            catalog: pathlib.Path | bool | None = None) -> Verdict:
    """THE ONE CHECKER of a citation (module docstring): every part of it, and the quotation `text` inside the cited
    unit. With `text` None the citation's STRUCTURE alone is checked (the clause, the rule list, the ordinal, the
    sub-item, the format or the table): the citation audit's form for a citation that quotes nothing."""
    shown = citation.render(cited)
    clause_shown = citation.render(dataclasses.replace(cited, rule=None))
    if _held(cited.edition, repo) is None:
        return Verdict("edition-not-held", f"the {cited.edition} transcription is not in this tree, so nothing of {shown} "
                                           "can be checked")
    book = rule_book(cited.edition, repo, catalog)
    regions = book.regions_of(cited.locator)
    if not regions:
        return Verdict("no-clause", citation.validate(cited, repo) or f"there is no {clause_shown} in the "
                                                                       f"{cited.edition} transcription")
    title = regions[0][1]
    needle, short = None, False
    if text is not None:
        needle = quotable(text)
        if not needle:
            if not (sym := symbol_form(text)):
                return Verdict("quote-too-short", EMPTY_NEEDLE)
            mode = "" if book.catalog is not None else f" {LABEL_MODE_MARK}"
            return _resolve_symbols(book, cited, text, sym, regions[0][1], repo, mode)
        short = len(real_words(needle)) < MIN_WORDS
        if short and not _names_one_unit(book, cited):
            return _too_short(text, needle)
    mode = "" if book.catalog is not None else f" {LABEL_MODE_MARK}"
    if cited.rule is None:
        if needle is None:
            return Verdict("ok", f"{shown}  ({title})  the clause exists; no quotation checked")
        at = _hit(book.lines, regions, needle)
        if at is None:
            return _elsewhere(book, cited, needle, text)
        mark = f" {RECONSTRUCTED_MARK}" if in_reconstruction(book.lines, at) else ""
        rule = book.rule_at(cited.locator, at)
        if rule is None and text_units_pending(cited.edition, cited.locator, repo):
            # In no row's text, in a clause whose unnumbered text awaits its dispositions: the answer
            # names the clause and never a rule.
            return Verdict("ok", f"{shown}  ({title})  the text is in the clause {PENDING_MARK}{mark}",
                           excerpt=book.lines[at].strip()[:220])
        # A quotation in no row's text lies in a unit with no row, if the clause has one.
        holder = ((book.where(cited.locator, needle) or rule.designator) if rule
                  else book.unit_holding(cited.locator, needle))
        under = f"; it lies in {holder}{mode}" if holder else ""
        return Verdict("ok", f"{shown}  ({title})  the text is in the clause{under}{mark}", excerpt=book.lines[at].strip()[:220])
    if m := ITEM.fullmatch(cited.rule):
        return _resolve_item(book, cited, m, needle, text, title, regions, mode, short)
    if UNIT_DESIGNATOR.fullmatch(cited.rule) or any(r.unit and r.designator == cited.rule
                                                    for r in book.rules.get(cited.locator, ())):
        # (a whole data table's row is cited `Table <t>` too, numbered by its place when the clause captions none)
        return _resolve_unit(book, cited, needle, text, title, regions, repo, mode, short)
    if m := DESIGNATOR.fullmatch(cited.rule):
        return _resolve_rule(book, cited, m, needle, text, title, regions, mode, short)
    if m := FORMAT_DESIGNATOR.fullmatch(cited.rule):
        return _resolve_format(book, cited, int(m[1]), needle, text, mode)
    if m := TABLE_DESIGNATOR.fullmatch(cited.rule):
        return _resolve_table(book, cited, m[1], needle, text)
    return Verdict("designator-not-understood", f"{shown}: {cited.rule!r} is no designator form the checker reads "
                                                "(SRn GRn ARn RVn, GRLm.n, a glued sub-item path GR6d.2, Format n, Table n, "
                                                "p<n>, Table <t> row <r>, item <n>, item L<m>.<n>)")


def _resolve_item(book: RuleBook, cited, m: re.Match, needle, text, title, regions, mode, short: bool) -> Verdict:
    """A numbered list item, resolved against `RuleBook.printed_items`: an item the catalog holds
    as a numbered rule is that rule's to cite (`item-is-a-rule`, naming it: one spelling per printed thing); else the
    item exists (`no-item`, naming the items the clause prints), its sub-item path is one it prints (`no-sub-item`) and
    the quotation lies inside it (or the sub-item), as a rule's does."""
    shown, loc = citation.render(cited), cited.locator
    clause_shown = citation.render(dataclasses.replace(cited, rule=None))
    sub, n = int(m["ilist"] or 1), int(m["item"])
    path = tuple(re.findall(r"[a-z]|\d+", m["ipath"] or ""))
    item = book.item_of(loc, sub, n)
    if item is None:
        have = book.printed_items(loc)
        named = _lists(have) if have else "none"
        return Verdict("no-item", f"{clause_shown} prints no {unit_designator(item_label(sub, n))} (its numbered items: "
                                  f"{named}){mode}")
    if item.kind:
        canonical = f"{clause_shown} {item.designator}{render_path(path)}"
        return Verdict("item-is-a-rule", f"{shown}: the catalog holds that item as the numbered rule {item.designator} "
                                         f"of {loc}: cite {canonical}{mode}", canonical)
    if path:
        have = book.item_paths(item)
        if path not in have:
            peers = [p for p in have if len(p) == len(path) and p[:-1] == path[:-1]]
            said = (f"its sub-items there are {', '.join(item.designator + render_path(p) for p in peers)}" if peers
                    else "it has no sub-item at that level" if have else "it has no sub-items")
            return Verdict("no-sub-item", f"{clause_shown} {item.designator} has no sub-item {render_path(path)}: "
                                          f"{said}{mode}")
    mark = f" {RECONSTRUCTED_MARK}" if item.provisional else ""
    unit = item.designator + render_path(path)
    if needle is None:
        return Verdict("ok", f"{shown}  ({title})  {unit} exists; no quotation checked{mode}{mark}")
    if quoted(needle, book.text_of(item, path), short, path[-1] if path else str(n)):
        return Verdict("ok", f"{shown}  ({title})  {_held_by(short, unit)}{mode}{mark}", excerpt=item.text[:220])
    if short:
        return _too_short(text, needle, unit)
    return _not_in_unit(book, cited, needle, text, regions, mode)


def _lists(rules: list[Rule]) -> str:
    """`GR1-GR12` (`GRL2.1-GRL2.4` for a restarted list, `GR1, GR3-GR4` where a mixed block gives a number to another
    kind): the rules of one kind a block has, as runs of consecutive ordinals."""
    out = []
    for sub in sorted({r.sublist for r in rules}):
        mine = sorted((r for r in rules if r.sublist == sub), key=lambda r: r.ordinal)
        run = [mine[0]]
        for r in mine[1:] + [None]:
            if r is not None and r.ordinal == run[-1].ordinal + 1:
                run.append(r)
                continue
            out.append(f"{run[0].designator}-{run[-1].designator}" if len(run) > 1 else run[0].designator)
            if r is not None:
                run = [r]
    return ", ".join(out)


def designator_of(edition: int, locator: str, ordinal: int, repo: pathlib.Path = spec_pdf.REPO) -> str | None:
    """The designator of the numbered rule `ordinal` of `locator`'s first list, when the catalog gives the clause exactly
    one such rule (`§2023:14.9.35.4` rule 20 is GR20, `§2023:14.7.7` rule 2 is SR2), else None: a clause with no numbered
    rules (a prose clause's list item), with a list that restarts, or with two rules of that number of different kinds is
    the standard's to say. It
    turns a rule named in words or by its printed label (`rule 2`, `2)`; citation.loose_designator) into its canonical
    designator, which `resolve` then checks like any other."""
    book = rule_book(edition, repo)
    numbered = [r for r in book.rules.get(locator, ()) if cited_by_number(r)]
    if any(r.sublist != 1 for r in numbered):
        return None   # a block whose list restarts: "rule 1" may be GRL2.1's (§2023:8.3.2.2, §2023:15.4.1)
    hits = [r for r in numbered if r.ordinal == ordinal]
    return hits[0].designator if len(hits) == 1 else None


def item_designator(edition: int, locator: str, n: int, path: tuple[str, ...] = (),
                    repo: pathlib.Path = spec_pdf.REPO) -> str | None:
    """The canonical designator (its sub-item path glued) of the printed item `n` of `locator` with sub-item `path`, when
    exactly one list of the clause prints such an item (`RuleBook.printed_items`): the numbered rule's designator when
    the catalog holds the item as one (`§1985:VI.6.4.4` item 2 is SR2), else `item <n>` or `item L<m>.<n>`; None when
    no list or several do (`§1985:VIII.1.3.4` prints an item 3 in each of its two lists; its item 3 with a sub-item c is
    only the second list's, GRL2.3c). It turns an item named in a spelling the grammar does not read (`item (3) c`;
    citation.loose_designator) into the designator `resolve` then checks like any other."""
    book = rule_book(edition, repo)
    hits = [i for i in book.printed_items(locator) if i.ordinal == n and (not path or path in book.item_paths(i))]
    return hits[0].designator + render_path(path) if len(hits) == 1 else None


def cited_by_number(rule: Rule) -> bool:
    """Is `rule` cited by a rule designator (`GR2`, `GRL2.1`)? A numbered rule is, and so is the row of a prose clause's
    numbered item (its id is a numbered rule's); a paragraph or table row is cited by its unit's
    designator (`p3`, `Table 1 row 2`), never by the rule number its `ordinal` shares."""
    return not rule.unit or re.fullmatch(r"\d+|L\d+\.\d+", rule.unit) is not None


def _resolve_rule(book: RuleBook, cited, m: re.Match, needle, text, title, regions, mode, short: bool) -> Verdict:
    shown, loc = citation.render(cited), cited.locator
    clause_shown = citation.render(dataclasses.replace(cited, rule=None))
    kind, sub = m["kind"], int(m["list"] or 1)
    n = int(m["lord"] or m["n"])
    path = tuple(re.findall(r"[a-z]|\d+", m["path"] or ""))
    # A 1985 clause holds numbered rules and paragraph rows side by side: a rule designator names
    # only a rule cited by number.
    in_clause = [r for r in book.rules.get(loc, []) if cited_by_number(r)]
    of_kind = [r for r in in_clause if r.kind == kind]
    if not of_kind:
        # The block the author meant: a subclause's (`§2023:14.9.39 SR17` is 14.9.39.3's) or, when exactly one has it,  # citation-audit: example
        # a sibling's (`§2023:13.18.40.2 SR13`, the general format's clause, is 13.18.40.3's).  # citation-audit: example
        parent = loc.rsplit(".", 1)[0] if "." in loc else None
        near = [r for k, rs in book.rules.items()
                if k.startswith(loc + ".") or (parent and k != loc and k.rsplit(".", 1)[0] == parent)
                for r in rs if r.kind == kind and r.sublist == sub and r.ordinal == n and cited_by_number(r)]
        has = sorted({KIND_NAMES[r.kind] + "s" for r in in_clause})
        hint = f" (it has {' and '.join(has)})" if has else " (no numbered rule of any kind)"
        child = next((r for r in near if r.locator.startswith(loc + ".")), None) or (near[0] if len(near) == 1 else None)
        if child is not None:
            where = f"§{cited.edition}:{child.locator} {cited.rule}"
            how = "subclause" if child.locator.startswith(loc + ".") else "sibling clause"
            return Verdict("no-rule-list", f"{clause_shown} has no {KIND_NAMES[kind]}s{hint}; its {how} "
                                           f"{child.locator} has {child.designator}: cite {where}{mode}", where)
        return Verdict("no-rule-list", f"{clause_shown} has no {KIND_NAMES[kind]}s{hint}{mode}")
    rule = next((r for r in of_kind if r.sublist == sub and r.ordinal == n), None)
    if rule is None:
        other = next((r for r in in_clause if r.sublist == sub and r.ordinal == n), None)
        said = (f"; its rule {n} is a {KIND_NAMES[other.kind]} (the catalog types this block's rules one by one): cite "
                f"{clause_shown} {other.designator}" if other is not None else "")
        return Verdict("no-ordinal", f"{clause_shown} has no {citation.rule_designator(kind, n, sub)}: its {KIND_NAMES[kind]}s are "
                                     f"{_lists(of_kind)} ({len(of_kind)} in all){said}{mode}",
                       f"{clause_shown} {other.designator}" if other is not None else None)
    if not rule.lines and (path or needle is not None):
        return Verdict("unanchored", f"{shown}: the catalog row {rule.designator} of {loc} was not found in the "
                                     f"transcription ({book.catalog}): the catalog has drifted; regenerate it")
    if path:
        have = book.item_paths(rule)
        if path not in have:
            peers = [p for p in have if len(p) == len(path) and p[:-1] == path[:-1]]
            said = (f"its sub-items there are {', '.join(rule.designator + render_path(p) for p in peers)}" if peers
                    else "it has no sub-item at that level" if have else "it has no sub-items")
            return Verdict("no-sub-item", f"{clause_shown} {rule.designator} has no sub-item {render_path(path)}: "
                                          f"{said}{mode}")
    mark = f" {RECONSTRUCTED_MARK}" if rule.provisional else ""
    unit = rule.designator + render_path(path)
    if needle is None:
        return Verdict("ok", f"{shown}  ({title})  {unit} exists; no quotation checked{mode}{mark}")
    if quoted(needle, book.text_of(rule, path), short, path[-1] if path else str(n)):
        return Verdict("ok", f"{shown}  ({title})  {_held_by(short, unit)}{mode}{mark}", excerpt=rule.text[:220])
    if short:
        return _too_short(text, needle, unit)
    if (where := book.where(loc, needle) or book.unit_holding(loc, needle)) is not None:
        return Verdict("text-not-in-rule", f"{clause_shown} has {text!r} under {where}, not {cited.rule}{mode}",
                       f"{clause_shown} {where}")
    if _hit(book.lines, regions, needle) is not None:
        return Verdict("text-not-in-rule", f"{clause_shown} has {text!r}, but under no rule (its lead-in, a note or a "
                                           f"table), not {cited.rule}{mode}", clause_shown)
    return _elsewhere(book, cited, needle, text)


def text_units_pending(edition: int, locator: str, repo: pathlib.Path = spec_pdf.REPO) -> bool:
    """Does `locator` hold a unit of unnumbered text whose disposition is still pending?"""
    return "pending" in pending_units(edition, repo).get(locator, {}).values()


def _resolve_unit(book: RuleBook, cited, needle, text, title, regions, repo, mode, short: bool) -> Verdict:
    """A unit of unnumbered text (`p3`, `Table 12 row 2`). A unit that is a row is read as every rule
    is, its extent the catalog's (`rule_book`). A unit with no row yet exists when the content-keyed manifest disposes of
    it; its quotation is checked against the clause and the answer says it is pending."""
    shown, loc = citation.render(cited), cited.locator
    clause_shown = citation.render(dataclasses.replace(cited, rule=None))
    label = unit_label(cited.rule)
    row = next((r for r in book.rules.get(loc, ()) if r.designator == cited.rule), None)
    if row is not None:
        if needle is None:
            return Verdict("ok", f"{shown}  ({title})  {cited.rule} exists; no quotation checked{mode}")
        if quoted(needle, book.text_of(row), short,
                  str(item_key(row.unit)[1]) if ITEM_LABEL.fullmatch(row.unit) else ""):
            return Verdict("ok", f"{shown}  ({title})  {_held_by(short, cited.rule)}{mode}", excerpt=row.text[:220])
        if short:
            return _too_short(text, needle, cited.rule)
        return _not_in_unit(book, cited, needle, text, regions, mode)
    units = pending_units(cited.edition, repo).get(loc, {})
    if label not in units:
        named = [unit_designator(u) for u in units]
        have = (", ".join(named[:12]) + (f", ... ({len(named)} in all)" if len(named) > 12 else "")) or "none"
        return Verdict("no-unit", f"{clause_shown} has no unit {cited.rule} of unnumbered text (its units: {have}){mode}")
    # A unit with no row (pending, `restates`, `not-a-rule`): its quotation is held to the unit's own lines, which the
    # segmentation gives; a unit the segmentation does not yield is held to the clause, and the answer
    # says which.
    state = f" {PENDING_MARK}" if units[label] == "pending" else ""
    if needle is None:
        return Verdict("ok", f"{shown}  ({title})  {cited.rule} exists{state}; no quotation checked{mode}")
    if (extent := book.units.get(loc, {}).get(label)) is not None:
        if quoted(needle, [quotable(" ".join(book.lines[i] for i in extent))], short,
                  str(item_key(label)[1]) if ITEM_LABEL.fullmatch(label) else ""):
            return Verdict("ok", f"{shown}  ({title})  {_held_by(short, cited.rule)}{state}{mode}",
                           excerpt=book.lines[extent[0]].strip()[:220])
        if short:
            return _too_short(text, needle, cited.rule)
        return _not_in_unit(book, cited, needle, text, regions, mode)
    if short:
        # A unit the segmentation does not yield has no whole text to hold a short quotation to.
        return _too_short(text, needle, cited.rule)
    if (at := _hit(book.lines, regions, needle)) is not None:
        return Verdict("ok", f"{shown}  ({title})  the text is in the clause{state}{mode}",
                       excerpt=book.lines[at].strip()[:220])
    return _elsewhere(book, cited, needle, text)


def _resolve_symbols(book: RuleBook, cited, text: str, sym: str, title, repo, mode) -> Verdict:
    """A quotation of symbols alone (`+ | | | | |`): it passes exactly as the WHOLE text of the one unit
    of unnumbered text the designator names, a row whose own text holds no word either and whose symbols (`symbol_form`)
    are the quotation's: nothing else can be compared, for `norm` keeps no word of either. A unit with words, a
    rule, a clause, a format or a captioned table fails `quote-too-short`: a symbol occurs in every clause."""
    shown, loc = citation.render(cited), cited.locator
    named = cited.rule is not None and bool(UNIT_DESIGNATOR.fullmatch(cited.rule) or any(
        r.unit and r.designator == cited.rule for r in book.rules.get(loc, ())))
    if not named:
        return _too_short(text, sym)
    row = next((r for r in book.rules.get(loc, ()) if r.designator == cited.rule), None)
    if row is not None:
        whole, at = row.text, (row.lines[0] if row.lines else None)
    else:
        label = unit_label(cited.rule)
        units = pending_units(cited.edition, repo).get(loc, {})
        if label not in units:
            have = ", ".join(unit_designator(u) for u in units) or "none"
            return Verdict("no-unit", f"{citation.render(dataclasses.replace(cited, rule=None))} has no unit {cited.rule} "
                                      f"of unnumbered text (its units: {have}){mode}")
        extent = book.units.get(loc, {}).get(label)
        if extent is None:
            return _too_short(text, sym, cited.rule)
        whole, at = " ".join(book.lines[i] for i in extent), extent[0]
    if not quotable(whole) and symbol_form(whole) == sym:
        return Verdict("ok", f"{shown}  ({title})  {_held_by(True, cited.rule)}{mode}",
                       excerpt=book.lines[at].strip()[:220] if at is not None else whole[:220])
    return _too_short(text, sym, cited.rule)


def _not_in_unit(book: RuleBook, cited, needle, text, regions, mode) -> Verdict:
    """The refusal of a quotation that is not in the unit cited: the row or unit of the clause that holds it, else the
    clause, else wherever the transcription has it."""
    loc, clause_shown = cited.locator, citation.render(dataclasses.replace(cited, rule=None))
    if (where := book.where(loc, needle) or book.unit_holding(loc, needle)) is not None:
        return Verdict("text-not-in-rule", f"{clause_shown} has {text!r} under {where}, not {cited.rule}{mode}",
                       f"{clause_shown} {where}")
    if _hit(book.lines, regions, needle) is not None:
        return Verdict("text-not-in-rule", f"{clause_shown} has {text!r}, but outside {cited.rule}{mode}", clause_shown)
    return _elsewhere(book, cited, needle, text)


def _resolve_format(book: RuleBook, cited, n: int, needle, text, mode) -> Verdict:
    loc, shown = cited.locator, citation.render(cited)
    found = [body for k, body in book.formats.items() if k == loc or k.rsplit(".", 1)[0] == loc]
    if not found:
        parent = loc.rsplit(".", 1)[0]
        if "." in loc and any(k.rsplit(".", 1)[0] == parent for k in book.formats):
            where = f"§{cited.edition}:{parent} Format {n}"
            return Verdict("no-format", f"{shown}: {loc} prints no general format; its statement's general format is "
                                        f"{parent}'s: cite {where}{mode}", where)
        return Verdict("no-format", f"{shown}: {loc} prints no general format, nor does a general-format subclause of it{mode}")
    body = found[0]
    starts = [(int(x[1]), x.start()) for x in FORMAT_LABEL.finditer(body)]
    count = len({k for k, _p in starts}) or 1
    if n > count:
        return Verdict("no-format", f"{shown}: the general format of {loc} prints {count} format(s){mode}")
    if needle is None:
        return Verdict("ok", f"{shown}  format {n} of {count} exists; no quotation checked{mode}")
    segments = {k: body[p:(starts[j + 1][1] if j + 1 < len(starts) else len(body))] for j, (k, p) in enumerate(starts)}
    if needle in quotable(segments.get(n, body if count == 1 else "")):
        return Verdict("ok", f"{shown}  the text is in format {n} of {count}{mode}")
    other = next((k for k, seg in segments.items() if needle in quotable(seg)), None)
    if other is not None:
        return Verdict("text-not-in-rule", f"{shown}: {text!r} is in Format {other}, not Format {n}{mode}",
                       f"§{cited.edition}:{loc} Format {other}")
    return _elsewhere(book, cited, needle, text)


def _resolve_table(book: RuleBook, cited, n: str, needle, text) -> Verdict:
    """A table is no catalog row: its extent is its caption and the table it captions. The caption is
    the line the segmentation reads as one (`text_units.caption_number`: a short title, never a sentence that names the
    table), and it captions the table printed right above it when that table has no caption of its own above it (the
    1985 text captions below), else the table printed right below it. A table printed across pages is ONE table: each
    caption of its number marked "(Continued)" (`text_units.continued_caption`) that follows it with no other caption of
    that number between captions a further part of it, and a quotation is checked against every part (the SQRT row
    of §1989:A.2.4 Table 1 sits in its third part, page A-32)."""
    tu = _text_units()
    loc, shown = cited.locator, citation.render(cited)
    captions = [(i, k, s, e) for k, _t, s, e in book.regions if k == loc or k.startswith(loc + ".")
                for i in range(s, e) if tu.caption_number(book.lines[i]) == n]
    if captions:
        captions.sort()
        first, k = captions[0][0], captions[0][1]
        # ⛔ A "(Continued)" caption continues the table of its number printed RIGHT BEFORE it: the
        # 1985 text numbers its tables per module, so two different tables may both be Table 1 under one cited locator, and the
        # parts end at the first later caption of the number that is not continued, which captions another table.
        parts = [captions[0]]
        for c in captions[1:]:
            if c[0] == parts[-1][0]:
                continue
            if not tu.continued_caption(book.lines[c[0]]):
                break
            parts.append(c)
        extents = [_captioned_table(book.lines, i, s, e) for i, _k, s, e in parts]
        if needle is None:
            return Verdict("ok", f"{shown}  table {n} is captioned in {k}; no quotation checked")
        if needle in quotable(" ".join(book.lines[j] for lo, hi in extents for j in range(lo, hi))):
            return Verdict("ok", f"{shown}  the text is in table {n} ({k})", excerpt=book.lines[first].strip()[:220])
        lines = ", ".join(f"{lo + 1}-{hi}" for lo, hi in extents)
        return Verdict("text-not-in-rule", f"{shown}: {text!r} is not in table {n} ({k}, lines {lines})")
    where = next((k for k, _t, s, e in book.regions if not k.startswith("p.")
                  for i in range(s, e) if tu.caption_number(book.lines[i]) == n), None)
    if where is not None:
        return Verdict("no-table", f"{shown}: no table {n} is captioned in {loc} or under it; it is captioned in {where}",
                       f"§{cited.edition}:{where} Table {n}")
    return Verdict("no-table", f"{shown}: no table {n} is captioned in {loc} or under it, nor anywhere in the "
                               f"{cited.edition} transcription")


#: A footnote line: one asterisk (escaped or not) and then text, never the `**` of bold markup.
FOOTNOTE = re.compile(r"^\s*\\?\*(?!\*)\S")


def _table_beside(lines: list[str], i: int, s: int, e: int, step: int) -> tuple[int, int] | None:
    """The `[lo, hi)` lines of the table printed right beside line `i` (below it with `step` 1, above it with -1) inside
    `[s, e)`, blank lines between them skipped: `|` lines or one HTML table (`text_units`' two table markups); None
    when the first line with text there is no table line."""
    tu = _text_units()
    j = i + step
    # A table's footnote printed between it and the caption below it is the table's ("*A function that has only
    # alphabetic arguments is type alphanumeric.", §1989:A.2.4 Table 1's second part): it is skipped, not a stop.
    while s <= j < e and (not lines[j].strip() or (step < 0 and FOOTNOTE.match(lines[j]))):
        j += step
    if not s <= j < e:
        return None
    is_table = tu.TABLE_LINE.match
    if step > 0 and tu.HTML_TABLE_OPEN.match(lines[j]):
        k = j
        while k < e - 1 and not tu.HTML_TABLE_CLOSE.search(lines[k]):
            k += 1
        return j, k + 1
    if step < 0 and tu.HTML_TABLE_CLOSE.search(lines[j]):
        k = j
        while k > s and not tu.HTML_TABLE_OPEN.match(lines[k]):
            k -= 1
        return k, j + 1
    if not is_table(lines[j]):
        return None
    k = j
    while s <= k + step < e and is_table(lines[k + step]):
        k += step
    return (j, k + 1) if step > 0 else (k, j + 1)


def _captioned_table(lines: list[str], i: int, s: int, e: int) -> tuple[int, int]:
    """The `[lo, hi)` extent of caption line `i` and the table it captions (`_resolve_table`), inside region `[s, e)`."""
    tu = _text_units()
    above = _table_beside(lines, i, s, e, -1)
    if above is not None:
        j = above[0] - 1
        while j >= s and not lines[j].strip():
            j -= 1
        if j < s or tu.caption_number(lines[j]) is None:
            return above[0], i + 1
    below = _table_beside(lines, i, s, e, 1)
    return (i, below[1]) if below is not None else (i, i + 1)


def check(cited: citation.Citation, text: str, repo: pathlib.Path = spec_pdf.REPO,
          catalog: pathlib.Path | bool | None = None) -> tuple[int, list[str]]:
    """(exit code, output lines) for `--check`: `resolve`'s verdict as the CLI prints it."""
    v = resolve(cited, text, repo, catalog)
    if v.ok:
        return 0, [f"OK  {v.message}" + (f"\n    {v.excerpt}" if v.excerpt else "")]
    out = [f"FAIL [{v.kind}]: {v.message}"]
    if v.suggestion:
        out.append(f"      the right citation: {v.suggestion}")
    elif v.kind == "text-not-found":
        source = citation.SOURCE_EDITION.get(cited.edition, cited.edition)
        out.append(f"      run --find --edition {source} to locate the text and get the clause it is really in"
                   + (" (it searches the amendments printed with it)" if len(citation.printed_with(source)) > 1 else ""))
    return 1, out


def find(lines, cls, text, edition: int):
    """(exit code, output lines) for one edition's search: every region line of `edition`'s transcription that contains
    TEXT. `--find` itself is `find_printed`, over every edition the transcription prints."""
    return _found(text, [(edition, lines, cls)])


def find_printed(text: str, edition: int, repo: pathlib.Path = spec_pdf.REPO):
    """(exit code, output lines) for `--find`: `edition`'s transcription and every amendment printed in it, each hit cited
    by its own edition's token (`citation.printed_with`): `--find --edition 1985` must not steer an amendment's
    text to a `§1985:` page that is no page of the standard, and must search a 1989 or 1993 text too."""
    return _found(text, [(e, *load(e, repo)) for e in citation.printed_with(edition)])


def _found(text: str, sources) -> tuple[int, list[str]]:
    """The search both `find` forms share: every region line of each (edition, lines, regions) holding TEXT."""
    needle = quotable(text)
    if not needle:
        return 1, [f"REFUSED: {EMPTY_NEEDLE}"]
    hits = [(edition, lines, n, t, s, i) for edition, lines, cls in sources for (n, t, s, e) in cls
            for i in range(s, e) if needle in quotable(lines[i])]
    if not hits:
        return 1, [f"NO CLAUSE contains {text!r} — the citation names text the standard does not have"]
    out = []
    for edition, lines, n, t, s, i in hits[:12]:
        mark = f" {RECONSTRUCTED_MARK}" if in_reconstruction(lines, i) else ""
        book = rule_book(edition)
        line = quotable(lines[i])
        designator = book.where(n, line) or book.unit_holding(n, line)
        # The citation is what `--check` accepts for this hit's text: the clause and the designator of the catalog unit
        # holding it. The printed label path stays as a reading aid beside it.
        cite = f"§{edition}:{n}" + (f" {designator}" if designator else "")
        printed = rule_path(lines, i, s, labels_of(edition))
        out.append(f"{cite}  [printed {printed}]  ({t}){mark}\n    {lines[i].strip()[:190]}\n")
    out.append(f"{len(hits)} occurrence(s)")
    return 0, out


def load(edition: int, repo: pathlib.Path = spec_pdf.REPO):
    """The lines and citable regions of `edition`'s transcription (`citation.regions`); exits while it is absent."""
    loaded = citation.regions(edition, repo)
    if loaded is None:
        source = citation.SOURCE_EDITION.get(edition, edition)
        where = f"({spec_pdf.markdown(source, repo).relative_to(repo).as_posix()}) " if source in spec_pdf.EDITIONS else ""
        sys.exit(f"FATAL: the {edition} transcription {where}does not exist in this tree.")
    return loaded


# ── SELF-TEST ────────────────────────────────────────────────────────────────────────────────────────────────────────

#: A planted ISO transcription and its catalog: the catalog mode's arms of an ISO edition other than
#: 2023 on a text small enough to read (planted as 2002), and LABEL MODE's on the same text.
_PLANTED_ISO = """## 9.9 Planted statement

### 9.9.3 Syntax rules

1\\) The first planted syntax rule says one thing clearly.

2\\) The second planted syntax rule says another thing:

   a) its first planted item reads like this one;

   b) its second planted item reads like that one.

### 9.9.4 General rules

1\\) The planted general rule governs everything in this planted clause.

A paragraph printed at the margin after the planted rule stays in its text.

### 9.9.5 Planted prose

The first planted paragraph is a row of its own.

The second planted paragraph awaits its disposition.

Table 3 - Planted table

| Name | Kind |
|---|---|
| ALPHA-WORD | Compilation |
| BETA-WORD | A longer planted row of several words |
"""
_PLANTED_ROWS = [
    {"id": "SR-9.9.3-1", "section": "9.9.3", "kind": "SR", "ordinal": 1, "sublist": 1,
     "text": "The first planted syntax rule says one thing clearly."},
    {"id": "SR-9.9.3-2", "section": "9.9.3", "kind": "SR", "ordinal": 2, "sublist": 1,
     "text": "The second planted syntax rule says another thing: a) its first planted item reads like this one; "
             "b) its second planted item reads like that one."},
    {"id": "GR-9.9.4-1", "section": "9.9.4", "kind": "GR", "ordinal": 1, "sublist": 1,
     "text": "The planted general rule governs everything in this planted clause. "
             "A paragraph printed at the margin after the planted rule stays in its text."},
    {"id": "2002-GR-9.9.5-p1", "section": "9.9.5", "kind": "GR", "ordinal": 1, "sublist": 1, "shape": "paragraph",
     "text": "The first planted paragraph is a row of its own."},
]
#: The planted edition's units of unnumbered text, by clause: one is a row and every other is pending. The committed
#: manifests cannot hold these cases: an edition's units leave `pending` as its dispositions are written.
_PLANTED_UNITS = {
    "9.9.4": [("p1", "A paragraph printed at the margin after the planted rule stays in its text.", "pending")],
    "9.9.5": [("p1", "The first planted paragraph is a row of its own.", "GR"),
              ("p2", "The second planted paragraph awaits its disposition.", "pending"),
              ("T3.1", "ALPHA-WORD Compilation", "pending"),
              ("T3.2", "BETA-WORD A longer planted row of several words", "pending")],
}


def _plant_units(repo: pathlib.Path) -> None:
    """Write the planted 2002 edition's content-keyed manifest (`_PLANTED_UNITS`) and its margin-level data, which
    records the paragraph after 9.9.4's rule at the block's margin, into the tree at `repo`."""
    erc, _rc85 = _extractors()
    import measure_margin_levels  # noqa: PLC0415  (it reads this module: imported where it is used, never at the top)
    digest = erc.text_units.digest
    blocks = {clause: {"title": "Planted", "units": [{"unit": u, "digest": digest(t), "order": 0, "disposition": d}
                                                     for u, t, d in units]} for clause, units in _PLANTED_UNITS.items()}
    after = _PLANTED_UNITS["9.9.4"][0][1]
    level = {"clause": "9.9.4", "follows": "GR1", "digest": digest(after), "order": 0, "page": 1, "level": 0, "text": after}
    for path, doc in ((erc.UNHARVESTED_OF[2002], {"blocks": {}, erc.PARAGRAPH_BLOCKS: blocks}),
                      (measure_margin_levels.data_path(2002), {"paragraphs": [level]})):
        at = repo / path.relative_to(spec_pdf.REPO)
        at.parent.mkdir(parents=True, exist_ok=True)
        at.write_text(json.dumps(doc), encoding="utf-8", newline="\n")


def _refused(text: str) -> bool:
    """Whether the citation parser refuses `text`: a designator outside the one grammar is no citation."""
    try:
        citation.parse(text)
    except citation.CitationError:
        return True
    return False


def _unparsed_suggestions(held) -> list[str]:
    """Every designator `RuleBook.where` can print (each rule's designator, and with each sub-item path it prints) that
    the citation parser refuses or the checker reads as no designator form: empty when the writer and the reader share
    one grammar, an item no row holds (`item 25`, `item L2.3`) included, which
    must also resolve: the reading the suggester names it from is the one the checker resolves it against."""
    bad = []
    for edition, book in held:
        for locator, rules in book.rules.items():
            items = [i for i in book.printed_items(locator) if not i.kind]
            for rule in [*rules, *items]:
                for path in [(), *book.item_paths(rule)]:
                    text = f"§{edition}:{locator} {rule.designator + render_path(path)}"
                    try:
                        cited = citation.parse(text)
                    except citation.CitationError:
                        bad.append(text)
                        continue
                    if not (rule.unit or DESIGNATOR.fullmatch(cited.rule) or FORMAT_DESIGNATOR.fullmatch(cited.rule)
                            or TABLE_DESIGNATOR.fullmatch(cited.rule)) or (rule in items and not resolve(cited).ok):
                        bad.append(text)
    return bad


def _planted_two_tables_reads() -> tuple[str, ...]:
    """The verdicts on a planted module of two sibling clauses, each captioning its own Table 1 below it (the 1985 form), the
    second continued on the next page: the first table's row at the module, the second's continued row at the module (not
    the first table's), the same row at its own clause, and the second's first part at its own clause."""
    head = "| NAME | VALUE |\n|---|---|\n"
    lines = ("| ALPHA | one |\n\nTable 1: First Table\n\n" + head + "| BETA | two |\n\nTable 1: Second Table\n\nVII-12\n\n"
             + head + "| GAMMA | three |\n\nTable 1: Second Table (Continued)").split("\n")
    second = lines.index("| NAME | VALUE |")
    book = types.SimpleNamespace(lines=lines, regions=[("VII.1.1", "First", 0, second),
                                                       ("VII.1.2", "Second", second, len(lines))])

    def kind(locator: str, text: str) -> str:
        return _resolve_table(book, citation.parse(f"§1985:{locator} Table 1"), "1", quotable(text), text).kind
    return kind("VII.1", "ALPHA one"), kind("VII.1", "GAMMA three"), kind("VII.1.2", "GAMMA three"), kind("VII.1.2", "BETA two")


def self_test() -> int:
    """Each guard is shown to FIRE on its defect and to stay SILENT on its neighbour, in
    every edition the tree holds against its catalog, and a planted 2002
    transcription and catalog for both modes on one small text."""
    lines, cls = load(2023)

    def c(text: str) -> citation.Citation:
        return citation.parse(text)

    def v(cite_: str, text: str | None = None, **kw) -> Verdict:
        return resolve(c(cite_), text, **kw)

    def fails(cite_: str, text: str | None, kind: str, names: str | None = None, **kw) -> bool:
        got = v(cite_, text, **kw)
        return got.kind == kind and (names is None or (got.suggestion or "").endswith(names) or names in got.message)

    def round_trips(query: str, edition: int) -> bool:
        """Does each `--find` hit's printed citation pass `--check` with the hit's own line?"""
        code, out = find_printed(query, edition)
        blocks = [o for o in out if o.startswith("§")]
        for block in blocks:
            head, _, body = block.partition("\n")
            quoted = " ".join(body.split()[:14])
            if not v(head.split("  [printed")[0], quoted).ok:
                return False
        return code == 0 and bool(blocks)

    def refused(fn, exc) -> bool:
        try:
            fn()
        except exc:
            return True
        return False

    q85 = "The input procedure may consist of any procedure needed to select, modify, or copy the records"
    q85b = "The file referenced by file-name-1 is sequenced"
    q85l = ("An attempt is made to write or rewrite a record that is larger than the largest or smaller than the smallest "
            "record allowed by the RECORD IS VARYING clause")
    q23 = "Otherwise, arithmetic-expression-1 is evaluated to produce an algebraic value"
    q02 = "For the purpose of determining its length, identifier-1 is treated as if it were a sending data item"
    q14 = "If LEFT is specified, integer-1 is the leftmost column of the printable item"
    with tempfile.TemporaryDirectory() as td:
        planted = pathlib.Path(td)
        planted_md = spec_pdf.markdown(2002, planted)
        planted_md.parent.mkdir()
        planted_md.write_text(_PLANTED_ISO, encoding="utf-8", newline="\n")
        cat = planted / "catalog-2002.json"
        cat.write_text(json.dumps({"rules": _PLANTED_ROWS}), encoding="utf-8", newline="\n")
        drifted = planted / "drifted-2002.json"
        drifted.write_text(json.dumps({"rules": [dict(_PLANTED_ROWS[0], text="A row the transcription does not carry.")]}),
                           encoding="utf-8", newline="\n")
        _plant_units(planted)
        pc = {"repo": planted, "catalog": cat}
        pl = {"repo": planted, "catalog": False}
        planted_cases = [
            ("2002 catalog mode: GR99 fails, naming the count", fails("§2002:9.9.4 GR99", None, "no-ordinal", "GR1 (1 in all)", **pc)),
            ("2002 catalog mode: a real quotation under the wrong ordinal fails, naming the right one",
             fails("§2002:9.9.3 SR1", "The second planted syntax rule says another thing", "text-not-in-rule", "SR2", **pc)),
            ("2002 catalog mode: the right ordinal passes, unmarked",
             v("§2002:9.9.3 SR2", "The second planted syntax rule says another thing", **pc).ok
             and LABEL_MODE_MARK not in v("§2002:9.9.3 SR2", "The second planted syntax rule says another thing", **pc).message),
            ("2002 catalog mode: a sub-item's text under the wrong letter fails, naming the letter",
             fails("§2002:9.9.3 SR2a", "its second planted item reads like that one", "text-not-in-rule", "SR2b", **pc)
             and v("§2002:9.9.3 SR2b", "its second planted item reads like that one", **pc).ok),
            ("2002 catalog mode: a one-character quotation fails",
             fails("§2002:9.9.3 SR1", "x", "quote-too-short", **pc)),
            ("2002 catalog mode: a clause with no general rules cited GR1 fails",
             fails("§2002:9.9.3 GR1", "The first planted syntax rule says one thing clearly", "no-rule-list", **pc)),
            ("2002 catalog mode: a catalog row the transcription does not carry fails as unanchored, never OK",
             fails("§2002:9.9.3 SR1", "The first planted syntax rule says one thing clearly", "unanchored",
                   repo=planted, catalog=drifted)),
            ("2002 LABEL MODE on the same text: the same verdicts, each marked",
             fails("§2002:9.9.3 SR1", "The second planted syntax rule says another thing", "text-not-in-rule", "SR2", **pl)
             and LABEL_MODE_MARK in v("§2002:9.9.3 SR2", "The second planted syntax rule says another thing", **pl).message
             and fails("§2002:9.9.4 GR99", None, "no-ordinal", **pl)),
            ("reads the transcription of the edition the citation names (2002), not 2023's",
             check(c("§2002:9.9.4"), "The planted general rule governs everything", repo=planted, catalog=cat)[0] == 0),
            # Unnumbered text no row holds yet (planted: `_PLANTED_UNITS`). It answers pending and names no rule, it is
            # cited by its own designator, and a pending paragraph a rule's row still holds answers as that rule's text.
            ("prose in no row answers pending and names no rule",
             (got := v("§2002:9.9.5", "The second planted paragraph awaits its disposition", **pc)).ok
             and PENDING_MARK in got.message and "lies in" not in got.message),
            ("a pending unit and a pending table row are cited by their designators",
             v("§2002:9.9.5 p2", "The second planted paragraph awaits its disposition", **pc).message.endswith(
                 f"the text is in p2 {PENDING_MARK}")
             and v("§2002:9.9.5 Table 3 row 2", "A longer planted row of several words", **pc).message.endswith(
                 f"the text is in Table 3 row 2 {PENDING_MARK}")
             and PENDING_MARK not in v("§2002:9.9.5 p1", "The first planted paragraph is a row", **pc).message
             and fails("§2002:9.9.5 p1", "The second planted paragraph awaits", "text-not-in-rule", **pc)),
            ("a whole short row of a pending table passes, marked pending (kb/Work PB6803)",
             v("§2002:9.9.5 Table 3 row 1", "ALPHA-WORD | Compilation", **pc).message.endswith(
                 f"the text is the whole of Table 3 row 1 {PENDING_MARK}")
             and fails("§2002:9.9.5 Table 3 row 1", "ALPHA-WORD", "quote-too-short", **pc)),
            ("a quotation inside a row's text answers with its rule, though the clause holds a pending unit of it",
             v("§2002:9.9.4 GR1", "A paragraph printed at the margin after the planted rule", **pc).message.endswith(
                 "the text is in GR1")),
        ]
        try:
            load(1985, planted)
            absent_1985 = False
        except SystemExit as ex:
            absent_1985 = "1985" in str(ex.code)
        not_held = v("§1985:VI.5.3.1", "A data description entry specifies the characteristics", repo=planted).kind
    planted_notes = ["printed", "> ⚠ **RECONSTRUCTED — not printed in our copy (folio XIII-54).** Sources.", "edited",
                     "> ⚠ **END RECONSTRUCTED (folio XIII-54).** Printed again.", "printed",
                     "> ⚠ **RECONSTRUCTED — not printed in our copy (folios XIII-30 and XIII-31).**", "unclosed"]
    held = [(e, rule_book(e)) for e in sorted(spec_pdf.EDITIONS) if citation.transcription(e) is not None]
    cases = planted_cases + [
        ("a quotation of underlined key words is found: the markup is no word (kb/Work PB5256)",
         norm("FUNCTION ABS") in norm("<u>FUNCTION</u> <u>ABS</u> ( argument-1 )")
         and norm("<u>MOVE</u>") == "move" and norm("a < b > c") == "a b c"),
        ("a relational operator of two characters is a word of the quotation",
         resolve(citation.parse("§2023:8.7.5.2 SR11"), "<> is an abbreviation for NOT EQUAL").ok
         and resolve(citation.parse("§2023:8.7.5.2 SR8"), "<> is an abbreviation for NOT EQUAL").kind == "text-not-in-rule"
         and resolve(citation.parse("§2023:8.7.5.2 SR8"), "NOT = is an abbreviation for NOT EQUAL").ok
         and quotable("1 <= j <= n") == quotable("1 ≤ j ≤ n")),
        ("a definition's angle-bracketed domain is content, not markup (branch review R1-6)",
         norm("for classes mechanism for using the interface")
         in norm("<for classes> mechanism for using the interface of a class")),
        ("an edition whose transcription is absent exits naming it, and resolve says it is not held",
         absent_1985 and not_held == "edition-not-held"),
        # the 1985 rule number is checked: a nonexistent GR fails.
        ("1985: GR99 fails, naming how many general rules there are",
         fails("§1985:XI.4.4.4 GR99", q85, "no-ordinal", "GR1-GR14 (14 in all)")),  # citation-audit: example
        ("1985: a real quotation under the wrong ordinal (GR10) fails, naming the right one (GR7)",
         fails("§1985:XI.4.4.4 GR10", q85, "text-not-in-rule", "GR7")),
        ("1985: the right ordinal passes", v("§1985:XI.4.4.4 GR7", q85).ok),
        ("1985: a one-character quotation fails", fails("§1985:XI.4.4.4 GR7", "x", "quote-too-short")),
        ("1985: a paragraph with no general rules cited GR1 fails",
         fails("§1985:XI.4.4.3 GR1", q85, "no-rule-list")),  # citation-audit: example
        ("1985: a sub-item's text under the wrong letter fails naming its letter, the right one passes, a missing one fails",
         fails("§1985:XI.4.4.4 GR6c", q85b, "text-not-in-rule", "GR6b") and v("§1985:XI.4.4.4 GR6b", q85b).ok
         and fails("§1985:XI.4.4.4 GR6d", None, "no-sub-item", "GR6a, GR6b, GR6c")),  # citation-audit: example
        ("checks a 1985 citation against the 1985 transcription",
         v("§1985:VI.5.3.1", "A data description entry specifies the characteristics").ok),
        ("fires on a 1985 paragraph of the wrong section",
         not v("§1985:VII.5.3.1", "A data description entry specifies the characteristics").ok),
        ("1989 (Amendment 1): a returned-value rule resolves in its own section, a missing one fails",
         v("§1989:A.2.5.4 RV1").ok and fails("§1989:A.2.5.4 RV99", None, "no-ordinal")),  # citation-audit: example
        # kb/Work PB5789: the printed pages our scan lacks stand transcribed from another scan after a SOURCE note; they
        # are the standard's text, so a quotation of them passes unmarked, and the note is editorial, never rule text.
        ("passes a citation of a page transcribed from another scan unmarked (TYPE SR2, folio XIII-55)",
         (r := v("§1985:XIII.3.20.3 SR2", "may each appear no more than once in the description of a report")).ok
         and RECONSTRUCTED_MARK not in r.message),
        # ONE reader of the 1985 page furniture (`rule_catalog_1985.furniture`): a quotation reads across a
        # folio and the running header after it, and across a reconstruction's closing note, as the catalog's walks do.
        ("1985: a quotation across a folio, its page heading and the running header, and across a reconstruction's boundary, "
         "reads as one text",
         (lambda ls: (lambda rule: (lambda book: all(
             quotable(q) in book.text_of(rule)[1] for q in
             ("the first half joins the second half", "the second half joins the third half"))
             and "Running Header" not in book.text_of(rule)[1])(
                 RuleBook(1985, None, ls, [], {"X.1.1": [rule]}, {}, [])))(
                     Rule(1985, "X.1.1", "SR", 1, 1, tuple(range(len(ls))), "", False)))(
             ["(1) The first half joins", "", "X-1", "", "## Page 2", "", "Running Header", "",
              "the second half joins", "> ⚠ **END RECONSTRUCTED (folio X-2).** Printed again.", "", "Running Header Two", "",
              "the third half"])),
        ("a SOURCE span runs from its note to the last folio it names, the folio line included",
         sourced(["x", "> ⚠ **SOURCE — folios XIII-54 and XIII-55, not in our copy.** Planted.", "a", "XIII-55", "b"])
         == [None, "XIII-54", "XIII-54", "XIII-54", None]),
        ("a SOURCE note whose last folio never follows is refused", refused(
            lambda: sourced(["> ⚠ **SOURCE — folio XIII-9, not in our copy.** Planted.", "a"]), ValueError)),
        ("reads a SOURCE note as editorial, naming its folios",
         EDITORIAL_NOTE.match(n := "> ⚠ **SOURCE — folios XIII-54 and XIII-55, not in our copy.** Planted.") is not None
         and (m := SOURCE.match(n)) is not None and folios_of(m["folios"]) == ["XIII-54", "XIII-55"]),
        ("does not mark the printed text after those pages (TYPE SR7, folio XIII-56)",
         RECONSTRUCTED_MARK not in v("§1985:XIII.3.20.3", "The description of a report must include at least one body group").message),
        ("pairs the notes, and reports an unclosed opening and an unopened closing",
         [(r.start, r.end) for r in reconstructions(planted_notes)] == [(1, 3), (5, None)]
         and [(r.start, r.end) for r in reconstructions(planted_notes[3:4])] == [(-1, 0)]
         and reconstructed(planted_notes) == [None, "XIII-54", "XIII-54", "XIII-54", None, "XIII-30", "XIII-30"]),
        # 2023: the same arms.
        ("2023: GR99 fails, naming the count",
         fails("§2023:14.9.8.4 GR99", q23, "no-ordinal", "GR1-GR3 (3 in all)")),  # citation-audit: example
        ("2023: a real quotation under the wrong ordinal fails, naming the rule and sub-item it is in",
         fails("§2023:14.9.8.4 GR2", q23, "text-not-in-rule", "GR1b")),
        ("2023: the right ordinal passes, and its sub-item", v("§2023:14.9.8.4 GR1", q23).ok and v("§2023:14.9.8.4 GR1b", q23).ok),
        ("2023: the wrong sub-item fails naming the right one; a missing one fails",
         fails("§2023:14.9.8.4 GR1a", q23, "text-not-in-rule", "GR1b")
         and fails("§2023:14.9.8.4 GR1z", None, "no-sub-item")),  # citation-audit: example
        ("2023: a one-character quotation fails", fails("§2023:14.9.8.4 GR1", "x", "quote-too-short")),
        ("2023: a clause with no syntax rules cited SR1 fails", fails("§2023:14.9.8.4 SR1", q23, "no-rule-list")),  # citation-audit: example
        ("2023: a statement's clause cited for its general rule names the subclause that has them",
         fails("§2023:14.9.8 GR1", q23, "no-rule-list", "§2023:14.9.8.4 GR1")),  # citation-audit: example
        ("2023: the general format's clause cited for a syntax rule names the sibling that has it",
         fails("§2023:13.18.40.2 SR13", None, "no-rule-list", "§2023:13.18.40.3 SR13")),  # citation-audit: example
        ("2023: a list the transcription flattened onto column 0 keeps its levels (14.9.39.4 2) a) 1. a.)",
         v("§2023:14.9.39.4 GR2a1a", "the EC-BOUND-SUBSCRIPT exception condition is set to exist").ok  # citation-audit: example
         and fails("§2023:14.9.39.4 GR2a3b", "If index-name-2 is associated with the same table as index-name-1",  # citation-audit: example
                   "text-not-in-rule", "GR2a.3.a")),
        ("2023: a table cited under the wrong clause names the clause that captions it",
         fails("§2023:9.1.15 Table 19", None, "no-table", "§2023:14.9.27.4 Table 19")  # citation-audit: example
         and v("§2023:14.9.27.4 Table 19").ok),
        ("2023: a rule of a mixed block cited under the wrong kind names its kind (14.7.7 rule 2 is SR2)",
         fails("§2023:14.7.7 GR2", None, "no-ordinal", "§2023:14.7.7 SR2") and v("§2023:14.7.7 SR2").ok),  # citation-audit: example
        ("2023: a format the statement prints passes, one it does not fails",
         v("§2023:14.9.39 Format 4").ok and fails("§2023:14.9.39 Format 40", None, "no-format")),  # citation-audit: example
        ("2023: a designator form the checker does not read fails by name, never on the clause alone",
         resolve(citation.Citation(2023, "14.9.8.4", "GR1..2"), q23).kind == "designator-not-understood"
         and _refused("§2023:14.9.8.4 GR1..2")),  # citation-audit: example
        # 2002 and 2014 against their catalogs: no verdict marked.
        ("2002: GR99 fails", fails("§2002:14.8.21.3 GR99", q02, "no-ordinal")),  # citation-audit: example
        ("2002: the wrong ordinal fails naming GR1; GR1 passes, against the catalog (unmarked)",
         fails("§2002:14.8.21.3 GR2", q02, "text-not-in-rule", "GR1")
         and v("§2002:14.8.21.3 GR1", q02).ok and LABEL_MODE_MARK not in v("§2002:14.8.21.3 GR1", q02).message),
        ("2002: a one-character quotation fails; a clause with no syntax rules cited SR1 fails",
         fails("§2002:14.8.21.3 GR1", "x", "quote-too-short")
         and fails("§2002:14.8.21.3 SR1", q02, "no-rule-list")),  # citation-audit: example
        ("2014: GR6c with item b)'s text fails naming GR6b (the reviewer's case); GR6b passes",
         fails("§2014:13.18.14.3 GR6c", q14, "text-not-in-rule", "GR6b") and v("§2014:13.18.14.3 GR6b", q14).ok),
        ("2014: SR1 with SR2's text fails; SR2 passes",
         fails("§2014:14.9.23.2 SR1", "File-name-1 shall be described in a sort-merge file description entry",
               "text-not-in-rule", "SR2")
         and v("§2014:14.9.23.2 SR2", "File-name-1 shall be described in a sort-merge file description entry").ok),
        ("every row of every held catalog is anchored in its transcription (the drift test)",
         all(not b.unanchored for _e, b in held) and any(b.catalog for _e, b in held)),
        ("every designator the suggester can print parses, in every held edition: one grammar (kb/Work PB5446)",
         not (unparsed := _unparsed_suggestions(held))
         or print(f"  {len(unparsed)} unparsed, first: {unparsed[:3]}") is not None),
        ("a sub-item of a restarted list is suggested, parsed and checked at its sub-item (kb/Work PB5446)",
         (got := v("§1985:VII.1.3.5 GR4", q85l)).kind == "text-not-in-rule" and got.suggestion is not None
         and (s := got.suggestion.split(" ", 1)[1]).startswith("GRL2.4") and len(s) > len("GRL2.4")
         and v(got.suggestion, q85l).ok and fails(got.suggestion.split(" ")[0] + " GRL2.4z", q85l, "no-sub-item")),  # citation-audit: example
        ("fires EMPTY-NEEDLE (check)", fails("§2023:7.1", "| | |", "quote-too-short", EMPTY_NEEDLE)),
        # a quotation of symbols alone is the whole text of one symbol-only unit, and nothing else.
        ("a whole row of symbols passes as that row, in 2002 and 2023, whole or as its symbols alone (kb/Work PB6830)",
         v("§2002:13.16.38.5 Table 12 row 4", "+ | | | | |").ok and v("§2002:13.16.38.5 Table 12 row 4", "+").ok
         and v("§2023:13.18.40.6 Table 11 row 4", "| + |  |  |  |  |  |").ok),
        ("a quotation of symbols fails against another row, a clause or a captioned table (kb/Work PB6830)",
         fails("§2002:13.16.38.5 Table 12 row 3", "+", "quote-too-short")
         and fails("§2002:13.16.38.5", "+", "quote-too-short")
         and fails("§2002:13.16.38.5 Table 12", "+", "quote-too-short")),
        ("fires EMPTY-NEEDLE (find)", find(lines, cls, "| + | - |", 2023)[0] == 1),
        ("fires on a table row of two real words", fails("§2023:15.43.4", "| S999 | +999 |", "quote-too-short")),
        # a quotation shorter than MIN_WORDS passes only as the WHOLE text of the one unit it cites.
        ("a whole short table row passes, in every edition (kb/Work PB6803)",
         v("§2002:8.1.2 Table 2 row 2", "Basic digits | 0, 1, ... 9 | digits").ok
         and v("§1985:III.2 Table 7 row 2", "- | minus sign").ok
         and v("§2002:7 Table 2 row 1", "CALL-CONVENTION | Compilation").message.endswith(
             "the text is the whole of Table 2 row 1")
         and v("§2023:7.1 Table 2 row 1", "CALL-CONVENTION | Compilation").message.endswith(
             "the text is the whole of Table 2 row 1")),
        ("a whole short rule passes, its printed label optional (kb/Work PB6803)",
         v("§2023:6.3.4 SR3", "All spaces.").ok and v("§1985:II.6.5.1 GR1", "A GO TO statement.").ok
         and v("§1985:II.6.5.1 GR1", "(1) A GO TO statement.").ok),
        ("a short quotation that is only PART of a short unit fails (kb/Work PB6803)",
         fails("§2002:8.1.2 Table 2 row 2", "Basic digits", "quote-too-short", "not the whole text of Table 2 row 2")
         and fails("§2023:6.3.4 SR3", "spaces", "quote-too-short", "not the whole text of SR3")
         and fails("§1985:II.6.5.1 GR1", "GO TO statement", "quote-too-short")),
        ("a whole short unit cited under ANOTHER unit fails (kb/Work PB6803)",
         fails("§1985:II.6.5.1 GR2", "A GO TO statement.", "quote-too-short")
         and fails("§1985:III.2 Table 7 row 2", "+ | plus sign", "quote-too-short")),
        ("a whole short unit against a clause or a captioned table fails (kb/Work PB6803)",
         fails("§2002:8.1.2", "Basic digits | 0, 1, ... 9 | digits", "quote-too-short", "names")
         and fails("§2002:8.1.2 Table 2", "Basic digits | 0, 1, ... 9 | digits", "quote-too-short")
         and fails("§2023:6.3.4", "All spaces.", "quote-too-short")),
        ("pins 14.9.8.4 1) b)", find(lines, cls, q23, 2023)[1][0].partition("  (")[0].endswith("[printed 1) b)]")),  # citation-audit: example
        ("pins 14.7.7 2) bare (trailing paragraph)",
         find(lines, cls, "The composite of operands is a hypothetical data item", 2023)[1][0].partition("  (")[0].endswith("[printed 2)]")),  # citation-audit: example
        # a letter AFTER a nested `N.` list at its own indent is the list's sibling, not inside it
        ("pins 7.2.3.4 9) d) (letter after a nested list)",
         find(lines, cls, "If no match occurs, the comparison is repeated with each", 2023)[1][0].partition("  (")[0].endswith("[printed 9) d)]")),  # citation-audit: example
        ("pins 12.3.7.3 17) d) (letter after a nested list)",
         find(lines, cls, "Alphabet-name-4 shall not reference an alphabet specified with the LOCALE phrase", 2023)[1][0]
         .partition("  (")[0].endswith("[printed 17) d)]")),  # citation-audit: example
        ("pins 7.2.3.4 9) c) 2. (the nested item keeps its letter)",
         find(lines, cls, "Each operand and operator of a concatenation expression is a separate text-word", 2023)[1][0]
         .partition("  (")[0].endswith("[printed 9) c) 2.]")),  # citation-audit: example
        ("accepts the CORRECTED form (C6), in its clause and its rule",
         v("§2023:14.9.10.4", "The value '62' is placed into the I-O status").ok
         and v("§2023:14.9.10.4 GR15", "The value '62' is placed into the I-O status").ok),
        ("accepts the PRINTED form (C6), in its clause and its rule",
         v("§2023:14.9.10.4", "The valu62' is placed into the I-O status").ok
         and v("§2023:14.9.10.4 GR15", "The valu62' is placed into the I-O status").ok),
        ("accepts the PRINTED form (C12)", v("§2023:14.9.30.4", "whose key value is greater than or equal to the key value in the file position indicator").ok),
        ("fires on a wrong clause, naming the right one",
         fails("§2023:14.9.27.4", "The valu62' is placed into the I-O status", "text-not-in-clause", "§2023:14.9.10.4 GR15")),
        ("--find prints the edition form", find(lines, cls, "equivalent to a literal", 2023)[1][0].startswith("§2023:")),
        ("--find prints the 1985 path in the 1985 style",
         any(o.startswith("§1985:XI.4.4.4 GR6b  [printed (6) b.]  (") for o in find(*load(1985), q85b, 1985)[1])),
        ("every --find hit prints a citation --check accepts for that hit's own text, in every edition",
         all(round_trips(q, e) for q, e in [(q85b, 1985), ("each inherited class upward in the hierarchy", 2002),
                                            ("shall fall within the bounds from integer-1", 2023),
                                            ("equivalent to a literal", 2023)])),
        ("--find --edition 1985 searches the amendments printed with it, citing each hit by its own token, never as a "
         "§1985 page (kb/Work PB5059)",
         (got := find_printed("each table element associated with that subscript position were specified", 1985))[0] == 0
         and any(o.startswith("§1989:") for o in got[1]) and not any(o.startswith("§1985:p.A-") for o in got[1])),  # citation-audit: example
        # unnumbered text (the pending units' cases are planted, above): a paragraph row is cited `p<n>`, and a unit the
        # clause lacks fails.
        # 1985 has no pending unit: the lead-in the 85w mint disposed answers in its clause, its
        # designator resolving, with no pending mark.
        ("a disposed 1985 unit with no row answers in its own lines, never pending",
         (got := v("§1985:IV.4.2.2.1.3 p3", "There are three types of reserved words")).ok
         and PENDING_MARK not in got.message and got.message.endswith("the text is in p3")),
        # a row's extent is its unit's lines, so it never swallows the unit with no row printed after it.
        ("a quotation of a unit with no row is never attributed to the row before it (PB6014's repro)",
         (got := v("§1985:IV.4.2.2.1.3", "There are three types of reserved words")).ok
         and got.message.endswith("it lies in p3") and "p1" not in got.message
         and fails("§1985:IV.4.2.2.1.3 p1", "There are three types of reserved words", "text-not-in-rule",
                   "§1985:IV.4.2.2.1.3 p3")
         and fails("§1985:IV.4.2.2.1.3 p2", "There are three types of reserved words", "text-not-in-rule",
                   "§1985:IV.4.2.2.1.3 p3")),
        ("a numbered rule's extent excludes the unit printed after it (IV.4.3.6 GR3 and p2)",
         fails("§1985:IV.4.3.6 GR3", "If the JUSTIFIED clause is specified for the receiving item", "text-not-in-rule",
               "§1985:IV.4.3.6 p2")
         and v("§1985:IV.4.3.6 p2", "If the JUSTIFIED clause is specified for the receiving item").ok),
        # a numbered list item is cited `item <n>` where no numbered rule holds it, read from the
        # printed list in a clause the catalog segments no unit of (an appendix's list, a printed page), from its unit
        # where one has no row; where a rule holds it, the rule is its one designator.
        ("an appendix's list item: its quotation is held to the item, the item that holds it is named",
         v("§1985:C.2 item 48", "An I-O status value of 9x indicates an implementor-defined condition exists").ok
         and fails("§1985:C.2 item 47", "An I-O status value of 9x indicates an implementor-defined condition exists",
                   "text-not-in-rule", "§1985:C.2 item 48")
         and fails("§1985:C.2 item 88", None, "no-item", "item 1-item 87")),  # citation-audit: example
        ("an item on a printed page is that page's printed item (p.XVII-94 item 14, the REVERSED phrase)",
         v("§1985:p.XVII-94 item 14", "The REVERSED phrase of the OPEN statement is dependent upon").ok
         and fails("§1985:p.XVII-94 item 13", "The REVERSED phrase of the OPEN statement is dependent upon",  # citation-audit: example
                   "text-not-in-rule", "item 14")),
        ("an item unit with no row is held to its unit's lines (III.2 item 3, a restated glossary item)",
         (got := v("§1985:III.2 item 3", None)).ok and "item 3 exists" in got.message
         and fails("§1985:III.2 item 3", "Any other sequence of contiguous COBOL characters except comment lines",  # citation-audit: example
                   "text-not-in-rule", "§1985:III.2 GRL4.3")),
        ("an item a numbered rule holds is that rule's to cite, its path carried (one spelling per printed thing)",
         fails("§1985:VI.6.4.4 item 2", None, "item-is-a-rule", "§1985:VI.6.4.4 SR2")  # citation-audit: example
         and fails("§1985:VIII.1.3.4 item L2.3c", None, "item-is-a-rule", "§1985:VIII.1.3.4 GRL2.3c")  # citation-audit: example
         and v("§1985:VIII.1.3.4 GRL2.3c", "An attempt is made to write beyond the externally defined boundaries").ok),
        ("the canonical designator of an item named loosely, only when one list prints it with that sub-item",
         item_designator(1985, "VIII.1.3.4", 3, ("c",)) == "GRL2.3c" and item_designator(1985, "VIII.1.3.4", 3) is None
         and item_designator(1985, "C.2", 38) == "item 38" and item_designator(1985, "III.2", 3) is None
         and item_designator(1985, "VI.6.4.4", 2) == "SR2"),
        ("an item's sub-item path is checked: one the item prints passes, one it lacks fails naming its peers",
         v("§1985:IX.1.3.4 GRL2.1b", None).ok
         and fails("§1985:C.2 item 48b", None, "no-sub-item", "it has no sub-items")),  # citation-audit: example
        # `Table <n>` is held to the printed caption (text_units.caption_number), never to a sentence that
        # names the table, and a caption below its table (1985) or above it (2023) holds that table.
        ("a table's prose is not its table; a caption below its table holds it (1985 XIII.3.10.7 Table 2)",
         fails("§1985:XIII.3.10.7 Table 2", "points to the appropriate presentation rules for all permissible",
               "text-not-in-rule")
         and v("§1985:XIII.3.10.7 Table 2", "Page Heading Group Presentation Rules").ok),
        ("a boxed 1985 caption is a caption (VI.6.3 Table 1), and the number is the caption's",
         v("§1985:VI.6.3.2.3 Table 1", "Combinations of Conditions, Logical Operators, and Parentheses").ok
         and fails("§1985:XIV.2.2.6 Table 1", None, "no-table")),  # citation-audit: example
        ("a caption above its table holds that table (2023 14.9.27.4 Table 19)",
         v("§2023:14.9.27.4 Table 19", "SHARING WITH NO OTHER EXTEND I-O INPUT OUTPUT Unsuccessful open").ok),
        # a table printed across pages is one table; each "(Continued)" caption holds a
        # part of it (captioned below in 1985, a footnote between, above in 2002 and 2014), and text in no part fails.
        ("a 1985 table continued on later pages holds every part (1989 A.2.4 Table 1, pages A-30 to A-32)",
         v("§1989:A.2.4 Table 1", "STANDARD-DEVIATION N1 N Standard deviation of arguments").ok
         and v("§1989:A.2.4 Table 1", "MEDIAN N1 N Median of arguments").ok
         and fails("§1989:A.2.4 Table 1", "SQRT N1 N Square root of the arguments", "text-not-in-rule")),
        ("an ISO table continued on later pages holds every part (2002 14.5.12.1.5 Table 14, 2014 15.6 Table 22)",
         v("§2002:14.5.12.1.5 Table 14", "EC-VALIDATE-VARYING Fatal VARYING clause expression").ok
         and v("§2014:15.6 Table 22", "INTEGER Num1 Int The greatest integer not greater").ok),
        # the 1985 text numbers tables per module, so a continued caption continues only the table
        # of its number printed right before it, never another Table 1 under the same cited locator (planted text).
        ("a continued caption joins only the table of its number right before it (two Table 1s in sibling clauses, planted)",
         _planted_two_tables_reads() == ("ok", "text-not-in-rule", "ok", "ok")),
        ("a paragraph row is cited p<n>", v("§2023:9.1.16 p6", "the LOCK clause and the UNLOCK statement shall not be "
                                                             "specified").message.endswith("the text is in p6")),
        ("fires on a unit the clause lacks",  # citation-audit: example
         fails("§2023:8.4.2.1 p9", "The same name shall not be used both", "no-unit")),  # citation-audit: example
    ]
    for name, ok in cases:
        print(f"{'PASS' if ok else 'FAIL'}  {name}")
    bad = [n for n, ok in cases if not ok]
    print("SELF-TEST: " + ("FAIL " + str(bad) if bad else "PASS"))
    return 1 if bad else 0


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--check", nargs=2, metavar=("CITATION", "TEXT"),
                    help="assert TEXT appears inside the cited unit (the sub-item, rule, format, table or clause): "
                         "--check \"§2023:14.9.8.4 GR1b\" \"<text>\"; exit 1 naming the part that failed")
    ap.add_argument("--find", metavar="TEXT", help="which region(s) of --edition's transcription contain this text")
    ap.add_argument("--self-test", action="store_true", help="prove each guard fires and stays silent")
    spec_pdf.add_edition_argument(ap)
    args = ap.parse_args()
    if args.self_test:
        return self_test()
    if not (args.find or args.check):
        ap.print_help()
        return 2
    if args.find:
        code, out = find_printed(args.find, args.edition)
    elif any(a == "--edition" or a.startswith("--edition=") for a in sys.argv[1:]):
        print("FAIL: --check takes the edition from the citation (§1985:VI.5.3.2); --edition is --find's")
        return 2
    else:
        try:
            cited = citation.parse(args.check[0])
        except citation.CitationError as e:
            print(f"FAIL: {e}")
            return 1
        code, out = check(cited, args.check[1])
    print("\n".join(out))
    return code


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
