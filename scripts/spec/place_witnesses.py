#!/usr/bin/env python3
"""place_witnesses.py - THE placement of an older edition's checked drafts in the conformance suite (
DESIGN-spec-conformance-review.md §10.2, DESIGN-conformance-suite.md §3.5).

The edition audit's drafts pass wrote, for each 1985 rule of its own, a program and the outcome the rule requires
(`audit_batch.py`, the `drafts` pass); `run_drafts.py` ran them; a confirmation pass then checked each MATCH against the
rule's text and wrote one record per rule (`{"records": [...]}` files under a directory):

    CONFIRMED            the original draft witnesses the rule: it is placed (read from the audit run's drafts answers)
    WEAK | WRONG         the draft does not; the record carries its own `draft` and `redraft_run`: a MATCH redraft is
                         placed, a MISMATCH one is a filed defect and is not
    UNDECIDED            the record asks a `question` the texts leave open: no witness, listed for the register
    DRAFTED              a later pass wrote the witness itself (the triage of the drafts that did not match corrected a
                         suspect draft; the drafting pass wrote one for a rule the audit never drafted): the record names
                         its `pass` and carries the `draft` and its `redraft_run`, placed when that is MATCH
    HELD                 the witness is a case the suite already holds (`case`, `conformance:cases/<folder>/<id>`, or a
                         WiseOwl test's `conformance:wiseowl/cases/<folder>/<id>`): nothing is written, the record joins
                         it to the rule (kb/Work PB5453)

Records whose drafts are EQUAL witness their rules with one program: they are judged once and placed as ONE case, led
by the first record's rule (its id and clause folder), its header naming every rule (kb/Work PB5453).

This script does the placement from the records, never by hand:

    python scripts/spec/place_witnesses.py --confirm DIR --state DIR --batch FILE [--summary FILE] [--cobol PATH]
                                           [--edition 1985] [--jobs 8] [--replace | --beside] [--defer-current]
    python scripts/spec/place_witnesses.py --self-test

A run that places a case ends with `conformance-suite/harness/bring_current.py` (scratch beside `--batch`): a placed or
replaced case is an input of the status readings and of GnuCOBOL's measured population, recorded again there, so the
tree it leaves passes `generate.py --check` (a caller that places several files passes `--defer-current` to each and
runs `bring_current.py` once, after the last); `clear.py` then judges each placed test's portability (kb/Work PB7511).

Each witness is first judged again on THIS build through the harness (`run_drafts.harness_run`, `run_drafts.judge`: the
one judge of a draft); one that does not match is not placed. A placed witness is ONE test of the rule, in the folder
of the rule's own clause of its own edition (`cases/<clause>@<year>-<Name>/`, the newest edition's rule unqualified
`cases/<clause>-<Name>/`; the folder the suite already holds for that clause and year when it holds one: the generator's
CLAUSE_FOLDER), its id the rule id (`.` spelled `_`), `portable: unverified` until a clause pass clears its portability (design §6: a draft is a
model's, checked against its rule, never yet against the portability lint or the profiles' `requires`):
- an OUTPUT draft is a test accepted at the edition, its `.out` the draft's DISPLAYed lines;
- a REFUSED draft is a test WiseOwl must refuse, `wiseowl/diagnostics/<id>.json` naming the edition and the code the
  compiler reports AT the draft's violating line (read with the adapter's own diagnostic pattern). Its control proved the
  refusal the rule's when it was judged; the control's expected output is no draft's, so the flagged form (design §3.2)
  waits for the clause pass that writes it.
A draft's library texts (its `files`, audit_batch.py `draft_problem`) lie beside its test and its header declares them
(`files`, design §3.1), as the harness staged them when it judged the draft. A library text in a
library folder (`<library>/<file>`, `COPY text-name OF library-name`) is declared in the test's `libraries` field
(design section 3.1: every adapter maps a named library to a folder of that name), and the test is portable like any
other. A library text
whose name the folder already holds with other text (another test's) refuses the run before it writes anything. A
refusal the compiler reports with no error at the violating line is skipped too (a warning alone refuses nothing).

LANDING A FAILING WITNESS (`--land-failing`, DESIGN-conformance-suite.md section 8, the owner's order of work step 1: a test
WiseOwl fails lands as written, uncleared, with its failure recorded). Without it a witness that does not match on this
build is skipped, as above. With it every witness a record gives is placed whatever this build does with it: a CONFIRMED
draft that does not match, a WEAK or WRONG record's redraft whatever its run (a MISMATCH redraft is the candidate defect the
writer's text says it is), a DRAFTED record's witness likewise, and an UNDECIDED record's original draft, its question
written in the test's comment (`UNDECIDED: ...`) for the triage that decides the test or the compiler is wrong. Each
placed witness this build fails is listed (`failing`), and `measurements.py record --compiler wiseowl` records its failure
from a run of the placed tests. A refused draft is still placed only with the code WiseOwl reports at its line: a refusal
WiseOwl does not make has no WiseOwl refusal to write. An accepted witness of a rule whose test id already names a WiseOwl
refusal (the rule's violation, placed earlier) is the rule's legal form, placed beside it as `<id>-legal`.

A rule is placed once, whichever pass's records place it. A run that places a rule whose test the suite already holds
leaves it alone when the case it would write is the one there, byte for byte (its program and the sidecars of its shape,
and no other); when it is not, the run is refused before it writes anything, naming the source the placed test was placed
from and the records file that places it again. `--replace` replaces it instead: every file of the old case (its program
in whatever clause folder, its `.out` files, its `wiseowl/diagnostics/` refusal) is removed before the new one is written.
`--beside` keeps it and places the new witness beside it, at the first `<id>-<n>` (n = 2, 3, ...) that is free or holds
this very case: the witness of another arm of the rule, or of the arm the old case does not reach, and the old case is
still a test of what it shows (an accepted control beside a refusal, one leg of the rule beside another).

The witness of a rule whose change record is its own (`next` not `chained`: CHANGED, REMOVED), or whose row holds a
verdict of its own, is recorded as a WITNESS-ONLY record (`{"rule-id", "test-ref"}`) in the batch this writes, for
`record_verdicts.py --edition <year>`; its verdict (CONFORMS needs the code read, `code-location`) is the adjudicator's,
never this script's. A KEPT rule's verdict and test are its chain's (design section 10.2: its store row holds none), so
it is placed and listed, never recorded. A rule the store holds NO adjudication of (no verdict, no change record: a 1985
row read on its own text, kb/Work PB5453) is recorded with ITS OWN VERDICT when the record that places its witness
carries the adjudication (`ADJUDICATION`: `verdict`, and `code-location` and `notes` as the schema's `requires` of the
verdict asks): the full record `{"rule-id", "verdict", ..., "test-ref"}`, so the verdict, the code location and the test
reach the store through this one batch and never by hand. A record whose adjudication is malformed, or that adjudicates
a rule the store already adjudicates, refuses the run before it writes anything; a rule with neither is listed
`unclassified`.
"""
from __future__ import annotations

import argparse
import collections
import json
import pathlib
import re
import shutil
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor
from dataclasses import dataclass, field
from typing import Any

REPO = pathlib.Path(__file__).resolve().parents[2]
SUITE = REPO / "conformance-suite"
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
sys.path.insert(0, str(SUITE / "harness"))
import citation  # noqa: E402  (the one citation writer)
import generate  # noqa: E402  (the suite's ONE reader of a test's header: the files a placed test declares)
import inventory_schema  # noqa: E402
import inventory_view  # noqa: E402  (THE view of an edition's rules)
import run as harness  # noqa: E402
import rule_chains  # noqa: E402  (THE citation of a catalog rule by its numbered designator)
import run_drafts  # noqa: E402  (THE judge of a draft: its tests, its harness run, its verdict)
import toolchain  # noqa: E402  (scripts/: where a build releases the compiler)
from audit_batch import answers_by_id  # noqa: E402
from message_batches import write_atomic  # noqa: E402
sys.path.append(str(REPO / "scripts"))
from standard_streams import ensure_utf8  # noqa: E402

