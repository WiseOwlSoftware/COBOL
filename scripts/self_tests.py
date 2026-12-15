#!/usr/bin/env python3
# SELF-TEST-CLOCK: real — its arms run nested runners that move the clock themselves, and compare it with file modification times
"""self_tests.py — THE ONE RUNNER OF EVERY SCRIPT SELF-TEST among the live tools.

    python scripts/self_tests.py            # every self-test that needs no build, in parallel; exit 0 only when all pass
    python scripts/self_tests.py --built    # the ones that read the BUILT test assemblies (after a solution build)
    python scripts/self_tests.py --list     # print what discovery found, and how each would run here
    python scripts/self_tests.py --budget 8 # one phase at another budget width: a measurement only (THE BUDGET)
    python scripts/self_tests.py --only scripts/selftests/orchestrator/plan_wave/test_planner.py   # named files, by hand
    python scripts/self_tests.py --self-test

THE CASE LAYOUT (DESIGN-orchestrator-loop.md section 16.2): every run first calls
scripts/selftest_layout.py over the tracked tree, and a refusal is the run's verdict (`=== SELF-TESTS: RED — layout: … ===`),
so no gate, CI job or hand run runs the self-tests of a tree that breaks it. A file under a `<root>/selftests/` tree runs
as any `test_*.py` does (rule b), with `PYTHONPATH` = `scripts/` prepended in `Runner.run_one`, the one place, so its
`import selftest_cases` resolves; run bare it fails at that import. `--only <path> ...` runs the named discovered files.

⛔ WHY ONE RUNNER, AND WHY DISCOVERY. Hand lists of self-tests (one in the gate driver's AUDITS, another in a CI job, another
in linux-gate.sh) diverge, and a self-test on none of them (the loop's unit choice, the allocator's lock, the wave
planner, …) runs in no gate and no CI job at all, so a regression in it passes everything. A list goes stale the day a
self-test is added.
This runner FINDS them, and the local gate (scripts/gate_audits.py AUDITS, only for a change that touches tooling,
and beside its build and legs, never inside the gate slot), the Linux gate
(scripts/linux-gate.sh leg `selftests`) and CI (`linux-self-tests` on Linux and `windows-self-tests` on Windows, each a
matrix of shards, `--shard K/N`) all run
THIS entry point, so no gate can run a self-test CI does not, or the reverse (the CI invariant).

THE DISCOVERY RULE (one rule, `discover`): a tracked file under one of the live tools' trees (`live_tools.ROOTS`:
scripts/, .claude/ and the conformance suite's harness, whose generator is a gate audit and must self-test like one)
is a self-test when
  (a) it HANDLES `--self-test`: a .py file whose code (not a docstring or a comment) compares an argument with the
      string `--self-test` or declares it with `add_argument` — read from its syntax tree, so a script that only
      PASSES `--self-test` to another one is not one; a .sh file with a `--self-test)` case arm or a
      `= "--self-test"` test outside a comment. It runs as `<file> --self-test`.
  (b) otherwise, it is NAMED `test_*.py` or `test_*.ps1`: a standalone test script. It runs bare.
This runner's own self-test holds the rule to a broader net over the real tree (`net`), so a self-test
written in a shape this rule misses fails a self-test instead of silently never running; it also holds every gate entry
point to running this runner and naming no self-test by hand (`entry_point_arms`).

PLATFORM: every self-test runs on every platform unless its file declares otherwise, on a `#` comment line among its
first HEADER_LINES lines (so a docstring that SHOWS the marker, as this one does, never declares it):
    # SELF-TEST-PLATFORM: windows — <why it cannot run elsewhere>
On another platform it is reported `NOT RUN on <platform>: …` with that reason, on its own line and in the verdict —
never skipped silently. CI's `windows-self-tests` job runs this runner too, so a Windows-only self-test still runs in
CI.

BUILD: a self-test that reads the BUILT test assemblies (filter_population.py asks vstest which tests a filter selects)
declares it the same way:
    # SELF-TEST-NEEDS: build — <what it reads>
The default run names it `deferred to --built` in its verdict; `--built` runs exactly those, after a solution build
(the gate driver right after its build, concurrently with the legs, only for a change that touches tooling; CI's
`linux-built-self-tests` job; linux-gate.sh after its audit clone's build, when its --legs asks for unit or conformance). The default run never builds: it is one of the
gate's audits, which run outside the gate slot, and the slot is what rations builds.

POPULATION: every self-test that passes is held to the tooling flag (scripts/lane_classification.py): what it read
must be tooling, a TOOLING_READS entry or under a CORPORA entry (DEVLOG/, kb/), else it is RED naming the path; an
INERT path is judged too (the inert lane runs no self-test, so a self-test may read no inert path). The one exemption is a self-test
that reads the tracked tree as a population, declared the same way and checked against the trace (a declaration whose
trace shows no git command over the whole repository is RED; a whole-tree git command without the declaration is judged):
    # SELF-TEST-POPULATION: tree — <why it reads the whole tracked tree>

UNKEYED READ (the owner's rule): a self-test that passes but whose trace holds a read the tracer
cannot key (self_test_inputs.py `UnkeyedRead`: a git subcommand, option or argument form outside `GIT_GRAMMAR`, the
declared grammar `git_reads` reads a command by; pathspec magic it does not model; a path outside the repository or past
its top; a trace record of no known kind) is RED, labelled `UNKEYED READ`, naming each command and its directory, and
records no PASS. It is never keyed as the whole tree: such a read is a hermeticity defect of the self-test (run git in
its scratch repository) or a gap in the grammar (declare the form).

THE CLOCK PROOF (scripts/self_test_clock.py; DESIGN-test-build-ci.md §3.14.10): a Python self-test whose
run opened a tracked `.py` file that can read the wall clock is run a SECOND time, in the same budget place, with the clock
moved forward CLOCK_SHIFT_DAYS in every Python process it starts, and passes only if both runs do. A fixture dated near
its authoring day goes RED in the first gate that runs the self-test, not on the day the clock overtakes
it. A self-test that compares the clock with a REAL one the shift cannot move (a file's modification time, a process's
start time, a git commit time) declares it, with the reason, on a `#` line among its first HEADER_LINES lines:
    # SELF-TEST-CLOCK: real — <the real clock it compares the Python clock with>
and a recorded PASS carries the last day its proof covers, so `--reuse` never answers past it. The shifted proof is
recorded under its own CLOCK KEY (kb/Work PB5226; self_test_clock.py THE CLOCK KEY): the self-test's own file and the
inputs of its run that show a syntactic sign of time handling (a time-module import, a clock read, a date literal or a
dated data file). A `--reuse` run that must re-run the self-test (its PASS inputs changed) but finds, after the first
run, a proof recorded under the same key inside its horizon runs it ONCE and says `clock proof reused`; the new PASS
keeps that proof's day and horizon. A run without `--reuse` (CI, the Linux gate, a hand run) always runs both. The
residue, accepted and pinned by this file's self-test a module with no time import, no clock read and no
date literal that does arithmetic or comparison on time values handed to it is outside the key, so an edit to it reuses
the 400-day-ahead answer; today's answer is still tested on every re-run, and every CI run (the merge group's Windows
self-tests, the nightly) runs both runs fresh, so such a change is caught before main, at the price of a bounce.

ISOLATION: each self-test runs with `COBOL_COORD_DIR` pointed at a fresh private directory, so none can read or write
the live coordination state (`E:\\COBOL-coord`: the loop's units, leases and allocations), and without git's
repository-selection variables (`git rev-parse --local-env-vars`), so a self-test that builds a scratch repository
never acts on the caller's, and with `GIT_CONFIG_GLOBAL` naming a private config that holds only a
git identity, so a self-test that commits behaves the same on a developer's machine and on a CI runner with no global
config. On Windows each self-test's TEMP (and TMP, TMPDIR) is a junction to a directory of the run's scratch
(`aliased_temp`): CI's `windows-self-tests` runner hands every process the 8.3 alias `C:\\Users\\RUNNER~1\\...` as TEMP,
a spelling that is not the directory's canonical path, so a self-test that compares a path it built under TEMP with one
a tool resolved is red there, and with a junction it is red here too (#714's bounce row 25).
On Windows `bash` is Git for Windows' own (host_bash.py), never System32's WSL launcher, which a
PATH lookup can find first. The public-skills submodule some of them import (`tools/claude-skills`:
`check_practices.py`) is fetched once when absent, as CI's fleet-practices step does.

REUSE (DESIGN-test-build-ci.md §3.14.10): every run of a self-test is TRACED, and each PASS is recorded
with the content of everything it read (scripts/self_test_inputs.py: the files and directory listings its Python
processes touched, plus what a PowerShell or bash script mentions and the runner itself) in the pipeline's ONE store
(scripts/pipeline/keys.py `Store`, `<git common dir>/cobol-pipeline-keys/`, shared by every checkout of the repository,
never keyed on a branch), as an observation of the `selftest` family at its key (`Passes`: the platform and Python, the
digest of what the run read, the key code and the host's environment). A RED or a HANG is recorded at the key of what
its run read too, so a flake at a key stops that key carrying until a kb/Work defect names it (keys.py THE CARRY RULE).
`--reuse` — every GATE's run (one shape since kb/Work PB3022) — reports a self-test REUSED, without running it, while
a recorded PASS's inputs are all unchanged on this tree and its key carries; a branch that changes nothing a self-test reads reuses the
PASS an earlier gate recorded, and a change re-runs exactly the self-tests that read what it changed (and records each
new PASS). The default run —
CI, the Linux gate, a hand run — reuses nothing: it runs every self-test, and records each PASS. The `--built` phase
reads build output no key covers, so it always runs and never records.

THE BUDGET: at most BUDGET_CAP self-tests run at once on the MACHINE, from every gate of every checkout
together — one OS lock file per place under `<git common dir>/cobol-self-test-slots/`. A self-test waits for a place
before it starts and holds it to its end, so one gate alone runs as wide as the cores, and N gates share the cores
instead of multiplying them: a gate's self-test time does not grow with the number of gates. A gate's
self-tests run OUTSIDE its gate slot: a red one fails the gate without queueing behind other
gates' builds and legs; the budget is their own, so they never wait for a whole gate either.
WHETHER THE CORES ARE THE LIMIT: the verdict line says how busy the host's processors were across the
phase (`HostCpu`, the reading HostLoad.cs takes). Near 100 % the cores were the limit and a wider budget cannot shorten
the phase; well below it, the self-tests were waiting and a wider one may, which `--budget N` measures (one run at
another width; never a gate's or CI's setting, since a run wider than the others takes the places above their width).

NO VERDICT FROM THE CLOCK (the owner's no-wall-clock rule): a self-test is never RED for being slow. A run
that is still going HANG_AFTER_S after it took its budget place is stopped and reported HANG, with its output so far —
its own state, verdict and exit code, never RED.

THE VERDICT LINE: `=== SELF-TESTS: GREEN — n ran, r reused (inputs unchanged since a recorded PASS) in m s (budget B
places machine-wide; w s waited for places; the host's P processors u% busy) (k not run on <platform>) ===`,
`=== SELF-TESTS: RED — …` or
`=== SELF-TESTS: HANG — …`. A self-test that RAN says WHY on its console line — `first run: no PASS
recorded for <platform>, Python <v>` or `re-run: N input(s) changed since the newest PASS — a, b, c (+k more)` — and
how long it waited for a budget place when that was a second or more, so a gate log shows what a re-run cost and what
caused it (50 of 75 re-ran in every first gate of wave 1062, the slowest 6 min, with no line saying why).
Exit 0 GREEN, 1 RED, 2 NOT RUN (discovery or the submodule fetch failed), 3 HANG (no red, at least one hang).

THE VERDICT FILE (DESIGN-test-build-ci.md §3.14.10): every run that reaches a verdict line also writes it as data,
`self-tests.<platform>.<phase>[.<k>of<n>].json` in `--verdict-dir` (VERDICT_DIR under the repository by default; the
gate passes its run directory, so a gate's record keeps what each self-test did). It names EVERY discovered self-test
with its state in this run: GREEN, RED, HANG, REUSED, or NOT RUN and why (another platform's, the other phase's, another
shard's, not named by `--only`); and the platform, the phase, the shard, the verdict line and the exit code; on a CI
runner also the run's id (GITHUB_RUN_ID). Every CI job that runs this runner uploads the directory as a `test-results-*`
artifact of its own, the pattern queue_facts.fetch_bounce_results downloads, so the landing lane reads a merge-group
red's self-tests from data, the job that ran them named by the artifact (land_lane.py `red_checks`), never from a log. `read_verdict` is the file's one reader. A file that cannot be written is
said on the console, and the verdict stands.

THE RED FILE (DESIGN-test-build-ci.md §3.14.10): with `--red-file PATH` a run says each self-test that ends RED the
moment it ends, as one whole line appended to PATH (`RedFile`: the self-test's path and its first failing line,
`first_failure`) once its report is on the console, so a reader learns of the red while the run goes on to its end and
its verdict, and a run stopped after it said a red has already printed that red's report: the gate's SELF-TESTS audit
reads it, prints the red at once and stops its test hosts (gate_host.Host.audits). It is a FILE, never a pipe: an
append never waits for a reader, so a slow or dead reader cannot hold the run; the reader takes only whole lines, each
once, so it never reads a line half-written and misses none, however late it looks (the gate reads the file once more
after the run ends). Only a RED is said: a hung self-test is HANG, never a red. A line that cannot be written is said on
the console, and the run and its verdict go on.
"""
from __future__ import annotations

import argparse
import ast
import concurrent.futures
import contextlib
import datetime as dt
import fnmatch
import hashlib
import json
import os
import random
import re
import shutil
import subprocess
import sys
import tempfile
import threading
import time
from dataclasses import dataclass
from pathlib import Path
from typing import Callable, Iterator

import detached  # this directory's: the one opener of a file a process appends records to
import host_bash  # this directory's: the bash a host runs a repository script with
import process_job  # this directory's: the self-test's whole process tree, stopped as one
import sharedfile  # this directory's: the one Windows share-retry rule for files several processes read and replace
import live_tools  # this directory's: the one list of the live tools' trees, which discovery reads
import selftest_layout  # this directory's: the case layout rule, called first by every run
import lane_classification  # this directory's: the one classification of what a change touches, whose tooling flag `_record` proves
import self_test_inputs as inputs  # this directory's: what a self-test read, and the tracer that records it
import self_test_clock as clocks  # this directory's: the clock a self-test's PASS is proven against
from pipeline import worktree_lease  # THE lease model: a self-test writes no worktree lock outside its scratch
from pipeline import capacity  # scripts/pipeline/: the governor, which every self-test run is under
from pipeline import git  # scripts/pipeline/: the one door to git
from pipeline import keys  # scripts/pipeline/: the one store, the key and the carry rule (DESIGN-pipeline.md 5.2)
from pipeline.capacity import ExclusiveLock, git_common_dir  # scripts/pipeline/: the OS file lock every gate place is
# this directory's: the one scratch-repository fixture, whose identity, maintenance settings and scrubbed environment
# the private global config and every self-test's environment share
from scratch_repo import IDENTITY, NO_AUTO_MAINTENANCE, ScratchRepo, config_text, git_env
from standard_streams import ensure_utf8

REPO = Path(__file__).resolve().parents[1]
FLAG = "--self-test"
VERDICT = "=== SELF-TESTS: "
#: The option that names THE RED FILE (module docstring); the gate's form of the SELF-TESTS audit passes it.
RED_FILE_OPTION = "--red-file"
#: The submodule `check_practices.py` lives in (the plan_wave fixtures import it).
SUBMODULE = "tools/claude-skills"
#: ⛔ A HANG DETECTOR, NEVER A VERDICT ON SPEED (module docstring): counted from the moment the self-test holds its
#: budget place, so waiting behind other gates never counts, and set far above every PASS measured — the slowest,
#: test_orchestrate_stop.ps1, took 466 s beside four other gates and 1,291 s under an unbounded fleet load. A run past it is HANG, exit HANG_EXIT.
HANG_AFTER_S = 3600
HANG_EXIT = 3
#: The machine-wide budget (module docstring): one place per processor of the host's budget (`capacity.budget_processors`:
#: the processors less the owner's reserve, DESIGN-pipeline.md section 5.6). Whether a 4-core CI runner gains from more places is a measurement, since
#: the self-tests start processes and touch disk: the verdict line says how busy the host's processors were across the run (`HostCpu`), which answers it from every
#: run, and `--budget N` runs one phase at another width for a measurement.
BUDGET_CAP = capacity.budget_processors()
BUDGET_DIR = "cobol-self-test-slots"
BUDGET_POLL_S = 0.25
#: The self-tests' family in the one store (keys.DECLARATIONS), and the version of what its PASS detail holds: a detail
#: of another version is no PASS (its run is keyed on what a run then recorded, not on what a run records now).
FAMILY = "selftest"
DETAIL_SCHEMA = 1
#: A marker counts only on a `#` line among a file's first lines: its header comment.
HEADER_LINES = 5

PLATFORM_RE = re.compile(r"^#\s*SELF-TEST-PLATFORM:\s*(windows|linux)\s*[—-]+\s*(\S.*?)\s*$", re.MULTILINE)
NEEDS_RE = re.compile(r"^#\s*SELF-TEST-NEEDS:\s*(build)\s*[—-]+\s*(\S.*?)\s*$", re.MULTILINE)
POPULATION_RE = re.compile(r"^#\s*SELF-TEST-POPULATION:\s*(tree)\s*[—-]+\s*(\S.*?)\s*$", re.MULTILINE)
SH_FLAG_RE = re.compile(r"""^(?!\s*#).*(?:^|\s)--self-test\)|^(?!\s*#).*=\s*["']--self-test["']""", re.MULTILINE)


def _tool(name: str) -> str:
    """The interpreter the PATH names; `bash` is the host's own (host_bash.bash: on Windows Git Bash, never a PATH
    lookup)."""
    return host_bash.bash() if name == "bash" else shutil.which(name) or name


def this_platform() -> str:
    return "windows" if os.name == "nt" else "linux"


@dataclass(frozen=True)
class SelfTest:
    path: str                 # repository-relative, forward slashes
    handles_flag: bool        # runs as `<file> --self-test` (rule a), else bare (rule b)
    platform: str | None      # None: every platform
    platform_reason: str
    needs_build: bool = False  # reads the built test assemblies: run by `--built`, never by the default run
    build_reason: str = ""
    population: str = ""      # why it reads the tracked tree as a population (SELF-TEST-POPULATION); "" when it does not

    def command(self) -> list[str]:
        """The command line, run with the repository root as its cwd. The path stays RELATIVE with forward slashes:
        Git Bash on Windows reads the backslashes of an absolute Windows path as escapes."""
        f = self.path
        tail = [FLAG] if self.handles_flag else []
        if self.path.endswith(".py"):
            return [sys.executable, f, *tail]
        if self.path.endswith(".ps1"):
            return [_tool("pwsh"), "-NoProfile", "-NonInteractive", "-File", f, *tail]
        return [_tool("bash"), f, *tail]

    def runs_on(self, platform: str) -> bool:
        return self.platform is None or self.platform == platform


# ── discovery ────────────────────────────────────────────────────────────────────────────────────────────────────────


def _is_flag(node: ast.AST) -> bool:
    return isinstance(node, ast.Constant) and node.value == FLAG


def _contains_flag(node: ast.AST) -> bool:
    return any(_is_flag(n) for n in ast.walk(node))


