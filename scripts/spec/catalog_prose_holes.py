#!/usr/bin/env python3
"""THE CATALOG'S PROSE HOLES: the normative text of an edition's transcription that no catalog row holds (kb/Work PB5924
step 1, PB479's measure). The rule catalog takes the NUMBERED rules of a clause; normative text a paragraph states
outside a numbered rule has no row, so it is outside the inventory's GAP count. This tool measures that hole, so that
"the catalog holds every rule of the edition" is a computed answer.

    python scripts/spec/catalog_prose_holes.py --edition {1985,2002} [--json] [--list N] [--classes]

ONE MEASURE, ONE TABLE OF READERS (`READERS`, kb/Work PB6775). What differs between editions is how the transcription
is walked into paragraphs and where the catalog and the manifest are: a `Reader` per edition, the shape
text_layer_diff.py's `RUNS` has. Everything else (the prose a paragraph prints, the row test, the covers, the floor,
the lead, the counts) is the one code below. An edition with no row (2014, 2023) raises `NotMeasured`, and a caller
must show that rather than a zero (an input the tool cannot resolve fails loudly).
  - 1985: the paragraphs `rule_catalog_1985.parse` walks (`Catalog.paragraphs`): ONE walk of the 1985 transcription,
    shared with the catalog, so a paragraph's locator is the catalog's own (`<section or appendix>.<paragraph number>`)
    and a change to that walk reaches both (kb/Work PB5924 review R1-3). The units are `extract_rule_catalog.units_1985`.
  - 2002: the clauses `citation.iso_regions` walks, each body read by `extract_rule_catalog.iso_body`, the reading the
    ISO units (`iso_units`) take, so the measure and the segmentation agree on a clause's text. A clause's locator is its
    number, the catalog rows' `section`. The units are `iso_units` over the committed catalog's numbered rows.
`holes` refuses (SystemExit) when a committed catalog row's locator is no paragraph of the walk: the two have drifted.

THE NORMATIVE REGION (kb/Work PB479, "Phase A, continued" of docs/rearchitecture/DESIGN-spec-conformance-review.md):
  - 1985: Sections IV, VI to XVI and Amendment 1's Section A. Outside it: the front matter, Section I (introduction),
    Section II (concepts, explanatory: the counterpart of 2023's informative Annex D), Section III (glossary), Section V
    (the composite language skeleton), Section XVII (its appendices restate the body), Section XVIII (index) and the
    amendments' change tables (applied in place in the transcription, kb/Work PB5045).
  - 2002: the region whose unnumbered text holds units (decision PB5448, `IsoEdition.normative`): clause 6 on and the
    normative Annexes A to D. Outside it: the front matter, clauses 1 to 5 (scope, references, terms, the description
    of the standard and its conventions: the frame, which enters by direct citation) and the informative Annexes E to H.
General-format paragraphs (1985's kind FMT, an ISO clause titled "General format") are skipped: their rows are the
formats. Each paragraph left out is counted by its class (`Holes.excluded`, `--classes`).

THE UNIT, AND THE NUMBER A VERDICT USES (`Holes.count`): a PRINTED PARAGRAPH, one prose line of a paragraph's body (both
transcriptions write a printed paragraph as one line), in the normative region, that is IN NO ROW: some sentence of it
longer than `MIN_SENTENCE` characters, normalised (markup, escapes and box sides dropped, whitespace collapsed, case
folded), is a substring of no row AT OR UNDER the paragraph's locator (a top-level paragraph, whose locator has no dot:
of no row at that locator). Any verb or none: the verb criterion finds about a third of the unnumbered obligations
(PB479's sample), so it is never the count. A leading rule ordinal (`(n)`, `a.`, `1)`, `1\\)`, `a\\)`) or bullet is
dropped. A line that is no prose is a named class (`NO_PROSE`, counted in `Holes.excluded`), as the segmentation reads it
(text_units.segment): a blank line, a heading, a table in either markup (`|`, an HTML `<table>`), a display (`<pre>`
blocks and ``` fences, the ONE reading text_units.display_mask: code the segmentation makes no unit of is no hole), an
HTML comment, a tag-only line, and the edition's own furniture (`Reader.no_prose`): 1985's printed section title a page
repeats under the walk's heading (`SECTION_TITLE`) and its captions and labels (rule_catalog_1985.RULE_LABEL); 2002's
table and figure captions (`caption`) and the lines `iso_body` reads as no text (a correction note, page furniture, a
heading, a group label). A line with no sentence longer than `MIN_SENTENCE` is a `fragment`. An informative NOTE is NOT
excluded: it is text of the unit it follows (text_units.INFORMATIVE), and leaves the count only by that unit's
disposition.

NO PARAGRAPH IS DISCOUNTED WITHOUT A DISPOSITION AND ITS RECORD (kb/Work PB6001). The dispositions are the ONE store,
the content-keyed manifest (extract_rule_catalog.UNHARVESTED_OF), read through the ONE segmentation (the reader's units,
text_units) and the ONE test of a record (text_units.record_refusal, text_units.block_refusal). A printed paragraph in no
row is COVERED, and leaves the count, when the unit whose text holds its line (`Unit.lines`) is disposed `restates` or
`not-a-rule` on an UPHELD refuter record of the unit's key (clause, digest, order), or when no unit holds it and its
clause's content-keyed block is disposed `not-rules` on an UPHELD record (1985: of the text's digest now, the block's
held list; 2002: as the ISO audit tests it). A unit disposed a row kind is a row, and covers by the row test. A
paragraph in a PENDING unit, in a unit whose record does not stand (missing, not UPHELD, of other text), or in no unit
and no recorded block, is counted, and `Uncovered.why` names which (`Holes.by_why`). `Holes.discounted` reports each
cover by cause.

REPORTED BESIDE THE COUNT, never instead of it:
  - THE DEONTIC FLOOR (`Holes.deontic`): the sentences of the uncovered paragraphs that carry the requirement vocabulary
    (`NORMATIVE`) and lie in no row at or under the locator: a labelled floor inside the count;
  - THE ROWLESS PARAGRAPHS (`Holes.rowless`): the numbered paragraphs with prose and no row at or under their locator;
  - THE ELSEWHERE LEAD (`Holes.elsewhere`): an uncovered printed paragraph whose every sentence is in SOME row of another
    clause (a restatement, or a row filed under the wrong locator): counted, and named as a lead (review R1-4);
  - WHY EACH IS COUNTED (`Holes.by_why`, printed while the count is not zero) and, under `--classes`, every paragraph and
    line the measure leaves out, by class (`Holes.excluded`).
"""
from __future__ import annotations

