#!/usr/bin/env python3
"""Where a test may be placed: the windows of the facilities it stands on (DESIGN-conformance-suite.md section 3.5).

A test is placed at an edition when the rules it witnesses exist there (their bands, `Inputs.band`) AND the facilities it uses
exist there (their windows). A test names two kinds of facility:

  derived   the `facility` of each rule in `rules` (inventory row field, `scripts/spec/facility.py`): the construct, function or
            reserved word whose arrival is the reason the rule exists, so a test of the rule needs no `constructs` line for it;
  declared  the `constructs` its program uses incidentally (section 3.1), by their `constructs/` id.

Both resolve through `facility.Registry`, the one reader of a window, so moving a window re-places every test that stands on it.

A test of the older edition is placed at the newer one only where its program reaches no content variant: `standing` classes it across
an edge from the content variants `variants.py` reads and what reaches each (`reach.py`), and `variant_refusals` refuses one accepted on both sides across a variant.
"""
from __future__ import annotations

import re
import sys
from dataclasses import dataclass
from pathlib import Path
from typing import Callable, Iterable, Mapping

REPO = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(REPO / "scripts" / "spec"))
sys.path.append(str(REPO / "scripts"))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402
import facility  # noqa: E402  (scripts/spec: the one resolver of a facility's window)
import variants  # noqa: E402  (scripts/spec: the one reader of an edge's content variants)
import reach  # noqa: E402  (this directory's: what reaches a variant in a program)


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

#: What a 1985 test needs at 2002, strongest first: `not-placed` (the newer text no longer describes what the program does),
#: `flagged-twin` (the program writes a form legal on one side only), `per-edition-out` (the program has an effect that differs), `unresolved`
#: (a candidate no judgment has decided), `unchanged`. A test the older edition refuses is `relaxation` when its violation is a form the
#: newer edition makes legal (`standing_negative`).
CLASSES = ("not-placed", "flagged-twin", "per-edition-out", "relaxation", "unresolved", "unchanged")

#: The expressions a change may ask (inventory-schema.json `variants.changes`), each the class it gives a test: `relaxation` (a
#: `relaxes` change) only adds legality, so a source the older edition accepts obeys the restriction lifted and stands on both
#: sides unchanged; it classes only a test the older edition refuses, the twin of the newly legal form (`standing_negative`).
EXPRESSIONS = ("not-placed", "flagged-twin", "per-edition-out", "relaxation")


def expression_of(change: str, schema_changes: Mapping[str, Mapping[str, str]]) -> str:
    """The expression the schema gives `change`, refused loudly when placement does not know it."""
    expression = schema_changes[change]["expression"]
    if expression not in EXPRESSIONS:
        raise ValueError(f"the change {change!r} asks the expression {expression!r}, which placement does not know "
                         f"(it knows {', '.join(sorted(EXPRESSIONS))})")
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
    """How the program of one test stands across the edge: its class, each variant its program reaches `(rule, item id, change)` (the
    rule is the item's first 1985 rule, `-` when it has none), and each candidate item no judgment has decided, with why."""

    klass: str
    hits: tuple[tuple[str, str, str], ...]
    unresolved: tuple[tuple[str, str], ...]


def named_items(rules: Iterable[str], older: Mapping[str, object], next_of: Mapping[str, list[str]],
                register: variants.Register) -> set[str]:
    """The ids of the variant items whose rules `rules` name: a rule of the older edition stands for itself, a newer-edition rule for
    the older rules that carry into it."""
    by_rule = register.by_rule()
    out: set[str] = set()
    for rule in rules:
        for source in (rule, *([] if rule in older else next_of.get(rule, []))):
            out.update(item.id for item in by_rule.get(source, ()))
    return out


