#!/usr/bin/env python3
"""ref_language.py — THE LANGUAGE REFERENCE of current COBOL (ISO/IEC 1989:2023, with what 2014 and 2002 say otherwise):
one page per language element, every rule of clauses 4 to 16 of the 2023 catalog on exactly one page.

    python scripts/docs/ref_language.py --write          # docs/manual/reference/language/
    python scripts/docs/ref_language.py --check          # pages fresh, every rule on its page (exit 1 otherwise)
    python scripts/docs/ref_language.py --list           # the pages, by group, with their rule counts
    python scripts/docs/ref_language.py --dossier PAGE   # what a writer needs: each rule beside its 2014 and 2002 text
    python scripts/docs/ref_language.py --self-test

THE LAYOUT IS THE 1985 REFERENCE'S (ref_language_85.py; DESIGN-USER-DOCUMENTATION section 4.2): its groups, its page
names, its eight sections in their order. A page both references have is at the same group and name in each, and the
two link each other. A group is added only for what COBOL-85 has none of (`NEW_GROUPS`: objects, screens and
validation). The page format, the model's types, the seeds of the hand regions and the reading of the conformance
statement are that module's; this one states what differs by edition: the clause structure and the editions of a rule.

THE ELEMENTS. A rule's page is the one that claims the LONGEST prefix of its section. A clause whose heading names a
statement, clause, paragraph, entry, directive or function is an element (`element_name`); `TOPICS` lists the rest. A
rule that falls on none is an error of that table, reported, never dropped. The annexes are the standard's own lists,
published in the appendix, and are no part of the reference.

THE FIRST EDITION OF A RULE is the first its 2023 inventory row's `editions` band names, or an earlier one that prints the
same words for the same element (`_date`): the standard's text decides over the band. The seed of the Rules region marks
each rule that is newer than COBOL 2002. It is a hint for the writer, never printed as a list: a band can name an edition
that states only a related rule. What the 2002 and 2014 texts say otherwise is the writer's, in
the `editions` hand region, read from `--dossier`.
"""
from __future__ import annotations

import argparse
import difflib
import functools
import json
import re
import sys
from collections import defaultdict
from pathlib import Path

sys.path.append(str(Path(__file__).resolve().parents[1]))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402

sys.path.insert(0, str(Path(__file__).resolve().parent))
import ref_language_85 as r85  # noqa: E402
import ref_pages  # noqa: E402
from ref_language_85 import Model, Page, Source, clean, slug_of  # noqa: E402
from ref_pages import Generated, Hand, todo  # noqa: E402
import ref_standard  # noqa: E402  (also puts scripts/spec on the path)
import citation  # noqa: E402

REPO = r85.REPO
EDITION = 2023
CATALOGS = {2023: r85.CATALOG_2023, 2014: "docs/rearchitecture/spec-rule-catalog-2014.json",
            2002: "docs/rearchitecture/spec-rule-catalog-2002.json"}
INVENTORY = "tests/version-matrix/inventory"
URL_ROOT = "reference/language"
OUT = f"docs/manual/{URL_ROOT}"

NEW_GROUPS = {
    # after this group of the 1985 reference: (slug, title, description)
    "program-structure": ("objects", "Objects and classes", "Classes, interfaces, methods, object references and the standard "
                                                             "classes."),
    "procedure-division": ("execution", "Execution", "Run units, exception conditions, transfer of data, parameters and "
                                                      "returning items."),
}
#: A 1985 group's description where current COBOL's group holds something else.
DESCRIPTIONS = {
    "program-structure": "A compilation group, its source units and compilation units, the end markers and the reference format.",
    "data-division": "The Data Division: its sections, entries and clauses, the screen and report clauses included.",
    "compiler-directing": "COPY, REPLACE, the USE statement and the compiler directives.",
    "words": "COBOL words, reserved words, context-sensitive words and figurative constants.",
    "special-registers": "LINAGE-COUNTER and the report counters.",
    "intrinsic-functions": "The intrinsic functions.",
}
GROUPS = tuple(g for slug, title, desc in r85.GROUPS
               for g in ((slug, title, DESCRIPTIONS.get(slug, desc)), *([NEW_GROUPS[slug]] if slug in NEW_GROUPS else [])))

