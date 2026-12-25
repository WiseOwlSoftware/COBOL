#!/usr/bin/env python3
"""generate.py — the ONE reader of the conformance-suite test headers (DESIGN-conformance-suite.md §3, §4, §9).

    python conformance-suite/harness/generate.py            # refuse, or write the manifests and print completeness
    python conformance-suite/harness/generate.py --out DIR  # the manifests only, written to DIR instead of suites/
    python conformance-suite/harness/generate.py --out DIR --report   # ... and the completeness report beside them
    python conformance-suite/harness/generate.py --check    # the refusals only, writing nothing (a gate audit)
    python conformance-suite/harness/generate.py --self-test     # its own cases, then every case file of selftests/

A test is one COBOL program under `cases/<clause>/` (or `wiseowl/cases/<clause>/`, WiseOwl's own regression tests)
whose metadata block opens the file (§3):

          *>--- conformance-case
          *> id: compute-multi-receiver-size-error
          *> rules: [GR-14.9.8.4-2]
          *> accept: {from: 85}
          *> source-format: fixed
          *>---

In fixed form each block line has `*` in column 7, so every compiler at every edition reads it as a comment line; in
free form it starts with `*>`. The fields, their meaning and every refusal are the design's §3.1 and §4; this module is
their one implementation, and the manifests it writes are the only input the runners read (§5, §10: never two parsers
of the headers).

WHAT IT WRITES (build output, never committed; `.gitignore` names `conformance-suite/suites/`):
  suites/<edition>/manifest.json  the suite of that edition: every portable test of `cases/` (not `_unassigned/`, not
                                  `portable: unverified`) that is accepted or flagged there, with its expectation.
  suites/wiseowl/manifest.json    everything WiseOwl COBOL runs: every test of both trees at every edition it names,
                                  portable or not, and `wiseowl/diagnostics/`'s refusals (§4).
  suites/completeness.json        the completeness report (below), which it also prints.
`--out DIR` writes the manifests to DIR instead, and the report only with `--report`: WiseOwl's in-process runner (S1c)
generates into a directory of its own, so a test run never rewrites the repository's `suites/` under a concurrent
`run.py`, and the report is the one output that reads docs/CONFORMANCE.md's registers, which no compiler test may
(kb/Work PB4453). Whichever directory it
writes, a previous run's manifest directories and report there are replaced, and nothing else is ever removed: a
directory that holds anything else (or a path that is not a directory) is refused, exit 2, with nothing deleted.

THE COMPLETENESS REPORT (§4) is per edition and per WITNESS KIND, never one count: each inventory row whose band
holds the edition is counted once, under the first of these that holds — documented non-support ("unwitnessed until
implemented"); a suite test; a documented determination (docs/CONFORMANCE.md §7); a signed derivation; only
WiseOwl's own tests (a spec-derived test-ref, or a test of the wiseowl manifest); no witness. The suite's own measure is
the rows a program can observe (all but documented non-support and derivations) witnessed by a suite test.

`--check` reads only the tree, so a refused test is red in seconds, before any build; the Conformance tests generate
the suite through the same reader, so a refused tree fails them too. `--self-test` runs its own cases and then every
case file of the harness (`selftests/`, `case_files`): it is the harness's one self-test, and the Unit assembly runs it
(HarnessSelfTestDriftTests), so CI and build-local hold every harness module to its cases.
"""
from __future__ import annotations

import argparse
import itertools
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
from dataclasses import dataclass, field, replace
from functools import cached_property
from pathlib import Path
from typing import Any, Callable, Iterable

HARNESS = Path(__file__).resolve().parent
SUITE = HARNESS.parent
REPO = SUITE.parent
sys.path.insert(0, str(HARNESS))
sys.path.insert(0, str(REPO / "scripts" / "spec"))

import facility  # noqa: E402  (scripts/spec: the one resolver of a facility's window: constructs, functions, reserved words)
import construct_store  # noqa: E402  (scripts/spec: the construct rows, one file each)
import cobol_source as cobol  # noqa: E402  (this directory's: the program-text facts the refusals need)
import cobol_text  # noqa: E402  (this directory's: the reference format, tokens, COPY and REPLACE text)
import config  # noqa: E402  (this directory's: the harness's adapter, profile and baseline formats)
import obligations  # noqa: E402  (this directory's: the held editions' row obligations and witnesses, kb/Work PB6048)
import completeness  # noqa: E402  (this directory's: the completeness report, kb/Work PB4688)
import implementor_names  # noqa: E402  (this directory's: the placeholders of the names only the implementor gives)
import measurements  # noqa: E402  (this directory's: the second compiler's recorded verdicts, kb/Work PB6054)
import program_reading  # noqa: E402  (this directory's: what the text of one test states, and the store of it)
import placement  # noqa: E402  (this directory's: the facilities a test stands on and their windows)
import readings  # noqa: E402  (this directory's: what a reader found each cleared test to show of the rules it claims)
import reach  # noqa: E402  (this directory's: what reaches a content variant in a program)
import requires  # noqa: E402  (this directory's: the optional and processor-dependent elements a program uses)
import critical_status  # noqa: E402  (this directory's: whether a portable test goes on past a critical I-O status, kb/Work PB6883)
import generated_output  # noqa: E402  (the one way a generator clears the directory it writes: never wholesale)
import inventory_schema  # noqa: E402  (the inventory's one schema: its editions, its evidence predicates)
import inventory_view  # noqa: E402  (the one view of the inventory, kb/Work PB4992)
import lineage  # noqa: E402  (the `conformance:<key>` test-ref form, kb/Work PB6067)
sys.path.append(str(Path(__file__).resolve().parents[2] / "scripts"))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402

RESERVED_WORDS_PATH = REPO / "tests" / "version-matrix" / "reserved-words.json"
SPEC_PATH = REPO / "specs" / "ISO_COBOL_2023.md"
IMPLEMENTOR_DEFINED_PATH = SUITE / "implementor-defined.json"
#: The ids of the cleared tests that write out the operand of a LOCALE or ORDER TABLE clause instead of its placeholder
#: (`cobol_source.written_out_names`). It only shrinks.
NAMES_BASELINE_PATH = HARNESS / "implementor-names-baseline.json"
IMPLEMENTOR_ONLY_PATH = SUITE / "implementor-only.json"
CLOSED_DEPARTURES_PATH = SUITE / "closed-departures.json"
#: WiseOwl's refusals and compile options, ONE FILE PER TEST (§4): a landing that adds a refusal adds a file no other
#: landing touches, so no two branches edit one shared registry and no merge driver is needed (kb/Work PB4147).
DIAGNOSTICS_DIR = SUITE / "wiseowl" / "diagnostics"
OPTIONS_DIR = SUITE / "wiseowl" / "options"
#: A `build` step that stands for the test's own source (§3.1).
SELF_STEP = "{self}"
#: A problem found while reading the registries, before any test is read: (the file's path relative to the suite, what is wrong).
Problem = tuple[str, str]
#: A `build` step's output base name: the assembly's file name without `.dll`.
OUTPUT_BASE = re.compile(r"^[A-Za-z0-9][A-Za-z0-9._ -]*$")
#: wiseowl/options/ (§4): the WiseOwl compile options a WiseOwl test may need, and each one's values (the `cobol`
#: command's --sign-encoding, --numeric-display, --flag-extensions, --repository-update, --repository-check, --repository-definitions,
#: --conformance-checking and --listing). Only a test of the wiseowl tree may name one. `listing` writes the program's text listing beside its assembly in the run directory
#: (`<id>.lst`, the listing's default destination), where the program may read it (kb/Work PB5926: a WHEN-COMPILED value
#: compared with the instant its listing's heading prints, §1989:A.2.46.3 RV3).
WISEOWL_OPTIONS = {"sign-encoding": ("ibm", "ascii"), "numeric-display": ("decimal", "digits"), "flag-extensions": ("on", "off"),
                   "repository-update": ("on", "off"), "repository-check": ("on", "off"), "repository-definitions": ("on", "off"),
                   "conformance-checking": ("on", "off"), "listing": ("on", "off")}
#: The option a build STEP alone may name (the `cobol` command's --std): the edition that unit is compiled at, where the test's
#: own edition is the one every other unit and the test's source compile at. Its values are the schema's editions. A whole
#: test never names it: the test runs once per `accept` edition, and an edition fixed for it would contradict that list.
STEP_EDITION_OPTION = "std"
OUT = SUITE / "suites"
#: The corpus slice S2 moved into the suite (kb/Work PB3177). A file there is a test a branch cut before the move
#: added, which no runner would ever run: refused, so the branch is red in seconds (§13 S2).
REMOVED_CORPUS = Path("tests") / "conformance"
VERDICT = "=== CONFORMANCE SUITE: "
#: The completeness report's file name, beside the manifest directories in the output directory.
COMPLETENESS_NAME = "completeness.json"

#: The two trees of tests: the suites' (`cases/`) and WiseOwl's own regression tests (`wiseowl/cases/`, §4).
TREES = {"cases": Path("cases"), "wiseowl": Path("wiseowl") / "cases"}
UNASSIGNED = "_unassigned"
#: A clause folder: the ISO clause number (an annex's letter first, `A.1`), then a hyphen and a name
#: (`14.9.8-COMPUTE`), or `_unassigned`. The tests of an OLDER held edition's rules sit in a folder of that edition's own
#: clause, qualified by its year (`VI.6.18@1985-INSPECT-STATEMENT`; a 1985 locator opens with its section's roman numeral,
#: design §3.5), so a folder of one edition's numbering is never read as another's.
CLAUSE_FOLDER = re.compile(r"^(?P<clause>(?:[0-9]+|[A-Z]+)(?:\.[0-9]+)*)(?:@(?P<year>[0-9]{4}))?"
                           r"-[A-Za-z0-9]+(?:-[A-Za-z0-9]+)*$")
#: A library-name as a COPY statement writes it (§3.1 `libraries`).
LIBRARY_NAME = re.compile(r"^[A-Za-z0-9](?:[A-Za-z0-9-]{0,28}[A-Za-z0-9])?$")
TEST_ID = re.compile(r"^[A-Za-z0-9][A-Za-z0-9_-]*$")
#: A recorded withdrawal from the portable suites (§3.1): a comment line `*> NOT PORTABLE: <reason>`, or `*> kb/Work PB<n>:
#: NOT PORTABLE.` when a decision note names it. `NOT PORTABLE AT <edition>[, <edition>]...:` withdraws a cleared test from
#: those editions' suites alone (`Case.withdrawn_at`), where the text of an edition leaves to the implementor what the
#: test's expectation rests on and the other editions' suites keep it.
WITHDRAWN = re.compile(r"^[ ]*\*>[ ]*(?:kb/Work (PB[0-9]+): )?NOT PORTABLE(?: AT (?P<at>[0-9]{2,4}(?:, [0-9]{2,4})*))?[.:]",
                       re.M)
OPEN_MARK, CLOSE_MARK = "*>--- conformance-case", "*>---"
#: A metadata line whose text after `*>` opens with this many spaces continues the field before it (§3).
CONTINUATION = "    "
#: The fields of §3.1 (and `constructs`), each with its value's shape.
FIELDS = {
    "id": "scalar", "rules": "list", "accept": "editions", "flag": "map", "control": "scalar", "requires": "list",
    "implementor-defined": "list", "files": "list", "source-format": "scalar", "portable": "scalar",
    "constructs": "list", "build": "list", "servers": "map", "stdin": "scalar", "output-file": "map",
    "environment": "map", "libraries": "map", "termination": "scalar", "compilations": "list", "default-locales": "map",
}
#: The prefix of every variable an `environment` map may name (§3.1): the runtime's own configuration variables, the only
#: ones a WiseOwl test has a reason to set before its run.
ENVIRONMENT_PREFIX = "WISEOWL_COBOL_"
#: The variables the runner itself sets for every program it runs (DESIGN-conformance-suite.md §5): the USER and SYSTEM default locales
#: and the MCS directory. A test's `environment` does not name them, so each test keeps the pinned locale and its own message
#: control system directory; `ConformanceSuiteRunnerDriftTests` holds this list equal to the in-process runner's.
RUNNER_ENVIRONMENT = ("WISEOWL_COBOL_MCS", "WISEOWL_COBOL_SYSTEM_LOCALE", "WISEOWL_COBOL_USER_LOCALE")
#: A variable name an `environment` map may hold: the prefix, then upper-case letters, digits and `_`.
ENVIRONMENT_NAME = re.compile(r"^WISEOWL_COBOL_[A-Z0-9_]+$")
#: The two keys of an `output-file` map (§3.1): the file the program leaves in its run directory, and the file beside the
#: test that holds what it must contain.
OUTPUT_FILE_KEYS = ("name", "expected")
FLAG_FIELDS = {"kind": "scalar", "at": "editions", "why": "scalar", "conflict": "scalar", "unclosed": "scalar"}
#: §3.2: the kinds of standard-conformance diagnostic a flagged test requires.
FLAG_KINDS = ("syntax", "obsolete", "archaic", "nonstandard", "processor-dependent", "directive", "repository")
#: §3.2: the kinds whose test is also accepted where it is flagged. The warning mechanism of a FLAG directive is enabled by the
#: program itself, and that of the external repository (§2023:8.13 p4) by the test's compilation, so its test is a legal program
#: that runs and draws a diagnostic at its marked line, which its control, the program without what enables the mechanism or
#: without what it flags, does not draw at its own. An obsolete or archaic element is legal text of its edition too, and the
#: mechanism that indicates its use is one the user invokes (§1985:I.1.5.2.3; §2023:4.2.12, 4.2.13).
ACCEPTED_KINDS = ("directive", "repository", *config.ELEMENT_KINDS)
#: §3.2: the rows whose violation is a syntax violation, and those whose `flag: syntax` says in `why` what makes it one: a general rule;
#: an argument rule, whose "number, class, category, and type of argument-1" a syntax rule takes up (§2023:8.4.3.2.3 SR8); and a
#: returned-value rule that states the class or category of the value, which the syntax rules of the statement that takes it read.
SYNTAX_RULE_KINDS = ("SR", "FMT")
JUSTIFIED_KINDS = {"GR": "general rule", "AR": "argument rule", "RV": "returned-value rule"}
SOURCE_FORMATS = config.SOURCE_FORMATS
#: The editions at which free form exists (ISO 6.4; free-form reference format is a 2002 introduction).
FIRST_FREE_FORM = "2002"
#: §3.2: run-time violations are judged only from 2002 on; at 85 a violated rule's result is undefined.
FIRST_RUN_TIME = "2002"
#: §3.2: the fixed-form marked line carries `<<` at the start of its sequence number area, which "may consist of
#: any character in the computer's coded character set" at every edition (ISO 6.3.2); a free-form line ends with the
#: floating comment `*> <<`.
FIXED_MARK, FREE_MARK = program_reading.FIXED_MARK, program_reading.FREE_MARK
OUTPUT_PART = re.compile(r"^(?P<item>[0-9]+)=(?P<value>[a-z0-9]+(?:-[a-z0-9]+)*)$")


# ── the model ────────────────────────────────────────────────────────────────────────────────────────────────────────

@dataclass(frozen=True)
class Refusal:
    path: str
    line: int
    message: str

    def __str__(self) -> str:
        return f"{self.path}:{self.line}: {self.message}"


@dataclass(frozen=True)
class Flag:
    kind: str
    at: tuple[str, ...]
    why: str | None
    #: For a violation that is a disagreement of two entries or more, each of them marked: which entries, and why each is one of them.
    conflict: str | None = None
    #: For a construct that is never closed, which one it is and what would close it: a compiler may report it at any later line.
    unclosed: str | None = None

    @property
    def refused_at(self) -> tuple[str, ...]:
        """The editions at which the flagged program is a violation, which no edition accepts (§3.2)."""
        return () if self.kind in ACCEPTED_KINDS else self.at


@dataclass
class Case:
    """One test, as its header and its directory state it."""

    tree: str  # "cases" or "wiseowl"
    folder: str  # the clause folder's name
    path: Path  # the .cob, relative to the suite root
    test_id: str
    source_format: str
    rules: tuple[str, ...]
    accept: tuple[str, ...]
    flag: Flag | None
    control: str | None
    requires: tuple[str, ...]
    implementor_defined: tuple[int, ...]
    files: tuple[str, ...]
    constructs: tuple[str, ...]
    portable: bool
    #: The lines of the program the test marks `<<` (§3.2): a flagged test's site, or the same place in its control.
    marked_lines: tuple[int, ...]
    #: `(edition or None, ((item, value), ...)) -> .out path`: every expected-output file, parsed from its name.
    outputs: dict[tuple[str | None, tuple[tuple[int, str], ...]], Path] = field(default_factory=dict)
    #: The COBOL words of the program and of the library text it copies (upper case, each holding a letter), and the
    #: user-defined words among them that the program defines (cobol_source.defined_names): what `entry_for` reduces to
    #: the words a runner checks against a profile's extra reserved words (§5), so no runner reads the program.
    words: frozenset[str] = frozenset()
    defined: frozenset[str] = frozenset()
    #: The program the compiler reads as one line of words (`reach.stream`): what a variant's token trigger is matched against.
    stream: str = ""
    #: The same program before its REPLACE statements act (`reach.stream`): the REPLACE statement itself is among its words.
    written: str = ""
    #: How a runner compares its output (`requires.comparison`, of the statements a run can execute).
    comparison: str = requires.EXACT
    #: The optional and processor-dependent elements the program uses, at any edition (`requires.uses`).
    uses: frozenset[str] = frozenset()
    #: The marked lines of each library text the program copies, by its name in `files`, and the lines of the COPY statements that
    #: bring a marked text in, by the text each stands in ("" for the program).
    library_marks: dict[str, list[int]] = field(default_factory=dict)
    copied_at: dict[str, list[int]] = field(default_factory=dict)
    #: Each declared file that holds a placeholder (§3.3), by its name: how it is read, then the placeholders.
    placeholders_in: dict[str, list[str]] = field(default_factory=dict)
    #: Whether the compiler is told the reference format (§3.1): false for `source-format: default`, a text in fixed form.
    format_stated: bool = True
    #: The placeholders of the locales the test asks to have as the user default and the system default of its run (§3.1
    #: `default-locales`), None for a test that does not ask.
    default_locales: dict[str, str] | None = None
    #: How many entries and statements the marked lines are part of, and the archaic and obsolete elements those hold, by edition
    #: (`marked_elements`).
    marked_entries: int = 0
    marked_elements: dict[str, list[str]] = field(default_factory=dict)
    #: A WiseOwl test's compilation steps (§3.1 `build`, DESIGN-external-repository §17.1): in order, each `(declared file,
    #: output base name)`, the test's own source as `(None, None)`; None for a test that is one compilation.
    build: tuple[tuple[str | None, str | None], ...] | None = None
    #: The compilations of a test that is several (§3.1 `compilations`), in order, the test's own source last: each `(declared file,
    #: or None for the test's own source; whether it updates the external repository; whether it flags differences from it)`; None
    #: for a test that is one compilation.
    compilations: tuple[tuple[str | None, bool, bool], ...] | None = None
    #: A WiseOwl test's message servers (§3.1 `servers`, DESIGN-message-control.md §0 Q9): in the header's order, each `(server
    #: name as written, declared file)`; None for a test that starts none.
    servers: tuple[tuple[str, str], ...] | None = None
    #: A WiseOwl test's environment (§3.1 `environment`): in the header's order, each `(variable, value)` set in the program's process before
    #: its run; None for a test that sets none.
    environment: tuple[tuple[str, str], ...] | None = None
    #: Where the program (or a library text it copies) observes an exception condition, `(path, line)`, None when it
    #: observes none; and the header line of its `source-format`. Read once from the text, so the checks that depend on
    #: the editions a test is placed at (`check_editions`) are made from the Case alone (kb/Work PB5730: a band widened
    #: in memory is checked exactly as one read from disk).
    observes_at: tuple[Path | str, int] | None = None
    format_line: int = 1
    #: The editions whose suites a cleared test is withdrawn from: those its `NOT PORTABLE AT` line names (`WITHDRAWN`), and
    #: those at which WiseOwl has a failure record for it (`measurements/wiseowl/<edition>/<id>.json`, added once the records
    #: are read). A test is cleared at an edition when the portability lint passes it, its text does not withdraw it there,
    #: and WiseOwl passes it there.
    withdrawn_at: frozenset[str] = frozenset()
    #: The file beside the test that is its standard input (§3.1 `stdin`), None for a test whose input is closed.
    stdin: str | None = None
    #: The test's declared output file (§3.1 `output-file`): `(name in the run directory, expected-content file beside the
    #: test)`, None for a test that declares none.
    output_file: tuple[str, str] | None = None
    #: How the test's run unit is to tell the operating system it ended (§3.2 `termination`, one of `config.TERMINATIONS`), None for a
    #: test that says nothing of it, whose exit status is not judged.
    termination: str | None = None
    #: Where the program (or a library text it copies) executes an ACCEPT that reads standard input, `(path, line)`, None
    #: when it executes none (`cobol_source.device_accepts`); read once so `check_cases` needs the Case alone.
    device_accept_at: tuple[Path | str, int] | None = None
    #: The operands of LOCALE and ORDER TABLE clauses a suite test writes out, `[path, line, refusal]` (§3.3).
    written_out: list[tuple[str, int, str]] = field(default_factory=list)
    #: The named COBOL libraries the test declares (§3.1 `libraries`), in the header's order, each `(library-name, its texts)`. Each text
    #: is also in `files`, as `<library-name>/<text>`: the working directory holds each library as a folder of that name.
    libraries: tuple[tuple[str, tuple[str, ...]], ...] = ()

    @property
    def library_files(self) -> frozenset[str]:
        """The declared files that lie in a named library (`<library-name>/<text>`), which `libraries` declares."""
        return frozenset(f"{name}/{text}" for name, texts in self.libraries for text in texts)

    @property
    def marks(self) -> list[tuple[Path, int]]:
        """Every marked line, with its file: the program's own, then those of the library texts it copies."""
        return [(self.path, n) for n in self.marked_lines] + [
            (self.path.parent / name, n) for name, lines in self.library_marks.items() for n in lines]

    @property
    def in_suite(self) -> bool:
        """Does this test belong to the per-edition suites (§4)? Only a cleared test of `cases/` with a clause."""
        return self.tree == "cases" and self.folder != UNASSIGNED and self.portable

    def cleared_at(self, edition: str) -> bool:
        """Is this test cleared into `edition`'s suite (§4): a cleared test of `cases/` with a clause that WiseOwl has no failure
        record for at `edition`. A test accepted at several editions is cleared at each one WiseOwl passes it at (kb/Work PB7226)."""
        return self.in_suite and edition not in self.withdrawn_at


@dataclass
class Inputs:
    """What the refusals and the report read besides the tests: the inventory, the construct registry, the annexes."""

    schema: inventory_schema.Schema
    rows: dict[str, dict[str, Any]]
    #: the windows of the facilities the inventory and the tests name (`construct:<id>`, `function:<NAME>`, `word:<WORD>`).
    facilities: facility.Registry
    #: What a test's `requires` and a profile's claims may name (§3.1): `A.4.<n>` for each optional module and `A.3-<n>` for
    #: each processor-dependent element the 2023 standard lists, and the id of each construct row that records the editions
    #: where its element is optional or processor-dependent (`optional`).
    requirable: frozenset[str]
    #: construct id -> the editions where its element is optional or processor-dependent (`optional_constructs`).
    optional: dict[str, frozenset[str]]
    #: Annex A.1 item -> the values the standard enumerates for it (implementor-defined.json).
    implementor_defined: dict[int, tuple[str, ...]]
    #: wiseowl/diagnostics/<id>.json: test id -> {"refuse-at": [...], "warn-at": [...], "expect": "..."}: the editions at
    #: which WiseOwl refuses the program and those at which it compiles it with a warning, and the code or text reported.
    diagnostics: dict[str, dict[str, Any]]
    #: Does WiseOwl's profile claim the optional or processor-dependent element (a name of `requires`)? A test that requires one it does
    #: not claim is NOT APPLICABLE to WiseOwl, and its diagnosis may be the refusal of that element.
    claimed: Callable[[str], bool]
    #: The two evidence predicates of the report, injectable so the self-test can drive every witness kind.
    determined: Callable[[dict[str, Any]], bool]
    derived: Callable[[dict[str, Any]], bool]
    #: edition -> the words the standard reserves there (tests/version-matrix/reserved-words.json), and the standard's
    #: other keywords (its context-sensitive words, intrinsic function names and compiler-directive words, ISO 8.10-8.12).
    #: A manifest entry's `words` are the program's words that are none of these, and the names it defines that its
    #: edition does not reserve: the uses of a user-defined word a compiler's added reserved word can stop (ISO 4.2.10).
    reserved: dict[str, frozenset[str]] = field(default_factory=dict)
    keywords: frozenset[str] = frozenset()
    #: wiseowl/options/<id>[.<step file>].json: test id (or `<id>/<step file>`) -> {option: value}, the WiseOwl compile
    #: options of a WiseOwl test.
    options: dict[str, dict[str, str]] = field(default_factory=dict)
    #: The rules of each OLDER held edition (DESIGN-spec-conformance-review.md §10.2), by id: the edition whose own text
    #: states the rule. Their rows are in `rows` too (the ids cannot collide: an older id opens with its year).
    older: dict[str, inventory_schema.Edition] = field(default_factory=dict)
    #: measured-scope.json: slice -> the ids of the rows a measuring slice added (completeness.py `newly-measured`).
    measured: dict[str, tuple[str, ...]] = field(default_factory=dict)
    #: Is the rule one that states the transfer of data from the standard-input device (an ACCEPT statement's rule that
    #: speaks of its device)? Read from the rule catalogs' text on first use, injectable so the self-test plants the answer.
    device_accept_rule: Callable[[str], bool] = lambda rule_id: False
    #: Is the row ruled implementor-only (implementor-only.json, `load_implementor_only`): every effect a program can show
    #: of it is the implementor's choice, so no portable test can witness it (obligations.py)?
    implementor_only: Callable[[dict[str, Any]], bool] = lambda row: False
    #: The refusal tests a ruled row's entry names (`refusal`), none for a row ruled without them.
    refusal_beside: Callable[[dict[str, Any]], tuple[str, ...]] = lambda row: ()
    #: Is the row a DOCUMENTED-NON-SUPPORT row whose departure a landed owner decision closes for good
    #: (closed-departures.json, `load_closed_departures`)? Nothing will implement it, so no unit waits on it (obligations.py)
    departure_closed: Callable[[dict[str, Any]], bool] = lambda row: False
    #: The content variants of the 85|2002 edge (scripts/spec/variants.py) and, for each newer rule, the older rules that carry into it:
    #: what `placement.standing` reads to class a test of the older edition's rules across the edge (section 3.5, slice S12).
    edge_register: Any = placement.variants.EMPTY
    successors: dict[str, list[str]] = field(default_factory=dict)
    #: The tests already accepted on both sides across a variant when the register arrived (placement.BASELINE): a ratchet the
    #: 2002 writing wave empties, never one a new test joins.
    variant_baseline: frozenset[str] = frozenset()
    #: The tests that enable checking for an exception condition and whose expected result needs none detected, with the reason
    #: (requires.py, `load_not_detected`): each other cleared test that enables it names A.3-46.
    not_detected: dict[str, str] = field(default_factory=dict)
    #: The cleared tests that still write out a name of a LOCALE or ORDER TABLE clause (§3.3): NAMES_BASELINE_PATH.
    names_baseline: frozenset[str] = frozenset()
    #: What reaches each variant of the edge in a program (reach.py), and the format points each test credits at the older edition.
    reach: Any = reach.EMPTY
    credited: Any = field(default_factory=dict)
    #: What each edge between two adjacent editions credits, the oldest edge first (`lineage.edge_credit`, kb/Work PB7218, PB9150): each
    #: newer rule to the older rules it continues unchanged. An older rule so continued stands at the newer edition, in its band.
    edge_credits: tuple[lineage.EdgeCredit, ...] = ()

    @property
    def editions(self) -> list[str]:
        return self.schema.editions

    def band(self, rule_id: str) -> list[str]:
        """The editions at which the rule exists: the newest edition's row states its band; an older edition's rule is
        at its own edition, and, where its change record is chained (KEPT), at every edition that record bridges
        (`lineage.spanned`, the band rule of §10.2): its successor at a later edition states the same requirement. An older
        rule the edges credit stands at each edition they carry it to (`lineage.carried_to`)."""
        if rule_id in self.older:
            ed = self.older[rule_id]
            own = lineage.spanned(ed, self.schema) if lineage.chained(self.rows[rule_id], self.schema) else [ed.spelling]
            carried = {*own, *self._carried_to.get(rule_id, ())}
            return own if len(carried) == len(own) else [e for e in self.schema.editions if e in carried]
        return self.schema.split(self.rows[rule_id].get("editions", ""), self.schema.editions_sep)

    def absent_at(self, rules: list[str], editions: Iterable[str], partly: bool = False,
                  refused: Iterable[str] = ()) -> list[tuple[str, str]]:
        """The (edition, rule) pairs that a test of `rules` judged at `editions` may not have. A test that several editions
        print in the same words names each edition's rule: every edition has one of the test's rules, and every rule has one
        of the test's editions. A rule speaks for its band; one of the newest edition's catalog may be absent at an edition
        only where an older edition's own rule speaks for it (else the test dates the rule wrongly). `refused` are the
        editions whose text refuses the program (its `wiseowl/diagnostics/` entry): a rule may have one of those as its
        edition. In `_unassigned/` (`partly`) an edition may have no rule: its rule is not assigned yet."""
        judged = list(editions)
        reached = set(judged) | set(refused)
        out = []
        for e in judged:
            absent = [r for r in rules if e not in self.band(r)]
            spoken_for = partly or len(absent) < len(rules)
            by_older = any(r in self.older and e in self.band(r) for r in rules)
            out += [(e, r) for r in absent
                    if not ((spoken_for if r in self.older else by_older) and reached & set(self.band(r)))]
        return out

    @cached_property
    def _carried_to(self) -> dict[str, tuple[str, ...]]:
        return lineage.carried_to(self.edge_credits)   # once: `band` asks for every rule of every test

    def year_of(self, rule_id: str) -> int | None:
        """The year of the older held edition whose rule this is, or None for a rule of the newest edition."""
        ed = self.older.get(rule_id)
        return ed.year if ed is not None else None

    def folder_year(self, rule_id: str) -> int | None:
        """The year its clause folder is qualified with (`<clause>@<year>-<Name>`, §3.5): the year of the older held
        edition whose rule it is, or the edition its id is qualified with (a rule the newest text lacks, catalogued from the
        older text that prints it: `GR-A.2.5.3-4@2002`), or None for a rule of the newest edition, whose clause
        folder is unqualified."""
        if (year := self.year_of(rule_id)) is not None:
            return year
        qualifier = self.schema.qualifier_of(rule_id)
        return int(qualifier) if qualifier is not None else None

# ── the header ───────────────────────────────────────────────────────────────────────────────────────────────────────

_BARE_VALUE = re.compile(r'[^\s\[\]{},:"]+')
_VALUE_TOKEN = re.compile(r'\s*(?:(?P<punct>[\[\]{},:])|"(?P<quoted>(?:[^"]|"")*)"|(?P<bare>[^\s\[\]{},:"]+))')


class HeaderValueError(Exception):
    """A header value that is not a scalar, a [list] or a {map}."""


def parse_value(text: str) -> Any:
    """A header value: a scalar, a flow list `[a, b]` or a flow map `{k: v, k: [a]}` (the YAML flow subset §3 uses)."""
    tokens: list[tuple[str, str]] = []
    pos = 0
    text = text.strip()
    if _BARE_VALUE.fullmatch(text):   # a scalar of one word, the value of most fields
        return text
    while pos < len(text):
        m = _VALUE_TOKEN.match(text, pos)
        if not m or m.end() == pos:
            raise HeaderValueError(f"cannot read {text[pos:]!r}")
        pos = m.end()
        if m.group("punct"):
            tokens.append(("p", m.group("punct")))
        elif m.group("quoted") is not None:
            tokens.append(("s", m.group("quoted").replace('""', '"')))
        elif m.group("bare"):
            tokens.append(("s", m.group("bare")))
    if not tokens:
        raise HeaderValueError("an empty value")
    value, rest = _parse(tokens, 0)
    if rest != len(tokens):
        raise HeaderValueError(f"text after the value: {text!r}")
    return value


def _parse(tokens: list[tuple[str, str]], i: int) -> tuple[Any, int]:
    kind, text = tokens[i]
    if kind == "s":
        return text, i + 1
    if text == "[":
        items: list[Any] = []
        i += 1
        while i < len(tokens) and tokens[i] != ("p", "]"):
            item, i = _parse(tokens, i)
            items.append(item)
            if i < len(tokens) and tokens[i] == ("p", ","):
                i += 1
            elif i < len(tokens) and tokens[i] != ("p", "]"):
                raise HeaderValueError("a list's items are separated by ','")
        if i >= len(tokens):
            raise HeaderValueError("a list without its ']'")
        return items, i + 1
    if text == "{":
        entries: dict[str, Any] = {}
        i += 1
        while i < len(tokens) and tokens[i] != ("p", "}"):
            if tokens[i][0] != "s" or i + 1 >= len(tokens) or tokens[i + 1] != ("p", ":"):
                raise HeaderValueError("a map entry is 'key: value'")
            key = tokens[i][1]
            if key in entries:
                raise HeaderValueError(f"the key {key!r} twice")
            entries[key], i = _parse(tokens, i + 2)
            if i < len(tokens) and tokens[i] == ("p", ","):
                i += 1
            elif i < len(tokens) and tokens[i] != ("p", "}"):
                raise HeaderValueError("a map's entries are separated by ','")
        if i >= len(tokens):
            raise HeaderValueError("a map without its '}'")
        return entries, i + 1
    raise HeaderValueError(f"unexpected {text!r}")


@dataclass
class Header:
    fields: dict[str, Any]
    lines: dict[str, int]
    source_format_seen: str  # the form the block itself is written in: "fixed" or "free"
    led: bool  # a SOURCE FORMAT directive is the line before the block, so the text begins in either form
    end_line: int


def _block_line(raw: str) -> tuple[str | None, str]:
    """The form a metadata line is written in and its text from `*>` on: fixed form puts the `*` in column 7 (the
    indicator area, so the line is a comment line at every edition; columns 1-6 are the sequence number area), free
    form puts `*>` in column 1."""
    if raw[6:8] == "*>":
        return "fixed", raw[6:].rstrip()
    if raw.startswith("*>"):
        return "free", raw.rstrip()
    return None, raw