import argparse
import collections
import dataclasses
import json
import pathlib
import re
import sys
from typing import Any, Callable

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
sys.path.append(str(pathlib.Path(__file__).resolve().parents[1]))  # scripts/, for standard_streams
import citation  # noqa: E402  (THE walk of an ISO transcription: its clause regions)
import extract_rule_catalog  # noqa: E402  (the units of each edition, their manifest and their records' reader)
from inventory_schema import REPO  # noqa: E402
import rule_catalog_1985  # noqa: E402  (THE walk of the 1985 transcription: its paragraphs)
import spec_pdf  # noqa: E402  (the transcription's path)
from spec_headings import GENERAL_FORMAT_TITLE  # noqa: E402  (an ISO general format's heading)
import text_units  # noqa: E402  (the dispositions and the one test of their records)
from spec_pdf import BOX_SIDE  # noqa: E402
from standard_streams import ensure_utf8  # noqa: E402

#: What covers a printed paragraph in no row (kb/Work PB6001): the causes `Holes.discounted` counts.
COVERS = ("row", text_units.RESTATES, text_units.NOT_A_RULE, "not-rules block")
#: The printed section title a page repeats under the walk's own heading ("<u>SECTION VI: NUCLEUS MODULE</u>"): a heading.
SECTION_TITLE = re.compile(r"^(?:<u>|\*\*)?SECTION (?:[IVX]+|[A-Z]):\s.*?(?:</u>|\*\*)?$")
#: An ISO figure's caption ("Figure 1 — Fixed-form reference format"): a title on a line of its own, never a sentence
#: (the prose that names a figure, "Figure E.2, Compilation group sample structure example, illustrates ...", is none).
FIGURE_CAPTION = re.compile(r"^\s*(?:\*\*)?Figure\s+(?:[A-Z]\.)?\d+\s+[—–-]\s+[^.]*$")

