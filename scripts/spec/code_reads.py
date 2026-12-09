#!/usr/bin/env python3
"""THE CODE READS of an older edition's rules: the tracked record of a rule adjudicated on the CODE at its own edition, by
a reader and a refuter (kb/Work PB5759, PB5683, PB5692; DESIGN-spec-conformance-review.md section 10.6.1).

    python scripts/spec/code_reads.py import --edition YEAR --reads DIR --pin COMMIT [--record DIR] [--replace]
    python scripts/spec/code_reads.py work --edition YEAR RULE-ID PBnnnn          # the mechanism note of a record
    python scripts/spec/code_reads.py adjudicate --edition YEAR RULE-ID --verdict V --reason TEXT --ref PATH [--work PBnnnn]
    python scripts/spec/code_reads.py withdraw --edition YEAR RULE-ID --reason TEXT  # remove a read defective as a read
    python scripts/spec/code_reads.py plan --edition YEAR [--witnessed] [--json]  # the KEPT rows owed a read, and the re-reads
    python scripts/spec/code_reads.py verify-pins --edition YEAR                  # every stored read resolved at its own pin
    python scripts/spec/code_reads.py resite --edition YEAR RULE-ID [--from ENTRY --to LOCATION] [--base REV]
                                                                                  # a PURE MOVE: re-point the read, no re-read
    python scripts/spec/code_reads.py --check [YEAR]                              # the gate's CODE READS audit

WHY (kb/Work PB5692's ruling, 2026-11-15). A verdict shared from the 2023 adjudication does not close a 1985 row: every
KEPT row needs a verdict adjudicated on the code at its own `--std`. The reads arrive as the pipeline's files (the briefs
`BRIEF-coderead.md` and `BRIEF-coderead-refuter.md`): `<slice>.json` = `{edition, records[]}` from the reader and
`<slice>-refute.json` = `{cases[]}` from the refuter, who attacks every CONFORMS. A read compares a rule with the compiler,
not two texts, so it has no place in a lineage read record (`lineage_reads.py`, SAME / DIFFERENT / DOUBTFUL), and a KEPT row
holds no verdict of its own (`lineage.next_errors`). It is kept HERE, beside the row, until the switch (kb/Work PB5682)
folds it in: `tests/version-matrix/code-reads-<year>/<rule-id>.json`, one file per rule, written only by this module
(`inventory_store.write_store`, the one writer of a one-file-per-rule store). No row's state changes here.

THE RECORD holds the read as the two agents gave it and nothing invented: `reader` (the reader's record, verbatim) and
`refuter` (the refuter's case, verbatim; absent for a non-conforming read, which the refuter does not attack); `rule-digest`
(the catalog digest of the rule's text when the read was imported, `inventory_view.rule_digest`); `read` (the `pin`, the
commit the code was read at, which the import is told; the `slice`; `sources`, the SHA-256 of each source file's content;
`imported`, the SHA-256 of each part the record holds, so a hand edit of a held part is red, the lineage_reads lesson of
PB5597 review R1-6); `adjudication` (`verdict`, `reason`, `ref`, a tracked file; written by `adjudicate` only); `work` (the
kb/Work note of the mechanism, required of a contradicted record; written by `work` or `adjudicate`). What the reader's
record must carry is `READER_REQUIRED` and `reader_problems`, decided field by field from the reader brief; a missing or
malformed required field refuses the whole import, naming the slice, the rule and the field.

THREE ACCEPTANCES beyond the inventory's shape (kb/Work PB5759, the Mythos lane's decision of 2026-11-15: nothing is read twice
and no fact is dropped; PB5842 the third). (3) A CITATION OF ANOTHER HELD EDITION is accepted and checked against its own
edition's text (`citation_problems`), beside at least one citation of the rule's own edition, of the edition its catalog
citation names, or of `§1989:`; a read that cites only another edition is refused, naming the rule. (1) A REMARK AFTER A LOCATION: a `code-location` entry may be `path#Member (a remark)`, one
parenthesised remark after white space (`take_remarks`); the record holds the location list in the inventory's shape and the
remarks in the reader's `location-remarks` map, location to remark, and the remark decides nothing. (2) A READER WHO DID NOT
DECIDE: the verdict `UNDECIDED` is accepted as "no verdict" (`code_read_store.READER_UNDECIDED`): the record is `undecided`.
Anything else outside the schema's verdicts, or in a `code-location` entry, is refused.

THE OUTCOME OF A RECORD is ONE function, `code_read_store.outcome` (confirmed, contradicted, undecided, stale), which
the audit, the view and the planner all ask; the store's reader and writer live beside it, in the half the inventory view
imports (`code_read_store.py`, whose docstring says why the code reads are two files).

A READ IS EVIDENCE AT ITS PIN (kb/Work PB5863). The import resolves every `code-location` entry in the tree of the commit
the code was read at (`code_location.PinnedTree`, by the rule the gate holds the inventory's rows to: `code_location` is its
Python twin, kept one rule by a parity fixture and a whole-tree comparison in the C# gate) and refuses a slice with an
entry that does not resolve there, naming the rule, the entry and the pin. That is the only time a read's locations are
judged: code moves, and a read made at an older commit is not wrong because it did, it is OLD. `moved_since` (an entry no
longer resolves in the working tree, or is declared in its file at the pin and only mentioned there now, kb/Work PB6212) puts such a row in `plan`'s RE-READ group beside a contradicted read whose fix has
landed (`fixed_since`), each with its reason; nothing is red for it. `verify-pins` is the hand verb that resolves every
stored record at its own pin (the records imported before the rule); it is not part of `--check`, because a pin's commit
may be absent from a shallow checkout.

THE AUDIT (`--check`, the gate's CODE READS) reads every store of an older held edition and is RED on: a record that does
not parse to the shape (`record_problems`, the import's own checks); a rule the edition does not have; a citation that
does not parse (`citation.parse`), is of an edition the repository does not hold, does not check (`cite.resolve`), or a
read none of whose citations is of the rule's own edition, its catalog citation's or `§1989:`; a code-location of no inventory shape
(`inventory_schema.witness_shape_error`); a held part edited since its import; a digest of the wrong shape; an
adjudication whose `ref` is no file of the tree; a contradicted record whose `work` is no note of kb/Work, or is a note
already `landed` at the record's own pin (`landed_at_pin_problem`). Stale, undecided and owed are counted, never red, and so
are the reads owed a RE-READ (`reread`: fixed since, kb/Work PB5854, or moved since, kb/Work PB5863).

A PURE MOVE IS RE-SITED, NOT RE-READ (kb/Work PB6614; DESIGN-spec-conformance-review.md 10.6.1). A member that moved with its text
unchanged (an extraction, a split of a god class) owes a re-read of code nobody has to read again. `resite` re-points the entry
the read names to the member's new location and records it in the record's `resited` list ({from, to, digest}, appended beside the
held parts, whose `imported` digests it leaves alone): it requires that the member's text at the READ'S PIN, at the entry as
the reader named it, digests (`code_location.CSharpSymbols.member_digest`: the tokens of the member's declaration and body) to the
text at the new location in the tree, that the member is declared once at the pin and no longer at the old location, and, when it
finds the new location itself, that exactly one member of the files the change touched has that text. THE SECOND LAWFUL MOVE
(kb/Work PB6832; `renamed_unchanged`): the change RENAMED the member's file (git's rename record) and did not touch the member
(its text digest at the change's base, old path, is its digest in the tree, new path, same symbol). The member may have been
edited on main since the read's pin: main keeps such a read as it stands, and a rename that changed nothing of it keeps it too; a read re-sited earlier and
moved AGAIN is asked from the file it is sited in now (`sited_entries`), which is the one git's rename record names (kb/Work PB6839: the C# emitters' second move,
CodeGen to Backend.CSharp to Lowering, left 464 reads refused until the rename was read from the site, not the first spelling). Every consumer of a read's
locations (`moved_since`, `moved_by`, the plan, `edition_status.py`) asks `sited_entries`, so the one location resolver is unchanged.
The move conditions belong to the change that records the re-site: `resite` asks them, and so does the landing check of a re-site
new since its base (`resited_wrong`). THE THIRD LAWFUL MOVE (kb/Work PB6839; `DeclaredRenames`, `text_renames`): the member's
text differs from the text the move compares (the pin's, or the base's in a renamed file) ONLY by identifiers the same change
renamed at their DECLARATION: token for token, each differing token an identifier, one old name always to one new name, the old
name declared at the base and nowhere at the head, the new one declared at the head and nowhere at the base, in its place (a file
that declared the old name, at its path or the one git renamed it to; a type, a member, a field, a parameter:
`code_location.CSharpSymbols.declares`). Any other token difference (a call, an argument, a literal, a
name the change did not rename at its declaration) is an edit, and the read is re-read. The renames are named in the refusal's
RE-SITE lines and by `resite`. `--check` and the landing verify every stored re-site only in what depends on the record and
the pin (`resite_record_problems`: its shape, its entries, the member's digest at the pin); once landed, its `to` is an ordinary
location, owed a re-read when it stops resolving and kept while it resolves (kb/Work PB6614 review R1-1).

THE LANDING, NOT THE AUDIT, REFUSES A MOVE OF A READ'S CODE OR A CHANGE OF ITS RULE TEXT (kb/Work PB6056, PB6090). The audit holds one tree, so a read owed a re-read
is information to it; `edition_status.py` counts the same row, so a landing that moves a member a read names re-opens the edition with
every check green. `moved_by` (the change from a base to a head: the entries that resolve in the base and not in the head) is the
predicate, and `code_read_landing.py` the landing check that asks it (the merged head's own copy, run by `enqueue.py checks`), for every
edition whatever its status on main, with the store read at the head it judges. `staled_by` is the second predicate (a change that
corrects a rule's catalog text changes its `rule-digest`, the read goes `stale` and is owed a read): the same check asks it.
"""
from __future__ import annotations

import argparse
import contextlib
import dataclasses
import json
import pathlib
import re
import subprocess
import sys
from collections import Counter
from typing import Any, Callable, Iterable, Iterator, Mapping

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import audit_witness_loss  # noqa: E402  (THE reader of git's rename record: `renamed_from_name_status`)
import cite  # noqa: E402  (THE checker of a citation)
import citation  # noqa: E402  (THE citation parser)
import code_location  # noqa: E402  (THE resolver of a code-location, the gate's rule: at a pin and in the working tree)
import code_read_store as store  # noqa: E402  (the store, the outcome, the counts: the view's half)
from code_read_store import CONFIRMED, CONFORMS, CONTRADICTED, OUTCOMES, READER_UNDECIDED, UPHELD  # noqa: E402
import inventory_schema  # noqa: E402  (the editions, the verdict vocabulary, the code-location shape)
import inventory_view  # noqa: E402  (each edition's rows and their digests)
import lineage  # noqa: E402  (which rows are KEPT, and a row's own witnesses)
import lineage_reads  # noqa: E402  (the content digest every read record carries, and the refuter's vocabulary)
import work as register  # noqa: E402  (THE reader of a kb/Work note's frontmatter: `read_note`)
from inventory_schema import Edition, Schema  # noqa: E402
sys.path.append(str(pathlib.Path(__file__).resolve().parents[1]))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402

TOOL = "code_reads"
REPO = inventory_schema.REPO
WORK_DIR = "kb/Work"