#: A comment line that writes the mark of an unverified test. Below the metadata block it is no field, so the test it stands in
#: would be read as cleared.
STRAY_MARK = re.compile(r"(?:.{6}[*/]|\s*\*>).*\bportable\s*:\s*unverified\b", re.I)
_UNVERIFIED = re.compile("unverified", re.I)   # only a line that holds the word can hold the mark


def read_header(text: str) -> tuple[Header | None, list[tuple[int, str]]]:
    """The metadata block that opens `text` (§3), and every problem with its form, as (line, message). One line may stand
    before it, a SOURCE FORMAT directive: a test of the rule that lets the directive be "the first line of a compilation
    group" in either form (§2002:7.2.18.2 GR4) can have it nowhere else. The block is then in the form the directive gives."""
    problems: list[tuple[int, str]] = []
    lines = text.split("\n")
    opening = cobol_text.ReferenceFormat("fixed")
    led = opening.directive(lines[0].rstrip("\r"))
    seen, first = _block_line(lines[1] if led and len(lines) > 1 else lines[0])
    if led and seen not in (None, opening.name):
        problems.append((2, f"the metadata block is in {seen} form after a directive that gives {opening.name} form"))
    if seen is None or first != OPEN_MARK:
        return None, [(1, f"the file does not open with the metadata block's first line `{OPEN_MARK}`, its `*>` in "
                          f"column 7 (fixed form) or column 1 (free form) (§3)")]
    fields: dict[str, Any] = {}
    where: dict[str, int] = {}
    entries: list[list[Any]] = []  # [key, value text, line] per field, a continuation line appended to its value
    for number, raw in enumerate(lines[1 + led:], start=2 + led):
        form, line = _block_line(raw)
        if form is None:
            problems.append((number, f"the metadata block ends without its closing line `{CLOSE_MARK}`"))
            return None, problems
        if form != seen:
            problems.append((number, f"a metadata line in {form} form inside a block that opened in {seen} form"))
        body = line[2:]
        if line == CLOSE_MARK:
            for key, value, at in entries:
                try:
                    fields[key] = parse_value(value)
                    where[key] = at
                except HeaderValueError as e:
                    problems.append((at, f"{key}: {e}"))
            return Header(fields, where, seen, led, number), problems
        if body.startswith(CONTINUATION) and body.strip():
            # A long value continues on the lines after its field's, each indented past the field names (so a
            # fixed-form block stays inside margin R and a free-form line inside its 255 positions, ISO 6.1).
            if not entries:
                problems.append((number, f"a continuation line with no field before it: {line!r}"))
            else:
                entries[-1][1] += " " + body.strip()
            continue
        if not body.startswith(" ") or ":" not in body:
            problems.append((number, f"a metadata line is `*> <field>: <value>`, not {line!r}"))
            continue
        key, _, value = body.strip().partition(":")
        key = key.strip()
        if key not in FIELDS:
            problems.append((number, f"unknown field {key!r} (the fields are §3.1's: {', '.join(FIELDS)})"))
            continue
        if key in fields or any(e[0] == key for e in entries):
            problems.append((number, f"the field {key!r} twice"))
            continue
        entries.append([key, value, number])
    problems.append((len(lines), f"the metadata block has no closing line `{CLOSE_MARK}`"))
    return None, problems


# ── reading a tree ───────────────────────────────────────────────────────────────────────────────────────────────────

class Reader:
    """Reads every test of both trees under `root` and states every refusal of §4, as data."""

    def __init__(self, root: Path, inputs: Inputs) -> None:
        self.root = root
        self.inputs = inputs
        self.refusals: list[Refusal] = []
        self.stale: list[Refusal] = []   # a record naming a test no longer held: reported, never a reason to write nothing
        #: What the measurement of a second compiler owes: a count, never a fault of the tree (§5). A test of ours lands without it.
        self.owed: list[Refusal] = []
        self.cases: list[Case] = []
        self.sources: dict[str, str] = {}
        #: The host's kept readings, for the repository's own suite; a planted tree is always read.
        self.store = program_reading.Store(program_reading.store_path()) if root == SUITE else None

    def refuse(self, path: Path | str, line: int, message: str) -> None:
        self.refusals.append(Refusal(str(path).replace("\\", "/"), line, message))

    # ── shape of a single field ──

    def _shaped(self, rel: Path, header: Header, key: str, shape: str) -> Any:
        value = header.fields.get(key)
        if value is None:
            return None
        # `editions` (§3.5): a list of edition spellings or `{from: <edition>}`; `Schema.expand_editions` judges which.
        ok = (shape == "scalar" and isinstance(value, str)) or (shape == "list" and isinstance(value, list) and all(
            isinstance(v, str) for v in value)) or (shape == "map" and isinstance(value, dict)) or (
            shape == "editions" and isinstance(value, (list, dict)))
        if not ok:
            self.refuse(rel, header.lines[key], f"{key} is a {shape}, not {value!r}")
            return None
        return value

    def _editions(self, rel: Path, line: int, key: str, value: Any) -> tuple[str, ...]:
        """The editions a header field places the test at: a list in the schema's one order, each once (the inventory's
        spelling rule, kb/Work PB3172), or `{from: <edition>}`, that edition and every later one (§3.5). A list that is a
        run through the newest edition is refused: it is written `{from: <edition>}`, so that an edition added later
        inherits the test (§3.5, kb/Work PB4683)."""
        schema = self.inputs.schema
        try:
            values = schema.expand_editions(value)
        except ValueError as e:
            self.refuse(rel, line, f"{key}: {e}")
            return ()
        if not values:
            return ()
        try:
            spelled = schema.spell_editions(values)
        except ValueError as e:
            self.refuse(rel, line, f"{key}: {e}")
            return ()
        ordered = schema.split(spelled, schema.editions_sep)   # the schema's one splitter (§8.2 rule 7, kb/Work PB6098)
        if ordered != values:
            self.refuse(rel, line, f"{key} lists its editions in ascending order: [{', '.join(ordered)}]")
        if isinstance(value, list) and (open_ended := inventory_schema.from_form(ordered, schema.editions)):
            self.refuse(rel, line, f"{key} lists every edition from {ordered[0]} on: write {open_ended}, which the "
                                   f"editions added later inherit (§3.5)")
        return tuple(ordered)

    # ── one test ──

    def read_case(self, tree: str, folder: str, rel: Path) -> Case | None:
        """The test of the file `rel`, a path from the root."""
        cob = self.root / rel
        # Bytes, never read_text: universal newlines would read a lone CR, a character of the line (docs/CONFORMANCE.md
        # DOC-A.1-156), as a line end, and every line number after it would be wrong.
        text = cob.read_bytes().decode("utf-8")
        header, problems = read_header(text)
        for line, message in problems:
            self.refuse(rel, line, message)
        if header is None:
            return None
        h = header
        test_id = self._shaped(rel, h, "id", "scalar")
        if test_id is None:
            self.refuse(rel, 1, "no id")
            return None
        if test_id != cob.stem:
            self.refuse(rel, h.lines["id"], f"id {test_id!r} is not the file's base name {cob.stem!r} (§3.1)")
        if not TEST_ID.match(test_id):
            self.refuse(rel, h.lines["id"], f"id {test_id!r} is letters, digits, '-' and '_' (an expected output "
                                            f"is named <id>.<...>.out, so an id holds no '.')")
        declared = self._shaped(rel, h, "source-format", "scalar")
        fmt = source_format_of(h)
        if declared is None:
            self.refuse(rel, 1, "no source-format: every test states it, because compilers differ in their default "
                                "(§3.1)")
        elif declared not in SOURCE_FORMATS:
            self.refuse(rel, h.lines["source-format"], f"source-format is {', '.join(SOURCE_FORMATS[:-1])} or {SOURCE_FORMATS[-1]}, not {declared!r}")
        elif fmt != h.source_format_seen and not h.led:
            self.refuse(rel, h.lines["source-format"], f"source-format is {declared}, {fmt} form, but the metadata block is written in "
                                                       f"{h.source_format_seen} form")
        rules = tuple(self._shaped(rel, h, "rules", "list") or ())
        if "rules" not in h.fields:
            self.refuse(rel, 1, "no rules: every test names the inventory rule-ids it witnesses (`rules: []` only in "
                                f"{UNASSIGNED}/)")
        accept = self._editions(rel, h.lines.get("accept", 1), "accept", self._shaped(rel, h, "accept", "editions") or [])
        flag = None
        raw_flag = self._shaped(rel, h, "flag", "map")
        if raw_flag is not None:
            flag = self._flag(rel, h.lines["flag"], raw_flag)
        portable_value = self._shaped(rel, h, "portable", "scalar")
        for number in dict.fromkeys(text.count("\n", 0, m.start()) + 1 for m in _UNVERIFIED.finditer(text)):
            if number > h.end_line and STRAY_MARK.match(text.split("\n")[number - 1]):
                self.refuse(rel, number, "`portable: unverified` in a comment below the metadata block marks nothing: write it as "
                                         "a field of the block, or delete it where the test is cleared (§3.1)")
        if portable_value is not None and portable_value != "unverified":
            self.refuse(rel, h.lines["portable"], f"portable is `unverified` or absent, not {portable_value!r} (§3.1)")
        withdrawn = WITHDRAWN.search(text)
        withdrawn_at = tuple(withdrawn["at"].split(", ")) if withdrawn and withdrawn["at"] else ()
        if withdrawn_at:
            line = text.count("\n", 0, withdrawn.start()) + 1
            if portable_value is not None:
                self.refuse(rel, line, "a NOT PORTABLE AT line withdraws a cleared test from some editions' suites; an "
                                       "unverified test is in no suite: write `NOT PORTABLE:` (§3.1)")
            if stray := [e for e in withdrawn_at if e not in accept]:
                self.refuse(rel, line, f"NOT PORTABLE AT names {', '.join(stray)}, which the test is not accepted at (§3.1)")
        elif withdrawn and portable_value is None:
            self.refuse(rel, text.count("\n", 0, withdrawn.start()) + 1,
                        f"{f'kb/Work {withdrawn.group(1)}' if withdrawn.group(1) else 'a NOT PORTABLE line'} withdrew this "
                        f"test from the portable suites (NOT PORTABLE), so it "
                        f"stays `portable: unverified` until a decision lifts the withdrawal and deletes the note (§3.1)")
        items = []
        for v in self._shaped(rel, h, "implementor-defined", "list") or []:
            if not v.isdigit():
                self.refuse(rel, h.lines["implementor-defined"], f"implementor-defined names Annex A.1 item numbers, "
                                                                 f"not {v!r}")
            else:
                items.append(int(v))
        libraries = self._libraries(rel, h)
        files = (*(self._shaped(rel, h, "files", "list") or ()), *(f"{name}/{text}" for name, texts in libraries for text in texts))
        build = self._build(rel, h, tree, test_id, files)
        stdin, output_file = self._run_files(rel, h, test_id, accept, files)
        case = Case(
            tree=tree, folder=folder, path=rel, test_id=test_id, source_format=fmt, rules=rules, accept=accept,
            flag=flag, control=self._shaped(rel, h, "control", "scalar"),
            requires=tuple(self._shaped(rel, h, "requires", "list") or ()), implementor_defined=tuple(items),
            files=files, libraries=libraries,
            constructs=tuple(self._shaped(rel, h, "constructs", "list") or ()),
            portable=portable_value is None, marked_lines=(), withdrawn_at=frozenset(withdrawn_at),
            build=build, compilations=self._compilations(rel, h, test_id, files, (*accept, *(flag.at if flag else ()))), stdin=stdin, output_file=output_file, termination=self._termination(rel, h, accept),
            servers=self._servers(rel, h, tree, test_id, files, build),
            environment=self._environment(rel, h, tree, accept), format_stated=declared != config.DEFAULT_FORMAT,
            default_locales=self._default_locales(rel, h, accept))
        self.sources[test_id] = text
        self._check_program(case, h, text)
        return case

    def _libraries(self, rel: Path, h: Header) -> tuple[tuple[str, tuple[str, ...]], ...]:
        """A test's `libraries` (§3.1): a map from a library-name to the list of library texts that library holds, as in
        `libraries: {ALTLIB: [MSGTXT.cpy]}`. A named COBOL library is what a COPY statement's OF or IN phrase names (§1985:XII.2.2);
        which libraries are available during a compilation is an external specification (§1985:I.1.5.2.4), so the harness makes
        each available the one way every adapter maps: a folder of that name in the test's working directory, holding the texts,
        which lie in the same folder beside the test (`<library-name>/<text>`). A library-name is written as the COPY statement
        writes it: a word of letters, digits and hyphens, at most 30 characters, with no hyphen at either end. Each text is a file
        name, not a path, and no text or library is declared twice."""
        raw = self._shaped(rel, h, "libraries", "map")
        if raw is None:
            return ()
        line = h.lines["libraries"]
        if not raw:
            self.refuse(rel, line, "libraries names at least one library")
        out: list[tuple[str, tuple[str, ...]]] = []
        seen: set[str] = set()
        for name, texts in raw.items():
            if not LIBRARY_NAME.match(name):
                self.refuse(rel, line, f"libraries: {name!r} is no library-name (letters, digits and hyphens, at most 30, no "
                                       f"hyphen at either end)")
            elif name.casefold() in seen:
                self.refuse(rel, line, f"libraries names {name!r} twice")
            elif not isinstance(texts, list) or not texts or not all(isinstance(t, str) for t in texts):
                self.refuse(rel, line, f"libraries: {name!r} maps to a list of its texts, not {texts!r}")
            else:
                seen.add(name.casefold())
                kept: list[str] = []
                for text in texts:
                    if not text or "/" in text or "\\" in text:
                        self.refuse(rel, line, f"libraries: {name!r} holds {text!r}: a text is a file name, not a path")
                    elif text.casefold() in {k.casefold() for k in kept}:
                        self.refuse(rel, line, f"libraries: {name!r} names {text!r} twice")
                    else:
                        kept.append(text)
                out.append((name, tuple(kept)))
        return tuple(out)

    def _termination(self, rel: Path, h: Header, accept: tuple[str, ...]) -> str | None:
        """A test's `termination` (§3.2): how its run unit indicates to the operating system that it ended, one of
        `config.TERMINATIONS`. Only an accepted test runs, and only an edition whose annex makes the indication an element
        (`config.TERMINATION_ELEMENT`) asks for one, so a test of an earlier edition declares none."""
        value = self._shaped(rel, h, "termination", "scalar")
        if value is None:
            return None
        line = h.lines["termination"]
        if value not in config.TERMINATIONS:
            self.refuse(rel, line, f"termination is {' or '.join(config.TERMINATIONS)}, not {value!r} (§3.2)")
            return None
        if not accept:
            self.refuse(rel, line, "termination on a test no edition accepts: it is never run, so nothing ends")
        if silent := [e for e in accept if not requires.applies(config.TERMINATION_ELEMENT, e, {})]:
            self.refuse(rel, line, f"termination at {', '.join(silent)}, whose text asks for no indication of how a run unit ended (§3.2)")
        return value

    def _default_locales(self, rel: Path, h: Header, accept: tuple[str, ...]) -> dict[str, str] | None:
        """A test's `default-locales` (§3.1): the placeholder of the locale that is to be the user default of its run, and that of the
        one that is to be the system default, two of them, since a run whose two defaults are one locale shows neither."""
        raw = self._shaped(rel, h, "default-locales", "map")
        if raw is None:
            return None
        line = h.lines["default-locales"]
        if set(raw) != set(config.DEFAULT_LOCALES) or not all(v in implementor_names.DEFAULT_LOCALES for v in raw.values()):
            self.refuse(rel, line, f"default-locales is {{user: <placeholder>, system: <placeholder>}}, each one of "
                                   f"{', '.join(implementor_names.DEFAULT_LOCALES)}, not {raw!r} (§3.1)")
            return None
        if implementor_names.SUITE_LOCALE not in raw.values() or raw["user"] == raw["system"]:
            self.refuse(rel, line, f"default-locales names {implementor_names.SUITE_LOCALE} and another locale: the adapter promises "
                                   f"of the others how they differ from that one, and of no two of them that they differ (§3.3)")
        if not accept:
            self.refuse(rel, line, "default-locales on a test no edition accepts: it is never run, so it has no locale")
        return dict(raw)

    def _run_files(self, rel: Path, h: Header, test_id: str, accept: tuple[str, ...],
                   files: Iterable[str]) -> tuple[str | None, tuple[str, str] | None]:
        """The two files a test declares about its run (§3.1): `stdin`, the file beside the test the program reads as its
        standard input, and `output-file`, `{name: <file the program leaves in its run directory>, expected: <file beside
        the test holding its content>}`. Each names a file of the test's own folder (never a path); the files a test
        declares (`files`, `stdin`, `expected`) are distinct, since each plays one part in the run, but the output file may be
        one of `files`: the program then changes a file that was there before it, or leaves it as it was; and a test that no
        edition accepts is never run, so it declares neither. Their existence and the form of the input are read where
        the folder is (`_read_folder`)."""
        declared = set(files)
        stdin = self._shaped(rel, h, "stdin", "scalar")
        raw = self._shaped(rel, h, "output-file", "map")
        output_file = None
        for key, value in (("stdin", stdin), ("output-file", raw)):
            if value is not None and not accept:
                self.refuse(rel, h.lines[key], f"{key} on a test no edition accepts: it is never run, so nothing "
                                               f"feeds or reads it")
        if stdin is not None and self._bare_name(rel, h.lines["stdin"], "stdin", stdin):
            if stdin in declared or stdin == test_id + ".cob":
                self.refuse(rel, h.lines["stdin"], f"stdin names {stdin!r}, which is also another file of the run "
                                                   f"(`files` or the test's source): a file plays one part in the run")
        if raw is not None:
            line = h.lines["output-file"]
            if sorted(raw) != sorted(OUTPUT_FILE_KEYS) or not all(isinstance(v, str) for v in raw.values()):
                self.refuse(rel, line, f"output-file is `{{name: <file the program writes>, expected: <file beside the "
                                       f"test>}}`, not {raw!r}")
            else:
                name, expected = raw["name"], raw["expected"]
                ok = self._bare_name(rel, line, "output-file name", name)
                ok &= self._bare_name(rel, line, "output-file expected", expected)
                if ok:
                    output_file = (name, expected)
                    if expected.endswith(".out"):
                        self.refuse(rel, line, f"output-file expected {expected!r} ends in `.out`, which names a test's "
                                               f"expected standard output (§3.3)")
                    for what, other in (("`files` declares its expected content", expected in declared),
                                        ("`stdin` names it", stdin in (name, expected)),
                                        ("it is the test's own source", name == test_id + ".cob")):
                        if other:
                            self.refuse(rel, line, f"output-file {name!r} / {expected!r}: {what}; a file plays one "
                                                   f"part in the run")
        return stdin, output_file

    def _bare_name(self, rel: Path, line: int, what: str, name: str) -> bool:
        """Is `name` a file name (no folder, no `..`), as a declared run file lies in the test's own folder? Refuses it
        otherwise."""
        if not name or name in (".", "..") or "/" in name or "\\" in name:
            self.refuse(rel, line, f"{what} is a file beside the test, not a path: {name!r}")
            return False
        return True

    def _compilations(self, rel: Path, h: Header, test_id: str, files: Iterable[str],
                      editions: Iterable[str]) -> tuple[tuple[str | None, bool, bool], ...] | None:
        """A test's `compilations` (§3.1): an ordered list of steps `<declared file> [update] [check]`, `{self}` standing for the
        test's own source, the last step. A word asks for its mechanism (`config.REPOSITORY_MECHANISMS`), and a step without it
        asks for none: every step says both to the compiler."""
        raw = self._shaped(rel, h, "compilations", "list")
        if raw is None:
            return None
        line = h.lines["compilations"]
        if "build" in h.lines:
            self.refuse(rel, line, "compilations and build: a test states its compilations once (§3.1)")
        if "85" in editions:
            self.refuse(rel, line, "compilations at 85, whose text has no external repository (§2002:8.13)")
        steps: list[tuple[str | None, bool, bool]] = []
        for text in raw:
            name, *asked = text.split() or [""]
            if set(asked) - set(config.REPOSITORY_MECHANISMS) or len(set(asked)) != len(asked):
                self.refuse(rel, line, f"compilations step {text!r}: a file, then {' and '.join(config.REPOSITORY_MECHANISMS)}, each at most once")
            if name != SELF_STEP and name not in set(files):
                self.refuse(rel, line, f"compilations step {text!r} names {name!r}, which is not a declared file of this test (`files`, §3.1)")
            if name != SELF_STEP and Path(name).stem.casefold() == test_id.casefold():
                self.refuse(rel, line, f"compilations step {text!r}: its program has the name of the test's own")
            steps.append((None if name == SELF_STEP else name, *(m in asked for m in config.REPOSITORY_MECHANISMS)))
        if len(steps) < 2 or [i for i, s in enumerate(steps) if s[0] is None] != [len(steps) - 1]:
            self.refuse(rel, line, f"compilations lists at least one unit and then {SELF_STEP}, the test's own source, once")
            return None
        return tuple(steps)

    def _build(self, rel: Path, h: Header, tree: str, test_id: str,
               files: Iterable[str]) -> tuple[tuple[str | None, str | None], ...] | None:
        """A WiseOwl test's `build` (§3.1): an ordered flow list of compilation steps, each a declared file or
        `<declared file> > <output base name>`, with `{self}` standing for the test's own source (appended last when the
        list omits it). The runner compiles each step in order into the test's one working directory, which is the
        run unit's application directory, and the test's own source AT ITS PLACE in the list, so a step after it compiles
        beside (and may overwrite the output of) the program already built: a stale caller is the callee rebuilt after
        its caller."""
        raw = self._shaped(rel, h, "build", "list")
        if raw is None:
            return None
        line = h.lines["build"]
        if tree != "wiseowl":
            self.refuse(rel, line, "build is a WiseOwl-only field: a test of cases/ states its `compilations`, by the two "
                                   "mechanisms of the external repository (ISO 8.13, §3.1)")
            return None
        if not raw:
            self.refuse(rel, line, "build lists at least one step")
            return None
        declared = set(files)
        steps: list[tuple[str | None, str | None]] = []
        before_self: set[str] = set()
        for item in raw:
            text = item.strip()
            if text == SELF_STEP:
                if any(f is None for f, _ in steps):
                    self.refuse(rel, line, f"build names {SELF_STEP} twice")
                steps.append((None, None))
                continue
            name, arrow, output = text.partition(">")
            name, output = name.strip(), output.strip()
            if name not in declared:
                self.refuse(rel, line, f"build step {text!r} names {name!r}, which is not a declared file of this test "
                                       f"(`files`, §3.1)")
                continue
            if arrow and not OUTPUT_BASE.match(output):
                self.refuse(rel, line, f"build step {text!r}: an output base name is letters, digits, '.', '_', '-' and "
                                       f"spaces (the assembly's file name without `.dll`), not {output!r}")
                continue
            base = output if arrow else Path(name).stem
            if base.casefold() == test_id.casefold():
                self.refuse(rel, line, f"build step {text!r}: the output {base!r} is the test's own program")
            if not any(f is None for f, _ in steps):
                if base.casefold() in before_self:
                    self.refuse(rel, line, f"build compiles two units into {base!r} before {SELF_STEP}: the first is "
                                           f"overwritten before anything uses it")
                before_self.add(base.casefold())
            steps.append((name, base))
        if not any(f is None for f, _ in steps):
            steps.append((None, None))
        return tuple(steps)

    def _servers(self, rel: Path, h: Header, tree: str, test_id: str, files: Iterable[str],
                 build: tuple[tuple[str | None, str | None], ...] | None) -> tuple[tuple[str, str], ...] | None:
        """A WiseOwl test's `servers` (§3.1, DESIGN-message-control.md §0 Q9): a map from a message server name to the declared file
        whose main program the runner starts, before the test, as a concurrent run unit serving that name in the test's own MCS
        directory. Each file is compiled as a `build` unit is (`wiseowl/options/<id>.<file>.json` names its options), into an
        assembly named after the file. A name is compared as the server name is (trailing spaces removed, without regard to
        case, ISO §2023:14.9.38.4 GR4 with DESIGN-message-control.md §0 Q3), so two entries naming one server are refused."""
        raw = self._shaped(rel, h, "servers", "map")
        if raw is None:
            return None
        line = h.lines["servers"]
        if tree != "wiseowl":
            self.refuse(rel, line, "servers is a WiseOwl-only field: how a second run unit is started and found is the "
                                   "implementor's (§2023:14.9.38.4 GR4), so no test of cases/ states it (§4)")
            return None
        if not raw:
            self.refuse(rel, line, "servers names at least one server")
            return None
        declared = set(files)
        taken_names: set[str] = set()
        taken_outputs = {out.casefold() for _, out in build or () if out is not None}
        taken_outputs.add(test_id.casefold())
        servers: list[tuple[str, str]] = []
        for name, file in raw.items():
            key = name.rstrip(" ").casefold()
            if not isinstance(file, str):
                self.refuse(rel, line, f"servers: {name!r} maps to a declared file, not {file!r}")
            elif not key:
                self.refuse(rel, line, "servers: a server name is not blank")
            elif key in taken_names:
                self.refuse(rel, line, f"servers names {name!r} twice (a server name is compared without regard to case, "
                                       f"trailing spaces removed)")
            elif file not in declared:
                self.refuse(rel, line, f"servers: {name!r} maps to {file!r}, which is not a declared file of this test "
                                       f"(`files`, §3.1)")
            elif Path(file).stem.casefold() in taken_outputs:
                self.refuse(rel, line, f"servers: {name!r} maps to {file!r}, whose assembly {Path(file).stem!r} is the test's "
                                       f"own program, a build step's output or another server's")
            else:
                taken_names.add(key)
                taken_outputs.add(Path(file).stem.casefold())
                servers.append((name, file))
        return tuple(servers)

    def _environment(self, rel: Path, h: Header, tree: str, accept: tuple[str, ...]) -> tuple[tuple[str, str], ...] | None:
        """A WiseOwl test's `environment` (§3.1): a map from a runtime variable (`WISEOWL_COBOL_` and upper-case letters, digits and `_`)
        to the non-empty value the runner sets in the program's process, and in that test's alone, before its run. A value that
        is empty is refused: setting a variable to the empty string removes it on Windows and keeps it on Linux, so the
        two hosts would run the program differently. A name the runner sets itself (`RUNNER_ENVIRONMENT`) is refused. The map is
        refused in `cases/`: which variable configures a run unit is the implementor's, and a test that no edition
        accepts is never run, so it sets nothing."""
        raw = self._shaped(rel, h, "environment", "map")
        if raw is None:
            return None
        line = h.lines["environment"]
        if tree != "wiseowl":
            self.refuse(rel, line, "environment is a WiseOwl-only field: the variables that configure a run unit are the "
                                   "implementor's, so no test of cases/ sets one (§4)")
            return None
        if not accept:
            self.refuse(rel, line, "environment on a test no edition accepts: it is never run, so nothing sets it")
            return None
        if not raw:
            self.refuse(rel, line, "environment names at least one variable")
            return None
        variables: list[tuple[str, str]] = []
        for name, value in raw.items():
            if not name.strip():
                self.refuse(rel, line, "environment: a variable name is not blank")
            elif not ENVIRONMENT_NAME.match(name):
                self.refuse(rel, line, f"environment: {name!r} is not a runtime variable ({ENVIRONMENT_PREFIX} then upper-case "
                                       f"letters, digits and `_`)")
            elif name in RUNNER_ENVIRONMENT:
                self.refuse(rel, line, f"environment: {name!r} is set by the runner for every program it runs (the pinned "
                                       f"locales and the test's own MCS directory)")
            elif not isinstance(value, str) or not value:
                self.refuse(rel, line, f"environment: {name!r} maps to a non-empty value, not {value!r}")
            else:
                variables.append((name, value))
        return tuple(variables)

    def _flag(self, rel: Path, line: int, raw: dict[str, Any]) -> Flag | None:
        for key in raw:
            if key not in FLAG_FIELDS:
                self.refuse(rel, line, f"flag has {', '.join(FLAG_FIELDS)}, not {key!r} (§3.2)")
        kind = raw.get("kind")
        if kind not in FLAG_KINDS:
            self.refuse(rel, line, f"flag kind is one of {', '.join(FLAG_KINDS)}, not {kind!r} (§3.2)")
            return None
        at = raw.get("at")
        if not isinstance(at, (list, dict)) or not at:
            self.refuse(rel, line, "flag at lists the editions at which the diagnostic is required, or is {from: <edition>} "
                                   "(§3.2, §3.5)")
            return None
        why = raw.get("why")
        if why is not None and not isinstance(why, str):
            self.refuse(rel, line, "flag why is a sentence")
            why = None
        said = {}
        for key, what in (("conflict", "which entries disagree"), ("unclosed", "what is never closed, and what would close it")):
            said[key] = raw.get(key)
            if said[key] is not None and (not isinstance(said[key], str) or len(said[key].split()) < 2):
                self.refuse(rel, line, f"flag {key} is a sentence: {what} (§3.2)")
                said[key] = None
        return Flag(kind, self._editions(rel, line, "flag at", at), why, **said)

    # ── the refusals that read the program text ──

    def _check_program(self, case: Case, h: Header, text: str) -> None:
        """What the text of the test states (`program_reading.read`), and every refusal it draws."""
        def declared(name: str) -> program_reading.Declared:
            path = case.path.parent / name
            on_disk = self.root / path
            return program_reading.Declared(name, _posix(path), on_disk.read_bytes() if on_disk.is_file() else None)

        files = [declared(name) for name in case.files]
        program = program_reading.Program(
            path=_posix(case.path), text=text, source_format=case.source_format, header_end=h.end_line,
            flag_line=h.lines["flag"] if case.flag is not None else None, accept=tuple(case.accept),
            requires=tuple(case.requires), in_suite=case.in_suite, files=tuple(files),
            units=tuple(sorted({f for f, *_ in (*(case.build or ()), *(case.compilations or ())) if f is not None}
                               | {f for _, f in case.servers or ()})),
            stdin=declared(case.stdin) if case.stdin is not None else None)
        r = self.store.reading(program) if self.store is not None else program_reading.read(program)
        for path, line, message in r.refusals:
            self.refuse(path, line, message)
        case.written_out = r.written_out
        case.marked_lines, case.marked_entries, case.marked_elements = r.marked_lines, r.marked_entries, r.marked_elements
        case.library_marks, case.copied_at, case.placeholders_in = r.library_marks, r.copied_at, r.placeholders_in
        case.words, case.defined = frozenset(r.words), frozenset(r.defined)
        case.stream, case.written, case.comparison, case.uses = r.stream, r.written, r.comparison, frozenset(r.uses)
        case.observes_at, case.device_accept_at = r.observes_at, r.device_accept_at
        case.format_line = h.lines.get("source-format", 1)

    # ── a folder ──

    def read_tree(self) -> None:
        if not (self.root / TREES["cases"]).is_dir():
            # A missing tree is a refusal, never a GREEN over nothing: the audit would pass a deleted suite.
            self.refuse(TREES["cases"], 1, "there is no cases/ tree: the suites' tests are missing")
        for tree, sub in TREES.items():
            base = self.root / sub
            if not base.is_dir():
                continue
            for folder in sorted(p for p in base.iterdir()):
                rel_folder = folder.relative_to(self.root)
                if not folder.is_dir():
                    self.refuse(rel_folder, 1, "a file directly under the tree: every test lives in a clause folder")
                    continue
                if folder.name != UNASSIGNED and not CLAUSE_FOLDER.match(folder.name):
                    self.refuse(rel_folder, 1, f"a clause folder is named <ISO clause>-<Name> (`14.9.8-COMPUTE`) or "
                                               f"{UNASSIGNED}, not {folder.name!r} (§4)")
                    continue
                self._read_folder(tree, folder)
        if self.store is not None:
            self.store.close()

    def _read_folder(self, tree: str, folder: Path) -> None:
        cases, rel_folder = [], folder.relative_to(self.root)
        with os.scandir(folder) as found:   # each entry says what it is, without a question to the file system for each
            listing = sorted((os.path.normcase(f.name), f.name, f.is_dir()) for f in found)
        for normal, name, _ in listing:
            if not normal.endswith(".cob"):
                continue
            case = self.read_case(tree, folder.name, rel_folder / name)
            if case is not None:
                cases.append(case)
        claimed: set[str] = set()
        outputs = self._outputs_by_prefix([rel_folder / name for _, name, _ in listing if name.endswith(".out")])
        for case in cases:
            claimed.add(case.path.name)
            claimed.update(case.files)
            claimed.update(self._run_file_names(case))
            self._outputs(case, outputs)
            claimed.update(p.name for p in case.outputs.values())
        # A WiseOwl test may declare library text in a LIBRARY folder beside it (`<library>/<file>`): where a
        # library-name's text is found is the implementor's (ISO 7.2.3.4 GR 2-3), so no suite test can depend on it.
        declared_libraries = {name for case in cases for name in case.library_files}
        libraries = {name.split("/")[0] for name in claimed
                     if name.count("/") == 1 and (tree == "wiseowl" or name in declared_libraries)}
        for _, name, is_dir in listing:
            if is_dir and name in libraries:
                for inner in sorted((folder / name).iterdir()):
                    if f"{name}/{inner.name}" not in claimed:
                        self.refuse(inner.relative_to(self.root), 1, "a file of a library folder no test of this folder "
                                                                     "declares (`files`)")
            elif is_dir:
                self.refuse(rel_folder / name, 1, "a folder inside a clause folder: a test's files lie beside it (a library's texts lie in "
                                    "the folder of its name, which the test declares in `libraries`)")
            elif name not in claimed and not name.endswith(".cob"):
                self.refuse(rel_folder / name, 1, "a file no test of this folder declares (`files`) or expects as its output")
        for case in cases:
            self._check_run_files(case, folder)
            for name in case.files:
                if not (folder / name).is_file():
                    self.refuse(case.path, 1, f"files names {name!r}, which is not beside the test")
                if name not in case.library_files and ("\\" in name or name.count("/") > (1 if tree == "wiseowl" else 0)):
                    self.refuse(case.path, 1, f"files names {name!r}: a declared file lies beside the test (a library text "
                                              f"is declared by `libraries`; a WiseOwl test's `files` may name one in a "
                                              f"library folder, `<library>/<file>`)")
        self.cases.extend(cases)

    @staticmethod
    def _run_file_names(case: Case) -> list[str]:
        """The files beside the test that its `stdin` and `output-file` declare: the folder's own, claimed by the test."""
        return [*([case.stdin] if case.stdin else []), *([case.output_file[1]] if case.output_file else [])]

    def _check_run_files(self, case: Case, folder: Path) -> None:
        """The declared standard input is a file beside the test that holds LF line ends alone (a CR LF would reach the
        program as characters of its input on one host and as a line end on another), and the expected content of the declared output file is a file beside the test."""
        if case.stdin is not None:
            path = folder / case.stdin
            if not path.is_file():
                self.refuse(case.path, 1, f"stdin names {case.stdin!r}, which is not beside the test")
            elif b"\r" in path.read_bytes():
                self.refuse(case.path, 1, f"the declared standard input {case.stdin} holds LF line ends alone (a CR is a "
                                          f"character of the input on one host and a line end on another)")
        if case.output_file is not None and not (folder / case.output_file[1]).is_file():
            self.refuse(case.path, 1, f"output-file expected names {case.output_file[1]!r}, which is not beside the test")

    @staticmethod
    def _outputs_by_prefix(outs: list[Path]) -> dict[str, list[Path]]:
        """A folder's `.out` files, sorted, under each part of their name that ends before a dot: a test's outputs are those under its id."""
        found: dict[str, list[Path]] = {}
        for p in outs:
            name = os.path.normcase(p.name)
            for i in (i for i, ch in enumerate(name) if ch == "."):
                found.setdefault(name[:i], []).append(p)
        return found

    def _outputs(self, case: Case, by_prefix: dict[str, list[Path]]) -> None:
        """The expected-output files `<id>[.<edition>][.<item>=<value>...].out` (§3.1, §3.3)."""
        for out in by_prefix.get(os.path.normcase(case.test_id), ()):
            parts = out.name[len(case.test_id):-len(".out")]
            if not out.name.endswith(".out") or not (parts == "" or parts.startswith(".")):
                continue
            parts_list = [p for p in parts.split(".") if p] if parts else []
            edition = None
            if parts_list and parts_list[0] in self.inputs.editions:
                edition = parts_list.pop(0)
            assignment = []
            bad = False
            for p in parts_list:
                m = OUTPUT_PART.match(p)
                if not m:
                    self.refuse(out, 1, f"an expected output is <id>[.<edition>]"
                                                               f"[.<item>=<value>].out; {p!r} is neither")
                    bad = True
                    break
                assignment.append((int(m.group("item")), m.group("value")))
            if not bad:
                case.outputs[(edition, tuple(sorted(assignment)))] = out


