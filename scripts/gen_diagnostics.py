#!/usr/bin/env python3
"""gen_diagnostics.py — THE DIAGNOSTIC DESCRIPTORS, GENERATED FROM THEIR ROWS (DESIGN-architecture-review section 8.3 (2)).

    python scripts/gen_diagnostics.py --write       # regenerate the C# from src/WiseOwl.Cobol.Editions/Diagnostics/Rows/
    python scripts/gen_diagnostics.py --check       # the gate audit: the rows are valid and the C# is what they yield
    python scripts/gen_diagnostics.py --doc FILE    # render the diagnostics reference (docs/DIAGNOSTICS.md, a rendered view)

Its cases are scripts/selftests/gen_diagnostics/.

THE ROWS. One JSON file for each diagnostic, `Rows/<class>/<field>.json`, so two branches that add a diagnostic edit no
common source. The directory is the generated class the row lands in and the file name its field, the name the callers use:

    DiagnosticCatalog      the diagnostics of the compiler (`COL_CATALOG`)
    DiagnosticDescriptors  the front end's: parser hints, COPY errors, the parse-layer twins (`COL_FRONTEND`)
    EditionCodes           the four codes of the edition gate (`COL_CODES`)

A row takes its code from exactly ONE of `code` (its own), `family` (a code several rows share by design) and `twinOf`
(`<class>.<field>`, the row whose code it repeats), so a code is written once in the tree. A text is a string, or a list of
strings that are joined with nothing between them; a list element `${Name}` is a quotation of `tables.json`, or a constant
`${Class.Name}` of WiseOwl.Cobol.Editions, which the C# names and the reference prints. `doc` is the field's XML summary and
`comment` what a maintainer needs beside the row: lists of lines.

A catalog row's `arms` are the messages its sites report, each `{name, template, citations}`, generated as `DiagnosticArms.<row>.<name>`
(a `DiagnosticArm`, whose C# comment defines the holes of a template). A citation holds the four slots of `EditionInfo.Cite`, every one
written: a text of that edition, which may hold a hole for a value as the template does and is empty where the edition's message has
nothing there. `y1985` null is the rule the lineage derives from `later`, and `y2002` or `y2014` null says that the edition prints what
`EditionInfo.Choose` reads next. The rules a row's arms cite at COBOL-2023 are its diagnostic's citation, so its `citation` column holds only
what no arm states (a rule a site supplies as a value, an annex item) and is left out where that is nothing. `scripts/spec/rule_chains.py` and `edition_cite_sites.py` judge the slots with the calls that cite by edition.

`Rows/tables.json` holds what rows share: `families`, `suppressKeys`, `no1985Reasons` and `quotations`, each emitted as a
constant; the summary of each class (`catalogs`); and the `retired` codes, with the reason: a code that a released compiler
reported keeps its meaning for ever, so no row may take one.

THE OUTPUT is committed, as every generated source that the build compiles is. DiagnosticCatalog is one partial class in a
file for each band, the part of the standard whose rule the diagnostic enforces (`BANDS`, read from the row's citations).
"""
from __future__ import annotations

import argparse
import json
import re
import sys
from collections.abc import Iterable, Iterator, Mapping
from pathlib import Path
from typing import Any, NamedTuple

from standard_streams import ensure_utf8

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "scripts" / "spec"))
import citation  # noqa: E402  (the one citation parser and writer)

EDITIONS = "src/WiseOwl.Cobol.Editions"
ROWS = f"{EDITIONS}/Diagnostics/Rows"
VERDICT = "=== DIAGNOSTIC ROWS: "

