#!/usr/bin/env python3
"""THE CITATION OF A 2023 RULE AT COBOL-2002 AND COBOL-2014, DERIVED FROM THE TRANSCRIPTIONS
(docs/VERSION_TEST_MATRIX_DESIGN.md P2.3a, "an edition with no such rule"; kb/Work PB7540).

    python scripts/spec/iso_rule_chains.py --write     # regenerate the compiler's map and the run time's
    python scripts/spec/iso_rule_chains.py --check     # both are what the transcriptions derive (doc_audits.py runs it)

A diagnostic cites the rule of the edition in force. The lineage links only 1985 to 2023 (`rule_chains.py`), so the
three ISO editions are joined here by the one fact that makes two rules the same rule: the SAME WORDS under the same
subject. A 2023 rule (or sub-item) maps to the 2002 (2014) rule of the same kind whose normalized text is identical,
when exactly one such rule exists in that edition in a clause of the same subject (the nearest heading
above the rules block: `ADD statement`, `PICTURE clause`; one subject's words may extend the other's, as 2023's
`simple relation conditions` extends 2014's `relation conditions`). A 2023 CLAUSE maps to the clause of that edition
whose whole heading path is the same. Anything else (a rule reworded, renumbered into another subject, a clause
retitled) has no derived counterpart: the message that cites it chooses its words by edition at its site
(`EditionInfo.Cite`), as P2.3a(d) asks.

`EditionInfo.CitingInForce` reads the generated maps: at 2002 and 2014 it rewrites every §2023 citation of a message
to the edition's own when every one of them has a derived counterpart, so a message names its 2023 rule once and
cites the edition in force wherever the words are the same.

THE RUN TIME'S MESSAGES (kb/Work PB7733) are restated by the same maps, in the edition of the element that is running
(`IsoCitations.InForce`). The run time ships with every program, so its table holds only the rules its own texts and the texts
the lowering hands it cite: the derived counterparts, and those `run-time-citation-arms.json` states where the words differ. A
rule with neither is refused, so no run-time message keeps a 2023 number at COBOL-2002 or COBOL-2014 unnoticed.
"""
from __future__ import annotations

import argparse
import collections
import json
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
RUN_TIME_REL = "src/WiseOwl.Cobol.Runtime/Exceptions/IsoCitations.g.cs"
ARMS = pathlib.Path(__file__).with_name("run-time-citation-arms.json")
#: The projects whose string literals can reach a run-time message, and whether every rule they cite needs a counterpart: most
#: of the lowering's literals are comments of the generated program.
RUN_TIME_TEXTS = (("src/WiseOwl.Cobol.Runtime", True), ("src/WiseOwl.Cobol.Lowering", False))
#: Tables with a row per edition: the row is chosen before a message is made.
EDITION_TABLES = frozenset({"ConformanceClauses.cs", "MoveValidity.cs", "DialectBehavior.cs"})
#: A clause a run-time text names without its edition, which nothing could restate (`ISO 14.9.39.4 GR3`).
UNMARKED = re.compile(r"\bISO(?:/IEC 1989)?(?::\d{4}| \d{4})? (?:\d{1,2}(?:\.\d+)+|[A-F]\.\d)")
TRAILING_COMMENT = re.compile(r"\s//(?!/).*$")
DESIGNATOR = re.compile(r"(?:SR|GR|AR|RV) ?\d+[a-z]?")
CITED = re.compile(
    r"§2023:(?P<loc>[A-Z0-9]+(?:\.[A-Z0-9]+)*)(?![a-z])"
    r"(?: (?P<rule>(?:SR|GR|AR|RV) ?(?:L\d+\.\d+|\d+)(?:\.?(?:[a-z]|\d+))*(?![a-z]))| (?P<other>Format \d|Table \S|item \S|p\d))?"
    r"(?P<chain>(?:\s*(?:[/,;&–-]|\band\b|\bor\b)\s*(?:SR|GR|AR|RV) ?\d{1,3}[a-z]?)*)")
SOURCE, TARGETS = 2023, (2002, 2014)
#: The fewest words a rule's text has for its identity to mean anything: "Reserved." or "See 8.4." is no rule's own.
MIN_WORDS = 4
#: An intrinsic function's blocks as 2002 and 2014 head them, by 2023's heading ("Argument rules") or the shorter one.
FUNCTION_BLOCKS = {"arguments": "argument rule", "arguments rule": "argument rule", "returned value rule": "returned value"}
#: The headings that name a block of a clause rather than its subject.
GENERIC = frozenset({"syntax rule", "general rule", "general", "argument rule", "returned value"})


def _title(t: str) -> str:
    t = t.lower().strip().rstrip(".")
    t = t.replace("working draft ", "")
    t = re.sub(r"\s+", " ", t)
    t = re.sub(r"\b(rules|formats|values)\b", lambda m: m[1][:-1], t)
    return FUNCTION_BLOCKS.get(t, t)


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
            subject = src.subject(citation.parse(c).locator)
            hits = [h for h in by_text.get((_kind(c), t), []) if _same_subject(subject, tgt.subject(citation.parse(h).locator))]
            if len(hits) == 1:
                rules[c] = hits[0]
        by_path: dict[tuple[str, ...], list[str]] = collections.defaultdict(list)
        for loc in tgt.titles:
            by_path[tgt.path(loc)].append(loc)
        clauses = {f"§{SOURCE}:{loc}": f"§{e}:{hits[0]}" for loc in src.titles
                   if len(hits := by_path.get(src.path(loc), [])) == 1}
        out[e] = (rules, clauses)
    return out


