#!/usr/bin/env python3
"""ref_standard.py — THE STANDARD AS AN APPENDIX OF THE MANUAL: the four transcriptions as Starlight pages, one stable
anchor for every citable thing.

    python scripts/docs/ref_standard.py --write [--edition 1985|2002|2014|2023]   # docs/manual/standard/<edition>/
    python scripts/docs/ref_standard.py --url "§1985:VI.6.19.4 GR3"                # the page and anchor a citation names
    python scripts/docs/ref_standard.py --self-test

WHAT IS PUBLISHED (owner decision R50.2, kb/Work/R50-documentation-set.md). Each of specs/ANSI_COBOL_1985.md,
ISO_COBOL_2002.md, ISO_COBOL_2014.md and ISO_COBOL_2023.md is rendered under docs/manual/standard/<edition>/. The
edition's INDEX page opens with the transcription's Preface, verbatim and first, which carries the acknowledgment
paragraphs its edition prints; then the contents. The text between the Preface and the first section or clause is the
FRONT MATTER page. Each 1985 section (I to XVIII, the appendices) and each ISO clause or annex is a page; a page larger
than `LIMIT` is split into a page per subclause, recursively, its own text before the first subclause staying on the
parent page. The 1985 transcription's two amendments are the pages `amendment-1` (X3.23a-1989, cited `§1989:`) and
`amendment-2` (X3.23b-1993, cited `§1993:`), and the Errata it appends (the transcription's own record of its departures
from the printed page, no part of the standard) is the page `errata` (`TAIL_85`). The text itself is the transcription's,
unchanged but for its `## Page N` headings, which become a page marker (`id="page-N"`) so they do not crowd the table of
contents; its same-document links (`](#id)`), each pointed at the page that carries `id` once the document is split
(`Plan.ids`, `relink`); its general formats' opening tag, which drops the transcription's inline line height
(`published`); and the lists it writes one item per line, which Markdown would run together, each made a list
(`listed`). The pages that open an edition carry a sidebar label without the edition's name (`SIDEBAR_LABELS`). A
page whose table of contents would list more than `TOC_LIMIT` headings lists its level-2 headings only (the Errata: the
table that opens it lists its 338 entries).

THE ANCHOR SCHEME. Every citable region of an edition (`citation.regions`: a clause, a 1985 paragraph, a printed page)
and every rule its rule book anchors (`cite.rule_book`: a catalog's rules, or the numbered labels of an edition with no
catalog) carries an HTML anchor whose id is `anchor(locator, designator)`: the locator and the rule designator,
lower-cased, each run of other characters one hyphen. So

    §1985:VI.6.19.4 GR3   ->  standard/1985/<page>/#vi-6-19-4-gr3
    §2023:14.9.6.3 SR1    ->  standard/2023/<page>/#14-9-6-3-sr1
    §1985:p.VI-20         ->  standard/1985/<page>/#p-vi-20
    §1989:A.2.5.3 AR1     ->  standard/1985/amendment-1/#a-2-5-3-ar1

A sub-item path (`GR6d.2`) names its rule's anchor (`GR6`); `Format n`, `Table n` and `item n` name the clause's. The
page is the one whose text holds the anchor: `url(citation)` is the one place that answers it, and every generated
page links a citation through it.

WHY THE PAGES ARE NOT COMMITTED. They are a pure function of the transcriptions, about 10 MB that would duplicate
specs/ in the tree and change with every transcription repair. The bundle step of DESIGN-USER-DOCUMENTATION section 3
runs `--write` before it packs the manual, and docs/manual/standard/ is ignored by git. What other pages need of
them, the anchor of every citation they link, is computed here from the transcriptions (`plan`), and `rendered` gives
the pages in memory, so the link check (scripts/docchecks/reference.py) judges the pages the bundle publishes, every
link on them included, without writing them.
"""
from __future__ import annotations

import argparse
import dataclasses
import functools
import re
import sys
from pathlib import Path

sys.path.append(str(Path(__file__).resolve().parents[1]))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "spec"))
import citation  # noqa: E402  (the one citation grammar and the transcriptions' regions)
import cite  # noqa: E402  (the rule books: where each rule's text begins)

sys.path.insert(0, str(Path(__file__).resolve().parent))
import ref_pages  # noqa: E402

