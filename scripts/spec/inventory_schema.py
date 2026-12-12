#!/usr/bin/env python3
"""The P14 traceability-inventory schema, loaded from data — imported by every Python consumer.

⛔ WHERE THE RULES LIVE. The verdict vocabulary, each verdict's `resolves` flag and each verdict's required
evidence fields are DATA, in `tests/version-matrix/inventory-schema.json`. Nothing here — and nothing in
`inventory_view.py`, `record_verdicts.py` or the C# gate — carries its own copy of that list. Adding a verdict is
an edit to the JSON and nothing else. This is CLAUDE.md rule 5 applied to the thing most likely to drift: the DA
wave's whole lesson (`feedback_one_rule_one_place`) was that every symptom traced back to one rule written down in
more than one place.

⚖ WHAT IS AND IS NOT DUPLICATED. Two engines evaluate these rules at two different times: this module at RECORD
time, and `SpecTraceabilityInventoryDriftTests` at BATTERY time. Both read the same JSON, so neither hard-codes a
verdict name, a flag or a field — what exists twice is the ten-line evaluator, not the rule. And the divergence
that would matter is itself gated: the C# side asserts that every rule's state as it computes it equals the state the
Python view computes (`inventory_view.py --states`), so a Python evaluator that drifted from the C# one turns the
battery red instead of quietly inflating the burn-down.

DIVISION OF LABOUR between the two, deliberately with NO overlap:
  · SHAPE      — verdict is in the vocabulary, required fields present, editions legal, rule-id known, and — for a
                 kind that declares evidence rules (`kinds`) — the computed register anchor is present and every
                 fragment on an `anchored-files` path is a legal anchor of that file's space. Decidable from the
                 record, the schema and THE REGISTER THE SCHEMA NAMES (`kinds.DOC.anchor-template` points at
                 docs/CONFORMANCE.md §7, and `anchor_obliged` asks whether that document
                 actually carries the row — see below). It still does not go looking in `src/`.
                 Checked HERE, at record time, so a malformed batch never reaches the inventory.
  · REFERENCE  — the code-location symbol still exists, the test-ref names a test that is really on disk.
                 Checked ONLY by the C# battery gate, because it must keep holding as the tree changes underneath
                 an already-recorded row. Re-checking it here would be the same rule in two places. That covers a
                 `path#Symbol` spelled in a row's `notes` prose too; the one thing this side adds is
                 a SHAPE rule about the record: retiring a witness may not leave its symbol in the prose
                 (`retired_symbols_left_in_prose`).
"""
from __future__ import annotations

import dataclasses
import functools
import json
import pathlib
import re
import subprocess
import sys
from collections.abc import Callable, Iterable, Mapping
from typing import Any, NamedTuple
sys.path.append(str(pathlib.Path(__file__).resolve().parents[1]))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402
import git_batch  # noqa: E402  (scripts/: one git process for many objects)

REPO = pathlib.Path(__file__).resolve().parents[2]
SCHEMA_REL = "tests/version-matrix/inventory-schema.json"
# The IMPLEMENTOR-DEFINED ELEMENT REGISTER is docs/CONFORMANCE.md §7, whose rows are keyed by the inventory rule-id
# `DOC-A.1-<n>` because `kinds.DOC.anchor-template` computes that key as the row's own anchor; `conformance_source.py` is the
# one reader of it. An item's FURTHER determinations are keyed by that id plus a letter (`DOC-A.1-92b`,
#); no inventory row anchors on those.
#: THE REGISTERS' EXTRACT: what the tests and the state rule read of docs/CONFORMANCE.md's §7 and §8 (each §7 row's key
#: and determination lead; each §8 row's key, arm, names, signature and refuter file), written from the Markdown by
#: `conformance_source.py`, the one reader of it (`doc_audits.py --write-register`) and held fresh by the DOC AUDITS audit. The state rule reads
#: the EXTRACT, never the Markdown: a document is inert, so no compiler test, nor the Python it runs, may open one
#: (the conformance manifest's generator computes states inside the compiler tests, where a document is inert).
REGISTER_EXTRACT_REL = "tests/version-matrix/conformance-register.json"
#: What a §8 row's `Refuted` cell holds when it names no refuter record file.
NO_REFUTER = frozenset({"", "—", "-"})


@dataclasses.dataclass(frozen=True)
class Tree:
    """The tree a view of the inventory reads every file from: the working tree at `root`, or, with `rev`, that commit of
    the repository at `root`. The state rule reads more than the store: the schema, the catalog, docs/CONFORMANCE.md's
    registers and the Annex A.2 list. A view of a commit reads each of them as that commit has it, and a view of another
    worktree reads that worktree's. `files`, when given, are the commit's files already read
    (by path), as a reader that reads a commit's blobs in one batch has them (`read_view_ahead`): every path it was ASKED, its text or None for a file the commit lacks.

    ⛔ A PATH IT WAS NOT ASKED IS `NotReadAhead`, never None. The view's inputs grow
    (the older catalogs, then the refuter record files a §8 row names), and when a read-ahead list missed one the commit's
    view answered "the commit has no such file" and computed GAP where the live view computed OK: silently, because a
    missing file is a legal answer. A reader that reads a file it did not read ahead now fails by name."""
    root: pathlib.Path = REPO
    rev: str | None = None
    files: Mapping[str, str | None] | None = None

    def git(self, *args: str, stdin: bytes | None = None) -> bytes | None:
        """`git <args>`'s stdout in `root`, or None when it fails (a revision or a path the commit lacks)."""
        r = subprocess.run(["git", *args], cwd=self.root, input=stdin, capture_output=True)
        return r.stdout if r.returncode == 0 else None

    def text(self, rel: str) -> str | None:
        """The file `rel` (repository-relative, `/`-separated) in this tree, or None when the tree has none."""
        if self.files is not None:
            if rel not in self.files:
                raise NotReadAhead(f"{rel} at {self.rev}: the view read a file its reader did not read ahead; every "
                                   f"file the view reads is `Schema.view_files` or `refuter_files` (`read_view_ahead`)")
            return self.files[rel]
        if self.rev is None:
            p = self.root / rel
            return p.read_text(encoding="utf-8") if p.is_file() else None
        data = self.git("show", f"{self.rev}:{rel}")
        return None if data is None else data.decode("utf-8")

    def json(self, rel: str) -> Any:
        text = self.text(rel)
        return None if text is None else json.loads(text)

    def read_ahead(self, rels: Iterable[str]) -> Tree:
        """This commit with the files `rels` read in one batch (`git_batch`): every file a reader will ask for, so a
        partial clone (CI's `filter: blob:none`) fetches the commit's missing blobs in ONE request, not one per file (the
        merge queue's CI checkout). A file the commit lacks is read as None; the files already read are kept, so
        a reader reads ahead in stages (`read_view_ahead`). A working tree reads its files directly and is returned as it is."""
        if self.rev is None:
            return self
        held = self.files or {}
        asked = [rel for rel in dict.fromkeys(rels) if rel not in held]
        if not asked:
            return self if self.files is not None else Tree(self.root, self.rev, {})
        ids = git_batch.path_ids(self.root, self.rev, asked) or {}   # trees only: no blob fetched
        data = dict(git_batch.blobs(self.root, ids.values()))
        return Tree(self.root, self.rev, {**held, **{rel: data[ids[rel]].decode("utf-8") if rel in ids else None
                                                      for rel in asked}})


class NotReadAhead(RuntimeError):
    """A read-ahead tree (`Tree.files`) was asked for a file it was not given: its reader's read-ahead list is short."""


WORKING_TREE = Tree()


def raw_schema(tree: Tree = WORKING_TREE) -> dict[str, Any] | None:
    """THE ONE PARSE OF THE INVENTORY SCHEMA: the JSON of
    `SCHEMA_REL` as `tree` has it, a fresh dict on every call (so a self-test may plant an entry in it and build a `Schema`
    of it), or None when the tree has no schema file. `load_schema` and every script that needs the raw entries call this;
    none opens or parses the file itself, and the RULE 7 drift test (scripts/selftests/spec/inventory_schema/) holds them
    to it."""
    return tree.json(SCHEMA_REL)


@dataclasses.dataclass(frozen=True)
class Edition:
    """An edition of the standard as the schema's `editions.of` states it, the one home of the editions (kb/Work PB4991): its year, its spelling in an `editions` band, and for an edition the inventory HOLDS its
    rule catalog, the catalog key that locates a rule in its text (the view's `section`), its store directory, the single
    file that holds its store in the legacy layout (if any) and the adjudicated fields its store holds. `next_held` and
    `bridged` are computed from the order. What differs between editions is this data: no code names a year."""
    year: int
    spelling: str
    catalog: str | None
    locator: str | None
    store: str | None
    legacy_file: str | None
    adjudicated: tuple[str, ...]
    #: The next held edition after this one IN THE LINEAGE, which an older row's change record names; None for the
    #: newest. A held edition the schema marks `linked: false` is skipped (kb/Work PB5256): no record names it yet.
    next_held: int | None
    #: Is an edition between this one and `next_held` out of the lineage, so that a change record over it is a bridge?
    bridged: bool
    #: Is this held edition in the lineage (kb/Work PB5256)? An unlinked held edition has its catalog, its store, its rows
    #: and its GAP count, but the older editions' change records bridge over it, as over an edition not held, until the
    #: adjudication that writes their records into it links it (DESIGN-spec-conformance-review.md section 10.2).
    linked: bool = True

    @property
    def held(self) -> bool:
        return self.store is not None

    @property
    def newest(self) -> bool:
        """Is no later edition held? Its rows are judged on their own fields; an older edition's KEPT rows on their chain."""
        return self.held and self.next_held is None

    @property
    def statements(self) -> tuple[str, ...]:
        return tuple(f for f in self.adjudicated if f not in WITNESS_FIELDS and f not in ROW_FIELDS)

    @property
    def row_fields(self) -> tuple[str, ...]:
        """The schema's `row-fields` this edition's store holds: decided once per row, never a statement."""
        return tuple(f for f in self.adjudicated if f in ROW_FIELDS)

    def blank(self) -> dict[str, Any]:
        """The adjudicated fields of a rule nobody has adjudicated: each empty (the change record an empty object)."""
        return {f: {} if f == "next" else "" for f in self.adjudicated}

    def outside(self, tree: Tree = WORKING_TREE) -> dict[str, Any]:
        """What this edition's rule count leaves out: the catalog's
        `outside-denominator`, the content-keyed manifest's clauses awaiting a disposition (`pending-clauses`), the
        rule-shaped headings no kind types (`untyped-headings`) and the number of units of unnumbered text awaiting a
        disposition (`pending-units`); empty when the count is the whole denominator."""
        doc = tree.json(self.catalog) or {}
        return doc.get("outside-denominator", {})

    def rules(self, tree: Tree = WORKING_TREE) -> list[dict[str, Any]]:
        """This edition's catalog rules, as `tree` has them."""
        doc = tree.json(self.catalog)
        if doc is None:
            raise SystemExit(f"catalog not found: {self.catalog} in {tree.rev or tree.root}\n"
                             f"Run: python scripts/spec/extract_rule_catalog.py [--edition {self.year}]")
        return doc["rules"]


#: The keys an `editions.of` entry may carry, and no other (kb/Work PB5675): an entry is an edition's facts (its order,
#: its spelling, where its catalog and store are, the fields the store holds, whether it is linked). A key that says how
#: ONE edition's rows close would make two rules of one question (kb/Work PB5675 retired the one there was).
EDITION_KEYS = frozenset({"year", "spelling", "catalog", "locator", "store", "legacy-file", "adjudicated", "linked"})


def edition_key_errors(raw: dict[str, Any]) -> list[str]:
    """The `editions.of` entries of the schema `raw` that carry a key outside `EDITION_KEYS`, each named. The INVENTORY
    VIEW audit asks it of the working tree's schema (`inventory_view.check`); `editions_of` does not, because a history
    reader joins commits whose schema carried an edition key since retired (kb/Work PB5675)."""
    return [f"{SCHEMA_REL}: the edition {e.get('year')} carries {sorted(set(e) - EDITION_KEYS)}, which no edition has: an "
            f"edition is its {sorted(EDITION_KEYS)}, and how a row closes is one rule for every edition, never a key of "
            "one (kb/Work PB5675)" for e in raw["editions"]["of"] if set(e) - EDITION_KEYS]


def editions_of(raw: dict[str, Any]) -> tuple[Edition, ...]:
    """Every edition the schema `raw` names (`editions.of`), oldest first. A held edition (one with a `store`) names its
    catalog, locator and adjudicated fields; an edition out of order, or held without them, is a SystemExit."""
    entries = raw["editions"]["of"]
    years = [e["year"] for e in entries]
    if years != sorted(set(years)):
        raise SystemExit(f"{SCHEMA_REL}: editions.of must name each edition once, oldest first (got {years})")
    if unheld := [e["year"] for e in entries if "linked" in e and "store" not in e]:
        raise SystemExit(f"{SCHEMA_REL}: editions {unheld} say whether they are linked, but are not held")
    held = [e["year"] for e in entries if "store" in e]
    linked = [e["year"] for e in entries if "store" in e and e.get("linked", True)]
    if held and held[-1] not in linked:
        raise SystemExit(f"{SCHEMA_REL}: the newest held edition {held[-1]} ends the lineage and must be linked")
    out: list[Edition] = []
    for e in entries:
        if "store" in e and (missing := [k for k in ("catalog", "locator", "adjudicated") if not e.get(k)]):
            raise SystemExit(f"{SCHEMA_REL}: the held edition {e['year']} names no {missing}")
        nxt = next((y for y in linked if y > e["year"]), None)
        out.append(Edition(e["year"], e["spelling"], e.get("catalog"), e.get("locator"), e.get("store"),
                           e.get("legacy-file"), tuple(e.get("adjudicated", ())), nxt,
                           nxt is not None and any(e["year"] < y < nxt for y in years), e.get("linked", True)))
    return tuple(out)


