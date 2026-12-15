"""lane_classification.py — THE LANES AND THE ONE CLASSIFICATION OF A PATH (the declaration and the
classifier, docs/rearchitecture/DESIGN-orchestrator-loop.md section 16.12) —
THE LANES: a change confined to paths NO TEST READS runs the audits and nothing else, and a change
confined to tooling NO COMPILER TEST OR BUILD READS runs the audits and the script self-tests, with no build (docs/rearchitecture/DESIGN-test-build-ci.md §3.18).

                                           # and every compiler test that runs a script is CODE_READS

⛔ WHY: a change that edits a practices file and two briefs must not need a full CI run. A doc-only list is not a
classification: `docs/` and `kb/Work/` can be test INPUTS (a kb/Work-only branch can go RED on the Linux gate), so CI
skipping the matrix for them breaks the CI invariant silently. The rule makes a path a non-input by what no test reads,
never by a list. THIS MODULE IS THE ONE CLASSIFICATION, used by every runner: CI's `changes` job,
the local gate (scripts/gate.py) and the Linux gate (scripts/linux-gate.sh).

THE RULE. A path is INERT when NO TEST OF EITHER KIND READS IT: it lies under an INERT entry and under no READ entry (no
compiler test or build reads it: THE PROOF, the watch) and it is not TOOLING (no script self-test reads it: THE PROOF OF
THE TOOLING FLAG). until then a path under an INERT entry was inert whoever else read it, the watch covers
only the compiler's `dotnet test` runs, and the proof of the flag excused every INERT path, so a change to only
.claude/skills/workstream/SKILL.md (a Markdown file, so INERT) ran no self-test in the gate while plan_wave's
test_planner.py reads it; the merge group was its first run, and RED. A path under an INERT entry that a self-test reads
(a tooling-tree file, a script suffix, a TOOLING_READS entry) is a TOOLING-LANE path: the watch still proves no
compiler test reads it, so it needs no build, and its self-tests run. A change is in the INERT LANE when
its changed paths (`git diff --name-only --no-renames`, so a rename shows BOTH names and a code file renamed into an
inert directory is not inert) are non-empty and every one is inert. The inert lane runs the audits (the local gate runs
them in every lane, CI's merge group once per landing; they are where a citation, a register note or a DEVLOG entry is checked) and no build
and no test leg: no test reads the change, so no test can turn red on it. Every other change is the TOOLING lane (below) or the FULL lane.

THE TOOLING FLAGS. A FULL-lane change also says two things. `reads_tooling`:
it touches a path a script self-test reads, which is TOOLING (`is_tooling`): a path under `TOOLING_UNDER` (scripts/,
.github/, tools/, .claude/, and the two root files the script self-tests read through the checkout, `.gitattributes` and
`toolchain.env`), ending in a `TOOLING_SUFFIXES` extension (.py, .ps1, .sh) anywhere, or under a `TOOLING_READS` entry: a
path outside the scripts that a script self-test reads AS DATA, each entry naming its readers (tests/_shared/TestRepo.cs
for scripts/spec/drift_rules.py, the .g4 grammar for scripts/spec/grammar_source.py, .agent-fleet.json for the
orchestrator's self-tests, the rule catalog for the register audits, ...). The script self-tests
(scripts/self_tests.py) read tooling and those entries, so only such a change can turn a self-test red, and CI's
`windows-self-tests` job runs only then. `tooling`: it touches a SCRIPT (`is_script_tree`: the trees and suffixes, never a
TOOLING_READS data file), and only then does the LOCAL gate run the self-tests (its SELF-TESTS audit and the one self-test
that reads the built assemblies): a compiler change needs no script
self-tests, so a compiler change's data file reaches its self-tests first in the merge group (CLAUDE.md "Testing", THE
RULE (d)). `tooling` implies `reads_tooling`; the tooling lane sets both, the inert lane neither, and an empty or
unlistable change both (nothing proves it touches neither). Like the inert lane, the flags are ONE classification used by
every runner.

THE TOOLING LANE (PIPELINE-REVIEW.md §13: "a tooling change (`scripts/`, `.github/`,
`tools/`, `.claude/`, any `*.py`/`*.ps1`/`*.sh`) runs the audits and the self-tests whose recorded inputs it touches").
A change is in the TOOLING LANE when every changed path that is not inert is
a TOOLING-LANE path: in a tooling tree (`TOOLING_UNDER`) and under no `CODE_READS` entry, or tooling under an INERT entry
and under no READ entry (a skill, an agent definition, a loop unit's brief, the docs/ data a self-test
reads; the watch proves no compiler test reads it, so a CODE_READS directory around it does not make it code). Its
gate runs the audits with the script self-tests and nothing else: no corpus fetch, no slot, no build, no test host, since
no compiler test reads the change. `CODE_READS` is the tooling the compiler's BUILD or its TESTS read (each entry naming
its readers): the scripts a csproj `Exec` runs, a generator or extractor whose output a C# test checks, the one script
whose self-test reads the built assemblies (`SELF-TEST-NEEDS: build`), and `.gitattributes` and `toolchain.env` (new
checkout bytes or a new SDK change what every compiler test runs on). A change to one of them is a compiler change, so it
is the FULL (code) lane, with the self-tests beside it. A script file outside the tooling trees (conformance-suite/harness/,
a `.sh` under tests/) and a `TOOLING_READS` entry outside the INERT entries (the grammar, a csproj,
tests/_shared/TestRepo.cs) lie in trees the compiler's tests and build read, so they are never tooling-lane paths.
THE PROOF OF THE TOOLING LANE is the same watch as the inert lane's (below): every Linux test run also watches every
tooling-lane path, so a compiler test that opens one, directly or through a script it runs, is RED naming it, until the
path gets a CODE_READS entry naming its reader (or the reader becomes a script's self-test item 1). The
`check` audit is its static twin, on every host: every csproj `Exec` of a script, every script whose self-test needs a
build, every script a compiler test names through `TestRepo.Scripts(…)` (or runs by a computed name under a literal
directory), every pattern a compiler test LISTS a tooling directory by (a CODE_READS entry may be that pattern,
`scripts/guard*.sh`, so a file added later that it matches is code too), every path a declaration file names for a
compiler test (`source_reads.PATH_DECLARATIONS`: each pin of pins.json, which the pin census opens by the name it
reads there) and every Python module one of those scripts
IMPORTS, transitively (the import closure: resolved against the importer's directory and the `sys.path` edits the
chain makes, read statically through `ast`, a lazy import included) lies under a CODE_READS
entry. A LISTING the watch sees is judged by it only when every name the directory can list is watched (an inert
directory, or a tooling-lane one holding no CODE_READS entry): the import system lists scripts/ to find
scripts/standard_streams.py, a CODE_READS module, and only the static twin knows which name a lister wants. The residue,
named: a Windows-only compiler test that reads a tooling path through a computed name (the watch runs on Linux only), and
a tooling DATA file a script reads (model_rules.json, rr.war), which only the watch sees.

THE PROOF OF THE TOOLING FLAG (`Classification.unclassified_reads`, run by scripts/self_tests.py on every self-test it
runs and records). The PASS store records what each
self-test OBSERVABLY read, so "a script self-test reads only tooling and the TOOLING_READS entries" is checked, not
asserted: a self-test that passes but read a tracked path that is neither is RED, naming the path and the self-test, until
the path gets a TOOLING_READS entry naming its reader. An INERT path is judged like any other: only the
CORPORA are excused, so the next document a self-test starts reading is RED in the first run that reads it, and its
entry takes it out of the inert lane. A path-prefix list alone was refuted by those stored inputs:
tests/_shared/TestRepo.cs is read by drift_rules.py's self-test, the .g4 files by grammar_source.py's, and a change to only
one of them turned a self-test red in CI's merge group after a green gate.
THE ACCEPTED RESIDUE, named (a merge-group red may be one of five first-run classes, and
the CI invariant is weakened knowingly): (a) a DECLARED POPULATION reader: a self-test whose first
lines say `# SELF-TEST-POPULATION: tree — <why>` reads the tracked tree as a population (the plan_wave cases walk
every markdown file), so no set of paths bounds it and the proof
does not apply to it. The declaration is checked against the trace (scripts/self_tests.py): one that ran no git command over
the whole repository (the tracer records a read of directory "") is RED, and a self-test that ran such a command WITHOUT
the declaration is judged like any other, so its specific reads (abi_pin.py's ABI pin) are
TOOLING_READS entries, not a blind spot. A population reader still reads every Markdown
file, so a change to a document only it reads is first seen by CI's linux-self-tests job; (b) THE CORPORA (`CORPORA`),
DEVLOG/ and
kb/, which the planner, make_dispatch_specs, ledger_plan and pruning self-tests read: every landing adds to both, the audits
that govern an entry (`devlog.py check`, `work.py check`, `rendered_views.py --check`) run in every lane, and a change to
how they are read is a script edit, so a notes-only landing stays the inert lane and CI's linux-self-tests job, which runs
every Linux self-test in each merge group, is where such a read is first seen. Since nothing else under an INERT entry
is excused: the docs/ data four self-tests read until then without an entry (the conformance pages, the CI design
ci_bounds.py cites, the fleet-optimization evidence, the 1985 and 2002 reconciliation records) are TOOLING_READS entries,
the tooling lane; (c) a directory LISTING (`entries:`) records names, which
change when a file is added or removed and not when any listed file is edited, so the proof checks the files a self-test
read and its `paths:` and `content:` reads of a directory.

THE PROOF (`watch`, the drift test the classification needs). Every whole-assembly `dotnet test` run on Linux — CI's
Linux test steps and the Linux gate — runs under an inotify watch of every inert path and every tooling-lane path
(directories included, so a test that LISTS a watched directory is caught too, `Classification.is_watched` saying which
listings judge a lane; a submodule's whole checked-out tree), through
this module: a test that opens one, directly or through a script it runs, turns the run RED naming the path. So the day a
test starts reading an inert path, the change that made it read it is red until that path leaves INERT (or gains a READ
entry naming its reader); a tooling-lane one, until it gains a CODE_READS entry. The watched command runs with a fresh
Python bytecode cache (`PYTHONPYCACHEPREFIX`), so a script a test runs is opened as source at least once per run, never
served unseen from a `__pycache__` an earlier run left. A watch that overflows its queue proves nothing and is RED. The watch has no Windows twin (Windows has no open events); the
Linux runs are the whole population on every code change (the Linux gate and CI's merge group).

What is inert, and what is NOT, and why (the watch over the whole Linux population decides for the
compiler tests, the proof of the flag for the script self-tests). Inert:
`DEVLOG/`; `kb/` (the register is read by the audit `scripts/spec/work_inventory.py`, the retired-name sweep is
landing_rules.py --self-test, and no compiler test reads a note); `docs/` and EVERY `*.md` (`MARKDOWN_ENTRY`, a pattern over a
file name at any depth): no compiler test reads a Markdown file. What CONFORMANCE.md, the rule catalog's prose,
VERSION_CHANGE_REFERENCE.md, the user manual,
the README and the design docs say is checked by the DOC AUDITS gate audit (scripts/doc_audits.py: against the
compiler's facts in tests/doc-facts/compiler-facts.json, never by a test), two register audits
(audit_annex_a1.py, audit_derivations.py) and ARCH SUBSYSTEMS; a datum a test needs that a document also states is an
extract the document is held to (tests/version-matrix/conformance-register.json, tests/doc-facts/). `check` holds every
compiler test to opening no Markdown file (`markdown_readers`), and the watch proves it. NOT inert, as tooling:
every file in a tooling tree (a skill's SKILL.md, an agent definition, a loop unit's brief), every script file
anywhere, and the TOOLING_READS entries under docs/. NOT inert, as READ entries: the
ISO text (specs/ISO_COBOL_2023.md, the oracle ~45 classes derive expected tables from: CLAUDE.md rule 1) and the data files a test
reads under docs/ (the rule catalog, the architecture edges, the census records). NOT inert, by being code: the
`tools/claude-skills` pin, and everything under `src/`, `tests/`, `conformance-suite/` that is not Markdown. The
conflict-marker sweep, which read every tracked file, became an audit (scripts/conflict_markers.py) so that it no
longer made every path a test input.

THE MODULES (section 16.12): this one declares the lanes and classifies a path and a change; `source_reads.py` reads statically what a build file, a compiler test's source or a script reads; `inert_watch.py` is the inotify watch of a whole-population test run; `inert_lane.py` is the CLI (`classify`, `watch`, `check`) and the INERT LANE audit.
"""
from __future__ import annotations