CATALOG, FRONTEND, CODES, ARMS = "DiagnosticCatalog", "DiagnosticDescriptors", "EditionCodes", "DiagnosticArms"
COL_CODE = ("code", "family", "twinOf")
COL_TEXT = ("doc", "comment")
#: The columns of a row that are arguments of `DiagnosticDescriptor`'s optional parameters, in the order they are written.
COL_OPTIONAL = ("annex", "no1985Rule", "no1985Reason", "title1985", "rule1985", "title2002", "title2014")
COL_CATALOG = ("name", *COL_CODE, "id", "severity", "title", "citation", "suppressKey", *COL_OPTIONAL, *COL_TEXT, "arms")
COL_ARM = ("name", "template", "citations")
SLOTS = ("y1985", "later", "y2002", "y2014")
COL_FRONTEND = ("name", *COL_CODE, "template", *COL_TEXT)
COL_CODES = ("name", "code", *COL_TEXT)
COLUMNS: Mapping[str, tuple[str, ...]] = {CATALOG: COL_CATALOG, FRONTEND: COL_FRONTEND, CODES: COL_CODES}
REQUIRED: Mapping[str, tuple[str, ...]] = {
    CATALOG: ("name", "id", "severity", "title"), FRONTEND: ("name", "template"), CODES: ("name", "code")}
TABLES: Mapping[str, tuple[str, ...]] = {
    "catalogs": ("name", "doc"), "families": ("name", "code", "doc"), "suppressKeys": ("name", "key", "doc"),
    "no1985Reasons": ("name", "reason"), "quotations": ("name", "text", "doc"), "retired": ("code", "id", "reason")}
SEVERITIES = {"error": "Error", "warning": "Warning"}
ANNEXES = ("A3", "A4")

CODE = re.compile(r"COBOL\d{4}")
NAME = re.compile(r"[A-Z][A-Za-z0-9]*")
ID = re.compile(r"[a-z0-9]+(?:-[a-z0-9]+)*")
#: A hole of an arm's template: a value of the site, or a citation, bare (`cite`) or with its standard named (`rule`).
HOLE = re.compile(r"\{(rule|cite|)(\d+)\}")
REFERENCE = re.compile(r"\$\{([A-Za-z0-9.]+)\}")
#: A clause that a citation names of COBOL-2002 or a later edition, whose clauses the bands are (`§2023:13.18.60.3`).
CLAUSE = re.compile(r"§20\d\d:([0-9A-Z]+(?:\.\d+)*)")
#: What stands between the parts of a written citation.
WRITTEN_PARTS = re.compile(r" / | · |; |, (?=§)")
#: The parts of the standard a band is one of: the first entry whose clause the first clause the row cites is or lies in. A row that
#: cites none of them (an annex, a rule of 1985 alone, a limit of this compiler) is General.
BANDS: tuple[tuple[str, str], ...] = (
    ("13.18", "DataClauses"), ("14.9", "Statements"), ("7", "CompilerDirecting"), ("8", "LanguageFundamentals"),
    ("11", "IdentificationDivision"), ("12", "EnvironmentDivision"), ("13", "DataDivision"), ("14", "ProcedureDivision"),
    ("15", "IntrinsicFunctions"))
GENERAL = "General"

Row = Mapping[str, Any]
HEADER = """// <auto-generated>
// Generated by scripts/gen_diagnostics.py from Diagnostics/Rows/ of WiseOwl.Cobol.Editions: edit the row and re-run it with --write.
// </auto-generated>
#nullable enable
"""


class Rows(NamedTuple):
    """The rows of each class, in the order they are written, and the shared tables."""
    classes: Mapping[str, tuple[Row, ...]]
    tables: Mapping[str, tuple[Row, ...]]


class Invalid(Exception):
    """The rows break a rule of their schema: one finding a line."""


def pieces(text: str | list[str]) -> list[str]:
    return [text] if isinstance(text, str) else list(text)


def owner_constant(root: Path, reference: str) -> str:
    """The value of the public string constant `Class.Name` of WiseOwl.Cobol.Editions, which has a file of its class's name."""
    cls, _, name = reference.partition(".")
    path = root / EDITIONS / f"{cls}.cs"
    source = path.read_text(encoding="utf-8") if path.is_file() else ""
    found = re.search(rf"public const string {re.escape(name)}\s*=\s*((?:\s*\+?\s*\"(?:[^\"\\]|\\.)*\")+)\s*;", source)
    if not found:
        raise Invalid(f"${{{reference}}}: {EDITIONS}/{cls}.cs holds no public string constant {name} made of literals")
    return "".join(json.loads(literal) for literal in re.findall(r'"(?:[^"\\]|\\.)*"', found[1]))