REPO = Path(__file__).resolve().parents[2]
OUT = "docs/manual/standard"
#: The appendix's place in the manual: its pages' paths and URLs start with it.
OUT_URL = "standard"
#: The editions published, each with the document it is.
EDITIONS = {1985: "ANSI X3.23-1985", 2002: "ISO/IEC 1989:2002", 2014: "ISO/IEC 1989:2014", 2023: "ISO/IEC 1989:2023"}
#: A page larger than this many characters is split into its subclauses.
LIMIT = 256 * 1024
#: What the 1985 transcription prints after the standard, each on a page of its own: its heading, its page, its title.
#: The two amendments, then the transcription's Errata, which is no part of the standard or its amendments.
TAIL_85 = (("# AMENDMENT 1:", "amendment-1", "Amendment 1 (ANSI X3.23a-1989): Intrinsic Function module"),
           ("# AMENDMENT 2:", "amendment-2", "Amendment 2 (ANSI X3.23b-1993): Correction amendment"),
           ("# Errata — ", "errata", "Errata: the corrections applied to this transcription"))
#: A page whose table of contents (its level-2 and level-3 headings, Starlight's default) would list more entries than
#: this lists its level-2 headings only.
TOC_LIMIT = 200
#: The sidebar label of the pages that open an edition. The site lists an edition's pages under a group that names the
#: edition, so these say what the page holds without repeating the edition's name; the page title keeps it.
SIDEBAR_LABELS = {"index": "Preface and contents", "front": "Front matter"}
PAGE_HEADING = re.compile(r"^## Page (\d+)\s*$")
#: A general format's opening tag as the transcriptions write it. The inline line height is the transcription's own
#: (its diagrams' box-drawing strokes join at one line); the manual's pages leave line height to the site's stylesheet,
#: so a published page opens the block with a bare `<pre>` (`published`).
STYLED_PRE = '<pre style="line-height:1">'
#: The label of an item of a list the transcription writes one item per line with no blank line between, which
#: Markdown would run together as one paragraph: `1\)` and `a\)` (the 2023 transcription escapes the parenthesis), `a.`,
#: `(1)` and `(a)`. A label Markdown reads as a list item of its own (`1.`, `-`) is no such label. The anchors
#: `render_lines` places before a line's text, and a box's opening bar, may precede it.
_LIST_ITEM = re.compile(r"^(?P<lead>(?:<a id=\"[^\"]*\"></a>)*║?(?:<a id=\"[^\"]*\"></a>)*)"
                        r"(?:(?P<num>[0-9]+)\\\)|(?P<let>[a-z])(?:\\\)|\.)"
                        r"|\\?\((?:(?P<pnum>[0-9]+)|(?P<plet>[a-z]))\\?\))"
                        r"\s+(?P<text>\S.*)$")
_MARKUP = re.compile(r"<[^>]+>|[║*]")
#: An HTML id the transcription writes (`<a id="section-6-2-3-1"></a>`).
_ID = re.compile(r'\bid="([^"]+)"')
#: A same-document link of the transcription: `](#id)`.
_SAME_DOC_LINK = re.compile(r"\]\(#([^)\s]+)\)")


def anchor(locator: str, designator: str | None = None) -> str:
    """THE ANCHOR ID of a locator, or of a rule of it: lower-cased, each run of other characters one hyphen."""
    raw = f"{locator} {designator}" if designator else locator
    return re.sub(r"[^a-z0-9]+", "-", raw.lower()).strip("-")


def base_designator(rule: str | None) -> str | None:
    """The designator whose anchor a citation's rule names: a numbered rule without its sub-item path (`GR6d.2` -> `GR6`),
    a unit designator as written (`p3`, `Table 1 row 2`), None for a rule that names its clause (`Format 2`, `Table 4`,
    `item 3`)."""
    if not rule:
        return None
    m = re.fullmatch(citation.NUMBERED_DESIGNATOR, rule)
    if m:
        sublist = int(m["list"]) if m["list"] else 1
        n = int(m["lord"]) if m["lord"] else int(m["n"])
        return citation.rule_designator(m["kind"], n, sublist)
    if re.fullmatch(citation.UNIT_RULE, rule):
        return rule
    return None


@dataclasses.dataclass
class Page:
    slug: str
    title: str
    ranges: list[tuple[int, int]]
    kind: str                       # "index", "front", "unit"
    parent: str | None = None
    children: list[str] = dataclasses.field(default_factory=list)