#: The refuter's verdicts: the one vocabulary every refuter brief of the repository uses (`lineage_reads`).
REFUTATIONS = lineage_reads.REFUTE_VERDICTS
#: The refuter's verdict that must say the right verdict (`corrected`).
OVERTURNED = "OVERTURNED"
#: The causes a non-conforming reader names (the reader brief's step 5): (a) another arm at this edition, (b) the same
#: failure at every edition, (c) the rule covers more or less in this edition.
CAUSES = ("a", "b", "c")
#: A slice's name: any label a file can carry that pairs `<name>.json` with `<name>-refute.json`.
SLICE = re.compile(r"\A[A-Za-z0-9][A-Za-z0-9_.-]*\Z")
REFUTE_SUFFIX = "-refute"
SHA256 = re.compile(r"\A[0-9a-f]{64}\Z")
PIN = re.compile(r"\A[0-9a-f]{40}\Z")
NOTE = re.compile(r"\APB[0-9]+\Z")
#: The status of a note whose fix has landed (the register's own word).
LANDED = "landed"

#: The keys every record has (`code_read_store.RECORD_KEYS` are all it may have).
RECORD_KEYS = store.RECORD_KEYS
REQUIRED_KEYS = ("rule-id", "rule-digest", "read", "reader")
#: The reader's text fields every record carries non-empty (the reader brief's record): its step 1's sentence, how the
#: rule's behaviour differs by edition, what its witnesses cover and its notes.
READER_TEXT = ("requirement", "behaviour-differs-by-edition", "witnesses-cover", "notes")
#: ... and the ones a NON-CONFORMING read carries non-empty (step 5: the minimal program, the expected result quoted from
#: the text, the compiler's output, the harm, the cause, and the note searched for or "none").
NONCONFORMING_TEXT = ("harm", "repro", "expected", "observed", "known_note")
#: The reader's fields that are text when present, possibly empty (a CONFORMS read leaves its defect fields empty).
READER_OPTIONAL_TEXT = ("edition-search", "cause", "at-2023") + NONCONFORMING_TEXT
#: The key the IMPORT adds to a reader's record when a `code-location` entry carried a remark; a reader's file never has it.
REMARKS_KEY = "location-remarks"
PROBE_TEXT = ("class", "file", "printed", "expected")
REFUTER_TEXT = ("classes", "evidence")


class ReadError(ValueError):
    """A read no record can hold: its slice, its rule and what is wrong."""


@dataclasses.dataclass(frozen=True)
class Context:
    """What a record is judged against: its edition, the schema, the edition's rows by id (each a catalog rule with its
    `rule-digest` and its `citation`, `inventory_view.inventory`) and the tree whose kb/Work and files a record names."""
    ed: Edition
    schema: Schema
    rows: dict[str, dict[str, Any]]
    root: pathlib.Path = REPO
    #: The verdict each chained row shares with its chain at the next held edition, by id (`code_read_store.shared_verdicts`)
    shared: dict[str, str] = dataclasses.field(default_factory=dict)

    @classmethod
    def of(cls, year: int, root: pathlib.Path = REPO, schema: Schema | None = None,
           rows: Iterable[dict[str, Any]] | None = None,
           targets: Iterable[dict[str, Any]] | None = None) -> "Context":
        """The context of the older held edition `year`; the newest edition is refused: its rows carry their own verdicts.
        `rows` and `targets` (the next held edition's rows) are the working tree's views by default; a caller that judges a
        commit passes that commit's (`inventory_view.inventory_at`, as `code_read_landing.stored_reads` does)."""
        schema = schema or inventory_schema.load_schema()
        ed = schema.edition(year)
        if ed.newest:
            raise SystemExit(f"{TOOL}: {year} is the newest held edition: its rows carry their own verdicts, and it has no "
                             "store of code reads")
        if CONFORMS not in schema.verdicts:
            raise SystemExit(f"{TOOL}: the schema's verdicts {sorted(schema.verdicts)} lack {CONFORMS}, the verdict a code "
                             "read confirms")
        rows = inventory_view.inventory(year, schema) if rows is None else rows
        by_id = {r["rule-id"]: r for r in rows}
        targets = inventory_view.inventory(ed.next_held, schema) if targets is None else targets
        return cls(ed, schema, by_id, root, store.shared_verdicts(by_id, schema, {r["rule-id"]: r for r in targets}))


# -- the shape of a read: the ONE place the reader's and the refuter's records are checked ------------------------------

def _text(case: dict[str, Any], key: str, required: bool) -> str | None:
    """Why `case[key]` is not text (non-empty when `required`), or None."""
    v = case.get(key)
    if v is None and not required:
        return None
    if not isinstance(v, str) or (required and not v.strip()):
        return f"`{key}` must be {'a non-empty string' if required else 'a string'}, not {v!r}"
    return None


def citation_problems(cites: Any, rule: dict[str, Any], year: int, held: Iterable[int] = ()) -> list[str]:
    """Why a reader's `citations` do not stand: each a `{cite, check}` whose `cite` parses (`citation.parse`), is of a text
    the repository holds and checks (`cite.resolve`, the structure: clause, rule list, ordinal, sub-item). THREE EDITIONS
    ANCHOR a read: the rule's own (`year`), the one the catalog's own `citation` of the rule names, and the 1989 amendment
    (`§1989:`); a read must carry at least one citation of them, because a read that cites only another edition judged
    nothing by its own text. A citation of ANOTHER held edition (`held`, the schema's years) is accepted beside them and is
    checked against its own edition's text exactly as the others are (kb/Work PB5842: a defect wrong at 2023 too is cited
    at 2023)."""
    if not isinstance(cites, list) or not cites:
        return [f"`citations` must be a non-empty list of {{cite, check}}, not {cites!r}"]
    anchors = {year, 1989}
    try:
        anchors.add(citation.parse(rule["citation"]).edition)
    except (KeyError, citation.CitationError):
        pass   # a catalog row with no citation of its own: only the edition's
    allowed = anchors | set(held)
    anchored = False
    out = []
    for c in cites:
        if not isinstance(c, dict) or (bad := _text(c, "cite", True) or _text(c, "check", True)):
            out.append(f"a citation is a {{cite, check}} of two non-empty strings, not {c!r}")
            continue
        try:
            parsed = citation.parse(c["cite"])
        except citation.CitationError as e:
            out.append(f"citation {c['cite']!r} does not parse: {e}")
            continue
        if parsed.edition not in allowed:
            out.append(f"citation {c['cite']!r} is of {parsed.edition}, an edition the repository does not hold "
                       f"({sorted(allowed)})")
            continue
        if (v := cite.resolve(parsed)).kind != "ok":
            out.append(f"citation {c['cite']!r} does not check: {v.kind}: {v.message}")
            continue
        anchored = anchored or parsed.edition in anchors
    if not anchored and not out:
        out.append(f"no citation is of the rule's own text ({sorted(anchors)}): a read that cites only another edition "
                   f"judged nothing by {rule.get('rule-id', 'its rule')}'s own text")
    return out


def _entries(location: str, sep: str) -> tuple[list[str], str | None]:
    """The entries of a `code-location` (split at `sep` outside parentheses, each trimmed, the empty ones dropped), or why
    its parentheses do not balance."""
    out, depth, start = [], 0, 0
    for i, ch in enumerate(location):
        if ch == "(":
            depth += 1
        elif ch == ")":
            depth -= 1
            if depth < 0:
                return [], f"`code-location` has a ')' with no '(' ({location!r})"
        elif ch == sep and depth == 0:
            out.append(location[start:i])
            start = i + 1
    if depth:
        return [], f"`code-location` has a '(' that is never closed ({location!r})"
    out.append(location[start:])
    return [e for e in (e.strip() for e in out) if e], None


def split_remark(entry: str) -> tuple[str, str | None, str | None]:
    """(location, remark, problem) of one `code-location` entry: `path#Member`, or `path#Member (remark)`: white space and
    ONE parenthesised remark, balanced inside, ending the entry. The location is not judged here (its shape is the
    schema's); a remark with no location, an empty one, a second one, text after the closing parenthesis and a '(' not
    preceded by white space are the problems."""
    if "(" not in entry:
        return entry, None, None
    i = entry.index("(")
    location = entry[:i].rstrip()
    if not location:
        return "", None, f"a remark with no location: {entry!r}"
    if not entry[i - 1].isspace():
        return location, None, f"the remark must follow its location after white space: {entry!r}"
    depth = 0
    for j in range(i, len(entry)):
        depth += (entry[j] == "(") - (entry[j] == ")")
        if depth == 0:
            if entry[j + 1:].strip():
                return location, None, f"text after the closing parenthesis of the remark (one remark only): {entry!r}"
            remark = entry[i + 1:j].strip()
            return (location, remark, None) if remark else (location, None, f"an empty remark: {entry!r}")
    return location, None, f"unbalanced parenthesis: {entry!r}"


def take_remarks(case: dict[str, Any], ctx: Context) -> tuple[dict[str, Any], list[str]]:
    """The reader's record `case` as a record holds it: its `code-location` the locations alone (the inventory's shape),
    the remarks in `location-remarks` (location to remark), and the problems of the entries (each naming the text). A
    `code-location` that is no string is left for `reader_problems`; a file that already carries `location-remarks` is
    refused (the import derives it)."""
    location = case.get("code-location")
    if REMARKS_KEY in case:
        return case, [f"`{REMARKS_KEY}` is derived by the import from the remarks of `code-location`; a reader's file has none"]
    if not isinstance(location, str):
        return case, []
    sep = ctx.schema.code_location_sep.strip()
    entries, problem = _entries(location, sep)
    if problem:
        return case, [problem]
    locations: list[str] = []
    remarks: dict[str, str] = {}
    problems: list[str] = []
    for entry in entries:
        loc, remark, bad = split_remark(entry)
        if bad:
            problems.append(f"`code-location`: {bad}")
            continue
        locations.append(loc)
        if remark is not None:
            if loc in remarks:
                problems.append(f"`code-location`: {loc!r} carries two remarks (second: {entry!r})")
            remarks[loc] = remark
    if problems or not remarks:
        return case, problems
    return {**case, "code-location": f"{sep} ".join(locations), REMARKS_KEY: remarks}, []


