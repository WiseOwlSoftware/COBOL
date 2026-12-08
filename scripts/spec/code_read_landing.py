#!/usr/bin/env python3
"""THE LANDING CHECK OF THE CODE READS (kb/Work PB6056, PB6090; DESIGN-spec-conformance-review.md section 10.6.1;
DESIGN-test-build-ci.md section 3.17.2): a landing may not move the code a stored code read names, nor change the rule text
a stored code read covers.

    python scripts/spec/code_read_landing.py [--rev REV] [--base BASE] [--root DIR]

`enqueue.py checks` runs it from the MERGED head's own tree (like `work.py check`), with `--rev <head> --base origin/main`.
Exit 0 passes; exit 1 refuses, naming the rows and the remedy; any other exit is "could not run", never a pass.

WHY (kb/Work PB6053, PB6056). A code read is evidence at its pin, and a read whose code moved is owed a RE-READ
(`code_reads.moved_since`, kb/Work PB5863): the gate's CODE READS audit prints it as information and is never red for it,
because the tree moves and a read is not wrong for being old. But `edition_status.py` counts the same row as a term of its
CODE READS part, so a landing that deletes or renames a member a read names re-opens the edition with every check green,
and nothing told the lane that landed it (PB2635, 5 rows; PR #1946, 2 rows, on 2026-11-22). The audit audits one tree and
cannot know what main reads; the landing knows both trees, so the rule is here.

THE RULE. The change from `--base` (origin/main) to `--rev` (the merged head) is refused when it moves a member a stored
read of an older edition names (`code_reads.moved_by`: an entry that resolves in the base and no longer resolves at the
head), WHATEVER that edition's status on main (kb/Work PB6056, decision 2026-11-22: a pass for an edition that does not
read COMPLETE on main let un-resolved pins accumulate silently while the edition was open for unrelated reasons). A change
that carries the re-read (`code_reads.py import --replace`, whose record names members that resolve at the head) passes;
so does a member moved that no read names. The refusal's remedy is the re-read of the named rows on the branch
(`code_reads.py plan --edition YEAR`, a reader and a refuter, `import --replace`).

ONE REVISION FOR BOTH (kb/Work PB6056 branch review R1-2). The store, the rows and the schema the reads are judged with are
read as committed at `--rev`, the same revision `moved_by` resolves the locations in, never from a working tree: an
uncommitted edit of the store cannot change the verdict.

A PURE MOVE NEEDS NO RE-READ (kb/Work PB6614). A member that moved with its text unchanged is kept by `code_reads.py resite`, which
re-points the read's entry and records it (`resited`); the check judges the head's records, whose entries then resolve, verifies every
stored re-site against the read's pin, and asks a re-site this change records (one the base's record does not hold) its move at the head
(`code_reads.resited_wrong`). A re-site main holds is an ordinary location: a later change to its member is judged like any other. The refusal says which rows are pure moves (one member of
the files the change touched has the text the read saw) and which are owed the re-read.

THE SECOND WAY, A CHANGED RULE TEXT (kb/Work PB6090). A read covers its row only while the row's `rule-digest` is the one the
read recorded (`code_read_store.outcome`: otherwise `stale`, owed a read). A change that corrects a rule's catalog text changes
the digest, so the stored read goes stale and `edition_status.py` gains a code-read term, again with every check green (PR #1953
corrected six 1985 rules; 1985 gained 6 terms). The change from `--base` to `--rev` is also refused when a stored read that
decided its row on base (confirmed or contradicted) leaves the row owed a read at the head (`code_reads.staled_by`, reusing
`outcome` and `owed`), naming each row with both digests; the remedy is the same re-read on the branch (`import --replace`
at the new text), and a branch that carries it passes. One check, one rule: the moved code and the changed text are the two
ways a landing turns a read owed that no diff line shows.

THE SWEEP OF `edition_status.py`'s OTHER TERMS (kb/Work PB6056) is in the note: the inventory GAP, the open notes and the
catalog prose holes are changes a landing makes deliberately (a verdict, a filed note, an edited transcription), visible in
its diff; the moved code is the one term an unrelated landing turns without touching any of them, so it is the one refused.
"""
from __future__ import annotations