def link_errors(editions: Iterable[Edition], reconciled: Callable[[int], bool]) -> list[str]:
    """Why the schema may not LINK a held edition into the lineage: a change record
    names a rule by its id, and an unreconciled transcription's ids still move (a rule its reconciliation restores
    renumbers the rest of its block), so a held edition is linked only once `reconciled(year)` holds, the ledger's fact
    (`verify_publishable.reconciled`). The EDITION GATES audit asks it of the schema (edition_gates.check)."""
    return [f"{SCHEMA_REL}: the held edition {e.year} is linked into the lineage, but its transcription is not reconciled "
            f"(verify_publishable.reconciled): its rule ids may still move under a change record; set `linked: false`"
            for e in editions if e.held and e.linked and not reconciled(e.year)]


def held_edition(editions: Iterable[Edition], year: int) -> Edition:
    """The held edition `year` of `editions`; an edition the inventory does not hold is a SystemExit."""
    held = {e.year: e for e in editions if e.held}
    if year not in held:
        raise SystemExit(f"inventory: edition {year} is not held ({SCHEMA_REL} editions.of holds {sorted(held)})")
    return held[year]


@dataclasses.dataclass(frozen=True)
class ChangeKind:
    """A kind of change record (the schema's `next.kinds`): does it name rules of the next edition (`to`), must it state
    its `reason`, and is its verdict its chain's (`chained`) rather than its own?"""
    name: str
    to: bool
    reason: bool
    chained: bool


@dataclasses.dataclass(frozen=True)
class ChangeRecord:
    """The shape of an older edition's change record, the schema's `next` (DESIGN-spec-conformance-review.md section
    10.2): the keys it may carry, the fields that state a verdict and its evidence, and its kinds. Exactly
    one kind is `chained` (KEPT): its record carries none of `verdict_fields` (a verdict and the code read behind it), and
    its rule is judged by its chain; its own-edition evidence, a `test-ref` or a `derivation` of its own, is not among
    them (kb/Work PB5675)."""
    keys: frozenset[str]
    verdict_fields: tuple[str, ...]
    kinds: Mapping[str, ChangeKind]

    @property
    def chained(self) -> ChangeKind:
        return next(k for k in self.kinds.values() if k.chained)


def change_record_of(raw: dict[str, Any]) -> ChangeRecord:
    """The schema `raw`'s `next`; a kind that is not one object of the three flags, or a count of chained kinds other
    than one, is a SystemExit."""
    spec = raw["next"]
    kinds: dict[str, ChangeKind] = {}
    for name, k in spec["kinds"].items():
        if not all(isinstance(k.get(f), bool) for f in ("to", "reason", "chained")):
            raise SystemExit(f"{SCHEMA_REL}: next.kinds.{name} states `to`, `reason` and `chained` as booleans")
        kinds[name] = ChangeKind(name, k["to"], k["reason"], k["chained"])
    if sum(k.chained for k in kinds.values()) != 1:
        raise SystemExit(f"{SCHEMA_REL}: exactly one of next.kinds is `chained` (the kind whose verdict is its chain's)")
    return ChangeRecord(frozenset(spec["keys"]), tuple(spec["verdict-fields"]), kinds)


_RAW_SCHEMA: dict[str, Any] | None = raw_schema()
if _RAW_SCHEMA is None:
    raise SystemExit(f"inventory schema not found: {SCHEMA_REL} in {REPO}")
#: Every edition, oldest first (the schema's `editions.of`); `HELD` are the years of those with a catalog and a store, and
#: `NEWEST` is the newest of them, whose rows carry the `editions` band.
EDITIONS: tuple[Edition, ...] = editions_of(_RAW_SCHEMA)
HELD: tuple[int, ...] = tuple(e.year for e in EDITIONS if e.held)
NEWEST: Edition = held_edition(EDITIONS, HELD[-1])


def edition(year: int) -> Edition:
    """The held edition `year` of the working tree's schema."""
    return held_edition(EDITIONS, year)


#: The keys every store file carries besides its adjudicated fields: its rule, and the text it was decided against.
STORE_KEYS: tuple[str, ...] = tuple(_RAW_SCHEMA["store"]["keys"])
#: The newest held edition's adjudicated fields: the ones its store file holds and a verdict record may set (each
#: edition's are `Edition.adjudicated`). Everything else on a view's row is the catalog's or computed, and is not the
#: reviewer's to write (DESIGN-spec-conformance-review.md section 4).
#: ⚙ `derivation` is the §1.1 alternative to `test-ref` (owner decision) — see
#: `Derivation` below.
ADJUDICATED = NEWEST.adjudicated

#: The adjudicated fields that are SETS OF WITNESSES rather than one statement. A verdict record
#: MERGES into these — the union of what the row carried and what the record names — because a witness is
#: evidence about the rule, and a batch that re-types three of five witnesses has not refuted the other two.
#: A witness leaves a row only by an explicit, reasoned RETIREMENT, which is written into the row's `notes` as
#: `RETIRED_WITNESS_MARK <ref>` so the loss is visible to `audit_witness_loss.py --check` long after the batch
#: file that asked for it is gone. Every other adjudicated field is a single statement (`STATEMENT_FIELDS`).
#:
#: ⚖ ONE ASYMMETRY, MEASURED FROM THE INVENTORY'S OWN HISTORY: a RE-ADJUDICATION (the record changes the row's
#: verdict) RE-SITES `code-location` instead of merging it. A PARTIAL or NOT-IMPLEMENTED row's code-location names
#: where the DEFECT is; the CONFORMS record that closes it names where the rule is now IMPLEMENTED, and a union
#: would present the defect site as implementation evidence. 1,052 of the 1,224 still-resolving code-locations the
#: history walk found removed were exactly that shape. A `test-ref` is never re-sited: a test that exists and
#: exercises the rule is an observation of it whatever the verdict says (`CODE_LOCATION_RESITES_ON_READJUDICATION`).
WITNESS_FIELDS = ("code-location", "test-ref")
#: The adjudicated fields that say what a row's rule OBLIGES (the schema's `row-fields`): neither a witness
#: nor a statement, since a record that names only these keeps the row's verdict, notes and witnesses.
ROW_FIELDS: tuple[str, ...] = tuple(k for k in _RAW_SCHEMA.get("row-fields", {}) if not k.startswith("$"))
#: The key of an edition set written as "that edition and every later one" (`{from: 85}`, DESIGN-conformance-suite.md section 3.1).
EDITION_FROM = "from"
#: The row field that records the clause number a rule has at an older edition where it differs from the row's own (kb/Work PB4683).
CLAUSE_AT = "clause-at"
#: The adjudicated fields that are ONE STATEMENT each (verdict, derivation, editions, notes): a record that names one
#: restates it, a record that does not leaves it as the row has it, and none may go from saying
#: something to saying nothing (`statement_losses`).
STATEMENT_FIELDS = tuple(f for f in ADJUDICATED if f not in WITNESS_FIELDS and f not in ROW_FIELDS)
CODE_LOCATION_RESITES_ON_READJUDICATION = True
#: The mark `record_verdicts.merged` appends to a row's `notes` for each retired witness. It is DATA, the schema's
#: `notes.retired-witness-mark`, because the C# battery gate reads the same spelling: the gate must
#: tell a row's PROSE from the history the writer appended after it, and two spellings of the mark would be two
#: definitions of where the one ends and the other begins.
RETIRED_WITNESS_MARK: str = _RAW_SCHEMA["notes"]["retired-witness-mark"]
_RETIRED_RE = re.compile(re.escape(RETIRED_WITNESS_MARK) + r"\s*(\S+)")


def retired_witnesses(notes: str) -> set[str]:
    """The witnesses a row's `notes` records as deliberately RETIRED — see `WITNESS_FIELDS`."""
    return {m.rstrip(".,;)") for m in _RETIRED_RE.findall(notes or "")}


def prose_of(notes: str) -> str:
    """A row's `notes` without the retired-witness marks the writer appended: its PROSE.

    The writer only ever APPENDS a mark (`record_verdicts.merged`), so the prose is everything before the first
    one. A retired symbol is allowed to be gone from the tree and is named in its mark for exactly that reason;
    the prose is the part a reader takes for the present state of the code.
    """
    notes = notes or ""
    at = notes.find(RETIRED_WITNESS_MARK)
    return (notes if at < 0 else notes[:at]).rstrip()


def symbol_of(ref: str) -> str | None:
    """The identifier a code-location witness names, or None for a bare path. In a C# file a dotted symbol is a
    qualified name (the gate requires the member declared in that type, `SymbolResolves`) and the identifier is its LAST segment:
    `FileRegistry.cs#ReadLockGovern` gives `ReadLockGovern`, `Foo.cs#Type.Member` gives `Member`. In any other
    file the fragment is a literal anchor and stays whole (`docs/CONFORMANCE.md#DOC-A.1-19`)."""
    path, _, fragment = ref.partition("#")
    if not fragment:
        return None
    if not path.endswith(".cs"):
        return fragment
    return next((seg for seg in reversed(fragment.split(".")) if seg), None)


def retired_symbols_left_in_prose(after_notes: str, retired: Iterable[str], live_locations: Iterable[str]) -> list[str]:
    """The retired witnesses whose symbol the row's PROSE still names after a write, a symbol the row does not cite.

    ⛔ THE SHAPE OF, decided from the record and the row alone (no tree): a landing renamed
    `ReadLockGovern`, retired its witness and APPENDED a dated erratum, and the prose above the erratum kept
    describing the method in the present tense, so five rows contradicted themselves for six weeks. Prose is the
    PRESENT state of the code; history belongs in the retirement's reason, which the writer files behind the
    retired-witness mark. So once a symbol is retired, the prose (the notes before the first mark) may not name it.
    A symbol the row still cites (`live_locations`: it MOVED to another file, so the prose stays true) is exempt, and
    so is a witness with no `#Symbol`. Rewriting the prose in some other way does not excuse it: the erratum that
    sat beside the stale sentence is exactly the shape this refuses.
    """
    prose = prose_of(after_notes)
    still_cited = {s for loc in live_locations if (s := symbol_of(loc))}
    return [ref for ref in sorted(retired)
            if (sym := symbol_of(ref)) and sym not in still_cited
            and re.search(rf"(?<![A-Za-z0-9_]){re.escape(sym)}(?![A-Za-z0-9_])", prose)]


def dropped_sites_named_in_prose(before_locations: Iterable[str], after_locations: Iterable[str], after_notes: str,
                                 retired: Iterable[str]) -> list[str]:
    """The code-locations a write DROPS (not retired by name) whose symbol the row's PROSE still names.

    ⛔ THE SHAPE OF a re-adjudication that flips a row to CONFORMS re-sites its code-location to the one
    method it added (`resites`), so the sites that implement the rest of the rule leave the field while the notes still
    say "OdoResolve asks DependingAttributeFault" and the next reader is sent to a method the row does not cite. The
    sibling of `retired_symbols_left_in_prose`, which asks the same of a RETIREMENT: here the site left by the re-site, not
    by a named retirement. The prose is the present state of the code, so a site it names stays in the field, as the union
    of the old sites and the new (or the prose stops naming it). A site whose symbol another cited location still names
    (it MOVED), a bare path, and a retired witness are exempt.
    """
    kept = list(after_locations)
    still_cited = {s for loc in kept if (s := symbol_of(loc))}
    gone = set(retired)
    prose = prose_of(after_notes)
    return [ref for ref in dict.fromkeys(before_locations)
            if ref not in kept and ref not in gone and (sym := symbol_of(ref)) and sym not in still_cited
            and re.search(rf"(?<![A-Za-z0-9_]){re.escape(sym)}(?![A-Za-z0-9_])", prose)]


def resites(field: str, before_verdict: str, after_verdict: str) -> bool:
    """Does a write REPLACE this witness field rather than merge it? Only a re-adjudication's code-location."""
    return (CODE_LOCATION_RESITES_ON_READJUDICATION and field == "code-location"
            and bool(before_verdict) and before_verdict != after_verdict)


class WitnessLoss(NamedTuple):
    """One witness present on a row BEFORE a write and absent AFTER it."""
    rule_id: str
    field: str
    ref: str
    retired: bool   # the AFTER row's notes record it as a deliberate retirement
    resited: bool   # a re-adjudication's code-location, which the write rule REPLACES (see `resites`)
    respelled: bool = False   # the SAME test file under its new name, which the AFTER row cites (`witness_losses`)
    #: the row's text moved under its record (a split carved part of it, rule_moves) and the record was withdrawn, so
    #: the row is open for re-adjudication: its witnesses were evidence for text it does not have
    withdrawn: bool = False

    @property
    def excused(self) -> bool:
        return self.retired or self.resited or self.respelled or self.withdrawn


def witness_shape_error(field: str, ref: str, schema: "Schema") -> str | None:
    """Why one witness reference is malformed under the schema's SHAPE rules, or None — asked by the writer
    (`record_verdicts.validate`) of every reference a record names, and by the history replay
    (`audit_witness_loss.owed_back`) of every reference it would owe back, so a witness removed BECAUSE it broke a
    shape rule (a bare `docs/CONFORMANCE.md`, the `#7` that PB-era batches carried) is never restored."""
    if field == "code-location":
        if not schema.code_location_re.match(ref):
            return f"code-location '{ref}' is not '<repo-relative-path>[#Symbol]'"
        # ⛔ A LISTED FILE'S FRAGMENT IS AN ANCHOR OR IT IS A FAILURE — and a BARE citation of one is the
        # weakest form of the same defect, resolving on File.Exists alone. Five live rows carried
        # `docs/CONFORMANCE.md#7`, which the battery gate's word search satisfies against the digit 7  (citation-audit: example)
        # anywhere in a 790-line document, and three more cited the bare path.
        file, _, fragment = ref.partition("#")
        if (rx := schema.anchored_files.get(file)) is not None and not rx.match(fragment):
            return (f"code-location '{ref}' — '{file}' is an anchored file, so its fragment must match "
                    f"{rx.pattern} ({'no fragment at all' if not fragment else f'got {fragment!r}'})")
        return None
    scheme = ref.split(":", 1)[0]
    if scheme not in schema.test_ref_forms:
        return f"test-ref '{ref}' — unknown form '{scheme}', expected one of {sorted(schema.test_ref_forms)}"
    if ":" not in ref or not ref.split(":", 1)[1].strip():
        return f"test-ref '{ref}' has an empty body after '{scheme}:'"
    # An xUnit form ('test-dir') names ONE test method: its body is <Class>.<Method>, the shape the battery gate's
    # resolver splits at the last dot (SpecTraceabilityInventoryDriftTests.UnresolvedTestRefs). A bare class is
    # malformed, not merely unresolved, so it is refused at record time: GR-14.9.40.4-17 carried
    # `unit:SortUseTerminationTests` through three batches and was caught only by CI's Linux unit leg.
    body = ref.split(":", 1)[1].strip()
    dot = body.rfind(".")
    if "test-dir" in schema.test_ref_forms[scheme] and (dot <= 0 or dot == len(body) - 1):
        return f"test-ref '{ref}' — expected {scheme}:<Class>.<Method>"
    return None