def reader_problems(case: Any, ctx: Context) -> list[str]:
    """Why the reader's record `case` is no read a record can hold (every problem, each naming its field). The rule must be
    a rule of the edition; the verdict one of the inventory schema's; every site of the code-location of the inventory's
    shape (the schema's `requires` of the verdict says whether it may be empty)."""
    if not isinstance(case, dict):
        return [f"a reader's record is a map, not {type(case).__name__}"]
    out = [e for k in READER_TEXT if (e := _text(case, k, True))]
    out += [e for k in READER_OPTIONAL_TEXT if (e := _text(case, k, False))]
    rid = case.get("rule-id")
    rule = ctx.rows.get(rid) if isinstance(rid, str) else None
    if rule is None:
        out.append(f"`rule-id` {rid!r} is no rule of the {ctx.ed.year} catalog")
    verdict = case.get("verdict")
    if verdict not in ctx.schema.verdicts and verdict != READER_UNDECIDED:
        out.append(f"`verdict` {verdict!r} is not one of the inventory's verdicts {sorted(ctx.schema.verdicts)} "
                   f"or {READER_UNDECIDED} (the reader did not decide)")
    location = case.get("code-location")
    sites: list[str] = []
    if not isinstance(location, str):
        out.append(f"`code-location` must be a string, not {location!r}")
    else:
        sites = ctx.schema.split(location, ctx.schema.code_location_sep)
        if not sites and verdict in ctx.schema.verdicts and "code-location" in ctx.schema.requires(verdict):
            out.append(f"`code-location` is empty, and a {verdict} read names the code")
        out += [f"`code-location`: {e}" for s in sites
                if (e := inventory_schema.witness_shape_error("code-location", s, ctx.schema))]
    if (remarks := case.get(REMARKS_KEY)) is not None:
        if not isinstance(remarks, dict) or not all(
                k in sites and isinstance(v, str) and v.strip() for k, v in remarks.items()):
            out.append(f"`{REMARKS_KEY}` maps a location of `code-location` to its non-empty remark, not {remarks!r}")
    consulted = case.get("edition-consulted")
    if not isinstance(consulted, list):
        out.append(f"`edition-consulted` must be a list of {{site, switches, same-arm-as-latest}}, not {consulted!r}")
    else:
        for e in consulted:
            if not (isinstance(e, dict) and not _text(e, "site", True) and not _text(e, "switches", True)
                    and isinstance(e.get("same-arm-as-latest"), bool)):
                out.append(f"an `edition-consulted` entry is {{site, switches, same-arm-as-latest (a boolean)}}, not {e!r}")
        if not consulted and not (case.get("edition-search") or "").strip():
            out.append("`edition-consulted` is empty and `edition-search` does not say how the reader looked")
    probes = case.get("probes")
    if not isinstance(probes, list) or not probes:
        out.append(f"`probes` must be a non-empty list (a rule with no probe is not decided), not {probes!r}")
    else:
        out += [f"a probe is {{{', '.join(PROBE_TEXT)}}} of strings, its class and file non-empty, not {p!r}"
                for p in probes if not isinstance(p, dict) or any(_text(p, k, k in ("class", "file")) for k in PROBE_TEXT)]
    if not isinstance(case.get("seeded"), bool):
        out.append(f"`seeded` must be a boolean (the case's own value), not {case.get('seeded')!r}")
    if rule is not None:
        out += citation_problems(case.get("citations"), rule, ctx.ed.year,
                                 [e.year for e in ctx.schema.all_editions if e.held])
    if verdict in ctx.schema.verdicts and verdict not in ctx.schema.resolving:   # a resolving verdict (CONFORMS, a documented
        # decline) and an UNDECIDED reader owe no defect (kb/Work PB5865)
        out += [e for k in NONCONFORMING_TEXT if (e := _text(case, k, True))]
        if (case.get("cause") or "").strip() not in CAUSES:
            out.append(f"a {verdict} read names its `cause`, one of {CAUSES}, not {case.get('cause')!r}")
        elif case["cause"].strip() == "b" and (e := _text(case, "at-2023", True)):
            out.append(f"a cause (b) read says what its repro does at the newest edition: {e}")
    return out


def refuter_problems(case: Any) -> list[str]:
    """Why the refuter's case `case` is no refutation a record can hold (every problem, each naming its field)."""
    if not isinstance(case, dict):
        return [f"a refuter's case is a map, not {type(case).__name__}"]
    out = [e for k in REFUTER_TEXT if (e := _text(case, k, True))]
    out += [e for e in (_text(case, "rule-id", True), _text(case, "corrected", False)) if e]
    if case.get("refutation") not in REFUTATIONS:
        out.append(f"`refutation` {case.get('refutation')!r} is not one of {REFUTATIONS}")
    elif case["refutation"] == OVERTURNED and (e := _text(case, "corrected", True)):   # a DOUBTFUL says why, never an
        out.append(f"an {OVERTURNED} says the right verdict: {e}")                    # invented verdict (kb/Work PB5865)
    missed = case.get("edition-sites-missed")
    if not isinstance(missed, list) or not all(isinstance(s, str) and s.strip() for s in missed):
        out.append(f"`edition-sites-missed` must be a list of non-empty strings, not {missed!r}")
    return out


# -- the record -----------------------------------------------------------------------------------------------------------

def record_of(case: dict[str, Any], refute: dict[str, Any] | None, rule_digest: str, pin: str, slice_name: str,
              sources: dict[str, str]) -> dict[str, Any]:
    """The record of one read: the reader's and the refuter's parts verbatim, the digest of each, and where they came from."""
    parts = {"reader": case, **({"refuter": refute} if refute is not None else {})}
    return {"rule-id": case["rule-id"], "rule-digest": rule_digest,
            "read": {"pin": pin, "slice": slice_name, "sources": sources,
                     "imported": {k: lineage_reads.digest(v) for k, v in parts.items()}},
            **parts}


def work_problem(work: Any, root: pathlib.Path) -> str | None:
    """Why `work` names no note of the work register in the tree at `root`, or None."""
    if not isinstance(work, str) or not NOTE.match(work):
        return f"`work` must name a kb/Work note (PBnnnn), not {work!r}"
    if not (root / WORK_DIR / f"{work}.md").is_file():
        return f"`work` {work} is no note of {WORK_DIR}"
    return None


def note_status(work: str, text: str | None) -> str | None:
    """The `status` of the kb/Work note `work` whose file holds `text` (None: no such file), read by THE REGISTER'S reader
    of a note (`work.read_note`), so a note at a pin goes through the one parser a note in the tree does. A file that is
    no readable note refuses loudly: it is never read as a note that is not landed (kb/Work PB3654)."""
    if text is None:
        return None
    note, why = register.read_note(f"{work}.md", text)
    if note is None:
        raise SystemExit(f"{TOOL}: {work}: {why or 'not a work note'}")
    return note.get("status")


def status_in_tree(work: str, root: pathlib.Path) -> str | None:
    """`work`'s status in the tree at `root` (None when the note is no file there)."""
    path = root / WORK_DIR / f"{work}.md"
    return note_status(work, path.read_text(encoding="utf-8") if path.is_file() else None)


_OPEN_PINS: dict[pathlib.Path, code_location.PinnedTrees] = {}


@contextlib.contextmanager
def pins_open(root: pathlib.Path) -> Iterator[code_location.PinnedTrees]:
    """The trees of the commits of the repository at `root`: inside the outermost `with`, every read at a pin goes through
    ONE `git cat-file` process per pin (`code_location.PinnedTrees`), closed when it ends. The audit reads a note at the pin
    of every contradicted record and the import every location at its pin: a process per read cost the audit 33 s of its
    47 on a busy host."""
    key = root.resolve()
    if key in _OPEN_PINS:
        yield _OPEN_PINS[key]
        return
    with code_location.PinnedTrees(root) as pins:
        _OPEN_PINS[key] = pins
        try:
            yield pins
        finally:
            del _OPEN_PINS[key]


def status_at(work: str, pin: str, root: pathlib.Path) -> str | None:
    """`work`'s status in the commit `pin` of the repository at `root` (None when the note was no file there). A pin that is
    no commit of the repository refuses: a status that cannot be read is no answer of "absent"."""
    with pins_open(root) as pins:
        if not pins.is_commit(pin):
            raise SystemExit(f"{TOOL}: {work}: the pin {pin} is no commit of the repository at {root}, so the note's status "
                             "at the read cannot be known")
        return note_status(work, pins.at(pin).text(f"{WORK_DIR}/{work}.md"))


def landed_at_pin(work: str, pin: str, root: pathlib.Path) -> bool:
    """Was the note `work` already `landed` in the commit `pin` the code was read at?"""
    return status_at(work, pin, root) == LANDED


def fixed_since(record: dict[str, Any], ctx: Context) -> bool:
    """THE PREDICATE of kb/Work PB5854: is `record` a contradicted read whose mechanism's note has LANDED since the read? Its
    outcome is `contradicted`, it names a `work` note whose status in the tree is `landed`, and at the record's own pin the
    note was absent or not `landed`. Such a row is owed a RE-READ on the fixed code (`plan`): the contradiction was true
    when it was made, and the count of contradicted rows can reach zero only by reading the row again."""
    work = record.get("work")
    if outcome(record, ctx) != CONTRADICTED or not isinstance(work, str) or not NOTE.match(work):
        return False
    if status_in_tree(work, ctx.root) != LANDED:
        return False
    return not landed_at_pin(work, record["read"]["pin"], ctx.root)


def landed_at_pin_problem(work: str, pin: str, root: pathlib.Path) -> str | None:
    """Why `work` cannot be the mechanism of a contradiction read at `pin`, or None. A note already `landed` at the read
    describes a defect that was fixed when the code was read: the contradiction is no defect of that note, and `fixed_since`
    could never see it fixed 'since' (kb/Work PB5854)."""
    if landed_at_pin(work, pin, root):
        return (f"`work` {work} was already `{LANDED}` at the read's pin {pin[:10]}: a contradiction read after the fix is "
                "no defect of that note; file a NEW kb/Work note for it")
    return None


def ref_problem(ref: Any, root: pathlib.Path) -> str | None:
    """Why `ref` names no file of the tree at `root` (repository-relative, `/`-separated), or None."""
    if not isinstance(ref, str) or not ref.strip() or ref.startswith("/") or "\\" in ref or ".." in ref.split("/"):
        return f"`ref` must be a repository-relative path, not {ref!r}"
    if not (root / ref).is_file():
        return f"`ref` {ref} is no file of the tree"
    return None


def record_problems(record: Any, ctx: Context) -> list[str]:
    """Why a STORED record does not stand (the audit): its shape, its rule, its parts (the import's own checks), its
    digests, its adjudication and its work."""
    if not isinstance(record, dict):
        return ["a record is a map"]
    out = [f"lacks `{k}`" for k in REQUIRED_KEYS if k not in record]
    out += [f"holds `{k}`, which no record holds" for k in record if k not in RECORD_KEYS]
    if out:
        return out
    rid = record["rule-id"]
    if rid not in ctx.rows:
        return [f"{rid} is no rule of the {ctx.ed.year} catalog"]
    reader, refute = record["reader"], record.get("refuter")
    out += [f"reader: {e}" for e in reader_problems(reader, ctx)]
    if isinstance(reader, dict) and reader.get("rule-id") != rid:
        out.append(f"its reader reads {reader.get('rule-id')!r}")
    if refute is not None:
        out += [f"refuter: {e}" for e in refuter_problems(refute)]
        if isinstance(refute, dict) and refute.get("rule-id") != rid:
            out.append(f"its refuter attacks {refute.get('rule-id')!r}")
    if out:
        return out
    if reader["verdict"] == CONFORMS and refute is None:
        out.append("a CONFORMS read with no refuter's case")
    if reader["verdict"] not in (CONFORMS, READER_UNDECIDED) and refute is not None:
        out.append(f"a refuter's case on a {reader['verdict']} read: the refuter attacks only CONFORMS")
    if not isinstance(record["rule-digest"], str) or not re.fullmatch(r"[0-9a-f]{12}", record["rule-digest"]):
        out.append(f"`rule-digest` {record['rule-digest']!r} is not a rule digest (inventory_view.rule_digest)")
    read = record["read"]
    parts = {"reader": reader, **({"refuter": refute} if refute is not None else {})}
    if not isinstance(read, dict) or set(read) != {"pin", "slice", "sources", "imported"}:
        out.append(f"`read` is {{pin, slice, sources, imported}}, not {read!r}")
    else:
        if not isinstance(read["pin"], str) or not PIN.match(read["pin"]):
            out.append(f"`read.pin` {read['pin']!r} is not a commit (40 hexadecimal digits)")
        if not isinstance(read["slice"], str) or not SLICE.match(read["slice"]):
            out.append(f"`read.slice` {read['slice']!r} is no slice name")
        # `sources` digests the slice's FILES: a non-conforming read's slice may have a refuter's file without a case of
        # the rule. `imported` digests the PARTS the record holds, exactly.
        for k, legal in (("sources", lambda keys: set(parts) <= keys <= {"reader", "refuter"}),
                         ("imported", lambda keys: keys == set(parts))):
            held = read[k]
            if not isinstance(held, dict) or not legal(set(held)) or not all(
                    isinstance(v, str) and SHA256.match(v) for v in held.values()):
                out.append(f"`read.{k}` must hold a SHA-256 of each of {sorted(parts)}, not {held!r}")
        if isinstance(read["imported"], dict):
            out += [f"its {k} was edited since its import (its digest is not the one it was imported with)"
                    for k, v in parts.items() if read["imported"].get(k) not in (None, lineage_reads.digest(v))]
        if "resited" in record and isinstance(read["pin"], str) and PIN.match(read["pin"]):
            with pins_open(ctx.root) as pins:
                if not pins.is_commit(read["pin"]):
                    out.append(f"`resited` cannot be verified: the pin {read['pin']} is no commit of the repository at {ctx.root}")
                else:
                    out += resite_record_problems(record, ctx, pins.at(read["pin"]))
    if (adj := record.get("adjudication")) is not None:
        if not isinstance(adj, dict) or set(adj) != {"verdict", "reason", "ref"}:
            out.append(f"`adjudication` is {{verdict, reason, ref}}, not {adj!r}")
        else:
            if adj["verdict"] not in ctx.schema.verdicts:
                out.append(f"`adjudication.verdict` {adj['verdict']!r} is not one of the inventory's verdicts")
            if e := _text(adj, "reason", True):
                out.append(f"adjudication: {e}")
            if e := ref_problem(adj["ref"], ctx.root):
                out.append(f"adjudication: {e}")
    if "work" in record and (e := work_problem(record["work"], ctx.root)):
        out.append(e)
    elif "work" in record and outcome(record, ctx) == CONTRADICTED and (
            e := landed_at_pin_problem(record["work"], record["read"]["pin"], ctx.root)):
        out.append(e)
    if not out and outcome(record, ctx) == CONTRADICTED and "work" not in record:
        out.append("a contradicted record names its mechanism's kb/Work note (`work`): "
                   f"python scripts/spec/code_reads.py work --edition {ctx.ed.year} {rid} PBnnnn")
    return out


