#!/usr/bin/env python3
"""The audit of an edition edge's content-variant register (DESIGN-conformance-suite.md section 3.5, slice S12).

    python scripts/spec/audit_variants.py --check [--edge E]   # every edge's register (or E's): well formed, cited, each seed item judged
    python scripts/spec/audit_variants.py --index [--edge E]   # the older rules that carry a variant, by change
    python scripts/spec/audit_variants.py --owed [--edge E]    # the items and judgments with no refuter record, one JSON line each
    python scripts/spec/audit_variants.py --record FILE --edge E   # add the refuter's records in FILE to the edge's record files

`variants.py` is the register's reader; this module is its check, a gate audit (`doc_audits.py --check` runs it): every item is a variant or a not-variant of a
class the schema names; each id of a variant exists in its edition's rule catalog; each quotation passes `cite.py` and holds the
schema's minimum of real words (a printed format is cited with a null quotation and names its format row); every number the seed
lists of the held newer text print, every option of its flag directive and every row of Table 7 that falls to the edge is judged by
exactly one item; and each item has exactly one record of the independent refuter that attacked the register. An edge whose schema
entry names a `reach` file is held to it as well: what in a program reaches each variant.

A NEW JUDGMENT IS SETTLED IN THE ROUND THAT WRITES IT. The refuter is another agent than the one that judged, not another
session: whoever adds a judgment writes `--owed` to a file, gives that file to one `cobol-refuter` agent, and adds the records it
returns with `--record`. A record is `{"test", "item", "outcome", "reason"}` for a judgment and `{"item", "outcome", "reason"}` for a
register item. An OVERTURNED or AMENDED judgment is corrected in the same change.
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
import inventory_schema  # noqa: E402
import variants  # noqa: E402  (the register's reader)

VERDICT = "=== VARIANTS: "


def settled_by(edge: str) -> str:
    """How a judgment or an item that lacks its refuter record gets one, in the round that wrote it (module doc)."""
    return (f"settle it now: `audit_variants.py --owed --edge '{edge}'` lists what is owed, one `cobol-refuter` agent that did not judge it "
            f"writes the records, `audit_variants.py --record FILE --edge '{edge}'` adds them")


def source_pattern(seeds: Iterable[str], directive: str) -> re.Pattern[str]:
    """The forms of an item's source on an edge: an entry of a seed list, a Table 7 row, an option of the flag directive, a rule."""
    lists = "|".join(re.escape(s) for s in seeds)
    return re.compile(rf"^(?:(?:{lists})-\d+(?:-[a-z]+)*|VCR-7\.\d+|{re.escape(directive)}-[A-Z0-9]+(?:-[A-Z0-9]+)*|RULE-\S+)$")


# ── what the register is checked against ─────────────────────────────────────────────────────────────────────────────

@dataclass
class Context:
    """Everything `problems` reads besides the register, injectable so the self-test plants it."""

    rules_older: Mapping[str, Mapping[str, Any]]   # the older edition's catalog rules by id (kind, locator)
    rules_newer: Mapping[str, Mapping[str, Any]]
    rules_latest: Mapping[str, Mapping[str, Any]]  # the newest held edition's catalog: a rule no older rule carries into
    check: Callable[[str, str], str | None]        # (citation, quotation) -> None when the citation checks, else why not
    real_words: Callable[[str], int]               # the real words of a quotation
    seeds: Mapping[str, int]                       # each seed list to the items the held newer text prints in it
    directive: str                                 # the newer text's flag directive, `FLAG-85`
    flag_options: frozenset[str]
    vcr_rows: frozenset[str]                       # Table 7's row numbers the edge judges, `7.<n>`
    refutations: list[Mapping[str, Any]] = field(default_factory=list)


def _catalog(path: str) -> dict[str, dict[str, Any]]:
    rules = json.loads((REPO / path).read_text(encoding="utf-8"))["rules"]
    return {r["id"]: r for r in rules}


def seed_counts(text: str, seeds: Mapping[str, Mapping[str, str]]) -> dict[str, int]:
    """The number of numbered items each seed list of the held newer text prints: its entries `<n>\\) ` between the list's start
    and end headings."""
    out = {}
    for name, seed in seeds.items():
        start = text.index(seed["start"])
        body = text[start:text.index(seed["end"], start)]
        out[name] = len({int(n) for n in re.findall(r"^(\d+)\\\) ", body, re.M)})
    return out


