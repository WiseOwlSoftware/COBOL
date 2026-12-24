#!/usr/bin/env python3
"""THE TRACEABILITY INVENTORY, AS A VIEW: an edition's catalog joined with its store, each rule's state computed
(DESIGN-spec-conformance-review.md section 4).

    python scripts/spec/inventory_view.py --check              # the gate audit: every held edition's view, refused or not
    python scripts/spec/inventory_view.py --summary            # each edition's rules, GAP and verdicts (the session probe)
    python scripts/spec/inventory_view.py --states [--edition Y]   # `JSON {rule-id: state}`, the C# view's parity witness
    python scripts/spec/inventory_view.py --self-test

EACH FACT HAS ONE HOME (owner: "We must eliminate redundant code and data. The new implementation should be as
if we originally architected it"). A rule's id, locator, kind, ordinal and subject are its edition's catalog's; its
adjudication is its edition's store's (`inventory_store.py`, one file per adjudicated rule); its state (OK or GAP) is
computed here and stored nowhere. `inventory(edition)` is the ONE view per edition, and every reader reads it: none opens a
store file or rebuilds a row from a catalog. Its twin in C# is `tests/_shared/TraceabilityInventory.cs`.

A ROW of the view is the catalog rule (its fields less `id` and `text`; `section` is the rule's locator, `Edition.locator`),
its `rule-id`, the `rule-digest` of its text, each adjudicated field of its edition (`Edition.adjudicated`, empty when the
store holds none) and its `state`: the newest edition's by `Schema.state_for`, an older one's through its change record
(`lineage.state_of`, against the next held edition's view). Rows come in the spec's order (section or locator, numeric
parts numerically and Roman ones by value, then ordinal, then id).

THE VIEW REFUSES (`View.problems`; `inventory` raises them, naming each): a store file of a rule its catalog
does not have, a store file holding a field no store file holds (a catalog field or a state copied in), and a store file whose
`rule-digest` is not its rule's text (an adjudication decided against other text: a positional sub-list id that shifted
under it, kb/Work PB698). The store refuses a stray, misnamed or case-colliding file itself (`read_store`).

A VIEW READS ONE TREE (`inventory_schema.Tree`): the working tree at a root (the repository's by default, another
worktree's for `doc_audits.py --root`), or a commit. Every file the state rule reads (the schema and its editions, the
catalog, the store, docs/CONFORMANCE.md's registers, the Annex A.2 list) is read from that tree.

HISTORY. `inventory_at(rev)` is the view at a commit: that commit's store joined with that commit's catalog under that
commit's schema and registers. A whole-row commit holds whole rows (the catalog's fields and the state beside the
adjudication), and those are its rows as committed.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import pathlib
import re
import sys
from collections import Counter
from collections.abc import Iterable
from typing import Any, NamedTuple

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import lineage  # noqa: E402  (an older edition's change record and its state)
from inventory_schema import (HELD, NEWEST, REGISTER_EXTRACT_REL, REPO, SCHEMA_REL, WORKING_TREE, Edition,  # noqa: E402
                              Schema, Tree, edition, edition_key_errors, load_schema, raw_schema, read_view_ahead,
                              refuter_files)
from inventory_store import STORE_KEYS, inventory_dir, read_store, store_at  # noqa: E402
sys.path.append(str(pathlib.Path(__file__).resolve().parents[1]))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402

Row = dict[str, Any]
#: Whitespace and the transcription's markdown escapes are not content: two texts that differ only there are the same
#: rule, and a digest that said otherwise would cry wolf on every re-transcription.
_SQUASH = re.compile(r"\s+")
#: A Roman section of the 1985 document (`VI` in `VI.5.7.3`), ordered by its value.
_ROMAN = re.compile(r"[IVX]+")
_ROMAN_VALUE = {"I": 1, "V": 5, "X": 10}
#: The catalog keys a row does not carry: the id is its `rule-id`, and the text is the catalog's alone (the digest
#: stands for it).
_NOT_ROW = frozenset({"id", "text"})


def rule_digest(text: str) -> str:
    """A short content fingerprint of a rule's catalog text: the text an adjudication is decided against.

    ⛔ WHY A STORE FILE CARRIES ONE (kb/Work PB698). An adjudication is keyed by rule id alone, which is only safe while an
    id names the same RULE it named when the adjudication was recorded. It does not always: a sub-list id is POSITIONAL
    (`…-L<sublist>.<n>`), so when a sub-list above it stops existing, as it does whenever a nested list's transcription is
    re-levelled, every id below SHIFTS DOWN and would silently inherit a verdict adjudicated against different text.
    PB698's repair moved six such rows at once. The digest is the observation that sees it, and the view refuses it."""
    return hashlib.sha1(_SQUASH.sub(" ", text.replace("\\", "")).strip().encode("utf-8")).hexdigest()[:12]