def relocated(location: str, moved: Mapping[str, str]) -> str | None:
    """A code-location `path[#member]` spelled at the path git records `path` as RENAMED to (`moved`: old repository path
    -> new one), its member kept; None when its file did not move."""
    path, hash_, member = location.partition("#")
    new = moved.get(path)
    return f"{new}{hash_}{member}" if new else None


def respelled_ref(ref: str, respelled: Mapping[str, str]) -> str | None:
    """`ref` as a move re-spelled it: its own entry in `respelled`, or, for an xUnit test, its class's
    (`<form>:<Class>.`, `Schema.class_ref_for_path`) with the method kept; None when no move re-spelled it."""
    if ref in respelled:
        return respelled[ref]
    head, dot, method = ref.rpartition(".")
    now = respelled.get(head + dot) if dot else None
    return now + method if now else None


def witness_losses(before: dict[str, Any], after: dict[str, Any], schema: "Schema",
                   respelled: Mapping[str, str] | None = None,
                   moved: Mapping[str, str] | None = None) -> list[WitnessLoss]:
    """Every witness `before` carried that `after` does not — THE one definition of a narrowing.

    Read by the writer (`record_verdicts.py`, at record time) and by the auditor (`audit_witness_loss.py`, over a
    diff or the whole git history), so the two cannot come to disagree about what counts as losing evidence.

    A witness is the TEST, not its spelling. `respelled` maps a `before` test-ref to the test-ref that names the
    same file after the change moved it (the auditor reads it from git's rename record across the change,
    `audit_witness_loss.respellings`); a lost reference whose new spelling `after` carries is the same witness,
    excused as RE-SPELLED. The conformance suite's move re-spelled 7,920 references at once, and
    a clause pass that moves a test to another clause folder re-spells it again.

    A code-location is the CODE, not its spelling, the same way: `moved` maps every repository path git records as
    RENAMED across the change to its new path, and a lost `path[#member]` whose file moved and that `after` cites at
    the new path with the same member (`relocated`) is RE-SPELLED too. The product rename (kb/Work PB3837) moved every
    source file and re-spelled 10,982 code-locations at once. A test-ref re-spelling never excuses a code-location:
    the two maps are separate arguments.
    """
    retired = retired_witnesses(after.get("notes", ""))
    respelled = respelled or {}
    moved = moved or {}
    out: list[WitnessLoss] = []
    for field in WITNESS_FIELDS:
        sep = schema.code_location_sep if field == "code-location" else schema.test_ref_sep
        kept = set(schema.split(after.get(field, "") or "", sep))
        resited = resites(field, before.get("verdict", ""), after.get("verdict", ""))
        out += [WitnessLoss(before.get("rule-id", ""), field, ref, ref in retired, resited,
                            (field == "test-ref" and respelled_ref(ref, respelled) in kept)
                            or (field == "code-location" and relocated(ref, moved) in kept))
                for ref in schema.split(before.get(field, "") or "", sep) if ref not in kept]
    return out


class StatementLoss(NamedTuple):
    """One statement field a row carried non-empty BEFORE a write and carries empty AFTER it."""
    rule_id: str
    field: str
    chars: int   # the length of the statement that went (the prose, for `notes`)


def statement_text(row: dict[str, Any], field: str) -> str:
    """What a row SAYS in a statement field: the PROSE of `notes` (`prose_of`: the retired-witness marks the writer
    appended are history, not the statement), the value of every other one."""
    value = row.get(field, "") or ""
    return (prose_of(value) if field == "notes" else value).strip()


def statement_losses(before: dict[str, Any], after: dict[str, Any], schema: "Schema",
                     chain_closed: bool | None = None) -> list[StatementLoss]:
    """Every statement field `before` said something in that `after` says nothing in — THE one definition of an
    erased statement, the sibling of `witness_losses`.

    ⛔ WHY THE PROSE IS WATCHED LIKE EVIDENCE. A row's `notes` is the only record of WHY its verdict stands (the
    spec derivation, the `cite.py --check` that validated it, the goldens): it is the instrument `witness_losses`
    cannot see. Until a record that restated a verdict without `notes` wrote the absent field as empty, and
    four landings erased 25 rows' prose with every gate green and the retirement marks still in the row.
    Read by the writer (`record_verdicts.validate`, at record time) and by the auditor (`audit_witness_loss.py`,
    over a diff or the history), so the two cannot come to disagree about it.

    ONE EXCUSE, `derivation`, and only when the row cannot stand on it (`Schema.derivation_superseded`): it
    is the §1.1 alternative to a spec-derived `test-ref` (kb/Work PB386), so it leaves a row when such a test arrives, and
    it MUST leave one whose verdict stops resolving (`Derivation.refusals` codes `has-spec-derived-test` and
    `verdict-does-not-resolve`). Without the second, a rule closed on a derivation and then found defective could
    not be re-adjudicated at all (the derivation is refused when kept, this rule refused when dropped). Nothing
    else is excused: a statement that changed is not a loss, one that went blank is.

    A CHAINED (KEPT) ROW'S DERIVATION goes by the same rule (kb/Work PB5822): it holds no verdict of its own, so the
    verdict it is judged under is its chain's, and the caller that holds the next edition's rows passes `chain_closed`
    (`lineage.chain_of`; None for every other row). Without it the row's empty verdict would excuse every loss.

    A ROW THAT BECOMES CHAINED gives its verdict to its chain: an own verdict recorded while the rule had
    no candidate pair (`own-verdict-from-pointer`) must be emptied when a KEPT record carries it into its pair, because a
    chained row holds none of `next.verdict_fields` (`lineage.next_errors`). So a verdict field going empty is no loss
    when `after` is chained (`chain_closed` is not None): the statement moved to the chain's newest rule; the row's
    `notes` must still say why (it is not excused).
    """
    out: list[StatementLoss] = []
    # A row field is no statement: its cited words go empty exactly when a decision turns to `no`
    # (the schema's `present-when`), which `Schema.row_field_errors` checks instead.
    for field in STATEMENT_FIELDS:
        if not (was := statement_text(before, field)) or statement_text(after, field):
            continue
        if field == schema.derivation_field and schema.derivation_superseded(after, chain_closed):
            continue
        if chain_closed is not None and field in schema.next.verdict_fields:
            continue
        out.append(StatementLoss(before.get("rule-id", ""), field, len(was)))
    return out

#: A parenthesised or semicolon-introduced clause citation inside a rule's own text — the form Annex A.1 uses to
#: point an implementor-defined documentation obligation at the clause that creates it:
#: "(13.18.40, PICTURE clause, General rule 15; 13.18.60, USAGE clause, General rule 3)".
XREF_CITATION = re.compile(r"[(;]\s*(\d+(?:\.\d+)*)\s*,")

#: ⛔ THE TRANSCRIPTION SPELLS A COBOL OPERAND NAME'S HYPHEN TWO WAYS AND A PREDICATE CANNOT SEE THE DIFFERENCE.
#: 29 catalog rules carry U+2011 NON-BREAKING HYPHEN where every other rule carries ASCII '-': SR-13.18.14.3-12
#: reads "Identifier‑1 shall be described in the file, working‑storage, …". A selector arm written
#: `\bidentifier-1\b` — the obvious spelling, and the one four of these six selectors need — silently matches
#: NOTHING there, and a selector that silently under-selects is the failure mode feedback_measure_the_selectors_-
#: complement names: the drift test stays green and the rows stay unstamped. Folding it HERE, in the one place
#: both engines read the text through, is the fix that makes the next selector immune; putting the alternation in
#: each pattern instead would be the same rule written down N times, which is what CLAUDE.md rule 5 forbids.
#: Only the two unambiguous HYPHEN code points are folded — U+2013 EN DASH is left alone, because the standard
#: uses it both as the MINUS-sign glyph and as a clause-range separator ("13.16–13.18").
HYPHENS = {0x2010: "-", 0x2011: "-"}

#: ⛔ A NOTE IS NOT PART OF THE RULE, SO A PREDICATE NEVER SEES ONE. The standard's Introduction states it in its
#: verbal-forms paragraph (unnumbered, so `cite.py` cannot address it — `--find` reports no numbered clause):
#: "Information marked as 'NOTE' is intended to assist the understanding or use of the document." A NOTE creates
#: no requirement, so it can neither SELECT a rule into a determination nor EXCLUDE one from it. The catalog
#: keeps the NOTE inside the rule's text, so a selector that reads the text would take it: §2023:11.9.5.2
#: GR2 — "If the STANDARD-BINARY phrase is specified, the techniques used … shall be as described for
#: standard-binary arithmetic" — sat outside `standard-binary-only` because its NOTE 1 encourages implementors to
#: support STANDARD-DECIMAL, and that informative sentence tripped the mixed-rule exclusion (kb/Work PB1517).
#: MEASURED when the cut landed: across every selector and all 233 catalog rules that carry a NOTE, cutting the
#: text at the first NOTE changed exactly that one row. The cut runs to the END of the text because the catalog
#: joins a rule's paragraphs with spaces and a NOTE is printed after the requirement it annotates.
NOTE_MARK = re.compile(r"\bNOTE(?:\s+\d+)?\s+(?=[A-Z(])")


def section_matches(prefix: str, section: str) -> bool:
    """Does `section` fall under `prefix`, COMPONENT-WISE?

    ⛔ THIS IS THE ONE RULE THAT MUST NOT BE A RAW `startswith`, AND IT IS WHY THIS FUNCTION EXISTS AT ALL.
    A clause number is a dotted PATH, not a string: §2023:13.18.30 is not inside §2023:13.18.3, and §2023:13.18.40 (PICTURE) is
    not inside §2023:13.18.4 (BACKGROUND-COLOR). A raw prefix test says otherwise. Measured on the A.4.2 screen
    selector, whose clause arm names §2023:13.18.3, §2023:13.18.4, §2023:13.18.6, §2023:13.18.7 and §2023:13.18.9 among others: the raw
    test selects 538 rules where the component-wise test selects 149 — 389 extra, 33 of them already adjudicated
    (32 CONFORMS, 1 DOCUMENTED-NON-SUPPORT), i.e. a silent flip of thirty-two verified rows to non-support.

    Trailing dots in the DATA are accepted and ignored: "13.18.3" and "13.18.3." mean the same path here, so the
    defensive spelling a previous author reached for cannot become load-bearing again.
    """
    p = [c for c in prefix.strip().strip(".").split(".") if c]
    s = [c for c in section.strip().strip(".").split(".") if c]
    return len(p) <= len(s) and s[: len(p)] == p


class Refusal(NamedTuple):
    """One reason a claimed derivation does not stand — a STABLE CODE plus the sentence a reviewer reads.

    The code exists so the cross-language parity fixture can compare what the two engines refused, not merely
    THAT they refused: two evaluators that reject one row for two different reasons look identical under a
    boolean, and that is precisely the shape disagreement hid behind.
    """

    code: str
    message: str


class DerivationRow(NamedTuple):
    """One data row of the docs/CONFORMANCE.md §8 derivation register, by cell."""

    key: str        #: the derivation anchor fragment — `DRV-<rule-id>`
    arm: str        #: which of the three §1.1 grounds this determination stands on
    names: str      #: the arm's OBJECT — `A.2 item <n>` / the closed set / the indistinguishable rule-id
    argument: str   #: the derivation itself, written for a reader
    signature: str  #: the signature, one of the keys of `derivation.signatures` in the schema (`<signer>: <date>`)
    refuter: str    #: the refuter record file an argued arm signed by a refuter-bound signer names; '—' or '' for none


def plain(cell: str) -> str:
    """A determination cell with its leading markdown emphasis removed.

    A determination is written for a HUMAN first — `**Not provided.** Each usage holds …` — so a predicate that
    reads the cell must not be reading the bold markers. Stripping them in the one place both engines call is
    what stops the next author's `*Not provided.*` from silently un-selecting a row.
    """
    return cell.lstrip("*_ \t")