@dataclasses.dataclass
class Plan:
    """An edition's pages and where each anchor lies: `anchors[(token, id)]` is (page slug, line); `ids[id]` is the page
    that carries `id`, for every id of the published pages: the anchors, the page markers and the transcription's own."""
    edition: int
    lines: list[str]
    pages: list[Page]
    anchors: dict[tuple[int, str], tuple[str, int]]
    ids: dict[str, str]

    def page(self, slug: str) -> Page:
        return next(p for p in self.pages if p.slug == slug)


def clean_title(line: str) -> str:
    return re.sub(r"\s+", " ", _MARKUP.sub("", line.lstrip("#").strip())).strip()


def _unit_slug(edition: int, locator: str) -> str:
    if edition == 1985:
        head, *rest = locator.split(".")
        word = "section" if re.fullmatch(r"[IVX]+", head) else "appendix"
        return "-".join([word, head.lower(), *rest])
    head, *rest = locator.split(".")
    word = "clause" if head.isdigit() else "annex"
    return "-".join([word, head.lower(), *rest])


def _children(regions, locator: str) -> list[tuple[str, int]]:
    """(locator, start) of each direct subclause of `locator`, in order, its first region only."""
    depth = locator.count(".") + 1
    seen: dict[str, int] = {}
    for loc, _t, s, _e in regions:
        if loc.startswith(locator + ".") and loc.count(".") == depth and loc not in seen:
            seen[loc] = s
    return sorted(seen.items(), key=lambda kv: kv[1])


def _size(lines: list[str], s: int, e: int) -> int:
    return sum(len(x) + 1 for x in lines[s:e])


def _split(edition: int, lines: list[str], regions, locator: str, s: int, e: int, title: str,
           parent: str | None, out: list[Page]) -> None:
    slug = _unit_slug(edition, locator)
    page = Page(slug, title, [(s, e)], "unit", parent)
    out.append(page)
    kids = [(loc, start) for loc, start in _children(regions, locator) if s <= start < e]
    if _size(lines, s, e) <= LIMIT or not kids:
        return
    page.ranges = [(s, kids[0][1])]
    for k, (loc, start) in enumerate(kids):
        end = kids[k + 1][1] if k + 1 < len(kids) else e
        page.children.append(_unit_slug(edition, loc))
        _split(edition, lines, regions, loc, start, end, f"{loc} {_heading_words(lines[start])}",
               slug, out)


def _heading_words(line: str) -> str:
    """A heading's words without its number."""
    return re.sub(r"^[0-9A-Z]+(?:\.[0-9]+)*\.?\s+", "", clean_title(line)).strip()


@functools.lru_cache(maxsize=None)
def plan(edition: int, repo: Path = REPO) -> Plan:
    """The pages of `edition` and every anchor's page (module docstring)."""
    loaded = citation.regions(edition, repo)
    if loaded is None:
        raise SystemExit(f"FATAL: the {edition} transcription is not in this tree")
    lines, regions = loaded
    preface_end = next(i for i, l in enumerate(lines) if i > 0 and l.startswith("# "))
    top = [(loc, s, e) for loc, _t, s, e in regions if "." not in loc and not loc.startswith("p.")]
    pages: list[Page] = [Page("index", f"{EDITIONS[edition]} (transcription)", [(0, preface_end)], "index")]
    first = min(s for _l, s, _e in top)
    pages.append(Page("front-matter", f"{EDITIONS[edition]}: front matter", [(preface_end, first)], "front"))
    tail = len(lines)
    if edition == 1985:
        heads = [(next(i for i, l in enumerate(lines) if l.startswith(prefix)), slug, title)
                 for prefix, slug, title in TAIL_85]
        tail = heads[0][0]
    ordered = sorted(top, key=lambda t: t[1])
    for k, (loc, s, _e) in enumerate(ordered):
        e = ordered[k + 1][1] if k + 1 < len(ordered) else tail
        word = "Section" if edition == 1985 and re.fullmatch(r"[IVX]+", loc) else (
            "Appendix" if edition == 1985 else ("Clause" if loc.isdigit() else "Annex"))
        title = clean_title(lines[s]) if edition == 1985 else f"{word} {loc} {_heading_words(lines[s])}".strip()
        _split(edition, lines, regions, loc, s, e, title or f"{word} {loc}", None, pages)
    if edition == 1985:
        for k, (start, slug, title) in enumerate(heads):
            end = heads[k + 1][0] if k + 1 < len(heads) else len(lines)
            pages.append(Page(slug, title, [(start, end)], "unit"))
    owner: list[str | None] = [None] * len(lines)
    for p in pages:
        for s, e in p.ranges:
            for i in range(s, e):
                owner[i] = p.slug
    anchors: dict[tuple[int, str], tuple[str, int]] = {}

    def place(token: int, aid: str, line: int) -> None:
        if (token, aid) not in anchors and 0 <= line < len(lines) and owner[line]:
            anchors[(token, aid)] = (owner[line], line)

    for token in citation.printed_with(edition):
        loaded_t = citation.regions(token, repo)
        if loaded_t is None:
            continue
        starts: dict[str, int] = {}
        for loc, _t, s, _e in loaded_t[1]:
            starts.setdefault(loc, s)
            place(token, anchor(loc), s)
        book = cite.rule_book(token, repo)
        for loc, rules in book.rules.items():
            for r in rules:
                place(token, anchor(loc, r.designator), r.lines[0] if r.lines else starts.get(loc, -1))
    ids: dict[str, str] = {}
    for i, line in enumerate(lines):
        if owner[i]:
            m = PAGE_HEADING.match(line)
            for aid in ([f"page-{m[1]}"] if m else []) + _ID.findall(line):
                ids.setdefault(aid, owner[i])
    for (_token, aid), (slug, _line) in anchors.items():
        ids.setdefault(aid, slug)
    return Plan(edition, lines, pages, anchors, ids)


