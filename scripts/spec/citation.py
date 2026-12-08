#!/usr/bin/env python3
"""THE ONE CITATION FORMAT FOR EVERY EDITION OF THE COBOL STANDARD, AND ITS ONE PARSER (kb/Work PB4887).

This docstring is the format's specification, and `cite.resolve` is the one checker of a citation's every part against
its edition's transcription and rule catalog (the rule list, ordinal, sub-item path and quotation; kb/Work PB5317), which
`validate` below (the locator alone) is one step of. Every reader of a citation (`cite.py`, `audit_code_citations.py`,
`audit_doc_citations.py`, `fuzz_triage.py`, `work.py`, `where.py`, `phase_b_batch.py`, `docchecks/vcr.py`) parses
through this module and writes no citation regex of its own.

THE FORMAT (owner 2026-11-06; the edition is MANDATORY):

    §<edition>:<locator>[ <rule>]

    §2023:13.18.35.4 GR1     §2002:14.8.4.2 SR2     §1985:VI.5.3.4 GR3     §1985:I.1.5.2     §1985:p.VI-20

| Edition | Document                         | Locator                                                               | Checked against          |
|---------|----------------------------------|-----------------------------------------------------------------------|--------------------------|
| `2023`  | ISO/IEC 1989:2023                | clause number `13.18.35.4`; an annex clause `A.1`, `E.2`               | `specs/ISO_COBOL_2023.md` |
| `2014`  | ISO/IEC 1989:2014                | clause number                                                         | `specs/ISO_COBOL_2014.md` |
| `2002`  | ISO/IEC 1989:2002                | clause number                                                         | `specs/ISO_COBOL_2002.md` |
| `1985`  | ANSI X3.23-1985                  | Roman section, then that section's own paragraph number: `VI.5.3.2` (Section VI, the Nucleus); the section alone `VI`; a printed page with no paragraph `p.VI-20`; an appendix `B`, `B.2.1` | `specs/ANSI_COBOL_1985.md` |
| `1989`  | ANSI X3.23a-1989 (the amendment) | Section A's paragraph `A.2.2`, or a printed page `p.A-20`              | its Amendment 1 in `specs/ANSI_COBOL_1985.md` |
| `1993`  | ANSI X3.23b-1993 (the amendment) | a printed page `p.B-16` (a table of changes: no paragraph of its own)  | its Amendment 2 in `specs/ANSI_COBOL_1985.md` |

- **Rule** (optional, after ONE space): `SR n` | `GR n` | `AR n` | `RV n` | `Format n` | `Table n` (`RULE_KINDS`), a unit
  of unnumbered text `p<n>` | `Table <t> row <r>`, or a numbered list item no rule designator names `item <n>` |
  `item L<m>.<n>` (`ITEM_DESIGNATOR`, its sub-item path glued: `item 3c`). A syntax or general rule is written
  glued (`GR1`, `SR17`), and its sub-item path is glued after the number as the repository has always written it
  (`GR6d.2`, `SR3b`). `render` writes the glued form; `parse` also reads `GR 1`. A rule of a numbered list that restarts
  inside its block names its list: `GRL2.1` is rule 1 of the block's second list (`rule_designator`; the catalog's id
  `-L2.1`), so no two rules of a catalog share a citation (kb/Work PB4969).
- **Disambiguation.** `§` immediately followed by an edition token and a colon is a citation of the standard, and
  nothing else is: the repository's own documents keep their `§` sections ("plan §0", "DESIGN-locale-facility §4.4.3"). A `§` with
  four digits and a colon whose digits are not an edition (`§5000:`) is a MALFORMED citation, never prose. A placeholder
  in angle brackets after the colon (`§2023:<clause>`, the way a document shows the format), an interpolation hole
  (`$"ISO §2023:{clause}"`, the way the compiler composes a diagnostic) and a regex group (`@"§2023:([0-9.]+)"`, the
  way a test reads citations) are templates, not citations.
- **A `§1985:` citation names the standard as amended, and an amendment's own text is cited by its own token**
  (kb/Work PB5059). The transcription applies both amendments in place in the base text (kb/Work PB5045, each change
  marked), so `§1985:VI.5.3.2` names the amended rule wherever an amendment changed it; the 1985 universe ends at the
  first `# AMENDMENT` heading, and what only an amendment prints (Amendment 1's Section A and its pages, Amendment 2's
  pages) is `§1989:` or `§1993:`, never a `§1985:` page (`§1985:p.B-16` named Amendment 2's page and validated). (citation-audit: example)
- **Paragraph numbers restart in each section of the 1985 standard** (VI.5.3 and VII.5.3 are different paragraphs), so
  a 1985 locator always carries its section, and a paragraph the section does not have is refused even when another
  section has it.

A BARE `§N` IS NO CITATION (kb/Work PB4887 phase 2: the tree's 94,513 bare citations of the 2023 standard were
rewritten once into the edition form, and the transition that read the bare form as 2023 is gone). `parse` refuses a
bare `§13.18.35.4 GR1`, naming the edition it lacks; `scan` does not read one unless asked (`bare=True`), which only
the BARE refusal does: `audit_code_citations.py` refuses a bare `§N` that `bare_standard` classifies as a citation
of the 2023 standard, and leaves a document's own section ("plan §0", "DESIGN-locale-facility §4.4.3") alone. The audit reads the
whole repository, the tooling's scripts and their string literals included (kb/Work PB4911).

THE ONE EXEMPTION: THE EXAMPLE MARKER (kb/Work PB4911). A line that shows the refused form ON PURPOSE (this module's
own examples of a bare `§N`, an audit's planted test data, a malformed `§5000:` a self-test feeds a parser) carries the
text `citation-audit: example` (`EXAMPLE_MARKER`), written in that line's comment or, inside a docstring, at the line's
end. The audit reports nothing on a marked line, PHANTOM, CITATION and BARE alike, and reads only that line: the marker
is visible beside the text it excuses, so it cannot rot the way a hand-kept list of exempt lines would. It is the only
exemption; a citation of the standard is written in the edition form, and a document's section names its document.

    parse(text)           a WHOLE citation ("§2023:14.9.8.4 GR1") -> Citation, or CitationError naming the defect
    scan(text)            every citation in free text, left to right (malformed ones carry their `error`)
    render(citation)      the canonical spelling
    validate(citation)    None, or why the locator names nothing in that edition's transcription
    regions(edition)      (locator, title, start, end) of every citable region of that edition's transcription
    universe(edition)     the set of locators `validate` accepts, or None for a parsed-only edition
    bare_standard(...)    whether a bare `§N` in context is a citation of the 2023 standard (the BARE refusal's classifier)
    example(line)         whether `line` carries the example marker (the audit's one exemption)

Run `python scripts/spec/citation.py --self-test` (planted cases for every edition, every locator shape and each
rejection: no edition, an unknown edition, a phantom clause, a 1985 paragraph outside its section).
"""
from __future__ import annotations

import argparse
import dataclasses
import functools
import pathlib
import re
import sys
import tempfile
from collections.abc import Iterator

sys.path.append(str(pathlib.Path(__file__).resolve().parents[1]))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import spec_pdf  # noqa: E402  (scripts/spec: the one table of transcription files, kb/Work PB4815)


@dataclasses.dataclass(frozen=True)
class EditionFormat:
    """One row of the format's edition table: the document the token names and the shape of its locator."""
    document: str
    locator: str        # "clause" (ISO dotted clause numbers), "section" (1985 Roman sections), "own" (an amendment)


#: The edition tokens of the format, newest first. A token is the edition's year as printed on the document.
EDITIONS: dict[int, EditionFormat] = {
    2023: EditionFormat("ISO/IEC 1989:2023", "clause"),
    2014: EditionFormat("ISO/IEC 1989:2014", "clause"),
    2002: EditionFormat("ISO/IEC 1989:2002", "clause"),
    1985: EditionFormat("ANSI X3.23-1985", "section"),
    1989: EditionFormat("ANSI X3.23a-1989", "own"),
    1993: EditionFormat("ANSI X3.23b-1993", "own"),
}

#: An ISO clause number: the body's dotted decimal (14.9.39.4) or an annex's letter-headed form (A.1, E.2, D.2.2.5.1).
#: The trailing `(?![a-z])` keeps a glued RULE PATH out of the number: the repository writes `§2023:13.18.35.4.5b.3` for
#: rule 5 b) 3., and the clause is 13.18.35.4.
_CLAUSE = r"(?:\d+(?:\.\d+)*|[A-Z](?:\.\d+)*)(?![a-z])"
#: A 1985 locator: a printed page `p.VI-20`, a Roman section with its own paragraph number `VI.5.3.2`, an appendix `B.2`.
_SECTION_LOCATOR = r"(?:p\.(?:[IVX]+|[A-F])-\d+|[IVX]+(?:\.\d+)*|[A-F](?:\.\d+)*)(?![a-z])"
_OWN_LOCATOR = r"(?:p\.)?[A-Z0-9]+(?:[.-][A-Z0-9]+)*(?![a-z])"
_LOCATOR = {"clause": re.compile(_CLAUSE + r"\Z"), "section": re.compile(_SECTION_LOCATOR + r"\Z"),
            "own": re.compile(_OWN_LOCATOR + r"\Z")}

