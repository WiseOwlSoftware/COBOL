#!/usr/bin/env python3
"""THE IMPORT OF ADJUDICATED DISPOSITIONS into a content-keyed manifest.

A disposition campaign writes, per slice of an edition's units of unnumbered
text, a READER's records (`<slice>.json`: one record per unit, keyed by clause, unit label, digest and order, its
disposition SR/GR/AR/RV/DOC, `restates` with `rules`, `not-a-rule` with `class`, or `pending` with a `repair` or a
`hold`) and an independent REFUTER's (`<slice>-refute.jsonl`, or `.json`: the attempt, `outcome` UPHELD or OVERTURNED,
an OVERTURNED one's `corrected` disposition). This is the ONE writer that turns those records into the manifest's
`paragraph-blocks` entries the RULE CATALOGS audit reads (`text_units.audit`) and commits the refuter records the
entries name (`refuted`, JSON lines in the tree), and that refutes the manifest's `not-rules` blocks the same way
(`text_units.block_refusals`). It decides nothing: every disposition it writes is a record's.

THE DISPOSITION OF A UNIT is its reader record's, the record of the LATEST slice in `--slices` holding its key winning
(a re-keyed or re-decided slice after the first), corrected by that slice's refuter: an OVERTURNED record's `corrected`
disposition wins ("SR", "GR", "restates <ids>", "not-a-rule <class>", "repair", "hold"). Refused, each a
failure of the run (nothing is written):
  - a record whose key is no unit of the tree, unless `--skip` lists it (a key a re-segmentation retired);
  - a `--skip` key that IS a unit of the tree (skipping it would hide a unit), or that no record holds;
  - a unit of the tree with no record and no STANDING entry (every unit is disposed, decision PB5448 point 3): a unit
    an earlier import decided keeps the manifest's entry, with the refuter record that import committed, unless a slice
    of this one holds its key (then the slice decides it again); a pending unit no slice holds is refused;
  - a `restates` naming an id that is neither a row of the committed catalog, nor a unit this import (or a standing
    entry) disposes a row of that kind, nor an item of a one-list `rules` block (`block_row_ids`): a reader may name a
    row minted in THE SAME import (85w-05's p170 restates 1985-GR-III.2-p173, a row of its own slice; 2002's 7.1 p1
    restates 2002-GR-7.1-1, an item of the block 7.1), and the import is where that id can first be verified;
  - a `restates` or `not-a-rule` whose deciding slice holds no UPHELD refuter record of its digest: an OVERTURNED
    record correcting a row to `restates` is itself refuted in a later slice, or the unit stays out of nothing;
  - two refuter records of one unit in one slice that disagree.
A `repair` or a `hold` leaves its unit pending (decided again on the repaired text or the corrected segmentation).

THE BLOCKS: a clause whose numbered list the manifest's
`blocks` declares is decided whole, `rules` (with its `kind`: one row kind, or `{"items": {"1": "GR", ...}}`), `not-rules`
or `units`. A slice's READER records of its blocks are `<slice>-blocks.json` (`{clause, disposition, kind?, reason, ...}`);
their refuter records sit in the slice's refuter file, keyed `unit` = the clause; `--blocks <slice>` is a slice of
refuter records alone, of the manifest's declared blocks (1985's 85b-01). The disposition is the latest reader record's,
corrected by its slice's refuter as a unit's is; a `not-rules` stands only on an UPHELD record. Every block a record
decides takes the BLOCK KEY, the `digest` the content-keyed scan reads its body under now (`manifest_units`; a record's
own `digest` is rewritten to it, the one it read kept as `digest_read`), and `refuted`, its record's file; an OVERTURNED
record that names no whole disposition makes the block `pending`, outside the count until its rows are decided
(`pending-clauses`). A run that decides blocks sets `not-rules-refuted`, so a `not-rules` block without its record is
refused from then on.

IDENTITY (`--carry <editions>`): a unit or a block with no disposition whose words (its digest) are a decided unit's or
block's of a named edition, in the same clause (`clause_identity`: never two clauses of one title alone), takes that
disposition, its entry naming the source as `same-as` (text_units.SAME_AS; a source that was itself carried passes on
the unit IT names, so every entry names the one that was decided by reading and holds the refuter's record), which the
dispositions audit re-checks (`text_units.same_as_refusal`). Taken only when every source of the same words agrees, and a
`restates` only when each rule it names has one row of the same words and kind in the same clause here. What is not taken,
an ambiguous pair among it, is printed with why, and is decided by reading. The blocks are carried first, since a block's
disposition decides which of its text is units.

A READING BEFORE ITS REFUTER (`--awaiting-refuter`): the readers' `restates` and `not-a-rule` records enter without a
refuter record, each with its reason as `why`, and the manifest says so (`extract_rule_catalog.AWAITING_REFUTER`); an
import without the option clears that switch, so an entry still without its record is refused from then on.

The committed refuter files are `<--into>/<slice>-refute.jsonl`, one record per line, a record's `unit` the unit's label
on the tree now (the label it was read under kept as `unit_read` when a re-segmentation relabelled it).

EVERY EDITION, ONE READING: the tree's units, the row id a unit takes and the content-keyed scan's
blocks come from `extract_rule_catalog.manifest_units(<edition>, ...)`: 1985's reader keyed as its manifest keys a
clause (`§1985:IV.1`), an ISO edition's units (`units_by_locator`, 2002's margin paragraphs placed) by the bare clause
number (`8.8.1.3.1.3`). The records key a unit the same way, and every edition's scan keeps the block key.

    python scripts/spec/import_dispositions.py --edition 1985 --records <dir> --slices 85u-01,...,85x-02 \\
        --skip <skip.json> --blocks 85b-01 [--write]
    python scripts/spec/import_dispositions.py --edition 1985 --records <dir> [--records <dir> ...] \\
        --slices 85w-01,...,85y-02 [--write]          # a later campaign: the earlier imports' entries stand
    python scripts/spec/import_dispositions.py --edition 2002 --records <dir> --slices 02u-01,...,02u-45 [--write]
    python scripts/spec/import_dispositions.py --edition 2014 --carry 2002,2023 [--write]   # identity (below)
    python scripts/spec/import_dispositions.py --edition 2014 --records <dir> --slices 14u-01 --awaiting-refuter [--write]
A slice is read from the first `--records` directory holding its `<slice>.json` (a later campaign's corrections are
refuted in a slice of their own, which may live in another directory).
    Its cases: scripts/selftests/spec/import_dispositions/test_import_dispositions.py
"""
from __future__ import annotations

