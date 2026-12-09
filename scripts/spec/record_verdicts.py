#!/usr/bin/env python3
"""Record a batch of Phase-B conformance verdicts into the traceability inventory.

THE PROBLEM THIS SOLVES. Each edition's inventory is a view: its catalog joined with its store of adjudications
(`inventory_view.py`, DESIGN-spec-conformance-review.md section 4). This is the ONE writer of a store: hand-editing
the files loses a batch the first time two of them overlap, and offers no point at which anything is checked.

So verdicts are never written by hand. A reviewer (or a Phase-B agent) emits a BATCH FILE; this merges it into the
view's rows and writes each adjudicated rule's store record (`inventory_store.record_of`: its rule, the digest of the
text it was decided against, and the adjudicated fields that say something; no catalog field and no state).

    python scripts/spec/record_verdicts.py <batch.json> [<batch.json> ...]
    python scripts/spec/record_verdicts.py --dry-run <batch.json>     # validate + report, write nothing
    python scripts/spec/record_verdicts.py --edition 1985 <batch.json> # an older edition's change records (kb/Work PB4993)

The view refuses a store record decided against text the catalog no longer has (`rule-digest`, kb/Work PB698); so does
this writer, except for a rule the batch re-adjudicates (a record with a verdict or a change record), whose new record
carries the digest of the text it is decided against now.

A batch file is a JSON list of records, or an object with a "records" list (and optionally a "batch" label):

    {"batch": "phase-b-15.7-abs",
     "records": [
       {"rule-id": "AR-15.7-1",
        "verdict": "CONFORMS",
        "code-location": "src/WiseOwl.Cobol.Compiler/Binder/Intrinsics/IntrinsicSignatures.cs#Abs",
        "test-ref": "conformance:cases/15.7-ABS/intrinsic_abs; unit:IntrinsicArgumentRuleTests.Abs_RejectsAlphanumeric",
        "editions": "85,2002,2014,2023",
        "notes": ""}]}

WITNESSES MERGE; STATEMENTS ARE RESTATED (kb/Work PB959). `code-location` and `test-ref` are SETS of witnesses
(`inventory_schema.WITNESS_FIELDS`): a record's values are UNIONED with the row's, in the row's order, so a batch
that names one new witness adds it and a batch that omits the field keeps what the row had. Every other field —
`verdict`, `editions`, `notes`, `derivation` — is one statement (`inventory_schema.STATEMENT_FIELDS`): a record
that NAMES it restates it, and a record that omits it leaves it as the row has it (kb/Work PB3795, PB3375: until
then an omitted `notes` was written as empty, and four landings erased 25 rows' forensic prose that way). A
statement never goes from saying something to saying nothing (`statement_losses`; writing the field empty over a
non-empty one is refused, except a `derivation` the row can no longer stand on: a record that gives a derivation-
closed rule a non-resolving verdict writes `"derivation": ""` to withdraw it), and a record that changes the verdict must restate `notes`, whose prose argues the old
verdict. Until PB959 both witness fields were overwritten too, and a batch that re-typed two of five witnesses
deleted the other three with nothing anywhere able to see it. A witness now leaves a row only by an explicit
RETIREMENT:

       {"rule-id": "...", ..., "retire-witnesses": "<ref>; <ref>", "retire-reason": "<why each no longer witnesses>"}

Each retired ref must be on the row today and must not be re-named by the same record; the writer drops it and
appends `retired-witness: <ref> (<reason>)` to the row's `notes`, which is what lets
`audit_witness_loss.py --check` tell a deliberate retirement from a silent loss after the batch file is gone. A
retirement is printed apart from `rows changed`, and a write that would lose a witness any OTHER way is refused.
A retirement also obliges the row's PROSE (kb/Work PB762): the mark is history and the prose is the present, so a
record that retires a symbol the row's notes (before the first mark) still name, and the row no longer cites
anywhere else, is refused until it rewrites that sentence; a witness-only record restates nothing, so it can retire
only a symbol the prose does not name (`inventory_schema.retired_symbols_left_in_prose`).

A WITNESS-ONLY record — `{"rule-id": "...", "test-ref": "..."}`, with no verdict and no statement field — adds
witnesses to a row that is already adjudicated and restates nothing, so it is safe to re-apply on a merged tree
after another batch has re-adjudicated the same row (a full record there would silently revert it). On an older
edition's row, the change record is an adjudication too: a CHANGED or REMOVED rule takes its witness before its verdict
(the conformance test `place_witnesses.py` placed; CONFORMS still owes the code read, kb/Work PB4995).

A WITHDRAWAL — `{"rule-id": "...", "withdraw": "<why>"}` — takes out of the store a record the view refuses because
its rule is gone (an amendment deleted it) or moved (its id now names another rule, or no rule): a renumbered rule's
adjudication moves as a record on its new id plus the withdrawal of the old one (kb/Work PB5045). A record the view
accepts is never withdrawn, and a withdrawn id takes no other record in the same run.

A MOVE — `{"rule-id": "<new id>", "move-from": "<old id>"}` — and a SPLIT — `{"rule-id": "<parent>", "split":
{"old-text", "carved", "rows", "recheck"}}` — are the two operations a regeneration of the catalog asks of the store
when it moves text under an id (kb/Work PB5449 item 6; decision PB5448 points 4 and 7). A move carries a record to the
id its unchanged text now has (the regeneration writes the move batch); a split checks that the parent's old text is
its text now plus the carved paragraphs, writes NO record for a carved row, and keeps the parent's record only through
an UPHELD recheck of the remaining text (re-stamping its digest), withdrawing it otherwise. Both re-point the older
editions' change records that name the ids (`next.to`, `next.digests`), sending to adjudication each whose `reason`
quotes carved text. Their rules are `rule_moves.py`'s. An applied batch that holds a split is copied, in the same
operation, to the edition's tracked moves and splits (`rule_moves.tracked_copies`, kb/Work PB6002), which the WITNESS LOSS
audit reads.

ALL-OR-NOTHING. Every record in every named batch is validated before ANY of them is merged, and the merge itself
writes through a temp file and an atomic replace. A batch that is half-right leaves the inventory untouched rather
than half-adjudicated — a partially applied batch is the worst outcome available here, because the rows that DID
land look exactly like reviewed work and nothing afterwards can tell them from it.

WHAT IS CHECKED HERE, AND WHAT IS NOT. This validates SHAPE only: the rule-id is real, the verdict is in the
vocabulary, the fields that verdict requires are present, the editions are in their one spelling, named and a
run through the newest edition (`Schema.editions_error`, kb/Work PB3172, PB3173), the syntax of each reference
parses, the register anchor the row's KIND computes is present, and no fragment on an `anchored-files` path is
outside that file's anchor space. A record may also carry a `derivation` — §1.1's signed alternative to a
spec-derived test, for a rule with no observable obligation (kb/Work PB386) — and every one of the six bounds the
owner set on it is checked HERE, by the same predicate `Schema.state_for` asks. All of that is decidable from the
record, the schema, and the registers the schema names.
Whether a `code-location` symbol still exists and whether a `test-ref` names a test that is really on disk
is checked by the C# battery gate `SpecTraceabilityInventoryDriftTests` — deliberately NOT here. That check has to
keep holding as the tree changes under an already-recorded row, so it belongs to something that runs every build,
and implementing it in both places would be exactly the duplication CLAUDE.md rule 5 forbids.
See `scripts/spec/inventory_schema.py` for the full division of labour.
"""
from __future__ import annotations