import os
import re
import subprocess
from collections.abc import Iterable
from dataclasses import dataclass, field
from pathlib import Path

REPO = Path(__file__).resolve().parents[1]


def listing_glob(pattern: str, recursive: bool) -> re.Pattern[str]:
    """A .NET search pattern (`*`, `?`; case-insensitive, as on Windows, so the scan never reads less than a test can)
    as a regex over the path below the listed directory."""
    body = "".join("[^/]*" if ch == "*" else "[^/]" if ch == "?" else re.escape(ch) for ch in pattern)
    return re.compile(("(?:[^/]+/)*" if recursive else "") + body, re.IGNORECASE)


def under(path: str, entry: str) -> bool:
    """`path` lies under `entry`: a directory prefix ending in `/`, one exact path (and anything below it), or a
    LISTING PATTERN (`scripts/guard*.sh`: `*` and `?` within one directory, case-insensitive as a .NET listing matches),
    which covers every path it matches, a file added later included, and the pattern itself (`code_readers`). An entry
    that begins `**/` is a pattern over a file NAME at any depth (`**/*.md` is every Markdown file in the repository)."""
    if entry.startswith("**/"):
        return path == entry or listing_glob(entry[3:], True).fullmatch(path) is not None
    if "*" in entry or "?" in entry:
        return path == entry or listing_glob(entry, False).fullmatch(path) is not None
    return path.startswith(entry) if entry.endswith("/") else path == entry or path.startswith(entry + "/")


