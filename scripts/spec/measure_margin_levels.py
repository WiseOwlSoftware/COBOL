#!/usr/bin/env python3
"""Measure, on the printed PDF, the LEVEL of every paragraph a numbered rule's text holds after the rule's own, and
record it as data the rule catalogs read.

WHY A MEASUREMENT. A rule block's numbered rule runs, in the transcription, to the next rule, so a paragraph printed
after it is appended to its text. That is right when the page prints the paragraph at the rule's hanging indent (a
continuation of the rule) and wrong when the page prints it at the block's own margin: then it is a MARGIN PARAGRAPH of
the clause, a unit of unnumbered text with a disposition of its own (§2023:14.8.2.2's "If either the formal parameter or
the argument is a variable length group" sits inside the row `SR-14.8.2.2-2`). The transcription cannot tell the two
apart (the 1985 transcription keeps no indentation at all), so the answer is the printed page, as
`measure_sublist_levels.py`'s is for a sub-list.

ONE MECHANISM FOR EVERY EDITION. The candidates are the edition's reader's (`READERS`: the paragraphs after a rule, and
the block lead-ins that calibrate, each a text_units.BlockParagraph), each with its key (clause, digest of its text,
order among equal digests: the key a unit's disposition has) and the PDF page its text starts on, where the
transcription keeps its pages. 1985's reader is rule_catalog_1985.block_paragraphs; an ISO edition's is its extraction
(extract_rule_catalog.iso_reading: the rule scan holds each rule's lines), for every ISO edition whose
`IsoEdition.margins_measured` is set.

THE PRINTED LINE. Each paragraph is found on its page and the next by its opening words (`offsets`; fuzzily: the 1985
text layer is OCR, the ISO editions' is the typeset text). 2023's transcription keeps no pages, so there the page is
found from the text too (`found_in_text`): in the clause's printed extent, from its heading to the next, the line its
opening words start on. The x of that line, in the edition's body band (`BAND_OF`), is set against the block's margin,
read as the edition's PDF is made (`MARGIN_OF`): a scan's from each page (the leftmost left edge its long lines share), a
typeset PDF's from its layout (the left edge of its rule labels on the pages of one parity). Level 0 is CALIBRATED on
the lead-ins, which print at the block's margin by definition: their median offset (1985 indents every paragraph's first
line, 17.8 pt; the ISO editions indent none), each level `LEVEL_PT` (17.5 pt) deeper.

THE READINGS. A paragraph whose best matches print at more than one level, or not found, is read on the rendered page
(`scripts/render-spec-page.py <page>`) and the reading recorded by hand, with the page and what was seen, in
`scripts/spec/data/margin-readings-<year>.json` (`readings`); `--write` records each reading's level in the data
(`level` 0, or `READ_CONTINUES`, with `read_on_page`). A paragraph neither measured nor read stays `ambiguous` or `not
found`, and in its rule's text. A reading may also correct a level the page shows to be wrong; one that says what the
measurement says (`redundant`), or whose paragraph is gone, is refused.

`--write` records the measurement in `scripts/spec/data/margin-levels-<year>.json`, committed so the catalog
regeneration (`extract_rule_catalog.py`) and its `--check` read it without the licensed PDF: a candidate the data does
not record, or a record no candidate has, is a finding of the edition's catalog (`refusals`), and a level-0 paragraph is
a unit of the content-keyed manifest's `paragraph-blocks` (`at_margin`).

    python scripts/spec/measure_margin_levels.py --edition {1985,2002,2014,2023} [--private <dir>]  # report
    python scripts/spec/measure_margin_levels.py --edition {1985,2002,2014,2023} --write            # record it
    python scripts/spec/measure_margin_levels.py --edition {1985,2002,2014,2023} --check            # no PDF
"""
from __future__ import annotations

import argparse
import collections
import difflib
import html
import json
import pathlib
import re
import statistics
import sys

REPO = pathlib.Path(__file__).resolve().parents[2]
sys.path.insert(0, str(REPO / "scripts" / "spec"))
from cite import norm  # noqa: E402  (ONE notion of "the same words" as the citation checker's)
from measure_sublist_levels import FOOT_Y, LEVEL_PT, _visual_lines  # noqa: E402  (ONE notion of a printed line and a level)
import spec_pdf  # noqa: E402  (the one PDF locator)
sys.path.append(str(REPO / "scripts"))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402

