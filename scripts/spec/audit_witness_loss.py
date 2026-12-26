#!/usr/bin/env python3
"""Watch the axis nothing else watches: a traceability-inventory row LOSING a witness.

    python scripts/spec/audit_witness_loss.py --check [--base REF]      # the gate: working tree vs merge-base
    python scripts/spec/audit_witness_loss.py --history [--since REV]   # every loss in the inventory's git history
    python scripts/spec/audit_witness_loss.py --history --restore-batch OUT.json   # ...and a batch owing them back
    python scripts/spec/audit_witness_loss.py --self-test               # prove the check FAILS on a planted loss

⛔ WHY THIS EXISTS. `code-location` and `test-ref` are the EVIDENCE a row's verdict stands on, and the inventory is
the instrument that defines "done" for this project. A writer that assigns both fields by blind overwrite lets a batch
that re-types two of a row's five witnesses silently delete the other three, and one that omits the field empty it.
`SpecTraceabilityInventoryDriftTests.EveryTestRef_ResolvesToARealTest` checks that each SURVIVING reference RESOLVES —
deliberately not how many there are — so a subtraction of perfectly valid evidence leaves every gate green and every
derived artifact (the burn-down, the owner's ledger) unchanged. A row whose witnesses were removed still reads
CONFORMS; it simply does not have the evidence that justified it.

WHAT COUNTS AS A LOSS is defined ONCE, in `inventory_schema.witness_losses`, and the writer asks the same function
at record time — so this auditor and `record_verdicts.py` cannot come to disagree about it. Four losses are
EXCUSED, and each is printed: a RETIREMENT (the writer records `retired-witness: <ref> (<reason>)` in the row's
`notes` when a batch retires a witness by name), a RE-SITE (a record that changes the verdict restates the
row's `code-location` — see `inventory_schema.WITNESS_FIELDS` for why), and a RE-SPELLING (the test's file was
MOVED and the row cites it under its new name: git's rename record across the change says which file became
which, `respellings`, so a move needs no map of its own; counted, not listed), and MOVED CODE (the change took the
member a `code-location` names out of that file, and the row still cites a site that resolves: `excuse_moved_code`;
counted, not listed). Every other loss is RED.

THE SAME AXIS FOR THE STATEMENTS. A row's `notes` is the only record of WHY its verdict
stands, and a record that restates a verdict without it would write the absent field as empty. `--check` is RED on
a statement (`notes` prose, `derivation`, `verdict`, `editions`) that went from non-empty to empty
(`inventory_schema.statement_losses`: one definition, asked by the writer too); `--history` lists every erasure and
`--restore-batch` emits the full records that give the erased `notes` back.

WHAT IS NOT A WITNESS LOSS: a ROW that disappears. A row is a rule of the catalog (the view, `inventory_view.py`), so
the catalog owns a row's existence; such rows are counted and printed, never gated.

WHETHER A RESTORED REFERENCE STILL RESOLVES is NOT decided here. That is the C# battery gate's job (the division
of labour in `inventory_schema.py`); a `--restore-batch` is applied through `record_verdicts.py` and then gated
by `SpecTraceabilityInventoryDriftTests`, which names every restored reference that points at nothing.
"""
from __future__ import annotations

import argparse
import contextlib
import io
import json
import pathlib
import re
import subprocess
import sys
from collections import Counter
from typing import Any, Callable, NamedTuple

from inventory_schema import (HELD, NEWEST, REPO, RETIRED_WITNESS_MARK, Schema, StatementLoss,
                              Tree, WitnessLoss, dropped_sites_named_in_prose, load_schema, raw_schema,
                              retired_witnesses, statement_losses, statement_text, witness_losses,
                              witness_shape_error)
from code_location import Tree as CodeTree, PinnedTrees, document_kinds, location_moved, location_problem, working_tree
from inventory_store import history_pathspecs
from inventory_view import inventory, inventory_at
from lineage import chain_of
import rule_moves
from record_verdicts import read_batch
sys.path.append(str(pathlib.Path(__file__).resolve().parents[1]))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402

def _git(*args: str, repo: pathlib.Path = REPO) -> str:
    return subprocess.run(["git", *args], cwd=repo, check=True, capture_output=True, text=True,
                          encoding="utf-8").stdout


def _sep(field: str, schema) -> str:
    return schema.code_location_sep if field == "code-location" else schema.test_ref_sep


def schema_at(rev: str) -> Schema | None:
    """The inventory schema as committed at `rev` (its test-ref forms name the files of THAT tree), or None."""
    tree = Tree(REPO, rev)
    raw = raw_schema(tree)
    if raw is None:
        return None
    try:
        return Schema(raw, tree)
    except (KeyError, TypeError):
        # A schema of an older shape (`editions` not an object) is not one this class can read.
        # The callers fall back to the current schema, which only loses the re-spelling of a moved test file.
        return None


def renamed_from_name_status(out: str) -> dict[str, str]:
    """`git diff -M --name-status -z` output → {old path: new path} for every RENAMED file (a modified, deleted or
    copied one moves nothing)."""
    fields = out.split("\0")
    found: dict[str, str] = {}
    i = 0
    while i < len(fields) and fields[i]:
        status = fields[i]
        if status[:1] in ("R", "C"):
            if status[0] == "R":
                found[fields[i + 1]] = fields[i + 2]
            i += 3
        else:
            i += 2
    return found


def respelled_from_name_status(out: str, before: Schema, after: Schema) -> dict[str, str]:
    """`git diff -M --name-status -z` output → {before test-ref: after test-ref} for every RENAMED file that a
    file-backed form names on both sides, each side spelled by its own tree's schema (`Schema.ref_for_path`), and
    {`<form>:<Class>.`: `<form>:<Class>.`} for every renamed xUnit test file (`Schema.class_ref_for_path`; a ref of
    that class keeps its method, `inventory_schema.respelled_ref`)."""
    out_map: dict[str, str] = {}
    for old, new in renamed_from_name_status(out).items():
        if (was := before.ref_for_path(old)) and (now := after.ref_for_path(new)):
            out_map[was] = now
        elif (was := before.class_ref_for_path(old)) and (now := after.class_ref_for_path(new)):
            out_map[was] = now
    return out_map


def moves(before_rev: str, after_rev: str | None) -> dict[str, str]:
    """{old path: new path} for every file git records as RENAMED from `before_rev` to `after_rev` (None: the working
    tree), anywhere in the repository: a code-location may name any file (kb/Work PB3837)."""
    return renamed_from_name_status(_git("-c", "diff.renameLimit=0", "diff", "-M", "--name-status", "-z", before_rev,
                                         *([after_rev] if after_rev else [])))


def respellings(before_rev: str, after_rev: str | None, before: Schema, after: Schema) -> dict[str, str]:
    """{before test-ref: after test-ref} for every witness file git records as RENAMED from `before_rev` to
    `after_rev` (None: the working tree, whose renamed files must be tracked). Git's rename record IS the identity
    of a moved file, so a move (the suite's S2 move, a test re-filed under another clause folder) needs no
    hand-kept map, and the history walk reads the same record of every commit long after the move landed."""
    roots = sorted(set(before.ref_roots) | set(after.ref_roots) | set(before.test_dirs) | set(after.test_dirs))
    out = _git("-c", "diff.renameLimit=0", "diff", "-M", "--name-status", "-z", before_rev,
               *([after_rev] if after_rev else []), "--", *roots)
    return respelled_from_name_status(out, before, after)


def compare(before: list[dict[str, Any]], after: list[dict[str, Any]], schema,
            respelled: dict[str, str] | None = None,
            moved: dict[str, str] | None = None) -> tuple[list[WitnessLoss], list[str]]:
    """(every witness lost by a row present on both sides, the rule-ids of witnessed rows that vanished)."""
    by_after = {r["rule-id"]: r for r in after}
    losses: list[WitnessLoss] = []
    vanished: list[str] = []
    for row in before:
        now = by_after.get(row["rule-id"])
        if now is None:
            if row.get("code-location") or row.get("test-ref"):
                vanished.append(row["rule-id"])
            continue
        losses += witness_losses(row, now, schema, respelled, moved)
    return losses, vanished