def py_handles_flag(source: str) -> bool:
    """True when the module's CODE compares an argument with `--self-test` (`"--self-test" in sys.argv`,
    `argv[:1] == ["--self-test"]`) or declares it (`add_argument("--self-test", …)`). A list that only passes the flag
    to a subprocess, a docstring and a comment are not. A module that does not parse raises SyntaxError: discovery
    cannot tell whether it is a self-test, so it fails rather than leaving it out."""
    tree = ast.parse(source)
    for node in ast.walk(tree):
        if isinstance(node, ast.Compare) and _contains_flag(node):
            return True
        if (isinstance(node, ast.Call) and isinstance(node.func, ast.Attribute) and node.func.attr == "add_argument"
                and any(_is_flag(a) for a in node.args)):
            return True
    return False


def classify(rel: str, text: str) -> SelfTest | None:
    """The discovery rule for ONE file (module docstring): a SelfTest, or None when the file is not one."""
    name = rel.rsplit("/", 1)[-1]
    if rel.endswith(".py"):
        handles = py_handles_flag(text)
    elif rel.endswith(".sh"):
        handles = bool(SH_FLAG_RE.search(text))
    elif rel.endswith(".ps1"):
        handles = False
    else:
        return None
    if not handles and not (name.startswith("test_") and name.endswith((".py", ".ps1"))):
        return None
    header = "\n".join(text.splitlines()[:HEADER_LINES])
    m = PLATFORM_RE.search(header)
    b = NEEDS_RE.search(header)
    pop = POPULATION_RE.search(header)
    return SelfTest(rel, handles, m.group(1) if m else None, m.group(2) if m else "", b is not None,
                    b.group(2) if b else "", pop.group(2) if pop else "")


def discover(repo: Path = REPO) -> list[SelfTest]:
    found = []
    for rel in live_tools.tracked(repo, (".py", ".sh", ".ps1"), git_env()):
        # A tracked script that cannot be read is a discovery FAILURE (the verdict says NOT RUN), never a file quietly
        # left out: an unreadable self-test would otherwise run nowhere while the verdict stayed GREEN. (A file deleted
        # from the working tree is no script to read: `live_tools.tracked` does not list it.)
        try:
            text = (repo / rel).read_text(encoding="utf-8")
        except (OSError, UnicodeDecodeError) as e:
            raise OSError(f"cannot read the tracked script {rel} to classify it: {e}") from e
        try:
            t = classify(rel, text)
        except SyntaxError as e:
            raise OSError(f"the tracked script {rel} does not parse, so discovery cannot classify it: {e}") from e
        if t is not None:
            found.append(t)
    return found


# ── running ──────────────────────────────────────────────────────────────────────────────────────────────────────────

def ensure_submodule(repo: Path, say) -> str | None:
    """Fetch the public-skills submodule when this checkout lacks it. Returns the failure, if any."""
    if (repo / SUBMODULE / "skills").is_dir():
        return None
    say(f"self-tests: fetching the {SUBMODULE} submodule (absent in this checkout)")
    r = git.run("submodule", "update", "--init", SUBMODULE, cwd=repo, check=False, env=git_env())
    if r.returncode != 0 or not (repo / SUBMODULE / "skills").is_dir():
        return f"`git submodule update --init {SUBMODULE}` failed (exit {r.returncode}): {r.stderr.strip()}"
    return None


#: A self-test's state in one run: it ran and passed or failed, it hung, a recorded PASS was reused, or it does not
#: run on this platform.
GREEN, RED, HANG, REUSED, NOT_RUN = "GREEN", "RED", "HANG", "REUSED", "NOT RUN"


@dataclass
class Result:
    test: SelfTest
    state: str                # GREEN · RED · HANG · REUSED · NOT RUN
    rc: int | None            # the exit code when it ran; None otherwise
    seconds: float
    output: str
    note: str = ""            # what the console line adds: why it ran, why no PASS was recorded, which reused
    waited: float = 0.0       # seconds it waited for a budget place before it ran


def report_line(r: Result) -> str:
    """THE REPORT LINE of one self-test's result, the line every run prints for it (`Runner._report`) and `reported`
    reads back: its path, its state and what the run adds."""
    flag = " --self-test" if r.test.handles_flag else ""
    state = f"RED (exit {r.rc})" if r.state == RED else r.state
    return (f"self-test {r.test.path}{flag}: {state}"
            + (f" in {r.seconds:.1f}s" if r.state not in (REUSED, NOT_RUN) else "")
            + (f" (after {r.waited:.1f}s waiting for a budget place)" if r.waited >= 1.0 else "")
            + (f" — {r.note}" if r.note else ""))


#: A report line (`report_line`) at the start of a line: the self-test's path and its state. A red or hung self-test's
#: own output follows its line indented, so no line of it is read as a report.
REPORTED = re.compile(r"^self-test (\S+?)(?: --self-test)?: (GREEN|RED|HANG|REUSED|NOT RUN)\b")


#: The verdict's words for a run whose `--only` names a path no discovered self-test has (`undiscovered` reads it back).
ONLY_UNKNOWN = "NOT RUN — --only names no discovered self-test: "


def undiscovered(output: str) -> list[str]:
    """The paths a run's `--only` named that no discovered self-test has (its NOT RUN verdict, ONLY_UNKNOWN), [] for any
    other run: the probe answers each ABSENT at the commit it observes (probe.observe)."""
    head = VERDICT + ONLY_UNKNOWN
    line = next((ln for ln in output.splitlines() if ln.startswith(head)), "")
    return line[len(head):].removesuffix(" ===").split(", ") if line else []


def reported(output: str) -> dict[str, str]:
    """{self-test path: its state} of every report line in a run's output (`report_line`): GREEN, RED, HANG, REUSED or
    NOT RUN. The READY stamp reads a red self-test audit's red tests by it, and the probe a self-test's answer at
    another commit (probe.observe)."""
    return {m.group(1): m.group(2) for line in output.splitlines() if (m := REPORTED.match(line))}


# ── THE RED FILE (module docstring) ─────────────────────────────────────────────────────────────────────────────────

#: A line of a red self-test's output that says what failed (`first_failure`): a FAIL line (a case file's, this runner's
#: own arms', a PowerShell test's) or a ⛔ line (the runner's own: a PASS it cannot record, an UNKEYED READ, a clock proof).
FAILURE_LINE = re.compile(r"^\s*(?:FAIL(?:ED)?\b|⛔)")
#: The header of a Python traceback, whose exception line is the first line after it indented no deeper than it.
TRACEBACK = "Traceback (most recent call last):"
#: The longest first failing line a red's line carries; a longer one is cut and ends in `…`.
FIRST_FAILURE_CHARS = 240


def first_failure(output: str) -> str:
    """The first line of a red self-test's `output` that says what failed: its first FAILURE_LINE, else the exception
    line of its first Python traceback, else "" (nothing the runner can point at). Stripped, and cut to
    FIRST_FAILURE_CHARS."""
    lines = output.splitlines()
    first = next((line.strip() for line in lines if FAILURE_LINE.match(line)), "")
    if not first:
        for i, line in enumerate(lines):
            if line.strip() == TRACEBACK:
                depth = len(line) - len(line.lstrip())
                first = next((after.strip() for after in lines[i + 1:]
                              if after.strip() and len(after) - len(after.lstrip()) <= depth), "")
                break
    return first if len(first) <= FIRST_FAILURE_CHARS else first[:FIRST_FAILURE_CHARS - 1] + "…"


@dataclass(frozen=True)
class Red:
    """One red self-test as THE RED FILE says it: its repository path and its first failing line ("" when its output
    has none, `first_failure`)."""
    test: str
    first: str


class RedFile:
    """THE RED FILE (module docstring) at `path`: the run appends each red self-test as one whole line (`append`); a
    reader takes the reds of the whole lines written since it last looked (`heard`). One line is one JSON object,
    `{"first": …, "test": …}`, in ASCII (JSON escapes the rest), so no line holds a line break."""

    def __init__(self, path: Path):
        self.path = path
        self._taken = 0   # the reader's place: the bytes of the whole lines it has taken

    def append(self, red: Red) -> None:
        """Append `red` as one whole line, in one write; OSError when the file cannot be written."""
        line = json.dumps({"first": red.first, "test": red.test}, sort_keys=True) + "\n"

        def write() -> None:
            with detached.open_shared_text(self.path) as f:
                f.write(line)
        sharedfile.retry(write)

    def heard(self) -> list[Red]:
        """The reds of the whole lines written since the last call, in the order they were written; [] while the file
        does not exist. A line still being written is taken by a later call, whole. ValueError naming the file for a
        line that is no red's."""
        def read() -> bytes:
            with open(self.path, "rb") as f:
                f.seek(self._taken)
                return f.read()
        try:
            data = sharedfile.retry(read)
        except FileNotFoundError:
            return []
        whole = data[:data.rfind(b"\n") + 1]
        self._taken += len(whole)
        reds = []
        for line in whole.decode("ascii", errors="replace").splitlines():
            try:
                record = json.loads(line)
                reds.append(Red(record["test"], record["first"]))
            except (ValueError, KeyError, TypeError) as e:
                raise ValueError(f"{self.path}: {line[:200]!r} is no line of a red file ({e})") from e
        return reds


def private_git_config(scratch: Path) -> Path:
    """A private global git config holding only an identity and NO_AUTO_MAINTENANCE. A self-test that commits in a
    scratch repository then behaves the same on a developer's machine (whose global config names a user, an editor,
    credential helpers) and on a CI runner (whose global config names no user, so `git commit` fails), and no git
    process it did not start changes that repository under it: local == CI, the CI invariant. The
    system config (Git for Windows' core.autocrlf) is left as it is, as on every host."""
    cfg = scratch / "gitconfig"
    cfg.write_text(config_text((("user", "name", IDENTITY[0]), ("user", "email", IDENTITY[1]),
                                *NO_AUTO_MAINTENANCE)), encoding="utf-8", newline="\n")
    return cfg


#: The environment variables a process reads its temp directory from: Python's tempfile reads TMPDIR, TEMP, TMP;
#: .NET's and PowerShell's GetTempPath read TMP, TEMP.
TEMP_VARS = ("TMPDIR", "TEMP", "TMP")


def aliased_temp(scratch: Path) -> Path | None:
    """THE TEMP DIRECTORY EVERY SELF-TEST IS HANDED ON WINDOWS: a junction `<scratch>/temp-alias` to `<scratch>/temp`,
    so the spelling a self-test gets is NOT its canonical path, as on CI's `windows-self-tests` runner, whose TEMP is
    the 8.3 alias `C:\\Users\\RUNNER~1\\AppData\\Local\\Temp` (measured on that runner). `Path.resolve()`
    and `os.path.realpath` expand a junction as they expand an 8.3 name, so a self-test that compares a path it built
    under TEMP with one a tool resolved is red on this host too, never first in CI (the CI invariant: a host whose
    TEMP, such as `E:\\Temp` on ReFS, has no 8.3 names would show such a self-test green here and red in CI).
    None elsewhere: CI's Linux TEMP is `/tmp`, canonical, as on the Linux gate. `mklink /J` needs no privilege, unlike
    a symbolic link; the caller removes the junction (`os.rmdir`, which never touches its target) before the scratch."""
    if os.name != "nt":
        return None
    real, alias = scratch / "temp", scratch / "temp-alias"
    real.mkdir()
    r = subprocess.run(["cmd", "/c", "mklink", "/J", str(alias), str(real)], capture_output=True, text=True)
    if r.returncode != 0:
        raise OSError(f"could not make the self-tests' temp junction {alias}: {(r.stdout + r.stderr).strip()}")
    return alias


@dataclass(frozen=True)
class HostCpu:
    """THE HOST'S PROCESSOR TIMES AT ONE MOMENT: the ticks its processors spent idle and in all, from
    `GetSystemTimes` on Windows (whose kernel time includes the idle time) and the aggregate `cpu` line of `/proc/stat`
    on Linux, the reading tests/_shared/HostLoad.cs takes for a harness non-observation. Two readings give the share of
    the host's processors busy between them: near 100 % across a phase means the cores were its limit and more budget
    places cannot shorten it; well below means the self-tests were waiting (on disk, on what a process start reads),
    and a wider budget may. An instrument, never a verdict: a host it cannot read is said to be unreadable."""
    idle: int
    total: int

    @classmethod
    def sample(cls) -> "HostCpu | None":
        try:
            if os.name == "nt":
                import ctypes
                from ctypes import wintypes
                idle, kernel, user = (wintypes.FILETIME() for _ in range(3))
                if not ctypes.WinDLL("kernel32").GetSystemTimes(ctypes.byref(idle), ctypes.byref(kernel),
                                                                ctypes.byref(user)):
                    return None
                ticks = lambda ft: (ft.dwHighDateTime << 32) | ft.dwLowDateTime  # noqa: E731
                return cls(ticks(idle), ticks(kernel) + ticks(user))
            with open("/proc/stat", encoding="ascii") as f:
                fields = [int(v) for v in f.readline().split()[1:9]]
            # user nice system idle iowait irq softirq steal (guest time is inside user): a processor in iowait is idle
            return cls(fields[3] + fields[4], sum(fields))
        except (OSError, ValueError, IndexError, AttributeError):
            return None

    @staticmethod
    def describe(start: "HostCpu | None", end: "HostCpu | None") -> str:
        if start is None or end is None or end.total <= start.total:
            return "the host's processor use not readable"
        busy = 100.0 * (1.0 - max(0, end.idle - start.idle) / (end.total - start.total))   # an idle count steps back
        return f"the host's {os.cpu_count() or '?'} processors {busy:.0f}% busy"


class Budget:
    """THE MACHINE-WIDE SELF-TEST BUDGET (module docstring): `cap` places, each an OS lock file
    `<directory>/<k>.lock` (capacity.ExclusiveLock — the OS drops a lock when its holder dies, so a crashed gate never
    keeps a place). One thread per Budget polls for a place at a time; the others wait on it without spinning, so N
    gates poll the directory N times per BUDGET_POLL_S, never once per waiting self-test."""

    def __init__(self, directory: Path, cap: int):
        if cap < 1:
            raise ValueError(f"a self-test budget needs at least one place, not {cap}")
        self.directory, self.cap = directory, cap
        self._poller = threading.Lock()

    @classmethod
    def for_repo(cls, repo: Path, cap: int = BUDGET_CAP) -> "Budget":
        return cls(git_common_dir(repo) / BUDGET_DIR, cap)

    @contextlib.contextmanager
    def place(self, label: str) -> Iterator[int]:
        """Hold one place while the block runs; wait for one first. Yields the place's number."""
        lock, k = None, -1
        with self._poller:
            start = random.randrange(self.cap)
            while lock is None:
                for i in range(self.cap):
                    k = (start + i) % self.cap
                    lock = ExclusiveLock.try_take(self.directory / f"{k}.lock", label)
                    if lock is not None:
                        break
                else:
                    time.sleep(BUDGET_POLL_S)
        try:
            yield k
        finally:
            lock.release()


