#!/usr/bin/env python3
"""THE CITATION OF A 2023 RULE AT COBOL-2002 AND COBOL-2014, DERIVED FROM THE TRANSCRIPTIONS
(docs/VERSION_TEST_MATRIX_DESIGN.md P2.3a, "an edition with no such rule"; kb/Work PB7540).

    python scripts/spec/iso_rule_chains.py --write     # regenerate src/WiseOwl.Cobol.Editions/RuleChains.Iso.g.cs
    python scripts/spec/iso_rule_chains.py --check     # the generated file is what the transcriptions derive

A diagnostic cites the rule of the edition in force. The lineage links only 1985 to 2023 (`rule_chains.py`), so the
three ISO editions are joined here by the one fact that makes two rules the same rule: the SAME WORDS under the same
subject. A 2023 rule (or sub-item) maps to the 2002 (2014) rule of the same kind whose normalized text is identical,
when exactly one such rule exists in that edition and the two clauses carry the same subject (the nearest heading
above the rules block: `ADD statement`, `PICTURE clause`; one subject's words may extend the other's, as 2023's
`simple relation conditions` extends 2014's `relation conditions`). A 2023 CLAUSE maps to the clause of that edition
whose whole heading path is the same. Anything else (a rule reworded, renumbered into another subject, a clause
retitled) has no derived counterpart: the message that cites it chooses its words by edition at its site
(`EditionInfo.Cite`), as P2.3a(d) asks.

`EditionInfo.CitingInForce` reads the generated maps: at 2002 and 2014 it rewrites every §2023 citation of a message
to the edition's own when every one of them has a derived counterpart, so a message names its 2023 rule once and
cites the edition in force wherever the words are the same.
"""
from __future__ import annotations

import argparse
import collections
import pathlib
import re
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import cite  # noqa: E402  (the rule books of each edition)
import citation  # noqa: E402  (the one citation parser and writer)
from inventory_schema import REPO  # noqa: E402
sys.path.append(str(pathlib.Path(__file__).resolve().parents[1]))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402

GENERATED_REL = "src/WiseOwl.Cobol.Editions/RuleChains.Iso.g.cs"
SOURCE, TARGETS = 2023, (2002, 2014)
#: The fewest words a rule's text has for its identity to mean anything: "Reserved." or "See 8.4." is no rule's own.
MIN_WORDS = 4
#: The headings that name a block of a clause rather than its subject.
GENERIC = frozenset({"syntax rule", "general rule", "general", "argument rule", "returned value"})


def _title(t: str) -> str:
    t = t.lower().strip().rstrip(".")
    t = t.replace("working draft ", "")
    t = re.sub(r"\s+", " ", t)
    return re.sub(r"\b(rules|formats|values)\b", lambda m: m[1][:-1], t)


class Book:
    """One edition's rules by citation, and each locator's heading path."""

    def __init__(self, edition: int):
        self.edition = edition
        self.book = cite.rule_book(edition)
        self.titles: dict[str, str] = {}
        for loc, title, _s, _e in self.book.regions:
            self.titles.setdefault(loc, _title(title or ""))

    def path(self, loc: str) -> tuple[str, ...]:
        parts = loc.split(".")
        return tuple(self.titles[p] for i in range(1, len(parts) + 1) if (p := ".".join(parts[:i])) in self.titles)

    def subject(self, loc: str) -> list[str]:
        named = [t for t in self.path(loc) if t not in GENERIC]
        return named[-1].split() if named else []

    def units(self) -> dict[str, str]:
        """Each numbered rule and sub-item, by citation, to its normalized text."""
        out: dict[str, str] = {}
        for loc, rules in self.book.rules.items():
            for r in rules:
                if not cite.cited_by_number(r):
                    continue
                out[f"§{self.edition}:{loc} {r.designator}"] = _text(cite.norm(r.text))
                for p in self.book.item_paths(r):
                    if p:
                        out[f"§{self.edition}:{loc} {r.designator}{cite.render_path(p)}"] = _text(self.book.text_of(r, p)[0])
        return out


def _text(t: str) -> str:
    """A rule's words without what a book read by its printed labels keeps beside them and a catalog's text does not: the
    number it is printed under (`7)`) and the heading of the format block that follows the last rule of one (`Format 3:`).
    A sub-item's letter is not stripped: normalized, `a)` is the article `a`."""
    return re.sub(r" format \d+$", "", re.sub(r"^\d+ ", "", t))