class Resolver:
    """The value of a row's text, and the code a row reports."""

    def __init__(self, rows: Rows, root: Path) -> None:
        self._root = root
        self._quotations = {q["name"]: "".join(pieces(q["text"])) for q in rows.tables["quotations"]}
        self._families = {f["name"]: f["code"] for f in rows.tables["families"]}
        self._rows = {f"{cls}.{r['name']}": r for cls, members in rows.classes.items() for r in members}

    def text(self, value: str | list[str]) -> str:
        return "".join(self._piece(p) for p in pieces(value))

    def _piece(self, piece: str) -> str:
        reference = REFERENCE.fullmatch(piece)
        if not reference:
            return piece
        name = reference[1]
        if "." in name:
            return owner_constant(self._root, name)
        if name not in self._quotations:
            raise Invalid(f"${{{name}}} is no quotation of tables.json")
        return self._quotations[name]

    def code(self, row: Row) -> str:
        if "family" in row:
            if row["family"] not in self._families:
                raise Invalid(f"family '{row['family']}' is no entry of tables.json")
            return self._families[row["family"]]
        if "twinOf" in row:
            twin = self._rows.get(row["twinOf"])
            if twin is None:
                raise Invalid(f"twinOf '{row['twinOf']}' names no row")
            if "twinOf" in twin and twin["twinOf"].partition(".")[0] != CODES:
                raise Invalid(f"twinOf '{row['twinOf']}' is itself a twin: name the row that owns the code")
            return self.code(twin)
        return row["code"]


# ── reading and judging ─────────────────────────────────────────────────────────────────────────────────────────────────

def read(root: Path) -> Rows:
    base = root / ROWS
    tables = json.loads((base / "tables.json").read_text(encoding="utf-8"))
    found = [f"tables.json: '{t}' is no table" for t in tables if t not in TABLES]
    found += [f"tables.json: the table '{t}' is missing" for t in TABLES if t not in tables]
    classes: dict[str, tuple[Row, ...]] = {}
    for directory in sorted(p.name for p in base.iterdir() if p.is_dir()):
        if directory not in COLUMNS:
            found.append(f"{directory}/: no generated class has this name")
            continue
        members = []
        for path in sorted((base / directory).iterdir(), key=lambda p: p.name):
            row = json.loads(path.read_text(encoding="utf-8"))
            if path.name != f"{row.get('name')}.json":
                found.append(f"{directory}/{path.name}: the file is not named for its row, '{row.get('name')}'")
            members.append(row)
        classes[directory] = tuple(members)
    found += [f"{cls}/ is missing" for cls in COLUMNS if cls not in classes]
    if found:
        raise Invalid("\n".join(found))
    return Rows(classes, {name: tuple(entries) for name, entries in tables.items()})


def _shape(where: str, entry: Row, allowed: Iterable[str], required: Iterable[str]) -> Iterator[str]:
    allowed = tuple(allowed)
    yield from (f"{where}: '{k}' is no column" for k in entry if k not in allowed)
    yield from (f"{where}: '{k}' is missing or empty" for k in required if not entry.get(k))
    for key, value in entry.items():
        if key == "arms":
            continue        # a list of records, which `_arm_findings` judges
        if not (isinstance(value, str) or isinstance(value, list) and value and all(isinstance(v, str) for v in value)):
            yield f"{where}: '{key}' is neither a string nor a list of strings"


def _printed_at(citation: Row, year: int) -> str:
    """The slot `EditionInfo.Choose` prints at COBOL-2002 or COBOL-2014."""
    slots = (citation["y2014"] if year == 2014 else None, citation["y2002"], citation["later"])
    return next(s for s in slots if s is not None)