def code_lines(text: str):
    """The lines of a source that can hold a string literal, by number, without their comments."""
    for n, line in enumerate(text.split("\n"), 1):
        if '"' in line and not line.lstrip().startswith(("//", "*")):
            yield n, TRAILING_COMMENT.sub("", line)


def cited_in(line: str) -> list[str]:
    """The 2023 rules and clauses one line of code cites. A Format, Table or item number is no rule: `Restate` leaves such a
    message whole."""
    out = []
    for m in CITED.finditer(line):   # over the line, not its literals: a literal may stand in another's hole
        if m["other"]:
            continue
        clause = f"§{SOURCE}:{m['loc']}"
        rules = [m["rule"], *DESIGNATOR.findall(m["chain"])] if m["rule"] else []
        out += [f"{clause} {r.replace(' ', '')}" for r in rules] or [clause]
    return out


def run_time_sources():
    """Every source of a project whose literals can reach a run-time message, and whether its citations need a counterpart."""
    for root, required in RUN_TIME_TEXTS:
        for path in sorted((REPO / root).rglob("*.cs")):
            if not {"obj", "bin"} & set(path.parts) and not path.name.endswith(".g.cs"):
                yield path, required, path.read_text(encoding="utf-8-sig")


def run_time_citations() -> dict[str, str | None]:
    """Every 2023 rule and clause a line of code of the run time or the lowering cites, to the first place that must have a
    counterpart (None where none must)."""
    out: dict[str, str | None] = {}
    for path, required, text in run_time_sources():
        for n, line in code_lines(text):
            where = f"{path.name}:{n}" if required and path.name not in EDITION_TABLES else None
            for c in cited_in(line):
                out[c] = out.get(c) or where
    return out


def unmarked(name: str, text: str) -> list[str]:
    """The clauses a source's texts name without the edition they are of."""
    return [f"{name}:{n}: {m[0]!r} names a clause without its edition; write §{SOURCE}:"
            for n, line in code_lines(text) for m in UNMARKED.finditer(line)]


def run_time_table(derived) -> tuple[dict[int, dict[str, str]], list[str]]:
    """The run time's counterparts at each edition, and what is wrong with the arms: a cited rule with neither a derived
    counterpart nor an arm, an arm no text needs, an arm that names a rule its edition does not have."""
    arms = json.loads(ARMS.read_text(encoding="utf-8"))["arms"]
    cited = run_time_citations()
    known = {}
    for e in TARGETS:
        book = Book(e)
        known[e] = book.units().keys() | {f"§{e}:{loc}" for loc in book.titles}
    table: dict[int, dict[str, str]] = {e: {} for e in TARGETS}
    wrong = [f"{c}: no run-time text cites it; remove its arm" for c in arms if c not in cited]
    wrong += [w for path, _, text in run_time_sources() if path.name not in EDITION_TABLES for w in unmarked(path.name, text)]
    for c, where in sorted(cited.items()):
        for e in TARGETS:
            to, arm = derived[e][0].get(c) or derived[e][1].get(c), arms.get(c, {})
            if str(e) in arm:
                if to:
                    wrong.append(f"{c}: the transcriptions derive {to}; remove its {e} arm")
                to = arm[str(e)]
                if to and to not in known[e]:
                    wrong.append(f"{c}: COBOL-{e} has no {to}")
            elif to is None and where:
                wrong.append(f"{c} ({where}): no COBOL-{e} rule has its words, and {ARMS.name} has no {e} arm for it")
            if to:
                table[e][c] = to
    return table, wrong


def render_run_time(table) -> str:
    lines = [
        "// <auto-generated>",
        "// Generated by scripts/spec/iso_rule_chains.py --write from the 2002, 2014 and 2023 transcriptions and",
        "// scripts/spec/run-time-citation-arms.json — DO NOT EDIT; re-run the script (--check holds this file to them).",
        "// </auto-generated>",
        "using System.Collections.Frozen;",
        "",
        "namespace WiseOwl.Cobol.Runtime.Exceptions;",
        "",
        "public static partial class IsoCitations",
        "{",
    ]
    for e in TARGETS:
        lines += [
            f"    /// <summary>Each 2023 rule and clause a run-time message cites, mapped to COBOL-{e}'s.</summary>",
            f"    private static readonly FrozenDictionary<string, string> RunTime{e} = new Dictionary<string, string>(StringComparer.Ordinal)",
            "    {",
            *[f"        [{_cs(k)}] = {_cs(v)}," for k, v in sorted(table[e].items(), key=_order)],
            "    }.ToFrozenDictionary(StringComparer.Ordinal);",
            "",
        ]
    lines[-1:] = ["}", ""]
    return "\n".join(lines)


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
    table, wrong = run_time_table(derived)
    counts += "; run time " + ", ".join(f"{e}: {len(t)}" for e, t in table.items())
    files = {REPO / GENERATED_REL: text, REPO / RUN_TIME_REL: render_run_time(table)}
    for w in wrong:
        print(f"  {w}")
    if a.write:
        for path, content in files.items():
            path.write_bytes(content.encode("utf-8"))
        print(f"wrote {GENERATED_REL} and {RUN_TIME_REL} ({counts})")
        return 1 if wrong else 0
    ok = not wrong and all(path.is_file() and path.read_text(encoding="utf-8") == content for path, content in files.items())
    print(f"iso rule chains ({counts})")
    print(f"=== ISO RULE CHAINS: {'GREEN' if ok else 'RED — a generated file is not what the transcriptions derive (--write), or a run-time citation is listed above'} ===")
    return 0 if ok else 1


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