#: The INERT entry that makes every Markdown file inert, and the one `Classification.check` holds the
#: compiler tests to (`markdown_readers`).
MARKDOWN_ENTRY = "**/*.md"


#: ⛔ THE LANES, cheapest first (module docstring): `inert` runs the audits; `tooling` the audits with the script
#: self-tests; `suite` (the local gate's alone, `suite_lane`) the audits, the generator and the ADDED conformance cases on
#: the built compiler; `full` (the code lane) the build and the gated whole populations beside the audits.
LANES = ("inert", "tooling", "suite", "full")


#: The lanes whose gate runs no compiler test, so its record keeps no test result: no compiler test reads the change.
TEST_FREE_LANES = frozenset({"inert", "tooling"})


@dataclass(frozen=True)
class Lane:
    #: One of LANES.
    name: str
    reason: str
    #: The change touches a SCRIPT (module docstring, THE TOOLING FLAGS): the script self-tests are the LOCAL gate's to
    #: run. Never set on the inert lane, which runs the audits and nothing else; always set on the tooling lane.
    tooling: bool
    #: The change touches anything a script self-test reads (a script, or a TOOLING_READS data file): CI's
    #: `windows-self-tests` job runs then. Implied by `tooling`; never set on the inert lane.
    reads_tooling: bool

    def __post_init__(self) -> None:
        if (self.name not in LANES or (self.name in ("inert", "suite") and self.reads_tooling)
                or (self.name == "tooling" and not self.tooling) or (self.tooling and not self.reads_tooling)):
            raise ValueError(f"no such lane: {self.name!r} with tooling={self.tooling}, reads_tooling={self.reads_tooling}")

    @property
    def inert(self) -> bool:
        return self.name == "inert"

    @property
    def builds(self) -> bool:
        """The code lane: a build and the gated whole populations."""
        return self.name == "full"


@dataclass(frozen=True)
class Classification:
    """INERT entries (each: who reads it, never a test) and READ entries under them (each: the tests that read it)."""
    inert: dict[str, str]
    read: dict[str, str] = field(default_factory=dict)
    #: What counts as TOOLING (module docstring): directory prefixes and exact paths, and file extensions.
    tooling_under: tuple[str, ...] = ()
    tooling_suffixes: tuple[str, ...] = ()
    #: Paths outside the scripts that a script self-test reads as data (module docstring): entry -> its readers.
    tooling_reads: dict[str, str] = field(default_factory=dict)
    #: Tooling the compiler's build or tests read (module docstring, THE TOOLING LANE): entry -> its readers.
    code_reads: dict[str, str] = field(default_factory=dict)
    #: THE SELF-TEST CORPORA (module docstring, THE ACCEPTED RESIDUE (b)): INERT trees a script self-test may read without
    #: an entry, each naming the audits that govern it in every lane. The one place the proof of the flag excuses a read
    #: of an inert path.
    corpora: dict[str, str] = field(default_factory=dict)

    def is_script_tree(self, path: str) -> bool:
        """Under a TOOLING_UNDER entry or of a TOOLING_SUFFIXES extension: the scripts and their trees."""
        return any(under(path, e) for e in self.tooling_under) or path.endswith(self.tooling_suffixes)

    def in_tooling_tree(self, path: str) -> bool:
        """Under a TOOLING_UNDER entry: the trees that hold nothing but tooling."""
        return any(under(path, e) for e in self.tooling_under)

    def unread_by_code(self, path: str) -> bool:
        """Whether no compiler test and no build reads `path`: it lies under an INERT entry and under no READ entry, which the
        watch of every Linux test run proves (module docstring, THE PROOF). It says nothing about the script self-tests:
        `is_inert` is this AND not tooling."""
        return any(under(path, e) for e in self.inert) and not any(under(path, e) for e in self.read)

    def in_tooling_lane(self, path: str) -> bool:
        """Whether a change to `path` can stay in the tooling lane: a script self-test reads it and no compiler test or
        build does. That is a tooling-tree path under no CODE_READS entry, or a TOOLING path the watch proves no compiler
        test reads (`unread_by_code`: a skill's SKILL.md, the docs/conformance pages, a docs/ data file a self-test reads).
        A script file elsewhere (conformance-suite/harness/, tests/, src/) and a TOOLING_READS entry
        outside the INERT entries lie in trees the compiler's tests and build read, so they never are (module docstring)."""
        if self.unread_by_code(path):
            return self.is_tooling(path)
        return self.in_tooling_tree(path) and not any(under(path, e) for e in self.code_reads)

    def is_population_input(self, path: str) -> bool:
        """Whether a compiler test or the build MAY read `path`: it is neither inert nor a tooling-lane path. THE ONE
        DEFINITION of the code lane's paths (`classify`) and of `@population-inputs`, the declared inputs of the
        repo-drift target (scripts/build_targets.json; kb/Work PB5218, PB5230): its pass stands for another tree exactly
        when every such path, and the toolchain, are the same."""
        return not self.is_inert(path) and not self.in_tooling_lane(path)

    def is_watched(self, path: str) -> bool:
        """What the watch reports when a compiler test opens it: an inert path or a tooling-lane path. A DIRECTORY
        (`path` ends in `/`: the watch saw it LISTED) is a read of its entries' names, which judges a lane when every
        name it can list is a watched path's: an inert directory, or a tooling-lane directory that holds no CODE_READS
        entry. One that holds one (scripts/: the import system lists it to resolve scripts/standard_streams.py, and
        CorpusManifestTests to find scripts/guard*.sh) may be listed for that entry's name, so its listing is judged by
        the static twin, which knows which name the lister wants (`code_readers`: the import closure's module file, a
        literal listing's pattern), never by the watch, which cannot (module docstring, THE PROOF)."""
        if path.endswith("/") and not self.is_inert(path):
            return self.in_tooling_lane(path) and not any(under(e, path) for e in self.code_reads)
        return self.is_inert(path) or self.in_tooling_lane(path)

    def is_tooling(self, path: str) -> bool:
        """Whether the repo-relative POSIX `path` is tooling: under a TOOLING_UNDER or TOOLING_READS entry, or of a
        TOOLING_SUFFIXES extension."""
        return self.is_script_tree(path) or any(under(path, e) for e in self.tooling_reads)

    def unclassified_reads(self, files: Iterable[str], trees: Iterable[str]) -> list[str]:
        """THE PROOF OF THE TOOLING FLAG (module docstring): of what one self-test read, the tracked paths a change to
        which the flag would NOT see. `files` are the paths it opened; `trees` are its recorded directory reads, each
        `<kind>:<directory>` (self_test_inputs.Deps). A path is seen when it is tooling or lies under a CORPORA entry (the
        accepted corpora); an INERT path is NOT seen (the inert lane runs no self-test, so a self-test that
        reads one must name it as a TOOLING_READS entry, which takes it out of the inert lane); a directory listing
        (`entries:`) and the whole tree (`paths:`/`content:` of "") are not judged here (the residue, module docstring)."""
        def seen(p: str) -> bool:
            return self.is_tooling(p) or any(under(p, e) for e in self.corpora)

        bad = [p for p in files if not seen(p)]
        for key in trees:
            kind, _, d = key.partition(":")
            if kind in ("paths", "content") and d and not seen(d + "/"):
                bad.append(d + "/")
        return sorted(set(bad))

    def is_inert(self, path: str) -> bool:
        """Whether the repo-relative POSIX `path` (a directory may end in `/`) is inert: NO TEST OF EITHER KIND reads it. It
        lies under an INERT entry and under no READ entry (no compiler test or build reads it: the watch), and it is not
        tooling (no script self-test reads it: a tooling tree, a script suffix or a TOOLING_READS entry, held complete by
        `unclassified_reads` on every self-test run). `.claude/skills/workstream/SKILL.md` matched the
        Markdown entry, so a change to it alone was the inert lane and ran no self-test, while plan_wave's test_planner.py
        reads it; the merge group was the first to run it, and RED."""
        return self.unread_by_code(path) and not self.is_tooling(path)

    def classify(self, paths: list[str]) -> Lane:
        """The lane of a change whose changed paths are `paths`."""
        if not paths:
            return Lane("full", "no changed path: an empty diff is not evidence that no test reads the change",
                        tooling=True, reads_tooling=True)
        read = [p for p in paths if not self.is_inert(p)]
        if not read:
            entries = sorted({e for p in paths for e in self.inert if under(p, e)})
            return Lane("inert", f"all {len(paths)} changed path(s) are inert (under {', '.join(entries)}): no test reads "
                        "them", tooling=False, reads_tooling=False)
        code = [p for p in read if self.is_population_input(p)]
        if not code:
            return Lane("tooling", f"{len(read)} of {len(paths)} changed path(s) are tooling no compiler test or build "
                        f"reads, e.g. {read[0]}, and the rest inert: the audits and the script self-tests",
                        tooling=True, reads_tooling=True)
        # ⛔ A COMPILER CHANGE RUNS NO SCRIPT SELF-TESTS LOCALLY.
        # In the full lane `tooling` counts only a changed SCRIPT (a TOOLING_UNDER
        # tree or a TOOLING_SUFFIXES file: the change's own tooling half), never a TOOLING_READS data file a self-test
        # happens to read (the rule catalog, the grammar, TestRepo.cs): compiler fixes change those routinely, and their
        # self-tests then cost the compiler gate 10 to 38 minutes. `reads_tooling` counts both, so CI's merge group still
        # runs the Windows self-tests such a data file reaches: their first run (CLAUDE.md "Testing", THE RULE (d)).
        scripts = [p for p in paths if self.is_script_tree(p)]
        reads = [p for p in paths if self.is_tooling(p)]
        return Lane("full", f"{len(code)} of {len(paths)} changed path(s) may be read by a compiler test or the build, "
                    f"e.g. {code[0]}"
                    + (f"; {len(scripts)} touch(es) a script, e.g. {scripts[0]}" if scripts else "; none touches a script")
                    + (f"; {len(reads)} touch(es) what a script self-test reads, e.g. {reads[0]}" if reads and not scripts
                       else ""),
                    tooling=bool(scripts), reads_tooling=bool(reads))

    def watch_dirs(self, root: Path) -> list[str]:
        """The directories to watch: the directory every watched tracked FILE lies in, and a watched tracked path that
        is itself a directory (a submodule's gitlink) with every directory of its checked-out tree (inotify does not
        recurse). A watched directory reports an open of a file in it, named, and an open of the directory itself (a
        listing), unnamed; so no directory above the watched ones is watched, and the many opens there (the repository
        root's) never reach the watch."""
        dirs: set[str] = set()
        for p in tracked(root):
            if not self.is_watched(p):
                continue
            if (root / p).is_dir():
                for d, subdirs, _files in os.walk(root / p):
                    subdirs[:] = [s for s in subdirs if s != ".git"]
                    dirs.add(Path(d).relative_to(root).as_posix())
            else:
                dirs.add(p.rpartition("/")[0])
        return sorted(d for d in dirs if d and (root / d).is_dir())

    def order_findings(self) -> list[str]:
        """The categories of this classification whose entries are NOT in key order, one finding each: every
        category is kept sorted, so two branches that each declare a path add it at different places and plain git merges them."""
        found = []
        for kind, entries in (("INERT", self.inert), ("READ", self.read), ("TOOLING_READS", self.tooling_reads),
                              ("CODE_READS", self.code_reads), ("CORPORA", self.corpora)):
            keys = list(entries)
            at = next((i for i in range(1, len(keys)) if keys[i] < keys[i - 1]), None)
            if at is not None:
                found.append(f"the {kind} entries are not in key order: {keys[at]!r} sorts before {keys[at - 1]!r}; "
                             "keep each category sorted (`sorted(...)` of its keys) so branches merge")
        return found


