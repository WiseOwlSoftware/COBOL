#!/usr/bin/env python3
"""THE RULE LINEAGE: one rule list per COBOL edition, linked by one change record per adjacent pair (kb/Work PB4991).

    python scripts/spec/lineage.py --self-test

The design is DESIGN-spec-conformance-review.md §10.2 (owner). In short:

- Each edition has its own catalog and its own inventory store (`inventory_store.inventory_dir`). The 2023 store is the
  newest held edition's; an OLDER edition's row carries `next`, its one change record against the next HELD edition:
  `{"kind": "KEPT"|"CHANGED"|"REMOVED", "edition": <int>, "to": [<rule ids of that edition>], "bridge": <bool>,
  "reason": "<why>", "source": "<the audit run or adjudication that decided it>"}`, its `reason` omitted when it states
  none (one stored form: an empty reason is refused). Its keys and its kinds are DATA, the
  schema's `next` (`inventory_schema.ChangeRecord`): no code here spells a kind. A rule of the newer
  edition that no older `to` names is NEW: derived, never written. `bridge` is true while an edition between the two is
  not in the lineage (1985 straight to 2023 until 2002 and 2014 are transcribed, and until the 1985 to
  2002 records link the held 2002, kb/Work PB5256: `inventory_schema.Edition.linked`).
- `status` is the rule's standing in its own edition: `normal`, archaic (§2023:4.2.12: still required, discouraged) or
  obsolete (§1985:I.1.5.2.3, §2023:4.2.13: still required, to be deleted at the next revision), a fact of the rule read
  from its text into its catalog (`element_standing.py`), never stored. Deprecation is KEPT into an obsolete rule, then
  REMOVED.
- A row with a verdict of its own is judged on it (`Schema.state_for`), whatever its change record's kind: every edition's
  rules stand on their own text, and the record states only how the next edition continues the rule. A row whose record is
  of the chained kind (KEPT) and that holds no verdict of its own RESTS ON ITS CHAIN (`rests_on_chain`): it carries none
  of the schema's `next.verdict-fields` (`next_errors` refuses a code read with no verdict), and its state is
  its chain's at its own edition (`state_of`): every `to` row is OK, and every `to` row's `editions` band includes the
  older edition; AND it carries own-edition evidence (`own_evidence`): a witness of its own, a conformance-suite
  `test-ref` that runs at its edition (kb/Work PB5675: one rule for every older edition, the LINEAGE READS audit checking
  each such case), or, for a rule no program can witness, a derivation of its own that stands (`derivation_refusals`,
  kb/Work PB5822: checked against its own edition's catalog, never inherited from a `to` rule). A CHANGED or REMOVED
  row, and a row not yet classified, is judged on its own fields by `Schema.state_for`.

Each edition (its catalog, the catalog key that locates a rule, its store and the adjudicated fields the store holds)
is the schema's `editions.of`, read as `inventory_schema.Edition`; this module is the one reader of the change record's
shape (`next_errors`), the one definition of an older row's state (`state_of`) and of the band an older edition's chains
derive for the next edition's rules (`band_drift`: a rule exists at the older edition exactly when a KEPT record carries
into it, and the stored band token leaves the bands once the two agree). The view (`inventory_view.py`) joins
each edition's catalog with its store through it and runs the audit, and `record_verdicts.py --edition` writes through
it; nothing else spells the rules.
"""
from __future__ import annotations

import argparse
import dataclasses
import html
import hashlib
import json
import pathlib
import re
import sys
from typing import Any, Container, Iterable, Mapping, NamedTuple

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
from inventory_schema import Edition, Schema, edition, load_schema  # noqa: E402  (the schema's `editions.of`, `next`)
import inventory_schema  # noqa: E402  (the repository root, for the candidate pairing's file)
sys.path.append(str(pathlib.Path(__file__).resolve().parents[1]))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402


def chained(row: dict[str, Any], schema: Schema) -> bool:
    """Is `row`'s change record of the chained kind (KEPT): the next edition states the same requirement? The RELATION
    alone, which the bands and the gates read; whose verdict judges the row is `rests_on_chain`'s question."""
    return (row.get("next") or {}).get("kind") == schema.next.chained.name


def rests_on_chain(row: dict[str, Any], schema: Schema) -> bool:
    """Is `row` judged by its chain: chained (KEPT), with no verdict of its own? A chained row that holds a verdict was
    adjudicated at its own edition, and that verdict decides it."""
    return chained(row, schema) and not row.get("verdict")


#: The `test-ref` form of a conformance-suite case (`conformance:<key>`): the only witness that runs at an older edition
#: (a unit or C# test runs at no `--std`), so the only form a chained row's own witness takes (kb/Work PB5675).
SUITE_FORM = "conformance"


def own_witness_refs(row: dict[str, Any], schema: Schema) -> list[str]:
    """The test-refs `row` carries of its own, in its order."""
    return schema.split(row.get("test-ref", "") or "", schema.test_ref_sep)


#: An answer to a flag of the lineage screen: the flag's detail as the
#: screen gave it when the decision was read, and why the decision holds. Keyed to the flag's CONTENT, so a later,
#: different question under the same trigger (another pending clause, another behaviour) is unanswered until read.
ANSWER_KEYS = ("flag", "answer")


def answer_shaped(v: Any) -> bool:
    """Is `v` one answer: exactly `flag` and `answer`, each a non-empty string?"""
    return (isinstance(v, dict) and sorted(v) == sorted(ANSWER_KEYS) and
            all(isinstance(v[k], str) and v[k].strip() for k in ANSWER_KEYS))


def next_errors(row: dict[str, Any], ed: Edition, schema: Schema, targets: dict[str, dict[str, Any]]) -> list[str]:
    """Why `row`'s `next` is not a legal change record of edition `ed` (the schema's `next`) — empty when it is, or when
    the row has none yet. `targets` are the next held edition's rows by id."""
    errs: list[str] = []
    nxt = row.get("next")
    if nxt in (None, {}, ""):
        return errs
    if not isinstance(nxt, dict):
        return [f"next is {type(nxt).__name__}, not an object"]
    shape = schema.next
    if unknown := set(nxt) - shape.keys:
        errs.append(f"next carries unknown key(s) {sorted(unknown)}; it may carry {sorted(shape.keys)}")
    kind, to = shape.kinds.get(nxt.get("kind")), nxt.get("to")
    if kind is None:
        errs.append(f"next.kind {nxt.get('kind')!r} is not one of {list(shape.kinds)}")
    want = ed.next_held
    if nxt.get("edition") != want:
        errs.append(f"next.edition must be {want}, the next held edition after {ed.year}")
    bridged = ed.bridged
    if nxt.get("bridge") is not bridged:
        errs.append(f"next.bridge must be {bridged}: an edition between {ed.year} and {want} is "
                    f"{'not ' if bridged else ''}missing")
    if not isinstance(to, list) or not all(isinstance(t, str) for t in to):
        errs.append("next.to must be a list of rule ids")
        to = []
    for t in to:
        if t not in targets:
            errs.append(f"next.to names {t!r}, which is no rule of edition {want}")
    errs += stale_targets(nxt, to, targets)
    if not (nxt.get("source") or "").strip():
        errs.append("next.source names the audit run or the adjudication that decided it")
    if "answers" in nxt and not (isinstance(nxt["answers"], dict) and nxt["answers"]
                                 and all(isinstance(k, str) and answer_shaped(v) for k, v in nxt["answers"].items())):
        errs.append("next.answers maps each flag of the lineage screen (a trigger's name) to the flag it answers and why "
                    "the decision holds ({\"flag\": the flag's detail, \"answer\": a non-empty sentence}: a changed flag "
                    "needs a new answer, kb/Work PB5597), and is omitted when the pair is flagged by none (kb/Work PB5589)")
    if kind is None:
        return errs
    if kind.to and not to:
        errs.append(f"a {kind.name} record names the rule(s) of the next edition it carries into")
    if not kind.to and to:
        errs.append(f"a {kind.name} record names no rule of the next edition")
    if kind.reason and not (nxt.get("reason") or "").strip():
        errs.append(f"a {kind.name} record states its reason (the words that differ, or what deleted the feature)")
    elif "reason" in nxt and not (nxt["reason"] or "").strip():
        errs.append("next.reason is empty: a record that states no reason omits the key (one stored form)")
    if rests_on_chain(row, schema) and (own := [f for f in shape.verdict_fields if row.get(f)]):
        errs.append(f"a {kind.name} rule with no verdict of its own rests on its chain, but it carries {own}: record the "
                    f"verdict it is evidence for, or leave it out (kb/Work PB5675, PB5822)")
    if rests_on_chain(row, schema) and (other := [r for r in own_witness_refs(row, schema) if r.partition(":")[0] != SUITE_FORM]):
        errs.append(f"a {kind.name} rule with no verdict of its own is witnessed by a conformance-suite case that runs at "
                    f"its edition (`{SUITE_FORM}:<key>`); {other} run at no older edition (kb/Work PB5675)")
    return errs


