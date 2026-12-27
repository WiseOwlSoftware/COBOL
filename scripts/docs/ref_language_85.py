#!/usr/bin/env python3
"""ref_language_85.py — THE 1985 LANGUAGE REFERENCE: one page per language element of ANSI X3.23-1985 and its 1989
amendment, every rule of the 1985 catalog on exactly one page.

    python scripts/docs/ref_language_85.py --write      # docs/manual/reference/1985/
    python scripts/docs/ref_language_85.py --check      # pages fresh, every rule on its page (exit 1 otherwise)
    python scripts/docs/ref_language_85.py --list       # the pages, by group, with their rule counts
    python scripts/docs/ref_language_85.py --self-test

THE ELEMENTS (the grouping decision; DESIGN-USER-DOCUMENTATION section 4.2). The source of the element list is the rule
catalog, docs/rearchitecture/spec-rule-catalog-1985.json, read against the transcription's clause structure
(`citation.regions`). A rule's page is decided by its locator, the LONGEST of these prefixes winning (a tie goes to the
topic):

  * An ELEMENT is a clause of the transcription whose heading names a language element: `THE <name> STATEMENT`,
    `CLAUSE`, `PARAGRAPH`, `ENTRY`, `FUNCTION` or `HEADER` (a module suffix such as `IN THE INTER-PROGRAM COMMUNICATION
    MODULE` dropped), `LEVEL-NUMBER`, or a clause with a General Format of its own that is not a structure
    (Subscripting, Reference Modification, Nonnumeric Literals). The same element described by several modules (the OPEN
    statement of Sequential, Relative, Indexed I-O and Report Writer) is ONE page, each module's description a part of
    it. `ALIASES` joins the few headings that name one element two ways.
  * A TOPIC is a language concept with no general format of its own (conditional expressions, the glossary, the file
    concepts, the reference format, the sections of the Data Division). `TOPICS` lists each with the locator prefixes
    it claims. A rule that falls in no element and no topic is an error of this table, reported, never dropped.

Pages are grouped by division, then alphabetically by title (`GROUPS`): the language concepts, program structure, the
four divisions, the compiler-directing statements (COPY, REPLACE and USE), COBOL words (reserved words, figurative
constants), the special registers and the intrinsic functions. The special registers have no clause of their own, so
their pages list the rules that name them.

A PAGE (ref_pages.py's format) has eight sections. PURPOSE, SYNTAX, RULES and EXAMPLES are hand-written regions, seeded
on the first run: Purpose and Examples with a TODO marker, Syntax with the transcription's general format marked
unchecked, Rules with the list of every catalog rule of the page (id, linked citation, text) for the writer to rewrite as
prose. WISEOWL COBOL SPECIFICS (the conformance determinations, Annex rows and documented non-support that touch the
page), EDITIONS (the 1985 inventory's change records into 2023), DIAGNOSTICS (the codes whose descriptors cite a rule
of the page) and PROVEN BY (how many conformance-suite tests name a rule of the page in their header) are generated. The check
(`findings`) holds every page to what --write would write and every rule of a page to a mention, by id or citation, in
that page's Rules region.
"""
from __future__ import annotations

import argparse
import dataclasses
import functools
import json
import re
import sys
from collections import defaultdict
from pathlib import Path

sys.path.append(str(Path(__file__).resolve().parents[1]))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402

sys.path.insert(0, str(Path(__file__).resolve().parent))
import ref_pages  # noqa: E402
from ref_pages import Generated, Hand, todo  # noqa: E402
import ref_standard  # noqa: E402  (also puts scripts/spec on the path)
import citation  # noqa: E402
import cite  # noqa: E402
import spec_headings  # noqa: E402

REPO = Path(__file__).resolve().parents[2]
CATALOG = "docs/rearchitecture/spec-rule-catalog-1985.json"
CATALOG_2023 = "docs/rearchitecture/spec-rule-catalog.json"
INVENTORY = "tests/version-matrix/inventory-1985"
CONFORMANCE = "docs/conformance"
SUITE_TREES = ("conformance-suite/cases", "conformance-suite/wiseowl/cases")
OUT = "docs/manual/reference/1985"
URL_ROOT = "reference/1985"

#: The groups, in sidebar order: (slug, title, description).
GROUPS = (
    ("concepts", "Language concepts", "The concepts the rest of the language is defined in: character-strings, data "
                                      "description, references, literals, files, tables, modules and levels."),
    ("program-structure", "Program structure", "A source program, nested programs, inter-program communication, the END "
                                               "PROGRAM header and the reference format."),
    ("identification-division", "Identification Division", "The Identification Division and its paragraphs."),
    ("environment-division", "Environment Division", "The Environment Division: its sections, paragraphs, entries and clauses."),
    ("data-division", "Data Division", "The Data Division: its sections, entries and clauses."),
    ("procedure-division", "Procedure Division", "The Procedure Division: expressions, common phrases and every statement."),
    ("compiler-directing", "Compiler-directing statements", "COPY, REPLACE and the USE statements."),
    ("words", "COBOL words", "COBOL words, reserved words and figurative constants."),
    ("special-registers", "Special registers", "The special registers of COBOL-85."),
    ("intrinsic-functions", "Intrinsic functions", "The intrinsic functions of Amendment 1 (ANSI X3.23a-1989)."),
)
GROUP_TITLES = {g: t for g, t, _d in GROUPS}

