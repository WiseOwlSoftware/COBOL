#!/usr/bin/env python3
"""owner_rules.py - docs/OWNER_RULES.md against the tree: every owner rule has exactly one enforcing function.

    python scripts/owner_rules.py --check        # the OWNER RULES gate audit

The table lists each standing rule of the owner with the ONE function that enforces it and the property test that fails when the
rule is broken (a rule only a reader can judge names its reviewer role instead). The check holds the table to the tree:

- an enforced row names exactly one enforcer, a `path#symbol` whose file exists and defines the symbol;
- its property test names an existing file, and an existing symbol when it names one;
- every source resolves: a `CLAUDE.md` rule number or section, a `MANDATORY-PRACTICES` row, a `PROMPT.md` section, a document
  path, or a decision or adjudication note of `kb/Work/`;
- a second enforcing function (the `Also enforced by` column) names a defect note that records the duplication, and the function exists;
- a judgment row names a reviewer file that exists;
- the table holds at least the floor of rows, so a table that lost its rows is not read as a pass.

Every check is a pure function of the table text and a `Tree` (what the files and the register hold); its cases plant each violation in
fabricated inputs (scripts/selftests/owner_rules/).
"""
from __future__ import annotations

import re
import sys
from collections.abc import Callable
from dataclasses import dataclass
from pathlib import Path

from standard_streams import ensure_utf8

REPO = Path(__file__).resolve().parents[1]
VERDICT = "=== OWNER RULES: "
DOC = "docs/OWNER_RULES.md"
PRACTICES = ".claude/skills/workstream/templates/MANDATORY-PRACTICES.md"
#: The rows the table holds today; a change that removes a rule lowers these in the same commit, so a vanished row is seen.
MIN_ENFORCED, MIN_JUDGMENT = 17, 6
RULE_KINDS = ("decision", "adjudication")

ENFORCED_ROW = re.compile(r"^\|\s*(OR\d+)\s*\|")
JUDGMENT_ROW = re.compile(r"^\|\s*(OJ\d+)\s*\|")
LOCATION = re.compile(r"^(?P<path>[^\s#`]+)(?:#(?P<symbol>[A-Za-z_][\w.]*))?$")
NOTE = re.compile(r"^PB\d{2,5}$")
SOURCE_PRACTICE = re.compile(r"^MANDATORY-PRACTICES ([A-Z]\d+)$")
SOURCE_RULE = re.compile(r"^CLAUDE\.md rule (\d+)$")
SOURCE_SECTION = re.compile(r"^CLAUDE\.md (.+)$")
SOURCE_PROMPT = re.compile(r"^PROMPT\.md §(\d+)$")
ALSO = re.compile(r"^`(?P<loc>[^`]+)`\s*\((?P<note>PB\d{2,5})\)$")


@dataclass(frozen=True)
class Tree:
    """What the checks may ask of the repository: a tracked file's text (None when absent) and a note's `kind:` (None when absent)."""
    read: Callable[[str], str | None]
    kind: Callable[[str], str | None]


def disk(root: Path) -> Tree:
    def read(rel: str) -> str | None:
        p = root / rel
        return p.read_text(encoding="utf-8", errors="replace") if p.is_file() else None

    def kind(note: str) -> str | None:
        text = read(f"kb/Work/{note}.md")
        m = re.search(r"^kind:\s*(\S+)", text or "", re.M)
        return m.group(1) if m else None

    return Tree(read, kind)


def cells(line: str) -> list[str]:
    return [c.strip("`") if c.startswith("`") and c.endswith("`") and c.count("`") == 2 else c
            for c in (c.strip() for c in line.strip().strip("|").split("|"))]


def defines(text: str, symbol: str, suffix: str) -> bool:
    """Whether the file's text defines `symbol` as a function, class, type, method or module-level name."""
    s = re.escape(symbol.split(".")[-1])
    if suffix == ".py":
        return bool(re.search(rf"(?m)^\s*(?:async\s+)?def {s}\b|^\s*class {s}\b|^{s}\s*(?::[^=\n]+)?=", text))
    if suffix == ".cs":
        return bool(re.search(rf"\b(?:class|record|struct|interface|enum)\s+{s}\b|\b{s}\s*(?:<[^>\n]*>)?\s*\(", text))
    if suffix in (".ps1", ".psm1"):
        return bool(re.search(rf"(?mi)^\s*function\s+{s}\b", text))
    return bool(re.search(rf"(?m)^\s*(?:function\s+)?{s}\s*\(\)|^\s*function\s+{s}\b", text))


def location_findings(rid: str, label: str, loc: str, tree: Tree, symbol_required: bool, is_test: bool = False) -> list[str]:
    m = LOCATION.match(loc)
    if not m:
        return [f"{rid}: {label} `{loc}` is not one `path` or `path#symbol`"]
    path, symbol = m.group("path"), m.group("symbol")
    text = tree.read(path)
    if text is None:
        return [f"{rid}: {label} `{path}` does not exist"]
    if symbol_required and not symbol:
        return [f"{rid}: {label} `{path}` names no `#symbol`"]
    if symbol:
        found = symbol in text if is_test and not defines(text, symbol, Path(path).suffix) else defines(text, symbol, Path(path).suffix)
        if not found:
            return [f"{rid}: {label} `{path}` defines no `{symbol}`"]
    return []