def _arm_findings(where: str, row: Row, resolver: Resolver) -> Iterator[str]:
    """The rules of a row's arms: each has its columns and a name of its own, and its template has a hole for each citation and for each
    value, counted from 0."""
    arms = row["arms"]
    if not isinstance(arms, list) or not arms or not all(isinstance(a, dict) and set(a) == set(COL_ARM) for a in arms):
        yield f"{where}: arms is a list of records of {', '.join(COL_ARM)}"
        return
    seen = {row["name"]}   # the C# class of the arms, whose name no member may have
    for arm in arms:
        here = f"{where} arm {arm['name']}"
        if not NAME.fullmatch(arm["name"]) or arm["name"] in seen:
            yield f"{here}: the name is no C# identifier in PascalCase of its own"
        seen.add(arm["name"])
        citations = arm["citations"]
        if not isinstance(citations, list) or not all(isinstance(c, dict) and set(c) == set(SLOTS) and isinstance(c["later"], str)
                                                      and all(v is None or isinstance(v, str) for v in c.values()) and any(c.values()) for c in citations):
            yield f"{here}: a citation is the four slots {', '.join(SLOTS)}, each a text or null, one of them not empty, and later no null"
            continue
        for citation in citations:
            for year in (2002, 2014):
                if any(f"§{year}:" in (v or "") for v in citation.values()) and f"§{year}:" not in _printed_at(citation, year):
                    yield f"{here}: it cites a rule of §{year} that COBOL-{year} never prints: write it as y{year}"
        try:
            slots = "\0".join(s for c in citations for s in c.values() if s).replace("{{", "").replace("}}", "")
            text = resolver.text(arm["template"]).replace("{{", "").replace("}}", "")
        except Invalid as e:
            yield f"{here}: template: {e}"
            continue
        if re.search(r"[{}]", HOLE.sub("", text + slots)):
            yield f"{here}: a brace of the text is neither a hole nor doubled"
        if any(kind for kind, _ in HOLE.findall(slots)):
            yield f"{here}: a slot of a citation has a hole for a citation"
        holes = HOLE.findall(text + slots)
        values, cited = ({int(n) for kind, n in holes if bool(kind) is citing} for citing in (False, True))
        if values != set(range(len(values))):
            yield f"{here}: the values' holes are not counted from 0"
        if cited != set(range(len(citations))):
            yield f"{here}: the citations' holes are not one for each citation, counted from 0"


def _rules(text: str) -> list[str]:
    """The citations of `text`, each in its one spelling, a rule chain's among them."""
    return [citation.render(c) for first in citation.scan(text) if not first.error for c in (first, *citation.chain(text, first))]


def _number(designator: str) -> list[tuple[int, str]]:
    """The order of `SR2`, `SR10` and `SR10a`."""
    return [(int(digits or 0), text) for text, digits in re.findall(r"(\D+|^)(\d*)", designator)]


def stated(row: Row) -> dict[str, list[str]]:
    """The rules the arms of `row` cite at COBOL-2023, or at the last edition that prints the citation: by clause, in the arms' order,
    and the rules of a clause by number."""
    out: dict[str, list[str]] = {}
    for arm in row.get("arms", ()):
        for slots in arm["citations"]:
            for rule in _rules(slots["later"] or slots["y2014"] or slots["y2002"] or slots["y1985"]):
                clause, _, designator = rule.partition(" ")
                named = out.setdefault(clause, [])
                if designator and designator not in named:
                    named.append(designator)
    return {clause: sorted(named, key=_number) for clause, named in out.items()}


def _restated(row: Row, resolver: Resolver) -> Iterator[str]:
    """Each part of the written citation that the arms state."""
    rules = stated(row)
    for part in WRITTEN_PARTS.split(resolver.text(row.get("citation", ""))):
        cited = [rule.partition(" ") for rule in _rules(part)]
        if cited and all(clause in rules and (not designator or designator in rules[clause]) for clause, _, designator in cited):
            yield part


def iso_section(row: Row) -> str | list[str]:
    """`DiagnosticDescriptor.IsoSection`: what the arms cite, and after it what the row writes beside them."""
    cited = [f"{clause} {', '.join(designators)}".rstrip() for clause, designators in stated(row).items()]
    written = row.get("citation", [])
    if not cited:
        return written
    said = ("" if cited[0].startswith("§1985:") else "ISO ") + " / ".join(cited)
    if not written:
        return said
    first, *rest = [written] if isinstance(written, str) else written
    return [said, f" / {first.removeprefix('ISO ')}", *rest]