#: THE TOPICS: (group, slug, title, section prefixes).
TOPICS: tuple[tuple[str, str, str, tuple[str, ...]], ...] = (
    ("concepts", "notation", "Notation, syntax rules and general rules", ("5",)),
    ("concepts", "conformance", "Conforming programs and implementations", ("4",)),
    ("concepts", "character-set", "Character sets and collating sequences", ("8.1",)),
    ("concepts", "locales", "Locales", ("8.2", "14.6.6")),
    ("concepts", "language-structure", "Language structure and separators", ("8.3", "8.3.5")),
    ("concepts", "literals", "Literals", ("8.3.3",)),
    ("concepts", "data-description-concepts", "Data description concepts", ("8.5", "8.5.1", "13.3")),
    ("concepts", "class-and-category", "Class and category of data", ("8.5.2",)),
    ("concepts", "variable-length-data", "Dynamic-capacity tables and variable-length data",
     ("8.5.1.9", "8.5.1.10", "8.5.1.11", "8.5.1.12", "8.5.4", "14.6.9")),
    ("concepts", "types", "Types", ("8.5.3",)),
    ("concepts", "tables", "Tables", ("8.5.1.7", "8.5.1.8")),
    ("concepts", "uniqueness-of-reference", "Uniqueness of reference and qualification", ("8.4", "8.4.2")),
    ("concepts", "subscripting", "Subscripting", ("8.4.2.3",)),
    ("concepts", "identifier", "Identifier", ("8.4.3", "8.4.3.1")),
    ("concepts", "function-identifier", "Function-identifier", ("8.4.3.2",)),
    ("concepts", "reference-modification", "Reference modification", ("8.4.3.3",)),
    ("concepts", "address-identifiers", "Address identifiers and NULL",
     ("8.4.3.10", "8.4.3.11", "8.4.3.12", "8.4.3.13")),
    ("concepts", "condition-name", "Condition-name", ("8.4.4",)),
    ("concepts", "explicit-and-implicit-specifications", "Explicit and implicit specifications", ("8.4.5",)),
    ("concepts", "scope-of-names", "Scope of names", ("8.4.6",)),
    ("concepts", "scope-and-life-cycle-of-data", "Scope and life cycle of data", ("8.6",)),
    ("concepts", "external-repository", "External repository", ("8.13",)),
    ("concepts", "files", "Files: organization, access and sharing", ("9", "9.1")),
    ("concepts", "io-status", "I-O status", ("9.1.12", "9.1.13", "9.1.14")),
    ("concepts", "screens", "Screens", ("9.2",)),
    ("concepts", "user-defined-functions", "User-defined functions", ("9.4",)),
    ("program-structure", "source-program", "Compilation group structure", ("10",)),
    ("program-structure", "end-program-header", "End markers", ("10.7",)),
    ("program-structure", "reference-format", "Reference format", ("6",)),
    ("objects", "object-concepts", "Objects, classes and inheritance", ("9.3",)),
    ("objects", "method-invocation", "Method invocation and polymorphism", ("9.3.5", "9.3.6")),
    ("objects", "conformance-and-interfaces", "Conformance and interfaces", ("9.3.8",)),
    ("objects", "object-references", "Object references, object views and properties",
     ("8.4.3.5", "8.4.3.6", "8.4.3.7", "8.4.3.8", "8.4.3.9")),
    ("objects", "inline-method-invocation", "Inline method invocation", ("8.4.3.4",)),
    ("objects", "base-class", "BASE class", ("16",)),
    ("identification-division", "identification-division-structure", "Identification Division structure", ("11",)),
    ("environment-division", "environment-division-structure", "Environment Division structure", ("12",)),
    ("environment-division", "access-mode-clause", "ACCESS MODE clause", ("12.4.5.4", "12.4.5.5")),
    ("data-division", "data-division-structure", "Data Division structure", ("13",)),
    ("data-division", "working-storage-section", "WORKING-STORAGE SECTION", ("13.5",)),
    ("data-division", "local-storage-section", "LOCAL-STORAGE SECTION", ("13.6",)),
    ("data-division", "file-section", "FILE SECTION", ("13.4",)),
    ("data-division", "linkage-section", "LINKAGE SECTION", ("13.7",)),
    ("data-division", "report-section", "REPORT SECTION", ("13.8",)),
    ("data-division", "screen-section", "SCREEN SECTION", ("13.9",)),
    ("procedure-division", "procedure-division-header", "Procedure Division header and structure", ("14", "14.2", "14.3", "14.4")),
    ("procedure-division", "statements-and-sentences", "Statements and sentences", ("14.5",)),
    ("procedure-division", "arithmetic-expressions", "Arithmetic expressions", ("8.7.1", "8.8.1")),
    ("procedure-division", "boolean-expressions", "Boolean expressions", ("8.7.2", "8.8.2")),
    ("procedure-division", "concatenation-expressions", "Concatenation expressions", ("8.7.3", "8.8.3")),
    ("procedure-division", "conditional-expressions", "Conditional expressions", ("8.7", "8.8", "8.8.4")),
    ("procedure-division", "common-phrases", "Common phrases and rules for statements", ("14.7",)),
    ("execution", "run-units", "Run units and transfers of control", ("14.6",)),
    ("execution", "item-identification-and-transfer", "Item identification and transfer of data",
     ("14.6.4", "14.6.7", "14.6.8", "14.6.10")),
    ("execution", "exception-conditions", "Exception condition handling", ("14.6.13",)),
    ("execution", "parameters-and-returning-items", "Parameters, returning items and external items", ("14.8",)),
    ("compiler-directing", "text-manipulation", "Text manipulation", ("7", "7.2")),
    ("compiler-directing", "compiler-directives", "Compiler directives and conditional compilation", ("7.3",)),
    ("words", "cobol-words", "COBOL words", ("8.3.2",)),
    ("words", "reserved-words", "Reserved words",
     ("8.3.2.4", "8.3.2.5", "8.9", "8.10", "8.11", "8.12")),
    ("words", "figurative-constants", "Figurative constants", ("8.3.3.6",)),
    ("special-registers", "linage-counter", "LINAGE-COUNTER", ("8.4.3.14",)),
    ("special-registers", "report-counters", "PAGE-COUNTER and LINE-COUNTER", ("8.4.3.15",)),
    ("intrinsic-functions", "intrinsic-function-concepts", "Intrinsic function concepts", ("15",)),
)

