#!/usr/bin/env python3
"""PHASE A of the spec-conformance review — build the rule catalog (THE DENOMINATOR).

`docs/rearchitecture/DESIGN-spec-conformance-review.md` defines P14 Step-0 DONE as every normative ISO/IEC
1989:2023 rule having a located implementation, a spec-verified verdict, and a spec-derived test. None of that is
measurable without first enumerating the rules — the thing the two prior audits never did (they were bounded
SAMPLING). This script produces that enumeration.

The spec transcription is regular enough to parse directly:

    <a id="section-8-4-3-13-3"></a>
    ## 8.4.3.13.3 Syntax rules

    1) Identifier-1 shall be of category alphanumeric or national.
    2) ...
       a) sub-item
       b) sub-item

So a rule is (section-number, kind, ordinal) and its text runs to the next ordinal or heading.

COMPLETENESS IS THE WHOLE POINT: an omitted rule is silent false confidence — the catalog would report a
denominator smaller than reality and every later percentage would be wrong in the flattering direction. So the
script self-checks: every rule-block heading in the file must yield at least one rule, and any that yields zero is
reported as a PARSE GAP rather than silently dropped.

Usage:
    python scripts/spec/extract_rule_catalog.py                 # write the 2023 catalog + print the summary
    python scripts/spec/extract_rule_catalog.py --check         # parse only; non-zero exit if gaps exist
    python scripts/spec/extract_rule_catalog.py --edition 2002 [--check]  # the 2002 catalog
    python scripts/spec/extract_rule_catalog.py --edition 1985 --check   # the 1985 arm (rule_catalog_1985.py):
                                                                         # counts and findings, writes nothing
    python scripts/spec/extract_rule_catalog.py --self-test     # the ISO arm on planted text, a correction applied

THE ISO EDITIONS ARE ONE EXTRACTION OVER A TABLE (kb/Work PB5256). ISO/IEC 1989:2002 and ISO/IEC 1989:2023 are built
alike, as is ISO/IEC 1989:2014, so `extract` reads them all and `ISO` holds what differs between them (`IsoEdition`: a rule-bearing annex, the
implementor-defined list's annex, the excluded and known-empty blocks, the conventions clause, the table of contents'
form, the row form, and whether the transcription is reconciled yet). The 1985 standard is not built like ISO's (Roman
sections, modules, levels and level-2 boxes, two amendments), so its arm is its own reader, `rule_catalog_1985.py`,
which shares this module's heading rules, kind table, content-keyed scan and standing lists; `--edition` takes the
edition from spec_pdf's one table.

WHAT IT CANNOT READ IS A FINDING, NEVER A GUESS (the owner's rule: "If it cannot be resolved, there is a problem/bug").
Each is a `Finding` naming its kind, clause, line and PDF page, counted by kind (`FINDING_KINDS`). A reconciled edition
holds none (`--check` fails on any); an unreconciled one (2002) records them in its catalog for the
reconciliation, and `--check` fails when they change. THE STABILITY RULE (`IsoEdition.rule_id`): an id is its clause,
kind and printed number, so regenerating after a correction keeps every id whose clause and number did not change.
"""
from __future__ import annotations

import argparse
import bisect
import dataclasses
import functools
import itertools
import json
import pathlib
import re
import sys
from collections import Counter
from collections.abc import Callable, Mapping
from typing import Any

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
from spec_headings import GENERAL_FORMAT_TITLE  # noqa: E402  — THE one spelling of the heading
from cite import CORRECTION_NOTE, unit_designator  # noqa: E402  — ONE definition of what an editorial correction note looks like
# The PRINTED level of every sub-list, measured on the PDF — the key and the opening-item rule are
# the measuring tool's own, so the recorder and this checker cannot disagree about what a sub-list is.
from measure_sublist_levels import DATA as SUBLIST_LEVELS, openings as sublist_openings, sublist_key  # noqa: E402
sys.path.append(str(pathlib.Path(__file__).resolve().parents[1]))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402

REPO = pathlib.Path(__file__).resolve().parents[2]
import spec_pdf  # noqa: E402  (scripts/spec: the one edition table)
import inventory_schema  # noqa: E402  (each edition's catalog path: the schema's `editions.of`, the one home)
import citation  # noqa: E402  (each edition's regions: the standing lists' sections and headings)
import clause_identity  # noqa: E402  (is a clause of one edition the clause of another)
import element_standing  # noqa: E402  (THE standing of a rule, from the edition's lists)
import text_units  # noqa: E402  (THE units of unnumbered text and their dispositions, every edition)
#: The manifest's key for the PROSE clauses admitted as one-row-per-paragraph.
PARAGRAPH_BLOCKS = "paragraph-blocks"

# A numbered section heading, e.g. "## 8.4.3.13.3 Syntax rules" or "### 14.9.28.4 General rules".
HEADING = re.compile(r"^#{2,6}\s+(?P<num>\d+(?:\.\d+)*)\s+(?P<title>.+?)\s*$")
PAGE = re.compile(r"^##\s+Page\s+(\d+)\s*$")
# Any markdown heading — it CLOSES a rule block (see the loop). Annex headings carry no section number.
ANY_HEADING = re.compile(r"^#{1,6}\s+\S")
# A GENERAL-FORMAT DIAGRAM in the transcription. Every diagram is a `<pre style="line-height:1">` block today; the
# fenced (also inside a `>` blockquote, as §2023:7.3.23.2 still is) and `$$` forms are the transcription's earlier
# renderings. Keying `has_diagram` on those two alone left it False on all 322 FMT rows once the diagrams moved to
# <pre> — a field that could never report the one thing it names (kb/Work PB1536).
FMT_DIAGRAM = re.compile(r"<pre\b|^[\s>]*```|\$\$", re.M)
# The numbered-and-named format label of a multi-format construct ("Format 1 (replacing):"), §2023:5.2.1; the
# transcription sets some of them bold (§2023:8.7.5.1).
FMT_LABEL = re.compile(r"^\s*(?:\*\*)?Format\s+\d+", re.M)
# The transcription's own link target of the clause that FOLLOWS a general format: it stands at the end of the format's
# lines, before the next heading, and is no text of the format.
NEXT_ANCHOR = re.compile(r"(?:\s*<a id=\"section-[^\"]*\"></a>)+\s*$")
# PAGE-BREAK FURNITURE. At every printed page boundary the transcription injects a running header, and it is
# emitted AS A HEADING — inside rule blocks. Treating it as a block terminator truncates every rule block that
# spans a page break (it cost 896 rules when first tried). Skip it instead. Three transcribed shapes, the same
# three scripts/fix_spec_pagebreaks.py had to learn the hard way; missing the bare form is the dangerous one. The
# header names its edition's year (`IsoEdition.running_header`).
def running_header(year: int) -> re.Pattern[str]:
    return re.compile(rf"^#{{1,6}}\s*(?:\*\*)?ISO/IEC\s+1989:{year}\s*\(E\)(?:\*\*)?\s*$")


# ALL page-break furniture, in every transcribed shape. These lines land INSIDE rule prose at a page boundary and
# were being absorbed as rule TEXT: 592 of 3,247 rules (18%) carried an anchor, a rule, a running header or a
# licence footer spliced into the normative sentence. A rule whose text is contaminated is worse than a missing
# one — it reads as authoritative and would be cited that way. Skipped at the line level, before buffering.
def furniture(year: int) -> re.Pattern[str]:
    return re.compile(
        r"^\s*(?:"
        r"-{3,}"                                              # the --- separators around a page block
        r'|<a\s+id="[^"]*"></a>'                              # ANY anchor — page-N and section-N-N both leak in
        rf"|(?:\*\*)?ISO/IEC\s+1989:{year}\s*\(E\)(?:\*\*)?"  # running header: bold or bare (no leading #)
        rf"|(?:\d+\s+)?(?:©|\(c\))?\s*ISO/IEC\s+{year}"      # copyright footer
        r"|Licensed to .*"                                    # licence footer
        r")\s*$", re.I)
# ⛔ THE IN-CLAUSE GROUP LABEL — the standard's run-in sub-heading INSIDE a rule list ("SEQUENTIAL FILES",
# "RELATIVE FILES", "FORMAT 3", "ALL FORMATS", "FORMATS 1, 2 AND 4", "CLASS SPECIFIER"). It scopes the rules that
# follow it and is NEITHER a heading NOR rule prose, which is exactly the pair of mistakes this project made with
# it:
#   · read as a HEADING it TRUNCATES the block. `specs/ISO_COBOL_2023.md` rendered nine of them as `## FORMAT n` /
#     `## SEQUENTIAL FILES`; the block scan closes at any heading, so §2023:14.9.51.4 (WRITE) contributed 16 of its 42
#     general rules and the traceability inventory's denominator — the number v1.0 is defined against (D13) —
#     was silently short by 60 rows across five clauses. GR-14.9.51.4-23, the line-sequential '71' status, was
#     one of the rules that had no row to verdict.
#   · read as PROSE it CONTAMINATES the preceding rule: seven catalog rows ended "... is set to '44'. RELATIVE
#     FILES" — the same splicing FURNITURE above exists to prevent.
# THE PRINTED PAGE SETTLES WHAT IT IS. Measured in the PDF text layer on pp146, 463, 609, 680 and 820: every one
# is Cambria 10.7pt flags=4 at the rule-number margin — byte-identical typography to the rule text around it —
# where a real clause heading is Cambria,Bold 11.7pt flags=20 ("14.9.51.4  General rules", p817). So the standard
# prints no heading here, and the transcription's own convention agrees: 209 of the 218 labels are plain lines.
# ⛔ KEYED ON SHAPE, NOT ON A VOCABULARY. A list of label spellings is the hand-maintained-list anti-pattern and
# would have to grow for every new one; the shape was DERIVED by measurement instead — 301 all-caps standalone
# lines inside rule blocks, 37 distinct, and every single one is a group label (zero false positives). The
# optional `#` prefix is matched so a transcription that heading-ifies one is absorbed rather than obeyed; those
# are reported as transcription defects to repair (see `heading_labels` below), never silently tolerated.
# A FORMATS label may print its "and" in lowercase (§2014:13.18.63.2, page 440: "FORMATS 3, 4, and 5").
# A line of code points (§2023:B.3, "FC64-FD3D, FD50-FD8F") has a label's letters when its first digit is A to F: it is text.
CODE_POINTS = r"(?=[^\n]*\d)[0-9A-F]{4,5}(?:(?:-|,\s*)[0-9A-F]{4,5})*,?\s*$"
GROUP_LABEL = re.compile(rf"^(?!{CODE_POINTS})(?:#{{1,6}}\s+)?(?P<label>[A-Z][A-Z0-9 \-/&,]*|FORMATS (?:\d+,? )+and \d+)\s*$")


def group_label(lines: list[str], i: int) -> re.Match[str] | None:
    """The in-clause group label line `i` is, or None. The line after a Markdown hard break (a trailing backslash) goes on
    with its paragraph, whatever its letters: the last name of a printed column of names (§2014:8.11's
    LOCALE-TIME-FROM-SECONDS) has a label's shape and is the list's text."""
    return None if i and lines[i - 1].endswith("\\") else GROUP_LABEL.match(lines[i])


# A top-level rule ordinal at the start of a line. The transcription uses BOTH "1)" and "1." — an earlier version
# matched only "1)" and silently dropped every rule in §2023:8.8.3.2, §2023:11.9.11.2, §2023:13.18.24.3 and §2023:14.9.30.3. The
# completeness self-check is what surfaced it; without it the denominator would have been quietly short.
# Sub-items ("a)") are indented and stay with their parent rule.
# The label's delimiter is ESCAPED in the transcription (`1\)`, `1\.`) because an unescaped `1)` at column 0
# is a Markdown ordered-list marker — it renders as `1.`, which collides with the standard's own third level,
# and it re-parses the rule's text as block syntax, which ate the leading `>` of eight rules. The backslash is
# optional here so the catalog reads both forms: this regex is the DENOMINATOR of the P14 traceability
# inventory, and a silent zero-rule extraction would read as "no rules in this clause" rather than as a break.
# ⛔ The DELIMITER FORM (")" vs ".") is captured because it is load-bearing: §2023:15.68.3 writes its
# top-level rules `1\)` … and writes its nested list `1.` … at column 0, and the form — not any arithmetic on the
# ordinals — is what separates them. Every ordinal-only heuristic is wrong on that clause. (The transcription
# indents that list at its printed level; the form rule stays the segmenter's evidence for the next.)
ORDINAL = re.compile(r"^(?P<n>\d+)\\?(?P<form>[.)])\s+(?P<text>.*)$")

# An INDENTED numbered item inside a rule's body — the standard's nested lists ("GR 4 a) 1. 2. 3. …").
#
# ⛔ THE ROW SHAPE, DECIDED FOR THE WHOLE CATALOG BY THE OWNER ("THE RULE IS THE
# UNIT"): **one row per TOP-LEVEL numbered rule of a rule block; every sub-item — lettered `a)`, or numbered
# under one, at any depth — is FOLDED into its parent rule's text and is addressed by CITATION PATH, never by a
# row of its own.** The transcription prints every nested list at its MEASURED level — page-break tails and whole
# lists alike — and the shape is held two
# ways: a flattened TAIL is folded here and reported (below), and a flattened WHOLE list, which no markdown
# evidence can tell from a peer list, fails `--check` unless the PDF measurement `measure_sublist_levels.py`
# recorded in `data/sublist-levels.json` puts it at the block's own margin. A sub-list that survives is a PEER
# list — printed at the margin under its own prose lead-in, its items rules in their own right. Three
# independent things said the same as the owner and the extractor was the only dissenter:
#   · the standard's own cross-references address a sub-item as a PATH ON ITS PARENT — "General rule 12c)",
#     "General rule 4b)", 21 such citations — and never renumber one into the top-level sequence;
#   · `scripts/spec/cite.py` resolves that path (`--check 14.9.41.3 "…"` → `6) b) 2.`), so folding costs a
#     sub-item NOTHING in citability;
#   · `scripts/spec/audit_catalog_coverage.py` states the invariant outright in `printed_ordinals`: "Sub-items
#     ('a)', indented '1.') are not column-0 and are not counted; they are part of their parent rule."
# A row whose text cannot be read without its parent is not a rule but a FRAGMENT — a row at
# `SR-14.9.41.3-L2.2` would read "It has the same class, category, and usage as that record key.", whose subject and
# referent both live in the item above it. That is the same silent-false-confidence class as group-label contamination,
# in the other direction.
#
# The transcription flattened the TAIL of some nested lists onto column 0 at a PAGE BREAK (§2023:14.9.41.3 SR6b.2)
# and 3. are printed indented under b) on PDF page 785 / folio 755 — the ordinal glyph measured at x0 115.05 on
# a page whose body margin is 80.04 — and were transcribed at column 0). All 23 such items, in 14 clauses, were
# measured on the PDF and REPAIRED in the transcription by PB698, so this arm catches nothing today and is a
# net for the next one. Such a tail is EVIDENCE the segmenter needs: a column-0 ordinal that CONTINUES
# the most recent indented run, and does NOT continue the innermost open level, is that nested list's tail, so it
# is buffered into the parent rule exactly as its indented siblings are — the indentation accident cannot
# decide what a row IS. Every one is REPORTED (fatal under `--check`) so the transcription gets repaired rather
# than quietly worked around, which is the same posture `heading_labels` takes for its group labels.
INDENTED_ORDINAL = re.compile(r"^\s+(?P<n>\d+)\\?[.)]\s")

# The rule-block kinds the standard uses. Intrinsic functions use argument/returned-value rules instead of SR/GR.
# SINGULAR forms are load-bearing, not a nicety: the standard writes "Syntax rule" when a block holds exactly one
# (§2023:10.6.3, §2023:11.9.4, §2023:13.4.3, …). A plural-only map skipped 15 whole blocks — invisible to the empty-block check,
# because a block that is never RECOGNISED is never counted as seen. The TOC cross-check below is what caught it.
# ⛔ KEYED ON THE SINGULAR CANONICAL FORM ONLY — every plural variant is normalised into it by `kind_of`.
# The literal-spelling map came back a SECOND time: it carried "argument rules"/"argument rule" and still missed
# §2023:15.10.3, §2023:15.13.3 and §2023:15.100.3, which the standard heads "Argument**s** rule(s)". Ten normative rules were
# absent from the denominator, and the burn-down was measuring against a total that was short — the exact "silent
# false confidence" DESIGN-spec-conformance-review.md §7 names. Adding two more spellings would have set up the
# third occurrence, so the pluralisation is now normalised away and the unrecognised-heading check below fails loudly
# on any rule-shaped heading this map does not know.
#
# ⛔ "Editing rules" AND "Precedence rules" ARE NOT A THIRD AND FOURTH KIND — the standard classifies them
# ITSELF, and this map records that classification rather than inventing vocabulary for it:
#   §2023:5.3.3  "The rules of the PICTURE clause specified in 13.18.40.5, Editing rules, are General rules."
#   §2023:5.3.2  "The rules of the PICTURE clause specified in 13.18.40.6, Precedence rules, are syntax rules."
# (both validated with `scripts/spec/cite.py --check`). So this is the SAME defect class as the pluralisation
# above — a heading spelling the map did not know — not a change to what the denominator MEANS. 17 rules, all
# core PICTURE editing: 15 GR + 2 SR (the owner's decision).
# §2023:5.3 "Rules" itself stays OUT and is the reason the two above come in: it is the clause that DEFINES the
# taxonomy (§2023:5.3.1–5.3.3 is prose about what syntax and general rules are) and carries no numbered rules of its
# own, so there is nothing there to extract.
#
# ⛔ THE ONE KIND TABLE OF EVERY EDITION (kb/Work PB5256): 2002 and 2023 share the ISO arm, and the 1985 arm (rule_catalog_1985.py) types its headings with
# this table too, its PICTURE "Editing Rules" and "Precedence Rules" being the same rules; a 1985 paragraph of another
# name is typed by its row in UNHARVESTED_OF[1985] (spec-unharvested-rule-blocks-1985.json), never by a second table.
#
# ⛔ 2002's "Rounding rules" AND BARE "Rules" ARE GENERAL RULES, the kind 2023 gives each paired clause
# (the design owner's decision: type them, never adjudicate them away). §2002:5.2.2: "A general rule
# defines or clarifies the meaning or relationship of meanings of an element or set of elements." The three conditions
# headed "Rules" (§2002:8.8.4.1.4.2 condition-name, 8.8.4.1.5.2 switch-status, 8.8.4.1.6.2 sign) are 2023's §2023:8.8.4.5.3,
# 8.8.4.6.3 and 8.8.4.7.4, each headed "General rule(s)"; §2002:8.8.1.3.1.3 "Rounding rules" (when a standard intermediate
# data item is rounded) became §2023:11.9.11.2's General rules of the INTERMEDIATE ROUNDING clause, and 2023's own
# intermediate-data-item lists (§2023:8.8.1.4.2, 8.8.1.5.2) are admitted as GR. A taxonomy clause headed "Rules"
# (§2002:5.2, §2014:5.3, §2023:5.3) stays out through `IsoEdition.excluded_blocks`, which `extract` honours before it opens a block.
KINDS = {
    "syntax rule": "SR",
    "general rule": "GR",
    "argument rule": "AR", "argument": "AR",
    "returned value rule": "RV", "returned value": "RV",
    "editing rule": "GR",       # §2023:13.18.40.5 — typed by §2023:5.3.3, not a new kind
    "precedence rule": "SR",    # §2023:13.18.40.6 — typed by §2023:5.3.2, not a new kind
    "rounding rule": "GR",      # §2002:8.8.1.3.1.3, §2014:8.8.1.3.1.3.1-.4 — general rules by §2002:5.2.2, as §2023:11.9.11.2
    "rule": "GR",               # §2002:8.8.4.1.4.2, 8.8.4.1.5.2, 8.8.4.1.6.2 — as §2023:8.8.4.5.3-8.8.4.7.4
}