NORMATIVE = re.compile(
    r"\b(must|cannot|can ?not|shall|may only|may not|(is|are) required|required to|"
    r"(is|are) not (allowed|permitted)|(is|are) permitted only|"
    r"each (compiler|implementation)|implementor (shall|will|must|is required|defines|specifies|determines)|"
    r"(is|are) undefined|unpredictable)\b", re.IGNORECASE)

#: THE NORMATIVE REGION of 1985 (kb/Work PB479): a paragraph's section (an appendix of Section XVII is outside it, and its
#: letter is no section: Appendix A is not Amendment 1's Section A).
REGION_1985 = frozenset({"IV", "VI", "VII", "VIII", "IX", "X", "XI", "XII", "XIII", "XIV", "XV", "XVI", "A"})
#: A sentence this short is a fragment, never a rule.
MIN_SENTENCE = 25
ORD_PREFIX = re.compile(r"^(?:[-*•]\s+|\\?\(\d+\\?\)\s+|[a-z]\.\s+|[a-z]\\\)\s+|\d+\\?\)\s+)+")
SENTENCE_SPLIT = re.compile(r"(?<=[.;])\s+(?=[A-Z(])")
ABBREV_END = re.compile(r"\b(e\.g|i\.e|etc|viz|Vol|No|Fig|para)\.$", re.IGNORECASE)
#: The longest paragraph text a record keeps.
HOLE_TEXT = 300

#: THE LINES OF A PARAGRAPH THAT ARE NO PROSE (module docstring), each a named class the measure counts
#: (`Holes.excluded`). The first class that fits decides. `Reader.no_prose` names the classes an edition's text prints.
NO_PROSE: dict[str, Callable[[str], Any]] = {
    "blank": lambda t: not t.strip(),
    "heading": lambda t: t.startswith("#"),
    "table": lambda t: t.startswith("|"),
    "comment": lambda t: t.startswith("<!--"),
    "tag": lambda t: re.fullmatch(r"<[^>]+>", t),
    "section title": SECTION_TITLE.match,
    "label": lambda t: rule_catalog_1985.RULE_LABEL.match(rule_catalog_1985.unboxed(t)),
    "caption": lambda t: text_units.caption_number(t) is not None or FIGURE_CAPTION.match(t),
}


class NotMeasured(LookupError):
    """The edition's transcription is read by no reader of this module: nothing is measured, and a caller says so."""


@dataclasses.dataclass(frozen=True)
class Uncovered:
    """One printed paragraph in no row at or under its locator."""
    locator: str
    title: str
    rows_under_locator: int
    text: str
    page: int
    folio: str
    deontic: tuple[str, ...]     # its sentences in the requirement vocabulary that no row at or under the locator holds
    elsewhere: bool              # every sentence of it is in SOME row (another clause's): a lead, still counted
    line: int = 0                # the 1-based transcription line it is printed on
    why: str = ""                # why nothing covers it (`Covers.why`)