def outcome(record: dict[str, Any], ctx: Context) -> str:
    """`record`'s outcome in `ctx` (`code_read_store.outcome`, the one function)."""
    return store.outcome(record, ctx.rows, ctx.shared, ctx.schema)


def load(ctx: Context, directory: pathlib.Path | None = None) -> dict[str, dict[str, Any]]:
    """Every record of the store of `ctx`'s edition (`directory`, the tracked store by default) (`code_read_store.load`)."""
    return store.load(ctx.ed.year, ctx.root, directory)


# -- the import -----------------------------------------------------------------------------------------------------------

def _source(path: pathlib.Path) -> Any:
    return json.loads(path.read_text(encoding="utf-8"))


def import_reads(ctx: Context, reads: pathlib.Path, out: pathlib.Path, pin: str, replace: bool = False
                 ) -> tuple[dict[str, dict[str, Any]], list[str], list[str]]:
    """The records of every slice of `ctx`'s edition in `reads` (each `<slice>.json` whose own `edition` is the year, with
    its `<slice>-refute.json`), merged into the store at `out`. Returns (the store's records after the import, the rules
    imported, the rules whose earlier record they replace). Nothing is written by this function (`write` does), and every
    problem of every slice is raised together: a rule of no catalog row, a row the read does not apply to (not KEPT), a
    read of a rule read twice (in two slices, or already recorded and not `replace`), a malformed reader's record or
    refuter's case, a `code-location` entry that does not resolve in the tree AT THE PIN (`location_problems`, kb/Work
    PB5863), a refuter's case of no CONFORMS read, a CONFORMS read with no refuter's case, an orphan refute file."""
    if not reads.is_dir():
        raise SystemExit(f"{TOOL}: {reads} is not a directory of read files")
    if not PIN.match(pin):
        raise SystemExit(f"{TOOL}: --pin {pin!r} is not a full commit id (40 hexadecimal digits)")
    if subprocess.run(["git", "-C", str(ctx.root), "cat-file", "-e", f"{pin}^{{commit}}"], capture_output=True).returncode:
        raise SystemExit(f"{TOOL}: --pin {pin} is no commit of the repository at {ctx.root}")
    year = ctx.ed.year
    existing = load(ctx, out)
    with pins_open(ctx.root) as pins:
        return _import_reads(ctx, reads, existing, pins.at(pin), pin, replace)


def location_problems(case: dict[str, Any], tree: code_location.Tree, ctx: Context) -> list[str]:
    """Why the entries of the reader's `code-location` (the locations alone, `take_remarks`) do not resolve in `tree`, by
    the gate's rule (`code_location`): one problem per entry that does not."""
    return code_location.unresolved(ctx.schema.split(case.get("code-location") or "", ctx.schema.code_location_sep),
                                    tree, ctx.schema.code_location_re)


def _import_reads(ctx: Context, reads: pathlib.Path, existing: dict[str, dict[str, Any]], at_pin: code_location.Tree,
                  pin: str, replace: bool) -> tuple[dict[str, dict[str, Any]], list[str], list[str]]:
    year = ctx.ed.year
    errs: list[str] = []
    orphans = sorted(p.name for p in reads.glob(f"*{REFUTE_SUFFIX}.json")
                     if not (reads / p.name.replace(f"{REFUTE_SUFFIX}.json", ".json")).exists())
    errs += [f"{name}: a refuter's file with no reader's file" for name in orphans]
    new: dict[str, dict[str, Any]] = {}
    where: dict[str, str] = {}
    for path in sorted(p for p in reads.glob("*.json") if not p.stem.endswith(REFUTE_SUFFIX)):
        name = path.stem
        try:
            doc = _source(path)
        except (UnicodeDecodeError, json.JSONDecodeError) as e:
            errs.append(f"{name}: not JSON ({e})")
            continue
        if not isinstance(doc, dict) or doc.get("edition") != year:
            continue   # another edition's slice (its own `edition` says so): not this import's
        if not SLICE.match(name):
            errs.append(f"{name}: a slice's name pairs <name>.json with <name>{REFUTE_SUFFIX}.json; this one is no label")
            continue
        if not isinstance(doc.get("records"), list):
            errs.append(f"{name}: the reader's file is {{edition, records[]}}; it holds no `records` list")
            continue
        refute_path = reads / f"{name}{REFUTE_SUFFIX}.json"
        refute_doc: Any = None
        if refute_path.exists():
            try:
                refute_doc = _source(refute_path)
            except (UnicodeDecodeError, json.JSONDecodeError) as e:
                errs.append(f"{name}{REFUTE_SUFFIX}: not JSON ({e})")
                continue
            if not isinstance(refute_doc, dict) or not isinstance(refute_doc.get("cases"), list):
                errs.append(f"{name}{REFUTE_SUFFIX}: the refuter's file is {{cases[]}}; it holds no `cases` list")
                continue
        sources = {"reader": lineage_reads.digest(doc),
                   **({"refuter": lineage_reads.digest(refute_doc)} if refute_doc is not None else {})}
        readers: dict[str, dict[str, Any]] = {}
        for case in doc["records"]:
            rid = case.get("rule-id") if isinstance(case, dict) else None
            label = f"{name}: {rid if isinstance(rid, str) else '(no rule-id)'}"
            remark_problems: list[str] = []
            if isinstance(case, dict):
                case, remark_problems = take_remarks(case, ctx)
            if bad := remark_problems + reader_problems(case, ctx):
                errs += [f"{label}: {e}" for e in bad]
                continue
            if bad := location_problems(case, at_pin, ctx):   # evidence at its pin (kb/Work PB5863)
                errs += [f"{label}: {e}" for e in bad]
                continue
            if rid in readers or rid in where:
                errs.append(f"{label}: read again (first read in {where.get(rid, name)})")
                continue
            if not lineage.chained(ctx.rows[rid], ctx.schema):
                errs.append(f"{label}: its row is not {ctx.schema.next.chained.name}: a code read adjudicates a row "
                            "whose verdict is shared (kb/Work PB5692)")
                continue
            if rid in existing and not replace:
                errs.append(f"{label}: already recorded (slice {existing[rid]['read']['slice']}); --replace to replace it")
                continue
            readers[rid] = case
            where[rid] = name
        refutes: dict[str, dict[str, Any]] = {}
        for case in (refute_doc or {}).get("cases", []):
            rid = case.get("rule-id") if isinstance(case, dict) else None
            label = f"{name}{REFUTE_SUFFIX}: {rid if isinstance(rid, str) else '(no rule-id)'}"
            if bad := refuter_problems(case):
                errs += [f"{label}: {e}" for e in bad]
            elif rid in refutes:
                errs.append(f"{label}: the refuter attacks the rule twice")
            elif rid not in readers and not any(isinstance(c, dict) and c.get("rule-id") == rid for c in doc["records"]):
                errs.append(f"{label}: the refuter attacks a rule the reader did not read")
            else:
                refutes[rid] = case
        for rid, case in readers.items():
            refute = refutes.get(rid)
            if case["verdict"] == CONFORMS and refute is None:
                errs.append(f"{name}: {rid}: a CONFORMS read with no refuter's case")
            elif case["verdict"] not in (CONFORMS, READER_UNDECIDED) and refute is not None:
                errs.append(f"{name}: {rid}: a refuter's case on a {case['verdict']} read: the refuter attacks only CONFORMS")
            else:
                new[rid] = record_of(case, refute, ctx.rows[rid]["rule-digest"], pin, name, sources)
    if errs:
        raise SystemExit(f"{TOOL}: {len(errs)} problem(s) in the reads of {year} at {reads}; nothing is written:\n  "
                         + "\n  ".join(errs))
    replaced = sorted(rid for rid in new if rid in existing)
    return {**existing, **new}, sorted(new), replaced


# -- adjudication and the mechanism note ------------------------------------------------------------------------------------

def _one(ctx: Context, directory: pathlib.Path, rid: str) -> tuple[dict[str, dict[str, Any]], dict[str, Any]]:
    records = load(ctx, directory)
    if rid not in records:
        raise SystemExit(f"{TOOL}: {rid} has no code read in {directory}")
    return records, records[rid]


def attach_work(ctx: Context, directory: pathlib.Path, rid: str, work: str) -> dict[str, dict[str, Any]]:
    """The store with `rid`'s record naming the kb/Work note `work` of its mechanism."""
    records, record = _one(ctx, directory, rid)
    if e := work_problem(work, ctx.root) or landed_at_pin_problem(work, record["read"]["pin"], ctx.root):
        raise SystemExit(f"{TOOL}: {rid}: {e}")
    records[rid] = {**record, "work": work}
    return records


def adjudicate(ctx: Context, directory: pathlib.Path, rid: str, verdict: str, reason: str, ref: str,
               work: str | None, replace: bool = False) -> dict[str, dict[str, Any]]:
    """The store with `rid`'s record carrying an adjudication: the verdict a tracked file `ref` decides, and why. A verdict
    that is not CONFORMS makes the record contradicted, which names its `work`."""
    records, record = _one(ctx, directory, rid)
    problems = []
    if verdict not in ctx.schema.verdicts:
        problems.append(f"--verdict {verdict!r} is not one of the inventory's verdicts {sorted(ctx.schema.verdicts)}")
    if not reason.strip():
        problems.append("--reason is empty")
    if e := ref_problem(ref, ctx.root):
        problems.append(e)
    if work is not None and (e := work_problem(work, ctx.root)
                             or landed_at_pin_problem(work, record["read"]["pin"], ctx.root)):
        problems.append(e)
    if verdict != CONFORMS and work is None and "work" not in record:
        problems.append(f"a {verdict} adjudication names its mechanism's note: --work PBnnnn")
    if "adjudication" in record and not replace:
        problems.append(f"already adjudicated {record['adjudication']['verdict']} ({record['adjudication']['ref']}); "
                        "--replace to replace it")
    if problems:
        raise SystemExit(f"{TOOL}: adjudicate {rid}:\n  " + "\n  ".join(problems))
    records[rid] = {**record, "adjudication": {"verdict": verdict, "reason": reason.strip(), "ref": ref},
                    **({"work": work} if work is not None else {})}
    return records