# ── the refusals that read more than one test ────────────────────────────────────────────────────────────────────────

def check_cases(reader: Reader) -> None:
    """Every refusal of §4 that relates a test to the inventory, the registry, its control or the other tests."""
    inputs = reader.inputs
    by_id: dict[str, Case] = {}
    for case in reader.cases:
        if case.test_id in by_id:
            reader.refuse(case.path, 1, f"id {case.test_id!r} is also {by_id[case.test_id].path} (ids are unique "
                                        f"across both trees)")
        else:
            by_id[case.test_id] = case
    baseline_used: set[str] = set()
    marked_controls = {c.control for c in reader.cases if c.flag is not None}
    for case in reader.cases:
        rel = case.path
        has_diagnostic = case.test_id in inputs.diagnostics
        if not case.accept and case.flag is None and not has_diagnostic:
            reader.refuse(rel, 1, "the test is neither accepted nor flagged anywhere, and wiseowl/diagnostics/ "
                                  "has no file for it")
        if case.flag is not None and set(case.flag.refused_at) & set(case.accept):
            both = sorted(set(case.flag.refused_at) & set(case.accept), key=inputs.editions.index)
            reader.refuse(rel, 1, f"accepted and flagged at {', '.join(both)}")
        # A test that executes an ACCEPT reading standard input, runs with it closed (no `stdin`) and names a rule that
        # states the transfer of data from that device would pin the end-of-input determination (DOC-A.1-5: spaces,
        # which the standard does not state) and claim a transfer rule (kb/Work PB5755).
        if case.accept and case.stdin is None and case.device_accept_at is not None:
            for rule in case.rules:
                if rule in inputs.rows and inputs.device_accept_rule(rule):
                    path, line = case.device_accept_at
                    reader.refuse(rel, 1, f"rules names {rule}, a rule of the transfer of data from the input device, "
                                          f"and the program executes an ACCEPT reading standard input ({path}:{line}) "
                                          f"with no `stdin` declared: it would read end of input, which no rule of the "
                                          f"transfer states (§3.1 `stdin`)")
        # Rules: known, filed under this clause, present at each edition the test is judged at.
        for rule in case.rules:
            if (id_error := inputs.schema.rule_id_error(rule)) is not None:
                reader.refuse(rel, 1, f"rules: {id_error}")
            elif rule not in inputs.rows:
                reader.refuse(rel, 1, f"rules names {rule}, which the traceability inventory does not have")
        known = [r for r in case.rules if r in inputs.rows]
        if case.folder != UNASSIGNED:
            if not case.rules:
                reader.refuse(rel, 1, f"a test with no rules belongs in {UNASSIGNED}/ (§4, §6 step 1)")
            m = CLAUSE_FOLDER.match(case.folder)
            year = int(m.group("year")) if m and m.group("year") else None
            if m and known and not any(inputs.folder_year(r) == year and inventory_schema.section_matches(
                    m.group("clause"), inputs.rows[r]["section"]) for r in known):
                where = f"{m.group('clause')} of {year}" if year else m.group("clause")
                reader.refuse(rel, 1, f"filed under clause {where}, which none of its rules belongs to (move it to the "
                                      f"clause of its rules; an older edition's rule to its own clause, `<clause>@<year>`)")
        refused_at = inputs.diagnostics.get(case.test_id, {}).get("refuse-at", ())
        for e, r in inputs.absent_at(known, case.accept, partly=case.folder == UNASSIGNED, refused=refused_at):
            reader.refuse(rel, 1, f"accepted at {e}, where {r} does not exist (its band is {','.join(inputs.band(r))})")
        # The construct registry: f(case, V) of VERSION_TEST_MATRIX_DESIGN.md §2.
        # The facilities it stands on (§3.5): the construct rows it declares and the facility of each rule it witnesses.
        for problem in placement.refusals(case.accept, case.constructs, known, inputs.rows, inputs.facilities):
            reader.refuse(rel, 1, problem)
        # The edge between the older edition and the next: a test accepted on both sides stands on rules whose content is the same
        # there, or carries the per-edition output the variant needs (section 3.5).
        edge = inputs.edge_register
        if edge.items and {edge.older, edge.newer} <= set(case.accept):
            changes = inputs.schema.variants["changes"]
            found = placement.standing_of(case, inputs, edge)
            across = placement.across(case, found, edge, changes)
            if across and case.test_id in inputs.variant_baseline:
                baseline_used.add(case.test_id)
            for problem in [] if case.test_id in inputs.variant_baseline else across:
                reader.refuse(rel, 1, problem)
        if edge.items and edge.older in case.accept:
            for problem in placement.twin_misses(case, placement.standing_of(case, inputs, edge), by_id, SUITE, edge.older, edge.newer):
                reader.refuse(rel, 1, problem)
        windows = {c: list(inputs.facilities.window(placement.declared(c)).editions)
                   for c in case.constructs if placement.declared(c) in inputs.facilities}
        _check_band_against_constructs(reader, case, known, windows)
        check_editions(reader, case)
        if case.flag is not None:
            _check_flag(reader, case, known, windows, by_id)
        else:
            if case.control is not None:
                reader.refuse(rel, 1, "control names the accepted twin of a FLAGGED test; this test is not flagged")
            if case.marks and case.test_id not in marked_controls:
                reader.refuse(*case.marks[0], "a marked line `<<` in a test that is not flagged and is the control of no "
                                                         "flagged test (§3.2)")
        # The optional and processor-dependent elements (§3.1 `requires`, requires.py).
        placed = sorted({*case.accept, *(case.flag.at if case.flag is not None else ())}, key=int)
        for name in case.requires:
            if name not in inputs.requirable:
                reader.refuse(rel, 1, f"requires names {name!r}, not an Annex A.4 module `A.4.<n>` or an Annex A.3 "
                                      f"element `A.3-<n>` of the standard, nor a construct row whose `optionalIn` "
                                      f"records the editions where its element is optional, nor a form of an implementor-defined "
                                      f"item that a test may assume ({', '.join(requires.ASSUMED)})")
            elif placed and not any(requires.applies(name, e, inputs.optional) for e in placed):
                reader.refuse(rel, 1, f"requires names {name!r}, an element optional or processor-dependent at none of the "
                                      f"test's editions ({', '.join(placed)}): a compiler has no choice to decline it there")
        if case.tree == "cases" and (missing := requires.omitted(case, inputs.optional)):
            reader.refuse(rel, 1, f"the program uses {', '.join(missing)}, optional, processor-dependent or (`A.1-<n>`) "
                                  f"the implementor's to define at an edition of the test, and requires does not name {'it' if len(missing) == 1 else 'them'}: a compiler "
                                  f"that does not claim the element would fail the test (harness/requires.py --apply writes "
                                  f"the names)")
        _check_outputs(reader, case)
    for test_id in sorted(inputs.variant_baseline - baseline_used):
        reader.refuse(placement.BASELINE.relative_to(SUITE).as_posix(), 1,
                      f"{test_id!r} is in the baseline of tests placed across a variant but no longer is one (it is not "
                      f"accepted on both sides of the edge, no variant reaches its rules, or it holds the per-edition output): "
                      f"remove it")
    for case, problem in requires.detection_problems(reader.cases, inputs.not_detected):
        reader.refuse((case.path if case is not None else requires.NOT_DETECTED.relative_to(SUITE)).as_posix(), 1, problem)
    for case in reader.cases:
        for path, line, message in case.written_out if case.test_id not in inputs.names_baseline else ():
            reader.refuse(path, line, message)
    for test_id in sorted(inputs.names_baseline - {c.test_id for c in reader.cases if c.written_out}):
        reader.refuse(NAMES_BASELINE_PATH.relative_to(SUITE).as_posix(), 1,
                      f"{test_id!r} is in the baseline of cleared tests that write out a locale or an ordering table, but no "
                      f"longer is one: remove it")
    _check_store_witnesses(reader)
    # wiseowl/diagnostics/ (§9): one file per refused test.
    for test_id, entry in inputs.diagnostics.items():
        where = sidecar_path(DIAGNOSTICS_DIR, test_id)
        case = by_id.get(test_id)
        if case is None:
            reader.refuse(where, 1, f"an entry for {test_id!r}, which is no test")
            continue
        expect = entry.get("expect") if isinstance(entry, dict) else None
        shape = isinstance(entry, dict) and set(entry) <= {"refuse-at", "warn-at", "expect"}
        lists = {key: entry.get(key) for key in ("refuse-at", "warn-at")} if shape else {}
        # A code or a text of a message holds a word or a number; a mark that stands for one still to be written holds neither.
        if (not shape or not isinstance(expect, str) or not re.search(r"\w", expect) or not any(lists.values())
                or any(v is not None and (not isinstance(v, list) or not v) for v in lists.values())):
            reader.refuse(where, 1, f"{test_id}: an entry is {{\"refuse-at\": [<editions>], \"warn-at\": [<editions>], "
                                    f"\"expect\": \"<code or text>\"}}, with one of the two lists or both")
            continue
        spelled: dict[str, list[str]] = {}
        try:
            for key, at in lists.items():
                if at is not None:
                    spelled[key] = inputs.schema.split(inputs.schema.spell_editions(at), inputs.schema.editions_sep)
        except ValueError as e:
            reader.refuse(where, 1, f"{test_id}: {key}: {e}")
            continue
        if overlap := sorted((e for e in set(spelled.get("refuse-at", ())) & set(case.accept)
                              if not _unclaimed(case, e, inputs)), key=inputs.editions.index):
            reader.refuse(where, 1, f"{test_id}: WiseOwl refuses it at {', '.join(overlap)}, where the test must be "
                                    f"accepted")
        # A warning is the compiler's report on a program it COMPILES: at an edition the test is accepted at, or at one
        # it is flagged at (a flagged test's judge is a diagnostic at its marked line, a warning or an error, §3.2),
        # never where WiseOwl refuses it (kb/Work PB5461).
        compiled = set(case.accept) | set(case.flag.at if case.flag else ())
        if stray := sorted(set(spelled.get("warn-at", ())) - compiled, key=inputs.editions.index):
            reader.refuse(where, 1, f"{test_id}: WiseOwl warns at {', '.join(stray)}, where the test is neither "
                                    f"accepted nor flagged")
        if both := sorted(set(spelled.get("warn-at", ())) & set(spelled.get("refuse-at", ())),
                          key=inputs.editions.index):
            reader.refuse(where, 1, f"{test_id}: WiseOwl both refuses and warns at {', '.join(both)}")
    # wiseowl/options/ (§4): WiseOwl's compile options, for WiseOwl's own tests only, one file per test or build step.
    for test_id, entry in inputs.options.items():
        where = sidecar_path(OPTIONS_DIR, test_id)
        case = by_id.get(test_id)
        if case is None and "/" in test_id:
            # `<id>/<step file>`: the options of one compilation step of a multi-unit test (§3.1 `build`).
            owner, _, step_file = test_id.partition("/")
            case = by_id.get(owner)
            units = {f for f, _ in case.build or () if f is not None} | {f for _, f in case.servers or ()} if case else set()
            if case is not None and step_file not in units:
                reader.refuse(where, 1, f"an entry for {test_id!r}: {owner} has no build step or server file {step_file!r}")
                continue
        if case is None:
            reader.refuse(where, 1, f"an entry for {test_id!r}, which is no test")
        elif case.tree != "wiseowl":
            reader.refuse(where, 1, f"{test_id}: a WiseOwl compile option for a test of cases/, which compiles under "
                                    f"each compiler's adapter alone")
        elif not isinstance(entry, dict) or not entry:
            reader.refuse(where, 1, f"{test_id}: an entry maps each option to its value")
        else:
            options = dict(WISEOWL_OPTIONS)
            if "/" in test_id:   # a build step's file
                options[STEP_EDITION_OPTION] = tuple(inputs.editions)
            for key, value in entry.items():
                if value not in options.get(key, ()):
                    reader.refuse(where, 1, f"{test_id}: {key}={value!r} is not a WiseOwl compile option ("
                                            + "; ".join(f"{k}: {', '.join(v)}" for k, v in options.items())
                                            + ")")


def _check_store_witnesses(reader: Reader) -> None:
    """A conformance-suite case the inventory names as a row's own witness (`conformance:<key>` in its `test-ref`) says
    so in its header (kb/Work PB6067): the case's `rules` hold the row, or, for an older edition's row KEPT into a rule
    of the next (`lineage.chained`), a rule the row is KEPT into (`next.to`, which the case cites because a case accepted
    at 2002 or later cannot cite an older edition's rule, `check_cases`). `rules` and the store are two statements of
    one fact: left to differ, a lineage read that asks "does this witness cite its row" is answered by whichever it
    reads. An older row with a verdict of its own (not chained) is witnessed by a case at its own edition that cites
    the 2023 rules it is read against, so the older row is no part of that case's `rules`.
    A case that `check_cases` forbids to cite any of them (it is accepted at an edition outside the band of each: the
    rule's introduction gate, or a rule whose row has not been widened down to the case's edition) is exempt: the
    store names it, and its `rules` cannot.
    """
    inputs = reader.inputs
    by_key = {_posix(c.path).removesuffix(".cob"): c for c in reader.cases}
    for rid, row in inputs.rows.items():
        if rid in inputs.older and not lineage.chained(row, inputs.schema):
            continue
        refs = inputs.schema.split(row.get("test-ref", "") or "", inputs.schema.test_ref_sep)
        cites = {rid, *((row.get("next") or {}).get("to") or ())}
        for ref in refs:
            form, _, key = ref.partition(":")
            case = by_key.get(key.strip()) if form.strip() == lineage.SUITE_FORM else None
            if case is None or cites & set(case.rules):
                continue
            if not any(all(e in inputs.band(c) for e in case.accept) for c in cites if c in inputs.rows):
                continue
            reader.refuse(case.path, 1, f"the inventory names this test as a witness of {rid} (its test-ref), and "
                                        f"`rules` does not cite {' or '.join(sorted(cites))} (kb/Work PB6067)")


def format_defined_at(source_format: str, edition: str, order: list[str]) -> bool:
    """Does `edition` define the reference format `source_format`? Fixed form at every edition; free form from
    FIRST_FREE_FORM on (§2023:6.4). THE one statement of the fact: `check_editions` refuses a `cases/` test placed where
    its format is not defined, and the traceability inventory's evidence rule counts no case as a witness there
    (scripts/spec/lineage_reads.py `format_problem`, kb/Work PB5754)."""
    return source_format != "free" or order.index(edition) >= order.index(FIRST_FREE_FORM)


def source_format_of(header: Header) -> str:
    """The form a case's text begins in as its header states it (`source-format`, one of SOURCE_FORMATS, `default` being fixed form), else the form its
    metadata block is written in: the value `Reader.read_case` gives `Case.source_format` (it refuses the header that
    needs the fallback), and the one a reader of a single case's header takes."""
    declared = header.fields.get("source-format")
    if declared == config.DEFAULT_FORMAT:
        return "fixed"
    return declared if isinstance(declared, str) and declared in SOURCE_FORMATS else header.source_format_seen


def check_editions(reader: Reader, case: Case) -> None:
    """The refusals that depend only on the editions a test is placed at and on what its text was read to hold
    (`Case.observes_at`, `Case.format_line`), so a band widened in memory (lineage_reads.Witnesses.entries) is refused
    exactly where the tree's would be (kb/Work PB5730: 33 free-form cases were proven at 85 without this)."""
    order = reader.inputs.editions
    if case.observes_at is not None:
        early = [e for e in case.accept if order.index(e) < order.index(FIRST_RUN_TIME)]
        if early:
            reader.refuse(case.observes_at[0], case.observes_at[1],
                          f"a run-time expectation (it observes an exception condition) accepted at "
                          f"{', '.join(early)}: run-time violations are judged only from {FIRST_RUN_TIME} on (§3.2)")
    # Free form before it existed. A WiseOwl test may use it at 85: `--source-format free` at every edition is
    # WiseOwl's extension (docs/CONFORMANCE.md §7, DOC-A.1-158), and its own regression tests exercise it.
    if case.tree != "wiseowl":
        early = sorted({e for e in case.accept + (case.flag.at if case.flag else ())
                        if not format_defined_at(case.source_format, e, order)}, key=order.index)
        if early:
            reader.refuse(case.path, case.format_line, f"free form at {', '.join(early)}: the free-form "
                                                       f"reference format is a {FIRST_FREE_FORM} feature")


def _check_band_against_constructs(reader: Reader, case: Case, known: list[str],
                                   windows: dict[str, list[str]]) -> None:
    """A rule's band does not begin after the construct its witness is written in, unless the row says why.

    A test names, in `constructs`, the registry rows its program uses (§3.1), and in `rules` the rows it witnesses:
    the program is the construct's use, so the rule it witnesses exists at the construct's introduction (kb/Work PB870:
    START FIRST/LAST on a RELATIVE file was dated 2014 and its INDEXED and SEQUENTIAL twins 2002, one registry row
    for all three). A band that begins later than EVERY construct the test names is a conservative guess nothing had
    contradicted, or a rule that really arrived later than its construct; the row's `notes` name the construct when
    it is the second, which is the stated difference this check accepts. An older edition's rule dates nothing: its band is
    its own edition, whichever edition introduced what it says.
    """
    inputs = reader.inputs
    if not windows:
        return
    latest = placement.introduced(windows, inputs.facilities)
    for r in known:
        if r in inputs.older:
            continue
        band = inputs.band(r)
        if not band or int(band[0]) <= latest:
            continue
        notes = inputs.rows[r].get("notes", "")
        if any(c in notes for c in windows):
            continue
        reader.refuse(case.path, 1, f"{r} begins at {band[0]} (its band is {','.join(inputs.band(r))}), after the "
                                    f"introduction ({latest}) of the construct this test is written in "
                                    f"({', '.join(sorted(windows))}): widen the band to the construct's, or, if the rule "
                                    f"arrived later than the construct, name the construct in the row's notes and say "
                                    f"why (kb/Work PB870)")


def _check_flag(reader: Reader, case: Case, known: list[str], windows: dict[str, list[str]],
                by_id: dict[str, Case]) -> None:
    inputs = reader.inputs
    flag = case.flag
    assert flag is not None
    rel = case.path
    # §3.2: syntax rules and general formats carry flag: syntax; a general, argument or returned-value rule needs its justification.
    if flag.kind == "syntax":
        for r in known:
            kind = inputs.rows[r].get("kind")
            if kind in JUSTIFIED_KINDS and not flag.why:
                reader.refuse(rel, 1, f"flag syntax witnessing the {JUSTIFIED_KINDS[kind]} {r}: state why its violation is "
                                      f"syntactically detectable (`why`, §3.2)")
            elif kind not in SYNTAX_RULE_KINDS and kind not in JUSTIFIED_KINDS:
                reader.refuse(rel, 1, f"flag syntax witnessing {r}: only syntax rules and general formats, and general, argument and "
                                      f"returned-value rules with their `why`, are syntax violations (§3.2)")
    # Each edition it is flagged at: inside the band of its rules (`Inputs.absent_at`), or outside a construct's window (the
    # construct does not exist there, so using it is the violation: f(case, V) = REJECT).
    for e, r in inputs.absent_at(known, [e for e in flag.at if all(e in w for w in windows.values())]):
        reader.refuse(rel, 1, f"flagged at {e}, where {r} does not exist (its band is "
                              f"{','.join(inputs.band(r))}) and none of its constructs is absent")
    # Every flagged test has a control, accepted at every edition it is flagged at (§3.2, §9).
    if case.control is None:
        reader.refuse(rel, 1, "a flagged test names its control, the same program with the violation removed (§3.2)")
        return
    control = by_id.get(case.control)
    if control is None:
        reader.refuse(rel, 1, f"control {case.control!r} is no test")
        return
    if control.flag is not None and set(control.flag.at) & set(flag.at):
        reader.refuse(rel, 1, f"control {case.control} is itself flagged")
    missing = [e for e in flag.at if e not in control.accept]
    if missing:
        reader.refuse(rel, 1, f"control {case.control} is not accepted at {', '.join(missing)}, where this test is "
                              f"flagged (§9)")
    if flag.kind in ACCEPTED_KINDS:
        if refused := [e for e in flag.at if e not in case.accept]:
            reader.refuse(rel, 1, f"flag {flag.kind} at {', '.join(refused)}, where the test is not accepted: the mechanism "
                                  f"flags legal text (§3.2)")
        if "85" in flag.at and flag.kind != "obsolete":
            reader.refuse(rel, 1, f"flag {flag.kind} at 85, whose text has no such mechanism (§3.2)")
        if flag.kind == "repository" and not (case.compilations and case.compilations[-1][2]):
            reader.refuse(rel, 1, "flag repository on a test whose own compilation does not ask for the check (`compilations`, §3.1)")
        if not control.marks:
            reader.refuse(rel, 1, f"control {case.control} marks no line: the control of a `{flag.kind}` test marks the place at "
                                  f"which it draws no flag (§3.2)")
    _check_site(reader, case, control)
    if case.in_suite and not control.in_suite:
        reader.refuse(rel, 1, f"control {case.control} is not a cleared suite test, so the suites would carry this "
                              f"flagged test without its control")


def _check_site(reader: Reader, case: Case, control: Case) -> None:
    """The site of a flagged test, one line or the entries that disagree, and the place its control marks (§3.2)."""
    flag = case.flag
    assert flag is not None
    marks = len(case.marks)
    if marks > 1 and (flag.conflict is None or flag.kind != "syntax"):
        reader.refuse(case.path, 1, f"it marks {marks} lines: a site is one line, or, in a `syntax` test whose rule is "
                                    f"about entries that disagree, each of those entries, which `flag` names in `conflict` (§3.2)")
    elif flag.conflict is not None and (marks < 2 or case.marked_entries != marks):
        reader.refuse(case.path, 1, f"flag states a conflict, whose entries are each marked at one line; {marks} "
                                    f"line(s) are marked, of {case.marked_entries} entries (§3.2)")
    if flag.unclosed is not None and (marks != 1 or flag.kind != "syntax" or not control.marks):
        reader.refuse(case.path, 1, "flag states an unclosed construct: a `syntax` test marks the one line where it opens, and its control the "
                                    "same place, because what a compiler reports of the control from there on is no flag of the test (§3.2)")
    if not control.marks:
        return
    if len(control.marks) != marks:
        reader.refuse(case.path, 1, f"it marks {marks} line(s) and its control {case.control} "
                                    f"{len(control.marks)}: a control marks the place its test marks (§3.2)")
    if flag.kind in config.ELEMENT_KINDS:
        for e in flag.at:
            held, there = case.marked_elements.get(e, []), control.marked_elements.get(e, [])
            if len(held) != 1 or not held[0].startswith(flag.kind) or there:
                reader.refuse(case.path, 1, f"flag {flag.kind} at {e}, where its marked place holds {', '.join(held) or 'no element'} and "
                                            f"that of its control {case.control} {', '.join(there) or 'none'}: the place holds one "
                                            f"{flag.kind} element of the edition's list, and the control's none (§3.2)")
    if flag.kind in ACCEPTED_KINDS:
        return   # the text that is flagged can be what its control lacks
    for e in flag.at:
        held, there = set(case.marked_elements.get(e, ())), set(control.marked_elements.get(e, ()))
        if held != there:
            reader.refuse(case.path, 1, f"at {e} the marked place holds {', '.join(sorted(held)) or 'no archaic or obsolete element'} and "
                                        f"that of its control {case.control} {', '.join(sorted(there)) or 'none'}: what a compiler reports "
                                        f"of the element must be drawn by both (§3.2)")


def undecided_sites(cases: Iterable[Case]) -> list[tuple[Case, dict[str, list[str]]]]:
    """The flagged tests that a compiler can pass by reporting an archaic or obsolete element and nothing of the violation: at an
    edition of the flag their marked place holds such an element, and their control marks none (§3.2). Edition -> the elements."""
    cases = list(cases)
    by_id = {c.test_id: c for c in cases}
    out = []
    for c in cases:
        if c.flag is None or c.flag.kind in ACCEPTED_KINDS or c.control not in by_id or by_id[c.control].marks:
            continue
        if at := {e: c.marked_elements[e] for e in c.flag.at if e in c.marked_elements}:
            out.append((c, at))
    return out


def _check_outputs(reader: Reader, case: Case) -> None:
    """One expected output for each accepted edition and each value of its A.1 items; no output no edition uses."""
    inputs = reader.inputs
    rel = case.path
    values = []
    for item in case.implementor_defined:
        if item not in inputs.implementor_defined:
            reader.refuse(rel, 1, f"implementor-defined names A.1 item {item}, whose values implementor-defined.json "
                                  f"does not enumerate: a test of an item whose values the standard does not "
                                  f"enumerate is WiseOwl-only (§3.3)")
            return
        values.append([(item, v) for v in inputs.implementor_defined[item]])
    used: set[Path] = set()
    for e in case.accept:
        for combo in itertools.product(*values):
            key = tuple(sorted(combo))
            path = case.outputs.get((e, key)) or case.outputs.get((None, key))
            if path is None:
                named = "".join(f".{i}={v}" for i, v in key)
                reader.refuse(rel, 1, f"accepted at {e} with no expected output {case.test_id}{named}.out or "
                                      f"{case.test_id}.{e}{named}.out")
            else:
                used.add(path)
    for path in sorted(set(case.outputs.values()) - used):
        reader.refuse(path, 1, "an expected output no accepted edition (or A.1 value) of its test uses")


# ── the manifests and the report ─────────────────────────────────────────────────────────────────────────────────────

def _posix(p: Path) -> str:
    return p.as_posix()


def applicability(case: Case, edition: str, inputs: Inputs) -> dict[str, Any]:
    """The part of a test's manifest entry a profile is asked about (`config.Profile.declines`): the elements it requires that
    are optional or processor-dependent at the edition, its words the standard does not reserve there, and, for a test that
    writes one in its program or its declared files or asks for its locale, the placeholders that stand for the implementor's names
    (§3.3); and whether it is a flagged test there,
    which a run also finds NOT APPLICABLE where the compiler does not compile its control (§3.2)."""
    reserved = inputs.reserved.get(edition, frozenset())
    names = implementor_names.used(case.words | {n for _, *held in case.placeholders_in.values() for n in held}
                                   | set((case.default_locales or {}).values()))
    return {"id": case.test_id, "flagged": case.flag is not None and edition in case.flag.at,
            "requires": [n for n in case.requires if requires.applies(n, edition, inputs.optional)],
            "words": sorted((case.words - reserved - inputs.keywords) | (case.defined - reserved)),
            **({"implementor-names": names} if names else {}),
            **({"default-locales": case.default_locales} if case.default_locales else {}),
            **several(case)}


def several(case: Case) -> dict[str, Any]:
    """The `compilations` of a test's entry (§3.1), or nothing for a test that is one compilation."""
    if case.compilations is None:
        return {}
    return {"compilations": [{"file": None if f is None else _posix(case.path.parent / f), "update": update, "check": check}
                             for f, update, check in case.compilations]}


def _unclaimed(case: Case, edition: str, inputs: Inputs) -> bool:
    """Does the test need an element at the edition that WiseOwl's profile does not claim, so that the edition lets WiseOwl refuse it?"""
    return any(requires.applies(n, edition, inputs.optional) and not inputs.claimed(n) for n in case.requires)


def staging(case: Case) -> dict[str, Any]:
    """What a runner needs beyond the names of a test's files to stage and compile it, each only where it is not what every test has:
    `format-option` is false for a text whose reference format the compiler is not told (§3.1), and `placeholders-in` maps each
    declared file that holds a placeholder to how it is read (§3.3)."""
    held = {_posix(case.path.parent / name): form for name, (form, *_) in case.placeholders_in.items()}
    return {**({} if case.format_stated else {"format-option": False}), **({"placeholders-in": held} if held else {})}


def entry_for(case: Case, edition: str, inputs: Inputs) -> dict[str, Any]:
    """A test's manifest entry at one edition: what a runner needs, and nothing it would have to re-derive."""
    asked = applicability(case, edition, inputs)
    entry: dict[str, Any] = {
        "id": case.test_id, "clause": case.folder, "source": _posix(case.path), "source-format": case.source_format,
        "rules": list(case.rules), "files": [_posix(case.path.parent / f) for f in case.files],
        "requires": asked["requires"], "words": asked["words"],
    }
    entry.update(staging(case))
    entry.update({key: asked[key] for key in ("implementor-names", "default-locales", "compilations") if key in asked})
    if case.build is not None:
        folder = case.path.parent
        entry["build"] = [{"file": None if f is None else _posix(folder / f), "output": out,
                           "options": {} if f is None else dict(inputs.options.get(f"{case.test_id}/{f}", {}))}
                          for f, out in case.build]
    if case.servers is not None:
        folder = case.path.parent
        entry["servers"] = [{"name": name, "file": _posix(folder / f), "output": Path(f).stem,
                             "options": dict(inputs.options.get(f"{case.test_id}/{f}", {}))} for name, f in case.servers]
    if edition in case.accept:
        expected = {}
        values = [[(i, v) for v in inputs.implementor_defined[i]] for i in case.implementor_defined]
        for combo in itertools.product(*values):
            key = tuple(sorted(combo))
            path = case.outputs.get((edition, key)) or case.outputs[(None, key)]
            expected[".".join(f"{i}={v}" for i, v in key)] = _posix(path)
        entry.update({"expect": "accept", "implementor-defined": list(case.implementor_defined),
                      "expected-output": expected, "comparison": case.comparison})
        # What a runner feeds and reads back beyond the standard output (§3.1): present only for a test that declares it,
        # so every other entry keeps its shape.
        folder = case.path.parent
        if case.stdin is not None:
            entry["stdin"] = _posix(folder / case.stdin)
        if case.environment is not None:
            entry["environment"] = dict(case.environment)
        if case.output_file is not None:
            entry["output-file"] = {"name": case.output_file[0], "expected": _posix(folder / case.output_file[1])}
        if case.termination is not None:
            entry["termination"] = case.termination
    else:
        entry["expect"] = "flag"
    if case.flag is not None and edition in case.flag.at:
        entry.update({"flag": case.flag.kind, "control": case.control})
        if case.flag.unclosed is not None:
            entry["unclosed"] = True
    if case.marks:   # a flagged test's site, and the same place in its control
        entry["lines"] = sorted({*case.marked_lines, *case.copied_at.get("", ())})
        if case.library_marks:
            entry["library-lines"] = {name: sorted({*case.library_marks.get(name, ()), *case.copied_at.get(name, ())})
                                      for name in case.files if name in case.library_marks or name in case.copied_at}
    return entry


def manifests(cases: list[Case], inputs: Inputs,
              failures: dict[str, dict[str, dict[str, str]]] | None = None) -> dict[str, dict[str, Any]]:
    """`{manifest name -> content}`: one per edition, and the wiseowl manifest (§4). `failures` is WiseOwl's recorded failures
    (`measurements.recorded_failures`): the wiseowl manifest's entry of a recorded test carries its record as `recorded-failure`,
    which the runner judges as an expected failure (§5)."""
    out: dict[str, dict[str, Any]] = {}
    ordered = sorted(cases, key=lambda c: c.test_id)
    for e in inputs.editions:
        tests = [entry_for(c, e, inputs) for c in ordered
                 if c.cleared_at(e) and (e in c.accept or (c.flag is not None and e in c.flag.at))]
        out[e] = {"edition": e, "generator": "conformance-suite/harness/generate.py", "tests": tests}
    wiseowl: dict[str, Any] = {"generator": "conformance-suite/harness/generate.py", "editions": {}, "diagnostics": {}}
    def warned(case: Case, edition: str) -> dict[str, str]:
        """`warns`: the diagnostic WiseOwl reports as a WARNING on a program it compiles at this edition (its
        `wiseowl/diagnostics/` entry's `warn-at`), which the runner requires beside the test's own verdict."""
        entry = inputs.diagnostics.get(case.test_id, {})
        spelled = inputs.schema.split(inputs.schema.spell_editions(entry.get("warn-at", [])), inputs.schema.editions_sep)
        return {"warns": entry["expect"]} if edition in spelled else {}

    for e in inputs.editions:
        wiseowl["editions"][e] = [
            {**entry_for(c, e, inputs), "tree": c.tree, "portable": c.portable, "in-suite": c.cleared_at(e),
             "options": dict(inputs.options.get(c.test_id, {})), **warned(c, e),
             **({"recorded-failure": rec} if (rec := (failures or {}).get(e, {}).get(c.test_id)) else {})}
            for c in ordered if e in c.accept or (c.flag is not None and e in c.flag.at)]
    by_id = {c.test_id: c for c in cases}
    for test_id in sorted(inputs.diagnostics):
        entry = inputs.diagnostics[test_id]
        if "refuse-at" not in entry:
            continue   # a warning alone is no refusal: it is carried on the test's own entry above
        case = by_id[test_id]
        # What a runner needs to compile the refused program as the suite compiles it: its source, its reference
        # format and its declared files (a copybook it COPYs), never a re-read of its header.
        # A refusal of a test of several compilations is its own source's: the units before it are compiled first.
        wiseowl["diagnostics"][test_id] = {"source": _posix(case.path), "source-format": case.source_format, **staging(case), **several(case),
                                           "files": [_posix(case.path.parent / f) for f in case.files],
                                           "options": dict(inputs.options.get(test_id, {})),
                                           "refuse-at": list(entry["refuse-at"]), "expect": entry["expect"]}
    out["wiseowl"] = wiseowl
    return out