def _kind(c: str) -> str:
    return citation.parse(c).rule[:2]


def _same_subject(a: list[str], b: list[str]) -> bool:
    n = min(len(a), len(b))
    return n > 0 and (a[:n] == b[:n] or a[-n:] == b[-n:])


def derive() -> dict[int, tuple[dict[str, str], dict[str, str]]]:
    """For each target edition: (2023 rule citation -> its rule's citation there, 2023 clause -> that clause there)."""
    src = Book(SOURCE)
    src_units = src.units()
    out = {}
    for e in TARGETS:
        tgt = Book(e)
        by_text: dict[tuple[str, str], list[str]] = collections.defaultdict(list)
        for c, t in tgt.units().items():
            by_text[(_kind(c), t)].append(c)
        rules: dict[str, str] = {}
        for c, t in src_units.items():
            if len(t.split()) < MIN_WORDS:
                continue
            hits = by_text.get((_kind(c), t), [])
            if len(hits) == 1 and _same_subject(src.subject(citation.parse(c).locator), tgt.subject(citation.parse(hits[0]).locator)):
                rules[c] = hits[0]
        by_path: dict[tuple[str, ...], list[str]] = collections.defaultdict(list)
        for loc in tgt.titles:
            by_path[tgt.path(loc)].append(loc)
        clauses = {f"§{SOURCE}:{loc}": f"§{e}:{hits[0]}" for loc in src.titles
                   if len(hits := by_path.get(src.path(loc), [])) == 1}
        out[e] = (rules, clauses)
    return out


def _cs(s: str) -> str:
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'


def _order(item: tuple[str, str]) -> tuple:
    c = citation.parse(item[0])
    return tuple(int(p) if p.isdigit() else ord(p) for p in c.locator.split(".")), c.rule or ""


def render_cs(derived) -> str:
    lines = [
        "// <auto-generated>",
        "// Generated by scripts/spec/iso_rule_chains.py --write from the 2002, 2014 and 2023 transcriptions and rule catalogs",
        "// — DO NOT EDIT; re-run the script (iso_rule_chains.py --check holds this file equal to what they derive).",
        "// </auto-generated>",
        "using System.Collections.Frozen;",
        "",
        "namespace WiseOwl.Cobol.Editions;",
        "",
        "internal static partial class RuleChains",
        "{",
    ]
    for e in TARGETS:
        rules, clauses = derived[e]
        lines += [
            f"    /// <summary>Each 2023 rule whose words COBOL-{e} prints under the same subject, by its citation, mapped to the {e} rule's.</summary>",
            f"    private static readonly FrozenDictionary<string, string> Rules{e} = new Dictionary<string, string>(StringComparer.Ordinal)",
            "    {",
            *[f"        [{_cs(k)}] = {_cs(v)}," for k, v in sorted(rules.items(), key=_order)],
            "    }.ToFrozenDictionary(StringComparer.Ordinal);",
            "",
            f"    /// <summary>Each 2023 clause whose heading path COBOL-{e} prints, by its citation, mapped to the {e} clause's.</summary>",
            f"    private static readonly FrozenDictionary<string, string> Clauses{e} = new Dictionary<string, string>(StringComparer.Ordinal)",
            "    {",
            *[f"        [{_cs(k)}] = {_cs(v)}," for k, v in sorted(clauses.items(), key=_order)],
            "    }.ToFrozenDictionary(StringComparer.Ordinal);",
            "",
        ]
    lines[-1:] = ["}", ""]
    return "\n".join(lines)


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description="The citation of a 2023 rule at COBOL-2002 and COBOL-2014 (kb/Work PB7540).")
    mode = ap.add_mutually_exclusive_group(required=True)
    mode.add_argument("--check", action="store_true")
    mode.add_argument("--write", action="store_true")
    a = ap.parse_args(argv)
    derived = derive()
    text = render_cs(derived)
    counts = ", ".join(f"{e}: {len(r)} rules, {len(c)} clauses" for e, (r, c) in derived.items())
    target = REPO / GENERATED_REL
    if a.write:
        target.write_bytes(text.encode("utf-8"))
        print(f"wrote {GENERATED_REL} ({counts})")
        return 0
    ok = target.is_file() and target.read_text(encoding="utf-8") == text
    print(f"iso rule chains ({counts})")
    print(f"=== ISO RULE CHAINS: {'GREEN' if ok else 'RED — the generated file is not what the transcriptions derive: --write'} ===")
    return 0 if ok else 1


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
