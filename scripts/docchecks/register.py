"""docchecks/register.py — docs/CONFORMANCE.md's registers (§2 Annex A.3, §5 Annex A.4, §7 Annex A.1, §8 derivations, §10
and §11 the 2002 Annexes B.1 and B.3, §12 to §14 the 2014 Annexes A.1, A.3 and A.4),
the README that summarizes them, and the conformance suite's profile.

Four Unit tests and one Conformance test read these registers as Markdown (AnnexA3RegisterDriftTests,
ReadmeDeclinedSummaryDriftTests, ConformanceSuiteProfileDriftTests, DeclinedFacilityAnnexDriftTests, and the
ConformanceRegister reader the inventory tests share). No compiler test opens a Markdown file now: the checks that are
about the documents alone live here, and the rows the compiler tests need are the EXTRACT
`tests/version-matrix/conformance-register.json`, written from the Markdown by `doc_audits.py --write-register` and held
fresh by `register_extract_fresh` (a stale extract is a finding), so a change to a register row reaches the tests that
depend on it and a change to the prose around it does not.
"""
from __future__ import annotations

import importlib.util
import json
import re
from pathlib import Path

from . import common  # first: it puts scripts/spec on sys.path
from .common import Check, need

import conformance_source  # noqa: E402
import inventory_schema as schema  # noqa: E402
from conformance_source import Conformance  # noqa: E402

EXTRACT_PATH = schema.REGISTER_EXTRACT_REL
PROFILE_PATH = "conformance-suite/profiles/wiseowl.json"
#: The one name of each element of 2002's B.3 and 2014's A.3 and A.4: its 2023 name, or its construct row (`older_names`).
ELEMENTS_PATH = "conformance-suite/harness/requires.py"
#: The registers of those lists: §11, §13 and §14 (§10 and §12 are the implementor-defined elements).
ELEMENT_ANNEXES = tuple(a for a in conformance_source.OLDER_ANNEXES if a.shares != conformance_source.A1_SECTION)
EDITIONS = ["85", "2002", "2014", "2023"]
CODE = re.compile(r"COBOL[0-9]{4}")
#: An unresolved citation: a clause path whose last component is the literal `x` standing in for the part nobody derived.
PLACEHOLDER = re.compile(r"[0-9]\.x(?![0-9A-Za-z])", re.IGNORECASE)
#: The README names each item by its number (`A.3 items 1, 28 and 33`), so a range names only its first.
A3_REFERENCE = re.compile(r"A\.3 items? (?P<list>[0-9]+(?:(?:,| and) [0-9]+)*)")
A3_ITEM = re.compile(r"[0-9]+")
A4_REFERENCE = re.compile(r"A\.4\.[0-9]+")
#: Annex A.3 lists 46 numbered items (ISO Annex A.3), and §2 documents every one (§2023:4.2.6).
A3_ITEMS = range(1, 47)
#: The characters of a §7 determination the extract keeps. The C# selector (`DerivedVerdictDriftTests`, `said.StartsWith(p)`)
#: reads this lead while the Python engine (`inventory_schema.DerivedSelector`) reads the whole determination, so a schema
#: `determination-prefix` longer than the lead would leave the C# half testing nothing, with no failure:
#: `lead_covers_schema_prefixes` fails the audit instead. The test files' own `StartsWith` literals bind the
#: same way and fail in their own test.
LEAD_LENGTH = 64


def a3_rows(conformance: Conformance) -> list[dict[str, str]]:
    """§2's table, one row an A.3 item: its key (`DOC-A.3-<n>`), the item's number, the element, the § citation, the disposition and
    the note. The section ends at the next heading, so a pipe table elsewhere is never mistaken for the register."""
    return conformance.a3_dispositions()


def a4_rows(conformance: Conformance) -> list[dict[str, str]]:
    """§5's rows: the module's clause and its disposition."""
    return conformance.a4_dispositions()


def codes_under(conformance: Conformance, number: str) -> list[str]:
    return sorted(set(CODE.findall(conformance.body_of(number))))


def is_claimed(disposition: str) -> bool:
    return disposition.lstrip("* ").startswith("Claimed")


def claims_support(disposition: str) -> bool:
    d = disposition.lstrip("* ")
    return d.startswith("Claimed") or d.startswith("Partial")


# ── the extract the compiler tests read ───────────────────────────────────────────────────────────────────────────