def standing(test_id: str, stream_text: str, written_text: str, points: frozenset[str], rules: Iterable[str], older: Mapping[str, object],
             next_of: Mapping[str, list[str]], register: variants.Register, schema_changes: Mapping[str, Mapping[str, str]],
             rch: reach.Reach) -> Standing:
    """The class of a test accepted at the older edition, from what its PROGRAM writes: each variant item whose change is not a relaxation
    is asked of the program (`reach.verdict`: its points, tokens and reserved words, or the judgment of a test the item's rules name).
    The test is classed by the strongest expression of the items it reaches; a candidate nobody has decided makes it `unresolved`; none
    reached makes it `unchanged`. A relaxation (`relaxes`) is reached by no test the older edition accepts: that test is legal there."""
    named = named_items(rules, older, next_of, register)
    hits: list[tuple[str, str, str]] = []
    unresolved: list[tuple[str, str]] = []
    for item in register.variants():
        if expression_of(str(item.change), schema_changes) == "relaxation":
            continue
        spec = rch.specs.get(item.id)
        if spec is None:
            unresolved.append((item.id, "no reach is recorded for the item"))
            continue
        found = reach.verdict(item.id, test_id, spec, stream_text, written_text, points, rch.new_words, item.id in named, rch.judgments)
        if found is None:
            unresolved.append((item.id, "a candidate no judgment decides"))
        elif found:
            hits.append(((item.rows_older or item.rows_latest or ("-",))[0], item.id, str(item.change)))
    expressions = {expression_of(change, schema_changes) for _, _, change in hits}
    klass = next((k for k in CLASSES[:3] if k in expressions), "unresolved" if unresolved else "unchanged")
    return Standing(klass, tuple(hits), tuple(unresolved))


def standing_negative(test_id: str, rules: Iterable[str], older: Mapping[str, object], next_of: Mapping[str, list[str]],
                      register: variants.Register, schema_changes: Mapping[str, Mapping[str, str]], rch: reach.Reach) -> Standing:
    """The class of a test the older edition REFUSES (a flag at the older edition): `relaxation` when a relaxing item its rules name is
    judged to be the violation it shows (a judgment `reached`), `unresolved` when a candidate has no judgment, else `unchanged`."""
    named = named_items(rules, older, next_of, register)
    hits: list[tuple[str, str, str]] = []
    unresolved: list[tuple[str, str]] = []
    for item in register.variants():
        if item.id not in named or expression_of(str(item.change), schema_changes) != "relaxation":
            continue
        decided = rch.judgments.get(test_id, {}).get(item.id)
        if decided is None:
            unresolved.append((item.id, "a candidate no judgment decides"))
        elif decided.reached:
            hits.append(((item.rows_older or item.rows_latest or ("-",))[0], item.id, str(item.change)))
    return Standing("relaxation" if hits else "unresolved" if unresolved else "unchanged", tuple(hits), tuple(unresolved))


def variant_refusals(accept: Iterable[str], has_newer_output: bool, found: Standing,
                     schema_changes: Mapping[str, Mapping[str, str]], older: str = "85", newer: str = "2002") -> list[str]:
    """What stops a test accepted at both sides of the edge from standing on them: a variant whose change makes the source legal on
    one side only (the test is a flagged twin there, never accepted on both), or whose effect differs and no expected output is
    the newer edition's own. A test accepted on one side only is never refused here."""
    accepted = set(accept)
    if not {older, newer} <= accepted:
        return []
    out: list[str] = [f"accepted at {older} and {newer}, across {item}: its program reaches a candidate no judgment decides ({why})"
                      for item, why in found.unresolved]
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


def twin_ids(test_id: str, newer: str = "2002") -> tuple[str, ...]:
    """The ids a test's twin at the newer edition may have: the test's id without its trailing edition mark (`-85`, `_85`, `-1985`,
    `_1985`) and with `-<newer>` or `_<newer>`."""
    base = re.sub(r"[-_](?:85|1985)$", "", test_id)
    return (f"{base}_{newer}", f"{base}-{newer}")


_PROGRAM_ID = re.compile(r"PROGRAM-ID \. [^ ]+")


