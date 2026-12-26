#!/usr/bin/env python3
"""THE CITATION OF A RULE AT COBOL-85, DERIVED FROM THE RULE LINEAGE
(DESIGN-spec-conformance-review.md section 10.2, "each diagnostic's citation at each edition").

    python scripts/spec/rule_chains.py --write       # regenerate src/WiseOwl.Cobol.Editions/RuleChains.g.cs
    python scripts/spec/rule_chains.py --check       # the gate audit (RULE CHAINS)
    python scripts/spec/rule_chains.py --list        # the hand citations that differ from their chain, for a reader

Its cases are scripts/selftests/spec/rule_chains/.

A diagnostic cites the rule of the edition in force (kb/Work PB4950). The lineage already records which 1985 rule
carries into which 2023 rule: each 1985 row's change record (`next`, `lineage.py`) names the 2023 rules it becomes in
its `to`. Walking that link backwards gives a 2023 rule's citation at COBOL-85 when exactly ONE 1985 rule's record
names it: that rule is the 2023 rule's own at 85. Where several 1985 rules carry into one 2023 rule (2023 merged them:
the REPORT clauses of 1985's Communication and Report Writer modules, a PICTURE rule split over a syntax and two general
rules), which of them a diagnostic violates is the diagnostic's own fact, which no change record states, so the site
chooses it by hand. A 2023 rule no record names is NEW (`lineage.new_rules`): COBOL-85 has no rule of its
own for it, and its 2023 citation stands at every edition. This script derives that map, the CHAIN, and writes it into
the compiler as `RuleChains.g.cs`, which `EditionInfo.CiteByChain` / `CiteRuleByChain` read: a call site names its 2023
rule once and never writes its 1985 counterpart by hand.

THE AUDIT (`--check`), each a finding:

- the generated file is not what the lineage derives now (a change record or a catalog moved: `--write`);
- a `CiteByChain` / `CiteRuleByChain` call whose argument is not ONE string literal naming a 2023 rule with a numbered
  designator (`§2023:14.9.43.3 SR4`), or whose rule's chain is not citable (a 1985 rule it comes from has no designator
  a citation can name, an unnumbered paragraph or a general format);
- a hand two-arm call `Cite("§1985:X", "§2023:Y")` / `CiteRule(...)` whose X is exactly what Y's chain derives: a second
  mechanism for a fact the lineage holds, written `CiteByChain("§2023:Y")` instead;
- a held edition other than 1985 is linked into the lineage: the chain then has an edition between, which this
  script does not compose yet.

A hand pair whose X DIFFERS from Y's chain is not refused: it is a judgment the lineage does not record (a composite
citation, a 1985 rule stating the same requirement under another subject's number), or a defect of the code or of the
record. `--list` prints each, for a reader to settle; `--check` prints their count.

Only 1985 to 2023 is derived: the lineage links no other pair yet (`inventory_schema.Edition.linked`, kb/Work PB5256),
so a chain call names its 2002 and 2014 rules itself (`CiteByChain(<2023 rule>, y2002: <2002 rule>, y2014: <2014 rule>)`); one that
does not cites the 2023 rule at those editions, as a two-arm hand call does (`TwoArmCiteRatchetDriftTests` counts both). The rules are read through the one view (`inventory_view.inventory`) and cited through the one citation writer
(`citation.render`, `citation.rule_designator`); no code here spells a change record's kind.
"""
from __future__ import annotations

import argparse
import pathlib
import re
import subprocess
import sys
from collections.abc import Iterable, Mapping
from typing import Any, NamedTuple

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import citation  # noqa: E402  (the one citation parser and writer)
from inventory_schema import REPO  # noqa: E402
sys.path.append(str(pathlib.Path(__file__).resolve().parents[1]))  # scripts/, for standard_streams
import gen_diagnostics  # noqa: E402  (the rows of the diagnostics, whose arms cite by edition)
from standard_streams import ensure_utf8  # noqa: E402