def _roman(part: str) -> int:
    total = 0
    for a, b in zip(part, part[1:] + " "):
        v = _ROMAN_VALUE[a]
        total += -v if b != " " and _ROMAN_VALUE[b] > v else v
    return total


def _section_key(section: str) -> list[tuple[int, int, str]]:
    return [(0, int(p), "") if p.isdigit() else (0, _roman(p), "") if _ROMAN.fullmatch(p) else (1, 0, p)
            for p in section.split(".")]


def spec_order(rows: Iterable[Row]) -> list[Row]:
    """`rows` in the spec's order: section (or locator), catalog ordinal, rule id. A Roman part orders by its value, and a
    lettered part (`A.1`, Amendment 1's `A.2`) after the numbered ones."""
    return sorted(rows, key=lambda r: (_section_key(r["section"]), r["ordinal"], r["rule-id"]))


class Problem(NamedTuple):
    """A store record the view refuses: its rule, why, and whether only its text moved under it (`drifted`), which a
    re-adjudication of that rule cures (`record_verdicts.py`)."""
    rule_id: str
    text: str
    drifted: bool = False
    #: A row field the schema requires and the store does not decide: a record that decides it cures it.
    row_field: bool = False

    def __str__(self) -> str:
        return f"{self.rule_id}: {self.text}"


class View(NamedTuple):
    """An edition's view: its rows, and the store records it refuses."""
    rows: list[Row]
    problems: list[Problem]


def row_of(ed: Edition, rule: dict[str, Any], record: dict[str, Any]) -> Row:
    """The row of catalog `rule` with its store `record` (empty when unadjudicated), without its state."""
    return {"rule-id": rule["id"], **{k: v for k, v in rule.items() if k not in _NOT_ROW},
            "section": rule[ed.locator], "rule-digest": rule_digest(rule["text"]),
            **ed.blank(), **{f: record[f] for f in ed.adjudicated if f in record}}


def state_of(ed: Edition, row: Row, schema: Schema, targets: dict[str, Row]) -> str:
    """`row`'s state at its edition: the newest edition's by the one state rule, an older one's through its change record."""
    return schema.state_for(row) if ed.newest else lineage.state_of(row, ed, schema, targets)


def record_problems(ed: Edition, by_id: dict[str, dict[str, Any]],
                    records: dict[str, dict[str, Any]]) -> list[Problem]:
    """What the view refuses of `records` against the catalog rules `by_id` (see the module docstring)."""
    allowed = set(STORE_KEYS) | set(ed.adjudicated)
    problems: list[Problem] = []
    for rid, record in sorted(records.items()):
        rule = by_id.get(rid)
        if rule is None:
            problems.append(Problem(rid, f"adjudicates no rule of the {ed.year} catalog (the rule was dropped or renamed: "
                                         f"move or withdraw the adjudication through record_verdicts.py)"))
            continue
        if extra := sorted(set(record) - allowed):
            problems.append(Problem(rid, f"holds {extra}, which a store file never holds (the catalog's, or computed: "
                                         f"DESIGN-spec-conformance-review.md section 4)"))
        if record.get("rule-digest") != (want := rule_digest(rule["text"])):
            problems.append(Problem(rid, f"was adjudicated against other text (rule-digest {record.get('rule-digest')!r}, "
                                         f"the catalog's text is {want!r}): re-adjudicate it through record_verdicts.py "
                                         f"(kb/Work PB698)", drifted=True))
    return problems


def row_field_problems(ed: Edition, rules: list[dict[str, Any]], records: dict[str, dict[str, Any]],
                       schema: Schema) -> list[Problem]:
    """Each rule whose row fields (the schema's `row-fields`) its kind requires and the store does not
    decide, or decides outside the field's rule: the validator DESIGN-conformance-suite.md section 6.1 says requires them."""
    return [Problem(rule["id"], f"row field: {why}", row_field=True) for rule in rules
            for why in schema.row_field_errors(rule["kind"], {**records.get(rule["id"], {}), "section": rule[ed.locator]}, ed.row_fields)]


def join(ed: Edition, rules: list[dict[str, Any]], records: dict[str, dict[str, Any]], schema: Schema,
         targets: dict[str, Row]) -> View:
    """The view of catalog `rules` with store `records`: one row per rule, in spec order, and the records it refuses.
    `targets` are the next held edition's rows by id (empty for the newest edition)."""
    rows = []
    for rule in rules:
        row = row_of(ed, rule, records.get(rule["id"], {}))
        row["state"] = state_of(ed, row, schema, targets)
        rows.append(row)
    return View(spec_order(rows), record_problems(ed, {r["id"]: r for r in rules}, records)
                + row_field_problems(ed, rules, records, schema))


def _edition(schema: Schema, year: int | None) -> Edition:
    return schema.newest if year is None else schema.edition(year)