TOOL = "place_witnesses"
#: The confirmation pass's decisions, and the redraft outcome that makes a WEAK or WRONG record a witness.
CONFIRMED, UNDECIDED, REDRAFTED, PLACEABLE_REDRAFT = "CONFIRMED", "UNDECIDED", ("WEAK", "WRONG"), run_drafts.MATCH
#: A witness a later pass wrote and ran itself; its record names that pass.
DRAFTED = "DRAFTED"
#: A witness the suite already holds (kb/Work PB5453): the record names the case (`case`, `conformance:cases/<folder>/<id>`)
#: instead of carrying a draft; nothing is written, the gate runs it, and the record joins it to the rule.
HELD = "HELD"
#: The fields of a confirmation record that adjudicate a rule the store holds no adjudication of (`batch_of`).
ADJUDICATION = ("verdict", "code-location", "notes")
#: A fixed-form comment line of a placed test: the indicator `*>` in columns 7-8, the text inside margin R (column 72).
COMMENT, MARGIN = "      *> ", 72
#: The two homes of a case under the suite (`<root>/<clause folder>/<id>.cob`): the portable cases and the WiseOwl tests
#: (a test whose outcome rests on an implementor's choice, as where a library folder's text is found; design §3.1).
CASE_ROOTS = ("cases", "wiseowl/cases")
#: A draft's optional `determination`: the docs/conformance determination (`DOC-A.1-<n>`, with what it fixes) its expected
#: outcome rests on, where the rule leaves that outcome to the implementor; the placed test's comment names it.
DETERMINATION = "determination"


@dataclass(frozen=True)
class Witness:
    rule_id: str
    draft: dict[str, Any]
    #: what the draft is: the audit's own (CONFIRMED) or the confirmation pass's redraft
    source: str
    #: the records file whose record gives it
    origin: pathlib.Path
    #: the record's own adjudication of a rule the store holds none of (`ADJUDICATION`), empty when it gives none
    adjudication: tuple[tuple[str, str], ...] = ()
    #: the question an UNDECIDED record asks, for a witness landed with it (`--land-failing`)
    question: str = ""


@dataclass
class Sorted:
    witnesses: list[Witness]
    #: rule id -> the question an UNDECIDED record asks
    undecided: dict[str, str]
    #: rule id -> why a record gives no witness (a MISMATCH redraft: a filed defect; a CONFIRMED rule with no draft)
    unplaced: dict[str, str]


def read_confirmations(directory: pathlib.Path) -> list[tuple[pathlib.Path, dict[str, Any]]]:
    """Every record of every `*.json` under `directory` (`{"records": [...]}`) with the file that holds it, in file order;
    a rule twice is refused."""
    records: list[tuple[pathlib.Path, dict[str, Any]]] = []
    for f in sorted(directory.glob("*.json")):
        records += [(f, r) for r in json.loads(f.read_text(encoding="utf-8"))["records"]]
    twice = [r for r, n in collections.Counter(r["rule-id"] for _, r in records).items() if n > 1]
    if twice:
        raise SystemExit(f"{TOOL}: {directory} decides {', '.join(sorted(twice)[:5])} more than once")
    return records


def sort_records(records: list[tuple[pathlib.Path, dict[str, Any]]], drafts: dict[str, dict[str, Any]],
                 land_failing: bool = False) -> Sorted:
    """The witnesses the records give, the UNDECIDED records' questions, and why each other record gives none. With
    `land_failing` a redraft is a witness whatever its run, and an UNDECIDED record's original draft is one, carrying its
    question (the module docstring)."""
    out = Sorted([], {}, {})
    for origin, r in records:
        rid, decision = r["rule-id"], r["decision"]
        own = tuple((k, r[k]) for k in ADJUDICATION if k in r)
        if decision == CONFIRMED:
            if rid in drafts:
                out.witnesses.append(Witness(rid, drafts[rid], "the audit's draft, confirmed", origin, own))
            else:
                out.unplaced[rid] = "CONFIRMED, but the audit run holds no draft of it"
        elif decision in REDRAFTED and (land_failing or r.get("redraft_run") == PLACEABLE_REDRAFT):
            out.witnesses.append(Witness(rid, r["draft"], f"the confirmation pass's redraft ({decision} original)",
                                         origin, own))
        elif decision == DRAFTED and (land_failing or r.get("redraft_run") == PLACEABLE_REDRAFT):
            out.witnesses.append(Witness(rid, r["draft"], f"written and run by {r['pass']}", origin, own))
        elif decision == HELD:
            out.witnesses.append(Witness(rid, {HELD: r["case"]}, f"the suite's case {r['case']}", origin, own))
        elif decision == UNDECIDED:
            out.undecided[rid] = r.get("question") or ""
            if land_failing and rid in drafts:
                out.witnesses.append(Witness(rid, drafts[rid], "the audit's draft, its confirmation UNDECIDED", origin, own,
                                             out.undecided[rid]))
        else:
            out.unplaced[rid] = f"{decision}, redraft {r.get('redraft_run')}: a filed defect, never a witness"
    return out


def clause_of(section: str) -> str:
    """The clause that holds a rule's block: its section without the block's own subclause (`VI.6.18.4` -> `VI.6.18`)."""
    parts = section.split(".")
    return ".".join(parts[:-1]) if len(parts) > 1 else section


def row_citation(row: dict[str, Any], year: int) -> str:
    """The citation a placed test's comment gives its rule: the catalog's own where its rows carry one (an older
    edition's), else the rule's numbered designator (`rule_chains.cited`: the newest edition's rows carry none), else its
    clause alone (a general format, an unnumbered paragraph)."""
    return (row.get("citation") or rule_chains.cited(row, year)
            or citation.render(citation.Citation(year, row["section"], None)))


def clause_folders(suite: pathlib.Path) -> dict[tuple[str, int | None], str]:
    """The clause folder `cases/` already holds for each clause and folder year (generate.py `CLAUSE_FOLDER`): a rule is
    placed in it, never in a second folder of the same clause under another name."""
    held: dict[tuple[str, int | None], str] = {}
    for folder in sorted(p for p in (suite / CASE_ROOTS[0]).glob("*") if p.is_dir()):
        if m := generate.CLAUSE_FOLDER.match(folder.name):
            held.setdefault((m.group("clause"), int(m.group("year")) if m.group("year") else None), folder.name)
    return held


def folder_year(rule_id: str, ed: inventory_schema.Edition, schema: inventory_schema.Schema) -> int | None:
    """The year a rule's clause folder is qualified with (DESIGN-conformance-suite.md section 3.5, generate.py
    `folder_year`): an older held edition's year, the edition a qualified id names (`GR-A.2.5.3-4@2002`), or None for
    a rule of the newest edition, whose folder is unqualified."""
    if not ed.newest:
        return ed.year
    qualifier = schema.qualifier_of(rule_id)
    return int(qualifier) if qualifier is not None else None


def clause_names(rows: list[dict[str, Any]]) -> dict[str, str]:
    """Each clause's folder name: the subject most of its rules carry (the first in the catalog's order on a tie), in
    the folder's letters (`THE INSPECT STATEMENT` -> `INSPECT-STATEMENT`)."""
    subjects: dict[str, collections.Counter[str]] = collections.defaultdict(collections.Counter)
    for row in rows:
        subjects[clause_of(row["section"])][row.get("subject") or ""] += 1
    names = {}
    for clause, counts in subjects.items():
        words = re.findall(r"[A-Za-z0-9]+", counts.most_common(1)[0][0])
        if words and words[0].upper() == "THE":
            words = words[1:]
        names[clause] = "-".join(words[:6]) or "Rules"
    return names


#: The suffix of an accepted witness's id where the rule's own id names its placed refusal (`place`).
LEGAL = "-legal"


def test_id(rule_id: str) -> str:
    return rule_id.replace(".", "_")


def wrapped(text: str) -> list[str]:
    """`text` as fixed-form comment lines inside margin R."""
    lines, line = [], ""
    for word in text.split():
        if line and len(COMMENT) + len(line) + 1 + len(word) > MARGIN:
            lines.append(COMMENT + line)
            line = word
        else:
            line = f"{line} {word}" if line else word
    return lines + ([COMMENT + line] if line else [])


def draft_key(draft: dict[str, Any]) -> str:
    """The identity of a draft: two records whose drafts are equal witness their rules with ONE program, so they are
    placed as one case (`place`)."""
    return json.dumps(draft, sort_keys=True, ensure_ascii=False)


