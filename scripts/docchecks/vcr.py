"""docchecks/vcr.py — docs/VERSION_CHANGE_REFERENCE.md against tests/version-matrix/constructs/ and the ISO text
(was the Conformance test VcrDriftTests and scripts/gen-vcr.ps1, which ran it with an environment variable).

Six rules: every `<!-- gate:CONSTRUCT-ID -->` anchor names a construct the catalogue holds (forward coverage); every
`<!-- behavior:ID -->` names a row of `DialectBehaviors` and every `<!-- rule:Predicate -->` a boolean property of `EditionInfo`; every
change row carries an anchor that settles it (`unsettled`: none is missing and none is `todo`); every
`§2023:<clause>` and every `§2023:<clause> `quoted text`` the document writes resolves in specs/ISO_COBOL_2023.md (the standard's text is
read HERE, never by a compiler test); the document cites no spec LINE number (it does not survive a spec edit); and the
generated gating status index between the GEN:VCR-STATUS markers is what the anchors and the catalogue render.
`python scripts/doc_audits.py --write-vcr` regenerates the index.
"""
from __future__ import annotations

import json
import re
from pathlib import Path

from . import common
import spec_pdf  # scripts/spec, on sys.path via common
import citation  # scripts/spec, on sys.path via common
import construct_store  # scripts/spec, on sys.path via common (the construct catalogue, kb/Work PB5110)
from .common import Check

SPEC = spec_pdf.markdown(2023).relative_to(spec_pdf.REPO).as_posix()   # the one edition table
START, END = "<!-- GEN:VCR-STATUS START -->", "<!-- GEN:VCR-STATUS END -->"
GATE_ANCHOR = re.compile(r"<!--\s*((?:gate:[^\s>]+\s*)+)-->")
# A citation and the clause regions it names are scripts/spec/citation.py's, the one citation parser; a
# citation followed by a code span quotes that clause's text.
QUOTED_CITATION = re.compile(citation.PATTERN + r"\s+`(?P<quote>[^`]+)`")
BEHAVIOR_ANCHOR = re.compile(r"<!--\s*behavior:([^\s>]+)\s*-->")
BEHAVIOR_ROW = re.compile(r'new\(DialectBehavior\.\w+,\s*"([^"]+)"')
BEHAVIORS = "src/WiseOwl.Cobol.Runtime/Control/DialectBehavior.cs"
RULE_ANCHOR = re.compile(r"<!--\s*rule:([^\s>]+)\s*-->")
RULE_PROPERTY = re.compile(r"^\s*public bool (\w+)\s*(?:=>|\{)", re.MULTILINE)
RULES = "src/WiseOwl.Cobol.Editions"
SETTLED = re.compile(r"<!--\s*(?:(?:gate|behavior|rule):[^\s>]+|pin-to-spec|ref-only)")
LINE_REF = re.compile(r"@[0-9]{3,6}(\s*[-–]\s*[0-9]{3,6})?")


def gate_anchors(vcr_lines: list[str]) -> list[tuple[str, list[str]]]:
    """Only real change-table rows carry anchors (a line starting `| <rownum> |`), so the legend prose that shows
    `<!-- gate:CONSTRUCT-ID -->` as an EXAMPLE is not parsed as a gate. EVERY anchor comment on the row counts."""
    out = []
    for ln in vcr_lines:
        rm = common.ROW_NUMBER.match(ln)
        if not rm:
            continue
        ids = [t[len("gate:"):] for m in GATE_ANCHOR.finditer(ln) for t in m.group(1).split() if t.startswith("gate:")]
        if ids:
            out.append((rm.group(1), ids))
    return out


def row_sort_key(row: str) -> int:
    digits = re.match(r"[0-9]*", row).group(0)
    return int(digits) if digits else 2**31 - 1