#: THE TOPICS: (group, slug, title, locator prefixes). A prefix is a 1985 locator, or `1989:` and an Amendment 1 locator.
TOPICS: tuple[tuple[str, str, str, tuple[str, ...]], ...] = (
    ("concepts", "glossary", "Definitions (glossary)", ("III",)),
    ("concepts", "notation", "Notation, syntax rules and general rules", ("IV.1", "IV.2", "IV.3")),
    ("concepts", "character-set", "Character set", ("IV.4.1",)),
    ("concepts", "language-structure", "Language structure and separators", ("IV.4.2", "IV.4.2.1")),
    ("concepts", "character-strings", "Character-strings", ("IV.4.2.2", "IV.4.2.2.3", "IV.4.2.2.4")),
    ("concepts", "literals", "Literals", ("IV.4.2.2.2", "IV.4.2.2.2.2")),
    ("concepts", "data-description-concepts", "Data description concepts",
     ("IV.4.3", "IV.4.3.1", "IV.4.3.2", "IV.4.3.3", "IV.4.3.4", "IV.4.3.5", "IV.4.3.6", "IV.4.3.7")),
    ("concepts", "uniqueness-of-reference", "Uniqueness of reference and qualification", ("IV.4.3.8", "IV.4.3.8.1", "IV.4.3.8.6")),
    ("concepts", "explicit-and-implicit-specifications", "Explicit and implicit specifications", ("IV.4.4",)),
    ("concepts", "external-switches", "External switches", ("IV.4.5",)),
    ("concepts", "modules-and-levels", "Modules and levels",
     ("II.1", "VI.1", "VII.1.1", "VII.1.2", "VIII.1.1", "VIII.1.2", "IX.1.1", "IX.1.2", "X.1.1", "X.1.2", "XI.1.1", "XII.1",
      "XIII.1.1", "XIV.1", "XV.1.1", "XV.1.2", "XVI.1.1", "XVI.1.2")),
    ("concepts", "files", "Files: organization, access and I-O status",
     ("II.2", "VII.1.3", "VIII.1.3", "IX.1.3", "XI.1.2", "VII.4.1", "VIII.4.1", "IX.4.1")),
    ("concepts", "tables", "Tables", ("II.4",)),
    ("concepts", "report-writer-concepts", "Report Writer concepts", ("II.3", "XIII.1.2", "XIII.4.1")),
    ("concepts", "communication-concepts", "Communication concepts", ("II.7",)),
    ("concepts", "debugging", "Debugging", ("VI.7", "XV.1.3", "XV.3.1")),
    ("concepts", "segmentation", "Segmentation",
     ("II.6.6", "XVI.1.3", "XVI.1.4", "XVI.1.5", "XVI.1.6", "XVI.3", "XVI.3.1", "XVI.3.2", "XVI.3.3")),
    ("concepts", "changes-from-cobol-74", "Changes from the previous standard", ("B",)),
    ("program-structure", "source-program", "Source program structure", ("IV.5", "IV.6", "VI.2", "VI.2.1", "VI.2.2", "VI.2.3")),
    ("program-structure", "nested-programs", "Nested source programs", ("X.2", "X.2.1", "X.2.2", "X.2.3", "X.2.4")),
    ("program-structure", "inter-program-communication", "Inter-program communication", ("II.5", "II.6", "X.1.3")),
    ("program-structure", "reference-format", "Reference format", ("IV.7", "IV.7.1", "IV.7.2", "IV.7.3", "IV.7.4", "IV.7.5")),
    ("identification-division", "identification-division-structure", "Identification Division structure",
     ("IV.6.1", "VI.3", "VI.3.1", "VI.3.2")),
    ("environment-division", "environment-division-structure", "Environment Division structure",
     ("IV.6.2", "VI.4", "VI.4.1", "VI.4.2", "XVI.2.1", "VII.2.1", "VIII.2.1", "IX.2.1", "XI.2.1", "XIII.2.1")),
    ("data-division", "data-division-structure", "Data Division structure", ("IV.6.3", "VI.5", "VI.5.1")),
    ("data-division", "working-storage-section", "WORKING-STORAGE SECTION", ("VI.5.2",)),
    ("data-division", "file-section", "FILE SECTION", ("VII.3.1", "VIII.3.1", "IX.3.1", "XI.3.1", "XIII.3.1")),
    ("data-division", "linkage-section", "LINKAGE SECTION", ("X.4.1",)),
    ("data-division", "report-section", "REPORT SECTION", ("XIII.3.4",)),
    ("data-division", "communication-section", "COMMUNICATION SECTION", ("XIV.2.1",)),
    ("data-division", "report-group-presentation-rules", "Report group presentation rules", ("XIII.3.10",)),
    ("procedure-division", "statements-and-sentences", "Statements and sentences", ("IV.6.4", "VI.6", "VI.6.1")),
    ("procedure-division", "arithmetic-expressions", "Arithmetic expressions", ("VI.6.2",)),
    ("procedure-division", "conditional-expressions", "Conditional expressions", ("VI.6.3",)),
    ("procedure-division", "common-phrases", "Common phrases and rules for statements", ("VI.6.4",)),
    ("words", "cobol-words", "COBOL words",
     ("IV.4.2.2.1", "IV.4.2.2.1.1", "IV.4.2.2.1.2", "IV.4.2.2.1.4")),
    ("words", "reserved-words", "Reserved words", ("IV.4.2.2.1.3", "IV.8")),
    ("words", "figurative-constants", "Figurative constants", ("IV.4.2.2.1.3.3.2", "IV.4.2.2.2.3")),
    ("special-registers", "special-registers", "Special registers (overview)", ("IV.4.2.2.1.3.3.1",)),
    ("intrinsic-functions", "intrinsic-function-concepts", "Intrinsic function concepts",
     ("II.8", "1989:A.1", "1989:A.2", "1989:A.2.1", "1989:A.2.2", "1989:A.2.3", "1989:A.2.4")),
)

#: The special registers of COBOL-85, each a page that lists the rules naming it.
SPECIAL_REGISTERS = ("DEBUG-ITEM", "LINAGE-COUNTER", "LINE-COUNTER", "PAGE-COUNTER")

#: Two headings that name one element: the normalized name a heading's element is filed under.
ALIASES = {
    "USE AFTER STANDARD EXCEPTION PROCEDURE STATEMENT": "USE STATEMENT",
    "SAME RECORD/SORT/SORT-MERGE AREA CLAUSE": "SAME CLAUSE",
}

ELEMENT_TITLE = re.compile(r"^(?:THE\s+)?(?P<name>.+?)\s+(?P<cat>STATEMENT|CLAUSE|PARAGRAPH|ENTRY|FUNCTION|HEADER)"
                           r"(?:\s+(?:IN THE .+ MODULE|AND NESTED SOURCE PROGRAMS))?$")
#: A clause with a general format that is a STRUCTURE, not an element: its rules belong to a topic.
_STRUCTURE = re.compile(r"(?:STRUCTURE|FORMATS)$", re.IGNORECASE)
_MARKUP = re.compile(r"<[^>]+>|[║*]")
#: A whole catalog id (`1985-GR-VI.6.19.4-3`, `1989-AR-A.2.5.3-1`).
RULE_ID = re.compile(r"\b(?:1985|1989)-(?:FMT|SR|GR|AR|RV)-[A-Z0-9.]+(?:-[A-Za-z0-9.]+)*\b")
KIND_ORDER = {"FMT": 0, "SR": 1, "GR": 2, "AR": 3, "RV": 4}
KIND_NAMES = {"FMT": "General format", "SR": "Syntax rules", "GR": "General rules", "AR": "Arguments", "RV": "Returned values"}
#: A line of running text the 1985 transcription boxes whole (`║<u>Format 3</u>:║`, `║NOTE: ...║`): text of the
#: standard's high level. Inside a general format the double bars draw the box; in running text they read as stray characters, so
#: the reference says it in words (`syntax_text`).
_BOXED_LINE = re.compile(r"^║(?P<text>[^║]+)║$")
#: A format's label (`<u>Format 3</u>:`, `<u>Format 1:</u>`).
_FORMAT_LABEL = re.compile(r"^(?:<u>)?(?P<label>Format [0-9]+)(?::</u>|</u>:?|:)?$")
UNCHECKED = (":::caution[Transcription, not yet checked against the printed page]\nThis general format is the "
             "transcription's. A writer has not yet checked it against the printed page of the standard.\n:::")


def _token(rule_id: str) -> int:
    """The edition a catalog id belongs to: `1989-AR-...`, `1985-GR-...`; a 2023 id carries no year (`GR-14.9.25.4-6`)."""
    return int(rule_id[:4]) if rule_id[:4].isdigit() else 2023


def clean(title: str) -> str:
    """A heading's words: no markup, no number."""
    t = re.sub(r"\s+", " ", _MARKUP.sub("", title)).strip()
    return re.sub(r"^[0-9]+(?:\.[0-9]+)*\.?\s*", "", t).strip().rstrip(".")


