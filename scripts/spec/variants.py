#!/usr/bin/env python3
"""The content variants between two adjacent editions (DESIGN-conformance-suite.md section 3.5 "A rule whose content changed
says so", slice S12): the rules whose content differs on the two sides of an edition edge, each with the text of each edition.

    python scripts/spec/variants.py --check              # the register is well formed, every citation checks, every seed item is accounted
    python scripts/spec/variants.py --index              # the 1985 rules that carry a variant, by change

A band models existence only. A 1985 rule that exists at 2002 in other words (a restriction lifted, a restriction added, an
effect changed) is a VARIANT of the `85|2002` edge: a test of it placed on both sides needs a per-edition expected output (a
change that `alters` the effect) or a flagged twin (a change that `restricts` or `relaxes` what is legal). The register of an
edge is one file, `tests/version-matrix/variants/<older>-<newer>.json`: one ITEM per entry of each change list the held 2002 text
prints (Annex F.1, Annex F.2, the FLAG-85 options) and of docs/VERSION_CHANGE_REFERENCE.md Table 7, each either a variant (the
1985 rows it changes, the 2002 rows when it has them, a quotation of each edition) or a not-variant with its class. An
independent refuter attacks every item once; its verdicts are `<older>-<newer>-refutations.jsonl` beside the register.

The schema (`inventory-schema.json` `variants`) owns the vocabulary: the changes and the expression each one needs of a test, the
classes of a not-variant, the seeds and the evidence rule. `Register.by_rule` is the one reader of the rules' variants; the
conformance suite's placement (`conformance-suite/harness/placement.py`) asks it.
"""
from __future__ import annotations

import argparse
import json
import pathlib
import re
import sys
from dataclasses import dataclass, field
from typing import Any, Callable, Iterable, Mapping

HERE = pathlib.Path(__file__).resolve().parent
REPO = HERE.parents[1]
sys.path.insert(0, str(HERE))
sys.path.append(str(HERE.parent))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402
import inventory_schema  # noqa: E402  (the schema: the vocabulary of a variant)

VERDICT = "=== VARIANTS: "
SOURCE = re.compile(r"^(?:F\.[12]-\d+(?:-[a-z]+(?:-[a-z]+)*)?|VCR-7\.\d+|FLAG-85-[A-Z0-9]+(?:-[A-Z0-9]+)*)$")


@dataclass(frozen=True)
class Item:
    """One entry of a register: a variant or a not-variant."""

    id: str
    sources: tuple[str, ...]
    verdict: str
    title: str
    change: str | None
    klass: str | None
    rows_older: tuple[str, ...]
    rows_newer: tuple[str, ...]
    ev_older: tuple[tuple[str, str | None], ...]
    ev_newer: tuple[tuple[str, str | None], ...]
    why: str


@dataclass(frozen=True)
class Register:
    edge: str
    older: str
    newer: str
    items: tuple[Item, ...]
    flag: Mapping[str, str]

    def variants(self) -> tuple[Item, ...]:
        return tuple(i for i in self.items if i.verdict == "variant")

    def by_rule(self) -> dict[str, tuple[Item, ...]]:
        """Each older-edition rule id to the variants that name it, in the register's order."""
        out: dict[str, list[Item]] = {}
        for item in self.variants():
            for rule in item.rows_older:
                out.setdefault(rule, []).append(item)
        return {rule: tuple(items) for rule, items in out.items()}


EMPTY = Register("", "", "", (), {})


def _pair(raw: Iterable[Any]) -> tuple[str, str | None]:
    cite, quote = raw
    return str(cite), None if quote is None else str(quote)


def parse(doc: Mapping[str, Any]) -> Register:
    """The register a file holds; a malformed entry is a KeyError or TypeError naming nothing, so `problems` reads the raw document first."""
    edge = str(doc["edge"])
    older, _, newer = edge.partition("|")
    items = tuple(Item(
        id=e["id"], sources=tuple(e["sources"]), verdict=e["verdict"], title=e.get("title", ""), change=e.get("change"),
        klass=e.get("class"), rows_older=tuple(e.get("rows-older", ())), rows_newer=tuple(e.get("rows-newer", ())),
        ev_older=tuple(_pair(p) for p in e.get("quotes-older", ())), ev_newer=tuple(_pair(p) for p in e.get("quotes-newer", ())),
        why=e.get("why", "")) for e in doc["items"])
    return Register(edge, older, newer, items, dict(doc.get("flag-85", {})))


def register_path(schema: inventory_schema.Schema, edge: str) -> pathlib.Path:
    return REPO / schema.variants["edges"][edge]["register"]