DATA = REPO / "scripts" / "spec" / "data"
#: The recorded levels that are not numbers: the paragraph's first line was found at more than one level, or not at all.
AMBIGUOUS, NOT_FOUND = "ambiguous", "not found"
#: The level of a paragraph read on the rendered page as continuing its rule (at the rule's indent or deeper, or printed
#: as no paragraph of its own: a later amendment's added sentence), where the measurement gives no number.
READ_CONTINUES = "continues the rule (read on the page)"
#: What a reading in `margin-readings-<year>.json` says, and the level `--write` records for it.
READ_LEVELS = {"level 0": 0, "continues the rule": READ_CONTINUES}
#: A printed line matches its paragraph when its opening is within this difflib ratio of the paragraph's (an OCR text
#: layer misreads a few characters a line), over at most `MATCH_CHARS` characters, and holds at least `MIN_CHARS`.
FUZZ, MATCH_CHARS, MIN_CHARS = 0.9, 60, 20
#: How much of a paragraph's text is its opening words where its page is found from them (`found_in_text`): two printed
#: lines or so, long enough that two paragraphs of a clause seldom share it.
OPENING_CHARS = 150
#: The space of no width a transcription writes inside a long number, which the page does not print.
ZERO_WIDTH = "\u200b"
#: The left-edge bin, in points, in which lines share an edge.
MARGIN_BIN = 4
#: How many long lines must share a left edge for it to be the margin (`_margin_of`).
MARGIN_LINES = 2
#: Each edition's PDF body band, (top, bottom) in points from the page top: above it the running head, below it the
#: footer. The 1985 scan prints a page's first body line as high as 41 pt and its running head above 40 pt: a band top of 60 pt
#: would drop the first line of a page (pages 161, 247, 249, 267, 325, 347, 419 and 614). The 2002 PDF prints its running head down to 55 pt and its footer (the copyright
#: line and the folio) from 755 pt, on a 792 pt page; the 2014 PDF is set on the same layout.
BAND_OF = {1985: (40, FOOT_Y), 2002: (60, 750), 2014: (60, 750), 2023: (60, 740)}
#: How each edition's block margin is read (`margins`). "page": the 1985 scan sits differently on every page, so each
#: page's own margin (`_margin_of`). "layout": a typeset PDF prints every page of one parity on one text block, so the
#: margin is the layout's (`layout_margins`); a page's own leftmost shared edge is no margin there, since a page of rule
#: text prints no line at the block's margin at all (§2002:13.16.38.3 GR13's symbols, page 339: every line at the rule's
#: indent) and a table or its legend prints left of it (§2002:12.2.6.3's Table 7, page 222).
MARGIN_OF = {1985: "page", 2002: "layout", 2014: "layout", 2023: "layout"}
#: A rule label at the block's margin, the line `layout_margins` reads the margin from: ISO's `1)`.
RULE_LABEL = re.compile(r"^\d{1,3}\) ")


def data_path(year: int) -> pathlib.Path:
    return DATA / f"margin-levels-{year}.json"


def readings_path(year: int) -> pathlib.Path:
    return DATA / f"margin-readings-{year}.json"


def readings(year: int) -> dict[tuple[str, str, int], dict]:
    """THE READINGS of `year` (`readings_path`): each paragraph the measurement cannot place, read on the rendered page,
    by key (clause, digest, order); empty when the edition records none. A reading that says anything but `READ_LEVELS`
    fails loudly."""
    path = readings_path(year)
    if not path.is_file():
        return {}
    out = {}
    for r in json.loads(path.read_text(encoding="utf-8"))["readings"]:
        if r["read"] not in READ_LEVELS:
            raise ValueError(f"{path.name}: {r['clause']} {r['follows']}: reading {r['read']!r} is not one of "
                             f"{', '.join(READ_LEVELS)}")
        out[(r["clause"], r["digest"], r["order"])] = r
    return out


def _1985():
    """1985's candidates and calibration (rule_catalog_1985.block_paragraphs over the committed catalog's rows)."""
    import inventory_schema  # noqa: PLC0415
    import rule_catalog_1985  # noqa: PLC0415
    lines = spec_pdf.markdown(1985).read_text(encoding="utf-8").splitlines()
    leads, after = rule_catalog_1985.block_paragraphs(lines, inventory_schema.edition(1985).rules())
    return leads, after