#: The NUMBERED RULE KINDS a citation's rule names, each the abbreviation of a rule block the standards head: a syntax
#: rule and a general rule, and an intrinsic function's argument rule and returned-value rule (§2023:15.10.3 AR1; Amendment
#: 1's Section A, §1989:A.2.5.3 AR1). The rule catalogs of both editions write their rows' citations with them
#: (extract_rule_catalog.KINDS, the one kind table of both), so a catalog row's citation parses (kb/Work PB4886).
RULE_KINDS = ("SR", "GR", "AR", "RV")
#: A numbered rule's kind and ordinal (`GR6d.2` -> GR, 6): `_rule` canonicalizes its spelling with it (`GR 1` -> `GR1`);
#: `cite.DESIGNATOR` is the checker's reading of the whole designator, its sub-item path included.
NUMBERED_RULE = re.compile(rf"({'|'.join(RULE_KINDS)}) ?(\d+)")
#: The rule designator, after one space. Its glued sub-item path is `[a-z0-9.]` ending in a letter or digit, so a
#: sentence's full stop is never part of it.
#: A rule of a RESTARTED NUMBERED LIST inside its block names its list: `GRL2.1` is rule 1 of the block's second list
#: (kb/Work PB4969), where `GR1` is rule 1 of the first. The catalog's ids write it `-L2.1` (DESIGN-spec-conformance-review.md
#: §2); `rule_designator` is the one writer of the citation form.
SUBLIST_RULE = re.compile(rf"({'|'.join(RULE_KINDS)}) ?L(\d+)\.(\d+)")
#: ⛔ THE ONE GRAMMAR OF A TABLE'S PRINTED NUMBER: a body table's `12`, an annex table's `A.1` (§2002:A.1.2.4's caption
#: "Table A.1 — Communication status key conditions"; kb/Work PB5456). The caption reader (`text_units.CAPTION`), the
#: segmentation's unit labels (`T12.2`, `TA.1.3`), the checker's `Table n` and this parser all read it here, so a table
#: its annex numbers is never a paragraph to one reader and a table to another.
TABLE_NUMBER = r"(?:[A-Z]\.)?\d+"
#: A UNIT OF UNNUMBERED TEXT (kb/Work PB5449, decision PB5448 point 5) is cited by its own designator: a margin paragraph
#: `p<n>` (`§2023:8.4.2.1 p3`), a body row of a table `Table <t> row <r>` (`§2023:14.5.1 Table 12 row 2`, written before
#: `Table <t>`, the whole table, so a scan takes the longer form).
UNIT_RULE = rf"p\d+|Table {TABLE_NUMBER} row \d+"
#: A NUMBERED ITEM OF A LIST THE CLAUSE PRINTS that no rule designator names (kb/Work PB5449 item 4): `item <n>`, the
#: item of a later list `item L<m>.<n>` (as `GRL2.1` names a restarted rule list; decision PB5448's `L<m>.<n>` labels),
#: then the glued sub-item path of the numbered rule's grammar (`item 3c`, `item L2.3c`, `item 4d.2`). It names an
#: item the catalog holds as no rule: an appendix's list's (`§1985:C.2 item 48`), an item unit with no row (the
#: glossary's `§1985:III.2 item 3`, disposed `restates`), a list on a printed page's (`§1985:p.XVII-94 item 14`). An item the
#: catalog holds as a numbered rule (a rule block's, or an item row minted as one, `§1985:VI.6.4.4 SR2`) is cited by
#: that rule's designator, ONE spelling per printed thing: `cite.resolve` refuses `item <n>` there and names the rule.
ITEM_DESIGNATOR = r"item (?:L(?P<ilist>\d+)\.)?(?P<item>\d+)(?P<ipath>(?:\.?(?:[a-z]|\d+))*)"
#: ⛔ THE ONE GRAMMAR OF A NUMBERED RULE DESIGNATOR (kb/Work PB5446): its kind, then the restarted list it names
#: (`GRL2.4`) or its ordinal (`GR6`), then its glued SUB-ITEM PATH, letters and numbers, each optionally after a `.`
#: (`GR6c`, `GR6d.2`, `GR3a1`, `GRL2.4d.1`). A path that opens with a number takes its `.` (`GR6.1`, never `GR61`;
#: `cite.render_path`). The parser here (`RULE`), the checker's reading of its parts (`cite.DESIGNATOR`) and the writer
#: of a suggestion (`cite.RuleBook.where`: a designator and `render_path`) are this one pattern, so a designator the
#: checker suggests is one the parser reads: they disagreed until PB5446 (`GRL2.4d.1` was suggested and refused, the
#: parser taking a sub-item path only after a plain ordinal). Its groups are named for `cite.DESIGNATOR`; `RULE` embeds
#: it unnamed (`_unnamed`), being itself embedded in larger patterns.
NUMBERED_DESIGNATOR = (rf"(?P<kind>{'|'.join(RULE_KINDS)}) ?(?:L(?P<list>\d+)\.(?P<lord>\d+)|(?P<n>\d+))"
                       r"(?P<path>(?:\.?(?:[a-z]|\d+))*)")


def _unnamed(pattern: str) -> str:
    """`pattern` with each named group made a non-capturing one, to embed it beside other named groups."""
    return re.sub(r"\(\?P<\w+>", "(?:", pattern)


RULE = rf"(?:{_unnamed(NUMBERED_DESIGNATOR)}|Format \d+|{UNIT_RULE}|{_unnamed(ITEM_DESIGNATOR)}|Table {TABLE_NUMBER})"
_RULE = re.compile(RULE + r"\Z")

#: THE ONE CITATION PATTERN. `edition`/`locator` are the edition form (the locator read loosely here, and per edition
#: by `parse`); `bare` is a `§` with no edition before a clause-shaped number (`§13.16`, `§ 14.9.39.4`, an annex
#: clause `§A.1`), which is no citation: only the BARE refusal reads it (`scan(..., bare=True)`). A caller that embeds a citation in a larger pattern embeds THIS string (its group
#: `cite` spans the citation) and reads the match with `from_match`.
PATTERN = (r"(?P<cite>§(?:(?P<edition>\d{4}):(?![<{(])(?P<locator>p\.[A-Z]+-\d+|[A-Z0-9]+(?:\.[A-Z0-9]+)*(?![a-z]))?"
           r"|\s?(?P<bare>(?:\d+|[A-Z])(?:\.\d+)+)(?![a-z]|\.[A-Z])))")
_SCAN = re.compile(PATTERN + r"(?: (?P<rule>" + RULE + r"))?")
#: ⛔ THE NON-CANONICAL DESIGNATOR SPELLINGS (kb/Work PB4976, PB6000). `scan` reads a citation's rule only in the one
#: grammar, so a designator written another way stands after the citation UNREAD: `§2023:14.9.8.4 GR1 b)` is read as (citation-audit: example)
#: GR1 and its sub-item is checked by nothing, `§2023:14.7.8 rule 2` and `§2023:9.1.13.6 item 1` as the bare clause. (citation-audit: example)
#: `loose_designator` finds them; the citations audit refuses each (RESOLVE's `designator-not-canonical`).
#: A sub-item path written spaced after a numbered rule, the way the standard PRINTS its labels. The levels ALTERNATE:
#: a rule's items are lettered (`b)`), theirs numbered (`2.`, the tree also writes `2)`), theirs lettered (`b.`); so a
#: path opens with a letter, and a label of the same kind as the one before it is a SIBLING (`a) b)`: items a and b),
#: never a level, as a number right after a rule (`37) 39)`) is another rule. A level after the first is read with or
#: without its space (`SR12 a)2.`, `GR22 d)2.a.`, kb/Work PB6035): read only with the space, the canonicalizer glued
#: `SR12 a)` and left the `2.` attached, writing `SR12a2.`.
SPACED_PATH = re.compile(r" [a-z]\)(?: ?\d{1,2}(?:\)|\.(?=[\s),;:a-z]|$))(?: ?[a-z](?:\)|\.(?=[\s),;:]|$)))?)?")
#: A designator whose sub-item path glues a number straight after a letter (`SR12a2`, `GR22d2.a`): `cite.render_path`
#: writes a `.` before every level after the first (`SR12a.2`), so this spelling is not canonical (kb/Work PB6035 (d)).
GLUED_NUMBER = re.compile(rf"(?P<base>(?:{'|'.join(RULE_KINDS)})(?:L\d+\.)?\d+)(?P<path>[a-z]\d.*)\Z")
#: What, right after a spaced path or a bare rule label, makes the spelling a LIST rather than one designator: another
#: label of the same shape (`a) b)`, `37) 39)`) or a range or conjunction of them (`a)/c)`, `a)-c)`, `3) and 5)`).
_LISTED = re.compile(r"(?: (?:and|or|to|through) |\s?[/,–-]\s?| )\(?(?:[a-z]|\d{1,2})\)"
                     r"|,? (?:and|or|to|through) \d|\s?[/–-]\s?\d|, \d{1,2}(?:[,;)]| (?:and|or)\b)")
#: A rule or list item named in words, or by a bare printed label, after a citation that names no rule: `rule 2`,
#: `rules 3`, `<x> phrase rule 1`, `item 1`, `item (1)`, a bare `1)`; or the abbreviation `r<n>` with its glued
#: sub-item path (`r3d`, `r4b.2`: kb/Work PB4976's `§2023:11.9.11.2 r3d`, some 3,300 sites the audit did not read). (citation-audit: example)
LOOSE_RULE = re.compile(r" (?:items? \(?(?P<item>\d+)\)?|(?:[A-Za-z-]+ phrase )?rules? (?P<word>\d+)|(?P<label>\d{1,2})\)"
                        r"|r(?P<abbr>\d+)(?P<abbrpath>(?:\.?(?:[a-z]|\d+))*))(?![\w.])")