def arm_citations(rows: Rows) -> Iterator[tuple[str, Row]]:
    """Each citation of each arm, with where it is written."""
    for row in rows.classes[CATALOG]:
        for arm in row.get("arms", ()):
            for citation in arm["citations"]:
                yield f"{ROWS}/{CATALOG}/{row['name']}.json", citation


def findings(rows: Rows, root: Path) -> list[str]:
    """Every rule of the schema that a row breaks."""
    out: list[str] = []
    for table, columns in TABLES.items():
        for entry in rows.tables[table]:
            out += _shape(f"tables.json {table} '{entry.get('name', entry.get('code'))}'", entry, columns, columns)
    for cls, members in rows.classes.items():
        for row in members:
            where = f"{cls}/{row.get('name')}"
            out += _shape(where, row, COLUMNS[cls], REQUIRED[cls])
            if sum(c in row for c in COL_CODE) != 1:
                out.append(f"{where}: one of {', '.join(COL_CODE)} says its code, and only one")
    if out:
        return out   # a rule below reads the columns these are about

    names = {t: {e["name"] for e in rows.tables[t]} for t in ("suppressKeys", "no1985Reasons")}
    resolver = Resolver(rows, root)
    retired_codes, retired_ids = ({e[k] for e in rows.tables["retired"]} for k in ("code", "id"))
    owned: dict[str, str] = {}
    ids: dict[str, str] = {}
    for family in rows.tables["families"]:
        owned[family["code"]] = f"the family {family['name']}"
    for cls, members in rows.classes.items():
        for row in members:
            where = f"{cls}/{row['name']}"
            if not NAME.fullmatch(row["name"]):
                out.append(f"{where}: the name is no C# identifier in PascalCase")
            if "code" in row:
                if not CODE.fullmatch(row["code"]):
                    out.append(f"{where}: '{row['code']}' is no diagnostic code")
                if row["code"] in owned:
                    out.append(f"{where}: {row['code']} is the code of {owned[row['code']]}; share it with twinOf or family")
                if row["code"] in retired_codes:
                    out.append(f"{where}: {row['code']} is retired and never allocated again")
                owned.setdefault(row["code"], where)
            for column in ("title", "citation", "template", "no1985Rule", "title1985", "rule1985", "title2002", "title2014"):
                if column in row:
                    try:
                        resolver.text(row[column])
                    except Invalid as e:
                        out.append(f"{where}: {column}: {e}")
            try:
                resolver.code(row)
            except Invalid as e:
                out.append(f"{where}: {e}")
            if cls != CATALOG:
                continue
            if "arms" in row:
                wrong = list(_arm_findings(where, row, resolver))
                out += wrong or [f"{where}: its arms state '{part}' of its citation: write there only what no arm states"
                                 for part in _restated(row, resolver)]
            else:
                wrong = []
            if not wrong and not iso_section(row):
                out.append(f"{where}: neither its citation nor an arm says what rule it enforces")
            if not ID.fullmatch(row["id"]):
                out.append(f"{where}: the id '{row['id']}' is not in kebab-case")
            if row["id"] in ids:
                out.append(f"{where}: the id '{row['id']}' is {ids[row['id']]}'s")
            if row["id"] in retired_ids:
                out.append(f"{where}: the id '{row['id']}' is retired and never allocated again")
            ids.setdefault(row["id"], where)
            if row["severity"] not in SEVERITIES:
                out.append(f"{where}: the severity '{row['severity']}' is not one of {', '.join(SEVERITIES)}")
            if "annex" in row and row["annex"] not in ANNEXES:
                out.append(f"{where}: the annex '{row['annex']}' is not one of {', '.join(ANNEXES)}")
            if sum(k in row for k in ("no1985Rule", "no1985Reason", "rule1985")) > 1:
                out.append(f"{where}: rule1985, no1985Rule and no1985Reason are alternatives")
            for column, table in (("suppressKey", "suppressKeys"), ("no1985Reason", "no1985Reasons")):
                if column in row and row[column] not in names[table]:
                    out.append(f"{where}: {column} '{row[column]}' is no entry of tables.json {table}")
    return out