def _join_tree(ed: Edition, schema: Schema, tree: Tree, records: dict[str, dict[str, Any]]) -> View:
    """`ed`'s view in `tree` of `records`: its catalog and, for an older edition, the next held edition's rows as `tree`
    has them (a commit that holds an older store holds the store its change records name, or the commit is refused)."""
    if ed.newest:
        targets: list[Row] = []
    elif tree.rev is None:
        targets = inventory(ed.next_held, schema, tree)
    elif (at := inventory_at(tree.rev, ed.next_held, tree.root)) is None:
        raise SystemExit(f"inventory_at {tree.rev}: the commit holds a {ed.year} store but no {ed.next_held} store, "
                         f"which its change records name")
    else:
        targets = at
    return join(ed, ed.rules(tree), records, schema, {r["rule-id"]: r for r in targets})


def view(year: int | None = None, schema: Schema | None = None, tree: Tree = WORKING_TREE) -> View:
    """The view of the held edition `year` (the newest by default) in the working tree `tree`, refused records and all."""
    if tree.rev is not None:
        raise ValueError(f"view() and inventory() read a working tree; the view at {tree.rev} is inventory_at")
    schema = schema or load_schema(tree)
    ed = _edition(schema, year)
    return _join_tree(ed, schema, tree, read_store(inventory_dir(ed, tree.root)))


def refuse(year: int, problems: list[Problem]) -> None:
    """A SystemExit naming every problem of `year`'s view; nothing when there is none."""
    if problems:
        raise SystemExit(f"inventory {year}: the view refuses {len(problems)} store record(s):\n  "
                         + "\n  ".join(map(str, problems)))


def inventory(year: int | None = None, schema: Schema | None = None, tree: Tree = WORKING_TREE) -> list[Row]:
    """THE VIEW: every rule of the held edition `year` (the newest by default) in `tree`, in spec order, its adjudication
    joined and its state computed. A refused store record is a SystemExit naming each one: a row silently read past would
    be a row silently wrong. `tree` is a working tree (the repository's by default); a commit's view is `inventory_at`."""
    schema = schema or load_schema(tree)
    v = view(year, schema, tree)
    refuse(_edition(schema, year).year, v.problems)
    return v.rows


def inventory_at(rev: str, year: int | None = None, repo: pathlib.Path = REPO) -> list[Row] | None:
    """The held edition `year`'s view (the newest by default) as committed at `rev` of `repo` (spec order), or None when
    `rev` has no store of it: that commit's store joined with that commit's catalog under that commit's schema and
    registers, so a change to any of them is seen as the change it is. A whole-row commit holds whole rows, which are
    its rows as committed. A record the view would refuse is history, not this reader's to refuse.

    The store is located by the working tree's editions (a commit whose schema lacks the editions has none to
    name it), and joined under the commit's own."""
    tree = Tree(repo, rev)
    records = store_at(tree, NEWEST if year is None else edition(year))
    if records is None:
        return None
    if all("state" in r for r in records):      # whole rows: every record holds a state
        return spec_order(records)
    # Every other file the view reads at this commit, in two batches (a partial clone fetches each in one request); a file
    # the view reads that `read_view_ahead` did not is refused by name (`NotReadAhead`), never read as absent.
    tree = read_view_ahead(tree)
    schema = load_schema(tree)
    return _join_tree(_edition(schema, year), schema, tree, {r["rule-id"]: r for r in records}).rows


# -- the audit, the summary, the parity witness ---------------------------------------------------------------------------

def check() -> int:
    """THE GATE AUDIT: every held edition's view, and each older edition's change records (`lineage.next_errors`).
    Prints one line per edition; returns 1 on a finding. (Whether an edition may be LINKED is the EDITION GATES audit's
    question, `edition_gates.check`: this module is in the conformance-suite generator's import closure, and the
    reconciliation ledgers' reader is not.)"""
    schema = load_schema()
    findings: list[str] = edition_key_errors(raw_schema())
    for year in sorted(HELD, reverse=True):
        ed = schema.edition(year)
        v = view(year, schema)
        findings += [f"{year}: {p}" for p in v.problems]
        line = f"inventory {year}: {len(v.rows)} rules, {gaps(v.rows)} GAP"
        # A row whose text a reconstruction holds (the catalog's `provisional`) is judged on text that is
        # not the standard's: the view says how many, and each such row carries the mark.
        if provisional := sum(1 for r in v.rows if r.get("provisional", "none") != "none"):
            line += f" ({provisional} provisional: a reconstruction's text, kb/Work PB4952)"
        if not ed.newest:
            targets = {r["rule-id"]: r for r in inventory(ed.next_held, schema)}
            findings += [f"{year}: {r['rule-id']}: {e}" for r in v.rows for e in lineage.next_errors(r, ed, schema, targets)]
            kinds = Counter((r["next"] or {}).get("kind") or "unclassified" for r in v.rows)
            line += (f"; change records {dict(sorted(kinds.items()))}; "
                     f"{len(lineage.new_rules(ed, v.rows, targets))} rule(s) of {ed.next_held} NEW (derived)")
            if schema.edition(ed.next_held).newest:
                d = lineage.band_drift(ed, v.rows, targets, schema)
                line += (f"\n  band {ed.spelling}: {len(d.unstored)} rule(s) a KEPT chain reaches lack it, {len(d.unproven)} "
                         f"name it that no KEPT chain reaches, {len(d.unclassified)} rule(s) of {year} unclassified: the "
                         f"stored {ed.spelling} leaves the bands when all three are 0 (--band-drift lists them; kb/Work "
                         f"PB4996)")
        print(line)
    for f in findings[:40]:
        print(f"  ✗ {f}")
    print(f"=== INVENTORY VIEW: {'GREEN' if not findings else f'RED — {len(findings)} finding(s)'} ===")
    return 1 if findings else 0