#: An item designator (ITEM_DESIGNATOR), its parts named.
_ITEM = re.compile(ITEM_DESIGNATOR)


@dataclasses.dataclass(frozen=True)
class Loose:
    """A designator in no form `scan` reads, written after the citation `cited`: the text it spans (`written`, the
    citation included, ending at `end`), the rule ordinal it names when it names one by number (`rule 2`, a bare `2)`),
    and the sub-item path it writes spaced (`b) 2)` -> ('b', '2'))."""
    cited: Citation
    written: str
    end: int
    ordinal: int | None
    path: tuple[str, ...]
    #: A list of designators follows (`a) b)`, `a)/c)`, `37) 39)`): one canonical form cannot say it (`_LISTED`).
    listed: bool = False
    #: The ordinal names a list ITEM (`item (3)`, `items 9`), never a rule (`rule 3`): `cite.item_designator` says
    #: what designates it.
    item: bool = False

    def glued(self, designator: str) -> str:
        """The canonical citation: `designator` (the citation's own rule, or the one the ordinal names) with the path glued."""
        tail = ("." if self.path and self.path[0].isdigit() else "") + ".".join(self.path)
        return render(dataclasses.replace(self.cited, rule=designator + tail))


def loose_designator(text: str, c: Citation) -> Loose | None:
    """The designator in no form `scan` reads that follows the citation `c` found in `text`, else None: a spaced sub-item
    path after a numbered rule or an item (`GR3 c) 2)`, glued `GR3c.2`; `item 3 c)`, glued `item 3c`), or, after a
    citation that names no rule, a rule named in words or by its bare printed label (`rule 2`, `2)`, then any spaced
    path) or a list item in a spelling the grammar does not read (`item (3)`, `items 9 and 10`). Which kind of rule an
    ordinal is, is the rule catalog's to say (`cite.designator_of`), and what designates an item `cite.item_designator`."""
    if c.error or c.bare or c.edition is None:
        return None
    if c.rule:
        if (g := GLUED_NUMBER.match(c.rule)) is not None:
            return Loose(dataclasses.replace(c, rule=g["base"]), text[c.start:c.end], c.end, None,
                         tuple(re.findall(r"[a-z]|\d+", g["path"])))
        if (NUMBERED_RULE.match(c.rule) or _ITEM.match(c.rule)) and (m := SPACED_PATH.match(text, c.end)):
            return Loose(c, text[c.start:m.end()], m.end(), None, tuple(re.findall(r"[a-z]|\d+", m.group(0))),
                         _LISTED.match(text, m.end()) is not None)
        return None
    if (m := LOOSE_RULE.match(text, c.end)) is None:
        return None
    end, path = m.end(), tuple(re.findall(r"[a-z]|\d+", m["abbrpath"] or ""))
    if not path and (p := SPACED_PATH.match(text, end)):
        end, path = p.end(), tuple(re.findall(r"[a-z]|\d+", p.group(0)))
    ordinal = int(m["item"] or m["word"] or m["label"] or m["abbr"])
    plural = re.match(r" (?:items|(?:[A-Za-z-]+ phrase )?rules) ", text[c.end:]) is not None  # `rules 3 and 5`: several
    return Loose(c, text[c.start:end], end, ordinal, path, plural or _LISTED.match(text, end) is not None,
                 m["item"] is not None)


#: A WHOLE citation, as `cite.py --check` takes it.
_WHOLE = re.compile(r"§(?P<edition>\d{4}):(?P<locator>\S+?)(?: (?P<rule>.+))?")
#: A clause number written without its edition (`§14.9.8`, `14.9.8 GR1`): `parse` refuses it, naming the edition form.
_NO_EDITION = re.compile(r"§?\s?(?P<clause>" + _CLAUSE + r")(?: .+)?")


class CitationError(ValueError):
    """A string that is not a citation in the format, with the reason."""


@dataclasses.dataclass(frozen=True)
class Citation:
    """One citation: its edition, locator and rule, where it was found, and why it is malformed (None when it is not)."""
    edition: int | None
    locator: str
    rule: str | None = None
    start: int = 0
    end: int = 0
    bare: bool = False          # written without the edition: no citation, read only by `scan(..., bare=True)`
    error: str | None = None    # set by `scan` for a malformed citation; `parse` raises it instead

    @property
    def clause(self) -> str:
        """The locator: for an ISO edition it IS the clause number."""
        return self.locator


def _rule(raw: str | None) -> str | None:
    """The rule designator in its canonical spelling (`GR 1` -> `GR1`), or CitationError. A sub-list designator
    (`GRL2.1`) is read in every edition: the ISO catalogs restart a numbered list inside a block too (§2023:9.3.6
    restarts its list for the method resolution steps, the first of them §2023:9.3.6 GRL2.1), and `cite.resolve` checks
    the list and the ordinal it names against the catalog (kb/Work PB5317; until then an ISO citation refused the form
    because the checker read only the ordinal)."""
    if raw is None:
        return None
    raw = raw.strip()
    if not _RULE.match(raw):
        raise CitationError(f"{raw!r} is not a rule designator: write SR n, GR n, AR n or RV n (its sub-item path "
                            "glued: GR6d.2), Format n, Table n, a unit of unnumbered text: p<n>, Table <t> row <r>, or a list "
                            "item: item <n>, item L<m>.<n> (its sub-item path glued: item 3c)")
    return (SUBLIST_RULE.sub(r"\1L\2.\3", raw, count=1) if SUBLIST_RULE.match(raw)
            else NUMBERED_RULE.sub(r"\1\2", raw, count=1))


def rule_designator(kind: str, n: int, sublist: int = 1) -> str:
    """The designator of rule `n` of a block's `sublist`-th numbered list: `GR1` in the first list, `GRL2.1` in the
    second (kb/Work PB4969: a citation names ONE rule, and the first list's `GR1` must not also name the second's)."""
    return f"{kind}{n}" if sublist == 1 else f"{kind}L{sublist}.{n}"


def _edition_locator(token: str, locator: str | None) -> tuple[int, str]:
    edition = int(token)
    if edition not in EDITIONS:
        raise CitationError(f"§{token}: is not an edition of the standard; the editions are "
                            + ", ".join(map(str, EDITIONS)))
    shape = EDITIONS[edition].locator
    if not locator:
        raise CitationError(f"§{token}: carries no locator")
    if not _LOCATOR[shape].match(locator):
        raise CitationError(f"{locator!r} is not a {edition} locator: " + {
            "clause": "an ISO edition is cited by clause number (13.18.35.4, A.1)",
            "section": "a 1985 locator is a Roman section and its own paragraph (VI.5.3.2), the section (VI), "
                       "a printed page (p.VI-20) or an appendix (B.2)",
            "own": "an amendment is cited by its own paragraph (Amendment 1: A.2.2) or its printed page (p.A-20, p.B-16)"}[shape])
    return edition, locator


def parse(text: str) -> Citation:
    """A WHOLE citation: `§2023:14.9.8.4 GR1`. Raises CitationError naming the defect (no edition, an unknown edition,
    a locator of the wrong shape for its edition, a malformed rule)."""
    text = text.strip()
    if m := _WHOLE.fullmatch(text):
        edition, locator = _edition_locator(m["edition"], m["locator"])
        return Citation(edition, locator, _rule(m["rule"]), 0, len(text))
    if m := _NO_EDITION.fullmatch(text):
        raise CitationError(f"{text!r} carries no edition: write §<edition>:<locator>[ <rule>], the edition mandatory "
                            f"(§2023:{m['clause']} for ISO/IEC 1989:2023, §1985:VI.5.3.2 for ANSI X3.23-1985)")
    raise CitationError(f"{text!r} is not a citation: write §<edition>:<locator>[ <rule>], the edition mandatory "
                        "(§2023:13.18.35.4 GR1, §1985:VI.5.3.4 GR3)")


def from_match(m: re.Match, bare: bool = False) -> Citation | None:
    """The citation a match of `PATTERN` (alone or embedded in a caller's larger pattern) found: malformed ones carry
    their `error`; a bare `§N` is no citation and is None, unless `bare` asks for it (the BARE refusal), when it is
    returned as the 2023 clause it would name, marked `bare=True`."""
    rule = m.groupdict().get("rule")
    start, end = m.start("cite"), (m.end("rule") if rule else m.end("cite"))
    if m["bare"] is not None:
        if not bare:
            return None
        return Citation(2023, m["bare"], rule and _rule(rule), start, end, bare=True)
    try:
        edition, locator = _edition_locator(m["edition"], m["locator"])
        return Citation(edition, locator, rule and _rule(rule), start, end)
    except CitationError as e:
        return Citation(int(m["edition"]), m["locator"] or "", None, start, end, error=str(e))


def scan(text: str, bare: bool = False) -> Iterator[Citation]:
    """Every citation in `text`, left to right. A malformed edition-form citation is yielded with its `error` set,
    so a reader can refuse it; a bare `§N` is yielded (as 2023, `bare=True`) only when `bare` is True."""
    for m in _SCAN.finditer(text):
        if (c := from_match(m, bare)) is not None:
            yield c


#: What may stand between two designators of ONE chain (`GR4/GR6/GR9`, `GR3, GR5`, `SR1 and SR2`) and the next designator,
#: which must name its kind: a bare number after a comma (`GR6, 2 of them`) is prose.
_CHAIN = re.compile(r"\s*(?:[/,;&–—-]|\band\b|\bor\b)\s*(?P<rule>(?:SR|GR|AR|RV) ?\d{1,3}(?:[a-z](?![a-z]))?)(?!\d|\.\d)")