def flag_options(text: str, heading: str) -> frozenset[str]:
    """The option words the flag directive's rule lists (`a) ALL:` ...): the lettered entries under `heading`."""
    start = text.index(heading)
    end = re.search(r"^#+ (?!Page )", text[start:], re.M)   # the next clause's heading: another flag directive's options follow it
    body = text[start:start + end.start() if end else len(text)]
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
    table7 = vcr_rows((REPO / spec["vcr"]).read_text(encoding="utf-8"), spec["vcr-heading"])
    if "vcr-from" in spec:
        table7 &= later_edge_rows(variants.load(spec["vcr-from"], schema))
    refutations = _records(REPO / spec["refutations"])
    return Context(
        rules_older=_catalog(by_spelling[older].catalog), rules_newer=_catalog(by_spelling[newer].catalog),
        rules_latest=_catalog(schema.newest.catalog), check=check,
        real_words=lambda q: len(cite.real_words(cite.norm(q))),
        seeds=seed_counts(text, spec["seeds"]), directive=spec["directive"], flag_options=flag_options(text, spec["flag-heading"]),
        vcr_rows=table7, refutations=refutations)


def later_edge_rows(register: variants.Register) -> frozenset[str]:
    """The Table 7 rows a register leaves to a later edge (its `later-edge` items): what the next edge's register judges."""
    return frozenset(s[len("VCR-"):] for i in register.items if i.klass == "later-edge" for s in i.sources if s.startswith("VCR-"))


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
    source = source_pattern(ctx.seeds, ctx.directive)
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
            if not isinstance(s, str) or not source.fullmatch(s):
                forms = ", ".join(f"{name}-<n>" for name in ctx.seeds)
                out.append(f"{iid}: source {s!r} is none of {forms}, VCR-7.<n>, {ctx.directive}-<OPTION>")
            elif s in owner:
                out.append(f"{iid}: source {s} is also {owner[s]}'s: a change item is judged once")
            else:
                owner[s] = iid
    out += _accounting_problems(owner, ctx)
    key = variants.flag_key(edge)
    flag = doc.get(key)
    if not isinstance(flag, dict):
        out.append(f"{key} is not an option-to-item map")
    else:
        options = {"ALL", *ctx.flag_options}
        if set(flag) != options:
            out.append(f"{key} names {sorted(set(flag) ^ options)} apart from the text's options "
                       f"({', '.join(sorted(options))})")
        for option, target in flag.items():
            if target != "all" and target not in seen_ids:
                out.append(f"{key} {option}: item {target!r} is not in the register")
    out += _refutation_problems(seen_ids, rules, ctx, edge)
    return out


def _quote_problems(iid: str, side: str, pairs: Any, ctx: Context, rows: Mapping[str, Mapping[str, Any]],
                    named: Iterable[str], minimum: int, whole_unit: bool = False) -> list[str]:
    """`whole_unit`: a quotation of fewer than `minimum` real words is left to the checker, which passes it exactly when the
    designator names one unit (a list item or a table row whose whole text is that short, cite.py MIN_WORDS)."""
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
        if ctx.real_words(quote) < minimum and not whole_unit:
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
    rows_latest = e.get("rows-latest", [])
    for r in rows_latest if isinstance(rows_latest, list) else []:
        if r not in ctx.rules_latest:
            out.append(f"{iid}: rows-latest names {r}, which the newest edition's rule catalog does not hold")
    out += _ruling_problems(iid, e, rows_older, rows_latest)
    if verdict == "variant":
        if e.get("change") not in changes:
            out.append(f"{iid}: change {e.get('change')!r} is none of {', '.join(changes)}")
        if "class" in e:
            out.append(f"{iid}: a variant has no class")
        if not rows_older and not rows_latest:
            out.append(f"{iid}: a variant names the older edition's rows it changes (rows-older, or rows-latest for a rule no older rule carries into)")
        if not e.get("quotes-older") or not e.get("quotes-newer"):
            out.append(f"{iid}: a variant quotes both editions (quotes-older and quotes-newer)")
        out += _quote_problems(iid, "quotes-older", e.get("quotes-older", []), ctx, ctx.rules_older, rows_older, minimum, _is_ruling(e))
        out += _quote_problems(iid, "quotes-newer", e.get("quotes-newer", []), ctx, ctx.rules_newer, rows_newer, minimum, _is_ruling(e))
    elif verdict == "not-variant":
        if e.get("class") not in classes:
            out.append(f"{iid}: class {e.get('class')!r} is none of {', '.join(sorted(classes))}")
        ruled = _is_ruling(e)
        if "change" in e or (not ruled and (rows_older or rows_newer or rows_latest)):
            out.append(f"{iid}: a not-variant has no change and names no rows (only a RULE- item judges rules)")
        if not e.get("why"):
            out.append(f"{iid}: a not-variant says why")
        out += _quote_problems(iid, "quotes-older", e.get("quotes-older", []), ctx, ctx.rules_older, rows_older if ruled else (), minimum, ruled)
        out += _quote_problems(iid, "quotes-newer", e.get("quotes-newer", []), ctx, ctx.rules_newer, rows_newer if ruled else (), minimum, ruled)
    else:
        out.append(f"{iid}: verdict {verdict!r} is variant or not-variant")
    return out