import argparse
import pathlib
import sys
from typing import Any, Callable, Iterable, Iterator

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
sys.path.append(str(pathlib.Path(__file__).resolve().parents[1]))  # scripts/, for standard_streams
import code_read_store  # noqa: E402  (the store as committed at a revision: `load_at`)
import code_reads  # noqa: E402  (the predicate `moved_by`, the contexts and records of an edition's reads)
import inventory_schema  # noqa: E402
import inventory_view  # noqa: E402  (an edition's rows as committed at a revision: `inventory_at`)
from standard_streams import ensure_utf8  # noqa: E402

TOOL = "code_read_landing"

Records = dict[str, dict[str, Any]]
#: (the repository root, the revision judged) -> each older held edition's context with the records its store holds AT that
#: revision; a self-test plants others.
Reads = Callable[[pathlib.Path, str], Iterable[tuple[code_reads.Context, Records]]]
#: (year, the repository root, the revision) -> the edition's context as committed at the revision; a self-test plants one.
ContextAt = Callable[[int, pathlib.Path, str], code_reads.Context]
#: What a refusal reports per edition: the rows whose read's code moved, the rows whose read's rule text changed, what a
#: re-site would do for each moved row's entries (kb/Work PB6614), and each stored re-site that does not hold at the head.
Found = tuple[list[code_reads.ReRead], list[tuple[str, str, str]], dict[str, list[code_reads.SiteOption]],
              list[tuple[str, str]]]


class NotRun(Exception):
    """The check could not read what it decides on: never a pass (the caller exits 2)."""


def context_at(year: int, root: pathlib.Path, rev: str) -> code_reads.Context:
    """`year`'s context as committed at `rev`: that commit's schema, its rows and the next held edition's rows."""
    schema = inventory_schema.load_schema(inventory_schema.Tree(root, rev))
    rows = inventory_view.inventory_at(rev, year, root)
    targets = inventory_view.inventory_at(rev, schema.edition(year).next_held, root)
    if rows is None or targets is None:
        raise NotRun(f"{rev} holds no inventory of {year} or of the edition after it: its code reads cannot be judged")
    return code_reads.Context.of(year, root, schema, rows, targets)


def stored_reads(root: pathlib.Path, rev: str, schema: inventory_schema.Schema | None = None,
                 context: ContextAt = context_at) -> Iterator[tuple[code_reads.Context, Records]]:
    """Every older held edition whose store holds a record at `rev`, with its context and those records, all as committed
    at `rev` (`code_read_store.load_at`; never the working tree, R1-2). `schema` defaults to the commit's own."""
    tree = inventory_schema.Tree(root, rev)
    schema = schema or inventory_schema.load_schema(tree)
    for ed in schema.all_editions:
        if ed.held and not ed.newest and (records := code_read_store.load_at(ed.year, tree)):
            yield context(ed.year, root, rev), records


def refusal(year: int, rows: list[code_reads.ReRead], staled: list[tuple[str, str, str]],
            options: dict[str, list[code_reads.SiteOption]] | None = None,
            broken: list[tuple[str, str]] | None = None) -> list[str]:
    """The refusal's lines for one edition: each row whose code moved (the pure moves, which a re-site keeps, apart from the
    rest), each whose rule text changed, each stored re-site that does not hold, and the remedy."""
    options = options or {}
    out = []
    if rows:
        out.append(f"⛔ {TOOL}: this change moves the code {len(rows)} stored code read(s) of edition {year} name, so each "
                   "would be owed a re-read once landed (edition_status.py counts it), whatever the edition's status on main:")
        out += [f"    {r.rule_id}: " + "; ".join(r.moved) for r in rows]
        pure = [r.rule_id for r in rows if options.get(r.rule_id) and all(o.to for o in options[r.rule_id])]
        if pure:
            out.append(f"  RE-SITE, no re-read ({len(pure)} row(s): every moved entry is one member whose text is unchanged, "
                       "kb/Work PB6614, or a member this change did not touch in a file it renamed, kb/Work PB6832, or one whose "
                       "text differs only by declarations this change renamed, named, kb/Work PB6839):")
            out += [f"    {rid}: " + "; ".join(f"{o.entry} -> {o.to}{code_reads.renames_text(o.renames)}" for o in options[rid])
                    for rid in pure]
            out.append("    run per row `python scripts/spec/code_reads.py resite --edition "
                       f"{year} RULE-ID` (it checks the text at the read's pin against the new site) and commit the store")
        rest = [r.rule_id for r in rows if r.rule_id not in pure]
        if rest:
            out.append(f"  RE-READ ({len(rest)} row(s): a member whose text changed, that left no unique member of that text, "
                       "or that is no C# member):")
            out += [f"    {rid}: " + "; ".join(f"{o.entry}: {o.why}" for o in options.get(rid, []) if o.to is None) for rid in rest]
    if broken:
        out.append(f"⛔ {TOOL}: {len(broken)} re-site(s) of edition {year} do not hold (a malformed record, a digest that is not the "
                   "member's text at the read's pin, or a re-site this change records whose move does not hold at the head): "
                   "re-site them again or re-read the rows:")
        out += [f"    {rid}: {why}" for rid, why in broken]
    if staled:
        out.append(f"⛔ {TOOL}: this change changes the rule text {len(staled)} stored code read(s) of edition {year} cover, "
                   "so each read goes stale and is owed a read once landed (edition_status.py counts it), whatever the "
                   "edition's status on main:")
        out += [f"    {rid}: the read covers rule-digest {was}, the row's text now digests to {now}" for rid, was, now in staled]
    out.append(f"  REMEDY: a pure move is re-sited (above); every other row is re-read on this branch (`python "
               f"scripts/spec/code_reads.py plan --edition {year}` lists them; a reader and a refuter read the code against the "
               "rule text now, then `code_reads.py import --replace`), and the branch is re-gated; a branch that carries the "
               "re-site or the re-read passes (kb/Work PB6056, PB6090, PB6614).")
    return out