def build_extract(conformance: Conformance, derivation_heading: str) -> dict:
    """The register rows as data: §2, §5, §7 (the A.1 determinations), the older editions' annex registers (§10 to §14), the keys of
    sections 3 and 3.1 (the determinations) and §8 (the signed derivations), and the
    diagnostic codes §2 and §5 name. The rows stand in natural key order whatever order the document holds them in, so
    the extract is order-stable: the document's own order is `conformance_source.check`'s to hold."""
    return {
        "comment": "GENERATED from docs/CONFORMANCE.md by `python scripts/doc_audits.py --write-register`; held fresh by "
                   "the DOC AUDITS gate audit. Do not edit: edit the register and regenerate (kb/Work PB4453). annexA1 "
                   f"carries each §7 row's key and the first {LEAD_LENGTH} characters of its determination, enough for "
                   "every schema determination-prefix; the prose behind it is not data and is not here. determinations "
                   "carries the key of each section 3 and 3.1 determination (D-<NAME>), which a derivation of the "
                   "unfalsifiable-under-determination arm names (kb/Work PB5831). olderAnnexes carries each row of an "
                   "older edition's annex register (§10 to §14): its key (the rule-id it determines), its section, the keys "
                   "it shares and its entry's lead. postures carries the anchor key of each §2 and §5 disposition: a 2023 "
                   "Annex A.3 item (DOC-A.3-<n>), an Annex A.4 module (A.4.<m>), and A.4, the whole of §5.",
        "annexA1": [{"key": r.key, "lead": schema.plain(r.determination)[:LEAD_LENGTH]}
                    for r in sorted(conformance.a1_rows(), key=lambda r: conformance_source.natural_key(r.key))],
        "olderAnnexes": [{"key": r.key, "section": annex.section, "shares": r.shared_keys(),
                          "lead": schema.plain(r.determination)[:LEAD_LENGTH]}
                         for annex in conformance_source.OLDER_ANNEXES
                         for r in sorted(conformance.annex_rows(annex), key=lambda r: conformance_source.natural_key(r.key))],
        "postures": posture_keys(conformance),
        "determinations": sorted(conformance.determinations(), key=conformance_source.natural_key),
        "derivations": [{"key": r.key, "arm": r.arm, "names": r.names, "signature": r.signature, "refuter": r.refuter}
                        for r in sorted(conformance.derivation_rows(conformance_source.number_of(derivation_heading)),
                                        key=lambda r: conformance_source.natural_key(r.key))],
        "declinedCodes": {"A3": codes_under(conformance, conformance_source.A3_SECTION),
                          "A4": codes_under(conformance, conformance_source.A4_SECTION)},
    }


def posture_keys(conformance: Conformance) -> list[str]:
    """The key each §2 and §5 disposition is anchored by (`kinds.DOC` of the inventory schema): a §2 row's own, a §5 row's module
    clause, and `A.4` for §5 as a whole, which §2023:A.4.1's sentence on the documentation is about."""
    modules = [r["clause"] for r in conformance.a4_dispositions()]
    return sorted([r["key"] for r in conformance.a3_dispositions()] + modules + (["A.4"] if modules else []),
                  key=conformance_source.natural_key)


def render_extract(extract: dict) -> str:
    return json.dumps(extract, indent=1, ensure_ascii=False) + "\n"


def _derivation_heading(root: Path) -> str:
    return schema.raw_schema(schema.Tree(root))["derivation"]["register-heading"]


def current_extract(root: Path) -> str:
    return render_extract(build_extract(conformance_source.load(root), _derivation_heading(root)))


def write_extract(root: Path) -> None:
    (root / EXTRACT_PATH).write_text(current_extract(root), encoding="utf-8", newline="\n")


def schema_prefixes(node: object) -> list[str]:
    """Every `determination-prefix` entry anywhere in the inventory schema (a selector's arm names them)."""
    if isinstance(node, dict):
        return [p for key, value in node.items()
                for p in (value if key == "determination-prefix" else schema_prefixes(value))]
    if isinstance(node, list):
        return [p for value in node for p in schema_prefixes(value)]
    return []


def prefixes_over_lead(prefixes: list[str], lead_length: int = LEAD_LENGTH) -> list[str]:
    return [f"{schema.SCHEMA_REL}: the determination-prefix '{p}' is {len(p)} characters, over the extract's LEAD_LENGTH {lead_length} "
            f"({EXTRACT_PATH} keeps only that many of each §7 determination, so the C# selector would test nothing for it): "
            "raise LEAD_LENGTH in scripts/docchecks/register.py and regenerate the extract" for p in prefixes if len(p) > lead_length]


def lead_covers_schema_prefixes(root: Path) -> list[str]:
    return prefixes_over_lead(schema_prefixes(schema.raw_schema(schema.Tree(root))))


def register_extract_fresh(root: Path) -> list[str]:
    committed = common.text(root, EXTRACT_PATH) if (root / EXTRACT_PATH).is_file() else ""
    if committed != current_extract(root):
        return [f"{EXTRACT_PATH} is out of step with {conformance_source.PATH_REL}: regenerate it with "
                "`python scripts/doc_audits.py --write-register` (the compiler tests read the extract, not the register)"]
    return []


# ── the older editions' annex registers (`conformance_source.OLDER_ANNEXES`) ───────────────────────────────────────────