def source_findings(rid: str, source: str, tree: Tree) -> list[str]:
    out: list[str] = []
    tokens = [t.strip() for t in source.split(";") if t.strip()]
    if not tokens:
        return [f"{rid}: no source"]
    for t in tokens:
        claude = tree.read("CLAUDE.md") or ""
        if m := SOURCE_PRACTICE.match(t):
            if not re.search(rf"(?m)^\|\s*{m.group(1)}\s*\|", tree.read(PRACTICES) or ""):
                out.append(f"{rid}: source `{t}` is no row of MANDATORY-PRACTICES.md")
        elif m := SOURCE_RULE.match(t):
            if not re.search(rf"(?m)^{m.group(1)}\. \*\*", claude):
                out.append(f"{rid}: source `{t}` is no numbered rule of CLAUDE.md")
        elif m := SOURCE_PROMPT.match(t):
            if not re.search(rf"(?m)^## {m.group(1)}\.", tree.read("PROMPT.md") or ""):
                out.append(f"{rid}: source `{t}` is no section of PROMPT.md")
        elif NOTE.match(t):
            kind = tree.kind(t)
            if kind not in RULE_KINDS:
                out.append(f"{rid}: source `{t}` is a {kind or 'missing'} note; a rule's source is a decision or adjudication note")
        elif t.endswith(".md"):
            if tree.read(t) is None:
                out.append(f"{rid}: source `{t}` does not exist")
        elif m := SOURCE_SECTION.match(t):
            name = re.escape(m.group(1))
            if not re.search(rf"(?m)^#+ {name}\s*$|^\*\*{name}\*\*", claude):
                out.append(f"{rid}: source `{t}` is no section of CLAUDE.md")
        else:
            out.append(f"{rid}: source `{t}` is none of the source forms")
    return out


def enforced_findings(row: list[str], tree: Tree) -> list[str]:
    if len(row) != 6:
        return [f"{row[0] if row else '?'}: an enforced row has 6 columns, this has {len(row)}"]
    rid, _, source, enforcer, test, also = row
    out = source_findings(rid, source, tree)
    if not enforcer or enforcer == "none":
        return out + [f"{rid}: names no enforcer"]
    if any(sep in enforcer for sep in (",", ";", " and ", " or ")):
        return out + [f"{rid}: names more than one enforcer `{enforcer}`: one function enforces a rule, a second goes in `Also enforced by` with its defect note"]
    out += location_findings(rid, "enforcer", enforcer, tree, symbol_required=True)
    if not test:
        out.append(f"{rid}: names no property test")
    else:
        out += location_findings(rid, "property test", test, tree, symbol_required=False, is_test=True)
    for part in (p.strip() for p in also.split(";") if p.strip()):
        m = ALSO.match(part)
        if not m:
            out.append(f"{rid}: `Also enforced by` entry `{part}` is not `` `path#symbol` (PB<n>) ``")
            continue
        out += location_findings(rid, "second enforcer", m.group("loc"), tree, symbol_required=True)
        if m.group("loc") == enforcer:
            out.append(f"{rid}: the second enforcer is the first")
        if tree.kind(m.group("note")) != "defect":
            out.append(f"{rid}: the duplication note {m.group('note')} is no defect note of the register")
    return out


def judgment_findings(row: list[str], tree: Tree) -> list[str]:
    if len(row) != 4:
        return [f"{row[0] if row else '?'}: a judgment row has 4 columns, this has {len(row)}"]
    rid, _, source, reviewer = row
    out = source_findings(rid, source, tree)
    if tree.read(reviewer) is None:
        out.append(f"{rid}: reviewer `{reviewer}` does not exist")
    return out


def judge(doc: str | None, tree: Tree) -> list[str]:
    if doc is None:
        return [f"{DOC} does not exist"]
    out: list[str] = []
    enforced = [cells(l) for l in doc.split("\n") if ENFORCED_ROW.match(l)]
    judgment = [cells(l) for l in doc.split("\n") if JUDGMENT_ROW.match(l)]
    ids = [r[0] for r in enforced + judgment]
    out += [f"{i}: the id is used twice" for i in sorted({i for i in ids if ids.count(i) > 1})]
    if len(enforced) < MIN_ENFORCED:
        out.append(f"only {len(enforced)} enforced rows (the floor is {MIN_ENFORCED}): a table that lost its rows is not a pass")
    if len(judgment) < MIN_JUDGMENT:
        out.append(f"only {len(judgment)} judgment rows (the floor is {MIN_JUDGMENT})")
    for row in enforced:
        out += enforced_findings(row, tree)
    for row in judgment:
        out += judgment_findings(row, tree)
    return out


def main(argv: list[str] | None = None) -> int:
    if (argv if argv is not None else sys.argv[1:]) != ["--check"]:
        print(__doc__)
        return 2
    tree = disk(REPO)
    findings = judge(tree.read(DOC), tree)
    for f in findings:
        print(f"RED  {f}")
    if findings:
        print(f"{VERDICT}RED - {len(findings)} finding(s) in {DOC} ===")
        return 1
    print(f"{VERDICT}GREEN - every owner rule in {DOC} has one enforcing function that exists and a property test that exists ===")
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
