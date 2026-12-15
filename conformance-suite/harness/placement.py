#!/usr/bin/env python3
"""Where a test may be placed: the windows of the facilities it stands on (DESIGN-conformance-suite.md section 3.5).

A test is placed at an edition when the rules it witnesses exist there (their bands, `Inputs.band`) AND the facilities it uses
exist there (their windows). A test names two kinds of facility:

  derived   the `facility` of each rule in `rules` (inventory row field, `scripts/spec/facility.py`): the construct, function or
            reserved word whose arrival is the reason the rule exists, so a test of the rule needs no `constructs` line for it;
  declared  the `constructs` its program uses incidentally (section 3.1), by their `constructs/` id.

Both resolve through `facility.Registry`, the one reader of a window, so moving a window re-places every test that stands on it.

A test of the older edition's rules is placed at the newer one only where those rules are unchanged: `standing` classes it across
an edge from the content variants `variants.py` reads, and `variant_refusals` refuses one accepted on both sides across a variant.
"""
from __future__ import annotations

import re
import sys
from dataclasses import dataclass
from pathlib import Path
from typing import Iterable, Mapping

REPO = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(REPO / "scripts" / "spec"))
sys.path.append(str(REPO / "scripts"))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402
import facility  # noqa: E402  (scripts/spec: the one resolver of a facility's window)
import variants  # noqa: E402  (scripts/spec: the one reader of an edge's content variants)


def declared(construct: str) -> str:
    """The facility name of a `constructs` entry: `construct:<id>`."""
    return f"construct:{construct}"


def derived(rules: Iterable[str], rows: Mapping[str, Mapping[str, object]]) -> dict[str, list[str]]:
    """Each facility the rules `rules` name, to the rules that name it, in order. A rule whose row names none, or that has no
    row, contributes nothing: an unknown rule is `check_cases`'s refusal."""
    out: dict[str, list[str]] = {}
    for rule in rules:
        if name := rows.get(rule, {}).get("facility"):
            out.setdefault(str(name), []).append(rule)
    return out


def refusals(accept: Iterable[str], declared_constructs: Iterable[str], rules: Iterable[str],
             rows: Mapping[str, Mapping[str, object]], registry: facility.Registry) -> list[str]:
    """What stops a test accepted at `accept` from standing on its facilities: a declared construct no `constructs/` row holds,
    and each accepted edition outside the window of a declared construct or of a witnessed rule's facility."""
    out: list[str] = []
    needed: dict[str, str] = {}
    for c in declared_constructs:
        if declared(c) not in registry:
            out.append(f"constructs names {c!r}, which tests/version-matrix/constructs/ does not have")
        else:
            needed[declared(c)] = f"the construct {c}"
    for name, rule_ids in derived(rules, rows).items():
        needed.setdefault(name, f"{name}, the facility of {', '.join(rule_ids)}")
    for name, what in needed.items():
        if name not in registry:
            out.append(f"{what} names a facility no register holds ({name})")
            continue
        window = registry.window(name).editions
        out += [f"accepted at {e}, where {what} does not exist (its window: {', '.join(window) or 'no edition'})"
                for e in accept if e not in window]
    return out


def introduced(declared_constructs: Iterable[str], registry: facility.Registry) -> int | None:
    """The latest introduction among the declared constructs `registry` holds (`introducedIn`), or None when there is none."""
    years = [registry.window(declared(c)).introduced for c in declared_constructs if declared(c) in registry]
    return max(years) if years else None


# ── the older edition's rules across an edge: may a test of them stand on both sides? (section 3.5, slice S12) ─────────

#: What a 1985 test needs at 2002, strongest first: `not-placed` (the newer text no longer describes what a rule of it states),
#: `flagged-twin` (the source is legal on one side only), `per-edition-out` (the same source has another effect), `unresolved` (a
#: rule of the test that no change record or register item shows unchanged), `unchanged`.
CLASSES = ("not-placed", "flagged-twin", "per-edition-out", "unresolved", "unchanged")