def render(w: Witness, row: dict[str, Any], ed: inventory_schema.Edition, code: str | None,
           also: list[dict[str, Any]] = (), tid: str | None = None, editions: list[str] | None = None) -> str:
    """The test's text: its metadata block (README, "A test"), the comment naming the rule (and each further rule `also`
    the same draft witnesses) and why each leg can fail, then the draft's program. Its `accept` is spelled by the schema's
    one writer (`spell_placement` over the schema's `editions`: `{from: 2023}` at the newest edition)."""
    spelling = ed.spelling
    editions = editions if editions is not None else inventory_schema.load_schema().editions
    accepted = w.draft["expected"]["outcome"] == "output"
    files = sorted(n for n in w.draft.get("files", {}) if "/" not in n)
    libraries: dict[str, list[str]] = {}
    for name in sorted(n for n in w.draft.get("files", {}) if "/" in n):
        library, _, text = name.partition("/")
        libraries.setdefault(library, []).append(text)
    named = ", ".join(f"{lib}: [{', '.join(texts)}]" for lib, texts in libraries.items())
    rules = ", ".join([w.rule_id, *(r["rule-id"] for r in also)])
    header = [f"id: {tid or test_id(w.rule_id)}", f"rules: [{rules}]", *([f"accept: {inventory_schema.spell_placement([spelling], editions)}"] if accepted else []),
              *([f"files: [{', '.join(files)}]"] if files else []), *([f"libraries: {{{named}}}"] if named else []),
              "source-format: fixed", "portable: unverified"]
    if accepted:
        why = (f"An output test: the program must translate and run at {spelling} and DISPLAY exactly the lines its .out "
               f"holds, the outcome the rule requires.")
    else:
        why = (f"A refusal: the rule forbids line {w.draft['expected']['line']} of the program below, and WiseOwl refuses "
               f"it at {spelling} with {code} there; a compiler that accepts it fails.")
    if libraries:
        why += (" Its named COBOL libraries are declared in `libraries`, each a folder of its texts beside the test, as every "
                "adapter makes a library available (design section 3.1).")
    if w.draft.get(DETERMINATION):
        # An outcome the rule leaves to the implementor (a native ordinal, where margin R stands): the header names the
        # determination it rests on, so it never reads as the outcome the rule alone requires (kb/Work PB5453).
        why += f" Its expected outcome rests on the implementor's determination {w.draft[DETERMINATION]}, not on the rule alone."
    if w.question:
        why += f" UNDECIDED: the confirmation pass asked whether the text decides the outcome: {w.question}"
    cited = "; ".join(dict.fromkeys([row_citation(row, ed.year), *(row_citation(r, ed.year) for r in also)]))
    comment = wrapped(f"{cited} ({row.get('subject') or row['section']}). {why} Placed from {w.source} by "
                      f"scripts/spec/place_witnesses.py (kb/Work PB4995).")
    lines = ["      *>--- conformance-case", *(COMMENT + h for h in header), "      *>---", *comment]
    return "\n".join(lines + [w.draft["program"].rstrip("\n")]) + "\n"


def refusal_code(run: harness.Run, edition: str, test: dict[str, Any]) -> str | None:
    """The code of the ERROR the compiler reports at the refused draft's violating line, read with the adapter's own
    diagnostic pattern (its `severity` and `code` groups), or None when it reports none there."""
    pattern = run.adapter.diagnostic
    if not {"severity", "code"} <= set(pattern.groupindex):
        raise SystemExit(f"{TOOL}: the {run.adapter.compiler} adapter's diagnostic pattern has no `severity` and `code` "
                         f"groups, so a refusal's code cannot be read")
    work = run.work / (test["id"] + "-code")
    try:
        source, program = run.stage(test, work)
        step = run.operation("compile", edition, test, work, source, program)
        site = harness.site_of(test)
        return next((d.kind[1] for d in run.diagnostics(step, source, test) if d.kind[0] == "error" and (d.file, d.line) in site), None)
    finally:
        shutil.rmtree(work, ignore_errors=True)


@dataclass
class Placement:
    #: rule id -> (folder, test id, code or None)
    placed: dict[str, tuple[str, str, str | None]]
    #: rule id -> why it is not placed
    skipped: dict[str, str]
    #: the placed rules whose case the suite already held, byte for byte (nothing written)
    unchanged: list[str]
    #: rule id -> this build's verdict of a placed witness it does not match (`--land-failing`)
    failing: dict[str, str] = field(default_factory=dict)


def declared(program: pathlib.Path) -> list[pathlib.Path]:
    """The files a placed test's header declares (`files`, and each text of a library `libraries` names, in the library's
    folder: read by the generator's own header reader), beside it."""
    header, _ = generate.read_header(program.read_text(encoding="utf-8"))
    if header is None:
        return []
    libraries = header.fields.get("libraries") or {}
    return ([program.parent / f for f in (header.fields.get("files") or [])]
            + [program.parent / lib / text for lib, texts in libraries.items() for text in texts])


def case_files(suite: pathlib.Path, tid: str) -> list[pathlib.Path]:
    """Every file of `suite` that is test `tid`'s case: its program in whatever clause folder, the expected-output files
    beside it (`<id>.out`, `<id>.<...>.out`: generate.py's names), the library texts it declares, and its refusal
    (`wiseowl/diagnostics/<id>.json`, `<id>.<step file>.json`)."""
    programs = sorted(p for root in CASE_ROOTS for p in (suite / root).glob(f"*/{tid}.cob"))
    outs = [o for p in programs for o in sorted(p.parent.glob(f"{tid}.*out")) if o.name.endswith(".out")]
    libraries = [f for p in programs for f in declared(p) if f.is_file()]
    diagnostics = suite / "wiseowl" / "diagnostics"
    refusals = [f for f in (diagnostics / f"{tid}.json", *sorted(diagnostics.glob(f"{tid}.*.json"))) if f.is_file()]
    return programs + outs + libraries + refusals


def same_case(held: list[pathlib.Path], case: dict[pathlib.Path, str]) -> bool:
    """Is the case the suite holds (`case_files`) the one `case` would write, byte for byte, with no other file?"""
    return {f: f.read_bytes() for f in held} == {f: text.encode("utf-8") for f, text in case.items()}


def declared_by_others(program: pathlib.Path) -> set[pathlib.Path]:
    """The files another test of `program`'s folder declares (a library text two tests share is neither one's to
    remove)."""
    return {f for p in sorted(program.parent.glob("*.cob")) if p != program for f in declared(p)}


def placed_from(program: pathlib.Path) -> str:
    """The source a placed test names in its comment (`Placed from <source> by scripts/spec/place_witnesses.py`)."""
    text = " ".join(line[len(COMMENT):] for line in program.read_text(encoding="utf-8").splitlines()
                    if line.startswith(COMMENT))
    m = re.search(r"Placed from (.+?) by scripts/spec/place_witnesses\.py", text)
    return m.group(1) if m else "a source this script does not name (it did not place it)"


def judge_all(witnesses: list[Witness], adapter: pathlib.Path, variables: dict[str, str], edition: str,
              jobs: int) -> dict[str, tuple[str, str | None]]:
    """Each witness judged on this build: rule id -> (its verdict or the reason it fails, the refusal's code). Equal
    drafts (`draft_key`) are judged once, under the first one's rule, and the verdict is every one's."""
    lead: dict[str, str] = {}
    for w in witnesses:
        lead.setdefault(draft_key(w.draft), w.rule_id)
    unique = [w for w in witnesses if lead[draft_key(w.draft)] == w.rule_id and HELD not in w.draft]
    got = _judge_unique(unique, adapter, variables, edition, jobs)
    got.update({w.rule_id: (run_drafts.MATCH, None) for w in witnesses if HELD in w.draft})   # the gate runs a held case
    return {w.rule_id: got[lead[draft_key(w.draft)]] for w in witnesses}


def _judge_unique(witnesses: list[Witness], adapter: pathlib.Path, variables: dict[str, str], edition: str,
                  jobs: int) -> dict[str, tuple[str, str | None]]:
    with tempfile.TemporaryDirectory(prefix="witnesses-") as scratch:
        root = pathlib.Path(scratch)
        tests = {w.rule_id: run_drafts.tests_of(root, w.rule_id, w.draft) for w in witnesses}
        run = run_drafts.harness_run(root, adapter, variables, edition, tests)

        def one(rid: str) -> tuple[str, str | None]:
            test = tests[rid][0]
            got = run_drafts.judge(run, edition, test)
            if got["verdict"] != run_drafts.MATCH:
                return f"{got['verdict']} on this build: {got['reason']}", None
            return run_drafts.MATCH, refusal_code(run, edition, test) if test["expect"] == "flag" else None

        with ThreadPoolExecutor(max_workers=max(1, jobs)) as pool:
            return dict(zip(tests, pool.map(one, tests)))