def _iso(year: int):
    """An ISO edition's candidates and calibration: its extraction's (extract_rule_catalog.iso_reading), whose rule scan
    holds each numbered rule's lines and segments its paragraphs after the rule (text_units.paragraphs_after)."""
    def read():
        import extract_rule_catalog  # noqa: PLC0415
        cat = extract_rule_catalog.iso_reading(extract_rule_catalog.ISO[year],
                                               spec_pdf.markdown(year).read_text(encoding="utf-8").splitlines())
        return cat.leads, cat.after
    return read


def _readers() -> dict:
    """Each measured edition's reader of its block paragraphs: (lead-ins, paragraphs after a rule), each a
    text_units.BlockParagraph. 1985's, and every ISO edition whose `IsoEdition.margins_measured` is set."""
    import extract_rule_catalog  # noqa: PLC0415
    return {1985: _1985} | {y: _iso(y) for y, ed in sorted(extract_rule_catalog.ISO.items()) if ed.margins_measured}


#: The readers, by edition (`_readers`).
READERS = _readers()


def load(year: int, root: pathlib.Path = REPO) -> dict[tuple[str, str, int], dict]:
    """The recorded measurement of `year` in the tree at `root` by key (clause, digest, order); empty when the edition
    records none."""
    path = root / data_path(year).relative_to(REPO)
    if not path.is_file():
        return {}
    return {(e["clause"], e["digest"], e["order"]): e
            for e in json.loads(path.read_text(encoding="utf-8"))["paragraphs"]}


def refusals(after: list, recorded: dict[tuple[str, str, int], dict],
             read: dict[tuple[str, str, int], dict] | None = None) -> list[str]:
    """THE TRANSCRIPTION HELD TO THE DATA, without the PDF: a paragraph after a rule that the data does not record (new
    text, or text a repair changed: measure it), a record no paragraph has (the text it measured is gone), and a
    reading (`readings`) no paragraph has or the data does not carry (write the data again)."""
    keys = {p.key for p in after}
    out = [f"{p.clause} {p.follows}: a paragraph after the rule that the margin-level data does not record (digest "
           f"{p.unit.digest}, line {p.unit.line}): measure it (measure_margin_levels.py --write)"
           for p in after if p.key not in recorded]
    out += [f"{k[0]} {e.get('follows', '?')}: a margin-level record no paragraph has (digest {k[1]}): its text changed "
            f"or left the rule; measure again" for k, e in recorded.items() if k not in keys]
    for k, r in (read or {}).items():
        if k not in keys:
            out.append(f"{k[0]} {r['follows']}: a reading on page {r['page']} no paragraph has (digest {k[1]}): its text "
                       "changed or left the rule; read it again")
        elif recorded.get(k, {}).get("read_on_page") != r["page"]:
            out.append(f"{k[0]} {r['follows']}: a reading on page {r['page']} the margin-level data does not carry: "
                       "record it (measure_margin_levels.py --write)")
    return out


def at_margin(after: list, recorded: dict[tuple[str, str, int], dict]) -> list:
    """The paragraphs after a rule that the data measures at level 0: margin paragraphs of the clause, units."""
    return [p for p in after if recorded.get(p.key, {}).get("level") == 0]


def unread(recorded: dict[tuple[str, str, int], dict]) -> list[dict]:
    """The records still to be read on the rendered page (`ambiguous`, `not found`)."""
    return [e for e in recorded.values() if e["level"] in (AMBIGUOUS, NOT_FOUND)]


def _margin_of(vis: list[tuple[float, str]]) -> float:
    """The page's own margin: the leftmost left edge (`MARGIN_BIN` bins) that at least `MARGIN_LINES` of its long lines
    share. An OCR speck is short and a stray edge is one line, so neither is the margin; nor is the COMMONEST edge, which
    on a page of indented rule text is the indent (page 707 of the 1985 PDF: 4 lines at the margin, 9 at the indent)."""
    xs = [x for x, t in vis if len(t) >= MIN_CHARS]
    bins = collections.Counter(round(x / MARGIN_BIN) for x in xs)
    shared = [k for k, v in bins.items() if v >= MARGIN_LINES]
    if not shared:
        return min((x for x, _ in vis), default=0.0)
    near = [x for x in xs if round(x / MARGIN_BIN) == min(shared)]
    return sum(near) / len(near)