@dataclasses.dataclass(frozen=True)
class Source:
    """One clause a page is made of: its edition token, locator, heading and module."""
    token: int
    locator: str
    title: str
    module: str


@dataclasses.dataclass
class Page:
    group: str
    slug: str
    title: str
    kind: str                          # "element", "topic", "register"
    sources: list[Source] = dataclasses.field(default_factory=list)
    rules: list[dict] = dataclasses.field(default_factory=list)
    description: str = ""
    order: int = 0
    root: str = URL_ROOT               # the reference it is a page of: `reference/1985`, or ref_language.py's

    @property
    def key(self) -> str:
        return f"{self.group}/{self.slug}"

    @property
    def path(self) -> str:
        return f"docs/manual/{self.root}/{self.group}/{self.slug}.md"

    @property
    def url(self) -> str:
        return f"{self.root}/{self.group}/{self.slug}/"


# ── the model ─────────────────────────────────────────────────────────────────────────────────────────────────────────

@dataclasses.dataclass
class Model:
    pages: dict[str, Page]
    by_rule: dict[str, str]                       # rule id -> page key
    claims: dict[tuple[int, str], str]            # (token, locator prefix) -> page key
    catalog: list[dict]


@functools.lru_cache(maxsize=None)
def _regions(token: int, root: Path) -> dict[str, tuple[str, int, int]]:
    lines, regs = citation.regions(token, root)
    out: dict[str, tuple[str, int, int]] = {}
    for loc, title, s, e in regs:
        if not loc.startswith("p."):
            out.setdefault(loc, (title or (lines[s] if s < len(lines) else ""), s, e))
    return out


def _children(token: int, root: Path) -> dict[str, list[str]]:
    kids: dict[str, list[str]] = defaultdict(list)
    for loc, (title, _s, _e) in _regions(token, root).items():
        if "." in loc:
            kids[loc.rsplit(".", 1)[0]].append(clean(title))
    return kids


def element_name(title: str, has_format: bool) -> tuple[str, str] | None:
    """(normalized name, display title) of the element a clause heading names, or None when it names none."""
    t = clean(title)
    if t.upper() == "LEVEL-NUMBER":
        return "LEVEL-NUMBER", "Level-number"
    if t == t.upper() and (m := ELEMENT_TITLE.match(t)):
        name, cat = m["name"], m["cat"]
        key = ALIASES.get(f"{name} {cat}", f"{name} {cat}")
        name, cat = key.rsplit(" ", 1)
        if cat == "ENTRY":
            return key, f"{name.capitalize()} entry"
        return key, f"{name} {cat.lower()}"
    if has_format and not _STRUCTURE.search(t) and t != t.upper():
        return t.upper(), t[:1].upper() + t[1:].lower()
    return None


def slug_of(text: str) -> str:
    return re.sub(r"[^a-z0-9]+", "-", text.lower()).strip("-")


def _group_of(token: int, locator: str, name: str, root: Path) -> str:
    if token == 1989:
        return "intrinsic-functions"
    if name.startswith(("USE ", "COPY ", "REPLACE ")):
        return "compiler-directing"
    chapter = locator.split(".")[0] + "." + locator.split(".")[1] if "." in locator else locator
    head = clean(_regions(token, root).get(chapter, ("", 0, 0))[0]).upper()
    for word, group in (("IDENTIFICATION DIVISION", "identification-division"), ("ENVIRONMENT DIVISION", "environment-division"),
                        ("DATA DIVISION", "data-division"), ("PROCEDURE DIVISION", "procedure-division")):
        if word in head:
            return group
    if locator.startswith("IV.4"):
        return "concepts"
    return "program-structure"


def _module(rules: list[dict], locator: str) -> str:
    named = next((r["module"] for r in rules if r.get("module")), None)
    return f"{named} module" if named else f"Section {locator.split('.')[0]}"


@functools.lru_cache(maxsize=None)
def model(root: Path = REPO) -> Model:
    catalog = json.loads((root / CATALOG).read_text(encoding="utf-8"))["rules"]
    pages: dict[str, Page] = {}
    claims: dict[tuple[int, str], str] = {}
    for group, slug, title, prefixes in TOPICS:
        page = Page(group, slug, title, "topic")
        pages[page.key] = page
        for prefix in prefixes:
            token, loc = (1989, prefix[5:]) if prefix.startswith("1989:") else (1985, prefix)
            if (token, loc) in claims:
                raise SystemExit(f"FATAL: TOPICS claims {prefix} twice")
            claims[(token, loc)] = page.key
    for register in SPECIAL_REGISTERS:
        page = Page("special-registers", slug_of(register), register, "register")
        pages[page.key] = page
    # elements: every clause whose heading names one (or which has a general format of its own)
    element_claims: dict[tuple[int, str], str] = {}
    by_name: dict[str, str] = {}
    for token in (1985, 1989):
        kids = _children(token, root)
        for loc, (title, _s, _e) in _regions(token, root).items():
            has_format = any(spec_headings.GENERAL_FORMAT_TITLE.fullmatch(k) for k in kids.get(loc, []))
            named = element_name(title, has_format)
            if named is None or (token, loc) in claims:
                continue
            key_name, display = named
            if key_name not in by_name:
                group = _group_of(token, loc, key_name, root)
                slug = slug_of(display.removesuffix(" function")) if group == "intrinsic-functions" else slug_of(display)
                page = Page(group, slug, display, "element")
                if page.key in pages:
                    raise SystemExit(f"FATAL: two pages would be {page.key}")
                pages[page.key] = page
                by_name[key_name] = page.key
            element_claims[(token, loc)] = by_name[key_name]
    every = {**element_claims, **claims}       # a topic claim wins a tie (it was written down on purpose)
    by_rule: dict[str, str] = {}
    unassigned: list[str] = []
    for r in catalog:
        token = _token(r["id"])
        key = assign(every, token, r["locator"])
        if key is None:
            unassigned.append(r["id"])
            continue
        by_rule[r["id"]] = key
        pages[key].rules.append(r)
    if unassigned:
        raise SystemExit(f"FATAL: {len(unassigned)} catalog rule(s) fall in no element and no topic (add the clause to "
                         f"TOPICS): {', '.join(unassigned[:20])}")
    for (token, loc), key in sorted(every.items(), key=lambda kv: (kv[0][0], _order(kv[0][1]))):
        page = pages[key]
        title = clean(_regions(token, root).get(loc, ("", 0, 0))[0])
        if any(r["locator"] == loc or r["locator"].startswith(loc + ".") for r in page.rules if _token(r["id"]) == token):
            page.sources.append(Source(token, loc, title, _module([r for r in page.rules if r["locator"].startswith(loc)], loc)))
    empty = sorted(k for k, p in pages.items() if not p.rules and p.kind != "register")
    for k in empty:
        del pages[k]
    for group, _t, _d in GROUPS:
        members = sorted((p for p in pages.values() if p.group == group), key=lambda p: p.title.lower())
        for n, p in enumerate(members, start=1):
            p.order = n
    for p in pages.values():
        p.rules.sort(key=lambda r: (_token(r["id"]), _order(r["locator"]), KIND_ORDER[r["kind"]], r["sublist"], r["ordinal"]))
        p.description = _description(p, root)
    return Model(pages, by_rule, every, catalog)