#: THE TEXT A CHANGE RECORD WAS DECIDED AGAINST, on its targets' side. The record's own
#: rule carries its `rule-digest` (kb/Work PB698); its `to` rules are named by id alone, and an id moves when a corrected
#: transcription renumbers its block (one rule a reconciliation restores to READ's general rules shifts the text under 26
#: ids). So the record carries `digests`, each `to` rule's `rule-digest` when it was recorded (the writer stamps them,
#: `target_digests`), and a target whose text has since changed makes the record STALE, by name.
STALE = "STALE"


def target_digests(to: Iterable[str], targets: dict[str, dict[str, Any]]) -> dict[str, str]:
    """The `digests` a record into `to` carries: each target's `rule-digest` in the next edition's view now. The one
    writer stamps them (record_verdicts.py), so a record is decided against the text the view holds when it is written."""
    return {t: targets[t]["rule-digest"] for t in to if t in targets}


def stale_targets(nxt: dict[str, Any], to: list[str], targets: dict[str, dict[str, Any]]) -> list[str]:
    """Why the `to` side of the record `nxt` is stale or unstamped: a target with no digest, a digest of a rule it does
    not name, or a target whose text is not the text its digest records."""
    if not to:
        return []
    digests = nxt.get("digests")
    if not isinstance(digests, dict):
        return ["next.digests is missing: a record names its `to` rules with the digest of the text it was decided against "
                "(record_verdicts.py stamps it)"]
    errs = [f"next.digests names {d!r}, which next.to does not" for d in sorted(set(digests) - set(to))]
    for t in to:
        if t not in digests:
            errs.append(f"next.digests carries no digest of {t!r}")
        elif t in targets and digests[t] != targets[t].get("rule-digest"):
            errs.append(f"{STALE}: next.to names {t!r}, whose text changed since the record was decided (digest "
                        f"{digests[t]}, now {targets[t].get('rule-digest')}): re-decide the record against the text as it is")
    return errs


def chain_closed(row: dict[str, Any], ed: Edition, schema: Schema, targets: dict[str, dict[str, Any]]) -> bool:
    """Is the chain of the chained (KEPT) `row` closed at its edition: it carries into at least one rule, and every rule
    it carries into is OK at the next held edition with a band that names `ed`?"""
    to = row["next"].get("to") or []
    for t in to:
        target = targets.get(t)
        if target is None or target.get("state") != "OK":
            return False
        if "editions" in target and ed.spelling not in schema.split(target.get("editions", "") or "", schema.editions_sep):
            return False
    return bool(to)


def chain_verdict(row: dict[str, Any], schema: Schema, targets: dict[str, dict[str, Any]]) -> str:
    """The verdict the chained (KEPT) `row` SHARES: the verdict every rule it carries into holds at the next
    held edition; "" for a row that does not rest on its chain (`rests_on_chain`), one whose target is missing or holds no verdict of its own, or whose
    targets differ (the chain answers nothing). `targets` are the next held edition's rows by id."""
    if not rests_on_chain(row, schema):
        return ""
    verdicts = {(targets.get(t) or {}).get("verdict") or "" for t in (row["next"].get("to") or [])}
    return verdicts.pop() if len(verdicts) == 1 else ""


def chain_of(row: dict[str, Any], ed: Edition, schema: Schema, targets: dict[str, dict[str, Any]]) -> bool | None:
    """The verdict `row` is judged under, as `Derivation.refusals` and `statement_losses` take it (kb/Work PB5822): for a
    row of an older edition that rests on its chain (`rests_on_chain`), whether the chain is closed (`chain_closed`); None
    for every other row, which is judged under a verdict of its own."""
    return chain_closed(row, ed, schema, targets) if not ed.newest and rests_on_chain(row, schema) else None


def derivation_refusals(row: dict[str, Any], ed: Edition, schema: Schema,
                        targets: dict[str, dict[str, Any]]) -> list[inventory_schema.Refusal]:
    """⛔ THE ONE PREDICATE of a derivation on a row of edition `ed` (kb/Work PB5822): why the row's OWN derivation does not
    stand, empty when it does or when it claims none. `Derivation.refusals` with the verdict the row is judged under
    (`chain_of`): a row with a verdict of its own is judged on it, a chained row on its chain, so refusal 2 reads "its
    chain is not closed" there. Every other bound is the row's own: the anchor computed from ITS rule-id, no spec-derived
    test-ref of its own, its register row, a known signature and arm, an argued arm's UPHELD refuter record, and the arm's
    check against its OWN edition's catalog. A derivation on a rule the row carries into is never read: it closes that
    rule at its own edition, and an arm can be true at one edition only (Annex A.2 lists the 2023 text; what this
    implementation reaches differs by `--std`). Asked by the state rule (`state_of`, `unwitnessed`), the writer
    (`record_verdicts.validate`) and the audits (`audit_derivations.py`), so none of them reads the bounds twice.
   `targets` are the next held edition's rows by id, each with its state."""
    d = schema.derivation
    return [] if d is None else d.refusals(row, schema, chain_of(row, ed, schema, targets))


def own_derivation_stands(row: dict[str, Any], ed: Edition, schema: Schema, targets: dict[str, dict[str, Any]]) -> bool:
    """Does `row` claim a derivation of its own that stands (`derivation_refusals` empty)?"""
    d = schema.derivation
    return d is not None and bool((row.get(d.field) or "").strip()) and not derivation_refusals(row, ed, schema, targets)


def own_evidence(row: dict[str, Any], ed: Edition, schema: Schema, targets: dict[str, dict[str, Any]]) -> bool:
    """Does the chained `row` carry own-edition evidence: a spec-derived test-ref of its OWN (kb/Work PB5675) or, for a
    rule no program can witness, a derivation of its OWN that stands (kb/Work PB5822)? The one question `state_of`,
    `unwitnessed` and the planners' population (`lineage_reads.bare_kept`, through the state) ask."""
    return schema.has_spec_derived_test(row) or own_derivation_stands(row, ed, schema, targets)


def state_of(row: dict[str, Any], ed: Edition, schema: Schema, targets: dict[str, dict[str, Any]]) -> str:
    """`row`'s state at its own edition: that of a row resting on its chain (`rests_on_chain`) is its chain's (`chain_closed`) AND its own-edition
    evidence (`own_evidence`), every other row's is its own (`Schema.state_for`). `targets` are the next held edition's
    rows by id, each with its own state.

    ⛔ ONE RULE FOR EVERY OLDER EDITION (owner: "2002 spec covers 2002 rules", "the
    same argument for the 2002 rules applies equally to the 1985 rules"). The chain says the requirement is the same; it
    does not show the compiler meets it at the older `--std`. So a row resting on its chain closes only when it carries a spec-derived
    test-ref of its OWN (`Schema.has_spec_derived_test`, the predicate a newest row closes on), which the LINEAGE READS
    audit holds to a conformance-suite case that runs at this edition and is of the kind the row's rule needs
    (`lineage_reads.stored_errors`), or, where no program can witness its rule, a derivation of its OWN that stands
    (`derivation_refusals`, kb/Work PB5822). Nothing here reads the direction or the target of the pointer for the
    evidence: `to` decides only whether the chain's verdict stands."""
    if not rests_on_chain(row, schema):
        return schema.state_for(row)
    return "OK" if chain_closed(row, ed, schema, targets) and own_evidence(row, ed, schema, targets) else "GAP"


def unwitnessed(row: dict[str, Any], ed: Edition, schema: Schema, targets: dict[str, dict[str, Any]]) -> bool:
    """Is `row` a GAP only for want of its own-edition evidence: resting on its chain, the chain closed, no own spec-derived test-ref
    and no own derivation that stands (`own_evidence`)? The views count these apart from the rows nobody adjudicated
    (kb/Work PB5675)."""
    return rests_on_chain(row, schema) and chain_closed(row, ed, schema, targets) and not own_evidence(row, ed, schema, targets)


def new_rules(ed: Edition, rows: Iterable[dict[str, Any]], targets: dict[str, dict[str, Any]]) -> list[str]:
    """The next edition's rules no row of `ed` carries into: NEW at that edition (derived, never written)."""
    reached = {t for r in rows for t in ((r.get("next") or {}).get("to") or [])}
    return [t for t in targets if t not in reached]


class BandDrift(NamedTuple):
    """How far the stored bands of the next held edition's rules are from the positions the chains of edition `ed`
    derive (`chain_bands`, DESIGN-spec-conformance-review.md section 10.2). The stored `ed` token leaves
    the bands, and every reader takes the positions at `ed` from `chain_bands` alone, when all three are empty."""
    unstored: list[str]      # rules a chained record reaches whose stored band lacks `ed` or an edition the bridge spans
    unproven: list[str]      # rules whose stored band names `ed` that no chained record reaches
    unclassified: list[str]  # rules of `ed` with no change record yet: until each is classified, `unproven` is provisional


def spanned(ed: Edition, schema: Schema) -> list[str]:
    """The band spellings a chained record of `ed` proves of the rule it carries into: `ed`'s own and those of every
    edition between `ed` and the next held one (a bridge composes through them)."""
    years = [e.year for e in schema.all_editions]
    return [e.spelling for e in schema.all_editions[years.index(ed.year):years.index(ed.next_held)]]