def chain(text: str, c: Citation) -> Iterator[Citation]:
    """The citations a rule chain after `c` writes in the one breath: `§2023:14.9.25.4 GR6/GR7` cites GR6 and (of the
    same clause) GR7. `scan` reads the first designator; a later one of the SAME kind is a citation of the same clause,
    and a citation audit that read only the first left every other number of a chain unchecked (kb/Work PB5318: the
    ordinal family that read them was retired once `cite.resolve` became the one reader). A designator of ANOTHER kind
    (`SR17 / GR3`) lives in another subclause of the statement, so it is not attributed to this clause."""
    if c.error or c.bare or c.edition is None or not c.rule or (kind := NUMBERED_RULE.match(c.rule)) is None:
        return
    at = c.end
    while (m := _CHAIN.match(text, at)) is not None:
        rule = _rule(m["rule"])
        if rule is None or not rule.startswith(kind[1]):
            return
        yield Citation(c.edition, c.locator, rule, m.start("rule"), m.end("rule"))
        at = m.end()


#: The mark of a citation of the 2023 standard, just left of its clause number. The 2023-only checks (the rule-ordinal
#: family, a dossier's clause search) embed it.
MARK_2023 = r"§2023:"
#: A lookbehind refusing a clause number that belongs to ANOTHER edition's citation (`§2002:14.8.4`): the 2023-only
#: checks that also read a clause number written without its `§` (`(ISO 14.9.39 Format 10 GR18)`) embed it, so a
#: citation of 2002 is never measured against the 2023 standard's rules.
NOT_ANOTHER_EDITION = "".join(rf"(?<!§{e}:)" for e in EDITIONS if e != 2023)


def clause_pattern(clause: str) -> str:
    """The pattern of a citation of exactly `clause` of the 2023 standard, or of one of its subclauses (a following
    digit is refused, so §2023:14.9.2 never matches §2023:14.9.27). `where.py` and `phase_b_batch.py` search with it."""
    return MARK_2023 + re.escape(clause) + r"(?![0-9])"


def render(c: Citation) -> str:
    """The canonical spelling of `c`: always the edition form."""
    if c.edition is None:
        raise CitationError(f"{c.locator!r} carries no edition")
    return f"§{c.edition}:{c.locator}" + (f" {c.rule}" if c.rule else "")


# ── VALIDATION AGAINST EACH EDITION'S TRANSCRIPTION ──────────────────────────────────────────────────────────────────

#: An ISO transcription's clause heading. The TITLE is optional: all 178 headings of clause 3 (Terms and definitions)
#: are a bare number, the term itself being the bold line beneath. The annex alternative needs a dot segment, which is
#: what keeps the annex TITLE headings ("## Annex A") out.
ISO_HEADING = re.compile(r"^#{2,6}\s+([0-9]+(?:\.[0-9]+)*|[A-Z](?:\.[0-9]+)+)(?:\s+(.*?))?\s*$")
#: An annex's TITLE heading (`## Annex A`, `### Annex A (normative) Communications facility`): the region of the annex
#: itself, cited by its letter (`§2002:A`).
ANNEX_TITLE = re.compile(r"^#{1,6}\s+Annex\s+([A-Z])\b(?:\s+(.*?))?\s*$")
#: The 1985 transcription (kb/Work PB4816; reconciled against the page, PB4850) marks a section with a `SECTION <roman>:` heading,
#: an appendix with `APPENDIX <letter>:`, a paragraph with a numbered heading (`### 5.3.2 General Format`, `## 1. <u>…`)
#: or, where the transcription did not head it, a line opening with the number and a capitalised title, and the end of
#: each printed page with its folio alone on a line (`VI-20`).
#: `SECTION A: INTRINSIC FUNCTION MODULE` is Amendment 1 (ANSI X3.23a-1989), cited `§1989:`: it ends the 1985 sections.
#: So does each amendment's own part heading (`# AMENDMENT 1: ...`, the assembly's PARTS): the pages between it and Section A
#: are Amendment 1's front matter and its Addendum 1, whose numbered paragraphs (`8. INTRINSIC FUNCTION FACILITY`) are
#: no paragraph of Section XVIII, the Index.
#: The markup that may open a 1985 heading or paragraph line: an underline, bold, and the side of a level-2 box (`║`,
#: the Preface's notation note; kb/Work PB4850). None of it is part of the number the line carries.
MARK_85 = rf"(?:<u>|\*\*|{spec_pdf.BOX_SIDE})*"
SECTION_85 = re.compile(rf"^#{{1,2}}\s+{MARK_85}SECTION ([IVX]+|[A-Z]):")
AMENDMENT_85 = re.compile(r"^#\s+AMENDMENT \d+:")
APPENDIX_85 = re.compile(rf"^#{{1,6}}\s+{MARK_85}APPENDIX ([A-F]):")
PARAGRAPH_85 = re.compile(rf"^(?:#{{1,6}}\s+{MARK_85}(\d+(?:\.\d+)*)\.?(?:\s|<)|{MARK_85}(\d+(?:\.\d+)+)\s+[A-Z])")
FOLIO_85 = re.compile(r"^((?:[IVX]+|[A-F])-\d+)\s*$")
#: The Roman sections ANSI X3.23-1985 has (I Introductory information ... XVIII Index).
SECTIONS_85 = ("I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI", "XII", "XIII", "XIV", "XV", "XVI",
               "XVII", "XVIII")


#: An amendment is printed inside the 1985 transcription, so its token is read from that file.
SOURCE_EDITION = {1989: 1985, 1993: 1985}


def printed_with(edition: int) -> tuple[int, ...]:
    """The edition tokens whose text `edition`'s transcription prints: the edition, then each amendment printed after it
    (1985 -> 1985, 1989, 1993). `cite.py --find` searches them all, each hit cited by its own token (kb/Work PB5059)."""
    source = SOURCE_EDITION.get(edition, edition)
    return (source, *sorted(e for e, s in SOURCE_EDITION.items() if s == source))


def transcription(edition: int, repo: pathlib.Path = spec_pdf.REPO) -> pathlib.Path | None:
    """The transcription `validate` checks `edition` against, or None while the edition is parsed only."""
    edition = SOURCE_EDITION.get(edition, edition)
    if edition not in spec_pdf.EDITIONS:
        return None
    path = spec_pdf.markdown(edition, repo)
    return path if path.is_file() else None


def iso_regions(lines: list[str]):
    """(clause, title, start, end) of every clause heading of an ISO transcription, in order. An annex's title heading
    opens the annex's own region (`A`), so the annex's text before its first clause is no part of the clause above it
    (kb/Work PB5256: the preamble of 2002's Annex A, the communications facility, read as §2002:16.1.2.1's)."""
    heads = [(m.group(1), m.group(2) or "", i) for i, l in enumerate(lines)
             if (m := ISO_HEADING.match(l)) or (m := ANNEX_TITLE.match(l))]
    return [(n, t, s, heads[k + 1][2] if k + 1 < len(heads) else len(lines)) for k, (n, t, s) in enumerate(heads)]


def regions_1985(lines: list[str], start: int = 0, end: int | None = None, sections: tuple[str, ...] = SECTIONS_85):
    """Every citable region of the 1985 transcription (or, with `start`/`end`, of the lines of one amendment printed
    in it, whose own lettered sections are `sections`: `amendment_regions`). A section's paragraph runs to the next paragraph of the SAME
    section (its region nests nothing: `VI.5.3` ends where `VI.5.3.1` begins, the clause-region convention of the ISO
    transcription); a section or an appendix runs to the next one; a printed page runs from the page break above its
    folio to the folio. A page the scan prints twice (SCAN_REPEAT_85) is no region: the first copy is the one cited. A
    reconstruction of printed pages the scan lacks (cite.RECONSTRUCTED, kb/Work PB4952) is read as text: its headings
    open their regions, and `cite.py --check` marks a quotation it finds there."""
    end = len(lines) if end is None else end
    out = []
    owner, owner_start, para, para_start, title, page_start = None, 0, None, 0, "", start
    repeat = False

    def close_para(at: int) -> None:
        if owner and para:
            out.append((f"{owner}.{para}", title, para_start, at))

    for i in range(start, end):
        line = lines[i]
        if spec_pdf.PAGE_HEADING.match(line):
            if repeat:
                para_start = i            # the paragraph the repeat interrupted resumes here, a region of its own
            page_start, repeat = i, False
        elif SCAN_REPEAT_85.match(line):
            if para_start != page_start:  # (a paragraph resumed at this page's top holds nothing yet: no region)
                close_para(i)
            repeat = True
        if repeat:
            continue
        if (f := FOLIO_85.match(line)) is not None:
            out.append((f"p.{f.group(1)}", "", page_start, i + 1))
            continue
        if AMENDMENT_85.match(line):
            close_para(i)
            if owner:
                out.append((owner, "", owner_start, i))
            owner, para = None, None
            if i > start:
                # ⛔ THE STANDARD ENDS AT THE FIRST AMENDMENT (kb/Work PB5059). Each amendment's lines are its own
                # edition's (`amendment_regions`, cited `§1989:` and `§1993:`), so the 1985 universe holds none of its
                # folios: `§1985:p.B-16` named Amendment 2's page and validated. An amendment opens at `start` itself. (citation-audit: example)
                return out
            continue
        head = SECTION_85.match(line) or APPENDIX_85.match(line)
        if head is not None:
            name = head.group(1)
            if SECTION_85.match(line) and name not in sections:
                name = None                       # an amendment's lettered section: not a 1985 locator
            if name != owner:
                close_para(i)
                if owner:
                    out.append((owner, "", owner_start, i))
                owner, owner_start, para = name, i, None
            continue
        if owner and (p := PARAGRAPH_85.match(line)) is not None:
            close_para(i)
            para, para_start, title = (p.group(1) or p.group(2)), i, line.lstrip("#* ").strip()
    close_para(end)
    if owner:
        out.append((owner, "", owner_start, end))
    return out