_ROMAN = {"I": 1, "V": 5, "X": 10}


def _order(locator: str) -> tuple:
    out = []
    for part in locator.split("."):
        if part.isdigit():
            out.append((1, int(part), ""))
        elif re.fullmatch(r"[IVX]+", part):
            total, prev = 0, 0
            for ch in reversed(part):
                v = _ROMAN[ch]
                total, prev = (total - v, prev) if v < prev else (total + v, v)
            out.append((0, total, ""))
        else:
            out.append((2, 0, part))
    return tuple(out)


def assign(claims: dict[tuple[int, str], str], token: int, locator: str) -> str | None:
    """The page key of the longest claimed prefix of `locator` (module docstring)."""
    parts = locator.split(".")
    for n in range(len(parts), 0, -1):
        hit = claims.get((token, ".".join(parts[:n])))
        if hit:
            return hit
    return None


#: A cross-reference the standard puts in its prose: `(see page IV-17, ...)`, `(See page XIII-66, The GENERATE Statement.)`.
_SEE_PAGE = re.compile(r"\s*\((?:see|See) page [^()]*\)")
#: A link written `[text](target)` in a hand region; a parenthesized citation link, `([§1985:VI.6.19.4 GR3](...))`.
_MD_LINK = re.compile(r"\[([^\]]*)\]\([^)]*\)")
_CITED = re.compile(r"\s*\((?:\[§[^\]]*\]\([^)]*\)(?:,\s*)?)+[^()]*\)")
#: The end of a sentence: a period, then white space and a capital, a parenthesis or a quotation mark.
_SENTENCE_END = re.compile(r"(?<=[A-Za-z0-9)\"'])\.(?=\s+[A-Z(\"']|\s*$)")


def first_sentence(text: str) -> str:
    """The first whole sentence of `text`, its period kept; '' when `text` holds no complete sentence. A sentence is
    never cut in the middle: a description that stopped short would say less than its words promise."""
    m = _SENTENCE_END.search(text)
    return text[:m.end()].strip() if m else ""


def _function_text(lines: list[str], start: int, end: int) -> str:
    """The prose of a Function or Description clause: its paragraphs without headings, without the errata notes the
    transcription quotes in blockquotes (`> ⚠ CORRECTED ...`), without markup and without the standard's `(see page
    ...)` cross-references."""
    body = [l.strip() for l in lines[start + 1:end] if l.strip() and not l.lstrip().startswith(("#", ">"))]
    text = re.sub(r"\s+", " ", _MARKUP.sub("", " ".join(body))).strip()
    return re.sub(r"\s+", " ", _SEE_PAGE.sub("", text)).strip()


def _names_element(sentence: str, title: str) -> bool:
    """Whether `sentence` names the element `title` (its first word, a plural or -ing form allowed): a sentence that
    does not ("Ideally, all program segments ..." of the SEGMENT-LIMIT clause) is not the element's purpose."""
    stem = re.sub(r"(?:ing|s)$", "", title.split()[0].lower())
    return stem in sentence.lower()


def _spec_purpose(page: Page, root: Path) -> str:
    """The first sentence of the standard's Function (or Description) clause for the element, when it is one sentence
    that describes the whole element: the same in every module that describes it (the file description entry's
    Sequential I-O sentence names "a sequential file", the Inter-Program Communication module's speaks of that module
    alone), not a numbered list, and naming the element. '' otherwise."""
    sentences: list[str] = []
    for src in page.sources:
        lines = citation.regions(src.token, root)[0]
        for loc, (title, s, e) in _regions(src.token, root).items():
            if loc.startswith(src.locator + ".") and loc.count(".") == src.locator.count(".") + 1 \
                    and clean(title).lower() in ("function", "description"):
                sentences.append(first_sentence(_function_text(lines, s, e)))
    if not sentences or len(set(sentences)) != 1:
        return ""
    first = sentences[0]
    if not first or re.match(r"\(\d+\)", first) or not _names_element(first, page.title):
        return ""
    return first


def _hand_purpose(page: Page, root: Path) -> str:
    """The first sentence of the page's hand-written Purpose, as plain text (links reduced to their words, citations,
    code marks and emphasis dropped); '' when the page or its Purpose is not yet written."""
    path = root / page.path
    if not path.is_file():
        return ""
    text = ref_pages.hand_text(path.read_text(encoding="utf-8"), "purpose")
    text = " ".join(l.strip() for l in text.splitlines() if l.strip() and "TODO(writer)" not in l
                    and not l.lstrip().startswith(("<", "*This section")))
    text = _MD_LINK.sub(r"\1", _CITED.sub("", text)).replace("`", "").replace("**", "")
    return first_sentence(re.sub(r"\s+", " ", text).strip())


def _description(page: Page, root: Path) -> str:
    """The page's one-sentence description (its frontmatter and its group index line): the standard's own statement of
    the element's function when that statement describes the whole element (`_spec_purpose`), else the first sentence
    of the writer's Purpose, else a fixed sentence naming the page."""
    if page.kind == "register":
        return f"The {page.title} special register of COBOL-85: what it holds and the rules that name it."
    if page.kind == "element":
        found = _spec_purpose(page, root)
        if found:
            return found
    return _hand_purpose(page, root) or (f"{page.title} in ANSI X3.23-1985: the rules, what WiseOwl COBOL does, and how "
                                         "the later editions change them.")


# ── the data the generated sections read ─────────────────────────────────────────────────────────────────────────────

@functools.lru_cache(maxsize=None)
def inventory(root: Path = REPO) -> dict[str, dict]:
    return {p.stem: json.loads(p.read_text(encoding="utf-8")) for p in (root / INVENTORY).glob("*.json")}


@functools.lru_cache(maxsize=None)
def citations_2023(root: Path = REPO) -> dict[str, str]:
    """A 2023 catalog id (without its year: `SR-14.9.6.3-1`) -> its citation."""
    out: dict[str, str] = {}
    for r in json.loads((root / CATALOG_2023).read_text(encoding="utf-8"))["rules"]:
        loc = r["section"]
        if r["kind"] not in ("FMT", *citation.RULE_KINDS):
            continue
        if r["kind"] == "FMT":
            out[r["id"]] = f"§2023:{loc}"
        elif r.get("shape"):
            out[r["id"]] = f"§2023:{loc} {cite.unit_designator(r['id'].rsplit('-', 1)[1])}"
        else:
            out[r["id"]] = f"§2023:{loc} {citation.rule_designator(r['kind'], r['ordinal'], r['sublist'])}"
    return out


def _rule_key(c: citation.Citation) -> tuple[int, str, str | None]:
    return c.edition, c.locator, ref_standard.base_designator(c.rule)


@functools.lru_cache(maxsize=None)
def successors(root: Path = REPO) -> dict[str, set[tuple[int, str, str | None]]]:
    """Page key -> the 2023 rules its 1985 rules' change records name."""
    m = model(root)
    c23 = citations_2023(root)
    out: dict[str, set] = defaultdict(set)
    for rid, row in inventory(root).items():
        nxt = row.get("next") or {}
        for t in nxt.get("to", []) or []:
            cited = c23.get(t)
            if cited and rid in m.by_rule:
                out[m.by_rule[rid]].add(_rule_key(citation.parse(cited)))
    return out