#: Heading titles that name a rule block in some spelling. Anything matching this and NOT resolving through
#: KINDS is a block the extractor would silently skip.
RULE_SHAPED = re.compile(r"\brules?\b", re.IGNORECASE)

#: The rule-shaped headings deliberately outside the denominator and the blocks that rightly yield no rule are each
#: edition's own facts: `IsoEdition.excluded_blocks` and `known_empty_blocks` (rule_catalog_1985.py holds 1985's).


def rule_text(lines: list[str]) -> str:
    """A numbered rule's catalog text from its lines (its first with its ordinal removed): one space between words."""
    return re.sub(r"\s+", " ", " ".join(x.strip() for x in lines)).strip()


def canonical_title(title: str) -> str:
    """Lower-case, de-punctuated, and SINGULARISED on both words of the block name.

    The standard is inconsistent in both positions independently — "Syntax rule" / "Syntax rules" /
    "Argument rules" / "Arguments rules" / "Arguments rule" all occur — so canonicalising is the only form that
    does not need a new map entry per combination.
    """
    t = title.strip().lower().rstrip(".")
    t = re.sub(r"\brules\b", "rule", t)
    t = re.sub(r"\barguments\b", "argument", t)
    t = re.sub(r"\bvalues\b", "value", t)      # §2023:15.69.4 "Returned values rules" — a THIRD pluralisation axis
    # 2014 prints 2002's one "Rounding rules" clause as one per rounding mode (§2014:8.8.1.3.1.3.1, "Rounding rules for
    # INTERMEDIATE ROUNDING IS NEAREST-AWAY-FROM-ZERO"): the same kind of block, qualified.
    t = re.sub(r"^rounding rule for .+$", "rounding rule", t)
    return t


def kind_of(title: str) -> str | None:
    return KINDS.get(canonical_title(title))


#: The title of a clause that PRINTS a construct's general format is `spec_headings.GENERAL_FORMAT_TITLE`: THE one
#: definition, shared with every script that asks the question (a sibling copy would miss the
#: one clause, §2023:14.9.7.2, that spells the noun "General forms").

#: A clause title that only INTRODUCES its construct and carries no block of its own ("14.9.7.1 General").
INTRO_TITLE = re.compile(r"general\.?", re.IGNORECASE)


def is_unrecognised_general(title: str) -> bool:
    """Does this heading OPEN with the word "General" and still name no block the extractor knows?

    ⛔ THE GUARD THAT WOULD HAVE SEEN §2023:14.9.7.2. Every guard before it asked "did a recognised
    block yield nothing" or "does a rule-shaped heading resolve", and a block heading spelt a way nobody listed is
    neither: it is never recognised, so it is never counted, so the denominator is short and every check is
    green. The only block-introducing titles the standard opens with "General" are the intro clause ("General"),
    the format clause (GENERAL_FORMAT_TITLE) and the general rules (KINDS); any other is a spelling variant of one
    of them or a new block kind, and either way a person decides.
    """
    t = title.strip()
    if not re.match(r"general\b", t, re.IGNORECASE):
        return False
    return not (INTRO_TITLE.fullmatch(t) or GENERAL_FORMAT_TITLE.fullmatch(t) or kind_of(t))


def unharvested_rule_blocks(lines: list[str], titles: dict[str, str],
                            heading: re.Pattern[str] = HEADING, furniture: re.Pattern[str] | None = None
                            ) -> dict[str, dict]:
    """Every clause whose BODY carries an ascending ``N)`` list that this extractor does not harvest.

    ⛔ ONE DEFECT CLASS, AND THE DETECTOR THAT SEES IT.
    The denominator comes up short when a heading spells no kind the literal map knows, or when a clause is typed only
    by §2023:5.3 (§2023:13.18.40.5/.6), and a HEADING-keyed guard cannot see the rest. ``RULE_SHAPED``
    reports a heading containing the word "rule" that ``KINDS`` cannot resolve, which is exactly why it cannot
    see this one: §2023:8.8.1.2 is headed *"Native, standard-binary, and standard-decimal arithmetic"* and its seven
    numbered rules sit under ordinary prose. A guard keyed on what a block is CALLED can never find a block that
    is called something else, so this one is keyed on what a block CONTAINS.

    ⚠ THE RESULT IS AN UPPER BOUND, NOT A DEFECT COUNT, AND IT MUST NOT BE ADDED TO THE DENOMINATOR WHOLESALE.
    The standard numbers ordinary prose enumerations the same way it numbers rules — §2023:8.3.2.2 "User-defined
    words" lists the KINDS of user-defined word, not fifteen requirements. Admitting all of them would be the
    mirror of the short denominator, and the denominator defines v1.0 (D13). So each clause is adjudicated and
    recorded in the committed manifest beside this script; this function only MEASURES. `heading` is the edition's
    numbered heading (`IsoEdition.heading`), and a page marker (`## Page N`, which the 2002 transcription keeps) is
    neither a heading nor the clause's body, nor is a line of the edition's page `furniture`.

    THE BLOCK KEY, every edition's: each clause measured carries the `digest` of its whole body
    (`text_units.digest`, as a unit's is its whole text's and 1985's scan keys its paragraphs), the key a block
    disposition's refuter record is held to (`text_units.block_refusal`), so a changed text matches no record.
    """
    found: dict[str, dict] = {}
    cur: tuple[str, str] | None = None
    body: list[str] = []

    def close() -> None:
        if cur is not None and kind_of(cur[1]) is None and (shape := ordinal_shape(body)) is not None:
            found[cur[0]] = {"title": cur[1], **shape, "digest": text_units.digest(" ".join(body))}

    for line in lines:
        if PAGE.match(line) or (furniture is not None and furniture.match(line)):
            continue
        if ANY_HEADING.match(line):
            if (m := heading.match(line)) and not line.lstrip().startswith("["):
                close()
                cur, body = (m.group("num"), m.group("title")), []
                continue
            close()
            cur, body = None, []
            continue
        if cur:
            body.append(line)
    close()
    return found


def ordinal_shape(body: list[str], ordinal: re.Pattern[str] = ORDINAL) -> dict | None:
    """THE content-keyed scan's measure of one clause or paragraph body, for every edition: how
    many column-0 ordinals continue an ascending list (`ordinals`), how many lists open at 1 (`lists`) and the longest
    single run (`longest`); None when the body carries no list. `ordinal` is the edition's rule ordinal, its number in
    the group `n` (2023's `1)`, 1985's `(1)`).

    ⛔ COUNT THE LISTS, NOT ONLY THE ITEMS — the distinction is the whole triage signal, and reporting only a total
    actively misleads. §2023:8.3.2.2 "User-defined words" reports 15 items, which reads like a numbered rule block; they
    are FIVE nested sub-lists inside prose, each restarting at 1 (1-2-3, 1-2, 1-6, 1-2, 1-2). The shape is no proof of
    normativity either way (the manifest's comment records the test that refuted that), which is why each clause is
    adjudicated; it is what makes a hundred clauses triageable at all. An ordinal that neither opens nor continues a list
    is a stray "3)" mid-prose and is not counted."""
    ordinals = lists = last = run = longest = 0
    for line in body:
        if (m := ordinal.match(line)) is None:
            continue
        n = int(m.group("n"))
        if n == 1:
            lists, last, run = lists + 1, 1, 1
        elif n == last + 1:
            last, run = n, run + 1
        else:
            continue
        ordinals += 1
        longest = max(longest, run)
    return {"ordinals": ordinals, "lists": lists, "longest": longest} if ordinals else None


#: THE COMMITTED MANIFEST of the content-keyed scan, per edition.
#: Each carries the same shape: `blocks`, a clause (an ISO edition: its number; 1985: its citation,
#: `§1985:VI.6.4.2`, since the base text and Amendment 1 both have an `A.2.1`) ⇒ its measured shape, its `disposition`
#: (`rules` with its `kind`, `not-rules` with `why`, or `pending`, never a decision) and the reason.
UNHARVESTED_OF = {year: REPO / "docs" / "rearchitecture" / f"spec-unharvested-rule-blocks{'' if year == 2023 else f'-{year}'}.json"
                  for year in (1985, 2002, 2014, 2023)}
#: THE STANDING LISTS of an edition, held once as data (element_standing.py): each catalog rule's
#: `status` is read from them, by the one call every arm makes (`element_standing.apply`). 1985's is the obsolete list
#: of §1985:C.1; 2002's are the archaic list of §2002:G.1 and the obsolete list of §2002:G.2; 2014's those of §2014:F.1 and §2014:F.2; 2023's are the archaic
#: list of §2023:F.1 and the obsolete list of §2023:F.2.
STANDING_OF = {edition: REPO / "docs" / "rearchitecture" / f"spec-element-standing-{edition}.json"
               for edition in (1985, 2002, 2014, 2023)}


def catalog_path(year: int) -> pathlib.Path:
    """The committed rule catalog of the held edition `year`: the schema's `editions.of` is its one home."""
    return REPO / inventory_schema.edition(year).catalog


def manifest_blocks(path: pathlib.Path) -> dict[str, dict]:
    """The `blocks` of a content-keyed scan manifest, or none while it does not exist."""
    return json.loads(path.read_text(encoding="utf-8"))["blocks"] if path.exists() else {}


def admitted_kinds(blocks: dict[str, dict]) -> dict[str, str | dict]:
    """The clauses a manifest ADMITS to the denominator (disposition `rules`) ⇒ their declared kind: so admitting a clause
    is a data edit with a recorded reason, never a code edit. ⛔ A kind need not be uniform across a clause, and the two
    non-uniform shapes are EXPLICIT so they cannot be confused (DEVLOG 1166 recorded the limit; these forms are its
    removal):
      "SR"                                   — every rule in the clause is this kind;
      {"sublists": {"1": "SR", "2": "GR"}}   — kind per SUB-LIST (§2023:8.3.2.2: five normative sub-lists, two constrain
                                               where words may be WRITTEN ⇒ SR per §2023:5.3.2, three state effect or
                                               treatment ⇒ GR per §2023:5.3.3);
      {"items": {"1": "SR", "4": "GR"}}      — kind per ITEM of a SINGLE list (§2023:8.3.3.3.2: items 1-3 constrain the
                                               literal's written form ⇒ SR, item 4 states its value ⇒ GR);
    and a sub-list's kind may itself be an `items` map, for a sub-list whose items differ
    ({"sublists": {"1": {"items": {"1": "GR", "3": "SR"}}, "2": "GR"}})."""
    return {sec: info["kind"] for sec, info in blocks.items() if info.get("disposition") == "rules"}


def rule_kind(kind: str | dict, sublist: int, ordinal: int) -> str | None:
    """The kind of rule `ordinal` of sub-list `sublist` in a clause admitted as `kind` (admitted_kinds' shapes), or None
    when the map does not name it: a manifest/segmentation DISAGREEMENT, which each arm reports, since writing a guessed
    kind would be the silent mis-typing the dict forms exist to prevent."""
    if isinstance(kind, str):
        return kind
    if "sublists" in kind:
        of_sublist = kind["sublists"].get(str(sublist))
        return of_sublist if of_sublist is None or isinstance(of_sublist, str) else rule_kind(of_sublist, 1, ordinal)
    if "items" in kind:
        return kind["items"].get(str(ordinal)) if sublist == 1 else None
    return None


def kinds_of(kind: str | dict) -> set[str]:
    """Every rule kind a clause admitted as `kind` (admitted_kinds' shapes) can give its rules."""
    if isinstance(kind, str):
        return {kind}
    return {k for shape in kind.values() for sub in shape.values() for k in kinds_of(sub)}


def unharvested_report(measured: dict[str, dict], declared: dict[str, dict], manifest: pathlib.Path,
                       label: str = "§") -> tuple[list[str], int]:
    """THE CONTENT-KEYED CHECK's report, for every edition: the scan's `measured` clauses against the committed manifest's
    `declared` ones. Returns the lines and the number of drifts (a clause measured and undeclared, declared and not
    measured, or measured with another ordinal count), each of which fails `--check`. `label` prefixes a manifest key
    where it prints (`§2023:` for an ISO edition's bare clause numbers; 1985's keys are citations already)."""
    added, removed, changed = unharvested_drift(measured, declared)
    pending = {s: v for s, v in declared.items() if v.get("disposition") == "pending"}
    out = ["",
           "⛔ CONTENT-KEYED SCAN — clauses carrying an ascending numbered list that this extractor does NOT harvest:",
           f"      {len(measured):4d} clauses, {sum(v['ordinals'] for v in measured.values()):5d} ordinals (an UPPER BOUND"
           " — see ordinal_shape)",
           f"      {len(pending):4d} clauses, {sum(v['ordinals'] for v in pending.values()):5d} ordinals awaiting a "
           "denominator disposition (fix-queue PB29)"]
    if added or removed or changed:
        out.append("")
        out.append("⛔ THE UNHARVESTED SET HAS DRIFTED FROM ITS MANIFEST — the denominator may now be short again.")
        out += [f"      + {label}{s} ({measured[s]['ordinals']} ordinals) '{measured[s]['title']}' — NEW, undeclared"
                for s in added]
        out += [f"      - {label}{s} — declared but no longer measured (harvested now, or the transcription moved)"
                for s in removed]
        out += [f"      ~ {label}{s}  {declared[s]['ordinals']} → {measured[s]['ordinals']} ordinals" for s in changed]
        out.append(f"   Adjudicate each and update {manifest.relative_to(REPO)}: a clause is either a RULE block")
        out.append("   (disposition 'rules' with its kind) or a prose enumeration (disposition 'not-rules', with why).")
    else:
        out.append("      ✓ matches the committed manifest exactly — no clause has silently left the denominator")
    return out, len(added) + len(removed) + len(changed)


def unharvested_drift(measured: dict[str, dict], declared: dict[str, dict]) -> tuple[list[str], list[str], list[str]]:
    """The clauses the scan measured and the manifest does not declare, declared and not measured, and measured
    with another ordinal count: the content-keyed check's three drifts, each sorted."""
    return (sorted(set(measured) - set(declared)), sorted(set(declared) - set(measured)),
            sorted(s for s in set(measured) & set(declared) if measured[s]["ordinals"] != declared[s]["ordinals"]))


def iso_units(ed: IsoEdition, lines: list[str], rules: list[dict], declared: dict[str, dict],
              margin: list | None = None) -> dict[str, list]:
    """THE UNITS OF UNNUMBERED TEXT of an ISO edition's normative region (decision PB5448 point 1), by
    clause, in the order of the text: every clause of `ed.normative` but a general format's is segmented by
    text_units.segment, with the edition's page furniture removed.

    ⛔ WHAT LIES IN A ROW'S TEXT IS NO UNIT. A clause whose numbered scan yields rows contributes only its LEAD-IN, the
    text before its first column-0 ordinal (the rows' text runs from that ordinal to the clause's end), and its MARGIN
    PARAGRAPHS: `margin` holds the paragraphs after a rule that the margin-level data measures at the block's margin
    (level 0, `measure_margin_levels.at_margin`), each a unit numbered on after the clause's own
    (text_units.numbered_on), and while pending also still in its rule's text (decision PB5448 point 4). An edition
    whose paragraphs after a rule are not measured (`IsoEdition.margins_measured`) gives none, so they stay in their
    rules' text. A clause whose numbered list a content-keyed `blocks` disposition holds
    (`not-rules`, or 2002's `pending`) contributes its text but not that list's items. A table a row of the clause names
    is that row's content (`held-by`), never a unit. `rules` holds the numbered rule rows (`shape` absent); it is read
    before the general formats' and the implementor-defined list's rows exist, so a general-format clause (its title
    says so: its FMT row holds its whole text) is skipped by its title, and the list's clause is a numbered one."""
    numbered = {r["section"] for r in rules if "shape" not in r} | {ed.doc_list}
    glued: dict[str, list] = {}
    for p in margin or ():
        glued.setdefault(p.clause, []).append(p.unit)
    named: dict[str, set[int]] = {}
    for r in rules:
        named.setdefault(r["section"], set()).update(text_units.tables_named(r["text"]))
    out: dict[str, list] = {}
    # The page of each line: a table part or a paragraph a page break cuts is read on across it (text_units.segment).
    # A transcription that keeps no pages (2023) reads one page throughout, so no break.
    pages = page_of(lines)
    for clause, title, start, end in citation.iso_regions(lines):
        if not ed.normative(clause) or GENERAL_FORMAT_TITLE.fullmatch(title.strip()) or clause in ed.conventions:
            continue
        body: list[tuple[int, str]] = []
        for no, line, skip in iso_body(ed, lines, start, end):
            if skip:
                continue
            if clause in numbered and ORDINAL.match(line):
                break
            body.append((no, line))
        # A list is held by its marker: a rule block's or a declared block's lists are the ones its
        # scan measures (ORDINAL); a prose clause, or one its block decides unit by unit (text_units.UNITS), holds none.
        prose = clause not in numbered and declared.get(clause, {}).get("disposition", text_units.UNITS) == text_units.UNITS
        units = text_units.numbered_on([u for u in text_units.segment(body, held=None if prose else ORDINAL,
                                                                      page=lambda no: pages[no - 1])
                                        if not (u.table and u.table in named.get(clause, ()))], glued.get(clause, []))
        if units:
            out[clause] = units
    return out


#: The transcriber's own note, a blockquote the standard does not print: on a figure (`> **Figure notes (…).** …`), on
#: a table's header (`> **Table note.** …`) or on the text (`> **Editorial note — not part of ISO/IEC 1989:2023.** …`).
#: A correction's note is `cite.CORRECTION_NOTE`.
TRANSCRIBER_NOTE = re.compile(r"^>\s*\*\*(?:Figure notes|Table note|Editorial note)\b")