import argparse
import json
import pathlib
import sys
from collections import Counter

from inventory_schema import (NEWEST, RETIRED_WITNESS_MARK, WITNESS_FIELDS, Edition, edition, load_schema, prose_of,
                              dropped_sites_named_in_prose, resites, retired_symbols_left_in_prose, statement_losses, witness_losses, witness_shape_error)
from inventory_store import REPO, inventory_dir, read_store, record_of, write_store
import inventory_view  # noqa: E402  (THE view: the rows a batch is validated against and written from; kb/Work PB4992)
import lineage  # noqa: E402  (THE definition of an older edition's change record and its state; kb/Work PB4993)
import lineage_screen  # noqa: E402  (the flags a change record answers before it is written; kb/Work PB5597)
import lineage_reads  # noqa: E402  (the one predicate of a witness's reference format; kb/Work PB5754)
import rule_moves  # noqa: E402  (the MOVE and the SPLIT of an adjudicated row, and the chains that follow; kb/Work PB5449)
from inventory_schema import EDITIONS  # noqa: E402
sys.path.append(str(pathlib.Path(__file__).resolve().parents[1]))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402

#: The record-level CONTROL fields: they steer the write and are never stored on the row as themselves.
RETIRE, RETIRE_REASON = "retire-witnesses", "retire-reason"
CONTROL = (RETIRE, RETIRE_REASON)
#: A WITHDRAWAL, `{"rule-id": "<id>", "withdraw": "<why>"}`: a store record the view refuses because its rule is gone
#: or renumbered (kb/Work PB5045) leaves the store: the record of a rule the catalog no longer has (a rule an amendment
#: deleted, or one whose id changed), or the record a catalog id holds of OTHER text (its rule moved to another id and
#: the id now names a different rule, which stays unadjudicated until a record decides it). It names nothing else; a
#: renumbered rule's adjudication moves by a record on its NEW id restating it (decided against the text it has now), so
#: a move is that record plus the withdrawal of the old id.
WITHDRAW = "withdraw"


def withdrawal_errors(records: list[tuple[pathlib.Path, int, dict]], catalog: dict[str, str],
                      stored: set[str], drifted: set[str]) -> list[str]:
    """Every shape violation of the batch's withdrawals: one names only a rule-id and its reason, no other record of the
    batch names its rule, the store holds a record of it, and the view refuses that record (its rule is not in the
    catalog, or the record was decided against other text: a record the view accepts is re-adjudicated, never
    withdrawn)."""
    bad = []
    named = Counter(rec.get("rule-id", "") for _, _, rec in records)
    for path, i, rec in records:
        if WITHDRAW not in rec:
            continue
        where, rid = f"{path.name}[{i}]", rec.get("rule-id", "")
        if set(rec) != {"rule-id", WITHDRAW} or not isinstance(rec[WITHDRAW], str) or not rec[WITHDRAW].strip():
            bad.append(f"{where}: a withdrawal carries only its rule-id and a non-empty '{WITHDRAW}' reason")
        if named[rid] > 1:
            bad.append(f"{where}: '{rid}' is withdrawn and recorded in one run")
        if rid in catalog and rid in stored and rid not in drifted:
            bad.append(f"{where}: the view accepts the record of '{rid}': re-adjudicate it, a withdrawal is for a record "
                       f"whose rule is gone or moved")
        if rid not in stored:
            bad.append(f"{where}: the store holds no record of '{rid}': a withdrawal of nothing")
    return bad