def render_index(vcr_lines: list[str], constructs: dict[str, dict]) -> str:
    by_id: dict[str, set[str]] = {}
    for row, ids in gate_anchors(vcr_lines):
        for i in ids:
            by_id.setdefault(i, set()).add(row)
    out = ["| Construct | Introduced | Removed/obsolete | Diagnostic | Status | VCR row(s) |", "| --- | --- | --- | --- | --- | --- |"]
    for cid in sorted(by_id):
        c = constructs[cid]  # the forward-coverage check guarantees existence; a KeyError here is a real drift
        window = (f"removed {c['removedIn']}" if c.get("removedIn") is not None
                  else f"obsolete {c['obsoleteIn']}" if c.get("obsoleteIn") is not None
                  else f"archaic {c['archaicIn']}" if c.get("archaicIn") is not None else "—")
        status = "done" if (c.get("status") or "active") == "active" else "pending"
        rows = ", ".join(sorted(by_id[cid], key=lambda r: (row_sort_key(r), r)))
        out.append(f"| {cid} | {c['introducedIn']} | {window} | {c['diagnosticCode']} | {status} | {rows} |")
    return "\n".join(out)


def load_constructs(root: Path) -> dict[str, dict]:
    return {c["id"]: c for c in construct_store.read_rows(root)}


def anchor_findings(vcr_lines: list[str], constructs: dict[str, dict]) -> list[str]:
    return [f"VCR row {row}: gate:{i} names a construct absent from the catalogue (forward coverage)"
            for row, ids in gate_anchors(vcr_lines) for i in ids if i not in constructs]


def named_anchor_findings(vcr_lines: list[str], anchor: re.Pattern[str], names: set[str], kind: str, home: str) -> list[str]:
    """Every anchor of one kind that names code (`behavior:`, `rule:`) names a member `home` declares."""
    return [f"VCR row {rm.group(1)}: {kind}:{name} names nothing {home} declares"
            for ln in vcr_lines if (rm := common.ROW_NUMBER.match(ln)) for name in anchor.findall(ln) if name not in names]


def unsettled(vcr_lines: list[str]) -> list[str]:
    """The numbers of the change rows no anchor settles: a row marked `todo`, or a row of a change table with no anchor. A change
    table is one whose header has the column `Compiler gating action` (Tables 1 to 6)."""
    out, in_change_table = [], False
    for ln in vcr_lines:
        if not ln.startswith("|"):
            in_change_table = False
            continue
        if "Compiler gating action" in ln:
            in_change_table = True
        rm = common.ROW_NUMBER.match(ln)
        if rm and ("<!-- todo -->" in ln or (in_change_table and not SETTLED.search(ln))):
            out.append(rm.group(1))
    return out


def normalize(s: str) -> str:
    return re.sub(r"\s+", " ", re.sub(r"[^\w\s]", " ", s)).strip().lower()


def clause_regions(spec_lines: list[str]) -> dict[str, list[str]]:
    """clause -> its region's normalized lines, from the 2023 transcription's headings (`citation.iso_regions`)."""
    regions: dict[str, list[str]] = {}
    for num, _title, at, end in citation.iso_regions(spec_lines):
        regions.setdefault(num, []).extend(normalize(spec_lines[i]) for i in range(at, end))
    return regions


def citation_findings(vcr_lines: list[str], regions: dict[str, list[str]]) -> list[str]:
    """Every citation the document writes resolves: a 2023 one in `regions`, another edition's in its own transcription
    (`citation.validate`); a malformed one is a finding."""
    bad = []
    for i, ln in enumerate(vcr_lines, 1):
        for c in citation.scan(ln):
            problem = c.error or (None if c.edition != 2023 else
                                  None if c.locator in regions else f"§2023:{c.locator} is not a clause of the standard")
            if c.edition != 2023 and problem is None:
                problem = citation.validate(c)
            if problem:
                bad.append(f"line {i}: {problem}")
        for m in QUOTED_CITATION.finditer(ln):
            c = citation.from_match(m)
            if c is not None and c.edition == 2023 and c.locator in regions:
                needle = normalize(m["quote"])
                if not any(needle in line for line in regions[c.locator]):
                    bad.append(f"line {i}: §2023:{c.locator} exists but does not contain `{m['quote']}`")
    return [f"VERSION_CHANGE_REFERENCE.md spec citation does not resolve (re-derive with `python scripts/spec/cite.py --find "
            f"\"<text>\"`): {b}" for b in bad]