def note_lines(lines: list[str]) -> list[bool]:
    """THE LINES THE STANDARD DOES NOT PRINT, ONE READING: for each line, whether it lies in a blockquote paragraph a
    correction (`CORRECTION_NOTE`) or another note of the transcriber (`TRANSCRIBER_NOTE`) opens, every `>` line after
    the opening included. Such a paragraph is no text of a rule (the rule scan of `extract`) nor of a unit (`iso_body`):
    a correction's quotes the defective printed form, a figure's names words the rule does not."""
    out: list[bool] = []
    for line in lines:
        out.append(bool(CORRECTION_NOTE.match(line) or TRANSCRIBER_NOTE.match(line)
                        or (out and out[-1] and line.startswith(">"))))
    return out


#: The classes of a clause body's line that is no text of the clause (`iso_body`), each named so a measure can count it.
ISO_NO_TEXT = ("editorial note", "furniture", "heading", "group label")


def iso_body(ed: IsoEdition, lines: list[str], start: int, end: int):
    """THE BODY OF AN ISO CLAUSE, ONE READING: each line of the region `start` (its heading) to `end`
    as (1-based line, text, the class of `ISO_NO_TEXT` it is, or "" for the clause's text). No text: an editorial
    note (`note_lines`), the edition's page furniture (a running header, a page marker or anchor, a footer), a heading,
    and an in-clause group label (`GROUP_LABEL`, "FORMAT 2"). The units (`iso_units`) and the prose-holes measure
    (catalog_prose_holes) read the body here, so the two agree on its text."""
    for i, note in enumerate(note_lines(lines[start + 1:end]), start=start + 1):
        line = lines[i]
        if note:
            yield i + 1, line, "editorial note"
        elif ed.running_header.match(line) or PAGE.match(line) or PAGE_ANCHOR.match(line) or ed.furniture.match(line):
            yield i + 1, line, "furniture"
        elif ANY_HEADING.match(line):
            yield i + 1, line, "heading"
        elif group_label(lines, i):
            yield i + 1, line, "group label"
        else:
            yield i + 1, line, ""



def band_formats(label: str) -> list[int]:
    """The FORMAT NUMBERS a printed band names: "FORMAT 2" -> [2], "FORMATS 1, 2 AND 4" -> [1, 2, 4].

    ⛔ A band that is not about formats ("SEQUENTIAL FILES", "ALL FORMATS", "CLASS SPECIFIER") names none and
    returns [] — "ALL FORMATS" is a band on its own, but it scopes a rule to no particular format, which is what
    an empty list says. The numbers are the clause's OWN (PRESENT WHEN's FORMAT 2 is not ACCEPT's), so a reader
    that keys on them must also key on the rule's section (`formats` in the inventory schema).
    """
    if not re.match(r"FORMATS?\b", label):
        return []
    return [int(n) for n in re.findall(r"\d+", label)]


def subject_for(num: str, titles: dict[str, str]) -> str:
    """The nearest enclosing ancestor section that is not itself a rule block — the construct being ruled."""
    parts = num.split(".")
    for cut in range(len(parts) - 1, 0, -1):
        parent = ".".join(parts[:cut])
        title = titles.get(parent)
        if title and kind_of(title) is None:
            return title
    return titles.get(num, "?")


# ── THE ISO EDITIONS: one extraction, a table of structure facts (kb/Work PB5256) ─────────────────────────────────────

@dataclasses.dataclass(frozen=True)
class IsoEdition:
    """THE STRUCTURE FACTS OF AN ISO-STRUCTURED EDITION, the one place they differ (kb/Work PB5256). ISO/IEC 1989:2002
    and ISO/IEC 1989:2023 are built alike: numbered clauses, a general format and Syntax and General rules per construct,
    Argument and Returned value rules per intrinsic function, an implementor-defined list in an annex, archaic and
    obsolete lists in another. The 2023 extraction reads the 2002 text unchanged into 2,990 rows
    with 13 findings, every one of them a fact below or a transcription defect: so the extraction is ONE (`extract`)
    and what differs is this data. The 1985 standard is not built like this (Roman sections, modules and levels, boxes,
    two amendments): its reader is rule_catalog_1985.py, which shares the heading rules, the kind table, the
    content-keyed scan and the standing lists with this one."""
    year: int
    #: Annex letters whose clauses are numbered like the body's and carry rule blocks: 2002's Annex A (normative) is the
    #: communications facility, specified in Syntax and General rules exactly as the body's constructs are. Every
    #: other annex is lists and informative text, read as 2023's annexes are (the implementor-defined list below).
    rule_annexes: str
    #: The implementor-defined language element list, one DOC row per item (2023: A.1; 2002: B.1).
    doc_list: str
    #: Rule-shaped headings DELIBERATELY outside the denominator, each with the reason it carries no extractable
    #: rule. ⛔ A guard that reports an expected condition on every run is a guard people learn to ignore — the same
    #: cry-wolf failure §0 names for line-number code-locations — so a decided exclusion is recorded HERE rather than
    #: left to reappear as a warning forever. Anything NOT in it still fails loudly.
    excluded_blocks: Mapping[str, str]
    #: Recognised rule blocks that legitimately yield ZERO numbered rules, so "0 rules" is the correct answer rather
    #: than a parse failure. Same cry-wolf argument as `excluded_blocks`.
    known_empty_blocks: Mapping[str, str]
    #: The CONVENTIONS clause's sub-clauses: prose DEFINING what a syntax, general, argument and returned-value rule is.
    #: They are rule-block headings that correctly contain no rules.
    conventions: frozenset[str]
    #: How the transcription's table of contents lists an entry (its number and its words), the independent witness of
    #: what the printed standard contains, and what it lists: "rule blocks" (2023's links every one) or "clauses"
    #: (2002's prints the clauses to the third level, each of which must be a heading of the transcription).
    toc: re.Pattern[str]
    toc_lists: str
    #: Do the rows carry the edition form of a catalog row, as 1985's do: an id prefixed with the year
    #: (`2002-SR-14.8.25.2-1`), the rule's `citation` (`§2002:14.8.25.2 SR1`) and its PDF `page`? 2023's rows predate
    #: the form; its ids are the 4,214-row store's file names and the key every reader of it uses.
    edition_rows: bool
    #: The normative annexes, whose text holds units as the body's clauses do (decision PB5448: 2023's Annexes A to C;
    #: 2002's A to D, each headed "(normative)"). The body's normative region is clause 6 on: clauses 1 to 3 (2002: 1
    #: and 2) are front matter and terms, and 4 and 5 (2002: 3 to 5) the frame, which enters by direct citation. The
    #: conformance clause (4 of 2023) states what the implementation documents and warns of; the conformance statement
    #: (docs/conformance/, sections 1, 2, 4 and 5) answers it, and the tests of the elements it names hold the warnings.
    normative_annexes: str = ""
    #: The clause of the intrinsic functions, where a rule is an argument or a returned-value rule (§2023:5.3.1).
    function_clause: str = "15"
    #: Are the paragraphs after a numbered rule measured on the PDF (decision PB5448 point 4)? Then
    #: `scripts/spec/data/margin-levels-<year>.json` records each one's printed level (measure_margin_levels.py), a
    #: level-0 paragraph is a unit, and a paragraph the data does not hold fails `--check`. Every held
    #: ISO edition's are; a new one's are not until its measurement is recorded, and stay in their rules' text.
    margins_measured: bool = False

    def normative(self, clause: str) -> bool:
        """Is `clause` in the normative region whose unnumbered text holds units (decision PB5448)?"""
        head = clause.split(".", 1)[0]
        return int(head) >= 6 if head.isdigit() else head in self.normative_annexes

    def unit_kinds(self, clause: str) -> set[str]:
        """The row kinds a unit of `clause` may take: SR and GR ("Except for intrinsic functions, rules are categorized
        as syntax rules and general rules", §2023:5.3.1), AR and RV in an intrinsic function's clause, and DOC in the
        implementor-defined list's annex (its general clauses keep SR and GR: 2023's 15.4.1 is admitted RV, its 15.1 is
        about every function)."""
        head = clause.split(".", 1)[0]
        return {"SR", "GR"} | ({"AR", "RV"} if head == self.function_clause else set()) | (
            {"DOC"} if head == self.doc_list.split(".", 1)[0] else set())

    @property
    def reconciled(self) -> bool:
        """Has the transcription been reconciled page by page against the printed standard? The fact is the ledger's
        (`verify_publishable.reconciled`: the reconciliation ledger records every page of the PDF), never a flag here.
        A reconciled edition's catalog holds no finding (`--check` fails on any). An unreconciled one's findings are
        FACTS ABOUT ITS TRANSCRIPTION, written into the catalog for the reconciliation to resolve, and
        `--check` fails when they differ from the committed ones: a finding is never skipped silently or guessed past."""
        import verify_publishable  # noqa: PLC0415  (the owner of the reconciliation ledgers)
        return verify_publishable.reconciled(self.year)

    @property
    def spec(self) -> pathlib.Path:
        return spec_pdf.markdown(self.year)

    @property
    def catalog(self) -> pathlib.Path:
        return catalog_path(self.year)

    @property
    def unharvested(self) -> pathlib.Path:
        return UNHARVESTED_OF[self.year]

    @property
    def standing(self) -> pathlib.Path:
        return STANDING_OF[self.year]

    @property
    def sublist_levels(self) -> pathlib.Path:
        """The PDF measurement of every sub-list's printed level (measure_sublist_levels.py): 2023's is DATA; another
        edition's file sits beside it, and while it is absent no sub-list of that edition is measured."""
        return SUBLIST_LEVELS if self.year == 2023 else SUBLIST_LEVELS.with_name(f"sublist-levels-{self.year}.json")

    @property
    def heading(self) -> re.Pattern[str]:
        """A numbered clause heading of this edition: the body's, and the rule-bearing annexes'."""
        return numbered_heading(self.rule_annexes)

    @property
    def running_header(self) -> re.Pattern[str]:
        return running_header(self.year)

    @property
    def furniture(self) -> re.Pattern[str]:
        return furniture(self.year)

    def label(self, clause: str) -> str:
        """`clause` in the edition form (`§2002:14.8.25.2`)."""
        return f"§{self.year}:{clause}"

    def rule_id(self, kind: str, section: str, ordinal: int | str, sublist: int = 1) -> str:
        """THE ROW KEY of a rule (DESIGN-spec-conformance-review.md §2, §10.1): `<kind>-<clause>-<n>`, a restarted list's
        `<kind>-<clause>-L<list>.<n>`, a format's `FMT-<clause>`, a prose paragraph's `<kind>-<clause>-p<n>`, prefixed with
        the year where the edition's rows carry it. THE STABILITY RULE follows from it: an id is a function of its
        clause, its kind and its printed number only, so regenerating the catalog after a correction keeps every id
        whose clause and rule number the correction did not change, and changes only the TEXT of a corrected rule."""
        prefix = f"{self.year}-" if self.edition_rows else ""
        if kind == "FMT":
            return f"{prefix}FMT-{section}"
        return f"{prefix}{kind}-{section}-{ordinal}" if sublist == 1 else f"{prefix}{kind}-{section}-L{sublist}.{ordinal}"

    def citation(self, section: str, kind: str | None = None, ordinal: int = 0, sublist: int = 1) -> str:
        """The citation of a row (`citation.render`): a numbered rule's `§2002:14.8.25.2 SR1` (`rule_designator`, the one
        writer of the designator); a format or an implementor-defined item cites its clause alone (no numbered `kind`).
        A row minted from a unit of unnumbered text appends the unit's designator (`extract`, `cite.unit_designator`)."""
        rule = citation.rule_designator(kind, ordinal, sublist) if kind in citation.RULE_KINDS else None
        return citation.render(citation.Citation(self.year, section, rule))


def numbered_heading(rule_annexes: str = "") -> re.Pattern[str]:
    """A numbered clause heading whose clause may also be one of `rule_annexes`' (`A.1.2.3`); `HEADING` without any."""
    if not rule_annexes:
        return HEADING
    return re.compile(rf"^#{{2,6}}\s+(?P<num>[{rule_annexes}](?:\.\d+)+|\d+(?:\.\d+)*)\s+(?P<title>.+?)\s*$")


def toc_pattern(form: str, rule_annexes: str = "") -> re.Pattern[str]:
    """How a table of contents lists an entry: 2023's rule-block entries are Markdown links (`[14.9.8.3 Syntax
    rules](#section-…)`); 2002's entries are the printed lines with their dot leaders (`5.2.1 Syntax rules . . . 19`),
    an annex's clause among them (`A.1 Data division . . . 655`)."""
    if form == "linked":
        return re.compile(r"\[(\d+(?:\.\d+)*)\s+((?:Syntax|General|Argument|Returned value)\s+rules?)\]\(#section-")
    return re.compile(r"^((?:[A-Z](?:\.\d+)+)|\d+(?:\.\d+)*)\s+(\S.*?)\s+\.(?:\s*\.)+\s*[0-9ivx]+\\?\s*$", re.M)


#: The heading of a table of contents' list of tables, which ends its list of clauses (2002's `### Tables`).
TOC_TABLES = re.compile(r"^#{1,6}\s+Tables\s*$")


#: THE TABLE. A new ISO edition is one row here, from its own text (never another edition's row).
ISO: dict[int, IsoEdition] = {
    2023: IsoEdition(
        year=2023, rule_annexes="", doc_list="A.1",
        excluded_blocks={
            "5.3": "defines the rule taxonomy itself (§2023:5.3.1–5.3.3 is prose about what syntax and general rules ARE) "
                   "and carries no numbered rules of its own — it is the clause that CLASSIFIES §2023:13.18.40.5/.6, which "
                   "is why those two are in KINDS. Owner decision 2026-07-30.",
        },
        known_empty_blocks={
            "15.4": "its numbered rules live in the SUB-CLAUSE §2023:15.4.1 'Numeric and integer functions', whose prose "
                    "heading KINDS does not recognise — so this heading resolves to RV and correctly yields nothing of "
                    "its own. ⛔ THIS WAS AN UNOWNED PARSE GAP FOR MONTHS and the content-keyed scan explained it "
                    "(fix-queue PB29, 2026-08-04): the same defect class as §2023:8.8.1, one level down. §2023:15.4.1 is now "
                    "ADMITTED in spec-unharvested-rule-blocks.json and contributes its 6 RV rules — including r1, 'the "
                    "returned value shall equal the value of the equivalent arithmetic expression', which PB38 and the "
                    "D3 correction both turn on. Declared here rather than left as a warning forever.",
            "13.18.40.6": "the PICTURE precedence rules are UNNUMBERED prose plus Table 10 and Table 11 — the normative "
                          "content IS the two precedence matrices, which have no per-rule ordinal to extract. Typed SR "
                          "by §2023:5.3.2 so the heading resolves; it contributes no rows. Owner decision 2026-07-30.",
        },
        conventions=frozenset({"5.3.2", "5.3.3", "5.3.4", "5.3.5"}),
        toc=toc_pattern("linked"), toc_lists="rule blocks", edition_rows=False,
        normative_annexes="ABC", margins_measured=True),
    2002: IsoEdition(
        year=2002, rule_annexes="A", doc_list="B.1",
        excluded_blocks={
            "5.2": "'Rules' defines the rule taxonomy itself (§2002:5.2: \"Except for intrinsic functions, rules are "
                   "categorized as syntax rules and general rules\"; §2002:5.2.1 to 5.2.4 define each kind in prose) and "
                   "carries no numbered rule, as §2023:5.3 does for 2023; it is the clause that types §2002:13.16.38.4 and "
                   "13.16.38.5, which is why KINDS types them.",
        },
        known_empty_blocks={
            "15.3": "its numbered rules live in the SUB-CLAUSE §2002:15.3.1 'Numeric and integer functions', whose prose "
                    "heading KINDS does not recognise, as §2023:15.4's live in §2023:15.4.1; this heading resolves to RV "
                    "and yields nothing of its own.",
            "13.16.38.5": "the PICTURE precedence rules are unnumbered prose and Table 11 and Table 12, as §2023:13.18.40.6 "
                          "is: typed SR by §2002:5.2.1 (\"The rules of the PICTURE clause specified in 13.16.38.5, "
                          "Precedence rules, are syntax rules\") so the heading resolves, with no row.",
        },
        conventions=frozenset({"5.2.1", "5.2.2", "5.2.3", "5.2.4"}),
        toc=toc_pattern("dotted"), toc_lists="clauses", edition_rows=True,
        normative_annexes="ABCD", margins_measured=True),
    2014: IsoEdition(
        year=2014, rule_annexes="", doc_list="A.1",
        excluded_blocks={
            "5.3": "'Rules' defines the rule taxonomy itself (§2014:5.3: \"Except for intrinsic functions, rules are "
                   "categorized as syntax rules and general rules\"; §2014:5.3.1 to 5.3.4 define each kind in prose) and "
                   "carries no numbered rule; it is the clause that types §2014:13.18.40.4 and 13.18.40.5, which is why "
                   "KINDS types them.",
        },
        known_empty_blocks={
            "8.8.1.3.1.3": "'Rounding rules for standard arithmetic' is one sentence that points to §2014:11.9.9; its rules "
                           "live in the SUB-CLAUSES §2014:8.8.1.3.1.3.1 to 8.8.1.3.1.3.4, one for each rounding mode, "
                           "each typed GR.",
            "15.4": "its numbered rules live in the SUB-CLAUSE §2014:15.4.1 'Numeric and integer functions', whose prose "
                    "heading KINDS does not recognise; this heading resolves to RV and yields nothing of its own.",
            "13.18.40.5": "the PICTURE precedence rules are unnumbered prose and Table 11 and Table 12: typed SR by "
                          "§2014:5.3.1 (\"The rules of the PICTURE clause specified in 13.18.40.5, Precedence rules, are "
                          "syntax rules\") so the heading resolves, with no row.",
        },
        conventions=frozenset({"5.3.1", "5.3.2", "5.3.3", "5.3.4"}),
        toc=toc_pattern("dotted"), toc_lists="clauses", edition_rows=True,
        normative_annexes="ABC", margins_measured=True),
}


def page_of(lines: list[str]) -> list[int]:
    """The PDF page of each line (`## Page N`, or the earlier transcription's `<a id="page-N">` anchor); 0 before the
    first marker and throughout a transcription that keeps no pages."""
    out, page = [], 0
    for line in lines:
        if (m := PAGE.match(line)) or (m := PAGE_ANCHOR.match(line)):
            page = int(m.group(1))
        out.append(page)
    return out


#: The earlier transcription's page anchor (the integrity critic's page bookkeeping).
PAGE_ANCHOR = re.compile(r'^<a id="page-(\d+)"></a>')