# ⛔ THE PRINTED GATE CARRIES ITS OWN POPULATION GUARD (kb/Work PB751). This constant is never executed here —
# it is an instruction handed to a HUMAN — but the hazard travels with the text: vstest answers a filter that
# matches nothing with a PASSING run of zero tests, so if `SpecTraceabilityInventoryDriftTests` is renamed or
# partitioned, the operator who pastes this line sees a green that proves nothing about the rows just recorded.
# The guard is the same one the two regenerators and the CI legs call — one rule, one
# place — so the two lines below fail loudly instead. The run itself is SCRUBBED (kb/Work PB1718): a gate leg
# handshake or a VSTest*/RunSettingsFilePath variable left in the operator's shell would narrow it further.
GATE_FILTER = "FullyQualifiedName~SpecTraceabilityInventory"
GATE_PROJECT = "tests/WiseOwl.Cobol.Tests.RepoDrift"   # SpecTraceabilityInventoryDriftTests (kb/Work PB5230)
GATE = (f'python scripts/filter_population.py --filter "{GATE_FILTER}" --filtered {GATE_PROJECT} --allow-build\n'
        f'    python scripts/test_population.py scrubbed dotnet test {GATE_PROJECT} --filter "{GATE_FILTER}"')


def read_batch(path: pathlib.Path) -> list[dict]:
    raw = json.loads(path.read_text(encoding="utf-8"))
    if isinstance(raw, dict):
        raw = raw.get("records", [])
    if not isinstance(raw, list):
        raise SystemExit(f"{path}: expected a list of records, or an object with a 'records' list")
    return raw


def _sep(field: str, schema) -> str:
    return schema.code_location_sep if field == "code-location" else schema.test_ref_sep


def _list_hint(field: str, value: object, schema) -> str:
    """The string a record should have written where it wrote a JSON list — the field's own spelling, or nothing.

    `editions` is spelled by `Schema.spell_editions` (ascending, no spaces: kb/Work PB3172), so the hint is the
    value the validator will accept rather than the list's own order; a witness field joins on its separator.
    """
    if not isinstance(value, list):
        return ""
    items = [str(v) for v in value]
    if field == "editions":
        try:
            return f" — write it as \"{schema.spell_editions(items)}\""
        except ValueError as e:
            return f" — and {e}"
    if field in WITNESS_FIELDS:
        return f" — write it as \"{_sep(field, schema).join(items)}\""
    return ""


def is_witness_only(rec: dict, ed: Edition = NEWEST) -> bool:
    """A record that ADDS (or retires) witnesses on an already-adjudicated row and restates no statement of its edition
    (`ed`, 2023 by default).

    The shape a golden round and a history restore both need: "this test also witnesses that rule" is not a
    re-adjudication, and forcing it to restate the verdict, editions and notes is how a batch applied after
    another train's re-adjudication would silently REVERT it (the lander re-applies batches on a merged tree).
    """
    return not any(f in rec for f in ed.statements)


def is_row_fields_only(rec: dict, ed: Edition = NEWEST) -> bool:
    """Whether `rec` names its rule and row fields (the schema's `row-fields`, kb/Work PB4688) and nothing else: the one
    record a rule with no verdict may take short of an adjudication (`validate`, branch review R1-1 of PB4688)."""
    named = set(rec) - {"rule-id"}
    return bool(named) and named <= set(ed.row_fields)


def merged(row: dict, rec: dict, schema, ed: Edition = NEWEST) -> dict:
    """The adjudicated fields `row` carries after `rec` is applied — THE write rule, read by `validate` too.

    Witness fields: the row's witnesses minus the record's retirements, then the record's new ones, deduplicated in
    first-seen order — except that a record which CHANGES the verdict and SUPPLIES a code-location re-sites that
    field (`inventory_schema.resites`: the defect site a PARTIAL row names is not implementation evidence for the
    CONFORMS record that closes it). A record that omits a witness field keeps what the row had.

    Statement fields: the record's value when it NAMES the field, the row's when it does not (kb/Work PB3795,
    PB3375). An omission never changes a statement; only a field the record writes does, and writing one empty over
    something the row says is refused by `validate` (`inventory_schema.statement_losses`). Until PB3795 an absent
    field was written as empty, so a record that restated a verdict and forgot `notes` erased the row's forensic
    prose without a word. A retirement is appended to `notes` as `retired-witness: <ref> (<reason>)` — the durable
    mark `audit_witness_loss.py` reads.

    A WITNESS-ONLY record (`is_witness_only`: no verdict and no statement field) names no statement field, so every
    one keeps the row's value and the record can be applied on any tree, in any order, any number of times.
    """
    blank = ed.blank()
    retire = set(schema.split(rec.get(RETIRE, ""), schema.test_ref_sep))
    out = {f: (rec[f] if f in rec else row.get(f)) or blank[f] for f in ed.statements + ed.row_fields}
    for field in WITNESS_FIELDS:
        sep = _sep(field, schema)
        given = schema.split(rec.get(field, ""), sep)
        kept = [] if given and resites(field, row.get("verdict", "") or "", out["verdict"]) else \
            schema.split(row.get(field, "") or "", sep)
        refs = [r for r in kept if r not in retire] + given
        out[field] = sep.join(dict.fromkeys(refs))
    if retire:
        reason = rec.get(RETIRE_REASON, "").strip()
        marks = " ".join(f"{RETIRED_WITNESS_MARK} {r} ({reason})" for r in sorted(retire))
        out["notes"] = f"{out['notes']} {marks}".strip()
    return out