@dataclasses.dataclass(frozen=True)
class Holes:
    """What `holes` measured over one edition."""
    edition: int
    catalog_rows: int
    numbered_paragraphs: int     # paragraphs of the region with a measured printed paragraph
    printed_paragraphs: int      # printed paragraphs measured (fragments excluded)
    uncovered: tuple[Uncovered, ...]
    rowless: tuple[str, ...]     # numbered paragraphs with a measured printed paragraph and no row at or under them
    #: the printed paragraphs each cause of `COVERS` covers (a row, a recorded unit disposition, a recorded block)
    discounted: dict[str, int] = dataclasses.field(default_factory=dict)
    #: what the measure leaves out, by class: the walk's paragraphs outside the region or general formats, and the lines
    #: of a measured paragraph that are no prose (`NO_PROSE`, the reader's furniture, a `fragment`)
    excluded: dict[str, int] = dataclasses.field(default_factory=dict)

    @property
    def count(self) -> int:
        """THE NUMBER A VERDICT USES: the printed paragraphs of the region that nothing covers (module docstring)."""
        return len(self.uncovered)

    @property
    def deontic(self) -> int:
        """The labelled floor inside the count: the uncovered sentences in the requirement vocabulary."""
        return sum(len(u.deontic) for u in self.uncovered)

    @property
    def elsewhere(self) -> int:
        return sum(1 for u in self.uncovered if u.elsewhere)

    def by_section(self) -> dict[str, int]:
        return dict(collections.Counter(u.locator.split(".")[0] for u in self.uncovered))

    def by_why(self) -> dict[str, int]:
        """The uncovered printed paragraphs by why nothing covers them (`Uncovered.why`), most first."""
        return dict(collections.Counter(u.why for u in self.uncovered).most_common())

    def as_doc(self, listed: int = 0, classes: bool = False) -> dict[str, Any]:
        """The measurement as JSON-able data: counts, the paragraphs per section, the `listed` paragraphs with the most
        uncovered printed paragraphs, why the uncovered are counted (while any are), and with `classes` what is left out."""
        per = collections.Counter(u.locator for u in self.uncovered)
        titles = {u.locator: u.title for u in self.uncovered}
        largest = sorted(per, key=lambda loc: (-per[loc], loc))[:listed]
        doc = {"edition": self.edition, "catalog-rows": self.catalog_rows,
               "numbered-paragraphs": self.numbered_paragraphs, "printed-paragraphs": self.printed_paragraphs,
               "uncovered-paragraphs": self.count, "deontic-floor": self.deontic,
               "rowless-paragraphs": len(self.rowless), "elsewhere-lead": self.elsewhere,
               "paragraphs-with-holes": len(per), "discounted": self.discounted,
               "by-section": self.by_section(),
               "largest": [{"locator": loc, "title": titles[loc], "uncovered": per[loc],
                            "text": [u.text for u in self.uncovered if u.locator == loc]} for loc in largest]}
        if self.count:
            doc["uncovered-by-why"] = self.by_why()
        if classes:
            doc["excluded"] = self.excluded
        return doc


def normalise(s: str) -> str:
    """`s` as the comparison reads it: markup, escapes and box sides dropped, quotes and dashes folded, whitespace
    collapsed, case folded."""
    s = re.sub(r"</?u>|</?b>|</?i>|\*\*|" + BOX_SIDE + r"|<br>", " ", s)
    s = s.replace("\\(", "(").replace("\\)", ")").replace("\\*", "*").replace("\\_", "_")
    s = re.sub(r"[‘’]", "'", s)
    s = re.sub(r"[“”]", '"', s)
    s = re.sub(r"[–—]", "-", s)
    return re.sub(r"\s+", " ", s).strip().lower()


def sentences(line: str) -> list[str]:
    """The sentences of one prose line, each without its leading ordinal or bullet."""
    parts, cur = [], ""
    for piece in SENTENCE_SPLIT.split(line):
        cur = f"{cur} {piece}".strip() if cur else piece
        if ABBREV_END.search(cur.rstrip()) is None:
            parts.append(cur)
            cur = ""
    if cur:
        parts.append(cur)
    return [ORD_PREFIX.sub("", p.strip().lstrip(BOX_SIDE).strip()).strip() for p in parts]


