#!/usr/bin/env python3
"""Cases of gen_diagnostics.py: each rule of the row schema finds a planted violation, and a planted tree yields its C# and its
reference. Run: PYTHONPATH=scripts python scripts/selftests/gen_diagnostics/test_gen_diagnostics.py"""
from __future__ import annotations

import json
import sys

import selftest_cases
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

G = selftest_cases.subject(__file__)   # scripts/gen_diagnostics.py

TABLES = {
    "catalogs": [{"name": n, "doc": "<summary>S</summary>"} for n in (G.CATALOG, G.FRONTEND, G.CODES, G.ARMS)],
    "families": [{"name": "Staged", "code": "COBOL0899", "doc": "Shared."}],
    "suppressKeys": [{"name": "NotYet", "key": "not-yet", "doc": "The key."}],
    "no1985Reasons": [{"name": "No1985Oo", "reason": "1985 has no classes."}],
    "quotations": [{"name": "Quote", "text": ["a ", "b"], "doc": "The rule."}],
    "retired": [{"code": "COBOL0875", "id": "old-one", "reason": "Gone."}]}


RULE = {"y1985": None, "later": "§2023:14.9.25.3 SR1", "y2002": "§2002:14.8.24.2 SR1", "y2014": "§2014:14.9.24.2 SR1"}


def _arm(**columns):
    return {"name": "Twice", "template": "'{0}' ({rule0})", "citations": [RULE], **columns}


def _row(name, **columns):
    return {"name": name, "id": name.lower(), "severity": "error", "title": "T", "citation": "ISO §2023:14.9.25.3 SR1", **columns}


def _armed(*arms, **columns):
    """A row whose arms say what it cites."""
    row = _row("A", code="COBOL1000", arms=list(arms), **columns)
    return row if "citation" in columns else {k: v for k, v in row.items() if k != "citation"}


def _planted(catalog, front=(), codes=()):
    root = scratch_dir("gen-diagnostics-")
    base = root / G.ROWS
    for cls, rows in ((G.CATALOG, catalog), (G.FRONTEND, front), (G.CODES, codes)):
        (base / cls).mkdir(parents=True)
        for row in rows:
            (base / cls / f"{row['name']}.json").write_text(json.dumps(row), encoding="utf-8", newline="\n")
    (base / "tables.json").write_text(json.dumps(TABLES), encoding="utf-8", newline="\n")
    (root / G.EDITIONS / "Lists.cs").write_text(
        'public const string Index =\n    "an \\"index\\" "\n    + "item";\n', encoding="utf-8", newline="\n")
    return root


def _found(*catalog, **kinds):
    root = _planted(catalog, **kinds)
    return G.findings(G.read(root), root)


def case_a_code_has_one_owner(expect) -> None:
    twin = [{"name": "P", "twinOf": f"{G.CATALOG}.A", "template": "{0}"}]
    expect.equal("a code two rows own is a finding", len(_found(_row("A", code="COBOL1000"), _row("B", code="COBOL1000"))), 1)
    expect.equal("a family's code is the family's", len(_found(_row("A", code="COBOL0899"))), 1)
    expect.equal("a twin repeats a code", _found(_row("A", code="COBOL1000"), front=twin), [])
    expect.equal("the rows of a family repeat its code", _found(_row("A", family="Staged"), _row("B", family="Staged")), [])
    expect.equal("a row says its code one way", len(_found(_row("A", code="COBOL1000", family="Staged"))), 1)
    expect.equal("a retired code is not allocated", len(_found(_row("A", code="COBOL0875"))), 1)
    expect.equal("a twin of no row is a finding", len(_found(_row("A", twinOf=f"{G.CATALOG}.Z"))), 1)


def case_a_row_keeps_its_schema(expect) -> None:
    good = _row("A", code="COBOL1000")
    expect.equal("a valid row has no finding", _found(good), [])
    for label, wrong in (
            ("an unknown column", {"colour": "red"}), ("an empty title", {"title": ""}),
            ("a severity of another scale", {"severity": "fatal"}), ("an id not in kebab-case", {"id": "Not Kebab"}),
            ("a retired id", {"id": "old-one"}), ("an unknown annex", {"annex": "B2"}),
            ("an unknown suppress key", {"suppressKey": "x"}), ("an unknown reason", {"no1985Reason": "x"}),
            ("a 1985 rule beside the reason there is none", {"rule1985": "§1985:III.2", "no1985Reason": "No1985Oo"}),
            ("an unknown quotation", {"title": ["${Nope}"]}), ("a constant that is not there", {"title": ["${Lists.Nope}"]})):
        expect.equal(f"{label} is a finding", len(_found({**good, **wrong})), 1)
    root = _planted([good])
    (root / G.ROWS / G.CATALOG / "A.json").rename(root / G.ROWS / G.CATALOG / "B.json")
    try:
        G.read(root)
        refused = ""
    except G.Invalid as e:
        refused = str(e)
    expect("a file not named for its row is refused", "B.json" in refused, refused)