def withdraw(ctx: Context, directory: pathlib.Path, rid: str, reason: str) -> tuple[dict[str, dict[str, Any]], dict[str, Any]]:
    """The store without `rid`'s record, and the record removed. For a read that is defective AS A READ (a location that
    never resolved at its own pin, `verify-pins`), never for one someone disagrees with (`adjudicate`) and never for one whose
    code has moved since (`moved_since`: owed a re-read, kb/Work PB5863); the row is owed a read again (kb/Work PB5842)."""
    if not reason.strip():
        raise SystemExit(f"{TOOL}: withdraw {rid}: --reason is empty")
    records, record = _one(ctx, directory, rid)
    del records[rid]
    return records, record


# -- the re-site: a pure move keeps its read (kb/Work PB6614) ---------------------------------------------------------------

#: The keys of one `resited` item: the entry as the reader named it, where the member is sited now, and the digest of the
#: member's text (`code_location.CSharpSymbols.member_digest`), which is the same at the read's pin and at the new site.
RESITED_KEYS = ("from", "to", "digest")


def entries_of(record: dict[str, Any], ctx: Context) -> list[str]:
    """The `code-location` entries as the reader named them (the held part, never edited)."""
    return ctx.schema.split(record["reader"].get("code-location") or "", ctx.schema.code_location_sep)


def sited_entries(record: dict[str, Any], ctx: Context) -> list[str]:
    """Where each entry of the read is sited NOW, in the reader's order: the entry itself, or the `to` of its re-site."""
    moved = {r["from"]: r["to"] for r in record.get("resited") or []}
    return [moved.get(e, e) for e in entries_of(record, ctx)]


def pin_digest(entry: str, at_pin: code_location.Tree) -> tuple[str | None, str | None]:
    """The text digest of the member `entry` names at the read's pin, or why it has none of its own: `(digest, None)` when the
    pin declares the member once in that file, else `(None, the reason)`. It depends on the pin alone, so it never changes."""
    path, _, symbol = entry.partition("#")
    suffix = pathlib.PurePosixPath(path).suffix.lower()
    if not symbol or suffix not in (".cs", ".g4"):
        return None, (f"{entry}: only a declared C# member or grammar rule has a text of its own to compare (a bare path and a "
                      "document's anchor are re-read)")
    if at_pin.text(path) is None:
        return None, f"{entry}: no such file in {at_pin.label}"
    if suffix == ".g4":   # a grammar rule's text is its tokens from its name to its `;` (kb/Work PB6683)
        count = sum(r.name == symbol for r in at_pin.grammar_rules(path))
        if count != 1:
            return None, (f"{entry}: {at_pin.label} declares the rule '{symbol}' {'nowhere (it is only mentioned)' if not count else f'{count} times'} "
                          "in that file, so there is no one rule whose text moved")
        return at_pin.member_digest(path, symbol), None
    keys = at_pin.symbols(path).member_keys(symbol)
    if len(keys) != 1:
        return None, (f"{entry}: {at_pin.label} declares '{symbol}' {'nowhere (it is only mentioned)' if not keys else f'as {keys}'} "
                      "in that file, so there is no one member whose text moved")
    return at_pin.member_digest(path, symbol), None


#: The identifier renames a move carried, `(old, new)` pairs in order (`DeclaredRenames.align`); empty for a text unchanged.
Renames = tuple[tuple[str, str], ...]
#: An identifier token as the lexer gives it (a verbatim `@name` included): the only token a rename may change.
_IDENTIFIER = re.compile(r"@?[A-Za-z_][A-Za-z0-9_]*\Z")


class DeclaredRenames:
    """THE THIRD LAWFUL MOVE's question (kb/Work PB6839): did the change RENAME a declaration from `old` to `new`? Yes when the
    base declares `old` and the head declares it nowhere, the head declares `new` and the base declares it nowhere, and `new`
    is declared IN ITS PLACE: in a file that declared `old` at the base, at its path or at the path git records it renamed to
    (`renamed`). The files are every C# file of the tree (`git grep -w` finds the files that mention the name;
    `code_location.CSharpSymbols.declares` decides which DECLARE it: a type, a member, a field, an enum member, a local function
    or a parameter; a local variable is no declaration, so its rename is an edit). A type split in two, its old name kept by
    one half, renamed nothing; nor did a change that deleted one type and added another elsewhere. `rev` None is the working
    tree, its untracked files included. Each name's answer is asked of git once."""

    def __init__(self, root: pathlib.Path, base: str, rev: str | None, base_tree: code_location.Tree,
                 head_tree: code_location.Tree, renamed: Mapping[str, str]):
        self.root, self.base, self.rev, self.base_tree, self.head_tree = root, base, rev, base_tree, head_tree
        self.renamed = renamed
        self._declared: dict[tuple[bool, str], frozenset[str]] = {}

    def declared(self, at_base: bool, name: str) -> frozenset[str]:
        """The C# files of the base (`at_base`) or the head that declare `name`."""
        key = (at_base, name)
        if key not in self._declared:
            ref = self.base if at_base else self.rev
            run = subprocess.run(["git", "-C", str(self.root), "grep", "-z", "-l", "-w", "-F", "-e", name.lstrip("@")]
                                 + ([ref] if ref else ["--untracked"]) + ["--", "*.cs"],
                                 capture_output=True, text=True, encoding="utf-8")
            if run.returncode not in (0, 1):
                raise SystemExit(f"{TOOL}: git grep {name} {ref or 'the working tree'}: {run.stderr.strip()}")
            paths = [f[len(ref) + 1:] if ref else f for f in run.stdout.split("\0") if f]
            tree = self.base_tree if at_base else self.head_tree
            self._declared[key] = frozenset(path for path in paths if tree.symbols(path).declares(name.lstrip("@")))
        return self._declared[key]

    def holds(self, old: str, new: str) -> bool:
        """Did the change rename the declaration `old` to `new`, in its place?"""
        was, now = self.declared(True, old), self.declared(False, new)
        return (bool(was) and not self.declared(False, old) and bool(now) and not self.declared(True, new)
                and any(self.renamed.get(path, path) in now for path in was))

    def align(self, was: list[str], now: list[str]) -> Renames | None:
        """The renames under which the token list `now` is the token list `was`: `()` when they are equal; the `(old, new)`
        pairs when they have one length and every token that differs is an identifier renamed, one old name always to the same
        new one and no two to one, no old name left standing in `now` and no new name already standing in `was`, and the change
        renamed each at its declaration (`holds`); None for any other difference."""
        if was == now:
            return ()
        if len(was) != len(now):
            return None
        pairs: dict[str, str] = {}
        for x, y in zip(was, now):
            if x == y:
                continue
            if not (_IDENTIFIER.match(x) and _IDENTIFIER.match(y)) or x in code_location.KEYWORDS or y in code_location.KEYWORDS:
                return None
            if pairs.setdefault(x, y) != y:
                return None
        if len(set(pairs.values())) != len(pairs) or set(pairs) & set(now) or set(pairs.values()) & set(was):
            return None
        if not all(self.holds(x, y) for x, y in pairs.items()):
            return None
        return tuple(pairs.items())


def renames_text(renames: Renames) -> str:
    """How a re-site names the declared renames it carried (empty for none)."""
    return f" (renamed declarations: {', '.join(f'{x} -> {y}' for x, y in renames)})" if renames else ""


@dataclasses.dataclass(frozen=True)
class Change:
    """The change a re-site is recorded by: the tree at its base and git's rename record from that base ({old path: new
    path}, `renamed_paths`) for the second lawful move (`renamed_unchanged`), and the declarations it renamed for the third
    (`DeclaredRenames`; None asks no rename)."""
    base: code_location.Tree
    renamed: Mapping[str, str]
    renames: DeclaredRenames | None = None


def renamed_paths(root: pathlib.Path, base: str, rev: str | None = None) -> dict[str, str]:
    """{old path: new path} for every file GIT records as renamed from `base` to `rev` (None: the working tree, whose renamed
    files must be tracked or added): git's own similarity record, read by the one parser of it, never a likeness of names."""
    run = subprocess.run(["git", "-C", str(root), "-c", "diff.renameLimit=0", "diff", "-M", "--name-status", "-z", base]
                         + ([rev] if rev else []), capture_output=True, text=True, encoding="utf-8")
    if run.returncode:
        raise SystemExit(f"{TOOL}: git diff -M {base} {rev or ''}: {run.stderr.strip()}")
    return audit_witness_loss.renamed_from_name_status(run.stdout)


def renamed_unchanged(entry: str, to: str, tree: code_location.Tree, change: Change | None, site: str | None = None
                      ) -> Renames | None:
    """THE SECOND LAWFUL MOVE (kb/Work PB6832): a file the change RENAMED carries the read with it when the change did not
    touch the member. `to` is the same symbol in the file git records `entry`'s file as renamed to, and the text of that MEMBER
    (`member_digest`, never the file's) at the change's base, at the old path, is its text in `tree` at the new one. The read's
    pin may be older than the base and the member edited on main since: main holds that read as it stands (an edit of a named
    member in place owes no re-read, `moved_since`), and a change that only renames the file leaves the row what it was. A
    member the change edited, a member the base declares more than once or not at all, and a namesake in any file git does not
    record as the renamed one are not this move. `site` is where the read's entry is sited at the change's base when an earlier
    re-site moved it (`sited_entries`): the rename git records is of that file, not of the entry's first spelling. The answer
    is the declarations the change renamed in the member (`()` for none, the third lawful move's `DeclaredRenames.align`), None
    when this is not the move."""
    if change is None:
        return None
    here = site or entry
    path, _, symbol = here.partition("#")
    npath, _, nsymbol = to.partition("#")
    if not symbol or nsymbol != symbol or change.renamed.get(path) != npath:
        return None
    was, why = pin_digest(here, change.base)
    if why is not None or was is None:
        return None
    if was == tree.member_digest(npath, nsymbol):
        return ()
    if change.renames is None or (before := change.base.member_tokens(path, symbol)) is None \
            or (after := tree.member_tokens(npath, nsymbol)) is None:
        return None
    return change.renames.align(before, after)


def text_renames(entry: str, to: str, tree: code_location.Tree, at_pin: code_location.Tree, change: Change | None,
                 site: str | None = None) -> Renames | None:
    """THE TEXT CONDITION of a move, the three lawful moves in one answer: the declarations renamed between the text the move
    compares and the member `to` names in `tree`. `()` when its text is the pin's (the first move); the renames when the pin's
    text differs from it only by declarations the change renamed (the third, `DeclaredRenames.align`); else the second move's
    answer for a file the change renamed (`renamed_unchanged`, the base's text, renames included). None: the member was edited."""
    path, _, symbol = entry.partition("#")
    npath, _, nsymbol = to.partition("#")
    now = tree.member_digest(npath, nsymbol)
    if now is not None and now == at_pin.member_digest(path, symbol):
        return ()
    if change is not None and change.renames is not None and (was := at_pin.member_tokens(path, symbol)) is not None \
            and (after := tree.member_tokens(npath, nsymbol)) is not None \
            and (renames := change.renames.align(was, after)) is not None:
        return renames
    return renamed_unchanged(entry, to, tree, change, site)