def load(edge: str = "85|2002", schema: inventory_schema.Schema | None = None) -> Register:
    """The register of `edge`; the empty register for a tree that holds none."""
    schema = schema or inventory_schema.load_schema()
    path = register_path(schema, edge)
    return parse(json.loads(path.read_text(encoding="utf-8"))) if path.is_file() else EMPTY


# ── what the register is checked against ─────────────────────────────────────────────────────────────────────────────

@dataclass
class Context:
    """Everything `problems` reads besides the register, injectable so the self-test plants it."""

    rules_older: Mapping[str, Mapping[str, Any]]   # the older edition's catalog rules by id (kind, locator)
    rules_newer: Mapping[str, Mapping[str, Any]]
    check: Callable[[str, str], str | None]        # (citation, quotation) -> None when the citation checks, else why not
    real_words: Callable[[str], int]               # the real words of a quotation
    f1: int                                        # the items of Annex F.1 and of F.2 the held text prints
    f2: int
    flag_options: frozenset[str]
    vcr_rows: frozenset[str]                       # Table 7's row numbers, `7.<n>`
    refutations: list[Mapping[str, Any]] = field(default_factory=list)


def _catalog(path: str) -> dict[str, dict[str, Any]]:
    rules = json.loads((REPO / path).read_text(encoding="utf-8"))["rules"]
    return {r["id"]: r for r in rules}


def seed_counts(text: str, seeds: Mapping[str, Mapping[str, str]]) -> dict[str, int]:
    """The number of numbered items each seed list of the held 2002 text prints: its entries `<n>\\) ` between the list's start
    and end headings."""
    out = {}
    for name, seed in seeds.items():
        start = text.index(seed["start"])
        body = text[start:text.index(seed["end"], start)]
        out[name] = len({int(n) for n in re.findall(r"^(\d+)\\\) ", body, re.M)})
    return out


def flag_options(text: str, heading: str) -> frozenset[str]:
    """The option words the FLAG-85 directive's rule lists (`a) ALL:` ...): the lettered entries under `heading`."""
    start = text.index(heading)
    body = text[start:start + 6000]
    return frozenset(re.findall(r"^\s+[a-z]\) ([A-Z][A-Z0-9-]*):", body, re.M))


def vcr_rows(text: str, heading: str) -> frozenset[str]:
    start = text.index(heading)
    nxt = re.search(r"^## ", text[start + len(heading):], re.M)
    body = text[start:start + len(heading) + (nxt.start() if nxt else len(text))]
    return frozenset(re.findall(r"^\|\s*(7\.\d+)\s*\|", body, re.M))


def repository_context(schema: inventory_schema.Schema, edge: str) -> Context:
    import citation  # noqa: PLC0415 (slow to load: the checker is imported when a check asks)
    import cite  # noqa: PLC0415
    spec = schema.variants["edges"][edge]
    older, newer = edge.split("|")
    by_spelling = {e.spelling: e for e in schema.all_editions}

    def check(cited: str, quote: str) -> str | None:
        try:
            parsed = citation.parse(cited)
        except citation.CitationError as e:
            return str(e)
        code, out = cite.check(parsed, quote)
        return None if code == 0 else out[0]

    text = (REPO / spec["seed-text"]).read_text(encoding="utf-8")
    counts = seed_counts(text, schema.variants["seeds"])
    refutations = []
    path = REPO / spec["refutations"]
    if path.is_file():
        refutations = [json.loads(line) for line in path.read_text(encoding="utf-8").splitlines() if line.strip()]
    return Context(
        rules_older=_catalog(by_spelling[older].catalog), rules_newer=_catalog(by_spelling[newer].catalog), check=check,
        real_words=lambda q: len(cite.real_words(cite.norm(q))),
        f1=counts["F.1"], f2=counts["F.2"], flag_options=flag_options(text, spec["flag-heading"]),
        vcr_rows=vcr_rows((REPO / spec["vcr"]).read_text(encoding="utf-8"), spec["vcr-heading"]), refutations=refutations)


# ── the checks ───────────────────────────────────────────────────────────────────────────────────────────────────────