@dataclasses.dataclass(frozen=True)
class Finding:
    """One thing the extractor could not read as the standard, at its place in the transcription: a block that yields
    no rule, a heading no kind resolves, an ordinal no list explains, and the rest of `FINDING_KINDS`. `line` is the
    transcription's (1-based) and `page` the PDF page that holds it, 0 where the finding has no one line."""
    kind: str
    clause: str
    line: int
    page: int
    text: str

    def as_json(self) -> dict[str, Any]:
        return dataclasses.asdict(self)

    def __str__(self) -> str:
        where = (f" line {self.line}" if self.line else "") + (f" (PDF page {self.page})" if self.page else "")
        return f"[{self.kind}] {self.clause}{where}: {self.text}"


#: Every kind of finding, and what it is: the summary prints the count of each, so a new kind cannot hide in another's.
FINDING_KINDS = {
    "parse-gap": "a recognised rule block that yields no rule",
    "unrecognised-heading": "a rule-shaped heading no kind resolves: its rules are absent from the denominator",
    "unrecognised-general": "a heading opening 'General' that names no block this extractor knows",
    "unexplained-ordinal": "a column-0 ordinal no open list explains: kept in the rule it interrupts, never a row",
    "heading-label": "an in-clause group label transcribed as a Markdown heading (PB689)",
    "flattened-tail": "a nested list's tail transcribed at column 0, folded into its parent rule (PB698)",
    "unmeasured-sublist": "a restarted list no PDF measurement holds at the block's margin (PB55)",
    "undrawn-format": "a general-format clause whose transcription carries no diagram and no Format label",
    "unharvested-drift": "a numbered list outside a rule block that the content-keyed manifest does not declare as measured",
    "paragraph-admission": "a prose clause admission the transcription no longer supports",
    "toc-unseen": "a rule block (2023) or a clause (2002) the table of contents lists that the transcription never heads",
    "non-spec-text": "text inside the standard that is not the standard",
    "standing": "a disagreement of the archaic or obsolete lists' data with the text",
    "uncitable": "a row whose citation names no region of the transcription",
    "shared-citation": "two numbered rules that share one citation",
}


@dataclasses.dataclass
class IsoCatalog:
    """What `extract` read from one edition's text: its rows, its blocks, its findings and the report it prints."""
    rules: list[dict[str, Any]]
    blocks: int
    parse_gaps: list[dict[str, str]]
    findings: list[Finding]
    report: list[str]
    #: The content-keyed manifest's clauses that await a disposition: their rules are outside the denominator.
    pending: list[str] = dataclasses.field(default_factory=list)
    #: The units of unnumbered text, by clause (`iso_units`): the manifest's `paragraph-blocks` disposes of each.
    units: dict[str, list] = dataclasses.field(default_factory=dict)
    #: The rule blocks' lead-in paragraphs and the paragraphs after a rule (text_units.BlockParagraph): the margin-level
    #: measurement's calibration and candidates (measure_margin_levels.py).
    leads: list = dataclasses.field(default_factory=list)
    after: list = dataclasses.field(default_factory=list)
    #: A paragraph after a rule the margin-level data does not hold, and a record no paragraph has
    #: (measure_margin_levels.refusals): `--check` fails on any.
    margin_levels: list[str] = dataclasses.field(default_factory=list)
    #: The content-keyed scan's clauses (`unharvested_rule_blocks`: clause => {title, shape, digest}): the BLOCK KEY a
    #: block disposition is written and refuted against (import_dispositions.dispose_blocks).
    measured: dict[str, dict] = dataclasses.field(default_factory=dict)


def manifest_of(ed: IsoEdition, root: pathlib.Path = REPO) -> tuple[dict[str, dict], dict[str, dict]]:
    """The content-keyed manifest of `ed` in the tree at `root`: its declared `blocks`, and the dispositions of its units
    of unnumbered text (`paragraph-blocks`: clause ⇒ {title, why?, units: [{unit, digest, order, disposition, ...}]},
    `_comment` documents the key and is not a clause)."""
    path = root / ed.unharvested.relative_to(REPO)
    if not path.exists():
        return {}, {}
    raw = json.loads(path.read_text(encoding="utf-8"))
    return raw.get("blocks", {}), {s: v for s, v in raw.get(PARAGRAPH_BLOCKS, {}).items() if not s.startswith("_")}


#: The manifest's switch that makes a `not-rules` block without an UPHELD refuter record a refusal (text_units.
#: block_refusals): DATA, set by the step that refutes the edition's blocks.
NOT_RULES_REFUTED = "not-rules-refuted"


def refute_blocks_of(manifest: pathlib.Path) -> bool:
    """Whether `manifest` requires every `not-rules` block to name its UPHELD refuter record (`NOT_RULES_REFUTED`)."""
    return manifest.exists() and bool(json.loads(manifest.read_text(encoding="utf-8")).get(NOT_RULES_REFUTED))


@functools.lru_cache(maxsize=None)
def refuter_records(path: str, root: pathlib.Path = REPO) -> tuple[dict, ...] | None:
    """The refuter records of the JSON-lines file `path` (relative to the tree at `root`), or None when the tree has
    none: the one reader of a disposition's records (the dispositions audit, catalog_prose_holes)."""
    file = root / path
    if not path or not file.is_file():
        return None
    return tuple(json.loads(ln) for ln in file.read_text(encoding="utf-8").splitlines() if ln.strip())


#: The manifest's switch that says its `restates` and `not-a-rule` entries decided by reading still await their
#: refuter's pass: DATA, set when an edition's units are first decided (2014) and removed when the records are imported.
AWAITING_REFUTER = "awaiting-refuter"


def awaiting_refuter(manifest: pathlib.Path) -> bool:
    """Whether `manifest` says its reading-decided entries await their refuter (`AWAITING_REFUTER`)."""
    return manifest.exists() and bool(json.loads(manifest.read_text(encoding="utf-8")).get(AWAITING_REFUTER))


@functools.lru_cache(maxsize=None)
def source_of(year: int) -> "text_units.Source | None":
    """The held ISO edition `year` as a `same-as` entry of another edition's manifest reads it (text_units.Source): its
    committed dispositions and the words of its committed catalog's rows; None for an edition with no ISO reader."""
    if year not in ISO:
        return None
    declared, blocks = manifest_of(ISO[year])
    rules = inventory_schema.edition(year).rules()
    return text_units.Source(text_units.decided(blocks), declared, {r["id"]: text_units.digest(r["text"]) for r in rules},
                             {r["id"]: r["section"] for r in rules})


def unit_context(year: int, rules: list[dict]) -> "text_units.Context":
    """What the dispositions audit of `year`'s units checks a decided disposition against (text_units.Context), read from
    the edition's catalog rows `rules`: their ids, the openings of their sentences (the shape guard), whether their text
    names a clause or a table, the edition's verbal forms, its citable locators and printed pages (`citation.page_texts`),
    and the refuter records."""
    texts = [r["text"] for r in rules if r["kind"] != "FMT"]
    joined = "\n".join(texts)
    tables = {t for text in texts for t in text_units.tables_named(text)}
    universe = citation.universe(year) or frozenset()
    pages = {loc: [text_units.norm(t) for t in texts] for loc, texts in citation.page_texts(year).items()}

    def named(clause: str, u) -> bool:
        return (u.table in tables if u.table else False) or re.search(rf"(?<![\d.]){re.escape(clause.split(':')[-1])}"
                                                                      r"(?![\d])", joined) is not None

    def resolves(locator: str, title: str) -> bool:
        # A printed page (1985's "See page VI-13, The SPECIAL-NAMES Paragraph.") resolves only when its text prints the
        # title the pointer gives, so the pointer names something on that page; a clause by its locator.
        if locator in pages:
            return bool(title) and any(text_units.norm(title) in text for text in pages[locator])
        return locator.rstrip(".") in universe

    return text_units.Context(row_ids={r["id"] for r in rules}, shapes=text_units.openings(texts),
                              verbal=text_units.verbal_forms(year), named=named, resolves=resolves,
                              records=refuter_records, source=source_of,
                              words={r["id"]: text_units.digest(r["text"]) for r in rules},
                              sections={r["id"]: r.get("section", "") for r in rules},
                              clause_refusal=lambda clause, edition, theirs: clause_identity.refusal(
                                  clause_identity.held(year), clause, clause_identity.held(edition), theirs),
                              awaiting=awaiting_refuter(UNHARVESTED_OF[year]))


def measured_peers_of(ed: IsoEdition) -> set[str]:
    """The sub-lists the PDF measurement records at their block's own margin (level 0), keyed as `sublist_key` keys them."""
    path = ed.sublist_levels
    return ({m["key"] for m in json.loads(path.read_text(encoding="utf-8"))["sublists"] if m["level"] == 0}
            if path.exists() else set())


def margin_levels_of(ed: IsoEdition, root: pathlib.Path = REPO) -> dict[tuple[str, str, int], dict] | None:
    """The margin-level data of `ed` (measure_margin_levels.load), or None when its paragraphs after a rule are not
    measured (`IsoEdition.margins_measured`). A measured edition without its data file holds every paragraph after a
    rule unrecorded, so `--check` fails on each: never a silent empty."""
    if not ed.margins_measured:
        return None
    import measure_margin_levels  # noqa: PLC0415
    return measure_margin_levels.load(ed.year, root)


def iso_reading(ed: IsoEdition, lines: list[str], root: pathlib.Path = REPO) -> IsoCatalog:
    """THE ISO READER'S EXTRACTION of `lines` as the manifest and the margin-level data in the tree at `root` give it,
    without the citation check and the standing lists (its rows carry no `status`): the one reading every reader of an
    ISO edition's units makes (`units_by_locator`, which
    cite.py and catalog_prose_holes.py read, and measure_margin_levels.py, which measures its paragraphs after a rule)."""
    declared, paragraph_blocks = manifest_of(ed, root)
    return extract(ed, lines, declared, paragraph_blocks, measured_peers_of(ed), cite=False,
                   margin_levels=margin_levels_of(ed, root), standings=False)