def layout_margins(doc, band: tuple[float, float]) -> dict[int, float]:
    """A typeset PDF's block margin by page parity (1 odd, 0 even): the commonest left edge (to 0.1 pt) of the lines
    that open with a rule label (`RULE_LABEL`), which the ISO editions print at the block's margin. A parity with no
    rule label fails loudly."""
    edges: dict[int, collections.Counter] = {0: collections.Counter(), 1: collections.Counter()}
    for pg in range(1, doc.page_count + 1):
        for x, text in _visual_lines(doc[pg - 1], *band):
            if RULE_LABEL.match(text):
                edges[pg % 2][round(x, 1)] += 1
    if not all(edges.values()):
        raise SystemExit("⛔ no rule label on the pages of one parity: the layout's margin cannot be read")
    return {parity: c.most_common(1)[0][0] for parity, c in edges.items()}


def margins(year: int, doc, band: tuple[float, float]):
    """The block margin of `year`'s PDF page as `MARGIN_OF` reads it: a function of (page, its printed lines)."""
    if MARGIN_OF[year] == "page":
        return lambda _pg, vis: _margin_of(vis)
    layout = layout_margins(doc, band)
    return lambda pg, _vis: layout[pg % 2]


def _fuzzy(want: str, got: str) -> float:
    n = min(len(want), len(got), MATCH_CHARS)
    return difflib.SequenceMatcher(None, want[:n], got[:n]).ratio() if n else 0.0


#: One printed line a paragraph's opening matches: its PDF page, its x offset from the page's margin, and how well it
#: matches (`_fuzzy`'s ratio, then how many characters were compared: a short line matches a long opening only on its
#: own few characters, so a full-length match of equal ratio is the better).
Match = tuple[int, float, float, int]


def offsets(doc, paragraphs: list, band: tuple[float, float], margin_of) -> list[list[Match]]:
    """For each paragraph, every printed line its opening matches (`Match`), on its page and, when not there, the next,
    its offset from the margin `margin_of(page, lines)` gives (`margins`); a page's lines are read in the body `band`
    (`BAND_OF`)."""
    cache: dict[int, tuple[list, float]] = {}
    out = []
    for p in paragraphs:
        want = norm(p.unit.text.replace("\\", ""))
        found: list[tuple[int, float]] = []
        for pg in (p.page, p.page + 1):
            if not 1 <= pg <= doc.page_count:
                continue
            if pg not in cache:
                vis = _visual_lines(doc[pg - 1], *band)
                cache[pg] = (vis, margin_of(pg, vis))
            vis, margin = cache[pg]
            found += [(pg, round(x0 - margin, 1), ratio, min(len(want), len(got), MATCH_CHARS)) for x0, text in vis
                      if len(got := norm(text)) >= MIN_CHARS and (ratio := _fuzzy(want, got)) >= FUZZ]
            if found:
                break
        out.append(found)
    return out


def opening(p) -> tuple[str, bool]:
    """The opening words the page prints of paragraph `p` (`cite.norm`, at most `OPENING_CHARS`), and whether they are
    its whole text: a transcription's character entities read as their characters, its escapes and zero-width spaces
    dropped."""
    words = norm(html.unescape(p.unit.text).replace(ZERO_WIDTH, "").replace("\\", ""))
    return words[:OPENING_CHARS], len(words) <= OPENING_CHARS


def extents(doc, band: tuple[float, float]) -> dict[str, list[tuple[int, float, float]]]:
    """Each numbered clause's printed extent, from its heading to the next (`clause_page.index`, reading order): its
    PDF pages, each with the (top, bottom) of the body `band` that is the clause's own, the headings excluded."""
    import clause_page  # noqa: PLC0415
    heads = clause_page.index(doc)
    out: dict[str, list[tuple[int, float, float]]] = {}
    for h, after in zip(heads, heads[1:] + [clause_page.Heading("", "", doc.page_count, band[1] + 1)]):
        out.setdefault(h.clause, [(pg, h.y + 1 if pg == h.page else band[0], after.y - 1 if pg == after.page else band[1])
                                  for pg in range(h.page, after.page + 1)])
    return out