GENERATED_REL = "src/WiseOwl.Cobol.Editions/RuleChains.g.cs"
SOURCES_REL = "src"
OLDER, NEWER = 1985, 2023
#: The catalog kinds whose rules are numbered and cited by a designator (`SR4`, `GR2`): `citation.RULE_KINDS` without
#: `Format` and `Table`, which name a clause's diagram or table rather than one rule.
NUMBERED_KINDS = frozenset({"SR", "GR", "AR", "RV"})

_LIT = r'"((?:[^"\\]|\\.)*)"'
#: A chain call, and its argument when that is one string literal; the 2002 and 2014 arms, which the lineage does not derive,
#: may follow it as `y2002: "…", y2014: "…"`.
CHAIN_CALL = re.compile(r"\.Cite(?:Rule)?ByChain\(")
CHAIN_LITERAL = re.compile(r"\s*" + _LIT + r"\s*(?:,\s*y2002:\s*" + _LIT + r"\s*,\s*y2014:\s*" + _LIT + r"\s*)?\)")
#: A hand two-arm call whose arms are each one literal: `.Cite("§1985:<rule>", "§2023:<rule>")`, `.CiteRule(...)`, or a helper
#: that takes the edition's source first and passes the two arms on (`CiteAt(recognizer, "§1985:<rule>", "§2023:<rule>")`).
HAND_PAIR = re.compile(r'\bCite(Rule)?(?:At)?\(\s*(?:\w+\s*,\s*)?"(?P<y1985>(?:[^"\\]|\\.)*)"\s*,\s*"(?P<later>(?:[^"\\]|\\.)*)"\s*\)')

Row = Mapping[str, Any]


class Chains(NamedTuple):
    """The derived map: each citable 2023 rule exactly one 1985 record names -> that 1985 rule's citation (`table`); the
    citable 2023 rules no record names (`new`: their 2023 citation stands); those several 1985 records name (`several`:
    the site chooses which one it violates); those whose one 1985 rule no designator names (`uncitable`)."""
    table: dict[str, str]
    new: frozenset[str]
    several: frozenset[str]
    uncitable: frozenset[str]


def cited(row: Row, year: int) -> str | None:
    """The citation of the catalog rule `row` of edition `year` by its numbered designator (`§1985:VI.6.25.3 SR3`), or
    None when it has none: a general format, a table, or an unnumbered paragraph whose id ends in `p1` or `T1.1`."""
    kind, n = row.get("kind"), row.get("ordinal")
    if kind not in NUMBERED_KINDS or not isinstance(n, int):
        return None
    sub = row.get("sublist") or 1
    designator = citation.rule_designator(kind, n, sub)
    if not row["rule-id"].endswith("-" + (str(n) if sub == 1 else f"L{sub}.{n}")):
        return None
    head = row["rule-id"].split("-", 1)[0]
    return citation.render(citation.Citation(int(head) if head.isdigit() else year, row["section"], designator))


def derive(older: Iterable[Row], newer: Iterable[Row]) -> Chains:
    """THE CHAIN, its one definition: each rule of `newer` (the 2023 catalog's rows) mapped to the rules of `older` (the
    1985 rows, each with its change record `next`) whose record names it in `to`, when there is exactly one."""
    olds = list(older)
    came_from: dict[str, list[Row]] = {}
    for r in olds:
        for t in (r.get("next") or {}).get("to") or []:
            came_from.setdefault(t, []).append(r)
    table: dict[str, str] = {}
    new: set[str] = set()
    several: set[str] = set()
    uncitable: set[str] = set()
    for r in newer:
        c = cited(r, NEWER)
        if c is None:
            continue
        sources = came_from.get(r["rule-id"])
        if not sources:
            new.add(c)
            continue
        if len(sources) > 1:
            several.add(c)
        elif (old := cited(sources[0], OLDER)) is None:
            uncitable.add(c)
        else:
            table[c] = old
    return Chains(table, frozenset(new), frozenset(several), frozenset(uncitable))