def _is_ruling(e: Mapping[str, Any]) -> bool:
    """Is the item the judgment of rules (`RULE-<rule id>` sources) rather than of a change list's entry?"""
    sources = e.get("sources")
    return isinstance(sources, list) and bool(sources) and all(isinstance(s, str) and s.startswith("RULE-") for s in sources)


def _ruling_problems(iid: str, e: Mapping[str, Any], rows_older: Any, rows_latest: Any) -> list[str]:
    """A `RULE-<rule>` item judges exactly the rules it names: each `RULE-` source is a rule of its rows."""
    if not _is_ruling(e):
        return [f"{iid}: rows-latest belongs to an item that judges rules (RULE- sources)"] if e.get("rows-latest") else []
    named = {*(rows_older if isinstance(rows_older, list) else []), *(rows_latest if isinstance(rows_latest, list) else [])}
    return [f"{iid}: source {s} names a rule the item's rows-older and rows-latest do not hold"
            for s in e["sources"] if s[len("RULE-"):] not in named]


def _accounting_problems(owner: Mapping[str, str], ctx: Context) -> list[str]:
    """Every item of each seed list is judged by one register item."""
    out: list[str] = []
    for series, count in ctx.seeds.items():
        for n in range(1, count + 1):
            if not any(s == f"{series}-{n}" or s.startswith(f"{series}-{n}-") for s in owner):
                out.append(f"{series} item {n} of the held newer text is judged by no register item")
        top = max(count, 0)
        for s in owner:
            m = re.match(rf"{re.escape(series)}-(\d+)", s)
            if m and int(m.group(1)) > top:
                out.append(f"source {s} names an item beyond the {top} the newer text prints")
    for row in sorted(ctx.vcr_rows, key=lambda r: int(r.split(".")[1])):
        if f"VCR-{row}" not in owner:
            out.append(f"Table 7 row {row} is judged by no register item")
    for s in owner:
        if s.startswith("VCR-") and s[4:] not in ctx.vcr_rows:
            out.append(f"source {s} is no row of Table 7 this edge judges")
    return out


def _refutation_problems(ids: set[str], rules: Mapping[str, Any], ctx: Context, edge: str) -> list[str]:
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
            out.append(f"{iid}: {recorded.get(iid, 0)} refutation records (one independent refuter pass records one)"
                       + (f"; {settled_by(edge)}" if iid not in recorded else ""))
    return out


# ── what reaches each variant in a program ────────────────────────────────────────────────────────────────────────────

REACH_KEYS = frozenset({"points", "tokens", "written", "reserved", "judged", "why"})