#: ⛔ THE CLASSIFICATION. Nothing a test reads is INERT; `watch` proves it on every Linux test run, and an entry that
#: names no tracked path is stale (`check`, THE INERT LANE audit of every gate). A READ entry, when one is needed, lies under
#: an INERT entry and names the tests that read it: the path is then the full lane until they stop.
CLASSIFICATION = Classification(inert={
    MARKDOWN_ENTRY: "every Markdown file: a note, a design, a brief, a skill, a README; read by people, the harness and the "
               "audits (scripts/, run in every lane), never by a compiler test (kb/Work PB4453; the one exception is the "
               "ISO text, a READ entry)",
    "DEVLOG/": "the development log: read by scripts/devlog.py (CI's devlog step and the landing checks: `devlog.py check` "
               "lints every entry; its self-test reads only planted trees since kb/Work PB5227) and by people",
    "docs/": "the documentation tree: read by people and by the doc audits (scripts/, run in every lane); no compiler "
             "test reads a Markdown file (kb/Work PB4453), and the data files a compiler test reads are READ entries",
    "kb/": "the knowledge base and THE work register (kb/Work): read by scripts/spec/work.py and work_inventory.py (the "
           "gate's WORK REGISTER audit, CI's audits job: the register against the inventory), the audits that cite a "
           "note, and by people; no test reads it since kb/Work PB2878 (the register drift tests became "
           "work_inventory.py; the retired-name sweep and the activation-boundary registry stopped reading it)",
}, read={
    "docs/rearchitecture/architecture-edges.json": "RepoDrift's ArchitectureEdgesDriftTests and BackendContractDriftTests",
    "docs/rearchitecture/evidence/arch-census/": "RepoDrift's ArchCensusDriftTests (CensusRecord)",
    # Every held edition's rule catalog (inventory-schema.json editions.of `catalog`): a pattern, so an edition that gains
    # a catalog is a READ path the day it lands (the older-edition drift tests read the 1985 one).
    "docs/rearchitecture/spec-rule-catalog*.json": "RepoDrift's CatalogCoverageDriftTests and traceability-inventory drift "
                                                   "tests (TraceabilityInventory.RowsOf and inventory_view.py --edition "
                                                   "read every held edition's catalog), Unit's EcRaiseSiteDriftTests, "
                                                   "and SuiteManifest's conformance-suite/harness/generate.py",
    # The 2023 manifest of unharvested rule blocks: a citation's extent is read from the units the catalog's mint
    # segments (cite.rule_book -> extract_rule_catalog.units_by_locator -> manifest_of), so every
    # `cite.check` of a 2023 citation opens it. The 1985 and 2002 manifests are read the same way for their editions'
    # citations, which no compiler test checks (the watch holds that).
    "docs/rearchitecture/spec-unharvested-rule-blocks.json": "RepoDrift's ArchReviewFleetDriftTests (r2_collect.py "
                                                             "--self-test checks its records' 2023 spec_refs through "
                                                             "cite.check)",
    "specs/ANSI_COBOL_1985.md": "RecordClauseRuleDriftTests (the Since column's 1985 side, kb/Work PB5196)",  # spec_pdf: names-the-file
    "specs/ISO_COBOL_2002.md": "RecordClauseRuleDriftTests (the Since column's 2002 side, kb/Work PB5196) and "  # spec_pdf: names-the-file
                               "CompilerDirectiveWordsDriftTests (its 8.12 table, kb/Work PB5599) and EcRaiseSiteDriftTests (the "
                               "EXIT, GOBACK and RAISE syntax rules, kb/Work PB6175)",
    "specs/ISO_COBOL_2014.md": "CompilerDirectiveWordsDriftTests (its 8.12 table, kb/Work PB5599) and "  # spec_pdf: names-the-file
                               "EcRaiseSiteDriftTests (the EXIT, GOBACK and RAISE syntax rules, kb/Work PB6175)",
    "specs/ISO_COBOL_2023.md": "the standard's text, the ORACLE (CLAUDE.md rule 1): ~45 Unit and Conformance classes derive their "  # spec_pdf: names-the-file
                          "expected tables from it",
    "src/WiseOwl.Cobol.Analyzers/AnalyzerReleases.Shipped.md": "the build's analyzers' release-tracking record, an AdditionalFile "
        "of their build (RS2008, RS2000): every src project's build reads it, and BuildGraph's AnalyzerBuildsOnceDriftTests stages it "
        "(kb/Work PB4950)",
    "src/WiseOwl.Cobol.Analyzers/AnalyzerReleases.Unshipped.md": "the same record's unshipped rows, read as the shipped ones are",
}, tooling_under=("scripts/", ".github/", "tools/", ".claude/", ".gitattributes", "toolchain.env"),
   tooling_suffixes=(".py", ".ps1", ".sh"),
   # ⛔ TOOLING_READS: what the script self-tests read outside the scripts (module docstring), measured from the PASS store's
   # recorded inputs and held complete by `unclassified_reads` on every run. An entry names its readers; a directory
   # entry is a directory the readers read as data (its files, or its names through git). Narrow by design: a new
   # entry makes every change to its path a tooling change, which runs the self-tests.
   tooling_reads={
       ".agent-fleet.json": "scripts/orchestrator/test_orchestrate_adopt.ps1 and _ledger.ps1",
       ".gitmodules": "scripts/hooks/tooling_check.py (its PB2605 repro runs every registered hook), "
                     "scripts/hooks/test_forbidden_commands.py",
       "Directory.Build.props": "scripts/abi_pin.py (settling the ABI pin)",
       "FUZZ-LEDGER.md": "scripts/test_fuzz_history.py (the ledger's tracked text, kb/Work PB6899)",
       "LICENSE": "scripts/arch/census.py (read on Linux)",
       "WiseOwl.Cobol.Gate.slnf": "scripts/selftests/gate/test_host.py",
       "WiseOwl.Cobol.sln": "scripts/arch/census.py, scripts/linux-gate.sh, scripts/orchestrator/test_orchestrate_account.ps1",
       "conformance-suite/adapters/": "scripts/differential_fuzz.py (the GnuCOBOL and WiseOwl adapter files), "
                                      "scripts/orchestrator/run_probe.py (the WiseOwl adapter's environment)",
       "conformance-suite/argued-refutations/": "conformance-suite/harness/selftests/coverage/test_coverage.py (the points term "
                                                "excludes an argued point a stored UPHELD ruling covers)",
       "conformance-suite/fuzz-history.json": "scripts/test_fuzz_history.py (every record of the tracked history carries the "
                                              "night's date, kb/Work PB5371)",
       "conformance-suite/harness/": "scripts/line_endings.py, live_tools.py, temp_names.py, orchestrator/run_probe.py (it imports "
                                     "run.py and config.py) and the harness self-tests (the "
                                     "names of the harness files)",
       "conformance-suite/measurements/wiseowl/": "conformance-suite/harness/selftests/coverage/test_coverage.py (a test WiseOwl "
                                                  "cannot parse credits no points only beside its failure record)",
       "conformance-suite/profiles/wiseowl.json": "scripts/selftests/fuzz_pair/test_pair.py (the WiseOwl profile fuzz_pair loads with the adapter)",
       # The data under docs/ the script self-tests read (measured from the PASS store): each is out of the
       # inert lane, and a change to only it is the tooling lane (no compiler test reads it: the watch), so its readers run.
       "docs/conformance/": "the per-rule register pages: scripts/selftests/spec/conformance_source/ (test_reader.py, "
                            "test_shape.py), conformance_1985/test_render.py, scripts/spec/inventory_view.py, "
                            "scripts/differential_fuzz.py and fuzz_batch.py",
       "docs/history/": "scripts/history_sha.py (the rewrite's commit map)",
       "docs/rearchitecture/DESIGN-test-build-ci.md": "scripts/ci_bounds.py (the section its docstring cites)",
       "docs/rearchitecture/evidence/fleet-optimization/": "scripts/orchestrator/landing_measure.py and scripts/test_fuzz_triage.py",
       "docs/rearchitecture/spec-dispositions-2002/": "scripts/spec/cite.py, audit_code_citations.py, the lineage_reads and "
                                                     "measure_margin_levels self-tests",
       "docs/rearchitecture/spec-element-standing-1985.json": "scripts/selftests/spec/conformance_1985/test_render.py",
       "docs/rearchitecture/spec-lineage-*.json": "scripts/spec/test_audit_batch.py and the lineage_reads self-test",
       "docs/rearchitecture/spec-moves-1985/": "scripts/spec/test_audit_batch.py and the lineage_reads self-test",
       "docs/rearchitecture/spec-moves-2002/": "scripts/spec/test_audit_batch.py and the lineage_reads self-test",
       "docs/rearchitecture/spec-reconciliation/1985/TEXT-LAYER-RESIDUAL-VERDICTS.json": "the text_layer_diff self-test",
       "docs/rearchitecture/spec-reconciliation/2002/TEXT-LAYER-RESIDUAL-VERDICTS.json": "the text_layer_diff self-test",
       "docs/rearchitecture/spec-reconciliation/LEDGER-*.json": "the text_layer_diff self-test",
       "docs/rearchitecture/spec-reconciliation/figures-1985/": "scripts/spec/sweep_figures.py, audit_grammar_optional_words.py "
                                                               "and conformance-suite/harness/selftests/points/test_points.py",
       "docs/rearchitecture/spec-rule-catalog*.json": "every held edition's catalog: scripts/spec/cite.py, audit_annex_a1.py, "
                                                     "audit_code_citations.py, audit_doc_citations.py, work_inventory.py, "
                                                     "inventory_view.py, the spec self-tests and the harness's generate.py",
       "docs/rearchitecture/spec-unharvested-rule-blocks*.json": "scripts/spec/cite.py (a citation's extent), "
                                                                "audit_code_citations.py, audit_doc_citations.py, "
                                                                "scripts/arch/r2_collect.py and the spec self-tests",
       "global.json": "scripts/toolchain_audit.py (the SDK pin global.json's version and rollForward must accept)",
       "specs/ANSI_COBOL_1985.md": "scripts/spec/cite.py, citation.py, audit_code_citations.py, audit_doc_citations.py, "  # spec_pdf: names-the-file
                                   "sweep_figures.py and the spec self-tests (kb/Work PB6899)",
       "specs/ISO_COBOL_2002.md": "scripts/spec/cite.py, audit_code_citations.py, extract_rule_catalog.py and the spec "  # spec_pdf: names-the-file
                                  "self-tests (kb/Work PB6899)",
       "specs/ISO_COBOL_2014.md": "scripts/spec/cite.py, citation.py, audit_code_citations.py (kb/Work PB6899)",  # spec_pdf: names-the-file
       "specs/ISO_COBOL_2023.md": "scripts/spec/cite.py, audit_code_citations.py, audit_doc_citations.py, "  # spec_pdf: names-the-file
                             "scripts/differential_fuzz.py",
       "src/WiseOwl.Cobol.Cli/WiseOwl.Cobol.Cli.csproj":"scripts/guard-compiler.sh, guard-verify.sh, linux-gate.sh",
       "src/WiseOwl.Cobol.Compiler/Backend/CodeGenBackend.cs": "scripts/selftests/fuzz_pair/test_pair.py (the back end names `--pair` accepts "
                                                               "are BackendNames' spellings)",
       "src/WiseOwl.Cobol.Editions/ImplementorNames.cs": "conformance-suite/harness/generate.py --self-test (it holds "
                                                         "cobol_source.STDIN_DEVICES to the table's input devices)",
       "src/WiseOwl.Cobol.Frontend/Grammar/":"scripts/spec/grammar_source.py (the grammar files, whole)",
       "src/WiseOwl.Cobol.Lowering/Tree/EmitFamily.cs": "scripts/selftests/fuzz_pair/test_pair.py (the family names "
                                                                "`--families` accepts are EmitFamily's members, fuzz_pair.known_families)",
       "src/WiseOwl.Cobol.Runtime/Control/RuntimeAbi.cs": "scripts/abi_pin.py (settling the ABI pin)",
       "src/WiseOwl.Cobol.Runtime/RuntimeAbi.pin": "scripts/abi_pin.py (settling the ABI pin)",
       "tests/WiseOwl.Cobol.Benchmarks/GeneratedCode/GeneratedProgramBenchmarks.cs": "scripts/arch/perf_baseline.py",
       "tests/WiseOwl.Cobol.Benchmarks/Programs/": "scripts/arch/perf_baseline.py",
       "tests/WiseOwl.Cobol.Tests.BuildGraph/WiseOwl.Cobol.Tests.BuildGraph.csproj": "scripts/linux-gate.sh",
       "tests/WiseOwl.Cobol.Tests.Characterization/WiseOwl.Cobol.Tests.Characterization.csproj": "scripts/linux-gate.sh",
       "tests/WiseOwl.Cobol.Tests.Conformance/WiseOwl.Cobol.Tests.Conformance.csproj": "scripts/linux-gate.sh",
       "tests/WiseOwl.Cobol.Tests.RepoDrift/ArchitectureEdgesDriftTests.cs": "scripts/selftests/settle/test_settle.py (the edges "
                                                                             "settler runs its RatchetCommand)",
       "tests/WiseOwl.Cobol.Tests.RepoDrift/WiseOwl.Cobol.Tests.RepoDrift.csproj": "scripts/linux-gate.sh",
       "tests/WiseOwl.Cobol.Tests.RepoDrift/pins.json": "scripts/selftests/settle/test_settle.py (settle.table_findings reads "
                                                       "the classifications the pin declaration names)",
       "tests/WiseOwl.Cobol.Tests.Unit/CarrierLandingFormTests.cs": "scripts/spec/audit_annex_a1.py",
       "tests/WiseOwl.Cobol.Tests.Unit/Listing/citation-vectors.json": "scripts/spec/citation.py --self-test (the vectors it shares "
                                                                     "with the listing's C# reader, DESIGN-listing.md section 7.3)",
       "tests/WiseOwl.Cobol.Tests.Unit/WiseOwl.Cobol.Tests.Unit.csproj": "scripts/linux-gate.sh",
       "tests/_shared/HostLoad.cs": "scripts/host_resources.py (its self-test renders the host-load line the starved-child row reads, kb/Work PB6643)",
       "tests/_shared/ProcessObserver.cs": "scripts/host_resources.py (its self-test renders the non-observation the starved-child row reads, kb/Work PB6643)",
       "tests/_shared/SpecClauseText.cs": "scripts/spec/spec_headings.py",
       "tests/_shared/TestRepo.cs": "scripts/spec/drift_rules.py",
       "tests/_shared/one-leg-families.json": "scripts/one_leg_families.py (its self-test reads the committed declaration; "
                                              "scripts/test_population.py and shard_weights.py read it, kb/Work PB6592)",
       "tests/doc-facts/code-location-parity-cases.json": "scripts/spec/code_location.py and the code_reads self-test (the "
                                                          "resolver's parity fixture, kb/Work PB5863)",
       "tests/doc-facts/inventory-anchor-kinds.json": "scripts/spec/code_location.py (the document kinds the resolver leaves "
                                                      "to the document audit) and the code_reads self-test",
       "tests/external/gnucobol-verdict-baseline.tsv": "scripts/corpus_sweep.py (the differential's committed cases)",
       "tests/nist/corpus.tsv": "scripts/guard-nist-audit.sh, guard-verify.sh, linux-gate.sh, "
                                "scripts/orchestrator/test_orchestrate_account.ps1",
       "tests/nist/normalization-cases.json": "scripts/guard-verify.sh (the acceptance basis's parity table, kb/Work PB5460)",
       "tests/nist/run-environment.tsv": "scripts/guard-verify.sh (the NIST run environment both legs read, kb/Work PB3199)",
       "tests/version-matrix/": "the inventory and its schema (and the evidence records beside them: derivation-refutations/, "
                                "the lineage screen's fixture, the read records lineage-reads-<year>/): scripts/spec/audit_*.py, the ledger's and edition_status's cases, "
                                "scripts/orchestrator/land_lane.py, test_ledger_state.py, the rename audits and "
                                "the eleven test_orchestrate_*.ps1 parts",
   },
   # ⛔ CODE_READS: the tooling the compiler's build or tests read (module docstring, THE TOOLING LANE), held by the
   # watch on every Linux test run and by `check` (the INERT LANE audit) on every host. An entry names its readers: the
   # exact file a compiler test or the build reads, or a directory a compiler test reads below; a fact about the tooling
   # alone lives in that tooling's self-test, never here (item 1).
   code_reads={
       ".claude/skills/workstream/templates/wf_r2_review.js": "scripts/arch/test_wf_r2_review.mjs, the workflow's dry "
                                                               "run ArchReviewFleetDriftTests runs",
       ".gitattributes": "every compiler test: the checkout's bytes (line endings) of every file it reads",
       ".github/": "RepoDrift's CiArtifactDriftTests and ReadyToRunRuntimeDriftTests (every workflow and the results "
                   "actions)",
       "scripts/arch/": "RepoDrift's ArchCensusDriftTests (census.py) and ArchReviewFleetDriftTests (the R2 review workflow "
                      "scripts)",
       "scripts/build_targets.json": "scripts/test_population.py (GATED_ASSEMBLIES, the gated assemblies' one statement) "
                                     "and RepoDrift's GateLegDriftTests (the gated projects and the weights' assemblies, "
                                     "kb/Work PB5230)",
       "scripts/ci_workflow.py": "imported by scripts/test_population.py",
       "scripts/csharp_modifiers.json": "scripts/csharp_modifiers.py (imported by scripts/spec/drift_rules.py and "
                                        "code_location.py, which RepoDrift runs) and scripts/gen-vault-reference.ps1 (the "
                                        "build's Exec step and VaultReferenceGeneratorDriftTests): the C# modifier words",
       "scripts/csharp_modifiers.py": "imported by scripts/spec/drift_rules.py and code_location.py (RepoDrift's "
                                      "TrackedTreeScopeDriftTests, TestRepoDriftTests, SpecTraceabilityInventoryDriftTests) "
                                      "and scripts/arch/source_units.py",
       "scripts/detached.py": "imported by scripts/orchestrator/coord.py",
       "scripts/filter_population.py": "its self-test reads the built test assemblies",
       "scripts/gate_slot.py": "imported by conformance-suite/harness/run.py (the host-wide child budget its every process draws from, kb/Work PB6807: the runner both runner-drift tests start) and run by Conformance's ChildSlotCrossLanguageTests (`child-run`, the cross-language proof)",
       "scripts/gen-cobol-words.ps1": "a generator whose output a compiler drift test checks",
       "scripts/gen-constructs.ps1": "a generator whose output a compiler drift test checks",
       "scripts/gen-diagnostics-doc.ps1": "a generator whose output a compiler drift test checks",
       "scripts/gen-grammar-diagrams.ps1": "the build (the Cli project's Exec step) and RepoDrift's "
                                           "GrammarDiagramGeneratorDriftTests",
       "scripts/gen-reserved-words.ps1": "a generator whose output a compiler drift test checks",
       "scripts/gen-vault-reference.ps1": "the build (the Cli project's Exec step) and RepoDrift's "
                                          "VaultReferenceGeneratorDriftTests",
       "scripts/git_batch.py": "imported by scripts/spec/inventory_schema.py and inventory_store.py (the inventory view "
                               "conformance-suite/harness/generate.py reads, SuiteManifest; a partial clone's batched "
                               "blob reads, kb/Work PB4992)",
       "scripts/guard*.sh": "CorpusManifestTests, which LISTS scripts/ for every guard*.sh: a pattern, so a guard script "
                            "added later is the code lane too",
       "scripts/host_resources.py": "imported by scripts/gate_slot.py, which conformance-suite/harness/run.py imports (kb/Work PB6807)",
       "scripts/live_tools.py": "imported by scripts/standard_streams.py, scratch_repo.py and test_population.py",
       "scripts/one_leg_families.py": "imported by scripts/test_population.py (the gate's population check reads the "
                                      "one-leg families, kb/Work PB6592)",
       "scripts/orchestrator/account.py": "imported by scripts/orchestrator/budget.py",
       "scripts/orchestrator/budget.py": "imported by scripts/arch/r2_cost.py (ArchReviewFleetDriftTests)",
       "scripts/orchestrator/coord.py": "imported by scripts/arch/r2_inputs.py, r2_cost.py and scripts/spec/work.py "
                                        "(ArchReviewFleetDriftTests)",
       # Data the scripts above read, seen only by the watch (measured on Linux).
       "scripts/orchestrator/model_rules.json": "scripts/orchestrator/coord.py (RULES_PATH) for scripts/arch/r2_cost.py's "
                                                "self-test, which ArchReviewFleetDriftTests runs",
       "scripts/orchestrator/train_state.py": "imported by scripts/spec/work.py (scripts/arch/r2_inputs.py, "
                                              "ArchReviewFleetDriftTests): `work.py check` reads the journal of "
                                              "unobserved cases through it",
       "scripts/process_job.py": "imported by scripts/gate_slot.py, which conformance-suite/harness/run.py imports (kb/Work PB6807)",
       "scripts/rendered_views.py": "imported by scripts/spec/work.py (scripts/arch/r2_inputs.py, ArchReviewFleetDriftTests)",
       "scripts/scratch_repo.py": "imported by conformance-suite/harness/generate.py (SuiteManifest) and "
                                  "test_population.py",
       "scripts/selftest_layout.py": "imported by scripts/scratch_repo.py (its audit reads a file under a selftests/ tree as "
                                     "self-test code by the path rule, kb/Work PB5428)",
       "scripts/semgrep/baseline.json": "RepoDrift's RegistryShapeDriftTests (EveryPinAndBaseline_HoldsEntriesOnly opens "
                                        "each pin tests/WiseOwl.Cobol.Tests.RepoDrift/pins.json declares, and it is one)",
       "scripts/semgrep/verify.py": "imported by scripts/arch/r2_inputs.py (its semgrep step reads errors[] through verify's "
                                    "helpers, kb/Work PB4462 review R1-1; ArchReviewFleetDriftTests runs the self-test)",
       "scripts/sharedfile.py": "imported by scripts/orchestrator/coord.py",
       "scripts/spec/": "the spec extractors and audits a test runs or reads: RepoDrift's SpecTraceabilityInventoryDriftTests, "
                      "AnnexA2UndefinedListDriftTests, DerivedVerdictDriftTests, TrackedTreeScopeDriftTests, "
                      "CatalogCoverageDriftTests and TestRepoDriftTests, and the modules SuiteManifest's generate.py "
                      "imports (Unit, Conformance)",
       # The modules the scripts above IMPORT (`code_readers`' import closure).
       "scripts/standard_streams.py": "imported at startup by every script a compiler test runs: conformance-suite/"
                                      "harness/run.py and generate.py, scripts/spec/drift_rules.py, audit_annex_a1.py, "
                                      "extract_annex_a2.py, audit_derivations.py, derive_verdict_batch.py, "
                                      "scripts/arch/census.py and r2_*.py, test_population.py",
       "scripts/telemetry/otlp_sink.py": "imported by scripts/telemetry/usage_report.py",
       "scripts/telemetry/usage_report.py": "imported by scripts/orchestrator/budget.py",
       "scripts/test_population.py": "every gate leg: it plans the population the compiler tests run",
       "toolchain.env": "every compiler test and the build: the SDK they run on (the toolchain manifest, kb/Work PB4007)",
       "tools/ArchCensus/RuleFixtures.cs": "RepoDrift's ArchCensusDriftTests (CensusHost_DeclaresEveryRuleFixtureArm "
                                           "holds the host's rule-fixture arms by name, kb/Work PB2744)",
       "tools/ArchCensus/TestArtifacts.cs": "RepoDrift's ArchCensusDriftTests (CensusHost_NamesTheLocatorTheDriftTestsCall "
                                            "pins its LocatorMetadataName to typeof(TestRepo), kb/Work PB3201)",
       "tools/rr/rr.war": "scripts/gen-grammar-diagrams.ps1 (the build's Exec and GrammarDiagramGeneratorDriftTests)",
   },
   # ⛔ CORPORA: THE ACCEPTED RESIDUE (b) (module docstring): the two INERT trees every
   # landing grows. A script self-test may read them without a TOOLING_READS entry, so a change to only them stays the inert
   # lane; the audits that govern them run in every lane, and CI's linux-self-tests job runs every Linux self-test in each
   # merge group.
   # Nothing else is excused.
   corpora={
       "DEVLOG/": "devlog.py check (the DEVLOG audit), in every lane; the planner and pruning self-tests read entries",
       "kb/": "work.py check and work_inventory.py (the WORK REGISTER audit), rendered_views.py --check, in every lane; "
              "make_dispatch_specs' and ledger_plan's self-tests read the register",
   })