def problems(doc: Mapping[str, Any], rules: Mapping[str, Any], ctx: Context, edge: str = "85|2002") -> list[str]:
    """Every way the register `doc` is wrong, each naming its item. `rules` is the schema's `variants` block."""
    out: list[str] = []
    if doc.get("edge") != edge:
        return [f"edge is {doc.get('edge')!r}, not {edge!r}"]
    changes = rules["changes"]
    classes = set(rules["not-variant-classes"])
    items = doc.get("items")
    if not isinstance(items, list) or not items:
        return ["items is not a list of entries"]
    seen_ids: set[str] = set()
    owner: dict[str, str] = {}
    for n, e in enumerate(items):
        iid = e.get("id") if isinstance(e, dict) else None
        if not isinstance(iid, str) or not iid:
            out.append(f"item #{n} has no id")
            continue
        if iid in seen_ids:
            out.append(f"{iid}: the id is used twice")
        seen_ids.add(iid)
        out += _item_problems(iid, e, changes, classes, rules, ctx)
        for s in e.get("sources", ()) if isinstance(e.get("sources"), list) else ():
            if not isinstance(s, str) or not SOURCE.fullmatch(s):
                out.append(f"{iid}: source {s!r} is none of F.1-<n>, F.2-<n>, VCR-7.<n>, FLAG-85-<OPTION>")
            elif s in owner:
                out.append(f"{iid}: source {s} is also {owner[s]}'s: a change item is judged once")
            else:
                owner[s] = iid
    out += _accounting_problems(owner, ctx)
    flag = doc.get("flag-85")
    if not isinstance(flag, dict):
        out.append("flag-85 is not an option-to-item map")
    else:
        options = {"ALL", *ctx.flag_options}
        if set(flag) != options:
            out.append(f"flag-85 names {sorted(set(flag) ^ options)} apart from the text's options "
                       f"({', '.join(sorted(options))})")
        for option, target in flag.items():
            if target != "all" and target not in seen_ids:
                out.append(f"flag-85 {option}: item {target!r} is not in the register")
    out += _refutation_problems(seen_ids, rules, ctx)
    return out


def _quote_problems(iid: str, side: str, pairs: Any, ctx: Context, rows: Mapping[str, Mapping[str, Any]],
                    named: Iterable[str], minimum: int) -> list[str]:
    out: list[str] = []
    if not isinstance(pairs, list):
        return [f"{iid}: {side} is not a list of [citation, quotation] pairs"]
    diagrams = {str(rows[r].get("locator") or rows[r].get("section")) for r in named if r in rows and rows[r]["kind"] == "FMT"}
    for p in pairs:
        if not (isinstance(p, list) and len(p) == 2 and isinstance(p[0], str) and (p[1] is None or isinstance(p[1], str))):
            out.append(f"{iid}: {side} entry {p!r} is not [citation, quotation]")
            continue
        cite_text, quote = p
        if quote is None:
            where = cite_text.partition(":")[2]
            if where not in diagrams:
                out.append(f"{iid}: {side} {cite_text} has no quotation, and it names no printed format the item's rows hold")
            continue
        if ctx.real_words(quote) < minimum:
            out.append(f"{iid}: {side} {cite_text} quotes fewer than {minimum} real words")
        elif (why := ctx.check(cite_text, quote)) is not None:
            out.append(f"{iid}: {side} {cite_text}: {why}")
    return out


def _item_problems(iid: str, e: Mapping[str, Any], changes: Mapping[str, Any], classes: set[str],
                   rules: Mapping[str, Any], ctx: Context) -> list[str]:
    out: list[str] = []
    verdict = e.get("verdict")
    minimum = rules["evidence"]["min-words"]
    if not isinstance(e.get("sources"), list) or not e["sources"]:
        out.append(f"{iid}: sources is not a list naming the change items it judges")
    if not e.get("title"):
        out.append(f"{iid}: no title")
    rows_older = e.get("rows-older", [])
    rows_newer = e.get("rows-newer", [])
    for r in rows_older if isinstance(rows_older, list) else []:
        if r not in ctx.rules_older:
            out.append(f"{iid}: rows-older names {r}, which the older edition's rule catalog does not hold")
    for r in rows_newer if isinstance(rows_newer, list) else []:
        if r not in ctx.rules_newer:
            out.append(f"{iid}: rows-newer names {r}, which the newer edition's rule catalog does not hold")
    if verdict == "variant":
        if e.get("change") not in changes:
            out.append(f"{iid}: change {e.get('change')!r} is none of {', '.join(changes)}")
        if "class" in e:
            out.append(f"{iid}: a variant has no class")
        if not rows_older:
            out.append(f"{iid}: a variant names the older edition's rows it changes (rows-older)")
        if not e.get("quotes-older") or not e.get("quotes-newer"):
            out.append(f"{iid}: a variant quotes both editions (quotes-older and quotes-newer)")
        out += _quote_problems(iid, "quotes-older", e.get("quotes-older", []), ctx, ctx.rules_older, rows_older, minimum)
        out += _quote_problems(iid, "quotes-newer", e.get("quotes-newer", []), ctx, ctx.rules_newer, rows_newer, minimum)
    elif verdict == "not-variant":
        if e.get("class") not in classes:
            out.append(f"{iid}: class {e.get('class')!r} is none of {', '.join(sorted(classes))}")
        if "change" in e or rows_older or rows_newer:
            out.append(f"{iid}: a not-variant has no change and names no rows")
        if not e.get("why"):
            out.append(f"{iid}: a not-variant says why")
        out += _quote_problems(iid, "quotes-older", e.get("quotes-older", []), ctx, ctx.rules_older, (), minimum)
        out += _quote_problems(iid, "quotes-newer", e.get("quotes-newer", []), ctx, ctx.rules_newer, (), minimum)
    else:
        out.append(f"{iid}: verdict {verdict!r} is variant or not-variant")
    return out