class Passes:
    """A TRACED FAMILY'S RESULTS IN THE ONE STORE (module docstring, REUSE): each run of a case — a self-test, or an audit
    (gate_host.AuditCarry) — is an observation of its family (`family`, keys.DECLARATIONS: `selftest` or `audit`) at its
    key, FACETS the platform and Python (and the case's name, which holds an audit's command) and OWN the digest of what
    the run read (`self_test_inputs.Deps`), indexed by the case (`keys.Store.history`). A PASS's detail holds what it read,
    its clock proof, its seconds and who ran it. A PASS is reused while what it read is unchanged on the tree, its clock
    proof covers today, and the carry rule carries its key at this tree's key code and this host's environment."""

    def __init__(self, store: keys.Store, environment: str | None = None, family: str = FAMILY):
        self.store, self.family = store, family
        self.environment = environment if environment is not None else keys.host_environment()
        self._keyers: dict[int, tuple[inputs.Tree, keys.Keyer]] = {}

    @classmethod
    def for_repo(cls, repo: Path, family: str = FAMILY) -> "Passes":
        return cls(keys.Store.for_repo(repo), family=family)

    def keyer(self, tree: "inputs.Tree") -> keys.Keyer:
        """The keys of `tree`: its key code, this host's environment and the families suspended now."""
        held = self._keyers.get(id(tree))
        if held is None or held[0] is not tree:
            suspended = frozenset(keys.Suspensions(self.store).suspended())
            held = (tree, keys.Keyer(keys.key_code_digest(tree.blob), self.environment, suspended))
            self._keyers[id(tree)] = held
        return held[1]

    def key(self, test: str, platform: str, deps: "inputs.Deps", tree: "inputs.Tree") -> keys.Key:
        """The key of a run of `test` on `platform` that read `deps`, on `tree` (at the tree's whole content while the
        family is suspended)."""
        own = hashlib.sha256(keys.canonical(deps.to_json())).hexdigest()
        return self.keyer(tree).narrowed(test, self.family, tree.digest("content", ""),
                                         {keys.Part.FACETS: f"{platform} python {_python()}", keys.Part.OWN: own})

    def _passes(self, test: str) -> Iterator[tuple[str, dict]]:
        """Each recorded PASS of `test` as (its key digest, its detail), newest key first and newest PASS first."""
        for digest in self.store.history(self.family, test):
            for o in reversed(self.store.at(digest, test)):
                if o.outcome is keys.Outcome.PASS:
                    yield digest, dict(o.detail)

    def find(self, test: str, platform: str, tree: "inputs.Tree") -> dict | None:
        """The newest recorded PASS of `test` that is reused on `tree`, or None."""
        return self.lookup(test, platform, tree)[0]

    def lookup(self, test: str, platform: str, tree: "inputs.Tree") -> tuple[dict | None, str]:
        """`find`, with WHY when it finds none: `first run: …` when no PASS of this platform and Python is recorded at
        all, else what moved since the newest PASS (its inputs, its clock proof, the key code or environment, or a red
        at its key) — so the gate log says what caused a re-run (50 of 75 re-ran in every first gate of wave 1062 with
        no line saying why)."""
        newest_changed: list[str] | None = None
        unusable = 0   # PASSes that are there but are no PASS here: the why-line must not call that a first run
        lapsed: dict | None = None   # the newest PASS whose inputs are unchanged but whose clock proof has ended
        moved: str = ""              # the newest PASS whose inputs are unchanged but whose key does not carry here
        today = dt.datetime.now(dt.timezone.utc).date()
        for digest, rec in self._passes(test):
            if (rec.get("schema") != DETAIL_SCHEMA or rec.get("platform") != platform
                    or rec.get("python") != _python()):
                unusable += 1
                continue
            try:
                deps = inputs.Deps.from_json(rec["deps"])
                changed = deps.changed(tree)
            except (KeyError, TypeError, ValueError, AttributeError):
                unusable += 1
                continue  # a PASS of another shape is not a PASS: the self-test runs, never a crash of the gate
            if changed:
                if newest_changed is None:
                    newest_changed = changed
                continue
            # ⛔ A PASS is reused only inside the horizon its clock proof reached (self_test_clock.py): past it, a
            # fixture dated near the day the PASS was recorded could have expired, and only a fresh run says so
            try:
                holds = clocks.Clock.holds(rec.get("clock"), today)
            except (KeyError, TypeError, ValueError):
                unusable += 1
                continue
            if not holds:
                lapsed = lapsed or rec
                continue
            key = self.key(test, platform, deps, tree)
            if key.digest != digest:
                moved = moved or ("re-run: the key code or this host's environment changed since the PASS of "
                                  f"{rec.get('when', '?')} (scripts/pipeline/keys.py KEY_CODE, `environment`)")
                continue
            carried = self.store.carry(key)
            if not carried.carries:
                moved = moved or f"re-run: its inputs are unchanged since the PASS of {rec.get('when', '?')}, but {carried.why}"
                continue
            return rec, ""
        if moved and newest_changed is None:
            return None, moved
        if lapsed is not None and newest_changed is None:
            real = lapsed["clock"].get("real")
            return None, (f"re-run: the clock proof of the PASS of {lapsed.get('when', '?')} ended "
                          f"{lapsed['clock']['until']} (a PASS is reused only while the clock it was proven against "
                          f"covers today"
                          + (f"; {real} cannot be moved, so it covers the day it was recorded" if real else "") + ")")
        if newest_changed is None:
            if unusable:
                return None, (f"re-run: {unusable} recorded PASS(es) for {platform} are of another schema, Python or "
                              f"shape than Python {_python()} reads")
            return None, f"first run: no PASS recorded for {platform}, Python {_python()}"
        shown = ", ".join(newest_changed[:3]) + (f" (+{len(newest_changed) - 3} more)" if len(newest_changed) > 3 else "")
        return None, f"re-run: {len(newest_changed)} input(s) changed since the newest PASS — {shown}"

    def clock_proof(self, test: str, platform: str, key: "inputs.Deps", shift_days: int) -> tuple[dict | None, str]:
        """THE CLOCK KEY (kb/Work PB5226; self_test_clock.py): the newest recorded PASS whose shifted run proved the clock
        under exactly `key` (the run's clock inputs and their content) by `shift_days`, still inside its horizon — so a
        run whose PASS inputs changed but whose clock inputs did not runs once and reuses that proof — or None with why
        the shifted run must run: the clock inputs that differ from the newest proof's key."""
        want = key.to_json()
        today = dt.datetime.now(dt.timezone.utc).date()
        newest: dict | None = None
        for _, rec in self._passes(test):
            if rec.get("schema") != DETAIL_SCHEMA or rec.get("platform") != platform or rec.get("python") != _python():
                continue
            proof = rec.get("clock")
            if not isinstance(proof, dict) or proof.get("shift_days") != shift_days or not isinstance(proof.get("key"), dict):
                continue
            if proof["key"] == want:
                try:
                    if clocks.Clock.holds(proof, today):
                        return rec, ""
                except (KeyError, TypeError, ValueError):
                    continue
            newest = newest or rec
        if newest is None:
            return None, "clock proof run: none recorded for this self-test"
        if newest["clock"]["key"] == want:
            return None, f"clock proof run: the proof of {newest['clock'].get('proved', '?')} ended {newest['clock']['until']}"
        changed = _key_changes(newest["clock"]["key"], want)
        shown = ", ".join(changed[:3]) + (f" (+{len(changed) - 3} more)" if len(changed) > 3 else "")
        return None, f"clock proof run: {len(changed)} clock input(s) changed since the newest proof — {shown}"

    def record(self, test: str, platform: str, deps: "inputs.Deps", tree: "inputs.Tree", seconds: float, by: str,
               clock: "clocks.Clock | None" = None, key: "inputs.Deps | None" = None,
               reused: dict | None = None) -> keys.Key:
        """Record a PASS. `clock` is the clock proof the run made (a shifted run that passed too, or a clock that cannot be
        shifted): the PASS carries the last day it covers (`Clock.until`), which `lookup` holds a reuse to. Only a
        self-test that cannot read a clock records none, and is reused whatever the day. A shifted proof also carries
        its CLOCK KEY (`key`, `clock_proof`) and the day its shifted run ran (`proved`); a PASS that REUSED a proof
        (`reused`, the PASS it came from) carries that proof's `proved` and `until` unchanged, so reuse never moves a
        horizon past CLOCK_SHIFT_DAYS from the day the clock was actually moved."""
        when = dt.datetime.now(dt.timezone.utc)
        proof = ({"shift_days": clock.shift_days, "real": clock.real, "until": clock.until(when),
                  "proved": when.isoformat(timespec="seconds")}
                 if clock is not None and clock.bounded else None)
        if proof is not None and key is not None:
            proof["key"] = key.to_json()
            if reused is not None:
                proof.update(until=reused["clock"]["until"], proved=reused["clock"]["proved"])
        at = self.key(test, platform, deps, tree)
        self.store.record(at, keys.Observation(keys.Outcome.PASS, test, run=by, detail={
            "schema": DETAIL_SCHEMA, "test": test, "platform": platform, "python": _python(),
            "seconds": round(seconds, 1), "when": when.isoformat(timespec="seconds"), "by": by, "clock": proof,
            "deps": deps.to_json()}), index=True)
        return at

    def record_unjudged(self, test: str, platform: str, deps: "inputs.Deps", tree: "inputs.Tree", outcome: keys.Outcome,
                        by: str) -> keys.Key:
        """Record a RED (the self-test exited non-zero) or an UNJUDGED run (it hung) at the key of what it read: the
        key does not carry again until a kb/Work defect names it (keys.py THE CARRY RULE)."""
        at = self.key(test, platform, deps, tree)
        self.store.record(at, keys.Observation(outcome, test, run=by, detail={
            "schema": DETAIL_SCHEMA, "test": test, "platform": platform, "python": _python(),
            "when": dt.datetime.now(dt.timezone.utc).isoformat(timespec="seconds"), "by": by}), index=True)
        return at


def _python() -> str:
    return f"{sys.version_info[0]}.{sys.version_info[1]}"


def _key_changes(old: dict, new: dict) -> list[str]:
    """The inputs of two clock keys (`Deps.to_json` shapes) that differ: a content change, or one in only one of them."""
    out = []
    for part in ("files", "trees", "imports"):
        a, b = old.get(part, {}), new.get(part, {})
        out += sorted(p for p in a.keys() | b.keys() if a.get(p) != b.get(p))
    return out


@dataclass
class Runner:
    """One run of a phase's self-tests (module docstring): REUSE (only when `reuse`), the BUDGET, the trace, the PASS
    record and the hang detector."""
    repo: Path
    platform: str
    say: Callable[[str], None]
    reuse: bool = False
    budget: Budget | None = None
    passes: Passes | None = None
    hang_after_s: float = HANG_AFTER_S
    by: str = ""
    #: What counts as tooling when a PASS is recorded (`_record`'s proof); the fleet arms plant their own.
    classification: lane_classification.Classification = lane_classification.CLASSIFICATION
    #: THE RED FILE (module docstring): where each red self-test is said the moment it ends; None: nowhere.
    red_file: RedFile | None = None

    def __post_init__(self) -> None:
        self.budget = self.budget or Budget.for_repo(self.repo)
        self.passes = self.passes or Passes.for_repo(self.repo)
        self.by = self.by or f"{self.repo} pid {os.getpid()}"
        self.tree = inputs.Tree.load(self.repo)
        self.deriver = inputs.Deriver(self.tree, HEADER_LINES)
        # what every self-test of this run reads of the one tree, read and judged once (`_text`, `_keys_proof`)
        self._texts: dict[tuple[str, str], str | None] = {}
        self._proof_inputs: dict[tuple[str, str], bool] = {}

    def run(self, tests: list[SelfTest]) -> list[Result]:
        here = [t for t in tests if t.runs_on(self.platform)]
        results = [Result(t, NOT_RUN, None, 0.0, "") for t in tests if not t.runs_on(self.platform)]
        todo = []
        why: dict[str, str] = {}  # why each one runs instead of reusing; "" when reuse is off
        for t in here:
            rec, reason = (self.passes.lookup(t.path, self.platform, self.tree) if self.reuse and not t.needs_build
                           else (None, ""))
            if rec is None:
                todo.append(t)
                why[t.path] = reason
                continue
            r = Result(t, REUSED, None, 0.0, "", f"the PASS of {rec.get('when', '?')} by {rec.get('by', '?')}")
            results.append(r)
            self._report(r)
        scratch = Path(tempfile.mkdtemp(prefix="self-tests-"))
        temp = None
        try:
            git_config = private_git_config(scratch)
            tracer = inputs.install_tracer(scratch / "tracer")
            temp = aliased_temp(scratch)
            workers = max(1, min(len(todo) or 1, self.budget.cap))  # a thread per place, so no place waits idle
            with concurrent.futures.ThreadPoolExecutor(max_workers=workers) as pool:
                futures = [pool.submit(self.run_one, t, scratch, git_config, tracer, why[t.path], temp) for t in todo]
                for f in concurrent.futures.as_completed(futures):
                    r = f.result()
                    results.append(r)
                    self._report(r)
        finally:
            if temp is not None:
                os.rmdir(temp)  # the junction alone, never its target, before the scratch goes
            shutil.rmtree(scratch, ignore_errors=True)
        return sorted(results, key=lambda r: r.test.path)

    def _report(self, r: Result) -> None:
        self.say(report_line(r))
        if r.state in (RED, HANG):  # a red or hung self-test's COMPLETE output, as for a red gate leg
            for line in r.output.rstrip().splitlines():
                self.say(f"    {line}")
        if r.state == RED and self.red_file is not None:   # THE RED FILE: said the moment its report is on the console
            try:
                self.red_file.append(Red(r.test.path, first_failure(r.output)))
            except OSError as e:
                self.say(f"self-tests: the red file {self.red_file.path} could not be written ({e}); the run goes on, "
                         f"and its verdict stands")

    def run_one(self, test: SelfTest, scratch: Path, git_config: Path, tracer: Path, why: str = "",
                temp: Path | None = None) -> Result:
        coord = Path(tempfile.mkdtemp(prefix="coord-", dir=scratch))
        trace = Path(tempfile.mkdtemp(prefix="trace-", dir=scratch))
        env = git_env()
        env.pop(clocks.SHIFT_ENV, None)  # the first run is at the REAL clock, whatever process this runner itself runs in
        env.update(COBOL_COORD_DIR=str(coord), GIT_CONFIG_GLOBAL=str(git_config), PYTHONIOENCODING="utf-8",
                   PYTHONUTF8="1")
        env[worktree_lease.SCRATCH_ONLY_ENV] = "1"   # every self-test, a case file or a script's own: scratch locks only
        if temp is not None:  # CI's Windows runner's TEMP is an alias of its directory; so is this one (aliased_temp)
            env.update({name: str(temp) for name in TEMP_VARS})
        if selftest_layout.in_tree(test.path):  # a case file's `import selftest_cases` resolves against scripts/ (DESIGN-orchestrator-loop.md section 16.2)
            env["PYTHONPATH"] = os.pathsep.join(filter(None, [str(self.repo / "scripts"), env.get("PYTHONPATH")]))
        # the run's own directories outside the repository: this run's scratch, and the temp directory the
        # self-test is handed (the alias, itself inside the scratch; elsewhere the one the scratch was made in)
        env = inputs.traced_env(env, tracer, trace, self.repo, (scratch, temp if temp is not None else scratch.parent))
        asked = time.monotonic()
        with self.budget.place(f"self-test {test.path} of {self.by}"):
            start = time.monotonic()
            waited = start - asked  # the budget's queue, reported apart from the run itself
            ran = self._exec(test, env, why, waited)
            if isinstance(ran, Result):
                if ran.state == HANG:
                    self._observe(test, trace, keys.Outcome.UNJUDGED)
                return ran
            seconds = time.monotonic() - start
            out = (ran.stdout or "") + (ran.stderr or "")
            if ran.returncode != 0:
                self._observe(test, trace, keys.Outcome.RED)
                return Result(test, RED, ran.returncode, seconds, out, why, waited)
            # ⛔ THE CLOCK PROOF (scripts/self_test_clock.py): a self-test that can read the wall clock passes only if it
            # passes a second time with the clock moved forward, in the same budget place — unless (a gate's `--reuse`
            # run only) a recorded proof's CLOCK KEY equals this run's, inside its horizon (kb/Work PB5226)
            seen = inputs.read_trace(trace, self.tree)
            if seen.unkeyed and not test.needs_build:   # a --built run records nothing, so keys nothing
                return Result(test, RED, 0, seconds, out + _unkeyed(test, seen.unkeyed), why, waited)
            try:
                deps = None if test.needs_build else inputs.run_deps(test.path, self.tree, self.deriver, seen)
                clock = self._clock(test, seen)
            except ValueError as e:  # a `SELF-TEST-READS` that names nothing: the self-test's declaration is the defect
                return Result(test, RED, 0, seconds, f"{out}\n⛔ it passed, but its inputs cannot be derived: {e}", why,
                              waited)
            # a trace that does not show the self-test's own file is no trace (`_record`): no key, so no reuse
            key = (self._proof_key(test, deps) if clock.shift_days and deps is not None and seen.saw(test.path)
                   else None)
            reused, key_why = (self.passes.clock_proof(test.path, self.platform, key, clock.shift_days)
                               if key is not None and self.reuse else (None, ""))
            if clock.shift_days and reused is None:
                again = self._exec(test, self._shifted(env, scratch, clock), why, waited,
                                   f"with the clock moved forward {clock.shift_days} days: ")
                if isinstance(again, Result):
                    return again
                seconds = time.monotonic() - start
                if again.returncode != 0:
                    return Result(test, RED, again.returncode, seconds,
                                  f"{again.stdout or ''}{again.stderr or ''}\n⛔ it passes at today's clock and fails with "
                                  f"the clock moved forward {clock.shift_days} days (scripts/self_test_clock.py): a fixture "
                                  f"dated near its authoring day that the wall clock will overtake (derive its dates from "
                                  f"the clock the test runs at, or pass the clock in), or a comparison with a real clock "
                                  f"the shift cannot move (declare `# SELF-TEST-CLOCK: real — <why>` in its first "
                                  f"{HEADER_LINES} lines) (kb/Work PB4358)", why, waited)
        if reused is not None:
            c = reused["clock"]
            proved = (f"clock proof reused: the shift of {c['shift_days']} days proved {c['proved']} holds until "
                      f"{c['until']}, and none of its {len(c['key']['files']) + len(c['key']['trees'])} clock input(s) "
                      f"changed")
        elif clock.shift_days:
            proved = f"also green with the clock moved forward {clock.shift_days} days" + (f" ({key_why})" if key_why else "")
        else:
            proved = ""
        try:
            return Result(test, GREEN, 0, seconds, out,
                          _join(why, proved, self._record(test, seen, deps, seconds, clock, key, reused)), waited)
        except ValueError as e:  # a `SELF-TEST-READS` that names nothing: the self-test's declaration is the defect
            return Result(test, RED, 0, seconds, f"{out}\n⛔ it passed, but its PASS cannot be recorded: {e}", why,
                          waited)

    def _observe(self, test: SelfTest, trace: Path, outcome: "keys.Outcome") -> None:
        """Record a RED or HANG run at the key of what it read (`Passes.record_unjudged`), when that can be derived: a
        run whose reads cannot be keyed records nothing, and its self-test runs again whatever its record says."""
        if test.needs_build:
            return
        try:
            seen = inputs.read_trace(trace, self.tree)
            if seen.unkeyed or (test.path.endswith(".py") and not seen.saw(test.path)):
                return
            deps = inputs.run_deps(test.path, self.tree, self.deriver, seen)
        except (OSError, ValueError):
            return
        self.passes.record_unjudged(test.path, self.platform, deps, self.tree, outcome, self.by)

    def _exec(self, test: SelfTest, env: dict[str, str], why: str, waited: float,
              label: str = "") -> "subprocess.CompletedProcess[str] | Result":
        """One run of the self-test's command, or the HANG or RED-127 Result when it did not finish (`label` says which
        run of a clock-proved self-test it was).

        ⛔ THE WHOLE TREE, AND FILES, NEVER PIPES: the self-test runs as the root of a ProcessJob
        (scripts/process_job.py), so the HANG stop kills every process it started, an orphaned grandchild included, and
        whatever it leaves running when it exits is killed too and named; its output goes to files, because a pipe an
        orphan still holds blocks its reader (an orphaned test supervisor holding one would make the HANG stop
        itself wait in subprocess.run's post-kill communicate())."""
        start = time.monotonic()
        out_dir = Path(tempfile.mkdtemp(prefix="out-", dir=env.get("COBOL_COORD_DIR") or None))
        out_path, err_path = out_dir / "stdout.txt", out_dir / "stderr.txt"

        def read(p: Path) -> str:
            return p.read_text(encoding="utf-8", errors="replace") if p.exists() else ""

        try:
            with open(out_path, "w", encoding="utf-8", newline="\n") as fo, open(err_path, "w", encoding="utf-8", newline="\n") as fe:
                job = process_job.ProcessJob.start(test.command(), cwd=self.repo, env=env, stdin=subprocess.DEVNULL,
                                                   stdout=fo, stderr=fe)
                with job:
                    try:
                        rc = job.wait(self.hang_after_s)
                    except subprocess.TimeoutExpired:
                        job.kill()
                        return Result(test, HANG, None, time.monotonic() - start,
                                      f"{read(out_path)}{read(err_path)}\n⛔ HANG: {label}still running "
                                      f"{self.hang_after_s:.0f} s after it took its budget place; stopped with its whole "
                                      f"process tree (a hang detector, never a verdict on speed)", why, waited)
                    left = job.alive()
            stdout, stderr = read(out_path), read(err_path)
            if left:  # killed at the block's end; said, because a self-test that leaves processes running is a defect
                stderr += (f"\n⚠ it exited leaving {len(left)} process(es) of its tree running (pid(s) "
                           f"{', '.join(map(str, left[:8]))}); they were killed (kb/Work PB5098)")
            return subprocess.CompletedProcess(test.command(), rc, stdout, stderr)
        except OSError as e:
            return Result(test, RED, 127, time.monotonic() - start,
                          f"⛔ could not start {test.command()[0]}: {e}", why, waited)
        finally:
            shutil.rmtree(out_dir, ignore_errors=True)

    def _clock(self, test: SelfTest, seen: "inputs.Trace") -> "clocks.Clock":
        """The clock proof this self-test's PASS needs (scripts/self_test_clock.py `Clock.of`), from the tracked Python
        files its run opened (`seen`, its trace), the self-test's own header and, for a PowerShell or bash self-test
        (which the tracer cannot follow), the scripts of its closure (`Deriver.closure`, the files its PASS is keyed on).
        A run that records no PASS needs none."""
        if test.needs_build:
            return clocks.Clock()
        paths = {test.path, *(p for p in seen.files if p.endswith(".py"))}
        if test.path.endswith(inputs.UNTRACED_SCRIPTS):
            paths |= {p for p in self.deriver.closure(test.path) if p.endswith(inputs.UNTRACED_SCRIPTS)}
        texts = {p: t for p in paths if (t := self._text(p)) is not None}   # absent or not text: no source
        return clocks.Clock.of(test.path, texts, HEADER_LINES, inputs.RUNNER)

    def _shifted(self, env: dict[str, str], scratch: Path, clock: "clocks.Clock") -> dict[str, str]:
        """The environment of the proof run: the first run's, with its own private coordination directory (nothing the
        first run left is read), no trace (the first run's is the one recorded) and the clock moved forward."""
        moved = {k: v for k, v in env.items() if k not in (inputs.TRACE_ENV, inputs.TRACE_ROOT_ENV)}
        moved["COBOL_COORD_DIR"] = tempfile.mkdtemp(prefix="coord-", dir=scratch)
        return clocks.shifted_env(moved, clock.shift_days)

    def _proof_key(self, test: SelfTest, deps: "inputs.Deps") -> "inputs.Deps":
        """THE CLOCK KEY of this run's shifted proof (kb/Work PB5226; self_test_clock.py `keys_proof`): of the run's
        inputs, the self-test's own file, the proof's MECHANISM, every file `keys_proof` admits (one that can change
        what the run answers at a moved clock, or whose content cannot be read) and every directory whose content it
        read whole. The runner's other files are left out, as `Clock.of` leaves them out: they read the clock for their
        own bookkeeping, and their own self-test proves the proof."""
        files = {}
        for p, blob in deps.files.items():
            if p != test.path and p not in clocks.MECHANISM:
                if p in inputs.RUNNER:
                    continue
                if not self._keys_proof(p, blob):
                    continue
            files[p] = blob
        # the import key whole: a module appearing under an imported name is new code the proof never ran
        return inputs.Deps(files, {k: v for k, v in deps.trees.items() if k.startswith("content:")}, deps.imports)

    def _text(self, path: str) -> str | None:
        """The text of tracked or looked-for file `path` on this run's tree, read once a run per content (by the tree's
        blob id: every self-test of a run reads one tree); None when it is absent, a directory or not text."""
        at = (path, self.tree.blob(path))
        if at not in self._texts:
            text = None
            if at[1] != inputs.UNTRACKED:
                with contextlib.suppress(OSError, UnicodeDecodeError):
                    text = (self.repo / path).read_text(encoding="utf-8")
            self._texts[at] = text
        return self._texts[at]

    def _keys_proof(self, path: str, held: str) -> bool:
        """`clocks.keys_proof` of one input, judged once a run per content (`held`, the id its Deps hold)."""
        at = (path, held)
        if at not in self._proof_inputs:
            self._proof_inputs[at] = clocks.keys_proof(path, None if held == inputs.UNTRACKED else self._text(path))
        return self._proof_inputs[at]

    def _record(self, test: SelfTest, seen: "inputs.Trace", deps: "inputs.Deps | None", seconds: float,
                clock: "clocks.Clock | None" = None, key: "inputs.Deps | None" = None, reused: dict | None = None) -> str:
        """Record the PASS with what it read (`deps`, from its trace `seen`), and its clock proof (`clock`; for a shifted
        one its CLOCK KEY `key`, and the PASS whose proof it `reused`, `Passes.record`); returns the console note
        when it records none."""
        if test.needs_build or deps is None:
            return ""
        if test.path.endswith(".py") and not seen.saw(test.path):
            return "no PASS recorded: the trace does not show the self-test's own file, so the tracer did not run"
        whole = {kind for kind, d in seen.git_read if d == ""}
        if test.population and not whole:  # a declaration the trace does not bear out would exempt a self-test unproved
            raise ValueError(f"{test.path} declares SELF-TEST-POPULATION but its trace shows no git command over the "
                             f"whole tree: remove the declaration (the self-test no longer reads the tree as a population)")
        if not test.population:  # only a DECLARED population reader is exempt: the flag's accepted residue (lane_classification.py)
            stray = self.classification.unclassified_reads((p for p, blob in deps.files.items() if blob != inputs.UNTRACKED),
                                                                 deps.trees)
            if stray:
                raise ValueError(
                    f"it read {', '.join(stray[:6])}{' and more' if len(stray) > 6 else ''}, which the tooling flag does "
                    f"not see: a change to only {'it' if len(stray) == 1 else 'one of them'} would skip this self-test in "
                    f"a gate and turn it red in CI's merge group. Give the path a TOOLING_READS entry naming "
                    f"{test.path} in scripts/lane_classification.py"
                    + (f"; or, if it reads the tracked tree as a population, declare `# SELF-TEST-POPULATION: tree — "
                       f"<why>` in its first {HEADER_LINES} lines" if whole else "") + " (kb/Work PB4326)")
        self.passes.record(test.path, self.platform, deps, self.tree, seconds, self.by, clock, key, reused)
        if whole:
            what = "the whole tree's content" if "content" in whole else "the name of every tracked file"
            return (f"its PASS is keyed on {what}: a git command it ran inside the repository read it "
                    f"({'; '.join(sorted(seen.git_in_repo))})")
        return ""