def excuse_moved_code(losses: list[WitnessLoss], after: list[dict[str, Any]], head: CodeTree, base: CodeTree,
                      schema) -> list[WitnessLoss]:
    """`losses` with every code-location excused that names no code in `head` (`code_location.location_problem`), or whose
    member the change from `base` to `head` took out of the file while a call of it stayed (`location_moved`: a class
    split, a member moved, renamed or folded into another), while the row cites at least one site that resolves in `head`. A `code-location` says where the code of a rule stands, so one that names no code
    any more is a stale address and not evidence. A site that still stands is a loss when a row drops it, and so is a
    row's last site: a rule whose code cannot be found has lost its evidence. A test-ref is never excused here."""
    kinds, pattern, sep = document_kinds(), schema.code_location_re, schema.code_location_sep
    rows = {r["rule-id"]: r for r in after}
    moved: dict[str, bool] = {}
    located: dict[str, bool] = {}

    def excused(l: WitnessLoss) -> bool:
        if l.excused or l.field != "code-location":
            return False
        if l.ref not in moved:
            moved[l.ref] = (location_problem(l.ref, head, pattern, kinds) is not None
                            or location_moved(l.ref, head, base, pattern, kinds) is not None)
        if not moved[l.ref]:
            return False
        if l.rule_id not in located:
            sites = schema.split(rows[l.rule_id].get("code-location", "") or "", sep)
            located[l.rule_id] = any(location_problem(s, head, pattern, kinds) is None for s in sites)
        return located[l.rule_id]
    return [l._replace(code_moved=True) if excused(l) else l for l in losses]


def compare_revisions(before: list[dict[str, Any]], after: list[dict[str, Any]], before_rev: str,
                      after_rev: str | None, schema) -> tuple[list[WitnessLoss], list[str]]:
    """`compare`, with the re-spellings of the change from `before_rev` to `after_rev` (None: the working tree).
    Git's rename record is read only when a test-ref a moved file could re-spell was lost (a file-backed one, or an xUnit
    one, whose class's file may have moved between test projects), so a change that moved nothing pays nothing for it."""
    losses, vanished = compare(before, after, schema)
    before_schema = schema_at(before_rev) or schema
    refs = any(not l.excused and l.field == "test-ref"
               and (before_schema.ref_path(l.ref) or "test-dir" in before_schema.test_ref_forms.get(l.ref.partition(":")[0], {}))
               for l in losses)
    locations = any(not l.excused and l.field == "code-location" for l in losses)
    if refs or locations:
        after_schema = (schema_at(after_rev) or schema) if after_rev else schema
        losses, vanished = compare(before, after, schema,
                                   respellings(before_rev, after_rev, before_schema, after_schema) if refs else None,
                                   moves(before_rev, after_rev) if locations else None)
    if any(not l.excused and l.field == "code-location" for l in losses):
        with PinnedTrees(REPO) as pins:
            losses = excuse_moved_code(losses, after, pins.at(after_rev) if after_rev else working_tree(REPO),
                                       pins.at(before_rev), schema)
    return losses, vanished


def prose_sites_dropped(before: list[dict[str, Any]], after: list[dict[str, Any]], schema) -> list[tuple[str, str]]:
    """(rule-id, code-location) for every site a row carried in `before` and lacks in `after` while `after`'s PROSE still
    names its symbol (`dropped_sites_named_in_prose`): the writer refuses such a record, and this is the
    gate over a change that did not go through the writer. A site retired by name (`retired_witnesses`) is exempt."""
    by_after = {r["rule-id"]: r for r in after}
    sep = schema.code_location_sep
    out: list[tuple[str, str]] = []
    for row in before:
        now = by_after.get(row["rule-id"])
        if now is None:
            continue
        out += [(row["rule-id"], ref) for ref in dropped_sites_named_in_prose(
            schema.split(row.get("code-location", "") or "", sep), schema.split(now.get("code-location", "") or "", sep),
            now.get("notes", "") or "", retired_witnesses(now.get("notes", "")))]
    return out


def compare_statements(before: list[dict[str, Any]], after: list[dict[str, Any]], schema,
                       chain: Callable[[dict[str, Any]], bool | None] | None = None) -> list[StatementLoss]:
    """Every statement (`notes` prose, `derivation`, `verdict`, `editions`) a row present on both sides said
    something in and says nothing in now (`inventory_schema.statement_losses`). A hand-written
    edit, a merge and a record from before the writer refused it are all caught here; there is no excuse to write.
    `chain` gives an older edition's row the verdict it is judged under (`lineage.chain_of`: a chained row's chain,
    kb/Work PB5822), so a chained row's derivation is lost by the same rule as any row's; None for the newest edition."""
    by_after = {r["rule-id"]: r for r in after}
    return [s for row in before if (now := by_after.get(row["rule-id"])) is not None
            for s in statement_losses(row, now, schema, chain(now) if chain else None)]


class Erasure(NamedTuple):
    """One statement a commit erased: where, what, the text it held, and the verdict that text ARGUED."""
    label: str
    loss: StatementLoss
    text: str
    verdict: str   # the row's verdict BEFORE the erasing commit: the verdict the erased prose was written for


def default_base(repo: pathlib.Path = REPO) -> str:
    """The merge base of `repo`'s HEAD with origin/main (main when there is no origin/main)."""
    for ref in ("origin/main", "main"):
        try:
            return _git("merge-base", "HEAD", ref, repo=repo).strip()
        except subprocess.CalledProcessError:
            continue
    raise SystemExit("⛔ no base: neither origin/main nor main is a ref here — pass --base REF")


def recorded_splits(base: str, year: int) -> dict[str, dict[str, Any]]:
    """{parent id: its split} for every split recorded in the edition's tracked moves and splits (`rule_moves.MOVES_DIR`) that
    changed between `base` and the working tree: a split is read as the writer reads it (`rule_moves.split_parents`), and a
    batch file this change did not touch excuses nothing."""
    names = _git("diff", "--name-only", "-z", base, "--", rule_moves.MOVES_DIR.format(year=year)).split(chr(0))
    found: dict[str, dict[str, Any]] = {}
    for name in filter(None, names):
        if (path := REPO / name).exists():
            found |= rule_moves.split_parents(read_batch(path))
    return found