class DerivedSelector:
    """One `derived-verdicts` entry — a verdict that follows MECHANICALLY from one owner determination.

    ⛔ THE PREDICATE IS DATA AND BOTH ENGINES READ IT. This class and
    `tests/WiseOwl.Cobol.Tests.RepoDrift/DerivedVerdictDriftTests.Select` are the two evaluators; neither carries a copy of
    a selector. The schema's own $comment says the same, and it holds only while a Python
    consumer of `derived-verdicts` exists: with one reader the predicate would not need to be data, so the "two readers" that
    justify writing it as data are what keep it so.

    THE SHAPE IS `arms`, and the arms are a DISJUNCTION of CONJUNCTIONS. Within an arm every field that is
    present must hold; a rule is selected when ANY arm holds and NO global `excludes-patterns` entry matches its
    text. Four modules need four different scoping mechanisms and the flat
    requires-sections/requires-pattern pair could express only two of them:
      · `sections`       the rule's OWN clause (§2023:8.8.1.4 is titled for the declined mode — PB198's lesson)
      · `pattern`        the rule's TEXT
      · `sections` + `pattern` together — an AND-gate. `file-name-1` is STATEMENT-LOCAL: in §2023:13.4.5.4 it is the
        file description entry's own subject, so A.4.13's text arm ungated selects 176 rules instead of 12. The
        same gate is what reaches a rule scoped by OPERAND NAME — §2023:12.3.7.3's data-name-1/-2 are the CURSOR and
        CRT STATUS operands and nothing else, and neither a clause arm nor a bare text arm can see them.
      · `xref-sections`  a clause citation inside the rule's text — how an Annex A.1 documentation obligation
        names the clause that creates it. Derived from the clause numbers, so adding a module clause extends the
        A.1 arm for free instead of silently not extending it.
      · `excludes-pattern` a TEXT exclusion scoped to ONE arm — the per-arm twin of the entry-level
        `excludes-patterns`, which drop a rule whatever arm took it. It exists because A.4.10's item-1 arm must
        not stamp the SUPPORTED item 2 (`interface-name`, kb/Work PB285) while its item-3 arm must reach
        GR-9.3.6-L4.2, whose exact-match criteria name "an interface-name" (kb/Work R43 / PB1519): one exclusion
        was right for one arm and wrong for the other, and a global list cannot say that. Negative, so it is not
        in POSITIVE.
      · `kinds` / `excludes-kinds` the rule's KIND, per arm. A general-format diagram (kind FMT) is evidence
        about a CLAUSE, never about one of its formats, so the TEXT axis must not select one: without this,
        FMT-14.9.1.2 and FMT-14.9.11.2 — the ACCEPT and DISPLAY formats, both PARTIAL, both carrying the
        compiler's most-used statement — flip to non-support because their optional format names screen-name-1.
        The CLAUSE axis still takes FMT-13.17.2, whose every format IS screen.
      · `requirement`   the A.1 REQUIREMENT CLASS the standard states for a DOC rule in its own text ("This item
        is optional." / "This item is required." / "conditionally required"), carried on the catalog row by
        `extract_rule_catalog.py`: 164 required · 30 optional · 27 conditionally required · 1 unclassified. It is
        the axis kb/Work PB280 Q1 turns on, and it exists because the licence for that determination is A.1's
        own preamble, which is written PER CLASS.
      · `determination-prefix`  what docs/CONFORMANCE.md §7 SAYS about this element — the register row keyed by
        the rule's own id (which is exactly the anchor `kinds.DOC.anchor-template` computes), matched on its
        leading words with markdown emphasis stripped. ⛔ This is the first arm field that reads an artifact
        outside the catalog, and that is the point: a determination is the DOC row's implementation, so a
        selector about determinations has nowhere else to look. An item with NO §7 row is not selected — nothing
        has been determined about it yet, and a MISSING determination is not a NEGATIVE one
        (`feedback_verdict_evidence_invariant`).
      · `lead-in`       the sentence that INTRODUCES the printed list a rule is an item of — how the standard
        scopes a list's items when the items themselves carry no vocabulary. §2023:9.3.6's exact-match criteria
        (GR-9.3.6-L4.1 … L4.3) say only "the same class and category", "the same … PICTURE … clauses"; what makes
        them exact-match criteria is the sentence ending GR-9.3.6-L3.7, "the following criteria are considered an
        exact match:". A list's lead-in is the catalog rule immediately BEFORE its first item (the catalog keeps
        the standard's order, and a list is its `kind`-`section`-`sublist` triple), so a nested list that
        interrupts an outer one does not change the outer list's lead-in. A plain rule (sublist 1) has none.
      · `formats`       the FORMAT NUMBERS of the band a rule is printed under (the catalog's `band-formats`) — the standard's THIRD way of scoping a rule, beside its clause and its words. ACCEPT
        format 3 and DISPLAY format 2 are the screen formats, VALUE format 5 and PRESENT WHEN format 2 the
        validation ones, and the rules under them often say nothing that names the module ('General rule 18
        applies.'). SOLELY: a rule is selected only when every format its band names is one the arm names, since a
        rule under 'FORMATS 1 AND 2' also holds for format 1. The numbers are the CLAUSE's own, so an arm that
        names `formats` without `sections` is refused. Operand names stay a separate mechanism (§2023:14.9.1.3 prints no
        band at all): neither subsumes the other.

    ⛔ EVERY TEXT AXIS READS THE NORMATIVE TEXT — the rule with its NOTEs cut off (`NOTE_MARK`). See there.
    """

    #: The arm fields that NARROW the catalog. An arm carrying none of them selects all 4,311 rules.
    POSITIVE = ("sections", "pattern", "xref-sections", "kinds", "requirement", "determination-prefix", "lead-in",
                "formats")

    def __init__(self, name: str, raw: dict[str, Any], register: Callable[[], Mapping[str, str]]) -> None:
        self.name = name
        self._raw = raw
        self.verdict: str = raw["verdict"]
        self.decision: str = raw.get("decision", "")
        self.excludes = [re.compile(p, re.IGNORECASE) for p in raw.get("excludes-patterns", [])]
        #: The §7 register this selector reads for its `determination-prefix` arms, as `{row key -> the determination's
        #: lead}` (`Schema.register_leads`: the registers' extract, never the Markdown). Injectable so a self-test
        #: drives the predicate against a FABRICATED register instead of the live one — the two new axes cannot
        #: be falsified against today's document, where all four "optional + Not provided" cells agree.
        self._register = register
        self.arms: list[dict[str, Any]] = []
        for i, arm in enumerate(raw["arms"]):
            keys = {k for k in arm if not k.startswith("$")}
            if not keys & set(self.POSITIVE):
                # An arm with only NEGATIVE fields selects the whole catalog. Refusing it here is cheap; the
                # alternative is a 4,311-row batch that validates perfectly and is entirely wrong.
                raise SystemExit(f"derived-verdicts.{name} arm[{i}]: no positive field — it would select every rule")
            if "formats" in arm and not arm.get("sections"):
                # A format number is the CLAUSE's own ("FORMAT 2" of PRESENT WHEN is not ACCEPT's), so an arm that
                # names formats without the clause that numbers them would select the same-numbered band of every
                # multi-format clause in the standard.
                raise SystemExit(f"derived-verdicts.{name} arm[{i}]: `formats` without `sections` — format numbers "
                                 "belong to a clause")
            self.arms.append({
                "sections": list(arm.get("sections", [])),
                "formats": set(arm.get("formats", [])),
                "xref-sections": list(arm.get("xref-sections", [])),
                "pattern": re.compile(arm["pattern"], re.IGNORECASE) if "pattern" in arm else None,
                "kinds": set(arm.get("kinds", [])),
                "excludes-kinds": set(arm.get("excludes-kinds", [])),
                "requirement": set(arm.get("requirement", [])),
                "determination-prefix": [p.casefold() for p in arm.get("determination-prefix", [])],
                "lead-in": re.compile(arm["lead-in"], re.IGNORECASE) if "lead-in" in arm else None,
                "excludes-pattern": (re.compile(arm["excludes-pattern"], re.IGNORECASE)
                                     if "excludes-pattern" in arm else None),
            })

    @property
    def register(self) -> Mapping[str, str]:
        return self._register()

    @staticmethod
    def text_of(rule: dict[str, Any]) -> str:
        """The rule text a predicate is matched against — hyphen-normalised (HYPHENS) and NOTE-free (NOTE_MARK)."""
        text = rule.get("text", "").translate(HYPHENS)
        note = NOTE_MARK.search(text)
        return text[: note.start()] if note else text

    @classmethod
    def lead_ins(cls, rules: list[dict[str, Any]]) -> dict[str, str]:
        """`{rule-id -> the normative text of the sentence introducing the list the rule is an item of}`.

        A list is its `kind`-`section`-`sublist` triple and its lead-in is the rule immediately before its FIRST
        item, so an inner list that interrupts an outer one leaves the outer list's lead-in alone. A plain rule
        (sublist 1) is an item of no list and gets ''. See the class docstring's `lead-in` entry.
        """
        out: dict[str, str] = {}
        first: dict[tuple[str, str, int], str] = {}
        previous = ""
        for r in rules:
            sub = int(r.get("sublist", 1) or 1)
            if sub > 1:
                key = (r.get("kind", ""), r.get("section", ""), sub)
                out[r["id"]] = first.setdefault(key, previous)
            else:
                out[r["id"]] = ""
            previous = cls.text_of(r)
        return out

    def _arm_selects(self, arm: dict[str, Any], rule: dict[str, Any], lead_in: str = "") -> bool:
        kind = rule.get("kind", "")
        if arm["kinds"] and kind not in arm["kinds"]:
            return False
        if kind in arm["excludes-kinds"]:
            return False
        if arm["requirement"] and rule.get("requirement", "") not in arm["requirement"]:
            return False
        if arm["determination-prefix"]:
            said = plain(self.register.get(rule.get("id", ""), "")).casefold()
            # An item with no §7 row yields '', which starts with no prefix — so an undetermined element is
            # never selected, whatever its requirement class.
            if not said or not any(said.startswith(p) for p in arm["determination-prefix"]):
                return False
        if arm["sections"] and not any(section_matches(p, rule.get("section", "")) for p in arm["sections"]):
            return False
        if arm["formats"]:
            # SOLELY: a rule printed under "FORMATS 1 AND 2" also holds for format 1, which a selector naming only
            # format 2 must not take. A rule under no format band names no format and is never selected.
            printed = set(rule.get("band-formats", []))
            if not printed or not printed <= arm["formats"]:
                return False
        text = self.text_of(rule)
        if arm["xref-sections"]:
            cited = XREF_CITATION.findall(text)
            if not any(section_matches(p, c) for p in arm["xref-sections"] for c in cited):
                return False
        if arm["pattern"] is not None and not arm["pattern"].search(text):
            return False
        if arm["excludes-pattern"] is not None and arm["excludes-pattern"].search(text):
            return False
        if arm["lead-in"] is not None and not (lead_in and arm["lead-in"].search(lead_in)):
            return False
        return True

    def select(self, rules: list[dict[str, Any]]) -> list[str]:
        lead = self.lead_ins(rules) if any(a["lead-in"] is not None for a in self.arms) else {}
        out = []
        for r in rules:
            if any(x.search(self.text_of(r)) for x in self.excludes):
                continue
            if any(self._arm_selects(a, r, lead.get(r["id"], "")) for a in self.arms):
                out.append(r["id"])
        return out