# ── rendering ───────────────────────────────────────────────────────────────────────────────────────────────────────────

def literal(text: str) -> str:
    return '"' + text.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n").replace("\t", "\\t") + '"'


def expression(value: str | list[str], indent: str) -> str:
    """The C# expression of a text: one literal or constant for each piece, a line for each."""
    said = [m[1] if (m := REFERENCE.fullmatch(p)) else literal(p) for p in pieces(value)]
    return f"\n{indent}+ ".join(said)


def _doc(row: Row) -> list[str]:
    if "doc" not in row:
        return []
    lines = pieces(row["doc"])
    return [f"    /// {'<summary>' if i == 0 else ''}{ln}{'</summary>' if i == len(lines) - 1 else ''}".rstrip() for i, ln in enumerate(lines)]


def _comment(row: Row) -> list[str]:
    return [f"    // {ln}".rstrip() for ln in pieces(row["comment"])] if "comment" in row else []


def _code(row: Row, qualify: str = "") -> str:
    if "code" in row:
        return literal(row["code"])
    if "family" in row:
        return row["family"]
    return row["twinOf"] if row["twinOf"].startswith(CODES + ".") else f"{qualify}{row['twinOf']}.Code"


def catalog_field(row: Row) -> str:
    pad = "        "
    arguments = [expression(row["title"], pad), expression(iso_section(row), pad)]
    if "suppressKey" in row:
        arguments.append(row["suppressKey"])
    for column in COL_OPTIONAL:
        if column not in row:
            continue
        if column == "annex":
            arguments.append(f"Annex: DeclinedAnnex.{row[column]}")
        elif column == "no1985Reason":
            arguments.append(f"No1985Rule: {row[column]}")
        else:
            arguments.append(f"{column[0].upper()}{column[1:]}: {expression(row[column], pad)}")
    head = f"{_code(row)}, {literal(row['id'])}, DiagnosticSeverity.{SEVERITIES[row['severity']]},"
    return "\n".join([*_comment(row), *_doc(row), f"    public static readonly DiagnosticDescriptor {row['name']} = new(",
                      f"{pad}{head}", pad + f",\n{pad}".join(arguments) + ");"])


def arms_class(row: Row) -> str:
    """The class of a row's arms."""
    pad = " " * 12
    arms = []
    for arm in row["arms"]:
        slots = (", ".join("null" if c[s] is None else literal(c[s]) for s in SLOTS) for c in arm["citations"])
        said = "".join(f",\n{pad}new ArmCitation({s})" for s in slots)
        arms.append(f"        public static readonly DiagnosticArm {arm['name']} = new({CATALOG}.{row['name']},\n"
                    f"{pad}{expression(arm['template'], pad)}{said});")
    return "\n".join([f"    /// <summary>The messages of <see cref=\"{CATALOG}.{row['name']}\"/>.</summary>", f"    public static class {row['name']}",
                      "    {", "\n\n".join(arms), "    }"])


def band(row: Row, resolver: Resolver) -> str:
    cited = CLAUSE.search(resolver.text(iso_section(row)))
    clause = cited[1] if cited else ""
    return next((name for prefix, name in BANDS if clause == prefix or clause.startswith(prefix + ".")), GENERAL)


def _constant(access: str, name: str, value: str | list[str], doc: Row) -> str:
    return "\n".join([*_doc(doc), f"    {access} const string {name} =", f"        {expression(value, '        ')};"])


def _class(rows: Rows, name: str, kind: str, body: Iterable[str], documented: bool = True) -> str:
    doc = next((c["doc"] for c in rows.tables["catalogs"] if c["name"] == name), None)
    if doc is None:
        raise Invalid(f"tables.json catalogs has no summary for {name}")
    lines = [f"/// {ln}" for ln in pieces(doc)] if documented else []
    return "\n".join([*lines, f"public static {kind} {name}", "{", "\n\n".join(body), "}"]) + "\n"