def gaps(rows: list[Row]) -> int:
    """How many of `rows` are a GAP: the burn-down metric, which the session probe and the ledger report per edition."""
    return sum(1 for r in rows if r["state"] == "GAP")


#: The causes `gap_causes` counts a GAP row under, in the order the views print them.
UNWITNESSED, UNADJUDICATED, OPEN = "inherited, no own-edition witness", "never adjudicated", "open"


def gap_causes(ed: Edition, rows: list[Row], schema: Schema, views: dict[int, list[Row]]) -> dict[str, int]:
    """`rows`' GAP rows (edition `ed`'s) by cause (kb/Work PB5675): a chained row whose chain is closed but which carries
    no witness of its own at `ed` (`lineage.unwitnessed`); a row with no verdict and no change record; every other GAP.
    `views` are the held editions' rows by year (`edition_views`), for the next held edition's states."""
    targets = {} if ed.newest else {r["rule-id"]: r for r in views[ed.next_held]}
    out = dict.fromkeys((UNWITNESSED, UNADJUDICATED, OPEN), 0)
    for r in rows:
        if r["state"] != "GAP":
            continue
        if not ed.newest and lineage.unwitnessed(r, ed, schema, targets):
            out[UNWITNESSED] += 1
        elif not r.get("verdict") and not r.get("next"):
            out[UNADJUDICATED] += 1
        else:
            out[OPEN] += 1
    return out


def gap_text(ed: Edition, rows: list[Row], schema: Schema, views: dict[int, list[Row]]) -> str:
    """`rows`' GAP count with its causes, as every per-edition report prints it: `835 GAP (803 inherited, no own-edition
    witness · 32 never adjudicated)`, each cause with none left out."""
    causes = {k: v for k, v in gap_causes(ed, rows, schema, views).items() if v}
    return f"{gaps(rows)} GAP" + (f" ({' · '.join(f'{v} {k}' for k, v in causes.items())})" if causes else "")


def edition_views(schema: Schema | None = None) -> dict[int, list[Row]]:
    """Every held edition's rows by year, newest first: each older edition's state is its chain's, evaluated at its own
    edition (DESIGN-spec-conformance-review.md section 10.2). The one read behind every per-edition report."""
    schema = schema or load_schema()
    return {year: inventory(year, schema) for year in sorted(HELD, reverse=True)}


def pending(ed: Edition, tree: Tree = WORKING_TREE) -> dict[str, int]:
    """What keeps `ed`'s rule count a LOWER BOUND, each by its count, all in
    `Edition.outside`, whose rules are not counted yet: the clauses its content-keyed manifest holds pending, the
    rule-shaped headings no kind types, the units of unnumbered text awaiting a disposition (
    `pending-units`, a count) and those a reader alone keeps out (`units-awaiting-refuter`, a count); {} when the count is the whole denominator. THE one reading of the bound: `lower_bound`
    prints it and `edition_status.inventory_part` counts it."""
    out = ed.outside(tree)
    counts = {what: len(v) for v, what in ((out.get("pending-clauses", []), "clauses awaiting adjudication"),
                                           (out.get("untyped-headings", []), "rule-shaped headings awaiting a type")) if v}
    if units := out.get("pending-units", 0):
        counts["units of unnumbered text"] = units
    if read := out.get("units-awaiting-refuter", 0):
        counts["units kept out by a reading no refuter has judged"] = read
    return counts


def bound_text(bound: dict[str, int]) -> str:
    """`pending`'s items as one plain clause (`2308 units of unnumbered text have no rule row yet`); "" when there are none.
    THE one wording of the bound, shared by `lower_bound` and `edition_status.inventory_count`."""
    return (", ".join(f"{n} {what}" for what, n in bound.items()) + " have no rule row yet") if bound else ""


def lower_bound(ed: Edition, tree: Tree = WORKING_TREE) -> str:
    """The note every printed rule count of `ed` carries while its count is a lower bound (`pending`); "" when the count
    is the whole denominator."""
    text = bound_text(pending(ed, tree))
    return f" (a lower bound: {text})" if text else ""