class Derivation:
    """`derivation` in the schema — §1.1's signed ALTERNATIVE to a spec-derived test.

    ⛔ THE OWNER OPENED THIS DOOR AND SET ITS BOUNDS; the class is those bounds,
    encoded. A rule that carries NO OBSERVABLE OBLIGATION cannot meet `DESIGN-spec-conformance-review.md` §1(c) —
    not because nobody has written the golden but because any golden would pin an IMPLEMENTATION CHOICE as though
    it were the standard's answer, which is precisely what `test-ref.spec-derived` exists to prevent. Such a row
    may instead close on a DETERMINATION recorded in `docs/CONFORMANCE.md` §8, keyed by the row's own rule-id,
    naming one of the schema's arms and signed by a dated decision (`signatures`, each `<signer>: <date>`).

    ⚙ EVERY EDITION'S ROWS. A row of any held edition is checked against ITS OWN edition's catalog
    (`Schema.catalog` keys each rule-id to the one held catalog that carries it). The `undefined-in-rule` arm is the
    1985 edition's mechanical arm, as that standard has no Annex A.2: the rule's own text declares the result undefined.
    A signer whose `refuter` is set (the deciding session, kb/Work PB5373) signs an ARGUED arm only beside an UPHELD
    `cobol-refuter` record of the row (`refuter_outcome`), which keeps the independent read the owner's signature gave.
    A CHAINED (KEPT) row of an older edition takes one too (kb/Work PB5822): it stands in for that row's own-edition
    witness and nothing else, its chain must still be closed (refusal 2's reading for it), and a derivation on the rule
    it carries into never closes it (`lineage.derivation_refusals`).

    ⛔ CHECKABLE, NOT A FREE-TEXT ESCAPE HATCH — the note's own second consequence, and the reason this is a
    predicate rather than a convention. The `undefined-A.2` arm is MECHANICAL: Annex A.2 is the standard's own
    list of what it declares undefined, each item ends in the standard's own citation of the rule it is about,
    and `scripts/spec/extract_annex_a2.py` resolves those citations into rule-ids. The other two arms are
    reviewed ARGUMENTS: their shape is checked here (the closed set must be STATED; the indistinguishable rule
    must EXIST and not be this row), and the owner's signature is the record that the argument was read.

    ⚖ IT REPLACES §1(c) AND NOTHING ELSE. `Schema.state_for` charges a kind's anchor and observability costs
    BEFORE it consults a derivation, so kb/Work PB280 Q2 — "no" for a DOC row with nothing in the compiler to
    observe — is untouched by this and cannot be routed around by it.
    """

    def __init__(self, raw: dict[str, Any], register: dict[str, DerivationRow] | None = None,
                 undefined: dict[int, set[str]] | None = None, tree: Tree = WORKING_TREE) -> None:
        self._raw = raw
        #: The tree the register and the A.2 list are read from (a commit's view reads the commit's, branch.
        self.tree = tree
        self.field: str = raw["field"]
        self.anchor_template: str = raw["anchor-template"]
        self.heading: str = raw["register-heading"]
        self.header_cell: str = raw.get("register-header-cell", "Rule")
        #: Who may sign (`signers`): each signer's `refuter` and `decision-note` obligations (kb/Work PB5373). A schema without
        #: `signers` has none, and every signature it lists is the owner's, which needs no refuter.
        self.signers: dict[str, dict[str, Any]] = {k: v for k, v in raw.get("signers", {}).items() if not k.startswith("$")}
        #: Every signature given — one dated decision each (`<signer>: <date>`), mapped to where it is recorded.
        self.signatures: dict[str, str] = {k: v for k, v in raw["signatures"].items() if not k.startswith("$")}
        self.undefined_list: str = raw["undefined-list"]
        self.arms: dict[str, dict[str, Any]] = {
            name: {"names": re.compile(arm["names-pattern"]), "check": arm["check"], "argued": arm.get("argued")}
            for name, arm in raw["arms"].items() if not name.startswith("$")
        }
        #: Injectable so a self-test drives the predicate against a FABRICATED register, a fabricated A.2 list and
        #: fabricated refuter records — the arms cannot be falsified against today's document, where every row is correct.
        self._register = register
        self._undefined = undefined
        self._refuters: dict[str, dict[str, str] | None] = {}

    @staticmethod
    def signer_of(signature: str) -> str:
        """The signer of a signature key `<signer>: <date>` (the text before the first colon)."""
        return signature.partition(":")[0].strip()

    def refuter_outcome(self, path: str, rule_id: str) -> str | None:
        """The `outcome` the refuter record file `path` (repository-relative JSON lines) records for `rule_id`, or None
        when the tree has no such file or the file holds no record of the rule. Read once per file."""
        if path not in self._refuters:
            text = self.tree.text(path)
            self._refuters[path] = None if text is None else {
                rec["rule-id"]: rec.get("outcome", "") for rec in map(json.loads, filter(str.strip, text.splitlines()))
                if isinstance(rec, dict) and "rule-id" in rec}
        records = self._refuters[path]
        return None if records is None else records.get(rule_id)

    def signature_findings(self) -> list[str]:
        """What is wrong with the `signatures` map itself: a key whose signer `signers` does not name, or a key of a
        `decision-note` signer whose value does not open `kb/Work <id>` naming an existing `kind: decision` note. Read by
        `audit_derivations.py --check` (a gate audit, in every lane), never by the state rule: a note is a document."""
        out = []
        for key, value in self.signatures.items():
            signer = self.signers.get(self.signer_of(key))
            if signer is None:
                out.append(f"signature '{key}': signer '{self.signer_of(key)}' is not one of {sorted(self.signers)}")
                continue
            if not signer.get("decision-note"):
                continue
            m = re.match(r"kb/Work (PB[0-9]+|R[0-9]+)\b", value)
            note = None if m is None else self.tree.text(f"kb/Work/{m.group(1)}.md")
            if note is None:
                out.append(f"signature '{key}': its value must open 'kb/Work <id>' naming a note that exists, not {value!r}")
            elif not re.search(r"(?m)^kind:\s*decision\s*$", note.partition("\n---")[0]):
                out.append(f"signature '{key}': kb/Work {m.group(1)} is not a `kind: decision` note")
        return out

    def anchor_for(self, row: dict[str, Any]) -> str:
        """The derivation anchor this row would carry — COMPUTED from its own rule-id, never chosen."""
        return self.anchor_template.replace("{rule-id}", row.get("rule-id", ""))

    def key_for(self, row: dict[str, Any]) -> str:
        """The §8 register key for this row — the anchor's fragment, so the two cannot disagree."""
        return self.anchor_for(row).partition("#")[2]

    @property
    def register(self) -> dict[str, DerivationRow]:
        """The §8 register as this tree's extract has it (`REGISTER_EXTRACT_REL`): key, arm, names and signature; the
        argument is prose, not data, and is not in it."""
        if self._register is None:
            self._register = {d["key"]: DerivationRow(d["key"], d["arm"], d["names"], "", d["signature"],
                                                         d.get("refuter", ""))
                              for d in register_extract(self.tree)["derivations"]}
        return self._register

    @property
    def undefined(self) -> dict[int, set[str]]:
        """`{A.2 item -> the rule-ids it covers}` — read ONCE, from the generated artifact.

        ⛔ NOT a parse of `specs/ISO_COBOL_2023.md` here. `EveryRuleState_AgreesWithThePythonView` recomputes the state
        of all 4,311 rows on every build, so a per-row spec read would put 1.3 MB of I/O on that path; and the
        C# twin would need a second markdown parser, which is the duplication this module exists to prevent.
        `extract_annex_a2.py --check` is what keeps the artifact equal to the standard.
        """
        if self._undefined is None:
            doc = self.tree.json(self.undefined_list)
            if doc is None:
                raise SystemExit(f"{self.undefined_list} not found in {self.tree.rev or self.tree.root} — "
                                 "run: python scripts/spec/extract_annex_a2.py")
            self._undefined = {it["item"]: set(it["rule-ids"]) for it in doc["items"]}
        return self._undefined

    def refusals(self, row: dict[str, Any], schema: "Schema", chain_closed: bool | None = None) -> list[Refusal]:
        """Why this row's derivation does NOT stand — empty when it does.

        `chain_closed` is the verdict the row is judged under (`Schema.judged_verdict_resolves`): None for a row that
        holds a verdict of its own; for a chained (KEPT) row of an older edition, whether its chain is closed, which the
        caller computes from the next held edition's rows (`lineage.derivation_refusals`, the one asker that has them,
        kb/Work PB5822). Every other refusal reads the row's own fields and its OWN edition's catalog unchanged: a
        derivation on the rule a row carries into is never this row's.

        ⛔ ONE PREDICATE, TWO CALLERS, and deliberately so: `record_verdicts.validate` prints these reasons at
        record time and `state_for` merely asks whether the list is empty. Writing the bounds twice is how a
        writer and a gate come to disagree about one rule — which is the whole content of the one-rule requirement.

        ⚙ EVERY REFUSAL CARRIES A STABLE CODE, and the code is what the cross-language parity fixture compares.
        Two engines cannot be held to the same PROSE, and asserting only "some refusal happened" would let the
        two sides refuse a row for different reasons and still look identical — which is exactly the shape
 disagreement hid behind (both engines derived GAP, for different reasons, for months).
        """
        claimed = (row.get(self.field) or "").strip()
        if not claimed:
            return []                      # no derivation claimed — nothing to refuse
        out: list[Refusal] = []
        anchor = self.anchor_for(row)
        if claimed != anchor:
            out.append(Refusal("not-computed-anchor",
                               f"derivation '{claimed}' is not the anchor computed from this row's rule-id "
                               f"('{anchor}') — it is derived, never chosen"))
        # ⛔ REFUSAL 1 — the row demonstrably HAS an observable obligation. A derivation asserts that no
        # spec-derived test can exist; a spec-derived test on the same row refutes that outright.
        if schema.has_spec_derived_test(row):
            out.append(Refusal("has-spec-derived-test",
                               "this row already carries a SPEC-DERIVED test-ref, so it has an observable "
                               "obligation and may not close on a derivation (design doc §1.1 refusal 1)"))
        # ⛔ REFUSAL 2 — a derivation explains why no test can exist, never why a non-resolving verdict is fine. A chained
        # row's verdict is its chain's, so for it the refusal reads "its chain is not closed" (kb/Work PB5822).
        if not schema.judged_verdict_resolves(row, chain_closed):
            out.append(Refusal("verdict-does-not-resolve",
                               f"verdict '{row.get('verdict') or ''}' does not resolve — a derivation stands in "
                               "for the covering test, not for the verdict" if chain_closed is None else
                               "its chain is not closed (a rule it carries into is not OK at the next held edition "
                               "with a band that names this edition) — a derivation stands in for the row's own "
                               "witness, not for its chain's verdict"))
        # ⛔ REFUSAL 3 — a kind that owes a register determination must have STATED it first. A DOC row asks the
        # implementor to state a choice, and "nothing to observe" about an unstated choice is unfalsifiable
        # (kb/Work PB280 Q2); DOC-A.1-19 is admitted precisely because §7 states its determination.
        if schema.anchor_for(row) is not None and (row.get("rule-id") or "") not in schema.register_items():
            out.append(Refusal("determination-not-stated",
                               f"kind {row.get('kind')} owes a determination in docs/CONFORMANCE.md and none is "
                               f"filed for {row.get('rule-id')} — nothing yet for a derivation to be about"))
        entry = self.register.get(self.key_for(row))
        if entry is None:
            out.append(Refusal("no-register-row",
                               f"docs/CONFORMANCE.md {self.heading.strip('# ')} carries no row keyed "
                               f"'{self.key_for(row)}'"))
            return out
        signed = entry.signature in self.signatures
        if not signed:
            out.append(Refusal("bad-signature",
                               f"determination '{entry.key}' is signed '{entry.signature}', not one of "
                               f"{sorted(self.signatures)} — the signature records which dated decision read it"))
        arm = self.arms.get(entry.arm)
        if arm is None:
            out.append(Refusal("unknown-arm",
                               f"determination '{entry.key}' names arm '{entry.arm}', not one of "
                               f"{sorted(self.arms)}"))
            return out
        # ⛔ REFUSAL 8 — an ARGUED arm signed by a signer that is not its own reader (kb/Work PB5373) stands only on an
        # UPHELD refutation: the refuter tried to write the witness the derivation says cannot exist, and failed.
        signer = self.signers.get(self.signer_of(entry.signature), {})
        if signed and signer.get("refuter") and arm["argued"] is not False:
            path = entry.refuter.strip()
            outcome = None if path in NO_REFUTER else self.refuter_outcome(path, row.get("rule-id", ""))
            if outcome is None:
                out.append(Refusal("no-refuter-record",
                                   f"determination '{entry.key}' argues arm {entry.arm} under '{entry.signature}', whose "
                                   f"signer needs a refuter record, and its Refuted cell {entry.refuter!r} names no "
                                   f"record of {row.get('rule-id')}"))
            elif outcome != "UPHELD":
                out.append(Refusal("refuter-not-upheld",
                                   f"determination '{entry.key}': the refuter record of {row.get('rule-id')} in "
                                   f"{path} reads {outcome!r}, not UPHELD — an overturned derivation becomes a test"))
        m = arm["names"].match(entry.names)
        if m is None:
            out.append(Refusal("names-shape",
                               f"determination '{entry.key}' arm {entry.arm}: 'Names' cell {entry.names!r} does "
                               f"not match {arm['names'].pattern}"))
            return out
        out += self._arm_refusals(arm["check"], m, entry, row, schema)
        return out

    def _arm_refusals(self, check: str, m: re.Match[str], entry: DerivationRow,
                      row: dict[str, Any], schema: "Schema") -> list[Refusal]:
        rid = row.get("rule-id", "")
        if check == "a2-item":
            item = int(m.group(1))
            covered = self.undefined.get(item)
            if covered is None:
                return [Refusal("a2-no-such-item",
                                f"determination '{entry.key}': Annex A.2 has no item {item}")]
            if rid not in covered:
                return [Refusal("a2-does-not-cover",
                                f"determination '{entry.key}': Annex A.2 item {item} does not cover {rid} — it "
                                f"resolves to {sorted(covered) or 'no rule at all'} (design doc §1.1 refusal 4)")]
            return []
        if check == "stated":
            return []           # the names-pattern IS the shape check for a reviewed argument
        if check == "rule-exists":
            named = m.group(1)
            if named == rid:
                return [Refusal("self-indistinguishable",
                                f"determination '{entry.key}': a rule cannot be indistinguishable from itself")]
            own, other = schema.catalog_entry(rid), schema.catalog_entry(named)
            if other is None or own is None or other[0] != own[0]:
                return [Refusal("unknown-rule",
                                f"determination '{entry.key}': names '{named}', not a rule of the catalog of "
                                f"{rid}'s own edition")]
            return []
        if check == "quoted-in-rule":
            if any(rid in covered for covered in self.undefined.values()):
                return [Refusal("a2-lists-rule",
                                f"determination '{entry.key}': Annex A.2 lists {rid}, so the row keeps the "
                                f"undefined-A.2 arm (one fact, one arm)")]
            own = schema.catalog_entry(rid)
            if own is None:
                return [Refusal("unknown-rule",
                                f"determination '{entry.key}': {rid} is not a rule of any held catalog")]
            if spaced(m.group(1)) not in spaced(own[1]):
                return [Refusal("quote-not-in-rule",
                                f"determination '{entry.key}': the quotation {m.group(1)!r} is not in the text of "
                                f"{rid} in its edition's catalog")]
            return []
        if check == "register-key":
            # kb/Work PB5831: the determination the argument rests on must be a row of the conformance register, read
            # through the extract the DOC anchors read (`register_items`, `determination_keys`); the argument is the
            # refuter's to attack (an argued arm).
            key = m.group(1)
            if key not in schema.register_items() and key not in schema.determination_keys():
                return [Refusal("determination-not-in-register",
                                f"determination '{entry.key}': names '{key}', which is no row of the conformance "
                                "register (a section 7 item or a section 3 determination)")]
            return []
        if check == "informs":
            # kb/Work PB6012: the row only INFORMS the reader of the standard. The Names cell is `describes the
            # standard's <what>: "<quotation>"` (groups 1, 2) or `explains <rule-id>: "<quotation>"` (groups 3, 4); the
            # quotation lies inside the row's own catalog text, and an explained rule is another rule of the row's own
            # edition. The argument that every sentence informs is the refuter's to attack (an argued arm).
            named, quote = m.group(3), m.group(2) if m.group(2) is not None else m.group(4)
            own = schema.catalog_entry(rid)
            if named is not None:
                if named == rid:
                    return [Refusal("explains-itself",
                                    f"determination '{entry.key}': a rule cannot explain itself — `explains` names the "
                                    "requirement another rule states")]
                other = schema.catalog_entry(named)
                if other is None or own is None or other[0] != own[0]:
                    return [Refusal("unknown-rule",
                                    f"determination '{entry.key}': explains '{named}', not a rule of the catalog of "
                                    f"{rid}'s own edition")]
            if own is None:
                return [Refusal("unknown-rule",
                                f"determination '{entry.key}': {rid} is not a rule of any held catalog")]
            if spaced(quote) not in spaced(own[1]):
                return [Refusal("quote-not-in-rule",
                                f"determination '{entry.key}': the quotation {quote!r} is not in the text of {rid} in "
                                "its edition's catalog")]
            return []
        return [Refusal("unknown-check",
                        f"determination '{entry.key}': arm {entry.arm} declares check '{check}', which this "
                        "evaluator does not implement — the schema and the writer disagree")]


def spaced(text: str) -> str:
    """`text` with each whitespace run as one space, the form an `undefined-in-rule` quotation is compared in."""
    return " ".join(text.split())