def prose(para, no_prose: tuple[str, ...], tally: collections.Counter[str] | None = None
          ) -> list[tuple[str, int, str, int]]:
    """The prose lines of a walked paragraph (its `lines`: (text, page, folio, line) each), each (text, page, folio,
    line): a display (`<pre>` blocks and ``` fences, an HTML table: code is no unit text, text_units.display_mask) and
    every line of a `NO_PROSE` class of `no_prose` dropped, each counted by its class in `tally`."""
    out = []
    shown = text_units.display_mask([text for text, *_ in para.lines])
    for (text, page, folio, line), display in zip(para.lines, shown):
        cls = "display" if display else next((c for c in no_prose if NO_PROSE[c](text)), None)
        if cls is not None:
            if tally is not None:
                tally[cls] += 1
            continue
        out.append((text, page, folio, line))
    return out


#: What `Covers.held` records for a unit the manifest has no entry for (a regeneration enters it pending).
NO_ENTRY = "no entry"


@dataclasses.dataclass(frozen=True)
class Covers:
    """What may cover a printed paragraph besides a row (module docstring), read from the tree being measured: by clause,
    the line each unit holds and whether its disposition stands on its record (its cause, or None); the clauses whose
    `not-rules` block stands on its record (the lines of the clause no unit holds are its held list); and, to say why a
    line nothing covers is counted, the disposition of the unit that holds each line and of each clause's block."""
    unit_at: dict[tuple[str, int], str | None]
    blocks: frozenset[str]
    held: dict[tuple[str, int], str] = dataclasses.field(default_factory=dict)
    declared: dict[str, str] = dataclasses.field(default_factory=dict)

    def cause(self, clause: str, line: int) -> str | None:
        """What covers line `line` of `clause`, beside a row: a recorded unit disposition, a recorded block, or None."""
        if (clause, line) in self.unit_at:
            return self.unit_at[clause, line]
        return "not-rules block" if clause in self.blocks else None

    def why(self, clause: str, line: int) -> str:
        """Why line `line` of `clause`, in no row and covered by nothing (`cause` None), is counted."""
        if (d := self.held.get((clause, line))) is not None:
            if d == text_units.PENDING:
                return "a pending unit"
            if d == NO_ENTRY:
                return "a unit with no disposition entry"
            if d in text_units.ROW_KINDS:
                return "a unit disposed a row kind, its text in no row"
            return f"a unit disposed {d}, its record not standing"
        if (d := self.declared.get(clause)) is not None:
            return f"the list of a {d} block" + (", its record not standing" if d == "not-rules" else "")
        return "in no unit"


@dataclasses.dataclass(frozen=True)
class Walk:
    """An edition's transcription as its reader walks it: the paragraphs of the normative region (general formats left
    out) with the clause each one's units and block are keyed by in the manifest, every locator of the walk and every
    block it opened (what a row's locator must be one of), what covers each line, and the paragraphs it left out by
    class with the lines of a measured paragraph that its reader reads as no text."""
    paragraphs: tuple[tuple[Any, str], ...]
    locators: frozenset[str]
    opened: frozenset[str]
    covers: Covers
    excluded: collections.Counter[str]


def manifest(edition: int, root: pathlib.Path) -> dict:
    """The content-keyed manifest of `edition` in the tree at `root` (none while it does not exist)."""
    path = root / extract_rule_catalog.UNHARVESTED_OF[edition].relative_to(REPO)
    return json.loads(path.read_text(encoding="utf-8")) if path.is_file() else {}