def chain_bands(ed: Edition, rows: Iterable[dict[str, Any]], schema: Schema) -> dict[str, tuple[str, ...]]:
    """THE BAND RULE, its one definition (DESIGN-spec-conformance-review.md section 10.2): the band
    positions edition `ed`'s chains derive for the rules of the next held edition. A rule exists at `ed` exactly when a
    chained (KEPT) record of `rows` (edition `ed`'s) carries into it, and then at every edition the bridge spans as well
    (`spanned`); a CHANGED record proves no band (the newer rule's requirement is not the older one's). Each rule a
    chain reaches maps to those spellings; a rule absent from the result has no position at `ed` or between `ed` and
    the next held edition. The conformance suite's band reader (S5) reads the positions below the next
    held edition from here, and `band_drift` measures the stored bands against it."""
    proved = tuple(spanned(ed, schema))
    return {t: proved for r in rows if chained(r, schema) for t in (r["next"].get("to") or [])}


def continued_by(older: Iterable[dict[str, Any]], newer: Iterable[dict[str, Any]], schema: Schema) -> dict[str, list[str]]:
    """THE CONTINUATION RULE: each rule of an unlinked held edition (`newer`) to the rules of the older edition (`older`) it
    continues. The change records bridge over the unlinked edition (section 10.2), so a chained (KEPT) record of each side names
    the rule of the next linked edition it carries into, and a rule of `newer` continues the older rule whose chained record
    reaches the same rule there: its one target is among the older rule's. A rule with no chained record continues nothing, and
    a rule absent from the result is a rule only its own edition's tests witness."""
    reaching: dict[str, list[str]] = {}
    for r in older:
        if chained(r, schema):
            for t in r["next"].get("to") or []:
                reaching.setdefault(t, []).append(r["rule-id"])
    out: dict[str, list[str]] = {}
    for r in newer:
        if chained(r, schema):
            sources = {x for t in r["next"].get("to") or [] for x in reaching.get(t, [])}
            if sources:
                out[r["rule-id"]] = sorted(sources)
    return out


class UpheldRead(NamedTuple):
    """The newest SAME read of a rule the refuter UPHELD: the rules of the newest edition it points at (`to`) and the rules of the
    older edition the reader names as the same requirement (`counterpart`)."""

    to: list[str]
    counterpart: list[str]


def upheld_reads(year: int, older: int, directory: pathlib.Path | None = None) -> dict[str, UpheldRead]:
    """Each rule of edition `year` whose newest read record is SAME and whose refuter record is UPHELD, with what the read says of
    it, its `counterpart` the rules of edition `older` it names: the reads `read_continued_by` credits (kb/Work PB7218). A read a later read names in its `supersedes` is
    replaced by it, as `lineage_reads.supersede` replaces it. The records are read as written here, for the suite's test credit
    alone: `lineage_reads.py --check` is what verifies their digests and normalizes them, and no decision rests on this reading."""
    d = directory or (inventory_schema.REPO / "tests" / "version-matrix" / f"lineage-reads-{year}")
    reads: dict[tuple[str, str], dict[str, Any]] = {}
    refuted: dict[tuple[str, str], str] = {}
    replaced: set[tuple[str, str]] = set()
    for path in sorted(d.glob("*.json")):
        doc = json.loads(path.read_text(encoding="utf-8"))
        for c in doc["read"]["cases"]:
            reads[doc["slice"], c["rule-id"]] = c
            if c.get("supersedes"):
                replaced.add((c["supersedes"], c["rule-id"]))
        for c in (doc.get("refute") or {}).get("cases") or []:
            refuted[doc["slice"], c["rule-id"]] = c["verdict"]
    return {rid: UpheldRead(list(c["to"]), list(c.get(f"counterpart-{older}") or [])) for (s, rid), c in reads.items()
            if (s, rid) not in replaced and c["verdict"] == "SAME" and refuted.get((s, rid)) == "UPHELD"}


def read_continued_by(older: Iterable[dict[str, Any]], upheld: dict[str, UpheldRead], schema: Schema) -> dict[str, list[str]]:
    """THE READ CREDIT (kb/Work PB7218), the one predicate of whether a read carries an older rule to the newer edition: each rule
    of an unlinked held edition to the rules of the older edition its upheld SAME read pairs it with, the rules whose chained (KEPT)
    record reaches a rule the read points at (`to`) and the rules the reader names as its counterpart. It serves the suite's test
    credit alone (the rows a test witnesses and the editions a test of the older rule is placed at): no record is written and no
    verdict closes. A rule absent from the result has no upheld read, or none an older rule is paired with."""
    rules = list(older)
    known = {r["rule-id"] for r in rules}
    reaching: dict[str, list[str]] = {}
    for r in rules:
        if chained(r, schema):
            for t in r["next"].get("to") or []:
                reaching.setdefault(t, []).append(r["rule-id"])
    out: dict[str, list[str]] = {}
    for rid, read in upheld.items():
        sources = {x for t in read.to for x in reaching.get(t, [])} | {x for x in read.counterpart if x in known}
        if sources:
            out[rid] = sorted(sources)
    return out


@dataclasses.dataclass(frozen=True)
class EdgeCredit:
    """What an edge between two adjacent editions credits a test with (`edge_credit`), the editions as a header's `accept` spells
    them: `continues`, each rule of the newer edition to the rules of the older one it continues unchanged."""
    older: str
    newer: str
    continues: dict[str, tuple[str, ...]]


def edge_credit(edge: str, older: list[dict[str, Any]], newer: list[dict[str, Any]], altered: Container[str],
                computed: Mapping[str, str], upheld: dict[str, UpheldRead], schema: Schema) -> EdgeCredit:
    """THE CREDIT OF AN EDGE, the one place its three ways meet: a KEPT chain of both rules through the same later rule
    (`continued_by`), an upheld SAME read (`read_continued_by`), and, for two texts that print most rules in the same words, a pair
    the edge's file computes (`edge_continued_by`). An older rule in `altered` (a variant of the edge's register names it) is
    continued by nothing, whichever way pairs it."""
    found: dict[str, set[str]] = {}
    ways = (continued_by(older, newer, schema), read_continued_by(older, upheld, schema), {n: [o] for n, o in computed.items()})
    for way in ways:
        for rid, sources in way.items():
            found.setdefault(rid, set()).update(x for x in sources if x not in altered)
    a, _, b = edge.partition("|")
    return EdgeCredit(a, b, {rid: tuple(sorted(xs)) for rid, xs in found.items() if xs})


def content_digest(path: pathlib.Path) -> str:
    """The digest of a text file's content, whatever line ends its checkout has."""
    return hashlib.sha256(path.read_text(encoding="utf-8").encode("utf-8")).hexdigest()[:16]


def edge_continued_by(path: pathlib.Path | None, repo: pathlib.Path = inventory_schema.REPO) -> dict[str, str]:
    """The computed pairs of an edge whose file `lineage_edge.py --write` keeps: each newer rule to the older rule of its words that
    nothing the words refer to separates. An edge with no file has none. A file computed from other texts, catalogs, triggers or
    register than the tree holds (`read-from`) is refused: a pair it no longer computes would credit a test in silence."""
    if path is None:
        return {}
    doc = json.loads(path.read_text(encoding="utf-8"))
    if moved := [p for p, d in doc["read-from"].items() if content_digest(repo / p) != d]:
        raise SystemExit(f"{path.name} was computed from another content of {moved}: run python scripts/spec/lineage_edge.py --write")
    return dict(doc["continued"])


def continued_through(credits: Iterable[EdgeCredit], edition: str) -> dict[str, tuple[str, ...]]:
    """Each rule of `edition` to every older rule it continues, through one edge after another: a 2014 rule that continues a 2002 rule
    continues the 1985 rule that one continues. `credits` are in text order, the oldest edge first."""
    out: dict[str, tuple[str, ...]] = {}
    at = None
    for c in credits:
        through = out if at == c.older else {}
        out = {rid: tuple(sorted({*xs, *(y for x in xs for y in through.get(x, ()))})) for rid, xs in c.continues.items()}
        at = c.newer
        if at == edition:
            return out
    return {}


def carried_to(credits: Iterable[EdgeCredit]) -> dict[str, tuple[str, ...]]:
    """Each older rule to the newer editions it stands at by the credit of the edges, in order: the editions of the rules that
    continue it, one edge after another. A read of 85|2002 puts a 1985 rule at 2002 and says nothing of 2014."""
    credits = list(credits)
    out: dict[str, list[str]] = {}
    for c in credits:
        for x in sorted({x for xs in continued_through(credits, c.newer).values() for x in xs}):
            out.setdefault(x, []).append(c.newer)
    return {rid: tuple(xs) for rid, xs in out.items()}


def band_drift(ed: Edition, rows: Iterable[dict[str, Any]], targets: dict[str, dict[str, Any]],
               schema: Schema) -> BandDrift:
    """The drift between the stored bands of `targets` (the next held edition's rows, which carry `editions`) and the
    positions `rows`' chains (edition `ed`'s) derive of them (`chain_bands`); see `BandDrift`."""
    rows = list(rows)
    derived = chain_bands(ed, rows, schema)

    def band(t: str) -> list[str]:
        return schema.split(targets[t].get("editions", "") or "", schema.editions_sep)

    return BandDrift(
        unstored=[t for t in targets if t in derived and not set(derived[t]) <= set(band(t))],
        unproven=[t for t in targets if t not in derived and ed.spelling in band(t)],
        unclassified=[r["rule-id"] for r in rows if not (r.get("next") or {}).get("kind")])