class Schema:
    """`tests/version-matrix/inventory-schema.json` as `tree` has it, parsed. Everything the state rule reads besides the
    row (the catalog's rule ids, docs/CONFORMANCE.md's registers, the Annex A.2 list) is read from that same tree."""

    def __init__(self, raw: dict[str, Any], tree: Tree = WORKING_TREE) -> None:
        self._raw = raw
        self.tree = tree
        self.verdicts: dict[str, dict[str, Any]] = raw["verdicts"]
        #: Every edition this schema names, oldest first (`editions.of`, the one home of the editions).
        self.all_editions: tuple[Edition, ...] = editions_of(raw)
        #: The editions' band spellings, ascending — the order IS the spelling's order (`spell_editions`).
        self.editions: list[str] = [e.spelling for e in self.all_editions]
        self.editions_sep: str = raw["editions"]["separator"]
        #: A row must name its band (kb/Work PB3173, S0b). The band is a RUN of `editions` from a start to an end with no
        #: gap (`editions.run`); its end is the newest HELD edition or later, except for a rule-id qualified by an
        #: edition (`editions.qualifier`), whose band ends at that edition (kb/Work PB4683, S5; `editions_error`).
        self.editions_required: bool = raw["editions"]["required"]
        #: A history reader (WITNESS LOSS, CODE READ LANDING) loads the schema of an EARLIER commit, which has neither key: it
        #: never validates a band, so it reads them as absent there. The working tree's schema has both.
        self.editions_run: bool = raw["editions"].get("run", False)
        self.id_qualifier: str = raw["editions"].get("qualifier", "@")
        #: The spelling of the newest edition the inventory HOLDS: every unqualified rule exists at it.
        self.newest_held_spelling: str = [e for e in self.all_editions if e.held][-1].spelling
        self.code_location_re = re.compile(raw["code-location"]["pattern"])
        self.code_location_sep: str = raw["code-location"]["separator"]
        self.test_ref_sep: str = raw["test-ref"]["separator"]
        self.test_ref_forms: dict[str, dict[str, Any]] = raw["test-ref"]["forms"]
        self.spec_derived_required: bool = raw["test-ref"]["spec-derived-required"]
        self.disqualifying_methods = [re.compile(p) for p in raw["test-ref"]["disqualifying-method-patterns"]]
        #: Per-KIND evidence rules (`kinds` in the schema) — the `$comment` key is documentation, never a kind.
        self.kinds: dict[str, dict[str, Any]] = {
            k: v for k, v in raw.get("kinds", {}).items() if not k.startswith("$")}
        #: The row fields (`row-fields`): each field's rule, the `$comment` key documentation only.
        self.row_fields: dict[str, dict[str, Any]] = {
            k: v for k, v in raw.get("row-fields", {}).items() if not k.startswith("$")}
        self._impl: dict[str, re.Pattern[str]] = {
            k: re.compile(v["implementation-pattern"]) for k, v in self.kinds.items()
            if v.get("implementation-pattern")}
        #: Files whose '#fragment' is a NAMED ANCHOR SPACE, mapped to the pattern every fragment must match.
        self.anchored_files: dict[str, re.Pattern[str]] = {
            f: re.compile(p) for f, p in raw["code-location"].get("anchored-files", {}).items()}
        #: The DERIVED-VERDICT selectors (`derived-verdicts` in the schema) — the `$comment` key is documentation.
        self.derived: dict[str, DerivedSelector] = {
            name: DerivedSelector(name, entry, self.register_leads)
            for name, entry in raw.get("derived-verdicts", {}).items()
            if not name.startswith("$")
        }
        #: §1.1's signed alternative to a spec-derived test (kb/Work PB386). `None` when the schema
        #: declares none — the door is DATA, so removing the object closes it everywhere at once.
        self.derivation: Derivation | None = (Derivation(raw["derivation"], tree=tree) if "derivation" in raw
                                              else None)
        #: Every held edition's catalog, for the arms that read one (`catalog`). Lazy, because only those arms need it
        #: and every other consumer of this class would otherwise pay a parse of every catalog it never reads.
        self._catalog: dict[str, tuple[int, str]] | None = None
        #: Each held edition's catalog as `catalog_entry` has parsed it, by year.
        self._catalogs: dict[int, dict[str, str]] = {}
        #: The §7 register, injectable — see `register_items`.
        self._register_items: set[str] | None = None
        self._determination_keys: set[str] | None = None
        self._register_leads: dict[str, str] | None = None

    @functools.cached_property
    def next(self) -> ChangeRecord:
        """An older edition's change record (`next`): its keys, its verdict fields and its kinds. Read when
        first asked, as only the lineage asks: a history reader's view of the newest edition at a commit whose schema
        predates the change record never asks, and one that does is refused by name."""
        if "next" not in self._raw:
            raise SystemExit(f"inventory schema at {self.tree.rev or self.tree.root} has no `next`, the change record this "
                             f"reader needs (kb/Work PB4993)")
        return change_record_of(self._raw)

    def edition(self, year: int) -> Edition:
        """The held edition `year` of this schema."""
        return held_edition(self.all_editions, year)

    @property
    def newest(self) -> Edition:
        """The newest held edition of this schema: the one whose rows carry the `editions` band."""
        return [e for e in self.all_editions if e.held][-1]

    @property
    def catalog(self) -> dict[str, tuple[int, str]]:
        """`{rule-id -> (its edition's year, its text)}` over EVERY held edition's catalog: a derivation is
        checked against its own edition's rules, and a rule-id names one edition (the ids are unique across catalogs;
        a repeated one is a SystemExit, as it would make a row's edition ambiguous)."""
        if self._catalog is None:
            catalog: dict[str, tuple[int, str]] = {}
            for ed in self.all_editions:
                if not ed.held:
                    continue
                for rid, text in self._catalog_of(ed).items():
                    if rid in catalog:
                        raise SystemExit(f"rule-id {rid} is in the {catalog[rid][0]} and the {ed.year} catalogs: "
                                         "a rule-id names one edition")
                    catalog[rid] = (ed.year, text)
            self._catalog = catalog
        return self._catalog

    def view_files(self) -> list[str]:
        """Every file the view of this schema's tree reads besides its store that the SCHEMA names: itself, the registers'
        extract, every held edition's catalog (a derivation reads its rule's own edition, `catalog_entry`) and the Annex
        A.2 list. The refuter record files are the rest, named by the register (`refuter_files`, `read_view_ahead`)."""
        return [SCHEMA_REL, REGISTER_EXTRACT_REL, *(e.catalog for e in self.all_editions if e.held),
                *((self.derivation.undefined_list,) if self.derivation else ())]

    def catalog_entry(self, rule_id: str) -> tuple[int, str] | None:
        """`(year, text)` of `rule_id` in the held catalog that carries it, or None: what the derivation arms ask. It opens
        the held catalogs NEWEST FIRST and stops at the one that has the id, so a 2023 row and the 2023 rule it names cost
        the one catalog the newest view already reads (a history reader measures the newest view), and
        an older edition's catalog is parsed only for a row of that edition."""
        if self._catalog is not None:
            return self._catalog.get(rule_id)
        for ed in reversed(self.all_editions):
            if ed.held and (text := self._catalog_of(ed).get(rule_id)) is not None:
                return ed.year, text
        return None

    def _catalog_of(self, ed: Edition) -> dict[str, str]:
        """`ed`'s catalog as `{rule-id -> text}`, parsed once."""
        if ed.year not in self._catalogs:
            self._catalogs[ed.year] = {r["id"]: r["text"] for r in ed.rules(self.tree)}
        return self._catalogs[ed.year]

    def locations(self, row: dict[str, Any]) -> list[str]:
        """The row's `code-location` list, split on the schema's own separator."""
        return self.split(row.get("code-location", "") or "", self.code_location_sep)

    def anchor_for(self, row: dict[str, Any]) -> str | None:
        """The register anchor this row's KIND obliges, COMPUTED from the row's own rule-id — or None.

        ⛔ Written ONCE per language and read by everything that needs it (`state_for` here,
        `record_verdicts.validate`, and `AnchorFor` on the C# side). The anchor is a function of the row, so a
        determination cannot be filed under the wrong item the way kb/Work A11 recorded: the §2023:15.3.3.2
        fractional-seconds determination sat under item 87, whose obligation is FORMATTED-CURRENT-DATE's
        accuracy, because the number was inherited and never re-derived.
        """
        kind = self.kinds.get(row.get("kind") or "")
        if not kind or not kind.get("anchor-template"):
            return None
        return kind["anchor-template"].replace("{rule-id}", row.get("rule-id", ""))

    def anchor_obliged(self, row: dict[str, Any], register: set[str] | None = None) -> bool:
        """Must this row CARRY the anchor `anchor_for` computes — i.e. is there a determination to point at?

        ⛔ `anchor_for` says what the anchor IS (a function of the row); this says whether the row owes it.
        CONFORMS, PARTIAL and DIVERGES each assert something about what the register says, so each owes its own
        §7 row unconditionally.

        ⛔ THE EXEMPTION IS KEYED ON "HAS A §7 ROW", NOT ON THE VERDICT, AND THAT IS A CORRECTION (PB280 Q1).
        DOCUMENTED-NON-SUPPORT has TWO grounds on a DOC row and they differ exactly here:
          · the item is WITHDRAWN — the conditioning facility is not implemented, so A.1's preamble makes the
            item "not required if the optional or processor-dependent feature is not implemented" and §7 must
            carry NO row (items 84, 85, 173, 86). Nothing to anchor.
          · the element is OPTIONAL AND NOT PROVIDED — §7 DOES carry the row, because the non-provision IS the
            determination and A.1's preamble conditions the documentation duty on provision ("Documentation
            required: If the element is provided by the implementor …"). The row is the evidence, so the anchor
            is owed exactly as for CONFORMS (items 127, 206).
        Keying on the verdict alone answers both cases the same and gets the second one wrong: the row would be
        excused its own determination, and `check_pins` would stop holding its witness in agreement with §7's
        `Pinned by` — silently, at the moment the witness lands. So `anchor-exempt-verdicts` now names the
        verdicts that MAY be exempt and THE REGISTER DECIDES, which is a fact neither the row nor the schema
        carries and which cannot therefore be got wrong by an editor.
        """
        if self.anchor_for(row) is None:
            return False
        kind = self.kinds.get(row.get("kind") or "", {})
        if (row.get("verdict") or "") not in set(kind.get("anchor-exempt-verdicts", [])):
            return True
        reg = self.register_items() if register is None else register
        return (row.get("rule-id") or "") in reg

    def register_leads(self) -> dict[str, str]:
        """`{§7 row key -> the lead of its determination}` as this tree's extract has them (`REGISTER_EXTRACT_REL`): the
        determination's first `LEAD_LENGTH` characters, emphasis stripped, which is every character a schema
        `determination-prefix` reads (the DOC AUDITS audit holds each prefix within it). Read once, from this schema's tree."""
        if self._register_leads is None:
            self._register_leads = {r["key"]: r["lead"] for r in register_extract(self.tree)["annexA1"]}
        return self._register_leads

    def register_items(self) -> set[str]:
        """The rule-ids docs/CONFORMANCE.md §7 carries a determination for, as this tree's extract has them
        (`REGISTER_EXTRACT_REL`).

        Injectable through `_register_items` for the same reason the C# side makes it a Schema FIELD: a
        hermetic case has to be able to drive both arms of `anchor_obliged` against a fabricated register. Read
        once, from this schema's tree.
        """
        if self._register_items is None:
            self._register_items = {r["key"] for r in register_extract(self.tree)["annexA1"]}
        return self._register_items

    def determination_keys(self) -> set[str]:
        """The keys of docs/CONFORMANCE.md's section 3 and 3.1 determinations (`D-<NAME>`), as this tree's extract has
        them (`REGISTER_EXTRACT_REL`), read through the same extract as `register_items`: the keys an
        `unfalsifiable-under-determination` derivation may name besides a section 7 item (kb/Work PB5831). Injectable
        through `_determination_keys` for a hermetic case; read once, from this schema's tree. An extract without
        the key has none."""
        if self._determination_keys is None:
            self._determination_keys = set(register_extract(self.tree).get("determinations", []))
        return self._determination_keys

    def is_observable(self, row: dict[str, Any]) -> bool:
        """Does this row name a site in the compiler a program could observe the determination through?

        The predicate is the row's OWN `code-location` list read through its kind's `implementation-pattern` —
        the greenfield `src/WiseOwl.Cobol.*` predicate `audit_annex_a1.py`'s source sweep already applies. A path is
        falsifiable by an independent reader; an opinion is not. A row of a kind that declares no
        implementation-pattern is vacuously observable, so adding a kind never tightens an existing one.
        """
        rx = self._impl.get(row.get("kind") or "")
        if rx is None:
            return True
        anchor = self.anchor_for(row)
        return any(rx.search(loc) for loc in self.locations(row) if loc != anchor)

    @property
    def resolving(self) -> set[str]:
        """The verdicts that can close a GAP — everything else leaves the row open by construction."""
        return {v for v, d in self.verdicts.items() if d["resolves"]}

    @property
    def defective(self) -> set[str]:
        """The verdicts that leave a rule outstanding (`resolves` false) — DERIVED from the flag, never listed, so a
        verdict added to the schema extends `work_inventory.py`'s coverage check with no edit there. An EMPTY verdict
        is in neither set: a row nobody adjudicated is not settled, and not a known defect either."""
        return {v for v, d in self.verdicts.items() if not d["resolves"]}

    def requires(self, verdict: str) -> list[str]:
        return list(self.verdicts[verdict]["requires"])

    def is_spec_derived(self, reference: str) -> bool:
        """Can this ONE test-ref be the basis for closing a row?

        Two ways to fail. The FORM can be inherently differential — a NIST CCVS golden, a characterization
        snapshot — which CLAUDE.md rule 1 makes a regression net rather than authority. Or the form can be
        spec-derived-capable while the specific test is not: an xUnit test named `*_MatchesLegacy` says in its own
        name that its expected value came from the legacy engine.
        """
        scheme, _, body = reference.partition(":")
        form = self.test_ref_forms.get(scheme)
        if form is None or not form.get("spec-derived"):
            return False
        method = body.rsplit(".", 1)[-1].strip()
        return not any(rx.search(method) for rx in self.disqualifying_methods)

    def state_for(self, row: dict[str, Any]) -> str:
        """A row is OK only when its verdict resolves, its required evidence is present, AND a SPEC-DERIVED test
        covers it — or, for a rule with no observable obligation, a signed DERIVATION (owner or deciding session, kb/Work PB5373) stands in its place
        (§1.1; see `derivation_stands` for why it is consulted LAST).

        This is the definition of DONE from `DESIGN-spec-conformance-review.md` §1, evaluated rather than
        asserted: (a) a located implementation or a recorded non-support decision, (b) a spec-verified verdict,
        (c) a covering spec-derived test. A row that merely says CONFORMS with nothing behind it stays a GAP —
        the point being that the GAP count is the v1.0 completion metric and must never be cheaper to move than
        the work it stands for.

        ⛔ The spec-derived clause is separate from `requires` ON PURPOSE, and it is the whole reason
        CONFORMS-but-untested is expressible: the rule can be verified against the code (a real, recordable
        finding) while no test yet pins it (so the row is not done). Folding the test into `requires` would force
        every such row to be misrecorded as PARTIAL or, worse, closed on whatever test happened to touch the
        function — which on the first Phase-B batch would have closed seven rows on NIST goldens and a
        `*_MatchesLegacy` differential.

        ⛔ A ROW OF A KIND THAT DECLARES EVIDENCE RULES PAYS THOSE TOO, and both are extra COSTS rather than an
        escape: its computed register anchor must be among its locations (a determination filed under the wrong
        item is not evidence for this row), and it must name an implementing site — a DOC row with nothing in the
        compiler to observe stays a GAP, because closing it would widen §1(a)'s definition of DONE and that is
        the owner's to widen (kb/Work PB280 Q2). The spec-derived test clause below then applies unchanged.

        ⚠ Both costs are charged only to a row with a determination to point at — the `anchor_obliged`
        predicate, not `anchor_for`. A DOC row an A.4 module WITHDRAWS (A.1's preamble: the item is not required
        if the optional or processor-dependent feature is not implemented) has no §7 row to anchor and nothing
        implemented to observe; it still owes its WITNESS test, which is the clause that keeps it open. A DOC row
        that is DOCUMENTED-NON-SUPPORT because the OPTIONAL element is not provided (PB280 Q1) is the opposite
        case — §7 states the non-provision, so the row pays both costs like any other, and stays a GAP until a
        witness proves the documented posture is what actually happens. ⛔ Reading `anchor_for` here instead was a real
        defect: the C# twin `DerivedState` had ALWAYS asked `AnchorObliged` and said in its own
        comment that "this side and the Python writer read ONE rule" — they did not, and the disagreement was
        unobservable until a declined DOC row first earned a witness test, at which point three rows could never
        close and `EveryRuleState_AgreesWithThePythonView` went red on a correct batch.
        """
        verdict = row.get("verdict") or ""
        if verdict not in self.resolving:
            return "GAP"
        if not all(row.get(f) for f in self.requires(verdict)):
            return "GAP"
        if self.anchor_obliged(row):
            if self.anchor_for(row) not in self.locations(row):
                return "GAP"
            if not self.is_observable(row):
                return "GAP"
        if not self.spec_derived_required:
            return "OK" if row.get("test-ref") else "GAP"
        if self.has_spec_derived_test(row):
            return "OK"
        return "OK" if self.derivation_stands(row) else "GAP"

    def has_spec_derived_test(self, row: dict[str, Any]) -> bool:
        """Does the row carry a test-ref that can be the basis for closing it (`is_spec_derived`)?"""
        return any(self.is_spec_derived(r) for r in self.split(row.get("test-ref", "") or "", self.test_ref_sep))

    @property
    def derivation_field(self) -> str | None:
        """The row field a §1.1 derivation is written in, or None when the schema defines none."""
        return self.derivation.field if self.derivation is not None else None

    def judged_verdict_resolves(self, row: dict[str, Any], chain_closed: bool | None = None) -> bool:
        """Does the verdict `row` is judged under resolve? Its own verdict's, when `chain_closed` is None; for a chained
        (KEPT) row of an older edition, which holds no verdict of its own (its verdict is its chain's), `chain_closed`
        itself: whether every rule it carries into is OK at the next held edition with a band that names its edition
        (`lineage.chain_closed`, kb/Work PB5822). The caller that knows the next edition's rows decides which."""
        return (row.get("verdict") or "") in self.resolving if chain_closed is None else chain_closed

    def derivation_superseded(self, row: dict[str, Any], chain_closed: bool | None = None) -> bool:
        """Is `row` one a derivation may not stand on: it carries a spec-derived test (the derivation's premise,
        that none can exist, is refuted) or the verdict it is judged under does not resolve (a derivation stands in
        for the covering test, never for the verdict; for a chained row, `chain_closed` False: its chain is not
        closed, `judged_verdict_resolves`)? These are `Derivation.refusals`' first two refusals; `statement_losses`
        asks it, so the one place that lets a derivation go is the one place that refuses it staying."""
        return self.has_spec_derived_test(row) or not self.judged_verdict_resolves(row, chain_closed)

    def derivation_stands(self, row: dict[str, Any]) -> bool:
        """Does this row carry a signed DERIVATION that stands in place of §1(c)'s test?

        ⛔ IT IS CONSULTED HERE AND ONLY HERE — after the verdict, after `requires`, after a kind's anchor and
        observability costs, and exactly where a spec-derived `test-ref` would have been. That ORDER is the
        encoding of how kb/Work PB386 and PB280 Q2 coexist: a DOC row with nothing in the compiler to observe
        still computes GAP, with a derivation or without one, because it never reaches this line. Moving this
        call earlier would silently reverse an owner decision.
        """
        d = self.derivation
        if d is None or not (row.get(d.field) or "").strip():
            return False
        return not d.refusals(row, self)

    def split(self, value: str, sep: str) -> list[str]:
        return [p for p in (p.strip() for p in value.split(sep.strip())) if p]

    def ref_path(self, ref: str) -> str | None:
        """The repository file a test-ref names, from its form's `path-template`; None for a form that names no
        file (an xUnit method) or an unknown form."""
        scheme, colon, body = ref.partition(":")
        template = self.test_ref_forms.get(scheme, {}).get("path-template")
        return template.format(body.strip()) if colon and body.strip() and template else None

    def ref_for_path(self, path: str) -> str | None:
        """The test-ref that names the repository file `path`, `ref_path`'s inverse; None when no form names it."""
        for scheme, form in self.test_ref_forms.items():
            head, _, tail = (form.get("path-template") or "").partition("{0}")
            if head and path.startswith(head) and path.endswith(tail) and len(path) > len(head) + len(tail):
                return f"{scheme}:{path[len(head):len(path) - len(tail)]}"
        return None

    def class_ref_for_path(self, path: str) -> str | None:
        """For an xUnit form (`test-dir`): the prefix `<form>:<Class>.` every test-ref of the class the C# file `path`
        holds begins with (a ref resolves `<Class>.cs` under the form's directory, so the file's stem is the class);
        None when no xUnit form's directory holds `path`. A test file that moves between two test projects
        (kb/Work PB5230: Unit to RepoDrift) re-spells every ref of its class through this."""
        for scheme, form in self.test_ref_forms.items():
            root = (form.get("test-dir") or "").rstrip("/")
            if root and path.startswith(root + "/") and path.endswith(".cs"):
                return f"{scheme}:{path.rpartition('/')[2][:-3]}."
        return None

    @property
    def test_dirs(self) -> list[str]:
        """The directories the xUnit test-ref forms name (`test-dir`): a git pathspec for their classes' files."""
        return sorted({form["test-dir"] for form in self.test_ref_forms.values() if form.get("test-dir")})

    @property
    def ref_roots(self) -> list[str]:
        """The directories the file-backed test-ref forms name: a git pathspec for their files (`ref_path`)."""
        return sorted({(form.get("path-template") or "").partition("{0}")[0].rpartition("/")[0]
                       for form in self.test_ref_forms.values() if form.get("path-template")} - {""})

    def row_field_errors(self, kind: str, fields: Mapping[str, Any], held: Iterable[str],
                         section: str = "") -> list[str]:
        """What is wrong with the row fields of a `kind` rule, among the `held` adjudicated fields of its edition:
        each field the kind needs is present and legal, each other is absent, and `present-when` holds. An `optional` field
        (`clause-at`) may be absent, and where present is legal against the row's band and its `section` when given."""
        errors: list[str] = []
        held = set(held)
        for name, rule in self.row_fields.items():
            if name not in held:
                continue
            value = fields.get(name) or ""
            if rule.get("optional") and kind in rule["kinds"]:
                if value and "pattern" in rule and not re.fullmatch(rule["pattern"], value):
                    errors.append(f"'{name}' is {value!r}, which is not of the form {rule['pattern']}")
                elif value and name == CLAUSE_AT:
                    errors += [f"'{name}': {why}" for why in
                               self.clause_at_errors(value, fields.get("editions") or "", section)]
                continue
            if kind not in rule["kinds"]:
                if value:
                    errors.append(f"'{name}' is decided on {'/'.join(rule['kinds'])} rules, and this is a {kind}")
                continue
            when = rule.get("present-when")
            if when is not None:
                (key, want), = when.items()
                needed = (fields.get(key) or "") == want
                if needed and not value:
                    errors.append(f"'{name}' is empty and '{key}' is {want!r}: cite the words that make it so")
                elif value and not needed:
                    errors.append(f"'{name}' says {value!r} where '{key}' is not {want!r}")
                continue
            if not value:
                errors.append(f"'{name}' is not decided: every {kind} rule carries it (DESIGN-conformance-suite.md section 6.1)")
            elif "values" in rule and value not in rule["values"]:
                errors.append(f"'{name}' is {value!r}, not one of {rule['values']}")
            elif "pattern" in rule and not re.fullmatch(rule["pattern"], value):
                errors.append(f"'{name}' is {value!r}, which is not of the form {rule['pattern']}")
        return errors

    def spell_editions(self, names: Iterable[str]) -> str:
        """The ONE spelling of an `editions` field that names `names` — THE writer of the spelling.

        The schema's `values` order (ascending), each edition once, joined by its `separator` with no spaces:
        `85,2002,2014,2023`. Every writer that takes
        editions from somewhere else — an agent's batch, a grammar finding, a row carried across a rebuild —
        spells them through here, so no writer has its own idea of the form. ⛔ Raises ValueError on an edition
        the schema does not have or one named twice: those are not spellings to tidy but claims to correct, and a
        writer that dropped them would be deciding a rule's edition band by deletion.
        """
        given = [n.strip() for n in names]
        if unknown := [n for n in given if n not in self.editions]:
            raise ValueError(f"editions {unknown} not in {self.editions}")
        if repeated := [e for e in self.editions if given.count(e) > 1]:
            raise ValueError(f"editions {repeated} named more than once")
        return self.editions_sep.join(e for e in self.editions if e in given)

    def split_qualified(self, rule_id: str) -> tuple[str, str | None]:
        """A rule-id as (its unqualified id, the edition it is qualified by or None): `GR-A.2.5.3-4@2002` is
        (`GR-A.2.5.3-4`, `2002`). The qualifier is the schema's `editions.qualifier`; an id has at most one."""
        base, sep, edition = rule_id.rpartition(self.id_qualifier)
        return (base, edition) if sep else (rule_id, None)

    def qualifier_of(self, rule_id: str) -> str | None:
        """The edition spelling a qualified rule-id names, or None for an unqualified id. Not checked: `editions_error`
        refuses an id qualified by an edition the schema does not have or by the newest held one."""
        return self.split_qualified(rule_id)[1]

    def editions_error(self, value: str, rule_id: str = "") -> str | None:
        """Why `value` is not a legal `editions` field of the rule `rule_id` — or None. THE validator of the field.

        Legal is exactly `spell_editions` of the editions it names, NON-EMPTY when the schema's `required` says so,
        and a RUN (`run`) of the editions with no gap between its start and its end (kb/Work PB4683, S5). The END is the newest HELD edition or later for an unqualified id (every
        rule of the held text exists at it, so a band stopping early is a reading the text does not state) and the
        edition a qualified id names for a qualified one: `GR-A.2.5.3-4@2002` is a rule the newest held text lacks,
        numbered in the latest text that prints it, so its band ends there. An id qualified by the newest held
        edition (ids keep their 2023 numbers) or by one the schema does not have is refused. With no `rule_id` the id
        is taken as unqualified. A space, an out-of-order list, a doubled separator, an unknown or a repeated edition,
        an empty field, and a band that skips an edition are each refused, naming the value to write where one follows
        from the value given. The C# battery gate's `EditionsError` (SpecTraceabilityInventoryDriftTests) evaluates
        the same rule over the whole inventory, from the same schema entry.
        """
        qualifier = self.qualifier_of(rule_id) if rule_id else None
        if qualifier is not None and qualifier not in self.editions:
            return f"{rule_id} is qualified by '{qualifier}', not one of {'/'.join(self.editions)}"
        if qualifier == self.newest_held_spelling:
            return (f"{rule_id} is qualified by {qualifier}, the newest edition the inventory holds: a rule of that text "
                    f"keeps its unqualified id (DESIGN-conformance-suite.md section 3.5)")
        if not value:
            return ("editions is empty — every row names the editions its rule exists at, decided from the "
                    "standard (kb/Work PB3173; DESIGN-conformance-suite.md §6 step 0)"
                    if self.editions_required else None)
        try:
            spelled = self.spell_editions(self.split(value, self.editions_sep))
        except ValueError as e:
            return str(e)
        if value != spelled:
            return (f"editions '{value}' is not the one spelling — write '{spelled}' (ascending, "
                    f"'{self.editions_sep}'-separated, no spaces: DESIGN-conformance-suite.md §6 step 0)")
        if not self.editions_run:
            return None
        named = value.split(self.editions_sep)
        first = self.editions.index(named[0])
        reach = self.editions.index(named[-1])
        run = self.editions_sep.join(self.editions[first:reach + 1])
        if value != run:
            return (f"editions '{value}' is not a run — a rule exists from its introducing edition to its last with no "
                    f"gap: write '{run}' if {named[0]} introduced it and {named[-1]} is its last (kb/Work PB3173, PB4683)")
        if qualifier is not None:
            if named[-1] != qualifier:
                return (f"editions '{value}' ends at {named[-1]}, and {rule_id} is a rule of the {qualifier} text: its band "
                        f"ends at {qualifier} (kb/Work PB4683; DESIGN-conformance-suite.md section 3.5)")
        elif reach < self.editions.index(self.newest_held_spelling):
            return (f"editions '{value}' stops before {self.newest_held_spelling}, the newest edition the inventory holds, "
                    f"and {rule_id or 'the rule'} is unqualified, a rule of that text: it exists there. A rule that text "
                    f"lacks takes a qualified id, `<id>{self.id_qualifier}<last edition>` (kb/Work PB4683)")
        return None

    def resolve_editions(self, value: Any) -> list[str]:
        """The editions a test's `accept`, a flag's `at` or a WiseOwl `refuse-at` / `warn-at` names, in the schema's
        order: a list of editions (`spell_editions` is its one reader), or `{from: <edition>}`, that edition and every
        later one the schema has, so an edition added later is inherited (DESIGN-conformance-suite.md section 3.1,
        kb/Work PB4683). ⛔ Raises ValueError on anything else: an unknown edition, a repeat, a map with another key."""
        if isinstance(value, dict):
            if set(value) != {EDITION_FROM} or not isinstance(value[EDITION_FROM], str):
                raise ValueError(f"an edition map is {{{EDITION_FROM}: <edition>}}, not {value!r}")
            start = value[EDITION_FROM].strip()
            if start not in self.editions:
                raise ValueError(f"{EDITION_FROM}: {start!r} is not one of {'/'.join(self.editions)}")
            return self.editions[self.editions.index(start):]
        if not isinstance(value, list) or not all(isinstance(v, str) for v in value):
            raise ValueError(f"editions are a list or {{{EDITION_FROM}: <edition>}}, not {value!r}")
        return self.split(self.spell_editions(value), self.editions_sep)

    def edition_set_error(self, value: Any) -> str | None:
        """Why `value` is not the one spelling of an edition set, or None: resolvable (`resolve_editions`), a list in the
        schema's ascending order, and `{from: <edition>}` where the list would be a run through the last edition the
        schema has (so there is one spelling of "that edition and every later one": a list of it would stop inheriting
        when an edition is added)."""
        try:
            resolved = self.resolve_editions(value)
        except ValueError as e:
            return str(e)
        if isinstance(value, dict):
            return None
        if value != resolved:
            return f"lists its editions in ascending order: [{', '.join(resolved)}]"
        if resolved and resolved == self.editions[self.editions.index(resolved[0]):]:
            return f"[{', '.join(resolved)}] runs through {self.editions[-1]}: write {{{EDITION_FROM}: {resolved[0]}}}"
        return None

    def spell_edition_set(self, names: Iterable[str]) -> str:
        """The header spelling of the edition set `names` (`edition_set_error`'s one writer): `{from: <edition>}` for a run
        through the last edition the schema has, else the ascending list `[a, b]`. ⛔ Raises ValueError as `spell_editions`."""
        ordered = self.split(self.spell_editions(names), self.editions_sep)
        if ordered and ordered == self.editions[self.editions.index(ordered[0]):]:
            return f"{{{EDITION_FROM}: {ordered[0]}}}"
        return "[" + ", ".join(ordered) + "]"

    def clause_at_errors(self, value: str, band: str, section: str = "") -> list[str]:
        """What is wrong with a row's `clause-at` (kb/Work PB4683, S5): the clause number the rule has at an edition where
        it differs from the row's own (`section`, the newest held text's). The form is `<edition>=<clause>`, entries
        `,`-separated in the schema's edition order, each edition once and in the row's `band`, none the newest held
        edition (the row's own clause is its number there), and no clause the row's own."""
        if not value:
            return []
        errors: list[str] = []
        seen: list[str] = []
        for entry in self.split(value, ","):
            edition, eq, clause = entry.partition("=")
            if not eq or edition not in self.editions:
                errors.append(f"'{entry}' is <edition>=<clause>, the edition one of {'/'.join(self.editions)}")
                continue
            if edition in seen:
                errors.append(f"the edition {edition} twice")
            if edition == self.newest_held_spelling:
                errors.append(f"{edition} is the newest held edition, whose clause is the row's own")
            if edition not in self.split(band, self.editions_sep):
                errors.append(f"the edition {edition} is not in the band '{band}'")
            if section and clause == section:
                errors.append(f"{edition}={clause} is the row's own clause: a locator is written where the number differs")
            seen.append(edition)
        if seen != [e for e in self.editions if e in seen]:
            errors.append(f"editions are listed in the schema's order: {', '.join(e for e in self.editions if e in seen)}")
        return errors

    def clause_at(self, row: Mapping[str, Any], edition: str) -> str:
        """The clause number of the rule `row` at `edition`: its `clause-at` entry for that edition where it has one,
        else the row's own `section`. The one reader of the field."""
        for entry in self.split(row.get("clause-at", "") or "", ","):
            at, _, clause = entry.partition("=")
            if at == edition:
                return clause
        return row["section"]