def summary() -> list[str]:
    """The session probe's lines: each held edition's rules and GAP count side by side (the burn-down metric), then each
    edition's adjudicated verdicts and the CONFORMS rows a spec-derived test would close; it changes no row's state."""
    schema = load_schema()
    views = edition_views(schema)
    lines = ["invent : " + " | ".join(f"{year} {len(rows)} rules{lower_bound(schema.edition(year))} · "
                                      f"{gap_text(schema.edition(year), rows, schema, views)}"
                                      for year, rows in views.items()) + " (v1.0 = zero GAP)"]
    for year, rows in views.items():
        adjudicated = [r for r in rows if r["verdict"]]
        if adjudicated:
            by_verdict = Counter(r["verdict"] for r in adjudicated).most_common()
            lines.append(f"       {year}: {len(adjudicated)} adjudicated · " + " · ".join(f"{v} {n}" for v, n in by_verdict))
        # "test-needed" is a row that DID NOT CLOSE, not a row with an empty test-ref: a row can cite a NIST golden or a
        # *_MatchesLegacy differential, which resolves on disk, and still be open (only a SPEC-DERIVED test closes one).
        if need := sum(1 for r in adjudicated if r["verdict"] == "CONFORMS" and r["state"] == "GAP"):
            lines.append(f"       {year}: {need} CONFORMS still test-needed (each is one spec-derived golden from OK)")
    return lines


def band_drift(year: int) -> lineage.BandDrift:
    """The band drift of the older held edition `year` against the newest edition's stored bands (`lineage.band_drift`):
    the adjudication the stored band token's retirement waits on."""
    schema = load_schema()
    ed = schema.edition(year)
    if ed.newest or not schema.edition(ed.next_held).newest:
        raise SystemExit(f"--band-drift: {year}'s next held edition must be the newest, whose rows carry the bands")
    return lineage.band_drift(ed, inventory(year, schema), {r["rule-id"]: r for r in inventory(ed.next_held, schema)},
                              schema)


def states(year: int | None = None) -> dict[str, str]:
    """Each rule of the held edition `year`'s view (the newest by default) and its computed state: what the C# view's state
    rule is held to."""
    return {r["rule-id"]: r["state"] for r in inventory(year)}


# -- self-test ------------------------------------------------------------------------------------------------------------

#: The probe `markdown_opened` runs: arm an open hook, THEN import the view and compute every held edition's states and
#: every lazy input of the state rule, and print each Markdown file opened. `{plant}` is code run after the import (a
#: regression the self-test plants to prove the probe can fail; empty for the real question).
_NO_MARKDOWN_PROBE = """
import json, sys
sys.path.insert(0, {spec!r})
opened = []
sys.addaudithook(lambda e, a: opened.append(str(a[0])) if e == "open" and str(a[0]).lower().endswith(".md") else None)
import inventory_schema, inventory_view
{plant}
schema = inventory_schema.load_schema()
for year in inventory_schema.HELD:
    inventory_view.inventory(year, schema)
schema.register_items(), schema.register_leads(), schema.derivation.register, schema.derivation.undefined, schema.catalog
print("OPENED " + json.dumps(opened))
"""


def markdown_opened(plant: str = "") -> list[str]:
    """Every Markdown file a fresh interpreter opens computing the view (see `_NO_MARKDOWN_PROBE`)."""
    import subprocess  # noqa: PLC0415
    code = _NO_MARKDOWN_PROBE.format(spec=str(pathlib.Path(__file__).resolve().parent), plant=plant)
    r = subprocess.run([sys.executable, "-c", code], capture_output=True, text=True, encoding="utf-8", cwd=REPO)
    line = next((ln for ln in r.stdout.splitlines() if ln.startswith("OPENED ")), None)
    if r.returncode != 0 or line is None:
        raise SystemExit(f"the no-Markdown probe failed (exit {r.returncode}):\n{r.stdout}\n{r.stderr}")
    return json.loads(line[len("OPENED "):])