def _reference_errors(rec: dict, where: str, schema) -> list[str]:
    """Each reference the record NAMES, shape-checked by the one predicate the history replay also asks
    (`witness_shape_error`); the row's already-carried references are the battery gate's to re-check."""
    return [f"{where}: {err}" for field in WITNESS_FIELDS for ref in schema.split(rec.get(field, ""), _sep(field, schema))
            if (err := witness_shape_error(field, ref, schema))]


def _statement_loss_errors(row: dict, after: dict, schema, where: str, chain_closed: bool | None = None) -> list[str]:
    """Each statement the row says something in that the record would write empty (`statement_losses`, kb/Work PB3795);
    `chain_closed` is a chained row's chain (`lineage.chain_of`, kb/Work PB5822), None for a row with its own verdict."""
    return [f"{where}: '{loss.field}' would go from {loss.chars} characters to empty — the record writes it empty over "
            f"what the row says; leave the field out to keep it, or restate it"
            for loss in statement_losses(row, after, schema, chain_closed)]


def _derivation_errors(refusals: list, rec: dict, where: str, schema) -> list[str]:
    """The derivation predicate's refusals (`Derivation.refusals`, or `lineage.derivation_refusals` for an older
    edition's chained row), each with its stable code; a non-resolving verdict, or an open chain, names the way out when
    the record keeps the row's derivation by omitting the field."""
    out = []
    for refusal in refusals:
        hint = ""
        if refusal.code == "verdict-does-not-resolve" and schema.derivation.field not in rec:
            hint = (f"; the record omits '{schema.derivation.field}', which keeps the row's: write it "
                    f"empty to withdraw the derivation this verdict can no longer stand on")
        out.append(f"{where}: [{refusal.code}] {refusal.message}{hint}")
    return out