def register_extract(tree: Tree) -> dict[str, Any]:
    """The registers' extract as `tree` has it (`REGISTER_EXTRACT_REL`); a tree without one is a SystemExit naming it."""
    doc = tree.json(REGISTER_EXTRACT_REL)
    if doc is None:
        raise SystemExit(f"{REGISTER_EXTRACT_REL} not found in {tree.rev or tree.root} — "
                         "run: python scripts/doc_audits.py --write-register")
    return doc


def refuter_files(extract: dict[str, Any] | None) -> list[str]:
    """The refuter record files the registers' extract `extract` names in its §8 rows' `Refuted` cells (none for None):
    inputs of the view that its schema does not name, because the register names them (`Derivation.refuter_outcome`)."""
    return sorted({(d.get("refuter") or "").strip() for d in (extract or {}).get("derivations", [])} - NO_REFUTER)


def read_view_ahead(tree: Tree) -> Tree:
    """`tree` (a commit) with EVERY file its view reads besides the store read ahead, in two batches: the files its schema
    names (`Schema.view_files`), then the refuter record files its register extract names (`refuter_files`). The one
    list of a commit's view inputs, read by `inventory_view.inventory_at`. A file both miss is `NotReadAhead` when the view reads it. A working tree is
    returned as it is."""
    if tree.rev is None:
        return tree
    tree = tree.read_ahead(load_schema(tree).view_files())
    return tree.read_ahead(refuter_files(tree.json(REGISTER_EXTRACT_REL)))