#: ⭐ THE SUITE LANE (docs/rearchitecture/DESIGN-test-build-ci.md §3.18): a change that only ADDS conformance cases, with the
#: records that grow with them, runs no whole population locally: the audits (the generator's refusals, the points records
#: and the coverage among them), the generator, and the added cases on the built compiler. A case is a test of the
#: compiler, so the merge group's whole population is the net, as for every lane. The local gate alone takes this lane
#: (`gate_host.Host.lane`): `classify`, which CI's `changes` job reads, still calls such a change the full lane. An ADDED
#: file under SUITE_ADDED, a .json or .md file under SUITE_RECORDS, and an inert path are the lane's; anything else (an
#: edited or deleted case, a harness script, the compiler, another test) is not.
SUITE_ADDED = ("conformance-suite/cases/",)
SUITE_RECORDS = ("conformance-suite/baselines/", "conformance-suite/measurements/", "conformance-suite/wiseowl/points/",
                 "conformance-suite/wiseowl/status-reads/", "tests/nist/crosswalk/", "kb/Work/", "DEVLOG/pending-")
SUITE_RECORD_SUFFIXES = (".json", ".md")


#: A refusal case's expected diagnostics, `<id>.json`: the suite lane's when it belongs to a case the change ADDS.
SUITE_DIAGNOSTICS = "conformance-suite/wiseowl/diagnostics/"