#: The expression each change asks (inventory-schema.json `variants.changes`) to the class it gives a test accepted at the older
#: edition. `newer-form-twin` (a `relaxes` change) gives none: the restriction lifted only adds legality, so a source that obeys it
#: is legal on both sides and the twin it asks is a test of the newly legal form, accepted at the newer edition only.
EXPRESSION_CLASS = {"not-placed": "not-placed", "flagged-twin": "flagged-twin", "per-edition-out": "per-edition-out",
                    "newer-form-twin": None}


def expression_of(change: str, schema_changes: Mapping[str, Mapping[str, str]]) -> str:
    """The expression the schema gives `change`, refused loudly when placement does not know it."""
    expression = schema_changes[change]["expression"]
    if expression not in EXPRESSION_CLASS:
        raise ValueError(f"the change {change!r} asks the expression {expression!r}, which placement does not know "
                         f"(it knows {', '.join(sorted(EXPRESSION_CLASS))})")
    return expression


def successors(rows: Mapping[str, Mapping[str, object]], older: Iterable[str]) -> dict[str, list[str]]:
    """Each newer-edition rule id to the older rules whose change record carries into it (`next.to`): the 1985 sources of a
    rule a test cites by its 2023 id, so a variant recorded on the 1985 row reaches the test."""
    out: dict[str, list[str]] = {}
    for rid in older:
        for target in (rows[rid].get("next") or {}).get("to") or ():
            out.setdefault(target, []).append(rid)
    return out


@dataclass(frozen=True)
class Standing:
    """How the rules of one test stand across the edge: its class, each variant hit `(older rule, item id, change)` and each
    rule no change record clears, with why."""

    klass: str
    hits: tuple[tuple[str, str, str], ...]
    unresolved: tuple[tuple[str, str], ...]


def standing(rules: Iterable[str], rows: Mapping[str, Mapping[str, object]], older: Mapping[str, object],
             next_of: Mapping[str, list[str]], register: variants.Register, schema_changes: Mapping[str, Mapping[str, str]]) -> Standing:
    """The class of a test that cites `rules`, across the edge `register` records. A rule of the older edition stands for itself;
    a newer-edition rule, for the older rules that carry into it. A source with a variant is a hit, classed by the expression its
    change asks (a relaxation's hit is recorded and gives no class: the older source stays legal); one with none stands
    `unchanged` only when its change record is KEPT (the next edition states the same requirement); a rule with no older
    source, or a record that says CHANGED or REMOVED with no variant recorded, is `unresolved`: nothing shows the rule
    unchanged, so the test is not placed across the edge on that rule's account. A rule a not-variant item of the register judges
    (`Register.cleared`) is unchanged whatever its change record says."""
    by_rule = register.by_rule()
    cleared = register.cleared()
    hits: list[tuple[str, str, str]] = []
    unresolved: list[tuple[str, str]] = []
    for rule in rules:
        sources = [rule] if rule in older else next_of.get(rule, [])
        if rule in by_rule and rule not in older:
            hits += [(rule, item.id, str(item.change)) for item in by_rule[rule]]
        elif not sources and rule not in cleared:
            unresolved.append((rule, "no rule of the older edition carries into it"))
        for source in sources:
            if source in by_rule:
                hits += [(source, item.id, str(item.change)) for item in by_rule[source]]
                continue
            kind = (rows.get(source, {}).get("next") or {}).get("kind")
            if kind != "KEPT" and source not in cleared:
                unresolved.append((source, f"its change record is {kind or 'absent'} and no variant is recorded"))
    classes = {EXPRESSION_CLASS[expression_of(change, schema_changes)] for _, _, change in hits}
    klass = next((k for k in CLASSES[:3] if k in classes), "unresolved" if unresolved else "unchanged")
    return Standing(klass, tuple(hits), tuple(unresolved))