def resite_check(entry: str, to: str, tree: code_location.Tree, at_pin: code_location.Tree,
                 pattern: re.Pattern[str], change: Change | None = None, site: str | None = None) -> tuple[str | None, str | None]:
    """THE MOVE CONDITIONS, asked only by the change that records the re-site (`resite`, and the landing check of a re-site new
    since its base): the digest of the member `entry` named at the read's pin and, when `to` is not a re-site of it, why not:
    `(digest, None)` when the member declared once at the pin has the same text as the member `to` declares in `tree`, or the
    change renamed its file and did not touch it (`renamed_unchanged`, which needs `change`), or the texts differ only by
    declarations the change renamed (`text_renames`, which needs `change`), and `tree` no longer declares it at `entry`.
    Anything else is `(digest or None, the reason)`: the read is owed a re-read."""
    digest, why = pin_digest(entry, at_pin)
    if why:
        return None, why
    path, _, symbol = entry.partition("#")
    if not pattern.match(to) or "#" not in to:
        return digest, f"{to!r} is not '<repo-relative-path>#Symbol'"
    if to == entry:
        return digest, f"{entry}: the new site is the old one"
    npath, _, nsymbol = to.partition("#")
    now = tree.member_digest(npath, nsymbol)
    if now is None:
        return digest, f"{to}: {tree.label} holds no declaration of '{nsymbol}' in that file"
    if now != digest and text_renames(entry, to, tree, at_pin, change, site) is None:
        return digest, (f"{to}: the member's text there ({now[:12]}) is not the text the read saw at {at_pin.label} "
                        f"({digest[:12]}): a changed member is re-read, not re-sited"
                        + ("" if change is None else f" (nor is it the member of a file this change renamed with the text it "
                                                     f"had at {change.base.label}: the change edited it, or git records no "
                                                     "rename of its file to that one; nor do the texts differ only by "
                                                     "declarations the change renamed)"))
    if tree.symbol_declared(path, symbol):
        return digest, f"{entry}: {tree.label} still declares '{symbol}' there, so nothing moved (a copy is no move)"
    return digest, None


@dataclasses.dataclass(frozen=True)
class SiteOption:
    """What a re-site would do for one moved entry: `to` is the unique new site, or None with `why` it cannot be re-sited;
    `renames`, the declarations the change renamed in the member (`text_renames`)."""
    entry: str
    to: str | None
    why: str
    renames: Renames = ()


def changed_paths(root: pathlib.Path, base: str, rev: str | None = None) -> list[str]:
    """The files a change touched: `base` against `rev`, or against the working tree. A revision that is no commit fails loudly."""
    run = subprocess.run(["git", "-C", str(root), "diff", "--name-only", "--no-renames", base] + ([rev] if rev else []),
                         capture_output=True, text=True)
    if run.returncode:
        raise SystemExit(f"{TOOL}: git diff {base} {rev or ''}: {run.stderr.strip()}")
    files = [line for line in run.stdout.splitlines() if line]
    if rev is None:   # the working tree: a file the change created and has not yet added is touched too
        files += subprocess.run(["git", "-C", str(root), "ls-files", "--others", "--exclude-standard"],
                                capture_output=True, text=True).stdout.splitlines()
    return files


def resite_options(ctx: Context, record: dict[str, Any], entries: Iterable[str], tree: code_location.Tree,
                   at_pin: code_location.Tree, files: Iterable[str], change: Change | None = None) -> list[SiteOption]:
    """For each ORIGINAL entry: the same symbol in the file the change renamed its file to, when the change did not touch the
    member (`renamed_unchanged`: git's rename names the one site, so a twin of its text elsewhere is no ambiguity); else the
    member of `files` (the files the change touched) with the text the read's pin saw. Exactly one is its new site; none, or
    several, is no re-site (an ambiguity is never guessed), with the reason. When no member has that text, the members whose
    text differs from it only by declarations the change renamed are searched the same way (`renamed_twins`, the third lawful
    move), the member's own name included."""
    pattern, out = ctx.schema.code_location_re, []
    files = list(files)
    sites = dict(zip(entries_of(record, ctx), sited_entries(record, ctx)))
    for entry in entries:
        path, _, symbol = entry.partition("#")
        digest = at_pin.member_digest(path, symbol) if symbol else None
        if digest is None:
            out.append(SiteOption(entry, None, pin_digest(entry, at_pin)[1] or "no member text"))
            continue
        site = sites.get(entry, entry)
        if change is not None and (npath := change.renamed.get(site.partition("#")[0])) \
                and (renames := renamed_unchanged(entry, f"{npath}#{symbol}", tree, change, site)) is not None:
            why = resite_check(entry, f"{npath}#{symbol}", tree, at_pin, pattern, change, site)[1]
            out.append(SiteOption(entry, None if why else f"{npath}#{symbol}", why or "", () if why else renames))
            continue
        found = list(dict.fromkeys(c for f in files for c in tree.equal_members(f, digest) if c != entry))
        if not found and change is not None and change.renames is not None:
            found = [c for c in renamed_twins(tree, files, at_pin.member_tokens(path, symbol) or [], change.renames) if c != entry]
        if not found:
            out.append(SiteOption(entry, None, "no member of the files the change touched has the text the read saw"))
        elif len(found) > 1:
            out.append(SiteOption(entry, None, f"{len(found)} members have that text ({', '.join(found)}): state the one with --to"))
        elif (why := resite_check(entry, found[0], tree, at_pin, pattern, change)[1]) is not None:
            out.append(SiteOption(entry, None, why))
        else:
            out.append(SiteOption(entry, found[0], "", text_renames(entry, found[0], tree, at_pin, change) or ()))
    return out


def renamed_twins(tree: code_location.Tree, files: Iterable[str], tokens: list[str], renames: DeclaredRenames) -> list[str]:
    """Every location `path#Symbol` among the C# `files` whose member's tokens are `tokens` but for declarations the change
    renamed (`DeclaredRenames.align`), each named by its shortest suffix that does (as `Tree.equal_members` names them)."""
    found = []
    for path in files:
        if pathlib.PurePosixPath(path).suffix.lower() != ".cs" or tree.text(path) is None:
            continue
        symbols = tree.symbols(path)
        for key in sorted(symbols.spans):
            parts = key.split(".")
            for n in range(1, len(parts) + 1):
                suffix = ".".join(parts[-n:])
                now = symbols.member_tokens(suffix)
                if now is not None and len(now) == len(tokens) and renames.align(tokens, now) is not None:
                    found.append(f"{path}#{suffix}")
                    break
    return found


def resite_record_problems(record: dict[str, Any], ctx: Context, at_pin: code_location.Tree) -> list[str]:
    """Why a record's `resited` list is malformed, in what depends on the record and the read's pin alone (the audit, and the
    landing for every stored re-site): its shape, its entries, a `to` of the location shape, and that each item's digest is the
    text of the member its `from` names at the pin. No tree is asked: once a re-site has landed, its `to` is an ordinary
    location, owed a re-read when it stops resolving (`moved_since`) and kept while it resolves, like an entry that never moved
    (kb/Work PB6614 review R1-1). The move conditions are the recording change's (`resite_check`, `resited_wrong`)."""
    held = record.get("resited")
    if not isinstance(held, list) or not held:
        return [f"`resited` is a non-empty list of {{{', '.join(RESITED_KEYS)}}}, not {held!r}"]
    out, entries, seen = [], entries_of(record, ctx), set()
    for item in held:
        if not isinstance(item, dict) or set(item) != set(RESITED_KEYS) or not all(isinstance(v, str) for v in item.values()):
            out.append(f"a `resited` item is {{{', '.join(RESITED_KEYS)}}} of text, not {item!r}")
            continue
        entry = item["from"]
        if entry not in entries:
            out.append(f"re-site of {entry}: no entry of the read's code-location")
        elif entry in seen:
            out.append(f"re-site of {entry}: listed twice")
        elif not SHA256.match(item["digest"]):
            out.append(f"re-site of {entry}: digest {item['digest']!r} is no SHA-256")
        elif not ctx.schema.code_location_re.match(item["to"]) or "#" not in item["to"] or item["to"] == entry:
            out.append(f"re-site of {entry}: {item['to']!r} is no other '<repo-relative-path>#Symbol'")
        else:
            digest, why = pin_digest(entry, at_pin)
            if why:
                out.append(f"re-site of {entry} does not hold: {why}")
            elif digest != item["digest"]:
                out.append(f"re-site of {entry}: the record's digest {item['digest'][:12]} is not the member's text digest "
                           f"{(digest or '')[:12]} at the read's pin")
        seen.add(entry)
    return out


def resited_wrong(ctx: Context, records: dict[str, dict[str, Any]], head: code_location.Tree,
                  base_records: dict[str, dict[str, Any]], change: Change | None = None) -> list[tuple[str, str]]:
    """Each `(rule-id, problem)` of the records' `resited` lists (the landing check's): every stored re-site is checked as the
    audit checks it (`resite_record_problems`), and a re-site this change RECORDS (an item the base's record of the row does not
    hold) must also meet the move conditions in `head` (`resite_check`, with the `change` being landed). One the base already holds landed with its move proven;
    a later edit, removal or new namesake is that location's ordinary business (kb/Work PB6614 review R1-1)."""
    out = []
    with pins_open(ctx.root) as pins:
        for rid in ctx.rows:
            if (record := records.get(rid)) and "resited" in record:
                pin = record["read"]["pin"]
                if not pins.is_commit(pin):
                    out.append((rid, f"the pin {pin} is no commit of the repository at {ctx.root}"))
                    continue
                at_pin = pins.at(pin)
                if problems := resite_record_problems(record, ctx, at_pin):
                    out += [(rid, e) for e in problems]
                    continue
                landed = (base_records.get(rid) or {}).get("resited") or []
                earlier = {r["from"]: r["to"] for r in landed}
                for item in record["resited"]:
                    if item not in landed and (why := resite_check(item["from"], item["to"], head, at_pin,
                                                                    ctx.schema.code_location_re, change,
                                                                    earlier.get(item["from"]))[1]):
                        out.append((rid, f"re-site of {item['from']} to {item['to']} does not hold: {why}"))
    return out


def resite(ctx: Context, directory: pathlib.Path, rid: str, base: str, only: str | None = None,
           to: str | None = None) -> tuple[dict[str, dict[str, Any]], list[dict[str, str]], dict[str, Renames]]:
    """The store with `rid`'s record re-sited, the re-sites made, and the declarations each renamed, by its `from`. Every entry of the read that no longer resolves in the
    working tree (or that the pin declared and the tree only mentions: `moved_since`) is re-sited at the unique member with its
    text among the files changed since `base`, or in the file the change since `base` renamed its file to when that change did
    not touch the member (`resite_options`, `renamed_unchanged`), or at `to` (one entry, named with `only`); all or none. An
    entry that was re-sited earlier and moved again is re-sited from the member the read's pin saw."""
    records, record = _one(ctx, directory, rid)
    if to is not None and only is None:
        raise SystemExit(f"{TOOL}: resite {rid}: --to names the new site of one entry: say which with --from")
    with pins_open(ctx.root) as pins:
        if not pins.is_commit(base):
            raise SystemExit(f"{TOOL}: resite {rid}: the base {base} is no commit of the repository at {ctx.root}")
        tree = code_location.working_tree(ctx.root)
        made = _resite(ctx, record, pins, tree, working_change(ctx.root, base, pins, tree), lambda: changed_paths(ctx.root, base),
                       only, to)
    records[rid] = _resited(ctx, record, [m for m, _ in made])
    return records, [m for m, _ in made], {m["from"]: r for m, r in made}