def unit_covers(units: dict[str, list], raw: dict, root: pathlib.Path, blocks: frozenset[str],
                declared: dict[str, str]) -> Covers:
    """What covers the lines of `units` (the reader's units of unnumbered text, by clause): each unit's lines with the
    cause its disposition in the manifest `raw` gives when its refuter record stands (text_units.record_refusal: present,
    UPHELD, keyed to the unit's clause, digest and order), and the reader's standing `not-rules` `blocks`; `declared`
    is each clause's block disposition."""
    entries = {c: {(e.get("digest"), e.get("order", 0)): e for e in es}
               for c, es in text_units.entries_of(raw.get(extract_rule_catalog.PARAGRAPH_BLOCKS, {})).items()}

    def records(path: str):
        return extract_rule_catalog.refuter_records(path, root)

    unit_at: dict[tuple[str, int], str | None] = {}
    held: dict[tuple[str, int], str] = {}
    for clause, us in units.items():
        for u, order in text_units.keyed(us):
            e = entries.get(clause, {}).get((u.digest, order))
            d = (e or {}).get("disposition")
            stands = d in (text_units.RESTATES, text_units.NOT_A_RULE) and \
                text_units.record_refusal(e, u, clause, records) is None
            for line in u.lines:
                unit_at[clause, line] = d if stands else None
                held[clause, line] = d or NO_ENTRY
    return Covers(unit_at, blocks, held, declared)


def walk_1985(lines: list[str], rows: list[dict], root: pathlib.Path) -> Walk:
    """THE walk of the 1985 transcription `lines` in the tree at `root` (the catalog's own, `rule_catalog_1985.parse`,
    through `extract_rule_catalog.units_1985`, so the units are the catalog's) and what covers its lines; the declared
    `not-rules` blocks stand when their record does (text_units.block_refusal, at the digest the text has now). `rows`
    (the committed catalog) are not read: the walk is the catalog's own."""
    cat, units, _after, _margin = extract_rule_catalog.units_1985(lines, root)

    def records(path: str):
        return extract_rule_catalog.refuter_records(path, root)

    blocks = frozenset(c for c, info in cat.declared.items() if info.get("disposition") == "not-rules"
                       and text_units.block_refusal(c, info, records, cat.unharvested.get(c, {}).get("digest")) is None)
    paragraphs, excluded = [], collections.Counter()
    for para in cat.paragraphs.values():
        if para.appendix is not None or para.section not in REGION_1985:
            excluded["paragraph outside the normative region"] += 1
        elif para.kind == "FMT":
            excluded["general-format paragraph"] += 1
        else:
            paragraphs.append((para, f"§{1989 if para.section == 'A' else 1985}:{para.locator}"))
    covers = unit_covers(units, manifest(1985, root), root, blocks,
                         {c: str(info.get("disposition")) for c, info in cat.declared.items()})
    return Walk(tuple(paragraphs), frozenset(cat.paragraphs), frozenset(loc for loc, _ in cat.blocks), covers, excluded)


@dataclasses.dataclass(frozen=True)
class Clause:
    """One clause of an ISO transcription as the measure reads it (`walk_iso`): its number (the catalog rows' `section`),
    its title, and its body's text lines as (text, PDF page, folio: none, 1-based line)."""
    locator: str
    title: str
    lines: list[tuple[str, int, str, int]]