def variant_refusals(accept: Iterable[str], has_newer_output: bool, found: Standing,
                     schema_changes: Mapping[str, Mapping[str, str]], older: str = "85", newer: str = "2002") -> list[str]:
    """What stops a test accepted at both sides of the edge from standing on them: a variant whose change makes the source legal on
    one side only (the test is a flagged twin there, never accepted on both), or whose effect differs and no expected output is
    the newer edition's own. A relaxation is never a refusal: a source accepted at the older edition obeys the restriction the
    newer one lifts, so it is legal on both sides. A test accepted on one side only is never refused here."""
    accepted = set(accept)
    if not {older, newer} <= accepted:
        return []
    out: list[str] = []
    for rule, item, change in found.hits:
        expression = expression_of(change, schema_changes)
        if expression == "not-placed":
            out.append(f"accepted at {older} and {newer}, across {item} ({rule}), which {change} the facility the rule states: the "
                       f"{newer} text no longer describes it, so the test is accepted at {older} only")
        elif expression == "flagged-twin":
            out.append(f"accepted at {older} and {newer}, across {item} ({rule}), which {change} what the rule makes legal: the "
                       f"source is legal on one side only, so it is accepted at one and flagged at the other (a flagged twin, §3.2)")
        elif expression == "per-edition-out" and not has_newer_output:
            out.append(f"accepted at {older} and {newer}, across {item} ({rule}), which alters the effect: the {newer} output is "
                       f"its own file <id>.{newer}.out (§3.3)")
    return out


# ── the baseline and the report ─────────────────────────────────────────────────────────────────────────────────────────

#: The tests that stood on both sides of the 85|2002 edge across a variant when the register arrived. A test not listed is
#: refused there; a listed one that no longer is across a variant is refused until it leaves the list (generate.py).
BASELINE = Path(__file__).resolve().parent / "variant-baseline.json"


def load_baseline() -> frozenset[str]:
    import json
    return frozenset(json.loads(BASELINE.read_text(encoding="utf-8"))["tests"]) if BASELINE.is_file() else frozenset()


def classify(cases: Iterable[object], inputs: object, edge: variants.Register) -> list[tuple[object, Standing]]:
    """Every test accepted at the edge's older edition with its standing across the edge."""
    changes = inputs.schema.variants["changes"]
    out = []
    for case in cases:
        if edge.older not in case.accept:
            continue
        known = [r for r in case.rules if r in inputs.rows]
        out.append((case, standing(known, inputs.rows, inputs.older, inputs.successors, edge, changes)))
    return out


def family(case: object) -> str:
    """The clause family of a test: the clause folder's first number (`14.9.25-MOVE` is `14`), or the 1985 section of a folder named
    for a 1985 paragraph (`VII.4.3@1985-OPEN-STATEMENT` is `VII`)."""
    return re.split(r"[.@-]", case.folder, maxsplit=1)[0]


def across(case: object, found: Standing, edge: variants.Register, changes: Mapping[str, Mapping[str, str]]) -> list[str]:
    return variant_refusals(case.accept, any(k[0] == edge.newer for k in case.outputs), found, changes, edge.older, edge.newer)


def placed(accept: Iterable[str], edition: str, order: list[str]) -> list[str]:
    """`accept` with `edition` added, in the order of the editions."""
    return [e for e in order if e in set(accept) | {edition}]


def with_accept(text: str, spelling: str) -> str | None:
    """`text` (a test's source) with the `accept` field of its header set to `spelling`; None when the header holds no one-line
    `accept:` field (a wrapped one is refused, never half-rewritten). The header lies between the line opening with
    `*>--- conformance-case` and the next line that is `*>---` (generate.OPEN_MARK, CLOSE_MARK)."""
    lines = text.split("\n")
    opened = next((i for i, ln in enumerate(lines) if ln.strip().startswith("*>--- conformance-case")), None)
    if opened is None:
        return None
    closed = next((i for i in range(opened + 1, len(lines)) if lines[i].strip() == "*>---"), len(lines))
    fields = [i for i in range(opened + 1, closed) if re.match(r"\s*\*> accept:", lines[i])]
    if len(fields) != 1 or (fields[0] + 1 < closed and re.match(r"\s*\*> {4,}\S", lines[fields[0] + 1])):
        return None
    i = fields[0]
    lines[i] = re.sub(r"accept:.*$", lambda _: f"accept: {spelling}", lines[i].rstrip("\r")) + ("\r" if lines[i].endswith("\r") else "")
    return "\n".join(lines)