def reach_problems(doc: Mapping[str, Any], reach_doc: Mapping[str, Any], judgment_doc: Mapping[str, Any],
                   judgment_refutations: list[Mapping[str, Any]], rules: Mapping[str, Any], point_ids: frozenset[str] | None = None,
                   edge: str = "85|2002") -> list[str]:
    """Every way the reach file and the judgments are wrong against the register `doc`: a variant whose change is not a relaxation
    has one entry naming a trigger and why; a relaxation has none; each point id is the catalog's; each token pattern compiles;
    each judgment names a variant item that is judged, and has one record of the refuter."""
    out: list[str] = []
    if reach_doc.get("edge") != edge or judgment_doc.get("edge") != edge:
        return [f"the reach and judgments files are for {reach_doc.get('edge')!r} and {judgment_doc.get('edge')!r}, not {edge!r}"]
    changes = rules["changes"]
    items = {e["id"]: e for e in doc["items"]}
    entries = reach_doc.get("reach", {})
    for iid, e in items.items():
        if e.get("verdict") != "variant":
            continue
        relaxation = changes[e["change"]]["expression"] == "relaxation"
        if relaxation and iid in entries:
            out.append(f"{iid}: a relaxation is reached by no test the older edition accepts; it has no reach entry")
        elif not relaxation and iid not in entries:
            out.append(f"{iid}: a {e['change']} variant has no reach entry (what in a program reaches it)")
    for iid, e in entries.items():
        if iid not in items or items[iid].get("verdict") != "variant":
            out.append(f"reach {iid}: not a variant item of the register")
            continue
        if not isinstance(e, dict) or set(e) - REACH_KEYS:
            out.append(f"reach {iid}: keys {sorted(set(e) - REACH_KEYS) if isinstance(e, dict) else e!r} are none of {sorted(REACH_KEYS)}")
            continue
        if not e.get("why"):
            out.append(f"reach {iid}: no why (the reason the trigger is the changed form)")
        if not (e.get("points") or e.get("tokens") or e.get("written") or e.get("reserved") or e.get("judged")):
            out.append(f"reach {iid}: names no trigger (points, tokens, written, reserved or judged)")
        if e.get("judged") is not None and not (isinstance(e["judged"], str) and e["judged"]):
            out.append(f"reach {iid}: judged is the question a judgment answers")
        for t in e.get("tokens", ()):
            try:
                re.compile(t)
            except re.error as err:
                out.append(f"reach {iid}: token pattern {t!r} does not compile ({err})")
        for pt in e.get("points", ()):
            if point_ids is not None and pt not in point_ids:
                out.append(f"reach {iid}: point {pt} is not in the format-point catalog")
    judged = judgment_doc.get("judgments", {})
    pairs: set[tuple[str, str]] = set()
    for test, by_item in judged.items():
        for iid, j in by_item.items():
            pairs.add((test, iid))
            item = items.get(iid)
            if item is None or item.get("verdict") != "variant":
                out.append(f"judgment {test} / {iid}: not a variant item of the register")
            elif entries.get(iid, {}).get("judged") is None and changes[item["change"]]["expression"] != "relaxation":
                out.append(f"judgment {test} / {iid}: the item's reach names no `judged` question")
            if not isinstance(j, dict) or not isinstance(j.get("reached"), bool) or not j.get("why"):
                out.append(f"judgment {test} / {iid}: a judgment is {{reached: true|false, why: the reason}}")
    outcomes = set(rules["refutation"]["outcomes"])
    seen: dict[tuple[str, str], int] = {}
    for rec in judgment_refutations:
        key = (rec.get("test"), rec.get("item"))
        seen[key] = seen.get(key, 0) + 1
        if rec.get("outcome") not in outcomes or not rec.get("reason"):
            out.append(f"judgment refutation {key}: an outcome of {sorted(outcomes)} and a reason")
    for key in sorted(pairs):
        if seen.get(key, 0) != 1:
            out.append(f"judgment {key[0]} / {key[1]}: {seen.get(key, 0)} refuter records (one pass records one)"
                       + (f"; {settled_by(edge)}" if key not in seen else ""))
    for key in sorted(k for k in seen if k not in pairs):
        out.append(f"judgment refutation {key}: no such judgment")
    return out


# ── the command line ─────────────────────────────────────────────────────────────────────────────────────────────────