import argparse
import dataclasses
import json
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import clause_identity  # noqa: E402  (is a clause of one edition the clause of another)
import text_units  # noqa: E402
sys.path.append(str(pathlib.Path(__file__).resolve().parents[1]))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402

REPO = pathlib.Path(__file__).resolve().parents[2]
#: The editions whose content-keyed manifest disposes units of unnumbered text (decision PB5448): every held edition.
EDITIONS = (1985, 2002, 2014, 2023)


def into(edition: int) -> str:
    """Where an edition's committed refuter records live: beside its content-keyed manifest."""
    return f"docs/rearchitecture/spec-dispositions-{edition}"

Key = tuple[str, str, int]   # (clause, digest, order): a unit's key on the tree (decision PB5448 point 3)


@dataclasses.dataclass
class Outcome:
    """What an import decides: the entries by clause and key, the refuter records to commit by slice, and the
    refusals (any one fails the run)."""
    entries: dict[str, dict[tuple[str, int], dict]]
    records: dict[str, list[dict]]
    refusals: list[str]
    standing: set[Key] = dataclasses.field(default_factory=set)   # the units whose earlier entry stands


def load(path: pathlib.Path) -> list[dict]:
    """The records of a slice file: a JSON array, or JSON lines (a refuter writes either)."""
    text = path.read_text(encoding="utf-8")
    try:
        data = json.loads(text)
        return data if isinstance(data, list) else [data]
    except json.JSONDecodeError:
        return [json.loads(ln) for ln in text.splitlines() if ln.strip()]


def corrected(rec: dict) -> dict:
    """The disposition an OVERTURNED refuter record's `corrected` field names, as entry fields."""
    c = str(rec.get("corrected", "")).strip()
    head, cls, _rules = text_units.spelled(c)
    if head in text_units.ROW_KINDS:
        return {"disposition": head}
    if head == text_units.RESTATES:
        return {"disposition": text_units.RESTATES, "rules": text_units.ROW_ID.findall(c)}
    if head == text_units.NOT_A_RULE:
        return {"disposition": text_units.NOT_A_RULE, "class": cls}
    if head in ("repair", "hold"):
        return {"disposition": text_units.PENDING, head: True}
    raise ValueError(f"an OVERTURNED record's correction {c!r} names no disposition")


def judged_fields(rec: dict, reader: dict | None) -> dict:
    """What an UPHELD refuter record of a `restates` or `not-a-rule` reading is committed with beside its own fields: the
    rule list or the class it upheld, the reader record's, when the record spells only the kind or none,
    so the dispositions audit can tell an entry edited after its refutation (`text_units.disposition_refusal`). A record
    whose kind is not its reader's judged something else and gains nothing."""
    read = (reader or {}).get("disposition")
    if rec.get("outcome") != text_units.UPHELD or read not in (text_units.RESTATES, text_units.NOT_A_RULE):
        return {}
    kind, cls, rules = text_units.judged(rec)
    if kind and kind != read:
        return {}
    out = {} if kind else {"disposition": read}
    if read == text_units.RESTATES and not rules:
        out["rules"] = list(reader.get("rules") or [])
    elif read == text_units.NOT_A_RULE and not cls:
        out["class"] = reader.get("class", "")
    return out