def extract(ed: IsoEdition, lines: list[str], declared: dict[str, dict], paragraph_blocks: dict[str, dict],
            measured_peers: set[str], standing: pathlib.Path | None = None, cite: bool = True,
            refute_blocks: bool = False, margin_levels: dict[tuple[str, str, int], dict] | None = None,
            standings: bool = True) -> IsoCatalog:
    """THE ISO EXTRACTION, one for every ISO edition: read `lines` (the transcription of `ed`) into its rule rows, with
    the content-keyed manifest's `declared` blocks and `paragraph_blocks`, the sub-lists `measured_peers` holds at the
    margin and the standing lists at `standing` (the edition's, by default). Pure but for the standing lists' and the
    citations' reads: `--self-test` drives it on planted text. `cite` validates each row's citation against the
    edition's committed transcription, which a planted text is not. `margin_levels` is the edition's margin-level data
    (`margin_levels_of`: the printed level of every paragraph after a rule), or None for an
    edition whose paragraphs after a rule are not measured yet (`IsoEdition.margins_measured`). `standings` False reads
    no standing list and gives no row its `status`: the units' reader (`iso_reading`) needs neither, and the tests that
    run cite.py must not open the lists, which the inert lane classes as read by no test."""
    say_lines: list[str] = []
    say = say_lines.append
    findings: list[Finding] = []
    pages = page_of(lines)
    heading, running, furn = ed.heading, ed.running_header, ed.furniture

    def find(kind: str, clause: str, line: int, text: str) -> None:
        findings.append(Finding(kind, clause, line, pages[line - 1] if line else 0, text))

    # The clauses ADMITTED to the denominator by adjudication — section ⇒ declared rule kind. Read from
    # the manifest (admitted_kinds, the three kind shapes). A sub-list or item the map does not know is a
    # manifest/segmentation DISAGREEMENT and is FATAL at flush.
    admitted = admitted_kinds(declared)
    titles: dict[str, str] = {}
    title_line: dict[str, int] = {}

    # Pass 1 — every numbered heading, so a rule block can name its subject.
    for i, line in enumerate(lines, start=1):
        if (m := heading.match(line)) and not line.lstrip().startswith("["):
            titles.setdefault(m.group("num"), m.group("title"))
            title_line.setdefault(m.group("num"), i)

    # Pass 2 — walk rule blocks and collect ordinals.
    rules: list[dict] = []
    blocks_seen: list[tuple[str, str]] = []      # (section-number, kind)
    block_line: dict[tuple[str, str], int] = {}
    blocks_with_rules: set[tuple[str, str]] = set()

    page = 0
    cur: tuple[str, str] | None = None           # (section-number, kind) of the block being read
    buf: list[str] = []
    # The open rule's lines as (1-based line, text), its first with its ordinal removed: where its paragraphs after the
    # rule are read (text_units.paragraphs_after). `rule_bodies` holds each flushed rule's, by
    # clause, as (its designator, its lines).
    buf_lines: list[tuple[int, str]] = []
    rule_bodies: dict[str, list[tuple[str, list[tuple[int, str]]]]] = {}
    # Each numbered rule's row beside its lines: where the carve rewrites the text of a rule a decided margin paragraph
    # leaves (below).
    row_lines: list[tuple[dict, list[tuple[int, str]]]] = []
    ordinal = 0
    # A rule block can contain MORE THAN ONE numbered list — the standard restarts numbering under an unheaded
    # sub-list (e.g. §2023:7.2.3.4 General rules runs 1..n for COPY, then restarts 1..n for text-word matching). Keyed
    # on (kind, section, ordinal) alone, 173 rules collided and silently overwrote each other — which would have
    # carried the WRONG verdict forward on every inventory refresh. Track the sub-list and qualify the id.
    #
    # ⛔ SEGMENTATION IS DECIDED BY THE DELIMITER FORM AND THE INDENTED-RUN EVIDENCE, NEVER BY ORDINAL ARITHMETIC
    # ALONE. A rule such as "an ordinal that goes backwards opens a sub-list, and
    # the sub-list never returns to its parent" files top-level rules under sub-list ids the standard does
    # not use (SR-12.3.7.3-L7.18 for what the standard calls "§2023:12.3.7.3 syntax rule 18"). The mechanism, read
    # from the transcription itself:
    #   · whatever delimiter form a run opened with is that level's form; a change of form opens a NEST
    #     (§2023:15.68.3: `1\)..5\)`, nested `1...7.`, then `6\) 7\)` returning to the top level);
    #   · EXCEPT that the transcription also drifts form mid-run — §2023:13.18.40.3 writes SR 1-5 as `N.` and SR 6-37
    #     as `N\)` — so an ordinal that STRICTLY CONTINUES an open level's run (n == last+1) belongs to that
    #     level regardless of form, preferring a form-matched level when two continue with the same n (§2023:9.3.6);
    #   · EXCEPT that a column-0 ordinal continuing the most recent INDENTED run is the flattened TAIL of that
    #     nested list, not a rule (§2023:14.9.13.4 GR4a: `1\.-3\.` indented, `4.-6.` at column 0; §2023:15.30.3 RV2b).
    #     ⛔ That case never reaches `place()` any more — it is decided in the scan loop by `flattened_tail`
    #     and BUFFERED INTO THE PARENT RULE. Opening a sub-list here would give sub-item FRAGMENTS rows of their own
    #     while every other sub-item in the standard is folded, so an indentation accident at a page break would
    #     decide what a row IS.
    # A stack of open levels [form, sublist-index, last-ordinal] implements this; `levels[0]` is the block's top
    # level (sublist 1, plain ids). An ordinal none of these cases explains (`explained`) is NO RULE: it stays in the
    # text of the rule it interrupts and is a finding (kb/Work PB5256: §2002:15.16.2's table cell "00 through 99."
    # wrapped onto a line of its own and read as rule 99). Filing it as a nest of its own, as this scan did until
    # then, gave the denominator a row whose id and text were a guess.
    levels: list[list] = []                      # [form, sublist-index, last-ordinal], innermost last
    next_sublist = 2
    last_indented = 0
    cur_sublist = 1
    cur_kinds: dict[str, str] | None = None      # per-sublist kind map for a MIXED-kind admitted block
    # The page a rule STARTS on. flush() runs when the NEXT ordinal or heading arrives, by which time a
    # "## Page N" marker may already have advanced `page` — so flushing with the live value mis-attributes the
    # last rule of every block that ends near a page boundary (verified against the rendered PDF: GR-7.3.12.4-6
    # is printed on page 95 and was recorded as 96).
    rule_page = 0
    #: The printed in-clause GROUP LABEL in effect ("FORMAT 2", "SEQUENTIAL FILES", "ALL FORMATS") — the third way
    #: the standard scopes a rule, beside its clause and its words. Reset at every block heading;
    #: `rule_band` is the label in effect where the rule STARTED, captured like `rule_page` because flush() runs
    #: when the NEXT ordinal arrives, after a following label has already moved `band`.
    band = rule_band = ""
    noted = note_lines(lines)

    def flattened_tail(n: int, form: str) -> bool:
        """Is this column-0 ordinal the flattened TAIL of the nested list currently open in the rule's body?

        The precedence is `place()`'s, unchanged: a strict same-form continuation of the innermost open level is
        a real rule and wins outright (that is what keeps `GR3` with an indented `1.` to `3.` list from
        swallowing `4)`), and only then does an ordinal that continues the indented run count as the tail.
        """
        if not levels or not last_indented:
            return False
        form0, _sublist, last = levels[-1]
        if form == form0 and n == last + 1:
            return False
        return n == last_indented + 1

    def explained(n: int, form: str) -> bool:
        """Does one of `place`'s cases file this column-0 ordinal: a continuation of the innermost level, a same-form
        restart, a continuation of any open level, or a list's opening?"""
        if not levels:
            return True
        top = levels[-1]
        return ((form == top[0] and n <= top[2] + 1) or any(n == lv[2] + 1 for lv in levels) or n == 1)

    def place(n: int, form: str) -> int:
        """File a column-0 ordinal on the level stack (one `explained` admits); returns the sub-list index for its id."""
        nonlocal levels, next_sublist, last_indented
        if not levels:
            levels = [[form, 1, n]]
            last_indented = 0
            return 1
        top = levels[-1]
        # 1. strict same-form continuation of the innermost open level
        if form == top[0] and n == top[2] + 1:
            top[2] = n
            last_indented = 0
            return top[1]
        # 2. (was: the flattened tail of an indented nested list — now handled by `flattened_tail` in the scan
        #    loop, which folds it into the parent rule instead of giving the fragment a row. PB698.)
        # 3. a same-form restart — a new sub-list, nested on the stack so its parent's run stays open
        if form == top[0] and n <= top[2]:
            levels.append([form, next_sublist, n])
            next_sublist += 1
            last_indented = 0
            return levels[-1][1]
        # 4. an ordinal that strictly continues an OPEN level's run closes every level above it and continues
        #    it — the form may drift (§2023:13.18.40.3). Form-matched levels win over form-drifted ones (§2023:9.3.6).
        for form_matched in (True, False):
            for i in range(len(levels) - 1, -1, -1):
                if n == levels[i][2] + 1 and (levels[i][0] == form) == form_matched:
                    del levels[i + 1:]
                    levels[i][0] = form
                    levels[i][2] = n
                    last_indented = 0
                    return levels[i][1]
        # 5. an opening ordinal — a new nest
        if n == 1:
            levels.append([form, next_sublist, n])
            next_sublist += 1
            last_indented = 0
            return levels[-1][1]
        raise AssertionError(f"place({n}{form}) was given an ordinal `explained` refuses")

    def flush() -> None:
        nonlocal buf, buf_lines, ordinal
        if cur and ordinal and (text := rule_text(buf)):
            sec, kind = cur
            if cur_kinds is not None:
                kind = rule_kind(cur_kinds, cur_sublist, ordinal)
                if kind is None:
                    # A sub-list or item the map does not know is a manifest/segmentation DISAGREEMENT —
                    # writing a guessed kind would be the silent mis-typing the dict form exists to prevent.
                    sys.exit(f"FATAL: {sec} sub-list {cur_sublist} ordinal {ordinal} has no kind in its "
                             f"per-sublist/per-item manifest entry ({json.dumps(cur_kinds)}). Re-adjudicate "
                             f"the clause against the current segmentation before regenerating.")
            row = {"id": ed.rule_id(kind, sec, ordinal, cur_sublist)}
            if ed.edition_rows:
                row["citation"] = ed.citation(sec, kind, ordinal, cur_sublist)
            row |= {
                "section": sec,
                "kind": kind,
                "ordinal": ordinal,
                "sublist": cur_sublist,
                "subject": subject_for(sec, titles),
                "text": text,
            }
            if ed.edition_rows:
                row["page"] = rule_page
            if rule_band:
                row["band"] = rule_band
                if numbers := band_formats(rule_band):
                    row["band-formats"] = numbers
            rules.append(row)
            blocks_with_rules.add(cur)
            rule_bodies.setdefault(sec, []).append((citation.rule_designator(kind, ordinal, cur_sublist), buf_lines))
            row_lines.append((row, buf_lines))
        buf, buf_lines, ordinal = [], [], 0

    for line_no, line in enumerate(lines, start=1):
        if m := PAGE.match(line):
            page = int(m.group(1))
            continue
        # ANY heading closes the current rule block. Terminating only on a NUMBERED heading let §2023:16.2.2.2 — the
        # last rule block in the standard's body — run straight through the un-numbered annex headings ("## Annex
        # A (normative)"), turning every "N." line in Annexes A-F into a fake rule: 601 phantoms in one block.
        # A block that never ends is as wrong as a block never seen, and inflates the denominator instead of
        # shortening it, which is the more dangerous direction because it looks like thoroughness.
        if running.match(line) or furn.match(line):
            continue
        # ⛔ AN IN-CLAUSE GROUP LABEL IS NOT A BLOCK BOUNDARY AND IS NOT RULE TEXT. It is
        # skipped in ONE place, before both the heading branch and the buffering branch, so the truncation and
        # the contamination cannot come back independently. Only inside an open block: outside one, an all-caps
        # heading is a document division ("## BIBLIOGRAPHY") and must keep terminating nothing.
        if cur is not None and (gl := group_label(lines, line_no - 1)):
            if line.lstrip().startswith("#"):
                find("heading-label", ed.label(cur[0]), line_no,
                     f"the group label '{gl.group('label')}' is a Markdown heading; the printed standard sets it in "
                     "body type: demote it to a plain line")
            band = gl.group("label").strip()     # the band the NEXT rule is printed under (a field, never text)
            continue
        if ANY_HEADING.match(line) and not heading.match(line):
            flush()
            cur = None
            continue
        if (m := heading.match(line)) and not line.lstrip().startswith("["):
            flush()
            num, title = m.group("num"), m.group("title")
            # ⛔ A CLAUSE MAY BE A RULE BLOCK WITHOUT ITS HEADING SAYING SO, AND THAT IS DECLARED IN DATA, NOT
            # HERE. §2023:8.8.1.2 is headed "Native, standard-binary, and standard-decimal
            # arithmetic" and carries seven numbered rules —
            # §2023:5.3.1 settles that they ARE rules ("Except for intrinsic functions, rules are categorized as
            # syntax rules and general rules", validated with cite.py). Adding such titles to KINDS would be a
            # hand-maintained list of prose headings, which is the shape this project keeps deleting; the
            # ADMITTED set lives in the edition's content-keyed manifest beside the reason each was admitted, and
            # the same file's `pending` rows are the worklist of clauses nobody has judged yet.
            # An EXCLUDED block is outside the denominator whatever its title types it as: §2023:5.3 and §2002:5.2,
            # headed "Rules", define the taxonomy and carry no rule (KINDS types a bare "Rules" heading).
            k = None if num in ed.excluded_blocks else kind_of(title) or admitted.get(num)
            levels, next_sublist, last_indented, cur_sublist = [], 2, 0, 1
            band = ""
            if isinstance(k, dict):
                # Per-sublist kinds: cur carries a hashable token for the seen/with-rules bookkeeping; the
                # real kind is resolved per rule at flush() from cur_kinds.
                cur, cur_kinds = (num, "MIXED"), k
                blocks_seen.append(cur)
            elif k:
                cur, cur_kinds = (num, k), None
                blocks_seen.append(cur)
            else:
                cur, cur_kinds = None, None
            if cur is not None:
                block_line.setdefault(cur, line_no)
            continue
        if cur is None:
            continue
        # ⛔ A NOTE OF THE TRANSCRIBER IS NOT RULE TEXT (R66). `> ⚠ **CORRECTED — see the Addendum (Cn).**` flags a line
        # the transcription corrects and QUOTES THE PRINTED FORM so cite.py finds either; buffered into the rule it would
        # put the defective printed text inside the catalog's rule text, beside the corrected one (`note_lines`).
        if noted[line_no - 1]:
            continue
        if m := ORDINAL.match(line):
            n, form = int(m.group("n")), m.group("form")
            # ⛔ A FLATTENED NESTED-LIST TAIL IS PART OF ITS PARENT RULE, NOT A ROW (kb/Work PB698). Decided BEFORE the
            # flush, because flushing is what would have ended the parent rule and started a new one.
            if ordinal and flattened_tail(n, form):
                find("flattened-tail", ed.label(cur[0]), line_no,
                     f"'{n}{form} {m.group('text')[:80]}' continues the indented list above it at column 0: folded into "
                     "its parent rule; indent it to its printed level (cite.py reports its path wrong until then)")
                last_indented = n
                buf.append(line)
                buf_lines.append((line_no, line))
                continue
            if ordinal and not explained(n, form):
                find("unexplained-ordinal", ed.label(cur[0]), line_no,
                     f"'{n}{form} {m.group('text')[:80]}' continues no open list (levels "
                     f"{[(f, s, l) for f, s, l in levels]}, indented run {last_indented}): kept in the text of rule "
                     f"{ordinal}, never a row of its own")
                buf.append(line)
                buf_lines.append((line_no, line))
                continue
            flush()
            cur_sublist = place(n, form)
            ordinal = n
            rule_page = page
            rule_band = band
            buf = [m.group("text")]
            buf_lines = [(line_no, m.group("text"))]
        elif ordinal:
            if im := INDENTED_ORDINAL.match(line):
                last_indented = int(im.group("n"))
            buf.append(line)
            buf_lines.append((line_no, line))
    flush()

    # ---- THE UNITS OF UNNUMBERED TEXT, and the rows a disposition makes of them (decision PB5448) ---
    # Every margin paragraph, numbered prose item and table unit of the normative region is segmented ONCE
    # (`iso_units`, text_units.segment); the content-keyed manifest's `paragraph-blocks` holds each unit's disposition,
    # keyed by its text's digest (text_units.audit refuses a unit without one and one without its unit). A unit whose
    # disposition is a row kind is a row of the catalog, as one row per numbered rule is a rule block's
    # (§2023:9.1.16 to 9.1.18 state record locking as running prose); a pending unit is outside the denominator
    # and counted (`catalog_document`'s `outside-denominator`).
    paragraph_defects: list[str] = []
    # THE PARAGRAPHS AFTER A RULE (decision PB5448 point 4): every later paragraph a numbered
    # rule's text holds is a candidate margin paragraph; the margin-level data, measured on the edition's PDF
    # (measure_margin_levels.py), makes each it prints at the block's margin (level 0) a unit of the clause, and holds
    # every candidate to the data. While pending, such a unit ALSO stays in its rule's text (design point 4).
    def page_at(no: int) -> int:
        return pages[no - 1]
    after = [p for sec, bodies in rule_bodies.items() for p in text_units.paragraphs_after(sec, bodies, page_at)]
    margin_refusals: list[str] = []
    margin: list[text_units.BlockParagraph] = []
    if margin_levels is not None:
        import measure_margin_levels  # noqa: PLC0415  (it reads this module's extraction as the ISO editions' reader)
        margin_refusals = measure_margin_levels.refusals(after, margin_levels)
        margin = measure_margin_levels.at_margin(after, margin_levels)
    units = iso_units(ed, lines, rules, declared, margin)
    # The lead-ins (the measurement's calibration): a rule block's paragraphs before its first rule.
    leads = [p for sec, bodies in rule_bodies.items() for p in text_units.lead_paragraphs(
        sec, [u for u in units.get(sec, []) if u.line < bodies[0][1][0][0]], page_at)]
    decided = {clause: {(e.get("digest"), e.get("order", 0)): e.get("disposition") for e in es}
               for clause, es in text_units.entries_of(paragraph_blocks).items()}
    for sec, of_clause in units.items():
        for u, order in text_units.keyed(of_clause):
            k = decided.get(sec, {}).get((u.digest, order))
            if k not in text_units.ROW_KINDS:
                continue
            row = {"id": ed.rule_id(k, sec, u.label)}
            if ed.edition_rows:
                # A row names ONE rule, as 1985's mint cites its units (rule_catalog_1985.mint): an
                # item by the numbered designator its id already is, any other unit by its own (`p3`, `Table 4 row 2`).
                row["citation"] = (ed.citation(sec, k, u.ordinal, u.sublist)
                                   if u.shape == "item" and k in citation.RULE_KINDS
                                   else f"{ed.citation(sec)} {unit_designator(u.label)}")
            row |= {"section": sec, "kind": k, "ordinal": u.ordinal, "sublist": u.sublist,
                    "subject": subject_for(sec, titles), "shape": u.shape, "text": u.text}
            if ed.edition_rows:
                # The page the unit prints on, as a numbered rule's is its own: an annex's clause heading ("Annex A")
                # is no ISO_HEADING, and a clause's later unit need not print on its heading's page.
                row["page"] = page_at(u.line)
            rules.append(row)

    # ---- completeness self-check -----------------------------------------------------------------------------
    # The CONVENTIONS clause's sub-clauses (§2023:5.3.2-5.3.5, §2002:5.2.1-5.2.4) are prose DEFINING what a
    # syntax/general/argument/returned-value rule is. They are rule-block headings that correctly contain no rules.
    # Every other empty block is a parse gap.
    # A typed block whose rule is printed unnumbered holds its paragraph rows instead (paragraph-blocks, above).
    prose_rows = {r["section"] for r in rules if r.get("shape") == "paragraph"}
    gaps = [b for b in blocks_seen if b not in blocks_with_rules and b[0] not in ed.conventions
            and b[0] not in prose_rows]

    # ---- General formats — the SYNTAX DIAGRAMS ---------------------------------------------------------------
    # These are the artifacts the ANTLR grammar was written FROM, and the ones transcription loss damages most
    # (a dropped choice-indicator bar makes legal source look illegal). They carry no numbered ordinals, so the
    # rule scan never saw them and the denominator omitted all 320. Each becomes one FMT row: the unit of
    # "verify this diagram against the grammar rule that implements it".
    #
    # ⛔ A ROW IS A FORMAT THE CLAUSE PRINTS, NOT A HEADING THAT SAYS "General formats" (kb/Work PB1536 Q2). The
    # scan must not emit a row for ANY heading so titled: else §2023:5.2 — the description-techniques clause ABOUT
    # general formats, whose only body is its own sub-clause §2023:5.2.1 — would manufacture FMT-5.2: a GAP row whose
    # "text" is a bare anchor, which no grammar rule could ever implement. So a candidate heading yields a row
    # only when its body carries what §2023:5.2.1 says a general format IS: a diagram, or the numbered-and-named
    # "Format N" labels of a multi-format construct ("the general format is separated into multiple formats that
    # are numbered and named" — cite.py --check 5.2.1 → OK). A candidate without either is one of two shapes,
    # and they are told apart structurally rather than by a list of section numbers:
    #   · a PARENT clause — its next numbered heading is its own sub-clause (§2023:5.2 → §2023:5.2.1): the clause is a
    #     topic, not a construct's format. Skipped, and printed, so the exclusion is an observation.
    #   · a LEAF whose diagram the TRANSCRIPTION LOST (§2023:15.78.2 REVERSE printed its format as bare text until
    #     wave 60): still a row — dropping it would shrink the denominator silently — and a LOUD self-check
    #     failure (`--check` exits 1), because the grammar cannot be verified against a diagram that is not there.
    # `CatalogCoverageDriftTests.EveryFmtRow_CarriesADiagramOrAFormatLabel` holds the same bar over the written
    # catalog, independently of this code. A page marker inside the body (`## Page N`, which 2002's transcription
    # keeps) is no part of the format.
    fmt_sections: list[tuple[str, int]] = []   # (section, heading-line)
    unrecognised_general: list[tuple[str, str]] = []   # headings opening "General" that name no known block kind
    numbered_at: list[tuple[int, str]] = []    # every numbered heading, in order — to see a candidate's next one
    for i, line in enumerate(lines):
        if (m := heading.match(line)) and not line.lstrip().startswith("[") and not PAGE.match(line):
            numbered_at.append((i, m.group("num")))
            if GENERAL_FORMAT_TITLE.fullmatch(m.group("title").strip()):
                fmt_sections.append((m.group("num"), i))
            elif is_unrecognised_general(m.group("title")):
                unrecognised_general.append((m.group("num"), m.group("title").strip()))
                find("unrecognised-general", ed.label(m.group("num")), i + 1,
                     f"'{m.group('title').strip()}' opens with 'General' and names no block this extractor knows")
    next_numbered = {at: nxt for (at, _), (_, nxt) in zip(numbered_at, numbered_at[1:])}

    fmt_parents: list[str] = []     # candidate headings that are clauses ABOUT formats, not a construct's format
    fmt_undrawn: list[str] = []     # leaf format clauses whose transcription carries no diagram — a repair
    for sec, at in fmt_sections:
        body: list[str] = []
        for line in lines[at + 1:]:
            if ANY_HEADING.match(line) and not running.match(line) and not PAGE.match(line):
                break
            if not PAGE.match(line):
                body.append(line)
        text = NEXT_ANCHOR.sub("", "\n".join(body)).strip()
        has_diagram = bool(FMT_DIAGRAM.search(text))
        labels = len(FMT_LABEL.findall(text))
        if not has_diagram and not labels:
            if next_numbered.get(at, "").startswith(sec + "."):
                fmt_parents.append(sec)
                continue
            fmt_undrawn.append(sec)
            find("undrawn-format", ed.label(sec), at + 1,
                 f"the general format of {subject_for(sec, titles)} carries no diagram and no Format label: render "
                 "the printed page and restore it")
        row = {"id": ed.rule_id("FMT", sec, 0)}
        if ed.edition_rows:
            row["citation"] = ed.citation(sec)
        row |= {
            "section": sec, "kind": "FMT", "ordinal": 0, "sublist": 1,
            "subject": subject_for(sec, titles),
            # How many numbered Formats the section declares — Format 1 / Format 2 usually map to DIFFERENT
            # grammar alternatives, so this is a size signal for the verification work, not decoration.
            "formats": labels or 1,
            "has_diagram": has_diagram,
            "has_figure_notes": "Figure notes" in text,
            "text": re.sub(r"\s+", " ", text),
        }
        if ed.edition_rows:
            row["page"] = pages[at]
        rules.append(row)

    # ---- The implementor-defined language element list (2023: Annex A.1; 2002: Annex B.1) --------------------
    # D13 defines "100% conforming" as the mandatory core complete PLUS every required implementor-documentation
    # item, so these ARE inventory rows and were missing from the denominator entirely. 2023 heads it
    # "### **A.1 ...**" — bold inside the heading, so it carries no leading digit and the numbered-heading scan
    # never saw it. Items are "N) <header> (<paraphrase>). This item is <required|optional|conditionally
    # required>. This item [, if provided ...,] shall be documented ... (<cross-reference>)".
    doc_heading = re.compile(rf"^#{{2,6}}\s+\*{{0,2}}{re.escape(ed.doc_list)}\b")
    a1_start = next((i for i, l in enumerate(lines) if doc_heading.match(l)), None)
    if a1_start is not None:
        buf, ordinal, rule_page = [], 0, pages[a1_start]

        def flush_a1() -> None:
            nonlocal buf, ordinal
            if ordinal and (text := re.sub(r"\s+", " ", " ".join(x.strip() for x in buf)).strip()):
                # Classify from the item's OWN words. Three items (28, 176, 200) do not use the standard
                # "This item is X" clause, and defaulting them to "required" silently inflated that bucket by
                # exactly 3 — the discrepancy against DEVLOG 932's independent count. An item that states no
                # requirement is marked UNCLASSIFIED and surfaced, never bucketed by assumption.
                low = text.lower()
                if "conditionally required" in low or "this item is conditional" in low:
                    req = "conditionally required"
                elif "this item is optional" in low or "feature is optional" in low:
                    req = "optional"
                elif "this item is required" in low:
                    req = "required"
                else:
                    req = "unclassified"
                row = {"id": ed.rule_id("DOC", ed.doc_list, ordinal)}
                if ed.edition_rows:
                    row["citation"] = ed.citation(ed.doc_list)
                row |= {"section": ed.doc_list, "kind": "DOC", "ordinal": ordinal, "sublist": 1,
                        "subject": text.split(".")[0][:120], "requirement": req,
                        "documented": "shall be documented" in low, "text": text}
                if ed.edition_rows:
                    row["page"] = rule_page
                rules.append(row)
            buf, ordinal = [], 0

        for i, line in enumerate(lines[a1_start + 1:], start=a1_start + 1):
            if PAGE.match(line):
                continue
            if running.match(line) or furn.match(line):
                continue
            if ANY_HEADING.match(line):          # the next annex clause (or any later heading) ends the list
                flush_a1()
                break
            if m := ORDINAL.match(line):
                flush_a1()
                ordinal, rule_page = int(m.group("n")), pages[i]
                buf = [m.group("text")]
            elif ordinal:
                buf.append(line)
        else:
            flush_a1()

    # THE CARVE (decision PB5448 point 4): a DECIDED margin paragraph leaves the text of the rule it
    # follows, as a 1985 one does (`text_units.carved_lines`, the one carve of every edition), so its words are counted
    # once: in its own row (made above), or nowhere when it is `restates` or `not-a-rule`. A pending one stays.
    if carved := text_units.carved_lines(units, margin, paragraph_blocks, lambda _clause, u: u.lines):
        for row, body in row_lines:
            if any(no in carved for no, _ in body):
                row["text"] = rule_text([x for no, x in body if no not in carved])
    if margin_levels is not None:
        tally = measure_margin_levels.tally(list(margin_levels.values()))
        say(f"{'⛔' if margin_refusals else '✓'} {len(after)} paragraphs after a rule, by printed level "
            f"({measure_margin_levels.data_path(ed.year).relative_to(REPO).as_posix()}): "
            + ", ".join(f"{k} {n}" for k, n in tally.items()) + f"; {len(margin)} margin paragraphs are units"
            + "".join(f"\n      ⛔ {r}" for r in margin_refusals))
    else:
        say(f"   {len(after)} paragraphs after a rule, not measured (IsoEdition.margins_measured, kb/Work PB5449 item "
            "3): each stays in its rule's text")

    # ---- THE DISPOSITIONS AUDIT of the units: read now that every row exists, since a `restates` may
    # name a general format's or an implementor-defined item's row and the shape guard reads every row's sentences.
    ctx = unit_context(ed.year, rules)
    # The content-keyed scan (`unharvested_rule_blocks`, checked against the manifest below): its block key holds each
    # refuted block to the text its record read.
    measured = unharvested_rule_blocks(lines, titles, heading, furn)
    for defect in text_units.audit(units, paragraph_blocks, ed.label, ed.unit_kinds, ctx) + text_units.block_refusals(
            declared, ctx, required=refute_blocks, measured=measured, label=ed.label):
        paragraph_defects.append(defect)
        find("paragraph-admission", defect.split(" ", 1)[0].rstrip(":"), 0, defect)

    # ---- integrity critic: the transcription must contain the STANDARD, not a description of it -------------
    # Page 28 was found to hold an AI-generated SUMMARY of the Introduction plus a refusal message ("I can quote
    # specific short passages ... but I'm not able to reproduce the full page verbatim"), presented as spec
    # content. That is categorically worse than OCR loss: the text is not the standard at all, so any rule or
    # citation derived from it is unfounded, and it destroyed the sentence naming which annexes are NORMATIVE.
    # A whole-file sweep found this on exactly one page — this check exists so it stays that way.
    #
    # LOUD FAILURE IS THE RULE. A page that cannot be transcribed verbatim is never summarised — it carries the
    # sanctioned marker `<!-- TRANSCRIPTION-FAILED: page N — reason -->` and nothing else. That marker is
    # greppable, counted, and impossible to mistake for the standard, whereas a summary READS like content, which
    # is exactly why page 28's hole survived for months. A known missing page is recoverable; a page quietly
    # replaced by prose ABOUT the page is not. (DESIGN §1.4 applied to the spec itself.) Every hit is a finding: the
    # catalog stays regenerable while the reconciliation is still being collected, and `--check` refuses to call a
    # reconciled transcription sound while any page of it is not the standard.
    for i, line in enumerate(lines, start=1):
        for pat, label in META:
            if pat.search(line):
                find("non-spec-text", f"PDF page {pages[i - 1]}", i, f"[{label}] {line.strip()[:100]}")
                break

    # ---- completeness critic: the spec's own TOC ------------------------------------------------------------
    # The empty-block check has a BLIND SPOT — it can only verify blocks it RECOGNISED. A block whose heading was
    # never matched (an unhandled title form, or a heading a page break demoted to bold text and stripped of its
    # anchor, which has happened in this transcription) is invisible to it. The TOC is an independent witness of
    # what the printed standard contains, so cross-check against it.
    # 2023's TOC links every rule block; 2002's prints the clauses to the third level only (six rule blocks among
    # them), so its witness is every clause it lists, before its list of tables: each must be a heading of the
    # transcription with the TOC's own title.
    end = next((i for i, ln in enumerate(lines) if TOC_TABLES.match(ln)), len(lines)) if ed.toc_lists == "clauses" \
        else len(lines)
    text_all = "\n".join(lines[:end])
    starts = list(itertools.accumulate((len(ln) + 1 for ln in lines[:end - 1]), initial=0))
    toc = {(m.group(1), re.sub(r"\s+", " ", m.group(2)).strip().lower().rstrip("."),
            bisect.bisect_right(starts, m.start())) for m in ed.toc.finditer(text_all)}
    seen = ({(n, (titles.get(n) or "").strip().lower().rstrip(".")) for n, _ in blocks_seen}
            if ed.toc_lists == "rule blocks" else
            {(n, re.sub(r"\s+", " ", t).strip().lower().rstrip(".")) for n, t in titles.items()})
    unseen = sorted(((n, k, ln) for n, k, ln in toc if (n, k) not in seen and ed.heading.match(f"## {n} {k}")),
                    key=lambda x: [int(p) if p.isdigit() else -1 for p in x[0].split(".")])
    for n, k, ln in unseen:
        find("toc-unseen", ed.label(n), ln, f"the table of contents lists '{n} {k}', which the transcription never heads "
                                            f"as {'a rule block' if ed.toc_lists == 'rule blocks' else 'a clause'}")

    # Rule ids are the inventory's PRIMARY KEY — a duplicate silently carries the wrong verdict forward on every
    # refresh, and drops rules from any per-rule view. This is not a finding; it invalidates the catalog.
    dupes = [rid for rid, n in Counter(r["id"] for r in rules).items() if n > 1]
    if dupes:
        sys.exit(f"✗ FATAL: {len(dupes)} DUPLICATE rule id(s) — the inventory key is not unique: {dupes[:10]}")

    # ⛔ THE SEGMENTATION DRIFT GUARD. Every column-0 ordinal must be EXPLAINED — a level
    # continuation, a nested-list tail behind an indented run, a same-form restart, or a list opening at 1.
    # An unexplained ordinal means the transcription carries a list shape the segmenter has never seen; guessing
    # at it is how 326 rules got ids the standard does not use. Zero on the whole 2023 transcription — proven to
    # fail by perturbation before being trusted — so any nonzero here is NEW evidence, not noise.
    unexplained = [f for f in findings if f.kind == "unexplained-ordinal"]
    if unexplained:
        say(f"\n⛔ {len(unexplained)} ordinal(s) the segmenter could not EXPLAIN — kept in the rule they interrupt:")
        say("\n".join(f"      {f}" for f in unexplained[:15]))
        say("   Read the clause (and the printed page): a defect of the transcription, or a list shape the segmenter "
            "has never seen.")

    # ⛔ A HEADING-IFIED GROUP LABEL IS REPORTED RATHER THAN ABSORBED IN SILENCE. The extractor does not
    # LOSE rules to one, but a transcription that prints one is still wrong
    # against the page (body type, not a heading) and still misleads every human reader and every other tool
    # that keys on headings. Demote it to a plain line in the transcription.
    if labels_ := [f for f in findings if f.kind == "heading-label"]:
        say(f"\n⛔ {len(labels_)} in-clause GROUP LABEL(S) transcribed as a markdown HEADING — the shape that cost 60 "
            "rules in five clauses (PB689):")
        say("\n".join(f"      {f}" for f in labels_))

    # ⛔ THE SAME POSTURE FOR A FLATTENED TAIL: the extractor does not let a flattened nested-list tail become a
    # row, but a transcription that outdents one still makes `cite.py` report the WRONG printed path (§2023:14.9.41.3
    # SR6 b) 2. and 3. both resolved to "6) b) 1." while the printed page indents them under b)), and a wrong
    # citation path is the one thing CLAUDE.md rule 1 exists to prevent. Repair the indentation on the page.
    if tails := [f for f in findings if f.kind == "flattened-tail"]:
        say(f"\n⛔ {len(tails)} nested-list TAIL item(s) transcribed at COLUMN 0 — folded into the parent rule here (PB698):")
        say("\n".join(f"      {f}" for f in tails))

    # ⛔ A SUB-LIST IS A ROW FAMILY ONLY WHEN THE PRINTED PAGE SAYS SO ("THE RULE IS THE UNIT").
    # A column-0 list that restarts at 1 is either a PEER list the standard prints at the block's own margin
    # (§2023:14.7.5's "The size error condition exists in the following cases:") — rules of their own — or a NESTED
    # list the transcription flattened, which is its parent rule's body. The markdown cannot tell the two apart:
    # A flattened nested list at column 0 holds fragment rows unless it is measured on the PDF. So
    # every sub-list must be RECORDED in the edition's sub-list data as measured at level 0; one that is not is a
    # flattened nested list (indent it at its printed level) or a new peer list (measure it with
    # `measure_sublist_levels.py --write`, which needs the PDF). The PDF never reaches CI; the measurement does.
    unmeasured = [r for r in sublist_openings(rules) if sublist_key(r["section"], r["text"]) not in measured_peers]
    for r in unmeasured:
        find("unmeasured-sublist", ed.label(r["section"]), 0,
             f"{r['id']} '{r['text'][:70]}': a flattened NESTED list (indent its items) or a peer list nobody has measured")
    if unmeasured:
        say(f"\n⛔ {len(unmeasured)} SUB-LIST(S) not MEASURED as printed at the block's own margin (PB55):")
        say("\n".join(f"      {r['id']}  '{r['text'][:70]}'" for r in unmeasured))
    else:
        say(f"✓ every sub-list is a measured peer list ({len(measured_peers)} recorded) — no nested list holds rows")

    expected_empty = [(s, k) for s, k in gaps if s in ed.known_empty_blocks]
    gaps = [(s, k) for s, k in gaps if s not in ed.known_empty_blocks]
    for sec, k in gaps:
        find("parse-gap", ed.label(sec), block_line[(sec, k)], f"the {k} block '{titles.get(sec, '?')}' yields no rule")

    # ⛔ THE CHECK THAT WOULD HAVE CAUGHT THE MISSING TEN. A parse gap is a block that was RECOGNISED and then
    # yielded nothing; a block whose heading spelling is unknown is never recognised, so it is never counted as a
    # gap and never appears in any total — the denominator is simply short, silently. This walks every numbered
    # heading whose title contains "rule" and reports the ones KINDS cannot resolve.
    unrecognised = sorted(
        ((num, title) for num, title in titles.items()
         if RULE_SHAPED.search(title) and kind_of(title) is None and num not in ed.excluded_blocks
         and num not in admitted),
        key=lambda kv: kv[0])
    for num, title in unrecognised:
        find("unrecognised-heading", ed.label(num), title_line[num],
             f"'{title}' names rules that no kind resolves: they are absent from the denominator. Type it in KINDS, or "
             "adjudicate the clause in the content-keyed manifest")

    # ⛔ THE CONTENT-KEYED CHECK — the one the two previous denominator corrections could not have made.
    # See unharvested_rule_blocks(). Measured against a COMMITTED MANIFEST rather than a remembered number, so a
    # newly-transcribed clause carrying rules is LOUD instead of silently absent from the denominator.
    report, _drifts = unharvested_report(measured, declared, ed.unharvested, f"§{ed.year}:")
    added, removed, changed = unharvested_drift(measured, declared)
    for s in added:
        find("unharvested-drift", ed.label(s), title_line.get(s, 0),
             f"'{measured[s]['title']}' carries {measured[s]['ordinals']} list ordinals the manifest does not declare")
    for s in removed:
        find("unharvested-drift", ed.label(s), title_line.get(s, 0), "declared in the manifest but no longer measured")
    for s in changed:
        find("unharvested-drift", ed.label(s), title_line.get(s, 0),
             f"declared with {declared[s]['ordinals']} ordinals, measured with {measured[s]['ordinals']}")

    # THE STANDING of each rule: archaic and obsolete by the edition's own lists, else normal, read from
    # the lists' data by the call the 1985 arm makes; a disagreement of the data with the text is a finding.
    standing_findings = element_standing.apply(rules, "section", lines, citation.iso_regions(lines),
                                               standing or ed.standing) if standings else []
    for d in standing_findings:
        m = re.match(r"line (\d+): ", d)
        find("standing", f"§{ed.year}", int(m.group(1)) if m else 0, d)

    # A ROW IS CITED SO THAT ITS TEXT CAN BE CHECKED: every row's citation must name a region of the
    # transcription (`citation.validate`, the reader `cite.py --check` uses), and a citation names ONE rule:
    # two numbered rules sharing one would make either's verdict the other's.
    if ed.edition_rows and cite:
        for r in rules:
            if (why := citation.validate(citation.parse(r["citation"]))) is not None:
                find("uncitable", r["citation"], 0, f"{r['id']}: {why}")
        numbered = Counter(r["citation"] for r in rules if r["kind"] in citation.RULE_KINDS)
        for c, n in sorted(numbered.items()):
            if n > 1:
                find("shared-citation", c, 0,
                     f"{n} rows: {[r['id'] for r in rules if r.get('citation') == c][:4]}")

    by_kind = Counter(r["kind"] for r in rules)
    top = Counter(r["section"].split(".")[0] for r in rules)
    say(f"spec:            {ed.spec.relative_to(REPO)}  ({len(lines):,} lines)")
    say(f"rule blocks:     {len(blocks_seen)}")
    say(f"RULES EXTRACTED: {len(rules)}")
    say("")
    for k, label in (("SR", "syntax rules"), ("GR", "general rules"),
                     ("AR", "argument rules"), ("RV", "returned value rules"),
                     ("DOC", f"Annex {ed.doc_list} implementor-defined items"),
                     ("FMT", "general formats (syntax diagrams)")):
        if by_kind.get(k):
            say(f"   {by_kind[k]:5d}  {k}  {label}")
    say("")
    say("   by top-level clause:")
    # Annex clauses sort after numbered ones ("A.1" is not an int).
    for sec, n in sorted(top.items(), key=lambda kv: (0, int(kv[0])) if kv[0].isdigit() else (1, 0)):
        say(f"      §{sec:<3s} {n:5d}")
    for sec, _kind in expected_empty:
        say(f"\n· {ed.label(sec)} yielded 0 rules, as declared: {ed.known_empty_blocks[sec]}")
    if gaps:
        say(f"\n⚠ {len(gaps)} PARSE GAP(S) — rule-block headings that yielded ZERO rules:")
        say("\n".join(f"      {kind} {ed.label(sec)}  ({titles.get(sec, '?')})" for sec, kind in gaps))
    else:
        say("\n✓ no parse gaps — every rule-block heading yielded at least one rule")
    for num, why in sorted(ed.excluded_blocks.items()):
        say(f"\n· {ed.label(num)} '{titles.get(num, '?')}' is deliberately outside the denominator: {why}")
    if unrecognised:
        say(f"\n⛔ {len(unrecognised)} rule-shaped heading(s) the KINDS map does not recognise — their rules are ABSENT "
            "FROM THE DENOMINATOR:")
        say("\n".join(f"      {ed.label(num)}  '{title}'" for num, title in unrecognised))
    else:
        say("✓ every rule-shaped heading in the spec resolves to a known rule kind")
    say("\n".join(report))
    for sec in fmt_parents:
        say(f"\n· {ed.label(sec)} '{titles.get(sec, '?')}' is titled 'General format(s)' but is a PARENT clause (its body"
            " is its own sub-clauses, no diagram, no Format label) — a clause ABOUT formats, not a construct's format;"
            " no FMT row")
    say("✓ every general-format row carries a diagram or a Format label" if not fmt_undrawn else
        f"\n⛔ {len(fmt_undrawn)} general-format clause(s) whose transcription carries NO DIAGRAM: "
        + ", ".join(ed.label(s) for s in fmt_undrawn))
    say("✓ every heading that opens with 'General' is the intro clause, a general format or a rule block"
        if not unrecognised_general else
        f"\n⛔ {len(unrecognised_general)} heading(s) open with 'General' and name no block this extractor knows "
        "(kb/Work PB284): " + ", ".join(f"{ed.label(n)} '{t}'" for n, t in unrecognised_general))
    said = Counter(u.shape for us in units.values() for u in us)
    say(f"✓ {sum(said.values())} units of unnumbered text in {len(units)} clauses ("
        + ", ".join(f"{n} {shape}" for shape, n in sorted(said.items())) + "), each with its disposition: "
        f"{text_units.pending(paragraph_blocks)} pending, {sum(1 for r in rules if r.get('shape'))} rows, "
        f"{text_units.awaiting(paragraph_blocks)} kept out by a reading no refuter has judged"
        if not paragraph_defects else
        f"\n⛔ {len(paragraph_defects)} REFUSAL(S) OF THE DISPOSITIONS OF THE UNITS OF UNNUMBERED TEXT "
        "(text_units.audit; `extract_rule_catalog.py` without --check enters a new unit pending):\n      "
        + "\n      ".join(paragraph_defects[:40]) + (f"\n      ... and {len(paragraph_defects) - 40} more"
                                                      if len(paragraph_defects) > 40 else ""))
    say("")
    if standings:
        for line in element_standing.tally(rules):
            say(line)
        say("✓ the archaic and obsolete lists' data agree with the text" if not standing_findings else
            f"⛔ {len(standing_findings)} disagreement(s) of the standing lists' data with the text "
            "(element_standing.findings):\n      " + "\n      ".join(standing_findings))
    pending = [s for s, v in declared.items() if v.get("disposition") == "pending"]
    return IsoCatalog(rules, len(blocks_seen), [{"section": s, "kind": k} for s, k in gaps], findings, say_lines, pending,
                      units, leads, after, margin_refusals, measured)