def dead_token_problems(reach_doc: Mapping[str, Any], programs: Iterable[tuple[str, str]]) -> list[str]:
    """Every token of the reach file that matches no program of the suite: `programs` are each program's `stream` and `written` text
    (`reach.stream`). A `tokens` pattern is read against the first, a `written` pattern against the second. A token nothing
    matches reaches nothing; the usual cause is one that ends inside a literal's stand-in (`<A:n:text>`), which the word
    boundary never closes."""
    sys.path.insert(0, str(REPO / "conformance-suite" / "harness"))
    import reach  # noqa: PLC0415  (the one reader of a token)
    streams = list(programs)
    out: list[str] = []
    for iid, e in reach_doc.get("reach", {}).items():
        for key, column in (("tokens", 0), ("written", 1)):
            for token in e.get(key, ()):
                try:
                    pattern = reach.token_pattern(token)
                except re.error:
                    continue  # reported by reach_problems
                if not any(pattern.search(texts[column]) for texts in streams):
                    out.append(f"reach {iid}: {key} pattern {token!r} matches no program of the suite (a dead token: it reaches nothing)")
    return out


def suite_programs() -> list[tuple[str, str]]:
    """The `stream` and `written` text of every test of the suite, read as `generate.py` reads it."""
    sys.path.insert(0, str(REPO / "conformance-suite" / "harness"))
    import generate  # noqa: PLC0415
    inputs, _ = generate.repository_inputs()
    reader = generate.Reader(generate.SUITE, inputs)
    reader.read_tree()
    return [(c.stream, c.written) for c in reader.cases]


def point_ids() -> frozenset[str]:
    """The ids of the 1985 format-point catalog (scripts/spec/data/format-points-1985.json)."""
    data = json.loads((HERE / "data" / "format-points-1985.json").read_text(encoding="utf-8"))
    return frozenset(p["id"] for fmts in data["rows"].values() for f in fmts for p in f["points"])


def index(schema: inventory_schema.Schema, edge: str) -> int:
    reg = variants.load(edge, schema)
    by = reg.by_rule()
    counts: dict[str, int] = {}
    for items in by.values():
        for c in sorted({i.change for i in items if i.change}):
            counts[c] = counts.get(c, 0) + 1
    print(f"{edge}: {len(reg.variants())} variant item(s), {len(by)} {reg.older} rule(s) carry one; by change {counts}")
    return 0


def _records(path: pathlib.Path) -> list[Mapping[str, Any]]:
    return [json.loads(line) for line in path.read_text(encoding="utf-8").splitlines() if line.strip()] if path.is_file() else []


def owed(doc: Mapping[str, Any], reach_doc: Mapping[str, Any], judgment_doc: Mapping[str, Any], refutations: Iterable[Mapping[str, Any]],
         judgment_refutations: Iterable[Mapping[str, Any]]) -> list[dict[str, Any]]:
    """What a refuter still owes a record, each with what it is to attack: a register item with its title and reason, a judgment with
    the item's question, the answer and its reason."""
    items = {e["id"]: e for e in doc["items"]}
    recorded = {r.get("item") for r in refutations}
    out = [{"item": iid, "verdict": e.get("verdict"), "title": e.get("title"), "why": e.get("why")}
           for iid, e in items.items() if iid not in recorded]
    judged = {(r.get("test"), r.get("item")) for r in judgment_refutations}
    return out + [{"test": test, "item": iid, "question": reach_doc.get("reach", {}).get(iid, {}).get("judged") or items.get(iid, {}).get("title"),
                   "reached": j.get("reached"), "why": j.get("why")}
                  for test, by_item in judgment_doc.get("judgments", {}).items() for iid, j in by_item.items() if (test, iid) not in judged]


def misfit_records(records: Iterable[Mapping[str, Any]], owing: Iterable[Mapping[str, Any]], outcomes: Iterable[str]) -> list[str]:
    """Why the refuter's `records` cannot be added: one that answers nothing owed (or answers it twice), or lacks its outcome or reason."""
    open_keys = {(o.get("test"), o["item"]) for o in owing}
    out = []
    for n, rec in enumerate(records, 1):
        key = (rec.get("test"), rec.get("item"))
        if key not in open_keys:
            out.append(f"record {n} {key}: no such record is owed")
        open_keys.discard(key)
        if rec.get("outcome") not in set(outcomes) or not rec.get("reason"):
            out.append(f"record {n} {key}: an outcome of {sorted(outcomes)} and a reason")
    return out