def line_number_findings(vcr_lines: list[str]) -> list[str]:
    bad = []
    for i, ln in enumerate(vcr_lines, 1):
        for m in LINE_REF.finditer(ln):
            digits = m.group(0).lstrip("@")
            # `@1985` / `@2002` / `@2014` / `@2023` name an EDITION (a conformance-suite clause directory), not a line.
            if len(digits) == 4 and 1985 <= int(digits) <= 2100:
                continue
            bad.append(f"line {i}: {m.group(0)}")
    return [f"VERSION_CHANGE_REFERENCE.md cites a spec LINE number, which does not survive a spec edit: cite the clause and "
            f"quote the sentence instead: {b}" for b in bad]


def index_findings(vcr: str, rendered: str) -> list[str]:
    s, e = vcr.find(START), vcr.find(END)
    if not (0 <= s < e):
        return [f"VCR generated-block markers not found ({START} … {END})"]
    committed = vcr[s + len(START):e].strip("\n")
    if committed == rendered:
        return []
    return ["docs/VERSION_CHANGE_REFERENCE.md gating status index is out of sync: regenerate it with "
            "`python scripts/doc_audits.py --write-vcr`"]


def write_index(root: Path) -> None:
    vcr = common.text(root, common.VCR)
    rendered = render_index(vcr.split("\n"), load_constructs(root))
    s, e = vcr.index(START), vcr.index(END)
    (root / common.VCR).write_text(vcr[:s + len(START)] + "\n" + rendered + "\n" + vcr[e:], encoding="utf-8", newline="\n")


def _anchors(root: Path) -> list[str]:
    return anchor_findings(common.lines(root, common.VCR), load_constructs(root))


def _behaviors(root: Path) -> list[str]:
    return named_anchor_findings(common.lines(root, common.VCR), BEHAVIOR_ANCHOR,
                                 set(BEHAVIOR_ROW.findall(common.text(root, BEHAVIORS))), "behavior", BEHAVIORS)


def _rules(root: Path) -> list[str]:
    names = {n for p in (root / RULES).glob("EditionInfo*.cs") for n in RULE_PROPERTY.findall(p.read_text(encoding="utf-8"))}
    return named_anchor_findings(common.lines(root, common.VCR), RULE_ANCHOR, names, "rule", f"{RULES}/EditionInfo*.cs")


def _settled(root: Path) -> list[str]:
    return [f"VCR row {r}: no anchor settles it (gate, behavior, rule, pin-to-spec or ref-only)"
            for r in unsettled(common.lines(root, common.VCR))]


def _citations(root: Path) -> list[str]:
    return citation_findings(common.lines(root, common.VCR), clause_regions(common.lines(root, SPEC)))


def _line_numbers(root: Path) -> list[str]:
    return line_number_findings(common.lines(root, common.VCR))


def _index(root: Path) -> list[str]:
    vcr = common.text(root, common.VCR)
    return index_findings(vcr, render_index(vcr.split("\n"), load_constructs(root)))


CHECKS = (
    Check("VCR GATE ANCHORS name real constructs", _anchors),
    Check("VCR BEHAVIOR ANCHORS name rows of DialectBehaviors", _behaviors),
    Check("VCR RULE ANCHORS name predicates of EditionInfo", _rules),
    Check("VCR ROWS are each settled by an anchor", _settled),
    Check("VCR SPEC CITATIONS resolve in the standard", _citations),
    Check("VCR cites no spec line number", _line_numbers),
    Check("VCR GATING STATUS INDEX is in sync", _index),
)