def decide(units: dict[str, list[tuple[str, str, int]]], slices: list[tuple[str, list[dict], list[dict]]],
           skip: list[dict], path_of, row_id=None, standing: dict[Key, dict] | None = None,
           catalog_ids: set[str] | None = None, awaiting: bool = False) -> Outcome:
    """THE IMPORT, pure: `units` is the tree's units by clause, each (label, digest, order); `slices` the campaign's
    slices in precedence order, each (name, reader records, refuter records); `skip` the keys never imported, each
    {clause, unit, digest, order, file}; `path_of(slice)` the committed refuter file's repository path; `row_id(kind,
    clause, label)` spells the edition's row id, which resolves a `restates` chain (`_resolve_chains`); `standing` the
    manifest's decided entries by key (an earlier import's: each stands for its unit when no slice holds the key);
    `catalog_ids` the committed catalog's row ids, against which (with the rows this import disposes) every `restates`
    id is verified (None: not verified). `awaiting` admits a `restates` or `not-a-rule` no refuter has judged yet, and
    gives every entry decided by reading its reader's reason as `why`."""
    out = Outcome({}, {}, [])
    standing = standing or {}
    label_of = {(c, d, o): lab for c, us in units.items() for lab, d, o in us}
    skipped = {(s["clause"], s["unit"], s["digest"], s["order"], s.get("file")) for s in skip}
    final: dict[Key, tuple[str, dict]] = {}
    refuted: dict[tuple[str, str, str], dict] = {}   # (slice, clause, digest) -> its last refuter record
    read: dict[tuple[str, str, str], dict] = {}      # (slice, clause, digest) -> the reader record its refuter judged
    held = set()
    for name, readers, refuters in slices:
        for r in readers:
            k = (r["clause"], r["digest"], r.get("order", 0))
            read[name, r["clause"], r["digest"]] = r
            if (r["clause"], r["unit"], r["digest"], r.get("order", 0), f"{name}.json") in skipped:
                # A skip hides no unit: one no other record decides is refused below as a unit with no record.
                held.add((r["clause"], r["unit"], r["digest"], r.get("order", 0), f"{name}.json"))
                continue
            if k not in label_of:
                out.refusals.append(f"{r['clause']} {r['unit']} ({name}): no unit of the tree has this key (digest "
                                    f"{r['digest']}, order {r.get('order', 0)}): a stale record, or skip it")
                continue
            final[k] = (name, r)
        for rec in refuters:
            k = (name, rec["clause"], rec["digest"])
            if (prev := refuted.get(k)) is not None and (prev["outcome"], prev.get("corrected")) != (
                    rec["outcome"], rec.get("corrected")):
                out.refusals.append(f"{rec['clause']} {rec['unit']} ({name}): two refuter records disagree")
            refuted[k] = rec
    out.refusals += [f"{c} {u} ({f}): a skip no record holds" for c, u, d, o, f in skipped - held]
    for clause, us in units.items():
        for label, dg, order in us:
            k = (clause, dg, order)
            if k not in final:
                if (kept := standing.get(k)) is not None and kept.get("disposition") != text_units.PENDING:
                    out.entries.setdefault(clause, {})[dg, order] = dict(kept)
                    out.standing.add(k)
                    continue
                out.refusals.append(f"{clause} {label}: a unit of the tree with no record (digest {dg})")
                continue
            name, r = final[k]
            rec = refuted.get((name, clause, dg))
            if r.get("repair") or r.get("hold"):
                e = {"disposition": text_units.PENDING}
            elif rec is not None and rec.get("outcome") == "OVERTURNED":
                try:
                    e = corrected(rec)
                except ValueError as why:
                    out.refusals.append(f"{clause} {label} ({name}): {why}")
                    continue
                e = {"disposition": text_units.PENDING} if e["disposition"] == text_units.PENDING else e
            else:
                e = {"disposition": r["disposition"]}
                if r["disposition"] == text_units.RESTATES:
                    e["rules"] = list(r.get("rules") or [])
                elif r["disposition"] == text_units.NOT_A_RULE:
                    e["class"] = r.get("class", "")
            if awaiting and rec is None and e["disposition"] != text_units.PENDING:
                if not (why := str(r.get("reason", "")).strip()):
                    out.refusals.append(f"{clause} {label} ({name}): a reading with no reason")
                    continue
                e["why"] = why
            elif e["disposition"] in (text_units.RESTATES, text_units.NOT_A_RULE) and (
                    rec is None or rec.get("outcome") != text_units.UPHELD):
                out.refusals.append(f"{clause} {label} ({name}): {e['disposition']} with no UPHELD refuter record of "
                                    f"digest {dg} in its slice"
                                    + (" (its record OVERTURNED it: refute the correction in a later slice)"
                                       if rec is not None else ""))
                continue
            entry = {"unit": label, "digest": dg, "order": order, **e}
            if rec is not None:
                entry["refuted"] = path_of(name)
            out.entries.setdefault(clause, {})[dg, order] = entry
    if row_id is not None:
        _resolve_chains(out, row_id, catalog_ids)
    for (name, clause, dg), rec in refuted.items():
        label = next((lab for (c, d, _o), lab in label_of.items() if c == clause and d == dg), None)
        if label is None:
            continue   # a record of a retired key: the slice file is committed whole only for live units
        row = {**rec, "unit": label, **judged_fields(rec, read.get((name, clause, dg)))}
        if label != rec["unit"]:
            row["unit_read"] = rec["unit"]
        out.records.setdefault(name, []).append(row)
    return out


def _resolve_chains(out: Outcome, row_id, catalog_ids: set[str] | None = None) -> None:
    """A `restates` naming the row of a unit this import disposes: when that unit is a row of the named kind, the id
    stands; when the unit is itself `restates`, its rules stand in its place (`restates` read transitively: the unit
    states the same requirement as one that states the same requirement as they do), the replaced id
    kept as `restated_via`; any other disposition of the named unit is refused. With `catalog_ids`, an id that is no
    unit's row here and no row of the catalog is refused: the rows the mint will make are exactly the catalog's and
    this import's, so a `restates` of a row of the same import is verified here, where its id first exists."""
    by_id = {row_id(k, clause, e["unit"]): (k, e) for clause, es in out.entries.items() for e in es.values()
             for k in text_units.ROW_KINDS}
    for clause, es in out.entries.items():
        for e in es.values():
            if e["disposition"] != text_units.RESTATES:
                continue
            rules, via = list(e["rules"]), []
            changed = True
            while changed:
                changed, nxt = False, []
                for r in rules:
                    kind, t = by_id.get(r, (None, None))
                    if t is None and catalog_ids is not None and r not in catalog_ids:
                        out.refusals.append(f"{clause} {e['unit']}: restates {r}, which is no row of the catalog "
                                            "and no unit this import disposes a row")
                        nxt.append(r)
                    elif t is None or t["disposition"] == kind:
                        nxt.append(r)
                    elif t["disposition"] == text_units.RESTATES and r not in via:
                        via.append(r)
                        nxt += [x for x in t["rules"] if x not in nxt]
                        changed = True
                    else:
                        out.refusals.append(f"{clause} {e['unit']}: restates {r}, whose unit is {t['disposition']}")
                        nxt.append(r)
                rules = nxt
            if via:
                e["rules"], e["restated_via"] = rules, via