def _pages_cited(text: str, m: Model, succ: dict[str, set], via_2023: bool) -> dict[str, bool]:
    """The pages a text touches, each with whether it touches it directly: a 1985 or 1989 citation falls in one, a
    catalog rule id names one (direct); when `via_2023`, a 2023 rule citation is a successor of one of its rules
    (indirect)."""
    direct: set[str] = set()
    indirect: set[str] = set()
    for c in citation.scan(text):
        if c.error:
            continue
        if c.edition in (1985, 1989):
            key = assign(m.claims, c.edition, c.locator)
            if key:
                direct.add(key)
        elif via_2023 and c.edition == 2023 and c.rule:
            k = _rule_key(c)
            indirect |= {page for page, rules in succ.items() if k in rules}
    for rid in RULE_ID.findall(text):
        if rid in m.by_rule:
            direct.add(m.by_rule[rid])
    return {key: key in direct for key in sorted(direct | indirect)}


_CONFORMANCE_KINDS = {"2": "Annex A.3, processor-dependent", "3": "determination", "3.1": "Annex A.2, undefined",
                      "3.2": "nonstandard extension", "4": "optional facility", "5": "Annex A.4, optional module",
                      "7": "Annex A.1, implementor-defined", "8": "signed derivation", "9.1": "a COBOL-85 rule not supported"}
_VIA_2023 = {"2", "3", "3.1", "3.2", "4", "5", "7"}


def kind_of(section: str, text: str) -> str:
    """What an entry of the conformance statement is. Section 4 holds the facilities an implementation may leave out, most of
    them provided, and the determinations made about their rules."""
    if section == "4" and "DETERMINATION" in text:
        return _CONFORMANCE_KINDS["3"]
    return _CONFORMANCE_KINDS.get(section, "COBOL-85 statement")


def _title_of(key: str, text: str) -> str:
    """A conformance entry's title: the bold heading its body opens with, its key dropped, else its first sentence; at
    most 200 characters, never cut inside a citation."""
    body = re.sub(r"^> ?", "", ref_pages.FRONTMATTER.sub("", text), flags=re.MULTILINE)     # an entry may be a blockquote
    cells = re.search(r"^cells: (\[.*\])$", text, re.MULTILINE)
    row = [c for c in json.loads(cells.group(1))[1:] if isinstance(c, str)] if cells else []
    if row:
        # A table row is titled by its second cell, the element it is about: the cell's bold text, else the cell. A derivation's
        # second cell is its arm, so its title is the first bold text of the row, the rule it derives.
        about = " ".join(row) if key.startswith("DRV-") else row[0]
        bold = re.search(r"\*\*(.+?)\*\*", about)
        title = bold.group(1) if bold else row[0]
    else:
        m = re.search(r"\*\*(.+?)\*\*", body, re.DOTALL)
        title = m.group(1) if m else body
    title = re.sub(r"\s+", " ", title.replace("`", "").replace("**", "")).strip()
    title = re.sub(rf"^(?:{re.escape(key)}|DETERMINATION)\s*[-—:]?\s*", "", title).strip().rstrip(" .,")
    return ref_standard.clip(title, 200)


@functools.lru_cache(maxsize=None)
def conformance_entries(root: Path = REPO) -> dict[str, list[tuple[str, str, str, bool]]]:
    """Page key -> [(entry key, kind, title, direct)] of the conformance statement's entries that touch it (`direct`: it
    cites a 1985 rule of the page, else a 2023 rule one of them became)."""
    m = model(root)
    succ = successors(root)
    out: dict[str, list] = defaultdict(list)
    for path in sorted((root / CONFORMANCE).glob("*/*.md")):
        section = path.parent.name
        if path.stem in ("index", "epilogue"):
            continue
        text = path.read_text(encoding="utf-8")
        kind = kind_of(section, text)
        for key, direct in _pages_cited(text, m, succ, section in _VIA_2023).items():
            out[key].append((path.stem, kind, _title_of(path.stem, text), direct))
    return out


@functools.lru_cache(maxsize=None)
def diagnostic_codes(root: Path = REPO) -> dict[str, list[tuple[str, str, str]]]:
    """Page key -> [(code, severity, first sentence)] of the codes whose descriptors cite a rule of the page."""
    import ref_diagnostics
    m = model(root)
    succ = successors(root)
    out: dict[str, list] = defaultdict(list)
    for code, facts in ref_diagnostics.load_facts(root).items():
        cited = " ".join(e.get(k) or "" for e in facts["entries"] for k in ("rule", "rule1985", "title1985"))
        for key in _pages_cited(cited, m, succ, True):
            e = facts["entries"][0]
            out[key].append((code, "/".join(sorted({x["severity"] for x in facts["entries"]})),
                             ref_diagnostics.first_sentence(e["title"], 120)))
    return out


_HEADER_RULES = re.compile(r"\*>\s*rules:\s*\[(?P<list>[^\]]*)\]?", re.DOTALL)


def suite_header_rules(text: str) -> list[str]:
    """The rule ids a conformance-suite test's metadata block names (its `rules:` list, continued on lines indented past
    `*>`)."""
    head = text.split("*>---", 2)
    block = head[1] if len(head) > 2 else text[:4000]
    m = re.search(r"\*>\s*rules:\s*\[(.*?)\]", block, re.DOTALL)
    if not m:
        return []
    return [x.strip() for x in re.sub(r"\n\s*\*>", " ", m.group(1)).split(",") if x.strip()]


@functools.lru_cache(maxsize=None)
def proving_tests(root: Path = REPO) -> dict[str, list[str]]:
    """Page key -> the conformance-suite tests (path without extension) whose header names a rule of the page."""
    m = model(root)
    out: dict[str, set] = defaultdict(set)
    for tree in SUITE_TREES:
        for path in sorted((root / tree).rglob("*.cob")):
            for rid in suite_header_rules(path.read_text(encoding="utf-8", errors="replace")):
                if rid in m.by_rule:
                    out[m.by_rule[rid]].add(path.relative_to(root).with_suffix("").as_posix())
    return {k: sorted(v) for k, v in out.items()}


# ── the page ──────────────────────────────────────────────────────────────────────────────────────────────────────────

def _rule_text(r: dict) -> str:
    return ref_pages.md_escape(r["text"].replace("║", "")).replace("*", "\\*")


def rules_seed(page: Page, root: Path) -> str:
    out = [todo("rewrite the rules as plain prose; keep every rule's id or citation"), ""]
    by_source: dict[str, list[dict]] = defaultdict(list)
    for r in page.rules:
        src = next((s for s in reversed(page.sources) if s.token == _token(r["id"])
                    and (r["locator"] == s.locator or r["locator"].startswith(s.locator + "."))), None)
        by_source[f"{src.module} ({ref_standard.link(f'§{src.token}:{src.locator}', page.url, root)})" if src else "Other"].append(r)
    for label, rules in by_source.items():
        if len(by_source) > 1:
            out += [f"### {label}", ""]
        kind, lead, prev = None, None, ""
        for r in rules:
            if r["kind"] != kind:
                kind = r["kind"]
                out += ["", f"**{KIND_NAMES[kind]}**", ""]
            # A numbered list's lead-in ("... is in its last-used state when:", §1985:XVI.1.4.3) is no row of its own:
            # the catalog carries it as each row's `lead`, and the seed prints it above the list it opens, unless the
            # row just above holds it (a paragraph row whose text ends with it).
            if (r.get("lead") or None) != lead:
                lead = r.get("lead") or None
                if lead and not prev.endswith(lead):
                    out.append(f"- {ref_pages.md_escape(lead.replace('║', ''))}")
            shown = ("the general format (see Syntax)" if r["kind"] == "FMT" else _rule_text(r))
            mark = f" *({r['mark']})*" if r.get("mark") else ""
            out.append(f"- `{r['id']}` {ref_standard.link(r['citation'], page.url, root)}{mark}: {shown}")
            prev = r["text"]
        out.append("")
    return "\n".join(out)