def walk_iso(year: int) -> Callable[[list[str], list[dict], pathlib.Path], Walk]:
    """THE walk of the ISO transcription of `year` (extract_rule_catalog.ISO[year]): every clause of `citation.iso_regions`,
    its body read by `extract_rule_catalog.iso_body` (its no-text lines counted by class), and what covers its lines,
    from the units the catalog's extraction segments (`iso_units` over the committed catalog's numbered rows `rows`, a
    general format's and a minted unit's rows left out as `units_by_locator` leaves them) and the declared `not-rules`
    blocks whose record stands (text_units.block_refusal, keyed as the ISO audit keys them: the clause's label)."""
    def walk(lines: list[str], rows: list[dict], root: pathlib.Path) -> Walk:
        ed = extract_rule_catalog.ISO[year]
        raw = manifest(year, root)
        declared = raw.get("blocks", {})
        units = extract_rule_catalog.iso_units(ed, lines, [r for r in rows if "shape" not in r and r["kind"] != "FMT"],
                                               declared)

        def records(path: str):
            return extract_rule_catalog.refuter_records(path, root)

        blocks = frozenset(c for c, info in declared.items() if info.get("disposition") == "not-rules"
                           and text_units.block_refusal(ed.label(c), info, records, None) is None)
        pages = extract_rule_catalog.page_of(lines)
        paragraphs, locators, excluded = [], set(), collections.Counter()
        for clause, title, start, end in citation.iso_regions(lines):
            locators.add(clause)
            if not ed.normative(clause):
                excluded["clause outside the normative region"] += 1
                continue
            if GENERAL_FORMAT_TITLE.fullmatch(title.strip()):
                excluded["general-format clause"] += 1
                continue
            body = []
            for no, text, skip in extract_rule_catalog.iso_body(ed, lines, start, end):
                if skip:
                    excluded[skip] += 1
                else:
                    body.append((text, pages[no - 1], "", no))
            paragraphs.append((Clause(clause, title, body), clause))
        covers = unit_covers(units, raw, root, blocks, {c: str(info.get("disposition")) for c, info in declared.items()})
        return Walk(tuple(paragraphs), frozenset(locators), frozenset(), covers, excluded)
    return walk


@dataclasses.dataclass(frozen=True)
class Reader:
    """How the measure reads one edition: its walk (`Walk`), the field of a catalog row that holds its locator, and the
    `NO_PROSE` classes its text prints."""
    edition: int
    walk: Callable[[list[str], list[dict], pathlib.Path], Walk]
    locator: str
    no_prose: tuple[str, ...]

    @property
    def catalog(self) -> pathlib.Path:
        """The committed catalog, relative to a tree's root (the schema's `editions.of`, its one home)."""
        return extract_rule_catalog.catalog_path(self.edition).relative_to(REPO)


#: THE PER-EDITION TABLE (kb/Work PB6775): the editions this measure reads. A new edition is one row here.
READERS: dict[int, Reader] = {
    1985: Reader(1985, walk_1985, "locator", ("blank", "heading", "table", "comment", "tag", "section title", "label")),
    2002: Reader(2002, walk_iso(2002), "section", ("blank", "heading", "table", "comment", "tag", "caption")),
}