def check(root: pathlib.Path, rev: str, base: str, say: Callable[[str], None] = print,
          reads: Reads = stored_reads, context: ContextAt = context_at) -> int:
    """THE CHECK: 0 passes, 1 refuses. Raises NotRun when it cannot read a tree. `context` gives the edition as committed at
    `base`, which decides whether a read covered its row on main."""
    found: dict[int, Found] = {}
    with code_reads.pins_open(root) as pins:
        for ref in (rev, base):
            if not pins.is_commit(ref):
                raise NotRun(f"{ref} is no commit of the repository at {root}")
        head, before = pins.at(rev), pins.at(base)
        files = None
        renamed = code_reads.renamed_paths(root, base, rev)
        change = code_reads.Change(before, renamed, code_reads.DeclaredRenames(root, base, rev, before, head, renamed))
        # The re-sites main already holds landed with their move proven; only the ones this change records are asked it again
        # (kb/Work PB6614 review R1-1).
        base_records = {c.ed.year: r for c, r in reads(root, base)}
        for ctx, records in reads(root, rev):
            moved = code_reads.moved_by(ctx, records, head, before)
            staled = code_reads.staled_by(ctx, context(ctx.ed.year, root, base), records)
            broken = code_reads.resited_wrong(ctx, records, head, base_records.get(ctx.ed.year, {}), change)
            options: dict[str, list[code_reads.SiteOption]] = {}
            if moved:
                files = code_reads.changed_paths(root, base, rev) if files is None else files
                for r in moved:
                    record = records[r.rule_id]
                    moving = [e for e, _, _ in code_reads.moved_entries(ctx, record, head, before)]
                    options[r.rule_id] = code_reads.resite_options(ctx, record, moving, head, pins.at(record["read"]["pin"]), files, change)
            if moved or staled or broken:
                found[ctx.ed.year] = (moved, staled, options, broken)
    for year, (moved, staled, options, broken) in found.items():
        for line in refusal(year, moved, staled, options, broken):
            say(line)
    if not found:
        say(f"{TOOL}: no stored code read names code this change moves or rule text this change changes")
    return 1 if found else 0


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description="Refuse a landing that moves the code a stored code read names "
                                             "or changes the rule text it covers (kb/Work PB6056, PB6090).")
    ap.add_argument("--rev", default="HEAD", help="the merged head (the tree the reads and their store are judged at)")
    ap.add_argument("--base", default="origin/main", help="main, what the change is measured from")
    ap.add_argument("--root", type=pathlib.Path, default=code_reads.REPO)
    a = ap.parse_args(argv)
    try:
        return check(a.root, a.rev, a.base)
    except NotRun as e:
        print(f"⛔ {TOOL}: NOT RUN: {e}", file=sys.stderr)
        return 2


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