#: The catalog key that names what its count leaves out (`catalog_document`; read by `inventory_schema.Edition.outside`).
OUTSIDE = "outside-denominator"


#: Text inside the standard that is not the standard (the integrity critic in `extract`): the shapes a model's refusal or
#: summary takes, and the sanctioned marker of a page that could not be transcribed.
META = [
    (re.compile(r"\bI'?m not able to\b|\bI can quote\b|\bI'?m happy to help\b", re.I), "assistant refusal/offer"),
    (re.compile(r"here is a summary|summary and key excerpts|here are the key", re.I), "summary preamble"),
    (re.compile(r"\bcopyrighted standards document\b|\breproduce the full page\b", re.I), "copyright refusal"),
    (re.compile(r"<!--\s*TRANSCRIPTION-FAILED", re.I), "declared transcription gap (tracked, not hidden)"),
]


def findings_summary(findings: list[Finding]) -> list[str]:
    """The count of each kind of finding (`FINDING_KINDS`, in its order), then every finding."""
    by = Counter(f.kind for f in findings)
    out = [f"FINDINGS: {len(findings)}"]
    out += [f"   {by[k]:5d}  {k}: {why}" for k, why in FINDING_KINDS.items() if by[k]]
    out += [f"      {f}" for f in findings]
    return out