def _unkeyed(test: SelfTest, reads: "frozenset[inputs.UnkeyedRead]") -> str:
    """The red of a self-test that read what no key can hold (self_test_inputs.py `UnkeyedRead`): a PASS recorded
    without it would be reused whatever that read saw, so none is recorded."""
    shown = sorted(str(r) for r in reads)
    return (f"\n⛔ {inputs.UNKEYED_READ}: {test.path} passed, but its trace holds {len(shown)} read(s) the tracer cannot "
            f"place inside the repository, so no PASS is recorded:\n"
            + "".join(f"   {r}\n" for r in shown[:10]) + (f"   … and {len(shown) - 10} more\n" if len(shown) > 10 else "")
            + "   Make the self-test hermetic (run git in its scratch repository, scripts/scratch_repo.py), or teach "
              "self_test_inputs.py `git_reads` the form if it is legitimate.")


def _join(*notes: str) -> str:
    """The console note from its parts, the empty ones dropped."""
    return "; ".join(n for n in notes if n)


def _text(b) -> str:
    if b is None:
        return ""
    return b if isinstance(b, str) else b.decode("utf-8", "replace")


def select(tests: list[SelfTest], built: bool) -> tuple[list[SelfTest], list[SelfTest]]:
    """(this phase's self-tests, the other phase's): `--built` runs exactly the ones that need a build."""
    return [t for t in tests if t.needs_build == built], [t for t in tests if t.needs_build != built]


def verdict(results: list[Result], platform: str, wall: float,
            deferred: list[SelfTest] | None = None, budget_cap: int | None = None, host: str = "") -> tuple[int, str]:
    ran = [r for r in results if r.state in (GREEN, RED, HANG)]
    red = [r for r in ran if r.state == RED]
    hung = [r for r in ran if r.state == HANG]
    reused = [r for r in results if r.state == REUSED]
    skipped = [r for r in results if r.state == NOT_RUN]
    by_reason: dict[tuple[str, str], list[str]] = {}
    for r in skipped:  # one reason, said once, however many files share it (the twelve test_orchestrate parts do)
        by_reason.setdefault((r.test.platform or "", r.test.platform_reason), []).append(r.test.path)
    not_run = (f" ({len(skipped)} not run on {platform}: "
               + "; ".join(f"{', '.join(paths)} — {p}-only: {reason}" for (p, reason), paths in by_reason.items()) + ")"
               if skipped else "")
    if deferred:
        not_run += f" ({len(deferred)} deferred to --built: {', '.join(t.path for t in deferred)})"
    hangs = (f"{len(hung)} HUNG (stopped by the hang detector; a hang, not a red): "
             f"{', '.join(r.test.path for r in hung)}" if hung else "")
    if red:
        return 1, (f"{VERDICT}RED — {len(red)} of {len(ran)} failed: {', '.join(r.test.path for r in red)}"
                   f"{'; ' + hangs if hangs else ''}{not_run} ===")
    if hung:
        return HANG_EXIT, f"{VERDICT}HANG — {hangs}{not_run} ==="
    done = f"{len(ran)} ran, {len(reused)} reused (inputs unchanged since a recorded PASS)" if reused else f"{len(ran)} ran"
    # the budget's share of the phase, from the log, and whether the cores were its limit (HostCpu)
    budget = (f" (budget {budget_cap} places machine-wide; {sum(r.waited for r in ran):.0f}s waited for places"
              f"{'; ' + host if host else ''})" if ran and budget_cap else "")
    return 0, f"{VERDICT}GREEN — {done} in {wall:.0f}s{budget}{not_run} ==="


# ── the verdict file (module docstring, THE VERDICT FILE) ────────────────────────────────────────────────────────────

#: Where a run writes its verdict file when `--verdict-dir` names no other directory: under the repository, which CI's
#: self-test jobs upload.
VERDICT_DIR = Path("TestResults") / "self-tests"
#: Every verdict file's name matches this (`verdict_name`): what a reader of a directory of them globs.
VERDICT_GLOB = "self-tests.*.json"
VERDICT_SCHEMA = 1
STATES = (GREEN, RED, HANG, REUSED, NOT_RUN)


def verdict_name(platform: str, built: bool, shard: tuple[int, int] | None) -> str:
    """The verdict file of one run: its platform, its phase and its shard, so the runs of one job or one gate run
    directory never write the same file."""
    return f"self-tests.{platform}.{'built' if built else 'default'}{f'.{shard[0]}of{shard[1]}' if shard else ''}.json"


def verdict_record(discovered: list[SelfTest], results: list[Result], platform: str, built: bool,
                   shard: tuple[int, int] | None, only: list[str], rc: int, line: str) -> dict:
    """THE VERDICT FILE's content: every `discovered` self-test with its state in this run and why it is that, the
    platform, the phase, the shard, the verdict line and exit code, and the CI run this ran in ("" off CI)."""
    ran = {r.test.path: r for r in results}
    files: dict[str, dict[str, str]] = {}
    for i, t in enumerate(discovered):
        r = ran.get(t.path)
        if r is not None:
            why = {NOT_RUN: f"{t.platform}-only: {t.platform_reason}", RED: f"exit {r.rc}" + (f"; {r.note}" if r.note else ""),
                   HANG: r.note or "stopped by the hang detector"}.get(r.state, r.note)
        elif only and t.path not in only:
            why = "not named by --only"
        elif shard and i % shard[1] != shard[0] - 1:
            why = f"shard {i % shard[1] + 1}/{shard[1]} runs it"
        elif t.needs_build != built:
            why = "deferred to --built" if t.needs_build else "the default phase runs it, not --built"
        else:
            why = "the run ended before it ran"
        files[t.path] = {"state": r.state if r is not None else NOT_RUN, "why": why}
    return {"schema": VERDICT_SCHEMA, "platform": platform, "phase": "built" if built else "default",
            "shard": f"{shard[0]}/{shard[1]}" if shard else "", "only": list(only), "rc": rc, "line": line,
            "run": os.environ.get("GITHUB_RUN_ID", ""), "files": files}


def write_verdict(directory: Path, record: dict) -> str:
    """Write `record` (`verdict_record`) as its verdict file in `directory`, whole or not at all (a temporary file
    replaced into place). Returns the console line that says where it is, or why it could not be written: the run's
    verdict stands either way, and a reader that finds no file says so."""
    shard = tuple(int(x) for x in record["shard"].split("/")) if record["shard"] else None
    path = directory / verdict_name(record["platform"], record["phase"] == "built", shard)
    try:
        directory.mkdir(parents=True, exist_ok=True)
        part = path.with_name(path.name + ".part")
        part.write_text(json.dumps(record, indent=1, sort_keys=True) + "\n", encoding="utf-8", newline="\n")
        os.replace(part, path)
    except OSError as e:
        return f"self-tests: the verdict file {path} could not be written ({e}); the verdict stands"
    return f"self-tests: the verdict file is {path}"


def read_verdict(path: Path) -> dict:
    """THE ONE READER of a verdict file: its record (`verdict_record`), or ValueError naming the file when it is not
    one a reader can trust (unreadable, not JSON, another schema, or a file whose state is no runner state)."""
    try:
        record = json.loads(path.read_text(encoding="utf-8"))
    except (OSError, ValueError) as e:
        raise ValueError(f"{path}: {e}") from e
    files = record.get("files") if isinstance(record, dict) else None
    if (not isinstance(files, dict) or record.get("schema") != VERDICT_SCHEMA
            or not all(isinstance(v, dict) and v.get("state") in STATES for v in files.values())):
        raise ValueError(f"{path}: not a schema-{VERDICT_SCHEMA} self-test verdict file")
    return record


def _places(text: str) -> int:
    """`--budget`'s value: a whole number of places, at least one (Budget refuses fewer)."""
    if not text.isdigit() or int(text) < 1:
        raise argparse.ArgumentTypeError(f"a budget is a whole number of places, at least 1, not {text!r}")
    return int(text)


def _shard(text: str) -> tuple[int, int]:
    """`--shard`'s value `K/N`: shard K of N, 1 <= K <= N."""
    k, _, n = text.partition("/")
    if not (k.isdigit() and n.isdigit() and 1 <= int(k) <= int(n)):
        raise argparse.ArgumentTypeError(f"a shard is K/N with 1 <= K <= N, not {text!r}")
    return int(k), int(n)


def shard_of(tests: list[SelfTest], shard: tuple[int, int]) -> list[SelfTest]:
    """Shard K of N of the discovered self-tests: the tests in discovery order whose index is K-1 modulo N,
    so the N shards partition the population exactly, whatever it holds. A round robin over the paths in sorted order
    needs no table of recorded durations to go stale, and a whole file is the unit of any deal: while one self-test runs
    longer than a shard's share, that file sets the slowest shard under every deal (DESIGN-test-build-ci.md §1.4)."""
    k, n = shard
    return [t for i, t in enumerate(tests) if i % n == k - 1]


#: The step of a CI job that deals the population: this runner with `--shard ${{ matrix.shard }}/<N>`.
CI_SHARD_RUN = re.compile(r"\bscripts/self_tests\.py --shard \$\{\{ matrix\.shard \}\}/(\d+)(?=\s|$)")
#: A sharded job's name ends `${{ matrix.shard }}/<N>`.
CI_SHARD_NAME = re.compile(r"\$\{\{ matrix\.shard \}\}/(\d+)$")


def ci_shard_findings(workflow: str) -> tuple[dict[str, int], list[str]]:
    """⛔ ONE COUNT PER LEG: each job of the CI `workflow` that runs this runner with `--shard` states its count N once,
    as its matrix list `shard: [1, …, N]`; its name (`… ${{ matrix.shard }}/N`) and its step's
    `--shard ${{ matrix.shard }}/N` say the same N, so the next change of a count is one edit of one job and a mismatch is
    a finding. Exactly one such job runs on each platform (its `runs-on` label's first word, ubuntu and windows), so
    neither platform's self-tests fall back into one job. Returns ({job id: its N}, the findings)."""
    from ci_workflow import jobs  # noqa: PLC0415 — this directory's: the one reader of a CI workflow's shape
    counts: dict[str, int] = {}
    bad: list[str] = []
    platforms: dict[str, list[str]] = {}
    for j in jobs(workflow):
        if not any("scripts/self_tests.py" in s.code and "--shard" in s.code for s in j.steps):
            continue
        platforms.setdefault((j.value("runs-on") or "").split("-")[0], []).append(j.id)
        listed = j.matrix.get("shard")
        args = sorted({m.group(1) for s in j.steps for m in CI_SHARD_RUN.finditer(s.code)})
        name = CI_SHARD_NAME.search((j.value("name") or "").strip("'\""))
        if not listed or list(listed) != [str(k) for k in range(1, len(listed) + 1)]:
            bad.append(f"{j.id}: its matrix `shard` list {list(listed or [])} is not 1, 2, …, N")
            continue
        n = str(len(listed))
        if args != [n]:
            bad.append(f"{j.id}: its matrix deals {n} shards and its step hands the runner "
                       f"{['--shard ${{ matrix.shard }}/' + a for a in args] or 'no `--shard ${{ matrix.shard }}/N`'}")
        if name is None or name.group(1) != n:
            bad.append(f"{j.id}: its matrix deals {n} shards and its name {j.value('name')!r} does not end "
                       f"`${{{{ matrix.shard }}}}/{n}`")
        if args == [n] and name is not None and name.group(1) == n:
            counts[j.id] = int(n)
    for platform in ("ubuntu", "windows"):
        if len(platforms.get(platform, [])) != 1:
            bad.append(f"{len(platforms.get(platform, []))} jobs deal the self-tests to shards on {platform} "
                       f"({platforms.get(platform, [])}): one per platform")
    return counts, bad


def _refused(parse: Callable[[str], object], text: str) -> bool:
    try:
        parse(text)
    except argparse.ArgumentTypeError:
        return True
    return False


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--list", action="store_true", help="print what discovery found and exit")
    ap.add_argument("--built", action="store_true",
                    help="run the self-tests that read the built test assemblies (SELF-TEST-NEEDS: build)")
    ap.add_argument("--budget", type=_places, default=BUDGET_CAP,
                    help="how many budget places this run may hold at once (default: the cores). For a measurement "
                         "only (kb/Work PB3585): the places are the machine-wide ones, so a run wider than another "
                         "gate's takes the places above that gate's width too; no gate or CI job passes it")
    ap.add_argument("--reuse", action="store_true",
                    help="report a self-test REUSED while a recorded PASS's inputs are unchanged (every gate)")
    ap.add_argument("--only", nargs="+", metavar="PATH", default=[],
                    help="run only the named discovered files (repository paths), their headers honoured: the way to "
                         "run a case file by hand (kb/Work PB5428)")
    ap.add_argument("--shard", type=_shard, metavar="K/N",
                    help="run only shard K of N of the discovered self-tests (shard_of): CI's linux-self-tests and "
                         "windows-self-tests jobs are each a matrix of shards, so no one job holds the merge group")
    ap.add_argument("--verdict-dir", type=Path, default=REPO / VERDICT_DIR, metavar="DIR",
                    help="where the run writes its verdict file (module docstring, THE VERDICT FILE; default "
                         "TestResults/self-tests under the repository, which CI uploads; the gate passes its run directory)")
    ap.add_argument(RED_FILE_OPTION, type=Path, metavar="PATH",
                    help="append each self-test that ends RED to PATH the moment it ends, one whole line each (module "
                         "docstring, THE RED FILE): the gate reads it while the run goes on")
    ap.add_argument("--self-test", action="store_true", help="prove the discovery rule and the verdict")
    args = ap.parse_args(argv)
    capacity.govern()   # governed work: BelowNormal under the host's CPU cap, inherited by every process it starts
    if args.self_test:
        return self_test()
    platform = this_platform()
    discovered: list[SelfTest] = []
    results: list[Result] = []

    def finish(rc: int, line: str) -> int:
        """The run's verdict: its file written (never for `--list`, which runs nothing), then its line, the last."""
        if not args.list:
            print(write_verdict(args.verdict_dir, verdict_record(discovered, results, platform, args.built, args.shard,
                                                                 args.only, rc, line)), flush=True)
        print(line, flush=True)
        return rc
    try:
        refused = selftest_layout.check_repo(py_handles_flag, REPO, git_env())
    except (OSError, git.GitError) as e:
        return finish(2, f"{VERDICT}NOT RUN — the case layout cannot be read: {e} ===")
    if refused:  # no gate, CI job or hand run runs the self-tests of a tree that breaks the layout (DESIGN-orchestrator-loop.md section 16.2)
        for line in refused:
            print(f"layout: {line}")
        return finish(1, f"{VERDICT}RED — layout: {len(refused)} refusal(s), the first: {refused[0]} ===")
    try:
        tests = discovered = discover(REPO)
    except (OSError, git.GitError) as e:
        return finish(2, f"{VERDICT}NOT RUN — discovery failed: {e} ===")
    if args.only:
        known = {t.path: t for t in tests}
        unknown = [p for p in args.only if p not in known]
        if unknown:
            return finish(2, f"{VERDICT}{ONLY_UNKNOWN}{', '.join(unknown)} ===")
        tests = [known[p] for p in dict.fromkeys(args.only)]
    if args.shard:
        tests = shard_of(tests, args.shard)
    if args.list:
        for t in tests:
            where = "here" if t.runs_on(platform) else f"NOT on {platform} ({t.platform}-only: {t.platform_reason})"
            phase = "  [--built]" if t.needs_build else ""
            print(f"{t.path}{' --self-test' if t.handles_flag else ''}  [{where}]{phase}")
        print(f"{len(tests)} self-tests")
        return 0
    say = lambda s: print(s, flush=True)  # noqa: E731
    failure = ensure_submodule(REPO, say)
    if failure:
        return finish(2, f"{VERDICT}NOT RUN — {failure} ===")
    phase, deferred = select(tests, args.built)
    start, cpu = time.monotonic(), HostCpu.sample()
    try:
        runner = Runner(REPO, platform, say, reuse=args.reuse, budget=Budget.for_repo(REPO, args.budget),
                        red_file=RedFile(args.red_file) if args.red_file else None)
    except (OSError, ValueError, git.GitError) as e:  # the tree or a declared read cannot be read
        return finish(2, f"{VERDICT}NOT RUN — the inputs of the self-tests cannot be read: {e} ===")
    try:
        results = runner.run(phase)
    except OSError as e:  # the run's scratch or its temp junction (aliased_temp) could not be made
        return finish(2, f"{VERDICT}NOT RUN — {e} ===")
    rc, line = verdict(results, platform, time.monotonic() - start, None if args.built else deferred,
                       runner.budget.cap, HostCpu.describe(cpu, HostCpu.sample()))
    return finish(rc, line)