def older_annex_problems(conformance: Conformance, annex: conformance_source.OlderAnnex, catalog: list[dict]) -> list[str]:
    """An older edition's annex register held to that edition's catalog and to the 2023 section it shares: each key is the
    rule-id of an item of the annex or of a list under it (one row an item: the key is the anchor `kinds.DOC.anchor-template` computes for the
    row, so a further row would anchor nothing), its Element cell cites `§<edition>:<list> item <n>` and, where the
    catalog gives the item a subject, opens with it in bold (2002's B.3 items print no header, and their catalog subject is
    the extractor's `?`), its Shares cell is `—` or names rows the shared section carries, and it states an entry."""
    prefix = f"{annex.edition}-DOC-{annex.annex}"
    items = {r["id"]: r for r in catalog
             if r.get("kind") == "DOC" and (r["section"] == annex.annex or r["section"].startswith(annex.annex + "."))}
    shared = {c[0] for c in conformance.rows(annex.shares)}
    out: list[str] = []
    seen: set[str] = set()
    for row in conformance.annex_rows(annex):
        where = f"{conformance_source.PATH_REL} §{annex.section} row {row.key}"
        if row.key not in items:
            out.append(f"{where}: the key is not the rule-id of an item of {annex.edition}'s Annex {annex.annex} "
                       f"({prefix}…, {len(items)} items in the {annex.edition} catalog)")
            continue
        if row.key in seen:
            out.append(f"{where}: a second row of the item (one row an item: the key is the row's anchor)")
        seen.add(row.key)
        subject = items[row.key].get("subject", "?")
        # The catalog cuts a subject at 120 characters; the statement prints the item's heading whole.
        if subject != "?" and items[row.key].get("text", "").startswith(subject):
            subject = items[row.key]["text"].split(".")[0]
        if subject != "?" and not row.element.startswith(f"**{subject}**"):
            out.append(f"{where}: the Element cell does not open with the item's subject **{subject}**")
        section = items[row.key]["section"]
        label = row.key[len(f"{annex.edition}-DOC-{section}-"):]
        cite = f"§{annex.edition}:{section} " + (label if label.startswith("p") else f"item {label}")
        if cite not in row.element:
            out.append(f"{where}: the Element cell does not cite {cite}")
        if not row.shares.strip():
            out.append(f"{where}: the Shares cell is empty (`—` when the row's entry is its own)")
        for key in row.shared_keys():
            if key not in shared:
                out.append(f"{where}: shares '{key}', which is no row of §{annex.shares}")
        if not row.determination.strip():
            out.append(f"{where}: no entry")
    return out


def _older_annexes(root: Path) -> list[str]:
    conformance = conformance_source.load(root)
    return [f for annex in conformance_source.OLDER_ANNEXES
            for f in older_annex_problems(conformance, annex, schema.edition(annex.edition).rules(schema.Tree(root)))]


# ── §2 shape (AnnexA3RegisterDriftTests) ──────────────────────────────────────────────────────────────────────────

def a3_covers_every_item(rows: list[dict[str, str]]) -> list[str]:
    """§2023:4.2.6: the implementor shall document every processor-dependent element, claimed or absent."""
    findings: list[str] = []
    need(findings, len(rows) >= 40, f"{conformance_source.PATH_REL} §2 parsed to only {len(rows)} row(s): the table scanner is broken")
    wanted = [conformance_source.A3_KEY + str(n) for n in A3_ITEMS]
    keys = [r["key"] for r in rows]
    missing = [k for k in wanted if k not in keys]
    need(findings, not missing, f"{conformance_source.PATH_REL} §2 has no row for {', '.join(missing)}")
    findings += [f"{conformance_source.PATH_REL} §2 row '{k}' is no item of Annex A.3 ({wanted[0]} to {wanted[-1]}, one row an item)"
                 for k in keys if k not in wanted]
    findings += [f"{conformance_source.PATH_REL} §2 has more than one row {k}" for k in sorted({k for k in keys if keys.count(k) > 1})]
    return findings


def a3_cites_resolved_clauses(rows: list[dict[str, str]]) -> list[str]:
    return [f"{conformance_source.PATH_REL} §2 row {r['key']} ({r['element']}) cites '{r['section']}', an unresolved clause "
            "placeholder: derive the clause from specs/ISO_COBOL_2023.md and validate it with `python scripts/spec/cite.py "
            "--check`" for r in rows if PLACEHOLDER.search(r["section"])]


def a3_codes_are_emitted(rows: list[dict[str, str]], emitted: set[str]) -> list[str]:
    """Every COBOL#### §2 names is a code some source file spells (a row that cites a diagnostic tells the reader how to
    OBSERVE the disposition, so a stale code turns an observable claim into an unobservable one)."""
    findings: list[str] = []
    need(findings, len(emitted) >= 200, f"only {len(emitted)} diagnostic code(s) found in src/: the source scan is broken")
    cited = [(r["key"], c) for r in rows for c in CODE.findall(r["note"] + " " + r["disposition"])]
    need(findings, len(cited) >= 4, f"only {len(cited)} diagnostic code(s) found in §2: the table scanner is broken")
    findings += sorted({f"{conformance_source.PATH_REL} §2 row {key} names {c}, which nothing in src/ spells"
                        for key, c in cited if c not in emitted})
    return findings


def source_codes(root: Path) -> set[str]:
    found: set[str] = set()
    for rel in common.tracked(root, "src/*.cs"):
        if "/obj/" not in rel and "/bin/" not in rel:
            found.update(CODE.findall(common.text(root, rel)))
    return found


# ── the README's Status section against §2 and §5 (ReadmeDeclinedSummaryDriftTests) ───────────────────────────────