#: The 1985 pages of the element a page describes, where current COBOL names or divides it otherwise (group/slug of each).
COUNTERPARTS = {
    "data-division/column-clause": ("data-division/column-number-clause",),
    "data-division/line-clause": ("data-division/line-number-clause",),
    "data-division/entry-name-clause": ("data-division/data-name-clause", "data-division/data-name-or-filler-clause"),
    "data-division/report-section": ("data-division/report-section", "data-division/report-group-presentation-rules",
                                     "concepts/report-writer-concepts"),
    "environment-division/organization-clause": tuple(f"environment-division/organization-is-{kind}-clause"
                                                      for kind in ("sequential", "relative", "indexed")),
    "compiler-directing/use-statement": ("compiler-directing/use-statement", "compiler-directing/use-before-reporting-statement"),
    "program-structure/source-program": ("program-structure/source-program", "program-structure/nested-programs"),
    "procedure-division/exit-statement": ("procedure-division/exit-statement", "procedure-division/exit-program-statement"),
    "special-registers/report-counters": ("special-registers/page-counter", "special-registers/line-counter"),
    "concepts/language-structure": ("concepts/language-structure", "concepts/character-strings"),
    "concepts/literals": ("concepts/literals", "concepts/nonnumeric-literals"),
    "concepts/io-status": ("concepts/files",),
    "concepts/class-and-category": ("concepts/data-description-concepts",),
    "concepts/condition-name": ("concepts/uniqueness-of-reference",),
    "concepts/conformance": ("concepts/modules-and-levels",),
    "concepts/scope-and-life-cycle-of-data": ("program-structure/inter-program-communication",),
    "concepts/scope-of-names": ("program-structure/nested-programs",),
    "concepts/variable-length-data": ("concepts/tables",),
    "data-division/record-description-entry": ("data-division/data-description-entry",),
    "environment-division/relative-key-clause": ("environment-division/access-mode-clause",),
    "execution/item-identification-and-transfer": ("concepts/data-description-concepts",),
    "execution/parameters-and-returning-items": ("program-structure/inter-program-communication",),
    "execution/run-units": ("program-structure/inter-program-communication",),
    "compiler-directing/text-manipulation": ("compiler-directing/copy-statement", "compiler-directing/replace-statement"),
}
# Elements COBOL-85 lacks although the inventory band of one of their rules names it: the rule is stated there for another element.
NEW_IN_2002 = frozenset({
    "compiler-directing/leap-second-directive", "data-division/group-usage-clause", "objects/inline-method-invocation",
    "objects/object-references", "procedure-division/boolean-expressions", "procedure-division/concatenation-expressions",
    "procedure-division/goback-statement", "procedure-division/resume-statement"})

ELEMENT_TITLE = re.compile(r"^(?P<name>.+?) (?P<cat>statement|clause|paragraph|entry|directive|function)$")
#: The clauses whose subclauses are elements: chapter -> group (`element_group` places the USE and COPY family).
CHAPTERS = {"7": "compiler-directing", "11": "identification-division", "12": "environment-division", "13": "data-division",
            "14": "procedure-division", "15": "intrinsic-functions"}
IN_REFERENCE = range(4, 17)
_NAMED_YEARS = {2002: "COBOL 2002", 2014: "COBOL 2014", 2023: "COBOL 2023"}