# -- self-test ------------------------------------------------------------------------------------------------------------

def self_test() -> int:
    import copy  # noqa: PLC0415
    from inventory_schema import editions_of, held_edition, raw_schema  # noqa: PLC0415
    from inventory_store import inventory_dir  # noqa: PLC0415
    schema = load_schema()
    raw = raw_schema()
    fails: list[str] = []

    def ok(cond: bool, what: str) -> None:
        print(("  ok    " if cond else "  FAIL  ") + what)
        if not cond:
            fails.append(what)

    ed = edition(1985)
    targets = {"SR-13.18.38.3-1": {"rule-id": "SR-13.18.38.3-1", "state": "OK", "editions": "85,2002,2014,2023",
                                   "rule-digest": "d1"},
               "SR-13.18.38.3-2": {"rule-id": "SR-13.18.38.3-2", "state": "OK", "editions": "2002,2014,2023",
                                   "rule-digest": "d2"},
               "GR-14.9.21.4-2": {"rule-id": "GR-14.9.21.4-2", "state": "GAP", "editions": "85,2002,2014,2023",
                                  "rule-digest": "d3"}}

    def row(**nxt: Any) -> dict[str, Any]:
        base = {"kind": "KEPT", "edition": 2023, "to": ["SR-13.18.38.3-1"], "bridge": True, "source": "planted"}
        record = {**base, **nxt}
        if "digests" not in nxt and record.get("to"):
            record["digests"] = target_digests(record["to"], targets)
        return {"rule-id": "1985-SR-VI.5.8.3-1", "verdict": "", "next": record}

    def errs(r: dict[str, Any], s: Schema = schema) -> list[str]:
        return next_errors(r, ed, s, targets)

    ok(ed.adjudicated[-1] == "next" and "editions" not in ed.adjudicated and "status" not in ed.adjudicated
       and edition(2023).newest and not ed.newest,
       "an older edition's store holds next, not editions; status is the catalog's; 2023 is the newest held edition")
    ok(ed.next_held == 2023 and ed.bridged and not edition(2023).bridged,
       "1985's next held edition is 2023, a bridge while 2002 and 2014 are not held")
    ok(ed.blank()["next"] == {} and edition(2023).blank()["editions"] == "" and ed.locator == "locator",
       "an unadjudicated rule's fields are empty, and each edition names the catalog key that locates a rule")
    ok(schema.next.chained.name == "KEPT" and set(schema.next.kinds) == {"KEPT", "CHANGED", "REMOVED"},
       "the schema's next names the three kinds of section 10.2, and KEPT is the chained one")
    ok(errs(row()) == [], "a KEPT record into a rule of the next edition, bridged, is legal")
    ok(any("bridge must be True" in e for e in errs(row(bridge=False))),
       "a 1985 record that does not say it bridges 2002 and 2014 is refused")
    ok(any("no rule of edition 2023" in e for e in errs(row(to=["SR-99.9.9-1"]))),
       "a KEPT record into a rule the next edition lacks is refused")
    ok(any("names no rule" in e for e in errs(row(kind="REMOVED", reason="deleted")))
       and errs(row(kind="REMOVED", to=[], reason="the communication module is deleted")) == [],
       "a REMOVED record names no rule, and states its reason")
    ok(any("states its reason" in e for e in errs(row(kind="CHANGED"))), "a CHANGED record states its reason")
    ok(any("omits the key" in e for e in errs(row(reason=""))) and errs(row(reason="the same in other words")) == [],
       "a KEPT record states a reason or omits the key: an empty reason is not stored (one stored form)")
    ok(any("carries into" in e for e in errs(row(kind="CHANGED", to=[], reason="x"))),
       "a CHANGED record names the rule(s) it carries into")
    ok(any("is not one of" in e for e in errs(row(kind="DEPRECATED"))), "a kind the schema does not name is refused")
    ok(any("unknown key" in e for e in errs(row(evidence="§2023:13.18.38.3 SR1"))),
       "a record carrying a key the schema does not name (its evidence is read from the catalogs) is refused")
    ok(errs(row(answers={"band-formats": {"flag": "formats [1, 2] against [1]",
                                          "answer": "the 2002 rule governs format 1 only, as the 2023 rule does"}})) == []
       and all(any("next.answers" in e for e in errs(row(answers=bad))) for bad in (
           {}, {"band-formats": " "}, ["x"], {"band-formats": "a bare sentence answers no named flag"},
           {"band-formats": {"flag": "", "answer": "x"}}, {"band-formats": {"flag": "d", "answer": " "}},
           {"band-formats": {"flag": "d", "answer": "x", "extra": 1}})),
       "a record's answers to the lineage screen's flags map each trigger to the flag's detail and a sentence "
       "(kb/Work PB5589, PB5597)")
    ok(errs(dict(row(), verdict="CONFORMS")) == [],
       "a KEPT rule may hold a verdict of its own: its record says how the next edition continues it, not who judges it")
    moved = {**targets, "SR-13.18.38.3-1": dict(targets["SR-13.18.38.3-1"], **{"rule-digest": "d-other"})}
    ok([e for e in next_errors(row(), ed, schema, moved) if e.startswith(STALE)]
       == ["STALE: next.to names 'SR-13.18.38.3-1', whose text changed since the record was decided (digest d1, now "
           "d-other): re-decide the record against the text as it is"],
       "a record whose target's text changed under its id is STALE, by name (branch review R1-4)")
    ok(any("next.digests is missing" in e for e in errs(row(digests=None)))
       and any("names 'X'" in e for e in errs(row(digests={"SR-13.18.38.3-1": "d1", "X": "d"})))
       and errs(row(kind="REMOVED", to=[], reason="gone")) == [],
       "a record naming `to` rules carries their digests and no other; a REMOVED record names none and carries none")
    # The kinds are DATA: a kind the schema alone adds is validated by its flags, with no code change.
    split = copy.deepcopy(raw)
    split["next"]["kinds"]["SPLIT"] = {"meaning": "planted", "to": True, "reason": True, "chained": False}
    s_split = Schema(split)
    ok(errs(row(kind="SPLIT", reason="two rules"), s_split) == []
       and any("states its reason" in e for e in errs(row(kind="SPLIT"), s_split)),
       "a kind the schema alone adds is read from its flags")
    two = copy.deepcopy(raw)
    two["next"]["kinds"]["CHANGED"]["chained"] = True
    try:
        Schema(two).next
        ok(False, "a schema with two chained kinds is refused")
    except SystemExit:
        ok(True, "a schema with two chained kinds is refused")
    # A history reader joins the newest edition at a commit whose schema predates `next` (the gate's WITNESS LOSS audit
    # reads main's): that schema loads, and only a reader that asks for the change record is refused by name.
    before = copy.deepcopy(raw)
    del before["next"]
    old = Schema(before)
    try:
        old.next
        ok(False, "a schema before the change record loads, and asking it for `next` is refused")
    except SystemExit:
        ok(old.state_for({"rule-id": "x", "verdict": ""}) == "GAP",
           "a schema before the change record loads, and asking it for `next` is refused")
    witness = "conformance:cases/13.18.38-X/planted"

    def own(r: dict[str, Any]) -> dict[str, Any]:
        return dict(r, **{"test-ref": witness})

    ok(state_of(own(row()), ed, schema, targets) == "OK",
       "a KEPT row is OK when its chain's row is OK, its band includes 85 and it carries a witness of its own")
    ok(state_of(row(), ed, schema, targets) == "GAP" and unwitnessed(row(), ed, schema, targets)
       and not unwitnessed(own(row()), ed, schema, targets),
       "kb/Work PB5675: a KEPT row whose chain is closed but which carries no witness of its own is a GAP, counted as such")
    ok(errs(own(row())) == [] and any("run at no older edition" in e for e in errs(dict(row(), **{"test-ref": "unit:T.M"}))),
       "a KEPT row's own witness is a conformance-suite case; a unit test runs at no older edition and is refused")
    ok(state_of(own(row(to=["SR-13.18.38.3-2"])), ed, schema, targets) == "GAP",
       "a KEPT row whose chain's test is not placed at 85 (the band starts at 2002) is a GAP")
    ok(state_of(own(row(to=["SR-13.18.38.3-1", "GR-14.9.21.4-2"])), ed, schema, targets) == "GAP",
       "a KEPT row into two rules is a GAP while either is")
    ok(state_of({"rule-id": "x", "verdict": ""}, ed, schema, targets) == "GAP", "an unclassified row with no verdict is a GAP")

    # kb/Work PB5822: a chained row closes on a derivation OF ITS OWN, which stands in for its own-edition witness and
    # nothing else. Planted: a schema whose derivation reads a fabricated register and catalog (no real row is used).
    rid = row()["rule-id"]
    target_rule = "SR-13.18.38.3-1"
    ds = Schema(raw)
    d = ds.derivation
    assert d is not None
    own_text = "The effect of the statement on the receiving item is undefined when the operands overlap."
    target_text = "The content of the receiving item after the transfer is undefined for overlapping operands."
    ds._catalog = {rid: (1985, own_text), target_rule: (2023, target_text), "SR-13.18.38.3-2": (2023, "Other text."),
                   "1985-SR-VI.5.8.3-2": (1985, "Another 1985 rule.")}
    ds._register_items = set()
    signed = "claude: 2026-11-12"

    def register(names: str, arm: str = "undefined-in-rule", signature: str = signed) -> None:
        d._register = {f"DRV-{rid}": inventory_schema.DerivationRow(f"DRV-{rid}", arm, names, "", signature, "—"),
                       f"DRV-{target_rule}": inventory_schema.DerivationRow(f"DRV-{target_rule}", "undefined-in-rule",
                                                                            '"after the transfer is undefined for overlapping"',
                                                                            "", signed, "—")}
    d._undefined, d._refuters = {}, {}
    register('"on the receiving item is undefined"')
    drv = d.anchor_template.replace("{rule-id}", rid)

    def derived(r: dict[str, Any]) -> dict[str, Any]:
        return dict(r, derivation=drv)

    def codes(r: dict[str, Any], t: dict[str, dict[str, Any]] = targets) -> list[str]:
        return sorted(x.code for x in derivation_refusals(r, ed, ds, t))

    ok(state_of(derived(row()), ed, ds, targets) == "OK" and codes(derived(row())) == []
       and not unwitnessed(derived(row()), ed, ds, targets) and errs(derived(row()), ds) == [],
       "PB5822: a KEPT row with a closed chain and a standing derivation of its own is OK, and next_errors accepts it")
    register('"the transfer is undefined for overlapping"')
    ok(state_of(derived(row()), ed, ds, targets) == "GAP" and codes(derived(row())) == ["quote-not-in-rule"]
       and unwitnessed(derived(row()), ed, ds, targets),
       "PB5822: the own-edition check: a quotation true only of the 2023 rule it carries into is refused, and the "
       "row stays a GAP for want of own-edition evidence")
    # an ARGUED arm under the owner's signature, which needs no refuter record: the catalog check is the one that fires
    register(target_rule, "indistinguishable-consequent", "owner: 2026-09-03")
    ok(codes(derived(row())) == ["unknown-rule"],
       "PB5822: an indistinguishable-consequent arm naming a rule of ANOTHER edition's catalog is refused")
    register("1985-SR-VI.5.8.3-2", "indistinguishable-consequent", "owner: 2026-09-03")
    ok(codes(derived(row())) == [], "... and one naming a rule of its own edition's catalog stands (the check is the arm's)")
    register('"on the receiving item is undefined"')
    ok(codes(own(derived(row()))) == ["has-spec-derived-test"],
       "PB5822: a KEPT row that carries a spec-derived test-ref of its own takes no derivation (refusal 1, unchanged)")
    unclosed = derived(row(to=["SR-13.18.38.3-1", "GR-14.9.21.4-2"]))
    why = derivation_refusals(unclosed, ed, ds, targets)
    ok(state_of(unclosed, ed, ds, targets) == "GAP" and [x.code for x in why] == ["verdict-does-not-resolve"]
       and "its chain is not closed" in why[0].message and not unwitnessed(unclosed, ed, ds, targets),
       "PB5822: a derivation whose chain is not closed is GAP and refused with the stable code verdict-does-not-resolve, "
       "read as 'its chain is not closed'")
    ok(any("rests on its chain" in e for e in errs(dict(derived(row()), **{"code-location": "src/X.cs#Y"}), ds)),
       "PB5822: a KEPT row carrying a code-location and no verdict of its own is refused by next_errors")
    judged = own(dict(row(), verdict="CONFORMS", **{"code-location": "src/X.cs#Y"}))
    open_chain = dict(judged, next=row(to=["GR-14.9.21.4-2"])["next"])
    ok(errs(judged) == [] and state_of(judged, ed, schema, targets) == "OK" and chained(judged, schema)
       and state_of(open_chain, ed, schema, targets) == "OK" and chain_of(open_chain, ed, schema, targets) is None
       and chain_bands(ed, [judged], schema) == chain_bands(ed, [row()], schema),
       "a KEPT row with a verdict of its own is judged on it, its chain open or closed, and its record still places the band")
    ok(state_of(dict(judged, **{"test-ref": ""}), ed, schema, targets) == "GAP"
       and not unwitnessed(dict(judged, **{"test-ref": ""}), ed, schema, targets)
       and state_of(dict(judged, verdict="DIVERGES"), ed, schema, targets) == "GAP"
       and errs(dict(judged, **{"test-ref": "unit:T.M"})) == [],
       "... a GAP without a witness or with a verdict that does not resolve, though its chain is closed; its witness may be "
       "a host test, which the audit holds to the edition (lineage_reads.stored_errors)")
    lost = [x.field for x in inventory_schema.statement_losses(judged, row(), schema, chain_of(row(), ed, schema, targets))]
    ok(lost == ["verdict"] and inventory_schema.statement_losses({**judged, "next": {}}, own(row()), schema, True) == [],
       "... and emptying it is a loss; only a row that had no change record gives its verdict to the chain it joins")
    inherited = {**targets, target_rule: dict(targets[target_rule],
                                              derivation=d.anchor_template.replace("{rule-id}", target_rule))}
    ok(state_of(row(), ed, ds, inherited) == "GAP" and unwitnessed(row(), ed, ds, inherited),
       "PB5822: never inherited: a target closed on a derivation of its own does not close the KEPT row that carries "
       "into it")
    ok([x.field for x in inventory_schema.statement_losses(derived(row()), row(), ds, chain_of(row(), ed, ds, targets))]
       == ["derivation"] and inventory_schema.statement_losses(derived(row()), row(to=["GR-14.9.21.4-2"]), ds,
                                                   chain_of(row(to=["GR-14.9.21.4-2"]), ed, ds, targets)) == [],
       "PB5822: dropping a KEPT row's derivation while its chain is closed is a loss; once its chain opens, it is not")
    ok(chain_of(row(), edition(2023), ds, targets) is None and chain_of({"rule-id": "x"}, ed, ds, targets) is None,
       "PB5822: a row of the newest edition, or one not chained, is judged under a verdict of its own")

    # kb/Work PB5831: the sixth arm, `unfalsifiable-under-determination`, names a register key; argued, so a `claude:`
    # signature stands only on an UPHELD refuter record. Planted register keys and refuter record.
    ds._register_items, ds._determination_keys = {"DOC-A.1-197"}, {"D-NATURAL-BOUNDARY"}
    d._refuters = {"refute.jsonl": {rid: "UPHELD"}}

    def under(names: str, refuter: str = "refute.jsonl") -> None:
        d._register = {f"DRV-{rid}": inventory_schema.DerivationRow(f"DRV-{rid}", "unfalsifiable-under-determination",
                                                                    names, "", signed, refuter)}
    own_verdict = {"rule-id": rid, "verdict": "CONFORMS", "code-location": "src/X.cs#Y", "derivation": drv}
    for names in ("DOC-A.1-197", "D-NATURAL-BOUNDARY"):
        under(names)
        ok(codes(derived(row())) == [] and state_of(derived(row()), ed, ds, targets) == "OK"
           and codes(own_verdict) == [] and state_of(own_verdict, ed, ds, targets) == "OK",
           f"PB5831: the arm stands on the register key {names}, on a KEPT row and on an own-verdict row")
    under("D-NOWHERE")
    ok(codes(derived(row())) == ["determination-not-in-register"] and codes(own_verdict) == ["determination-not-in-register"]
       and state_of(own_verdict, ed, ds, targets) == "GAP",
       "PB5831: a key the conformance register does not carry is refused, on either row")
    under("DOC-A.1-197 and the rest")
    ok(codes(own_verdict) == ["names-shape"], "PB5831: a Names cell that is more than one register key is refused")

    # kb/Work PB6012: the seventh arm, `informative`, ends in a quotation of the row's OWN text and either describes the
    # standard's text or explains another rule of the row's edition.
    def informing(names: str, refuter: str = "refute.jsonl") -> None:
        d._register = {f"DRV-{rid}": inventory_schema.DerivationRow(f"DRV-{rid}", "informative", names, "", signed,
                                                                    refuter)}
    for names in ('describes the standard\'s kinds of statement: "on the receiving item is undefined"',
                  'explains 1985-SR-VI.5.8.3-2: "the statement on the receiving item"'):
        informing(names)
        ok(codes(derived(row())) == [] and state_of(derived(row()), ed, ds, targets) == "OK"
           and codes(own_verdict) == [] and state_of(own_verdict, ed, ds, targets) == "OK",
           f"PB6012: the informative arm stands on <{names}>, on a KEPT row and on an own-verdict row")
    for names, code, why in (
            ('describes the standard\'s kinds of statement: "after the transfer is undefined"', "quote-not-in-rule",
             "a quotation true only of the rule it carries into, never of its own text"),
            ('explains 1985-SR-VI.5.8.3-9: "the statement on the receiving item"', "unknown-rule", "a rule no catalog has"),
            (f'explains {target_rule}: "the statement on the receiving item"', "unknown-rule", "another edition's rule"),
            (f'explains {rid}: "the statement on the receiving item"', "explains-itself", "the row itself"),
            ('describes the standard\'s kinds of statement: "is undefined"', "quote-too-short",
             "under four words of a longer text"),
            ('describes the standard\'s text: "on the receiving item is undefined"', "names-shape",
             "a <what> under ten characters")):
        informing(names)
        ok(codes(own_verdict) == [code] and state_of(own_verdict, ed, ds, targets) == "GAP",
           f"PB6012: the informative arm is refused ({code}) for {why}")
    ok(new_rules(ed, [row()], targets) == ["SR-13.18.38.3-2", "GR-14.9.21.4-2"],
       "a rule of the next edition no record reaches is NEW")
    ok(spanned(ed, schema) == ["85", "2002", "2014"], "a bridged 1985 chain proves 85 and every edition the bridge spans")
    newer_row = {"rule-id": "2002-SR-13.18.38.3-1", "next": {"kind": "KEPT", "edition": 2023, "to": ["SR-13.18.38.3-1"]}}
    ok(continued_by([row(), row(kind="CHANGED", to=["GR-14.9.21.4-2"], reason="x")], [newer_row, dict(newer_row, **{"rule-id": "x", "next": {}})],
                    schema) == {"2002-SR-13.18.38.3-1": ["1985-SR-VI.5.8.3-1"]},
       "the continuation rule: a newer rule continues the older rule whose KEPT record reaches the same rule; a CHANGED record or an unclassified rule continues nothing")
    ok(read_continued_by([row(), row(kind="CHANGED", to=["GR-14.9.21.4-2"], reason="x")],
                         {"2002-a": UpheldRead(["SR-13.18.38.3-1"], []), "2002-b": UpheldRead(["GR-14.9.21.4-2"], []),
                          "2002-c": UpheldRead([], []), "2002-d": UpheldRead([], ["1985-SR-VI.5.8.3-1", "1985-absent"])}, schema)
       == {"2002-a": ["1985-SR-VI.5.8.3-1"], "2002-d": ["1985-SR-VI.5.8.3-1"]},
       "the read credit: a rule continues the older rule whose KEPT record reaches a rule its read points at and the older rule its read names as its counterpart; a CHANGED record, an unreached pointer, an empty read and a counterpart the older edition lacks credit nothing")
    from scratch_repo import scratch_dir  # noqa: PLC0415  (scripts/: the one scratch fixture)
    planted = scratch_dir("upheld-reads-")
    rec = {"slice": "r-02", "read": {"cases": [
        {"rule-id": "a", "verdict": "SAME", "to": ["T"]}, {"rule-id": "b", "verdict": "SAME", "to": ["T"]},
        {"rule-id": "c", "verdict": "DIFFERENT", "to": []}, {"rule-id": "d", "verdict": "SAME", "to": ["T"]},
        {"rule-id": "e", "verdict": "SAME", "to": ["T"], "supersedes": "r-01", "counterpart-1985": ["x"], "counterpart-2002": ["y"]}]},
        "refute": {"cases": [{"rule-id": "a", "verdict": "UPHELD"}, {"rule-id": "b", "verdict": "OVERTURNED"},
                             {"rule-id": "e", "verdict": "UPHELD"}]}}
    old = {"slice": "r-01", "read": {"cases": [{"rule-id": "e", "verdict": "SAME", "to": ["U"]}]},
           "refute": {"cases": [{"rule-id": "e", "verdict": "UPHELD"}]}}
    for name, doc in (("r-01", old), ("r-02", rec)):
        (planted / f"{name}.json").write_text(json.dumps(doc), encoding="utf-8", newline="\n")
    ok(upheld_reads(2002, 1985, planted) == {"a": UpheldRead(["T"], []), "e": UpheldRead(["T"], ["x"])}
       and upheld_reads(2002, 2002, planted)["e"].counterpart == ["y"],
       "the upheld reads: only a SAME its refuter UPHELD, the newest read of a rule (a superseded read is replaced); an OVERTURNED, a DIFFERENT and an unrefuted SAME credit nothing, and a counterpart is the one named for the older edition asked")
    old_rows = [{"rule-id": r, "next": {}} for r in ("2002-a", "2002-b", "2002-c")]
    ok(edge_credit("2002|2014", old_rows, [], {"2002-b"}, {"2014-a": "2002-a", "2014-b": "2002-b"},
                   {"2014-a": UpheldRead([], ["2002-c"]), "2014-c": UpheldRead([], ["2002-b", "2002-c"])}, schema)
       == EdgeCredit("2002", "2014", {"2014-a": ("2002-a", "2002-c"), "2014-c": ("2002-c",)}),
       "the credit of an edge joins the computed pairs and the reads, and a rule a variant names is continued by nothing")
    two = [EdgeCredit("85", "2002", {"2002-a": ("85-a",), "2002-z": ("85-z",)}), EdgeCredit("2002", "2014", {"2014-a": ("2002-a",), "2014-b": ("2002-b",)})]
    ok(continued_through(two, "2014") == {"2014-a": ("2002-a", "85-a"), "2014-b": ("2002-b",)} and continued_through(two, "2002") == two[0].continues
       and continued_through(two, "85") == {} and continued_through(two[1:], "2014") == two[1].continues,
       "a rule continues through one edge after another; an edition no edge ends at continues nothing")
    ok(carried_to(two) == {"85-a": ("2002", "2014"), "85-z": ("2002",), "2002-a": ("2014",), "2002-b": ("2014",)},
       "an older rule stands at each newer edition its edges carry it to: a read of 85|2002 alone says nothing of 2014")
    ok(chain_bands(ed, [row(), row(kind="CHANGED", to=["SR-13.18.38.3-2"], reason="x"), dict(row(), next={})], schema)
       == {"SR-13.18.38.3-1": ("85", "2002", "2014")},
       "the band rule: a KEPT chain places its rule at 85 and through the bridge; a CHANGED or unclassified record places "
       "nothing")
    drift = band_drift(ed, [row(), row(to=["SR-13.18.38.3-2"]), dict(row(), next={})], targets, schema)
    ok(drift == BandDrift(unstored=["SR-13.18.38.3-2"], unproven=["GR-14.9.21.4-2"], unclassified=["1985-SR-VI.5.8.3-1"]),
       "the band drift: a chained rule whose stored band lacks 85, a stored 85 no chain reaches, an unclassified rule")
    ok(band_drift(ed, [row(kind="CHANGED", reason="x")], {"SR-13.18.38.3-1": targets["SR-13.18.38.3-1"]}, schema).unproven
       == ["SR-13.18.38.3-1"], "a CHANGED record proves no band: the newer rule's requirement is not the older one's")
    ok(band_drift(ed, [row()], {"SR-13.18.38.3-1": dict(targets["SR-13.18.38.3-1"], editions="85,2023")}, schema).unstored
       == ["SR-13.18.38.3-1"], "a bridged chain whose stored band skips an edition the bridge spans is unstored there")

    # Branch: an edition is the schema's `editions.of` and nothing else, so adding one there is the whole
    # change: the order, the bridges, the newest edition, the band spelling and the store all follow, with no KeyError.
    unheld, held = copy.deepcopy(raw), copy.deepcopy(raw)
    unheld["editions"]["of"].append({"year": 2027, "spelling": "2027"})
    held["editions"]["of"].append({"year": 2027, "spelling": "2027", "catalog": "docs/rearchitecture/spec-rule-catalog-2027.json",
                                   "locator": "section", "store": "tests/version-matrix/inventory-2027",
                                   "adjudicated": list(edition(2023).adjudicated)})
    s_unheld, s_held = Schema(unheld), Schema(held)
    ok(s_unheld.newest.year == 2023 and s_unheld.edition(2023).newest and s_unheld.editions[-1] == "2027"
       and s_unheld.spell_editions(["2027", "2023"]) == "2023,2027",
       "an edition named in the schema alone is in the order and the bands, and is not held")
    e85, e23, e27 = (held_edition(editions_of(held), y) for y in (1985, 2023, 2027))
    ok(e27.newest and s_held.newest == e27 and not e23.newest and e23.next_held == 2027 and not e23.bridged
       and e85.next_held == 2023 and e85.bridged and inventory_dir(e27).name == "inventory-2027",
       "a held edition named in the schema alone becomes the newest; 2023 then carries a change record into it, unbridged")
    kept23 = {"rule-id": "SR-13.18.38.3-1", "verdict": "",
              "next": {"kind": "KEPT", "edition": 2027, "to": ["SR-1"], "digests": {"SR-1": "d27"}, "bridge": False,
                       "source": "planted"}}
    t27 = {"SR-1": {"rule-id": "SR-1", "state": "OK", "editions": "85,2002,2014,2023,2027", "rule-digest": "d27"}}
    ok(next_errors(own(kept23), e23, s_held, t27) == [] and state_of(own(kept23), e23, s_held, t27) == "OK"
       and state_of(own(kept23), e23, s_held, {"SR-1": dict(t27["SR-1"], editions="2027")}) == "GAP",
       "a 2023 row KEPT into 2027 is judged by its chain at its own spelling, 2023")
    # kb/Work PB5675, outcome 6: the own-edition rule names no edition. A synthetic older edition (2023 once 2027 is held)
    # gets it by construction, with no key of its own; and no `editions.of` entry may carry a key that would say otherwise.
    ok(state_of(kept23, e23, s_held, t27) == "GAP" and unwitnessed(kept23, e23, s_held, t27),
       "a synthetic older edition's KEPT row with no witness of its own is a GAP, by the one rule (no edition key)")
    from inventory_schema import edition_key_errors  # noqa: PLC0415
    switched = copy.deepcopy(held)
    switched["editions"]["of"] = [dict(e, **{"evidence-switch": True}) if e["year"] == 2023 else e
                                  for e in switched["editions"]["of"]]
    ok(edition_key_errors(raw) == [] and len(errs_sw := edition_key_errors(switched)) == 1
       and "evidence-switch" in errs_sw[0] and "2023" in errs_sw[0],
       "an edition entry carrying an evidence switch (or any key no edition has) is named by the INVENTORY VIEW audit")

    # kb/Work PB5256: a held edition no record names yet (`linked: false`) has its rows, and the lineage bridges over it;
    # linking it is the one change that routes the older edition's records into it.
    unlinked, linked = copy.deepcopy(raw), copy.deepcopy(raw)
    for r, flag in ((unlinked, False), (linked, True)):
        r["editions"]["of"] = [dict(e, catalog="c.json", locator="section", store="tests/version-matrix/inventory-2002",
                                    adjudicated=list(edition(1985).adjudicated), linked=flag) if e["year"] == 2002 else e
                               for e in r["editions"]["of"]]
    u85, u02 = (held_edition(editions_of(unlinked), y) for y in (1985, 2002))
    l85, l02 = (held_edition(editions_of(linked), y) for y in (1985, 2002))
    ok(u85.next_held == 2023 and u85.bridged and u02.held and not u02.linked and u02.next_held == 2023 and u02.bridged
       and spanned(u85, Schema(unlinked)) == ["85", "2002", "2014"],
       "an unlinked held 2002 is bridged over: 1985's records still name 2023, and 2002's own name 2023 over 2014")
    ok(l85.next_held == 2002 and not l85.bridged and l02.next_held == 2023 and l02.bridged,
       "linking 2002 routes 1985's records into it, unbridged")
    from inventory_schema import link_errors  # noqa: PLC0415
    ok(len(link_errors(editions_of(linked), lambda y: y != 2002)) == 1
       and "2002 is linked" in link_errors(editions_of(linked), lambda y: y != 2002)[0]
       and link_errors(editions_of(unlinked), lambda y: y != 2002) == []
       and link_errors(editions_of(linked), lambda y: True) == [],
       "an edition is linked only once its transcription is reconciled: its ids may still move (branch review R1-4)")
    newest_unlinked = copy.deepcopy(raw)
    newest_unlinked["editions"]["of"][-1]["linked"] = False
    try:
        editions_of(newest_unlinked)
        refused = False
    except SystemExit:
        refused = True
    ok(refused, "the newest held edition ends the lineage: an unlinked one is refused")

    def rule(rid: str, kind: str, text: str, subject: str = "MOVE statement") -> dict[str, Any]:
        return {"id": rid, "kind": kind, "subject": subject, "text": text}

    older = [rule("2002-SR-1", "SR", "Identifier-1 shall be numeric."),
             rule("2002-SR-2", "SR", "Identifier-2 shall be numeric — or not."),
             rule("2002-GR-1", "GR", "Identifier-1 shall be numeric."),
             rule("2002-GR-2", "GR", "This International Standard says so."),
             rule("2002-SR-3", "SR", "Identifier-1 shall be numeric.", "ADD statement")]
    newer = [rule("SR-1", "SR", "Identifier-1 shall be numeric."), rule("SR-2", "SR", "Identifier-2 shall be numeric - or not."),
             rule("GR-1", "GR", "This document says so."), rule("SR-9", "SR", "Identifier-1 shall be numeric.", "ADD statement"),
             rule("SR-10", "SR", "Identifier-1 shall be numeric.", "ADD statement")]
    got = candidates(older, newer)
    ok(got["pairs"] == [{"rule-id": "2002-SR-1", "to": ["SR-1"], "match": "exact"},
                        {"rule-id": "2002-SR-2", "to": ["SR-2"], "match": "normalized"},
                        {"rule-id": "2002-SR-3", "to": ["SR-9", "SR-10"], "match": "exact"}]
       and got["unpaired"] == ["2002-GR-1", "2002-GR-2"]
       and got["counts"] == {"rules": 5, "paired": 3, "exact": 2, "normalized": 1, "ambiguous": 1, "unpaired": 2},
       "the candidate pairing matches construct, kind and words only: typography is no difference, a changed word, "
       "another kind or another construct is no candidate, and two matches are both listed")
    ok(pairing_text("1\\) a’s  “X” — b…\n  c. d") == "1) a's \"X\" - b... c) d"
       and all(pairing_text(a) != pairing_text(b) for a, b in (
           ('" {character-1} ... "', '" [character-1] ... "'), ("<u>MOVE</u> x", "MOVE x"), ("A | B", "A B"),
           ("x shall be", "x may be"), ("x shall be", "x SHALL be"), ("NOT x", "x"), ("31 digits", "36 digits"),
           ("a ... b", "a b"), ("A & B", "A B"), ("a &amp b", "a & b"), ("a\\b", "ab"))),
       "the pairing erases typography only (an escape, typographic quotes, dashes and ellipsis glyph, an item's "
       "delimiter, white space) and never a bracket, a brace, a bar, an ellipsis, an underline, a word, a case or a "
       "number (branch review R1-3: 2002's braces against 2023's brackets are no pair)")
    ok(pairing_text("the symbol 'S'\\ — a numeric item\\\n— an alphanumeric\\\n&emsp;group item\\")
       == pairing_text("the symbol 'S' — a numeric item — an alphanumeric group item")
       and pairing_text("IS &lt; x &#60; y &#x3C;") == pairing_text("IS < x < y <"),
       "the transcription's markup is typography: a Markdown hard break is a line break and a character entity is its "
       "character (the merge of PB5268, whose split dash lists end each item in a hard break)")
    class Unit(NamedTuple):
        """A planted unit: text_units.Unit's fields `unit_candidates` reads (its digest planted as its words)."""
        label: str
        shape: str
        text: str
        digest: str

    def unit(label: str, text: str, shape: str = "paragraph") -> Unit:
        return Unit(label, shape, text, text)
    older_units = {"9.1.15": [unit("p1", "Locks are held \u2014 until closed."), unit("p2", "Same."), unit("p3", "Same."),
                              unit("p4", "Only in 2002.")],
                   "14.4": [unit("T13.1", "MOVE | ON SIZE ERROR", "table-row"), unit("p1", "MOVE | ON SIZE ERROR")]}
    newer_units = {"9.1.16": [unit("p1", "Locks are held - until closed."), unit("p2", "Same.")],
                   "9.1.17": [unit("p1", "Same.")], "14.5.1": [unit("T12.4", "MOVE | ON SIZE ERROR", "table-row")]}
    newer_blocks = {"_comment": "planted", "9.1.16": {"units": [
        {"unit": "p1", "digest": "Locks are held - until closed.", "order": 0, "disposition": "GR"}]}}
    got = unit_candidates(older_units, newer_units, newer_blocks)
    ok([(p["clause"], p["unit"], p["order"], [(h["clause"], h["unit"], h["disposition"]) for h in p["candidates"]])
        for p in got["units"]]
       == [("9.1.15", "p1", 0, [("9.1.16", "p1", "GR")]),
           ("9.1.15", "p2", 0, [("9.1.16", "p2", "pending"), ("9.1.17", "p1", "pending")]),
           ("9.1.15", "p3", 1, [("9.1.16", "p2", "pending"), ("9.1.17", "p1", "pending")]),
           ("14.4", "T13.1", 0, [("14.5.1", "T12.4", "pending")])]
       and got["counts"] == {"units": 6, "paired": 4, "decided": 1, "ambiguous": 2},
       "a unit's candidate is the next edition's unit of the same shape and words, typography erased, in any clause, with "
       "its disposition (pending when undecided); a unit of other words or another shape has none (decision PB6779)")
    print(f"=== LINEAGE SELF-TEST: {'PASS' if not fails else 'FAIL - ' + str(len(fails))} ===")
    return 1 if fails else 0


