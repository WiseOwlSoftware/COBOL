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
    "catalogs": [{"name": n, "doc": "<summary>S</summary>"} for n in (G.CATALOG, G.FRONTEND, G.CODES)],
    "families": [{"name": "Staged", "code": "COBOL0899", "doc": "Shared."}],
    "suppressKeys": [{"name": "NotYet", "key": "not-yet", "doc": "The key."}],
    "no1985Reasons": [{"name": "No1985Oo", "reason": "1985 has no classes."}],
    "quotations": [{"name": "Quote", "text": ["a ", "b"], "doc": "The rule."}],
    "retired": [{"code": "COBOL0875", "id": "old-one", "reason": "Gone."}]}


def _row(name, **columns):
    return {"name": name, "id": name.lower(), "severity": "error", "title": "T", "citation": "ISO §2023:14.9.25.3 SR1", **columns}


def _planted(catalog, front=(), codes=()):
    root = scratch_dir("gen-diagnostics-")
    base = root / G.ROWS
    for cls, rows in ((G.CATALOG, catalog), (G.FRONTEND, front), (G.CODES, codes)):
        (base / cls).mkdir(parents=True)
        for row in rows:
            (base / cls / f"{row['name']}.json").write_text(json.dumps(row), encoding="utf-8")
    (base / "tables.json").write_text(json.dumps(TABLES), encoding="utf-8")
    (root / G.EDITIONS / "Lists.cs").write_text(
        'public const string Index =\n    "an \\"index\\" "\n    + "item";\n', encoding="utf-8")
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
    (root / G.EDITIONS / "Diagnostics" / f"{G.CATALOG}.Old.g.cs").write_text("x", encoding="utf-8")
    (root / G.EDITIONS / f"{G.CODES}.g.cs").write_text("edited", encoding="utf-8")
    expect.equal("an edited file and one no row yields are stale", len(G.stale(root, files)), 2)


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