#: The amendments the 1985 transcription prints after the standard, each under its own `# AMENDMENT n:` heading, and
#: the edition token that cites it (`§1989:A.2.2`, `§1993:p.B-16`). Amendment 1 adds one lettered section, A; Amendment 2
#: is a table of changes with no section of its own, so it is cited by its printed pages only (kb/Work PB5043).
AMENDMENT_EDITIONS = {1989: (1, ("A",)), 1993: (2, ())}


def amendment_regions(lines: list[str], edition: int):
    """The citable regions of the amendment `edition` names (`AMENDMENT_EDITIONS`): `regions_1985` read over that
    amendment's lines alone, so a page `p.A-20` of Amendment 1 is no page of the standard's Appendix A. Empty when the
    transcription carries no such amendment."""
    number, sections = AMENDMENT_EDITIONS[edition]
    heads = [i for i, l in enumerate(lines) if AMENDMENT_85.match(l)]
    mine = [i for i in heads if lines[i].startswith(f"# AMENDMENT {number}:")]
    if not mine:
        return []
    following = [i for i in heads if i > mine[0]]
    return regions_1985(lines, mine[0], following[0] if following else len(lines), sections)


@functools.lru_cache(maxsize=None)
def _loaded(edition: int, repo: pathlib.Path) -> tuple[tuple[str, ...], tuple[tuple[str, str, int, int], ...]] | None:
    path = transcription(edition, repo)
    if path is None:
        return None
    lines = path.read_text(encoding="utf-8").splitlines()
    shape = EDITIONS[edition].locator
    found = (regions_1985(lines) if shape == "section" else
             amendment_regions(lines, edition) if shape == "own" else iso_regions(lines))
    return tuple(lines), tuple(found)


def regions(edition: int, repo: pathlib.Path = spec_pdf.REPO):
    """`(lines, [(locator, title, start, end), …])` of `edition`'s transcription, or None while it is parsed only.
    A locator may own several regions (a 1985 section the transcription heads twice); a reader searches them all."""
    loaded = _loaded(edition, repo)
    return None if loaded is None else (list(loaded[0]), list(loaded[1]))


@functools.lru_cache(maxsize=None)
def universe(edition: int, repo: pathlib.Path = spec_pdf.REPO) -> frozenset[str] | None:
    """Every locator `validate` accepts for `edition`, or None while the edition is parsed only."""
    loaded = _loaded(edition, repo)
    return None if loaded is None else frozenset(r[0] for r in loaded[1])


@functools.lru_cache(maxsize=None)
def page_texts(edition: int, repo: pathlib.Path = spec_pdf.REPO) -> dict[str, tuple[str, ...]]:
    """The text of every printed page `edition`'s transcription keeps as a region (`p.VI-13`: the 1985 folios), by
    locator, one text per region; empty for an edition cited by clause. The dispositions audit reads it to resolve a
    1985 pointer ("See page VI-13, The SPECIAL-NAMES Paragraph.") to what that page prints (kb/Work PB5998)."""
    loaded = _loaded(edition, repo)
    out: dict[str, list[str]] = {}
    for locator, _title, start, end in (loaded[1] if loaded else ()):
        if locator.startswith("p."):
            out.setdefault(locator, []).append("\n".join(loaded[0][start:end]))
    return {k: tuple(v) for k, v in out.items()}


def validate(c: Citation, repo: pathlib.Path = spec_pdf.REPO) -> str | None:
    """None when `c` names a region of its edition's transcription (or the edition is parsed only), else why not."""
    if c.error:
        return c.error
    known = universe(c.edition, repo)
    if known is None or c.locator in known:
        return None
    if EDITIONS[c.edition].locator == "section" and "." in c.locator and not c.locator.startswith("p."):
        section, para = c.locator.split(".", 1)
        elsewhere = sorted(k for k in known if k.split(".", 1)[-1] == para and k.split(".", 1)[0] != section)
        return (f"Section {section} of the {c.edition} standard has no paragraph {para}"
                + (f" (paragraph numbers restart in each section: {', '.join(elsewhere[:4])} exist)" if elsewhere else ""))
    return f"the {c.edition} standard has no {'clause' if EDITIONS[c.edition].locator == 'clause' else 'locator'} {c.locator}"


# ── THE BARE FORM'S CLASSIFIER (the BARE refusal's) ──────────────────────────────────────────────────────────────────

#: ⛔ A BARE `§` IS NOT ALWAYS A CITATION OF THE STANDARD. The repository's docs and comments also point at THEIR OWN
#: sections ("DESIGN-locale-facility §4.4.3", "ADR §1.2.1 guardrail 1", "plan §0", and a kb/Work site's
#: "`docs/VERSION_CHANGE_REFERENCE.md` (§4.2)", a Markdown file named just before). This screen says "the `§` just right
#: of a document's name is that document's section". Other EDITIONS of COBOL are not in it: they carry their own edition
#: token (`§1985:VI.5.3.2`), and a free-text "COBOL-85 §4.3.3" names its edition beside a number that is no citation.
#: ⛔ THE NAME IS A WHOLE NAME AND IT STANDS RIGHT AGAINST THE `§` (kb/Work PB4887 review R1-1). The first screen matched
#: its names as case-blind SUBSTRINGS anywhere in the 45 characters left of the `§`, so "the EVALUATE statement
#: (§14.9.13)", "evaluated per §8.8.1.5", "statement designated archaic | §F.1", "ReadRandom … owns the §9.1.13" and "a (citation-audit: example)
#: capacity of its own (§8.5.1.9.2)" were all a document's section. That screen called 2,658 bare citations a (citation-audit: example)
#: document's own section; this one agrees on 1,400 of them, so about 1,258 were genuine citations of the standard
#: that the one-time rewrite would have left bare and the BARE refusal would never have seen (review R2-1: 2,658 is
#: the old screen's total, not its genuine part). Now a name is a whole token (a Markdown
#: file, a design document's identifier, one of the repository's named documents, or a prose "the design's"), and
#: between it and the `§` stand only punctuation, a possessive, the word "section", or the earlier members of a list of
#: its sections ("DESIGN-x §4.6, §4.7"). The standard's own transcription is not a document of the repository: "in (citation-audit: example)
#: specs/ISO_COBOL_2023.md §8.7.5.2" cites the standard. (citation-audit: example)
_DOCUMENT_NAME = r"""(?:
      (?<![\w./-])(?![\w./-]*ISO_COBOL_2023\.md)[\w./-]*\w\.md(?!\w)        # a Markdown file: docs/X.md, DESIGN-x.md
    | \b(?:DESIGN|SURVEY|CRITIQUE|EVAL|PHASE|PIPELINE|PLAN)-\w[\w.-]*\w       # a design document's identifier
    | (?i:\b(?:doc|scout\s+brief)\b)                                          # "P11 doc §3.1", "the scout brief §4.1"
    | \b[A-Z][A-Z0-9]*(?:_[A-Z0-9]+)*_DESIGN\b                               # OO_DESIGN, CONDITIONS_EXCEPTIONS_DESIGN
    | \b(?:ADR|PLAN|PROMPT|README|CLAUDE|DESIGN|DEVLOG|SSOT)\b                # named documents; SSOT is DESIGN.md
    | \bUnicode(?:\s+Standard)?\b                                            # another standard: "the Unicode Standard §3.11"
    | (?i:\b(?:the|this|that)\s+(?:design|doc|document|deep-dive|ADR)         # prose: "the design's", "this document"
          (?:\s+(?:doc|document|SSOT))?)
    | (?i:\bdesign(?:\s+(?:doc|document|SSOT))?)                              # "design §8", "(design SSOT §9.10)"
)"""
#: What may stand between the name and the `§`: the close of an XML-doc `<c>` wrapping the name
#: (`<c>X-DESIGN.md</c> §9.2`) or of the interpolation hole that prints it (`f"{BINDER_DESIGN} §3.6"`), a line number
#: (`DESIGN-x.md:848`), a possessive, punctuation, the word "section", and the earlier members of a list or a range
#: (`§8.1–§8.7`) of the document's sections. (citation-audit: example)
_DOCUMENT_GAP = r"""(?:</c>|\})?(?::\d+(?:[-–]\d+)?)?(?:'s|’s)?[\s`*"'(\[]*(?:sections?\s+)?(?:§\s?\w[\w.]*\w?[\s,;/–`*)]*(?:and\s+|or\s+)?)*$"""
DOCUMENT_SECTION = re.compile(_DOCUMENT_NAME + _DOCUMENT_GAP, re.VERBOSE)
#: A free-text citation of ANOTHER edition, just left of a bare `§`: "COBOL-85 §4.3.3", "ISO 1989:2002 §14.8.4".
OTHER_EDITION = re.compile(
    r"(?:COBOL[- ]?(?P<cobol>85|1985|2002|2014)|1989:(?P<iso>1985|2002|2014)|X3\.23-?(?P<ansi>1985|85))[^§\n]{0,45}$",
    re.IGNORECASE)