def working_change(root: pathlib.Path, base: str, pins: code_location.PinnedTrees, tree: code_location.Tree) -> Change:
    """The change from `base` to the working tree `tree`, as a re-site asks it (`Change`)."""
    renamed = renamed_paths(root, base)
    return Change(pins.at(base), renamed, DeclaredRenames(root, base, None, pins.at(base), tree, renamed))


def _resited(ctx: Context, record: dict[str, Any], made: list[dict[str, str]]) -> dict[str, Any]:
    """`record` with the re-sites `made` beside the ones it keeps, in the reader's order of entries."""
    originals = entries_of(record, ctx)
    kept = [r for r in record.get("resited") or [] if r["from"] not in {m["from"] for m in made}]
    return {**record, "resited": sorted(kept + made, key=lambda r: originals.index(r["from"]))}


def _resite(ctx: Context, record: dict[str, Any], pins: code_location.PinnedTrees, tree: code_location.Tree, change: Change,
            files: Callable[[], Iterable[str]], only: str | None = None, to: str | None = None
            ) -> list[tuple[dict[str, str], Renames]]:
    """The re-sites of one record (`resite`, `resite_all`), each with the declarations it renamed: every moved entry, all or
    none; a refusal raises SystemExit."""
    rid = record["rule-id"]
    pattern, kinds = ctx.schema.code_location_re, code_location.document_kinds()
    pin = record["read"]["pin"]
    if not pins.is_commit(pin):
        raise SystemExit(f"{TOOL}: resite {rid}: the pin {pin} is no commit of the repository at {ctx.root}")
    at_pin = pins.at(pin)
    originals = entries_of(record, ctx)
    if only is not None and only not in originals:
        raise SystemExit(f"{TOOL}: resite {rid}: --from {only!r} is no entry of the read's code-location {originals}")
    now = dict(zip(originals, sited_entries(record, ctx)))
    owed_entries = [e for e in originals if (only is None or e == only)
                    and (code_location.location_problem(now[e], tree, pattern, kinds)
                         or code_location.location_moved(now[e], tree, at_pin, pattern, kinds))]
    if not owed_entries:
        raise SystemExit(f"{TOOL}: resite {rid}: no entry of the read has moved (`plan --edition {ctx.ed.year}` lists the reads owed)")
    if to is not None:
        problem = resite_check(only, to, tree, at_pin, pattern, change)[1]
        options = [SiteOption(only, None if problem else to, problem or "",
                              () if problem else text_renames(only, to, tree, at_pin, change, now[only]) or ())]
    else:
        options = resite_options(ctx, record, owed_entries, tree, at_pin, files(), change)
    refused = [o for o in options if o.to is None]
    if refused:
        raise SystemExit(f"{TOOL}: resite {rid}: not a pure move, re-read it (import --replace):\n  "
                         + "\n  ".join(f"{o.entry}: {o.why}" for o in refused))
    return [({"from": o.entry, "to": o.to, "digest": at_pin.member_digest(*o.entry.split("#", 1))}, o.renames) for o in options]


def resite_all(ctx: Context, directory: pathlib.Path, base: str
               ) -> tuple[dict[str, dict[str, Any]], dict[str, list[dict[str, str]]], dict[str, str], dict[str, dict[str, Renames]]]:
    """`resite` for every read owed a re-read because its code moved (`reread`), the change read once: the store with each
    record that is a lawful move re-sited, the re-sites made by row, why each other row was refused (it is re-read), and the
    declarations each re-site renamed, by row and `from`."""
    records = load(ctx, directory)
    made: dict[str, list[dict[str, str]]] = {}
    renamed: dict[str, dict[str, Renames]] = {}
    refused: dict[str, str] = {}
    with pins_open(ctx.root) as pins:
        if not pins.is_commit(base):
            raise SystemExit(f"{TOOL}: resite --all: the base {base} is no commit of the repository at {ctx.root}")
        tree = code_location.working_tree(ctx.root)
        change = working_change(ctx.root, base, pins, tree)
        files: list[str] = []
        def touched() -> list[str]:
            if not files:
                files.extend(changed_paths(ctx.root, base))
            return files
        for r in reread(ctx, records):
            if not r.moved:
                continue
            try:
                done = _resite(ctx, records[r.rule_id], pins, tree, change, touched)
            except SystemExit as e:
                refused[r.rule_id] = str(e.code)
                continue
            made[r.rule_id] = [m for m, _ in done]
            renamed[r.rule_id] = {m["from"]: n for m, n in done if n}
            records[r.rule_id] = _resited(ctx, records[r.rule_id], made[r.rule_id])
    return records, made, refused, renamed


# -- the plan, the counts, the audit ----------------------------------------------------------------------------------------

def owed(ctx: Context, records: dict[str, dict[str, Any]], witnessed: bool = False) -> list[str]:
    """The KEPT rows of `ctx`'s edition still owed a read (`code_read_store.owed`)."""
    return store.owed(ctx.rows, ctx.schema, ctx.shared, records, witnessed)


def moved_since(record: dict[str, Any], ctx: Context, tree: code_location.Tree | None = None) -> list[str]:
    """THE PREDICATE of kb/Work PB5863: the entries of `record`'s `code-location` that no longer resolve in the working tree
    (`tree`, by default the tree at `ctx.root`), each with why; empty when none has moved. The read resolved at its pin (the
    import's rule), so an entry that does not resolve now names code that moved since the read: the row is owed a re-read,
    and nothing is wrong with the record. An entry the pin DECLARES in its file and the tree only mentions there has moved
    too (the member left, its caller stayed: `code_location.location_moved`, kb/Work PB6212): the resolving rule alone reads
    it as unmoved, which counted ninety-seven such entries of the 1985 reads as confirmed. A pin that is no commit of the
    repository fails loudly, as `status_at` does (a shallow checkout cannot say what the read saw)."""
    tree = tree or code_location.working_tree(ctx.root)
    sep, pattern, kinds = ctx.schema.code_location_sep, ctx.schema.code_location_re, code_location.document_kinds()
    pin = record["read"]["pin"]
    with pins_open(ctx.root) as pins:
        if not pins.is_commit(pin):
            raise SystemExit(f"{TOOL}: {record['rule-id']}: the pin {pin} is no commit of the repository at {ctx.root}, so "
                             f"what the read's entries declared there cannot be told (fetch the history)")
        at_pin = pins.at(pin)
        entries = sited_entries(record, ctx)
        return [p for e in entries
                if (p := code_location.location_problem(e, tree, pattern, kinds)
                    or code_location.location_moved(e, tree, at_pin, pattern, kinds))]


def moved_by(ctx: Context, records: dict[str, dict[str, Any]], head: code_location.Tree,
             base: code_location.Tree) -> list["ReRead"]:
    """THE PREDICATE of kb/Work PB6056: the DECIDED reads (confirmed or contradicted, as `reread` takes them) whose code
    the change from `base` to `head` MOVED, in the catalog's order: each has an entry of its `code-location` that resolves
    in `base` and does not resolve in `head`, or that `base` DECLARES in its file and `head` only mentions there (the member
    moved and its caller stayed: `code_location.location_moved`, kb/Work PB6212), and the ReRead names those entries (`moved`).
    An entry that does not resolve in `base` either moved before: that is `moved_since`'s, never this change's.
    A change that carries the re-read (`import --replace`) holds a record whose entries resolve in `head`, so it is none."""
    out = []
    with pins_open(ctx.root):
        for rid in ctx.rows:
            record = records.get(rid)
            if record is None or outcome(record, ctx) not in (CONFIRMED, CONTRADICTED):
                continue
            if gone := [why for _, _, why in moved_entries(ctx, record, head, base)]:
                out.append(ReRead(rid, None, gone))
    return out


def moved_entries(ctx: Context, record: dict[str, Any], head: code_location.Tree,
                  base: code_location.Tree) -> list[tuple[str, str, str]]:
    """The entries of `record` the change from `base` to `head` moved, each `(the entry the reader named, the location it is
    sited at now, why it moved)`: the one place `moved_by` and the landing's re-site options ask (a re-sited entry is judged at
    its new location, `sited_entries`)."""
    pattern, kinds = ctx.schema.code_location_re, code_location.document_kinds()
    sited = {e: s for e, s in zip(entries_of(record, ctx), sited_entries(record, ctx))}
    return [(e, s, why) for e, s in sited.items() if (why := code_location.location_moved(s, head, base, pattern, kinds))]


def staled_by(ctx: Context, base: Context, records: dict[str, dict[str, Any]]) -> list[tuple[str, str, str]]:
    """THE SECOND PREDICATE of kb/Work PB6090 (PB6056's sibling): the rows whose stored read the change from `base` (main's
    context of the edition) to `ctx` (the head's) made STALE: `records` (the head's store) decides the row at `base`
    (`outcome` confirmed or contradicted: the read covered the row on main) and no longer decides it at `ctx`, where the row
    is `owed` a read (`owed` is the audit's and `edition_status.py`'s own predicate: a stale record is owed, a row the change
    deleted or that closes without a read is not). Each is `(rule-id, the digest the read covers, the row's digest now)`, in
    the catalog's order. A change that carries the re-read (`import --replace`) holds a record whose digest is the row's now,
    so it is none; a row already stale on main is `owed` there, never this change's."""
    owing = set(owed(ctx, records))
    return [(rid, records[rid]["rule-digest"], ctx.rows[rid]["rule-digest"]) for rid in ctx.rows
            if rid in owing and (record := records.get(rid)) is not None
            and outcome(record, base) in (CONFIRMED, CONTRADICTED)]


@dataclasses.dataclass(frozen=True)
class ReRead:
    """A row owed a RE-READ and why: `fixed`, the note of its contradiction that has landed since the read
    (`fixed_since`), and `moved`, the entries of its location that no longer resolve (`moved_since`). One or both."""
    rule_id: str
    fixed: str | None
    moved: list[str]


def pin_reads(records: Iterable[dict[str, Any]], ctx: Context) -> list[tuple[str, str]]:
    """Every `(pin, path)` the re-read predicates read at the records' own pins: the file of each entry of the read's
    `code-location`, as the reader named it and as it is sited now (`moved_since`), and the note it names (`fixed_since`).
    `PinnedTrees.read_ahead` reads them in one batch (kb/Work PB6776)."""
    out = []
    for record in records:
        pin = record["read"]["pin"]
        out += [(pin, e.partition("#")[0]) for e in dict.fromkeys(entries_of(record, ctx) + sited_entries(record, ctx))
                if e.partition("#")[0]]
        if isinstance(work := record.get("work"), str) and NOTE.match(work):
            out.append((pin, f"{WORK_DIR}/{work}.md"))
    return out


def reread(ctx: Context, records: dict[str, dict[str, Any]], witnessed: bool = False) -> list[ReRead]:
    """The rows owed a RE-READ, in the catalog's order: each a DECIDED record (confirmed or contradicted: an undecided or
    stale one is in `owed` already) that is `fixed_since` its read (kb/Work PB5854) or `moved_since` it (kb/Work PB5863).
    `witnessed` keeps those that carry a test-ref of their own, as `owed` does. The record stays in the store, counted by
    its outcome, until the re-read replaces it (`import --replace`)."""
    tree = code_location.working_tree(ctx.root)
    out = []
    asked = {rid: records[rid] for rid in ctx.rows
             if rid in records and outcome(records[rid], ctx) in (CONFIRMED, CONTRADICTED)
             and (not witnessed or lineage.own_witness_refs(ctx.rows[rid], ctx.schema))}
    with pins_open(ctx.root) as pins:
        pins.read_ahead(pin_reads(asked.values(), ctx))
        for rid, record in asked.items():
            fixed = record["work"] if fixed_since(record, ctx) else None
            moved = moved_since(record, ctx, tree)
            if fixed or moved:
                out.append(ReRead(rid, fixed, moved))
    return out