#: The dispositions a content-keyed block takes (decision PB5448 point 3; the manifest's `blocks`): its numbered list
#: admitted whole as rows (`rules`, with its `kind`), kept out whole (`not-rules`, on an UPHELD refuter record), or its
#: whole text segmented into units each disposed in `paragraph-blocks` (`units`, text_units.UNITS).
BLOCK_DISPOSITIONS = ("rules", "not-rules", text_units.UNITS)
#: The row kinds a block's rules take (an implementor-documentation item is a unit's, never a block's).
BLOCK_KINDS = ("SR", "GR", "AR", "RV")


def is_block_record(rec: dict) -> bool:
    """Is refuter record `rec` a block's? A block's record names the block's clause as its `unit` (text_units.keyed_to);
    a unit's names the unit's label beside its clause."""
    return rec.get("clause", rec.get("unit")) == rec.get("unit")


def block_kind_refusal(kind, ordinals: int, lists: int = 1) -> str | None:
    """Why `kind`, a `rules` block's, is no kind the extraction can type its rules by (`extract_rule_catalog.rule_kind`'s
    shapes: one kind, `{"items": {"1": "GR", ...}}` naming every item of a ONE-list block, or `{"sublists": {"1": ...,
    ...}}` naming every list of a several-list block), or None. `ordinals` and `lists` are the content-keyed scan's
    measure of the block (0 when unmeasured, as for a sub-list's own map). An `items` map of a several-list block is
    refused: `rule_kind` reads it as the FIRST list's, so its items past that list would type no rule (§2002:8.3.1.1.1's
    reader numbered its five lists' 15 items on, and the extraction stopped on sub-list 2)."""
    if isinstance(kind, str):
        return None if kind in BLOCK_KINDS else f"kind {kind!r} is not one of {', '.join(BLOCK_KINDS)}"
    if not isinstance(kind, dict) or len(kind) != 1 or not {"items", "sublists"} >= kind.keys():
        return f"kind {kind!r} is neither one kind nor an `items` or `sublists` map"
    shape, of = next(iter(kind.items()))
    if why := next((w for k in of.values() if (w := block_kind_refusal(k, 0, 0))), None):
        return why
    if shape == "items" and lists > 1:
        return f"an items map of a block of {lists} lists: name each list's kind in a `sublists` map"
    if shape == "items" and ordinals and set(of) != {str(n) for n in range(1, ordinals + 1)}:
        return f"its items map names {', '.join(sorted(of, key=int))}, not the list's {ordinals} items"
    if shape == "sublists" and lists and set(of) != {str(n) for n in range(1, lists + 1)}:
        return f"its sublists map names {', '.join(sorted(of, key=int))}, not the block's {lists} lists"
    return None


def corrected_block(rec: dict) -> dict | None:
    """The block disposition an OVERTURNED refuter record's `corrected` names in full ("rules GR", "rules" beside the
    record's own `kind`, "not-rules", "units"), as manifest fields; None when it names none (a bare kind, "GR": the list
    holds rows still to decide, so the block is pending until they are)."""
    head, _, rest = str(rec.get("corrected", "")).strip().partition(" ")
    if head == "rules" and (kind := rec.get("kind") or rest.strip()):
        return {"disposition": "rules", "kind": kind}
    if head in ("not-rules", text_units.UNITS) and not rest.strip():
        return {"disposition": head}
    return None