def syntax_text(text: str) -> str:
    """General-format text from the transcription as the reference prints it: each general format opens with a bare
    `<pre>` (`ref_standard.published`), a line of running text the standard boxes whole (`_BOXED_LINE`) says that it
    is the high level, the notation's meaning of the box (§1985:IV.1 p1): a format's label as `<u>Format 3</u> (high
    level):`, any other line led by `High level:`; every other box is a level 2 mark (`ref_standard.boxed`): the words a
    highlight, the rows of a general format highlighted with their bars kept as invisible characters."""
    out: list[str] = []
    in_pre = False
    for line in text.split("\n"):
        line = ref_standard.published(line)
        if line.startswith("<pre"):
            in_pre = True
        elif not in_pre and (m := _BOXED_LINE.match(line)):
            body = m["text"].strip()
            label = _FORMAT_LABEL.match(body)
            line = f"<u>{label['label']}</u> (high level):" if label else f"High level: {body}"
        if "</pre>" in line:
            in_pre = False
        out.append(line)
    return "\n".join(ref_standard.boxed(out))


def syntax_seed(page: Page, root: Path) -> str:
    formats = [r for r in page.rules if r["kind"] == "FMT"]
    if not formats:
        return "This entry has no general format of its own."
    out = [todo("check the general format against the printed page"), "", UNCHECKED, ""]
    for r in formats:
        token = _token(r["id"])
        book = cite.rule_book(token, root)
        text: list[str] = []
        for _loc, _t, s, e in book.regions_of(r["locator"]):
            for i in range(s, e):
                line = book.lines[i]
                if i == s and line.startswith("#"):
                    continue
                if cite._furniture(book.lines, i, token) or ref_standard.PAGE_HEADING.match(line):
                    continue
                text.append(line)
        if len(formats) > 1:
            src = next((s.module for s in page.sources if r["locator"].startswith(s.locator)), "")
            out += [f"### {src} ({ref_standard.link(r['citation'], page.url, root)})", ""]
        out += [syntax_text("\n".join(text).strip("\n")), ""]
    return "\n".join(out)


def specifics_text(page: Page, root: Path) -> str:
    entries = conformance_entries(root).get(page.key, [])
    inv = inventory(root)
    dns = [r for r in page.rules if (inv.get(r["id"]) or {}).get("verdict") == "DOCUMENTED-NON-SUPPORT"]
    if not entries and not dns:
        return "The conformance statement records no implementor-defined determination for this entry."
    def listed(rows: list) -> list[str]:
        return [f"- **{key}** ({kind}): {ref_standard.linked_text(title, page.url, root)}" for key, kind, title, _d in rows]

    out: list[str] = []
    direct = [e for e in entries if e[3]]
    later = [e for e in entries if not e[3]]
    if direct:
        out += ["The conformance statement records these entries for "
                "this entry's COBOL-85 rules:", "", *listed(direct), ""]
    if later:
        out += ["These entries decide a point of the 2023 rules this entry's rules became. Each applies at `--std 85` "
                "only where the entry says so:", "", *listed(later), ""]
    if dns:
        out += ["WiseOwl COBOL does not support these rules of the entry; the conformance statement says why:", ""]
        out += [f"- {ref_standard.link(r['citation'], page.url, root)}" for r in dns]
    return "\n".join(out).strip()


#: A parenthesis of a change record's reason that names a maintainers' record, which no reader of the page has.
_MAINTAINERS_RECORD = re.compile(r" ?\((?:VCR|band-85|kb/Work)\b[^()]*\)")


def editions_text(page: Page, root: Path) -> str:
    inv = inventory(root)
    c23 = citations_2023(root)
    kinds: dict[str, list[dict]] = defaultdict(list)
    for r in page.rules:
        nxt = (inv.get(r["id"]) or {}).get("next")
        kinds[nxt["kind"] if nxt else "NONE"].append(r)
    total = len(page.rules)
    if not total:
        return "This entry has no rules of its own."
    out = [f"Of this entry's {total} rule(s), ISO/IEC 1989:2023 keeps {len(kinds['KEPT'])} as they are, changes "
           f"{len(kinds['CHANGED'])} and removes {len(kinds['REMOVED'])}"
           + (f"; {len(kinds['NONE'])} have no change record yet." if kinds["NONE"] else "."),
           "The 2002 and 2014 editions are between the two."]
    for kind, heading in (("CHANGED", "Changed in 2023"), ("REMOVED", "Removed in 2023")):
        if not kinds[kind]:
            continue
        out += ["", f"### {heading}", ""]
        for r in kinds[kind]:
            nxt = inv[r["id"]]["next"]
            to = [c23[t] for t in nxt.get("to", []) or [] if t in c23]
            now = f" Now {', '.join(ref_standard.link(t, page.url, root) for t in to)}." if to else ""
            reason = ref_standard.linked_text(_MAINTAINERS_RECORD.sub("", nxt.get("reason") or ""), page.url, root)
            out.append(f"- {ref_standard.link(r['citation'], page.url, root)}: {reason}{now}")
    return "\n".join(out)


def diagnostics_text(page: Page, root: Path) -> str:
    codes = diagnostic_codes(root).get(page.key, [])
    if not codes:
        return "No diagnostic's descriptor cites a rule of this entry."
    return "\n".join(f"- [{code}]({ref_standard.relative(page.url, f'reference/diagnostics/{code.lower()}/')}) ({sev}): "
                     f"{ref_pages.md_escape(what)}" for code, sev, what in codes)


def proven_text(page: Page, root: Path) -> str:
    tests = proving_tests(root).get(page.key, [])
    if not tests:
        return "No test of the compiler's conformance suite names a rule of this entry yet."
    return (f"{len(tests)} test{'s' if len(tests) > 1 else ''} of the compiler's conformance suite "
            f"{'name' if len(tests) > 1 else 'names'} a rule of this entry.")


def register_text(page: Page, m: Model, root: Path) -> str:
    word = re.compile(rf"(?<![A-Z0-9-]){re.escape(page.title)}(?![A-Z0-9-])")
    named = [r for r in m.catalog if word.search(r["text"])]
    if not named:
        return "No rule of the 1985 catalog names this register."
    out = [f"{len(named)} rule(s) of the 1985 catalog name {page.title}:", ""]
    for r in named:
        home = m.pages[m.by_rule[r["id"]]]
        out.append(f"- {ref_standard.link(r['citation'], page.url, root)}, on "
                   f"[{home.title}]({ref_standard.relative(page.url, home.url)})")
    return "\n".join(out)