def case_an_arm_states_its_message(expect) -> None:
    def found(*arms):
        return _found(_armed(*arms))

    expect.equal("a valid arm has no finding", found(_arm()), [])
    expect.equal("a doubled brace and a citation printed two ways are no finding",
                 found(_arm(template="{{'{0}'}} is '{0}' of {1} ({rule0}; {cite0})")), [])
    for label, wrong in (
            ("a name the class of the arms has", {"name": "A"}), ("a brace that is no hole", {"template": "{x} {0} ({rule0})"}),
            ("values not counted from 0", {"template": "{1} ({rule0})"}), ("a citation the template drops", {"template": "{0}"}),
            ("a hole of no citation", {"template": "{0} {rule0} {rule1}"}), ("a slot left out", {"citations": [{"later": "§2023:7.1"}]}),
            ("an unknown quotation", {"template": ["${Nope}", "{rule0}"]}),
            ("a rule of an edition that never prints it", {"citations": [{**RULE, "y1985": "§2002:14.8.24.2 SR1", "y2002": None}]})):
        expect.equal(f"{label} is a finding", len(found(_arm(**wrong))), 1)
    expect.equal("two arms of one name are a finding", len(found(_arm(), _arm())), 1)
    expect.equal("a record of other columns is a finding", len(found({"name": "Twice"})), 1)
    rows = G.load(root := _planted([_armed(_arm(), _arm(name="Final", template="no rule", citations=[]))]))
    expect.equal("the audits read each citation with its row", [(p.rpartition("/")[2], c) for p, c in G.arm_citations(rows)], [("A.json", RULE)])
    text = G.render(rows, root)[f"{G.EDITIONS}/Diagnostics/{G.ARMS}.Statements.g.cs"]
    expect("an arm is a field of its diagnostic's class, its citations by slot",
           "public static class A\n    {\n        public static readonly DiagnosticArm Twice = new(DiagnosticCatalog.A,\n"
           "            \"'{0}' ({rule0})\",\n            new ArmCitation(null, \"§2023:14.9.25.3 SR1\", \"§2002:14.8.24.2 SR1\", \"§2014:14.9.24.2 SR1\"));" in text, text)


def case_the_citation_is_what_the_arms_cite(expect) -> None:
    def cites(rule, **slots):
        return {"y1985": None, "later": rule, "y2002": None, "y2014": None, **slots}

    def arm(name, *citations):
        return _arm(name=name, template="{0} " + " ".join(f"{{cite{i}}}" for i in range(len(citations))), citations=list(citations))

    row = _armed(arm("One", cites("§2023:14.9.25.3 SR1/SR10"), cites("ISO §2023:7.2 (the words)")),
                 arm("Two", cites("§2023:14.9.25.3 SR2, SR1"), cites("", y1985="§1985:VI.6.18.3 SR2"), cites("Annex A.1 item 3")),
                 citation="ISO §2023:14.9.25.3 SR9 / Annex F.2")
    expect.equal("the rules of the arms, by clause, and then what the row writes", "".join(G.iso_section(row)),
                 "ISO §2023:14.9.25.3 SR1, SR2, SR10 / §2023:7.2 / §1985:VI.6.18.3 SR2 / §2023:14.9.25.3 SR9 / Annex F.2")
    expect.equal("a part no arm states is no finding", _found(row), [])
    expect.equal("a rule an arm states is not written again", len(_found({**row, "citation": "Annex F.2; §2023:14.9.25.3 SR1, SR2"})), 1)
    expect.equal("a clause an arm cites a rule of is not written again", len(_found({**row, "citation": "§2023:14.9.25.3"})), 1)
    expect.equal("a row that neither writes nor states a rule is a finding",
                 len(_found(_armed(_arm(template="no rule", citations=[])))), 1)
    expect.equal("a row without arms writes its citation", len(_found({k: v for k, v in _row("A", code="COBOL1000").items() if k != "citation"})), 1)


def case_the_output_is_what_the_rows_yield(expect) -> None:
    root = _planted(
        [_row("A", code="COBOL1000", title=["x \"", "${Lists.Index}", "\" ", "${Quote}"], suppressKey="NotYet", no1985Reason="No1985Oo",
              comment=["why"], doc="What."),
         _row("B", twinOf=f"{G.CODES}.Gate", citation="a limit")],
        [{"name": "P", "twinOf": f"{G.CATALOG}.A", "template": "{0}"}], [{"name": "Gate", "code": "COBOL0900"}])
    rows = G.load(root)
    files = G.render(rows, root)
    statements = files[f"{G.EDITIONS}/Diagnostics/{G.CATALOG}.Statements.g.cs"]
    for label, text in (("its comment and its summary", "    // why\n    /// <summary>What.</summary>\n"),
                        ("its code, id and severity", "new(\n        \"COBOL1000\", \"a\", DiagnosticSeverity.Error,"),
                        ("its title, each reference named", '"x \\""\n        + Lists.Index\n        + "\\" "\n        + Quote,'),
                        ("its shared key and reason", "NotYet,\n        No1985Rule: No1985Oo);")):
        expect(f"a row lands in the band of its clause with {label}", text in statements, statements)
    expect("a row that cites no clause of a band is General, and a gate's code is the constant",
           "EditionCodes.Gate, \"b\"" in files[f"{G.EDITIONS}/Diagnostics/{G.CATALOG}.General.g.cs"])
    expect("a parse-layer twin reads the catalog's code",
           "DiagnosticCatalog.A.Code," in files[f"src/WiseOwl.Cobol.Frontend/Diagnostics/{G.FRONTEND}.g.cs"])
    expect("the reference prints the values",
           '| COBOL1000 | a | Error | ISO §2023:14.9.25.3 SR1 | not-yet | x "an "index" item" a b |' in G.reference(rows, root))
    for path, text in files.items():
        (root / path).parent.mkdir(parents=True, exist_ok=True)
        (root / path).write_text(text, encoding="utf-8", newline="\n")
    expect.equal("the written files are current", G.stale(root, files), [])
    (root / G.EDITIONS / "Diagnostics" / f"{G.CATALOG}.Old.g.cs").write_text("x", encoding="utf-8", newline="\n")
    (root / G.EDITIONS / f"{G.CODES}.g.cs").write_text("edited", encoding="utf-8", newline="\n")
    expect.equal("an edited file and one no row yields are stale", len(G.stale(root, files)), 2)


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