def _accounting_problems(owner: Mapping[str, str], ctx: Context) -> list[str]:
    """Every item of each seed list is judged by one register item."""
    out: list[str] = []
    for series, count in (("F.1", ctx.f1), ("F.2", ctx.f2)):
        for n in range(1, count + 1):
            if not any(s == f"{series}-{n}" or s.startswith(f"{series}-{n}-") for s in owner):
                out.append(f"{series} item {n} of the held 2002 text is judged by no register item")
        top = max(count, 0)
        for s in owner:
            m = re.match(rf"{re.escape(series)}-(\d+)", s)
            if m and int(m.group(1)) > top:
                out.append(f"source {s} names an item beyond the {top} the 2002 text prints")
    for row in sorted(ctx.vcr_rows, key=lambda r: int(r.split(".")[1])):
        if f"VCR-{row}" not in owner:
            out.append(f"Table 7 row {row} is judged by no register item")
    for s in owner:
        if s.startswith("VCR-") and s[4:] not in ctx.vcr_rows:
            out.append(f"source {s} is no row of Table 7")
    return out


def _refutation_problems(ids: set[str], rules: Mapping[str, Any], ctx: Context) -> list[str]:
    out: list[str] = []
    outcomes = set(rules["refutation"]["outcomes"])
    recorded: dict[str, int] = {}
    for rec in ctx.refutations:
        item = rec.get("item")
        recorded[item] = recorded.get(item, 0) + 1
        if rec.get("outcome") not in outcomes:
            out.append(f"refutation of {item}: outcome {rec.get('outcome')!r} is none of {', '.join(sorted(outcomes))}")
        if not rec.get("reason"):
            out.append(f"refutation of {item}: no reason")
        if item not in ids and rec.get("outcome") != "OVERTURNED":
            out.append(f"refutation of {item}: the register has no such item and the outcome is not OVERTURNED")
    for iid in sorted(ids):
        if recorded.get(iid, 0) != 1:
            out.append(f"{iid}: {recorded.get(iid, 0)} refutation records (one independent refuter pass records one)")
    return out


# ── the command line ─────────────────────────────────────────────────────────────────────────────────────────────────

def main(argv: list[str]) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--check", action="store_true", help="the register is well formed and every citation checks (a gate audit)")
    ap.add_argument("--index", action="store_true", help="the 1985 rules that carry a variant, by change")
    ap.add_argument("--edge", default="85|2002")
    args = ap.parse_args(argv)
    schema = inventory_schema.load_schema()
    if args.index:
        reg = load(args.edge, schema)
        by = reg.by_rule()
        counts: dict[str, int] = {}
        for rule, items in by.items():
            for c in sorted({i.change for i in items if i.change}):
                counts[c] = counts.get(c, 0) + 1
        print(f"{args.edge}: {len(reg.variants())} variant item(s), {len(by)} {reg.older} rule(s) carry one; by change {counts}")
        return 0
    if not args.check:
        ap.error("--check or --index")
    path = register_path(schema, args.edge)
    if not path.is_file():
        print(f"{VERDICT}RED — {path.relative_to(REPO).as_posix()} is missing ===")
        return 1
    doc = json.loads(path.read_text(encoding="utf-8"))
    found = problems(doc, schema.variants, repository_context(schema, args.edge), args.edge)
    for p in found:
        print(f"  {p}")
    reg = parse(doc)
    print(f"{VERDICT}{'RED' if found else 'GREEN'} — {len(reg.items)} item(s), {len(reg.variants())} variant(s) over "
          f"{len(reg.by_rule())} {reg.older} rule(s), {len(found)} problem(s) ===")
    return 1 if found else 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main(sys.argv[1:]))