def suite_refusal(classification: Classification, status: dict[str, str]) -> str | None:
    """Why a change whose paths map to their git status letter (A, M, D, ...) is NOT the suite lane, naming the first path
    that keeps it out, or None when it is: at least one ADDED case file, and every path an added case file, the expected
    diagnostics of an added case, a record, or inert."""
    added = [p for p, st in status.items() if st == "A" and p.startswith(SUITE_ADDED)]
    if not added:
        return "it adds no conformance case"
    added_ids = {Path(p).stem for p in added}
    for p, st in sorted(status.items()):
        if p.startswith(SUITE_ADDED):
            if st != "A":
                return f"it {'edits' if st == 'M' else 'deletes' if st == 'D' else 'changes'} an existing case file, {p}"
        elif p.startswith(SUITE_DIAGNOSTICS):
            if st != "A" or Path(p).stem not in added_ids:
                return f"{p} is the expected diagnostics of a case it does not add"
        elif not ((p.startswith(SUITE_RECORDS) and p.endswith(SUITE_RECORD_SUFFIXES)) or classification.is_inert(p)):
            return f"{p} is neither an added case, its record, nor inert"
    return None


def suite_lane(classification: Classification, status: dict[str, str]) -> Lane | None:
    """The suite lane of a change (`suite_refusal` says why not), or None when it is not one."""
    if suite_refusal(classification, status) is not None:
        return None
    added = [p for p, st in status.items() if st == "A" and p.startswith(SUITE_ADDED)]
    return Lane("suite", f"{len(added)} of {len(status)} changed path(s) add conformance cases, e.g. {added[0]}, and the "
                "rest are their records or inert: the audits, the generator and the added cases on the built compiler",
                tooling=False, reads_tooling=False)