# ── the self-test: the discovery rule, the platform marker, the isolation and the verdict ─────────────────────────


def self_test() -> int:
    fails: list[str] = []

    def check(name: str, got, want) -> None:
        print(f"  {'ok  ' if got == want else 'FAIL'} {name}" + ("" if got == want else f": got {got!r}, want {want!r}"))
        if got != want:
            fails.append(name)

    def kind(rel: str, text: str):
        t = classify(rel, text)
        return None if t is None else (t.handles_flag, t.platform)

    # (a) the flag, read from the syntax tree
    check("arm: argparse --self-test is a self-test",
          kind("scripts/x.py", 'ap.add_argument("--self-test", action="store_true")\n'), (True, None))
    check("arm: `\"--self-test\" in sys.argv` is a self-test",
          kind("scripts/x.py", 'import sys\nif "--self-test" in sys.argv: pass\n'), (True, None))
    check("arm: `argv[:1] == [\"--self-test\"]` is a self-test",
          kind("scripts/x.py", 'def main(argv):\n    if argv[:1] == ["--self-test"]: pass\n'), (True, None))
    check("arm: a script that only PASSES --self-test to another is not",
          kind("scripts/x.py", 'CMDS = [["scripts/y.py", "--self-test"]]\n'), None)
    check("arm: a docstring or comment mention is not",
          kind("scripts/x.py", '"""run it with --self-test"""\n# python x.py --self-test\n'), None)
    check("arm: a bash `--self-test)` case arm is a self-test",
          kind("scripts/x.sh", 'case "$1" in\n  --self-test) t ;;\nesac\n'), (True, None))
    check("arm: a bash `= \"--self-test\"` test is a self-test",
          kind("scripts/x.sh", 'if [ "${1:-}" = "--self-test" ]; then t; fi\n'), (True, None))
    check("arm: a bash comment mention is not",
          kind("scripts/x.sh", '# bash x.sh --self-test\necho hi\n'), None)
    # (b) the name
    check("arm: test_*.py is a standalone self-test", kind("scripts/o/test_a.py", "print(1)\n"), (False, None))
    check("arm: test_*.ps1 is a standalone self-test", kind("scripts/o/test_a.ps1", "1\n"), (False, None))
    check("arm: a test_*.py that handles --self-test runs with it",
          kind("scripts/test_tool.py", 'ap.add_argument("--self-test")\n'), (True, None))
    check("arm: a plain script is not", kind("scripts/tool.py", "print(1)\n"), None)
    check("arm: a test_*.sh is not (bash self-tests declare the flag)", kind("scripts/test_a.sh", "true\n"), None)
    # the platform marker
    t = classify("scripts/test_w.ps1", "# SELF-TEST-PLATFORM: windows — needs Task Scheduler\n")
    check("arm: the platform marker is read with its reason", (t.platform, t.platform_reason),
          ("windows", "needs Task Scheduler"))
    check("arm: a windows-only self-test does not run on linux", t.runs_on("linux"), False)
    check("arm: a windows-only self-test runs on windows", t.runs_on("windows"), True)
    b = classify("scripts/x.py", "# SELF-TEST-NEEDS: build — reads the built assemblies\nap.add_argument('--self-test')\n")
    check("arm: the build marker is read with its reason", (b.needs_build, b.build_reason),
          (True, "reads the built assemblies"))
    pop = classify("scripts/test_p.py", "#!/usr/bin/env python3\n# SELF-TEST-POPULATION: tree — walks every tracked file\nx = 1\n")
    check("arm: the population marker is read with its reason, and a self-test without one has none",
          (pop.population, b.population), ("walks every tracked file", ""))
    shown = classify("scripts/test_doc.py", '"""\n1\n2\n3\n4\n    # SELF-TEST-PLATFORM: windows — shown, not declared\n"""\n')
    check("arm: a marker SHOWN past the header (a docstring example) declares nothing", shown.platform, None)
    check("arm: --built runs exactly the build-needing ones, the default run the rest",
          (select([b, t], built=True), select([b, t], built=False)), (([b], [t]), ([t], [b])))
    if os.name == "nt":
        check("arm: on Windows `bash` is Git Bash from git's install directory, never System32's WSL launcher",
              ("system32" in _tool("bash").lower(), Path(_tool("bash")).name.lower()), (False, "bash.exe"))
    check("arm: the default verdict names what it deferred to --built",
          "1 deferred to --built: scripts/x.py" in verdict([], "linux", 0.0, [b])[1], True)

    # the runner over a planted scratch tree: a passing, a failing and a platform-excluded self-test; the isolation
    other = "linux" if this_platform() == "windows" else "windows"
    with tempfile.TemporaryDirectory() as d:
        root = Path(d)
        (root / "scripts").mkdir()
        (root / "scripts" / "test_green.py").write_text(
            "import os, subprocess, sys, tempfile\nprint('coord=' + os.environ.get('COBOL_COORD_DIR', ''))\n"
            "print('temp=' + tempfile.gettempdir())\n"
            "print('canonical=' + os.path.realpath(tempfile.gettempdir()))\n"
            "print('user=' + subprocess.run(['git', 'config', '--global', 'user.name'], capture_output=True,"
            " text=True).stdout.strip())\n"
            "for k in ('maintenance.auto', 'gc.auto'):\n"
            "    print(k + '=' + subprocess.run(['git', 'config', '--global', k], capture_output=True,"
            " text=True).stdout.strip())\n"
            "sys.exit(0 if os.environ.get('GIT_DIR') is None else 3)\n", encoding="utf-8", newline="\n")
        (root / "scripts" / "test_red.py").write_text("import sys\nprint('planted failure')\nsys.exit(1)\n",
                                                      encoding="utf-8", newline="\n")
        (root / "scripts" / "elsewhere.py").write_text(
            f"# SELF-TEST-PLATFORM: {other} — planted\nimport sys\nif '--self-test' in sys.argv: sys.exit(1)\n",
            encoding="utf-8", newline="\n")
        scratch = ScratchRepo.init(root)
        scratch.git("add", "-A")
        tests = discover(root)
        check("arm: discovery finds the planted tree's three self-tests", [t.path for t in tests],
              ["scripts/elsewhere.py", "scripts/test_green.py", "scripts/test_red.py"])
        for planted, body in (("broken.py", b"def (:\n"), ("latin1.py", b"# caf\xe9\n")):
            (root / "scripts" / planted).write_bytes(body)
            scratch.git("add", "-A")
            try:
                discover(root)
                check(f"arm: a tracked script discovery cannot read ({planted}) fails discovery, never drops out",
                      "discovered", "raised")
            except OSError as e:
                check(f"arm: a tracked script discovery cannot read ({planted}) fails discovery, never drops out",
                      f"scripts/{planted}" in str(e), True)
            (root / "scripts" / planted).unlink()
            scratch.git("add", "-A")
        said: list[str] = []
        runner = Runner(root, this_platform(), said.append)
        saved = os.environ.get("GIT_DIR")
        os.environ["GIT_DIR"] = str(root / "not-a-repo")   # the caller's variable must not reach a self-test
        try:
            results = runner.run(tests)
        finally:
            if saved is None:
                os.environ.pop("GIT_DIR", None)
            else:
                os.environ["GIT_DIR"] = saved
        by = {r.test.path: r for r in results}
        check("arm: a passing self-test is GREEN", (by["scripts/test_green.py"].state, by["scripts/test_green.py"].rc),
              (GREEN, 0))
        coord = next((ln[6:] for ln in by["scripts/test_green.py"].output.splitlines() if ln.startswith("coord=")), "")
        check("arm: each self-test gets a private COBOL_COORD_DIR",
              bool(coord) and Path(coord).name.startswith("coord-") and coord != os.environ.get("COBOL_COORD_DIR"),
              True)
        seen = dict(ln.split("=", 1) for ln in by["scripts/test_green.py"].output.splitlines()
                    if ln.startswith(("temp=", "canonical=")))
        if os.name == "nt":
            check("arm: on Windows a self-test's temp directory is an alias of the run's own, as CI's 8.3 TEMP is",
                  (Path(seen.get("temp", "")).name, Path(seen.get("canonical", "")).name,
                   seen.get("temp") != seen.get("canonical")), ("temp-alias", "temp", True))
        else:
            check("arm: elsewhere a self-test keeps the host's temp directory, as CI's Linux runner does",
                  seen.get("temp"), tempfile.gettempdir())
        check("arm: each self-test commits under the private global config's identity, never the caller's",
              f"user={IDENTITY[0]}" in by["scripts/test_green.py"].output.splitlines(), True)
        check("arm: no self-test's git starts automatic maintenance behind it (NO_AUTO_MAINTENANCE)",
              [l for l in by["scripts/test_green.py"].output.splitlines() if l.startswith(("maintenance.", "gc."))],
              ["maintenance.auto=false", "gc.auto=0"])
        check("arm: a failing self-test is RED", (by["scripts/test_red.py"].state, by["scripts/test_red.py"].rc), (RED, 1))
        check("arm: a failing self-test's output reaches the console", any("planted failure" in s for s in said), True)
        check("arm: a self-test for another platform is NOT RUN, not run", by["scripts/elsewhere.py"].state, NOT_RUN)
        # a file under a selftests/ tree runs with scripts/ first on PYTHONPATH; no other file does
        (root / "scripts" / "selftests" / "tool").mkdir(parents=True)
        (root / "scripts" / "selftests" / "tool" / "test_c.py").write_text(
            "import os\nprint('path=' + os.environ.get('PYTHONPATH', ''))\n", encoding="utf-8", newline="\n")
        scratch.git("add", "-A")
        case = next(t for t in discover(root) if t.path == "scripts/selftests/tool/test_c.py")
        ran = runner.run([case])[0]
        paths = next((ln[5:] for ln in ran.output.splitlines() if ln.startswith("path=")), "")
        check("arm: a case file under selftests/ is run with the repository's `scripts/` on its PYTHONPATH (kb/Work PB5428)",
              (ran.state, str(root / "scripts") in paths.split(os.pathsep)), (GREEN, True))
        rc, line = verdict(results, this_platform(), 1.0)
        check("arm: one red makes the verdict RED", (rc, line.startswith(VERDICT + "RED")), (1, True))
        check("arm: the verdict names the red and the not-run one with its reason",
              "scripts/test_red.py" in line and f"{other}-only: planted" in line, True)
        rc, line = verdict([r for r in results if r.test.path != "scripts/test_red.py"], this_platform(), 1.0)
        check("arm: no red is GREEN, still naming what did not run here",
              (rc, line.startswith(VERDICT + "GREEN"), "1 not run on" in line), (0, True, True))
        greens = [r for r in results if r.test.path != "scripts/test_red.py"]
        line = verdict(greens, this_platform(), 1.0, None, 3, "the host's 4 processors 97% busy")[1]
        check("arm: a GREEN line names the budget and how busy the host's processors were (kb/Work PB3585)",
              "(budget 3 places machine-wide; 0s waited for places; the host's 4 processors 97% busy)" in line, True)
        # THE VERDICT FILE: every discovered self-test, with its state in this run and why
        rc, line = verdict(results, this_platform(), 1.0)
        said_file = write_verdict(root / "verdicts", verdict_record(tests, results, this_platform(), False, None, [], rc, line))
        got = read_verdict(root / "verdicts" / verdict_name(this_platform(), False, None))
        check("arm: the verdict file names every discovered self-test with its state and why, the platform, the phase, "
              "the verdict line and exit code, and the CI run it ran in",
              (said_file.endswith(str(root / "verdicts" / f"self-tests.{this_platform()}.default.json")),
               {p: v["state"] for p, v in got["files"].items()}, got["files"]["scripts/elsewhere.py"]["why"],
               got["files"]["scripts/test_red.py"]["why"].startswith("exit 1"),
               (got["platform"], got["phase"], got["shard"], got["rc"], got["line"]),
               got["run"] == os.environ.get("GITHUB_RUN_ID", "")),
              (True, {"scripts/elsewhere.py": NOT_RUN, "scripts/test_green.py": GREEN, "scripts/test_red.py": RED},
               f"{other}-only: planted", True, (this_platform(), "default", "", 1, line), True))
        dealt = verdict_record(tests, [], "linux", False, (2, 2), [], 0, "x")
        named = verdict_record(tests, [], "linux", True, None, ["scripts/test_red.py"], 0, "x")
        check("arm: a self-test this run did not run is NOT RUN with why: another shard's, not named by --only, or the "
              "other phase's; the shard is in the file's name",
              ([v["why"] for v in dealt["files"].values()], [v["why"] for v in named["files"].values()],
               verdict_name("windows", False, (2, 2)), verdict_name("linux", True, None)),
              (["shard 1/2 runs it", "the run ended before it ran", "shard 1/2 runs it"],
               ["not named by --only", "not named by --only", "the default phase runs it, not --built"],
               "self-tests.windows.default.2of2.json", "self-tests.linux.built.json"))
        (root / "verdicts" / "self-tests.bad.json").write_text('{"schema": 1, "files": {"x": {"state": "BLUE"}}}',
                                                              encoding="utf-8", newline="\n")
        try:
            read_verdict(root / "verdicts" / "self-tests.bad.json")
            refused_bad = False
        except ValueError as e:
            refused_bad = "self-tests.bad.json" in str(e)
        check("arm: read_verdict refuses a file it cannot trust, naming it, never reading it as no red", refused_bad, True)

    # the layout rule is the run's first step, and `--only` names discovered files
    import contextlib  # noqa: PLC0415
    import io  # noqa: PLC0415

    def main_says(*argv: str) -> tuple[int, str]:
        out = io.StringIO()
        with contextlib.redirect_stdout(out):
            code = main(list(argv))
        return code, out.getvalue()

    real_layout = selftest_layout.check_repo
    selftest_layout.check_repo = lambda *a, **k: ["scripts/x.py: a planted breach of the layout"]
    try:
        rc, said_layout = main_says("--list")
    finally:
        selftest_layout.check_repo = real_layout
    check("arm: a layout refusal is the run's RED verdict, before any self-test is found or run (kb/Work PB5428)",
          (rc, said_layout.strip().splitlines()[-1].startswith(VERDICT + "RED — layout: 1 refusal(s)")), (1, True))
    with tempfile.TemporaryDirectory() as d:
        rc, said_only = main_says("--only", "scripts/no_such_selftest.py", "--verdict-dir", d)
        written = read_verdict(Path(d) / verdict_name(this_platform(), False, None))
    check("arm: `--only` naming no discovered self-test is NOT RUN, never an empty GREEN, and `undiscovered` reads the "
          "path it names back",
          (rc, "names no discovered self-test: scripts/no_such_selftest.py" in said_only, undiscovered(said_only),
           undiscovered("=== SELF-TESTS: GREEN — 1 self-test(s) ===")),
          (2, True, ["scripts/no_such_selftest.py"], []))
    check("arm: a run that ends NOT RUN writes its verdict file too (in --verdict-dir), its line the console's last",
          (written["rc"], written["line"] == said_only.strip().splitlines()[-1],
           {v["state"] for v in written["files"].values()}, "scripts/self_tests.py" in written["files"]),
          (2, True, {NOT_RUN}, True))
    dealt = [shard_of(list(range(10)), (k, 3)) for k in (1, 2, 3)]
    check("arm: `--shard K/N` deals the population to N shards that partition it exactly, each test once (kb/Work PB6581)",
          (sorted(x for s in dealt for x in s), dealt[0], [_refused(_shard, v) for v in ("0/3", "4/3", "x", "2")]),
          (list(range(10)), [0, 3, 6, 9], [True, True, True, True]))
    rc, said_only = main_says("--only", "scripts/self_tests.py", "--list")
    check("arm: `--only` narrows the list to the named discovered files",
          (rc, said_only.strip().splitlines()[-1]), (0, "1 self-tests"))
    # the host's processor reading, on both platforms the runner supports, and the --budget width
    a, b = HostCpu(100, 1000), HostCpu(400, 2000)  # 1,000 ticks elapsed, 300 of them idle: 70 % busy
    check("arm: the busy share is 1 - idle/total between two readings",
          HostCpu.describe(a, b).endswith("processors 70% busy"), True)
    check("arm: a reading that is missing or did not advance is said to be unreadable, never guessed",
          {HostCpu.describe(None, b), HostCpu.describe(a, None), HostCpu.describe(a, a)},
          {"the host's processor use not readable"})
    # GetSystemTimes moves once a timer tick and sums per-processor counters that step back a few ticks
    # under load (23 of 20,000 back-to-back pairs on a busy 32-processor host, idle and total both), so two readings a
    # few microseconds apart are no witness of "advance", and an idle count need not advance at all when every processor
    # is busy. A tenth of a second is several ticks: the total moves by the processors' whole elapsed time, far past any step.
    first = HostCpu.sample()
    time.sleep(0.1)
    second = HostCpu.sample()
    check("arm: this host's processors are readable, and their total ticks advance over a tenth of a second",
          first is not None and second is not None and second.total > first.total, True)
    check("arm: an idle count that stepped back reads as a fully busy host, never above 100 %",
          HostCpu.describe(HostCpu(500, 1000), HostCpu(499, 2000)).endswith("processors 100% busy"), True)
    check("arm: --budget takes a whole number of places, at least one",
          ([_places(v) for v in ("1", "12")], [_refused(_places, v) for v in ("0", "-2", "x", "1.5")]),
          ([1, 12], [True] * 4))
    shown = [Result(SelfTest("scripts/a.py", True, None, ""), RED, 1, 2.0, "", "1 input(s) changed"),
             Result(SelfTest("scripts/s/test_b.py", False, None, ""), GREEN, 0, 1.0, ""),
             Result(SelfTest("scripts/s/test_c.py", False, None, ""), HANG, None, 900.0, ""),
             Result(SelfTest("scripts/s/test_d.py", False, None, ""), REUSED, None, 0.0, "", "unchanged since a PASS")]
    lines = [report_line(shown[0]), "    self-test scripts/quoted.py: RED (exit 1) in 1.0s"] + [
        report_line(r) for r in shown[1:]]
    check("arm: every report line a run prints is read back by `reported` (its path and its state), and a red test's "
          "indented output that quotes such a line is none",
          reported("\n".join(lines)),
          {"scripts/a.py": RED, "scripts/s/test_b.py": GREEN, "scripts/s/test_c.py": HANG, "scripts/s/test_d.py": REUSED})

    red_file_arms(check)
    fleet_arms(check)
    net_arms(check)
    entry_point_arms(check)
    print(f"self_tests.py --self-test: {'ALL GREEN' if not fails else f'{len(fails)} FAILED'}")
    return 1 if fails else 0


#: How long each planted fleet self-test holds its place, and the budget the simulated gates share.
_FLEET_SLEEP_S, _FLEET_CAP, _FLEET_GATES = 0.5, 2, 4