def self_test() -> int:
    from scratch_repo import ScratchRepo, scratch_dir  # noqa: PLC0415  (scripts/: the one scratch fixture)
    from inventory_store import write_store  # noqa: PLC0415
    schema = load_schema()
    fails: list[str] = []

    def ok(cond: bool, what: str) -> None:
        print(("  ok    " if cond else "  FAIL  ") + what)
        if not cond:
            fails.append(what)

    ed = edition(2023)
    rules = [{"id": "GR-4.10-1", "section": "4.10", "kind": "GR", "ordinal": 1, "sublist": None, "subject": "s",
              "text": "Ten."},
             {"id": "GR-4.2-1", "section": "4.2", "kind": "GR", "ordinal": 1, "sublist": None, "subject": "s",
              "text": "Two  \\*x*."},
             {"id": "DOC-A.1-1", "section": "A.1", "kind": "DOC", "ordinal": 1, "sublist": None, "subject": "d",
              "text": "Doc."}]
    adjudicated = {"rule-id": "GR-4.2-1", "rule-digest": rule_digest("Two *x*."), "verdict": "PARTIAL",
                   "code-location": "src/WiseOwl.Cobol.Compiler/X.cs", "notes": "n"}
    v = join(ed, rules, {"GR-4.2-1": adjudicated, "DOC-A.1-1": {"rule-id": "DOC-A.1-1", "rule-digest": rule_digest("Doc."),
                                                       "enumerates": "none"}}, schema, {})
    ok([r["rule-id"] for r in v.rows] == ["GR-4.2-1", "GR-4.10-1", "DOC-A.1-1"] and not v.problems,
       "one row per catalog rule, in spec order (numeric parts numerically, the Annex after the clauses)")
    two, ten = v.rows[0], v.rows[1]
    ok(two["verdict"] == "PARTIAL" and two["kind"] == "GR" and two["section"] == "4.2" and two["state"] == "GAP"
       and "text" not in two and "id" not in two, "a row joins its catalog fields and its adjudication, its state computed")
    ok(ten["verdict"] == "" and ten["editions"] == "" and ten["state"] == "GAP",
       "a rule with no store file is a row with empty adjudication, and a GAP")
    ok(rule_digest("Two  \\*x*.") == rule_digest("Two *x*.") != rule_digest("Two y."),
       "the digest ignores whitespace and the transcription's escapes, and sees the words")

    def refused(records: dict[str, dict[str, Any]]) -> list[Problem]:
        return [p for p in join(ed, rules, records, schema, {}).problems if not p.row_field]

    ok([(p.rule_id, p.drifted) for p in refused({"GR-9.9-1": {"rule-id": "GR-9.9-1"}})] == [("GR-9.9-1", False)]
       and "no rule of the 2023 catalog" in str(refused({"GR-9.9-1": {"rule-id": "GR-9.9-1"}})[0]),
       "a store file of a rule the catalog no longer has is refused")
    ok(any("never holds" in p.text and "'state'" in p.text and "'section'" in p.text and not p.drifted
           for p in refused({"GR-4.2-1": {**adjudicated, "section": "4.2", "state": "GAP"}})),
       "a store file holding a catalog field or a state is refused: each fact has one home")
    ok([(p.rule_id, p.drifted) for p in refused({"GR-4.2-1": {**adjudicated, "rule-digest": "000000000000"}})]
       == [("GR-4.2-1", True)], "a store file decided against other text is refused, as a drift (kb/Work PB698)")
    try:
        refuse(2023, refused({"GR-9.9-1": {"rule-id": "GR-9.9-1"}}))
        named = ""
    except SystemExit as e:
        named = str(e.code)
    ok("GR-9.9-1: adjudicates no rule" in named, "a refusal names each refused rule")
    # The row fields: each rule of a kind the schema names carries them, decided and legal.
    sr = [{"id": "SR-4.2-1", "section": "4.2", "kind": "SR", "ordinal": 1, "sublist": None, "subject": "s", "text": "It shall be."},
          {"id": "DOC-A.1-1", "section": "A.1", "kind": "DOC", "ordinal": 1, "sublist": None, "subject": "d", "text": "Doc."}]
    sr_rec = {"rule-id": "SR-4.2-1", "rule-digest": rule_digest("It shall be."), "restricts": "yes", "restricts-by": "shall",
              "identified-as": "syntax-rule"}
    doc_rec = {"rule-id": "DOC-A.1-1", "rule-digest": rule_digest("Doc."), "enumerates": "none"}

    def row_problems(sr_fields: dict[str, Any], doc_fields: dict[str, Any] | None = None) -> list[str]:
        records = {"SR-4.2-1": {**sr_rec, **sr_fields}, "DOC-A.1-1": {**doc_rec, **(doc_fields or {})}}
        return [p.text for p in join(ed, sr, records, schema, {}).problems if p.row_field]

    ok(row_problems({}) == [], "a rule with its row fields decided is not refused")
    ok(len([p for p in join(ed, sr, {}, schema, {}).problems if p.row_field]) == 3,
       "an SR without restricts and identified-as, and a DOC without enumerates, are refused (each field the kind needs)")
    ok(any("cite the words" in w for w in row_problems({"restricts-by": ""})), "restricts yes without its words is refused")
    ok(any("says 'shall'" in w for w in row_problems({"restricts": "no"})), "restricts no with words is refused")
    ok(any("not one of" in w for w in row_problems({"identified-as": "grammar"})), "an identified-as outside its values is refused")
    ok(any("not of the form" in w for w in row_problems({}, {"enumerates": "Fixed"})), "an enumerates outside its form is refused")
    ok(row_problems({}, {"enumerates": "fixed,variable"}) == [], "an enumerates of two values stands")
    ok(any("decided on SR/FMT rules, and this is a DOC" in w for w in row_problems({}, {"restricts": "no"})),
       "a row field on another kind is refused")
    old = edition(1985)
    roman = [{"id": f"1985-GR-{loc}-1", "locator": loc, "section": loc.split(".")[0], "kind": "GR", "ordinal": 1,
              "subject": "s", "text": loc} for loc in ("IX.2.3", "V.1.2", "XVII.1", "IV.4.2", "A.2.5")]
    rows85 = join(old, roman, {}, schema, {}).rows
    ok([r["section"] for r in rows85] == ["IV.4.2", "V.1.2", "IX.2.3", "XVII.1", "A.2.5"]
       and all(r["next"] == {} and "editions" not in r and r["state"] == "GAP" for r in rows85),
       "an older edition's row is located by its locator, a Roman part by its value, and carries next, not editions")

    # The view at a commit: that commit's store, catalog and schema; and a whole-row commit's rows as committed.
    t = scratch_dir("inventory-view-")
    repo = ScratchRepo.init(t / "repo")
    repo.commit("pre-PB4992", {ed.store + "/GR-4.2-1.json": json.dumps(
        {"rule-id": "GR-4.2-1", "section": "4.2", "kind": "GR", "ordinal": 1, "verdict": "PARTIAL", "state": "GAP"})})
    ok([(r["rule-id"], r["state"]) for r in inventory_at("HEAD", 2023, repo.path) or []] == [("GR-4.2-1", "GAP")],
       "a commit before PB4992 is read as its whole rows, as committed")
    repo.write({ed.store + "/GR-4.2-1.json": None})
    write_store([adjudicated], repo.path / ed.store)
    # Every held edition's catalog is a file of the commit, as the schema it commits holds them (the state rule's
    # `Schema.catalog` reads each); the older ones are empty here.
    repo.commit("the view", {ed.catalog: json.dumps({"rules": rules}), SCHEMA_REL: WORKING_TREE.text(SCHEMA_REL),
                             **{e.catalog: json.dumps({"rules": []}) for e in schema.all_editions
                                if e.held and e.catalog != ed.catalog}})
    at = inventory_at("HEAD", 2023, repo.path) or []
    ok([(r["rule-id"], r["verdict"], r["state"]) for r in at]
       == [("GR-4.2-1", "PARTIAL", "GAP"), ("GR-4.10-1", "", "GAP"), ("DOC-A.1-1", "", "GAP")],
       "a later commit's view joins its own catalog and store, its states computed under its own schema")
    ok(inventory_at("HEAD", 1985, repo.path) is None and inventory_at("no-such-rev", 2023, repo.path) is None,
       "a commit with no store of an edition has no view of it")
    # Branch: the state rule's other inputs (the registers' extract, the Annex A.2 list, the catalog's rule ids)
    # are read as the commit has them, never from the working tree.
    at_schema = load_schema(Tree(repo.path, "HEAD"))
    undefined_rel = at_schema.derivation.undefined_list
    repo.commit("registers", {
        REGISTER_EXTRACT_REL: json.dumps({"annexA1": [{"key": "DOC-A.1-1", "lead": "Provided."}], "derivations": [
            {"key": "DRV-GR-4.2-1", "arm": "undefined-A.2", "names": "A.2 item 1", "signature": "owner"}]}),
        undefined_rel: json.dumps({"items": [{"item": 1, "rule-ids": ["GR-4.2-1"]}]})})
    at_schema = load_schema(Tree(repo.path, "HEAD"))
    ok(at_schema.register_items() == {"DOC-A.1-1"} and at_schema.register_items() != schema.register_items()
       and at_schema.derivation.undefined == {1: {"GR-4.2-1"}}
       and list(at_schema.derivation.register) == ["DRV-GR-4.2-1"]
       and set(at_schema.catalog) == {"GR-4.10-1", "GR-4.2-1", "DOC-A.1-1"},
       "a commit's schema reads that commit's register extract, Annex A.2 list and catalog, not the working tree's")
    # Branch: one rule says a DOC row is determined, by its own determination or by the §2 or §5 disposition its anchor names.
    stated = load_schema(schema.tree)
    stated._register_items, stated._postures = {"DOC-A.1-1"}, {"DOC-A.3-1", "A.4.6"}
    ok([stated.determined({"rule-id": r, "kind": k}) for r, k in (
           ("DOC-A.1-1", "DOC"), ("DOC-A.3-1", "DOC"), ("DOC-A.4.6-2", "DOC"),
           ("DOC-A.1-2", "DOC"), ("DOC-A.3-2", "DOC"), ("DOC-A.4.7-2", "DOC"), ("DOC-A.4.1-p3", "DOC"), ("GR-4.2-1", "GR"))]
       == [True] * 3 + [False] * 5,
       "a DOC row is determined by its own §7 row, its §2 item or its §5 module, and by nothing else")
    # branch: the refuter record file a §8 row names is an input of the view the schema does not
    # name, so a commit's read-ahead read it as absent and an UPHELD claude-signed argued row computed GAP at the commit.
    refute_rel = "adjudication/fixture/refute.jsonl"
    repo.commit("a refuted derivation", {
        REGISTER_EXTRACT_REL: json.dumps({"annexA1": [{"key": "DOC-A.1-1", "lead": "Provided."}], "derivations": [
            {"key": "DRV-GR-4.10-1", "arm": "unpopulatable-antecedent", "signature": "claude: 2026-11-12",
             "names": "the closed set of states this fixture reaches", "refuter": refute_rel}]}),
        refute_rel: json.dumps({"rule-id": "GR-4.10-1", "outcome": "UPHELD"}) + "\n"})
    argued = {"rule-id": "GR-4.10-1", "verdict": "CONFORMS", "derivation": schema.derivation.anchor_for({"rule-id": "GR-4.10-1"})}

    def refusal_codes(tree: Tree) -> list[str]:
        s = load_schema(tree)
        return [r.code for r in s.derivation.refusals(argued, s)]

    head = Tree(repo.path, "HEAD")
    ok(refusal_codes(read_view_ahead(head)) == refusal_codes(head) == []
       and refuter_files(head.json(REGISTER_EXTRACT_REL)) == [refute_rel],
       f"a commit's read-ahead holds the refuter record its register names: the UPHELD argued row stands, as it does live ({refusal_codes(read_view_ahead(head))})")
    ok(head.read_ahead([refute_rel, "no/such/file.json"]).files == {
        refute_rel: head.text(refute_rel), "no/such/file.json": None},
       "a read-ahead holds every path it was asked: a file the commit lacks as None")
    # The view, states included, opens no document. The conformance
    # manifest's generator runs it inside the compiler tests, where a document is inert. Asked of
    # a FRESH interpreter whose hook is armed before the view is imported: in this one, earlier arms have
    # already filled every lazy input, so a hook armed here could see nothing.
    opened = markdown_opened()
    ok(opened == [], f"the view and the state rule open no Markdown document (opened {opened[:3]})")
    planted = markdown_opened("import conformance_source; inventory_schema.Schema.register_items = "
                              "lambda self: set(conformance_source.load().a1_determinations())")
    ok(any("docs/conformance/" in p.replace("\\", "/") for p in planted),   # the statement's sources
       f"the probe sees a state input that reads the Markdown register (planted; opened {planted[:3]})")
    # Branch: a tree main never held (a WIP checkpoint whose schema predates `editions.of`) is refused by name.
    old_raw = raw_schema()
    old_raw["editions"]["values"] = [e["spelling"] for e in old_raw["editions"].pop("of")]
    repo.commit("a WIP checkpoint", {SCHEMA_REL: json.dumps(old_raw)})
    wip = repo.git("rev-parse", "HEAD").strip()
    try:
        inventory_at(wip, 2023, repo.path)
        refused = ""
    except SystemExit as e:
        refused = str(e.code)
    ok(wip in refused and "'of'" in refused and "--first-parent" in refused,
       "a commit whose schema the reader cannot read is refused, naming the commit and the key, never read past")

    live = view(2023, schema)
    ok(not live.problems and len(live.rows) == len(ed.rules()), "the working tree's 2023 view refuses nothing, one row per rule")
    print(f"=== INVENTORY VIEW SELF-TEST: {'PASS' if not fails else 'FAIL - ' + str(len(fails))} ===")
    return 1 if fails else 0


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description="The traceability inventory, as a view (kb/Work PB4992).")
    mode = ap.add_mutually_exclusive_group(required=True)
    mode.add_argument("--check", action="store_true", help="the gate audit of every held edition's view")
    mode.add_argument("--summary", action="store_true", help="each edition's rules, GAP and verdicts")
    mode.add_argument("--states", action="store_true", help="`JSON {rule-id: state}` of one edition's view")
    mode.add_argument("--band-drift", action="store_true",
                      help="`JSON {unstored, unproven, unclassified}`: the newest edition's stored bands against the "
                           "chains of an older edition (--edition, default the oldest held)")
    mode.add_argument("--self-test", action="store_true")
    ap.add_argument("--edition", type=int, help="the held edition --states or --band-drift reads")
    a = ap.parse_args(argv)
    if a.self_test:
        return self_test()
    if a.check:
        return check()
    if a.band_drift:
        print("JSON " + json.dumps(band_drift(a.edition or min(HELD))._asdict(), indent=1))
        return 0
    if a.summary:
        print("\n".join(summary()))
        return 0
    print("JSON " + json.dumps(states(a.edition), separators=(",", ":")))
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