def dispose_blocks(declared: dict[str, dict], measured: dict[str, dict],
                   slices: list[tuple[str, list[dict], list[dict]]], path_of, awaiting: bool = False
                   ) -> tuple[dict[str, dict], dict[str, list[dict]], list[str]]:
    """THE BLOCK DISPOSITIONS, every edition's, pure: the new
    `blocks` map, the block refuter records to commit by slice, and the refusals. `declared` is the manifest's `blocks`,
    `measured` the content-keyed scan's reading of each (clause => {..., digest}: THE BLOCK KEY), `slices` the
    campaign's in precedence order, each (name, its block reader records, its refuter records: a unit's are passed
    over), `path_of(slice)` the committed refuter file's repository path.

    A block's disposition is its latest reader record's, corrected by that slice's refuter (`corrected_block`); a block
    no reader record holds keeps its declared disposition, which a slice's refuter record still refutes (1985's
    `not-rules` blocks, slice 85b-01). Every block a record decides takes the `digest` its text has now (a record's
    own, when it read other text, kept as `digest_read`). Refused: a record of no block of the manifest; a block the
    scan does not measure; a `not-rules` with no UPHELD refuter record (one with a `refuted` record of an earlier run
    stands); a `rules` with no kind the extraction can type its rules by (`block_kind_refusal`); a pending block no
    record decides. An OVERTURNED record that names no whole disposition leaves its block pending, with the why.
    `awaiting` admits a `not-rules` no refuter has judged yet, on its reader's reason."""
    blocks = {c: dict(v) for c, v in declared.items()}
    refusals: list[str] = []
    final: dict[str, tuple[str, dict]] = {}
    refuted: dict[str, tuple[str, dict]] = {}      # clause -> (slice, its block's last refuter record)
    by_slice: dict[tuple[str, str], dict] = {}
    for name, readers, refuters in slices:
        for r in readers:
            if r["clause"] not in declared:
                refusals.append(f"{r['clause']} ({name}): a block record of no block of the manifest")
                continue
            final[r["clause"]] = (name, r)
        for rec in filter(is_block_record, refuters):
            if rec["unit"] not in declared:
                refusals.append(f"{rec['unit']} ({name}): a refuter record of no block of the manifest")
                continue
            refuted[rec["unit"]] = by_slice[name, rec["unit"]] = (name, rec)
    records: dict[str, list[dict]] = {}
    for clause, info in blocks.items():
        if clause.startswith("_"):
            continue
        name, r = final.get(clause, (None, None))
        # A reader record is refuted in its own slice; a declared disposition by any slice's record.
        at, rec = by_slice.get((name, clause), (name, None)) if r is not None else refuted.get(clause, (None, None))
        if r is None and rec is None:
            if info.get("disposition") == "pending":
                refusals.append(f"{clause}: a pending block no record decides")
            elif (info.get("disposition") == "not-rules" and not info.get("refuted") and not awaiting
                  and text_units.SAME_AS not in info):
                refusals.append(f"{clause}: a not-rules block with no refuter record")
            continue
        if (now := measured.get(clause, {}).get("digest")) is None:
            refusals.append(f"{clause}: a block the content-keyed scan does not measure")
            continue
        if rec is not None:
            records.setdefault(at, []).append(
                {**rec, "digest": now, **({"digest_read": rec["digest"]} if rec.get("digest") != now else {})})
        read = {k: v for k, v in (r or info).items() if k in ("disposition", "kind")}
        d = read if rec is None or rec.get("outcome") == text_units.UPHELD else corrected_block(rec)
        if d is None:
            info |= {"disposition": "pending", "digest": now, "refuted": path_of(at),
                     "why": f"PENDING (kb/Work PB5452): its {read.get('disposition')} disposition was OVERTURNED by "
                            f"its refuter ({rec.get('refuter')}, {rec.get('date')}), corrected to {rec.get('corrected')}"
                            f": {rec.get('reason', '')}"}
            continue
        if d.get("disposition") not in BLOCK_DISPOSITIONS:
            refusals.append(f"{clause}: disposition {d.get('disposition')!r} is not one of "
                            f"{', '.join(BLOCK_DISPOSITIONS)}")
            continue
        if d["disposition"] == "not-rules" and not (awaiting and rec is None) and (
                rec is None or rec.get("outcome") != text_units.UPHELD):
            refusals.append(f"{clause}: a not-rules block with no UPHELD refuter record"
                            + (" (its record OVERTURNED it: refute the correction in a later slice)" if rec else ""))
            continue
        if d["disposition"] == "rules" and (why := block_kind_refusal(d.get("kind"), info.get("ordinals", 0),
                                                                    info.get("lists", 1))):
            refusals.append(f"{clause}: rules refused: {why}")
            continue
        info.pop("kind", None)
        info.pop(text_units.SAME_AS, None)   # a record decided it now
        info |= d | {"digest": now} | ({"refuted": path_of(at)} if rec is not None else {})
        if r is not None:
            info["why"] = (f"{d['disposition'].upper()} (the disposition campaign's record, slice {name}"
                           + (f", its refuter {rec['outcome']}" if rec is not None else "") + f"): {r.get('reason', '')}")
    return blocks, records, refusals


def block_row_ids(blocks: dict[str, dict], measured: dict[str, dict], row_id) -> set[str]:
    """The row ids the `rules` blocks of `blocks` mint: item n of a one-list block is the row
    `row_id(<its kind>, clause, n)`, the id the extraction writes (`extract_rule_catalog.rule_kind`, `rule_id`), for n up
    to the scan's `ordinals`. A `restates` may name such a row as it may a unit's of the same import (`decide`'s
    `catalog_ids`): 7.1 p1 restates 2002-GR-7.1-1..3, the items of the block 7.1 the same import decides `rules`. A list
    of several sub-lists is left out: the scan does not measure each sub-list's length, so a row of one is not known
    here and a `restates` naming it is refused, never guessed."""
    import extract_rule_catalog as erc  # noqa: PLC0415
    ids: set[str] = set()
    for clause, info in blocks.items():
        m = measured.get(clause) or {}
        if clause.startswith("_") or info.get("disposition") != "rules" or m.get("lists") != 1:
            continue
        for n in range(1, int(m.get("ordinals") or 0) + 1):
            if (kind := erc.rule_kind(info["kind"], 1, n)) is not None:
                ids.add(row_id(kind, clause, str(n)))
    return ids


def clause_entries(clause: str, listed: list[dict], decided: dict[tuple[str, int], dict], skip: list[dict]) -> list[dict]:
    """A clause's `paragraph-blocks` entries as the import writes them: each entry the manifest `listed`, in its order,
    replaced by the entry `decided` gives its key (digest, order). An entry no unit of the tree has is dropped only
    when a `--skip` key names it: a unit a rules block this import admits takes into a rule's text (a table a rule
    prints, a list's closing tail: the 2002 mint's second pass) leaves the manifest with its record
    skipped; any other is a stale entry, and the import fails on it loudly rather than writing a manifest that keeps it."""
    retired = {(s["digest"], s.get("order", 0)) for s in skip if s["clause"] == clause}
    out = []
    for e in listed:
        key = (e["digest"], e.get("order", 0))
        if key in decided:
            out.append(decided[key])
        elif key not in retired:
            raise SystemExit(f"\u26d4 {clause} {e.get('unit')}: an entry of the manifest no unit of the tree has (digest "
                             f"{key[0]}, order {key[1]}) and no --skip key names: regenerate the catalog, or skip it")
    return out