def _edge_owed(schema: inventory_schema.Schema, edge: str) -> list[dict[str, Any]]:
    spec = schema.variants["edges"][edge]

    def document(name: str) -> dict[str, Any]:
        return json.loads((REPO / spec[name]).read_text(encoding="utf-8")) if name in spec else {}

    return owed(document("register"), document("reach"), document("judgments"), _records(REPO / spec["refutations"]),
                _records(REPO / spec["judgment-refutations"]) if "judgment-refutations" in spec else [])


def print_owed(schema: inventory_schema.Schema, edge: str) -> int:
    for o in _edge_owed(schema, edge):
        print(json.dumps({"edge": edge, **o}, ensure_ascii=False))
    return 0


def record(schema: inventory_schema.Schema, edge: str, path: pathlib.Path) -> int:
    """Adds the refuter's records to the edge's two files, or none of them when one does not fit."""
    spec = schema.variants["edges"][edge]
    records = _records(path)
    bad = misfit_records(records, _edge_owed(schema, edge), schema.variants["refutation"]["outcomes"])
    if bad or not records:
        print("\n".join(bad or [f"{path}: no record"]))
        return 1
    for name, keys in (("refutations", ("item", "outcome", "reason")), ("judgment-refutations", ("test", "item", "outcome", "reason"))):
        if mine := [r for r in records if ("test" in r) == ("test" in keys)]:
            with (REPO / spec[name]).open("a", encoding="utf-8", newline="\n") as f:
                f.writelines(json.dumps({k: r[k] for k in keys}, ensure_ascii=False) + "\n" for r in mine)
            print(f"{spec[name]}: {len(mine)} record(s) added")
    for r in records:
        if r["outcome"] != "UPHELD":
            print(f"  {r['outcome']}: {r.get('test', '')} {r['item']}: correct it in this change ({r['reason']})")
    return 0


def check_edge(schema: inventory_schema.Schema, edge: str) -> int:
    """The register of one edge against its texts, and its reach and judgments where the edge has them."""
    doc = json.loads(variants.register_path(schema, edge).read_text(encoding="utf-8"))
    found = problems(doc, schema.variants, repository_context(schema, edge), edge)
    spec = schema.variants["edges"][edge]
    if "reach" in spec:
        reach_doc = json.loads((REPO / spec["reach"]).read_text(encoding="utf-8"))
        found += reach_problems(doc, reach_doc, json.loads((REPO / spec["judgments"]).read_text(encoding="utf-8")),
                                _records(REPO / spec["judgment-refutations"]), schema.variants, point_ids(), edge)
        found += dead_token_problems(reach_doc, suite_programs())
    for p in found:
        print(f"  {p}")
    reg = variants.parse(doc)
    print(f"{VERDICT}{'RED' if found else 'GREEN'} — {edge}: {len(reg.items)} item(s), {len(reg.variants())} variant(s) over "
          f"{len(reg.by_rule())} {reg.older} rule(s), {len(found)} problem(s) ===")
    return 1 if found else 0


def main(argv: list[str]) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--check", action="store_true", help="the register is well formed and every citation checks (a gate audit)")
    ap.add_argument("--index", action="store_true", help="the older rules that carry a variant, by change")
    ap.add_argument("--owed", action="store_true", help="what has no refuter record yet, one JSON line each: a cobol-refuter's input")
    ap.add_argument("--record", type=pathlib.Path, metavar="FILE", help="add the refuter's records, a JSON line each, to the files of --edge")
    ap.add_argument("--edge", help="one edge, as 85|2002 (default: every edge of the schema)")
    args = ap.parse_args(argv)
    if sum((args.check, args.index, args.owed, args.record is not None)) != 1 or (args.record and not args.edge):
        ap.error("one of --check, --index, --owed and --record FILE --edge E")
    schema = inventory_schema.load_schema()
    if args.record:
        return record(schema, args.edge, args.record)
    run = index if args.index else print_owed if args.owed else check_edge
    return max(run(schema, edge) for edge in ([args.edge] if args.edge else schema.variants["edges"]))


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main(sys.argv[1:]))