# ── inputs from the repository ───────────────────────────────────────────────────────────────────────────────────────

def optional_constructs(root: Path = REPO) -> dict[str, frozenset[str]]:
    """Construct id -> the editions (`85`, `2002`, ...) where its element is optional or processor-dependent: the rows of the
    construct store that carry `optionalIn`, the years where the edition's own text says so (the communication facility:
    one of the five optional modules of 1985, §1985:I.1.5.1, and "an optional element" of 2002, §2002:A p2).
    A test that needs such an element names the row in `requires`, and a profile that claims it names it in
    `constructs` (§3.1): a compiler that does not claim it gets NOT APPLICABLE there."""
    return {str(row["id"]): frozenset(str(y) for y in row["optionalIn"])
            for row in construct_store.read_rows(root) if row.get("optionalIn")}


def annex_names(spec_text: str) -> frozenset[str]:
    """`A.4.<n>` for each optional module heading of Annex A.4 (A.4.1 is its General) and `A.3-<n>` for each numbered
    processor-dependent element of A.3, read from the standard's transcription."""
    names = {f"A.4.{n}" for n in re.findall(r"(?m)^#### A\.4\.([0-9]+) ", spec_text) if n != "1"}
    a3 = re.search(r"(?ms)^### A\.3 .*?(?=^### A\.4 )", spec_text)
    if a3:
        names |= {f"A.3-{n}" for n in re.findall(r"(?m)^([0-9]+)\\\) ", a3.group(0))}
    return frozenset(names)


def sidecar_path(directory: Path, key: str) -> Path:
    """The file, relative to the suite, that holds `key`'s entry in the registry `directory` (`config.sidecar_name`)."""
    return (directory / config.sidecar_name(key)).relative_to(SUITE)


def expand_diagnostic_editions(diagnostics: dict[str, Any], schema: inventory_schema.Schema) -> list[Problem]:
    """Read each `wiseowl/diagnostics/` entry's `refuse-at` and `warn-at` through the one reader of a placement
    (`Schema.expand_editions`: a list, or `{"from": "<edition>"}`, §3.5), replacing a map by the editions it names in
    place, so every later reader of an entry (the checks, the manifests, the tools) sees a list. The problems are the
    entries whose map is not that form."""
    problems: list[Problem] = []
    for key, entry in diagnostics.items():
        if not isinstance(entry, dict):
            continue
        for field_name in ("refuse-at", "warn-at"):
            if isinstance(entry.get(field_name), dict):
                try:
                    entry[field_name] = schema.expand_editions(entry[field_name])
                except ValueError as e:
                    problems.append((str(sidecar_path(DIAGNOSTICS_DIR, key)), f"{field_name}: {e}"))
    return problems


def load_implementor_defined(path: Path, rows: dict[str, dict[str, Any]]) -> tuple[dict[int, tuple[str, ...]], list[Problem]]:
    """implementor-defined.json: the Annex A.1 items whose values the standard enumerates (§3.3), and its problems."""
    problems: list[Problem] = []
    raw = json.loads(path.read_text(encoding="utf-8")) if path.is_file() else {"items": {}}
    items: dict[int, tuple[str, ...]] = {}
    for key, entry in raw.get("items", {}).items():
        values = entry.get("values")
        if not key.isdigit():
            problems.append((path.name, f"item {key!r} is an Annex A.1 item number"))
            continue
        if not isinstance(values, list) or len(values) < 2 or len(set(values)) != len(values) or not all(
                isinstance(v, str) and re.match(r"^[a-z0-9]+(?:-[a-z0-9]+)*$", v) for v in values):
            problems.append((path.name, f"item {key} enumerates two or more distinct lower-case values"))
            continue
        row = entry.get("row")
        if row != f"DOC-A.1-{key}" or row not in rows:
            problems.append((path.name, f"item {key} names its inventory row DOC-A.1-{key}"))
            continue
        if not entry.get("citation"):
            problems.append((path.name, f"item {key} cites the rule that enumerates its values"))
            continue
        if rows[row].get("enumerates") != ",".join(values):   # the row field is the one home of the values (kb/Work PB4688)
            problems.append((path.name, f"item {key}: its inventory row {row} `enumerates` {rows[row].get('enumerates')!r}, "
                                        f"not {','.join(values)!r}"))
            continue
        items[int(key)] = tuple(values)
    return items, problems


#: The fields every implementor-only.json entry states; the question its refuter record must have attacked (`ruling`), and
#: the outcome that record must hold.
IMPLEMENTOR_ONLY_FIELDS = ("citation", "quote", "argument", "refuted")
IMPLEMENTOR_ONLY_RULING = "implementor-only"
#: The question attacked when the entry names a refusal test (`refusal`): the ACCEPTED form of the row is wholly the
#: implementor's, and the named programs, illegal under every choice, show what is left of the rule (kb/Work PB9010).
BESIDE_REFUSAL_RULING = "implementor-only-beside-refusal"
UPHELD = "UPHELD"
#: The document of a row that states no citation: only an older edition's rows carry one, the newest edition's rows are its own text's.
NEWEST_DOCUMENT = "§2023"


def load_implementor_only(path: Path, rows: dict[str, dict[str, Any]], root: Path = REPO) \
        -> tuple[dict[str, tuple[str, ...]], list[Problem]]:
    """The ruled rows of implementor-only.json, each with the ids of its refusal tests, and the problems. A ruled row is one whose every effect a program can show is the implementor's
    choice (DESIGN-conformance-suite.md section 6.1), at whichever held edition. An entry is refused unless its row is a row of a
    held edition; it states every field of IMPLEMENTOR_ONLY_FIELDS; its citation names the document the row's
    own citation names (`§1985:`, or `§1989:` for a row of the 1989 amendment; NEWEST_DOCUMENT for a row that states none), whose rule must hold its quote (checked
    by scripts/spec/audit_doc_citations.py's PAIRS arm, cite.py's ruling, in the gate); its `refuted` is a relative repository path inside conformance-suite/; and that file holds a record of the row that attacked
    this question (`ruling` IMPLEMENTOR_ONLY_RULING) and whose outcome is UPHELD: a ruling that no portable program can show
    the row stands only after an independent refuter tried to write one and failed. A record of another question (a
    derivation's refutation, an adjudication's) is no such record, though it names the row and says UPHELD. An entry with
    `refusal`, a list of ids of tests refused at the edition, answers another question, BESIDE_REFUSAL_RULING, and needs that
    question's record; obligations.py refuses it unless each of them names the row and is refused at the edition."""
    problems: list[Problem] = []
    inside = (root / SUITE.name).resolve()
    raw = json.loads(path.read_text(encoding="utf-8")) if path.is_file() else {"rows": {}}
    records: dict[str, dict[tuple[str, str], str]] = {}
    ruled: dict[str, tuple[str, ...]] = {}
    for rule_id, entry in raw.get("rows", {}).items():
        if rule_id.startswith("$"):
            continue
        if rule_id not in rows:
            problems.append((path.name, f"{rule_id} is no row of a held edition"))
            continue
        if missing := [f for f in IMPLEMENTOR_ONLY_FIELDS if not str(entry.get(f, "")).strip()]:
            problems.append((path.name, f"{rule_id} states no {', '.join(missing)}"))
            continue
        document = str(rows[rule_id].get("citation") or NEWEST_DOCUMENT).partition(":")[0]
        if not entry["citation"].startswith(f"{document}:"):
            problems.append((path.name, f"{rule_id}: its citation cites the row's own document, {document}:<clause>"))
            continue
        if "refusal" in entry and not (isinstance(entry["refusal"], list) and entry["refusal"]
                                       and all(isinstance(t, str) and t for t in entry["refusal"])):
            problems.append((path.name, f"{rule_id}: refusal is a list of one test id or more"))
            continue
        ref = entry["refuted"]
        file = (root / ref).resolve()
        if Path(ref).is_absolute() or not file.is_relative_to(inside):
            problems.append((path.name, f"{rule_id}: refuted {ref!r} is no relative repository path inside {SUITE.name}/"))
            continue
        if ref not in records:
            records[ref] = {} if not file.is_file() else {
                (rec["rule-id"], rec.get("ruling", "")): rec.get("outcome", "") for rec in
                (json.loads(line) for line in file.read_text(encoding="utf-8").splitlines() if line.strip())}
        question = BESIDE_REFUSAL_RULING if "refusal" in entry else IMPLEMENTOR_ONLY_RULING
        if records[ref].get((rule_id, question)) != UPHELD:
            problems.append((path.name, f"{rule_id}: {ref} holds no {UPHELD} record of it whose ruling is {question}"))
            continue
        ruled[rule_id] = tuple(entry.get("refusal", ()))
    return ruled, problems


CLOSED_DEPARTURE_FIELDS = ("decision", "document")
NON_SUPPORT_VERDICT = "DOCUMENTED-NON-SUPPORT"
#: A note id of the work register: the spelling of an entry's `decision`.
_NOTE_ID = re.compile(r"PB[0-9]+")


def load_closed_departures(path: Path, rows: dict[str, dict[str, Any]], root: Path = REPO) -> tuple[frozenset[str], list[Problem]]:
    """closed-departures.json: the DOCUMENTED-NON-SUPPORT rows whose departure a landed owner decision closes for good
    (kb/Work PB7229), and its problems. An entry names the row, the deciding note (`decision`, the id of a note of kb/Work)
    and the conformance document (`document`, a file under docs/conformance/) that states the departure; an entry whose row is
    not recorded DOCUMENTED-NON-SUPPORT, whose decision is no note id or whose document is missing, is refused: a departure that
    waits on work is never closed by an entry. That the note is a landed `kind: decision` is the register's own check
    (scripts/spec/work.py `closed_departure_problems`): the generator reads no kb/ file, which no generated target may read."""
    problems: list[Problem] = []
    raw = json.loads(path.read_text(encoding="utf-8")) if path.is_file() else {"rows": {}}
    closed: set[str] = set()
    for rule_id, entry in raw.get("rows", {}).items():
        if rule_id.startswith("$"):
            continue
        if rule_id not in rows:
            problems.append((path.name, f"{rule_id} is no row of a held edition"))
            continue
        if rows[rule_id].get("verdict") != NON_SUPPORT_VERDICT:
            problems.append((path.name, f"{rule_id} is not a {NON_SUPPORT_VERDICT} row, so no decision closes a departure of it"))
            continue
        if missing := [f for f in CLOSED_DEPARTURE_FIELDS if not str(entry.get(f, "")).strip()]:
            problems.append((path.name, f"{rule_id} states no {', '.join(missing)}"))
            continue
        if not _NOTE_ID.fullmatch(str(entry["decision"])):
            problems.append((path.name, f"{rule_id}: decision {entry['decision']!r} is no note id of kb/Work (PB<n>)"))
            continue
        doc = (root / entry["document"]).resolve()
        if Path(entry["document"]).is_absolute() or not doc.is_relative_to((root / "docs" / "conformance").resolve()) or not doc.is_file():
            problems.append((path.name, f"{rule_id}: document {entry['document']!r} is no file under docs/conformance/"))
            continue
        closed.add(rule_id)
    return frozenset(closed), problems


def reserved_words() -> dict[str, frozenset[str]]:
    """edition -> the words reserved-words.json records the standard reserving at that edition (its `r<edition>`)."""
    words = json.loads(RESERVED_WORDS_PATH.read_text(encoding="utf-8"))["words"]
    editions = inventory_schema.load_schema().editions
    return {e: frozenset(w["word"] for w in words if w.get(f"r{e}")) for e in editions}


#: §2023:8.10 is a table whose first column is the word; §2023:8.11 and §2023:8.12 are tables of words.
_KEYWORD_SECTIONS = (("8.10", "first cell"), ("8.11", "every cell"), ("8.12", "every cell"))
_KEYWORD = re.compile(r"^[A-Z][A-Z0-9]*(?:-[A-Z0-9]+)*$")


def standard_keywords(spec_text: str) -> frozenset[str]:
    """The standard's context-sensitive words (ISO 8.10), intrinsic function names (8.11) and compiler-directive
    words (8.12), read from its transcription."""
    words: set[str] = set()
    for number, shape in _KEYWORD_SECTIONS:
        section = re.search(rf"(?ms)^### {re.escape(number)} .*?(?=^### )", spec_text)
        if section is None:
            raise ValueError(f"specs/ISO_COBOL_2023.md has no section {number}")
        for line in section.group(0).splitlines()[1:]:
            cells = [c.strip().strip("*") for c in line.strip().strip("|").split("|")] if line.startswith("|") else []
            cells = cells[:1] if shape == "first cell" else cells
            words.update(c for c in cells if _KEYWORD.match(c))
    return frozenset(words)


def suite_ids(cases: list[Case], editions: list[str]) -> dict[str, set[str]]:
    """edition -> the ids of the tests its suite holds (what a baseline may name)."""
    return {e: {c.test_id for c in cases if c.cleared_at(e) and (e in c.accept or (c.flag is not None and e in c.flag.at))}
            for e in editions}


def repository_inputs() -> tuple[Inputs, list[Problem]]:
    schema = inventory_schema.load_schema()
    newest_rows = inventory_view.inventory()
    rows = {r["rule-id"]: r for r in newest_rows}
    older = {}
    #: each held edition's rows by id, per year: the next held edition's rows are the targets a chained (KEPT) row's derivation is judged against
    by_year: dict[int, dict[str, dict[str, Any]]] = {schema.newest.year: dict(rows)}
    for ed in schema.all_editions:
        if ed.held and not ed.newest:
            by_year[ed.year] = {}
            for r in inventory_view.inventory(ed.year, schema):
                rows[r["rule-id"]] = r
                by_year[ed.year][r["rule-id"]] = r
                older[r["rule-id"]] = ed
    a1, problems = load_implementor_defined(IMPLEMENTOR_DEFINED_PATH, rows)
    implementor_only, bad_implementor_only = load_implementor_only(IMPLEMENTOR_ONLY_PATH, rows)
    problems += bad_implementor_only
    departure_closed, bad_closed = load_closed_departures(CLOSED_DEPARTURES_PATH, rows)
    problems += bad_closed
    diagnostics, bad_diagnostics = config.load_sidecars(DIAGNOSTICS_DIR, SUITE)
    bad_diagnostics += expand_diagnostic_editions(diagnostics, schema)
    wiseowl_profile, _ = config.load_profile(SUITE / "profiles" / "wiseowl.json")   # its problems are reported with the other profiles', below
    options, bad_options = config.load_sidecars(OPTIONS_DIR, SUITE)
    problems += bad_diagnostics + bad_options
    measured, bad_measured = completeness.load_measured(SUITE / completeness.MEASURED_SCOPE, set(rows))
    problems += bad_measured
    catalog_text: dict[str, dict[str, str]] = {}

    def device_accept_rule(rule_id: str) -> bool:
        """An ACCEPT statement's general rule whose text speaks of its device and not of a screen: the rules of the
        transfer of data from the input device (§1985:VI.6.5.4 GR1-GR5, §2023:14.9.1.4 GR1-GR5), read from the rule
        catalog of the edition that states the rule (an input of the target, like the inventory view's), so a rule the
        next edition adds is covered with no list to edit."""
        row = rows[rule_id]
        if row.get("kind") != "GR" or "ACCEPT STATEMENT" not in str(row.get("subject", "")).upper():
            return False
        catalog = (older[rule_id] if rule_id in older else schema.newest).catalog
        if catalog not in catalog_text:
            catalog_text[catalog] = {r["id"]: r["text"] for r in
                                     json.loads((REPO / catalog).read_text(encoding="utf-8"))["rules"]}
        text = catalog_text[catalog].get(rule_id, "").lower()
        return bool(re.search(r"\bdevice\b", text)) and "screen" not in text

    def derived(row: dict[str, Any]) -> bool:
        """Does the row's derivation stand? A row of an older held edition is judged by the one predicate of its lineage
        (`lineage.own_derivation_stands`): a chained (KEPT) row has no verdict of its own, so its derivation stands when its
        chain is closed at the next held edition (kb/Work PB5822); the newest edition's rows are judged on their own verdict."""
        ed = older.get(row["rule-id"])
        if ed is None:
            return schema.derivation_stands(row)
        return lineage.own_derivation_stands(row, ed, schema, by_year[ed.next_held])

    edge = placement.variants.load("85|2002", schema)
    spec = SPEC_PATH.read_text(encoding="utf-8")
    optional = optional_constructs()
    inputs = Inputs(
        schema=schema, rows=rows, facilities=facility.Registry.from_repository(schema.editions),
        requirable=annex_names(spec) | frozenset(requires.ASSUMED) | frozenset(optional), optional=optional,
        implementor_defined=a1, diagnostics=diagnostics, claimed=wiseowl_profile.claims if wiseowl_profile else lambda name: True,
        determined=schema.determined, derived=derived, reserved=reserved_words(), keywords=standard_keywords(spec),
        options=options, older=older, device_accept_rule=device_accept_rule, measured=measured,
        implementor_only=lambda row: row.get("rule-id") in implementor_only,
        refusal_beside=lambda row: implementor_only.get(row.get("rule-id", ""), ()),
        departure_closed=lambda row: row.get("rule-id") in departure_closed,
        edge_register=edge, edge_credits=edge_credits(schema, by_year), successors=placement.successors(rows, older),
        variant_baseline=placement.load_baseline(), not_detected=requires.load_not_detected(),
        names_baseline=frozenset(json.loads(NAMES_BASELINE_PATH.read_text(encoding="utf-8"))), reach=(edge_reach := reach.load("85|2002")),
        credited=reach.credited("85") if any(s.points for s in edge_reach.specs.values()) else {})
    return inputs, problems


def edge_credits(schema: inventory_schema.Schema, by_year: dict[int, dict[str, dict[str, Any]]]) -> tuple[lineage.EdgeCredit, ...]:
    """What each edge of the schema's `variants.edges` credits (`lineage.edge_credit`), in the editions' order. `by_year` holds each
    older held edition's rows by id."""
    year = {e.spelling: e.year for e in schema.all_editions}
    out = []
    for edge, spec in sorted(schema.variants["edges"].items(), key=lambda kv: year[kv[0].partition("|")[0]]):
        older, _, newer = edge.partition("|")
        out.append(lineage.edge_credit(
            edge, list(by_year[year[older]].values()), list(by_year[year[newer]].values()),
            placement.variants.load(edge, schema).by_rule(), lineage.edge_continued_by(REPO / spec["pairs"] if "pairs" in spec else None),
            lineage.upheld_reads(year[newer], year[older]), schema))
    return tuple(out)


# ── running ──────────────────────────────────────────────────────────────────────────────────────────────────────────

def removed_corpus_files(repo: Path) -> list[str]:
    """The files under the removed `tests/conformance/` of `repo`, as repository-relative POSIX paths."""
    old = repo / REMOVED_CORPUS
    return sorted(f.relative_to(repo).as_posix() for f in old.rglob("*") if f.is_file()) if old.is_dir() else []


def generate(root: Path, inputs: Inputs, problems: list[Problem], out: Path | None,
             echo: bool = True, report: bool = True, list_owed: bool = False) -> tuple[int, Reader]:
    """Read and refuse; when nothing is refused and `out` is given, write the manifests there, and with `report` the
    completeness report beside them (it reads docs/CONFORMANCE.md's registers; the manifests do not, so a compiler test
    that generates them reads no Markdown: kb/Work PB4453)."""
    reader = Reader(root, inputs)
    reader.read_tree()
    check_cases(reader)
    for rel in removed_corpus_files(root.parent):
        reader.refuse(f"../{rel}", 1, "a file under tests/conformance/, which the suite replaced (kb/Work PB3177): "
                                      "move the test into conformance-suite/cases/ (README, 'Adding a test')")
    for path, message in problems:
        reader.refuse(path, 1, message)
    # WiseOwl's own failures (§5, §8) withdraw a test at the edition they are recorded at, before any suite is read.
    measured = measurements.load_all(root)
    measurements.withdraw(measured, reader.cases)
    # A flagged test says where WiseOwl reports it, unless its recorded failure at every edition of its flag says that WiseOwl does not.
    for case in reader.cases:
        if case.flag is not None and case.test_id not in inputs.diagnostics and set(case.flag.at) - case.withdrawn_at:
            reader.refuse(case.path, 1, "a flagged test needs a file wiseowl/diagnostics/<id>.json: the editions at "
                                        "which WiseOwl COBOL refuses it or warns of it, and what it reports (§4, §9)")
    # The harness's configuration (§5): every adapter, profile and baseline, against what only the repository knows.
    held_suites = suite_ids(reader.cases, inputs.editions)
    recorded = config.load_baselines(root)
    for rel, message in config.check_tree(root, inputs.editions, inputs.requirable, inputs.implementor_defined,
                                          held_suites, recorded):
        reader.refuse(rel, 1, message)
    for rel, message in config.stale_records(recorded, held_suites):
        reader.stale.append(Refusal(rel, 1, message))
    # The run's own reading of every portable test that declares a file: none may go on past a critical I-O status, which the
    # implementor determines (§3.3, kb/Work PB6883).
    for rel, message in critical_status.check_tree(root, reader.cases, inputs.editions):
        reader.refuse(rel, 1, message)
    # What readers found the tests to show (§6.1.1): a malformed reading is refused, a stale one is counted (strength.py).
    for rel, message in readings.problems(root, reader.cases):
        reader.refuse(rel, 1, message)
    # A second compiler's measurement of each held edition's catalog rows (§5, kb/Work PB6054).
    held_populations = measurements.populations(reader.cases, inputs.schema)
    for rel, message in measurements.check_tree(measured, held_populations, measurements.failure_editions(inputs.schema)):
        reader.refuse(rel, 1, message)
    for rel, message in measurements.cleared_non_portable(measured, reader.cases):
        reader.refuse(rel, 1, message)
    for rel, message in measurements.stale_records(measured, held_populations):
        reader.stale.append(Refusal(rel, 1, message))
    for rel, message in measurements.unrecorded_verdicts(measured, held_populations):
        reader.owed.append(Refusal(rel, 1, message))
    for rel, message in measurements.over_ceiling(measured):
        reader.owed.append(Refusal(rel, 1, message))
    # What a recorded verdict says of the test's applicability is what its text, the profile and the adapter say now (§5).
    profiles = {name: p for name in measured if (p := config.load_profile(root / "profiles" / f"{name}.json")[0]) is not None}
    adapters = {name: a for name in measured if (a := config.load_adapter(root / "adapters" / f"{name}.json")[0]) is not None}
    judged = {e: [applicability(c, e, inputs) for c in reader.cases if c.tree == "cases" and measurements.judged_at(c, e)]
              for e in held_populations}
    for rel, message in measurements.misapplied(measured, profiles, adapters, judged):
        reader.owed.append(Refusal(rel, 1, message))
    for rel, message in measurements.failure_records(measured, reader.cases):
        reader.stale.append(Refusal(rel, 1, message))
    for rel, message in measurements.unbaselined_verdicts(measured, recorded, held_suites):
        reader.owed.append(Refusal(rel, 1, message))
    if echo:
        for r in sorted(reader.refusals + reader.stale, key=lambda r: (r.path, r.line, r.message)):
            print(f"  REFUSED {r}")
        for r in sorted(reader.owed, key=lambda r: (r.path, r.line, r.message)) if list_owed else ():
            print(f"  OWED {r}")
        if reader.owed:
            print(f"  NOTE {len(reader.owed)} result(s) of a second compiler are owed (`generate.py --check --owed` names them): "
                  f"`run.py --compiler` and `measurements.py record` settle them; no test of ours waits for them (§5)")
    if reader.refusals:
        print(f"{VERDICT}RED — {len(reader.refusals)} refusal(s) over {len(reader.cases)} test(s) ===")
        return 1, reader
    if out is not None:
        written = manifests(reader.cases, inputs, measurements.recorded_failures(measured))
        unusable = generated_output.prepare(out, (set(written) | {COMPLETENESS_NAME}).__contains__)
        if unusable is not None:
            print(f"{VERDICT}RED — cannot write to {_posix(out)}: {unusable}; name a new directory, or one holding "
                  f"only a previous run's output (nothing was deleted) ===")
            return 2, reader
        for name, content in written.items():
            (out / name).mkdir(parents=True, exist_ok=True)
            (out / name / "manifest.json").write_text(json.dumps(content, indent=2) + "\n", encoding="utf-8",
                                                       newline="\n")
        if report:
            counts = completeness.build(reader.cases, inputs)
            (out / COMPLETENESS_NAME).write_text(json.dumps(counts, indent=2) + "\n", encoding="utf-8", newline="\n")
            completeness.print_report(counts)
    for line in measurements.below_ceiling(measured) if echo else ():
        print(f"  NOTE {line}")
    for case, held in undecided_sites(reader.cases) if echo else ():
        print(f"  NOTE {_posix(case.path)}: its marked place holds {'; '.join(f'{e} {', '.join(names)}' for e, names in held.items())}, and "
              f"its control {case.control} marks no line, so a report of the element alone passes it (§3.2)")
    suites = sum(1 for c in reader.cases if c.in_suite)
    if reader.stale:
        print(f"{VERDICT}RED — {len(reader.stale)} record(s) are out of date (they name a test no longer held), "
              f"over {len(reader.cases)} test(s); "
              f"{'the suites are written, ' if out is not None else ''}`run.py --record-baseline` and "
              f"`measurements.py record` bring them up to date ===")
        return 1, reader
    print(f"{VERDICT}GREEN — {len(reader.cases)} test(s), {suites} in the suites, none refused"
          f"{'' if out is not None else ' (--check: nothing written)'} ===")
    return 0, reader


def main(argv: list[str]) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--check", action="store_true", help="the refusals only, writing nothing (the gate audit)")
    ap.add_argument("--owed", action="store_true", help="also name every result a second compiler's measurement owes")
    ap.add_argument("--self-test", action="store_true",
                    help="prove every refusal and the manifests on planted trees, then run every case file of selftests/")
    ap.add_argument("--out", type=Path, metavar="DIR", help="write the manifests to DIR (default: suites/, with the report)")
    ap.add_argument("--report", action="store_true", help="with --out, also write and print the completeness report")
    args = ap.parse_args(argv)
    if args.self_test:
        return self_test() | run_case_files()
    if args.check and args.out is not None:
        ap.error("--check writes nothing, so it takes no --out")
    inputs, problems = repository_inputs()
    rc, _ = generate(SUITE, inputs, problems, None if args.check else (args.out or OUT),
                     report=args.report or args.out is None, list_owed=args.owed)
    return rc


# ── the harness's case files ─────────────────────────────────────────────────────────────────────────────────────────

def case_files() -> list[Path]:
    """Every case file of the harness, in path order: `selftests/<path>/<name>/test_<x>.py` (scripts/selftest_layout.py)."""
    return sorted((HARNESS / "selftests").rglob("test_*.py"))


def run_case_files() -> int:
    """Run each case file as it runs by hand (`PYTHONPATH=scripts python <file>`, scripts/selftest_cases.py), one at a
    time, and print its closing line; a case file that fails prints its FAIL lines and the tail of its error stream.
    Exit 1 when any fails, or when there is none to run (an empty tree is no pass). This is where they run in CI and
    build-local: the Unit assembly's HarnessSelfTestDriftTests runs `--self-test` (kb/Work PB7497)."""
    files = case_files()
    env = dict(os.environ, PYTHONIOENCODING="utf-8",
               PYTHONPATH=os.pathsep.join([str(REPO / "scripts"), *filter(None, [os.environ.get("PYTHONPATH")])]))
    print(f"=== generate.py --self-test: the harness's {len(files)} case file(s) ===")
    failed = []
    for f in files:
        r = subprocess.run([sys.executable, str(f)], cwd=REPO, env=env, capture_output=True, text=True,
                           encoding="utf-8", errors="replace")
        lines = r.stdout.strip().splitlines()
        if r.returncode == 0:
            print(f"  ok: {lines[-1] if lines else f.relative_to(REPO).as_posix()}")
            continue
        failed.append(f.relative_to(REPO).as_posix())
        print(f"  SELF-TEST FAILED: {f.relative_to(REPO).as_posix()} (exit {r.returncode})")
        for line in [x for x in lines if x.startswith("FAIL")] + lines[-1:] + r.stderr.strip().splitlines()[-15:]:
            print(f"    {line}")
    rc = 1 if failed or not files else 0
    print("=== generate.py --self-test, case files: " + ("ALL GREEN" if not rc else
          f"FAILED ({', '.join(failed) or 'no case file'})") + " ===")
    return rc


# ── the self-test ────────────────────────────────────────────────────────────────────────────────────────────────────

def _planted_inputs(diagnostics: dict[str, dict[str, Any]] | None = None) -> Inputs:
    schema = inventory_schema.load_schema()

    def row(rule_id: str, section: str, kind: str, editions: str, verdict: str = "CONFORMS", test_ref: str = "",
            derivation: str = "", notes: str = "n", facility: str = "") -> dict[str, Any]:
        return {"rule-id": rule_id, "section": section, "kind": kind, "editions": editions, "verdict": verdict,
                "test-ref": test_ref, "derivation": derivation, "code-location": "src/x.cs", "notes": notes,
                "facility": facility}

    rows = {r["rule-id"]: r for r in (
        row("GR-1.1.1-1", "1.1.1", "GR", "85,2002,2014,2023"),
        row("SR-1.1.1-1", "1.1.1", "SR", "85,2002,2014,2023"),
        row("SR-1.1.1-2", "1.1.1", "SR", "2002,2014,2023"),
        row("AR-1.1.1-1", "1.1.1", "AR", "85,2002,2014,2023", facility="construct:c-2002"),
        row("SR-2.2.2-1", "2.2.2", "SR", "85,2002,2014,2023"),
        row("SR-2.2.2-2", "2.2.2", "SR", "85,2002,2014,2023", test_ref="conformance:cases/2.2.2-Rule/uncited"),
        row("SR-2.2.2-3", "2.2.2", "SR", "2023", test_ref="conformance:cases/2.2.2-Rule/gate"),
        row("GR-1.1.1-2", "1.1.1", "GR", "2002,2014,2023"),
        row("GR-1.1.1-3", "1.1.1", "GR", "85,2002,2014,2023", verdict=obligations.NON_SUPPORT),
        row("GR-1.1.1-4", "1.1.1", "GR", "85,2002,2014,2023", test_ref="unit:Some.Test_PinnedToSpec"),
        row("GR-1.1.1-5", "1.1.1", "GR", "85,2002,2014,2023", derivation="d"),
        row("DOC-A.1-9", "1.1.1", "DOC", "85,2002,2014,2023"),
        row("DOC-A.1-10", "1.1.1", "DOC", "85,2002,2014,2023"),
        row("RV-2.2.2-1", "2.2.2", "RV", "85,2002,2014,2023"),
        row("GR-1.1.1-6", "1.1.1", "GR", "2002,2014,2023", notes="arrived 2002 though c-old is older: n"),
    )}
    oldest = schema.edition(1985)
    older_rule = "1985-GR-VI.1.1.4-1"
    rows[older_rule] = {"rule-id": older_rule, "section": "VI.1.1.4", "kind": "GR"}
    return Inputs(
        schema=schema, rows=rows, facilities=facility.Registry({
            "construct:c-2002": facility.Window(("2002", "2014", "2023"), 2002), "construct:c-gone-2002": facility.Window(("85",), 85),
            "construct:c-old": facility.Window(("85", "2002", "2014", "2023"), 85)}),
        requirable=frozenset({"A.4.9", "A.4.11", "A.3-2", "c-old"}), optional={"c-old": frozenset({"85"})},
        implementor_defined={9: ("one", "two")},
        diagnostics=diagnostics if diagnostics is not None else {
            "flagged": {"refuse-at": ["85", "2002", "2014", "2023"], "expect": "X1"},
             "flagged-char": {"refuse-at": ["2023"], "expect": "X1"},
             **{t: {"refuse-at": ["2023"], "expect": "X1"} for t in ("marked-flag", "unmarked-control", "conflict", "unclosed-flag", "library-flag")},
            "free-flag": {"refuse-at": ["2002"], "expect": "X2"},
            "directed": {"warn-at": ["2002", "2014", "2023"], "expect": "W2"},
            "vintage": {"warn-at": ["85"], "expect": "W4"},
            "apart": {"warn-at": ["2002", "2014", "2023"], "expect": "W3"},
            "own": {"warn-at": ["2023"], "expect": "W1"}},
        claimed=lambda name: name != "A.3-2",
        determined=lambda r: r["rule-id"] in ("DOC-A.1-9", "DOC-A.1-10"), derived=lambda r: bool(r.get("derivation")),
        reserved={"85": frozenset({"IDENTIFICATION", "DIVISION", "PROGRAM-ID", "DATA", "WORKING-STORAGE", "SECTION",
                                   "PIC", "VALUE", "PROCEDURE", "DISPLAY", "STOP", "RUN"})},
        keywords=frozenset({"STOP", "W-E"}), older={older_rule: oldest},
        device_accept_rule=lambda rule_id: rule_id == "GR-1.1.1-4",
        measured={"S13": ("SR-2.2.2-1", "GR-1.1.1-2")})


def _fixed(header: list[str], body: list[str]) -> str:
    lines = ["      *>--- conformance-case", *("      *> " + h for h in header), "      *>---"]
    return "\n".join(lines + body) + "\n"