def declared_with(declared: dict[str, dict], measured: dict[str, dict]) -> dict[str, dict]:
    """`declared` (a manifest's `blocks`) with every clause the content-keyed scan measures and it does not name entered
    `pending`: an edition's first import finds its blocks undeclared, and refuses each that no record decides."""
    return declared | {c: {k: v for k, v in m.items() if k != "digest"} | {"disposition": "pending", "digest": m["digest"]}
                       for c, m in measured.items() if c not in declared}


@dataclasses.dataclass
class Edition:
    """What the carry reads of one edition: its units by clause (each as `text_units.keyed` gives it), its content-keyed
    blocks as measured, its dispositions of both, its catalog rows by id and its clauses."""
    year: int
    units: dict[str, list]
    measured: dict[str, dict]
    blocks: dict[str, dict]
    decided: dict[str, dict[tuple[str, int], dict]]
    rows: dict[str, dict]
    clauses: clause_identity.Clauses

    def refusal(self, clause: str, other: Edition, theirs: str) -> str | None:
        """Why `theirs` of `other` is not this edition's `clause` (`clause_identity.refusal`), or None."""
        return clause_identity.refusal(self.clauses, clause, other.clauses, theirs)


def carry_blocks(new: Edition, sources: list[Edition]) -> tuple[dict[str, dict], list[str]]:
    """THE BLOCKS CARRIED BY IDENTITY, pure: `new`'s blocks with each pending one that has the words of a decided block of
    the same clause of `sources`, every such block agreeing, disposed as it is; and why each other pending one is not."""
    blocks, left = declared_with(new.blocks, new.measured), []
    for clause, info in blocks.items():
        if clause.startswith("_") or info.get("disposition") != text_units.PENDING:
            continue
        dg = new.measured[clause]["digest"]
        worded = [(s, c, s.blocks[c]) for s in sources for c, m in s.measured.items()
                  if m["digest"] == dg and s.blocks.get(c, {}).get("disposition") not in (None, text_units.PENDING)]
        other = [why for s, c, _b in worded if (why := new.refusal(clause, s, c))]
        found = [(s.year, c, b) for s, c, b in worded if new.refusal(clause, s, c) is None]
        said = {json.dumps([b["disposition"], b.get("kind")], sort_keys=True) for _y, _c, b in found}
        if len(said) != 1:
            left.append(f"{clause} '{info['title']}': " + ("; ".join(other) or "no decided block of the same words" if not found else
                                                           "the same words are disposed differently: " + "; ".join(
                f"§{y}:{c} {b['disposition']} {b.get('kind', '')}".strip() for y, c, b in found)))
            continue
        year, c, b = found[0]
        info |= {k: b[k] for k in ("disposition", "kind") if k in b} | {
            "digest": dg, text_units.SAME_AS: b.get(text_units.SAME_AS)
            or {"edition": year, "clause": c, "digest": dg}}
    return blocks, left


def _times(units: list, unit) -> int:
    """How many of a clause's `units` have the shape and words of `unit`."""
    return sum((x.shape, x.digest) == (unit.shape, unit.digest) for x in units)


def carry(new: Edition, sources: list[Edition], row_id) -> tuple[dict[str, dict[tuple[str, int], dict]], list[str]]:
    """THE UNITS CARRIED BY IDENTITY, pure: the entry of each pending unit of `new` that has the words and shape of a
    decided unit of the same clause of `sources` (every such unit agreeing), and why each other one that has those words
    is not. A `restates` maps each rule it names to `new`'s row of the same words and kind in the same clause, where the
    rows are the catalog's and the units this carry makes rows."""
    index: dict[tuple[str, str], list[tuple[Edition, str, int, dict]]] = {}
    for s in sources:
        for clause, us in s.units.items():
            for u, order in text_units.keyed(us):
                e = s.decided.get(clause, {}).get((u.digest, order))
                if e is not None and e["disposition"] != text_units.PENDING:
                    index.setdefault((u.shape, u.digest), []).append((s, clause, order, e))
    out: dict[str, dict[tuple[str, int], dict]] = {}
    left: list[str] = []
    restated: list[tuple[str, object, int, list]] = []
    rows = {i: (r["section"], r["kind"], text_units.digest(r["text"])) for i, r in new.rows.items()}

    def entry(u, order: int, s: Edition, clause: str, at: int, e: dict, **more) -> dict:
        return {"unit": u.label, "digest": u.digest, "order": order, "disposition": e["disposition"],
                **({"class": e["class"]} if e.get("class") else {}), **more,
                text_units.SAME_AS: e.get(text_units.SAME_AS)
                or {"edition": s.year, "clause": clause, "digest": u.digest, "order": at}}
    for clause, us in new.units.items():
        for u, order in text_units.keyed(us):
            if (kept := new.decided.get(clause, {}).get((u.digest, order))) and kept["disposition"] != text_units.PENDING:
                continue
            worded = [(f, new.refusal(clause, f[0], f[1])) for f in index.get((u.shape, u.digest), [])]
            found = [f for f, why in worded if why is None]
            if not found:
                # Words in a clause of another subject are another text's; a clause of this title is refused by name.
                mine = clause_identity.subject(new.clauses.titles, clause)
                left += dict.fromkeys(f"{clause} {u.label}: {why}" for f, why in worded
                                      if clause_identity.subject(f[0].clauses.titles, f[1]) == mine)
                continue
            here = _times(us, u)
            if uneven := [(s, c) for s, c, _o, _e in found if _times(s.units[c], u) != here]:
                left.append(f"{clause} {u.label} is ambiguous: the clause prints its words {here} time(s), "
                            + ", ".join(sorted({f"§{s.year}:{c} {_times(s.units[c], u)}" for s, c in uneven})))
                continue
            found = [f for f in found if f[2] == order]
            said = {(f[3]["disposition"], f[3].get("class")) for f in found}
            if len(said) != 1:
                left.append(f"{clause} {u.label}: the same words are disposed differently: "
                            + "; ".join(f"§{s.year}:{c} {e['disposition']}" for s, c, _o, e in found))
            elif found[0][3]["disposition"] == text_units.RESTATES:
                restated.append((clause, u, order, found))
            else:
                s, c, at, e = found[0]
                out.setdefault(clause, {})[u.digest, order] = entry(u, order, s, c, at, e)
                if e["disposition"] in text_units.ROW_KINDS:
                    rows[row_id(e["disposition"], clause, u.label)] = (clause, e["disposition"], u.digest)
    by_words: dict[tuple[str, str], list[tuple[str, str]]] = {}
    for i, (section, kind, dg) in rows.items():
        by_words.setdefault((kind, dg), []).append((i, section))
    for clause, u, order, found in restated:
        why = []
        for s, c, at, e in found:
            named, missing, several = [], [], []
            for rid in e["rules"]:
                r = s.rows[rid]
                same = [(i, sec) for i, sec in by_words.get((r["kind"], text_units.digest(r["text"])), [])
                        if new.refusal(sec, s, r["section"]) is None]
                named += [i for i, _ in same]
                missing += [] if same else [rid]
                several += [f"{rid} ({', '.join(i for i, _ in same)})"] if len(same) > 1 else []
            if not missing and not several:
                out.setdefault(clause, {})[u.digest, order] = entry(u, order, s, c, at, e, rules=named)
                break
            if missing:
                why.append(f"§{s.year}:{c} restates {', '.join(missing)}, whose words no rule of the same clause here has")
            if several:
                why.append(f"§{s.year}:{c} restates {'; '.join(several)}, ambiguous: several rules here have its words")
        else:
            left.append(f"{clause} {u.label}: " + "; ".join(why))
    return out, left