def element_name(locator: str, title: str) -> tuple[str, str] | None:
    """(display title, slug) of the element a clause heading names, or None when it names none."""
    t = clean(title)
    if locator.split(".")[0] not in CHAPTERS:
        return None
    if t == "Level-number":
        return t, "level-number"
    m = ELEMENT_TITLE.match(t)
    if not m:
        return None
    return t, slug_of(m["name"]) if m["cat"] == "function" else slug_of(t)


def element_group(locator: str, title: str) -> str:
    if title.startswith("USE "):
        return "compiler-directing"
    if title.startswith(("CLASS-ID", "FACTORY", "INTERFACE-ID", "METHOD-ID", "OBJECT paragraph")):
        return "objects"
    return CHAPTERS[locator.split(".")[0]]


def since(band: str | None) -> int:
    """The first edition a rule's `editions` band names."""
    first = (band or str(EDITION)).split(",")[0]
    return 1985 if first == "85" else int(first)


@functools.lru_cache(maxsize=None)
def inventory(root: Path = REPO) -> dict[str, dict]:
    return {p.stem: json.loads(p.read_text(encoding="utf-8")) for p in (root / INVENTORY).glob("*.json")}


@functools.lru_cache(maxsize=None)
def catalog(root: Path = REPO) -> list[dict]:
    """The 2023 catalog's rules of clauses 4 to 16, in the shape the 1985 model reads (`locator`, `citation`), each with
    the edition it began in."""
    cited, inv = r85.citations_2023(root), inventory(root)
    out = []
    for r in json.loads((root / CATALOGS[EDITION]).read_text(encoding="utf-8"))["rules"]:
        chapter = r["section"].split(".")[0]
        if not chapter.isdigit() or int(chapter) not in IN_REFERENCE:
            continue
        if r["id"] not in cited:
            raise SystemExit(f"FATAL: {r['id']} has no citation")
        out.append({**r, "locator": r["section"], "citation": cited[r["id"]],
                    "since": since((inv.get(r["id"]) or {}).get("editions"))})
    return out


@functools.lru_cache(maxsize=None)
def model(root: Path = REPO) -> Model:
    pages: dict[str, Page] = {}
    claims: dict[tuple[int, str], str] = {}

    def claim(page: Page, locator: str) -> None:
        held = pages.setdefault(page.key, page)     # an element two clauses describe (13.8.4 and 13.14) is one page
        if held is not page and (held.kind, held.title) != ("element", page.title):
            raise SystemExit(f"FATAL: two pages would be {page.key}")
        claims[(EDITION, locator)] = page.key

    for group, slug, title, prefixes in TOPICS:
        page = Page(group, slug, title, "topic", root=URL_ROOT)
        for prefix in prefixes:
            if (EDITION, prefix) in claims:
                raise SystemExit(f"FATAL: TOPICS claims {prefix} twice")
            claim(page, prefix)
    regions = r85._regions(EDITION, root)
    for locator, (title, _s, _e) in regions.items():
        named = element_name(locator, title)
        if named and (EDITION, locator) not in claims:
            claim(Page(element_group(locator, named[0]), named[1], named[0], "element", root=URL_ROOT), locator)
    by_rule: dict[str, str] = {}
    unassigned: list[str] = []
    for r in catalog(root):
        key = r85.assign(claims, EDITION, r["locator"])
        if key is None:
            unassigned.append(r["id"])
            continue
        by_rule[r["id"]] = key
        pages[key].rules.append(r)
    if unassigned:
        raise SystemExit(f"FATAL: {len(unassigned)} catalog rule(s) fall in no element and no topic (add the clause to "
                         f"TOPICS): {', '.join(unassigned[:20])}")
    for (token, locator), key in sorted(claims.items(), key=lambda kv: r85._order(kv[0][1])):
        if any(r85.assign(claims, EDITION, r["locator"]) == key and (r["locator"] + ".").startswith(locator + ".")
               for r in pages[key].rules):
            pages[key].sources.append(Source(token, locator, clean(regions[locator][0]), clean(regions[locator][0])))
    pages = {k: p for k, p in pages.items() if p.rules}
    for p in pages.values():
        _date(p, root)
    for group, _t, _d in GROUPS:
        for n, p in enumerate(sorted((p for p in pages.values() if p.group == group), key=lambda p: p.title.lower()), start=1):
            p.order = n
    for p in pages.values():
        p.rules.sort(key=lambda r: (r85._order(r["locator"]), r85.KIND_ORDER[r["kind"]], r["sublist"], r["ordinal"]))
        p.description = _description(p, root)
    return Model(pages, by_rule, claims, catalog(root))