# ── THE REAL TREE (until then SelfTestDiscoveryDriftTests, a compiler test, held these, so a change to
#    any script was a compiler change): discovery misses nothing a broader net finds, and every gate entry point runs
#    this runner and names no self-test by hand ─────────────────────────────────────────────────────────────────────

#: THE NET: broader than `classify`, and read as TEXT: a `test_*.py`/`test_*.ps1` name, a Python code line holding a
#: quoted `--self-test` beside `argv` or `add_argument`, or a shell `--self-test)` arm or `= "--self-test"` test.
NET_QUOTED_FLAG = re.compile(r"""["']--self-test["']""")
NET_SHELL_ARM = re.compile(r"""(^|\s)--self-test\)|=\s*["']--self-test["']""")
NET_STANDALONE = re.compile(r"^test_[^/]*\.(py|ps1)$")
#: Self-tests the net must find on the real tree, or the net is broken: the orchestrator's, a hook's, the gate's, this
#: runner's own and the conformance harness's generator.
NET_KNOWN = ("scripts/orchestrator/test_alloc.py", "scripts/orchestrator/test_orchestrate_core.ps1",
             "scripts/orchestrator/landing_check.py", "scripts/hooks/test_forbidden_commands.py",
             "scripts/guard-population.sh", "scripts/selftests/gate/test_verdicts.py", "scripts/self_tests.py",
             "conformance-suite/harness/generate.py")


def net(repo: Path, paths: list[str]) -> list[str]:
    """The paths among `paths` (repository-relative) the broad text net calls a self-test."""
    found: list[str] = []
    for rel in paths:
        if NET_STANDALONE.match(rel.rsplit("/", 1)[-1]):
            found.append(rel)
            continue
        python, shell = rel.endswith(".py"), rel.endswith(".sh")
        for raw in (repo / rel).read_text(encoding="utf-8").splitlines():
            line = raw.strip()
            if line.startswith("#"):
                continue
            if ((python and NET_QUOTED_FLAG.search(line) and ("argv" in line or "add_argument" in line))
                    or (shell and NET_SHELL_ARM.search(line))):
                found.append(rel)
                break
    return found


def net_arms(check: Callable[[str, object, object], None]) -> None:
    with tempfile.TemporaryDirectory() as d:
        root = Path(d)
        planted = {"scripts/a.py": 'if "--self-test" in sys.argv: pass\n', "scripts/test_b.ps1": "1\n",
                   "scripts/c.sh": 'case "$1" in\n  --self-test) t ;;\nesac\n', "scripts/d.py": "# '--self-test' argv\n",
                   "scripts/e.py": 'CMD = ["x.py", "--self-test"]\n'}
        for rel, text in planted.items():
            (root / rel).parent.mkdir(parents=True, exist_ok=True)
            (root / rel).write_text(text, encoding="utf-8", newline="\n")
        check("arm: the net finds a flag beside argv, a test_* name and a shell case arm, never a comment or a list that "
              "only passes the flag", net(root, sorted(planted)), ["scripts/a.py", "scripts/c.sh", "scripts/test_b.ps1"])
    found = net(REPO, live_tools.tracked(REPO, (".py", ".sh", ".ps1"), git_env()))
    discovered = {t.path for t in discover(REPO)}
    check("arm: THE REAL TREE: the net finds the known self-tests (a net that does not is broken)",
          [k for k in NET_KNOWN if k not in found], [])
    check("arm: THE REAL TREE: every self-test the net finds is discovered by the runner (widen `classify`, never a "
          "list: kb/Work PB2563)", [p for p in found if p not in discovered], [])


def _module_literal(path: Path, name: str):
    """The literal value of the top-level assignment `name = …` in the Python module at `path`, read from its syntax
    tree: what the module declares, without importing it (and everything it imports) into this self-test."""
    for node in ast.parse(path.read_text(encoding="utf-8")).body:
        targets = node.targets if isinstance(node, ast.Assign) else [node.target] if isinstance(node, ast.AnnAssign) else []
        if any(isinstance(t, ast.Name) and t.id == name for t in targets) and node.value is not None:
            return ast.literal_eval(node.value)
    raise LookupError(f"{path.name} no longer declares `{name} = …`")


def hand_named(sources: dict[str, str], tests: list[SelfTest]) -> list[str]:
    """Every code line of `sources` (a gate entry point's text, by where it is) that runs a discovered self-test by hand:
    a flag-handling one named with `--self-test`, a standalone one named at all. This runner is the one exception."""
    named: list[str] = []
    for where, text in sources.items():
        for raw in text.splitlines():
            line = raw.strip()
            if line.startswith("#"):
                continue
            named += [f"{where}: {t.path} in `{line}`" for t in tests if t.path != "scripts/self_tests.py"
                      and (f"{t.path} {FLAG}" in line if t.handles_flag else t.path in line)]
    return named


def entry_point_arms(check: Callable[[str, object, object], None]) -> None:
    """Every gate entry point runs this runner: the local gate's audits (SELF-TESTS, only for a change that touches
    tooling, TOOLING_ONLY) and its post-build half, the Linux gate's two legs, CI's `linux-self-tests` and
    `linux-built-self-tests` jobs on Linux and `windows-self-tests` on Windows; only the gate REUSES a recorded PASS
; and none of them runs a discovered self-test itself (a hand list again)."""
    from ci_workflow import jobs  # noqa: PLC0415 — this directory's: the one reader of a CI workflow's shape
    scripts = REPO / "scripts"
    gate_audits = scripts / "gate_audits.py"
    audits = _module_literal(gate_audits, "AUDITS")
    linux = (scripts / "linux-gate.sh").read_text(encoding="utf-8")
    workflow = (REPO / ".github" / "workflows" / "build-and-test.yml").read_text(encoding="utf-8")
    check("arm: the gate's audits run this runner, its post-build half `--built`, the runner only for a change that "
          "touches tooling, and with --reuse",
          (("SELF-TESTS", ["scripts/self_tests.py"]) in audits, _module_literal(gate_audits, "BUILT_SELF_TESTS"),
           _module_literal(gate_audits, "TOOLING_ONLY"), _module_literal(gate_audits, "SELF_TESTS_REUSE")),
          (True, ["scripts/self_tests.py", "--built"], ("SELF-TESTS",), "--reuse"))
    # linux-gate.sh runs its legs in parallel in the AUDIT clone, outside the inert watch of its test
    # legs: each runner call may redirect to its leg's result file and run in the background.
    check("arm: the Linux gate's two self-test legs run this runner, and neither the Linux gate nor CI reuses a PASS",
          (bool(re.search(r'(?m)^\s*selftests_leg selftests "\$auditsnap"( > "\$out/selftests\.result" 2>&1 &)?\r?$', linux)),
           bool(re.search(r'(?m)^\s+selftests_leg selftests-built "\$auditsnap" --built'
                          r'( > "\$out/selftests-built\.result" 2>&1 &)?\r?$', linux)),
           "--reuse" in linux, "--reuse" in workflow), (True, True, False, False))

    def runs(jid: str) -> list[str]:
        """The one-line `run:` commands of a job's steps (a block scalar is not one line)."""
        return [v for s in by[jid].steps if (v := s.value("run")) and v not in ("|", ">", "|-", ">-")]
    by = {j.id: j for j in jobs(workflow)}
    # the self-tests are their own jobs, never a step of a test shard or of the audits.
    check("arm: CI's linux-self-tests and linux-built-self-tests jobs (Linux) and windows-self-tests (Windows) run this "
          "runner on their platforms; neither the audits job nor a test shard runs it, and neither sharded job builds",
          ("python3 scripts/self_tests.py --built" in runs("linux-built-self-tests"),
           [by[j].value("runs-on").split("-")[0] for j in ("linux-self-tests", "linux-built-self-tests", "windows-self-tests")],
           any("self_tests.py" in r for j in ("audits", "windows-shard", "linux-shard") for r in runs(j)),
           ["dotnet build" in by[j].code for j in ("linux-self-tests", "windows-self-tests")]),
          (True, ["ubuntu", "ubuntu", "windows"], False, [False, False]))
    counts, findings = ci_shard_findings(workflow)
    check("arm: ONE COUNT PER LEG: each CI job that deals the self-tests to shards states its count once, its matrix "
          "list 1..N, and its name and its `--shard` argument say that N; one such job per platform",
          (sorted(counts), findings), (["linux-self-tests", "windows-self-tests"], []))
    sharded = ("jobs:\n"
               "  lin:\n    name: Lin ${{ matrix.shard }}/3\n    runs-on: ubuntu-x\n    strategy:\n      matrix:\n"
               "        shard: [1, 2, 3]\n    steps:\n      - run: python3 scripts/self_tests.py --shard ${{ matrix.shard }}/3\n"
               "  win:\n    name: Win ${{ matrix.shard }}/2\n    runs-on: windows-x\n    strategy:\n      matrix:\n"
               "        shard: [1, 2]\n    steps:\n      - run: python scripts/self_tests.py --shard ${{ matrix.shard }}/2\n")
    mismatches = {
        "the list alone grown (name and argument both disagree)": sharded.replace("shard: [1, 2, 3]", "shard: [1, 2, 3, 4]"),
        "a list with a gap": sharded.replace("shard: [1, 2, 3]", "shard: [1, 2, 4]"),
        "the name's count": sharded.replace("Lin ${{ matrix.shard }}/3", "Lin ${{ matrix.shard }}/4"),
        "the argument's count": sharded.replace("--shard ${{ matrix.shard }}/3", "--shard ${{ matrix.shard }}/2"),
        "a platform's whole population in one job": sharded.replace(" --shard ${{ matrix.shard }}/2", "")}
    check("arm: a count the three places do not agree on is a finding, each way it can disagree, and so is a platform "
          "whose self-tests run unsharded; the agreeing planted workflow is clean",
          (ci_shard_findings(sharded), [len(ci_shard_findings(v)[1]) for v in mismatches.values()]),
          (({"lin": 3, "win": 2}, []), [2, 1, 1, 1, 1]))
    # THE VERDICT FILE reaches the landing lane: each job that runs this runner uploads VERDICT_DIR after the run, as an
    # artifact the bounce fetch downloads (queue_facts.RESULTS_PATTERN) and ci-gate never reads as a test shard's.
    results_pattern = _module_literal(scripts / "orchestrator" / "queue_facts.py", "RESULTS_PATTERN")
    shard_pattern = next(p for s in by["ci-gate"].steps if (p := s.input("pattern")))

    def sample(name: str) -> str:
        """An artifact name with each `${{ … }}` expression standing for one value."""
        return re.sub(r"\$\{\{[^}]*\}\}", "1", name)

    def uploads_verdict(steps: list) -> bool:
        after = steps[next(i for i, s in enumerate(steps) if "scripts/self_tests.py" in s.code) + 1:]
        return any(s.value("uses") == "./.github/actions/upload-results"
                   and (s.input("path") or "").rstrip("/") == VERDICT_DIR.as_posix()
                   and fnmatch.fnmatch(sample(s.input("name") or ""), results_pattern)
                   and not fnmatch.fnmatch(sample(s.input("name") or ""), shard_pattern) for s in after)
    running = [j for j in by.values() if any("scripts/self_tests.py" in s.code for s in j.steps)]
    check("arm: every CI job that runs this runner uploads its verdict file after the run, under the pattern the bounce "
          "fetch downloads and never one ci-gate reads as a test shard's",
          (sorted(j.id for j in running), [j.id for j in running if not uploads_verdict(j.steps)]),
          (["linux-built-self-tests", "linux-self-tests", "windows-self-tests"], []))
    tests = discover(REPO)
    planted = [SelfTest("scripts/x.py", True, None, ""), SelfTest("scripts/o/test_y.ps1", False, None, "")]
    check("arm: a self-test named in an entry point is found: a flag-handling one with its flag, a standalone one at all; "
          "a comment, the runner and the flag-handler's other modes are not",
          hand_named({"w": "# scripts/x.py --self-test\npython scripts/x.py --check\npwsh scripts/o/test_y.ps1\n"
                           "python scripts/x.py --self-test\npython scripts/self_tests.py\n"}, planted),
          ["w: scripts/o/test_y.ps1 in `pwsh scripts/o/test_y.ps1`", "w: scripts/x.py in `python scripts/x.py --self-test`"])
    sources = {"scripts/gate_audits.py AUDITS": "\n".join(" ".join(cmd) for _, cmd in audits),
               "scripts/linux-gate.sh": linux, ".github/workflows/build-and-test.yml": workflow}
    sources |= {f"scripts/{n}": (scripts / n).read_text(encoding="utf-8")
                for n in ("build-local.ps1", "build-local.sh", "battery.sh")}
    check(f"arm: THE REAL TREE: no gate entry point runs one of the {len(tests)} discovered self-tests by hand",
          hand_named(sources, tests), [])


def _rewrite(module: Path, text: str) -> None:
    """Rewrite a planted Python module between two runs, and drop its compiled bytecode: CPython trusts a .pyc whose
    source still has the size and the whole-second mtime it recorded, and an arm's edit is often the same size inside
    one second on a fast runner (two ISO dates), so the next run imported the OLD module."""
    module.write_text(text, encoding="utf-8", newline="\n")
    for stale in (module.parent / "__pycache__").glob(module.stem + ".*.pyc"):
        stale.unlink()


def _max_overlap(spans: list[tuple[float, float]]) -> int:
    """The most spans open at one instant (an end at the same instant as a start closes first)."""
    events = sorted([(a, 1) for a, _ in spans] + [(b, -1) for _, b in spans], key=lambda e: (e[0], e[1]))
    most = now = 0
    for _, step in events:
        now += step
        most = max(most, now)
    return most


def red_file_arms(check: Callable[[str, object, object], None]) -> None:
    """THE RED FILE (module docstring) over a planted tree: a self-test RED at once beside a slower one that ends only
    once it has read the first one's line in the red file (a hang guard of 60 s, never a verdict: it says which way it
    ended), so the order is proved by what the slower one saw; a green pair; a red file that cannot be written; the
    reader's whole lines; and the first failing line."""
    with tempfile.TemporaryDirectory() as d, tempfile.TemporaryDirectory() as s:
        root, reds_path = Path(d), Path(s) / "reds.jsonl"
        (root / "scripts").mkdir()
        slow = ("import pathlib, sys, time\n"
                f"reds = pathlib.Path({str(reds_path)!r})\n"
                "def said():\n"
                "    try:\n"
                "        return 'scripts/test_quick.py' in reds.read_text(encoding='ascii')\n"
                "    except OSError:\n"
                "        return False\n"
                "end = time.monotonic() + 60\n"
                "while not said() and time.monotonic() < end:\n"
                "    time.sleep(0.05)\n"
                "print('FAIL     planted: the slow red ' + ('read the quick red in the red file before it ended'"
                " if said() else 'never read the quick red'))\n"
                "sys.exit(1)\n")
        for name, body in (("test_quick.py", "import sys\nprint('PASS     planted: a line before the failure')\n"
                                             "print('FAIL     planted: the quick red')\nsys.exit(1)\n"),
                           ("test_slow.py", slow),
                           ("test_green_a.py", "print('PASS     planted: green')\n"),
                           ("test_green_b.py", "print('PASS     planted: green')\n")):
            (root / "scripts" / name).write_text(body, encoding="utf-8", newline="\n")
        ScratchRepo.init(root).git("add", "-A")
        found = {t.path: t for t in discover(root)}
        budget = Budget(root / ".git" / BUDGET_DIR, 2)   # both planted self-tests run at once on any host

        def run(names: list[str], reds: Path, said: list[str]) -> list[Result]:
            return Runner(root, this_platform(), said.append, budget=budget,
                          red_file=RedFile(reds)).run([found[f"scripts/{n}"] for n in names])
        said: list[str] = []
        results = run(["test_quick.py", "test_slow.py"], reds_path, said)
        by = {r.test.path: r for r in results}
        check("arm: THE RED FILE says a red self-test the moment it ends, while the run goes on: the slower one read the "
              "line before it ended",
              ("read the quick red in the red file before it ended" in by["scripts/test_slow.py"].output,
               [r.state for r in results]), (True, [RED, RED]))
        check("arm: THE RED FILE holds one whole line per red self-test, in the order they ended, each with its path and "
              "its first failing line",
              RedFile(reds_path).heard(),
              [Red("scripts/test_quick.py", "FAIL     planted: the quick red"),
               Red("scripts/test_slow.py", "FAIL     planted: the slow red read the quick red in the red file before it "
                                           "ended")])
        check("arm: the run still reports every red self-test on its console and its verdict names both",
              (reported("\n".join(said)), verdict(results, this_platform(), 1.0)[1].startswith(
                  f"{VERDICT}RED — 2 of 2 failed: scripts/test_quick.py, scripts/test_slow.py")),
              ({"scripts/test_quick.py": RED, "scripts/test_slow.py": RED}, True))
        greens = Path(s) / "greens.jsonl"
        green = run(["test_green_a.py", "test_green_b.py"], greens, [])
        check("arm: a run with no red self-test writes nothing to THE RED FILE",
              ([r.state for r in green], greens.exists()), ([GREEN, GREEN], False))
        nowhere = Path(s) / "no such directory" / "reds.jsonl"
        said = []
        unwritten = run(["test_quick.py"], nowhere, said)
        check("arm: a red file that cannot be written is said on the console, and the run and its verdict go on",
              (unwritten[0].state, any(line.startswith(f"self-tests: the red file {nowhere} could not be written")
                                       for line in said), any(REPORTED.match(line) for line in said)), (RED, True, True))
    with tempfile.TemporaryDirectory() as s:
        path = Path(s) / "reds.jsonl"
        reader = RedFile(path)
        before = reader.heard()
        RedFile(path).append(Red("scripts/a.py", "FAIL     a ⛔ and a … survive"))
        with detached.open_shared_text(path) as f:
            f.write('{"first": "", "test": "scripts/b')   # a line still being written
        half = reader.heard()
        with detached.open_shared_text(path) as f:
            f.write('.py"}\n')
        rest, again = reader.heard(), reader.heard()
        with detached.open_shared_text(path) as f:
            f.write("not a red\n")
        try:
            reader.heard()
            refused = False
        except ValueError as e:
            refused = str(path) in str(e)
    check("arm: the reader takes only whole lines, each once: none before the file exists, a line still being written "
          "when it is whole, and a line that is no red's is refused naming the file",
          (before, half, rest, again, refused),
          ([], [Red("scripts/a.py", "FAIL     a ⛔ and a … survive")], [Red("scripts/b.py", "")], [], True))
    long = "FAIL     " + "x" * 400
    check("arm: a red's first failing line is its first FAIL or ⛔ line, else its first traceback's exception line, else "
          "none; a long one is cut",
          [first_failure(o) for o in (
              "PASS     a\n  FAIL     b: got 1, want 2\nFAIL     c\n",
              "ok\n\n⛔ UNKEYED READ: scripts/x.py passed\n",
              "    Traceback (most recent call last):\n      File \"x.py\", line 1, in <module>\n        f()\n"
              "    ValueError: planted\n",
              "Traceback (most recent call last):\n  File \"x.py\", line 1\nKeyError: 'a'\n\nDuring handling of the above"
              " exception, another exception occurred:\n\nTraceback (most recent call last):\nValueError: b\n",
              "PASS     a FAIL in a label is no failure\nsome output\n",
              long)],
          ["FAIL     b: got 1, want 2", "⛔ UNKEYED READ: scripts/x.py passed", "ValueError: planted", "KeyError: 'a'", "",
           long[:FIRST_FAILURE_CHARS - 1] + "…"])