def read_edition(year: int) -> Edition:
    """`year` as the carry reads it: its text, its committed manifest and its committed catalog."""
    import extract_rule_catalog as erc  # noqa: PLC0415
    import spec_pdf  # noqa: PLC0415
    lines = spec_pdf.markdown(year).read_text(encoding="utf-8").splitlines()
    units, _row_id, measured = erc.manifest_units(year, lines)
    blocks, paragraph_blocks = erc.manifest_of(erc.ISO[year])
    rows = json.loads(erc.catalog_path(year).read_text(encoding="utf-8"))["rules"]
    return Edition(year, units, measured, blocks, text_units.decided(paragraph_blocks), {r["id"]: r for r in rows},
                   clause_identity.held(year))


def main_carry(year: int, sources: list[int], write: bool) -> int:
    """`--carry`: the blocks while any is pending, else the units (a block's disposition decides what is a unit)."""
    import extract_rule_catalog as erc  # noqa: PLC0415
    new, olds = read_edition(year), [read_edition(y) for y in sources]
    manifest = erc.UNHARVESTED_OF[year]
    raw = json.loads(manifest.read_text(encoding="utf-8"))
    waiting = [c for c, v in declared_with(new.blocks, new.measured).items() if v.get("disposition") == text_units.PENDING]
    if waiting:
        raw["blocks"], left = carry_blocks(new, olds)
        print(f"{len(waiting) - len(left)} of {len(waiting)} pending blocks carried by identity")
        print("   decide the rest by reading, import them, regenerate, then carry the units")
    else:
        entries, left = carry(new, olds, erc.ISO[year].rule_id)
        blocks = raw[erc.PARAGRAPH_BLOCKS]
        for clause, es in entries.items():
            blocks[clause]["units"] = clause_entries(clause, blocks[clause]["units"], {
                (e["digest"], e.get("order", 0)): e for e in blocks[clause]["units"]} | es, [])
        print(f"{sum(map(len, entries.values()))} units carried by identity; {text_units.pending(blocks)} still pending")
    for why in left:
        print(f"  not carried: {why}")
    if write:
        manifest.write_text(json.dumps(raw, indent=1, ensure_ascii=False) + "\n", encoding="utf-8", newline="\n")
        print(f"wrote {manifest.relative_to(REPO)}: regenerate the catalog")
    return 0