def _date(page: Page, root: Path) -> None:
    """Date each rule of the page (the module docstring), and mark the ones newer than COBOL 2002."""
    for year in (2014, 2002):
        if any(r["since"] > year for r in page.rules):
            printed = {(o["kind"], tuple(_words(o["text"]))) for o in _elder(year, page, root)}
            for r in page.rules:
                if r["since"] > year and (r["kind"], tuple(_words(r["text"]))) in printed:
                    r["since"] = year
    for r in page.rules:
        r["mark"] = f"since {r['since']}" if r["since"] > 2002 else ""


def _description(page: Page, root: Path) -> str:
    """The first sentence of the writer's Purpose, else of the standard's General subclause, else a fixed sentence."""
    if found := r85._hand_purpose(page, root):
        return found
    if page.kind == "element":
        lines = citation.regions(EDITION, root)[0]
        for locator, (title, s, e) in r85._regions(EDITION, root).items():
            if locator.rsplit(".", 1)[0] == page.sources[0].locator and clean(title) == "General":
                first = r85.first_sentence(r85._function_text(lines, s, e))
                if first and r85._names_element(first, page.title):
                    return first
    return f"{page.title}: the rules, what WiseOwl COBOL does, and how the editions of the standard differ."


def counterparts(page: Page, root: Path) -> list[Page]:
    """The 1985 reference's pages of the same element."""
    old = r85.model(root).pages
    return [old[k] for k in COUNTERPARTS.get(page.key, (page.key,)) if k in old]


# ── what the repository records about a page ──────────────────────────────────────────────────────────────────────────

def _pages_cited(text: str, m: Model) -> set[str]:
    """The pages whose clauses the 2023 citations of a text fall in."""
    keys = {r85.assign(m.claims, EDITION, c.locator) for c in citation.scan(text) if not c.error and c.edition == EDITION}
    return {k for k in keys if k in m.pages}


@functools.lru_cache(maxsize=None)
def conformance_entries(root: Path = REPO) -> dict[str, list[tuple[str, str, str]]]:
    """Page key -> [(entry key, kind, title)] of the conformance statement's entries that cite a 2023 clause of it in their
    title, or, when the title cites none, in their text."""
    m = model(root)
    out: dict[str, list] = defaultdict(list)
    for path in sorted((root / r85.CONFORMANCE).glob("*/*.md")):
        section = path.parent.name
        if path.stem in ("index", "epilogue") or section not in r85._VIA_2023:
            continue
        text = path.read_text(encoding="utf-8")
        title = r85._title_of(path.stem, text)
        for key in _pages_cited(title, m) or _pages_cited(text, m):
            out[key].append((path.stem, r85.kind_of(section, text), title))
    return out


@functools.lru_cache(maxsize=None)
def diagnostic_codes(root: Path = REPO) -> dict[str, list[tuple[str, str, str]]]:
    """Page key -> [(code, severity, first sentence)] of the codes whose descriptors enforce a rule of the page."""
    import ref_diagnostics
    m = model(root)
    out: dict[str, list] = defaultdict(list)
    for code, facts in ref_diagnostics.load_facts(root).items():
        e = facts["entries"][0]
        for key in _pages_cited(" ".join(x.get("rule") or "" for x in facts["entries"]), m):
            out[key].append((code, "/".join(sorted({x["severity"] for x in facts["entries"]})),
                             ref_diagnostics.first_sentence(e["title"], 120)))
    return out


@functools.lru_cache(maxsize=None)
def proving_tests(root: Path = REPO) -> dict[str, int]:
    """Page key -> how many conformance-suite tests name a rule of the page in their header."""
    m = model(root)
    out: dict[str, set] = defaultdict(set)
    for tree in r85.SUITE_TREES:
        for path in (root / tree).rglob("*.cob"):
            for rid in r85.suite_header_rules(path.read_text(encoding="utf-8", errors="replace")):
                if rid in m.by_rule:
                    out[m.by_rule[rid]].add(path)
    return {k: len(v) for k, v in out.items()}


# ── the page ──────────────────────────────────────────────────────────────────────────────────────────────────────────

def specifics_text(page: Page, root: Path) -> str:
    entries = conformance_entries(root).get(page.key, [])
    unsupported = [r for r in page.rules if inventory(root).get(r["id"], {}).get("verdict") == "DOCUMENTED-NON-SUPPORT"]
    out: list[str] = []
    if entries:
        out += ["The conformance statement records these entries for this entry's rules:", ""]
        out += [f"- **{key}** ({kind}): {ref_standard.linked_text(title, page.url, root)}" for key, kind, title in entries] + [""]
    if unsupported:
        out += ["WiseOwl COBOL does not support these rules of the entry; the conformance statement says why:", ""]
        out += [f"- {ref_standard.link(r['citation'], page.url, root)}" for r in unsupported]
    return "\n".join(out).strip() or "The conformance statement records no implementor-defined determination for this entry."