def holes(edition: int, root: pathlib.Path = REPO) -> Holes:
    """THE MEASUREMENT of `edition` in the tree at `root`: `NotMeasured` for an edition no reader here reads."""
    if edition not in READERS:
        raise NotMeasured(f"catalog prose holes are measured for {sorted(READERS)} only: the {edition} transcription is "
                          "read by no reader of this tool (catalog_prose_holes.READERS)")
    reader = READERS[edition]
    rows = json.loads((root / reader.catalog).read_text(encoding="utf-8"))["rules"]
    walked = reader.walk(spec_pdf.markdown(edition, root).read_text(encoding="utf-8").splitlines(), rows, root)
    # ⛔ ONE WALK, CHECKED: every committed row sits at a paragraph of the walk, and every block the walk opened is one of
    # its paragraphs. A row the walk does not reach means the catalog and this measure read different documents.
    drift = sorted({r[reader.locator] for r in rows} - walked.locators) + sorted(walked.opened - walked.locators)
    if drift:
        raise SystemExit(f"catalog prose holes: {len(drift)} catalog locator(s) are no paragraph of the transcription's "
                         f"walk (first {drift[0]}): regenerate the catalog (extract_rule_catalog.py --edition {edition})")
    by_loc: dict[str, list[str]] = collections.defaultdict(list)
    for r in rows:
        by_loc[r[reader.locator]].append(normalise(r["text"]))
    everything = "\x00".join(t for ts in by_loc.values() for t in ts)

    def under(loc: str, preamble: bool) -> list[str]:
        return [t for k, ts in by_loc.items() if k == loc or (not preamble and k.startswith(loc + ".")) for t in ts]

    found: list[Uncovered] = []
    rowless: list[str] = []
    discounted: collections.Counter[str] = collections.Counter()
    excluded = collections.Counter(walked.excluded)
    cover = walked.covers
    numbered = printed = 0
    for para, clause in walked.paragraphs:
        preamble = "." not in para.locator
        scope = under(para.locator, preamble)
        corpus = "\x00".join(scope)
        measured_here = 0
        for text, page, folio, line in prose(para, reader.no_prose, excluded):
            sents = [s for s in sentences(text) if len(s) > MIN_SENTENCE]
            if not sents:
                excluded["fragment"] += 1
                continue
            measured_here += 1
            missing = [s for s in sents if normalise(s) not in corpus]
            if not missing:
                discounted["row"] += 1
                continue
            if (why := cover.cause(clause, line)) is not None:
                discounted[why] += 1
                continue
            reason = cover.why(clause, line)
            if reason == "in no unit" and para.locator in by_loc:
                reason = "in no unit, in a rule block whose rows do not hold it"
            found.append(Uncovered(para.locator, para.title, len(scope), text[:HOLE_TEXT], page, folio,
                                   tuple(s[:HOLE_TEXT] for s in missing if NORMATIVE.search(s)),
                                   all(normalise(s) in everything for s in missing), line, reason))
        if measured_here:
            numbered += 1
            printed += measured_here
            if not scope and not preamble:
                rowless.append(para.locator)
    return Holes(edition, len(rows), numbered, printed, tuple(found), tuple(rowless),
                 {c: discounted[c] for c in COVERS}, dict(excluded.most_common()))


def text_of(h: Holes, listed: int, classes: bool = False) -> str:
    d = h.as_doc(listed)
    out = [f"{h.edition}: {h.printed_paragraphs} printed paragraphs of the normative region measured, in "
           f"{h.numbered_paragraphs} numbered paragraphs, against {h.catalog_rows} catalog rows",
           f"  {h.count} printed paragraphs that nothing covers (in {d['paragraphs-with-holes']} numbered paragraphs; "
           f"{len(h.rowless)} numbered paragraphs have no row at all)",
           "  covered: " + " · ".join(f"{n} by {c}" for c, n in h.discounted.items())
           + " (a unit or block disposition only on its UPHELD record, kb/Work PB6001)",
           f"  floor inside it: {h.deontic} deontic sentences in no row · lead: {h.elsewhere} paragraphs whose text is in a "
           "row of another clause",
           "  by section: " + " · ".join(f"{k} {v}" for k, v in sorted(h.by_section().items()))]
    if h.count:
        out.append("  counted because: " + " · ".join(f"{n} {why}" for why, n in h.by_why().items()))
    if classes:
        out.append("  left out, by class: " + " · ".join(f"{n} {c}" for c, n in h.excluded.items()))
    for big in d["largest"]:
        out.append(f"  {big['locator']}  {big['uncovered']}  {big['title'][:60]}")
    return "\n".join(out)


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description="The normative text of an edition's transcription that no catalog row holds "
                                             "(kb/Work PB5924, PB479).")
    ap.add_argument("--edition", type=int, required=True)
    ap.add_argument("--json", action="store_true")
    ap.add_argument("--list", type=int, default=0, metavar="N", help="also list the N paragraphs with the most holes")
    ap.add_argument("--classes", action="store_true",
                    help="also print every paragraph and line the measure leaves out, by class")
    a = ap.parse_args(argv)
    try:
        h = holes(a.edition)
    except NotMeasured as e:
        print(f"not measured: {e}")
        return 2
    print(json.dumps(h.as_doc(a.list, a.classes), indent=1, ensure_ascii=False) if a.json
          else text_of(h, a.list, a.classes))
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