_PROGRAM = ["       IDENTIFICATION DIVISION.", "       PROGRAM-ID. P.", "       DATA DIVISION.",
            "       WORKING-STORAGE SECTION.", "       01 W-A PIC X(3) VALUE \"ABC\".", "       01 W-N PIC 9(3).",
            "       01 W-E PIC ZZ9 VALUE 7.", "       PROCEDURE DIVISION.", "       MAIN-PARA.",
            "           DISPLAY \"OK \" W-A W-E", "           STOP RUN."]


#: `_PROGRAM` with an ACCEPT of its alphanumeric item, which reads standard input (ISO §2023:14.9.1.4 GR5).
_ACCEPTING = _PROGRAM[:9] + ["           ACCEPT W-A"] + _PROGRAM[9:]


def _screened(*shown: str) -> list[str]:
    """`_PROGRAM` with an ACCEPT of a screen and `shown` in place of its DISPLAY."""
    return (_PROGRAM[:7] + ['       01 RESULT-GAP PIC X(60) VALUE ALL "*".', "       SCREEN SECTION.", "       01 SCR."]
            + _PROGRAM[7:9] + ["           ACCEPT SCR", *shown] + _PROGRAM[10:])


def _plant(root: Path, files: dict[str, str]) -> None:
    for rel, text in files.items():
        p = root / rel
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_text(text, encoding="utf-8", newline="\n")