def load_schema(tree: Tree = WORKING_TREE) -> Schema:
    """The schema as `tree` has it (the working tree by default)."""
    raw = raw_schema(tree)
    if raw is None:
        raise SystemExit(f"inventory schema not found: {SCHEMA_REL} in {tree.rev or tree.root}")
    try:
        return Schema(raw, tree)
    except KeyError as e:
        # A tree whose schema predates a key this reader needs (a WIP checkpoint of a merged branch is the one shape known:
        # a branch's checkpoint). History readers walk main's --first-parent line, so meeting one is a defect of
        # the walk or of a landing: refused by name, never read past.
        raise SystemExit(f"inventory schema at {tree.rev or tree.root} lacks the key {e} this reader needs; a history "
                         f"reader asks for landed states only (git log --first-parent main)") from None


def self_test() -> int:
    """The `editions` validator and writer against values built to break them, under the REAL schema entry.

    Discovered by `scripts/self_tests.py` (this file handles `--self-test`), so every gate and CI's `audits` job
    runs it. ⚠ It proves the RULE; holding the whole inventory to it is SpecTraceabilityInventoryDriftTests'
    job (`EveryEditionsField_IsTheOneSpelling`), which runs the same cases against its C# twin.
    """
    s = load_schema()
    rc = 0

    def check(name: str, ok: bool, got: object) -> None:
        nonlocal rc
        print(("  ok: " if ok else "  SELF-TEST FAILED: ") + name + ("" if ok else f" — got {got!r}"))
        rc |= 0 if ok else 1

    print("=== inventory_schema --self-test ===")
    for legal in ("85,2002,2014,2023", "2002,2014,2023", "2014,2023", "2023"):
        check(f"{legal!r} is legal", (got := s.editions_error(legal)) is None, got)
    last, held = s.editions[-1], s.newest_held_spelling
    check("the newest held edition is the last the schema names (the qualified arms below assume it)", last == held, (last, held))
    refused = {
        "an empty field (kb/Work PB3173)": ("", "editions is empty"),
        "a band with a gap": ("85,2023", "write '85,2002,2014,2023'"),
        "a band with an inner gap": ("85,2002,2023", "write '85,2002,2014,2023'"),
        "a band that stops before the newest held edition, on an unqualified id": ("85,2002,2014", "qualified id"),
        "a spaced list": ("85, 2002, 2014, 2023", "write '85,2002,2014,2023'"),
        "an out-of-order list": ("2002,2014,2023,85", "write '85,2002,2014,2023'"),
        "a spaced, out-of-order list": ("2014, 2023, 2002", "write '2002,2014,2023'"),
        "a doubled separator": ("85,,2002", "write '85,2002'"),
        "a leading space": (" 2023", "write '2023'"),
        "an unknown edition": ("85,1974", "['1974'] not in"),
        "a repeated edition": ("2023,2023", "['2023'] named more than once"),
    }
    for name, (value, want) in refused.items():
        got = s.editions_error(value)
        check(f"{name} is refused ({value!r})", got is not None and want in got, got)
    # S5 (kb/Work PB4683): the band is a start and an end; a qualified id ends at its edition.
    for rule_id, value in (("GR-A.2.5.3-4@2002", "85,2002"), ("GR-7.3.12.4-1@2014", "2002,2014"), ("GR-7.3.12.4-1@2002", "2002"),
                           ("GR-1.1.1-1", "2002,2014,2023")):
        check(f"{value!r} is legal for {rule_id}", (got := s.editions_error(value, rule_id)) is None, got)
    for name, rule_id, value, want in (
            ("a qualified id whose band runs past its edition", "GR-A.2.5.3-4@2002", "85,2002,2014", "ends at 2014"),
            ("a qualified id whose band stops before its edition", "GR-7.3.12.4-1@2014", "2002", "ends at 2002"),
            ("an id qualified by the newest held edition", "GR-1.1.1-1@" + held, held, "keeps its unqualified id"),
            ("an id qualified by an edition the schema lacks", "GR-1.1.1-1@1974", "85", "not one of"),
            ("a qualified id's band with a gap", "GR-A.2.5.3-4@2014", "85,2014", "write '85,2002,2014'")):
        got = s.editions_error(value, rule_id)
        check(f"{name} is refused ({rule_id}, {value!r})", got is not None and want in got, got)
    for value, ok in ((["85", "2002"], True), ({"from": "2002"}, True), ({"from": "1974"}, False), ({"from": "85", "x": "y"}, False),
                      (["2002", "85"], True), ("85", False), ([85], False), (["85", "85"], False)):
        try:
            got = s.resolve_editions(value)
            check(f"resolve_editions({value!r}) names {got}", ok, got)
        except ValueError as e:
            check(f"resolve_editions({value!r}) is refused", not ok, e)
    check("{from: 2002} resolves to 2002 and every later edition", s.resolve_editions({"from": "2002"}) == s.editions[s.editions.index("2002"):], None)
    for value, want in (({"from": "85"}, None), (["85", "2002"], None), (["2023"], "write {from: 2023}"),
                        (["2002", "2014", "2023"], "write {from: 2002}"), (["2002", "85"], "ascending order"), ({"from": "1974"}, "not one of")):
        got = s.edition_set_error(value)
        check(f"edition_set_error({value!r}) is {want!r}", (got is None) if want is None else (got is not None and want in got), got)
    for names, want in ((["85", "2002", "2014", "2023"], "{from: 85}"), (["2023"], "{from: 2023}"), (["85", "2002"], "[85, 2002]"),
                        (["2014", "2002"], "[2002, 2014]"), (["2002", "2014", "2023"], "{from: 2002}")):
        check(f"spell_edition_set({names}) is {want}", (got := s.spell_edition_set(names)) == want, got)
    for value, band, section, want in (("2002=14.8.5", "85,2002,2014,2023", "14.7.5", None),
                                       ("85=VI.6.4,2002=14.8.5", "85,2002,2014,2023", "14.7.5", None),
                                       ("2023=14.7.5", "85,2002,2014,2023", "", "newest held edition"),
                                       ("2002=14.8.5", "2014,2023", "", "not in the band"),
                                       ("2002=14.7.5", "2002,2014,2023", "14.7.5", "the row's own clause"),
                                       ("2002=1.1,2002=1.2", "2002,2014,2023", "", "twice"),
                                       ("2002=1.1,85=2.2", "85,2002,2014,2023", "", "schema's order"),
                                       ("1974=1.1", "85,2002,2014,2023", "", "<edition>=<clause>"), ("2002", "2002,2023", "", "<edition>=<clause>")):
        got = s.clause_at_errors(value, band, section)
        check(f"clause-at {value!r} is {want!r}", (not got) if want is None else any(want in g for g in got), got)
    check("clause_at reads its entry and falls back to the row's section", s.clause_at(
        {"section": "14.7.5", "clause-at": "85=VI.6.4,2002=14.8.5"}, "2002") == "14.8.5" and s.clause_at(
        {"section": "14.7.5", "clause-at": "85=VI.6.4"}, "2002") == "14.7.5" and s.clause_at({"section": "14.7.5"}, "85") == "14.7.5", None)
    check("the writer spells an agent's list", (got := s.spell_editions(["2023", " 85", "2014"])) == "85,2014,2023",
          got)
    for name, names in (("an unknown edition", ["85", "1974"]), ("a repeated edition", ["85", "85"])):
        try:
            got = s.spell_editions(names)
            check(f"the writer refuses {name}", False, got)
        except ValueError:
            check(f"the writer refuses {name}", True, None)
    got = witness_shape_error("test-ref", "nist:IF128A", s)
    check("a NIST program is no test-ref form: the crosswalk is the one NIST map", got is not None and "unknown form 'nist'" in got, got)
    print("=== inventory_schema --self-test: " + ("ALL GREEN" if not rc else "FAILED") + " ===")
    return rc


if __name__ == "__main__":
    ensure_utf8()
    if sys.argv[1:] != ["--self-test"]:
        raise SystemExit("usage: python scripts/spec/inventory_schema.py --self-test  (a module, imported by every "
                         "inventory consumer; run directly it only self-tests)")
    sys.exit(self_test())