def place(witnesses: list[Witness], rows: dict[str, dict[str, Any]], names: dict[str, str], ed: inventory_schema.Edition,
          judged: dict[str, tuple[str, str | None]], suite: pathlib.Path, replace: bool = False,
          land_failing: bool = False, schema: inventory_schema.Schema | None = None, beside: bool = False) -> Placement:
    """Write each witness that holds on this build into `suite`; the rest are skipped with their reason. A rule whose
    test the suite already holds is left alone when its case is the one this would write, byte for byte; otherwise the
    whole run is refused before anything is written, unless `replace`, when the old case's files are removed first, or
    `beside`, when the new one is placed beside it as `<id>-<n>`."""
    schema = schema or inventory_schema.load_schema()
    folders = clause_folders(suite)
    out = Placement({}, {}, [])
    #: rule id -> the files of its case (path -> text)
    cases: dict[str, dict[pathlib.Path, str]] = {}
    #: rule id -> its library texts (path -> text), a part of its case
    library_texts: dict[str, dict[pathlib.Path, str]] = {}
    # Records whose drafts are equal witness their rules with ONE program: one case, its header naming every rule, led
    # by the first record's rule (its id, its clause folder), never a copy per rule.
    groups: dict[str, list[Witness]] = {}
    for w in witnesses:
        if rows.get(w.rule_id) is None:
            out.skipped[w.rule_id] = f"no rule of the {ed.year} catalog"
        else:
            groups.setdefault(draft_key(w.draft), []).append(w)
    for w, *also in groups.values():
        members = [w.rule_id, *(x.rule_id for x in also)]
        row = rows[w.rule_id]
        if HELD in w.draft:
            ref = w.draft[HELD]
            folder, _, tid = ref.removeprefix("conformance:").rpartition("/")
            if (not ref.startswith("conformance:") or folder.rpartition("/")[0] not in CASE_ROOTS
                    or not (suite / folder / f"{tid}.cob").is_file()):
                out.skipped.update(dict.fromkeys(members, f"the held case {ref} is no case of the suite"))
            else:
                out.placed.update(dict.fromkeys(members, (folder, tid, None)))
            continue
        verdict, code = judged.get(w.rule_id, ("not judged", None))
        refused = w.draft["expected"]["outcome"] != "output"
        why = None
        if verdict != run_drafts.MATCH and (refused or not land_failing):
            why = verdict
        elif refused and code is None:
            why = (f"the compiler reports no error at its violating line {w.draft['expected']['line']} "
                   "(a warning refuses nothing)")
        if why is not None:
            out.skipped.update(dict.fromkeys(members, why))
        else:
            clause, year = clause_of(row["section"]), folder_year(w.rule_id, ed, schema)
            name = folders.get((clause, year)) or (f"{clause}@{year}" if year else clause) + f"-{names[clause]}"
            folder, tid = f"{CASE_ROOTS[0]}/{name}", test_id(w.rule_id)
            if not refused and (suite / "wiseowl" / "diagnostics" / f"{tid}.json").is_file():
                tid += LEGAL   # the rule's violation is placed under its id: this is its legal form, beside it
            if verdict != run_drafts.MATCH:
                out.failing.update(dict.fromkeys(members, verdict))
            where = suite / folder

            def case_of(tid: str) -> dict[pathlib.Path, str]:
                case = {where / f"{tid}.cob": render(w, row, ed, code, [rows[x.rule_id] for x in also], tid,
                                                     schema.editions)}
                if refused:
                    case[suite / "wiseowl" / "diagnostics" / f"{tid}.json"] = json.dumps(
                        {"refuse-at": [ed.spelling], "expect": code}) + "\n"
                else:
                    case[where / f"{tid}.out"] = "\n".join(w.draft["expected"]["output"]) + "\n"
                case.update({where / name: text for name, text in w.draft.get("files", {}).items()})
                return case

            case = case_of(tid)
            if beside:
                # the rule's id holds another witness: this one goes beside it, at the first `<id>-<n>` that is free or
                # already holds this very case, and the one there stays
                base, n = tid, 1
                while (held_files := case_files(suite, tid)) and not same_case(held_files, case):
                    n += 1
                    tid = f"{base}-{n}"
                    case = case_of(tid)
            libraries = {where / name: text for name, text in w.draft.get("files", {}).items()}
            cases[w.rule_id] = case
            library_texts[w.rule_id] = libraries
            out.placed.update(dict.fromkeys(members, (folder, tid, code)))
    by_rule = {w.rule_id: w for w in witnesses}
    held = {rid: case_files(suite, out.placed[rid][1]) for rid in cases}
    for rid, case in cases.items():
        if same_case(held[rid], case):
            out.unchanged.append(rid)
    # A library text is one file of its folder, named by the program's COPY: two cases of this run, or a case and another
    # test the folder already holds, that need one name with different text cannot both be placed.
    clashes, needed = [], {}
    for rid, libraries in library_texts.items():
        for f, text in libraries.items():
            first, wanted = needed.setdefault(f, (rid, text))
            if wanted != text:
                clashes.append(f"  {f.relative_to(suite).as_posix()}: {first} and {rid} need it with different text")
            elif f.is_file() and f not in held[rid] and f.read_bytes() != text.encode("utf-8"):
                clashes.append(f"  {f.relative_to(suite).as_posix()}: {rid} needs it, and the folder holds another test's "
                               f"text of that name")
    if clashes:
        raise SystemExit(f"{TOOL}: {len(clashes)} library text(s) clash (nothing was written):\n" + "\n".join(clashes))
    differing = [rid for rid in cases if held[rid] and rid not in out.unchanged]
    if differing and not replace:
        lines = [f"  {rid}: {held[rid][0].relative_to(suite).as_posix()} was placed from {placed_from(held[rid][0])}; "
                 f"{by_rule[rid].origin} places {by_rule[rid].source}, a different case" for rid in sorted(differing)]
        raise SystemExit(f"{TOOL}: {len(differing)} rule(s) already placed differently (--replace replaces them; nothing "
                         f"was written):\n" + "\n".join(lines))
    for rid, case in cases.items():
        if rid in out.unchanged:
            continue
        shared = {f for p in held[rid] if p.suffix == ".cob" for f in declared_by_others(p)}
        for f in held[rid]:
            if f not in shared:
                f.unlink()
        for f, text in case.items():
            f.parent.mkdir(parents=True, exist_ok=True)
            f.write_text(text, encoding="utf-8", newline="\n")
    return out


def unadjudicated(row: dict[str, Any], change: inventory_schema.ChangeRecord) -> bool:
    """Does the store hold no adjudication of the row: no verdict and no change record?"""
    return not row.get("verdict") and change.kinds.get((row.get("next") or {}).get("kind", "")) is None


def adjudication_errors(witnesses: list[Witness], rows: dict[str, dict[str, Any]], schema: inventory_schema.Schema
                        ) -> list[str]:
    """Why a witness's own adjudication cannot be recorded with it (`batch_of`): it adjudicates a rule the store already
    adjudicates (the record would be dropped unseen), its verdict is none of the schema's, or it lacks a field the
    schema's `requires` of the verdict asks (other than the `test-ref` the placement gives)."""
    out = []
    for w in witnesses:
        own, row = dict(w.adjudication), rows.get(w.rule_id)
        if not own or row is None:
            continue
        where = f"{w.origin}: {w.rule_id}"
        if all(str(row.get(k) or "") == str(v) for k, v in own.items()):
            continue   # the store holds this very adjudication (a re-run after its batch was applied): a witness-only join
        if not unadjudicated(row, schema.next):
            out.append(f"{where}: the record adjudicates a rule the store already adjudicates; a witness joins that "
                       "adjudication as a witness-only record, so drop its verdict fields")
        elif own.get("verdict") not in schema.verdicts:
            out.append(f"{where}: verdict {own.get('verdict')!r} is not one of {sorted(schema.verdicts)}")
        elif missing := [f for f in schema.requires(own["verdict"]) if f != "test-ref" and not str(own.get(f, "")).strip()]:
            out.append(f"{where}: verdict {own['verdict']} requires {missing}, which the record does not give")
    return out


def batch_of(placement: Placement, rows: dict[str, dict[str, Any]], change: inventory_schema.ChangeRecord,
             label: str, witnesses: list[Witness] = ()) -> tuple[dict[str, Any], list[str], list[str]]:
    """The records of every placed rule, in the one batch: a WITNESS-ONLY record for a rule whose verdict is its own (its
    change record is not `chained`, or its row holds a verdict of its own); the FULL record (its own adjudication and the
    witness, `ADJUDICATION`) for a rule the store holds no adjudication of when the record that placed it carries one;
    the placed rules whose verdict is their chain's, which no record of their own edition may carry; and the placed rules
    with neither an adjudication nor a record of one, whose witness waits for the record that classifies them."""
    own = {w.rule_id: dict(w.adjudication) for w in witnesses}
    records, chained, unclassified = [], [], []
    for rid, (folder, tid, _) in sorted(placement.placed.items()):
        ref = f"conformance:{folder}/{tid}"
        kind = change.kinds.get((rows[rid].get("next") or {}).get("kind", ""))
        if kind is not None and kind.chained and not rows[rid].get("verdict"):
            chained.append(rid)
        elif kind is not None or rows[rid].get("verdict"):
            records.append({"rule-id": rid, "test-ref": ref})
        elif own.get(rid):
            records.append({"rule-id": rid, **own[rid], "test-ref": ref})
        else:
            unclassified.append(rid)
    return {"batch": label, "records": records}, chained, unclassified