def validate(records: list[tuple[pathlib.Path, int, dict]], schema, catalog: dict[str, str],
             by_id: dict[str, dict], ed: Edition = NEWEST,
             targets: dict[str, dict] | None = None) -> list[str]:
    """Every shape violation across the whole set — reported together, never one at a time.

    Stopping at the first bad record would make a reviewer re-run this once per mistake, and a batch produced by a
    fan-out of agents tends to carry the SAME mistake in many rows: seeing all of them at once is what turns a
    twenty-round correction loop into one.

    `catalog` maps a rule-id to its catalog KIND, because two of the shape rules are per-kind: the computed
    register anchor a `kinds` entry obliges, and the anchor space a listed file's fragments must belong to. A
    batch record carries no `kind` of its own — the catalog owns it — so the lookup happens here rather than the
    record being trusted to restate it.
    """
    bad: list[str] = []
    seen: dict[str, str] = {}
    fields = ed.adjudicated

    for path, i, rec in records:
        where = f"{path.name}[{i}]"
        rid = rec.get("rule-id", "")
        if not rid:
            bad.append(f"{where}: no rule-id")
            continue
        if rid not in catalog:
            bad.append(f"{where}: rule-id '{rid}' is not in the catalog")
        if rid in seen and seen[rid] != where:
            bad.append(f"{where}: rule-id '{rid}' recorded twice in this run (also {seen[rid]})")
        seen.setdefault(rid, where)

        if unknown := set(rec) - {"rule-id", *fields, *CONTROL}:
            bad.append(f"{where}: unknown field(s) {sorted(unknown)} — a record of edition {ed.year} may set only "
                       f"{list(fields)} (plus the control fields {list(CONTROL)})")

        # ⛔ TYPE-CHECK BEFORE TOUCHING A FIELD. A batch file is UNTRUSTED input — it is written by an agent, or
        # by hand — and the first real batch to get this wrong supplied `editions` as a JSON LIST, which made the
        # validator itself throw an AttributeError. A validator that crashes on malformed input tells the author
        # nothing about what to fix and reports no other violation in the file; it must FAIL THE RECORD, not the
        # run. Checked here so every field access below is safe.
        if mistyped := sorted(f for f in (*fields, *CONTROL)
                              if f in rec and not isinstance(rec[f], dict if f == "next" else str)):
            for f in mistyped:
                bad.append(f"{where}: '{f}' is {type(rec[f]).__name__}, not "
                           f"{'an object' if f == 'next' else 'a string'}{_list_hint(f, rec[f], schema)}")
            continue

        row = by_id.get(rid, {})
        verdict = rec.get("verdict", "")
        # ⛔ AN OLDER EDITION'S CHANGE RECORD (kb/Work PB4993, lineage.py). A chained (KEPT) rule's verdict is its chain's,
        # so its record carries none of the schema's `next.verdict-fields` (its own-edition evidence, a `test-ref` or a
        # `derivation` of its own, aside: kb/Work PB5675, PB5822); every other check of an older row is the change
        # record's own (`next_errors`, the schema's `next`), asked of the row as it will be written.
        if "next" in fields:
            # ⛔ A WITNESS AT AN OLDER EDITION IS SOURCE TEXT OF THAT EDITION (kb/Work PB5754): each conformance-suite case
            # the record names is written in a reference format the edition defines, asked of the one predicate the
            # LINEAGE READS audit asks (lineage_reads.format_problem)
            bad += [f"{where}: {why}" for ref in schema.split(rec.get("test-ref", ""), schema.test_ref_sep)
                    if (why := lineage_reads.ref_format_problem(ref, ed))]
            after = {**row, **merged(row, rec, schema, ed)}
            for err in lineage.next_errors(after, ed, schema, targets or {}):
                bad.append(f"{where}: {err}")
            if lineage.chained(after, schema):
                # its own-edition evidence is a witness (kb/Work PB5675), each reference it names shape-checked as any
                # witness is (the LINEAGE READS audit checks it runs at the edition), or a derivation of its own (kb/Work
                # PB5822), judged by the one predicate the state rule asks, its chain standing for its verdict. A
                # statement it carried is never erased, by the same rule as any row's (`statement_losses`).
                bad += _reference_errors(rec, where, schema)
                bad += _statement_loss_errors(row, after, schema, where, lineage.chain_of(after, ed, schema, targets or {}))
                bad += _derivation_errors(lineage.derivation_refusals(after, ed, schema, targets or {}), rec, where, schema)
                continue
            if not verdict and not row.get("verdict"):
                if set(rec) <= {"rule-id", "next", "notes"}:
                    continue                    # a CHANGED or REMOVED record before its verdict is recorded
                if is_witness_only(rec, ed) and RETIRE not in rec and after.get("next"):
                    # the WITNESS of a CHANGED or REMOVED rule before its verdict is read (place_witnesses.py, kb/Work
                    # PB4995): its change record is the row's adjudication, and CONFORMS still owes the code read
                    bad += _reference_errors(rec, where, schema)
                    continue
        if is_witness_only(rec, ed):
            if not (rec.get("code-location") or rec.get("test-ref") or rec.get(RETIRE) or any(f in rec for f in ed.row_fields)):
                bad.append(f"{where}: no verdict and no witness — the record says nothing")
                continue
            verdict = row.get("verdict") or ""
            if not verdict and is_row_fields_only(rec, ed):
                # THE ROW FIELDS OF A RULE NOT YET ADJUDICATED (kb/Work PB4688, branch review R1-1): facts of the rule's
                # text, decided apart from its verdict, so a rule a regenerated catalog adds is given them before it is
                # adjudicated (`row_fields.py --batch`) and the view's row-field refusal of it is cured; the row stays a GAP.
                bad += [f"{where}: {why}" for why in schema.row_field_errors(catalog.get(rid, ""),
                                                                            {**row, **merged(row, rec, schema, ed)},
                                                                            ed.row_fields)]
                continue
            if not verdict:
                bad.append(f"{where}: a witness-only record (no verdict, no statement field) needs a row that "
                           f"is already adjudicated — '{rid}' has no verdict")
                continue
        elif not verdict:
            bad.append(f"{where}: no verdict")
            continue
        if verdict not in schema.verdicts:
            bad.append(f"{where}: verdict '{verdict}' is not in the vocabulary {sorted(schema.verdicts)}")
            continue

        # ⚖ The EVIDENCE rules below are asked of the row AS IT WILL BE WRITTEN (`merged`), not of the record: a
        # record that names only a new test-ref still leaves the row's code-locations in place (kb/Work PB959),
        # so requiring the record to restate them would be requiring the very re-typing that used to lose them.
        # The per-reference SYNTAX checks further down stay on the record's own values — those are its claims.
        after = merged(row, rec, schema, ed)
        # A record that names a row field leaves the rule's row fields whole (kb/Work PB4688): decided for its kind, legal.
        if any(f in rec for f in ed.row_fields):
            bad += [f"{where}: {why}" for why in schema.row_field_errors(catalog.get(rid, ""), {**row, **after}, ed.row_fields)]
        # ⛔ A STATEMENT IS NEVER ERASED, AND A RE-ADJUDICATION RESTATES ITS PROSE (kb/Work PB3795, PB3375). An
        # omitted statement field keeps the row's value (`merged`), so the only way left to blank one is to WRITE it
        # empty — `inventory_schema.statement_losses` is the one definition of that, which the auditor asks of the
        # diff as well. And a record that CHANGES the verdict while keeping `notes` would leave the old verdict's
        # reasoning standing under the new one (a PARTIAL row's defect prose under the CONFORMS that closes it), so
        # it must restate the prose, as it must re-site the code-location (`resites`).
        bad += _statement_loss_errors(row, {**row, **after}, schema, where)
        if (row.get("verdict") and verdict != row["verdict"] and "notes" not in rec
                and prose_of(row.get("notes", ""))):
            bad.append(f"{where}: verdict {row['verdict']} → {verdict} keeps the row's notes, which argue the old "
                       f"verdict — restate 'notes' (the prose of the new verdict)")
        retire =schema.split(rec.get(RETIRE, ""), schema.test_ref_sep)
        if retire and not rec.get(RETIRE_REASON, "").strip():
            bad.append(f"{where}: '{RETIRE}' needs a '{RETIRE_REASON}' — a retired witness is evidence removed, "
                       f"and the row's notes must say why")
        if rec.get(RETIRE_REASON) and not retire:
            bad.append(f"{where}: '{RETIRE_REASON}' without '{RETIRE}' retires nothing")
        carried = {f: schema.split(row.get(f, "") or "", _sep(f, schema)) for f in WITNESS_FIELDS}
        for ref in retire:
            if not any(ref in refs for refs in carried.values()):
                bad.append(f"{where}: retire-witnesses '{ref}' is not on the row — a retirement of nothing is a "
                           f"typo that would read as work done")
            if any(ref in schema.split(rec.get(f, ""), _sep(f, schema)) for f in WITNESS_FIELDS):
                bad.append(f"{where}: '{ref}' is both retired and named as a witness by the same record")
        # ⛔ A RETIREMENT OBLIGES THE PROSE (kb/Work PB762). PB338 renamed `ReadLockGovern`, re-pointed the
        # code-location and appended an erratum; the prose above it kept narrating the method and five rows
        # contradicted themselves for six weeks, because nothing asked the writer to look at what the notes SAY.
        # The shape rule is decidable from the record and the row: once a symbol is retired the PROSE may not name
        # it (`retired_symbols_left_in_prose`); the history of the retirement is its `retire-reason`, which the
        # writer files behind the retired-witness mark.
        for ref in retired_symbols_left_in_prose(after["notes"], retire,
                                                 schema.split(after["code-location"], _sep("code-location", schema))):
            bad.append(f"{where}: retiring '{ref}' leaves the row's notes naming '{ref.partition('#')[2]}' — the "
                       f"prose describes the code as it is now, so rewrite the sentence (restate `notes`, with the "
                       f"verdict and editions) and put the history in '{RETIRE_REASON}'")
        # ⛔ A RE-SITE KEEPS EVERY SITE THE PROSE STILL NAMES (kb/Work PB6066): `merged` replaces the code-location of a
        # re-adjudication with the record's, so the sites the record does not restate leave the field while the prose
        # above still sends the reader to them.
        for ref in dropped_sites_named_in_prose(schema.split(row.get("code-location", "") or "", _sep("code-location", schema)),
                                                schema.split(after["code-location"], _sep("code-location", schema)),
                                                after["notes"], retire):
            bad.append(f"{where}: the record leaves '{ref}' out of the code-location, and the row's notes still name "
                       f"'{ref.partition('#')[2]}' — list it again with the new site (the union), or rewrite the "
                       f"sentence (restate `notes`)")

        for field in schema.requires(verdict):
            if not after.get(field):
                bad.append(f"{where}: verdict {verdict} requires a non-empty '{field}'")

        # The one validator of the field (`Schema.editions_error`): the one spelling (kb/Work PB3172), never
        # empty and a run through the newest edition (kb/Work PB3173). Asked of the row AS WRITTEN, like the
        # evidence rules above: a witness-only record restates no editions and keeps the row's.
        if "editions" in fields and (err := schema.editions_error(after["editions"])):
            bad.append(f"{where}: {err}")

        bad += _reference_errors(rec, where, schema)

        # The row's KIND may oblige a COMPUTED register anchor (`kinds` in the schema). It is derived from the
        # rule-id rather than typed, so a mis-filed determination cannot be spelled — kb/Work A11's failure mode.
        # ⚠ Only a verdict that CLAIMS a determination owes it: `anchor_obliged` exempts the verdicts the kind
        # names in `anchor-exempt-verdicts` (a declined facility withdraws the A.1 item, so there is no §7 row).
        probe = {"rule-id": rid, "kind": catalog.get(rid, ""), "verdict": verdict,
                 "code-location": after["code-location"], "test-ref": after["test-ref"],
                 "derivation": after["derivation"]}
        anchor = schema.anchor_for(probe)
        if schema.anchor_obliged(probe) and anchor not in schema.locations(probe):
            bad.append(f"{where}: kind {catalog[rid]} requires the register anchor '{anchor}' among its "
                       f"code-location(s) — it is computed from the rule-id, never chosen")

        # ⛔ A DERIVATION IS THE OWNER'S ALTERNATIVE TO §1(c)'s TEST, AND IT IS CHECKED, NOT TRUSTED.
        # kb/Work PB386 (2026-09-03) admits an owner-signed determination in docs/CONFORMANCE.md §8 in place of
        # a spec-derived test-ref, for a rule that carries no observable obligation — and its second stated cost
        # is that the determination be CHECKABLE, "or the GAP metric becomes cheaper to move than the work it
        # stands for". The bounds live in ONE predicate (`Derivation.refusals`) that `Schema.state_for` also
        # asks, so the writer and the drift gate cannot come to read one rule differently (kb/Work PB315).
        if schema.derivation is not None:
            bad += _derivation_errors(schema.derivation.refusals(probe, schema), rec, where, schema)

    return bad


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("batches", nargs="+", type=pathlib.Path, help="one or more verdict batch files")
    ap.add_argument("--dry-run", action="store_true", help="validate and report; write nothing")
    ap.add_argument("--edition", type=int,
                    help="the held edition whose store the batch records into (default: the newest; kb/Work PB4993)")
    args = ap.parse_args()

    schema = load_schema()
    ed = NEWEST if args.edition is None else edition(args.edition)
    view = inventory_view.view(ed.year, schema)
    rows = view.rows
    by_id = {r["rule-id"]: r for r in rows}
    catalog = {r["rule-id"]: r["kind"] for r in rows}
    targets = {} if ed.newest else {r["rule-id"]: r for r in inventory_view.inventory(ed.next_held, schema)}

    records: list[tuple[pathlib.Path, int, dict]] = []
    for path in args.batches:
        if not path.exists():
            sys.exit(f"batch not found: {path}")
        records += [(path, i, rec) for i, rec in enumerate(read_batch(path))]

    if not records:
        print("no records in the named batch file(s) — nothing to do")
        return 0

    # The view's refusals stand, but for a rule this batch RE-ADJUDICATES (a verdict or a change record): its new record
    # is decided against the catalog's text as it is, and carries that text's digest (kb/Work PB698).
    readjudicated = {rec.get("rule-id") for _, _, rec in records if rec.get("verdict") or rec.get("next")}
    # A WITHDRAWAL answers the view's refusal of a record whose rule is gone or moved: the store keeps only the catalog's
    # rows, so the record of a rule the catalog no longer has goes when the store is written, and a catalog row whose
    # record was of other text is left unadjudicated.
    withdrawn = {rec["rule-id"]: rec[WITHDRAW] for _, _, rec in records if WITHDRAW in rec and "rule-id" in rec}
    drifted = {p.rule_id for p in view.problems if p.drifted}
    if bad := withdrawal_errors(records, catalog, set(read_store(inventory_dir(ed))), drifted):
        print(f"⛔ {len(bad)} withdrawal violation(s) — NOTHING was written:\n")
        for b in bad:
            print(f"   {b}")
        return 1
    # THE MOVES AND SPLITS (kb/Work PB5449 item 6, rule_moves.py): operations on records, checked against the catalog's
    # text and the store as it is, applied before the batch's adjudications; each answers the view's refusal of the ids
    # it names.
    ops = [rec for _, _, rec in records if rule_moves.structural(rec)]
    stored = read_store(inventory_dir(ed))
    texts = {r["id"]: r["text"] for r in ed.rules()}
    # Each applied batch that holds a move or a split is copied, in the same operation, to the edition's tracked moves
    # (kb/Work PB6002, PB6020): the WITNESS LOSS audit reads a split there, never a scratch file a hand step had to copy,
    # and each move names the read records that read its old id, which `lineage_reads.load` then reads under the new id.
    read_slices = {}
    if any(rule_moves.is_move(rec) for _, _, rec in records):
        for s in lineage_reads.load(ed.year, superseded=True):
            for rid in s.reads:
                read_slices.setdefault(rid, []).append(s.name)
    split_files, split_bad = rule_moves.tracked_copies(
        [(path, [rec for p, _, rec in records if p == path]) for path in args.batches], ed.year, REPO,
        lambda rid: read_slices.get(rid, []))
    if bad := rule_moves.errors(ops, texts, stored, {rec.get("rule-id", "") for _, _, rec in records
                                                     if not rule_moves.structural(rec)}) + split_bad:
        print(f"⛔ {len(bad)} move/split violation(s) — NOTHING was written:\n")
        for b in bad:
            print(f"   {b}")
        return 1
    row_decided = {rec["rule-id"] for _, _, rec in records if any(f in rec for f in ed.row_fields)}   # validated above
    inventory_view.refuse(ed.year, [p for p in view.problems if not (p.drifted and p.rule_id in readjudicated)
                                    and not (p.row_field and p.rule_id in row_decided)
                                    and p.rule_id not in withdrawn and p.rule_id not in rule_moves.answered(ops)])
    for rid in withdrawn.keys() & by_id.keys():
        by_id[rid].update(ed.blank())
        by_id[rid]["state"] = inventory_view.state_of(ed, by_id[rid], schema, targets)
    applied = rule_moves.apply(ops, by_id, stored, ed.adjudicated, ed.blank())
    for rid in applied.changed() & by_id.keys():
        by_id[rid]["state"] = inventory_view.state_of(ed, by_id[rid], schema, targets)
    records = [(path, i, rec) for path, i, rec in records if WITHDRAW not in rec and not rule_moves.structural(rec)]
    # THE WRITER STAMPS A CHANGE RECORD'S TARGETS (kb/Work PB5256, branch review R1-4): each `to` rule's `rule-digest` as
    # the next edition's view holds it now, the text the record is decided against, so a later change of the text under
    # that id marks the record STALE (`lineage.stale_targets`). A batch that supplies its own digests is checked, not
    # overwritten.
    for _, _, rec in records:
        nxt = rec.get("next")
        if isinstance(nxt, dict) and isinstance(nxt.get("to"), list) and "digests" not in nxt:
            nxt["digests"] = lineage.target_digests(nxt["to"], targets)

    if bad := validate(records, schema, catalog, by_id, ed, targets):
        print(f"⛔ {len(bad)} shape violation(s) — NOTHING was written:\n")
        for b in bad:
            print(f"   {b}")
        return 1
    # THE ONE RECORDING PATH ASKS THE LINEAGE SCREEN (kb/Work PB5597, branch review R2-1 of PB5589): a change record on a
    # pair the edition's screen flags answers each flag as it now reads, whoever wrote the batch, so every STORED record
    # answered its flags when it was written and a later flag on it is the screen's change, owed a re-read
    # (lineage_screen.owed_records), never a record that skipped the question.
    if not ed.newest and (bad := lineage_screen.unanswered(
            [rec for _, _, rec in records if isinstance(rec.get("next"), dict)], lineage_screen.committed(ed.year))):
        print(f"⛔ {len(bad)} change record(s) leave a flag of the lineage screen unanswered — NOTHING was written:\n")
        for b in bad:
            print(f"   {b}")
        return 1

    gap_before = sum(1 for r in rows if r["state"] == "GAP")
    changed, rewritten = 0, []
    verdicts: Counter[str] = Counter()
    closed: Counter[str] = Counter()
    untested: list[str] = []
    derived_closures: list[str] = []
    added: Counter[str] = Counter()
    retired, resited, lost = [], [], []
    for _, _, rec in records:
        row = by_id[rec["rule-id"]]
        had = row.get("verdict") or ""
        before = dict(row)
        row.update(merged(row, rec, schema, ed))
        row["state"] = inventory_view.state_of(ed, row, schema, targets)
        verdict = row["verdict"]   # a witness-only record carries none of its own
        if had and had != verdict:
            rewritten.append(f"{rec['rule-id']}: {had} → {verdict}")
        if any(row.get(k, "") != before.get(k, "") for k in ed.adjudicated):
            changed += 1
        # ⛔ THE WITNESS COUNT IS WATCHED, NOT ONLY THE FIELDS (kb/Work PB959): a narrowing and a widening both
        # increment `changed`, so it cannot be the number anyone reads to learn that evidence left a row.
        for loss in witness_losses(before, row, schema):
            (retired if loss.retired else resited if loss.resited else lost).append(loss)
        for f in WITNESS_FIELDS:
            added[f] += len(set(schema.split(row.get(f, ""), _sep(f, schema)))
                            - set(schema.split(before.get(f, "") or "", _sep(f, schema))))
        # A chained (KEPT) row of an older edition holds no verdict of its own: it is counted under its change record.
        # A rule given its row fields alone (`is_row_fields_only`) holds no verdict either, and is counted as that.
        verdicts[verdict or (f"next {row['next'].get('kind')}" if row.get("next") else "row fields only")] += 1
        if row["state"] == "OK":
            closed[verdict] += 1
            if row.get("derivation"):
                derived_closures.append(rec["rule-id"])
        elif verdict in schema.resolving:
            untested.append(rec["rule-id"])

    gap_after = sum(1 for r in rows if r["state"] == "GAP")

    # The merge rule makes an unexcused loss impossible by construction; this is the check that it stays so. A
    # write that would lose evidence any other way is refused whole, like a shape violation.
    if lost:
        print(f"⛔ {len(lost)} witness(es) would be LOST without a retirement — NOTHING was written:\n")
        for l in lost:
            print(f"   ⚠ NARROWED {l.rule_id} {l.field}: {l.ref}")
        return 1

    print(f"records        : {len(records)} across {len(args.batches)} batch file(s)")
    print(f"withdrawn      : {len(withdrawn)}")
    print(f"moved          : {len(applied.moved)}; split parents upheld {len(applied.upheld)}, opened "
          f"{len(applied.opened)}{': ' + ', '.join(applied.opened) if applied.opened else ''}")
    for rid, why in sorted(withdrawn.items()):
        print(f"    ⓘ WITHDRAWN {rid}: {why}")
    print(f"rows changed   : {changed}")
    print(f"witnesses      : +{added['test-ref']} test-ref, +{added['code-location']} code-location added; "
          f"{len(retired)} retired, {len(resited)} re-sited")
    for l in retired:
        print(f"    ⚠ RETIRED  {l.rule_id} {l.field}: {l.ref}")
    for l in resited:
        print(f"    ⓘ RE-SITED {l.rule_id} {l.field}: {l.ref}  (verdict changed; the record restates the site)")
    for v, n in sorted(verdicts.items(), key=lambda kv: -kv[1]):
        # Report what ACTUALLY closed, per verdict — not what the verdict is nominally capable of closing. A
        # resolving verdict still needs a SPEC-DERIVED covering test, so "CONFORMS n" and "n rows closed" are
        # different numbers, and printing the first as if it were the second is how a burn-down gets overstated.
        note = ""
        if v in schema.resolving:
            note = f" — {closed[v]} closed the GAP, {n - closed[v]} still test-needed"
        print(f"    {v:<24s} {n:5d}{note}")
    if untested:
        print(f"\n  ⓘ {len(untested)} CONFORMS-but-untested row(s) — verdict recorded, row still open until a"
              f" SPEC-DERIVED test covers it (a NIST golden or a *_MatchesLegacy differential does not):")
        for rid in untested[:10]:
            print(f"       {rid}")
    if derived_closures:
        # ⛔ REPORTED SEPARATELY BECAUSE IT IS A DIFFERENT KIND OF CLOSURE. These rows close on a signed
        # DERIVATION rather than on a test (kb/Work PB386), so a reader comparing the GAP delta against the
        # goldens that landed must be able to see which rows moved without one.
        print(f"\n  ⓘ {len(derived_closures)} row(s) closed on a signed DERIVATION rather than a test "
              f"(docs/CONFORMANCE.md {schema.derivation.heading.strip('# ')}):")
        for rid in derived_closures[:10]:
            print(f"       {rid}")
    if rewritten:
        print(f"\n  ⚠ {len(rewritten)} row(s) RE-ADJUDICATED — a prior verdict was replaced:")
        for r in rewritten[:10]:
            print(f"       {r}")
    print(f"\nGAP            : {gap_before} → {gap_after}  ({gap_before - gap_after:+d} closed of {len(rows)})")

    if args.dry_run:
        print("\n--dry-run: nothing written.")
        return 0

    store = inventory_dir(ed)
    changed = write_store([rec for r in rows if (rec := record_of(r, ed.adjudicated)) is not None], store)
    print(f"\nwrote {changed} store file(s) under {store.relative_to(REPO).as_posix()}/")
    for path, text in split_files.items():
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text, encoding="utf-8", newline="\n")
        print(f"wrote the tracked move/split batch {path.relative_to(REPO).as_posix()} (kb/Work PB6002, PB6020)")
    # THE CHAINS FOLLOW THE TEXT (decision PB5448 point 7): every older edition whose change records name this edition's
    # rules has a moved id renamed and a split parent's digest re-stamped, or the record sent to adjudication.
    for older in (e for e in EDITIONS if ops and e.held and e.next_held == ed.year):
        fresh, restamped, sent = rule_moves.older_restamps(read_store(inventory_dir(older)), ops, texts, applied)
        written = write_store(fresh.values(), inventory_dir(older))
        print(f"{older.year} change records: {len(restamped)} re-pointed or re-stamped, {len(sent)} quote carved text "
              f"and go to adjudication (STALE){': ' + ', '.join(sent) if sent else ''}; wrote {written} file(s)")
    print(f"⛔ NOW RUN THE GATE — it is what checks that these references actually resolve:\n    {GATE}")
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