def readme_status(readme: str) -> str:
    out: list[str] = []
    inside = False
    for line in readme.split("\n"):
        if line == "## Status":
            inside = True
        elif inside and line.startswith("## "):
            break
        elif inside:
            out.append(line)
    return "\n".join(out)


def readme_disagreements(status: str, a3: list[dict[str, str]], a4: list[dict[str, str]]) -> list[str]:
    named_a3 = {c for m in A3_REFERENCE.finditer(status) for c in A3_ITEM.findall(m.group("list"))}
    named_a4 = {m.group(0) for m in A4_REFERENCE.finditer(status)}
    declined_a3 = {r["item"] for r in a3 if not is_claimed(r["disposition"])}
    problems: list[str] = []
    for r in a3:
        if not is_claimed(r["disposition"]) and r["item"] not in named_a3:
            problems.append(f"§2 row {r['key']} ({r['element']}) is '{r['disposition']}' and the README does not name "
                            f"'A.3 item {r['item']}'")
    for item in sorted(i for i in named_a3 if i not in declined_a3):
        problems.append(f"the README names 'A.3 item {item}', which is no row of §2 that declines anything (a claimed row, or no "
                        "item of the annex)")
    for r in a4:
        if not is_claimed(r["disposition"]) and r["clause"] not in named_a4:
            problems.append(f"§5 {r['clause']} is '{r['disposition']}' and the README does not name it")
        if is_claimed(r["disposition"]) and r["clause"] in named_a4:
            problems.append(f"the README names {r['clause']}, which §5 claims")
    return problems


def readme_matches_registers(conformance: Conformance, readme: str) -> list[str]:
    a3, a4, status = a3_rows(conformance), a4_rows(conformance), readme_status(readme)
    findings: list[str] = []
    need(findings, len(a3) >= 40, f"§2 parsed to {len(a3)} row(s); the scanner is broken")
    need(findings, len(a4) >= 13, f"§5 parsed to {len(a4)} row(s); the scanner is broken")
    need(findings, sum(not is_claimed(r["disposition"]) for r in a3) >= 10
         and sum(not is_claimed(r["disposition"]) for r in a4) >= 3,
         "too few declined rows parsed: the disposition reading is broken and the check would pass vacuously")
    need(findings, bool(status), "README.md has no '## Status' section to check")
    return findings + [f"README.md's Status section disagrees with {conformance_source.PATH_REL} §2/§5: {p}"
                       for p in readme_disagreements(status, a3, a4)]


# ── the conformance suite's older elements and its profile against the registers (ConformanceSuiteProfileDriftTests) ──

def older_elements(conformance: Conformance) -> list[tuple[str, str, conformance_source.AnnexRow]]:
    """Each row of §11, §13 and §14 that is an element's, as `(edition, element, row)`: `B.3-9`, `A.3-6`, and for a row of a
    module's list the module, `A.4.2`. A paragraph of A.4 itself is no element."""
    out: list[tuple[str, str, conformance_source.AnnexRow]] = []
    for annex in ELEMENT_ANNEXES:
        for row in conformance.annex_rows(annex):
            element = row.key[len(f"{annex.edition}-DOC-"):]
            if annex.shares == conformance_source.A4_SECTION:
                element, _, _ = element.partition("-")
            if element != annex.annex:
                out.append((str(annex.edition), element, row))
    return out


def older_table(root: Path) -> dict[str, dict[str, str]]:
    """`requires.older_names` of the tree at `root`, for 2002 and 2014."""
    spec = importlib.util.spec_from_file_location("suite_requires", root / ELEMENTS_PATH)
    assert spec is not None and spec.loader is not None
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return {edition: module.older_names(edition) for edition in module.OLDER_ONLY}


def element_disagreements(conformance: Conformance, table: dict) -> list[str]:
    """The names `requires.py` gives (`table`: edition -> its item -> the name) held to the registers: an older row that shares a
    2023 row is the element the table says it is."""
    findings: list[str] = []
    rows = older_elements(conformance)
    need(findings, bool(rows), f"{conformance_source.PATH_REL} §11, §13 and §14 have no row; the scanner is broken")
    for edition, element, row in rows:
        shared = {k.removeprefix("DOC-") for k in row.shared_keys()}
        same = table.get(edition, {}).get(element)
        if element not in table.get(edition, {}):
            findings.append(f"{ELEMENTS_PATH} has no name for {edition} {element} ({conformance_source.PATH_REL} row {row.key})")
        elif shared and shared != {same}:
            findings.append(f"{ELEMENTS_PATH} says {edition}'s {element} is {same}; "
                            f"{conformance_source.PATH_REL} row {row.key} shares {', '.join(sorted(shared))}")
    return findings