def other_edition(before: str) -> int | None:
    """The edition a free-text prefix names just left of a bare `§` ("COBOL-85 §…" -> 1985), else None."""
    m = OTHER_EDITION.search(before)
    if m is None:
        return None
    year = m["cobol"] or m["iso"] or m["ansi"]
    return {"85": 1985}.get(year, int(year))


def bare_standard(line: str, c: Citation, own_sections: frozenset[str] | set[str] = frozenset(),
                  known: frozenset[str] | None = None, prev: str = "") -> bool:
    """Whether the bare citation `c` (found in `line`, `prev` the line above it) is a citation of the 2023 standard:
    its number is a clause of the standard (`known`, the 2023 universe), the file does not head a section of its own
    with that number, no document name or other edition stands just left of it, and it is not a design doc's own item
    label (`§9.10.1-C2`)."""
    if not c.bare or c.locator in own_sections:
        return False
    if known is not None and c.locator not in known:
        return False
    return not names_another_text(line, c, prev)


#: What may open a line before a `§` that continues the line above: a comment's leader (`#`, `#:`, `//`, `///`, `*>`,
#: `*`, `--`, `;`, `<!--`, a Markdown quote's `>`) and a string literal's prefix and opening quote (`f"`, the next
#: piece of an implicitly concatenated string), then only what `_DOCUMENT_GAP` allows (punctuation, and the earlier
#: members of a list or a range of sections: `# §3.14.1–` before `§3.14.6`, citation-audit: example). Such a line
#: carries the sentence on from the line above, so the document named at the end of that line owns the number. The
#: same pattern strips the line above's own leader.
_OPENING = re.compile(r"""^\s*(?:#:?|//+|\*>|\*|--|;+|<!--|(?:>\s*)+)?\s*(?:[rRbBfFuU]{0,2}["'])?""")
_GAP = re.compile(_DOCUMENT_GAP, re.VERBOSE)


def names_another_text(line: str, c: Citation, prev: str = "") -> bool:
    """Whether the bare `c` is another text's number by its context (THE ONE SCREEN `bare_standard` and the PHANTOM
    audit share): a document's name stands just left of it, another edition is named just left of it, or it is a
    design doc's own item label (`§9.10.1-C2`, the label glued to the number). A rule range (`§11.9.9.3 SR1-SR6`) is (citation-audit: example)
    not a label, nor is a rule glued with a hyphen (`§13.5.3-SR1`): the check reads the text after the LOCATOR, and (citation-audit: example)
    only when no rule follows it. ("plan §0" is not screened here: 0 is no clause of the standard, and "the plan's
    §13.18.63.4" in a code comment is the codegen plan citing the standard; citation-audit: example)

    ⛔ THE CONTEXT CROSSES A LINE BREAK (kb/Work PB4911). Prose wraps, so a document's name may END the line above
    (`prev`) while its section number OPENS this one ("... DESIGN-test-build-ci.md" / "# §3.14.1"). When nothing but a (citation-audit: example)
    comment's leader, gap punctuation and earlier members of a list of sections stand before `c` on its own line, the
    screen reads the line above, its own leader removed, as the text just left of it."""
    before = line[:c.start]
    if prev and (o := _OPENING.match(before)) and _GAP.match(before, o.end()):
        before = _OPENING.sub("", prev).rstrip() + " " + before[o.end():]
    if DOCUMENT_SECTION.search(before) or other_edition(before) is not None:
        return True
    if c.rule:
        return False
    after = line.index(c.locator, c.start) + len(c.locator)
    return ITEM_LABEL.match(line, after) is not None


#: A design doc's own item label glued to a number (`§9.10.1-C2`, `§9.1-B`), never a rule (`§13.5.3-SR1`). (citation-audit: example)
ITEM_LABEL = re.compile(r"-(?![GS]R\d)[A-Z]")

#: THE EXAMPLE MARKER (see the module docstring): a line carrying it shows the refused form on purpose.
EXAMPLE_MARKER = "citation-audit: example"


def example(line: str) -> bool:
    """Whether `line` carries the example marker: the citations audit reports nothing on it."""
    return EXAMPLE_MARKER in line


# ── SELF-TEST ────────────────────────────────────────────────────────────────────────────────────────────────────────

_PLANTED_1985 = """# SECTION I: INTRODUCTORY INFORMATION

## Page 21

## 1. INTRODUCTION TO THE STANDARD

### 1.5 DEFINITION

1.5.2 Definition of a Conforming Implementation

the planted conforming sentence

I-1

# SECTION VI: NUCLEUS MODULE

## Page 233

## 5.3 THE DATA DESCRIPTION ENTRY

### 5.3.2 General Format

the planted general format

### ║5.4 THE PLANTED LEVEL-2 CLAUSE║

║the planted boxed rule║

VI-20

# SECTION XVII: APPENDICES

## APPENDIX B: DIFFERENCES

### 2.1 Planted

the planted appendix sentence

# SECTION XVIII: INDEX

## 1. PLANTED INDEX

# AMENDMENT 1: INTRINSIC FUNCTION MODULE (ANSI X3.23a-1989)

## 8. INTRINSIC FUNCTION FACILITY

the planted addendum sentence

A-1
"""