def editions_text(page: Page, root: Path) -> str:
    first = 2002 if page.key in NEW_IN_2002 else min(r["since"] for r in page.rules)
    old = counterparts(page, root)
    out: list[str] = []
    if old:
        links = ", ".join(f"[{p.title}]({ref_standard.relative(page.url, p.url)})" for p in old)
        out += [f"For COBOL-85, see {links} in the COBOL-85 reference, which also says what later editions changed.", ""]
    if first > 1985 and not old:
        out += [f"This entry's rules began with {_NAMED_YEARS[first]}.", ""]
    return "\n".join(out).strip()


def diagnostics_text(page: Page, root: Path) -> str:
    codes = diagnostic_codes(root).get(page.key, [])
    if not codes:
        return "No diagnostic's descriptor cites a rule of this entry."
    return "\n".join(f"- [{code}]({ref_standard.relative(page.url, f'reference/diagnostics/{code.lower()}/')}) ({sev}): "
                     f"{ref_pages.md_escape(what)}" for code, sev, what in codes)


def proven_text(page: Page, root: Path) -> str:
    n = proving_tests(root).get(page.key, 0)
    if not n:
        return "No test of the compiler's conformance suite names a rule of this entry yet."
    return f"{n} test{'s' if n > 1 else ''} of the compiler's conformance suite name{'' if n > 1 else 's'} a rule of this entry."


def page_parts(page: Page, root: Path) -> list:
    lead = ", ".join(ref_standard.link(f"§{s.token}:{s.locator}", page.url, root) for s in page.sources)
    return [
        Generated("", ref_pages.frontmatter(page.title, page.description, page.order)),
        Generated("", "<!-- GENERATED by scripts/docs/ref_language.py: write only inside the hand regions; the rest is "
                      "rewritten on every run. docs/manual/reference/CONTRIBUTING.md says how to fill an entry. -->\n\n"),
        Generated("", f"Defined in {lead}.\n\n## Purpose\n\n"),
        Hand("purpose", f"{todo('purpose')}\n*This section is not yet written.*"),
        Generated("", "\n## Syntax\n\n"),
        Hand("syntax", r85.syntax_seed(page, root)),
        Generated("", "\n## Rules\n\n"),
        Hand("rules", r85.rules_seed(page, root)),
        Generated("", "\n## WiseOwl COBOL specifics\n\n"),
        Generated("specifics", specifics_text(page, root)),
        Generated("", "\n"),
        Hand("specifics", ""),
        Generated("", "\n## Editions\n\n"),
        Generated("editions", editions_text(page, root)),
        Generated("", "\n"),
        Hand("editions", todo("what the 2014 and 2002 texts say otherwise")),
        Generated("", "\n## Examples\n\n"),
        Hand("examples", f"{todo('examples')}\n*No example yet.*"),
        Generated("", "\n## Diagnostics\n\n"),
        Generated("diagnostics", diagnostics_text(page, root)),
        Generated("", "\n## Proven by\n\n"),
        Generated("proven-by", proven_text(page, root)),
    ]


def written(root: Path = REPO) -> set[str]:
    """The keys of the pages that are on disk. A page is added with `--write PAGE` when its writer starts it, so the
    published book never shows an entry nobody has written."""
    return {k for k, p in model(root).pages.items() if (root / p.path).is_file()}


def _group_index(group: str, title: str, description: str, pages: list[Page]) -> str:
    lines = [f"- [{p.title}]({p.slug}/): {ref_pages.md_escape(p.description)}" for p in sorted(pages, key=lambda p: p.order)]
    return (ref_pages.frontmatter(title, description, 0) + "<!-- GENERATED by scripts/docs/ref_language.py: never edit this "
            f"page. -->\n\n{description}\n\n" + "\n".join(lines) + "\n")


def _top_index(pages: list[Page]) -> str:
    counts = defaultdict(int)
    for p in pages:
        counts[p.group] += 1
    rows = [f"- [{t}]({g}/): {counts[g]} {'entry' if counts[g] == 1 else 'entries'}. {d}" for g, t, d in GROUPS if counts[g]]
    return (ref_pages.frontmatter("Language reference", "The language elements of ISO/IEC 1989:2023, what the 2014 and 2002 "
                                  "editions say otherwise, and what WiseOwl COBOL does.", 0)
            + "<!-- GENERATED by scripts/docs/ref_language.py: never edit this page. -->\n\n"
            "This reference describes COBOL as ISO/IEC 1989:2023 defines it, which WiseOwl COBOL compiles with `--std 2023`. "
            "Each entry's *Editions* section says what is different with `--std 2014` and `--std 2002`. COBOL-85 has its own "
            "text for the same entries: the [COBOL-85 language reference](../1985/).\n\n"
            "A rule is cited by its block and number: SR3 is syntax rule 3, GR4 general rule 4. Each citation links the "
            "standard's own text in the appendix.\n\n" + "\n".join(rows) + "\n")