def fleet_arms(check: Callable[[str, object, object], None]) -> None:
    """the self-test phase from N CONCURRENT simulated gates over one planted repository — every gate
    its own Runner, Budget and Passes objects (separate processes in life) over the SAME shared directories. One
    full run records; N gates on the unchanged tree re-run nothing; a changed input re-runs exactly the
    self-tests that read it, never more than the budget at once; a hang is HANG, never RED."""
    with tempfile.TemporaryDirectory() as d, tempfile.TemporaryDirectory() as s:
        root, spans_dir = Path(d), Path(s)
        (root / "scripts").mkdir()
        (root / "data").mkdir()
        (root / "data" / "a.txt").write_text("a\n", encoding="utf-8", newline="\n")
        (root / "data" / "c.txt").write_text("c\n", encoding="utf-8", newline="\n")
        (root / "scripts" / "helper_b.py").write_text("VALUE = 1\n", encoding="utf-8", newline="\n")
        # the span files compare the Python clock across processes, so these planted self-tests declare it real
        REAL_CLOCK = "# SELF-TEST-CLOCK: real — the arm compares the spans of several processes\n"
        span = ("import os, sys, time\nt0 = time.time(); time.sleep({sleep}); t1 = time.time()\n"
                f"open(os.path.join({str(spans_dir)!r}, '%s-%d-%s' % (os.path.basename(sys.argv[0]), os.getpid(),"
                " os.urandom(4).hex())), 'w').write('%f %f' % (t0, t1))\n")
        bodies = {
            "test_a.py": "open('data/a.txt').read()\n",                   # a plain read
            "test_b.py": "import helper_b\n",                              # an import
            "test_c.py": "open('data/' + 'c' + '.txt').read()\n",          # a name built at run time: only the trace sees it
        }
        for name, body in bodies.items():
            (root / "scripts" / name).write_text(REAL_CLOCK + body + span.format(sleep=_FLEET_SLEEP_S), encoding="utf-8",
                                                 newline="\n")
        # The hung one and the one that exits leaving a process behind each start a grandchild that sleeps and records
        # its pid (the HANG stop and the runner kill the WHOLE tree, an orphan included).
        pids = Path(tempfile.mkdtemp(dir=s))
        # The pid is written atomically (a temp file beside it, then os.replace onto the name), so a reader that sees the
        # name sees the whole pid (a read between create and write found an empty file).
        grandchild = ("import os, subprocess, sys\np = subprocess.Popen([sys.executable, '-c', 'import time; time.sleep(600)'],"
                      " stdin=subprocess.DEVNULL)\nopen({path!r} + '.tmp', 'w').write(str(p.pid))\n"
                      "os.replace({path!r} + '.tmp', {path!r})\n")
        (root / "scripts" / "test_hang.py").write_text(grandchild.format(path=str(pids / "hang.pid"))
                                                       + "import time\ntime.sleep(60)\n", encoding="utf-8", newline="\n")
        (root / "scripts" / "test_orphan.py").write_text(REAL_CLOCK + grandchild.format(path=str(pids / "orphan.pid")),
                                                         encoding="utf-8", newline="\n")
        # The proof of the tooling flag (`_record`): a self-test that reads a file `planted` does not see; one that reads
        # it while walking the whole tree with git, undeclared (judged) and declared a population (the accepted residue);
        # and a declaration its trace does not bear out.
        (root / "elsewhere").mkdir()
        (root / "elsewhere" / "x.txt").write_text("x\n", encoding="utf-8", newline="\n")
        walk = ("import subprocess\nsubprocess.run(['git', 'ls-files'], check=True, capture_output=True)\n"
                "open('elsewhere/x.txt').read()\n")
        declare = "# SELF-TEST-POPULATION: tree — the arm's walker\n"
        for name, body in (("test_stray.py", "open('elsewhere/x.txt').read()\n"), ("test_walker.py", walk),
                           ("test_nopid.py", "import sys\nsys.exit(0)\n"),  # exits at once, writing no pid
                           ("test_population.py", declare + walk), ("test_claim.py", declare + "open('data/a.txt').read()\n"),
                           ("test_unkeyed.py", "import subprocess\nsubprocess.run(['git', 'ls-files', '--', "
                                               "':(icase)DATA'], check=True, capture_output=True)\n")):
            (root / "scripts" / name).write_text(body, encoding="utf-8", newline="\n")
        # The clock proof (scripts/self_test_clock.py): a fixture written when the arm runs (an hour ago)
        # and compared with the wall clock, which the real clock keeps within its window and a clock moved forward
        # overtakes; the same test deriving its fixture from the clock, which cannot expire; a child
        # process whose clock must move with its parent's; a Python clock compared with a file's modification time,
        # a real clock the shift cannot move, undeclared and declared; and a self-test that cannot read the clock.
        authored = dt.datetime.now(dt.timezone.utc) - dt.timedelta(hours=1)
        (root / "data" / "authored.txt").write_text(authored.isoformat(), encoding="utf-8", newline="\n")
        mtime = "import os, sys, time\nsys.exit(0 if abs(time.time() - os.path.getmtime(__file__)) < 86400 else 1)\n"
        for name, body in (
                ("test_dated.py", "import datetime, sys\nauthored = datetime.datetime.fromisoformat(open('data/authored.txt').read())\n"
                                  "age = datetime.datetime.now(datetime.timezone.utc) - authored\n"
                                  "sys.exit(0 if age < datetime.timedelta(days=30) else 1)\n"),
                ("test_relative.py", "import datetime, sys\nnow = datetime.datetime.now(datetime.timezone.utc)\n"
                                     "authored = now - datetime.timedelta(hours=1)\n"
                                     "sys.exit(0 if datetime.datetime.now(datetime.timezone.utc) - authored < datetime.timedelta(days=30) else 1)\n"),
                # the child's clock must lie inside the interval the parent's own clock brackets its run in: moved with its
                # parent's it does, at the other clock it is 400 days outside it; a slow start-up only widens the interval
                # (a second of allowance is for the two clocks' rounding, never a limit on how long the child takes)
                ("test_child.py", "import subprocess, sys, time\n"
                                  "before = time.time()\n"
                                  "child = float(subprocess.run([sys.executable, '-c', 'import time; print(time.time())'],"
                                  " capture_output=True, text=True, check=True).stdout)\n"
                                  "after = time.time()\n"
                                  "sys.exit(0 if before - 1 <= child <= after + 1 else 1)\n"),
                ("test_mtime.py", mtime),
                ("test_real.py", "# SELF-TEST-CLOCK: real — it compares the Python clock with its file's modification time\n" + mtime),
                ("test_plain.py", "import sys\nsys.exit(0)\n")):
            (root / "scripts" / name).write_text(body, encoding="utf-8", newline="\n")
        # kb/Work PB5226, THE CLOCK KEY: a clock-proved self-test that imports a helper that cannot change the clock
        # proof (no time module, no date) and one that can (its window is a timedelta), and logs each run's shift
        keyed_log = Path(s) / "keyed.log"
        (root / "scripts" / "helper_plain.py").write_text("LIMIT = 1\n", encoding="utf-8", newline="\n")
        (root / "scripts" / "helper_window.py").write_text("import datetime\nWINDOW = datetime.timedelta(days=30)\n",
                                                           encoding="utf-8", newline="\n")
        # the KNOWN RESIDUE: a helper with no time import, no clock read and no date literal, which compares
        # the time values it is handed (the arms below make the self-test call it)
        (root / "scripts" / "helper_compare.py").write_text("def ok(today, expires):\n    return True\n",
                                                            encoding="utf-8", newline="\n")
        (root / "scripts" / "test_keyed.py").write_text(
            "import datetime, os, sys\nimport helper_plain, helper_window\n"
            f"open({str(keyed_log)!r}, 'a', encoding='utf-8').write(os.environ.get({clocks.SHIFT_ENV!r}, '0') + ' ')\n"
            "now = datetime.datetime.now(datetime.timezone.utc)\n"
            "sys.exit(0 if now - (now - datetime.timedelta(hours=1)) < helper_window.WINDOW else 1)\n",
            encoding="utf-8", newline="\n")
        # the bash arms: a script self-test whose OWN text reads a clock, one that reads none, one that
        # sources a helper which does, and one that runs a Python helper which does (its trace is planted below)
        for name, body in (("test_date.sh", "stamp=$(date +%s)\n"), ("test_none.sh", "echo 1\n"),
                           ("test_sourced.sh", ". helper_date.sh\n"), ("helper_date.sh", "stamp=$(date +%s)\n"),
                           ("test_pyrun.sh", "python scripts/py_clock.py\n"), ("py_clock.py", "import time\nt = time.time()\n")):
            (root / "scripts" / name).write_text(body, encoding="utf-8", newline="\n")
        # A RUN STOPPED PART-WAY keeps what finished: a self-test held running until the arm releases it
        release = Path(s) / "release-held"
        (root / "scripts" / "test_held.py").write_text(
            f"import os, time\nwhile not os.path.exists({str(release)!r}):\n    time.sleep(0.05)\n",
            encoding="utf-8", newline="\n")
        ScratchRepo.init(root).git("add", "-A")
        found = {t.path.rsplit("/", 1)[-1]: t for t in discover(root)}
        tests = [found[n] for n in sorted(bodies)]
        plat = this_platform()
        # The planted repository's own classification: its scripts are tooling, and the data its self-tests read is
        # declared, as scripts/lane_classification.py declares the real tree's (the proof of the tooling flag, `_record`).
        planted = lane_classification.Classification(inert={}, tooling_under=("scripts/",), tooling_suffixes=(".py",),
                                            tooling_reads={"data/": "the fleet arms' fixtures"})
        budget_dir, store_dir = root / ".git" / BUDGET_DIR, root / ".git" / keys.STORE_DIR

        def passes(at: Path = store_dir) -> Passes:
            return Passes(keys.Store(at), environment="the fleet arms' host")

        def newest(name: str, at: Path = store_dir) -> Path:
            """The file of the newest key a PASS of `scripts/<name>` was recorded at."""
            store = keys.Store(at)
            return store.path(store.history(FAMILY, f"scripts/{name}")[0])

        def edit_newest(name: str, edit: Callable[[dict], None]) -> None:
            """Rewrite the detail of the newest PASS at the newest key of `scripts/<name>` by `edit`."""
            path = newest(name)
            lines = path.read_text(encoding="utf-8").splitlines()
            for i in range(len(lines) - 1, -1, -1):
                o = json.loads(lines[i])
                if o.get("outcome") == "PASS":
                    edit(o["detail"])
                    lines[i] = json.dumps(o, sort_keys=True)
                    break
            path.write_text("".join(f"{line}\n" for line in lines), encoding="utf-8", newline="\n")

        def gate(reuse: bool, said: list[str], hang_after_s: float = HANG_AFTER_S, which=None,
                 red_file: Path | None = None) -> list[Result]:
            return Runner(root, plat, said.append, reuse=reuse, budget=Budget(budget_dir, _FLEET_CAP),
                          passes=passes(), hang_after_s=hang_after_s, by="fleet arm",
                          classification=planted, red_file=RedFile(red_file) if red_file else None).run(which or tests)

        def fleet(reuse: bool, which=None) -> list[list[Result]]:
            barrier = threading.Barrier(_FLEET_GATES)

            def one(_: int) -> list[Result]:
                barrier.wait()
                return gate(reuse, [], which=which)
            with concurrent.futures.ThreadPoolExecutor(max_workers=_FLEET_GATES) as pool:
                return list(pool.map(one, range(_FLEET_GATES)))

        def new_runs(name: str, before: set[Path]) -> list[tuple[float, float]]:
            return [tuple(map(float, p.read_text(encoding="utf-8").split()))
                    for p in set(spans_dir.glob(f"{name}-*")) - before]

        full = gate(False, [])
        check("arm: a full run (CI, the Linux gate, a hand run) runs every self-test and records each PASS at its key",
              ([r.state for r in full], len(list(store_dir.glob("[0-9a-f][0-9a-f]/*.jsonl")))), ([GREEN] * 3, 3))
        # A RUN STOPPED PART-WAY (another audit's red stops the SELF-TESTS audit, its whole process tree with it):
        # each self-test that finished is recorded at its key the moment it ends, so the stop loses only the ones
        # still running. The arm holds one self-test running and reads the store while it runs.
        stop_store = Path(s) / "stop-store"
        stopped: dict[str, list[Result]] = {}
        held_run = threading.Thread(target=lambda: stopped.setdefault("results", Runner(
            root, plat, lambda _: None, budget=Budget(budget_dir, _FLEET_CAP), passes=passes(stop_store),
            hang_after_s=120.0, by="stop arm", classification=planted).run([found["test_plain.py"], found["test_held.py"]])))
        held_run.start()
        recorded = False
        while held_run.is_alive() and not recorded:   # test_held runs until released, or the hang detector stops it
            recorded = passes(stop_store).find("scripts/test_plain.py", plat, inputs.Tree.load(root)) is not None
            time.sleep(0.1)
        still_running = held_run.is_alive()
        release.write_text("go", encoding="utf-8", newline="\n")
        held_run.join()
        check("arm: a self-test that finished is recorded at its key while another self-test of the run still runs, so "
              "a run stopped part-way keeps it",
              (recorded, still_running, sorted(r.state for r in stopped["results"])), (True, True, [GREEN, GREEN]))
        rec = passes().find("scripts/test_c.py", plat, inputs.Tree.load(root))
        check("arm: the recorded PASS holds a file read through a name built at run time (the trace saw it)",
              rec is not None and "data/c.txt" in rec["deps"]["files"], True)
        bad = newest("test_a.py")
        good_text = bad.read_text(encoding="utf-8")
        bad.write_text(good_text + json.dumps({"schema": keys.OBSERVATION_SCHEMA, "outcome": "PASS",
                                               "case": "scripts/test_a.py", "detail": {
                                                   "schema": DETAIL_SCHEMA, "platform": plat, "python": _python(),
                                                   "deps": {"files": 5}}}) + "\nnot json\n",
                       encoding="utf-8", newline="\n")
        try:
            found_a = passes().find("scripts/test_a.py", plat, inputs.Tree.load(root)) is not None
        except Exception as e:  # noqa: BLE001 — the arm reports a raise as its failure
            found_a = f"raised {type(e).__name__}: {e}"
        check("arm: a malformed record in the store is skipped, never a crash of the gate, and the good PASS still found",
              found_a, True)
        bad.write_text(good_text, encoding="utf-8", newline="\n")
        before = set(spans_dir.iterdir())
        unchanged = fleet(True)
        check(f"arm: {_FLEET_GATES} concurrent gates on an unchanged tree re-run nothing (every one REUSED)",
              ({r.state for g in unchanged for r in g}, set(spans_dir.iterdir()) - before), ({REUSED}, set()))
        (root / "data" / "c.txt").write_text("c changed\n", encoding="utf-8", newline="\n")
        before = set(spans_dir.iterdir())
        changed = fleet(True)
        by_test = {t.path: {r.state for g in changed for r in g if r.test.path == t.path} for t in tests}
        greens = sum(r.state == GREEN for g in changed for r in g if r.test.path == "scripts/test_c.py")
        # A gate whose lookup comes after another gate RECORDED the new PASS reuses it — right, and timing-dependent,
        # so the arm requires the reader re-run at least once and nothing else re-run, not a count of gates.
        check("arm: a changed input re-runs exactly the self-test that read it (each run a real one); the others are "
              "REUSED in every gate",
              (by_test["scripts/test_a.py"], by_test["scripts/test_b.py"], GREEN in by_test["scripts/test_c.py"],
               by_test["scripts/test_c.py"] <= {GREEN, REUSED}, len(new_runs("test_c.py", before)) == greens),
              ({REUSED}, {REUSED}, True, True, True))
        before = set(spans_dir.iterdir())
        crowd = fleet(False, which=[found["test_c.py"]])  # four gates that each run it: full runs, no reuse
        check(f"arm: {_FLEET_GATES} gates running the same self-test at once run at most the budget's {_FLEET_CAP} "
              f"at a time, and none hangs",
              (len(new_runs("test_c.py", before)), _max_overlap(new_runs("test_c.py", before)) <= _FLEET_CAP,
               {r.state for g in crowd for r in g}), (_FLEET_GATES, True, {GREEN}))
        _rewrite(root / "scripts" / "helper_b.py", "VALUE = 2\n")
        again = gate(True, [])
        check("arm: an edited import re-runs the self-test that imports it, and only that one",
              {r.test.path: r.state for r in again},
              {"scripts/test_a.py": REUSED, "scripts/test_b.py": GREEN, "scripts/test_c.py": REUSED})
        # An UNTRACKED helper (written, never `git add`ed) is keyed by its content like a tracked one: editing it
        # re-runs its importer (train 1052 review: it was keyed "-" whatever it held, a false REUSED).
        (root / "scripts" / "helper_u.py").write_text("VALUE = 1\n", encoding="utf-8", newline="\n")
        _rewrite(root / "scripts" / "helper_b.py", "import helper_u\nVALUE = 3\n")
        gate(True, [])
        _rewrite(root / "scripts" / "helper_u.py", "VALUE = 2\n")
        again = gate(True, [])
        check("arm: an edited UNTRACKED import re-runs the self-test that imports it, and only that one",
              {r.test.path: r.state for r in again},
              {"scripts/test_a.py": REUSED, "scripts/test_b.py": GREEN, "scripts/test_c.py": REUSED})
        notes = {r.test.path: r.note for r in again}
        check("arm: the re-run's console line says WHY it ran — the input that changed — and a REUSED line names the "
              "PASS it reused (kb/Work PB3061)",
              (notes["scripts/test_b.py"], notes["scripts/test_a.py"].startswith("the PASS of")),
              ("re-run: 1 input(s) changed since the newest PASS — scripts/helper_u.py", True))
        fresh = Runner(root, plat, lambda _: None, reuse=True, budget=Budget(budget_dir, _FLEET_CAP),
                       passes=passes(Path(tempfile.mkdtemp(dir=s))), by="fleet arm",
                       classification=planted).run([found["test_a.py"]])
        check("arm: a self-test with no PASS recorded at all says so — `first run` — rather than naming a change "
              "(kb/Work PB3061)", (fresh[0].state, fresh[0].note.startswith("first run: no PASS recorded for")),
              (GREEN, True))
        # A record that is THERE but unusable (another schema, Python or shape) is not a first run (train 1063 review).
        odd_dir = Path(tempfile.mkdtemp(dir=s))
        src_key = passes().key("scripts/test_a.py", plat, inputs.Deps.from_json(
            passes().find("scripts/test_a.py", plat, inputs.Tree.load(root))["deps"]), inputs.Tree.load(root))
        rec_a = dict(keys.Store(store_dir).at(src_key.digest, "scripts/test_a.py")[-1].detail)
        rec_a["schema"] = "another"
        keys.Store(odd_dir).record(src_key, keys.Observation(keys.Outcome.PASS, "scripts/test_a.py", detail=rec_a),
                                   index=True)
        other = Runner(root, plat, lambda _: None, reuse=True, budget=Budget(budget_dir, _FLEET_CAP),
                       passes=passes(odd_dir), by="fleet arm", classification=planted).run([found["test_a.py"]])
        check("arm: a self-test whose recorded PASSes are all unusable says so — never `first run` (train 1063 review)",
              (other[0].state, other[0].note.startswith("re-run: 1 recorded PASS(es)")), (GREEN, True))
        # THE CARRY RULE in the one store (scripts/pipeline/keys.py): a red at the key of a recorded PASS stops it
        # carrying until a kb/Work defect names the red; a change to the key code moves every key
        tree_now = inputs.Tree.load(root)
        a_deps = inputs.Deps.from_json(passes().find("scripts/test_a.py", plat, tree_now)["deps"])
        red_key = passes().record_unjudged("scripts/test_a.py", plat, a_deps, tree_now, keys.Outcome.RED, "a flake")
        flaked = gate(True, [], which=[found["test_a.py"]])
        check("arm: a RED observed at the key of a recorded PASS stops the PASS carrying: the self-test runs and says why",
              (flaked[0].state, "no kb/Work defect names them" in flaked[0].note), (GREEN, True))
        keys.Store(store_dir).name(red_key, "PB7203")
        check("arm: once a kb/Work defect names the red, the PASS at the key carries again",
              gate(True, [], which=[found["test_a.py"]])[0].state, REUSED)
        (root / "scripts" / "buildgraph.py").write_text("KEY = 1\n", encoding="utf-8", newline="\n")
        moved = gate(True, [], which=[found["test_a.py"]])
        check("arm: a change to the key code (keys.KEY_CODE) moves every key: the self-test runs and says so",
              (moved[0].state, "the key code or this host's environment changed" in moved[0].note), (GREEN, True))
        check("arm: and its new PASS carries at the new key", gate(True, [], which=[found["test_a.py"]])[0].state,
              REUSED)
        said: list[str] = []
        hung_reds = Path(s) / "hung-reds.jsonl"
        hung = gate(False, said, hang_after_s=1.0, which=[found["test_hang.py"]], red_file=hung_reds)
        rc, line = verdict(hung, plat, 1.0)
        check("arm: a self-test still running past the hang detector is HANG — its own state, verdict and exit code, "
              "never RED", (hung[0].state, rc, line.startswith(VERDICT + "HANG")), (HANG, HANG_EXIT, True))
        check("arm: a hung self-test is never said in THE RED FILE: a HANG is no red", hung_reds.exists(), False)
        check("arm: a hung self-test's output names the hang",
              any("HANG: still running" in s for s in said), True)

        def tree_dead(name: str) -> bool:
            f = pids / name
            if not f.exists():
                return False
            pid = int(f.read_text(encoding="utf-8").strip())
            # no limit: a tree the kill does not end is the hang detector's (no wall clock)
            while detached.pid_alive(pid):
                time.sleep(0.1)
            return True
        # The stop above may come before a loaded host has started the grandchild: the whole-tree proof
        # re-runs the hung self-test with a doubled hang limit until its grandchild recorded its pid, so the check
        # never reads a slow start as a surviving tree; no limit on the doubling (no wall clock in a verdict).
        def pid_written(test, name: str) -> bool:
            """Re-run `test` with a doubled hang limit until it recorded its pid; False once a rerun has ENDED on its own
            (any state but HANG: the job's exit observed) without writing it."""
            limit = 1.0
            while not (pids / name).exists():
                limit *= 2
                if gate(False, [], hang_after_s=limit, which=[test])[0].state != HANG and not (pids / name).exists():
                    return False
            return True
        check("arm: the HANG arm's whole-tree proof reruns the hung self-test until it records its pid, and a self-test "
              "that exits without one is a named FAIL, not an endless rerun (kb/Work PB5131)",
              (pid_written(found["test_hang.py"], "hang.pid"), pid_written(found["test_nopid.py"], "nopid.pid")),
              (True, False))
        check("arm: the HANG stop kills the hung self-test's WHOLE tree, its grandchild included (kb/Work PB5098)",
              tree_dead("hang.pid"), True)
        orphan = gate(False, [], which=[found["test_orphan.py"]])
        check("arm: a self-test that exits leaving a process running is still judged by its exit code, its output names "
              "what it left, and the runner kills it (kb/Work PB5098: an orphan held the runner's pipe 87 minutes)",
              (orphan[0].state, "process(es) of its tree running" in orphan[0].output, tree_dead("orphan.pid")),
              (GREEN, True, True))
        stray_reds = Path(s) / "stray-reds.jsonl"
        stray = gate(False, [], which=[found["test_stray.py"]], red_file=stray_reds)
        check("arm: a self-test that passes but read a file the tooling flag does not see is RED, naming the file and "
              "TOOLING_READS, and records no PASS (kb/Work PB4326, review R1-1)",
              (stray[0].state, "elsewhere/x.txt" in stray[0].output and "TOOLING_READS" in stray[0].output,
               passes().find("scripts/test_stray.py", plat, inputs.Tree.load(root))), (RED, True, None))
        said_red = RedFile(stray_reds).heard()
        check("arm: a red the runner finds after the self-test passed is said in THE RED FILE too, by the runner's ⛔ line",
              [(r.test, r.first.startswith("⛔ it passed, but its PASS cannot be recorded: it read elsewhere/x.txt"))
               for r in said_red], [("scripts/test_stray.py", True)])
        walker = gate(False, [], which=[found["test_walker.py"]])
        check("arm: a self-test that walks the whole tree with git WITHOUT declaring a population is judged like any "
              "other: RED, naming the file and the declaration, and records no PASS (kb/Work PB4326, review R2-1)",
              (walker[0].state, "elsewhere/x.txt" in walker[0].output and "SELF-TEST-POPULATION" in walker[0].output,
               passes().find("scripts/test_walker.py", plat, inputs.Tree.load(root))), (RED, True, None))
        unkeyed = gate(False, [], which=[found["test_unkeyed.py"]])
        check("arm: a self-test that passes but read what no key can hold (a git pathspec magic git_reads does not "
              "model) is RED as an UNKEYED READ naming the command, and records no PASS (kb/Work PB5227, the owner "
              "2026-11-10: never keyed as the whole tree)",
              (unkeyed[0].state, inputs.UNKEYED_READ in unkeyed[0].output and ":(icase)DATA" in unkeyed[0].output,
               passes().find("scripts/test_unkeyed.py", plat, inputs.Tree.load(root))), (RED, True, None))
        population = gate(False, [], which=[found["test_population.py"]])
        check("arm: a self-test that declares a population and walks the whole tree with git is not judged: GREEN and "
              "recorded",
              (population[0].state,
               passes().find("scripts/test_population.py", plat, inputs.Tree.load(root)) is not None),
              (GREEN, True))
        claim = gate(False, [], which=[found["test_claim.py"]])
        check("arm: a declared population its trace does not bear out is RED and records no PASS (the declaration "
              "would otherwise exempt a self-test unproved)",
              (claim[0].state, "SELF-TEST-POPULATION" in claim[0].output,
               passes().find("scripts/test_claim.py", plat, inputs.Tree.load(root))), (RED, True, None))
        empty = Path(tempfile.mkdtemp(dir=s))
        bare = Runner(root, plat, lambda _: None, budget=Budget(budget_dir, 1), passes=passes(),
                      classification=planted)
        no_trace = inputs.read_trace(empty, bare.tree)
        note = bare._record(found["test_a.py"], no_trace,
                            inputs.run_deps("scripts/test_a.py", bare.tree, bare.deriver, no_trace), 1.0)
        check("arm: a Python self-test whose trace does not show its own file records no PASS (the tracer did not run)",
              note.startswith("no PASS recorded"), True)

        # the clock proof (scripts/self_test_clock.py)
        def recorded(name: str) -> dict | None:
            return passes().find(f"scripts/{name}", plat, inputs.Tree.load(root))

        os.environ[clocks.SHIFT_ENV] = str(clocks.CLOCK_SHIFT_DAYS)  # a runner inside a shifted process still runs at the real clock
        try:
            dated = gate(False, [], which=[found["test_dated.py"]])
        finally:
            del os.environ[clocks.SHIFT_ENV]
        check("arm: a self-test that passes at today's clock but compares a fixture dated near its authoring day with a "
              "clock moved forward is RED, says so and names the real-clock declaration, and records no PASS (PB4353's "
              "shape: it passed on every gate until the day the wall clock overtook the fixture), even when the runner "
              "itself runs in a process whose clock is moved",
              (dated[0].state, "clock moved forward 400 days" in dated[0].output and "SELF-TEST-CLOCK" in dated[0].output,
               recorded("test_dated.py")), (RED, True, None))
        proofs = {n: gate(False, [], which=[found[n]])[0] for n in ("test_relative.py", "test_child.py", "test_plain.py",
                                                                   "test_real.py")}
        check("arm: a self-test that derives its fixture from the clock, and one whose child process must agree with it, "
              "pass both runs (the shim moves every Python process the self-test starts); one that cannot read the clock "
              "and one that declares it real run once",
              {n: (r.state, "also green with the clock moved forward" in r.note) for n, r in proofs.items()},
              {"test_relative.py": (GREEN, True), "test_child.py": (GREEN, True), "test_plain.py": (GREEN, False),
               "test_real.py": (GREEN, False)})
        undeclared = gate(False, [], which=[found["test_mtime.py"]])
        check("arm: the same comparison with a file's modification time, undeclared, is RED (a real clock the shift cannot "
              "move), and declared real it is not shifted", (undeclared[0].state, proofs["test_real.py"].state), (RED, GREEN))
        def horizon(rec: dict | None) -> tuple[int, bool] | None:
            """(shift days, whether `until` is that many days from today, give or take a midnight)."""
            proof = (rec or {}).get("clock")
            if proof is None:
                return None
            away = (dt.date.fromisoformat(proof["until"]) - dt.datetime.now(dt.timezone.utc).date()).days
            return proof["shift_days"], abs(away - proof["shift_days"]) <= 1

        check("arm: a clock-proved PASS records the horizon it proved, a declared real clock the day it was recorded (no "
              "shift can prove it past today); only a self-test that cannot read the clock records none",
              (horizon(recorded("test_relative.py")), horizon(recorded("test_plain.py")), horizon(recorded("test_real.py"))),
              ((clocks.CLOCK_SHIFT_DAYS, True), None, (0, True)))
        arm_runner = Runner(root, plat, lambda _: None, budget=Budget(budget_dir, 1), passes=passes(),
                            classification=planted)
        traced = Path(tempfile.mkdtemp(dir=s))  # the trace of a run in which a Python child opened scripts/py_clock.py
        (traced / "1.trace").write_text(inputs.trace_line("F", "scripts/py_clock.py"), encoding="utf-8", newline="")
        clock_of = {name: arm_runner._clock(SelfTest(f"scripts/{name}", False, None, ""),
                                             inputs.read_trace(where, arm_runner.tree)).real
                    for name, where in (("test_date.sh", empty), ("test_none.sh", empty), ("test_sourced.sh", empty),
                                        ("test_pyrun.sh", traced))}
        check("arm: a bash self-test whose own text reads the clock gets the day-bound clock, so does one whose closure "
              "does: a script it sources, or a Python process it started (R1-2, R2-1: the closure its PASS is keyed on was "
              "never read, so such a PASS was reused forever); one whose closure reads none gets none",
              {n: bool(r) for n, r in clock_of.items()},
              {"test_date.sh": True, "test_none.sh": False, "test_sourced.sh": True, "test_pyrun.sh": True})
        check("arm: the same bash self-test, its Python child not in the trace, has no clock",
              arm_runner._clock(SelfTest("scripts/test_pyrun.sh", False, None, ""), no_trace).real, "")
        yesterday = (dt.datetime.now(dt.timezone.utc) - dt.timedelta(days=1)).date().isoformat()
        edit_newest("test_real.py", lambda d: d["clock"].update(until=yesterday))
        reran = gate(True, [], which=[found["test_real.py"]])
        check("arm: a declared-real PASS recorded on an earlier day is NOT reused (CI runs the self-test fresh against "
              "today's clock; a local gate must not answer REUSED for a fixture the clock may have overtaken), says why, and "
              "the fresh PASS is reused on its own day",
              (reran[0].state, "cannot be moved" in reran[0].note, gate(True, [], which=[found["test_real.py"]])[0].state),
              (GREEN, True, REUSED))
        reused = gate(True, [], which=[found["test_relative.py"]])
        check("arm: inside its horizon a clock-proved PASS is reused", reused[0].state, REUSED)
        edit_newest("test_relative.py", lambda d: d["clock"].update(until="2000-01-01"))
        again = gate(True, [], which=[found["test_relative.py"]])
        check("arm: past its horizon the PASS is NOT reused: the self-test runs again, says the clock proof ended, and "
              "records a fresh horizon",
              (again[0].state, again[0].note.startswith("re-run: the clock proof of the PASS of"),
               horizon(recorded("test_relative.py"))), (GREEN, True, (clocks.CLOCK_SHIFT_DAYS, True)))
        check("arm: and the fresh PASS is reused again", gate(True, [], which=[found["test_relative.py"]])[0].state, REUSED)

        # kb/Work PB5226: THE CLOCK KEY. Each arm edits one input, runs a `--reuse` gate (or a full run) and reads the
        # shifts the self-test itself logged: "0" for the run at today's clock, "400" for the proof run.
        keyed = found["test_keyed.py"]

        def keyed_gate(reuse: bool) -> tuple[Result, list[str], dict]:
            keyed_log.unlink(missing_ok=True)
            r = gate(reuse, [], which=[keyed])[0]
            shifts = sorted(keyed_log.read_text(encoding="utf-8").split()) if keyed_log.exists() else []
            return r, shifts, (recorded("test_keyed.py") or {}).get("clock") or {}

        def edit(name: str, text: str) -> None:
            _rewrite(root / "scripts" / name, text)  # the next gate's Tree.load sees it, and the next run imports it

        first, first_shifts, first_proof = keyed_gate(False)
        check("arm: a clock-proved PASS records its CLOCK KEY: the self-test's own file and the helper that does time "
              "arithmetic, never the helper that cannot change the proof; and the day its shifted run ran",
              (first.state, first_shifts, sorted(first_proof.get("key", {}).get("files", {})),
               first_proof.get("proved", "")[:10] == dt.datetime.now(dt.timezone.utc).date().isoformat()),
              (GREEN, ["0", "400"], ["scripts/helper_window.py", "scripts/test_keyed.py"], True))
        edit("helper_plain.py", "LIMIT = 2\n")
        once, once_shifts, once_proof = keyed_gate(True)
        check("arm: an edit to an input that cannot change the clock proof re-runs the self-test ONCE, at today's clock, "
              "says `clock proof reused`, and the new PASS keeps the reused proof's day and horizon (reuse never stretches "
              "a proof past the shift from the day the clock was moved)",
              (once.state, once_shifts, once.note.split("; ")[-1].startswith("clock proof reused"),
               (once_proof.get("proved"), once_proof.get("until"))),
              (GREEN, ["0"], True, (first_proof.get("proved"), first_proof.get("until"))))
        edit("helper_window.py", "import datetime\nWINDOW = datetime.timedelta(days=31)\n")
        both, both_shifts, _ = keyed_gate(True)
        check("arm: an edit to an input that does time arithmetic re-runs both runs and names the changed clock input",
              (both.state, both_shifts, "clock proof run: 1 clock input(s) changed since the newest proof — "
                                        "scripts/helper_window.py" in both.note), (GREEN, ["0", "400"], True))
        edit("test_keyed.py", (root / "scripts" / "test_keyed.py").read_text(encoding="utf-8") + "# edited\n")
        check("arm: a comment-only edit to the self-test's own file (read only as code) reuses its PASS "
              "(self_test_inputs.py CODE AND DATA)", keyed_gate(True)[0].state, REUSED)
        edit("test_keyed.py", (root / "scripts" / "test_keyed.py").read_text(encoding="utf-8") + "EDITED = 1\n")
        own, own_shifts, _ = keyed_gate(True)
        check("arm: a code edit to the self-test's own file re-runs both runs",
              (own.state, own_shifts, "scripts/test_keyed.py" in own.note), (GREEN, ["0", "400"], True))
        edit("helper_plain.py", "import time\nLIMIT = 3\n")
        became, became_shifts, _ = keyed_gate(True)
        check("arm: an input that STARTS doing time arithmetic in this edit is in the new run's key, so both runs run "
              "(the key is derived after the first run, from that run's own inputs)",
              (became.state, became_shifts, "scripts/helper_plain.py" in became.note), (GREEN, ["0", "400"], True))
        edit("helper_plain.py", "LIMIT = 4\n")  # out of the key again: the key is the one `own` proved
        check("arm: a run without --reuse (CI, the Linux gate, a hand run) never reuses a clock proof: both runs on a "
              "tree whose clock key a recorded proof matches", keyed_gate(False)[1], ["0", "400"])
        edit_newest("test_keyed.py", lambda d: d["clock"].update(until="2000-01-01"))
        for digest in keys.Store(store_dir).history(FAMILY, "scripts/test_keyed.py")[1:]:
            keys.Store(store_dir).path(digest).unlink()
        edit("helper_plain.py", "LIMIT = 8\n")
        expired, expired_shifts, _ = keyed_gate(True)
        check("arm: a proof under an unchanged key whose horizon has ended is not reused: both runs, and it says so",
              (expired.state, expired_shifts, "ended 2000-01-01" in expired.note), (GREEN, ["0", "400"], True))

        # The self-test also compares today with a date a constants module
        # holds (`helper_plain.EXPIRES`) and asks `helper_compare.ok` about a date of its own, 100 days ahead: inside the
        # shift, so the shifted run fails exactly when the comparison is made
        today = dt.date.today()
        far, near = (today + dt.timedelta(days=900)).isoformat(), (today + dt.timedelta(days=100)).isoformat()
        edit("helper_plain.py", f"EXPIRES = {far!r}\n")
        edit("test_keyed.py", (root / "scripts" / "test_keyed.py").read_text(encoding="utf-8").replace(
            "import helper_plain, helper_window\n", "import helper_compare, helper_plain, helper_window\n").replace(
            "sys.exit(0 if now", "day = datetime.date.today().isoformat()\n"
            f"if not (day < helper_plain.EXPIRES and helper_compare.ok(day, {near!r})):\n    sys.exit(1)\nsys.exit(0 if now"))
        planted_dates = keyed_gate(True)
        check("arm: the self-test that reads a dated constants module and a comparing helper is GREEN in both runs while "
              "the date lies past the shift and the helper compares nothing", (planted_dates[0].state, planted_dates[1]),
              (GREEN, ["0", "400"]))
        edit("helper_plain.py", f"EXPIRES = {near!r}\n")
        dated, dated_shifts, _ = keyed_gate(True)
        check("arm (R1-1): a Python module that imports no time module but holds a DATE LITERAL is in the clock key, so "
              "moving its date inside the shift re-runs both runs and the shifted one is RED (it reused the proof)",
              (dated.state, dated_shifts, "scripts/helper_plain.py" in dated.note), (RED, ["0", "400"], True))
        edit("helper_plain.py", f"EXPIRES = {far!r}\n")
        check("arm: with the date past the shift again the inputs are the GREEN PASS's above, which is reused whole; its "
              "proof is the one the next arm matches", (lambda r: (r[0].state, r[1]))(keyed_gate(True)), (REUSED, []))
        edit("helper_compare.py", "def ok(today, expires):\n    return today < expires\n")
        residue, residue_shifts, _ = keyed_gate(True)
        fresh, fresh_shifts, _ = keyed_gate(False)
        check("arm: KNOWN RESIDUE, PINNED (review R1-2, kb/Work PB5226): an edit to a helper with no time import, no clock "
              "read and no date literal that starts comparing the time values it is handed is OUTSIDE the clock key, so a "
              "--reuse run REUSES the proof and is GREEN while a fresh run (CI's) is RED in its shifted run. Only dataflow "
              "analysis could see it; a change that closes this gap must update this arm",
              (residue.state, residue_shifts, residue.note.split("; ")[-1].startswith("clock proof reused"),
               fresh.state, fresh_shifts), (GREEN, ["0"], True, RED, ["0", "400"]))


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