def _all(ordered: Iterable[Row], order: str) -> str:
    """The list of every descriptor. It is made at its first use, never by a static initializer: a partial class runs the
    initializers of its files in the order the compiler is given the files (C# section 15.5.6.2)."""
    return "\n".join([
        f"    /// <summary>Every descriptor of the class, {order}.</summary>",
        "    public static IReadOnlyList<DiagnosticDescriptor> All => AllDescriptors.Value;", "",
        "    // Made at its first use: an initializer here could read the descriptors of another file of the class before they are assigned",
        "    // (C# section 15.5.6.2).",
        "    private static readonly Lazy<IReadOnlyList<DiagnosticDescriptor>> AllDescriptors = new(ListAll);", "",
        "    private static IReadOnlyList<DiagnosticDescriptor> ListAll() =>", "    [",
        *(f"        {r['name']}," for r in ordered), "    ];"])


def render(rows: Rows, root: Path) -> dict[str, str]:
    """Each generated file, by its repository path."""
    resolver = Resolver(rows, root)
    catalog = sorted(rows.classes[CATALOG], key=lambda r: (resolver.code(r), r["id"]))
    front = sorted(rows.classes[FRONTEND], key=lambda r: r["name"])
    codes = sorted(rows.classes[CODES], key=lambda r: r["code"])
    space = "namespace WiseOwl.Cobol.Editions.Diagnostics;\n\n"
    tables = rows.tables
    shared = [
        *(_constant("private", f["name"], f["code"], f) for f in tables["families"]),
        *(_constant("public", k["name"], k["key"], k) for k in tables["suppressKeys"]),
        *(_constant("private", q["name"], q["text"], q) for q in tables["quotations"]),
        *(_constant("private", r["name"], r["reason"],
                    {"doc": "Why the 1985 standard has no counterpart of a rule (<see cref=\"DiagnosticDescriptor.No1985Rule\"/>)."})
          for r in tables["no1985Reasons"]),
        _all(catalog, "by code and then by id")]
    out = {f"{EDITIONS}/Diagnostics/{CATALOG}.g.cs": HEADER + space + _class(rows, CATALOG, "partial class", shared)}
    for name in dict.fromkeys([*(b for _, b in BANDS), GENERAL]):
        members = [r for r in catalog if band(r, resolver) == name]
        if members:
            out[f"{EDITIONS}/Diagnostics/{CATALOG}.{name}.g.cs"] = HEADER + space + _class(
                rows, CATALOG, "partial class", map(catalog_field, members), documented=False)
    for name in dict.fromkeys([*(b for _, b in BANDS), GENERAL]):
        stated = [r for r in catalog if "arms" in r and band(r, resolver) == name]
        if stated:
            first = not any(f"/{ARMS}." in path for path in out)
            out[f"{EDITIONS}/Diagnostics/{ARMS}.{name}.g.cs"] = HEADER + space + _class(
                rows, ARMS, "partial class", map(arms_class, stated), documented=first)
    out[f"{EDITIONS}/{CODES}.g.cs"] = HEADER + "namespace WiseOwl.Cobol.Editions;\n\n" + _class(
        rows, CODES, "class", ("\n".join([*_comment(r), *_doc(r), f"    public const string {r['name']} = {literal(r['code'])};"]) for r in codes))
    out[f"src/WiseOwl.Cobol.Frontend/Diagnostics/{FRONTEND}.g.cs"] = (
        HEADER + "namespace WiseOwl.Cobol.Frontend.Diagnostics;\n\n" + _class(rows, FRONTEND, "class", [
            *("\n".join([*_comment(r), *_doc(r), f"    public static readonly DiagnosticDescriptor {r['name']} = new(",
                         f"        {_code(r, 'WiseOwl.Cobol.Editions.Diagnostics.')},",
                         f"        {expression(r['template'], '        ')});"]) for r in front),
            _all(front, "by name")]))
    return out