def target(c: citation.Citation, repo: Path = REPO) -> tuple[int, str, str] | None:
    """(edition, page slug, anchor id) of the place a citation names, or None when no anchor is that citation's."""
    edition = citation.SOURCE_EDITION.get(c.edition, c.edition)
    if edition not in EDITIONS:
        return None
    p = plan(edition, repo)
    rule = base_designator(c.rule)
    for aid in ([anchor(c.locator, rule)] if rule else []) + [anchor(c.locator)]:
        hit = p.anchors.get((c.edition, aid))
        if hit:
            return edition, hit[0], aid
    return None


def url(c: citation.Citation | str, repo: Path = REPO) -> str | None:
    """THE URL of a citation, relative to the manual's root (`standard/1985/section-vi-6/#vi-6-19-4-gr3`), or None."""
    if isinstance(c, str):
        c = citation.parse(c)
    t = target(c, repo)
    return None if t is None else f"{OUT_URL}/{t[0]}/{t[1]}/#{t[2]}"


def relative(from_url: str, to_url: str) -> str:
    """A link from the page at `from_url` (a manual URL like `reference/1985/data-division/picture-clause/`) to `to_url`."""
    depth = len([s for s in from_url.split("/") if s])
    return "../" * depth + to_url


def link(c: citation.Citation | str, from_url: str, repo: Path = REPO, text: str | None = None) -> str:
    """A Markdown link to a citation's anchor from the page at `from_url`; the citation alone when it has no anchor."""
    shown = text or (c if isinstance(c, str) else citation.render(c))
    u = url(c, repo)
    return f"[{shown}]({relative(from_url, u)})" if u else shown


def clip(text: str, limit: int) -> str:
    """`text`, cut at a word boundary to at most `limit` characters and marked with an ellipsis, never inside a
    citation (a cut citation would cite something else, or nothing)."""
    if len(text) <= limit:
        return text
    spans = [(c.start, c.end) for c in citation.scan(text)]
    cut = max((i for i, ch in enumerate(text[:limit]) if ch == " " and not any(a < i < b for a, b in spans)), default=0)
    return text[:cut].rstrip(" ,;:(—-") + "…" if cut else text[:limit].rsplit("§", 1)[0].rstrip() + "…"


def linked_text(text: str, from_url: str, repo: Path = REPO) -> str:
    """`text` made safe for Markdown (`ref_pages.md_escape`), without its register-note references
    (`ref_pages.drop_note_references`), each citation in it a link to its anchor from the page at `from_url`; a malformed
    citation is kept as written."""
    def escaped(segment: str) -> str:
        if not segment.strip():
            return " " if segment else ""
        return (" " if segment[0].isspace() else "") + ref_pages.md_escape(segment) + (" " if segment[-1].isspace() else "")

    text = ref_pages.drop_note_references(text)
    out: list[str] = []
    pos = 0
    for c in citation.scan(text):
        out.append(escaped(text[pos:c.start]))
        written = text[c.start:c.end]
        out.append(written if c.error else link(c, from_url, repo, text=written))
        pos = c.end
    out.append(escaped(text[pos:]))
    return re.sub(r"\s+", " ", "".join(out)).strip()