def self_test() -> int:
    """Every edition, every locator shape and each rejection, planted (kb/Work PB4887 item 5)."""
    def raises(text: str, needle: str) -> bool:
        try:
            parse(text)
        except CitationError as e:
            return needle in str(e)
        return False

    def bad(text: str, repo: pathlib.Path = spec_pdf.REPO) -> str | None:
        return validate(parse(text), repo)

    with tempfile.TemporaryDirectory() as td:
        planted = pathlib.Path(td)
        md = spec_pdf.markdown(1985, planted)
        md.parent.mkdir()
        md.write_text(_PLANTED_1985, encoding="utf-8", newline="\n")
        spec_pdf.markdown(2002, planted).write_text("## 14.8.4 Planted\n\ntext\n", encoding="utf-8", newline="\n")
        planted_1985 = [
            ("1985 section and paragraph validates", bad("§1985:VI.5.3.2 GR3", planted) is None),  # citation-audit: example
            ("1985 heading paragraph validates", bad("§1985:VI.5.3", planted) is None),
            ("1985 heading boxed as level 2 validates: the box side is no part of its number",
             bad("§1985:VI.5.4", planted) is None),
            ("1985 unheaded paragraph line validates", bad("§1985:I.1.5.2", planted) is None),
            ("1985 printed page validates", bad("§1985:p.VI-20", planted) is None),
            ("1985 section alone validates", bad("§1985:VI", planted) is None),
            ("1985 appendix paragraph validates", bad("§1985:B.2.1", planted) is None),
            ("1985 paragraph outside its section is refused, naming where it is",
             "Section I of the 1985 standard has no paragraph 5.3.2 (paragraph numbers restart in each section: VI.5.3.2"
             in (bad("§1985:I.5.3.2", planted) or "")),
            ("1985 printed page that does not exist is refused", bad("§1985:p.VI-21", planted) is not None),
            ("an amendment's part heading ends the 1985 sections: its addendum paragraph is no paragraph of Section XVIII",
             bad("§1985:XVIII.1", planted) is None and bad("§1985:XVIII.8", planted) is not None),
            ("the 1985 universe ends at the first amendment: an amendment's folio is no 1985 page (kb/Work PB5059)",
             bad("§1985:p.A-1", planted) is not None and bad("§1989:p.A-1", planted) is None),  # citation-audit: example
            ("2002 validates against its transcription once it exists",
             bad("§2002:14.8.4 SR2", planted) is None),  # citation-audit: example
            ("2002 phantom refused once its transcription exists", bad("§2002:14.8.5", planted) is not None),
        ]
    with tempfile.TemporaryDirectory() as td:
        parse_only = bad("§2002:99.99", pathlib.Path(td)) is None
    text = 'see §2023:13.18.35.4 GR1, "plan §0", §1985:VI.5.3.2 GR3. Also §5000: and §2023:VI.5 and §14.9.24.'  # citation-audit: example
    found = list(scan(text))
    cases = planted_1985 + [
        ("parses the 2023 form with its rule", parse("§2023:13.18.35.4 GR1") == Citation(2023, "13.18.35.4", "GR1", 0, 20)),
        ("parses a glued rule path", parse("§2023:14.9.25.4 GR6d.2").rule == "GR6d.2"),
        ("parses Format n and Table n", parse("§2023:14.9.39 Format 4").rule == "Format 4"
         and parse("§2023:14.5.1 Table 12").rule == "Table 12"),
        ("parses an annex table and its row (TABLE_NUMBER, kb/Work PB5456)",
         parse("§2002:A.1.2.4 Table A.1").rule == "Table A.1"  # citation-audit: example
         and parse("§2002:A.1.2.4 Table A.1 row 3").rule == "Table A.1 row 3"),  # citation-audit: example
        # kb/Work PB5449 item 4: a list item, of a later list, with its glued sub-item path; scanned in prose, its
        # path stops at a word, and a spelling outside the grammar is a loose designator naming the item.
        ("parses the item designator, its later list and its glued path",
         parse("§1985:C.2 item 48").rule == "item 48" and parse("§1985:III.2 item L4.3").rule == "item L4.3"  # citation-audit: example
         and parse("§1985:VIII.1.3.4 item L2.3c").rule == "item L2.3c" and parse("§2023:8.8 item 4d.2").rule == "item 4d.2"  # citation-audit: example
         and raises("§1985:C.2 item", "not a rule designator") and raises("§1985:C.2 item (48)", "not a rule designator")),  # citation-audit: example
        ("scans an item designator and stops at the next word",
         [(c.locator, c.rule) for c in scan("see §1985:C.2 item 48 says, and §1985:B.2.2 item 45).")]
         == [("C.2", "item 48"), ("B.2.2", "item 45")]),
        ("an item in a spelling the grammar does not read is loose, naming the item (and a list of them is listed)",
         (lz := loose_designator(t := "under §1985:VIII.1.3.4 item (3) c) here", next(scan(t)))) is not None  # citation-audit: example
         and lz.item and lz.ordinal == 3 and lz.path == ("c",) and not lz.listed
         and (lp := loose_designator(t2 := "§1985:C.2 items 60 and 61", next(scan(t2)))) is not None and lp.listed  # citation-audit: example
         and (ls := loose_designator(t3 := "§1985:C.2 item 48 b) x", next(scan(t3)))) is not None and ls.path == ("b",)),  # citation-audit: example
        # kb/Work PB6035 (a), (d): a spaced path's later level written without its space is still read, and a glued
        # number straight after a letter is loose, its path the levels it names
        ("a path level written without its space is read whole, and a number glued to a letter is loose",
         (la := loose_designator(t4 := "(ISO §2023:14.9.39.3 SR12 a)2.)", next(scan(t4)))) is not None  # citation-audit: example
         and la.path == ("a", "2") and la.glued("SR12") == "§2023:14.9.39.3 SR12a.2"
         and (lb := loose_designator(t5 := "§2023:13.18.60.4 GR22 d)2.a. x", next(scan(t5)))) is not None  # citation-audit: example
         and lb.path == ("d", "2", "a")
         and (lg := loose_designator(t6 := "(§2023:14.9.39.3 SR12a2.)", next(scan(t6)))) is not None  # citation-audit: example
         and lg.path == ("a", "2") and lg.glued(lg.cited.rule) == "§2023:14.9.39.3 SR12a.2"
         and loose_designator(t7 := "(§2023:14.9.39.3 SR12a.2)", next(scan(t7))) is None),
        ("a restarted list's rule names its list, and GR L2.1 canonicalizes to GRL2.1 (kb/Work PB4969)",
         parse("§1985:IV.4.4.2 GRL2.1").rule == "GRL2.1" and render(parse("§1985:IV.4.4.2 GR L2.1")) == "§1985:IV.4.4.2 GRL2.1"
         and rule_designator("GR", 1) == "GR1" and rule_designator("SR", 3, 2) == "SRL2.3"
         and raises("§1985:IV.4.4.2 GRL2", "not a rule designator")),
        ("an ISO edition reads the restarted-list designator, which cite.resolve checks (kb/Work PB5317)",
         parse("§2023:9.3.6 GRL2.1").rule == "GRL2.1" and parse("§2002:14.9.8.4 GR L1.1").rule == "GRL1.1"),
        ("canonicalizes GR 1 to GR1", render(parse("§2023:14.9.8.4 GR 1")) == "§2023:14.9.8.4 GR1"),
        ("parses an annex clause", parse("§2023:A.1").locator == "A.1"),
        ("parses every edition token", all(parse(f"§{e}:{'VI.5.3' if e == 1985 else '1.2'}").edition == e
                                           for e in EDITIONS)),
        ("2023 clause validates", bad("§2023:13.18.35.4 GR1") is None),
        ("2023 annex clause validates", bad("§2023:A.1") is None),
        ("2023 phantom refused", bad("§2023:8.3.1.2") == "the 2023 standard has no clause 8.3.1.2"),
        ("2014 validates against its transcription (kb/Work PB5268)", bad("§2014:14.9.23.2 SR2") is None),
        ("2014 phantom refused", bad("§2014:99.99") == "the 2014 standard has no clause 99.99"),
        ("2002 is parsed only while its transcription is absent", parse_only),
        ("1989 and 1993 are read from their amendments in the 1985 transcription (kb/Work PB5043): Section A's paragraph "
         "and either amendment's printed page validate",
         bad("§1989:A.2.2") is None and bad("§1989:p.A-20") is None and bad("§1993:p.B-16") is None),
        ("an amendment's page is that amendment's alone, and a phantom locator is refused (kb/Work PB5043)",
         bad("§1993:p.A-20") is not None and bad("§1989:p.B-16") is not None and bad("§1989:A.9.9.9") is not None
         and bad("§1993:p.B-999") is not None and bad("§1993:A.2.2") is not None),
        ("a planted amendment is cut at the next one and owns only its own pages and section",
         _planted_amendments()),
        ("1985 against the real transcription", bad("§1985:VI.5.3.2") is None and bad("§1985:p.VI-20") is None),
        ("the real 1985 universe holds no amendment folio, each amendment's own does (kb/Work PB5059)",
         bad("§1985:p.B-16") is not None and bad("§1985:p.A-20") is not None  # citation-audit: example
         and not any(loc.startswith(("p.A-", "p.B-")) for loc in universe(1985) or ())),
        *_real_1985_heads(),
        ("parses an argument rule and a returned-value rule, the catalogs' AR and RV (kb/Work PB4886)",
         parse("§2023:15.10.3 AR1").rule == "AR1" and parse("§1989:A.2.5.4 RV1").rule == "RV1"
         and render(parse("§2023:15.10.3 AR 2")) == "§2023:15.10.3 AR2"),
        ("rejects a paragraph's heading word as a rule: the locator alone names a Function paragraph (kb/Work PB4886)",
         raises("§1985:VII.3.5.1 Function", "is not a rule designator")),
        ("rejects an unknown edition", raises("§2020:1.2", "is not an edition")),
        ("rejects a 1985 locator without its section", raises("§1985:5.3.2", "is not a 1985 locator")),
        ("rejects a Roman locator for 2023", raises("§2023:VI.5.3", "is not a 2023 locator")),
        ("rejects a malformed rule", raises("§2023:14.9.8.4 rule one", "is not a rule designator")),
        ("refuses a bare citation, naming the edition form it lacks",
         raises("§13.18.35.4 GR1", "'§13.18.35.4 GR1' carries no edition: write §<edition>:<locator>[ <rule>], the "  # citation-audit: example
                "edition mandatory (§2023:13.18.35.4")
         and raises("14.9.8", "carries no edition") and raises("§ A.1", "(§2023:A.1 for")),
        ("refuses a document's section as no citation at all", raises("plan §0", "is not a citation")),
        ("scan reads both edition forms with their rules",
         [(c.edition, c.locator, c.rule) for c in found if not c.error and not c.bare]
         == [(2023, "13.18.35.4", "GR1"), (1985, "VI.5.3.2", "GR3")]),
        ("scan leaves a repository section alone", all(c.locator != "0" for c in found)),
        ("scan flags an unknown edition and a wrong-shaped locator",
         [(c.edition, c.locator) for c in found if c.error] == [(5000, ""), (2023, "VI.5")]),
        ("scan reads no bare form unless asked", not any(c.bare for c in found)
         and [(c.edition, c.locator) for c in scan(text, bare=True) if c.bare] == [(2023, "14.9.24")]),
        ("scan stops a glued rule path at the clause", [c.locator for c in scan("§2023:13.18.35.4.5b.3")] == ["13.18.35.4"]
         and [c.locator for c in scan("§13.18.35.4.5b.3", bare=True)] == ["13.18.35.4"]),  # citation-audit: example
        ("scan reads no clause in a placeholder (§14.9.N)", list(scan("the (§14.9.N) banners", bare=True)) == []),
        ("scan reads a template (§2023:<clause>) as no citation", list(scan('check "§2023:<clause>[ <rule>]"')) == []),
        ("scan reads an interpolation hole (§2023:{clause}) as no citation",
         list(scan('$"(ISO §2023:{Clause} SR{rule})"')) == []),
        ("scan reads a regex group (§2023:(...)) as no citation", list(scan(r'@"ISO §2023:(\d+(?:\.\d+)+)"')) == []),
        ("scan keeps the full stop out of a rule", [c.rule for c in scan("as §2023:14.9.8.4 GR1.")] == ["GR1"]),
        ("chain reads each later designator of the same kind a rule chain writes, and no bare number or other kind",
         [c.rule for t in ("§2023:14.9.25.4 GR6/GR8b, GR9 and GR10.", "§2023:14.9.39.3 SR17 / GR3", "§2023:14.9.25.4 GR6, 2 of them")  # citation-audit: example
          for c0 in scan(t) for c in chain(t, c0)] == ["GR8b", "GR9", "GR10"]),
        ("clause_pattern does not match a longer clause",
         re.search(clause_pattern("14.9.2"), "§2023:14.9.27") is None
         and re.search(clause_pattern("14.9.2"), "§2023:14.9.2.4 GR1") is not None),
        ("bare_standard leaves a document's section and another edition alone",
         not _bare_in("DESIGN-locale-facility §4.4.3") and not _bare_in("COBOL-85 §14.9.24")
         and _bare_in("the MOVE statement §14.9.25")),  # citation-audit: example
        ("bare_standard reads a document's name as a whole name right against the § (review R1-1)",
         all(_bare_in(s) for s in (
             "the EVALUATE statement (§14.9.13) selects the first WHEN", "evaluated per §8.8.1.5",  # citation-audit: example
             "while its owner lives (§9.1.16)", "useValues says (§8.5.1.9.5", "statement designated archaic | §F.1",  # citation-audit: example
             "`ReadNext`, `ReadRandom`) owns the §9.1.13", "a capacity of its own (§8.5.1.9.2)",  # citation-audit: example
             "see `docs/CONFORMANCE.md` DOC-A.1-8, §12.3.7.4", "in specs/ISO_COBOL_2023.md §8.7.5.2",  # citation-audit: example
             "DEVLOG 380).** §13.18.60", "into the plan's §13.18.63.4 GR12", "(§11.9.9.3 SR1-SR6)",  # citation-audit: example
             "Method WS is §13.5.3-SR1"))  # citation-audit: example
         and not any(_bare_in(s) for s in (
             "DESIGN-external-repository §4.5, §11.2", "`docs/rearchitecture/DESIGN-message-control.md` (§7.2",
             "CONDITIONS_EXCEPTIONS_DESIGN §14.9.29", "the design's §5.5", "(design §5.2; dim", "ADR §4.2",
             "per `DESIGN.md` §14.4", "DESIGN §3.3 / §14.1", "the interceptor (§9.1-B)",
             # review round 2 R1-1: the SSOT is DESIGN.md, and an XML-doc <c> may wrap the document's name
             "[canonical: SSOT §14.1]", "(see SSOT §5.1/§14.6)", "<c>PHASE-13-c5-perform-format3-DESIGN.md</c> §9.2",
             "the P11 doc §3.2 places", "per the scout brief §4.1", "(PLAN-bindtime-gating-migration §4.1 task", "Written as design §8.1–§8.7 of",
             # kb/Work PB4911: an interpolated document name, and another standard named in prose
             'f"{BINDER_DESIGN} §3.6 does not name"', "the Unicode Standard (§4.6, \"Numeric Value\")"))),
        ("bare_standard reads a document's name ending the line above (kb/Work PB4911)",
         not _bare_in("# §8.3 the gate's slot", prev="# the gate's design, DESIGN-test-build-ci.md")  # citation-audit: example
         and not _bare_in("> §8.3, the SSOT for it)", prev="> the design is `DESIGN-test-build-ci.md`")  # citation-audit: example
         and not _bare_in("    §5.2 duplication", prev="    per DESIGN-architecture-review")  # citation-audit: example
         and not _bare_in("//   (§4.5, §8.1)", prev="// see `docs/rearchitecture/DESIGN-locale-facility.md`")  # citation-audit: example
         and not _bare_in('    f"§8.1), which needs the walk"', prev='    f"its neutrality (DESIGN-architecture-review "')  # citation-audit: example
         and not any(bare_standard(line, c, known=universe(2023), prev="# per DESIGN-architecture-review")
                     for line in ["# §8.1–§8.3 and the rest"] for c in scan(line, bare=True))  # citation-audit: example
         and _bare_in("the MOVE statement §14.9.25", prev="# see DESIGN-x.md")  # citation-audit: example
         and _bare_in("# §14.9.25 moves it", prev="# the MOVE statement")),  # citation-audit: example
        ("the example marker is read on its own line only",
         example(f"x = '§14.9.24'  # {EXAMPLE_MARKER}") and not example("x = '§14.9.24'")),  # citation-audit: example
        ("other_edition names the edition", other_edition("COBOL-85 ") == 1985 and other_edition("ISO 1989:2002 ") == 2002),
        ("the vectors shared with the C# reader (ListingCitation.Scan; DESIGN-listing.md section 7.3) read as written",
         _shared_vectors_hold()),
    ]
    for name, ok in cases:
        print(f"{'PASS' if ok else 'FAIL'}  {name}")
    failed = [n for n, ok in cases if not ok]
    print("SELF-TEST: " + ("FAIL " + str(failed) if failed else "PASS"))
    return 1 if failed else 0