def check(base: str, schema, at: Any = inventory_at, now: Any = inventory, revisions: Any = None,
          splits: Callable[[str, int], dict[str, dict[str, Any]]] = recorded_splits) -> int:
    """THE GATE'S WITNESS LOSS AUDIT: every HELD edition's rows at `base` (`at(base, year)`) against the working tree's
    (`now(year)`; the self-test plants both, and `revisions`, the comparison that reads git's renames). kb/Work PB5675: an older edition's chained row closes on a witness of its
    own, its `test-ref`, so losing it is the same loss as a newest row's. An older edition whose store `base` does not
    hold yet has nothing to lose and is said so."""
    losses: list[WitnessLoss] = []
    vanished: list[str] = []
    erased: list[StatementLoss] = []
    named: list[tuple[str, str]] = []
    heads: dict[int, list[dict[str, Any]]] = {}
    reopened: set[str] = set()

    def head(year: int) -> list[dict[str, Any]]:
        if year not in heads:
            heads[year] = now(year)
        return heads[year]
    for year in sorted(HELD, reverse=True):
        before = at(base, year)
        if before is None:
            if year == NEWEST.year:
                print(f"⛔ {NEWEST.store} does not exist at {base} — nothing to compare against")
                return 2
            print(f"  ⓘ the {year} store does not exist at {base[:12]}: nothing of it to lose")
            continue
        after = head(year)
        got, gone = (revisions or compare_revisions)(before, after, base, None, schema)
        # A row whose text moved under its record and whose record is now withdrawn BY A RECORDED SPLIT (a parent that failed
        # its recheck, rule_moves.apply): it is open, and its old witnesses witnessed text it does not have.
        # The split must be recorded in this change (`recorded_splits`) and account for the row's digests
        # (`rule_moves.explains`): a changed digest and a blank record alone are a hand edit, and a loss.
        was = {r["rule-id"]: r.get("rule-digest") for r in before}
        recorded = splits(base, year)
        opened = {r["rule-id"] for r in after if r["rule-id"] in was and was[r["rule-id"]] != r.get("rule-digest")
                  and not r.get("verdict") and not r.get("next") and r["rule-id"] in recorded
                  and rule_moves.explains(recorded[r["rule-id"]], was[r["rule-id"]], r.get("rule-digest"))}
        reopened |= opened
        losses += [l._replace(withdrawn=True) if l.rule_id in opened else l for l in got]
        vanished += gone
        named += prose_sites_dropped(before, after, schema)
        ed = schema.edition(year)
        # an older edition's chained row is judged under its chain, at the head (kb/Work PB5822)
        targets = {} if ed.newest else {r["rule-id"]: r for r in head(ed.next_held)}
        # (a withdrawn record's statements go with it: excused as its witnesses are)
        erased += [e for e in compare_statements(before, after, schema, lambda r: chain_of(r, ed, schema, targets))
                   if e.rule_id not in opened]
    unexcused = [l for l in losses if not l.excused]
    retired = [l for l in losses if l.retired]
    resited = [l for l in losses if l.resited and not l.retired]
    respelled = [l for l in losses if l.respelled and not (l.retired or l.resited)]
    withdrawn = [l for l in losses if l.withdrawn and not (l.retired or l.resited or l.respelled)]
    code_moved = [l for l in losses if l.code_moved]
    if reopened:
        print(f"  ⓘ {len(reopened)} row(s) whose text moved under their record, the record withdrawn (open for "
              "re-adjudication; their witnesses and statements go with the record): " + ", ".join(sorted(reopened)))
    for l in withdrawn:
        print(f"  ⓘ WITHDRAWN {l.rule_id} {l.field}: {l.ref}  (its text moved under its record, now open)")
    for l in retired:
        print(f"  ⓘ RETIRED  {l.rule_id} {l.field}: {l.ref}")
    for l in resited:
        print(f"  ⓘ RE-SITED {l.rule_id} {l.field}: {l.ref}  (the verdict changed — the record restates it)")
    for l in unexcused:
        print(f"  ⛔ LOST     {l.rule_id} {l.field}: {l.ref}")
    for rid, ref in named:
        print(f"  ⛔ DROPPED  {rid} code-location: {ref}  (the row's notes still name it: list it again, or reword the notes)")
    for s in erased:
        print(f"  ⛔ ERASED   {s.rule_id} {s.field}: {s.chars} characters of statement now empty")
    if respelled:
        print(f"  ⓘ RE-SPELLED {len(respelled)} witness(es) on {len({l.rule_id for l in respelled})} row(s): the "
              "same files, moved (git's rename record), cited under their new names")
    if code_moved:
        print(f"  ⓘ CODE MOVED {len(code_moved)} site(s) on {len({l.rule_id for l in code_moved})} row(s): the member is no "
              "longer in that file, and the row cites where code of its rule stands now")
    if vanished:
        print(f"  ⓘ {len(vanished)} witnessed row(s) no longer in the inventory (catalog-owned, not gated): "
              + ", ".join(vanished[:10]) + (" …" if len(vanished) > 10 else ""))
    print(f"=== WITNESS LOSS vs {base[:12]}: {len(unexcused)} unexcused, {len(retired)} retired, {len(withdrawn)} withdrawn, "
          f"{len(resited)} re-sited, {len(respelled)} re-spelled, {len(code_moved)} moved code, {len(erased)} statements erased, "
          f"{len(named)} sites dropped but named in the notes — "
          f"{'RED' if unexcused or erased or named else 'GREEN'} ===")
    return 1 if unexcused or erased or named else 0


def history(since: str | None, schema) -> tuple[list[tuple[str, str, WitnessLoss]], Counter[str], list[Erasure]]:
    """Walk every commit that touched the inventory (oldest first) and diff it against its first parent.

    Each witness loss comes back as (commit label, the row's verdict AFTER that commit, the loss): the verdict is
    what decides whether a code-location loss is still owed back (`owed_back`). Each erased statement comes back as
    an `Erasure` (commit label, the loss, the text it erased, the verdict that text argued), which is what
    `owed_statements` restores.
    """
    rng = [f"{since}..HEAD"] if since else []
    shas = _git("log", "--reverse", "--first-parent", "--format=%H %ad %s", "--date=short", *rng, "--",
                *history_pathspecs(NEWEST)).splitlines()
    found: list[tuple[str, str, WitnessLoss]] = []
    vanished: Counter[str] = Counter()
    erased: list[Erasure] = []
    for line in shas:
        sha, date, *subject = line.split(" ", 2)
        after = inventory_at(sha)
        before = inventory_at(f"{sha}^")
        if after is None or before is None:
            continue
        losses, gone = compare_revisions(before, after, f"{sha}^", sha, schema)
        verdict_after = {r["rule-id"]: r.get("verdict", "") for r in after}
        label = f"{sha[:9]} {date} {(subject[0] if subject else '')[:70]}"
        found += [(label, verdict_after[l.rule_id], l) for l in losses]
        vanished[label] += len(gone)
        was = {r["rule-id"]: r for r in before}
        erased += [Erasure(label, s, statement_text(was[s.rule_id], s.field), was[s.rule_id].get("verdict", ""))
                   for s in compare_statements(before, after, schema)]
    return found, vanished, erased


def owed_back(found: list[tuple[str, str, WitnessLoss]], current: dict[str, dict[str, Any]],
              schema) -> dict[str, dict[str, set[str]]]:
    """The witnesses history removed that the write rule would KEEP, and that the row still lacks.

    That is the history REPLAYED under the current rule, never a blanket undo:
      · a retirement or a re-site was excused when it happened and stays excused;
      · a silently lost TEST-REF is owed back — a test that exercises the rule observes it whatever the verdict;
      · a silently lost CODE-LOCATION is owed back only while the row still carries the verdict it was lost
        under: a later re-adjudication would have re-sited it anyway;
      · a removal the SCHEMA compelled is not owed: a reference that breaks a shape rule
        (`witness_shape_error`), and a test-ref on a row now closed on a §1.1 derivation, which may carry none.
    Whether an owed reference still RESOLVES is the battery gate's question, not this one's.
    """
    owed: dict[str, dict[str, set[str]]] = {}
    for _, verdict_then, l in found:
        row = current.get(l.rule_id)
        if (row is not None and l.field == "code-location" and l.resited and not l.retired
                and not witness_shape_error(l.field, l.ref, schema)
                and dropped_sites_named_in_prose([l.ref], schema.split(row.get("code-location", "") or "", _sep(l.field, schema)),
                                                 row.get("notes", ""), retired_witnesses(row.get("notes", "")))):
            # a RE-SITE excuses the dropped site only while the row's prose stops naming it
            owed.setdefault(l.rule_id, {}).setdefault(l.field, set()).add(l.ref)
            continue
        if row is None or l.excused or witness_shape_error(l.field, l.ref, schema):
            continue   # a witness removed because it broke a SHAPE rule was a correction, not a loss
        if l.field == "code-location" and row.get("verdict", "") != verdict_then:
            continue
        if l.field == "test-ref" and (row.get("derivation") or "").strip():
            continue   # a row closed on a §1.1 DERIVATION may carry no spec-derived test (refusal 1): compelled
        if l.ref not in schema.split(row.get(l.field, "") or "", _sep(l.field, schema)):
            owed.setdefault(l.rule_id, {}).setdefault(l.field, set()).add(l.ref)
    return owed


def owed_statements(erased: list[Erasure], current: dict[str, dict[str, Any]]
                    ) -> tuple[dict[str, dict[str, str]], dict[str, str]]:
    """The statements history erased (`statement_losses`) that the row STILL says nothing in, with the text they
    held when they went (the latest erasure wins: it is the nearest to the present) — and, apart, the rule-ids
    whose erased prose is NOT owed back because it argued a verdict the row does not carry.

    A row that vanished, or that has said something in the field since, owes nothing. ⛔ A restore puts the text
    back under the row's CURRENT verdict, so it is only sound while that is the verdict the text argued
    (`Erasure.verdict`): a PARTIAL row's defect prose put back under the CONFORMS that later closed it is exactly
    the state `record_verdicts.validate` refuses a verdict change to leave behind. Such a row is STRANDED: the
    prose of its present verdict has to be written by a person, and `run_history` says so.
    """
    latest: dict[tuple[str, str], Erasure] = {}
    for e in erased:
        row = current.get(e.loss.rule_id)
        if row is not None and not statement_text(row, e.loss.field):
            latest[e.loss.rule_id, e.loss.field] = e
    owed: dict[str, dict[str, str]] = {}
    stranded: dict[str, str] = {}
    for (rid, field), e in latest.items():
        if field == "notes" and current[rid].get("verdict", "") != e.verdict:
            stranded[rid] = e.verdict
        else:
            owed.setdefault(rid, {})[field] = e.text
    return owed, stranded