# ── rendering ─────────────────────────────────────────────────────────────────────────────────────────────────────────

def _block_starts(lines: list[str], s: int, e: int) -> dict[int, int]:
    """For each line of [s, e) inside a block an anchor cannot sit in (a fence, a <pre>, an HTML table, a pipe table, an
    indented code line), the line that opens the block."""
    out: dict[int, int] = {}
    i = s
    while i < e:
        line = lines[i]
        stripped = line.lstrip()
        end = None
        if stripped.startswith("```"):
            end = next((j for j in range(i + 1, e) if lines[j].lstrip().startswith("```")), e - 1)
        elif re.match(r"<pre\b", stripped, re.I):
            end = next((j for j in range(i, e) if "</pre>" in lines[j].lower()), e - 1)
        elif re.match(r"<table\b", stripped, re.I):
            end = next((j for j in range(i, e) if "</table>" in lines[j].lower()), e - 1)
        elif stripped.startswith("|"):
            end = i
            while end + 1 < e and lines[end + 1].lstrip().startswith("|"):
                end += 1
        elif line.startswith("    ") and stripped:
            end = i
        if end is not None:
            for j in range(i, end + 1):
                out[j] = i
            i = end + 1
        else:
            i += 1
    return out


def _tags(ids: list[str]) -> str:
    return "".join(f'<a id="{a}"></a>' for a in ids)


def render_lines(lines: list[str], s: int, e: int, at: dict[int, list[str]]) -> list[str]:
    """Lines [s, e) with each anchor of `at` (line -> ids) placed, and each `## Page N` heading made a page marker."""
    blocks = _block_starts(lines, s, e)
    placed: dict[int, list[str]] = {}
    before: dict[int, list[str]] = {}
    for line_no, ids in at.items():
        if not s <= line_no < e:
            continue
        if line_no in blocks:
            before.setdefault(blocks[line_no], []).extend(ids)
        else:
            placed.setdefault(line_no, []).extend(ids)
    out: list[str] = []
    for i in range(s, e):
        line = lines[i]
        if i in before:
            out += ["", _tags(before[i]), ""]
        ids = placed.get(i, [])
        if m := PAGE_HEADING.match(line):
            out += [f'<p class="spec-page" id="page-{m[1]}">{_tags(ids)}Page {m[1]}</p>', ""]
            continue
        if ids:
            tags = _tags(ids)
            if m := re.match(r"^(#{1,6}\s+|\s*>\s?|\s*(?:[-*+]|\d+[.)])\s+)", line):
                line = line[:m.end()] + tags + line[m.end():]
            elif line.strip():
                lead = len(line) - len(line.lstrip())
                line = line[:lead] + tags + line[lead:]
            else:
                line = tags
        out.append(line)
    return out


def published(line: str) -> str:
    """A transcription line as a page of the manual prints it: a general format opens with a bare `<pre>`
    (`STYLED_PRE`)."""
    return "<pre>" + line[len(STYLED_PRE):] if line.startswith(STYLED_PRE) else line


def _item(line: str) -> tuple[str, int, str] | None:
    """(list type, ordinal, the item's text with its anchors and box bar) of a `_LIST_ITEM` line, or None."""
    m = _LIST_ITEM.match(line)
    if m is None:
        return None
    if m["num"] or m["pnum"]:
        kind, n = "1", int(m["num"] or m["pnum"])
    else:
        kind, n = "a", ord(m["let"] or m["plet"]) - ord("a") + 1
    return kind, n, m["lead"] + m["text"]