def same_program(a: object, b: object) -> bool:
    """Whether two tests are one program under two names: their word streams agree once the PROGRAM-ID names are set aside."""
    return _PROGRAM_ID.sub("PROGRAM-ID . #", a.stream) == _PROGRAM_ID.sub("PROGRAM-ID . #", b.stream)


def twin_misses(case: object, found: Standing, by_id: Mapping[str, object], root: Path, older: str = "85", newer: str = "2002") -> list[str]:
    """What a test classed `unchanged` shows against its own twin at the newer edition: a test whose twin is flagged there, or whose
    expected output at the newer edition differs, is reached by a variant `standing` did not find (the class is wrong, not the twin).
    The twins are the tests of `twin_ids` that are the same program (`same_program`): another program at the newer edition proves
    nothing about this one. Their outputs are compared as bytes, a twin accepted at the newer edition against this test's output at
    the older, and this test's own newer output against its older."""
    if found.klass != "unchanged" or older not in case.accept:
        return []

    def outputs(c: object, edition: str) -> dict[object, bytes]:
        """The expected output at an edition: its own file where the test has one, else the unmarked file."""
        base = {key: (root / path).read_bytes() for (e, key), path in c.outputs.items() if e is None}
        return {**base, **{key: (root / path).read_bytes() for (e, key), path in c.outputs.items() if e == edition}}

    out: list[str] = []
    if newer in case.accept and outputs(case, newer) != outputs(case, older):
        out.append(f"classed unchanged, yet its own {newer} expected output differs from its {older} output: a variant reaches it")
    for twin_id in twin_ids(case.test_id, newer):
        twin = by_id.get(twin_id)
        if twin is None or not same_program(case, twin):
            continue
        if twin.flag is not None and newer in twin.flag.refused_at:
            out.append(f"classed unchanged, yet its twin {twin_id} is flagged at {newer}: a variant it writes reaches it")
        elif newer in twin.accept and outputs(twin, newer) != outputs(case, older):
            out.append(f"classed unchanged, yet its twin {twin_id} expects another output at {newer}: a variant it observes reaches it")
    return out


# ── the baseline and the report ─────────────────────────────────────────────────────────────────────────────────────────

#: The tests that stood on both sides of the 85|2002 edge across a variant when the register arrived. A test not listed is
#: refused there; a listed one that no longer is across a variant is refused until it leaves the list (generate.py).
BASELINE = Path(__file__).resolve().parent / "variant-baseline.json"


def load_baseline() -> frozenset[str]:
    import json
    return frozenset(json.loads(BASELINE.read_text(encoding="utf-8"))["tests"]) if BASELINE.is_file() else frozenset()


def standing_of(case: object, inputs: object, edge: variants.Register) -> Standing:
    """The standing of one test accepted at the edge's older edition, read from its program (`case.stream`, the points it credits)."""
    changes = inputs.schema.variants["changes"]
    known = [r for r in case.rules if r in inputs.rows]
    return standing(case.test_id, case.stream, case.written, inputs.credited.get(case.test_id, frozenset()), known, inputs.older, inputs.successors,
                    edge, changes, inputs.reach)


def classify(cases: Iterable[object], inputs: object, edge: variants.Register) -> list[tuple[object, Standing]]:
    """Every test accepted at the edge's older edition with its standing across the edge, and every test the older edition refuses
    (a flag at it) with the standing of its violation."""
    changes = inputs.schema.variants["changes"]
    out = []
    for case in cases:
        if edge.older in case.accept:
            out.append((case, standing_of(case, inputs, edge)))
        elif case.flag is not None and edge.older in case.flag.at:
            known = [r for r in case.rules if r in inputs.rows]
            out.append((case, standing_negative(case.test_id, known, inputs.older, inputs.successors, edge, changes, inputs.reach)))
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