def _cs_literal(s: str) -> str:
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'


def render_cs(chains: Chains) -> str:
    """The generated C# of `chains`: one frozen map from a 2023 rule's citation to its COBOL-85 citation."""
    lines = [
        "// <auto-generated>",
        "// Generated by scripts/spec/rule_chains.py --write from the rule lineage (the 1985 rules' change records joined with",
        "// the 1985 and 2023 rule catalogs) — DO NOT EDIT; re-run the script. The gate's RULE CHAINS audit",
        "// (rule_chains.py --check) holds this file equal to the lineage (kb/Work PB6385).",
        "// </auto-generated>",
        "using System.Collections.Frozen;",
        "",
        "namespace WiseOwl.Cobol.Editions;",
        "",
        "internal static partial class RuleChains",
        "{",
        "    /// <summary>Each 2023 rule exactly one 1985 rule carries into, by its citation, mapped to that 1985 rule's citation.</summary>",
        "    private static readonly FrozenDictionary<string, string> Cobol85 = new Dictionary<string, string>(StringComparer.Ordinal)",
        "    {",
    ]
    lines += [f"        [{_cs_literal(k)}] = {_cs_literal(v)}," for k, v in sorted(chains.table.items(), key=_order)]
    lines += ["    }.ToFrozenDictionary(StringComparer.Ordinal);", "}", ""]
    return "\n".join(lines)


def _order(item: tuple[str, str]) -> tuple:
    """A citation's sort key: its clause numerically, then its designator."""
    c = citation.parse(item[0])
    return tuple(int(p) for p in c.locator.split(".")), c.rule or ""


# -- the call sites -----------------------------------------------------------------------------------------------------

class Finding(NamedTuple):
    where: str
    text: str

    def __str__(self) -> str:
        return f"{self.where}: {self.text}"


def _line(text: str, at: int) -> int:
    return text.count("\n", 0, at) + 1


def underivable(rule: str, chains: Chains) -> str | None:
    """Why the lineage derives no one 1985 citation of the 2023 rule `rule`, or None when it does."""
    if rule in chains.several:
        return f"several 1985 rules carry into {rule}: name the one this site violates with Cite(y1985, later)"
    if rule in chains.uncitable:
        return (f"the 1985 rule that carries into {rule} has no designator (a paragraph or a general format): cite its 1985 text by hand "
                "with Cite(y1985, later)")
    if rule not in chains.table and rule not in chains.new:
        return f"{rule!r} is not a 2023 rule with a numbered designator (§2023:<clause> SR<n>)"
    return None


def arm_findings(citations: Iterable[tuple[str, Row]], chains: Chains) -> list[Finding]:
    """The findings of the diagnostic arms' `citations`, each with where it stands: an absent `y1985` is the chain's, so the chain derives
    it, and one that is written differs from the chain."""
    found = []
    for where, slots in citations:
        y1985, later = slots["y1985"], slots["later"]
        if y1985 is None:
            if fault := underivable(later, chains):
                found.append(Finding(where, fault))
        elif chains.table.get(later) == y1985:
            found.append(Finding(where, f"y1985 {y1985!r} writes by hand what the lineage derives from {later}: write null"))
    return found


def site_findings(rel: str, text: str, chains: Chains) -> tuple[list[Finding], list[Finding]]:
    """The findings of one source file (`rel`, its `text`), and its hand pairs that differ from their chain (for `--list`)."""
    found: list[Finding] = []
    differ: list[Finding] = []
    for m in CHAIN_CALL.finditer(text):
        where = f"{rel}:{_line(text, m.start())}"
        lit = CHAIN_LITERAL.match(text, m.end())
        if lit is None:
            found.append(Finding(where, "a chain call's argument is one string literal naming a 2023 rule, so this audit can "
                                        "read it"))
            continue
        if fault := underivable(lit[1], chains):
            found.append(Finding(where, fault))
    for m in HAND_PAIR.finditer(text):
        y1985, later = m["y1985"], m["later"]
        derived = chains.table.get(later)
        where = f"{rel}:{_line(text, m.start())}"
        if derived is not None and derived == y1985:
            found.append(Finding(where, f"Cite{m[1] or ''}({y1985!r}, {later!r}) writes by hand what the lineage derives: "
                                        f"Cite{m[1] or ''}ByChain({later!r})"))
        elif derived is not None:
            differ.append(Finding(where, f"{later} at 85: the code cites {y1985!r}, the chain derives {derived!r}"))
        elif later in chains.new and y1985.startswith("§1985:"):
            differ.append(Finding(where, f"{later} is NEW at 2023 by the lineage; the code cites {y1985!r} at 85"))
    return found, differ