def page_parts(page: Page, root: Path) -> list:
    m = model(root)
    lead = ""
    if page.sources:
        lead = "Defined in " + ", ".join(f"{s.module} ({ref_standard.link(f'§{s.token}:{s.locator}', page.url, root)})"
                                         for s in page.sources) + ".\n\n"
    parts = [
        Generated("", ref_pages.frontmatter(page.title, page.description, page.order)),
        Generated("", "<!-- GENERATED by scripts/docs/ref_language_85.py: write only inside the hand regions; the rest "
                      "is rewritten on every run. docs/manual/reference/CONTRIBUTING.md says how to fill "
                      "an entry. -->\n\n"),
        Generated("", lead),
        Generated("", "## Purpose\n\n"),
        Hand("purpose", f"{todo('purpose')}\n*This section is not yet written.*"),
        Generated("", "\n## Syntax\n\n"),
        Hand("syntax", syntax_seed(page, root) if page.kind != "register" else "A special register is a reserved word; it "
                                                                                 "has no general format of its own."),
        Generated("", "\n## Rules\n\n"),
    ]
    if page.kind == "register":
        parts += [Hand("rules", "This register has no clause of its own. The rules that name it are listed below."),
                  Generated("", "\n"), Generated("named-by", register_text(page, m, root))]
    else:
        parts.append(Hand("rules", rules_seed(page, root)))
    parts += [
        Generated("", "\n## WiseOwl COBOL specifics\n\n"),
        Generated("specifics", specifics_text(page, root)),
        Generated("", "\n"),
        Hand("specifics", ""),
        Generated("", "\n## Editions\n\n"),
        Generated("editions", editions_text(page, root)),
        Generated("", "\n## Examples\n\n"),
        Hand("examples", f"{todo('examples')}\n*No example yet.*"),
        Generated("", "\n## Diagnostics\n\n"),
        Generated("diagnostics", diagnostics_text(page, root)),
        Generated("", "\n## Proven by\n\n"),
        Generated("proven-by", proven_text(page, root)),
    ]
    return parts


def group_index(group: str, title: str, description: str, pages: list[Page], order: int) -> str:
    lines = [f"- [{p.title}]({p.slug}/): {ref_pages.md_escape(p.description)}" for p in sorted(pages, key=lambda p: p.order)]
    return (ref_pages.frontmatter(title, description, 0)
            + "<!-- GENERATED by scripts/docs/ref_language_85.py: never edit this page. -->\n\n"
            + f"{description}\n\n" + "\n".join(lines) + "\n")


def top_index(m: Model) -> str:
    counts = defaultdict(int)
    for p in m.pages.values():
        counts[p.group] += 1
    rows = [f"- [{t}]({g}/): {counts[g]} entries. {d}" for g, t, d in GROUPS if counts[g]]
    return (ref_pages.frontmatter("COBOL-85 language reference", "Every language element of ANSI X3.23-1985 and its 1989 "
                                  "amendment: its syntax, its rules, what WiseOwl COBOL does, and how later editions change it.", 0)
            + "<!-- GENERATED by scripts/docs/ref_language_85.py: never edit this page. -->\n\n"
            "This reference describes COBOL as ANSI X3.23-1985 and its Intrinsic Function amendment (ANSI X3.23a-1989) define "
            "it, as WiseOwl COBOL compiles it with `--std 85`. Each entry gives the element's syntax and rules, links each rule "
            "to the standard's own text in the appendix, says what WiseOwl COBOL decides where the standard leaves a choice "
            "to the implementor, and shows how the 2002, 2014 and 2023 editions change it.\n\n"
            "A rule is cited by its block and number: SR3 is syntax rule (3), GR4 general rule (4). Where a block prints a "
            "second numbered list whose numbers start again at (1), its rules are cited GRL2.1, GRL2.2: list 2, rules (1) "
            "and (2). The L names the list, never a level of a module; a rule's level is shown by the standard's box.\n\n"
            + "\n".join(rows) + "\n")


def expected(root: Path = REPO) -> dict[str, str]:
    """Every page's text, by repository path, as --write would write it now."""
    m = model(root)
    out = {f"{OUT}/index.md": top_index(m)}
    for order, (group, title, description) in enumerate(GROUPS, start=1):
        members = [p for p in m.pages.values() if p.group == group]
        if members:
            out[f"{OUT}/{group}/index.md"] = group_index(group, title, description, members, order)
    for p in m.pages.values():
        existing = (root / p.path).read_text(encoding="utf-8") if (root / p.path).is_file() else None
        out[p.path] = ref_pages.render(page_parts(p, root), existing)
    return out


def rule_findings(root: Path = REPO) -> list[str]:
    """Every catalog rule is on exactly one page (the model's partition) and mentioned, by id or citation, in that page's
    Rules region, and its id in no other page's."""
    m = model(root)
    out: list[str] = []
    counted = sum(len(p.rules) for p in m.pages.values())
    if counted != len(m.catalog) or len(m.by_rule) != len(m.catalog):
        out.append(f"the pages hold {counted} rules and the catalog {len(m.catalog)}: the partition is broken")
    for p in m.pages.values():
        if not (root / p.path).is_file():
            continue
        region = ref_pages.hand_text((root / p.path).read_text(encoding="utf-8"), "rules")
        cited = {citation.render(c) for c in citation.scan(region) if not c.error}
        ids = set(RULE_ID.findall(region))
        for r in p.rules:
            if r["id"] not in ids and r["citation"] not in cited:
                out.append(f"{p.path}: the Rules section no longer mentions {r['id']} ({r['citation']})")
        out += [f"{p.path}: the Rules section names {rid}, a rule of {m.pages[m.by_rule[rid]].path} (link its citation instead)"
                for rid in sorted(ids) if rid in m.by_rule and m.by_rule[rid] != p.key]
    return out


def findings(root: Path = REPO) -> list[str]:
    want = expected(root)
    have = {p.relative_to(root).as_posix() for p in (root / OUT).rglob("*.md")}
    out = [f"{p} is missing: run python scripts/docs/ref_language_85.py --write" for p in sorted(want) if p not in have]
    out += [f"{p} is stale: run python scripts/docs/ref_language_85.py --write" for p in sorted(want)
            if p in have and (root / p).read_text(encoding="utf-8") != want[p]]
    out += [f"{p} is no page of the reference (an element renamed or moved? move its hand-written text)"
            for p in sorted(have - set(want))]
    return out + rule_findings(root)


def write(root: Path = REPO) -> int:
    want = expected(root)
    wrote = sum(ref_pages.write_if_changed(root / p, t) for p, t in want.items())
    strays = sorted({p.relative_to(root).as_posix() for p in (root / OUT).rglob("*.md")} - set(want))
    for s in strays:
        print(f"STRAY {s}: no page of the reference; move its hand-written text and delete it")
    print(f"1985 language reference: {len(want)} pages ({wrote} written)")
    return 1 if strays else 0