def listed(lines: list[str]) -> list[str]:
    """`lines` with each list the transcription writes one item per line (`_LIST_ITEM`) made a list. Markdown reads
    such lines as one paragraph, so the page would run the items together. A list is two or more items of one type,
    numbered in sequence, the next item on the following line or after blank lines only, and at least one item
    directly followed by the next; an item's text runs on over the lines that follow it up to a blank line or the next
    item. It is printed as an HTML ordered list of its type (`type="a"` for letters) starting at its first item's
    ordinal, each item's text a Markdown paragraph of its own, so the links and anchors in it are read as written. The
    label the transcription prints is the list's numbering; nothing else changes. Lines inside a fence, a `<pre>`, a
    table or a quotation are never items."""
    blocks = _block_starts(lines, 0, len(lines))
    out: list[str] = []
    i = 0
    while i < len(lines):
        first = None if i in blocks or lines[i].lstrip().startswith(">") else _item(lines[i])
        if first is None:
            out.append(lines[i])
            i += 1
            continue
        kind, n0, _text = first
        items: list[list[str]] = []
        glued = False
        j, n = i, n0
        while j < len(lines) and j not in blocks:
            it = _item(lines[j])
            if it is None or it[0] != kind or it[1] != n:
                break
            body = [it[2]]
            j += 1
            while j < len(lines) and lines[j].strip() and j not in blocks and _item(lines[j]) is None:
                body.append(lines[j])
                j += 1
            items.append(body)
            nxt = _item(lines[j]) if j < len(lines) and j not in blocks else None
            if nxt is not None and nxt[0] == kind and nxt[1] == n + 1:
                glued = True
                n += 1
                continue
            k = j
            while k < len(lines) and not lines[k].strip():
                k += 1
            nxt = _item(lines[k]) if k < len(lines) and k not in blocks else None
            if k == j or nxt is None or nxt[0] != kind or nxt[1] != n + 1:
                break
            j, n = k, n + 1
        if len(items) < 2 or not glued:
            out.append(lines[i])
            i += 1
            continue
        attrs = (' type="a"' if kind == "a" else "") + (f' start="{n0}"' if n0 != 1 else "")
        if out and out[-1].strip():
            out.append("")
        out.append(f"<ol{attrs}>")
        for body in items:
            out += ["<li>", "", *body, "", "</li>"]
        out += ["</ol>", ""]
        i = j
    return out


def relink(line: str, page: Page, ids: dict[str, str]) -> str:
    """`line` with each same-document link `](#id)` pointed at the page that carries `id` (`Plan.ids`), relative to
    `page`: the transcription is one document, and its links are its own until it is split into pages. A link whose id
    is on `page`, or on no page, is left as written (the link check reports the second)."""
    def to(m: re.Match) -> str:
        owner = ids.get(m[1])
        if owner is None or owner == page.slug:
            return m[0]
        up = "" if page.kind == "index" else "../"
        return f"]({up}{'' if owner == 'index' else owner + '/'}#{m[1]})"
    return _SAME_DOC_LINK.sub(to, line) if "](#" in line else line


def toc_entries(body: list[str]) -> int:
    """The headings Starlight's default table of contents lists (levels 2 and 3), outside fenced code."""
    n, fenced = 0, False
    for line in body:
        if line.lstrip().startswith("```"):
            fenced = not fenced
        elif not fenced and re.match(r"^#{2,3}\s", line):
            n += 1
    return n


def page_text(p: Plan, page: Page, order: int) -> str:
    """The Markdown of one page of the appendix."""
    at: dict[int, list[str]] = {}
    for (_token, aid), (slug, line) in sorted(p.anchors.items(), key=lambda kv: kv[1][1]):
        if slug == page.slug:
            at.setdefault(line, []).append(aid)
    doc = EDITIONS[p.edition]
    description = (f"The transcription of {doc}, published as an appendix of the WiseOwl COBOL manual."
                   if page.kind == "index" else f"{page.title}: the transcription of {doc}.")
    note = (f"<!-- GENERATED by scripts/docs/ref_standard.py from {_source_name(p.edition)}: never edit this page; "
            "repair the transcription. -->\n\n")
    body: list[str] = []
    for s, e in page.ranges:
        body += [relink(published(line), page, p.ids) for line in listed(render_lines(p.lines, s, e, at))]
    toc = [("tableOfContents", "{ minHeadingLevel: 2, maxHeadingLevel: 2 }")] if toc_entries(body) > TOC_LIMIT else []
    head = ref_pages.frontmatter(page.title, description, order, toc, label=SIDEBAR_LABELS.get(page.kind))
    if page.kind == "index":
        body += ["", "## Contents", ""]
        body += [f"- [{q.title}]({q.slug}/)" for q in p.pages if q.kind != "index" and q.parent is None]
    elif page.children:
        body += ["", "## Subclauses on their own pages", ""]
        body += [f"- [{p.page(c).title}](../{c}/)" for c in page.children]
    return head + note + "\n".join(body).rstrip("\n") + "\n"


def _source_name(edition: int) -> str:
    return {1985: "specs/ANSI_COBOL_1985.md"}.get(edition, f"specs/ISO_COBOL_{edition}.md")