#: The `outside-denominator` key that counts the units of unnumbered text awaiting a disposition.
PENDING_UNITS = "pending-units"


#: The `outside-denominator` key that counts the units kept out by a `restates` or `not-a-rule` no refuter has judged.
AWAITING_UNITS = "units-awaiting-refuter"


def catalog_document(ed: IsoEdition, cat: IsoCatalog, units_pending: int = 0, units_awaiting: int = 0) -> dict[str, Any]:
    """The committed catalog of `ed`: its source, its counts, its parse gaps, its findings (an unreconciled edition's;
    a reconciled one fails `--check` on any, so it records none), what its count leaves out, and its rows.
    `units_pending` is the manifest's count of units awaiting a disposition (text_units.pending), `units_awaiting` its
    count of units kept out of the rows by a reader alone (text_units.awaiting)."""
    doc: dict[str, Any] = {"generated_from": ed.spec.relative_to(REPO).as_posix(), "rule_count": len(cat.rules),
                           "blocks": cat.blocks, "parse_gaps": cat.parse_gaps}
    if not ed.reconciled:
        doc["findings"] = [f.as_json() for f in cat.findings]
    # WHAT THE COUNT LEAVES OUT: the manifest's clauses awaiting a disposition and the
    # rule-shaped headings no kind types hold rules the denominator does not count yet, so `rule_count` is a lower bound
    # while either is non-empty, and every reader that prints the count prints this beside it (`Edition.outside`).
    # The units of unnumbered text awaiting a disposition are outside it the same way: counted, so the
    # count is printed as a lower bound until no unit of the edition is pending (`inventory_view.lower_bound`).
    untyped = [f.clause for f in cat.findings if f.kind == "unrecognised-heading"]
    if cat.pending or untyped or units_pending:
        doc[OUTSIDE] = {"pending-clauses": [ed.label(s) for s in cat.pending], "untyped-headings": untyped,
                        PENDING_UNITS: units_pending}
    if units_awaiting:
        doc.setdefault(OUTSIDE, {})[AWAITING_UNITS] = units_awaiting
    doc["rules"] = cat.rules
    return doc


#: Where a regeneration writes the MOVE BATCH of the adjudicated rows it renumbered: a local
#: file the operator applies with record_verdicts.py in the same change (the view refuses the moved records until then).
MOVE_BATCH = REPO / "TestResults" / "rule-moves"


def regenerate_dispositions(manifest: pathlib.Path, units: dict[str, list], lines: list[str], year: int, row_id,
                            title=None) -> dict[str, dict] | None:
    """Regenerate the `paragraph-blocks` of the content-keyed `manifest` over `units` (text_units.regenerated: a new unit
    entered pending, a pending entry no unit has dropped, a decided one kept for the audit to refuse) and write it when
    that changes it; returns the new map, or None when the manifest was already current. `title(clause)` names a new
    clause (default: its ISO heading's title in `lines`). A decided row whose unit moved (`text_units.moves`, ids spelled
    by `row_id(kind, clause, label)`) and whose id the `year` store holds a record of is written to the move batch
    (`MOVE_BATCH`, rule_moves.write_move_batch), and the command that applies it is printed."""
    import inventory_store  # noqa: PLC0415  (the store a moved id's record is in; only a regeneration reads it)
    import rule_moves  # noqa: PLC0415
    raw = json.loads(manifest.read_text(encoding="utf-8")) if manifest.exists() else {"blocks": {}}
    if title is None:
        titles = {clause: t for clause, t, _s, _e in citation.iso_regions(lines)}
        title = titles.get
    moved = text_units.moves(units, raw.get(PARAGRAPH_BLOCKS, {}), row_id)
    if moved:
        stored = set(inventory_store.read_store(inventory_store.inventory_dir(inventory_schema.edition(year))))
        flag = "" if year == inventory_schema.NEWEST.year else f" --edition {year}"
        if line := rule_moves.write_move_batch(moved, stored, MOVE_BATCH / f"{year}.json",
                                               lambda p: f"python scripts/spec/record_verdicts.py{flag} {p}"):
            print(line)
    fresh = text_units.regenerated(units, raw.get(PARAGRAPH_BLOCKS, {}), title)
    if fresh == raw.get(PARAGRAPH_BLOCKS, {}):
        return None
    raw[PARAGRAPH_BLOCKS] = fresh
    manifest.write_text(json.dumps(raw, indent=1, ensure_ascii=False) + "\n", encoding="utf-8", newline="\n")
    return fresh


def main_iso(ed: IsoEdition, args: argparse.Namespace) -> int:
    """THE ISO ARM, for every ISO edition (`ISO`): extract the catalog of `ed` (`extract`), print its report and its
    findings, and write it (or, under `--check`, compare it with the committed one). `--check` fails on a committed
    catalog this run does not reproduce, and, for a reconciled edition, on any finding."""
    if not ed.spec.exists():
        sys.exit(f"spec not found: {ed.spec}\nRun: git submodule update --init --recursive")
    lines = ed.spec.read_text(encoding="utf-8", errors="replace").splitlines()
    declared, paragraph_blocks = manifest_of(ed)
    refute = refute_blocks_of(ed.unharvested)
    levels = margin_levels_of(ed)
    cat = extract(ed, lines, declared, paragraph_blocks, measured_peers_of(ed), refute_blocks=refute,
                  margin_levels=levels)
    if not args.check and (fresh_blocks := regenerate_dispositions(ed.unharvested, cat.units, lines, ed.year,
                                                                   ed.rule_id)) is not None:
        # The manifest entered a new unit pending, or dropped a pending entry no unit has: extract again over it, so
        # the catalog written is the one the committed manifest yields (`--check` reproduces it).
        print(f"wrote {ed.unharvested.relative_to(REPO)}  ({text_units.pending(fresh_blocks)} units pending)")
        declared, paragraph_blocks = manifest_of(ed)
        cat = extract(ed, lines, declared, paragraph_blocks, measured_peers_of(ed), refute_blocks=refute,
                      margin_levels=levels)
    print("\n".join(cat.report))
    print()
    print("\n".join(findings_summary(cat.findings)))
    if not ed.reconciled and cat.findings:
        print(f"   ({ed.year}'s transcription is not reconciled yet (kb/Work PB4813): each finding is recorded in the "
              "catalog for the reconciliation, and --check fails only when they change)")

    # ⛔ THE COMMITTED CATALOG IS THIS RUN'S OUTPUT, OR IT IS STALE. The inventory, every drift
    # test and every derived-verdict selector read the COMMITTED catalog, never the transcription; a correction of
    # general-format text in specs/ISO_COBOL_2023.md made without regenerating it leaves the catalog carrying the old
    # text (FMT-7.3.15.2, FMT-13.18.35.2, FMT-14.9.38.2). So `--check` compares the transcription with the manifests
    # and with the file it writes.
    doc = catalog_document(ed, cat, text_units.pending(paragraph_blocks), text_units.awaiting(paragraph_blocks))
    stale: list[str] = []
    if ed.catalog.exists():
        old = json.loads(ed.catalog.read_text(encoding="utf-8"))
        committed = {r["id"]: r for r in old["rules"]}
        fresh = {r["id"]: r for r in cat.rules}
        stale = sorted(i for i in committed.keys() | fresh.keys() if committed.get(i) != fresh.get(i))
        if old.get("findings") != doc.get("findings"):
            stale.append("(its findings)")
        if old.get(OUTSIDE) != doc.get(OUTSIDE):
            stale.append(f"(its {OUTSIDE})")
    if stale:
        print(f"\n⛔ THE COMMITTED CATALOG IS STALE — {len(stale)} rule(s) differ from what the transcription yields now:")
        for rid in stale[:10]:
            print(f"      {rid}")
        print(f"   Regenerate it in the same change as the transcription edit: python scripts/spec/extract_rule_catalog.py"
              f"{'' if ed.year == 2023 else f' --edition {ed.year}'}")
        print("   (then python scripts/spec/inventory_view.py --check, which refuses any adjudication decided against changed text).")

    if cat.margin_levels:
        print(f"\n⛔ {len(cat.margin_levels)} paragraph(s) after a rule the margin-level data does not hold, or a record "
              "no paragraph has (above): measure_margin_levels.py --edition "
              f"{ed.year} --write, then regenerate")
    if args.check:
        return 1 if stale or cat.margin_levels or (ed.reconciled and cat.findings) else 0
    ed.catalog.parent.mkdir(parents=True, exist_ok=True)
    ed.catalog.write_text(json.dumps(doc, indent=1, ensure_ascii=False) + "\n", encoding="utf-8", newline="\n")
    print(f"\nwrote {ed.catalog.relative_to(REPO)}  ({ed.catalog.stat().st_size / 1_048_576:.1f} MB)")
    return 0


def units_1985(lines: list[str], root: pathlib.Path = REPO):
    """THE 1985 READER'S UNITS OF UNNUMBERED TEXT, the one reading `main_1985` and the dispositions'
    importer (import_dispositions.py) make: the catalog as the transcription gives it (its rules hold every paragraph
    printed after them), the units by clause (rule_catalog_1985.units), every paragraph after a rule
    (`block_paragraphs`) and those the margin-level data measures at the block's margin, each a unit."""
    import measure_margin_levels  # noqa: PLC0415
    import rule_catalog_1985  # noqa: PLC0415
    cat = rule_catalog_1985.parse(lines, manifest_blocks(root / UNHARVESTED_OF[1985].relative_to(REPO)))
    # THE UNITS OF UNNUMBERED TEXT: segmented by the ISO arm's one segmentation, disposed in the
    # manifest's `paragraph-blocks` (a regeneration enters a new unit pending), audited, and counted outside.
    # A paragraph after a rule is a unit when the margin-level data (measure_margin_levels.py) measures it at the block's
    # margin, and every such paragraph is held to the data.
    levels = measure_margin_levels.load(1985, root)
    after = rule_catalog_1985.block_paragraphs(lines, cat.rules)[1]
    cat.margin_levels = measure_margin_levels.refusals(after, levels)
    cat.margin_tally = measure_margin_levels.tally(list(levels.values()))
    margin = measure_margin_levels.at_margin(after, levels)
    return cat, rule_catalog_1985.units(lines, cat.rules, cat.declared, margin), after, margin


def units_by_locator(edition: int, lines: list[str], root: pathlib.Path = REPO) -> dict[str, list]:
    """THE UNITS OF UNNUMBERED TEXT of `edition`, by bare locator, as its catalog's mint reads them: 1985 (and Amendment
    1's `§1989:` clauses) through `units_1985`, an ISO edition through its extraction (`iso_reading`: its units with its
    margin paragraphs, which only the rule scan places), each reading the catalog from the text as its mint does. A
    citation's extent is read from them (cite.rule_book): a row minted from a unit holds exactly its
    unit's lines, and no row holds a line another unit holds."""
    source = citation.SOURCE_EDITION.get(edition, edition)
    if source == 1985:
        out: dict[str, list] = {}
        for key, units in units_1985(lines, root)[1].items():
            cited = citation.parse(key)
            if cited.edition == edition:
                out[cited.locator] = units
        return out
    return iso_reading(ISO[source], lines, root).units


def manifest_units(edition: int, lines: list[str], root: pathlib.Path = REPO
                   ) -> tuple[dict[str, list], Callable[[str, str, str], str], dict[str, dict]]:
    """THE UNITS AN EDITION'S CONTENT-KEYED MANIFEST DISPOSES, keyed as its `paragraph-blocks` keys them, with the row id
    a unit of a kind takes (`row_id(kind, clause, label)`, the id its mint writes) and the content-keyed scan's reading of
    the manifest's blocks (clause => {..., digest}: THE BLOCK KEY, every edition's): what the
    dispositions' importer (import_dispositions.py) reads, the one call for every edition.
    1985's manifest keys a clause in the edition form (`§1985:IV.1`, Amendment 1's `§1989:A.2`), read by `units_1985`;
    an ISO edition's by its bare clause number, read by its extraction (`iso_reading`, margin paragraphs placed)."""
    if edition == 1985:
        import rule_catalog_1985  # noqa: PLC0415
        cat, units, _after, _margin = units_1985(lines, root)
        return units, rule_catalog_1985.unit_rule_id, cat.unharvested
    ed = ISO[edition]
    reading = iso_reading(ed, lines, root)
    return reading.units, lambda kind, clause, label: ed.rule_id(kind, clause, label), reading.measured


def unit_candidates_of(year: int) -> dict[str, Any]:
    """`lineage.unit_candidates` of the held edition `year` against its next held edition, as the units
    (`units_by_locator`) and the newer edition's committed manifest give them now: the candidate of each unit, derived
    when `year`'s dispositions are dispatched and never stored (decision kb/Work PB6779)."""
    import lineage  # noqa: PLC0415
    newer = inventory_schema.edition(year).next_held
    if newer is None:
        raise SystemExit(f"--unit-candidates: {year} is the newest held edition; its units carry into no later one")

    def units(y: int) -> dict[str, list]:
        return units_by_locator(y, spec_pdf.markdown(y).read_text(encoding="utf-8").splitlines())
    return {"edition": year, "next": newer, **lineage.unit_candidates(units(year), units(newer), manifest_of(ISO[newer])[1])}


def main_1985(args: argparse.Namespace) -> int:
    """The 1985 arm (DESIGN-spec-conformance-review.md §10): the 1985 document's own structure, read by
    rule_catalog_1985.py. `--check` prints the counts and the findings and writes nothing; otherwise the catalog is
    written to its schema path. Either way a committed catalog that differs from this run is reported, and fails `--check`."""
    import rule_catalog_1985  # noqa: PLC0415  (it imports this module's heading rules; only the 1985 arm needs it)
    out = catalog_path(1985)
    spec = spec_pdf.markdown(1985)
    if not spec.exists():
        sys.exit(f"spec not found: {spec}")
    lines = spec.read_text(encoding="utf-8").splitlines()
    cat, units, after, margin = units_1985(lines)
    titles = {f"§{1989 if r[0].startswith('A.') else 1985}:{r[0]}": r[1]
              for r in (*citation.regions_1985(lines), *citation.amendment_regions(lines, 1989))}
    if not args.check and regenerate_dispositions(UNHARVESTED_OF[1985], units, lines, 1985,
                                                  rule_catalog_1985.unit_rule_id, titles.get) is not None:
        print(f"wrote {UNHARVESTED_OF[1985].relative_to(REPO)}")
    raw = json.loads(UNHARVESTED_OF[1985].read_text(encoding="utf-8"))
    blocks = raw.get(PARAGRAPH_BLOCKS, {})
    # THE MINT: a decided margin paragraph leaves the text of the rule it follows, so the catalog is
    # read again without it, and every unit disposed a row kind becomes a row among its clause's rules.
    carved = rule_catalog_1985.carved_lines(lines, cat, units, blocks, after, margin)
    if carved:
        read = cat
        cat = rule_catalog_1985.parse(lines, manifest_blocks(UNHARVESTED_OF[1985]), carved)
        cat.margin_levels, cat.margin_tally = read.margin_levels, read.margin_tally
    minted = rule_catalog_1985.mint(cat, lines, units, blocks, after)
    # THE AMENDMENTS' ATTRIBUTION, once every row exists (a change may name a minted row).
    rule_catalog_1985.attribute(cat, lines)
    rule_catalog_1985.cite_check(cat)
    cat.standing = element_standing.apply(cat.rules, "locator", lines, citation.regions_1985(lines), STANDING_OF[1985])
    ctx = unit_context(1985, cat.rules)
    cat.dispositions = (text_units.audit(units, blocks, str, rule_catalog_1985.unit_kinds, ctx)
                        + text_units.block_refusals(cat.declared, ctx, required=bool(raw.get(NOT_RULES_REFUTED)),
                                                    measured=cat.unharvested))
    cat.pending_units = text_units.pending(blocks)
    cat.minted = minted
    print(f"spec:            {spec.relative_to(REPO)}  ({len(lines):,} lines)")
    for line in rule_catalog_1985.summary(cat):
        print(line)
    doc = {"generated_from": spec.relative_to(REPO).as_posix(), "rule_count": len(cat.rules), "blocks": len(cat.blocks)}
    # A clause whose content-keyed disposition awaits a decision (a `not-rules` block its refuter overturned)
    # is outside the count as the ISO arm's are (`pending-clauses`).
    pending_clauses = [c for c, v in cat.declared.items() if v.get("disposition") == "pending"]
    if cat.pending_units or pending_clauses:
        doc[OUTSIDE] = ({"pending-clauses": pending_clauses} if pending_clauses else {}) | {PENDING_UNITS: cat.pending_units}
    doc["rules"] = cat.rules
    stale = False
    if out.exists():
        old = json.loads(out.read_text(encoding="utf-8"))
        stale = old["rules"] != cat.rules or old.get(OUTSIDE) != doc.get(OUTSIDE)
        if stale:
            print(f"⛔ THE COMMITTED 1985 CATALOG IS STALE: {out.relative_to(REPO)} differs from this run; regenerate it")
    if args.check:
        return 1 if cat.findings() or stale else 0
    out.write_text(json.dumps(doc, indent=1, ensure_ascii=False) + "\n", encoding="utf-8", newline="\n")
    print(f"\nwrote {out.relative_to(REPO)}")
    return 0


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--check", action="store_true", help="parse only; exit non-zero if the committed catalog is stale "
                                                         "or a reconciled edition's text yields a finding")
    ap.add_argument("--self-test", action="store_true", help="the ISO arm on planted text, a correction applied")
    ap.add_argument("--held", action="store_true",
                    help="every edition the inventory schema HOLDS (inventory_schema.HELD), oldest first: the gate's "
                         "RULE CATALOGS audit, so a newly held edition needs no new audit line")
    ap.add_argument("--unit-candidates", action="store_true",
                    help="write the candidate of each unit of unnumbered text of --edition (unit_candidates_of: the "
                         "next held edition's unit of the same words and its disposition) to TestResults/, for the "
                         "dispatch of the edition's dispositions; derived, never committed (decision kb/Work PB6779)")
    spec_pdf.add_edition_argument(ap)
    args = ap.parse_args()
    if args.self_test:
        return self_test()
    if args.unit_candidates:
        doc = unit_candidates_of(args.edition)
        out = REPO / "TestResults" / f"unit-candidates-{args.edition}.json"
        out.parent.mkdir(parents=True, exist_ok=True)
        out.write_text(json.dumps(doc, indent=1, ensure_ascii=False) + "\n", encoding="utf-8", newline="\n")
        print(f"{args.edition} -> {doc['next']}: " + ", ".join(f"{k} {v}" for k, v in doc["counts"].items()))
        print(f"wrote {out.relative_to(REPO).as_posix()}")
        return 0
    arms = {year: functools.partial(main_iso, ed) for year, ed in ISO.items()} | {1985: main_1985}
    if not args.held:
        return spec_pdf.edition_data(arms, args.edition, "rule catalog arm")(args)
    verdicts = {}
    for year in inventory_schema.HELD:
        print(f"\n════ the {year} rule catalog ════")
        verdicts[year] = spec_pdf.edition_data(arms, year, "rule catalog arm")(args)
    print(f"\n=== RULE CATALOGS: {'GREEN' if not any(verdicts.values()) else 'RED'} — "
          + " · ".join(f"{y} {'ok' if v == 0 else 'RED'}" for y, v in verdicts.items()) + " ===")
    return 1 if any(verdicts.values()) else 0