def profile_disagreements(conformance: Conformance, profile: dict, table: dict) -> list[str]:
    a3, a4 = a3_rows(conformance), a4_rows(conformance)
    findings: list[str] = []
    need(findings, len(a3) >= 40, f"{conformance_source.PATH_REL} §2 parsed to {len(a3)} row(s); the scanner is broken")
    need(findings, len(a4) >= 13, f"{conformance_source.PATH_REL} §5 parsed to {len(a4)} row(s); the scanner is broken")
    need(findings, sum(claims_support(r["disposition"]) for r in a3) >= 20
         and sum(not claims_support(r["disposition"]) for r in a3) >= 5,
         "too few claiming or declining §2 rows: the disposition reading is broken")
    want_modules = {r["clause"] for r in a4 if claims_support(r["disposition"])}
    want_elements = {f"A.3-{r['item']}" for r in a3 if claims_support(r["disposition"])}
    rows_of = {}                                                # an element 2023 does not list is claimed by its construct row
    for edition, element, row in older_elements(conformance):
        if not (name := table.get(edition, {}).get(element, "A.")).startswith("A."):
            rows_of.setdefault(name, []).append((f"{edition}-{element}", claims_support(row.determination)))
    # A form a test may assume (`A.1-159`, `A.1-159-page`, `A.3-37-line`: requires.ASSUMED) is documented by the row of its item in
    # §7 or §2; §2 disposes no form.
    assumed = {e for e in profile["elements"] if e.startswith("A.1-") or e.count("-") > 1}
    documented = {r.key for r in conformance.a1_rows()} | {r["key"] for r in a3}
    modules, elements = set(profile["modules"]), set(profile["elements"]) - assumed
    findings += [f"the profile claims {e}, whose item §7 and §2 have no row for" for e in sorted(assumed)
                 if "DOC-" + "-".join(e.split("-")[:2]) not in documented]
    findings += [f"§5 claims {m}; the profile's modules do not" for m in sorted(want_modules - modules)]
    findings += [f"the profile claims {m}, which §5 does not claim" for m in sorted(modules - want_modules)]
    findings += [f"§2 claims {e}; the profile's elements do not" for e in sorted(want_elements - elements)]
    findings += [f"the profile claims {e}, which §2 does not claim" for e in sorted(elements - want_elements)]
    for name, held in sorted(rows_of.items()):
        for item, claimed in held:
            if claimed != (name in profile["constructs"]):
                findings.append(f"§11 or §14 {'claims' if claimed else 'does not claim'} {item}; the profile's constructs "
                                f"{'do not have' if claimed else 'have'} its row {name}")
    if profile["editions"] != EDITIONS:
        findings.append(f"the profile supports {profile['editions']}, not every edition {EDITIONS}")
    return [f"{PROFILE_PATH} disagrees with {conformance_source.PATH_REL} §2/§5 (the registers are the authority): {f}"
            for f in findings]


# ── the checks ────────────────────────────────────────────────────────────────────────────────────────────────────

def _a3(root: Path) -> list[str]:
    rows = a3_rows(conformance_source.load(root))
    return a3_covers_every_item(rows) + a3_cites_resolved_clauses(rows) + a3_codes_are_emitted(rows, source_codes(root))


def _readme(root: Path) -> list[str]:
    return readme_matches_registers(conformance_source.load(root), common.text(root, common.README))


def _profile(root: Path) -> list[str]:
    return profile_disagreements(conformance_source.load(root), json.loads(common.text(root, PROFILE_PATH)), older_table(root))


def _elements(root: Path) -> list[str]:
    return element_disagreements(conformance_source.load(root), older_table(root))


def _shape(root: Path) -> list[str]:
    return conformance_source.problems(root)


CHECKS = (
    Check("CONFORMANCE SOURCES (docs/conformance/ reads: every file one keyed entry named by its key, and the rendered whole "
          "regular; conformance_doc.py --check)", _shape),
    Check("ANNEX A.3 REGISTER (§2 has one row for every item, cites resolved clauses, names emitted codes)", _a3),
    Check("OLDER ANNEX REGISTERS (§10 to §14: the rows are items of 2002's B.1 and B.3 and 2014's A.1, A.3 and A.4, cite their item, "
          "share only rows of §7, §2 and §5)",
          _older_annexes),
    Check("README STATUS against §2/§5", _readme),
    Check("CONFORMANCE SUITE PROFILE against §2/§5, and §11 and §14 for an element 2023 does not list", _profile),
    Check("CONFORMANCE SUITE OLDER ELEMENTS (harness/requires.py) against the rows §11, §13 and §14 share", _elements),
    Check("CONFORMANCE REGISTER EXTRACT is fresh", register_extract_fresh),
    Check("CONFORMANCE REGISTER EXTRACT lead covers every schema determination-prefix", lead_covers_schema_prefixes),
)


# ── the self-test: every guard fails on a planted case, for its own reason ────────────────────────────────────────

def _fabricated_register() -> str:
    a3 = "\n".join(f"| DOC-A.3-{n} | element {n} | 13.18.{n} | **Claimed** | note |" for n in range(1, 47))
    return (f"## 2. Annex A.3 x\n\n| A.3 item | Element | § | Disposition | Note |\n| --- | --- | --- | --- | --- |\n{a3}\n\n"
            "## 3. next\n\n## 5. Annex A.4 x\n\n| A.4 # | Module | Disposition | Note |\n| --- | --- | --- | --- |\n"
            "| A.4.1 | m | Not claimed | n |\n| A.4.2 | m | **Claimed** | n |\n")