def _real_1985_heads() -> list[tuple[str, bool]]:
    """The real 1985 transcription heads what the standard heads (kb/Work PB4886): every appendix the document names is a
    region of the body with its first paragraph, and no section opens a region in the front matter (the contents pages
    name every section, and a contents line written as a heading would be a second, bogus region of that section)."""
    loaded = regions(1985)
    if loaded is None:
        return []
    lines, regs = loaded
    letters = sorted({m.group(1) for line in lines if (m := re.search(r"APPENDIX ([A-F]):", line))})
    known = {r[0] for r in regs}
    body = min(s for loc, _t, s, _e in regs if loc == "I")
    early = sorted({loc for loc, _t, s, _e in regs if loc in SECTIONS_85 and s < body})
    orphans = _orphan_paragraphs_85(regs)
    repeated = sorted(loc for loc, _t, _s, _e in regs if loc in ("X.2.5.4", "X.3.1.2"))
    sum_rules = "".join(lines[s] for loc, _t, s0, e in regs if loc == "XIII.3.19.4" for s in range(s0, e))
    return [(f"1985: a page the scan prints twice opens no second region (X.2.5.4 and X.3.1.2 once each: {repeated})",
             repeated == ["X.2.5.4", "X.3.1.2"]),
            ("1985: a reconstruction's heading opens its paragraph (SUM's general rules hold no TYPE syntax rule, PDF "
             "page 634; kb/Work PB4952)",
             bool(sum_rules) and "SOURCE clauses and associated USE statements" not in sum_rules),
(f"1985: every appendix the document names ({', '.join(letters)}) is a region with its first paragraph",
             bool(letters) and all(x in known and f"{x}.1" in known for x in letters)),
            (f"1985: no section opens a region in the front matter{' (' + ', '.join(early) + ')' if early else ''}",
             not early),
            (f"1985: every paragraph's parent paragraph is a region{' (orphans: ' + ', '.join(orphans) + ')' if orphans else ''}"
             " (kb/Work PB4886 review R1-1)", not orphans)]


#: The comment that opens a PDF page the scan prints twice (PDF pages 527-528 repeat 525-526, folios X-11 and X-12;
#: kb/Work PB4850): the transcription keeps both copies, as the scan has them, and a reader of the text cites the first,
#: so the rule catalog reads no rule from the repeat (kb/Work PB4886).
SCAN_REPEAT_85 = re.compile(r"^<!-- PDF page (\d+) repeats PDF page (\d+)\b")


def _orphan_paragraphs_85(regs) -> list[str]:
    """The paragraph regions (`VI.5.3.1`, never a page) whose parent paragraph (`VI.5.3`) is no region: a heading the
    transcription left as plain text, so the parent's text falls into its preceding sibling (kb/Work PB4886 review
    R1-1, `2. FILES` and the boxed `3. THE REPLACE STATEMENT`). A paragraph whose parent heading is on a printed page the
    scan lacks has its parent too: the reconstruction of that page carries the heading (kb/Work PB4952)."""
    known = {loc for loc, _t, _s, _e in regs}
    return sorted({loc for loc, _t, _s, _e in regs
                   if not loc.startswith("p.") and (parent := loc.rpartition(".")[0]).count(".") >= 1
                   and parent not in known})


def _bare_in(line: str, prev: str = "") -> bool:
    """Whether the first bare `§N` of `line` (`prev` the line above) is a citation of the 2023 standard written
    without its edition."""
    c = next(c for c in scan(line, bare=True) if c.bare)
    return bare_standard(line, c, known=universe(2023), prev=prev)


#: The vectors this module's `scan` and the listing's C# reader (`WiseOwl.Cobol.Listing.ListingCitation.Scan`) share: each text's
#: well-formed citations, written by hand (DESIGN-listing.md section 7.3). `ListingCitationTests` holds the C# reader to them.
SHARED_VECTORS = spec_pdf.REPO / "tests" / "WiseOwl.Cobol.Tests.Unit" / "Listing" / "citation-vectors.json"


def _shared_vectors_hold() -> bool:
    """Every shared vector's citations are what `scan` reads of its text, a bare or malformed one being none."""
    import json
    vectors = json.loads(SHARED_VECTORS.read_text(encoding="utf-8"))["vectors"]
    ok = bool(vectors)
    for v in vectors:
        read = [{"edition": c.edition, "locator": c.locator, "rule": c.rule}
                for c in scan(v["text"]) if c.error is None and not c.bare]
        if read != v["citations"]:
            print(f"  vector {v['text']!r}: scan read {read}, the vector says {v['citations']}")
            ok = False
    return ok


def _planted_amendments() -> bool:
    """`amendment_regions` over a planted transcription: Amendment 1 owns its Section A paragraph and its page `A-1`,
    Amendment 2 its page `B-1` alone, and neither reads the other's lines."""
    planted = ["# AMENDMENT 1: PLANTED MODULE", "## Page 1", "# SECTION A: PLANTED FUNCTIONS", "## 2.2 Planted paragraph",
               "its text", "A-1", "# AMENDMENT 2: PLANTED CORRECTIONS", "## Page 2", "a change", "B-1"]
    one = {r[0]: r[2:] for r in amendment_regions(planted, 1989)}
    two = {r[0]: r[2:] for r in amendment_regions(planted, 1993)}
    return (set(one) == {"p.A-1", "A", "A.2.2"} and one["A.2.2"] == (3, 6) and set(two) == {"p.B-1"}
            and amendment_regions(["# SECTION I: X"], 1989) == [])


def main() -> int:
    ap =argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("citation", nargs="?", help="parse and validate one whole citation, print its canonical form")
    ap.add_argument("--self-test", action="store_true", help="the planted cases for every edition and rejection")
    args = ap.parse_args()
    if args.self_test:
        return self_test()
    if not args.citation:
        ap.print_help()
        return 2
    try:
        c = parse(args.citation)
    except CitationError as e:
        print(f"FAIL: {e}")
        return 1
    problem = validate(c)
    print(f"FAIL: {problem}" if problem else f"OK  {render(c)}  ({EDITIONS[c.edition].document}"
          + ("" if transcription(c.edition) else ", parsed only: no transcription") + ")")
    return 1 if problem else 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