def restore_records(owed: dict[str, dict[str, set[str]]], owed_text: dict[str, dict[str, str]],
                    current: dict[str, dict[str, Any]], schema) -> list[dict[str, str]]:
    """The `record_verdicts` records that give history's losses back, one per row.

    A row owed only witnesses gets a WITNESS-ONLY record (`record_verdicts.is_witness_only`): the owed witnesses and
    nothing else, which the writer MERGES into what the row carries and which restate no verdict, editions or notes
    — so the batch is safe to re-apply on a merged tree, in any order relative to another train's re-adjudication.
    A row owed a STATEMENT gets a record that names it, so it also restates the row's verdict and editions (a
    record naming a statement is a full record); the verdict it restates is the row's own, so nothing is
    re-adjudicated. The restored `notes` keep the retired-witness marks the row carries now, which the writer
    only ever appends after the prose.
    """
    records = []
    for rid in sorted(set(owed) | set(owed_text)):
        rec: dict[str, str] = {"rule-id": rid}
        if rid in owed_text:
            row = current[rid]
            rec |= {"verdict": row.get("verdict", ""), "editions": row.get("editions", "")}
            for field, text in owed_text[rid].items():
                rec[field] = f"{text} {row.get(field, '')}".strip() if field == "notes" else text
        for field, refs in owed.get(rid, {}).items():
            rec[field] = _sep(field, schema).join(sorted(refs))
        records.append(rec)
    return records


def run_history(args, schema) -> int:
    found, vanished, erased = history(args.since, schema)
    current = {r["rule-id"]: r for r in inventory()}
    per_commit: Counter[str] = Counter(label for label, _, _ in found)
    owed = owed_back(found, current, schema)
    kinds = Counter(("retired" if l.retired else "re-sited" if l.resited else "re-spelled" if l.respelled
                     else "moved code" if l.code_moved else "lost", l.field) for *_, l in found)
    print(f"commits that removed a witness : {len(per_commit)}")
    for label, n in per_commit.most_common():
        print(f"   {n:5d}  {label}")
    print(f"witness removals in history    : {len(found)}")
    for (kind, field), n in sorted(kinds.items()):
        print(f"   {n:5d}  {kind:<9s} {field}")
    by_field = {f: sum(len(o.get(f, ())) for o in owed.values()) for f in ("code-location", "test-ref")}
    print(f"rows OWED a witness back       : {len(owed)} ({sum(by_field.values())} reference(s): "
          + ", ".join(f"{f} {n}" for f, n in by_field.items()) + ")")
    owed_text, stranded = owed_statements(erased, current)
    print(f"statement erasures in history  : {len(erased)} on {len({e.loss.rule_id for e in erased})} row(s)")
    for label, n in Counter(e.label for e in erased).most_common():
        print(f"   {n:5d}  {label}")
    if stranded:
        print(f"rows whose erased notes argued ANOTHER verdict (not restorable, write the prose by hand): {len(stranded)}")
        for rid, was in sorted(stranded.items()):
            print(f"   {rid}: the erased prose argued {was or '(no verdict)'}, the row is {current[rid].get('verdict', '')}")
    print(f"rows OWED a statement back     : {len(owed_text)} ("
          + ", ".join(f"{f} {sum(f in o for o in owed_text.values())}" for f in ("notes", "derivation")) + ")")
    if sum(vanished.values()):
        print(f"witnessed rows that vanished   : {sum(vanished.values())} (catalog-owned, not counted above)")
    if args.restore_batch:
        records = restore_records(owed, owed_text, current, schema)
        pathlib.Path(args.restore_batch).write_text(
            json.dumps({"batch": "restore-owed-witnesses-and-statements", "records": records}, indent=1,
                       ensure_ascii=False) + "\n", encoding="utf-8", newline="\n")
        print(f"wrote {len(records)} restore record(s) → {args.restore_batch}")
    return 0