def suite_case_folders(status: dict[str, str]) -> list[str]:
    """THE CASES THE SUITE LANE RUNS, by folder: every folder under SUITE_ADDED that the change ADDS a file to (status as
    `suite_lane` reads it). A file added beside an existing case (an edition's `.out`, a `.in`, a copybook, a file a case
    names) changes the cases of its folder as much as an added `.cob` does, so every case of the folder runs: the simplest
    superset that holds every changed case."""
    return sorted({p.rsplit("/", 1)[0] for p, st in status.items() if st == "A" and p.startswith(SUITE_ADDED) and "/" in p})


def changed_status(root: Path, base: str, head: str = "HEAD") -> dict[str, str]:
    """Each path `head` changes against `base`, to its git status letter (no renames: a rename is a delete and an add).
    Raises CalledProcessError."""
    out = subprocess.run(["git", "-C", str(root), "diff", "--name-status", "--no-renames", "-z", base, head],
                         capture_output=True, check=True).stdout
    fields = [f for f in out.decode("utf-8").split("\0") if f]
    return {fields[i + 1]: fields[i][0] for i in range(0, len(fields) - 1, 2)}


def changed(root: Path, base: str, head: str = "HEAD") -> list[str]:
    """The paths `head` (a commit or a tree) changes against `base`, both names of a rename. Raises CalledProcessError."""
    out = subprocess.run(["git", "-C", str(root), "diff", "--name-only", "--no-renames", "-z", base, head],
                         capture_output=True, check=True).stdout
    return [p for p in out.decode("utf-8").split("\0") if p]


def tracked(root: Path) -> list[str]:
    out = subprocess.run(["git", "-C", str(root), "ls-files", "-z"], capture_output=True, check=True).stdout
    return [p for p in out.decode("utf-8").split("\0") if p]