_B1, _B3, _, _, _A4 = conformance_source.OLDER_ANNEXES
_A4_TEXT = ("## 5. Annex A.4\n| A.4 § | M | D | N |\n|---|---|---|---|\n| A.4.3 | m | **Claimed** | n |\n\n"
            "## 14. Annex A.4 of 2014\n| A.4 item | Element | Shares | D | P |\n|---|---|---|---|---|\n"
            "| 2014-DOC-A.4-p3 | §2014:A.4 p3: x | — | own | — |\n"
            "| 2014-DOC-A.4.2-1 | §2014:A.4.2 item 1: x | `A.4.3` | **Shared** | — |\n")
_A4_CATALOG = [{"id": "2014-DOC-A.4-p3", "kind": "DOC", "section": "A.4", "subject": "?"},
               {"id": "2014-DOC-A.4.2-1", "kind": "DOC", "section": "A.4.2", "subject": "?"}]
_B1_TEXT = ("## 2. Annex A.3\n| A.3 item | E | § | D | N |\n|---|---|---|---|---|\n| DOC-A.3-28 | e | s | d | n |\n\n"
            "## 7. Annex A.1\n| A.1 item | E | D | P |\n|---|---|---|---|\n| DOC-A.1-1 | E | d | — |\n\n"
            "## 10. Annex B.1 of 2002\n| B.1 item | Element | Shares | D | P |\n|---|---|---|---|---|\n"
            "| 2002-DOC-B.1-1 | **One (a)**, §2002:B.1 item 1 (x) | `DOC-A.1-1` | **Shared with A.1 item 1** (§7). | — |\n"
            "| 2002-DOC-B.1-2 | **Two (b)**, §2002:B.1 item 2 (x) | — | own | — |\n\n"
            "## 11. Annex B.3 of 2002\n| B.3 item | Element | Shares | D | P |\n|---|---|---|---|---|\n"
            "| 2002-DOC-B.3-12 | §2002:B.3 item 12: x | `DOC-A.3-28` | **Shared with A.3 item 28** (§2). | — |\n")
_OWN_TEXT = ("## 11. Annex B.3 of 2002\n| B.3 item | Element | Shares | D | P |\n|---|---|---|---|---|\n"
             "| 2002-DOC-B.3-9 | §2002:B.3 item 9: x | — | CELL | — |\n")
_B1_CATALOG = [{"id": "2002-DOC-B.1-1", "kind": "DOC", "section": "B.1", "subject": "One (a)"},
               {"id": "2002-DOC-B.1-2", "kind": "DOC", "section": "B.1", "subject": "Two (b)"},
               {"id": "2002-DOC-B.3-12", "kind": "DOC", "section": "B.3", "subject": "?"}]