def summary_of(s: Sorted, placement: Placement, chained: list[str], unclassified: list[str]) -> dict[str, Any]:
    kinds = collections.Counter("refusal" if code else "output" for _, _, code in placement.placed.values())
    return {"placed": len(placement.placed), "placed-by-kind": dict(sorted(kinds.items())),
            "unchanged": len(placement.unchanged), "failing": dict(sorted(placement.failing.items())),
            "recorded": len(placement.placed) - len(chained) - len(unclassified), "chained": chained,
            "unclassified": unclassified,
            "skipped": dict(sorted(placement.skipped.items())), "unplaced": dict(sorted(s.unplaced.items())),
            "undecided": dict(sorted(s.undecided.items()))}


def run_placement(confirm: pathlib.Path, state: pathlib.Path, year: int, adapter: pathlib.Path, variables: dict[str, str],
                  jobs: int, suite: pathlib.Path, rows: list[dict[str, Any]] | None = None,
                  schema: inventory_schema.Schema | None = None, replace: bool = False, land_failing: bool = False,
                  beside: bool = False) -> tuple[dict[str, Any], dict[str, Any]]:
    schema = schema or inventory_schema.load_schema()
    ed = schema.edition(year)
    rows = rows if rows is not None else inventory_view.inventory(year, schema)
    by_id = {r["rule-id"]: r for r in rows}
    s = sort_records(read_confirmations(confirm), answers_by_id(state, "drafts"), land_failing)
    if bad := adjudication_errors(s.witnesses, by_id, schema):   # before anything is judged or written
        raise SystemExit(f"{TOOL}: {len(bad)} record(s) adjudicate what cannot be recorded (nothing was written):\n  "
                         + "\n  ".join(bad))
    judged = judge_all(s.witnesses, adapter, variables, ed.spelling, jobs)
    placement = place(s.witnesses, by_id, clause_names(rows), ed, judged, suite, replace, land_failing, schema, beside)
    batch, chained, unclassified = batch_of(placement, by_id, schema.next, f"place-witnesses-{year}", s.witnesses)
    return batch, summary_of(s, placement, chained, unclassified)


# -- self-test ------------------------------------------------------------------------------------------------------------