def expected(root: Path = REPO, start: tuple[str, ...] = ()) -> dict[str, str]:
    """Every page's text, by repository path, as --write would write it now; `start` names pages to begin."""
    m = model(root)
    live = [m.pages[k] for k in sorted(written(root) | set(start))]
    if not live:
        return {}
    out = {f"{OUT}/index.md": _top_index(live)}
    for group, title, description in GROUPS:
        if members := [p for p in live if p.group == group]:
            out[f"{OUT}/{group}/index.md"] = _group_index(group, title, description, members)
    for p in live:
        path = root / p.path
        out[p.path] = ref_pages.render(page_parts(p, root), path.read_text(encoding="utf-8") if path.is_file() else None)
    return out


#: A whole 2023 catalog id (`GR-14.9.25.4-6`); an id with a year before it is another edition's.
RULE_ID = re.compile(r"(?<![\w-])(?:FMT|SR|GR|AR|RV)-[0-9]+(?:\.[0-9]+)*(?:-[A-Za-z0-9.]+)*\b")


_LINKED = re.compile(r"\[[^\]]*\]\([^)]*\)")


def rule_findings(root: Path = REPO) -> list[str]:
    """Every rule of a page is mentioned, by id or citation, in its Rules region, and every citation of the hand regions is a
    link to the standard's text."""
    m = model(root)
    out: list[str] = []
    for key in sorted(written(root)):
        p = m.pages[key]
        regions = ref_pages.hand_regions((root / p.path).read_text(encoding="utf-8"))
        region = regions["rules"]
        out += [f"{p.path}: {citation.render(c)} in the {name} region is no link (--dossier prints each)"
                for name, text in regions.items() for c in citation.scan(_LINKED.sub("", text)) if not c.error]
        cited = {citation.render(c) for c in citation.scan(region) if not c.error}
        ids = set(RULE_ID.findall(region))
        out += [f"{p.path}: the Rules section no longer mentions {r['id']} ({r['citation']})" for r in p.rules
                if r["id"] not in ids and r["citation"] not in cited]
    return out


def findings(root: Path = REPO) -> list[str]:
    want = expected(root)
    have = {p.relative_to(root).as_posix() for p in (root / OUT).rglob("*.md")}
    again = "run python scripts/docs/ref_language.py --write"
    out = [f"{p} is missing: {again}" for p in sorted(want) if p not in have]
    out += [f"{p} is stale: {again}" for p in sorted(want) if p in have and (root / p).read_text(encoding="utf-8") != want[p]]
    out += [f"{p} is no page of the reference (an element renamed or moved? move its hand-written text)"
            for p in sorted(have - set(want))]
    return out + rule_findings(root)


def write(root: Path, start: tuple[str, ...]) -> int:
    unknown = [k for k in start if k not in model(root).pages]
    if unknown:
        print(f"no such page: {', '.join(unknown)} (--list prints them)")
        return 2
    want = expected(root, start)
    parts = {p.path: page_parts(p, root) for p in model(root).pages.values() if p.path in want}
    wrote = 0
    for p, text in want.items():
        # Several writers fill pages in one tree: each page is read again just before it is written, so that an edit made
        # while this run worked is kept.
        if p in parts and (root / p).is_file():
            text = ref_pages.render(parts[p], (root / p).read_text(encoding="utf-8"))
        wrote += ref_pages.write_if_changed(root / p, text)
    print(f"language reference: {len(want)} files ({wrote} written)")
    return 0


# ── the writer's dossier ──────────────────────────────────────────────────────────────────────────────────────────────

_NUMBERS = re.compile(r"\b[0-9]+(?:\.[0-9]+)+\b")


def _words(text: str) -> list[str]:
    """A rule's words for comparison: a cross-reference's number, which moves with every edition, is one mark."""
    return _NUMBERS.sub("§", re.sub(r"<[^>]+>", "", text)).split()


@functools.lru_cache(maxsize=None)
def _elder_catalog(edition: int, root: Path) -> list[tuple[dict, frozenset[str]]]:
    """Each rule of an older edition, and the headings of the clauses it is in."""
    title = {loc: clean(t).lower() for loc, (t, _s, _e) in r85._regions(edition, root).items()}
    out = []
    for r in json.loads((root / CATALOGS[edition]).read_text(encoding="utf-8"))["rules"]:
        parts = r["section"].split(".")
        out.append((r, frozenset(title.get(".".join(parts[:n]), "") for n in range(1, len(parts) + 1))))
    return out