def tracked_sources(root: pathlib.Path) -> list[str]:
    out = subprocess.run(["git", "-C", str(root), "ls-files", "--", f"{SOURCES_REL}/*.cs"], capture_output=True,
                         text=True, encoding="utf-8", check=True).stdout
    return [p for p in out.splitlines() if p and p != GENERATED_REL]


def repository_chains(root: pathlib.Path = REPO) -> tuple[Chains, list[Finding]]:
    """The chains of the working tree's lineage, and a finding for each linked edition this script does not compose."""
    import inventory_view  # noqa: PLC0415  (the one view; imported here so the planted cases need no store)
    from inventory_schema import SCHEMA_REL, load_schema  # noqa: PLC0415
    schema = load_schema()
    linked = sorted(e.year for e in schema.all_editions if e.held and e.linked)
    extra = [Finding(SCHEMA_REL,
                     f"edition {y} is linked into the lineage: a chain now passes through it, and rule_chains.py derives "
                     f"only {OLDER} to {NEWER} (kb/Work PB5922)") for y in linked if y not in (OLDER, NEWER)]
    return derive(inventory_view.inventory(OLDER, schema), inventory_view.inventory(NEWER, schema)), extra


def audit(root: pathlib.Path = REPO) -> tuple[list[Finding], list[Finding], Chains]:
    chains, found = repository_chains(root)
    generated = root / GENERATED_REL
    if not generated.is_file() or generated.read_text(encoding="utf-8") != render_cs(chains):
        found.append(Finding(GENERATED_REL, "is not what the lineage derives: run `python scripts/spec/rule_chains.py --write`"))
    differ: list[Finding] = []
    for rel in tracked_sources(root):
        f, d = site_findings(rel, (root / rel).read_text(encoding="utf-8"), chains)
        found += f
        differ += d
    return found + arm_findings(gen_diagnostics.arm_citations(gen_diagnostics.read(root)), chains), differ, chains


def check() -> int:
    found, differ, chains = audit()
    print(f"rule chains: {len(chains.table)} 2023 rules with one 1985 rule, {len(chains.several)} with several, "
          f"{len(chains.uncitable)} whose one 1985 rule has no designator, {len(chains.new)} NEW at 2023; {len(differ)} hand "
          "citation(s) differ from their chain (--list)")
    for f in found:
        print(f"  ✗ {f}")
    print(f"=== RULE CHAINS: {'GREEN' if not found else f'RED — {len(found)} finding(s)'} ===")
    return 1 if found else 0


def listing() -> int:
    _, differ, _ = audit()
    for f in differ:
        print(f)
    return 0


def write() -> int:
    chains, _ = repository_chains()
    (REPO / GENERATED_REL).write_bytes(render_cs(chains).encode("utf-8"))
    print(f"wrote {GENERATED_REL}: {len(chains.table)} chains")
    return 0


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description="The citation of a rule at COBOL-85, derived from the rule lineage (kb/Work PB6385).")
    mode = ap.add_mutually_exclusive_group(required=True)
    mode.add_argument("--check", action="store_true")
    mode.add_argument("--write", action="store_true")
    mode.add_argument("--list", action="store_true")
    a = ap.parse_args(argv)
    return write() if a.write else listing() if a.list else check()


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