def found_in_text(doc, paragraphs: list, of_clause: dict[str, list[tuple[int, float, float]]], margin_of) -> list[list[Match]]:
    """`offsets` for a transcription that keeps no pages (2023: `BlockParagraph.page` is 0), whose paragraphs' pages are
    found from the text. A paragraph opens on a printed line of its clause's extent (`extents`), and the words from that
    line on are its opening words exactly (`opening`; a paragraph shorter than that also ends where a line does). Of
    several such lines the paragraph's is the first after the one the clause's paragraph before it opens on, since both
    run in the text's order; but when they print at different levels ALL are returned, so `level_of` answers AMBIGUOUS
    and the page is read. No such line: no match, and the page is read."""
    out: dict[int, list[Match]] = {}
    by_clause: dict[str, list] = {}
    for p in paragraphs:
        by_clause.setdefault(p.clause, []).append(p)
    for clause, ps in by_clause.items():
        lines: list[tuple[int, float]] = []          # each printed line's page and offset from its margin
        text, starts = "", {}                         # the extent's words, and the line that starts at each position
        for pg, top, bottom in of_clause.get(clause, []):
            vis = _visual_lines(doc[pg - 1], top, bottom)
            margin = margin_of(pg, vis)
            for x0, line in vis:
                if words := norm(line):
                    starts[len(text)] = len(lines)
                    lines.append((pg, round(x0 - margin, 1)))
                    text += words + " "
        last = -1
        for p in sorted(ps, key=lambda p: p.unit.line):
            want, whole = opening(p)
            at = [i for pos, i in starts.items() if want and text.startswith(want + " " if whole else want, pos)
                  and (not whole or pos + len(want) + 1 in starts or pos + len(want) + 1 == len(text))]
            if len({round(lines[i][1] / LEVEL_PT) for i in at}) == 1 and (later := [i for i in at if i > last]):
                at = [last := later[0]]
            out[id(p)] = [(*lines[i], 1.0, len(want)) for i in at]
    return [out[id(p)] for p in paragraphs]


def best(found: list[Match]) -> list[Match]:
    """The matches that match best (`Match`: the highest ratio, then the most characters compared). A paragraph whose
    opening is a near copy of a sibling's (§1985:VI.6.23.4's "If index-name-2 is specified" beside rule (2)'s "If
    index-name-1 is specified", page 360) matches the sibling's line too, but less well than its own."""
    top = max(((r, n) for *_, r, n in found), default=None)
    return [m for m in found if (m[2], m[3]) == top]


def redundant(measured: int | str, read: str) -> bool:
    """Does the measured level already say what the reading `read` (`READ_LEVELS`) says of its paragraph: at the margin,
    or not? A reading is of a paragraph the measurement cannot place, or CORRECTS one it places wrongly: the last cell of
    §2023:14.9.13.3's Table 15 starts 0.3 pt from the block's margin (page 650) and is no margin paragraph."""
    return measured not in (AMBIGUOUS, NOT_FOUND) and (measured == 0) == (READ_LEVELS[read] == 0)


def level_of(found: list[Match], base: float) -> int | str:
    """The printed level of a paragraph from its best matched lines (`offsets`, `best`) and the calibrated level-0
    offset `base`: AMBIGUOUS only when equally good matches print at different levels. A negative level is a first line
    printed LEFT of a paragraph's opening (1985 indents every paragraph's first line, so such a line continues the text
    above it, after a display or a figure): it is no margin paragraph, and is recorded as measured."""
    levels = sorted({round((m[1] - base) / LEVEL_PT) for m in best(found)})
    return NOT_FOUND if not levels else levels[0] if len(levels) == 1 else AMBIGUOUS