def self_test() -> list[str]:
    text = _fabricated_register()
    reg = conformance_source.parse(text)
    rows = a3_rows(reg)
    short = text.replace("| DOC-A.3-7 | element 7 | 13.18.7 | **Claimed** | note |\n", "")
    placeholder = text.replace("| DOC-A.3-9 | element 9 | 13.18.9 |", "| DOC-A.3-9 | element 9 | 12.4.x |")
    ranged = text.replace("| DOC-A.3-28 |", "| DOC-A.3-28–29 |").replace("| DOC-A.3-29 | element 29 | 13.18.29 | **Claimed** | note |\n", "")
    twice = text.replace("| DOC-A.3-28 | element 28 |", "| DOC-A.3-29 | element 28 |")
    declined = text.replace("| DOC-A.3-3 | element 3 | 13.18.3 | **Claimed** |", "| DOC-A.3-3 | element 3 | 13.18.3 | Not claimed |")
    readme = "## Status\nA.3 items 3; A.4.1.\n## Next\n"
    profile = {"editions": EDITIONS, "modules": ["A.4.2"], "elements": [f"A.3-{n}" for n in range(1, 47)], "constructs": {}}
    return common.self_test_arms([
        ("§2 parses 46 rows", len(rows), 46),
        ("§2 stops at the next heading (the §5 rows are not §2 rows)", len(a3_rows(conformance_source.parse(text + "| DOC-A.3-99 | x | y | z | w |\n"))), 46),
        ("§5 rows", [r["clause"] for r in a4_rows(reg)], ["A.4.1", "A.4.2"]),
        ("a complete §2 covers every item", a3_covers_every_item(rows), []),
        ("a missing item is named", len(a3_covers_every_item(a3_rows(conformance_source.parse(short)))), 1),
        ("a row that names a range is no item's row, and leaves both unanswered", len(a3_covers_every_item(a3_rows(conformance_source.parse(ranged)))), 2),
        ("a second row of one item is a finding beside the item it leaves out", len(a3_covers_every_item(a3_rows(conformance_source.parse(twice)))), 2),
        ("a placeholder clause is a finding", len(a3_cites_resolved_clauses(a3_rows(conformance_source.parse(placeholder)))), 1),
        ("a real clause path is not", a3_cites_resolved_clauses(rows), []),
        ("the placeholder pattern fires on 13.x, 8.x, 12.4.x and not on real paths",
         [bool(PLACEHOLDER.search(s)) for s in ("13.x", "8.x", "12.4.x", "12.4.5.12.2 / 12.4.5.6.2", "13.18.43.3 SR7/SR8")],
         [True, True, True, False, False]),
        ("a dangling code is a finding",
         len(a3_codes_are_emitted([{"key": "DOC-A.3-2", "item": "2", "element": "e", "section": "1", "disposition": "d", "note": "COBOL9999"}] * 4,
                                  {f"COBOL{n:04d}" for n in range(1, 300)} - {"COBOL9999"})), 1),
        ("a live code is not", a3_codes_are_emitted([{"key": "DOC-A.3-2", "item": "2", "element": "e", "section": "1", "disposition": "d",
                                                      "note": "COBOL0100"}] * 4, {f"COBOL{n:04d}" for n in range(1, 300)}), []),
        ("the README names every declined row", readme_disagreements(readme_status(readme), a3_rows(conformance_source.parse(declined)), a4_rows(reg)), []),
        ("a declined row the README omits is a finding",
         len(readme_disagreements(readme_status("## Status\n## Next\n"), a3_rows(conformance_source.parse(declined)), a4_rows(reg))), 2),
        ("a claimed row the README names is a finding",
         len(readme_disagreements(readme_status("## Status\nA.3 items 3 and 5.\n"), a3_rows(conformance_source.parse(declined)), a4_rows(reg))), 2),
        ("the profile equal to the claims agrees", [f for f in profile_disagreements(reg, profile, {}) if "parsed" not in f
                                                    and "too few" not in f], []),
        ("a profile claiming a declined module is a finding",
         any("which §5 does not claim" in f for f in profile_disagreements(reg, {**profile, "modules": ["A.4.1", "A.4.2"]}, {})), True),
        ("a claimed form is held to the row of its item in §7 or §2, and no §2 disposition asks for it",
         [[f.partition("): ")[2] for f in profile_disagreements(conformance_source.parse(
             "## 7. Annex A.1\n| A.1 item | E | D | P |\n|---|---|---|---|\n| DOC-A.1-82 | E | text | — |\n"),
             {**profile, "elements": {name: "x"}}, {}) if "whose item" in f] for name in ("A.1-82", "A.1-82-page", "A.1-83", "A.3-7-line")]
         + [[f for f in profile_disagreements(reg, {**profile, "elements": [*profile["elements"], "A.3-7-line"]}, {}) if "A.3-7-line" in f]],
         [[], [], ["the profile claims A.1-83, whose item §7 and §2 have no row for"],
          ["the profile claims A.3-7-line, whose item §7 and §2 have no row for"], []]),
        ("a profile that drops an edition is a finding",
         any("not every edition" in f for f in profile_disagreements(reg, {**profile, "editions": ["2023"]}, {})), True),
        ("an older element 2023 does not list is claimed by its construct row, and only when its row claims it",
         [[f.partition("): ")[2] for f in profile_disagreements(conformance_source.parse(_OWN_TEXT.replace("CELL", cell)),
                                                                {**profile, "constructs": constructs}, {"2002": {"B.3-9": "padding"}})
           if "2002-B.3-9" in f]
          for cell in ("**Claimed** (inert). x", "**Not claimed.** x") for constructs in ({}, {"padding": "x"})],
         [["§11 or §14 claims 2002-B.3-9; the profile's constructs do not have its row padding"], [], [],
          ["§11 or §14 does not claim 2002-B.3-9; the profile's constructs have its row padding"]]),
        ("an older row that shares a 2023 row is the element the table says; a table that says another, or has no name, is a finding",
         [len(element_disagreements(conformance_source.parse(_B1_TEXT), {"2002": t}))
          for t in ({"B.3-12": "A.3-28"}, {"B.3-12": "A.3-29"}, {"B.3-12": "a-row"}, {})], [0, 1, 1, 1]),
        ("a row of a module's list is the module's, and a paragraph of A.4 no element's",
         element_disagreements(conformance_source.parse(_A4_TEXT), {"2014": {"A.4.2": "A.4.3"}}), []),
        ("a range in the README names its first item alone",
         len(readme_disagreements(readme_status("## Status\nA.3 items 2–3; A.4.1.\n"), a3_rows(conformance_source.parse(declined)), a4_rows(reg))), 2),
        # The escaped-pipe case, which is why the split is not a bare '|': item 82's determination writes an absolute value
        # as \|v\|, and a naive split gives that row two extra cells and mis-places the rest.
        ("an escaped pipe stays inside its cell",
         [r.determination for r in conformance_source.parse(
             "## 7. Annex A.1\n| A.1 item | E | D | P |\n|---|---|---|---|\n| DOC-A.1-82 | E | rounds \\|v\\| away from zero | — |\n").a1_rows()],
         ["rounds |v| away from zero"]),
        ("every determination-prefix the real schema carries fits the extract's lead",
         prefixes_over_lead(schema_prefixes(schema.raw_schema())), []),
        ("the prefixes are found in nested selector arms and in a list of arms, and only those",
         schema_prefixes({"a": [{"arms": [{"determination-prefix": ["P1", "P2"], "kinds": ["DOC"]}]}], "determination-prefix": ["P3"],
                          "b": "determination-prefix"}), ["P1", "P2", "P3"]),
        ("a prefix over the lead is a finding naming it", ["x" * 65 in f for f in prefixes_over_lead(["x" * 65, "y" * 64])], [True]),
        ("a prefix exactly at the lead is not", prefixes_over_lead(["y" * 64]), []),
        ("the extract keeps each §7 key with the determination's lead, emphasis stripped",
         build_extract(conformance_source.parse(
             "## 3. Determinations\n\n## 3.1 More\n\n"
             "## 7. Annex A.1\n| A.1 item | E | D | P |\n|---|---|---|---|\n| DOC-A.1-9 | E | **Not provided.** because | — |\n"), "## 8. Rules")["annexA1"],
         [{"key": "DOC-A.1-9", "lead": "Not provided.** because"}]),
        ("a §10 row that shares an existing §7 row and cites its item is clean", older_annex_problems(conformance_source.parse(
            _B1_TEXT), _B1, _B1_CATALOG), []),
        ("a §10 row of no 2002 B.1 item, one sharing a missing §7 row, and one with the wrong subject are each a finding",
         len(older_annex_problems(conformance_source.parse(_B1_TEXT.replace("2002-DOC-B.1-2 |", "2002-DOC-B.1-9 |")
                                                       .replace("`DOC-A.1-1`", "`DOC-A.1-3`")
                                                       .replace("**One (a)**", "**One**")), _B1, _B1_CATALOG)), 3),
        ("a §10 row opens with the item's whole heading, not with the catalog's cut of it",
         [len(older_annex_problems(conformance_source.parse(_B1_TEXT), _B1,
                                   [_B1_CATALOG[0] | {"text": text}, *_B1_CATALOG[1:]]))
          for text in ("One (a). This item is required.", "One (a) and more. This item is required.")], [0, 1]),
        ("a §10 row with an empty Shares cell is a finding",
         len(older_annex_problems(conformance_source.parse(_B1_TEXT.replace("| — | own |", "|  | own |")), _B1, _B1_CATALOG)), 1),
        ("a §11 row (an item with no catalog subject) that shares a §2 row by its key is clean",
         older_annex_problems(conformance_source.parse(_B1_TEXT), _B3, _B1_CATALOG), []),
        ("a §14 row is an item of a list under A.4, or a paragraph of A.4 itself, and cites it there",
         older_annex_problems(conformance_source.parse(_A4_TEXT), _A4, _A4_CATALOG), []),
        ("a §14 row citing the clause above its list is a finding",
         len(older_annex_problems(conformance_source.parse(_A4_TEXT.replace("§2014:A.4.2 item", "§2014:A.4 item")), _A4, _A4_CATALOG)), 1),
        ("a §11 row sharing a key §2 lacks, or not citing its item, is a finding each",
         len(older_annex_problems(conformance_source.parse(_B1_TEXT.replace("`DOC-A.3-28`", "`DOC-A.3-29`")
                                                           .replace("§2002:B.3 item 12", "§2002:B.3 item 13")),
                                  _B3, _B1_CATALOG)), 2),
        ("the extract keeps each older annex row's key, section, shared keys and lead",
         build_extract(conformance_source.parse("## 3. D\n\n## 3.1 M\n\n" + _B1_TEXT), "## 8. Rules")["olderAnnexes"],
         [{"key": "2002-DOC-B.1-1", "section": "10", "shares": ["DOC-A.1-1"], "lead": "Shared with A.1 item 1** (§7)."},
          {"key": "2002-DOC-B.1-2", "section": "10", "shares": [], "lead": "own"},
          {"key": "2002-DOC-B.3-12", "section": "11", "shares": ["DOC-A.3-28"],
           "lead": "Shared with A.3 item 28** (§2)."}]),
        ("the extract keeps the key of each section 3 and 3.1 determination, in natural key order (kb/Work PB5831)",
         build_extract(conformance_source.parse(
             "## 3. Determinations\n\n- **D-B10 — b**: text\n\n- **D-B2 — a**: text\n\n## 3.1 More\n\n- **D-A — c**: text\n\n"
             "## 7. Annex A.1\n| A.1 item | E | D | P |\n|---|---|---|---|\n"), "## 8. Rules")["determinations"],
         ["D-A", "D-B2", "D-B10"]),
        ("the extract keeps an informative §8 row's Names cell verbatim: its apostrophe, colon and quotation "
         "(kb/Work PB6012)",
         build_extract(conformance_source.parse(
             "## 3. Determinations\n\n## 3.1 More\n\n## 7. Annex A.1\n| A.1 item | E | D | P |\n|---|---|---|---|\n\n"
             "## 8. Rules\n| Rule | Arm | Names | The derivation | Signed | Refuted |\n|---|---|---|---|---|---|\n"
             "| DRV-1985-GR-IV.3.1-p1 | informative | describes the standard's kinds of rule: \"a syntax rule is one\" "
             "| it informs | claude: 2026-11-12 | r.jsonl |\n"), "## 8. Rules")["derivations"],
         [{"key": "DRV-1985-GR-IV.3.1-p1", "arm": "informative",
           "names": "describes the standard's kinds of rule: \"a syntax rule is one\"", "signature": "claude: 2026-11-12",
           "refuter": "r.jsonl"}]),
    ])