def self_test(schema) -> int:
    """Prove each arm FIRES on a planted defect, and stays silent on the shapes that are not one."""
    rows = inventory()
    row = next(r for r in rows if len(schema.split(r.get("test-ref", ""), schema.test_ref_sep)) >= 3
               and len(schema.split(r.get("code-location", ""), schema.code_location_sep)) >= 2
               and r.get("verdict"))
    refs = schema.split(row["test-ref"], schema.test_ref_sep)
    locs = schema.split(row["code-location"], schema.code_location_sep)
    fails = 0

    def verify(name: str, ok: bool, detail: str = "") -> None:
        nonlocal fails
        fails += not ok
        print(f"  {'PASS' if ok else 'FAIL'}  {name}{detail}")

    def expect(name: str, got: list[WitnessLoss], unexcused: int, excused: int) -> None:
        u, e = sum(not l.excused for l in got), sum(l.excused for l in got)
        verify(name, (u, e) == (unexcused, excused),
               f": {u} unexcused, {e} excused (want {unexcused}, {excused})")

    narrowed = {**row, "test-ref": refs[-1], "code-location": locs[0]}
    expect("planted overwrite (PB959's shape)", witness_losses(row, narrowed, schema),
           len(refs) - 1 + len(locs) - 1, 0)
    expect("field omitted → emptied", witness_losses(row, {**row, "test-ref": ""}, schema), len(refs), 0)
    retiring = {**row, "test-ref": schema.test_ref_sep.join(refs[1:]),
                "notes": (row.get("notes", "") + f" retired-witness: {refs[0]} (self-test)").strip()}
    expect("explicit retirement is excused", witness_losses(row, retiring, schema), 0, 1)
    resite = {**narrowed, "notes": "", "verdict": "PARTIAL" if row["verdict"] != "PARTIAL" else "CONFORMS"}
    expect("a re-adjudication re-sites code-location, never test-ref", witness_losses(row, resite, schema),
           len(refs) - 1, len(locs) - 1)
    widened = {**row, "test-ref": row["test-ref"] + schema.test_ref_sep + "conformance:cases/0-SELF-TEST/self_test_extra"}
    expect("a widening is not a loss", witness_losses(row, widened, schema), 0, 0)
    reordered = {**row, "test-ref": schema.test_ref_sep.join(reversed(refs))}
    expect("a reordering is not a loss", witness_losses(row, reordered, schema), 0, 0)
    losses, vanished = compare([row], [], schema)
    verify("a vanished row is reported apart, never as a witness loss",
           not losses and vanished == [row["rule-id"]])
    # kb/Work PB5675: an OLDER edition's chained row closes on a witness of its own, so the audit compares every held
    # edition. Planted: each edition's rows as the base holds them, and the head the same but for one older row's witness.
    older = min(HELD)
    kept = {"rule-id": f"{older}-SELF-TEST-1", "test-ref": "unit:SelfTest.Planted", "notes": "",
            "next": {"kind": "KEPT", "to": ["X"], "source": "self-test"}}
    base_rows = {y: ([kept] if y == older else [row]) for y in HELD}
    head_rows = {**base_rows, older: [{**kept, "test-ref": ""}]}

    def no_splits(_base: str, _year: int) -> dict[str, dict[str, Any]]:
        return {}   # hermetic: no split batch is read for a planted row

    def no_git(b: list[dict[str, Any]], a: list[dict[str, Any]], *_: Any) -> tuple[list[WitnessLoss], list[str]]:
        return compare(b, a, schema)   # hermetic: no rename record is read for a planted row
    with contextlib.redirect_stdout(io.StringIO()) as seen:
        red = check("HEAD", schema, lambda _b, y: base_rows[y], lambda y: head_rows[y], no_git, no_splits)
    verify(f"an older ({older}) row's own witness, lost between base and head, turns WITNESS LOSS red",
           red == 1 and f"LOST     {kept['rule-id']} test-ref" in seen.getvalue(), "" if red == 1 else seen.getvalue()[-200:])
    with contextlib.redirect_stdout(io.StringIO()):
        green = check("HEAD", schema, lambda _b, y: base_rows[y], lambda y: base_rows[y], no_git, no_splits)
    verify("and the same rows unchanged are green", green == 0)
    # A SPLIT'S WITHDRAWN PARENT: its text moved under its record, a RECORDED split withdrew the record,
    # so the row is open; its witnesses go with the record. The same withdrawal with the text unmoved, or with the digest
    # changed but no split recorded for the row (a hand edit), or under a split that does not account for the digests, is
    # a loss.
    old_text, new_text = "The remaining rule. A carved margin paragraph.", "The remaining rule."
    d_old, d_new = rule_moves.rule_digest(old_text), rule_moves.rule_digest(new_text)
    split_base = {**base_rows, older: [{**kept, "rule-digest": d_old, "notes": "Kept on its chain."}]}
    opened = {"rule-id": kept["rule-id"], "test-ref": "", "notes": "", "next": None}
    recorded = {kept["rule-id"]: {"old-text": old_text, "carved": ["A carved margin paragraph."], "rows": [],
                                  "recheck": {"digest": d_new}}}

    def withdrawal(digest: str, splits: dict[str, dict[str, Any]]) -> tuple[int, str]:
        with contextlib.redirect_stdout(io.StringIO()) as seen:
            code = check("HEAD", schema, lambda _b, y: split_base[y],
                         lambda y: {**base_rows, older: [{**opened, "rule-digest": digest}]}[y], no_git,
                         lambda _b, _y: splits)
        return code, seen.getvalue()
    green, seen = withdrawal(d_new, recorded)
    verify("a withdrawn parent of a recorded split, whose text moved under its record, loses nothing (WITHDRAWN, its statements too)",
           green == 0 and f"WITHDRAWN {kept['rule-id']} test-ref" in seen, seen[-300:])
    verify("... and the same withdrawal with its text unmoved is a loss", withdrawal(d_old, recorded)[0] == 1)
    verify("... and the same withdrawal with a changed digest but NO recorded split (a hand edit) is a loss",
           withdrawal(d_new, {})[0] == 1)
    verify("... and so is one a recorded split does not account for (its digests are not the row's)",
           withdrawal("d-other", recorded)[0] == 1
           and withdrawal(d_new, {kept["rule-id"]: {**recorded[kept["rule-id"]], "old-text": "Another text."}})[0] == 1)

    # A RE-SPELLING: the same test file, moved, cited under its new name.
    moved_to = "conformance:cases/0-SELF-TEST/self_test_moved"
    moved = {**row, "test-ref": schema.test_ref_sep.join([moved_to, *refs[1:]])}
    expect("a re-spelled witness (its file moved, the row cites the new name) is excused",
           witness_losses(row, moved, schema, {refs[0]: moved_to}), 0, 1)
    expect("a re-spelling the row does not cite is still a loss",
           witness_losses(row, {**row, "test-ref": schema.test_ref_sep.join(refs[1:])}, schema,
                          {refs[0]: moved_to}), 1, 0)
    expect("a re-spelling never excuses a code-location",
           witness_losses(row, {**row, "code-location": schema.code_location_sep.join(locs[1:])}, schema,
                          {locs[0]: locs[1]}), 1, 0)
    # A code-location whose FILE moved (kb/Work PB3837: the product rename moved every source file), cited at the new
    # path with its member kept, is the same code; a moved file the row does not cite at its new path is still a loss.
    path0, hash0, member0 = locs[0].partition("#")
    relocated_to = f"src/0-SELF-TEST/{path0.rpartition('/')[2]}"
    relocated_row = {**row, "code-location": schema.code_location_sep.join([relocated_to + hash0 + member0, *locs[1:]])}
    expect("a code-location whose file moved, cited at its new path with its member, is excused",
           witness_losses(row, relocated_row, schema, None, {path0: relocated_to}), 0, 1)
    expect("a moved file the row does not cite at its new path is still a loss",
           witness_losses(row, {**row, "code-location": schema.code_location_sep.join(locs[1:])}, schema, None,
                          {path0: relocated_to}), 1, 0)
    # MOVED CODE: the member left the file, and the row cites another site that resolves.
    def code(label: str, **files: str) -> CodeTree:
        return CodeTree({f"src/0-SELF-TEST/{n}.cs": t for n, t in files.items()}.get, label)

    def site(name: str) -> str:
        return f"src/0-SELF-TEST/{name}"
    was_code = code("before", A="class A { void M() { } void N() { } }")
    split_code = code("after", A="class A { void N() { M(); } }", B="class B { void M() { } }")

    def after_split(was_sites: list[str], now_sites: list[str]) -> list[WitnessLoss]:
        cited, cites = ({**row, "code-location": schema.code_location_sep.join(s)} for s in (was_sites, now_sites))
        return excuse_moved_code(witness_losses(cited, cites, schema), [cites], split_code, was_code, schema)
    expect("a site whose member moved out of the file (its call stays) is excused when the row cites the new one",
           after_split([site("A.cs#M")], [site("B.cs#M")]), 0, 1)
    expect("a site that named no code before the change either is excused when the row cites one that does",
           after_split([site("A.cs#Gone")], [site("B.cs#M")]), 0, 1)
    expect("a site dropped while its member still stands is a loss",
           after_split([site("A.cs#N"), site("A.cs#M")], [site("B.cs#M")]), 1, 1)
    expect("a row whose member moved and that cites no site any more has lost it",
           after_split([site("A.cs#M")], []), 1, 0)
    expect("a row whose member moved and that cites only a site naming no code has lost it",
           after_split([site("A.cs#M")], [site("B.cs#Gone")]), 1, 0)
    verify("git's rename record maps each RENAMED path to its new one (a modified, deleted or copied file moves nothing)",
           renamed_from_name_status("\0".join(["R098", "src/A/x.cs", "src/B/x.cs", "M", "src/C.cs", "D", "src/D.cs",
                                               "C075", "src/E.cs", "src/F.cs", ""])) == {"src/A/x.cs": "src/B/x.cs"})
    owed = owed_back([("t", row["verdict"], l) for l in witness_losses(row, moved, schema, {refs[0]: moved_to})],
                     {row["rule-id"]: moved}, schema).get(row["rule-id"], {})
    verify("history replay owes back no re-spelled witness", not owed, f": owed {owed}")
    raw = raw_schema()
    raw["test-ref"]["forms"]["conformance"]["path-template"] = "tests/conformance/{0}.cob"   # the tree before S2
    old = Schema(raw)
    z = "\0".join(["R087", "tests/conformance/85/foo.cob", "conformance-suite/cases/7.2.3-COPY/foo_85.cob",
                   "R100", "tests/conformance/85/lib.cpy", "conformance-suite/cases/7.2.3-COPY/lib.cpy",
                   "M", "tests/nist/programs/NC101A.cob", "D", "tests/conformance/85/gone.cob",
                   "C075", "tests/nist/programs/NC102A.cob", "tests/nist/programs/NC102B.cob", ""])
    got = respelled_from_name_status(z, old, schema)
    verify("git's rename record re-spells each renamed witness file, each side by its own tree's schema (a "
           "modified, deleted or copied file, or one no form names, re-spells nothing)",
           got == {"conformance:85/foo": "conformance:cases/7.2.3-COPY/foo_85"}, f": {got}")
    # An xUnit test file moved between test projects (kb/Work PB5230: Unit to RepoDrift) re-spells every ref of its class.
    xz = "\0".join(["R096", "tests/WiseOwl.Cobol.Tests.Unit/HostDriftTests.cs",
                    "tests/WiseOwl.Cobol.Tests.RepoDrift/HostDriftTests.cs", ""])
    xmoved = respelled_from_name_status(xz, schema, schema)
    xrow = {**row, "test-ref": "unit:HostDriftTests.NoTest_DoesX"}
    verify("a renamed xUnit test file re-spells its class (`unit:C.` -> `repo-drift:C.`)",
           xmoved == {"unit:HostDriftTests.": "repo-drift:HostDriftTests."}, f": {xmoved}")
    expect("a row citing the moved class's method under the new form is excused",
           witness_losses(xrow, {**xrow, "test-ref": "repo-drift:HostDriftTests.NoTest_DoesX"}, schema, xmoved), 0, 1)
    expect("a row that drops the moved class's method is still a loss",
           witness_losses(xrow, {**xrow, "test-ref": ""}, schema, xmoved), 1, 0)
    verify("a file-backed form's ref and its path are inverses; an xUnit form names no file",
           schema.ref_for_path(schema.ref_path(moved_to) or "") == moved_to
           and schema.ref_path("unit:SomeTests.SomeMethod") is None
           and "conformance-suite" in schema.ref_roots, f": {schema.ref_roots}")

    rid = row["rule-id"]
    owed = owed_back([("t", row["verdict"], l) for l in witness_losses(row, narrowed, schema)],
                     {rid: narrowed}, schema).get(rid, {})
    verify("history replay owes back every silently lost witness",
           owed.get("test-ref") == set(refs[:-1]) and owed.get("code-location") == set(locs[1:]))
    owed = owed_back([("t", resite["verdict"], l) for l in witness_losses(row, resite, schema)],
                     {rid: resite}, schema).get(rid, {})
    verify("history replay leaves a re-site re-sited", owed.get("test-ref") == set(refs[:-1])
           and "code-location" not in owed)
    # PLANTED, never borrowed: a live row's sites may share a symbol or carry none
    sites = ["src/Planted.cs#PlantedSymbol", "src/Other.cs#OtherSymbol"]
    was = {**row, "code-location": schema.code_location_sep.join(sites)}
    named = {**was, "verdict": resite["verdict"], "code-location": "src/Helper.cs#HelperSymbol",
             "notes": "The rule is decided by OtherSymbol."}
    owed = owed_back([("t", named["verdict"], l) for l in witness_losses(was, named, schema)],
                     {rid: named}, schema).get(rid, {})
    verify("history replay owes back a re-sited site the row's notes still name, and only that one (kb/Work PB6066)",
           owed.get("code-location") == {sites[1]})
    later = {**narrowed, "verdict": resite["verdict"]}
    owed = owed_back([("t", row["verdict"], l) for l in witness_losses(row, narrowed, schema)],
                     {rid: later}, schema).get(rid, {})
    verify("a code-location lost under a verdict since re-adjudicated is not owed",
           "code-location" not in owed and owed.get("test-ref") == set(refs[:-1]))

    # THE WRITER, asked the same questions: `record_verdicts.merged` is the write rule, so each planted batch
    # shape must come out of it with exactly the losses the auditor above would excuse — and no others.
    from record_verdicts import merged
    stmt = {k: row[k] for k in ("rule-id", "verdict", "editions", "notes") if row.get(k)}

    def written(rec: dict[str, str]) -> dict[str, Any]:
        return {**row, **merged(row, rec, schema)}

    expect("writer: a batch re-typing ONE witness per field (PB959's batch) loses nothing",
           witness_losses(row, written({**stmt, "test-ref": refs[-1], "code-location": locs[0]}), schema), 0, 0)
    expect("writer: a batch OMITTING both witness fields loses nothing",
           witness_losses(row, written(stmt), schema), 0, 0)
    got = written({**stmt, "retire-witnesses": refs[0], "retire-reason": "self-test"})
    expect("writer: a named retirement is the only loss, and it is marked", witness_losses(row, got, schema), 0, 1)
    new_verdict = "PARTIAL" if row["verdict"] != "PARTIAL" else "CONFORMS"
    got = written({**stmt, "verdict": new_verdict, "code-location": locs[0]})
    expect("writer: a re-adjudication naming a site re-sites code-location only",
           witness_losses(row, got, schema), 0, len(locs) - 1)
    got = written({**stmt, "verdict": new_verdict})
    expect("writer: a re-adjudication naming NO site keeps the row's", witness_losses(row, got, schema), 0, 0)
    got = written({"rule-id": row["rule-id"], "test-ref": "conformance:cases/0-SELF-TEST/self_test_extra",
                   "code-location": locs[0]})
    verify("writer: a witness-only record adds its witness and restates nothing",
           not witness_losses(row, got, schema) and "conformance:cases/0-SELF-TEST/self_test_extra" in got["test-ref"]
           and all(got.get(k) == row.get(k) for k in ("verdict", "editions", "notes", "derivation")))

    # A RETIREMENT OBLIGES THE PROSE: the writer's shape rule, asked of planted records.
    from record_verdicts import validate
    # The row is PLANTED, never borrowed from the live inventory: the rule needs a retired witness that carries a
    # symbol, a second witness naming a DIFFERENT symbol, and prose that narrates the first. A live row's first
    # witness may be a bare path (28 of 1313 qualifying rows are) or be re-sited, and either turns this arm RED
    # with no defect.
    symbol = "PlantedSymbol"
    planted_locs = ["src/Planted.cs#PlantedSymbol", "src/Other.cs#OtherSymbol"]
    planted = {**row, "code-location": schema.code_location_sep.join(planted_locs)}
    narrating = {**planted, "notes": f"The {symbol} method does the work today."}
    untouched = {**planted, "notes": "The work is done elsewhere."}
    planted_stmt = {k: planted[k] for k in ("rule-id", "verdict", "editions") if planted.get(k)}
    catalog = {rid: row.get("kind", "")}
    stale_msg = "leaves the row's notes naming"

    def stale(rec: dict[str, str], on: dict[str, Any]) -> bool:
        errs = validate([(pathlib.Path("self-test"), 0, {"rule-id": rid, **rec})], schema, catalog, {rid: on})
        return any(stale_msg in e for e in errs)

    retiring_loc = {"retire-witnesses": planted_locs[0], "retire-reason": "self-test"}
    verify("writer: a witness-only retirement of a symbol the prose names is refused",
           stale(retiring_loc, narrating))
    verify("writer: a full record restating that prose is refused too",
           stale({**planted_stmt, "notes": narrating["notes"], **retiring_loc}, narrating))
    verify("writer: an ERRATUM appended beside the stale sentence is refused (PB338's shape: the prose still names it)",
           stale({**planted_stmt, "notes": narrating["notes"] + " ERRATUM: renamed.", **retiring_loc}, narrating))
    verify("writer: prose rewritten so it no longer names the symbol is accepted",
           not stale({**planted_stmt, "notes": untouched["notes"] + " It is done elsewhere now.", **retiring_loc}, narrating))
    verify("writer: a symbol that MOVED (the record names it at another file) keeps its true prose",
           not stale({**planted_stmt, "notes": narrating["notes"], "code-location": f"src/Moved.cs#{symbol}",
                      **retiring_loc}, narrating))
    verify("writer: a retirement of a symbol the prose does not name needs no new prose",
           not stale(retiring_loc, untouched))
    verify("writer: a record retiring nothing is never asked about the prose", not stale({**planted_stmt}, narrating))

    # A RE-SITE KEEPS EVERY SITE THE PROSE STILL NAMES: a re-adjudication that supplies one new site drops
    # the others (`resites`), and the writer refuses it while the restated prose still names a dropped one. The row is PLANTED.
    sited = {**planted, "verdict": "PARTIAL", "notes": "Both PlantedSymbol and OtherSymbol decide the rule."}
    resite_stmt = {"rule-id": rid, "verdict": "CONFORMS", "editions": planted["editions"],
                   "notes": "Both PlantedSymbol and OtherSymbol decide the rule; HelperSymbol is new."}

    def dropped(rec: dict[str, str]) -> bool:
        errs = validate([(pathlib.Path("self-test"), 0, {"rule-id": rid, **rec})], schema, catalog, {rid: sited})
        return any("leaves '" in e and "out of the code-location" in e for e in errs)

    verify("writer: a re-site to one new site that drops two the prose names is refused",
           dropped({**resite_stmt, "code-location": "src/Helper.cs#HelperSymbol"}))
    verify("writer: a re-site that lists the union (old sites and the new) is accepted",
           not dropped({**resite_stmt, "code-location": schema.code_location_sep.join([*planted_locs, "src/Helper.cs#HelperSymbol"])}))
    verify("writer: a re-site whose restated prose no longer names the dropped sites is accepted",
           not dropped({**resite_stmt, "notes": "HelperSymbol decides the rule.", "code-location": "src/Helper.cs#HelperSymbol"}))
    verify("writer: a re-site naming no site keeps the row's, so drops nothing",
           not dropped(resite_stmt))
    verify("writer: a site that MOVED (another cited location names the same symbol) is not dropped",
           not dropped({**resite_stmt, "code-location": schema.code_location_sep.join(
               ["src/Helper.cs#HelperSymbol", "src/Moved.cs#PlantedSymbol", "src/Moved.cs#OtherSymbol"])}))
    verify("writer: a site retired by name is not 'dropped' (the retirement checks answer for it)",
           not dropped({**resite_stmt, "code-location": "src/Helper.cs#HelperSymbol",
                        "retire-witnesses": schema.code_location_sep.join(planted_locs), "retire-reason": "self-test"}))
    # THE AUDIT (`--check`) asks the same predicate of a change that did not go through the writer.
    gate_before = {"rule-id": rid, "code-location": schema.code_location_sep.join(planted_locs), "notes": ""}

    def audited(after_locs: list[str], notes: str) -> list[tuple[str, str]]:
        return prose_sites_dropped([gate_before], [{"rule-id": rid, "code-location": schema.code_location_sep.join(after_locs),
                                                    "notes": notes}], schema)
    named_prose = "Both PlantedSymbol and OtherSymbol decide the rule."
    verify("audit: a change that drops two sites the notes still name is RED",
           audited(["src/Helper.cs#HelperSymbol"], named_prose) == [(rid, planted_locs[0]), (rid, planted_locs[1])])
    verify("audit: the union, a reworded note, and a named retirement are GREEN",
           not audited([*planted_locs, "src/Helper.cs#HelperSymbol"], named_prose)
           and not audited(["src/Helper.cs#HelperSymbol"], "HelperSymbol decides the rule.")
           and not audited(["src/Helper.cs#HelperSymbol"], f"{named_prose} {RETIRED_WITNESS_MARK} {planted_locs[0]} (x) "
                           f"{RETIRED_WITNESS_MARK} {planted_locs[1]} (x)"))

    # A STATEMENT IS NEVER ERASED: `inventory_schema.statement_losses`, asked of planted rows,
    # of the writer's output and of a history restore. The row is PLANTED: a live row may carry no prose at all.
    prose = "The planted derivation, its cite.py --check and its goldens."
    said = {**row, "notes": prose, "derivation": "", "verdict": "CONFORMS"}
    said_stmt = {k: said[k] for k in ("rule-id", "verdict", "editions") if said.get(k)}
    mark = f"{RETIRED_WITNESS_MARK} src/Gone.cs#Gone (self-test)"

    def erased(after: dict[str, Any], before: dict[str, Any] = said) -> list[str]:
        return [l.field for l in statement_losses(before, after, schema)]

    verify("statements: notes emptied is a loss", erased({**said, "notes": ""}) == ["notes"])
    verify("statements: notes left as only the retirement marks is a loss (the PROSE went)",
           erased({**said, "notes": mark}) == ["notes"])
    verify("statements: notes rewritten, extended or given a mark is not a loss",
           not erased({**said, "notes": "Rewritten."}) and not erased({**said, "notes": f"{prose} {mark}"}))
    verify("statements: a verdict or editions emptied is a loss",
           erased({**said, "verdict": ""}) == ["verdict"] and erased({**said, "editions": ""}) == ["editions"])
    deriving = {**said, "notes": "", "derivation": "owner-signed", "test-ref": ""}
    spec_ref = next((r for r in refs if schema.is_spec_derived(r)), None)
    verify("statements: a derivation emptied is a loss, unless the row no longer stands on it",
           erased({**deriving, "derivation": ""}, deriving) == ["derivation"]
           and bool(spec_ref) and not erased({**deriving, "derivation": "", "test-ref": spec_ref}, deriving))
    verify("statements: ... and the excuse is a SPEC-DERIVED test, not any test-ref (a differential one is a net)",
           schema.derivation is None or erased({**deriving, "derivation": "", "test-ref": "characterization:positive/planted_golden"},
                                               deriving) == ["derivation"])
    verify("statements: ... or a verdict that stops resolving (a derivation never stands for the verdict)",
           not erased({**deriving, "derivation": "", "verdict": next(iter(schema.defective))}, deriving)
           and erased({**deriving, "derivation": "", "verdict": "CONFORMS"}, deriving) == ["derivation"])
    verify("statements: a row that had nothing to say loses nothing", not erased({**said, "notes": ""}, {**said, "notes": ""}))
    kept = {**said, **merged(said, {**said_stmt, "test-ref": refs[0]}, schema)}
    verify("writer: a full record that OMITS notes and derivation keeps the row's (PB3795)",
           kept["notes"] == prose and not erased(kept))
    verify("writer: a full record that NAMES notes restates them",
           merged(said, {**said_stmt, "notes": "Restated."}, schema)["notes"] == "Restated.")

    def refused(rec: dict[str, str], on: dict[str, Any]) -> list[str]:
        return validate([(pathlib.Path("self-test"), 0, {"rule-id": rid, **rec})], schema, catalog, {rid: on})

    verify("writer: writing notes EMPTY over prose is refused, naming the field",
           any("'notes' would go from" in e for e in refused({**said_stmt, "notes": ""}, said)))
    verify("writer: omitting notes is accepted, and so is a witness-only record",
           not any("notes" in e for e in refused({**said_stmt}, said))
           and not any("notes" in e for e in refused({"test-ref": refs[0]}, said)))
    other = "PARTIAL" if said["verdict"] != "PARTIAL" else "CONFORMS"
    verify("writer: a record changing the verdict must restate notes, whose prose argues the old one",
           any("keeps the row's notes" in e for e in refused({**said_stmt, "verdict": other}, said))
           and not any("keeps the row's notes" in e for e in refused({**said_stmt, "verdict": other, "notes": "New."}, said)))
    drow = next((r for r in rows if (r.get("derivation") or "").strip() and r.get("verdict") in schema.resolving), None)

    def defect_errors(extra: dict[str, str]) -> list[str]:
        """What the writer says about a derivation-closed row re-adjudicated to a defect verdict."""
        rec = {"rule-id": drow["rule-id"], "verdict": sorted(schema.defective)[0], "editions": drow["editions"],
               "notes": "Re-adjudicated.", **extra}
        errs = validate([(pathlib.Path("self-test"), 0, rec)], schema, {drow["rule-id"]: drow.get("kind", "")},
                        {drow["rule-id"]: drow})
        return [e for e in errs if "derivation" in e or "does-not-resolve" in e]

    verify("writer: a derivation-closed row re-adjudicated to a defect that OMITS derivation is refused, with the way out",
           drow is not None and any("[verdict-does-not-resolve]" in e and "write it empty" in e
                                    for e in defect_errors({})))
    verify("writer: ... and writing derivation empty withdraws it, accepted (R1-1)",
           drow is not None and not defect_errors({"derivation": ""}))
    with_mark = {**said, "notes": mark, "derivation": ""}
    prose_now = {**said, "notes": ""}
    def erasures(before: dict[str, Any], after: dict[str, Any]) -> list[Erasure]:
        return [Erasure("t", s, prose, before.get("verdict", "")) for s in statement_losses(before, after, schema)]

    got = restore_records({}, owed_statements(erasures(said, prose_now), {rid: with_mark})[0], {rid: with_mark}, schema)
    verify("history restore: owed notes come back BEFORE the marks the row carries, as a full record",
           got == [{"rule-id": rid, "verdict": said["verdict"], "editions": said["editions"], "notes": f"{prose} {mark}"}],
           f": {got}")
    from normalize_batch import normalize
    got = normalize({"records": [{**said_stmt}]}, "self-test", [], schema)["records"][0]
    verify("normalize_batch: a record that names no notes still names none (an empty one would erase the row's)",
           "notes" not in got, f": {got}")
    verify("history restore: a row that says something again owes nothing",
           not any(owed_statements(erasures(said, prose_now), {rid: said})))
    partial = {**said, "verdict": other}
    owed_p, stranded_p = owed_statements(erasures(partial, prose_now), {rid: {**prose_now}})
    verify("history restore: prose that argued ANOTHER verdict is stranded, never put back under the row's (R1-2)",
           not owed_p and stranded_p == {rid: other}, f": {owed_p} {stranded_p}")
    owed_p, stranded_p = owed_statements(erasures(said, prose_now) + erasures(partial, prose_now), {rid: {**prose_now}})
    verify("history restore: a later erasure under another verdict strands the row only, it is owed nothing (PB3808)",
           not owed_p and stranded_p == {rid: other}
           and not restore_records({}, owed_p, {rid: {**prose_now}}, schema), f": {owed_p} {stranded_p}")

    # AN OLDER EDITION'S WITNESS BEFORE ITS VERDICT (place_witnesses.py): the writer at 1985, asked of
    # planted rows. A CHANGED or REMOVED rule's change record is its adjudication, so a witness-only record joins it with
    # no verdict; a KEPT rule's test is its chain's, and a rule with no change record has no adjudication to join.
    ed85 = schema.edition(1985)
    rid85, place = "1985-GR-VI.6.18.4-1", "conformance:cases/VI.6.18@1985-INSPECT-STATEMENT/1985-GR-VI_6_18_4-1"
    targets85 = {"SR-1": {"rule-id": "SR-1", "state": "OK", "editions": "85,2002,2014,2023", "rule-digest": "d1"}}
    change = {"edition": ed85.next_held, "bridge": ed85.bridged, "source": "planted"}
    # A record into `to` rules carries their digests, stamped as the writer stamps them.
    from lineage import target_digests
    into = {"to": ["SR-1"], "digests": target_digests(["SR-1"], targets85)}
    changed85 = {"rule-id": rid85, "verdict": "", "next": {**change, "kind": "CHANGED", **into, "reason": "x"}}
    removed85 = {"rule-id": rid85, "verdict": "", "next": {**change, "kind": "REMOVED", "to": [], "reason": "gone"}}
    kept85 = {"rule-id": rid85, "verdict": "", "next": {**change, "kind": "KEPT", **into}}
    witness85 = {"rule-id": rid85, "test-ref": place}

    def errors85(on: dict[str, Any]) -> list[str]:
        return validate([(pathlib.Path("self-test"), 0, witness85)], schema, {rid85: "GR"}, {rid85: on}, ed85, targets85)

    verify("writer at 1985: a witness-only record is accepted on a CHANGED row and on a REMOVED row with no verdict",
           not errors85(changed85) and not errors85(removed85), f": {errors85(changed85)} {errors85(removed85)}")
    verify("writer at 1985: ... and accepted on a KEPT row as its own-edition witness (kb/Work PB5675), but a unit test, "
           "which runs at no older edition, is refused there",
           not errors85(kept85) and any("run at no older edition" in e for e in validate(
               [(pathlib.Path("self-test"), 0, {**witness85, "test-ref": "unit:SelfTest.Planted"})], schema,
               {rid85: "GR"}, {rid85: kept85}, ed85, targets85)), f": {errors85(kept85)}")
    own_kept = [validate([(pathlib.Path("self-test"), 0, {**witness85, "verdict": "CONFORMS", **more})], schema,
                         {rid85: "GR"}, {rid85: kept85}, ed85, targets85)
                for more in ({}, {"code-location": "scripts/spec/lineage.py#state_of", "notes": "planted"})]
    verify("writer at 1985: ... and a KEPT row takes a verdict of its own beside its change record, with the code read "
           "every CONFORMS owes and not without it",
           any("requires a non-empty 'code-location'" in e for e in own_kept[0]) and not own_kept[1], f": {own_kept}")
    verify("writer at 1985: ... and refused on a row with no change record (nothing adjudicated to join)",
           any("needs a row that is already adjudicated" in e for e in errors85({**changed85, "next": {}})))
    # An own verdict recorded while the rule had no candidate pair becomes a KEPT row when the pair appears;
    # the KEPT record empties the verdict, which is no statement loss: it moved to the chain.
    own85 = {"rule-id": rid85, "verdict": "CONFORMS", "test-ref": place, "notes": "own verdict from a pointer"}
    to_kept = {"rule-id": rid85, "verdict": "", "notes": "KEPT now: its read answers the pair's flags",
               "next": {**change, "kind": "KEPT", **into}}
    loss = [e for e in validate([(pathlib.Path("self-test"), 0, to_kept)], schema, {rid85: "GR"}, {rid85: own85}, ed85,
                                targets85) if "would go from" in e]
    verify("writer at 1985: an own verdict becoming KEPT gives its verdict to the chain (no statement loss)", not loss,
           f": {loss}")
    emptied = {**own85, "verdict": "", "next": {**change, "kind": "CHANGED", **into, "reason": "x"}}
    verify("the one definition: ... but a verdict emptied on a row that is not chained is still a statement loss",
           [x.field for x in statement_losses(own85, emptied, schema, None)] == ["verdict"]
           and not statement_losses(own85, {**own85, "verdict": "", "next": to_kept["next"]}, schema, True))
    # kb/Work PB5822: a KEPT row's derivation OF ITS OWN, written through the one predicate (`lineage.derivation_refusals`)
    # against a planted schema whose derivation reads a fabricated register and catalog.
    from inventory_schema import DerivationRow
    ds = Schema(raw_schema())
    assert ds.derivation is not None
    drv85 = ds.derivation.anchor_template.replace("{rule-id}", rid85)
    ds._catalog = {rid85: (1985, "The effect of the INSPECT statement on overlapping operands is undefined.")}
    ds._register_items = set()
    ds.derivation._undefined, ds.derivation._refuters = {}, {}

    def drv_errors(rec: dict[str, Any], on: dict[str, Any], quote: str = "on overlapping operands is undefined",
                   targets: dict[str, dict[str, Any]] = targets85) -> list[str]:
        ds.derivation._register = {f"DRV-{rid85}": DerivationRow(f"DRV-{rid85}", "undefined-in-rule", f'"{quote}"', "",
                                                                 "claude: 2026-11-12", "—")}
        return validate([(pathlib.Path("self-test"), 0, {"rule-id": rid85, **rec})], ds, {rid85: "GR"}, {rid85: on},
                        ed85, targets)

    def coded(errs: list[str]) -> list[str]:
        """The stable refusal codes the writer printed (`[<code>] <message>`), sorted."""
        return sorted(m.group(1) for e in errs if (m := re.search(r": \[([a-z0-9-]+)\] ", e)))

    open85 = {"SR-1": {**targets85["SR-1"], "state": "GAP"}}
    derived85 = {**kept85, "derivation": drv85}
    verify("writer at 1985 (PB5822): a derivation of its own on a KEPT row with a closed chain is accepted",
           not drv_errors({"derivation": drv85}, kept85))
    verify("writer at 1985 (PB5822): ... refused when the arm's check fails against the row's own catalog text",
           coded(drv_errors({"derivation": drv85}, kept85, "the effect of overlapping is undefined")) == ["quote-not-in-rule"])
    verify("writer at 1985 (PB5822): ... refused beside a spec-derived test-ref of its own (refusal 1)",
           coded(drv_errors({"derivation": drv85, "test-ref": place}, kept85)) == ["has-spec-derived-test"])
    chain_open = drv_errors({"derivation": drv85}, kept85, targets=open85)
    verify("writer at 1985 (PB5822): ... refused while its chain is not closed, under the stable code",
           coded(chain_open) == ["verdict-does-not-resolve"] and "its chain is not closed" in chain_open[0])
    verify("writer at 1985 (PB5822): withdrawing it is a loss while the chain is closed, and accepted once it opens",
           any("'derivation' would go from" in e for e in drv_errors({"derivation": ""}, derived85))
           and not drv_errors({"derivation": ""}, derived85, targets=open85))
    with contextlib.redirect_stdout(io.StringIO()) as seen:
        lost = check("HEAD", ds, lambda _b, y: {older: [derived85], ed85.next_held: list(targets85.values())}.get(y, []),
                     lambda y: {older: [kept85], ed85.next_held: list(targets85.values())}.get(y, []), no_git, no_splits)
    verify("WITNESS LOSS (PB5822): a KEPT row's derivation erased while its chain is closed turns the audit red",
           lost == 1 and f"ERASED   {rid85} derivation" in seen.getvalue(),
           "" if lost == 1 else seen.getvalue()[-300:])
    verify("... and the naive reading (no chain) would have excused it: the chain is what makes it a loss",
           not statement_losses(derived85, kept85, ds) and statement_losses(derived85, kept85, ds,
                                                                             chain_of(kept85, ed85, ds, targets85)))
    read85 = {**changed85, "verdict": "CONFORMS", "code-location": "src/Planted.cs#PlantedSymbol", "notes": "Read."}
    for on in (changed85, removed85, read85):
        got = {**on, **merged(on, witness85, schema, ed85)}
        verify(f"writer at 1985: the witness joins a {on['next']['kind']} row "
               f"{'with' if on['verdict'] else 'without'} a verdict, its verdict, code-location and next untouched",
               not errors85(on) and got["test-ref"] == place
               and all(got.get(k) == on.get(k, ed85.blank()[k]) for k in ("verdict", "code-location", "next")), f": {got}")
    print(f"=== SELF-TEST: {'GREEN' if not fails else f'RED ({fails})'} ===")
    return 1 if fails else 0


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    mode = ap.add_mutually_exclusive_group(required=True)
    mode.add_argument("--check", action="store_true",
                      help="gate the working tree against --base (default: the merge-base with main)")
    mode.add_argument("--history", action="store_true", help="report every witness removal in git history")
    mode.add_argument("--self-test", action="store_true", help="prove the check fires on a planted loss")
    ap.add_argument("--base", help="the revision --check compares against")
    ap.add_argument("--since", help="--history: only commits after this revision")
    ap.add_argument("--restore-batch", help="--history: write a record_verdicts batch of every witness and statement owed back")
    args = ap.parse_args()
    schema = load_schema()
    if args.self_test:
        return self_test(schema)
    if args.history:
        return run_history(args, schema)
    return check(args.base or default_base(), schema)


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