def plan_doc(ctx: Context, records: dict[str, dict[str, Any]], witnessed: bool = False) -> dict[str, Any]:
    """What `plan --json` prints: the rows owed a read, and the rows owed a re-read, each with why it is there."""
    return {"owed": owed(ctx, records, witnessed),
            "re-read": [{"rule-id": r.rule_id, "fixed": r.fixed, "moved": r.moved} for r in reread(ctx, records, witnessed)]}


def reread_text(r: ReRead) -> str:
    why = ([f"fixed: {r.fixed} has landed since the read"] if r.fixed else []) + [f"moved: {m}" for m in r.moved]
    return f"{r.rule_id} ({'; '.join(why)})"


def verify_pins(ctx: Context, records: dict[str, dict[str, Any]]) -> dict[str, list[str]]:
    """Every record whose `code-location` does not resolve in the tree of its OWN pin, with why (kb/Work PB5863): the import
    refuses such a read now; this lists the ones imported before it did, for the dispatching session to judge. A pin that
    is no commit of the repository is named as such (a shallow checkout lacks old commits: this is a hand verb, never part
    of `--check`)."""
    out: dict[str, list[str]] = {}
    with pins_open(ctx.root) as pins:
        for rid, record in sorted(records.items()):
            pin = record["read"]["pin"]
            if not pins.is_commit(pin):
                out[rid] = [f"the pin {pin} is no commit of the repository at {ctx.root}"]
            elif bad := location_problems(record["reader"], pins.at(pin), ctx):
                out[rid] = bad
    return out


def older_years(root: pathlib.Path = REPO) -> list[int]:
    """Every older held edition that has a store of code reads."""
    return [e.year for e in inventory_schema.load_schema().all_editions
            if e.held and not e.newest and store.load(e.year, root)]


def check_edition(ctx: Context, records: dict[str, dict[str, Any]]) -> bool:
    """The audit of one edition's store (`check`): prints its counts, the reads owed a re-read (information) and every
    problem; True when it is RED."""
    with pins_open(ctx.root):
        problems = {rid: record_problems(r, ctx) for rid, r in sorted(records.items())}
        errs = [f"{rid}: {e}" for rid, es in problems.items() for e in es]
        # `reread` asks the tree and the pin: a record that does not stand is no question for it
        again = reread(ctx, records) if not errs else []
    c = store.counts(ctx.rows, ctx.schema, ctx.shared, {rid: r for rid, r in records.items() if not problems[rid]})
    print(f"{ctx.ed.year}: {len(records)} code read(s); {store.count_text(c)}")
    if not errs:
        if sited := sum(len(r.get("resited") or []) for r in records.values()):
            print(f"  {sited} code-location entr(ies) re-sited after a pure move, each verified against its pin and the tree "
                  "(kb/Work PB6614)")
        if again:
            print(f"  {len(again)} read(s) owed a re-read (information, never red): "
                  f"{sum(1 for r in again if r.fixed)} whose fix has landed since its read, "
                  f"{sum(1 for r in again if r.moved)} whose code has moved since its read: `plan` lists them")
        else:
            print("  no read is owed a re-read: no fix has landed and no code has moved since a read")
    for e in errs:
        print(f"  ⛔ {e}")
    return bool(errs)


def check(years: list[int]) -> int:
    """THE GATE'S CODE READS AUDIT over `years` (module docstring)."""
    red: list[int] = []
    schema = inventory_schema.load_schema()
    for y in years:
        ctx = Context.of(y, schema=schema)
        try:
            records = load(ctx)
        except SystemExit as e:
            print(f"  ⛔ {e.code}")
            red.append(y)
            continue
        if check_edition(ctx, records):
            red.append(y)
    print(f"=== CODE READS: {'GREEN' if not red else f'RED ({red})'} ===")
    return 1 if red else 0


# -- the command line -------------------------------------------------------------------------------------------------------

def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description="The code reads of an older edition's rules (kb/Work PB5759).")
    ap.add_argument("--check", type=int, nargs="?", const=0, metavar="YEAR",
                    help="every stored code read stands; with no YEAR every older held edition with a store: the gate's "
                         "CODE READS audit")
    sub = ap.add_subparsers(dest="cmd")
    im = sub.add_parser("import", help="the reader's and the refuter's files of an edition's slices become records")
    im.add_argument("--edition", type=int, required=True)
    im.add_argument("--reads", required=True, help="a directory of <slice>.json and <slice>-refute.json")
    im.add_argument("--pin", required=True, help="the commit the code was read at (40 hexadecimal digits)")
    im.add_argument("--record", help="the store to write (default the tracked one; another directory is a dry run)")
    im.add_argument("--replace", action="store_true", help="a read of a rule already recorded replaces its record")
    wk = sub.add_parser("work", help="name the kb/Work note of a record's mechanism")
    wk.add_argument("--edition", type=int, required=True)
    wk.add_argument("rule")
    wk.add_argument("note")
    ad = sub.add_parser("adjudicate", help="record the verdict a tracked file decides for a disagreement")
    ad.add_argument("--edition", type=int, required=True)
    ad.add_argument("rule")
    ad.add_argument("--verdict", required=True)
    ad.add_argument("--reason", required=True)
    ad.add_argument("--ref", required=True, help="the tracked file that decides it (repository-relative)")
    ad.add_argument("--work", help="the kb/Work note of the mechanism (required of a verdict that is not CONFORMS)")
    ad.add_argument("--replace", action="store_true")
    wd = sub.add_parser("withdraw", help="remove the record of a read that is defective as a read (its row is owed again)")
    wd.add_argument("--edition", type=int, required=True)
    wd.add_argument("rule")
    wd.add_argument("--reason", required=True)
    pl = sub.add_parser("plan", help="the KEPT rows still owed a read: what the campaign's slices are built from")
    pl.add_argument("--edition", type=int, required=True)
    pl.add_argument("--witnessed", action="store_true", help="only the rows that carry a test-ref of their own")
    pl.add_argument("--json", action="store_true")
    rs = sub.add_parser("resite", help="re-point a read whose member moved with its text unchanged (no re-read)")
    rs.add_argument("--edition", type=int, required=True)
    rs.add_argument("rule", nargs="?", help="the row to re-site (or --all)")
    rs.add_argument("--all", action="store_true", help="every read whose code moved: re-site each lawful move, list the rest")
    rs.add_argument("--from", dest="only", help="the entry as the reader named it (default: every entry that moved)")
    rs.add_argument("--to", help="the new site `path#Symbol` of --from (default: the one member with the same text among the "
                                 "files changed since --base)")
    rs.add_argument("--base", default="origin/main", help="what the files changed are measured from")
    vp = sub.add_parser("verify-pins", help="resolve every stored read's code-location at its own pin (a hand verb; "
                                            "not part of --check)")
    vp.add_argument("--edition", type=int, required=True)
    a = ap.parse_args(argv)
    if a.cmd is None:
        if a.check is None:
            ap.print_help()
            return 2
        return check([a.check] if a.check else older_years())
    ctx = Context.of(a.edition)
    tracked = store.store_dir(a.edition)
    if a.cmd == "plan":
        records = load(ctx)
        if a.json:
            print(json.dumps(plan_doc(ctx, records, a.witnessed), indent=1))
        else:
            rows, again = owed(ctx, records, a.witnessed), reread(ctx, records, a.witnessed)
            print(f"plan {a.edition}: {len(rows)} KEPT row(s){' with a witness of their own' if a.witnessed else ''} "
                  "owed a code read")
            print("\n".join(rows))
            print(f"plan {a.edition}: {len(again)} row(s) owed a RE-READ (import --replace): "
                  f"{sum(1 for r in again if r.fixed)} whose fix has landed since the read, "
                  f"{sum(1 for r in again if r.moved)} whose code has moved since the read")
            print("\n".join(reread_text(r) for r in again))
        return 0
    if a.cmd == "resite" and (a.all or a.rule is None):
        if not a.all or a.rule is not None or a.only or a.to:
            raise SystemExit(f"{TOOL}: resite: name one RULE-ID, or --all alone")
        records, made_by, refused, renamed_by = resite_all(ctx, tracked, a.base)
        store.write(records, tracked)
        for rid, why in refused.items():
            print(why)
        for rid, by_entry in renamed_by.items():
            for entry, renames in by_entry.items():
                print(f"resite {rid}: {entry}{renames_text(renames)}")
        print(f"resite --all {a.edition}: {len(made_by)} read(s) re-sited ({sum(map(len, made_by.values()))} entr(ies), "
              f"{sum(map(len, renamed_by.values()))} carrying declared renames); {len(refused)} refused, each owed a re-read (above)")
        return 1 if refused else 0
    if a.cmd == "resite":
        records, made, renamed = resite(ctx, tracked, a.rule, a.base, a.only, a.to)
        store.write(records, tracked)
        for m in made:
            print(f"resite {a.rule}: {m['from']} -> {m['to']} (member text {m['digest'][:12]} at the read's pin; the same now, "
                  f"untouched by the change that renamed its file, or differing only by declarations it renamed)"
                  f"{renames_text(renamed.get(m['from'], ()))}")
        print(f"resite {a.rule}: {outcome(load(ctx)[a.rule], ctx)}, {len(moved_since(load(ctx)[a.rule], ctx))} entr(ies) still moved")
        return 0
    if a.cmd == "verify-pins":
        records = load(ctx)
        bad = verify_pins(ctx, records)
        for rid, problems in bad.items():
            print(f"{rid} (pin {records[rid]['read']['pin'][:10]}, slice {records[rid]['read']['slice']}):")
            print("\n".join(f"  {p}" for p in problems))
        pins = len({r["read"]["pin"] for r in records.values()})
        print(f"verify-pins {a.edition}: {len(records)} record(s) at {pins} pin(s); {len(bad)} whose code-location does not "
              "resolve at its own pin")
        return 1 if bad else 0
    if a.cmd == "import":
        directory = pathlib.Path(a.record) if a.record else tracked
        records, imported, replaced = import_reads(ctx, pathlib.Path(a.reads), directory, a.pin, a.replace)
        store.write(records, directory)
        by = Counter(outcome(records[rid], ctx) for rid in imported)
        print(f"import {a.edition}: {len(imported)} read(s) -> {directory}: "
              + " · ".join(f"{by.get(o, 0)} {o}" for o in OUTCOMES))
        for rid in replaced:
            print(f"  replaced the earlier record of {rid}")
        return 0
    if a.cmd == "withdraw":
        records, removed = withdraw(ctx, tracked, a.rule, a.reason)
        store.write(records, tracked)
        print(f"withdraw {a.rule}: removed the record of slice {removed['read']['slice']} at pin {removed['read']['pin']} "
              f"({outcome(removed, ctx)}); reason: {a.reason.strip()}; the row is owed a read again")
        return 0
    if a.cmd == "work":
        store.write(attach_work(ctx, tracked, a.rule, a.note), tracked)
    else:
        store.write(adjudicate(ctx, tracked, a.rule, a.verdict, a.reason, a.ref, a.work, a.replace), tracked)
    record = load(ctx)[a.rule]
    print(f"{a.cmd} {a.rule}: {outcome(record, ctx)}" + (f", work {record['work']}" if "work" in record else ""))
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