def self_test() -> int:
    """Three planted records through the harness's stub compiler (run.py `_STUB`): a CONFIRMED output draft of a CHANGED
    rule, a WEAK record's MATCH redraft refusing at its line (a KEPT rule), and an UNDECIDED record; then a redraft that
    COPYs the library text it carries (placed with it), one whose text lies in a library folder (a WiseOwl test), a refusal the
    compiler only warns about, a MISMATCH redraft, a MATCH record that mismatches on this build and a DRAFTED record its
    pass ran to MISMATCH; then the same records again (nothing written), a draft needing a placed library text's name with
    other text (refused), another pass's records that place two of the rules in the other shape (refused) and the same
    with `--replace`."""
    from audit_batch import Pass, custom_id, write_plan  # noqa: PLC0415
    fails: list[str] = []

    def ok(cond: bool, what: str) -> None:
        print(("  ok    " if cond else "  FAIL  ") + what)
        if not cond:
            fails.append(what)

    schema = inventory_schema.load_schema()
    with tempfile.TemporaryDirectory() as tmp:
        root = pathlib.Path(tmp)
        stub = root / "stubcc.py"
        stub.write_text(harness._STUB, encoding="utf-8", newline="\n")
        (root / "adapters").mkdir()
        (root / "profiles").mkdir()
        adapter = harness._stub_adapter(
            "stub", stub, diagnostic=r"^(?P<file>[^:\s]+):(?P<line>[0-9]+): (?P<severity>error|warning): (?P<code>\S+)")
        (root / "adapters" / "stub.json").write_text(json.dumps(adapter), encoding="utf-8", newline="\n")
        (root / "profiles" / "stub.json").write_text(json.dumps({"compiler": "stub", "editions": ["85"], "modules": {},
                                                                 "elements": {}, "implementor-defined": {}}),
                                                     encoding="utf-8", newline="\n")
        state, confirm, suite = root / "run", root / "confirm", root / "suite"
        changed, kept, undecided = "1985-GR-VI.6.18.4-1", "1985-SR-VI.6.18.3-2", "1985-GR-VI.6.18.4-3"
        copying, warned, filed = "1985-GR-VI.6.18.4-4", "1985-SR-VI.6.18.3-5", "1985-GR-VI.6.18.4-6"
        drafted, stale, drafted_filed = "1985-GR-VI.6.18.4-7", "1985-GR-VI.6.18.4-8", "1985-GR-VI.6.18.4-9"
        in_library, clashing = "1985-GR-VI.6.18.4-10", "1985-GR-VI.6.18.4-11"
        library = "       01  W PIC X.\n"
        refusing = "\n".join(["*> STUB diag 2", "*> STUB refuse"])
        warning = "\n".join(["*> STUB diag 2", "*> the violating line"])
        p = Pass(state, "drafts")
        write_plan(p, [{"id": changed}])
        p.answers_dir.mkdir(parents=True)
        p.answer_file(custom_id("drafts", changed)).write_text(json.dumps(
            {"id": changed, "answer": {"program": "*> STUB run out HELLO", "basis": "planted",
                                       "expected": {"outcome": "output", "output": ["HELLO"]}}}),
            encoding="utf-8", newline="\n")
        refusal = {"program": refusing, "expected": {"outcome": "refused", "line": 2, "control": "*> STUB run out ok"}}
        confirm.mkdir()
        (confirm / "slice-01.json").write_text(json.dumps({"records": [
            {"rule-id": changed, "decision": "CONFIRMED", "basis": "b"},
            {"rule-id": kept, "decision": "WEAK", "basis": "b", "draft": refusal, "redraft_run": "MATCH"},
            {"rule-id": undecided, "decision": "UNDECIDED", "basis": "b", "question": "Is it testable?"}]}),
            encoding="utf-8", newline="\n")
        (confirm / "slice-02.json").write_text(json.dumps({"records": [
            # a redraft that COPYs a library text it carries: the stub's `need` fails the compile without
            # it, so it matches only when the judge stages it; and one whose text lies in a library folder
            {"rule-id": copying, "decision": "WRONG", "basis": "b", "redraft_run": "MATCH",
             "draft": {"program": "       COPY LIB1.\n*> STUB need LIB1.cpy\n*> STUB run out X",
                       "expected": {"outcome": "output", "output": ["X"]}, "files": {"LIB1.cpy": library}}},
            {"rule-id": in_library, "decision": "WRONG", "basis": "b", "redraft_run": "MATCH",
             "draft": {"program": "       COPY LIB2 OF LIBA.\n*> STUB need LIBA/LIB2.cpy\n*> STUB run out X",
                       "expected": {"outcome": "output", "output": ["X"]}, "files": {"LIBA/LIB2.cpy": library}}},
            {"rule-id": warned, "decision": "WEAK", "basis": "b", "redraft_run": "MATCH",
             "draft": {"program": warning, "expected": {"outcome": "refused", "line": 2, "control": "*> STUB run out ok"}}},
            {"rule-id": filed, "decision": "WEAK", "basis": "b", "redraft_run": "MISMATCH",
             "draft": {"program": "*> STUB run out Y", "expected": {"outcome": "output", "output": ["Z"]}}},
            {"rule-id": drafted, "decision": "DRAFTED", "pass": "the drafting pass", "redraft_run": "MATCH",
             "draft": {"program": "*> STUB run out W", "expected": {"outcome": "output", "output": ["W"]},
                       "determination": "DOC-A.1-8 (a native ordinal is the code unit plus one)"}},
            # its record says MATCH, but on this build the program DISPLAYs another line: the re-judge skips it
            {"rule-id": stale, "decision": "WEAK", "basis": "b", "redraft_run": "MATCH",
             "draft": {"program": "*> STUB run out Y", "expected": {"outcome": "output", "output": ["Q"]}}},
            # a DRAFTED witness its pass ran to MISMATCH is a filed defect, even though this build would match it
            {"rule-id": drafted_filed, "decision": "DRAFTED", "pass": "the drafting pass", "redraft_run": "MISMATCH",
             "draft": {"program": "*> STUB run out V", "expected": {"outcome": "output", "output": ["V"]}}}]}),
            encoding="utf-8", newline="\n")

        def row(rid: str, kind: str | None) -> dict[str, Any]:
            section = rid.split("-")[2]
            return {"rule-id": rid, "section": section, "subject": "THE INSPECT STATEMENT",
                    "citation": f"§1985:{section} {rid.split('-')[1]}{rid.split('-')[3]}",
                    "next": {"kind": kind} if kind else {}}

        rows = [row(changed, "CHANGED"), row(kept, "KEPT"), row(undecided, "CHANGED"), row(copying, "REMOVED"),
                row(warned, "CHANGED"), row(filed, "CHANGED"), row(drafted, "REMOVED"), row(stale, "CHANGED"),
                row(drafted_filed, "CHANGED"), row(in_library, "CHANGED"), row(clashing, "CHANGED")]
        batch, summary = run_placement(confirm, state, 1985, root / "adapters" / "stub.json", {}, 2, suite, rows, schema)
        folder = suite / "cases" / "VI.6.18@1985-INSPECT-STATEMENT"
        out_test = folder / f"{test_id(changed)}.cob"
        ok(out_test.is_file() and (folder / f"{test_id(changed)}.out").read_text(encoding="utf-8") == "HELLO\n",
           "a CONFIRMED output draft is a test in its rule's own clause of 1985, its .out the draft's lines")
        text = out_test.read_text(encoding="utf-8") if out_test.is_file() else ""
        ok(f"rules: [{changed}]" in text and "accept: [85]" in text and "portable: unverified" in text
           and text.rstrip().endswith("*> STUB run out HELLO") and all(len(x) <= MARGIN for x in text.splitlines()[:12]),
           "its metadata names the rule, accepts it at 85 alone, unverified, and the comment stays inside margin R")
        refused_test = folder / f"{test_id(kept)}.cob"
        diag = suite / "wiseowl" / "diagnostics" / f"{test_id(kept)}.json"
        ok(refused_test.is_file() and "accept:" not in refused_test.read_text(encoding="utf-8")
           and json.loads(diag.read_text(encoding="utf-8")) == {"refuse-at": ["85"], "expect": "refused"},
           "a MATCH redraft refusal is a refused test with the code the compiler reports at its violating line")
        wiseowl = suite / "wiseowl" / "cases" / folder.name
        ok(sorted(batch["records"], key=lambda r: r["rule-id"])
           == sorted([{"rule-id": rid, "test-ref": f"conformance:cases/{folder.name}/{test_id(rid)}"}
                      for rid in (changed, copying, drafted, in_library)],
                     key=lambda r: r["rule-id"])
           and summary["chained"] == [kept] and summary["unclassified"] == [],
           "the CHANGED and REMOVED rules' witnesses are witness-only records; the KEPT rule's is its chain's, placed and "
           "not recorded")
        copied = folder / f"{test_id(copying)}.cob"
        header, _ = generate.read_header(copied.read_text(encoding="utf-8")) if copied.is_file() else (None, [])
        ok(header is not None and header.fields.get("files") == ["LIB1.cpy"]
           and (folder / "LIB1.cpy").read_text(encoding="utf-8") == library
           and (folder / f"{test_id(copying)}.out").read_text(encoding="utf-8") == "X\n",
           "a draft that COPYs is placed with its library text beside it, its header declaring it (kb/Work PB5067)")
        in_lib = folder / f"{test_id(in_library)}.cob"
        lib_header, _ = generate.read_header(in_lib.read_text(encoding="utf-8")) if in_lib.is_file() else (None, [])
        ok(in_library not in summary["skipped"] and not wiseowl.exists() and lib_header is not None
           and lib_header.fields.get("libraries") == {"LIBA": ["LIB2.cpy"]} and not lib_header.fields.get("files")
           and (folder / "LIBA" / "LIB2.cpy").read_text(encoding="utf-8") == library,
           "a draft whose library text lies in a library folder is a portable case of its clause folder, its library "
           "folder beside it and declared in its `libraries` field (design section 3.1)")
        ok((folder / f"{test_id(drafted)}.out").read_text(encoding="utf-8") == "W\n"
           and "written and run by the drafting pass" in (drafted_text := (folder / f"{test_id(drafted)}.cob").read_text(
               encoding="utf-8").replace("\n" + COMMENT, " "))
           and "rests on the implementor's determination DOC-A.1-8 (a native ordinal is the code unit plus one), not on "
               "the rule alone" in drafted_text,
           "a DRAFTED record's MATCH draft is placed and recorded, its test naming the pass that wrote it and the "
           "implementor's determination its outcome rests on (kb/Work PB5453)")
        ok(summary["undecided"] == {undecided: "Is it testable?"} and filed in summary["unplaced"],
           "an UNDECIDED record is listed with its question; a MISMATCH redraft is a filed defect, never placed")
        ok("no error" in summary["skipped"].get(warned, "") and summary["placed"] == 5,
           "a refusal the compiler only warns about is skipped")
        ok("on this build" in summary["skipped"].get(stale, "") and not (folder / f"{test_id(stale)}.cob").exists()
           and stale not in summary["unplaced"],
           "a redraft whose record says MATCH but which no longer matches on this build is judged again and not placed")
        ok("MISMATCH" in summary["unplaced"].get(drafted_filed, "") and not (folder / f"{test_id(drafted_filed)}.cob").exists(),
           "a DRAFTED record whose pass ran it to MISMATCH is a filed defect, never placed, though this build matches it")

        def snapshot() -> dict[str, bytes]:
            return {f.relative_to(suite).as_posix(): f.read_bytes() for f in sorted(suite.rglob("*")) if f.is_file()}

        before = snapshot()
        _, again = run_placement(confirm, state, 1985, root / "adapters" / "stub.json", {}, 2, suite, rows, schema)
        ok(again["placed"] == 5 and again["unchanged"] == 5 and snapshot() == before,
           "placing the same records again finds every case already there, byte for byte, and writes nothing")
        # --land-failing (the owner's order of work step 1): every witness lands whatever this build does with it, the
        # ones it fails listed for measurements.py; an UNDECIDED record's draft lands with its question; a refusal WiseOwl
        # only warns about still has no refusal to write.
        p.answer_file(custom_id("drafts", undecided)).write_text(json.dumps(
            {"id": undecided, "answer": {"program": "*> STUB run out U", "basis": "planted",
                                         "expected": {"outcome": "output", "output": ["U?"]}}}),
            encoding="utf-8", newline="\n")
        landed_suite = root / "suite-land"
        _, landed = run_placement(confirm, state, 1985, root / "adapters" / "stub.json", {}, 2, landed_suite, rows, schema,
                                  land_failing=True)
        land_folder = landed_suite / "cases" / folder.name
        ok(set(landed["failing"]) == {filed, stale, undecided} and drafted_filed not in landed["failing"]
           and all((land_folder / f"{test_id(r)}.cob").is_file() for r in (filed, stale, undecided, drafted_filed))
           and (land_folder / f"{test_id(filed)}.out").read_text(encoding="utf-8") == "Z\n"
           and landed["placed"] == 9 and landed["unplaced"] == {}
           and "no error" in landed["skipped"].get(warned, ""),
           "with --land-failing a MISMATCH redraft, a redraft this build fails, a DRAFTED record's MISMATCH witness and an "
           "UNDECIDED record's draft are placed, those this build fails listed; a warned refusal is still skipped")
        ok("UNDECIDED: the confirmation pass asked whether the text decides the outcome: Is it testable?"
           in (land_folder / f"{test_id(undecided)}.cob").read_text(encoding="utf-8").replace("\n" + COMMENT, " "),
           "an UNDECIDED record's landed draft carries its question in its comment")
        p.answer_file(custom_id("drafts", undecided)).unlink()
        # another rule's draft needs the placed test's library text's name with other text: the folder has one file of
        # that name, so the run is refused before it writes
        confirm3 = root / "confirm-3"
        confirm3.mkdir()
        (confirm3 / "clash.json").write_text(json.dumps({"records": [
            {"rule-id": clashing, "decision": "DRAFTED", "pass": "the triage pass", "redraft_run": "MATCH",
             "draft": {"program": "       COPY LIB1.\n*> STUB need LIB1.cpy\n*> STUB run out Y",
                       "expected": {"outcome": "output", "output": ["Y"]}, "files": {"LIB1.cpy": "       01  V PIC 9.\n"}}}]}),
            encoding="utf-8", newline="\n")
        try:
            run_placement(confirm3, state, 1985, root / "adapters" / "stub.json", {}, 2, suite, rows, schema)
            ok(False, "a library text another test of the folder holds with other text refuses the run")
        except SystemExit as e:
            ok("LIB1.cpy" in str(e) and clashing in str(e) and "another test" in str(e) and snapshot() == before,
               "a library text another test of the folder holds with other text refuses the run, which writes nothing")
        # the same name with the same text is one file two tests share; a --replace of one of them that does not
        # need it keeps it for the other, and the replace of the last one removes it
        (confirm3 / "clash.json").write_text(json.dumps({"records": [
            {"rule-id": clashing, "decision": "DRAFTED", "pass": "the triage pass", "redraft_run": "MATCH",
             "draft": {"program": "       COPY LIB1.\n*> STUB need LIB1.cpy\n*> STUB run out Y",
                       "expected": {"outcome": "output", "output": ["Y"]}, "files": {"LIB1.cpy": library}}}]}),
            encoding="utf-8", newline="\n")
        shared = run_placement(confirm3, state, 1985, root / "adapters" / "stub.json", {}, 2, suite, rows, schema)[1]
        plain = {"program": "*> STUB run out X", "expected": {"outcome": "output", "output": ["X"]}}
        for rid, name in ((copying, "first"), (clashing, "second")):
            replace_dir = root / f"replace-{name}"
            replace_dir.mkdir()
            (replace_dir / "r.json").write_text(json.dumps({"records": [
                {"rule-id": rid, "decision": "DRAFTED", "pass": "the triage pass", "redraft_run": "MATCH",
                 "draft": {**plain, "expected": {"outcome": "output", "output": ["X" if rid == copying else "Y"]},
                           "program": "*> STUB run out " + ("X" if rid == copying else "Y")}}]}),
                encoding="utf-8", newline="\n")
            run_placement(replace_dir, state, 1985, root / "adapters" / "stub.json", {}, 2, suite, rows, schema,
                          replace=True)
            if rid == copying:
                kept_shared = (folder / "LIB1.cpy").is_file()
        ok(shared["placed"] == 1 and shared["unchanged"] == 0 and kept_shared and not (folder / "LIB1.cpy").exists(),
           "a library text two tests share is placed once; a --replace keeps it while another test declares it and "
           "removes it with the last")
        before = snapshot()
        # another pass's records place two placed rules again in the other shape: the output test as a refusal (a
        # different case of the rule's id), and the refusal as an output test (the rule's legal form, placed beside its
        # refusal as `<id>-legal`)
        confirm2 = root / "confirm-2"
        confirm2.mkdir()
        (confirm2 / "triage.json").write_text(json.dumps({"records": [
            {"rule-id": changed, "decision": "DRAFTED", "pass": "the triage pass", "redraft_run": "MATCH", "draft": refusal},
            {"rule-id": kept, "decision": "DRAFTED", "pass": "the triage pass", "redraft_run": "MATCH",
             "draft": {"program": "*> STUB run out K", "expected": {"outcome": "output", "output": ["K"]}}}]}),
            encoding="utf-8", newline="\n")
        try:
            run_placement(confirm2, state, 1985, root / "adapters" / "stub.json", {}, 2, suite, rows, schema)
            ok(False, "a rule placed again from another pass in a different case is refused, naming both sources")
        except SystemExit as e:
            ok(f"{changed}:" in str(e) and f"{kept}:" not in str(e) and "the audit's draft, confirmed" in str(e)
               and str(confirm2 / "triage.json") in str(e)
               and "written and run by the triage pass" in str(e) and snapshot() == before,
               "a rule placed again from another pass in a different case is refused, naming both sources, and the "
               "run writes nothing; an output test of a rule whose refusal is placed is no such case")
        (folder / f"{test_id(changed)}.85.out").write_text("HELLO\n", encoding="utf-8", newline="\n")
        _, replaced = run_placement(confirm2, state, 1985, root / "adapters" / "stub.json", {}, 2, suite, rows, schema,
                                    replace=True)
        diagnostics = suite / "wiseowl" / "diagnostics"
        ok(replaced["placed"] == 2 and replaced["unchanged"] == 0
           and "written and run by the triage pass" in out_test.read_text(encoding="utf-8")
           and (diagnostics / f"{test_id(changed)}.json").is_file()
           and not list(folder.glob(f"{test_id(changed)}.*out"))
           and (folder / f"{test_id(kept)}{LEGAL}.out").read_text(encoding="utf-8") == "K\n"
           and f"id: {test_id(kept)}{LEGAL}\n" in (folder / f"{test_id(kept)}{LEGAL}.cob").read_text(encoding="utf-8")
           and (diagnostics / f"{test_id(kept)}.json").is_file(),
           "--replace writes the new case and removes every file of the old shape (the .out files); the legal form of a "
           "rule whose refusal is placed lands beside the refusal, which stays")
        # kb/Work PB5453: a rule the store holds NO adjudication of is recorded with the adjudication the record that
        # places it carries (one batch: verdict, code location, test); a row with a verdict of its own takes a
        # witness-only record; one with neither stays unclassified; a malformed adjudication refuses the run.
        own_rid, owned, bare = "1985-GR-VI.6.18.4-12", "1985-GR-VI.6.18.4-13", "1985-GR-VI.6.18.4-14"
        own_suite, own_confirm = root / "suite-own", root / "confirm-own"
        own_confirm.mkdir()
        out_w = {"program": "*> STUB run out O", "expected": {"outcome": "output", "output": ["O"]}}
        site = "src/WiseOwl.Cobol.Compiler/A.cs#M"
        (own_confirm / "own.json").write_text(json.dumps({"records": [
            {"rule-id": own_rid, "decision": "DRAFTED", "pass": "the PB5453 reader", "redraft_run": "MATCH",
             "draft": out_w, "verdict": "CONFORMS", "code-location": site},
            {"rule-id": owned, "decision": "DRAFTED", "pass": "the PB5453 reader", "redraft_run": "MATCH", "draft": out_w},
            {"rule-id": bare, "decision": "DRAFTED", "pass": "the PB5453 reader", "redraft_run": "MATCH",
             "draft": out_w}]}), encoding="utf-8", newline="\n")
        own_rows = [row(own_rid, None), {**row(owned, None), "verdict": "CONFORMS"}, row(bare, None)]
        own_batch, own_summary = run_placement(own_confirm, state, 1985, root / "adapters" / "stub.json", {}, 2,
                                               own_suite, own_rows, schema)
        own_folder = "VI.6.18@1985-INSPECT-STATEMENT"
        shared = f"conformance:cases/{own_folder}/{test_id(own_rid)}"
        ok(sorted(own_batch["records"], key=lambda r: r["rule-id"]) == [
            {"rule-id": own_rid, "verdict": "CONFORMS", "code-location": site, "test-ref": shared},
            {"rule-id": owned, "test-ref": shared}]
           and own_summary["unclassified"] == [bare],
           "an unadjudicated rule's record carries its own verdict and code location with the placed test, in the one "
           "batch; a row with a verdict of its own takes a witness-only record; a rule with neither is unclassified")
        lead_case = own_suite / "cases" / own_folder / f"{test_id(own_rid)}.cob"
        ok(sorted(p.name for p in (own_suite / "cases" / own_folder).glob("*.cob")) == [lead_case.name]
           and f"rules: [{own_rid}, {owned}, {bare}]" in lead_case.read_text(encoding="utf-8"),
           "kb/Work PB5453: three records of one draft are ONE case led by the first rule, its header naming all three, "
           "never a copy of the program per rule")
        beside_confirm = root / "confirm-beside"
        beside_confirm.mkdir()
        (beside_confirm / "b.json").write_text(json.dumps({"records": [
            {"rule-id": own_rid, "decision": "DRAFTED", "pass": "another arm", "redraft_run": "MATCH",
             "draft": {"program": "*> STUB run out B", "expected": {"outcome": "output", "output": ["B"]}}}]}),
            encoding="utf-8", newline="\n")
        lead_text = lead_case.read_text(encoding="utf-8")
        beside_batch, _ = run_placement(beside_confirm, state, 1985, root / "adapters" / "stub.json", {}, 2, own_suite,
                                        own_rows, schema, beside=True)
        second = own_suite / "cases" / own_folder / f"{test_id(own_rid)}-2.cob"
        again, again_summary = run_placement(beside_confirm, state, 1985, root / "adapters" / "stub.json", {}, 2,
                                             own_suite, own_rows, schema, beside=True)
        ok(lead_case.read_text(encoding="utf-8") == lead_text and second.is_file()
           and (second.with_suffix(".out")).read_text(encoding="utf-8") == "B\n"
           and f"id: {test_id(own_rid)}-2\n" in second.read_text(encoding="utf-8")
           and again_summary["unchanged"] == 1
           and not (own_suite / "cases" / own_folder / f"{test_id(own_rid)}-3.cob").exists(),
           "--beside places a rule's other witness at <id>-2 and keeps the case its id holds; run again, it finds the "
           "case it would write there and writes nothing")
        second.unlink()
        second.with_suffix(".out").unlink()
        applied = [{**own_rows[0], "verdict": "CONFORMS", "code-location": site}, *own_rows[1:]]
        rerun, _ = run_placement(own_confirm, state, 1985, root / "adapters" / "stub.json", {}, 2, own_suite, applied,
                                 schema)
        ok({"rule-id": own_rid, "test-ref": shared} in rerun["records"],
           "review lead R1-1: a re-run after the batch was applied finds the store holding the record's own adjudication "
           "and joins the witness alone, never refusing the run")
        held_confirm = root / "confirm-held"
        held_confirm.mkdir()
        (held_confirm / "held.json").write_text(json.dumps({"records": [
            {"rule-id": bare, "decision": "HELD", "case": shared, "verdict": "CONFORMS", "code-location": site},
            {"rule-id": owned, "decision": "HELD", "case": f"conformance:cases/{own_folder}/no-such-case"}]}),
            encoding="utf-8", newline="\n")
        before_held = sorted(own_suite.rglob("*"))
        held_batch, held_summary = run_placement(held_confirm, state, 1985, root / "adapters" / "stub.json", {}, 2,
                                                 own_suite, own_rows, schema)
        ok(held_batch["records"] == [{"rule-id": bare, "verdict": "CONFORMS", "code-location": site, "test-ref": shared}]
           and "no case of the suite" in held_summary["skipped"].get(owned, "")
           and sorted(own_suite.rglob("*")) == before_held,
           "kb/Work PB5453: a HELD record joins a case the suite already holds to its rule with its adjudication and "
           "writes nothing; a held case the suite lacks is skipped")
        (own_confirm / "own.json").write_text(json.dumps({"records": [
            {"rule-id": bare, "decision": "DRAFTED", "pass": "p", "redraft_run": "MATCH", "draft": out_w,
             "verdict": "CONFORMS"},
            {"rule-id": owned, "decision": "DRAFTED", "pass": "p", "redraft_run": "MATCH", "draft": out_w,
             "verdict": "CONFORMS", "code-location": site}]}), encoding="utf-8", newline="\n")
        before_own = sorted(own_suite.rglob("*"))
        try:
            run_placement(own_confirm, state, 1985, root / "adapters" / "stub.json", {}, 2, own_suite, own_rows, schema,
                          replace=True)
            ok(False, "a malformed adjudication refuses the run")
        except SystemExit as e:
            ok("requires ['code-location']" in str(e) and "already adjudicates" in str(e)
               and sorted(own_suite.rglob("*")) == before_own,
               "a verdict missing a field its schema entry requires, and an adjudication of an adjudicated row, refuse "
               "the run before it writes anything")
        dup = confirm / "slice-03.json"
        dup.write_text(json.dumps({"records": [{"rule-id": changed, "decision": "CONFIRMED", "basis": "b"}]}),
                       encoding="utf-8", newline="\n")
        try:
            read_confirmations(confirm)
            ok(False, "a rule decided twice is refused")
        except SystemExit as e:
            ok("more than once" in str(e), "a rule decided twice is refused")
    ok(clause_of("VI.6.18.4") == "VI.6.18" and clause_names([{"section": "II.4.2", "subject": "TABLE HANDLING"}])
       == {"II.4": "TABLE-HANDLING"}, "a rule's clause is its block's parent; its name the subject's words")
    newest = schema.newest
    older = next(e for e in schema.all_editions if e.held and not e.newest)
    ok(row_citation({"rule-id": "SR-14.9.1.2-1", "section": "14.9.1.2", "kind": "SR", "ordinal": 1}, newest.year)
       == f"§{newest.year}:14.9.1.2 SR1"
       and row_citation({"rule-id": "FMT-14.9.1", "section": "14.9.1", "kind": "FMT"}, newest.year)
       == f"§{newest.year}:14.9.1"
       and row_citation({"citation": "§1985:VI.6.18.4 SR2", "section": "VI.6.18.4"}, 1985) == "§1985:VI.6.18.4 SR2",
       "a row with no catalog citation (the newest edition's) is cited by its designator, a format by its clause")
    ok(folder_year("SR-14.9.1.2-1", newest, schema) is None and folder_year("x", older, schema) == older.year
       and folder_year(f"GR-A.2.5.3-4{schema.qualifier_sep}{older.year}", newest, schema) == older.year,
       "the newest edition's rule is placed in an unqualified clause folder, an older or qualified one's under its year")
    with tempfile.TemporaryDirectory() as tmp:
        held = pathlib.Path(tmp)
        for name in ("14.9.1-ACCEPT", "14.9.1@2002-ACCEPT-STATEMENT", "not a clause"):
            (held / CASE_ROOTS[0] / name).mkdir(parents=True)
        ok(clause_folders(held) == {("14.9.1", None): "14.9.1-ACCEPT", ("14.9.1", 2002): "14.9.1@2002-ACCEPT-STATEMENT"},
           "a clause folder the suite holds is reused for its clause and year, whatever its name")
    print(f"=== PLACE_WITNESSES SELF-TEST: {'PASS' if not fails else 'FAIL - ' + str(len(fails))} ===")
    return 1 if fails else 0


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description="Place an older edition's checked drafts in the conformance suite.")
    ap.add_argument("--self-test", action="store_true")
    ap.add_argument("--confirm", type=pathlib.Path, help="the confirmation pass's records (a directory of *.json)")
    ap.add_argument("--state", type=pathlib.Path, help="the audit run's directory (its drafts pass)")
    ap.add_argument("--batch", type=pathlib.Path, help="the record_verdicts batch to write (witness-only records)")
    ap.add_argument("--summary", type=pathlib.Path, help="where to write what was placed, skipped and left undecided")
    ap.add_argument("--cobol", type=pathlib.Path, help="the compiler (default: the one this tree's last Debug build released)")
    ap.add_argument("--edition", type=int, default=1985, help="the held edition whose rules the drafts witness")
    ap.add_argument("--jobs", type=int, default=8)
    ap.add_argument("--defer-current", action="store_true",
                    help="leave the suite's records to a bring_current.py run of the caller, after its last file")
    how = ap.add_mutually_exclusive_group()
    how.add_argument("--replace", action="store_true",
                     help="replace a rule's placed test that differs from the case this would write (its old files removed)")
    how.add_argument("--beside", action="store_true",
                     help="place the case beside a rule's placed test that differs from it, as <id>-<n> (the old one kept)")
    ap.add_argument("--land-failing", action="store_true",
                    help="place every witness whatever this build does with it (an UNDECIDED record's draft with its "
                         "question), listing those it fails for measurements.py to record")
    a = ap.parse_args(argv)
    if a.self_test:
        return self_test()
    if a.confirm is None or a.state is None or a.batch is None:
        ap.error("--confirm, --state and --batch are required")
    a.cobol = a.cobol or toolchain.compiler()
    if not a.cobol.is_file():
        raise SystemExit(f"{TOOL}: no compiler at {a.cobol} (dotnet build WiseOwl.Cobol.sln)")
    for out in (a.batch, a.summary):   # before the run: a placement is never written without its batch
        if out is not None:
            out.parent.mkdir(parents=True, exist_ok=True)
    batch, summary = run_placement(a.confirm, a.state, a.edition, run_drafts.ADAPTER, {"cobol": str(a.cobol)}, a.jobs,
                                   SUITE, replace=a.replace, land_failing=a.land_failing, beside=a.beside)
    write_atomic(a.batch, json.dumps(batch, indent=1, ensure_ascii=False))
    if a.summary:
        write_atomic(a.summary, json.dumps(summary, indent=1, ensure_ascii=False))
    print(f"{TOOL}: placed {summary['placed']} {summary['placed-by-kind']} ({summary['unchanged']} already there, "
          f"{len(summary['failing'])} failing on this build), "
          f"{summary['recorded']} recorded in {a.batch}, "
          f"{len(summary['chained'])} their chain's, skipped {len(summary['skipped'])}, undecided "
          f"{len(summary['undecided'])}, unplaced {len(summary['unplaced'])}", flush=True)
    if summary["placed"] and a.defer_current:
        print(f"{TOOL}: the suite's records are left out of date: run conformance-suite/harness/bring_current.py after "
              "the last file")
    elif summary["placed"]:
        # A placed or replaced case is an input of the status readings and of GnuCOBOL's measured population: they are
        # recorded again before anything else reads the tree (kb/Work PB7511), then each placed test waits for clear.py.
        return subprocess.run([sys.executable, str(REPO / "conformance-suite" / "harness" / "bring_current.py"),
                               "--scratch", str(a.batch.parent / "bring-current"), "--cobol", str(a.cobol)]).returncode
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