# -- the candidate pairing: where the adjudication of an edition's change records starts ----------------------------------

#: WHAT THE PAIRING'S NORMALIZATION MAY ERASE, and nothing else: typography. A
#: Markdown escape (`1\)`), a typographic quote or dash (’ “ ” — –, read as ' " -), the ellipsis glyph (… read as ...),
#: the delimiter of a list item's number or letter (`1.` and `1)`, `a.` and `a)`) and the runs of white space a line wrap
#: leaves. It may NEVER erase a bracket, a brace, a choice bar, an ellipsis, an underline (`<u>`), a word, a letter's
#: case, a number or any other character: the review found `cite.norm`, which keeps words only, pairing 2002's
#: "{character-1} ..." (at least one character) with 2023's "[character-1] ..." (the zero-length literal), a change of
#: meaning, so a general format's notation is part of the key like every other character.
#: THE TRANSCRIPTION'S OWN MARKUP IS TYPOGRAPHY TOO: a Markdown hard break (a
#: backslash that ends a line, `'S'\` before the next dash item) is a line break, and a character entity (`&emsp;`, the
#: indent of a dash item's wrapped line; `&lt;`) is that character's spelling. split 2002's run-on dash lists into
#: one item per line, each ending in a hard break, and 2002-SR-13.16.50.2-1 and 2002-GR-14.1.3-10 lost the exact 2023
#: pairs whose words they still share; the 2023 transcription spells the same lists with no hard break.
_TYPOGRAPHY = str.maketrans({"\u2018": "'", "\u2019": "'", "\u201a": "'", "\u201b": "'", "\u201c": '"', "\u201d": '"',
                             "\u201e": '"', "\u2013": "-", "\u2014": "-", "\u2012": "-", "\u2015": "-", "\u2212": "-",
                             "\u2010": "-", "\u2011": "-"})