def measure(year: int, private: pathlib.Path) -> dict:
    """The measurement of `year`'s paragraphs after a rule, calibrated on its lead-ins: the data file's document."""
    import pymupdf  # noqa: PLC0415  (PyMuPDF, as the sibling tools use it; only a measurement needs it)
    leads, after = READERS[year]()
    with pymupdf.open(spec_pdf.require(year, private)) as doc:
        margin_of = margins(year, doc, BAND_OF[year])
        # A transcription that keeps its pages gives each paragraph's; one that keeps none has them found in the text.
        found = (offsets(doc, leads + after, BAND_OF[year], margin_of) if any(p.page for p in after) else
                 found_in_text(doc, leads + after, extents(doc, BAND_OF[year]), margin_of))
        lead_found, after_found = found[:len(leads)], found[len(leads):]
    first = [f[0][1] for f in lead_found if len({round(m[1] / LEVEL_PT) for m in f}) == 1]
    base = statistics.median(first)
    lead_levels = collections.Counter(str(level_of(f, base)) for f in lead_found)
    read = readings(year)
    paragraphs, measured_read = [], []           # measured_read: the readings that say what the measurement says
    for p, f in zip(after, after_found):
        entry = {"clause": p.clause, "follows": p.follows, "digest": p.unit.digest, "order": p.order,
                 "page": p.page or (best(f)[0][0] if f else 0),
                 "level": level_of(f, base), "x_offset_pt": best(f)[0][1] if f else None,
                 "text": re.sub(r"\s+", " ", p.unit.text)[:80]}
        if (r := read.get(p.key)) is not None:
            if redundant(entry["level"], r["read"]):
                measured_read.append(f"{p.clause} {p.follows} (page {r['page']}): measured at level {entry['level']}")
            entry |= {"page": p.page or r["page"], "level": READ_LEVELS[r["read"]], "read_on_page": r["page"]}
        paragraphs.append(entry)
    gone = sorted(read.keys() - {p.key for p in after})
    if measured_read or gone:
        raise SystemExit(f"⛔ readings in {readings_path(year).name} the measurement no longer needs, or no paragraph "
                         "has: remove them\n  " + "\n  ".join(
                             measured_read + [f"{k[0]} digest {k[1]}: no paragraph" for k in gone]))
    return {"$comment": [f"Written by scripts/spec/measure_margin_levels.py --edition {year} --write; never edit by hand "
                         "(kb/Work PB5449 item 3, decision PB5448 point 4).",
                         "Every paragraph a numbered rule's text holds after the rule's own, measured on the printed PDF: "
                         "level 0 prints at the block's margin (a margin paragraph of the clause, a unit), deeper at the "
                         "rule's hanging indent (its continuation). A paragraph the measurement cannot place is read on "
                         f"the rendered page ({readings_path(year).name}): its level is the reading's, with "
                         "'read_on_page'. Keyed as a unit's disposition is: clause, digest, order."],
            "calibration": {"lead-ins": len(leads), "measured": len(first), "base_offset_pt": round(base, 1),
                            "level_step_pt": LEVEL_PT, "lead-in levels": dict(sorted(lead_levels.items()))},
            "paragraphs": paragraphs}


def tally(paragraphs: list[dict]) -> dict[str, int]:
    """The recorded paragraphs by what their level makes them: a margin paragraph (level 0), a continuation printed at
    the rule's indent (deeper) or left of a paragraph's opening (negative), or one to read on the rendered page."""
    def kind(level) -> str:
        if level == READ_CONTINUES:
            return "read on the page: continues the rule"
        if not isinstance(level, int):
            return f"{level} (to read on the page)"
        if level == 0:
            return "level 0 (a unit)"
        return "deeper (continues the rule)" if level > 0 else "left of the indent (continues the text)"
    return dict(sorted(collections.Counter(kind(e["level"]) for e in paragraphs).items()))


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    spec_pdf.add_edition_argument(ap)
    mode = ap.add_mutually_exclusive_group()
    mode.add_argument("--write", action="store_true", help="record the measurement in the edition's data file")
    mode.add_argument("--check", action="store_true", help="hold the transcription to the recorded data (no PDF)")
    ap.add_argument("--private", type=pathlib.Path, default=spec_pdf.PRIVATE,
                    help="the directory holding the licensed PDFs (default: the specs-private submodule)")
    args = ap.parse_args()
    reader = READERS.get(args.edition)
    if reader is None:
        sys.exit(f"the {args.edition} reader of the paragraphs after a rule is not built (kb/Work PB5449 item 3: only "
                 f"{', '.join(map(str, READERS))} measures)")
    if args.check:
        bad = refusals(reader()[1], load(args.edition), readings(args.edition))
        for b in bad:
            print(f"⛔ {b}")
        print(f"=== MARGIN LEVELS {args.edition}: {'RED' if bad else 'GREEN'} — {len(load(args.edition))} recorded, "
              f"{len(bad)} refusal(s) ===")
        return 1 if bad else 0
    doc = measure(args.edition, args.private)
    print(f"lead-ins (calibration): {doc['calibration']}")
    print(f"paragraphs after a rule: {len(doc['paragraphs'])} {tally(doc['paragraphs'])}")
    if args.write:
        data_path(args.edition).write_text(json.dumps(doc, indent=1, ensure_ascii=False) + "\n", encoding="utf-8",
                                           newline="\n")
        print(f"wrote {data_path(args.edition).relative_to(REPO).as_posix()}")
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
