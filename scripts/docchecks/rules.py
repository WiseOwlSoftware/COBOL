"""docchecks/rules.py - docs/OWNER_RULES.md against the tree: every owner rule has exactly one enforcing function.

The table lists each standing rule of the owner with the ONE function that enforces it and the property test that fails when the
rule is broken (a rule only a reader can judge names its reviewer role instead). The checks hold the table to the tree:

- an enforced row names exactly one enforcer, a `path#symbol` whose file exists and defines the symbol;
- its property test names an existing file, and an existing symbol when it names one;
- every source resolves: a `CLAUDE.md` rule number or section, a `MANDATORY-PRACTICES` row, a `PROMPT.md` section, a document
  path, or a decision or adjudication note of `kb/Work/`;
- a second enforcing function (the `Also enforced by` column) names a defect note that records the duplication, and the function exists;
- a judgment row names a reviewer file that exists;
- the table holds at least the floor of rows, so a table that lost its rows is not read as a pass.

Every check is a pure function of the table text and a `Tree` (what the files and the register hold), so the self-test plants each
violation in fabricated inputs and requires the finding back.
"""
from __future__ import annotations

import re
from collections.abc import Callable
from dataclasses import dataclass
from pathlib import Path

from . import common
from .common import Check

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


CHECKS = (Check("OWNER RULES: each rule has one enforcing function and a property test",
                lambda root: judge(disk(root).read(DOC), disk(root))),)


def self_test() -> list[str]:
    files = {
        "CLAUDE.md": "## The rules\n1. **First rule.**\n## Testing and landing\n**Prove your work**\n",
        "PROMPT.md": "## 2. What done means\n",
        PRACTICES: "| P1 | a practice |\n",
        "a.py": "def enforce():\n    pass\nNAME = 1\nclass K:\n    pass\n",
        "t.py": "def case_one():\n    pass\n",
        "b.py": "def other():\n    pass\n",
        "d/design.md": "text\n",
        ".claude/agents/r.md": "reviewer\n",
        "C.cs": "class Rule { void Run(int x) { } }\n",
    }
    kinds = {"PB11": "decision", "PB12": "defect", "PB13": "analysis"}
    tree = Tree(files.get, kinds.get)

    def row(**over: str) -> str:
        base = {"id": "OR01", "rule": "r", "source": "CLAUDE.md rule 1", "enforcer": "`a.py#enforce`", "test": "`t.py#case_one`", "also": ""}
        base.update(over)
        return "| " + " | ".join(base.values()) + " |"

    def run(*rows: str, judgment: str = "| OJ01 | r | CLAUDE.md rule 1 | `.claude/agents/r.md` |") -> list[str]:
        global MIN_ENFORCED, MIN_JUDGMENT
        saved = MIN_ENFORCED, MIN_JUDGMENT
        MIN_ENFORCED, MIN_JUDGMENT = 1, 1
        try:
            return judge("\n".join([*rows, judgment]), tree)
        finally:
            MIN_ENFORCED, MIN_JUDGMENT = saved

    def one(findings: list[str], needle: str) -> bool:
        return len(findings) == 1 and needle in findings[0]

    return common.self_test_arms([
        ("a sound table has no finding", run(row()), []),
        ("a rule with no enforcer is a finding", one(run(row(enforcer="")), "names no enforcer"), True),
        ("an enforcer that is `none` is a finding", one(run(row(enforcer="none")), "names no enforcer"), True),
        ("two enforcers are a finding", one(run(row(enforcer="`a.py#enforce`, `b.py#other`")), "more than one enforcer"), True),
        ("an enforcer file that is gone is a finding", one(run(row(enforcer="`gone.py#enforce`")), "does not exist"), True),
        ("an enforcer symbol that is gone is a finding", one(run(row(enforcer="`a.py#removed`")), "defines no `removed`"), True),
        ("an enforcer with no symbol is a finding", one(run(row(enforcer="`a.py`")), "names no `#symbol`"), True),
        ("a module-level name and a class are enforcers", run(row(enforcer="`a.py#NAME`"), row(id="OR02", enforcer="`a.py#K`")), []),
        ("a C# method is an enforcer", run(row(enforcer="`C.cs#Run`")), []),
        ("a property test file that is gone is a finding", one(run(row(test="`gone.py`")), "does not exist"), True),
        ("a property test case that is gone is a finding", one(run(row(test="`t.py#case_two`")), "defines no `case_two`"), True),
        ("a property test with no name is a finding", one(run(row(test="")), "names no property test"), True),
        ("a source that is no rule number is a finding", one(run(row(source="CLAUDE.md rule 9")), "no numbered rule"), True),
        ("a source that is no practice row is a finding", one(run(row(source="MANDATORY-PRACTICES P9")), "no row"), True),
        ("a source that is no prompt section is a finding", one(run(row(source="PROMPT.md §7")), "no section of PROMPT.md"), True),
        ("a source that is a defect note is a finding", one(run(row(source="PB12")), "defect note"), True),
        ("a source that is a decision note is sound", run(row(source="PB11; MANDATORY-PRACTICES P1; PROMPT.md §2; d/design.md")), []),
        ("a source that is a named CLAUDE.md section is sound", run(row(source="CLAUDE.md Prove your work")), []),
        ("a second enforcer with its defect note is sound", run(row(also="`b.py#other` (PB12)")), []),
        ("a second enforcer with no defect note is a finding", one(run(row(also="`b.py#other` (PB11)")), "no defect note"), True),
        ("a second enforcer in the wrong form is a finding", one(run(row(also="`b.py#other`")), "is not"), True),
        ("a second enforcer that is gone is a finding", one(run(row(also="`b.py#gone` (PB12)")), "defines no `gone`"), True),
        ("a reviewer that is gone is a finding", one(run(row(), judgment="| OJ01 | r | CLAUDE.md rule 1 | `.claude/agents/x.md` |"), "reviewer"), True),
        ("a repeated id is a finding", one(run(row(), row()), "used twice"), True),
        ("a table below its floor is a finding", len(judge("| OR01 | r |\n", tree)) > 0, True),
        ("a missing document is a finding", judge(None, tree), [f"{DOC} does not exist"]),
    ])