_HARD_BREAK = re.compile(r"\\(?=\s|$)")
_ESCAPE = re.compile(r"\\(?=[^\w\s])")
_ENTITY = re.compile(r"&(?:#[0-9]+|#[xX][0-9a-fA-F]+|[A-Za-z][A-Za-z0-9]*);")
_ITEM_DELIMITER = re.compile(r"(?:(?<=^)|(?<=\s))(\d+|[a-z])[.)](?=\s)")


def pairing_text(text: str) -> str:
    """`text` with its typography erased and nothing else (see `_TYPOGRAPHY`): the text a `normalized` pair shares."""
    t = _ESCAPE.sub("", _HARD_BREAK.sub(" ", text))
    t = _ENTITY.sub(lambda m: html.unescape(m.group()), t).translate(_TYPOGRAPHY).replace("\u2026", "...")
    return re.sub(r"\s+", " ", _ITEM_DELIMITER.sub(r"\1)", t)).strip()


def candidate_key(rule: dict[str, Any]) -> tuple[str, str, str]:
    """What a candidate pairing compares: the rule's construct (its catalog `subject`, the clause title its rules rule,
    in either case), its kind (the rule block's title: Syntax rules, General rules, ...) and its text with its typography
    erased (`pairing_text`)."""
    return rule["subject"].strip().lower(), rule["kind"], pairing_text(rule["text"])