def _elder(edition: int, page: Page, root: Path) -> list[dict]:
    """The rules of `edition` in the clauses whose headings are those of the page's own clauses."""
    wanted = {clean(s.title).lower() for s in page.sources}
    return [r for r, headings in _elder_catalog(edition, root) if headings & wanted]


def dossier(page: Page, root: Path) -> str:
    """Each rule of the page, and what the 2014 and 2002 editions print for it: the same words, other words, or nothing;
    then the older rules that no 2023 rule matches."""
    old = {year: _elder(year, page, root) for year in (2014, 2002)}
    link = functools.partial(ref_standard.link, from_url=page.url, repo=root)
    used: dict[int, set[str]] = {2014: set(), 2002: set()}
    out = [f"# {page.title} ({page.key})", ""]
    for r in page.rules:
        out.append(f"## {link(r['citation'])}  since {r['since']}\n{r['text']}")
        mine = _words(r["text"])
        for year, rules in old.items():
            scored = [(difflib.SequenceMatcher(None, mine, _words(o["text"]), autojunk=False).ratio(), o) for o in rules
                      if o["kind"] == r["kind"] and o["id"] not in used[year]]
            ratio, best = max(scored, key=lambda x: x[0], default=(0.0, None))
            if ratio < 0.5:
                out.append(f"  {year}: no matching rule")
                continue
            used[year].add(best["id"])
            out.append(f"  {year}: {link(best['citation'])} the same words" if ratio == 1.0 else
                       f"  {year}: {link(best['citation'])} OTHER WORDS: {best['text']}")
        out.append("")
    for year, rules in old.items():
        left = [o for o in rules if o["id"] not in used[year]]
        out += [f"## {year} rules that no 2023 rule of this page matches", ""]
        out += [f"- {link(o['citation'])}: {o['text']}" for o in left] or ["none"]
        out.append("")
    return "\n".join(out)


def self_test() -> list[str]:
    m = model()
    arms = [
        ("a statement heading names its element", element_name("14.9.25", "14.9.25 MOVE statement"), ("MOVE statement", "move-statement")),
        ("a function's page is its name", element_name("15.7", "15.7 ABS function"), ("ABS function", "abs")),
        ("a structure is no element", element_name("13.2", "13.2 Data division structure"), None),
        ("a band begins with its first edition", [since("85,2002,2014,2023"), since("2014,2023"), since(None)], [1985, 2014, 2023]),
        ("a renumbered cross-reference is the same words", _words("see 14.9.25, MOVE"), _words("see 14.8.24, MOVE")),
        ("a rule id of another edition is not read as one of 2023", RULE_ID.findall("1985-GR-VI.6.19.4-3 GR-14.9.25.4-6"),
         ["GR-14.9.25.4-6"]),
        ("every rule is on one page", sum(len(p.rules) for p in m.pages.values()), len(m.catalog)),
        ("the layout is the 1985 reference's: a counterpart named here is a page of it",
         [k for k, v in COUNTERPARTS.items() if k not in m.pages or not set(v) <= set(r85.model().pages)], []),
        ("every page says when its element began or where COBOL-85's is", [p.key for p in m.pages.values() if not editions_text(p, REPO)], []),
    ]
    return [f"{name}: got {got!r}, wanted {want!r}" for name, got, want in arms if got != want]


def main() -> int:
    ensure_utf8()
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    mode = ap.add_mutually_exclusive_group(required=True)
    mode.add_argument("--write", nargs="*", metavar="PAGE", help="refresh the pages, and begin each PAGE (group/name)")
    mode.add_argument("--check", action="store_true")
    mode.add_argument("--list", action="store_true")
    mode.add_argument("--dossier", metavar="PAGE")
    mode.add_argument("--self-test", action="store_true")
    a = ap.parse_args()
    if a.write is not None:
        return write(REPO, tuple(a.write))
    if a.dossier:
        print(dossier(model().pages[a.dossier], REPO))
        return 0
    if a.list:
        m = model()
        for group, title, _d in GROUPS:
            members = sorted((p for p in m.pages.values() if p.group == group), key=lambda p: p.order)
            print(f"{title}: {len(members)} pages, {sum(len(p.rules) for p in members)} rules")
            for p in members:
                old = ", ".join(q.key for q in counterparts(p, REPO))
                print(f"  {len(p.rules):4} {p.key}" + (f"  (1985: {old})" if old else ""))
        return 0
    out = self_test() if a.self_test else findings()
    for f in out:
        print(f"RED  {f}")
    print(f"=== REF LANGUAGE{' SELF-TEST' if a.self_test else ''}: {'RED' if out else 'GREEN'} ({len(out)} finding(s)) ===")
    return 1 if out else 0


if __name__ == "__main__":
    sys.exit(main())