def reference(rows: Rows, root: Path) -> str:
    """docs/DIAGNOSTICS.md: one table row for each diagnostic of the catalog."""
    resolver = Resolver(rows, root)
    keys = {k["name"]: k["key"] for k in rows.tables["suppressKeys"]}

    def cell(text: str) -> str:
        return text.replace("|", "\\|").replace("\n", " ")

    lines = ["# Wise Owl COBOL diagnostics", "",
             f"> **Rendered view** of `{ROWS}/{CATALOG}/`, gitignored, never committed or edited.",
             "> Render: `python scripts/rendered_views.py diagnostics`.", "",
             "A **code** is what the compiler prints. Two codes are families that several diagnostics share, so the **id** is the",
             "identity: it is unique and survives a renumbering. `cobol --suppress <code|id|key>` mutes every WARNING that a name",
             "names; an error is never muted (kb/Work PB2652).", "",
             "| Code | Id | Severity | ISO § | Suppress key | Title |", "| --- | --- | --- | --- | --- | --- |"]
    for row in sorted(rows.classes[CATALOG], key=lambda r: (resolver.code(r), r["id"])):
        code = resolver.code(row)
        cells = (code, row["id"], SEVERITIES[row["severity"]], resolver.text(iso_section(row)),
                 keys[row["suppressKey"]] if "suppressKey" in row else code, resolver.text(row["title"]))
        lines.append("| " + " | ".join(map(cell, cells)) + " |")
    return "\n".join(lines) + "\n"


# ── the command ─────────────────────────────────────────────────────────────────────────────────────────────────────────

def load(root: Path) -> Rows:
    rows = read(root)
    if found := findings(rows, root):
        raise Invalid("\n".join(found))
    return rows


def generated(root: Path) -> set[str]:
    """Every generated file the tree holds, by its repository path: one that no row yields is left over."""
    return {p.relative_to(root).as_posix() for pattern in (f"{EDITIONS}/Diagnostics/{CATALOG}*.g.cs", f"{EDITIONS}/Diagnostics/{ARMS}*.g.cs", f"{EDITIONS}/{CODES}.g.cs",
                                                           f"src/WiseOwl.Cobol.Frontend/Diagnostics/{FRONTEND}*.g.cs") for p in root.glob(pattern)}


def stale(root: Path, files: Mapping[str, str]) -> list[str]:
    out = [f"{path} is not what the rows yield" for path, text in files.items()
           if not (root / path).is_file() or (root / path).read_bytes() != text.encode("utf-8")]
    return out + [f"{path} is generated from no row" for path in sorted(generated(root) - set(files))]


def main(argv: list[str]) -> int:
    parser = argparse.ArgumentParser(description=(__doc__ or "").split("\n\n")[0])
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--write", action="store_true", help="regenerate the C#")
    mode.add_argument("--check", action="store_true", help="the rows are valid and the C# is what they yield")
    mode.add_argument("--doc", metavar="FILE", help="render the diagnostics reference")
    options = parser.parse_args(argv)
    try:
        rows = load(REPO)
        files = render(rows, REPO)
        body = reference(rows, REPO)
    except Invalid as e:
        found = str(e).splitlines()
        print("\n".join(found))
        print(f"{VERDICT}{len(found)} finding(s) ===")
        return 1
    if options.doc:
        import rendered_views  # noqa: PLC0415  (the one writer of a view)
        refused = rendered_views.write_rendered(REPO / options.doc, body)
        if refused:
            print(refused)
        return 1 if refused else 0
    if options.write:
        for path in generated(REPO) - set(files):
            (REPO / path).unlink()
        for path, text in files.items():
            (REPO / path).write_text(text, encoding="utf-8", newline="\n")
        print(f"wrote {len(files)} files from {sum(map(len, rows.classes.values()))} rows")
        return 0
    found = stale(REPO, files)
    print("\n".join(found + (["regenerate: python scripts/gen_diagnostics.py --write"] if found else [])))
    print(f"{VERDICT}{f'{len(found)} finding(s)' if found else 'GREEN'} ({sum(map(len, rows.classes.values()))} rows) ===")
    return 1 if found else 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main(sys.argv[1:]))