def _write_jsonl(path: pathlib.Path, records: list[dict]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in records), encoding="utf-8", newline="\n")


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--edition", type=int, required=True, choices=EDITIONS)
    ap.add_argument("--carry", help="the editions whose dispositions of the same words this edition takes (IDENTITY)")
    ap.add_argument("--awaiting-refuter", action="store_true",
                    help="import readings no refuter has judged yet, each with its reason (A READING BEFORE ITS REFUTER)")
    ap.add_argument("--records", type=pathlib.Path, action="append",
                    help="a campaign's records directory (repeatable: a slice is read from the first holding it)")
    ap.add_argument("--slices", help="the slices, comma-separated, in precedence order (later wins)")
    ap.add_argument("--skip", type=pathlib.Path, help="JSON list of the record keys never imported")
    ap.add_argument("--blocks", help="a slice of refuter records of the manifest's declared blocks alone (85b-01)")
    ap.add_argument("--write", action="store_true", help="write the manifest and the refuter files (else: report)")
    args = ap.parse_args()
    if args.carry:
        return main_carry(args.edition, [int(y) for y in args.carry.split(",")], args.write)
    if not args.records or not args.slices:
        ap.error("an import needs --records and --slices (or --carry)")
    import extract_rule_catalog as erc  # noqa: PLC0415
    import spec_pdf  # noqa: PLC0415
    lines = spec_pdf.markdown(args.edition).read_text(encoding="utf-8").splitlines()
    units, row_id, measured = erc.manifest_units(args.edition, lines)
    tree = {c: [(u.label, u.digest, o) for u, o in text_units.keyed(us)] for c, us in units.items()}
    slices: list[tuple[str, list[dict], list[dict]]] = []
    block_slices: list[tuple[str, list[dict], list[dict]]] = []
    for name in args.slices.split(","):
        home = next((d for d in args.records if (d / f"{name}.json").exists()), None)
        if home is None:
            sys.exit(f"slice {name}: no {name}.json in " + ", ".join(map(str, args.records)))
        reader = home / f"{name}.json"
        refs = [p for p in (home / f"{name}-refute.json", home / f"{name}-refute.jsonl") if p.exists()]
        seen, refuters = set(), []
        for p in refs:
            for r in load(p):
                if (sig := json.dumps(r, sort_keys=True)) not in seen:
                    seen.add(sig)
                    refuters.append(r)
        slices.append((name, load(reader), [r for r in refuters if not is_block_record(r)]))
        # The slice's block records (`<slice>-blocks.json`), refuted in its own refuter file (THE BLOCKS).
        blocks_file = home / f"{name}-blocks.json"
        block_slices.append((name, load(blocks_file) if blocks_file.exists() else [],
                             [r for r in refuters if is_block_record(r)]))
    if args.blocks:
        block_slices.append((args.blocks, [], load(args.records[0] / f"{args.blocks}-refute.jsonl")))
    skip = json.loads(args.skip.read_text(encoding="utf-8")) if args.skip else []
    home_of = into(args.edition)
    manifest = erc.UNHARVESTED_OF[args.edition]
    raw = json.loads(manifest.read_text(encoding="utf-8"))
    standing = {(c, e["digest"], e.get("order", 0)): e for c, es in text_units.entries_of(raw[erc.PARAGRAPH_BLOCKS]).items()
                for e in es}
    catalog_ids = {r["id"] for r in json.loads(erc.catalog_path(args.edition).read_text(encoding="utf-8"))["rules"]}

    def path_of(name: str) -> str:
        return f"{home_of}/{name}-refute.jsonl"
    # The blocks are decided first: a unit's `restates` may name a row a `rules` block of this import mints.
    block_records: dict[str, list[dict]] = {}
    refused: list[str] = []
    decides_blocks = any(readers or recs for _n, readers, recs in block_slices)
    if decides_blocks:
        raw["blocks"], block_records, refused = dispose_blocks(declared_with(raw["blocks"], measured), measured,
                                                               block_slices, path_of, args.awaiting_refuter)
    # Slices of block records alone decide the blocks; the units wait for the segmentation those blocks give.
    outcome = Outcome({}, {}, []) if not any(readers for _n, readers, _r in slices) else decide(
        tree, slices, skip, path_of, row_id, standing, catalog_ids | block_row_ids(raw["blocks"], measured, row_id), args.awaiting_refuter)
    outcome.refusals += refused
    counts: dict[str, int] = {}
    for clause, es in outcome.entries.items():
        for (dg, order), e in es.items():
            if (clause, dg, order) in outcome.standing:
                continue
            tag = e["disposition"] + (f" ({e['class']})" if e.get("class") else "")
            counts[tag] = counts.get(tag, 0) + 1
    print(f"{sum(len(es) for es in outcome.entries.values()) - len(outcome.standing)} units disposed "
          f"({len(outcome.standing)} earlier entries stand): "
          + ", ".join(f"{k} {v}" for k, v in sorted(counts.items())))
    tally: dict[str, int] = {}
    for clause, info in raw["blocks"].items():
        if not clause.startswith("_"):
            tally[info.get("disposition", "?")] = tally.get(info.get("disposition", "?"), 0) + 1
    upheld = sum(r["outcome"] == text_units.UPHELD for rs in block_records.values() for r in rs)
    print("blocks: " + ", ".join(f"{k} {v}" for k, v in sorted(tally.items()))
          + f"; {upheld} refuter record(s) upheld, {sum(map(len, block_records.values())) - upheld} overturned")
    for why in outcome.refusals:
        print(f"  REFUSED {why}")
    if outcome.refusals:
        print(f"⛔ {len(outcome.refusals)} refusal(s): nothing written")
        return 1
    if not args.write:
        return 0
    pb = raw[erc.PARAGRAPH_BLOCKS]
    for clause, es in outcome.entries.items():
        pb[clause]["units"] = clause_entries(clause, pb[clause]["units"], es, skip)
    if args.awaiting_refuter:
        raw[erc.AWAITING_REFUTER] = True
    else:
        raw.pop(erc.AWAITING_REFUTER, None)
        if decides_blocks:   # every not-rules block now stands on its record: one without is refused from now on
            raw[erc.NOT_RULES_REFUTED] = True
    manifest.write_text(json.dumps(raw, indent=1, ensure_ascii=False) + "\n", encoding="utf-8", newline="\n")
    # A slice's refuter file holds its units' records and its blocks' (the path both name).
    files = {name: outcome.records.get(name, []) + block_records.get(name, [])
             for name in outcome.records.keys() | block_records.keys()}
    for name, recs in files.items():
        _write_jsonl(REPO / home_of / f"{name}-refute.jsonl", recs)
    print(f"wrote {manifest.relative_to(REPO)} and {len(files)} refuter file(s) in {home_of}")
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