def rendered(edition: int, root: Path = REPO) -> dict[str, str]:
    """THE PAGES of `edition`'s appendix, what `write` writes, in memory: each page's Markdown by its path under
    docs/manual/ (`standard/1985/errata.md`)."""
    p = plan(edition, root)
    return {f"{OUT_URL}/{edition}/{page.slug}.md": page_text(p, page, order) for order, page in enumerate(p.pages)}


def write(edition: int, root: Path = REPO) -> int:
    target_dir = root / OUT / str(edition)
    pages = rendered(edition, root)
    wrote = 0
    for rel, text in pages.items():
        wrote += ref_pages.write_if_changed(target_dir / Path(rel).name, text)
    keep = {Path(rel).name for rel in pages}
    for old in target_dir.glob("*.md"):
        if old.name not in keep:
            old.unlink()
    print(f"standard {edition}: {len(pages)} pages ({wrote} written), {len(plan(edition, root).anchors)} anchors")
    return 0


def self_test() -> list[str]:
    failures: list[str] = []

    def arm(name: str, got: object, want: object) -> None:
        if got != want:
            failures.append(f"{name}: got {got!r}, wanted {want!r}")

    arm("a rule's anchor", anchor("VI.6.19.4", "GR3"), "vi-6-19-4-gr3")
    arm("a page's anchor", anchor("p.VI-20"), "p-vi-20")
    arm("a sub-list rule's anchor", anchor("14.9.6.3", "GRL2.1"), "14-9-6-3-grl2-1")
    arm("a sub-item names its rule", base_designator("GR6d.2"), "GR6")
    arm("a sub-list sub-item names its rule", base_designator("GRL2.4d.1"), "GRL2.4")
    arm("a format names its clause", base_designator("Format 2"), None)
    arm("a table row is a unit", base_designator("Table 1 row 2"), "Table 1 row 2")
    arm("a link climbs to the root", relative("reference/1985/a/b/", "standard/1985/x/#y"), "../../../../standard/1985/x/#y")
    lines = ["# Title", "", "(1) First rule.", "", "| a | b |", "|---|---|", "| 1 | 2 |", "", "## Page 7", "",
             "<pre>", "MOVE x", "</pre>", "- item"]
    out = render_lines(lines, 0, len(lines), {0: ["t"], 2: ["r1"], 6: ["row"], 8: ["p-7"], 11: ["fmt"], 13: ["li"]})
    arm("a heading's anchor follows its hashes", out[0], '# <a id="t"></a>Title')
    arm("a paragraph's anchor opens it", out[2], '<a id="r1"></a>(1) First rule.')
    arm("a table row's anchor goes before the table", out[4:7], ["", '<a id="row"></a>', ""])
    arm("a page heading becomes a marker", any(l == '<p class="spec-page" id="page-7"><a id="p-7"></a>Page 7</p>' for l in out), True)
    arm("a <pre> line's anchor goes before the <pre>", '<a id="fmt"></a>' in out and out.index('<a id="fmt"></a>') < out.index("<pre>"), True)
    arm("a list item's anchor follows its marker", out[-1], '- <a id="li"></a>item')
    arm("a general format opens with a bare <pre>", published('<pre style="line-height:1">'), "<pre>")
    arm("a line that is no general format is kept", published("MOVE x"), "MOVE x")
    glued = ["Each definition specifies:", "", '<a id="g1"></a>1\\) the name', "2\\) the type", "", "After."]
    arm("items one per line are a list, their anchors kept",
        listed(glued), ["Each definition specifies:", "", "<ol>", "<li>", "", '<a id="g1"></a>the name', "", "</li>",
                        "<li>", "", "the type", "", "</li>", "</ol>", "", "", "After."])
    arm("a lettered list keeps its letters", listed(["a. one", "b. two"])[0], '<ol type="a">')
    arm("an item after blank lines continues a list that has a glued pair",
        listed(["1\\) one", "", "", "2\\) two", "3\\) three"]).count("<li>"), 3)
    arm("a list that starts after 1 keeps its number", listed(["(3) c", "(4) d"])[0], '<ol start="3">')
    arm("rules a blank line separates stay paragraphs", listed(["(1) one", "", "(2) two"]), ["(1) one", "", "(2) two"])
    arm("an item out of sequence ends the list", listed(["a. one", "c. two"]), ["a. one", "c. two"])
    arm("a line of a general format is no item",
        listed(["<pre>", "a. x", "b. y", "</pre>"]), ["<pre>", "a. x", "b. y", "</pre>"])
    arm("a name's initials are no item", listed(["D. R. Warren", "E. F. Codd"]), ["D. R. Warren", "E. F. Codd"])
    arm("an item's text runs on to the next item",
        listed(["a. one", "more", "b. two"])[:8], ['<ol type="a">', "<li>", "", "one", "more", "", "</li>", "<li>"])
    p = plan(1985)
    arm("the 1985 index opens with the Preface", p.lines[p.page("index").ranges[0][0]], "# Preface")
    for cited, want in (("§1985:VI.6.19.4 GR3", "vi-6-19-4-gr3"), ("§1985:VI.6.19", "vi-6-19"),
                        ("§1989:A.2.5.3 AR1", "a-2-5-3-ar1"), ("§1985:VI.6.19.4 GR4b.1", "vi-6-19-4-gr4")):
        got = url(cited)
        arm(f"{cited} has its anchor", got is not None and got.endswith("#" + want), True)
    arm("an amendment's rule is on the amendment page", (url("§1989:A.2.5.3 AR1") or "").startswith("standard/1985/amendment-1/"), True)
    covered = sorted(i for page in p.pages for s, e in page.ranges for i in range(s, e))
    arm("the 1985 pages partition the transcription", covered == list(range(len(p.lines))), True)
    arm("the Errata is a page of its own, after the amendments", [q.slug for q in p.pages][-3:],
        ["amendment-1", "amendment-2", "errata"])
    arm("an Errata entry's anchor is on the Errata page", p.ids.get("errata-c1"), "errata")
    pages = rendered(1985)
    arm("Amendment 2's page does not carry the Errata", "# Errata" in pages["standard/1985/amendment-2.md"], False)
    arm("a page with more headings than TOC_LIMIT lists its level-2 headings only",
        "maxHeadingLevel: 2" in pages["standard/1985/errata.md"].split("---")[1], True)
    page, index = Page("clause-7", "", [], "unit"), Page("index", "", [], "index")
    ids = {"section-6-2-3-1": "clause-6", "addendum": "annex-g", "front": "index", "here": "clause-7"}
    arm("a same-document link goes to the page that carries its target",
        relink("see [6.2.3.1](#section-6-2-3-1).", page, ids), "see [6.2.3.1](../clause-6/#section-6-2-3-1).")
    arm("a link from the index page climbs no level", relink("[A](#addendum)", index, ids), "[A](annex-g/#addendum)")
    arm("a link to the index page names no page", relink("[F](#front)", page, ids), "[F](../#front)")
    arm("a link to the page itself is kept", relink("[H](#here)", page, ids), "[H](#here)")
    arm("a link to no id is kept, for the link check to report", relink("[N](#nothing)", page, ids), "[N](#nothing)")
    p2023 = rendered(2023)
    arm("an edition's opening pages are labelled without its name",
        ['label: "Preface and contents"' in p2023["standard/2023/index.md"],
         'label: "Front matter"' in p2023["standard/2023/front-matter.md"]], [True, True])
    arm("2023 clause 15's list of what a function definition specifies is a list",
        "<ol>\n<li>\n\nthe name and description of the function" in p2023["standard/2023/clause-15.md"], True)
    clause7 = p2023["standard/2023/clause-7.md"]
    arm("the 2023 transcription's cross-reference from clause 7 reaches clause 6's page",
        "](../clause-6/#section-6-2-3-1)" in clause7 and "](#section-6-2-3-1)" not in clause7, True)
    return failures


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    group = parser.add_mutually_exclusive_group(required=True)
    group.add_argument("--write", action="store_true")
    group.add_argument("--url")
    group.add_argument("--self-test", action="store_true")
    parser.add_argument("--edition", type=int, choices=sorted(EDITIONS))
    parser.add_argument("--root", type=Path, default=REPO)
    args = parser.parse_args()
    if args.self_test:
        failures = self_test()
        for f in failures:
            print(f"FAIL  {f}")
        print(f"=== REF STANDARD: SELF-TEST {'FAIL' if failures else 'PASS'} ===")
        return 1 if failures else 0
    if args.url:
        u = url(args.url, args.root)
        print(u or f"no anchor for {args.url}")
        return 0 if u else 1
    for edition in [args.edition] if args.edition else sorted(EDITIONS):
        write(edition, args.root)
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