def place(cases: Iterable[tuple[object, Standing]], edge: variants.Register, order: list[str], root: Path) -> int:
    """THE WRITER of the older edition's tests at the newer one: each test classed `unchanged` across the edge, accepted at the
    older edition and not yet at the newer, gets the newer edition added to its `accept` field, spelled by
    `inventory_schema.spell_placement`. Returns the tests written; a header it cannot rewrite stops it (SystemExit)."""
    import inventory_schema  # noqa: PLC0415
    written = 0
    for case, found in cases:
        if found.klass != "unchanged" or edge.newer in case.accept:
            continue
        path = root / case.path
        new = with_accept(path.read_bytes().decode("utf-8"),
                          inventory_schema.spell_placement(placed(case.accept, edge.newer, order), order))
        if new is None:
            raise SystemExit(f"{case.path}: no one-line `accept:` field in its header; place it by hand")
        path.write_bytes(new.encode("utf-8"))
        written += 1
    return written


def main(argv: list[str]) -> int:
    import argparse
    import json
    from collections import Counter
    ap = argparse.ArgumentParser(description="Where each test accepted at the older edition may also be placed (the 85|2002 edge).")
    ap.add_argument("--report", action="store_true", help="counts by class and by clause family")
    ap.add_argument("--list", metavar="FILE", help="write every test with its class, hits and unresolved rules to FILE (json)")
    ap.add_argument("--place", action="store_true", help="add the newer edition to the `accept` of every test classed unchanged")
    ap.add_argument("--write-baseline", action="store_true", help="write the tests accepted on both sides across a variant to the baseline")
    args = ap.parse_args(argv)
    sys.path.insert(0, str(Path(__file__).resolve().parent))
    import generate  # noqa: PLC0415 (generate imports this module)
    inputs, _ = generate.repository_inputs()
    reader = generate.Reader(generate.SUITE, inputs)
    reader.read_tree()
    edge = inputs.edge_register
    if not edge.items:
        print("no register for the edge")
        return 1
    result = classify(reader.cases, inputs, edge)
    changes = inputs.schema.variants["changes"]
    both = sorted(c.test_id for c, s in result if across(c, s, edge, changes))
    if args.report:
        by_class = Counter(s.klass for _, s in result)
        print(f"tests accepted at {edge.older}: {len(result)}; by class: " + ", ".join(f"{k} {by_class[k]}" for k in CLASSES))
        for klass in CLASSES:
            fams = Counter(family(c) for c, s in result if s.klass == klass)
            print(f"  {klass}: " + ", ".join(f"{k} {v}" for k, v in sorted(fams.items(), key=lambda kv: (-kv[1], kv[0]))))
        print(f"accepted on both sides across a variant: {len(both)}")
    if args.list:
        rows = [{"test": c.test_id, "folder": c.folder, "family": family(c), "accept": list(c.accept), "class": s.klass,
                 "hits": [list(h) for h in s.hits], "unresolved": [list(u) for u in s.unresolved]} for c, s in result]
        Path(args.list).write_text(json.dumps(rows, indent=1) + "\n", encoding="utf-8", newline="\n")
    if args.place:
        print(f"placed at {edge.newer}: {place(result, edge, inputs.schema.editions, generate.SUITE)} test(s)")
    if args.write_baseline:
        BASELINE.write_text(json.dumps({"edge": f"{edge.older}|{edge.newer}", "tests": both}, indent=1) + "\n",
                            encoding="utf-8", newline="\n")
        print(f"baseline: {len(both)} test(s)")
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main(sys.argv[1:]))