def candidates(older: Iterable[dict[str, Any]], newer: Iterable[dict[str, Any]]) -> dict[str, Any]:
    """THE CANDIDATE PAIRING of each rule of `older` (an edition's catalog rules) with the rules of `newer` (the next
    linked held edition's) whose construct, kind and words are the same (`candidate_key`): `exact` when the text is
    identical, `normalized` when only its typography differs. NO JUDGMENT: a rule whose words changed at all is unpaired,
    a rule two newer rules match lists both (`ambiguous`), and no change record is written. It is where the adjudication
    of the older edition's records starts (DESIGN-spec-conformance-review.md section 10.2), never a verdict."""
    by_key: dict[tuple[str, str, str], list[dict[str, Any]]] = {}
    for r in newer:
        by_key.setdefault(candidate_key(r), []).append(r)
    pairs, unpaired = [], []
    for r in older:
        hits = by_key.get(candidate_key(r), [])
        if not hits:
            unpaired.append(r["id"])
            continue
        pairs.append({"rule-id": r["id"], "to": [h["id"] for h in hits],
                      "match": "exact" if all(h["text"] == r["text"] for h in hits) else "normalized"})
    counts = {"rules": len(pairs) + len(unpaired), "paired": len(pairs),
              "exact": sum(p["match"] == "exact" for p in pairs),
              "normalized": sum(p["match"] == "normalized" for p in pairs),
              "ambiguous": sum(len(p["to"]) > 1 for p in pairs), "unpaired": len(unpaired)}
    return {"counts": counts, "pairs": pairs, "unpaired": unpaired}