def self_test() -> list[str]:
    constructs = {"alpha": {"id": "alpha", "introducedIn": 2002, "diagnosticCode": "COBOL1", "status": "active"},
                  "beta": {"id": "beta", "introducedIn": 2014, "removedIn": 2023, "diagnosticCode": "COBOL2", "status": "pending"}}
    vcr = ["| 7.20 | <!-- gate:alpha --> <!-- gate:beta -->", "| 28 | <!-- gate:alpha gate:beta -->", "legend `<!-- gate:ghost -->`"]
    spec = ["## 14.9.1 Title", "the quick brown fox", "## 14.9.2 Next", "other text"]
    rendered = render_index(vcr, constructs)
    framed = f"x\n{START}\n{rendered}\n{END}\ny"
    return common.self_test_arms([
        ("both spellings of a multi-anchor row are read", gate_anchors(vcr), [("7.20", ["alpha", "beta"]), ("28", ["alpha", "beta"])]),
        ("an anchor naming no construct is a finding", len(anchor_findings(["| 3 | <!-- gate:ghost -->"], constructs)), 1),
        ("the legend's example is no anchor", anchor_findings(vcr, constructs), []),
        ("a rule anchor names a predicate of the code",
         named_anchor_findings(["| 8 | <!-- rule:A -->"], RULE_ANCHOR, set(RULE_PROPERTY.findall("    public bool A => Year >= 2023;")), "rule", "X"), []),
        ("a rule anchor naming nothing is a finding", len(named_anchor_findings(["| 8 | <!-- rule:B -->"], RULE_ANCHOR, {"A"}, "rule", "X")), 1),
        ("a behavior anchor names a row of the code",
         named_anchor_findings(["| 9 | <!-- behavior:a-b -->"], BEHAVIOR_ANCHOR, set(BEHAVIOR_ROW.findall('new(DialectBehavior.AB, "a-b", 2023,')), "behavior", "X"), []),
        ("a behavior anchor naming nothing is a finding",
         len(named_anchor_findings(["| 9 | <!-- behavior:c -->"], BEHAVIOR_ANCHOR, {"a-b"}, "behavior", "X")), 1),
        ("a todo row and a change row with no anchor are unsettled, the legend and the citation tables are not",
         unsettled(["- `<!-- todo -->` in the legend", "| 9 | <!-- todo -->", "", "| Row | Compiler gating action |", "| 1 | x <!-- ref-only --> |",
                    "| 2 | y |", "| 3 | <!-- gate:alpha --> |", "| 4 | <!-- rule:A --> |", "", "| Row | Clause |", "| 5 | z |"]), ["9", "2"]),
        ("the index lists rows numerically then by name",
         render_index(["| 100 | <!-- gate:alpha -->", "| 7.20 | <!-- gate:alpha -->", "| 28 | <!-- gate:alpha -->"], constructs).split("\n")[2].rsplit("| ", 1)[1],
         "7.20, 28, 100 |"),
        ("the status and window columns", rendered.split("\n")[3], "| beta | 2014 | removed 2023 | COBOL2 | pending | 7.20, 28 |"),
        ("an index equal to the rendering is in sync", index_findings(framed, rendered), []),
        ("a stale index is a finding", len(index_findings(framed.replace("2002", "1999"), rendered)), 1),
        ("a missing marker is a finding", len(index_findings("no markers", rendered)), 1),
        ("a resolving citation is clean", citation_findings(["§2023:14.9.1 `quick BROWN fox`"], clause_regions(spec)), []),
        ("the edition form resolves the same way", citation_findings(["§2023:14.9.1 `quick BROWN fox`"], clause_regions(spec)), []),
        ("the edition form's quote is checked", len(citation_findings(["§2023:14.9.2 `quick brown`"], clause_regions(spec))), 1),
        ("a malformed citation is a finding", len(citation_findings(["see §5000: there"], clause_regions(spec))), 1),  # citation-audit: example
        ("an unknown clause is a finding", len(citation_findings(["see §2023:99.9"], clause_regions(spec))), 1),  # citation-audit: example
        ("a quote the clause lacks is a finding", len(citation_findings(["§2023:14.9.2 `quick brown`"], clause_regions(spec))), 1),
        ("a spec line number is a finding", len(line_number_findings(["see @1234 - 1300"])), 1),
        ("an edition marker is not a line number", line_number_findings(["added @2023 and @2014"]), []),
    ])