def standing_by_rule(rules: Iterable[str], older: Mapping[str, object], next_of: Mapping[str, list[str]], register: variants.Register,
                     schema_changes: Mapping[str, Mapping[str, str]]) -> Standing:
    """The class of a test across an edge that records no reach (`variants.edges.<edge>.reach`): `unresolved` when a rule it names has a
    variant that is no relaxation, else `unchanged`. What its program writes of another rule's variant is not read, so such an edge
    places a test only to be run at the newer edition, where one that fails is withdrawn (`main`, kb/Work PB9151)."""
    named = named_items(rules, older, next_of, register)
    asked = tuple((i.id, "the edge records no reach: the item's rule is named") for i in register.variants()
                  if i.id in named and expression_of(str(i.change), schema_changes) != "relaxation")
    return Standing("unresolved" if asked else "unchanged", (), asked)


def place(cases: Iterable[tuple[object, Standing]], edge: variants.Register, order: list[str], root: Path,
          rules_reach: Callable[[object], bool]) -> tuple[int, int]:
    """THE WRITER of the older edition's tests at the newer one: each test classed `unchanged` across the edge, accepted at the
    older edition and not yet at the newer, gets the newer edition added to its `accept` field, spelled by
    `inventory_schema.spell_placement`. A negative test (it has no `accept` at the older edition: its flag covers both) is left as it
    is, and so is a test whose rules `rules_reach` says do not all exist at the newer edition (the generator refuses it there until the
    lineage chains its rules, so the writer never produces it). Returns the tests written and the tests held back by their rules; a header it cannot rewrite stops it (SystemExit)."""
    import inventory_schema  # noqa: PLC0415
    written = held = 0
    for case, found in cases:
        if found.klass != "unchanged" or edge.older not in case.accept or edge.newer in case.accept:
            continue
        if not rules_reach(case):
            held += 1
            continue
        path = root / case.path
        new = with_accept(path.read_bytes().decode("utf-8"),
                          inventory_schema.spell_placement(placed(case.accept, edge.newer, order), order))
        if new is None:
            raise SystemExit(f"{case.path}: no one-line `accept:` field in its header; place it by hand")
        path.write_bytes(new.encode("utf-8"))
        written += 1
    return written, held


def main(argv: list[str]) -> int:
    import argparse
    import json
    from collections import Counter
    ap = argparse.ArgumentParser(description="Where each test accepted at the older edition may also be placed across an edge.")
    ap.add_argument("--edge", default="85|2002", help="the edge, as 2002|2014 (default 85|2002)")
    ap.add_argument("--tests", metavar="FILE", help="with --place: a JSON list of the test ids to place, no other")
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
    if args.edge not in inputs.schema.variants["edges"]:
        ap.error(f"--edge {args.edge}: the schema names {', '.join(inputs.schema.variants['edges'])}")
    changes = inputs.schema.variants["changes"]
    edge = variants.load(args.edge, inputs.schema)
    if "reach" in inputs.schema.variants["edges"][args.edge]:
        result = classify(reader.cases, inputs, edge)
    else:
        # The class rests on the rules alone, so only a test already cleared at the older edition is a candidate, and its run at the
        # newer edition is what keeps it there.
        result = [(c, standing_by_rule(c.rules, inputs.older, inputs.successors, edge, changes)) for c in reader.cases
                  if edge.older in c.accept and c.cleared_at(edge.older) and not (c.flag is not None and edge.newer in c.flag.refused_at)]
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
        only = set(json.loads(Path(args.tests).read_text(encoding="utf-8"))) if args.tests else None
        written, held = place([(c, s) for c, s in result if only is None or c.test_id in only], edge, inputs.schema.editions, generate.SUITE,
                              lambda c: all(edge.newer in inputs.band(r) for r in c.rules if r in inputs.rows))
        print(f"placed at {edge.newer}: {written} test(s); held back, a rule of theirs not at {edge.newer} by the lineage: {held}")
    if args.write_baseline:
        BASELINE.write_text(json.dumps({"edge": f"{edge.older}|{edge.newer}", "tests": both}, indent=1) + "\n",
                            encoding="utf-8", newline="\n")
        print(f"baseline: {len(both)} test(s)")
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main(sys.argv[1:]))