def unit_candidates(older: dict[str, list], newer: dict[str, list], newer_blocks: dict[str, dict]) -> dict[str, Any]:
    """THE CANDIDATE OF A UNIT OF UNNUMBERED TEXT: each unit of `older`
    (an edition's units by clause, text_units.Unit) whose shape and words, typography erased (`pairing_text`), are a unit's
    of `newer` (the next held edition's units by clause), with that unit's clause, label and disposition in `newer_blocks`
    (the newer edition's `paragraph-blocks`; `pending` when it has none yet). NO JUDGMENT, as `candidates`: a candidate is
    where the older unit's adjudication starts, decided like any disposition, its refuter record included ("2002 spec
    covers 2002 rules", owner). It is DERIVED when the older edition's dispositions are dispatched and never
    stored in its manifest, since the newer edition's dispositions move while they are adjudicated (decision PB6779):
    `extract_rule_catalog.py --unit-candidates <year>` reads the units and writes it (this module reads no unit itself, so
    the conformance generator, which imports it, reaches no catalog reader)."""
    decided: dict[str, dict[tuple[str, int], str]] = {
        clause: {(e.get("digest"), e.get("order", 0)): e.get("disposition") for e in info.get("units", [])}
        for clause, info in newer_blocks.items() if not clause.startswith("_")}
    by_words: dict[tuple[str, str], list[dict[str, Any]]] = {}
    for clause, units in newer.items():
        seen: dict[str, int] = {}
        for u in units:
            order = seen.get(u.digest, 0)
            seen[u.digest] = order + 1
            by_words.setdefault((u.shape, pairing_text(u.text)), []).append(
                {"clause": clause, "unit": u.label,
                 "disposition": decided.get(clause, {}).get((u.digest, order), "pending")})
    out, units = [], 0
    for clause, of_clause in older.items():
        seen = {}
        for u in of_clause:
            order = seen.get(u.digest, 0)
            seen[u.digest] = order + 1
            units += 1
            if hits := by_words.get((u.shape, pairing_text(u.text))):
                out.append({"clause": clause, "unit": u.label, "digest": u.digest, "order": order, "candidates": hits})
    counts = {"units": units, "paired": len(out),
              "decided": sum(any(h["disposition"] != "pending" for h in p["candidates"]) for p in out),
              "ambiguous": sum(len(p["candidates"]) > 1 for p in out)}
    return {"counts": counts, "units": out}


def candidates_path(year: int) -> pathlib.Path:
    return inventory_schema.REPO / "docs" / "rearchitecture" / f"spec-lineage-candidates-{year}.json"


def candidates_document(year: int) -> dict[str, Any]:
    """The candidate pairing of the held edition `year` with its next linked held edition, as committed."""
    ed = edition(year)
    if ed.next_held is None:
        raise SystemExit(f"--candidates: {year} is the newest held edition; its rules carry into no later one")
    found = candidates(ed.rules(), edition(ed.next_held).rules())
    return {"_comment": [
        f"THE CANDIDATE PAIRING of each {year} rule with the {ed.next_held} rules of the same construct, kind and words",
        "(lineage.candidates, kb/Work PB5256): `exact` text, or `normalized` (lineage.pairing_text: typography erased). No judgment and no",
        "verdict: a rule whose words changed is unpaired, two matches are both listed, and nothing here is a change record.",
        f"The adjudication of the {year} change records (record_verdicts.py --edition {year}) starts from it.",
        f"Regenerate: python scripts/spec/lineage.py --candidates {year}; --check fails when it is stale."],
        "edition": year, "next": ed.next_held, "bridge": ed.bridged, **found}


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description="The rule lineage across editions (kb/Work PB4991). The audit's kept change "
                                             "records are written by audit_batch.py change-batch.")
    ap.add_argument("--self-test", action="store_true")
    ap.add_argument("--candidates", type=int, nargs="?", const=0, metavar="YEAR",
                    help="write the candidate pairing of the held edition YEAR's rules with its next linked edition's; "
                         "with no YEAR, of every older held edition (inventory_schema.HELD): the gate's LINEAGE "
                         "CANDIDATES audit, so a newly held edition needs no new audit line")
    ap.add_argument("--check", action="store_true", help="with --candidates: fail when the committed pairing is stale")
    a = ap.parse_args(argv)
    if a.self_test:
        return self_test()
    if a.candidates is not None:
        years = [a.candidates] if a.candidates else [y for y in inventory_schema.HELD if not edition(y).newest]
        stale = []
        for year in years:
            doc, path = candidates_document(year), candidates_path(year)
            print(f"{year} -> {doc['next']}: " + ", ".join(f"{k} {v}" for k, v in doc["counts"].items()))
            text = json.dumps(doc, indent=1, ensure_ascii=False) + "\n"
            if a.check:
                if not path.exists() or path.read_text(encoding="utf-8") != text:
                    stale.append(year)
                print(f"{'⛔ STALE' if year in stale else '✓ current'}: {path.relative_to(inventory_schema.REPO)}")
                continue
            path.write_text(text, encoding="utf-8", newline="\n")
            print(f"wrote {path.relative_to(inventory_schema.REPO)}")
        if a.check:
            print(f"=== LINEAGE CANDIDATES: {'GREEN' if not stale else f'RED (stale: {stale}; regenerate: lineage.py --candidates)'} ===")
        return 1 if stale else 0
    ap.print_help()
    return 2


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