def self_test() -> list[str]:
    failures: list[str] = []

    def arm(name: str, got: object, want: object) -> None:
        if got != want:
            failures.append(f"{name}: got {got!r}, wanted {want!r}")

    arm("a statement heading names its element", element_name("6.19 THE MOVE STATEMENT", True), ("MOVE STATEMENT", "MOVE statement"))
    arm("a module suffix is dropped", element_name("4.2 THE FILE DESCRIPTION ENTRY IN THE INTER-PROGRAM COMMUNICATION MODULE", True),
        ("FILE DESCRIPTION ENTRY", "File description entry"))
    arm("an alias joins two headings", element_name("4.8 THE USE AFTER STANDARD EXCEPTION PROCEDURE STATEMENT", True)[0], "USE STATEMENT")
    arm("a structure is no element", element_name("2.3 STRUCTURE", True), None)
    arm("a bare FUNCTION heading is no element", element_name("1.1 FUNCTION", False), None)
    arm("a module introduction is no element", element_name("1. INTRODUCTION TO THE INTRINSIC FUNCTION MODULE", False), None)
    arm("a concept with a general format is an element", element_name("4.3.8.4 Reference Modification", True),
        ("REFERENCE MODIFICATION", "Reference modification"))
    claims = {(1985, "VI.6"): "t", (1985, "VI.6.19"): "e"}
    arm("the longest prefix wins", assign(claims, 1985, "VI.6.19.4"), "e")
    arm("a shorter claim takes the rest", assign(claims, 1985, "VI.6.3.2"), "t")
    arm("an unclaimed locator is no page", assign(claims, 1985, "VII.1"), None)
    arm("a header's continued rules list is read",
        suite_header_rules("      *>--- conformance-case\n      *> rules: [1985-GR-VI.6.19.4-3,\n      *>     1985-SR-VI.6.19.3-1]\n      *>---\n"),
        ["1985-GR-VI.6.19.4-3", "1985-SR-VI.6.19.3-1"])
    # the description: each arm a defect the first version of _description had
    arm("a sentence ends at its period, never mid-word",
        first_sentence("The USE BEFORE REPORTING statement runs a procedure contained within a section. More."),
        "The USE BEFORE REPORTING statement runs a procedure contained within a section.")
    arm("a sentence may end after a capitalized word", first_sentence("A connective such as OF. A program writes it."),
        "A connective such as OF.")
    arm("an abbreviation does not end a sentence", first_sentence("Values, e.g., zeros. Next."), "Values, e.g., zeros.")
    arm("text with no whole sentence has none", first_sentence("The paragraph provides a means for specifying the"), "")
    arm("an errata blockquote is not the function",
        _function_text(["#### 1 Function", "", "> ⚠ **CORRECTED — see the Errata (C201).** The standard prints x.", "",
                        "A function-identifier references a function."], 0, 5),
        "A function-identifier references a function.")
    arm("a see-page cross-reference is dropped",
        _function_text(["#### 1 Function", "The IF statement causes a condition (see page VI-54, Conditional Expressions) "
                        "to be evaluated."], 0, 2), "The IF statement causes a condition to be evaluated.")
    arm("a sentence that does not name its element is no purpose",
        _names_element("Ideally, all program segments should be permanent.", "SEGMENT-LIMIT clause"), False)
    arm("a plural names its -ing element", _names_element("Subscripts are used when ...", "Subscripting"), True)
    arm("a boxed format label says it is the high level",
        syntax_text("║<u>Format 3</u>:║"), "<u>Format 3</u> (high level):")
    arm("a label underlined with its colon", syntax_text("║<u>Format 1:</u>║"), "<u>Format 1</u> (high level):")
    arm("a boxed note is led by its level",
        syntax_text("║NOTE: Not part of it.║"), "High level: NOTE: Not part of it.")
    arm("a general format opens with a bare <pre> and keeps its box",
        syntax_text('<pre style="line-height:1">\n║ <u>REPLACE</u> <u>OFF</u> ║\n</pre>'),
        f"<pre>\n{ref_standard.L2_OPEN}{ref_standard.L2_BAR} <u>REPLACE</u> <u>OFF</u> {ref_standard.L2_BAR}</span>\n</pre>")
    arm("a box inside a sentence is a level 2 mark", syntax_text("FOR ║[INITIAL]║ INPUT"),
        f"FOR {ref_standard.L2_OPEN}[INITIAL]</span> INPUT")
    m = model()
    descriptions = {k: p.description for k, p in m.pages.items()}
    arm("no description is an errata note", [k for k, d in descriptions.items() if d.startswith((">", "&gt;"))], [])
    arm("no description is cut short", [k for k, d in descriptions.items() if not d.endswith(".")], [])
    arm("no description keeps a see-page reference", [k for k, d in descriptions.items() if "see page" in d.lower()], [])
    arm("a description of several modules is not one module's",
        [k for k in ("data-division/file-description-entry", "environment-division/file-control-entry")
         if "a sequential file" in descriptions.get(k, "")], [])
    arm("a description is not the Inter-Program Communication module's alone",
        [k for k, d in descriptions.items() if d.startswith("Within the Inter-Program Communication module")], [])
    arm("SEGMENT-LIMIT's description is its purpose",
        descriptions.get("environment-division/segment-limit-clause", "").startswith("The SEGMENT-LIMIT clause"), True)
    arm("a written page has no boilerplate description",
        [k for k, d in descriptions.items() if "in ANSI X3.23-1985:" in d and (REPO / m.pages[k].path).is_file()], [])
    arm("every catalog rule has exactly one page", sum(len(p.rules) for p in m.pages.values()), len(m.catalog))
    arm("OPEN is one page across its modules", len([p for p in m.pages.values() if p.title == "OPEN statement"]), 1)
    opened = m.pages.get("procedure-division/open-statement")
    arm("OPEN's page holds four modules", len(opened.sources) if opened else 0, 4)
    arm("MOVE's GR3 is on MOVE's page", m.by_rule.get("1985-GR-VI.6.19.4-3"), "procedure-division/move-statement")
    arm("ACOS is an intrinsic function page", "intrinsic-functions/acos" in m.pages, True)
    return failures


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    group = parser.add_mutually_exclusive_group(required=True)
    group.add_argument("--write", action="store_true")
    group.add_argument("--check", action="store_true")
    group.add_argument("--list", action="store_true")
    group.add_argument("--self-test", action="store_true")
    parser.add_argument("--root", type=Path, default=REPO)
    args = parser.parse_args()
    if args.self_test:
        failures = self_test()
        for f in failures:
            print(f"FAIL  {f}")
        print(f"=== REF LANGUAGE 85: SELF-TEST {'FAIL' if failures else 'PASS'} ===")
        return 1 if failures else 0
    if args.list:
        m = model(args.root)
        for g, title, _d in GROUPS:
            members = sorted((p for p in m.pages.values() if p.group == g), key=lambda p: p.order)
            print(f"{title} ({len(members)} pages, {sum(len(p.rules) for p in members)} rules)")
            for p in members:
                print(f"  {p.slug:45} {len(p.rules):4}  {p.title}")
        return 0
    if args.write:
        return write(args.root)
    problems = findings(args.root)
    for p in problems[:40]:
        print(p)
    print(f"=== REF LANGUAGE 85: {'RED' if problems else 'GREEN'} ({len(problems)} finding(s)) ===")
    return 1 if problems else 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