# ── SELF-TEST: the ISO arm on planted text, and the stability rule under a planted correction ────────────────────────

PLANTED_2002 = """## Page 5

14.8.90 FROB statement . . . 278\\
A.9 Data division . . . 655

### Tables

1 Verbal forms . . . 21

# Clauses 1 to 16

## Page 40

##### 5.2.1 Syntax rules

Syntax rules supplement general formats.

## Page 300

##### 14.8.90 FROB statement

###### 14.8.90.1 General format

<pre style="line-height:1">
<u>FROB</u> identifier-1
</pre>

###### 14.8.90.2 Syntax rules

1\\) Identifier-1 shall be numeric.

2\\) Identifier-1 shall not be a FROBNICATOR.

###### 14.8.90.3 General rules

1\\) The value of identifier-1 is frobbed.

## Page 301

2\\) The size error condition exists when it overflows the range 00 through

99\\. The value 00 is returned when nothing is frobbed.

3\\) Control passes to the next statement.

#### A.9 Data division

##### A.9.1 Syntax rules

1\\) A cd-name shall be unique.

### Annex B (normative) Language element lists

#### B.1 Implementor-defined language element list

1\\) FROB statement (the frob). This item is required. This item shall be documented in the implementor's user documentation. (14.8.90, FROB statement, general rule 1)

#### B.2 Undefined language element list
"""


def self_test() -> int:
    failures: list[str] = []

    def ok(cond: bool, what: str) -> None:
        print(f"{'PASS' if cond else 'FAIL'}  {what}")
        if not cond:
            failures.append(what)

    import tempfile  # noqa: PLC0415
    ed = ISO[2002]
    with tempfile.TemporaryDirectory() as tmp:
        standing = pathlib.Path(tmp) / "standing.json"
        standing.write_text(json.dumps({"lists": []}), encoding="utf-8", newline="\n")

        def run(text: str) -> IsoCatalog:
            return extract(ed, text.splitlines(), {}, {}, set(), standing, cite=False)

        before = run(PLANTED_2002)
        named = ["LOCALE-DATE\\", "LOCALE-TIME", "", "FORMAT 2"]
        ok(group_label(named, 1) is None and group_label(named, 3) is not None,
           "the line after a hard break goes on with its list; a line of its own in capitals is a group label")
        ids = [r["id"] for r in before.rules]
        by_id = {r["id"]: r for r in before.rules}
        ok(ids == ["2002-SR-14.8.90.2-1", "2002-SR-14.8.90.2-2", "2002-GR-14.8.90.3-1", "2002-GR-14.8.90.3-2",
                   "2002-GR-14.8.90.3-3", "2002-SR-A.9.1-1", "2002-FMT-14.8.90.1", "2002-DOC-B.1-1"],
           f"every rule, a rule-bearing annex's and the implementor-defined list's, with the year in its id (got {ids})")
        ok(by_id["2002-GR-14.8.90.3-2"]["citation"] == "§2002:14.8.90.3 GR2"
           and by_id["2002-FMT-14.8.90.1"]["citation"] == "§2002:14.8.90.1"
           and by_id["2002-DOC-B.1-1"]["citation"] == "§2002:B.1",
           "each row cites its rule in the edition form; a format and an implementor-defined item cite their clause")
        ok(by_id["2002-GR-14.8.90.3-2"]["page"] == 301 and by_id["2002-SR-14.8.90.2-1"]["page"] == 300,
           "each row carries the PDF page its rule starts on")
        ok("99" in by_id["2002-GR-14.8.90.3-2"]["text"] and not any("-99" in i for i in ids),
           "an ordinal no list explains is kept in the rule it interrupts and is never a row (§2002:15.16.2's '99.')")
        kinds = Counter(f.kind for f in before.findings)
        unexplained = [f for f in before.findings if f.kind == "unexplained-ordinal"]
        ok(kinds == Counter({"unexplained-ordinal": 1}) and unexplained[0].page == 301
           and unexplained[0].line == PLANTED_2002.splitlines().index("99\\. The value 00 is returned when nothing is "
                                                                       "frobbed.") + 1,
           f"the interrupting ordinal is a finding naming its line and its page, and nothing else is ({kinds})")
        ok(not any(r["section"].startswith("5.2") for r in before.rules) and not before.parse_gaps,
           "the conventions clause's rule-kind headings yield no row and no parse gap")

        # THE STABILITY RULE under a planted correction: the reconciliation re-joins the wrapped table cell, corrects a
        # misprint in a syntax rule and inserts a general rule the transcription lost. Every id whose clause and rule
        # number did not change survives with its text updated; the inserted rule renumbers only the rules after it in
        # its own block; the finding the correction resolved is gone.
        corrected = (PLANTED_2002
                     .replace("00 through\n\n99\\. The value", "00 through 99. The value")
                     .replace("a FROBNICATOR", "a FROBNICATOR-ITEM")
                     .replace("1\\) The value of identifier-1 is frobbed.",
                              "1\\) The value of identifier-1 is frobbed.\n\n2\\) The frob is atomic."))
        corrected = corrected.replace("2\\) The size error", "3\\) The size error").replace("3\\) Control", "4\\) Control")
        after = run(corrected)
        new = {r["id"]: r for r in after.rules}
        ok(not after.findings, "the correction resolves the finding: nothing is reported")
        ok(new["2002-SR-14.8.90.2-2"]["text"].endswith("a FROBNICATOR-ITEM.")
           and set(new) >= {i for i in ids if "14.8.90.3" not in i},
           "a corrected rule keeps its id and takes the corrected text; every id outside the corrected block survives")
        ok([i for i in new if "14.8.90.3" in i] == [f"2002-GR-14.8.90.3-{n}" for n in (1, 2, 3, 4)]
           and new["2002-GR-14.8.90.3-3"]["text"].startswith("The size error")
           and new["2002-GR-14.8.90.3-1"]["text"] == by_id["2002-GR-14.8.90.3-1"]["text"],
           "an inserted rule renumbers only the rules after it in its own block, as the printed numbers do")

        # THE TRANSCRIBER'S NOTES (`note_lines`): each kind, planted in a rule's text and in a lead-in, leaves the rule's
        # text and its clause's units as they are without it; a blockquote no note opens stays.
        clean = "1\\) The value of identifier-1 is frobbed."
        notes = ["> ⚠ **CORRECTED — see the Addendum (C1).** The standard prints `frobed`.", "> **Figure notes (planted).** Nothing.",
                 "> **Table note.** The header has two levels.", "> **Editorial note — not part of the standard.** Both forms"]
        noted = PLANTED_2002.replace(clean, clean + "".join(f"\n\n{n}\n> a second line of the note." for n in notes))
        noted = noted.replace("1\\) Identifier-1", "\n\n".join(notes) + "\n\n1\\) Identifier-1")
        quoted = PLANTED_2002.replace(clean, clean + "\n\n> a blockquote no note opens.")
        ok(noted.count("a second line") == len(notes) and noted.count("**Table note.**") == 2 and quoted != PLANTED_2002
           and [(r["id"], r["text"]) for r in run(noted).rules] == [(r["id"], r["text"]) for r in before.rules]
           and [(c, [u.text for u in us]) for c, us in run(noted).units.items()]
           == [(c, [u.text for u in us]) for c, us in before.units.items()]
           and "a blockquote no note opens" in {r["id"]: r for r in run(quoted).rules}["2002-GR-14.8.90.3-1"]["text"],
           "a correction's, a figure's, a table's and an editorial note of the transcriber are no text of a rule or a unit")

    ok(ISO[2023].rule_id("GR", "14.9.8.4", 2) == "GR-14.9.8.4-2" and not ISO[2023].edition_rows,
       "2023's ids keep the shape its store is keyed by")
    ok(numbered_heading("A").match("###### A.1.2.3 Syntax rules") and not HEADING.match("###### A.1.2.3 Syntax rules"),
       "a rule-bearing annex's clause heads a block only in the edition that declares it")
    with tempfile.TemporaryDirectory() as tmp:
        standing = pathlib.Path(tmp) / "standing.json"
        standing.write_text(json.dumps({"lists": []}), encoding="utf-8", newline="\n")
        lost = PLANTED_2002.replace("A.9 Data division . . . 655", "A.9 Data division . . . 655\\\n14.8.91 FRAB statement . . . 279")
        unseen = [f for f in extract(ed, lost.splitlines(), {}, {}, set(), standing, cite=False).findings
                  if f.kind == "toc-unseen"]
        ok([(f.clause, f.line) for f in unseen] == [("§2002:14.8.91", 5)],
           f"a clause 2002's table of contents lists and the transcription never heads is a finding at its TOC line, and "
           f"the list of tables is no clause ({[str(f) for f in unseen]})")
        # 2002's 'Rounding rules' and bare 'Rules' headings are general rules; the taxonomy clause headed
        # 'Rules' stays out (excluded); a typed block whose one rule is printed unnumbered is admitted as a paragraph row.
        typed = (PLANTED_2002.replace("##### 5.2.1 Syntax rules", "#### 5.2 Rules\n\nRules are categorized.\n\n##### 5.2.1 Syntax rules")
                 + "\n## Page 302\n\n###### 8.8.1.3.1.3 Rounding rules\n\n1\\) When compared.\n\n2\\) When moved.\n\n"
                 "###### 8.8.4.1.5.2 Rules\n\nThe result of the test is true if the switch is set.\n\n"
                 "###### 8.8.4.1.6.2 Rules\n\n1\\) NOT and the next keyword specify one sign condition.\n")
        switch = "The result of the test is true if the switch is set."
        admitted_unit = {"8.8.4.1.5.2": {"title": "Rules", "why": "planted", "units": [
            {"unit": "p1", "digest": text_units.digest(switch), "order": 0, "disposition": "GR"}]}}
        got = extract(ed, typed.splitlines(), {}, admitted_unit, set(), standing, cite=False)
        tids = [r["id"] for r in got.rules if r["section"].startswith(("8.8", "5.2"))]
        ok(tids == ["2002-GR-8.8.1.3.1.3-1", "2002-GR-8.8.1.3.1.3-2", "2002-GR-8.8.4.1.6.2-1", "2002-GR-8.8.4.1.5.2-p1"]
           and not any(f.kind in ("unrecognised-heading", "parse-gap") for f in got.findings),
           f"'Rounding rules' and 'Rules' type as GR, the taxonomy clause 5.2 'Rules' stays out, and an unnumbered rule "
           f"of a typed block is one admitted paragraph row, with no finding ({tids}, {[str(f) for f in got.findings]})")
        p1 = next(r for r in got.rules if r["id"] == "2002-GR-8.8.4.1.5.2-p1")
        ok((p1["citation"], p1["page"]) == ("§2002:8.8.4.1.5.2 p1", 302),
           f"a unit's row names its unit (a clause's rows never share a citation) and the page it prints on "
           f"(kb/Work PB5456: {p1['citation']!r}, page {p1['page']})")
        annex = typed + "\n## Page 640\n\n### Annex A (normative) Communications facility\n\nThe annex states a rule here.\n"
        annexed = {**admitted_unit, "A": {"title": "Annex A", "why": "planted", "units": [
            {"unit": "p1", "digest": text_units.digest("The annex states a rule here."), "order": 0,
             "disposition": "GR"}]}}
        a1 = [(r["id"], r["citation"], r["page"]) for r in
              extract(ed, annex.splitlines(), {}, annexed, set(), standing, cite=False).rules if r["section"] == "A"]
        ok(a1 == [("2002-GR-A-p1", "§2002:A p1", 640)],
           f"an annex's own unit is a row on its page, though the annex's title is no numbered heading (kb/Work PB5456: {a1})")
        # A general format's row holds its whole text, counts a bold label, and ends before the next clause's link target.
        long_tail = "word " * 1000 + "last-word"
        shown = (typed + "\n###### 14.8.91.1 General format\n\n**Format 1 (first):**\n\n<pre>\nFIRST " + long_tail
                 + "\n</pre>\n\nFormat 2 (second):\n\n<pre>\nSECOND\n</pre>\n\n<a id=\"section-14-8-91-2\"></a>\n"
                 "\n###### 14.8.91.2 Syntax rules\n\n1\\) A rule shall stand here.\n")
        fmt = next(r for r in extract(ed, shown.splitlines(), {}, admitted_unit, set(), standing, cite=False).rules
                   if r["id"] == "2002-FMT-14.8.91.1")
        ok(fmt["formats"] == 2 and "last-word" in fmt["text"] and fmt["text"].endswith("SECOND </pre>"),
           f"a general format's row is whole, with both labels and no link target ({fmt['formats']}, {fmt['text'][-40:]!r})")
        # The units are the text no row holds. A typed block's LEAD-IN is a unit and its numbered rules
        # are not; a unit with no disposition entry is refused (fatal under --check) until a regeneration enters it
        # pending, and a pending unit makes no row.
        led = typed.replace("###### 8.8.4.1.6.2 Rules\n\n", "###### 8.8.4.1.6.2 Rules\n\nThe sign condition reads:\n\n")
        bare = extract(ed, led.splitlines(), {}, {}, set(), standing, cite=False)
        lead = [u.text for u in bare.units.get("8.8.4.1.6.2", [])]
        ok(lead == ["The sign condition reads:"] and "8.8.4.1.5.2" in bare.units
           and any(f.kind == "paragraph-admission" and "no disposition entry" in str(f) for f in bare.findings)
           and not any(r.get("shape") for r in bare.rules),
           f"a typed block's lead-in is its one unit, an undisposed unit is refused, and it makes no row ({lead})")
        # 2002: a paragraph after a rule. The rule scan holds each rule's lines; a column-0
        # paragraph after rule 2 is a candidate, the indented one after rule 1 continues it and is none. The margin-level
        # data decides: level 0 makes it a pending unit numbered after the lead-in, still in its rule's text; a candidate
        # the data does not hold is refused; a decided margin paragraph leaves its rule's text (the carve).
        glued = "When rounded, the digits are as specified in 14.6.3."
        after_text = led.replace("1\\) When compared.\n\n2\\) When moved.\n",
                                 "Rounding occurs as follows:\n\n1\\) When compared.\n\n   with no rounding.\n\n"
                                 "2\\) When moved.\n\n" + glued + "\n")
        unmeasured = extract(ed, after_text.splitlines(), {}, admitted_unit, set(), standing, cite=False)
        cand = [(p.clause, p.follows, p.unit.text) for p in unmeasured.after if p.clause == "8.8.1.3.1.3"]
        ok(cand == [("8.8.1.3.1.3", "GR2", glued)] and not unmeasured.margin_levels
           and [p.unit.text for p in unmeasured.leads if p.clause == "8.8.1.3.1.3"] == ["Rounding occurs as follows:"],
           f"the paragraph at the margin after rule 2 is the candidate, the indented one continues rule 1, the lead-in "
           f"calibrates, and an unmeasured edition refuses nothing ({cand})")
        key = unmeasured.after[[p.unit.text for p in unmeasured.after].index(glued)].key
        level0 = {key: {"clause": key[0], "follows": "GR2", "level": 0}}
        measured = extract(ed, after_text.splitlines(), {}, admitted_unit, set(), standing, cite=False,
                           margin_levels=level0)
        units = [(u.label, u.text) for u in measured.units["8.8.1.3.1.3"]]
        rule2 = next(r for r in measured.rules if r["id"] == "2002-GR-8.8.1.3.1.3-2")
        ok(units == [("p1", "Rounding occurs as follows:"), ("p2", glued)] and not measured.margin_levels
           and rule2["text"].endswith(glued) and rule2 == next(r for r in unmeasured.rules if r["id"] == rule2["id"]),
           f"a level-0 paragraph is a unit numbered after the lead-in, and while pending stays in its rule's text, the "
           f"row unchanged ({units})")
        missing = extract(ed, after_text.splitlines(), {}, admitted_unit, set(), standing, cite=False, margin_levels={})
        ok(any("does not record" in r for r in missing.margin_levels) and "8.8.1.3.1.3" not in {
            c for c, us in missing.units.items() if any(u.text == glued for u in us)},
           f"a measured edition refuses a candidate its data does not record, which is no unit ({missing.margin_levels})")
        decided = {**admitted_unit, "8.8.1.3.1.3": {"title": "Rounding rules", "units": [
            {"unit": "p1", "digest": text_units.digest("Rounding occurs as follows:"), "order": 0,
             "disposition": "pending"},
            {"unit": "p2", "digest": text_units.digest(glued), "order": 0, "disposition": "GR"}]}}
        carved = extract(ed, after_text.splitlines(), {}, decided, set(), standing, cite=False, margin_levels=level0)
        cut = next(r for r in carved.rules if r["id"] == "2002-GR-8.8.1.3.1.3-2")
        own = [r for r in carved.rules if r["id"] == "2002-GR-8.8.1.3.1.3-p2"]
        rule1 = next(r for r in carved.rules if r["id"] == "2002-GR-8.8.1.3.1.3-1")
        ok(not carved.margin_levels and cut["text"] == "When moved." and glued not in cut["text"]
           and [r["text"] for r in own] == [glued] and rule1["text"] == "When compared. with no rounding."
           and rule1 == next(r for r in measured.rules if r["id"] == rule1["id"])
           and [(u.label, u.text) for u in carved.units["8.8.1.3.1.3"]] == units,
           f"a decided margin paragraph leaves its rule's text for a row of its own, the indented paragraph stays in rule "
           f"1, and the units are unchanged (the carve: {cut['text']!r}, {[r['text'] for r in own]})")
        # A paragraph decided out of the denominator (`not-a-rule`) leaves its rule's text too, and makes no row.
        gone = {**decided, "8.8.1.3.1.3": {**decided["8.8.1.3.1.3"], "units": [
            decided["8.8.1.3.1.3"]["units"][0], {**decided["8.8.1.3.1.3"]["units"][1], "disposition": "not-a-rule",
                                                 "class": "cross-reference"}]}}
        out = extract(ed, after_text.splitlines(), {}, gone, set(), standing, cite=False, margin_levels=level0)
        ok(next(r for r in out.rules if r["id"] == cut["id"])["text"] == "When moved."
           and not any(r["id"].endswith("-p2") for r in out.rules),
           "a margin paragraph disposed not-a-rule leaves its rule's text and makes no row")
    print(f"=== extract_rule_catalog self-test: {'PASS' if not failures else f'FAIL ({len(failures)})'} ===")
    return 1 if failures else 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