def self_test() -> int:
    sys.path.insert(0, str(REPO / "scripts"))
    from scratch_repo import remove_tree  # noqa: PLC0415  (scripts/: the one scratch fixture)
    rc = 0

    def check(name: str, ok: bool, got: object = None) -> None:
        nonlocal rc
        print(("  ok: " if ok else "  SELF-TEST FAILED: ") + name + ("" if ok else f" — got {got!r}"))
        rc |= 0 if ok else 1

    print("=== generate.py --self-test ===")
    table = (REPO / "src" / "WiseOwl.Cobol.Editions" / "ImplementorNames.cs").read_text(encoding="utf-8")
    table_inputs = set(re.findall(r'new\("([A-Z0-9-]+)",\s*SystemNameKind\.Device,\s*DeviceCapability\.Input', table))
    check("arm: the device-names the ACCEPT check reads as standard input are the compiler's input devices "
          "(ImplementorNames.cs)", cobol.STDIN_DEVICES == table_inputs, table_inputs)
    good = {
        "cases/1.1.1-Rule/accepted.cob": _fixed(["id: accepted", "rules: [GR-1.1.1-1]", "accept: {from: 85}",
                                                 "source-format: fixed"], _PROGRAM),
        "cases/1.1.1-Rule/accepted.out": "OK ABC  0\n",
        "cases/1.1.1-Rule/per-edition.cob": _fixed(["id: per-edition", "rules: [GR-1.1.1-2]", "accept: {from: 2002}",
                                                    "constructs: [c-2002]", "source-format: fixed"], _PROGRAM),
        "cases/1.1.1-Rule/per-edition.out": "a\n",
        "cases/1.1.1-Rule/per-edition.2023.out": "b\n",
        # The store names this case as a witness of SR-2.2.2-3, which begins at 2023: a case accepted at 2002 cannot cite
        # it (the introduction gate), so its `rules` need not (`_check_store_witnesses`).
        "cases/2.2.2-Rule/gate.cob": _fixed(["id: gate", "rules: [SR-2.2.2-1]", "accept: [2002]", "source-format: fixed"],
                                            _PROGRAM),
        "cases/2.2.2-Rule/gate.out": "OK ABC  0\n",
        "cases/1.1.1-Rule/stated-late.cob": _fixed(["id: stated-late", "rules: [GR-1.1.1-6]", "accept: [2002]",
                                                    "constructs: [c-old]", "source-format: fixed"], _PROGRAM),
        "cases/1.1.1-Rule/stated-late.out": "x\n",
        "cases/VI.1.1@1985-Rule/older.cob": _fixed(["id: older", "rules: [1985-GR-VI.1.1.4-1]", "accept: [85]",
                                                    "source-format: fixed"], _PROGRAM),
        "cases/VI.1.1@1985-Rule/older.out": "x\n",
        "cases/1.1.1-Rule/valued.cob": _fixed(["id: valued", "rules: [DOC-A.1-9]", "accept: {from: 85}",
                                               "implementor-defined: [9]", "source-format: fixed"], _PROGRAM),
        "cases/1.1.1-Rule/valued.9=one.out": "1\n",
        "cases/1.1.1-Rule/valued.9=two.out": "2\n",
        "cases/1.1.1-Rule/flagged.cob": _fixed(
            ["id: flagged", "rules: [SR-1.1.1-1]", "flag: {kind: syntax, at: {from: 85}}",
             "control: accepted", "source-format: fixed"], _PROGRAM[:9] + ["<<         MOVE 1 TO W-A"] + _PROGRAM[9:]),
        # A refused reference returns no result, so no collating sequence it would read is shown (§3.3).
        "cases/1.1.1-Rule/flagged-char.cob": _fixed(
            ["id: flagged-char", "rules: [SR-1.1.1-1]", "flag: {kind: syntax, at: {from: 2023}}", "control: accepted", "source-format: fixed"],
            _PROGRAM[:9] + ["<<         MOVE FUNCTION CHAR (1.5) TO W-A"] + _PROGRAM[9:]),
        # Kind `directive` (§3.2): accepted where it is flagged, and its control marks the place too.
        "cases/1.1.1-Rule/directed.cob": _fixed(
            ["id: directed", "rules: [GR-1.1.1-1]", "accept: {from: 2002}", "flag: {kind: directive, at: {from: 2002}}",
             "control: undirected", "source-format: fixed"],
            _PROGRAM[:9] + ["       >>FLAG-02 ALL ON", "<<         MOVE W-A TO W-A"] + _PROGRAM[9:]),
        "cases/1.1.1-Rule/directed.out": "OK ABC  0\n",
        "cases/1.1.1-Rule/undirected.cob": _fixed(
            ["id: undirected", "rules: [GR-1.1.1-1]", "accept: {from: 2002}", "source-format: fixed"],
            _PROGRAM[:9] + ["<<         MOVE W-A TO W-A"] + _PROGRAM[9:]),
        "cases/1.1.1-Rule/undirected.out": "OK ABC  0\n",
        # Kind `obsolete` (§3.2): accepted where it is flagged, at 85 too, and the control's place holds no element.
        "cases/1.1.1-Rule/vintage.cob": _fixed(
            ["id: vintage", "rules: [GR-1.1.1-1]", "accept: [85]", "flag: {kind: obsolete, at: [85]}", "control: vintage-control", "source-format: fixed"],
            _PROGRAM[:2] + ["<<     AUTHOR. A NAME."] + _PROGRAM[2:]),
        "cases/1.1.1-Rule/vintage.out": "OK ABC  0\n",
        "cases/1.1.1-Rule/vintage-control.cob": _fixed(
            ["id: vintage-control", "rules: [GR-1.1.1-1]", "accept: [85]", "source-format: fixed"],
            _PROGRAM[:2] + ["<<" + _PROGRAM[2][2:]] + _PROGRAM[3:]),
        "cases/1.1.1-Rule/vintage-control.out": "OK ABC  0\n",
        # A site that holds an obsolete element, which the control marks too, and one whose control marks none (§3.2).
        "cases/1.1.1-Rule/marked-ok.cob": _fixed(
            ["id: marked-ok", "rules: [GR-1.1.1-1]", "accept: {from: 2023}", "source-format: fixed"],
            _PROGRAM[:9] + ["<<         MOVE ALL \"12\" TO W-N"] + _PROGRAM[9:]),
        "cases/1.1.1-Rule/marked-ok.out": "OK ABC  7\n",
        "cases/1.1.1-Rule/marked-flag.cob": _fixed(
            ["id: marked-flag", "rules: [SR-1.1.1-1]", "flag: {kind: syntax, at: {from: 2023}}", "control: marked-ok", "source-format: fixed"],
            _PROGRAM[:9] + ["<<         MOVE ALL \"12\" TO W-N W-X"] + _PROGRAM[9:]),
        "cases/1.1.1-Rule/unmarked-control.cob": _fixed(
            ["id: unmarked-control", "rules: [SR-1.1.1-1]", "flag: {kind: syntax, at: {from: 2023}}", "control: accepted", "source-format: fixed"],
            _PROGRAM[:9] + ["<<         MOVE ALL \"12\" TO W-N W-X"] + _PROGRAM[9:]),
        # A construct that is never closed (§3.2).
        "cases/1.1.1-Rule/unclosed-flag.cob": _fixed(
            ["id: unclosed-flag", "rules: [SR-1.1.1-1]", "flag: {kind: syntax, at: {from: 2023}, unclosed: \"the literal has no closing quote\"}",
             "control: marked-ok", "source-format: fixed"],
            _PROGRAM[:9] + ["<<         MOVE ALL \"12\" TO W-N MOVE \"A TO W-A"] + _PROGRAM[9:]),
        # A site in a library text, in the test and its control (§3.2), a text whose reference format no option states, a run that asks
        # for its default locales (§3.1), and a placeholder in a library text (§3.3).
        "cases/1.1.1-Rule/library-ok.cob": _fixed(
            ["id: library-ok", "rules: [GR-1.1.1-1]", "accept: {from: 2023}", "files: [MARKED.cpy]", "source-format: default"],
            _PROGRAM[:9] + ["           COPY MARKED."] + _PROGRAM[9:]),
        "cases/1.1.1-Rule/MARKED.cpy": "      * the statement\n<<         MOVE ALL \"12\" TO W-N.\n",
        "cases/1.1.1-Rule/library-ok.out": "OK ABC  7\n",
        "cases/1.1.1-Rule/library-flag.cob": _fixed(
            ["id: library-flag", "rules: [SR-1.1.1-1]", "flag: {kind: syntax, at: {from: 2023}}", "control: library-ok", "files: [WRONG.cpy]",
             "source-format: fixed"], _PROGRAM[:9] + ["           COPY WRONG."] + _PROGRAM[9:]),
        "cases/1.1.1-Rule/WRONG.cpy": "<<         MOVE ALL \"12\" TO W-N W-X.\n",
        "cases/1.1.1-Rule/localed.cob": _fixed(
            ["id: localed", "rules: [GR-1.1.1-1]", "accept: {from: 2002}", "requires: [A.4.9]", "files: [LOC.cpy]",
             "default-locales: {user: SUITE-LOCALE-2, system: SUITE-LOCALE}", "source-format: fixed"],
            ["       IDENTIFICATION DIVISION.", "       PROGRAM-ID. P.", "       ENVIRONMENT DIVISION.", "       CONFIGURATION SECTION.",
             "       SPECIAL-NAMES.", "           COPY LOC."] + _PROGRAM[2:]),
        "cases/1.1.1-Rule/LOC.cpy": "           LOCALE L-1 IS SUITE-OTHER-LC-TIME.\n",
        "cases/1.1.1-Rule/localed.out": "OK ABC  0\n",
        # Two entries that disagree, each marked (§3.2).
        "cases/1.1.1-Rule/conflict.cob": _fixed(
            ["id: conflict", "rules: [SR-1.1.1-1]", "flag: {kind: syntax, at: {from: 2023}, conflict: \"W-B is described twice\"}",
             "control: accepted", "source-format: fixed"],
            _PROGRAM[:4] + ["<<     01 W-B PIC X.", "<<     01 W-B PIC 9."] + _PROGRAM[4:]),
        # Kind `repository` (§3.2) and `compilations` (§3.1): each step with what it asks for, and its files beside the test.
        "cases/1.1.1-Rule/apart.cob": _fixed(
            ["id: apart", "rules: [GR-1.1.1-1]", "accept: {from: 2002}", "flag: {kind: repository, at: {from: 2002}}", "control: together",
             "files: [UNIT1.cbl]", "compilations: [\"UNIT1.cbl update\", \"{self} check\"]", "source-format: fixed"],
            _PROGRAM[:9] + ["<<         MOVE W-A TO W-A"] + _PROGRAM[9:]),
        "cases/1.1.1-Rule/apart.out": "OK ABC  0\n",
        "cases/1.1.1-Rule/together.cob": _fixed(
            ["id: together", "rules: [GR-1.1.1-1]", "accept: {from: 2002}", "files: [UNIT1.cbl]",
             "compilations: [UNIT1.cbl, \"{self}\"]", "source-format: fixed"], _PROGRAM[:9] + ["<<         MOVE W-A TO W-A"] + _PROGRAM[9:]),
        "cases/1.1.1-Rule/together.out": "OK ABC  0\n",
        "cases/1.1.1-Rule/UNIT1.cbl": "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. UNIT1.\n",
        "cases/1.1.1-Rule/copying.cob": _fixed(["id: copying", "rules: [GR-1.1.1-1]", "accept: [85]",
                                                "files: [CPY1.cpy]", "source-format: fixed"],
                                               _PROGRAM[:4] + ["       COPY CPY1."] + _PROGRAM[4:]),
        "cases/1.1.1-Rule/CPY1.cpy": "      * a comment line of a library text runs on past column 72 to 80 COMMENT1\n"
                                     "       01 W-C PIC X.\n",
        "cases/1.1.1-Rule/copying.out": "OK ABC  0\n",
        "cases/1.1.1-Rule/libd.cob": _fixed(["id: libd", "rules: [GR-1.1.1-1]", "accept: [85]",
                                             "libraries: {LIB1: [LT1.cpy], LIB2: [LT1.cpy]}", "source-format: fixed"],
                                            _PROGRAM[:4] + ["       COPY LT1 OF LIB1.", "       COPY LT1 IN LIB2."] + _PROGRAM[4:]),
        "cases/1.1.1-Rule/libd.out": "OK ABC  0\n",
        "cases/1.1.1-Rule/LIB1/LT1.cpy": "       01 W-L PIC X.\n",
        "cases/1.1.1-Rule/LIB2/LT1.cpy": "       01 W-M PIC X.\n",
        "cases/1.1.1-Rule/unverified.cob": _fixed(["id: unverified", "rules: [GR-1.1.1-1]", "accept: [85]",
                                                   "portable: unverified", "source-format: fixed"],
                                                  ["      *> kb/Work PB1: NOT PORTABLE. The medium decides the order."]
                                                  + _PROGRAM[:9] + ["           DISPLAY W-N"] + _PROGRAM[9:]),
        "cases/1.1.1-Rule/unverified.out": "000\n",
        "cases/_unassigned/loose.cob": _fixed(["id: loose", "rules: []", "accept: {from: 2023}", "source-format: fixed"],
                                              _PROGRAM),
        "cases/_unassigned/loose.out": "OK ABC  0\n",
        "wiseowl/cases/1.1.1-Rule/own.cob": _fixed(["id: own", "rules: [GR-1.1.1-1]", "accept: {from: 2023}",
                                                    "source-format: fixed"],
                                                   _PROGRAM[:9] + ["           DISPLAY W-N"] + _PROGRAM[9:]),
        "wiseowl/cases/1.1.1-Rule/own.out": "000\n",
        "wiseowl/cases/1.1.1-Rule/multi.cob": _fixed(
            ["id: multi", "rules: [GR-1.1.1-1]", "accept: {from: 2023}", "files: [U1.cbl, U2.cbl]",
             "build: [\"U1.cbl > Lib\", U2.cbl, \"{self}\", \"U1.cbl > Lib\"]", "source-format: fixed"], _PROGRAM),
        "wiseowl/cases/1.1.1-Rule/multi.out": "x\n",
        "wiseowl/cases/1.1.1-Rule/multi-tail.cob": _fixed(
            ["id: multi-tail", "rules: [GR-1.1.1-1]", "accept: {from: 2023}", "files: [U1.cbl]", "build: [U1.cbl]",
             "source-format: fixed"], _PROGRAM),
        "wiseowl/cases/1.1.1-Rule/multi-tail.out": "x\n",
        "wiseowl/cases/1.1.1-Rule/served.cob": _fixed(
            ["id: served", "rules: [GR-1.1.1-1]", "accept: {from: 2023}", "files: [U1.cbl, U2.cbl]",
             "build: [\"U1.cbl > Lib\"]", "servers: {BALANCE: U2.cbl, \"audit \": U1.cbl}", "source-format: fixed"], _PROGRAM),
        "wiseowl/cases/1.1.1-Rule/served.out": "x\n",
        # The variables a test sets in its program's process (§3.1 `environment`): each reaches its accepted entry, in the header's order.
        "wiseowl/cases/1.1.1-Rule/env.cob": _fixed(
            ["id: env", "rules: [GR-1.1.1-1]", "accept: {from: 2023}",
             "environment: {WISEOWL_COBOL_MCS_SCHEDULED: T1, WISEOWL_COBOL_X1: \"a b\"}", "source-format: fixed"], _PROGRAM),
        "wiseowl/cases/1.1.1-Rule/env.out": "x\n",
        # How the run unit ends (§3.2 `termination`): the declared indication reaches the entry; a test that declares none has no key.
        "wiseowl/cases/1.1.1-Rule/ends.cob": _fixed(
            ["id: ends", "rules: [GR-1.1.1-1]", "accept: {from: 2023}", "termination: error", "source-format: fixed"], _PROGRAM),
        "wiseowl/cases/1.1.1-Rule/ends.out": "x\n",
        "wiseowl/cases/1.1.1-Rule/U1.cbl": "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. U1.\n",
        "wiseowl/cases/1.1.1-Rule/U2.cbl": "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. U2.\n",
        # The standard input and the output file a test declares (§3.1, kb/Work PB5755, PB5765): each reaches its entry as
        # a path relative to the suite; a test that declares neither has no key.
        "wiseowl/cases/1.1.1-Rule/fed.cob": _fixed(
            ["id: fed", "rules: [GR-1.1.1-4]", "accept: {from: 2023}", "stdin: fed.in",
             "output-file: {name: R.DAT, expected: fed.R.exp}", "source-format: fixed"], _ACCEPTING),
        "wiseowl/cases/1.1.1-Rule/fed.out": "x\n",
        "wiseowl/cases/1.1.1-Rule/fed.in": "L1\nL2\n",
        "wiseowl/cases/1.1.1-Rule/fed.R.exp": "A\nB\n",
        # A rule of the transfer is witnessed with no input declared only by a program that reads no standard input.
        "wiseowl/cases/1.1.1-Rule/dated.cob": _fixed(
            ["id: dated", "rules: [GR-1.1.1-4]", "accept: {from: 2023}", "source-format: fixed"],
            _PROGRAM[:9] + ["           ACCEPT W-N FROM DATE"] + _PROGRAM[9:]),
        "wiseowl/cases/1.1.1-Rule/dated.out": "x\n",
        "wiseowl/cases/1.1.1-Rule/screened.cob": _fixed(
            ["id: screened", "rules: [GR-1.1.1-4]", "accept: {from: 2023}", "source-format: fixed"],
            _screened("           DISPLAY RESULT-GAP", "           DISPLAY W-A")),
        "wiseowl/cases/1.1.1-Rule/screened.out": "x\n",
        "wiseowl/cases/1.1.1-Rule/other-rule.cob": _fixed(
            ["id: other-rule", "rules: [GR-1.1.1-5]", "accept: {from: 2023}", "source-format: fixed"], _ACCEPTING),
        "wiseowl/cases/1.1.1-Rule/other-rule.out": "x\n",
        "cases/2.2.2-Free/free-test.cob": "*>--- conformance-case\n*> id: free-test\n*> rules: [RV-2.2.2-1]\n"
                                          "*> accept: [2002]\n*> source-format: free\n*>---\n"
                                          + "\n".join(line.strip() for line in _PROGRAM) + "\n",
        "cases/2.2.2-Free/free-test.out": "OK ABC  0\n",
        "cases/2.2.2-Free/free-flag.cob": "*>--- conformance-case\n*> id: free-flag\n*> rules: [SR-2.2.2-1]\n"
                                          "*> flag: {kind: syntax, at: [2002]}\n*> control: free-test\n"
                                          "*> source-format: free\n*>---\nIDENTIFICATION DIVISION.\nPROGRAM-ID. F.\n"
                                          "PROCEDURE DIVISION.\nMOVE 1 TO X. *> <<\nSTOP RUN.\n",
    }
    with tempfile.TemporaryDirectory() as d:
        root = Path(d)
        _plant(root, good)
        inputs = _planted_inputs()
        inputs.options = {"multi/U1.cbl": {"repository-update": "off", "std": "85"}, "served/U2.cbl": {"repository-update": "off"}}
        rc_gen, reader = generate(root, inputs, [], root / "suites")
        check("arm: a well-formed tree is GREEN", rc_gen == 0, [str(r) for r in reader.refusals])
        if rc_gen == 0:
            m85 = json.loads((root / "suites/85/manifest.json").read_text(encoding="utf-8"))
            m2023 = json.loads((root / "suites/2023/manifest.json").read_text(encoding="utf-8"))
            mw = json.loads((root / "suites/wiseowl/manifest.json").read_text(encoding="utf-8"))
            ids85 = [t["id"] for t in m85["tests"]]
            check("arm: the 85 suite holds its accepted, flagged, valued and copying and named-library tests and the test of a 1985 rule "
                  "filed in its own clause, and not a 2002 one",
                  ids85 == ["accepted", "copying", "flagged", "libd", "older", "valued", "vintage", "vintage-control"], ids85)
            check("arm: a 1985 rule's test is no test of the 2023 suite (the rule exists at 85 alone)",
                  "older" not in {t["id"] for t in m2023["tests"]}, m2023["tests"])
            pe = {t["id"]: t for t in m2023["tests"]}
            check("arm: a per-edition output is the edition's own file at that edition",
                  pe["per-edition"]["expected-output"] == {"": "cases/1.1.1-Rule/per-edition.2023.out"}, pe)
            m2014 = {t["id"]: t for t in json.loads((root / "suites/2014/manifest.json").read_text(
                encoding="utf-8"))["tests"]}
            check("arm: ... and the shared .out at an edition without one",
                  m2014["per-edition"]["expected-output"] == {"": "cases/1.1.1-Rule/per-edition.out"}, m2014)
            check("arm: an A.1-valued test carries one expected output per enumerated value",
                  pe["valued"]["expected-output"] == {"9=one": "cases/1.1.1-Rule/valued.9=one.out",
                                                      "9=two": "cases/1.1.1-Rule/valued.9=two.out"}, pe["valued"])
            steps = {t: ([(s["file"], s["update"], s["check"]) for s in pe[t]["compilations"]], pe[t].get("flag")) for t in ("apart", "together")}
            check("arm: the compilations of a test reach its entry in order, with what each asks for",
                  steps == {"apart": ([("cases/1.1.1-Rule/UNIT1.cbl", True, False), (None, False, True)], "repository"),
                            "together": ([("cases/1.1.1-Rule/UNIT1.cbl", False, False), (None, False, False)], None)}, steps)
            directed = {t: {k: pe[t].get(k) for k in ("expect", "expected-output", "flag", "lines", "control")}
                        for t in ("directed", "undirected")}
            check("arm: a `directive` test is an accepted entry with its flag, its marked line and its control, which carries its own line",
                  directed == {
                      "directed": {"expect": "accept", "expected-output": {"": "cases/1.1.1-Rule/directed.out"}, "flag": "directive",
                                   "lines": [19], "control": "undirected"},
                      "undirected": {"expect": "accept", "expected-output": {"": "cases/1.1.1-Rule/undirected.out"}, "flag": None,
                                     "lines": [16], "control": None}}, directed)
            check("arm: a test of an obsolete element is an accepted entry at 85 with its flag, its marked line and its control",
                  (old := {k: next(t for t in m85["tests"] if t["id"] == "vintage").get(k) for k in ("expect", "flag", "lines", "control")})
                  == {"expect": "accept", "flag": "obsolete", "lines": [11], "control": "vintage-control"}, old)
            check("arm: a test whose rule is about two entries carries the line of each, and a control its own marked line",
                  (pe["conflict"]["lines"], pe["marked-flag"]["lines"], pe["marked-ok"]["lines"], "lines" in pe["accepted"])
                  == ([12, 13], [17], [16], False), {k: pe[k] for k in ("conflict", "marked-flag", "marked-ok")})
            check("arm: an unclosed construct reaches the entry of its test, and of no other",
                  pe["unclosed-flag"].get("unclosed") is True and "unclosed" not in pe["marked-flag"], pe["unclosed-flag"])
            sited = {t: (pe[t]["lines"], pe[t].get("library-lines")) for t in ("library-ok", "library-flag", "marked-ok")}
            check("arm: a site in a library text is its marked line there and the line of the COPY statement",
                  sited == {"library-ok": ([17], {"MARKED.cpy": [2]}), "library-flag": ([18], {"WRONG.cpy": [1]}), "marked-ok": ([16], None)}, sited)
            check("arm: `source-format: default` is a text in fixed form whose compiler is not told, and no other entry says so",
                  (pe["library-ok"]["source-format"], pe["library-ok"].get("format-option")) == ("fixed", False)
                  and "format-option" not in pe["library-flag"], pe["library-ok"])
            check("arm: the default locales a test asks for and the placeholders of its library reach its entry, with the names it needs",
                  (pe["localed"]["default-locales"], pe["localed"]["placeholders-in"], pe["localed"]["implementor-names"])
                  == ({"user": "SUITE-LOCALE-2", "system": "SUITE-LOCALE"}, {"cases/1.1.1-Rule/LOC.cpy": "fixed"},
                      ["SUITE-LOCALE", "SUITE-LOCALE-2", "SUITE-OTHER-LC-TIME"]), pe["localed"])
            check("arm: a flagged test whose marked place holds an obsolete element and whose control marks none is named, and no other",
                  [(c.test_id, held) for c, held in undecided_sites(reader.cases)] == [("unmarked-control", {"2023": ["obsolete: F.2(2)"]})],
                  [(c.test_id, held) for c, held in undecided_sites(reader.cases)])
            check("arm: a flagged test carries its kind, its marked line and its control",
                  {k: pe["flagged"][k] for k in ("expect", "flag", "lines", "control")}
                  == {"expect": "flag", "flag": "syntax", "lines": [17], "control": "accepted"}, pe["flagged"])
            m2002 = {t["id"]: t for t in json.loads((root / "suites/2002/manifest.json").read_text(
                encoding="utf-8"))["tests"]}
            check("arm: a free-form test marks its line with a closing `*> <<`",
                  m2002["free-flag"]["lines"] == [11] and m2002["free-flag"]["control"] == "free-test", m2002)
            check("arm: a test's declared files reach its entry",
                  m85["tests"][1]["files"] == ["cases/1.1.1-Rule/CPY1.cpy"], m85["tests"][1])
            libd = next(t for t in m85["tests"] if t["id"] == "libd")
            check("arm: a test's named libraries reach its entry as the files of a folder of each name, each library holding "
                  "its own text of one name",
                  libd["files"] == ["cases/1.1.1-Rule/LIB1/LT1.cpy", "cases/1.1.1-Rule/LIB2/LT1.cpy"], libd)
            check("arm: an entry names its clause folder, and its words without the edition's reserved ones (a "
                  "copied library text's words included)",
                  m85["tests"][1]["clause"] == "1.1.1-Rule"
                  and m85["tests"][1]["words"] == ["MAIN-PARA", "P", "W-A", "W-C", "W-E", "W-N"], m85["tests"][1])
            check("arm: ... a word that is neither reserved nor a keyword stays (2023 here reserves none); a keyword "
                  "the program does not define goes (STOP); a keyword it defines as a name stays (W-E)",
                  "DISPLAY" in pe["accepted"]["words"] and "STOP" not in pe["accepted"]["words"]
                  and "W-E" in pe["accepted"]["words"], pe["accepted"]["words"])
            check("arm: an unverified test, an _unassigned test and a wiseowl test are in no suite",
                  not {"unverified", "loose", "own"} & {t["id"] for m in (m85, m2023) for t in m["tests"]})
            w2023 = {t["id"]: t for t in mw["editions"]["2023"]}
            unit = "wiseowl/cases/1.1.1-Rule/"
            check("arm: a multi-unit test's manifest entry lists its steps in order, the test's own source where the "
                  "list puts it, each step's output base name and options (an output defaults to the file's stem)",
                  w2023["multi"]["build"] == [
                      {"file": unit + "U1.cbl", "output": "Lib", "options": {"repository-update": "off", "std": "85"}},
                      {"file": unit + "U2.cbl", "output": "U2", "options": {}},
                      {"file": None, "output": None, "options": {}},
                      {"file": unit + "U1.cbl", "output": "Lib", "options": {"repository-update": "off", "std": "85"}}],
                  w2023["multi"].get("build"))
            check("arm: ... {self} is appended last when the list omits it, and a test with no build has no key",
                  w2023["multi-tail"]["build"] == [{"file": unit + "U1.cbl", "output": "U1", "options": {}},
                                                   {"file": None, "output": None, "options": {}}]
                  and "build" not in w2023["own"], w2023["multi-tail"])
            check("arm: a test's servers reach its entry in the header's order, each with its file, its assembly's name and its "
                  "step options (wiseowl/options/<id>.<file>.json); a test with none has no key",
                  w2023["served"]["servers"] == [
                      {"name": "BALANCE", "file": unit + "U2.cbl", "output": "U2", "options": {"repository-update": "off"}},
                      {"name": "audit ", "file": unit + "U1.cbl", "output": "U1", "options": {}}]
                  and "servers" not in w2023["multi"], w2023["served"])
            check("arm: a test's environment reaches its accepted entry as a map in the header's order (a quoted value keeps its "
                  "space); a test that sets none has no key",
                  list(w2023["env"]["environment"].items()) == [("WISEOWL_COBOL_MCS_SCHEDULED", "T1"), ("WISEOWL_COBOL_X1", "a b")]
                  and "environment" not in w2023["own"], w2023["env"])
            check("arm: a test's declared termination reaches its entry, and a test that declares none has no key",
                  w2023["ends"]["termination"] == "error" and "termination" not in w2023["own"], w2023["ends"])
            check("arm: a test's declared standard input and output file reach its entry as suite-relative paths, and a test "
                  "that declares neither has no key",
                  w2023["fed"]["stdin"] == unit + "fed.in"
                  and w2023["fed"]["output-file"] == {"name": "R.DAT", "expected": unit + "fed.R.exp"}
                  and not {"stdin", "output-file"} & set(w2023["own"]), w2023["fed"])
            check("arm: a rule of the transfer from the input device is witnessed with no `stdin` by a program that reads no "
                  "standard input (FROM DATE, a screen item), and by one that reads it when the rule is another's: not refused",
                  {"dated", "screened", "other-rule"} <= set(w2023), sorted(w2023))
            check("arm: ... and all three are in the wiseowl manifest",
                  {"loose", "own"} <= set(w2023) and "unverified" in {t["id"] for t in mw["editions"]["85"]}, w2023)
            check("arm: the wiseowl manifest carries wiseowl/diagnostics/'s refusals",
                  mw["diagnostics"]["flagged"]["expect"] == "X1", mw["diagnostics"])
            check("arm: ... each with what compiles the refused program: its source, reference format and files",
                  {k: mw["diagnostics"]["free-flag"][k] for k in ("source", "source-format", "files", "refuse-at")}
                  == {"source": "cases/2.2.2-Free/free-flag.cob", "source-format": "free", "files": [],
                      "refuse-at": ["2002"]}, mw["diagnostics"]["free-flag"])
            check("arm: a test WiseOwl compiles with a warning carries it as `warns` on its own entry, at the edition named "
                  "(and no other test or edition has the key), and is no refusal",
                  w2023["own"].get("warns") == "W1" and "warns" not in w2023["loose"]
                  and not any("warns" in t for t in mw["editions"]["85"] if t["id"] != "vintage") and "own" not in mw["diagnostics"],
                  (w2023["own"], sorted(mw["diagnostics"])))
            report = json.loads((root / "suites/completeness.json").read_text(encoding="utf-8"))
            r85 = report["85"]
            r2002 = report["2002"]
            check("arm: completeness counts each row once under its first witness kind",
                  {k: r2002[k] for k in completeness.WITNESS_KINDS} == {"documented-non-support": 1, "suite": 7, "determination": 1,
                                                           "derivation": 1, "wiseowl-only": 2, "none": 2}
                  and r2002["rows"] == 14 and r2002["observable"] == 12, r2002)
            check("arm: the report splits the WiseOwl-only rows, counts what each row owes against its tests, and counts "
                  "the unmet rows a measuring slice added apart (completeness.py)",
                  sum(r2002["wiseowl-only-split"].values()) == r2002["wiseowl-only"]
                  and sum(sum(g.values()) for g in r2002["polarity"].values()) == r2002["observable"]
                  and r2002["newly-measured"] == {"S13": {"rows": 2, "unmet": 0}}
                  and any(r.get("newly-measured", {}).get("S13", {}).get("unmet") == 1 for r in report.values()), r2002)
            check("arm: an edition whose own text is held is counted on that catalog's rows, by what witnesses each "
                  "(obligations.py), not on the newest edition's rows banded at it",
                  {k: r85[k] for k in obligations.WITNESS if r85[k]} == {"suite": 1}
                  and (r85["rows"], r85["observable"], r85["unmet"]) == (1, 1, 0), r85)
            check("arm: a row not in the edition's band is not counted there (GR-1.1.1-2, SR-1.1.1-2 are 2002 on)",
                  report["2002"]["rows"] == 14, report["2002"])
        remove_tree(root / "suites")
        rc_check, _ = generate(root, inputs, [], None)
        check("arm: --check writes nothing", rc_check == 0 and not (root / "suites").exists())
        stray = _planted_inputs()
        stray.options = {"multi": {"std": "85"}, "multi/U1.cbl": {"std": "1999"}}
        rc_std, std_reader = generate(root, stray, [], None, echo=False)
        std_refused = [str(r) for r in std_reader.refusals]
        check("arm: std is a build step's option alone (a whole test runs once per accepted edition) and one of the editions",
              rc_std == 1 and any("multi: std='85' is not a WiseOwl compile option" in r for r in std_refused)
              and any("multi/U1.cbl: std='1999' is not a WiseOwl compile option" in r for r in std_refused), std_refused)
        # --out DIR names a directory the user chose: only what a previous run wrote there is ever removed (R1-1).
        mine = root / "mine"
        (mine / "precious").mkdir(parents=True)
        (mine / "todo.txt").write_text("keep\n", encoding="utf-8", newline="\n")
        (mine / "precious" / "notes.txt").write_text("keep\n", encoding="utf-8", newline="\n")
        rc_mine, _ = generate(root, inputs, [], mine, echo=False)
        check("arm: an output directory holding anything the generator does not write is refused, and nothing in it "
              "is deleted or written", rc_mine == 2 and sorted(p.name for p in mine.iterdir()) == ["precious", "todo.txt"]
              and (mine / "todo.txt").is_file() and (mine / "precious" / "notes.txt").is_file(),
              sorted(p.name for p in mine.iterdir()))
        rc_file, _ = generate(root, inputs, [], mine / "todo.txt", echo=False)
        check("arm: an output path that is a file is refused, and the file is kept",
              rc_file == 2 and (mine / "todo.txt").read_text(encoding="utf-8") == "keep\n")
        rc_first, _ = generate(root, inputs, [], root / "suites", echo=False)
        (root / "suites" / "85" / "stale.json").write_text("{}", encoding="utf-8", newline="\n")
        (root / "suites" / "completeness.json").write_text("{}", encoding="utf-8", newline="\n")
        rc_again, _ = generate(root, inputs, [], root / "suites", echo=False)
        check("arm: a previous run's output is replaced whole: its manifest directories and report are rewritten",
              rc_first == 0 and rc_again == 0 and not (root / "suites" / "85" / "stale.json").exists()
              and json.loads((root / "suites" / "completeness.json").read_text(encoding="utf-8")) != {}
              and (root / "suites" / "wiseowl" / "manifest.json").is_file())
        # A record naming a test no population holds (a test withdrawn since the record) is reported and the tree is RED,
        # but the suites are still written: `run.py --record-baseline` needs them to bring the record up to date (kb/Work PB6900).
        shutil.rmtree(root / "suites")
        _plant(root, {"measurements/stub/record.json": json.dumps({"version": "stub 1", "complete": []}),
                      "measurements/stub/85/nobody.json": json.dumps({"verdict": "PASS"})})
        rc_stale, stale_reader = generate(root, inputs, [], root / "suites", echo=False)
        check("arm: a measurement of a test no population holds is a stale record: reported, the tree RED, no refusal",
              rc_stale == 1 and not stale_reader.refusals
              and any("85 nobody: no test of the 85 population has this id" in r.message for r in stale_reader.stale),
              [str(r) for r in stale_reader.refusals + stale_reader.stale][:4])
        check("arm: ... and the suites are written all the same",
              (root / "suites" / "85" / "manifest.json").is_file())
        shutil.rmtree(root / "measurements")
        # A cleared test whose recorded GnuCOBOL failure is `non-portable-test` contradicts its clearing (§8 Stage 2); a
        # failure of that cause for a test that is not cleared, and any other cause for a cleared one, stand.
        _plant(root, {"measurements/stub/record.json": json.dumps({"version": "stub 1", "complete": []}),
                      "measurements/stub/85/accepted.json": json.dumps(
                          {"verdict": "FAIL", "bucket": "compile: x", "cause": "non-portable-test"}),
                      "measurements/stub/85/copying.json": json.dumps(
                          {"verdict": "FAIL", "bucket": "compile: x", "cause": "gnucobol-nonconformance",
                           "citation": "§1985:I.1.5.1"}),
                      "measurements/stub/85/unverified.json": json.dumps(
                          {"verdict": "FAIL", "bucket": "compile: x", "cause": "non-portable-test"})})
        rc_np, np_reader = generate(root, inputs, [], None, echo=False)
        np_paths = sorted(r.path for r in np_reader.refusals if "non-portable-test" in r.message)
        check("arm: a cleared test recorded `non-portable-test` is refused against its record, and neither a cleared test "
              "of another cause nor an uncleared test of that cause is",
              rc_np == 1 and np_paths == ["measurements/stub/85/accepted.json"],
              [str(r) for r in np_reader.refusals][:4])
        shutil.rmtree(root / "measurements")
        # A second compiler's failure with no cause or no link beyond the edition's stored count is owed, and one within it is not (§5).
        linkless = {"verdict": "FAIL", "bucket": "compile: x", "cause": "gnucobol-nonconformance", "citation": "§1985:I.1.5.1"}
        ceilings: dict[int, tuple[int, list[str]]] = {}
        blocked = False
        for ceiling in (0, 1):
            _plant(root, {"measurements/stub/record.json": json.dumps({"version": "stub 1", "complete": [], "owed": {"85": ceiling}}),
                          "measurements/stub/85/unverified.json": json.dumps(linkless)})
            _, owed_reader = generate(root, inputs, [], None, echo=False)
            ceilings[ceiling] = (len(owed_reader.refusals), [r.path for r in owed_reader.owed if "upstream note" in r.message])
            blocked |= any("upstream note" in r.message for r in owed_reader.stale)
        check("arm: a failure linked to no upstream note beyond the edition's stored count is owed at the header and no fault of the tree, one within it is not",
              ceilings == {0: (0, ["measurements/stub/record.json"]), 1: (0, [])} and not blocked, str(ceilings))
        shutil.rmtree(root / "measurements")
        # WiseOwl's own recorded failure reaches the wiseowl manifest as `recorded-failure` on that test's entry at that edition, and
        # on no other entry: the one place a runner reads it (§5).
        recorded = {"verdict": "FAIL", "bucket": "refused-legal: x", "cause": "wiseowl-defect", "note": "PB7228"}
        _plant(root, {"measurements/wiseowl/85/unverified.json": json.dumps(recorded)})
        rc_rec, _ = generate(root, inputs, [], root / "suites", echo=False)
        mw_rec = json.loads((root / "suites/wiseowl/manifest.json").read_text(encoding="utf-8")) if rc_rec == 0 else {"editions": {}}
        carried = {(e, t["id"]): t["recorded-failure"] for e, tests in mw_rec["editions"].items() for t in tests
                   if "recorded-failure" in t}
        check("arm: a recorded WiseOwl failure is carried by that test's wiseowl-manifest entry at its edition and by no other",
              rc_rec == 0 and carried == {("85", "unverified"): recorded}, (rc_rec, carried))
        shutil.rmtree(root / "measurements")
        # A flagged test WiseOwl fails to report has no wiseowl/diagnostics/ file: its recorded failure stands in its place.
        silent = root / "cases/1.1.1-Rule/unreported.cob"
        _plant(root, {
            "cases/1.1.1-Rule/unreported.cob": _fixed(
                ["id: unreported", "rules: [SR-1.1.1-1]", "flag: {kind: syntax, at: [85]}", "control: accepted", "source-format: fixed"],
                _PROGRAM[:9] + ["<<         MOVE 4 TO W-A"] + _PROGRAM[9:]),
            "measurements/wiseowl/85/unreported.json": json.dumps({**recorded, "bucket": "accepted-must-reject: x"})})
        _, with_record = generate(root, inputs, [], None, echo=False)
        shutil.rmtree(root / "measurements")
        _, without = generate(root, inputs, [], None, echo=False)
        silent.unlink()
        check("arm: a flagged test needs a wiseowl/diagnostics/ file unless its failure is recorded at every edition of its flag",
              not with_record.refusals and ["needs a file" in r.message for r in without.refusals] == [True],
              ([r.message for r in with_record.refusals], [r.message for r in without.refusals]))
        # The same for a BASELINE: one naming a test the edition's suite no longer holds is a stale record (config.stale_records),
        # not a refusal, so `run.py --record-baseline` can still read the suites it brings the record up to date from (kb/Work
        # PB6903: no arm planted this, so deleting that loop in generate() left every other arm green).
        shutil.rmtree(root / "suites")
        _plant(root, {
            "profiles/stub.json": json.dumps({"compiler": "stub", "editions": ["85"], "implementor-defined": {"9": "one"}}),
            "adapters/stub.json": json.dumps({
                "compiler": "stub", "profile": "stub", "editions": {"85": "std85"},
                "source-formats": {"fixed": [], "free": ["-free"], "default": []}, "implementor-names": {"SUITE-COMPUTER": "SUITE-COMPUTER"},
                "compile": ["stub-compile", "{source}", "{source-format}"],
                "run": ["stub-run"], "flag": ["stub-flag", "{source}", "{source-format}"],
                "elements": ["stub-elements", "{source}", "{source-format}"], "diagnostic": "^(?P<line>[0-9]+):"}),
            "baselines/stub/85/nobody.json": json.dumps({"verdict": "PASS"})})
        rc_base, base_reader = generate(root, inputs, [], root / "suites", echo=False)
        check("arm: a baseline entry of a test no suite holds is a stale record: reported against its file, the tree "
              "RED, no refusal",
              rc_base == 1 and not base_reader.refusals
              and [r.path for r in base_reader.stale] == ["baselines/stub/85/nobody.json"]
              and any("85 nobody: no test of the 85 suite has this id" in r.message for r in base_reader.stale),
              [str(r) for r in base_reader.refusals + base_reader.stale][:4])
        check("arm: ... and the suites are written all the same (`run.py --record-baseline` reads them)",
              (root / "suites" / "85" / "manifest.json").is_file())
        # A cleared test whose recorded verdict the baseline does not carry is an out-of-date baseline
        # (measurements.unbaselined_verdicts): `measurements.py record` writes every cleared test's verdict into it, so a test
        # cleared after the last record, or a baseline file a merge dropped, would otherwise leave the regression net without it.
        (root / "baselines" / "stub" / "85" / "nobody.json").unlink()
        shutil.rmtree(root / "suites")
        _plant(root, {"measurements/stub/record.json": json.dumps({"version": "stub 1", "complete": []}),
                      "measurements/stub/85/accepted.json": json.dumps({"verdict": "PASS"})})
        rc_unb, unb_reader = generate(root, inputs, [], None, echo=False)
        check("arm: a cleared test measured with no baseline entry is an out-of-date record against the baseline file it lacks, "
              "and an uncleared measured test is not",
              rc_unb == 1 and not unb_reader.refusals
              and [r.path for r in unb_reader.owed if r.path.startswith("baselines/")] == ["baselines/stub/85/accepted.json"],
              [str(r) for r in unb_reader.refusals + unb_reader.owed][:4])
        _plant(root, {"baselines/stub/85/accepted.json": json.dumps({"verdict": "FAIL"})})
        _, unb_differs = generate(root, inputs, [], None, echo=False)
        check("arm: ... and so is a baseline entry that says another verdict",
              [r.path for r in unb_differs.owed if r.path.startswith("baselines/")] == ["baselines/stub/85/accepted.json"]
              and any("says FAIL" in r.message for r in unb_differs.owed), [str(r) for r in unb_differs.owed][:4])
        _plant(root, {"baselines/stub/85/accepted.json": json.dumps({"verdict": "PASS"})})
        _, carried_reader = generate(root, inputs, [], None, echo=False)
        check("arm: ... and a baseline that carries the verdict reports nothing against it (the fixture's catalog has no "
              "row for the test, so its measurement is a stale record of its own)",
              not [r for r in carried_reader.owed if r.path.startswith("baselines/")], [str(r) for r in carried_reader.owed][:4])
        shutil.rmtree(root / "measurements")
        (root / "suites").mkdir()
        for stub in ("profiles", "adapters"):
            (root / stub / "stub.json").unlink()
        shutil.rmtree(root / "baselines")
        shutil.rmtree(root / "suites")
        (root / "suites").mkdir()
        rc_empty_dir, _ = generate(root, inputs, [], root / "suites", echo=False)
        check("arm: an empty output directory is written to", rc_empty_dir == 0
              and (root / "suites" / "85" / "manifest.json").is_file())
        shutil.rmtree(root / "suites")
        (root / "suites").mkdir()
        asked: list[str] = []
        spied = replace(inputs, determined=lambda row: asked.append(row["rule-id"]) or False)
        rc_bare, _ = generate(root, spied, [], root / "suites", echo=False, report=False)
        check("arm: the manifests alone (--out without --report, what a compiler test runs) ask no §7 register and write no "
              "completeness report (kb/Work PB4453)", rc_bare == 0 and not asked
              and (root / "suites" / "85" / "manifest.json").is_file()
              and not (root / "suites" / "completeness.json").exists(), asked[:3])

    bad = {
        "no-header.cob": ("cases/1.1.1-Rule/no-header.cob", "      * nothing\n", "does not open with"),
        "id": ("cases/1.1.1-Rule/wrong-name.cob",
               _fixed(["id: other-name", "rules: [GR-1.1.1-1]", "accept: [85]", "source-format: fixed"], _PROGRAM),
               "is not the file's base name"),
        "rule": ("cases/1.1.1-Rule/unknown-rule.cob",
                 _fixed(["id: unknown-rule", "rules: [GR-9.9.9-9]", "accept: [85]", "source-format: fixed"], _PROGRAM),
                 "the traceability inventory does not have"),
        "format": ("cases/1.1.1-Rule/no-format.cob", _fixed(["id: no-format", "rules: [GR-1.1.1-1]", "accept: [85]"],
                                                           _PROGRAM), "no source-format"),
        "band": ("cases/1.1.1-Rule/band.cob",
                 _fixed(["id: band", "rules: [GR-1.1.1-2]", "accept: [85, 2002]", "source-format: fixed"], _PROGRAM),
                 "accepted at 85, where GR-1.1.1-2 does not exist"),
        "construct": ("cases/1.1.1-Rule/construct.cob",
                      _fixed(["id: construct", "rules: [GR-1.1.1-1]", "accept: [85, 2002]", "constructs: [c-2002]",
                              "source-format: fixed"], _PROGRAM), "the construct c-2002 does not exist"),
        "facility": ("cases/1.1.1-Rule/facility.cob",
                     _fixed(["id: facility", "rules: [AR-1.1.1-1]", "accept: [85, 2002]", "source-format: fixed"], _PROGRAM),
                     "accepted at 85, where construct:c-2002, the facility of AR-1.1.1-1 does not exist"),
        "late band": ("cases/1.1.1-Rule/late-band.cob",
                      _fixed(["id: late-band", "rules: [GR-1.1.1-2]", "accept: [2002]", "constructs: [c-old]",
                              "source-format: fixed"], _PROGRAM), "GR-1.1.1-2 begins at 2002"),
        "removed": ("cases/1.1.1-Rule/removed.cob",
                    _fixed(["id: removed", "rules: [GR-1.1.1-1]", "accept: [85, 2002]", "constructs: [c-gone-2002]",
                            "source-format: fixed"], _PROGRAM), "accepted at 2002, where the construct c-gone-2002"),
        "unknown construct": ("cases/1.1.1-Rule/what.cob",
                              _fixed(["id: what", "rules: [GR-1.1.1-1]", "accept: [85]", "constructs: [nope]",
                                      "source-format: fixed"], _PROGRAM), "constructs/ does not have"),
        "no control": ("cases/1.1.1-Rule/no-control.cob",
                       _fixed(["id: no-control", "rules: [SR-1.1.1-1]", "flag: {kind: syntax, at: [85]}",
                               "source-format: fixed"], _PROGRAM[:9] + ["<<         MOVE 1 TO W-A"] + _PROGRAM[9:]),
                       "names its control"),
        "control not accepted": ("cases/1.1.1-Rule/late-control.cob",
                                 _fixed(["id: late-control", "rules: [SR-1.1.1-1]", "flag: {kind: syntax, at: [85]}",
                                         "control: per-edition-ok", "source-format: fixed"],
                                        _PROGRAM[:9] + ["<<         MOVE 1 TO W-A"] + _PROGRAM[9:]),
                                 "is not accepted at 85"),
        "gr flag": ("cases/1.1.1-Rule/gr-flag.cob",
                    _fixed(["id: gr-flag", "rules: [GR-1.1.1-1]", "flag: {kind: syntax, at: [85]}",
                            "control: ok", "source-format: fixed"],
                           _PROGRAM[:9] + ["<<         MOVE 1 TO W-A"] + _PROGRAM[9:]),
                    "state why its violation is syntactically detectable"),
        "unmarked": ("cases/1.1.1-Rule/unmarked.cob",
                     _fixed(["id: unmarked", "rules: [SR-1.1.1-1]", "flag: {kind: syntax, at: [85]}", "control: ok",
                             "source-format: fixed"], _PROGRAM), "marks its violation, with `<<`"),
        "two lines where one is meant": (
            "cases/1.1.1-Rule/two-marks.cob",
            _fixed(["id: two-marks", "rules: [SR-1.1.1-1]", "flag: {kind: syntax, at: [85]}", "control: ok", "source-format: fixed"],
                   _PROGRAM[:9] + ["<<         MOVE 1 TO W-A", "<<         MOVE 2 TO W-A"] + _PROGRAM[9:]), "a site is one line, or"),
        "a conflict of one line": (
            "cases/1.1.1-Rule/one-mark.cob",
            _fixed(["id: one-mark", "rules: [SR-1.1.1-1]", "flag: {kind: syntax, at: [85], conflict: \"W-A twice\"}", "control: ok",
                    "source-format: fixed"], _PROGRAM[:9] + ["<<         MOVE 1 TO W-A"] + _PROGRAM[9:]), "1 line(s) are marked, of 1 entries"),
        "a conflict within one entry": (
            "cases/1.1.1-Rule/one-entry.cob",
            _fixed(["id: one-entry", "rules: [SR-1.1.1-1]", "flag: {kind: syntax, at: [85], conflict: \"W-A twice\"}", "control: ok",
                    "source-format: fixed"], _PROGRAM[:9] + ["<<         MOVE 1", "<<             TO W-A"] + _PROGRAM[9:]),
            "2 line(s) are marked, of 1 entries"),
        "a conflict with no words": (
            "cases/1.1.1-Rule/no-words.cob",
            _fixed(["id: no-words", "rules: [SR-1.1.1-1]", "flag: {kind: syntax, at: [85], conflict: \" \"}", "control: ok",
                    "source-format: fixed"], _PROGRAM[:9] + ["<<         MOVE 1 TO W-A"] + _PROGRAM[9:]), "conflict is a sentence"),
        "an unclosed construct with no words": (
            "cases/1.1.1-Rule/unclosed-word.cob",
            _fixed(["id: unclosed-word", "rules: [SR-1.1.1-1]", "flag: {kind: syntax, at: [85], unclosed: true}", "control: marked-ok",
                    "source-format: fixed"], _PROGRAM[:9] + ["<<         MOVE 1 TO W-A"] + _PROGRAM[9:]), "what is never closed"),
        "an unclosed construct whose control marks nothing": (
            "cases/1.1.1-Rule/unclosed-control.cob",
            _fixed(["id: unclosed-control", "rules: [SR-1.1.1-1]", "flag: {kind: syntax, at: [85], unclosed: \"the literal has no end\"}",
                    "control: ok", "source-format: fixed"], _PROGRAM[:9] + ["<<         MOVE 1 TO W-A"] + _PROGRAM[9:]),
            "its control the same place"),
        "two default locales that are one": (
            "cases/1.1.1-Rule/one-locale.cob",
            _fixed(["id: one-locale", "rules: [GR-1.1.1-1]", "accept: [2002]", "default-locales: {user: SUITE-LOCALE, system: SUITE-LOCALE}",
                    "source-format: fixed"], _PROGRAM), "names SUITE-LOCALE and another locale"),
        "a default locale that is no placeholder of one": (
            "cases/1.1.1-Rule/no-locale.cob",
            _fixed(["id: no-locale", "rules: [GR-1.1.1-1]", "accept: [2002]", "default-locales: {user: SUITE-LOCALE, system: SUITE-SWITCH}",
                    "source-format: fixed"], _PROGRAM), "default-locales is {user"),
        "a source format of no name": (
            "cases/1.1.1-Rule/form.cob",
            _fixed(["id: form", "rules: [GR-1.1.1-1]", "accept: [85]", "source-format: variable"], _PROGRAM), "fixed, free or default"),
        "a mark in the library text of a test that is not flagged": (
            "cases/1.1.1-Rule/STRAY.cpy", "<<         MOVE \"ABC\" TO W-A.\n", "in a test that is not flagged"),
        "a control that marks fewer lines": (
            "cases/1.1.1-Rule/fewer.cob",
            _fixed(["id: fewer", "rules: [SR-1.1.1-1]", "flag: {kind: syntax, at: [85], conflict: \"W-A twice\"}", "control: marked-ok",
                    "source-format: fixed"], _PROGRAM[:9] + ["<<         MOVE 1 TO W-A", "<<         MOVE 2 TO W-A"] + _PROGRAM[9:]),
            "it marks 2 line(s) and its control marked-ok 1"),
        "a control whose marked place lacks the element": (
            "cases/1.1.1-Rule/element.cob",
            _fixed(["id: element", "rules: [SR-1.1.1-1]", "flag: {kind: syntax, at: [85]}", "control: marked-ok", "source-format: fixed"],
                   _PROGRAM[:9] + ["<<         MOVE ALL \"12\" TO W-N"] + _PROGRAM[9:]),
            "holds obsolete: C.1(2) and that of its control marked-ok none"),
        "stray mark": ("cases/1.1.1-Rule/stray.cob",
                       _fixed(["id: stray", "rules: [GR-1.1.1-1]", "accept: [85]", "source-format: fixed"],
                              _PROGRAM[:9] + ["<<         MOVE 1 TO W-A"] + _PROGRAM[9:]), "not flagged"),
        "run-time at 85": ("cases/1.1.1-Rule/runtime.cob",
                           _fixed(["id: runtime", "rules: [GR-1.1.1-1]", "accept: [85, 2002]", "source-format: fixed"],
                                  ["       >>TURN EC-ALL CHECKING ON"] + _PROGRAM), "run-time expectation"),
        "undeclared copy": ("cases/1.1.1-Rule/copy-undeclared.cob",
                            _fixed(["id: copy-undeclared", "rules: [GR-1.1.1-1]", "accept: [85]",
                                    "source-format: fixed"], _PROGRAM[:4] + ["       COPY NOPE."] + _PROGRAM[4:]),
                            "COPY NOPE: the text is not a declared file of the default library"),
        "library name that is no word": ("cases/1.1.1-Rule/lib-badname.cob",
                                         _fixed(["id: lib-badname", "rules: [GR-1.1.1-1]", "accept: [85]",
                                                 "libraries: {BAD_NAME: [LT1.cpy]}", "source-format: fixed"], _PROGRAM),
                                         "is no library-name"),
        "library text that is a path": ("cases/1.1.1-Rule/lib-path.cob",
                                        _fixed(["id: lib-path", "rules: [GR-1.1.1-1]", "accept: [85]",
                                                "libraries: {LIB1: [sub/LT1.cpy]}", "source-format: fixed"], _PROGRAM),
                                        "a text is a file name, not a path"),
        "library text that is not beside the test": ("cases/1.1.1-Rule/lib-gone.cob",
                                                     _fixed(["id: lib-gone", "rules: [GR-1.1.1-1]", "accept: [85]",
                                                             "libraries: {LIB1: [GONE.cpy]}", "source-format: fixed"], _PROGRAM),
                                                     "'LIB1/GONE.cpy', which is not beside the test"),
        "library declared twice": ("cases/1.1.1-Rule/lib-twice.cob",
                                   _fixed(["id: lib-twice", "rules: [GR-1.1.1-1]", "accept: [85]",
                                           "libraries: {LIB1: [LT1.cpy], lib1: [LT1.cpy]}", "source-format: fixed"], _PROGRAM),
                                   "names 'lib1' twice"),
        "COPY OF a library the test does not declare": ("cases/1.1.1-Rule/lib-nolib.cob",
                                                        _fixed(["id: lib-nolib", "rules: [GR-1.1.1-1]", "accept: [85]",
                                                                "libraries: {LIB1: [LT1.cpy]}", "source-format: fixed"],
                                                               _PROGRAM[:4] + ["       COPY LT1 OF NOLIB."] + _PROGRAM[4:]),
                                                        "COPY LT1: the text is not a declared file of library NOLIB"),
        "COPY of a library text from the default library": ("cases/1.1.1-Rule/lib-default.cob",
                                                            _fixed(["id: lib-default", "rules: [GR-1.1.1-1]", "accept: [85]",
                                                                    "libraries: {LIB1: [LT1.cpy]}", "source-format: fixed"],
                                                                   _PROGRAM[:4] + ["       COPY LT1."] + _PROGRAM[4:]),
                                                            "COPY LT1: the text is not a declared file of the default library"),
        "lint numeric": ("cases/1.1.1-Rule/lint-numeric.cob",
                         _fixed(["id: lint-numeric", "rules: [GR-1.1.1-1]", "accept: [85]", "source-format: fixed"],
                                _PROGRAM[:9] + ["           DISPLAY W-N"] + _PROGRAM[9:]),
                         "DISPLAY W-N: a data item of class numeric"),
        "lint function": ("cases/1.1.1-Rule/lint-function.cob",
                          _fixed(["id: lint-function", "rules: [GR-1.1.1-1]", "accept: [85]", "source-format: fixed"],
                                 _PROGRAM[:9] + ["           DISPLAY FUNCTION LENGTH(W-A)"] + _PROGRAM[9:]),
                          "a function result"),
        "lint national": ("cases/1.1.1-Rule/lint-national.cob",
                          _fixed(["id: lint-national", "rules: [GR-1.1.1-1]", "accept: [2002]", "source-format: fixed"],
                                 _PROGRAM[:9] + ["           DISPLAY N\"AB\""] + _PROGRAM[9:]),
                          "a national-literal"),
        "lint numeric literal": ("cases/1.1.1-Rule/lint-numlit.cob",
                                 _fixed(["id: lint-numlit", "rules: [GR-1.1.1-1]", "accept: [85]",
                                         "source-format: fixed"],
                                        _PROGRAM[:9] + ["           DISPLAY 12"] + _PROGRAM[9:]), "a numeric-literal"),
        "lint upon": ("cases/1.1.1-Rule/lint-upon.cob",
                      _fixed(["id: lint-upon", "rules: [GR-1.1.1-1]", "accept: [85]", "source-format: fixed"],
                             _PROGRAM[:9] + ["           DISPLAY W-A UPON CONSOLE"] + _PROGRAM[9:]),
                      "an implementor-defined device"),
        "lint margin": ("cases/1.1.1-Rule/lint-margin.cob",
                        _fixed(["id: lint-margin", "rules: [GR-1.1.1-1]", "accept: [85]", "source-format: fixed"],
                               _PROGRAM[:-1] + ["           STOP RUN." + " " * 52 + "SEQ00001"]),
                        "program text past column 72"),
        "withdrawn": ("cases/1.1.1-Rule/withdrawn.cob",
                      _fixed(["id: withdrawn", "rules: [GR-1.1.1-1]", "accept: [85]", "source-format: fixed"],
                             ["      *> kb/Work PB1: NOT PORTABLE. The medium decides the order."] + _PROGRAM),
                      "kb/Work PB1 withdrew this test from the portable suites"),
        "the mark below the metadata block": (
            "cases/1.1.1-Rule/stray-mark.cob",
            _fixed(["id: stray-mark", "rules: [GR-1.1.1-1]", "accept: [85]", "source-format: fixed"],
                   ["      *> It reads the file back. portable: unverified (the medium)"] + _PROGRAM),
            "`portable: unverified` in a comment below the metadata block marks nothing"),
        "withdrawn at, unverified": ("cases/1.1.1-Rule/withdrawn-at.cob",
                                     _fixed(["id: withdrawn-at", "rules: [GR-1.1.1-1]", "accept: [85]",
                                             "portable: unverified", "source-format: fixed"],
                                            ["      *> NOT PORTABLE AT 85: the medium decides the order."] + _PROGRAM),
                                     "an unverified test is in no suite"),
        "withdrawn at an edition not accepted": ("cases/1.1.1-Rule/withdrawn-stray.cob",
                                                 _fixed(["id: withdrawn-stray", "rules: [GR-1.1.1-1]", "accept: [85]",
                                                         "source-format: fixed"],
                                                        ["      *> NOT PORTABLE AT 2023: the medium decides."] + _PROGRAM),
                                                 "NOT PORTABLE AT names 2023, which the test is not accepted at"),
        "no output": ("cases/1.1.1-Rule/no-output.cob",
                      _fixed(["id: no-output", "rules: [GR-1.1.1-1]", "accept: [85]", "source-format: fixed"],
                             _PROGRAM), "accepted at 85 with no expected output"),
        "orphan output": ("cases/1.1.1-Rule/orphan.2014.out", "x\n", "an expected output no accepted edition"),
        "orphan file": ("cases/1.1.1-Rule/stray.txt", "x\n", "a file no test of this folder declares"),
        "a1 unknown": ("cases/1.1.1-Rule/a1-unknown.cob",
                       _fixed(["id: a1-unknown", "rules: [GR-1.1.1-1]", "accept: [85]", "implementor-defined: [56]",
                               "source-format: fixed"], _PROGRAM), "whose values implementor-defined.json does not"),
        "requires": ("cases/1.1.1-Rule/needs.cob",
                     _fixed(["id: needs", "rules: [GR-1.1.1-1]", "accept: [85]", "requires: [A.4.99]",
                             "source-format: fixed"], _PROGRAM), "not an Annex A.4 module"),
        "requires an optional element where it is not optional": (
            "cases/1.1.1-Rule/needs-row.cob",
            _fixed(["id: needs-row", "rules: [GR-1.1.1-2]", "accept: [2002]", "requires: [c-old]",
                    "source-format: fixed"], _PROGRAM), "optional or processor-dependent at none of the test's editions (2002)"),
        "an optional element the header does not state": (
            "cases/1.1.1-Rule/unstated.cob",
            _fixed(["id: unstated", "rules: [GR-1.1.1-1]", "accept: [2002, 2014]", "source-format: fixed"],
                   _PROGRAM[:9] + ["           RESUME AT NEXT STATEMENT"] + _PROGRAM[9:]),
            "the program uses A.4.12, optional, processor-dependent or (`A.1-<n>`) the implementor's to define at an edition of the test"),
        "checking enabled, the detection not named": (
            "cases/1.1.1-Rule/checks.cob",
            _fixed(["id: checks", "rules: [GR-1.1.1-4]", "accept: {from: 2023}", "source-format: fixed"],
                   ["       >>TURN EC-BOUND-SUBSCRIPT CHECKING ON"] + _PROGRAM),
            "it enables checking for EC-BOUND-SUBSCRIPT: name A.3-46 in requires"),
        "misfiled": ("cases/1.1.1-Rule/misfiled.cob",
                     _fixed(["id: misfiled", "rules: [RV-2.2.2-1]", "accept: [85]", "source-format: fixed"], _PROGRAM),
                     "filed under clause 1.1.1, which none of its rules belongs to"),
        "accept list through the newest edition": (
            "cases/1.1.1-Rule/run-list.cob",
            _fixed(["id: run-list", "rules: [GR-1.1.1-1]", "accept: [2014, 2023]", "source-format: fixed"], _PROGRAM),
            "accept lists every edition from 2014 on: write {from: 2014}"),
        "accept from an unknown edition": (
            "cases/1.1.1-Rule/from-unknown.cob",
            _fixed(["id: from-unknown", "rules: [GR-1.1.1-1]", "accept: {from: 1974}", "source-format: fixed"], _PROGRAM),
            "from names '1974', not one of 85, 2002, 2014, 2023"),
        "accept map with another key": (
            "cases/1.1.1-Rule/from-until.cob",
            _fixed(["id: from-until", "rules: [GR-1.1.1-1]", "accept: {from: 85, until: 2002}", "source-format: fixed"],
                   _PROGRAM),
            "an edition map is {from: <edition>}"),
        "flag at list through the newest edition": (
            "cases/1.1.1-Rule/flag-run-list.cob",
            _fixed(["id: flag-run-list", "rules: [SR-1.1.1-1]", "flag: {kind: syntax, at: [2002, 2014, 2023]}",
                    "control: accepted", "source-format: fixed"], _PROGRAM[:9] + ["<<         MOVE 1 TO W-A"] + _PROGRAM[9:]),
            "flag at lists every edition from 2002 on: write {from: 2002}"),
        "an id qualified with the newest edition": (
            "cases/1.1.1-Rule/qualified-newest.cob",
            _fixed(["id: qualified-newest", "rules: [GR-1.1.1-1@2023]", "accept: [85]", "source-format: fixed"], _PROGRAM),
            "is qualified with '2023'"),
        "a qualified id past its band": (
            "cases/1.1.1@2002-Rule/qualified-late.cob",
            _fixed(["id: qualified-late", "rules: [GR-1.1.1-7@2002]", "accept: {from: 2002}", "source-format: fixed"], _PROGRAM),
            "accepted at 2014, where GR-1.1.1-7@2002 does not exist (its band is 85,2002)"),
        "a qualified id in an unqualified folder": (
            "cases/1.1.1-Rule/qualified-here.cob",
            _fixed(["id: qualified-here", "rules: [GR-1.1.1-7@2002]", "accept: [85]", "source-format: fixed"], _PROGRAM),
            "filed under clause 1.1.1, which none of its rules belongs to"),
        "older band": ("cases/VI.1.1@1985-Rule/older-band.cob",
                       _fixed(["id: older-band", "rules: [1985-GR-VI.1.1.4-1]", "accept: [85, 2002]",
                               "source-format: fixed"], _PROGRAM),
                       "accepted at 2002, where 1985-GR-VI.1.1.4-1 does not exist (its band is 85)"),
        "an older rule at none of its editions": (
            "cases/VI.1.1@1985-Rule/older-absent.cob",
            _fixed(["id: older-absent", "rules: [1985-GR-VI.1.1.4-1, GR-1.1.1-1]", "accept: [2002]", "source-format: fixed"],
                   _PROGRAM), "accepted at 2002, where 1985-GR-VI.1.1.4-1 does not exist (its band is 85)"),
        "older rule, newer folder": ("cases/1.1.1-Rule/older-here.cob",
                                     _fixed(["id: older-here", "rules: [1985-GR-VI.1.1.4-1]", "accept: [85]",
                                             "source-format: fixed"], _PROGRAM),
                                     "filed under clause 1.1.1, which none of its rules belongs to"),
        "newer rule, older folder": ("cases/VI.1.1@1985-Rule/newer-here.cob",
                                     _fixed(["id: newer-here", "rules: [GR-1.1.1-1]", "accept: [85]",
                                             "source-format: fixed"], _PROGRAM),
                                     "filed under clause VI.1.1 of 1985, which none of its rules belongs to"),
        "no rules outside _unassigned": ("cases/1.1.1-Rule/norules.cob",
                                         _fixed(["id: norules", "rules: []", "accept: [85]", "source-format: fixed"],
                                                _PROGRAM), "a test with no rules belongs in _unassigned/"),
        "folder": ("cases/COMPUTE/folder.cob", _fixed(["id: folder", "rules: [GR-1.1.1-1]", "accept: [85]",
                                                       "source-format: fixed"], _PROGRAM), "a clause folder is named"),
        "store witness not cited": ("cases/2.2.2-Rule/uncited.cob",
                                    _fixed(["id: uncited", "rules: [SR-2.2.2-1]", "accept: [2002]",
                                            "source-format: fixed"], _PROGRAM),
                                    "the inventory names this test as a witness of SR-2.2.2-2"),
        "free at 85": ("cases/2.2.2-Free/free85.cob",
                       "*>--- conformance-case\n*> id: free85\n*> rules: [RV-2.2.2-1]\n*> accept: [85]\n"
                       "*> source-format: free\n*>---\nSTOP RUN.\n", "free form at 85"),
        "format mismatch": ("cases/1.1.1-Rule/mismatch.cob",
                            _fixed(["id: mismatch", "rules: [GR-1.1.1-1]", "accept: [85]", "source-format: free"],
                                   _PROGRAM), "the metadata block is written in fixed form"),
        "format after a directive": ("cases/1.1.1-Rule/led.cob",
                                     ">>SOURCE FORMAT IS FREE\n" + _fixed(
                                         ["id: led", "rules: [GR-1.1.1-1]", "accept: [2002]", "source-format: fixed"],
                                         _PROGRAM), "in fixed form after a directive that gives free form"),
        "unknown field": ("cases/1.1.1-Rule/field.cob",
                          _fixed(["id: field", "rules: [GR-1.1.1-1]", "accept: [85]", "reject: [85]",
                                  "source-format: fixed"], _PROGRAM), "unknown field 'reject'"),
        "unsorted": ("cases/1.1.1-Rule/unsorted.cob",
                     _fixed(["id: unsorted", "rules: [GR-1.1.1-1]", "accept: [2002, 85]", "source-format: fixed"],
                            _PROGRAM), "lists its editions in ascending order"),
        "neither": ("cases/1.1.1-Rule/neither.cob",
                    _fixed(["id: neither", "rules: [GR-1.1.1-1]", "source-format: fixed"], _PROGRAM),
                    "neither accepted nor flagged"),
        "undiagnosed": ("cases/1.1.1-Rule/undiagnosed.cob",
                        _fixed(["id: undiagnosed", "rules: [SR-1.1.1-1]", "flag: {kind: syntax, at: [85]}",
                                "control: ok", "source-format: fixed"],
                               _PROGRAM[:9] + ["<<         MOVE 1 TO W-A"] + _PROGRAM[9:]),
                        "needs a file wiseowl/diagnostics/<id>.json"),
        "control without flag": ("cases/1.1.1-Rule/ctl-unflagged.cob",
                                 _fixed(["id: ctl-unflagged", "rules: [GR-1.1.1-1]", "accept: [85]", "control: ok",
                                         "source-format: fixed"], _PROGRAM), "this test is not flagged"),
        "accepted and flagged": ("cases/1.1.1-Rule/both.cob",
                                 _fixed(["id: both", "rules: [SR-1.1.1-1]", "accept: [85]",
                                         "flag: {kind: syntax, at: [85]}", "control: ok", "source-format: fixed"],
                                        _PROGRAM[:9] + ["<<         MOVE 1 TO W-A"] + _PROGRAM[9:]),
                                 "accepted and flagged at 85"),
        "an archaic element flagged at 85": (
            "cases/1.1.1-Rule/el-85.cob",
            _fixed(["id: el-85", "rules: [GR-1.1.1-1]", "accept: [85]", "flag: {kind: archaic, at: [85]}", "control: dir-ctl", "source-format: fixed"],
                   _PROGRAM[:9] + ["<<         NEXT SENTENCE."] + _PROGRAM[9:]),
            "flag archaic at 85, whose text has no such mechanism"),
        "an element test whose marked place holds no element": (
            "cases/1.1.1-Rule/el-none.cob",
            _fixed(["id: el-none", "rules: [GR-1.1.1-1]", "accept: [2023]", "flag: {kind: obsolete, at: [2023]}", "control: dir-ctl", "source-format: fixed"],
                   _PROGRAM[:9] + ["<<         MOVE W-A TO W-A"] + _PROGRAM[9:]),
            "its marked place holds no element"),
        "an element test whose marked place holds an element of the other kind": (
            "cases/1.1.1-Rule/el-kind.cob",
            _fixed(["id: el-kind", "rules: [GR-1.1.1-1]", "accept: [2023]", "flag: {kind: obsolete, at: [2023]}", "control: dir-ctl", "source-format: fixed"],
                   _PROGRAM[:9] + ["<<         EXIT PROGRAM."] + _PROGRAM[9:]),
            "its marked place holds archaic"),
        "an element test whose control's place holds an element": (
            "cases/1.1.1-Rule/el-both.cob",
            _fixed(["id: el-both", "rules: [GR-1.1.1-1]", "accept: [2023]", "flag: {kind: archaic, at: [2023]}", "control: el-ctl", "source-format: fixed"],
                   _PROGRAM[:9] + ["<<         EXIT PROGRAM."] + _PROGRAM[9:]),
            "that of its control el-ctl archaic"),
        "a directive's flag where the test is not accepted": (
            "cases/1.1.1-Rule/dir-late.cob",
            _fixed(["id: dir-late", "rules: [GR-1.1.1-1]", "accept: [2014]", "flag: {kind: directive, at: [2002, 2014]}",
                    "control: dir-ctl", "source-format: fixed"], _PROGRAM[:9] + ["<<         MOVE W-A TO W-A"] + _PROGRAM[9:]),
            "flag directive at 2002, where the test is not accepted"),
        "a directive's flag at 85": (
            "cases/1.1.1-Rule/dir-85.cob",
            _fixed(["id: dir-85", "rules: [GR-1.1.1-1]", "accept: [85]", "flag: {kind: directive, at: [85]}",
                    "control: dir-ctl", "source-format: fixed"], _PROGRAM[:9] + ["<<         MOVE W-A TO W-A"] + _PROGRAM[9:]),
            "at 85, whose text has no such mechanism"),
        "a directive's control that marks no line": (
            "cases/1.1.1-Rule/dir-blind.cob",
            _fixed(["id: dir-blind", "rules: [GR-1.1.1-1]", "accept: [2002]", "flag: {kind: directive, at: [2002]}",
                    "control: ok", "source-format: fixed"], _PROGRAM[:9] + ["<<         MOVE W-A TO W-A"] + _PROGRAM[9:]),
            "control ok marks no line"),
        "flag kind": ("cases/1.1.1-Rule/loud.cob",
                      _fixed(["id: loud", "rules: [SR-1.1.1-1]", "flag: {kind: loud, at: [85]}", "control: ok",
                              "source-format: fixed"], _PROGRAM), "flag kind is one of"),
        "flag syntax on an AR row": ("cases/1.1.1-Rule/ar-flag.cob",
                                     _fixed(["id: ar-flag", "rules: [AR-1.1.1-1]", "flag: {kind: syntax, at: [85]}",
                                             "control: ok", "source-format: fixed"],
                                            _PROGRAM[:9] + ["<<         MOVE 1 TO W-A"] + _PROGRAM[9:]),
                                     "witnessing the argument rule AR-1.1.1-1: state why"),
        "flag syntax on an RV row": ("cases/1.1.1-Rule/rv-flag.cob",
                                     _fixed(["id: rv-flag", "rules: [RV-1.1.1-1]", "flag: {kind: syntax, at: [85]}",
                                             "control: ok", "source-format: fixed"], _PROGRAM[:9] + ["<<         MOVE 3 TO W-A"] + _PROGRAM[9:]),
                                     "witnessing the returned-value rule RV-1.1.1-1: state why"),
        "flag syntax on a documentation row": ("cases/1.1.1-Rule/doc-flag.cob",
                                     _fixed(["id: doc-flag", "rules: [DOC-A.1-9]", "flag: {kind: syntax, at: [85], why: \"x\"}",
                                             "control: ok", "source-format: fixed"],
                                            _PROGRAM[:9] + ["<<         MOVE 1 TO W-A"] + _PROGRAM[9:]),
                                     "only syntax rules and general formats"),
        "flagged outside the band": ("cases/1.1.1-Rule/early-flag.cob",
                                     _fixed(["id: early-flag", "rules: [SR-1.1.1-2]", "flag: {kind: syntax, at: [85]}",
                                             "control: ok", "source-format: fixed"],
                                            _PROGRAM[:9] + ["<<         MOVE 1 TO W-A"] + _PROGRAM[9:]),
                                     "flagged at 85, where SR-1.1.1-2 does not exist"),
        "unverified control": ("cases/1.1.1-Rule/weak-ctl.cob",
                               _fixed(["id: weak-ctl", "rules: [SR-1.1.1-1]", "flag: {kind: syntax, at: [85]}",
                                       "control: rough", "source-format: fixed"],
                                      _PROGRAM[:9] + ["<<         MOVE 1 TO W-A"] + _PROGRAM[9:]),
                               "is not a cleared suite test"),
        "missing declared file": ("cases/1.1.1-Rule/gone.cob",
                                  _fixed(["id: gone", "rules: [GR-1.1.1-1]", "accept: [85]", "files: [GONE.cpy]",
                                          "source-format: fixed"], _PROGRAM), "which is not beside the test"),
        "exception observed in a copybook at 85": ("cases/1.1.1-Rule/ECCPY.cpy",
                                                   "           IF FUNCTION EXCEPTION-STATUS = SPACE CONTINUE "
                                                   "END-IF.\n", "run-time expectation"),
        "lint margin in a copybook": ("cases/1.1.1-Rule/MRGCPY.cpy",
                                      "       01 W-C PIC X." + " " * 52 + "PIC 9(3)\n",
                                      "program text past column 72"),
        "lint display in a copybook": ("cases/1.1.1-Rule/DSPCPY.cpy", "           DISPLAY W-N\n",
                                       "DISPLAY W-N: a data item of class numeric"),
        "a profile claiming no module of the standard": (
            "profiles/vendor.json", json.dumps({"compiler": "vendor", "editions": ["85"], "modules": {"A.4.99": "x"},
                                                "implementor-defined": {"9": "one"}}),
            "A.4.99 is not an Annex A.4 module of the standard"),
        "a profile claiming a construct row no edition makes optional": (
            "profiles/rowclaim.json", json.dumps({"compiler": "rowclaim", "editions": ["85"], "constructs": {"c-2002": "x"},
                                                  "implementor-defined": {"9": "one"}}),
            "c-2002 is no construct row that records the editions where its element is optional"),
        "a profile with no value of an enumerated A.1 item": (
            "profiles/silent.json", json.dumps({"compiler": "silent", "editions": ["85"]}),
            "states no value of Annex A.1 item 9"),
        "a baseline of no adapter": (
            "baselines/nobody/85/ok.json", json.dumps({"verdict": "PASS"}), "a baseline of 'nobody', which has no adapter"),
        "a baseline holding a file where a compiler's directory belongs": (
            "baselines/stray.json", json.dumps({"compiler": "stray", "verdicts": {"85": {"ok": "PASS"}}}),
            "a file where a record of one file per test belongs"),
        "a measurement failure with no cause": (
            "measurements/silent/85/nobody.json", json.dumps({"verdict": "FAIL"}), "a FAIL with no bucket and cause"),
        "a measurement header naming no complete editions": (
            "measurements/silent/record.json", json.dumps({"version": "silent 1"}), "the record's header holds version"),
        "a status read holding a file where an edition's directory belongs": (
            "wiseowl/status-reads/2002.json", json.dumps({"reading": "x", "tests": {}}),
            "a record holds one directory per edition"),
        "build in a suite test": ("cases/1.1.1-Rule/bld-suite.cob",
                                  _fixed(["id: bld-suite", "rules: [GR-1.1.1-1]", "accept: [85]", "files: [CPY1.cpy]",
                                          "build: [CPY1.cpy]", "source-format: fixed"], _PROGRAM),
                                  "build is a WiseOwl-only field"),
        "build names an undeclared file": ("wiseowl/cases/1.1.1-Rule/bld-undeclared.cob",
                                           _fixed(["id: bld-undeclared", "rules: [GR-1.1.1-1]", "accept: {from: 2023}",
                                                   "files: [U1.cbl]", "build: [U2.cbl]", "source-format: fixed"],
                                                  _PROGRAM), "which is not a declared file of this test"),
        "build compiles two units into one output before the test": (
            "wiseowl/cases/1.1.1-Rule/bld-twice.cob",
            _fixed(["id: bld-twice", "rules: [GR-1.1.1-1]", "accept: {from: 2023}", "files: [U1.cbl, U2.cbl]",
                    "build: [\"U1.cbl > Lib\", \"U2.cbl > lib\"]", "source-format: fixed"], _PROGRAM),
            "compiles two units into 'lib' before {self}"),
        "build over the test's own program": (
            "wiseowl/cases/1.1.1-Rule/bld-own.cob",
            _fixed(["id: bld-own", "rules: [GR-1.1.1-1]", "accept: {from: 2023}", "files: [U1.cbl]",
                    "build: [\"U1.cbl > BLD-OWN\"]", "source-format: fixed"], _PROGRAM),
            "is the test's own program"),
        "build with a bad output base name": (
            "wiseowl/cases/1.1.1-Rule/bld-name.cob",
            _fixed(["id: bld-name", "rules: [GR-1.1.1-1]", "accept: {from: 2023}", "files: [U1.cbl]",
                    "build: [\"U1.cbl > a/b\"]", "source-format: fixed"], _PROGRAM),
            "an output base name is letters"),
        "build naming {self} twice": (
            "wiseowl/cases/1.1.1-Rule/bld-self.cob",
            _fixed(["id: bld-self", "rules: [GR-1.1.1-1]", "accept: {from: 2023}", "files: [U1.cbl]",
                    "build: [\"{self}\", U1.cbl, \"{self}\"]", "source-format: fixed"], _PROGRAM),
            "names {self} twice"),
        "servers in a suite test": ("cases/1.1.1-Rule/srv-suite.cob",
                                    _fixed(["id: srv-suite", "rules: [GR-1.1.1-1]", "accept: [85]", "files: [CPY1.cpy]",
                                            "servers: {SRV: CPY1.cpy}", "source-format: fixed"], _PROGRAM),
                                    "servers is a WiseOwl-only field"),
        "servers names an undeclared file": (
            "wiseowl/cases/1.1.1-Rule/srv-undeclared.cob",
            _fixed(["id: srv-undeclared", "rules: [GR-1.1.1-1]", "accept: {from: 2023}", "files: [U1.cbl]",
                    "servers: {SRV: U2.cbl}", "source-format: fixed"], _PROGRAM),
            "which is not a declared file of this test"),
        "servers names a server twice": (
            "wiseowl/cases/1.1.1-Rule/srv-twice.cob",
            _fixed(["id: srv-twice", "rules: [GR-1.1.1-1]", "accept: {from: 2023}", "files: [U1.cbl, U2.cbl]",
                    "servers: {SRV: U1.cbl, \"srv  \": U2.cbl}", "source-format: fixed"], _PROGRAM),
            "names 'srv  ' twice"),
        "servers with a blank name": (
            "wiseowl/cases/1.1.1-Rule/srv-blank.cob",
            _fixed(["id: srv-blank", "rules: [GR-1.1.1-1]", "accept: {from: 2023}", "files: [U1.cbl]",
                    "servers: {\"  \": U1.cbl}", "source-format: fixed"], _PROGRAM),
            "a server name is not blank"),
        "servers with an empty map": (
            "wiseowl/cases/1.1.1-Rule/srv-empty.cob",
            _fixed(["id: srv-empty", "rules: [GR-1.1.1-1]", "accept: {from: 2023}", "servers: {}", "source-format: fixed"], _PROGRAM),
            "servers names at least one server"),
        "servers whose assembly is the test's own": (
            "wiseowl/cases/1.1.1-Rule/srv-own.cob",
            _fixed(["id: srv-own", "rules: [GR-1.1.1-1]", "accept: {from: 2023}", "files: [srv-own.cbl]",
                    "servers: {SRV: srv-own.cbl}", "source-format: fixed"], _PROGRAM),
            "whose assembly 'srv-own' is the test's own program"),
        "servers whose assembly is a build step's": (
            "wiseowl/cases/1.1.1-Rule/srv-built.cob",
            _fixed(["id: srv-built", "rules: [GR-1.1.1-1]", "accept: {from: 2023}", "files: [U1.cbl, U2.cbl]",
                    "build: [\"U2.cbl > U1\"]", "servers: {SRV: U1.cbl}", "source-format: fixed"], _PROGRAM),
            "a build step's output"),
        "servers mapping to a non-file": (
            "wiseowl/cases/1.1.1-Rule/srv-nonfile.cob",
            _fixed(["id: srv-nonfile", "rules: [GR-1.1.1-1]", "accept: {from: 2023}", "files: [U1.cbl]",
                    "servers: {SRV: [U1.cbl]}", "source-format: fixed"], _PROGRAM),
            "maps to a declared file"),
        "environment in a suite test": ("cases/1.1.1-Rule/env-suite.cob",
                                        _fixed(["id: env-suite", "rules: [GR-1.1.1-1]", "accept: [85]",
                                                "environment: {WISEOWL_COBOL_X1: a}", "source-format: fixed"], _PROGRAM),
                                        "environment is a WiseOwl-only field"),
        "environment on a test no edition accepts": (
            "wiseowl/cases/1.1.1-Rule/env-unrun.cob",
            _fixed(["id: env-unrun", "rules: [GR-1.1.1-1]", "environment: {WISEOWL_COBOL_X1: a}", "source-format: fixed"], _PROGRAM),
            "environment on a test no edition accepts"),
        **{label: (f"wiseowl/cases/1.1.1-Rule/{test_id}.cob",
                   _fixed([f"id: {test_id}", "rules: [GR-1.1.1-1]", "accept: {from: 2023}", f"environment: {value}",
                           "source-format: fixed"], _PROGRAM), want)
           for label, (test_id, value, want) in {
               "environment with an empty map": ("env-empty", "{}", "environment names at least one variable"),
               "environment naming a variable outside the runtime's": (
                   "env-path", "{PATH: x}", "'PATH' is not a runtime variable"),
               "environment naming a lower-case variable": (
                   "env-lower", "{wiseowl_cobol_x: x}", "'wiseowl_cobol_x' is not a runtime variable"),
               "environment naming the prefix alone": (
                   "env-prefix", "{WISEOWL_COBOL_: x}", "'WISEOWL_COBOL_' is not a runtime variable"),
               "environment with a blank name": ("env-blank", "{\"  \": x}", "a variable name is not blank"),
               "environment naming a variable the runner sets": (
                   "env-pinned", "{WISEOWL_COBOL_MCS: x}", "is set by the runner"),
               "environment naming a pinned locale": (
                   "env-locale", "{WISEOWL_COBOL_USER_LOCALE: x}", "is set by the runner"),
               "environment with an empty value": ("env-novalue", "{WISEOWL_COBOL_X1: \"\"}", "a non-empty value"),
               "environment with a list for a value": ("env-list", "{WISEOWL_COBOL_X1: [a]}", "a non-empty value"),
               "environment naming a variable twice": (
                   "env-twice", "{WISEOWL_COBOL_X1: a, WISEOWL_COBOL_X1: b}", "the key 'WISEOWL_COBOL_X1' twice"),
           }.items()},
        **{label: (f"wiseowl/cases/1.1.1-Rule/{test_id}.cob",
                   _fixed([f"id: {test_id}", "rules: [GR-1.1.1-4]", "accept: {from: 2023}", *header, "source-format: fixed"],
                          program), want)
           for label, (test_id, header, program, want) in {
               "stdin names a missing file": ("rf-gone", ["stdin: gone.in"], _PROGRAM, "which is not beside the test"),
               "stdin holding a CR LF": ("rf-crlf", ["stdin: crlf.in"], _PROGRAM, "holds LF line ends alone"),
               "stdin that is a path": ("rf-path", ["stdin: sub/x.in"], _PROGRAM, "a file beside the test, not a path"),
               "stdin that is also a declared file": ("rf-twice-file", ["files: [U1.cbl]", "stdin: U1.cbl"], _PROGRAM,
                                                     "a file plays one part in the run"),
               "stdin declared twice": ("rf-twice", ["stdin: fed.in", "stdin: fed.in"], _PROGRAM,
                                        "the field 'stdin' twice"),
               "a compilation of an undeclared file": ("rf-undeclared", ["compilations: [GONE.cbl, \"{self}\"]"], _PROGRAM,
                                                       "'GONE.cbl', which is not a declared file"),
               "a compilation that asks for something else": ("rf-asks", ["files: [fed.in]", "compilations: [\"fed.in updates\", \"{self}\"]"],
                                                              _PROGRAM, "a file, then update and check, each at most once"),
               "a test's own compilation that is not the last": ("rf-first", ["files: [fed.in]", "compilations: [\"{self}\", fed.in]"],
                                                                 _PROGRAM, "at least one unit and then {self}"),
               "a termination of no known kind": ("rf-ends", ["termination: abnormal"], _PROGRAM, "termination is normal or error, not 'abnormal'"),
               "an output file whose expected content is missing": (
                   "rf-nox", ["output-file: {name: R.DAT, expected: gone.exp}"], _PROGRAM,
                   "output-file expected names 'gone.exp', which is not beside the test"),
               "an output file named by a path": (
                   "rf-opath", ["output-file: {name: ../R.DAT, expected: fed.R.exp}"], _PROGRAM,
                   "output-file name is a file beside the test, not a path"),
               "an output file whose expected content ends in .out": (
                   "rf-dotout", ["output-file: {name: R.DAT, expected: fed.out}"], _PROGRAM, "which names a test's expected"),
               "an output file with a missing key": (
                   "rf-key", ["output-file: {name: R.DAT}"], _PROGRAM, "output-file is `{name:"),
               "an output file with a third key": (
                   "rf-key3", ["output-file: {name: R.DAT, expected: fed.R.exp, extra: x}"], _PROGRAM,
                   "output-file is `{name:"),
               "an output file declared twice": (
                   "rf-otwice", ["output-file: {name: R.DAT, expected: fed.R.exp}",
                                 "output-file: {name: R.DAT, expected: fed.R.exp}"], _PROGRAM,
                   "the field 'output-file' twice"),
               "an output file whose expected content is also a declared file": (
                   "rf-expfile", ["files: [U1.cbl]", "output-file: {name: R.DAT, expected: U1.cbl}"], _PROGRAM,
                   "`files` declares its expected content"),
               "an output file that is also the standard input": (
                   "rf-same", ["stdin: fed.in", "output-file: {name: fed.in, expected: fed.R.exp}"], _PROGRAM,
                   "`stdin` names it"),
               "an ACCEPT of the input device, a transfer rule and no declared input": (
                   "rf-accept", [], _ACCEPTING, "with no `stdin` declared"),
               "a result line of several operands in a test that shows a screen": (
                   "rf-operands", [], _screened("           DISPLAY RESULT-GAP", "           DISPLAY \"OK \" W-A"),
                   "a DISPLAY of 2 operands: a result line is ONE operand"),
               "a result line with no gap before it in a test that shows a screen": (
                   "rf-gap", [], _screened("           DISPLAY W-A"), "a result line with no DISPLAY RESULT-GAP directly before it"),
               "an ACCEPT FROM CONSOLE, a transfer rule and no declared input": (
                   "rf-console", [], _PROGRAM[:9] + ["           ACCEPT W-A FROM CONSOLE"] + _PROGRAM[9:],
                   "with no `stdin` declared"),
               "an ACCEPT FROM a mnemonic-name of the input device, a transfer rule and no declared input": (
                   "rf-mnemonic", [], _PROGRAM[:2] + ["       ENVIRONMENT DIVISION.", "       CONFIGURATION SECTION.",
                                                      "       SPECIAL-NAMES.", "           SYSIN IS SIN."] + _PROGRAM[2:9]
                   + ["           ACCEPT W-A FROM SIN"] + _PROGRAM[9:], "with no `stdin` declared"),
           }.items()},
        "a termination on a test no edition accepts": (
            "wiseowl/cases/1.1.1-Rule/rf-ends-unrun.cob",
            _fixed(["id: rf-ends-unrun", "rules: [GR-1.1.1-4]", "termination: error", "source-format: fixed"], _PROGRAM), "it is never run, so nothing ends"),
        "compilations at 85": (
            "wiseowl/cases/1.1.1-Rule/rf-85.cob",
            _fixed(["id: rf-85", "rules: [GR-1.1.1-4]", "accept: {from: 85}", "files: [fed.in]", "compilations: [fed.in, \"{self}\"]",
                    "source-format: fixed"], _PROGRAM), "compilations at 85, whose text has no external repository"),
        "a termination at an edition whose text asks for no indication": (
            "wiseowl/cases/1.1.1-Rule/rf-ends-85.cob",
            _fixed(["id: rf-ends-85", "rules: [GR-1.1.1-4]", "accept: {from: 85}", "termination: normal", "source-format: fixed"], _PROGRAM),
            "termination at 85, whose text asks for no indication"),
        "stdin on a test no edition accepts": ("wiseowl/cases/1.1.1-Rule/rf-unrun.cob",
                                               _fixed(["id: rf-unrun", "rules: [GR-1.1.1-4]", "stdin: fed.in",
                                                       "source-format: fixed"], _PROGRAM), "no edition accepts"),
        "a reading of a test that does not exist": (
            f"readings/{'a' * 16}.json",
            json.dumps({"rule-digest": "a" * 16, "parts": [{"id": "rule", "text": "x", "observable": "yes", "restricts": "no"}],
                        "pairs": [{"test": "no-such-test", "test-digest": "0" * 16, "shows": [], "how": "read", "reader": "r"}]}),
            "names the test 'no-such-test', which does not exist"),
        "duplicate id": ("wiseowl/cases/1.1.1-Rule/ok.cob",
                         _fixed(["id: ok", "rules: [GR-1.1.1-1]", "accept: [85]", "source-format: fixed"], _PROGRAM),
                         "is also"),
    }
    base = {
        "cases/1.1.1-Rule/ok.cob": _fixed(["id: ok", "rules: [GR-1.1.1-1]", "accept: {from: 85}",
                                           "source-format: fixed"], _PROGRAM),
        "cases/1.1.1-Rule/ok.out": "OK ABC  0\n",
        "cases/1.1.1-Rule/per-edition-ok.cob": _fixed(["id: per-edition-ok", "rules: [GR-1.1.1-2]", "accept: [2002]",
                                                       "source-format: fixed"], _PROGRAM),
        "cases/1.1.1-Rule/per-edition-ok.out": "x\n",
        "cases/1.1.1-Rule/orphan.cob": _fixed(["id: orphan", "rules: [GR-1.1.1-1]", "accept: [85]",
                                               "source-format: fixed"], _PROGRAM),
        "cases/1.1.1-Rule/orphan.out": "x\n",
        "cases/1.1.1-Rule/no-header.out": "x\n",
    }
    for name in ("wrong-name", "unknown-rule", "no-format", "band", "construct", "facility", "late-band", "removed", "what",
                 "copy-undeclared",
                 "lint-numeric", "lint-function", "lint-numlit", "lint-upon", "lint-margin", "a1-unknown", "needs",
                 "misfiled", "norules", "mismatch", "field", "unsorted", "runtime", "stray"):
        base[f"cases/1.1.1-Rule/{name}.out"] = "x\n"
    for name in ("lib-badname", "lib-path", "lib-gone", "lib-twice", "lib-nolib", "lib-default"):
        base[f"cases/1.1.1-Rule/{name}.out"] = "x\n"
    for name in ("older-here",):
        base[f"cases/1.1.1-Rule/{name}.out"] = "x\n"
    for name in ("older-band", "newer-here"):
        base[f"cases/VI.1.1@1985-Rule/{name}.out"] = "x\n"
    base["cases/1.1.1-Rule/band.2002.out"] = "x\n"
    base["cases/1.1.1-Rule/construct.2002.out"] = "x\n"
    base["cases/1.1.1-Rule/removed.2002.out"] = "x\n"
    base["cases/1.1.1-Rule/runtime.2002.out"] = "x\n"
    base["cases/1.1.1-Rule/unsorted.2002.out"] = "x\n"
    base["cases/1.1.1-Rule/lint-national.out"] = "x\n"
    base["cases/2.2.2-Free/free85.out"] = "x\n"
    base["cases/COMPUTE/folder.out"] = "x\n"
    base["wiseowl/cases/1.1.1-Rule/ok.out"] = "x\n"
    base["cases/1.1.1-Rule/bld-suite.out"] = "x\n"
    for name in ("bld-undeclared", "bld-twice", "bld-own", "bld-name", "bld-self"):
        base[f"wiseowl/cases/1.1.1-Rule/{name}.out"] = "x\n"
    for name in ("rf-gone", "rf-crlf", "rf-path", "rf-twice-file", "rf-nox", "rf-opath", "rf-dotout", "rf-key", "rf-key3",
                 "rf-same", "rf-accept", "rf-console", "rf-mnemonic"):
        base[f"wiseowl/cases/1.1.1-Rule/{name}.out"] = "x\n"
    base["wiseowl/cases/1.1.1-Rule/crlf.in"] = "a\r\nb\r\n"
    base["wiseowl/cases/1.1.1-Rule/fed.in"] = "L1\n"
    base["wiseowl/cases/1.1.1-Rule/fed.R.exp"] = "A\n"
    base["wiseowl/cases/1.1.1-Rule/fed.out"] = "x\n"
    base["wiseowl/cases/1.1.1-Rule/U1.cbl"] = "       IDENTIFICATION DIVISION.\n"
    base["wiseowl/cases/1.1.1-Rule/U2.cbl"] = "       IDENTIFICATION DIVISION.\n"
    for name in ("ctl-unflagged", "gone", "ec-copy", "copy-margin", "copy-display", "dir-late", "dir-85", "dir-blind", "dir-ctl",
                 "el-85", "el-none", "el-kind", "el-both", "el-ctl"):
        base[f"cases/1.1.1-Rule/{name}.out"] = "x\n"
    base["cases/1.1.1-Rule/dir-ctl.cob"] = _fixed(["id: dir-ctl", "rules: [GR-1.1.1-1]", "accept: {from: 85}", "source-format: fixed"],
                                                  _PROGRAM[:9] + ["<<         MOVE W-A TO W-A"] + _PROGRAM[9:])
    base["cases/1.1.1-Rule/unclaimed.cob"] = _fixed(["id: unclaimed", "rules: [GR-1.1.1-1]", "accept: {from: 2023}", "requires: [A.3-2]",
                                                     "source-format: fixed"], _PROGRAM)
    base["cases/1.1.1-Rule/unclaimed.out"] = "x\n"
    base["cases/1.1.1-Rule/el-ctl.cob"] = _fixed(["id: el-ctl", "rules: [GR-1.1.1-1]", "accept: [2023]", "source-format: fixed"],
                                                 _PROGRAM[:9] + ["<<         EXIT PROGRAM."] + _PROGRAM[9:])
    base["cases/1.1.1-Rule/ec-copy.cob"] = _fixed(["id: ec-copy", "rules: [GR-1.1.1-1]", "accept: [85]",
                                                   "files: [ECCPY.cpy]", "source-format: fixed"],
                                                  _PROGRAM[:9] + ["           COPY ECCPY."] + _PROGRAM[9:])
    base["cases/1.1.1-Rule/copy-margin.cob"] = _fixed(["id: copy-margin", "rules: [GR-1.1.1-1]", "accept: [85]",
                                                       "files: [MRGCPY.cpy]", "source-format: fixed"],
                                                      _PROGRAM[:5] + ["       COPY MRGCPY."] + _PROGRAM[5:])
    base["cases/1.1.1-Rule/copy-display.cob"] = _fixed(["id: copy-display", "rules: [GR-1.1.1-1]", "accept: [85]",
                                                        "files: [DSPCPY.cpy]", "source-format: fixed"],
                                                       _PROGRAM[:9] + ["           COPY DSPCPY."] + _PROGRAM[9:])
    base["cases/1.1.1-Rule/copy-stray.cob"] = _fixed(["id: copy-stray", "rules: [GR-1.1.1-1]", "accept: [85]",
                                                      "files: [STRAY.cpy]", "source-format: fixed"], _PROGRAM[:9] + ["           COPY STRAY."] + _PROGRAM[9:])
    base["cases/1.1.1-Rule/copy-stray.out"] = "OK ABC  0\n"
    base["cases/1.1.1-Rule/rough.cob"] = _fixed(["id: rough", "rules: [GR-1.1.1-1]", "accept: [85]",
                                                 "portable: unverified", "source-format: fixed"], _PROGRAM)
    base["cases/1.1.1-Rule/rough.out"] = "x\n"
    # A control of a `syntax` test that marks the same place (§3.2).
    base["cases/1.1.1-Rule/marked-ok.cob"] = _fixed(
        ["id: marked-ok", "rules: [GR-1.1.1-1]", "accept: [85]", "source-format: fixed"],
        _PROGRAM[:9] + ["<<         MOVE \"ABC\" TO W-A"] + _PROGRAM[9:])
    base["cases/1.1.1-Rule/marked-ok.out"] = "OK ABC  0\n"
    base["cases/1.1.1-Rule/marked-flag.cob"] = _fixed(
        ["id: marked-flag", "rules: [SR-1.1.1-1]", "flag: {kind: syntax, at: [85]}", "control: marked-ok", "source-format: fixed"],
        _PROGRAM[:9] + ["<<         MOVE 1 TO W-A"] + _PROGRAM[9:])
    base["cases/VI.1.1@1985-Rule/two-editions.cob"] = _fixed(
        ["id: two-editions", "rules: [1985-GR-VI.1.1.4-1, GR-1.1.1-1]", "accept: [85, 2002]", "source-format: fixed"], _PROGRAM)
    base["cases/VI.1.1@1985-Rule/two-editions.out"] = "OK ABC  0\n"
    # A rule of the newest catalog that begins later, where the older edition's own rule speaks for the older edition; and an
    # older edition's rule whose edition refuses the program (its diagnostics entry), which is what witnesses it.
    base["cases/VI.1.1@1985-Rule/later-rule.cob"] = _fixed(
        ["id: later-rule", "rules: [1985-GR-VI.1.1.4-1, GR-1.1.1-2]", "accept: [85, 2002]", "source-format: fixed"], _PROGRAM)
    base["cases/VI.1.1@1985-Rule/later-rule.out"] = "OK ABC  0\n"
    base["cases/VI.1.1@1985-Rule/refused-there.cob"] = _fixed(
        ["id: refused-there", "rules: [1985-GR-VI.1.1.4-1, GR-1.1.1-1]", "accept: [2002]", "source-format: fixed"], _PROGRAM)
    base["cases/VI.1.1@1985-Rule/refused-there.out"] = "OK ABC  0\n"
    base["cases/1.1.1@2002-Rule/qualified-ok.cob"] = _fixed(
        ["id: qualified-ok", "rules: [GR-1.1.1-7@2002]", "accept: [85, 2002]", "source-format: fixed"], _PROGRAM)
    base["cases/1.1.1@2002-Rule/qualified-ok.out"] = "OK ABC  0\n"
    # An argument rule on a condition a syntax rule takes up, which the `why` states (§3.2).
    base["cases/1.1.1-Rule/ar-why.cob"] = _fixed(
        ["id: ar-why", "rules: [AR-1.1.1-1]", "flag: {kind: syntax, at: [85], why: \"the class of argument-1 is a syntax rule's\"}",
         "control: ok", "source-format: fixed"], _PROGRAM[:9] + ["<<         MOVE 1 TO W-A"] + _PROGRAM[9:])
    # A test like it whose wiseowl/diagnostics/ file holds a mark in place of the code (§9).
    base["cases/1.1.1-Rule/placeholder.cob"] = base["cases/1.1.1-Rule/ar-why.cob"].replace("id: ar-why", "id: placeholder")
    # A returned-value rule that states the class of the value, which a syntax rule reads, with its `why` (§3.2).
    base["cases/1.1.1-Rule/rv-why.cob"] = _fixed(
        ["id: rv-why", "rules: [RV-1.1.1-1]", "flag: {kind: syntax, at: [85], why: \"the class of the value is what a syntax rule reads\"}",
         "control: ok", "source-format: fixed"], _PROGRAM[:9] + ["<<         MOVE 2 TO W-A"] + _PROGRAM[9:])
    diagnostics = {t: {"refuse-at": ["85"], "expect": "X"} for t in ("ar-why", "rv-why", "rv-flag", "doc-flag",
        "no-control", "late-control", "gr-flag", "unmarked", "loud", "ar-flag", "early-flag", "weak-ctl", "refused-there")}
    diagnostics["ghost"] = {"refuse-at": ["85"], "expect": "X"}
    diagnostics["placeholder"] = {"refuse-at": ["85"], "expect": "?"}
    diagnostics["ok"] = {"refuse-at": ["85"], "expect": "X"}
    diagnostics["rough"] = {"warn-at": ["2002"], "expect": "X"}
    diagnostics["unclaimed"] = {"refuse-at": ["2023"], "expect": "X"}
    diagnostics["copy-margin"] = {"refuse-at": ["2002"], "warn-at": ["2002"], "expect": "X"}
    diagnostics["copy-display"] = {"warn-at": [], "expect": "X"}
    with tempfile.TemporaryDirectory() as d:
        root = Path(d)
        _plant(root, base | {path: text for path, text, _ in bad.values()})
        planted = _planted_inputs(diagnostics)
        # A rule the newest text lacks (§3.5): its id is qualified with the edition whose text prints it, and its band ends there.
        qualified = {"rule-id": "GR-1.1.1-7@2002", "section": "1.1.1", "kind": "GR", "editions": "85,2002",
                     "verdict": "CONFORMS", "test-ref": "", "derivation": "", "code-location": "src/x.cs", "notes": "n"}
        returned = qualified | {"rule-id": "RV-1.1.1-1", "kind": "RV", "editions": "85,2002,2014,2023"}
        planted = replace(planted, rows={**planted.rows, **{r["rule-id"]: r for r in (qualified, returned)}})
        rc_bad, reader = generate(root, planted, [("implementor-defined.json", "planted")], None, echo=False)
        refused = [str(r) for r in reader.refusals]
        check("arm: a tree with refused tests is RED", rc_bad == 1)
        for name, (path, _, want) in bad.items():
            # A refusal is filed against the planted file, or against the folder holding it.
            hit = [r for r in reader.refusals if (path == r.path or path.startswith(r.path + "/")) and want in r.message]
            check(f"arm: {name} is refused ({want})", bool(hit), [r for r in refused if r.startswith(path)][:6])
        for kind, name in (("an argument", "ar-why"), ("a returned-value", "rv-why")):
            check(f"arm: flag syntax on {kind} rule with its `why` is accepted", not any(f"/{name}.cob" in r for r in refused),
                  [r for r in refused if f"/{name}.cob" in r])
        check("arm: the marked line of a `directive` test's control is not refused", not any("/dir-ctl.cob" in r for r in refused),
              [r for r in refused if "dir-ctl" in r][:3])
        for ok in ("two-editions", "later-rule", "refused-there"):
            check(f"arm: {ok}, which names the rule of each of its editions, is not refused",
                  not any(f"/{ok}.cob" in r for r in refused), [r for r in refused if ok in r][:3])
        check("arm: a wiseowl/diagnostics/ file naming no test is refused",
              any("an entry for 'ghost', which is no test" in r for r in refused), refused[:3])
        check("arm: a wiseowl/diagnostics/ file whose `expect` is a mark in place of a code or a text is refused",
              any("placeholder: an entry is {" in r for r in refused), refused[:3])
        check("arm: a wiseowl/diagnostics/ refusal where the test must be accepted is refused",
              any("ok: WiseOwl refuses it at 85, where the test must be accepted" in r for r in refused))
        check("arm: a refusal of an element WiseOwl's profile does not claim is no contradiction of the test's `accept`",
              not any(r.startswith("unclaimed:") or "/unclaimed.json" in r for r in refused), [r for r in refused if "unclaimed" in r])
        check("arm: a warning at an edition the test is neither accepted nor flagged at is refused",
              any("rough: WiseOwl warns at 2002, where the test is neither accepted nor flagged" in r for r in refused))
        check("arm: an edition both refused and warned at is refused",
              any("copy-margin: WiseOwl both refuses and warns at 2002" in r for r in refused))
        check("arm: an entry with an empty list, or neither list, is refused",
              any("copy-display: an entry is" in r for r in refused))
        check("arm: a test of a rule the newest text lacks, in its edition-qualified folder and inside its band, is accepted",
              not [r for r in refused if "qualified-ok" in r], [r for r in refused if "qualified-ok" in r])
        entries = {"open": {"refuse-at": {"from": "2014"}, "expect": "X"}, "run": {"warn-at": ["85"], "expect": "X"},
                   "bad": {"refuse-at": {"from": "1974"}, "expect": "X"}, "extra": {"refuse-at": {"from": "85", "to": "2002"}}}
        problems = expand_diagnostic_editions(entries, planted.schema)
        check("arm: a diagnosis's {\"from\": <edition>} is read into the editions it names, a list is left, a map that is "
              "not that form is a problem (§3.5)",
              entries["open"]["refuse-at"] == ["2014", "2023"] and entries["run"]["warn-at"] == ["85"]
              and sorted(Path(p_[0]).as_posix() for p_ in problems) == ["wiseowl/diagnostics/bad.json",
                                                                         "wiseowl/diagnostics/extra.json"],
              (entries, problems))
        check("arm: a problem in implementor-defined.json is refused", any("planted" in r for r in refused))
        check("arm: a refused tree writes nothing", not (root / "suites").exists())
    with tempfile.TemporaryDirectory() as d:
        rc_empty, reader = generate(Path(d), _planted_inputs({}), [], None, echo=False)
        check("arm: a tree with no cases/ is RED, never a GREEN over nothing",
              rc_empty == 1 and any("there is no cases/ tree" in r.message for r in reader.refusals))

    # The one-file-per-test registries (kb/Work PB4147).
    with tempfile.TemporaryDirectory() as d:
        suite = Path(d)
        registry = suite / "wiseowl" / "options"
        registry.mkdir(parents=True)
        for name, text in (("plain.json", '{"sign-encoding": "ascii"}'), ("multi.U1.cbl.json", '{"repository-update": "off"}'),
                           ("broken.json", "{"), ("stray.txt", "")):
            (registry / name).write_text(text, encoding="utf-8", newline="\n")
        (registry / "sub").mkdir()
        entries, bad = config.load_sidecars(registry, suite)
        check("arm: a registry file <id>.json is the entry of <id>, and <id>.<step file>.json that of <id>/<step file>",
              entries == {"plain": {"sign-encoding": "ascii"}, "multi/U1.cbl": {"repository-update": "off"}}, entries)
        check("arm: ... a file that is not JSON, one that is not <key>.json and a subdirectory are problems, filed "
              "against their own path",
              sorted(p for p, _ in bad)
              == ["wiseowl/options/broken.json", "wiseowl/options/stray.txt", "wiseowl/options/sub"], bad)
        check("arm: ... an absent registry directory holds no entry",
              config.load_sidecars(suite / "wiseowl" / "diagnostics", suite) == ({}, []))
        check("arm: a key names its file and the file its key",
              all(config.sidecar_key(sidecar_path(OPTIONS_DIR, k).name) == k for k in ("plain", "multi/U1.cbl")))

    # implementor-only.json: each refusal of an entry, and the one that stands (DESIGN-conformance-suite.md section 6.1).
    with tempfile.TemporaryDirectory() as d:
        root = Path(d)
        (root / SUITE.name).mkdir()
        (root / SUITE.name / "refuted.jsonl").write_text(
            "\n".join(json.dumps({"rule-id": r, "ruling": q, "outcome": o}) for r, q, o in
                      (("1985-GR-X.1-1", "implementor-only", "UPHELD"), ("1985-GR-X.1-2", "implementor-only", "OVERTURNED"),
                       ("1989-GR-A.1-1", "implementor-only", "UPHELD"), ("1985-GR-X.1-4", "derivation", "UPHELD"),
                       ("1985-GR-X.1-5", "implementor-only", "UPHELD"),
                       ("1985-GR-X.1-8", "implementor-only", "REFUTED"),
                       ("1985-GR-X.1-8", "implementor-only-beside-refusal", "UPHELD"),
                       ("1985-GR-X.1-9", "implementor-only", "UPHELD"),
                       ("GR-1.1-1", "implementor-only", "UPHELD"), ("GR-9.9-9", "implementor-only", "UPHELD"))) + "\n",
            encoding="utf-8", newline="\n")
        ruling = {"citation": "§1985:X.1 GR1", "quote": "q", "argument": "a", "refuted": f"{SUITE.name}/refuted.jsonl"}
        planted_rows = {"1985-GR-X.1-1": {"citation": "§1985:X.1 GR1"}, "1985-GR-X.1-2": {"citation": "§1985:X.1 GR2"},
                        "1985-GR-X.1-3": {"citation": "§1985:X.1 GR3"}, "1989-GR-A.1-1": {"citation": "§1989:A.1 GR1"},
                        "1985-GR-X.1-4": {"citation": "§1985:X.1 GR4"}, "1985-GR-X.1-5": {"citation": "§1985:X.1 GR5"},
                        "1985-GR-X.1-6": {"citation": "§1985:X.1 GR6"}, "1985-GR-X.1-7": {"citation": "§1985:X.1 GR7"},
                        "1985-GR-X.1-8": {"citation": "§1985:X.1 GR8"}, "1985-GR-X.1-9": {"citation": "§1985:X.1 GR9"},
                        "GR-1.1-1": {}, "GR-1.1-2": {}}   # a row of the newest edition states no citation
        (root / "only.json").write_text(json.dumps({"rows": {
            "1985-GR-X.1-1": ruling,
            "1985-GR-X.1-2": ruling,
            "1985-GR-X.1-3": ruling | {"argument": " "},
            "1989-GR-A.1-1": ruling,
            "1985-GR-X.1-4": ruling,
            "1985-GR-X.1-8": ruling | {"refusal": ["t-refused", "t-2"]},
            "1985-GR-X.1-9": ruling | {"refusal": ["t-refused"]},
            "1985-GR-X.1-5": ruling | {"refusal": "t-refused"},
            "1985-GR-X.1-6": ruling | {"refuted": "../outside.jsonl"},
            "1985-GR-X.1-7": ruling | {"refuted": str(root / SUITE.name / "refuted.jsonl")},
            "GR-9.9-9": ruling | {"citation": "§2023:9.9 GR9"},
            "GR-1.1-2": ruling | {"citation": "§2014:1.1 GR2"},
            "GR-1.1-1": ruling | {"citation": "§2023:1.1 GR1"}}}), encoding="utf-8", newline="\n")
        ruled, bad = load_implementor_only(root / "only.json", planted_rows, root)
        reasons = {r: m for r, m in ((m.split(":")[0].split(" ")[0], m) for _, m in bad)}
        check("arm: an implementor-only ruling with every field, its own document cited and an "
              "UPHELD refuter record of the implementor-only question stands, at every held edition",
              ruled == {"1985-GR-X.1-1": (), "1985-GR-X.1-8": ("t-refused", "t-2"), "GR-1.1-1": ()}, ruled)
        check("arm: ... refused: a refusal that is no list of test ids",
              "refusal is a list" in reasons.get("1985-GR-X.1-5", ""), reasons.get("1985-GR-X.1-5"))
        check("arm: ... an entry that names a refusal test needs an UPHELD record of its own question",
              "whose ruling is implementor-only-beside-refusal" in reasons.get("1985-GR-X.1-9", ""), reasons.get("1985-GR-X.1-9"))
        check("arm: ... refused: a record refuted other than UPHELD, a missing field, another document cited, a row of no "
              "held edition",
              "holds no UPHELD record" in reasons.get("1985-GR-X.1-2", "") and "states no argument" in reasons.get(
                  "1985-GR-X.1-3", "") and "own document, §1989:" in reasons.get("1989-GR-A.1-1", "")
              and "own document, §2023:" in reasons.get("GR-1.1-2", "")
              and "no row of a held edition" in reasons.get("GR-9.9-9", ""), reasons)
        check("arm: ... refused: an UPHELD record of another question (a derivation's refutation) names the row",
              "whose ruling is implementor-only" in reasons.get("1985-GR-X.1-4", ""), reasons.get("1985-GR-X.1-4"))
        check("arm: ... refused: a refuted path outside conformance-suite/, by .. or absolute",
              all("no relative repository path inside" in reasons.get(r, "") for r in ("1985-GR-X.1-6", "1985-GR-X.1-7")),
              (reasons.get("1985-GR-X.1-6"), reasons.get("1985-GR-X.1-7")))
        check("arm: ... an absent register rules no row", load_implementor_only(root / "absent.json", planted_rows, root)
              == ({}, []))

    # closed-departures.json: the entry that stands and each refusal (kb/Work PB7229). The note's kind and status are the
    # register's check (scripts/spec/work.py `closed_departure_problems`), so the planted root holds no kb/ at all.
    with tempfile.TemporaryDirectory() as d:
        root = Path(d)
        (root / "docs" / "conformance" / "3").mkdir(parents=True)
        (root / "docs" / "conformance" / "3" / "D.md").write_text("d\n", encoding="utf-8", newline="\n")
        deciding = {"decision": "PB1", "document": "docs/conformance/3/D.md"}
        planted = {r: {"verdict": NON_SUPPORT_VERDICT} for r in ("R-ok", "R-badid", "R-nodoc", "R-field", "R-outside")}
        planted["R-conforms"] = {"verdict": "CONFORMS"}
        (root / "closed.json").write_text(json.dumps({"rows": {
            "R-ok": deciding, "R-badid": deciding | {"decision": "kb/Work/PB1.md"},
            "R-nodoc": deciding | {"document": "docs/conformance/3/none.md"}, "R-field": {"decision": "PB1"},
            "R-outside": deciding | {"document": "kb/Work/PB1.md"}, "R-conforms": deciding, "R-absent": deciding}}),
            encoding="utf-8", newline="\n")
        closed, bad = load_closed_departures(root / "closed.json", planted, root)
        said = {m.split(":")[0].split(" ")[0]: m for _, m in bad}
        check("arm: a non-support row with a note id and its document stands, and no other entry does",
              closed == frozenset({"R-ok"}) and len(bad) == 6, (closed, bad))
        check("arm: ... refused: a decision that is no note id, a missing document or field, a document outside "
              "docs/conformance/, a row that is not non-support, a row of no held edition",
              "no note id" in said.get("R-badid", "")
              and "no file under docs/conformance" in said.get("R-nodoc", "") and "no file under docs/conformance" in said.get("R-outside", "")
              and "states no document" in said.get("R-field", "") and "no decision closes" in said.get("R-conforms", "")
              and "no row of a held edition" in said.get("R-absent", ""), said)
        check("arm: ... an absent register closes no departure", load_closed_departures(root / "absent.json", planted, root)
              == (frozenset(), []))

    # The program-text reader's own arms.
    def fixed_tokens(*lines: str) -> list[cobol_text.Token]:
        return cobol_text.tokenize(cobol_text.read_lines("\n".join(lines), "fixed"))

    data = [
        "      * a comment line",
        "       01 A PIC S9(4)V99 USAGE COMP.",
        "       01 B PIC X(4)  VALUE 'IT''S'.",
        "       01 C PIC -ZZ9.99.",
        "       01 G. 05 G1 PIC X. 05 G2 PIC 9.",
        "       01 N1 PIC N(3).",
        "       01 K CONSTANT AS 12.",
        "       01 T OCCURS 3 INDEXED BY TX PIC X.",
        "      -    ",
    ]
    classes = cobol.data_classes(fixed_tokens(*data))
    check("arm: the reader classifies items by PICTURE, USAGE, group and constant",
          {k: classes.get(k) for k in ("A", "B", "C", "G", "G1", "G2", "N1", "K", "TX", "T")} == {
              "A": {cobol.NUMERIC_COMPUTATIONAL_CLASS}, "B": {cobol.ALPHANUMERIC_CLASS},
              "C": {cobol.NUMERIC_EDITED_CLASS}, "G": {cobol.ALPHANUMERIC_CLASS}, "G1": {cobol.ALPHANUMERIC_CLASS},
              "G2": {cobol.NUMERIC_DISPLAY_CLASS}, "N1": {cobol.NATIONAL_CLASS}, "K": {cobol.NUMERIC_DISPLAY_CLASS},
              "TX": {cobol.INDEX_NAME_CLASS}, "T": {cobol.ALPHANUMERIC_CLASS}}, classes)
    proc = fixed_tokens("       DATA DIVISION.", *data, "       PROCEDURE DIVISION.",
                        "           DISPLAY \"X\" G G2 (1:1) A (1:2) SPACE B *> a floating comment DISPLAY C",
                        "           IF B = SPACE DISPLAY C END-IF.")
    issues = [(i.operand, i.why) for i in cobol.display_issues(proc)]
    check("arm: a reference-modified numeric display item is alphanumeric; a computational one is not; a floating "
          "comment is no operand", issues == [("A", "a data item of class " + cobol.NUMERIC_COMPUTATIONAL_CLASS)],
          issues)

    # §1985:XII.3.4 GR1-GR4 and XII.2.4 GR3-GR5: REPLACE and REPLACING change the text the compiler reads, so the lint
    # judges the text after them: pseudo-text holding DISPLAY is no DISPLAY statement, and a name the replacement
    # introduces is the operand (kb/Work PB3178: a REPLACE test's pseudo-text was read as the statement).
    replace_head = ["       DATA DIVISION.", "       WORKING-STORAGE SECTION.", "       01 W PIC X.", "       01 N PIC 9.",
                    "       PROCEDURE DIVISION."]

    def replaced(*lines: str) -> list[str]:
        return [i.operand for i in cobol.display_issues(cobol_text.apply_replace_statements(
            fixed_tokens(*replace_head, *lines, "           STOP RUN.")))]

    check("arm: a REPLACE statement's pseudo-text is no DISPLAY statement",
          replaced("       REPLACE ==SHOW, IT== BY ==DISPLAY 12==.", "           MOVE 1 TO N.") == [])
    check("arm: a REPLACE introduces the statement the lint then judges, until REPLACE OFF",
          replaced("       REPLACE ==SHOW== BY ==DISPLAY N==.", "           SHOW.", "       REPLACE OFF.",
                   "           SHOW.") == ["N"])
    check("arm: the first pair that matches replaces, a lowercase word matches its uppercase, a pair with no match "
          "leaves the text",
          replaced("       REPLACE ==NOPE== BY ==DISPLAY N== ==show== BY ==DISPLAY W==.", "           SHOW.") == [])
    copy_tokens = cobol_text.expand_copies(fixed_tokens(*replace_head, "           COPY LIB REPLACING ==SHOW== BY ==DISPLAY N==."),
                                      lambda name: fixed_tokens("           SHOW.") if name == "LIB" else None)
    check("arm: COPY REPLACING is applied to the library text it copies",
          [i.operand for i in cobol.display_issues(copy_tokens)] == ["N"])

    def refused(data: list[str], displays: list[str], environment: tuple[str, ...] = ()) -> list[str]:
        """The operands the lint refuses in a one-unit program with `data` and one DISPLAY per `displays` item."""
        lines = (["       ENVIRONMENT DIVISION.", *environment] if environment else []) + [
            "       DATA DIVISION.", *data, "       PROCEDURE DIVISION.",
            *("           DISPLAY " + d for d in displays), "           STOP RUN."]
        return [i.operand + (" (" + i.why + ")" if "holding" in i.why or "sharing" in i.why else "")
                for i in cobol.display_issues(fixed_tokens(*lines))]

    # ISO 13.18.60.4 GR 1: a group's USAGE applies to each elementary item in it (branch review R1-1).
    got = refused(["       WORKING-STORAGE SECTION.", "       01 GC USAGE COMP.", "           05 A1 PIC 9(4) VALUE 1.",
                   "       01 GN USAGE NATIONAL.", "           05 N2 PIC 9(3).",
                   "       01 GG GROUP-USAGE NATIONAL.", "           05 M PIC N(2)."],
                  ["A1 (1:2)", "N2 (1:3)", "GG", "M (1:1)"])
    check("arm: an item takes its group's USAGE (computational, national) and GROUP-USAGE",
          got == ["A1", "N2", "GG", "M"], got)
    # ISO 13.18.52.4 GR 4-6: only a separate sign is the standard's '+' / '-' (branch review R1-2 a).
    got = refused(["       WORKING-STORAGE SECTION.", "       01 S PIC S9(3) VALUE -12.",
                   "       01 SL PIC S9(3) SIGN LEADING.", "       01 SS PIC S9(3) SIGN LEADING SEPARATE.",
                   "       01 GS SIGN TRAILING SEPARATE.", "           05 S2 PIC S9(2).",
                   "           05 S3 PIC S9(2) SIGN LEADING."],
                  ["S (1:3)", "SL (1:3)", "SS (1:4)", "S2 (1:3)", "S3 (1:2)"])
    check("arm: a reference-modified signed item is refused unless a SIGN SEPARATE clause applies (its own, or its "
          "group's when it has none)", got == ["S", "SL", "S3"], got)
    # A group shows its items' storage (branch review R1-2 b), with SYNCHRONIZED slack bytes (13.18.55.4 GR 9).
    got = refused(["       WORKING-STORAGE SECTION.", "       01 H.", "           05 HB PIC 9(4) COMP VALUE 1.",
                   "           05 FILLER PIC X.", "       01 H2.", "           05 FILLER PIC S9.",
                   "       01 H3.", "           05 H3A PIC X(2).", "           05 H3B PIC 9(2).",
                   "           05 H3C PIC -9.", "           05 H3D PIC S9 SIGN SEPARATE.",
                   "       01 H4.", "           05 H4A PIC X(2) SYNC.",
                   "       01 H5.", "           05 H5S.", "               10 H5B PIC 9 COMP."],
                  ["H", "H (1:2)", "H2", "H3", "H4", "H4A", "H5S", "H5"])
    check("arm: a group is refused when it holds a computational, signed or synchronized item, at any depth",
          [g.split(" (")[0] for g in got] == ["H", "H", "H2", "H4", "H5S", "H5"]
          and all("holding a" in g for g in got), got)
    # ISO 13.18.44.4 GR 2, 13.18.33.4 GR 3, 12.4.6.4.4 GR 2: storage described twice shows what either holds.
    got = refused(["       FILE SECTION.", "       FD F1.", "       01 F1-A PIC X(4).",
                   "       01 F1-B PIC S9(4) COMP.", "       FD F2.", "       01 F2-A PIC X(4).", "       FD F3.",
                   "       01 F3-A PIC X(4).", "       WORKING-STORAGE SECTION.", "       01 R1 PIC X(4).",
                   "       01 R2 REDEFINES R1 PIC 9(4) COMP.", "       01 R3 PIC X(4).", "       01 R4 REDEFINES R3 PIC 9(4).", "       01 R5.",
                   "           05 R5A PIC X(2).", "           05 R5B REDEFINES R5A PIC S99.",
                   "           05 R5C PIC X(2)."],
                  ["F1-A", "F2-A", "F3-A", "R1", "R3", "R5A", "R5C", "R5"],
                  environment=("       INPUT-OUTPUT SECTION.", "       I-O-CONTROL.",
                               "           SAME RECORD AREA FOR F2 F1."))
    check("arm: an item sharing storage (REDEFINES, a file's records, SAME RECORD AREA) is judged by what the other "
          "descriptions hold", [g.split(" (")[0] for g in got] == ["F1-A", "F2-A", "R1", "R5A", "R5"]
          and all("sharing storage with a" in g for g in got[:4]) and "holding a" in got[4], got)
    # Each source unit is judged by its own data descriptions (branch review R1-4).
    units = fixed_tokens(
        "       IDENTIFICATION DIVISION.", "       PROGRAM-ID. P1.", "       DATA DIVISION.",
        "       WORKING-STORAGE SECTION.", "       01 X PIC X(4).", "       01 GX PIC X(2) GLOBAL.",
        "       PROCEDURE DIVISION.", "           DISPLAY X", "           CALL \"P2\"", "           STOP RUN.",
        "       IDENTIFICATION DIVISION.", "       PROGRAM-ID. P2.", "       DATA DIVISION.",
        "       WORKING-STORAGE SECTION.", "       01 X PIC S9(4) COMP VALUE -1.", "       01 Y PIC X(2).",
        "       01 U USAGE DISPLAY PIC X.", "       PROCEDURE DIVISION.", "           DISPLAY X Y GX U",
        "           GOBACK.", "       END PROGRAM P2.", "       END PROGRAM P1.")
    got = [(i.line, i.operand, i.why) for i in cobol.display_issues(units)]
    check("arm: a contained program's DISPLAY is judged by its own entries, a GLOBAL name by its container's",
          got == [(19, "X", "a data item of class " + cobol.NUMERIC_COMPUTATIONAL_CLASS)], got)
    # Only what a run can execute is judged (cobol_source.reachable_procedure).
    reach = fixed_tokens(
        "       PROGRAM-ID. R1.", "       PROCEDURE DIVISION.", "       MAIN-P.", "           PERFORM USED-P",
        "           DISPLAY 1", "           STOP RUN.", "       DEAD-P.", "           DISPLAY 2.", "       DEAD-Q.",
        "           DISPLAY 3", "           GO TO TAIL-P.", "       USED-P.", "           DISPLAY 4.",
        "       FALLS-P.", "           DISPLAY 5", "           EXIT.", "       TAIL-P.", "           DISPLAY 6.")
    got = [i.operand for i in cobol.display_issues(reach)]
    check("arm: a paragraph no reference names, after a STOP RUN or after another such paragraph, is not judged; a "
          "paragraph a PERFORM or GO TO names, and one control falls into, is (EXIT. is a statement, not a header)",
          got == ["1", "4", "5", "6"], got)
    guarded = fixed_tokens(
        "       PROGRAM-ID. R2.", "       PROCEDURE DIVISION.", "       MAIN-P.", "           IF 1 = 2 STOP RUN.",
        "       NEXT-P.", "           DISPLAY 7.")
    check("arm: a conditional STOP RUN does not end the fall-through",
          [i.operand for i in cobol.display_issues(guarded)] == ["7"])
    for form in ("RECEIVE CD1 MESSAGE INTO X NO DATA STOP RUN.", "RECEIVE CD1 MESSAGE INTO X DATA STOP RUN.",
                 "WRITE R EOP STOP RUN.", "WRITE R END-OF-PAGE STOP RUN.", "ADD 1 TO X SIZE ERROR STOP RUN.",
                 "DISPLAY 0 EXIT PROGRAM."):
        falls = fixed_tokens("       PROGRAM-ID. R3.", "       PROCEDURE DIVISION.", "       MAIN-P.", "           " + form,
                             "       NEXT-P.", "           DISPLAY 8.")
        check(f"arm: control falls past {form!r} (a conditional phrase with its leading word omitted; EXIT PROGRAM in "
              "a program no CALL entered)", "8" in [i.operand for i in cobol.display_issues(falls)],
              [i.operand for i in cobol.display_issues(falls)])
    check("arm: a comment line past column 72 is no program text; a code line is",
          cobol_text.program_text_past_margin("      * comment" + " " * 60 + "SEQ\n" + "       MOVE A TO B." + " " * 53
                                         + "SEQ\n") == [2])
    named = cobol.defined_names(fixed_tokens(
        "       PROGRAM-ID. PROG1.",
        "       FILE-CONTROL. SELECT OPTIONAL F1 ASSIGN TO \"F1\".",
        "       FD F1.",
        "       01 PREVIOUS PIC X. 88 IS-Y VALUE \"Y\".",
        "       01 FILLER PIC X.",
        "       PROCEDURE DIVISION.",
        "       MAIN-PARA.",
        "           READ F1 PREVIOUS RECORD AT END CONTINUE END-READ.",
        "       S1 SECTION.",
    ))
    check("arm: the defined names are the data, condition, file, program, paragraph and section names (a keyword "
          "use of PREVIOUS is not a definition; FILLER names nothing)",
          named == {"PROG1", "F1", "PREVIOUS", "IS-Y", "MAIN-PARA", "S1"}, named)
    keywords = standard_keywords(SPEC_PATH.read_text(encoding="utf-8"))
    check("arm: the standard's keywords hold a context-sensitive word (8.10), a function name (8.11) and a "
          "directive word (8.12), and no table heading", {"PREVIOUS", "ABS", "IMP"} <= keywords
          and not {"CONTEXT-SENSITIVE", "LANGUAGE"} & keywords, sorted(keywords)[:12])
    cont = fixed_tokens("           DISPLAY \"ABC", "      -    \"DEF\" W-X.")
    check("arm: a continued literal is one token", [t.text for t in cont][:2] == ["DISPLAY", "\"ABCDEF\""],
          [t.text for t in cont])
    check("arm: free form strips a floating comment and reads a line-initial one as a comment",
          [t.text for t in cobol_text.tokenize(cobol_text.read_lines("*> all comment\nMOVE A TO B *> rest\n", "free"))]
          == ["MOVE", "A", "TO", "B"])
    with tempfile.TemporaryDirectory() as tmp:
        stray = Path(tmp) / REMOVED_CORPUS / "2023" / "late.cob"
        stray.parent.mkdir(parents=True)
        stray.write_text("       IDENTIFICATION DIVISION.\n", encoding="utf-8", newline="\n")
        check("arm: a file under the removed tests/conformance/ is refused (a branch cut before the move)",
              removed_corpus_files(Path(tmp)) == ["tests/conformance/2023/late.cob"]
              and removed_corpus_files(Path(tmp) / "nowhere") == [])
    copies = cobol_text.copy_statements(fixed_tokens("       >>PAGE COPY FOO IS DOCUMENTATION", "           COPY BAR."))
    check("arm: a COPY in a directive's text (a PAGE directive's comment-text, 7.3.19.4 GR 1) is no COPY statement",
          [c.name for c in copies] == ["BAR"], copies)
    switched = cobol_text.tokenize(cobol_text.read_lines("       >>SOURCE FORMAT FREE\nCOPY A.\n>>SOURCE FIXED\n"
                                              "       COPY B.\n", "fixed"))
    check("arm: a SOURCE FORMAT directive switches the form of the lines after it (7.3.24.3 GR 1)",
          [c.name for c in cobol_text.copy_statements(switched)] == ["A", "B"], [t.text for t in switched])
    text = "       01 X PIC X.\n"
    check("arm: a library text is read in the encoding its byte-order mark names, else UTF-8",
          all(cobol_text.decode(mark + text.encode(enc)) == text for mark, enc in (
              (b"\xfe\xff", "utf-16-be"), (b"\xff\xfe", "utf-16-le"), (b"\x00\x00\xfe\xff", "utf-32-be"),
              (b"\xff\xfe\x00\x00", "utf-32-le"), (b"\xef\xbb\xbf", "utf-8"), (b"", "utf-8"))))
    check("arm: a library text that is not well-formed is read leniently (its structure is all this reader needs)",
          cobol_text.decode(b"COPY A\xe9.") == "COPY Aé." and cobol_text.decode(b"\xef\xbb\xbfCOPY A\xe9.") == "COPY A�.")
    entries = cobol_text.copy_statements(fixed_tokens(
        "       IDENTIFICATION DIVISION.", "       PROGRAM-ID. P.", "       AUTHOR. COPY NOSUCH1.",
        "           COPY NOSUCH2.", "       SECURITY.", "           COPY NOSUCH3.", "       DATA DIVISION.",
        "       WORKING-STORAGE SECTION.", "           COPY REAL1.", "       PROCEDURE DIVISION.", "       AUTHOR.",
        "           COPY REAL2."))
    check("arm: COPY in a comment-entry is part of the comment-entry, which runs to the next line with a word in area "
          "A (§1985:XII.2.3 SR10, §1985:IV.7.3.3); outside the Identification Division AUTHOR is no such paragraph",
          [c.name for c in entries] == ["REAL1", "REAL2"], [c.name for c in entries])
    with tempfile.TemporaryDirectory() as d:
        root = Path(d)
        _plant(root, {"cases/2.2.2-Free/free02.cob": "*>--- conformance-case\n*> id: free02\n*> rules: [RV-2.2.2-1]\n"
                                                     "*> accept: [2002]\n*> source-format: free\n*>---\nSTOP RUN.\n"})
        inputs = _planted_inputs()
        reader = Reader(root, inputs)
        reader.read_tree()
        read_ok = not [r for r in reader.refusals if "free form" in str(r)]
        widened = Reader(root, inputs)
        widened.cases = [replace(c, accept=("85", "2002")) for c in reader.cases]
        check_cases(widened)
        check("arm: a band widened IN MEMORY to 85 (lineage_reads.Witnesses.entries) is refused for free form there, "
              "as the tree's would be: the edition-dependent refusals are check_cases' (kb/Work PB5730)",
              read_ok and any("free form at 85" in str(r) for r in widened.refusals), [str(r) for r in widened.refusals])
    print("=== generate.py --self-test: " + ("ALL GREEN" if not rc else "FAILED") + " ===")
    return rc


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main(sys.argv[1:]))
