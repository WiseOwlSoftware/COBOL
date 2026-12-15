#!/usr/bin/env python3
"""gate_host.py - THE REAL MACHINE THE GATE RUNS ON (docs/rearchitecture/DESIGN-orchestrator-loop.md section 16.5): git, the
gate slot, the audit processes, the build, the listings, the test hosts and their one environment, the bounce results. `Host` is what
`gate_fake_host.FakeHost` plants over; the driver (`gate.py`) holds the one gate that runs on it."""
from __future__ import annotations

import concurrent.futures
import dataclasses
import locale
import os
import re
import shutil
import subprocess
import sys
import tempfile
import threading
import time
from collections import Counter
from dataclasses import dataclass
from pathlib import Path
from typing import Callable, Sequence

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "scripts"))
import external_corpus  # noqa: E402
import gate_growth  # noqa: E402  — THE growth trigger's sample: one per GREEN code-lane gate
import lane_classification  # noqa: E402  — THE classification of a change no test reads
import printer_lanes  # noqa: E402  — THE printer lanes: which printer a change's own code runs, over which programs (kb/Work PB6855)
import toolchain  # noqa: E402  — THE target framework, read from Directory.Build.props (kb/Work PB5971)
from self_tests import HANG_EXIT as SELF_TESTS_HANG_EXIT, HEADER_LINES, RED_FILE_OPTION, Passes, Red, RedFile, this_platform  # noqa: E402
import self_test_inputs as inputs  # noqa: E402  — THE tracer: what an audit's run read, as a self-test's
import self_test_clock as clocks  # noqa: E402  — THE rule of what reads the wall clock
from pipeline import keys  # noqa: E402  — THE one store and its carry rule (DESIGN-pipeline.md 5.2)
from pipeline import impact  # noqa: E402  — THE impact of a change on the keys (DESIGN-pipeline.md 5.2)
import buildgraph  # noqa: E402  — THE targets, their keys and the one store of their passes (kb/Work PB5207)
from pipeline import capacity  # noqa: E402  — the governor: the gate class (DESIGN-pipeline.md 5.6)
from pipeline.capacity import GateSlots, Slot  # noqa: E402
import toolchain  # noqa: E402  — THE reader of toolchain.env, the versions CI and every host run
import process_job  # noqa: E402  — THE one held process tree: an audit's or a test host's whole tree, stopped as one
import gate_watchdog  # noqa: E402  — THE hang watchdog: a test host idle over its weights' window is HUNG
from pipeline import git  # noqa: E402  — THE one door to git
import settle  # noqa: E402  — THE settlers: the built ones run over the gate's build (DESIGN-landing-pipeline.md section 5.3)
from test_population import (GATED_ASSEMBLIES, PopulationError, UnreadableTrx, list_population,  # noqa: E402
                             passed_cases, red_cases, scrubbed_env)
sys.path.append(str(REPO / "scripts" / "orchestrator"))  # appended: no module of it shadows one of scripts/
from coord import NEVER_WORK  # noqa: E402  — THE paths that are never work, so never part of a measured tree
import queue_facts  # noqa: E402  — THE one reader of GitHub's facts: a merge-queue bounce's reds
from gate_audits import AUDITS, AUDIT_PREREQUISITES, BASE_SCOPED, BUILT_SELF_TESTS, CHANGE_SCOPED, SELF_TESTS_REUSE, TOOLING_ONLY  # noqa: E402


#: ⛔ THE ONE ORDERING CHANNEL TO A TEST HOST: the path of a file of test class names, one per line, that
#: the host's orderer runs FIRST (tests/_shared/Gate/GateOrderer.cs `GateOrderer.FirstVariable`, the same name). It orders, it
#: never selects: a class it names that the assembly lacks is ignored, every other class still runs, and the population
#: check proves both. Its prefix is a scrubbed one (test_population.is_scrubbed), so only this gate hands it to a host.
FIRST_CLASSES = "WISEOWL_COBOL_GATE_FIRST"


#: ⛔ THE ONE RETRY CHANNEL TO A TEST HOST (kb/Work PB5099): the path of a file of test display names, one per line, that
#: the host runs INSTEAD of its whole population (tests/_shared/Gate/GateOnly.cs `GateOnly`, the same name). Only a re-gate of a
#: tree an earlier run of this worktree already measured sets it (`PassCarry.carry`), for the cases that run did not pass; the
#: population check then composes the passes it carried (test_population.py `check`'s `carried`), so a case neither
#: carried nor run is still a named NEVER RAN. Its prefix is a scrubbed one, so only this gate hands it to a host.
ONLY_CASES = "WISEOWL_COBOL_GATE_ONLY"


#: Where a merge-queue BOUNCE's test results land: `queue_facts.fetch_bounce_results`, the one GitHub
#: reader, downloads the failed merge-group run's trx files of this branch's pull request here, one subdirectory per
#: artifact, and their red classes go first like the previous run's. No tool WRITES a trx file here, so it is no row.
CI_BOUNCE_RESULTS = Path("TestResults/ci-bounce")


#: The configuration the gate builds and tests (`Host.build`: `dotnet build` of the solution, the SDK's default): a facet of
#: every target's key (kb/Work PB5218), so a pass in it is never one of another configuration.
GATE_CONFIGURATION = "Debug"

#: THE GATE'S BUILD: the solution filter holding every project of WiseOwl.Cobol.sln but WiseOwl.Cobol.Benchmarks,
#: which no gated target reads (the oracle host and the four test projects are in it). `GateBuildDriftTests` of the host
#: self-test pins it to the solution.
GATE_BUILD = "WiseOwl.Cobol.Gate.slnf"
#: How long one built settler may run (`Host.settle`): it is one test of one built assembly, so one past this is stuck,
#: and is NOT SETTLED (its writes put back, the tree judged as merged).
SETTLE_TIMEOUT_S = 900
#: The target whose in-process suite rows (ConformanceSuiteTests) the suite lane runs its changed cases through
#: (`Host.suite_cases`), as the merge group runs them, and the stem of that host's trx and log in the run directory.
SUITE_ASSEMBLY = "Conformance"
SUITE_RUN = "suite-cases"
#: A Conformance suite row's display name (ConformanceSuiteTests.cs): its partition class, its method, and the case's
#: id among its arguments, `id: "<id>"`.
SUITE_ROW = re.compile(r'\.ConformanceSuiteTests_P\d+\.\w+\(.*\bid: "([^"]+)"')


def suite_case_ids(repo: Path, folders: list[str]) -> list[str]:
    """The id of every case in these case folders (`lane_classification.suite_case_folders`), read from each `.cob`
    file's metadata block by this checkout's generator (its one reader of a header); a file with no block (a subprogram
    a case names) is no case."""
    if str(harness := REPO / "conformance-suite" / "harness") not in sys.path:
        sys.path.insert(0, str(harness))
    import generate  # noqa: PLC0415  (the one reader of a case's header)
    ids: set[str] = set()
    for folder in folders:
        directory = repo / folder
        for path in sorted(directory.glob("*.cob")) if directory.is_dir() else []:
            header, _problems = generate.read_header(path.read_text(encoding="utf-8", errors="replace"))
            if header is not None and header.fields.get("id"):
                ids.add(str(header.fields["id"]))
    return sorted(ids)


def suite_rows(names: Counter, ids: list[str]) -> tuple[list[str], list[str]]:
    """(the Conformance suite rows among `names` that run one of `ids`, the ids no row runs): `names` a listing
    (`--list-tests`, a long name cut short with the truncation mark, which the host's retry hook reads as a prefix) or a
    trx's passes."""
    want = set(ids)
    rows, seen = [], set()
    for name in sorted(names):
        m = SUITE_ROW.search(name)
        if m and m.group(1) in want:
            rows.append(name)
            seen.add(m.group(1))
    return rows, sorted(want - seen)

#: A gated assembly's test processes in one gate, at most: its listing (`Host.listing`), its preflight host
#: and its population host (`Host.run_host`), each started on the built dll. `selftests/gate/test_host.py` pins it.
HOST_STARTS_PER_ASSEMBLY = 3


LOCK_NAME = "cobol-gate.lock"


#: The committed test weights (scripts/shard_weights.py writes them): what each host's hang window is read from
#: (`gate_watchdog.window_for`).
WEIGHTS = Path("tests/_shared/test-weights.json")
#: What samples a hung host's stacks : one `report` per member of its tree.
STACK_TOOL = "dotnet-stack"
#: How long one stack sample may take: a diagnostic of a tree already judged HUNG, never the judgement itself.
STACK_SAMPLE_S = 120


#: ⛔ THE WORK THAT RUNS BESIDE THE GATE'S CRITICAL PATH (`Gate._beside`), each joined once before
#: the verdict: the audits, which read only the tree, beside the build and the test hosts; and, when the change touches tooling,
#: the post-build self-tests, which read the built assemblies, beside the test hosts. A step that needs nothing the critical
#: path is still making belongs here, not in a serial valley ahead of it.
BESIDE = ("audits", "post_build_self_tests")
#: The oracle's host project: its built `digests` verb is the program differential's capture.
ORACLE_HOST = "tests/WiseOwl.Cobol.ArchOracle/"
#: The key of the capture's CPU seconds in `Host.cpu`, beside the test hosts' (their file stems).
CAPTURE_CPU = "capture"


Spawn = Callable[..., dict]


def _no_slot(**kwargs) -> dict:
    return kwargs


def killed_by_signal(rc: int | None) -> int | None:
    """The signal that ended a child, or None when it exited by itself: POSIX reports a signal as a negative
    code, and a shell (Git Bash, WSL) reports it as 128 plus the number, which is how a
    SIGTERM (exit 143) would read as an ordinary RED with no word of the cause. A child that exits 130 on its own is
    read as signal 2 too: the name says `exit N` beside it, so the reader sees both."""
    if rc is None:
        return None
    if rc < 0:
        return -rc
    return rc - 128 if 128 < rc <= 128 + 64 else None


def killed_line(what: str, rc: int, secs: float) -> str:
    """The verdict line of a step that was TERMINATED from outside: it names the signal and the time, so a log that ends
    here says who is not to blame (the step did not fail), where `RED (exit 143)` read as the step's own failure."""
    return (f"=== {what}: KILLED by signal {killed_by_signal(rc)} after {secs:.1f} s (exit {rc}) — terminated from outside, "
            f"not failed; the step's own checks did not finish (kb/Work PB6833) ===")


#: The audits' family in the one store (keys.DECLARATIONS; DESIGN-pipeline.md 5.2).
AUDIT_FAMILY = "audit"
#: The clock rule of an audit's PASS: an audit is never run at a moved clock, so the PASS of one whose run read code that
#: can read the wall clock (self_test_clock.Clock.of) holds only the day it ran.
AUDIT_CLOCK = "an audit runs at today's clock only, so a PASS of one that reads the clock holds the day it ran"


class AuditCarry:
    """THE AUDIT FAMILY (DESIGN-pipeline.md 5.2): an audit that is a tracked Python script runs TRACED, as a self-test runs
    (self_test_inputs.py: the files and directory listings its processes read, the modules its imports looked for, the
    revisions a git child read, by the declared grammar), and each run is an observation of the `audit` family at its key
    in the one store (`self_tests.Passes` over `keys.Store`): FACETS the platform, the Python and the audit's command as the
    gate runs it (its name, its script, its arguments: a base or a measured tree a scoped audit is handed is in it, so a
    BASE_SCOPED audit's git inputs are its base and the revisions it read), OWN the digest of what the run read, and the
    key code and host environment every key holds. The gate reuses an audit's PASS while what it read is unchanged, its
    clock rule holds (AUDIT_CLOCK) and its key carries; a RED is recorded at its key, so the key does not carry until a
    kb/Work defect names it. An audit that is no tracked Python script, a run whose trace does not show its own script, and
    a run that read what no key can hold (an UNKEYED read) record nothing, so they run in every gate. SELF-TESTS is no audit
    of this family: each self-test is its own case of the `selftest` family."""

    def __init__(self, passes: Passes, tree: "inputs.Tree", platform: str, by: str, scratch: Path):
        self.passes, self.tree, self.platform, self.by, self.scratch = passes, tree, platform, by, scratch
        self.tracer = inputs.install_tracer(scratch / "tracer")

    @staticmethod
    def case(name: str, cmd: list[str]) -> str:
        return f"{name}: {' '.join(cmd)}"

    def keyed(self, name: str, cmd: list[str]) -> bool:
        """Whether the audit is of the family: a tracked Python script (not SELF-TESTS, whose self-tests are cases)."""
        return name != "SELF-TESTS" and bool(cmd) and cmd[0].endswith(".py") and cmd[0] in self.tree.blobs

    def lookup(self, name: str, cmd: list[str]) -> tuple[dict | None, str]:
        """The PASS the gate reuses for the audit, or None and why it runs."""
        return self.passes.lookup(self.case(name, cmd), self.platform, self.tree)

    def env(self, name: str) -> tuple[dict[str, str], Path]:
        """The traced environment of the audit's run, and where its trace is written."""
        trace = Path(tempfile.mkdtemp(prefix="audit-trace-", dir=self.scratch))
        return inputs.traced_env(dict(os.environ), self.tracer, trace, self.tree.repo, (self.scratch,)), trace

    def record(self, name: str, cmd: list[str], rc: int, trace: Path, secs: float) -> str:
        """Record the run at its key: a PASS (rc 0) or a RED. Returns the line that says why nothing was recorded, or ""."""
        try:
            seen = inputs.read_trace(trace, self.tree)
        except OSError as e:
            return f"its trace could not be read ({e}): nothing is recorded, so it runs in the next gate"
        if seen.unkeyed:
            first = sorted(str(u) for u in seen.unkeyed)[0]
            return f"it read what no key can hold ({first}): nothing is recorded, so it runs in every gate"
        script = cmd[0]
        if not seen.saw(script):
            return "its trace does not show its own script (the tracer did not run): nothing is recorded"
        deps = inputs.Deps.of(self.tree, set(seen.files) | {script},
                              {("entries", d) for d in seen.dirs} | set(seen.git_read), set(seen.imports))
        case = self.case(name, cmd)
        if rc != 0:
            self.passes.record_unjudged(case, self.platform, deps, self.tree, keys.Outcome.RED, self.by)
            return ""
        texts = {}
        for path in {script, *(f for f in seen.files if f.endswith(".py"))}:
            try:
                texts[path] = (self.tree.repo / path).read_text(encoding="utf-8")
            except (OSError, UnicodeDecodeError):
                continue   # looked for and absent, or not text: no source
        reads = clocks.Clock.of(script, texts, HEADER_LINES, inputs.RUNNER)
        self.passes.record(case, self.platform, deps, self.tree, secs, self.by,
                           clocks.Clock(real=AUDIT_CLOCK) if reads.bounded else None)
        return ""


class _Live:
    """The audit processes of one `Host.audits()` call, so the first RED can stop the rest. `add` under
    the lock stops a process that starts after `stop_all` ran, so no audit slips through the gap between its spawn and
    its registration; `stopped` holds the pids stopped, so no exit of theirs is read as a verdict: `Host._captured`
    returns None for each, and `Host.audits` reports it STOPPED (a self-tests' runner that already said a red, RED).
    Each is a ProcessJob (scripts/process_job.py), so a stop kills its WHOLE tree, an orphaned grandchild included,
    which `taskkill /T` cannot reach."""

    def __init__(self) -> None:
        self.lock = threading.Lock()
        self.stopping = threading.Event()
        self.procs: set[process_job.ProcessJob] = set()
        self.stopped: set[int] = set()

    def add(self, p: process_job.ProcessJob) -> None:
        with self.lock:
            self.procs.add(p)
            if self.stopping.is_set() and p.popen.poll() is None:
                self.stopped.add(p.pid)
                p.kill()   # its whole tree, orphans included

    def discard(self, p: process_job.ProcessJob) -> None:
        with self.lock:
            self.procs.discard(p)

    def stop_all(self) -> int:
        """Stop every registered process still running, and every one registered from now on; returns how many. EVERY process is
        killed even when one's tree survives its kill (`ProcessJob.kill` raises OSError for that): the failures are raised together
        once the loop has ended (kb/Work PB6856), so one stuck tree neither leaves its siblings running nor hides what was stopped."""
        with self.lock:
            self.stopping.set()
            running = [p for p in self.procs if p.popen.poll() is None]
            survived: list[str] = []
            for p in running:
                self.stopped.add(p.pid)
                try:
                    p.kill()
                except OSError as e:
                    survived.append(str(e))
            if survived:
                raise OSError("; ".join(survived))
            return len(running)

    def stopped_any(self) -> bool:
        """Whether a stop KILLED a process: one was still running when `stop_all` ran, or was registered
        after it. A stop that found every process already exited cut nothing short, so their results are whole."""
        with self.lock:
            return bool(self.stopped)


#: How often the gate reads the self-tests' red file (self_tests.py, THE RED FILE) while they run: how late a red
#: self-test's line can come, never whether it comes (the file is read once more after the run ends).
RED_FILE_POLL_S = 0.25


@dataclass(frozen=True)
class RedAtOnce:
    """A red self-test the runner said while the SELF-TESTS audit ran (`Host.audits`' `at_once`): the gate's reason for
    it, and the one line every caller prints for it (`said_at_once`)."""
    reason: str
    line: str


def said_at_once(audit: str, red: Red) -> str:
    """THE LINE OF A RED SELF-TEST SAID AT ONCE: the audit, the self-test and its first failing line when the runner has
    one. The gate, the audits-only run and the named audits print this line the moment they hear the red."""
    return f"⛔ {audit}: {red.test} ended RED" + (f" — {red.first}" if red.first else "")


class _RedListener:
    """The red file of one SELF-TESTS audit (self_tests.RedFile), read while the runner runs: every RED_FILE_POLL_S on a
    thread of its own, and once more when the audit has ended (`stop`), so every red self-test the runner said is heard,
    the last ones too, and none twice. Each is handed to `tell` the moment it is read. A failure of the read or of
    `tell` ends the listening and is raised by `stop`, on the audits' own thread."""

    def __init__(self, reds: RedFile, tell: Callable[[Red], None]) -> None:
        self.reds, self.tell = reds, tell
        self.heard: list[Red] = []
        self._done = threading.Event()
        self._failed: BaseException | None = None
        self._thread = threading.Thread(target=self._listen, name="self-test reds", daemon=True)
        self._thread.start()

    def _listen(self) -> None:
        try:
            while not self._done.wait(RED_FILE_POLL_S):
                self._take()
        except BaseException as e:  # noqa: BLE001 — raised again by `stop`, on the audits' own thread
            self._failed = e

    def _take(self) -> None:
        for red in self.reds.heard():
            self.heard.append(red)
            self.tell(red)

    def close(self) -> None:
        """Stop the listening thread and wait for it; nothing more is read."""
        self._done.set()
        self._thread.join()

    def stop(self) -> list[Red]:
        """Stop listening, read the file a last time, and return every red heard, in the order the runner said them."""
        self.close()
        if self._failed is not None:
            raise self._failed
        self._take()
        return self.heard


@dataclass(frozen=True)
class HostTools:
    """What `Host.toolchain` found: `tools`, the toolchain the gate runs under when every tool the gate runs reports
    toolchain.env's version (`cause` None), else each failure, with `cause` the tag of the NOT RUN cause that stops the
    gate (gate_verdict.NOT_RUN_CAUSES): `toolchain` when a tool is absent (not on PATH) or reports another version, or
    the manifest cannot be read; `toolchain-unread` when nothing is shown absent or of another version but a tool's
    version could not be read just now (it did not answer, could not start, or answered no version)."""
    cause: str | None
    tools: str
    #: The manifest the gate measured the host against (toolchain.Expected); None when it could not be read.
    expected: toolchain.Expected | None = None

    @property
    def matched(self) -> bool:
        return self.cause is None


class Host:
    """The real machine: git, the build, the listings, the test hosts."""

    def __init__(self, repo: Path = REPO, gh: Callable[[list[str]], tuple[int, str, str]] | None = None):
        self.repo = repo
        self.gh = gh   # the GitHub CLI runner `queue_facts` takes (None: the real one); the self-test plants one
        #: The test hosts this gate runs (`run_host`), registered so a RED audit can stop them (`stop_hosts`):
        #: the audits run beside the hosts, not ahead of them.
        self.hosts_live = _Live()
        #: The hosts the hang watchdog found HUNG (`watched`), by file stem: each one's `gate_watchdog.Hang`.
        self.hangs: dict[str, gate_watchdog.Hang] = {}
        #: The CPU seconds each test host's whole tree used (`watched`), by file stem, and the capture's (`oracle_digests`) under
        #: `CAPTURE_CPU`: what a gate's wall time cannot say, since the hosts and the audits share the box.
        self.cpu: dict[str, float] = {}
        #: Where this gate's self-test runs write their verdict files (self_tests.py `--verdict-dir`, THE VERDICT FILE):
        #: the gate's run directory, set once it has one (`Gate._gate`), so its record keeps what each self-test did and
        #: the landing lane compares a merge-group red with it (land_lane.py `red_facts`). None: the runner's default.
        self.self_test_verdicts: Path | None = None

    def stop_hosts(self) -> int:
        """Stop every test host running now, process trees and all, and every one that starts from now on; returns how many
        were running. The gate calls it when an audit that ran beside the hosts is RED."""
        return self.hosts_live.stop_all()

    def lock_path(self) -> Path:
        """`<worktree git dir>/cobol-gate.lock` — per WORKTREE (a linked worktree's git dir is its own)."""
        return Path(git.run("rev-parse", "--absolute-git-dir", cwd=self.repo).stdout.strip()) / LOCK_NAME

    def take_slot(self, label: str, say: Callable[[str], None], abandon: Callable[[], bool]) -> Slot:
        """A slot of the governor's `gate` class (DESIGN-pipeline.md 5.6; `capacity.hold`): the builds and test hosts
        the gate pool's cap rations. `abandon` is polled while the gate queues: true withdraws its ticket and raises
        `QueueAbandoned`."""
        return capacity.hold("gate", label, say=say, root=capacity.slot_dir(self.repo), abandon=abandon)

    def widen_slot(self, slot: Slot, say: Callable[[str], None]) -> None:
        """THE EXCLUSIVE STAGE'S HOLD (DESIGN-landing-pipeline.md section 3.2): `slot` comes to hold every slot of the gate pool
        (`GateSlots.widen`), so no other gate runs beside the stage; `narrow_slot` gives the rest back."""
        GateSlots.for_repo(self.repo).widen(slot, say=say)

    def narrow_slot(self, slot: Slot) -> None:
        """The exclusive stage is over: `slot` gives back the slots `widen_slot` took and keeps its own."""
        slot.narrow()

    def peak_commit(self) -> int | None:
        """The peak commit of this gate's slot-held tree so far, in bytes (process_job.bound_peak_bytes):
        the build and every test host, what the commit admission's threshold is measured from. None when no slot bound
        a job (POSIX, or no slot taken)."""
        return process_job.bound_peak_bytes()

    def record_growth(self, run: Path, tests_s: float, conformance: int) -> None:
        """Keep this GREEN code-lane gate's test phase where the growth trigger reads it (scripts/gate_growth.py):
        the run's verdict.json goes with its worktree, so a week of them is never on disk at once."""
        gate_growth.record(gate_growth.growth_dir(self.repo), run, self.repo.name, tests_s, conformance)

    def record_differential(self, run: Path, harness: str, stands: bool, carried: int, digested: int) -> None:
        """Keep what this gate's program differential carried where the growth report reads its carried fraction
        (scripts/gate_growth.py)."""
        gate_growth.record_differential(gate_growth.growth_dir(self.repo), run, self.repo.name, harness, stands, carried,
                                        digested)

    def default_base(self) -> str:
        return git.run("merge-base", "HEAD", "origin/main", cwd=self.repo).stdout.strip()

    def lane(self, base: str | None, tree: str | None) -> lane_classification.Lane:
        """The change's lane: what `tree` (the measured working tree) changes against `base`, classified by THE one
        classification (scripts/lane_classification.py). No base or no tree, or a change git cannot list, is the full lane."""
        if not base or not tree:
            return lane_classification.Lane("full", "no base or no measured tree: the full lane", tooling=True, reads_tooling=True)
        try:
            lane = lane_classification.CLASSIFICATION.classify(lane_classification.changed(self.repo, base, tree))
            if lane.name == "full":   # the suite lane is the local gate's alone (lane_classification.suite_lane)
                status = lane_classification.changed_status(self.repo, base, tree)
                suite = lane_classification.suite_lane(lane_classification.CLASSIFICATION, status)
                if suite is not None:
                    return suite
                why = lane_classification.suite_refusal(lane_classification.CLASSIFICATION, status)
                if why and why != "it adds no conformance case":
                    lane = dataclasses.replace(lane, reason=f"{lane.reason}; not the suite lane: {why}")
            return lane
        except (git.GitError, OSError) as e:
            return lane_classification.Lane("full", f"the change could not be listed ({e}): the full lane", tooling=True,
                                   reads_tooling=True)

    def printer_lanes(self, base: str | None, tree: str | None) -> printer_lanes.Decision:
        """The printer lanes the change triggers and what each selects (scripts/printer_lanes.py, kb/Work PB6855), over the
        measured tree's declaration and facts. A change that cannot be listed triggers every lane, as it is the full lane."""
        try:
            changed = lane_classification.changed(self.repo, base, tree) if base and tree else None
        except (git.GitError, OSError):
            changed = None
        return printer_lanes.decide_at(self.repo, changed, base)

    def graph(self) -> buildgraph.Graph:
        """THE BUILD'S GRAPH (scripts/build_targets.json, checked by `buildgraph.load_targets`): raises GraphError on a
        malformed one (a cycle, an unknown dependency)."""
        return buildgraph.load_targets()

    def targets(self) -> dict[str, buildgraph.TestTarget]:
        """The test targets of the graph, by ASSEMBLY."""
        return self.graph().by_assembly()

    def platform(self) -> str:
        """The platform facet of a target's key: this host's (`self_tests.this_platform`)."""
        return this_platform()

    def target_keys(self, tree: str, facets: dict[str, str], outputs: dict[str, str] | None = None,
                    refused: dict[str, str] | None = None) -> dict[str, str] | None:
        """EACH TEST TARGET'S KEY at the measured `tree` (kb/Work PB5218, PB5231; `buildgraph.keys`), by assembly: one `git
        ls-tree`, no file read. A target that depends on a generated one takes that target's OUTPUT DIGEST: from
        `outputs` (what this gate's generations made, `generate`), else from the store's record at its key (a re-derivation
        of an old run). None when git cannot say (then nothing is up to date and nothing is carried); raises
        buildgraph.Unresolved, naming the dependency, when a digest is in neither, unless `refused` is given: then that
        assembly is left out and its reason kept there, by assembly (`buildgraph.keys`)."""
        try:
            entries = buildgraph.tree_entries(self.repo, tree)
        except (git.GitError, OSError):
            return None
        graph = self.graph()
        by_name: dict[str, str] | None = {} if refused is not None else None
        got = buildgraph.keys(graph, entries, facets,
                              outputs if outputs is not None else buildgraph.stored_outputs(self.store()), by_name)
        if refused is not None:
            refused.update({asm: by_name[t.name] for asm, t in graph.by_assembly().items() if t.name in by_name})
        return {asm: got[t.name] for asm, t in graph.by_assembly().items() if t.name in got}

    def tree_entries(self, tree: str) -> list[tuple[bytes, str]]:
        """Every `git ls-tree -r` entry of the measured `tree` (`buildgraph.tree_entries`)."""
        return buildgraph.tree_entries(self.repo, tree)

    def oracle_digests(self, out: Path, spawn: Spawn, handed: dict[str, str], only: Path | None = None) -> Path:
        """THE PROGRAM DIFFERENTIAL'S CAPTURE (scripts/gate_differential.py): the built oracle host's
        `digests` verb over this build, in the environment a test host has (`scrubbed_env`), handed the suite the
        Conformance host is handed, through the compiled-program store the host compiles through (a program compiled here is
        a hit for the host, and the reverse); `only`: a file of the oracle ids to digest (one a line), else
        every one. Returns `out`; raises OSError naming the failure."""
        host = self.built_assembly(self.repo / ORACLE_HOST, "WiseOwl.Cobol.ArchOracle")
        env = {**product_clear_env(), "DOTNET_CLI_UI_LANGUAGE": "en", **handed}
        # ⛔ IN THE TEST HOST'S WORKING DIRECTORY: the default library searches the working directory
        # first (CopyProcessor), and VSTest starts the Conformance test host in its assembly's output directory, so the
        # capture compiles from there too, and its absent probes there are checked again at every reuse.
        with tempfile.TemporaryFile("w+", encoding="utf-8", errors="replace", newline="\n") as fh:
            with process_job.ProcessJob.start(["dotnet", str(host), "digests", "--out", str(out),
                                               *(["--only", str(only)] if only is not None else [])],
                                              cwd=self.test_output_dir("Conformance"),
                                              stdout=fh, stderr=subprocess.STDOUT, **spawn(env=env)) as p:
                rc = p.wait()
                self._note_cpu(CAPTURE_CPU, p)
            fh.seek(0)
            tail = fh.read()[-600:]
        if rc != 0 or not out.is_file():
            raise OSError(f"`WiseOwl.Cobol.ArchOracle digests` exited {rc}: {tail.strip()}")
        return out

    def test_output_dir(self, asm: str) -> Path:
        """The directory of `asm`'s BUILT test assembly (`<project>/bin/<GATE_CONFIGURATION>/<tfm>/<project name>.dll`):
        the working directory its test host runs in
        (`tests/WiseOwl.Cobol.Tests.Conformance/bin/Debug/net11.0`, as `Environment.CurrentDirectory` reports during a run).
        Raises OSError unless it is built."""
        project = self.repo / GATED_ASSEMBLIES[asm]
        return self.built_assembly(project, project.name).parent
    def built_assembly(self, project: Path, name: str) -> Path:
        """`<project>/bin/<GATE_CONFIGURATION>/<tfm>/<name>.dll`, `tfm` the one target framework this tree's
        Directory.Build.props names: never a glob over `bin/<configuration>/*`, which a worktree's output of an earlier
        framework (its output directory left beside the current one after a framework move) made ambiguous and stopped the gate.
        Raises OSError unless that assembly is built."""
        tfm = toolchain.target_framework(self.repo / "Directory.Build.props")
        dll = project / "bin" / GATE_CONFIGURATION / tfm / f"{name}.dll"
        if not dll.is_file():
            raise OSError(f"expected one built {name}.dll at {dll} (this tree's target framework {tfm}), found none")
        return dll
    def portable_exists(self, path: str) -> bool:
        """Whether a path the capture wrote portably (`<repo>/…` is this worktree's root) exists now."""
        return (self.repo / path[len("<repo>/"):] if path.startswith("<repo>/") else Path(path)).exists()

    def run_facts(self) -> str:
        """WHAT A CARRIED CASE'S RUN READS THAT NO FILE OF THE TREE STATES, for the differential's
        harness key: the .NET runtimes installed (a compiled program's runtimeconfig rolls forward to the newest 11.0
        patch, so a runtime update changes what every program runs on) and this process's locale. The product's
        environment variables are not among them: `product_clear_env` clears them from every test host."""
        try:
            runtimes = subprocess.run(["dotnet", "--list-runtimes"], capture_output=True, text=True, encoding="utf-8",
                                      errors="replace", timeout=60).stdout
        except (OSError, subprocess.SubprocessError) as e:
            raise OSError(f"`dotnet --list-runtimes` could not be read ({e})") from None
        return f"runtimes\n{runtimes.strip()}\nlocale {locale.getlocale()}"

    def generate(self, tree: str, facets: dict[str, str],
                 stable: Callable[[], bool]) -> dict[str, buildgraph.Generation]:
        """BRING EVERY GENERATED TARGET UP TO DATE at the measured `tree` (kb/Work PB5231; `buildgraph.bring_up_to_date`):
        each one whose store record at its key is matched by its outputs on disk runs nothing; the others run, traced,
        into `<worktree>/TestResults/generated/<target>/`, and their output digest is recorded. `stable` says whether the
        working tree is still `tree` (a generation that ran while it changed records nothing). Raises buildgraph.BuildError
        naming the target and what stopped it."""
        return buildgraph.bring_up_to_date(self.repo, self.graph(), buildgraph.tree_entries(self.repo, tree), facets,
                                           self.store(), stable=stable)

    def output_digest(self, generation: buildgraph.Generation) -> str | None:
        """The digest of `generation`'s output directory NOW (None when it is not the declared outputs): what the
        gate compares with the digest it keyed the dependents on, after their hosts ran."""
        try:
            return buildgraph.output_digest(generation.directory, self.graph().generated()[generation.target])[0]
        except buildgraph.Unresolved:
            return None

    def store(self) -> keys.Store:
        """THE ONE STORE (DESIGN-pipeline.md 5.2), in the git common directory: every worktree's."""
        return keys.Store.for_repo(self.repo)

    def sample_rate(self) -> float:
        """The share of the carried cases a validation runs uncarried (`keys.SAMPLE_RATE`, DESIGN-pipeline.md 5.2)."""
        return keys.SAMPLE_RATE

    def changed_paths(self, a: str, b: str) -> tuple[str, ...]:
        """The paths that differ between two measured trees (`measured_tree`: git tree ids), through the git door;
        git.GitError when git no longer holds either."""
        return impact.diff_paths(self.repo, a, b)

    def head_reflog(self) -> list[tuple[str, int]] | None:
        """THIS WORKTREE'S HEAD REFLOG (`PassCarry.rederive`): (commit, Unix time HEAD moved to it), newest first;
        None when git cannot say. A linked worktree's HEAD reflog is its own."""
        try:
            text = git.run("log", "-g", "--date=unix", "--format=%H %gd", "HEAD", cwd=self.repo).stdout.strip()
        except (git.GitError, OSError):
            return None
        moves = []
        for line in text.splitlines():
            m = re.fullmatch(r"([0-9a-f]{40}) HEAD@\{(\d+)\}", line.strip())
            if m is None:
                return None
            moves.append((m.group(1), int(m.group(2))))
        return moves

    def head(self) -> str | None:
        try:
            return git.run("rev-parse", "HEAD", cwd=self.repo).stdout.strip()
        except (git.GitError, OSError):
            return None

    def head_tree(self) -> str | None:
        """The git tree id of HEAD's commit: what the working tree this gate measures must equal for the gate to attest
        the commit (None when git cannot say)."""
        try:
            return git.run("rev-parse", "HEAD^{tree}", cwd=self.repo).stdout.strip()
        except (git.GitError, OSError):
            return None

    def toolchain(self) -> HostTools:
        """This host's tools against the manifest the change's MERGED tree carries (`toolchain.expected`,
        scripts/toolchain.py; HostTools): origin/main's toolchain.env unless the change moves it. The merge group
        runs exactly that manifest's versions, so a gate under any other toolchain, or one it cannot read, measures
        something CI may not run."""
        try:
            want = toolchain.expected(self.repo)
        except (OSError, ValueError) as e:
            return HostTools("toolchain", f"the manifest the gate measures under cannot be read: {e}")
        found = toolchain.compare(want.manifest, "gate")
        if found.bad:
            return HostTools("toolchain", "; ".join(found.bad + found.unread), want)
        if found.unread:
            return HostTools("toolchain-unread", "; ".join(found.unread), want)
        return HostTools(None, toolchain.summary(want.manifest, "gate"), want)

    def measured_tree(self) -> str | None:
        """THE TREE A GATE MEASURES: the git tree id of the WORKING TREE — every tracked file as it is on
        disk, every untracked file git does not ignore, no ignored one — written through a private copy of the index,
        so the worktree's own index is never touched. A path coord.NEVER_WORK names is never work (the harness edits a
        TRACKED `.claude/settings.local.json` in every agent's worktree, and an agent may not commit it): it measures
        at HEAD's content whatever is on disk or staged, so a worktree whose only dirt is the harness's measures as its
        commit's own tree, the tree a GATE-PENDING report's HEAD is checked against (reports.Report.gate_state).
        None when git cannot say (then nothing is reused)."""
        try:
            index = Path(git.run("rev-parse", "--git-path", "index", cwd=self.repo).stdout.strip())
            index = index if index.is_absolute() else self.repo / index
            with tempfile.TemporaryDirectory(prefix="gate-tree-") as tmp:
                private = Path(tmp) / "index"
                if index.exists():
                    # copy2, never copyfile: the copy keeps the index file's own mtime, which is git's RACY-GIT
                    # reference. An entry whose mtime is not older than the index file's is re-read by content,
                    # because an edit in that same timestamp unit (one whole second for Git for Windows) keeps
                    # the size and the mtime the index cached. A fresh mtime on the copy would make such an entry look
                    # settled, and `add -A` would keep the cached blob for an edited file, so a same-second edit
                    # would measure as the unedited tree.
                    shutil.copy2(index, private)
                # bytes, never text: a text-mode pipe on Windows writes CRLF, and `update-index` then ignores the
                # path it was handed (`Ignoring path <path>\r`)
                private_index = dict(cwd=self.repo, env={**os.environ, "GIT_INDEX_FILE": str(private)}, text=False,
                                     check=False)
                never = list(NEVER_WORK)
                at_head = git.run("ls-tree", "-r", "-z", "HEAD", "--", *never, **private_index)   # NUL-ended ls-tree
                # lines are `update-index -z --index-info`'s own input form
                # every path, then the NEVER_WORK ones back to HEAD's: an exclusion pathspec on `add` naming an ignored
                # path (STATUS.md) is refused (`The following paths are ignored`), so none is passed to it
                if (at_head.returncode or git.run("add", "-A", "--", ".", **private_index).returncode
                        or git.run("rm", "--cached", "-r", "-q", "--ignore-unmatch", "--", *never,
                                   **private_index).returncode
                        or (at_head.stdout and git.run("update-index", "-z", "--index-info", input=at_head.stdout,
                                                       **private_index).returncode)):
                    return None
                tree = git.run("write-tree", **private_index)
                return (tree.stdout.decode("ascii", errors="replace").strip() or None) if tree.returncode == 0 else None
        except (git.GitError, OSError):
            return None

    def _captured(self, cmd: list[str], spawn: Spawn, live: "_Live | None" = None,
                  env: dict[str, str] | None = None) -> tuple[int | None, str, float]:
        """Run `cmd` under this interpreter to its end: (exit code, its output, seconds). With `live` — one `audits()`
        call's registry — the process is registered while it runs so the first RED can stop it; an
        exit code of None means STOPPED: it was stopped, or never started because the stop came first. `env`: the
        process's environment (an audit's traced one, `AuditCarry.env`), else this process's."""
        t = time.monotonic()
        if live is not None and live.stopping.is_set():
            return None, "", 0.0
        # ⛔ A FILE, NEVER A PIPE: a pipe an orphaned grandchild still holds blocks its reader forever
        with tempfile.TemporaryFile("w+", encoding="utf-8", errors="replace", newline="\n") as fh:
            with process_job.ProcessJob.start([sys.executable, *cmd], cwd=self.repo, stdout=fh, stderr=subprocess.STDOUT,
                                              **spawn(**({"env": env} if env is not None else {}))) as p:
                if live is not None:
                    live.add(p)
                try:
                    rc = p.wait()
                finally:
                    if live is not None:
                        live.discard(p)
            fh.seek(0)
            out = fh.read()
        if live is not None and p.pid in live.stopped:
            return None, out, time.monotonic() - t
        return rc, out, time.monotonic() - t

    def audit_commands(self, tooling: bool) -> tuple[tuple[str, list[str]], ...]:
        """The audits this gate runs: AUDITS, less the TOOLING_ONLY ones unless the change touches tooling (the first-red
        arm of the self-test plants its own)."""
        return tuple((name, cmd) for name, cmd in AUDITS if tooling or name not in TOOLING_ONLY)

    def audit_passes(self) -> Passes:
        """The audit family's results in the one store of this repository (`AuditCarry`)."""
        return Passes.for_repo(self.repo, family=AUDIT_FAMILY)

    def _audit_carry(self, scratch: Path, say: Callable[[str], None]) -> AuditCarry | None:
        """The audit family over this tree (`AuditCarry`), or None, said, when the tree or the store cannot be read:
        every audit then runs and records nothing."""
        try:
            return AuditCarry(self.audit_passes(), inputs.Tree.load(self.repo), this_platform(),
                              f"{self.repo} pid {os.getpid()}", scratch)
        except (OSError, subprocess.SubprocessError, ValueError) as e:
            say(f"build-local: the audits carry nothing in this run: the tree or the store cannot be read ({e})")
            return None

    def audit_prerequisites(self) -> tuple[tuple[str, list[str]], ...]:
        """What the audits need in the tree: AUDIT_PREREQUISITES (the self-test's arms plant their own)."""
        return AUDIT_PREREQUISITES

    def _prepared(self, spawn: Spawn, say: Callable[[str], None]) -> list[str]:
        """Run every prerequisite (`audit_prerequisites`, git's arguments) in order; the first that fails is its RED
        reason."""
        for name, cmd in self.audit_prerequisites():
            # through the git door's command line, a process of its own, so the slot's spawn options still apply
            p = subprocess.run([sys.executable, git.__file__, *cmd], cwd=self.repo, stdout=subprocess.PIPE,
                               stderr=subprocess.STDOUT, text=True, encoding="utf-8", errors="replace", **spawn())
            if p.returncode != 0:
                say(f"--- audit prerequisite {name} (git {' '.join(cmd)}) ---")
                for line in (p.stdout or "").rstrip().splitlines():
                    say(line)
                say(f"=== {name}: RED (exit {p.returncode}; no audit ran) ===")
                return [f"{name} RED"]
        return []

    def verdict_dir(self) -> list[str]:
        """The arguments that send a self-test run's verdict file into this gate's run directory
        (`self_test_verdicts`); none before the gate has one."""
        return ["--verdict-dir", str(self.self_test_verdicts)] if self.self_test_verdicts is not None else []

    def gate_form(self, name: str, cmd: list[str], change: tuple[str, str] | None, red_file: Path) -> list[str]:
        """An audit's command as THE GATE runs it: the self-tests reuse recorded PASSes (SELF_TESTS_REUSE), write
        their verdict file into the gate's run directory (`verdict_dir`) and say each red self-test the moment it ends
        in `red_file` (self_tests.py, THE RED FILE); a CHANGE_SCOPED audit reads only the `change` (base, measured
        tree) when the gate knows one, and a BASE_SCOPED one judges the committed change from its base."""
        if name == "SELF-TESTS":
            return [*cmd, SELF_TESTS_REUSE, *self.verdict_dir(), RED_FILE_OPTION, str(red_file)]
        if name in CHANGE_SCOPED and change is not None:
            return [*cmd, "--base", change[0], "--tree", change[1]]
        if name in BASE_SCOPED and change is not None:
            return [*cmd, "--base", change[0]]
        return cmd

    def audits(self, spawn: Spawn, say: Callable[[str], None], tooling: bool,
               change: tuple[str, str] | None, only: tuple[str, ...] | None = None,
               at_once: Callable[[RedAtOnce], None] | None = None) -> list[str]:
        """The audits (`audit_commands`), every one of them, CONCURRENTLY, once their prerequisites
        (`audit_prerequisites`, run first and in order) are ready, each in its gate form (`gate_form`: the self-tests
        reuse recorded PASSes and say each red self-test in a red file, a CHANGE_SCOPED audit reads only `change`, the
        (base, measured tree) pair or None). Each audit's whole output is printed as one block when it finishes, so no
        two interleave. Returns the RED reasons in AUDITS order; a hung self-test is `SELF-TESTS HANG`, never RED.
        ⛔ THE FIRST RED STOPS THE REST: the moment an audit ENDS red, the audits still running are stopped, process
        trees and all (`_Live.stop_all`), and reported STOPPED — never RED — so a red found in 23 s is the verdict in
        23 s and not after the slowest audit.
        ⛔ A RED SELF-TEST IS SAID AT ONCE: the self-tests' runner says each self-test that ends RED the moment it ends
        (self_tests.py, THE RED FILE), and `_RedListener` hands each to `at_once` (`RedAtOnce`: the reason `SELF-TESTS
        RED` and its line, `said_at_once`) while the runner runs on. That is no audit's end, so it stops no audit: the
        runner runs to its end, so its block names every red self-test and its verdict line is its own, and every other
        audit ends as it would have, by itself or stopped by an audit that ends red. A runner stopped so after it said a
        red has judged the tree: it is RED, never STOPPED, its block its output up to the stop, which reports each red it
        said (the runner says a red once its report is printed). A hung self-test is never said: the red file carries
        only REDs.
        `only`: THE NAMED AUDITS (gate.named_audits): exactly these of every audit (`audit_commands(True)`: a
        TOOLING_ONLY one runs when it is named), each to its own verdict: no red stops another, so each named audit
        judges the tree alone.
        ⛔ AN AUDIT WHOSE KEY CARRIES IS NOT RUN (`AuditCarry`; DESIGN-pipeline.md 5.2): its line `--- audit <NAME>:
        REUSED …` names the PASS it carries; every other audit of the family runs traced and records its result at its
        key; the first line of an audit that runs says why it runs."""
        if not_ready := self._prepared(spawn, say):
            return not_ready
        reds: dict[str, str] = {}
        live = _Live()
        listed = self.audit_commands(tooling) if only is None else [
            (name, cmd) for name, cmd in self.audit_commands(True) if name in only]

        def tell(red: Red) -> None:
            if at_once is not None:
                at_once(RedAtOnce("SELF-TESTS RED", said_at_once("SELF-TESTS", red)))
        with tempfile.TemporaryDirectory(prefix="self-test-reds-", ignore_cleanup_errors=True) as scratch:
            red_file = Path(scratch) / "reds.jsonl"
            commands = [(name, self.gate_form(name, cmd, change, red_file)) for name, cmd in listed]
            carry = self._audit_carry(Path(scratch), say)
            traced: dict[str, tuple[dict[str, str], Path]] = {}
            why: dict[str, str] = {}
            running = []
            for name, cmd in commands:
                if carry is not None and carry.keyed(name, cmd):
                    rec, why[name] = carry.lookup(name, cmd)
                    if rec is not None:
                        say(f"--- audit {name}: REUSED — the PASS of {rec.get('when', '?')} by {rec.get('by', '?')} "
                            f"carries at its key (DESIGN-pipeline.md 5.2) ---")
                        continue
                    traced[name] = carry.env(name)
                running.append((name, cmd))
            commands = running
            if carry is not None:
                ran = sorted(n for n in why if n in traced)
                say(f"build-local: audits: {len(listed) - len(running)} carried at their keys, {len(running)} run"
                    + (f"; why: {'; '.join(f'{n}: {why[n]}' for n in ran[:4])}{' …' if len(ran) > 4 else ''}"
                       if ran else ""))
            listener = (_RedListener(RedFile(red_file), tell) if any(name == "SELF-TESTS" for name, _ in commands)
                        else None)
            try:
                with concurrent.futures.ThreadPoolExecutor(max_workers=max(1, len(commands))) as pool:
                    futures = {pool.submit(self._captured, cmd, spawn, live,
                                           **({"env": traced[name][0]} if name in traced else {})): (name, cmd)
                               for name, cmd in commands}
                    for f in concurrent.futures.as_completed(futures):
                        name, cmd = futures[f]
                        rc, text, secs = f.result()
                        if name in traced and rc is not None and carry is not None:
                            unrecorded = carry.record(name, cmd, rc, traced[name][1], secs)
                            if unrecorded:
                                text = f"{text.rstrip()}\n(audit carry: {unrecorded})"
                        # every red the runner said is said before its block: the last ones are read now it has ended
                        said = listener.stop() if name == "SELF-TESTS" and listener is not None else []
                        if rc is None and not said:
                            say(f"--- audit {name}: STOPPED after {secs:.1f}s — another audit was already RED (kb/Work "
                                f"PB3061); the re-gate runs it ---")
                            continue
                        say(f"--- audit {name} ({secs:.1f}s) ---")
                        for line in text.rstrip().splitlines():
                            say(line)
                        if rc is None:   # stopped after it said a red: it judged the tree RED, and its output names it
                            say(f"{name}: STOPPED after {secs:.1f}s by another audit's RED, after it said {len(said)} red "
                                f"self-test(s), each reported above: it is RED, and the re-gate runs the self-tests it "
                                f"did not end")
                        elif killed_by_signal(rc) is not None:
                            say(killed_line(f"audit {name}", rc, secs))
                        if rc != 0:
                            state = "HANG" if name == "SELF-TESTS" and rc == SELF_TESTS_HANG_EXIT else "RED"
                            say(f"=== {name}: {state} (see above) ===")
                            reds[name] = f"{name} {state}"
                            if only is None and rc is not None:
                                self._stop_the_rest(live, name, state, say)
            finally:
                if listener is not None:
                    listener.close()
        return [reds[name] for name, _ in commands if name in reds]

    @staticmethod
    def _stop_the_rest(live: "_Live", name: str, state: str, say: Callable[[str], None]) -> None:
        """Stop the audits still running after `name` went `state`, and say so. A tree that SURVIVES its kill (`_Live.stop_all`
        raises OSError) is reported as a line of its own and the gate goes on: the audit that was RED is already in the verdict, and
        the exception must not replace it with `AUDITS FAILED` and a log that never names the red audit (kb/Work PB6856)."""
        try:
            stopped = live.stop_all()
        except OSError as survived:
            say(f"=== {name} is {state}: stopping the audits still running FAILED: {survived} (kb/Work PB6856); the gate goes on to its verdict ===")
            return
        if stopped:
            say(f"=== {name} is {state}: {stopped} audit(s) still running stopped, process trees and all "
                f"(kb/Work PB3061) ===")

    def built_self_tests(self, spawn: Spawn) -> tuple[list[str], list[str]]:
        """The self-tests that read the built assemblies (BUILT_SELF_TESTS), after the build. Returns (the RED reasons,
        the output lines): the gate prints them when it joins this, so they never interleave with a leg's report."""
        rc, text, secs = self._captured([*BUILT_SELF_TESTS, *self.verdict_dir()], spawn)
        lines = [f"--- post-build self-tests ({secs:.1f}s) ---", *text.rstrip().splitlines()]
        if killed_by_signal(rc) is not None:   # a step terminated from outside is named, and the gate goes on to its verdict
            lines.append(killed_line("POST-BUILD SELF-TESTS", rc, secs))
        return ([] if rc == 0 else ["POST-BUILD SELF-TESTS RED"]), lines

    def fetch_corpus(self, spawn: Spawn, say: Callable[[str], None]) -> list[str]:
        """The GnuCOBOL corpus when the worktree lacks it — THE one rule, scripts/external_corpus.py, which battery.sh and every other caller apply too. Returns the RED reason, if any."""
        return external_corpus.ensure(self.repo, say,
                                      lambda cmd, cwd: subprocess.run(cmd, cwd=cwd, **spawn()).returncode)

    def build(self, spawn: Spawn) -> bool:
        """The gate's build: the solution FILTER GATE_BUILD, every project of WiseOwl.Cobol.sln but the
        Benchmarks project, which no gated target reads (about 10 s of every gate's build)."""
        return subprocess.run(["dotnet", "build", GATE_BUILD, "-v", "quiet"], cwd=self.repo,
                              **spawn()).returncode == 0

    def settle(self, spawn: Spawn, settlers: Sequence[settle.Settler], say: Callable[[str], None],
               may_commit: Callable[[], str | None]) -> settle.Settled:
        """THE BUILT SETTLERS over this worktree's build (`settle.run`; DESIGN-landing-pipeline.md section 5.3): each command
        in the slot (`spawn`) under the environment every test host starts from (`product_clear_env`, so no operator
        variable, such as the edges what-if, reaches it) with its own variables added; `may_commit` is asked before their
        one commit. SettleError when the worktree is none a settler may commit in, when a path outside a settler's files
        changes while it runs, or when a put-back fails (`settle.run`)."""
        return settle.run(self.repo, settlers=settlers, say=say, spawn=spawn, may_commit=may_commit,
                          env={**product_clear_env(), "DOTNET_CLI_UI_LANGUAGE": "en"}, timeout_s=SETTLE_TIMEOUT_S)

    def suite_cases(self, base: str | None, tree: str | None, run: Path, handed: dict[str, str], spawn: Spawn,
                    say: Callable[[str], None]) -> tuple[bool, str]:
        """THE SUITE LANE's test (lane_classification.suite_lane): every case of a case folder the change adds a file to
        (`lane_classification.suite_case_folders`) run as the merge group runs it, by the Conformance target's in-process
        suite rows (ConformanceSuiteTests over the generator's `wiseowl` manifest, portable or not, judged with no
        baseline): the target built, its rows of those cases listed (`suite_rows`) and run by its own host (`run_host`)
        through the one retry channel (ONLY_CASES), handed the suite this gate generated (`handed`). (passed, the line that
        says what ran); the host's trx and log are `<run>/<SUITE_RUN>.trx` and `.log`."""
        if not base or not tree or not handed:
            return False, "no base, no measured tree or no generated suite: the changed cases cannot be named or run"
        folders = lane_classification.suite_case_folders(lane_classification.changed_status(self.repo, base, tree))
        ids = suite_case_ids(self.repo, folders)
        if not ids:
            return False, f"none of the {len(folders)} case folder(s) the change adds files to holds a case with an id"
        project = self.repo / GATED_ASSEMBLIES[SUITE_ASSEMBLY]
        if subprocess.run(["dotnet", "build", str(project), "-v", "quiet"], cwd=self.repo, **spawn()).returncode != 0:
            return False, f"{GATED_ASSEMBLIES[SUITE_ASSEMBLY]} did not build"
        try:
            listed, _ = self.listing(SUITE_ASSEMBLY, spawn, handed)
        except (PopulationError, OSError, subprocess.SubprocessError) as e:
            return False, f"the {SUITE_ASSEMBLY} population could not be listed ({e})"
        rows, missing = suite_rows(listed, ids)
        if missing:
            return False, (f"{len(missing)} changed case(s) have no {SUITE_ASSEMBLY} suite row ({', '.join(missing[:3])}): "
                           "the generated suite does not hold them")
        only = run / f"only-{SUITE_RUN}.txt"
        only.write_text("".join(f"{n}\n" for n in rows), encoding="utf-8", newline="\n")
        rc = self.run_host(SUITE_ASSEMBLY, run, host_env(None, run / f"{SUITE_RUN}.observations.log", only, handed),
                           spawn, SUITE_RUN, say)
        trx = run / f"{SUITE_RUN}.trx"
        try:
            failed = sorted(red_cases([trx])) if trx.is_file() else []
            passed = passed_cases([trx]) if trx.is_file() else Counter()
        except UnreadableTrx as e:
            return False, f"the {len(ids)} changed case(s) ran, and their results are unreadable ({e})"
        _, unpassed = suite_rows(passed, ids)
        said = (f"the {len(ids)} case(s) of {len(folders)} changed case folder(s) ran as {len(rows)} {SUITE_ASSEMBLY} "
                f"suite row(s): {sum(passed.values())} passed, {len(failed)} failed")
        if failed:
            return False, f"{said} ({', '.join(failed[:3])}{' and more' if len(failed) > 3 else ''})"
        if rc != 0 or not trx.is_file() or unpassed:
            return False, (f"{said}; the host exited {rc}" + ("" if trx.is_file() else ", with no trx")
                           + (f", and {len(unpassed)} case(s) passed no row ({', '.join(unpassed[:3])})" if unpassed else ""))
        return True, said

    def listing(self, asm: str, spawn: Spawn, handed: dict[str, str] | None = None) -> tuple[Counter, str]:
        """`asm`'s population (`--list-tests`), its discovery handed the generated outputs its host is handed (`handed`,
        `Generations.handed`), so the listing and the run read one suite."""
        return list_population(self.repo / GATED_ASSEMBLIES[asm], cwd=self.repo, handed=handed, built=self.test_dll(asm), **spawn())

    def fetch_bounce_results(self) -> str:
        """The failed merge-group run's test results of this branch's open pull request, into
        `CI_BOUNCE_RESULTS` (`queue_facts.fetch_bounce_results`, the one GitHub reader); the line it returns says what
        the directory holds. A detached HEAD asks nothing. Never raises: it only orders the run (`Legs.first`)."""
        try:
            branch = git.run("rev-parse", "--abbrev-ref", "HEAD", cwd=self.repo).stdout.strip()
        except (OSError, git.GitError):
            branch = ""
        if not branch or branch == "HEAD":
            return "build-local: ci bounce: none (no branch is checked out)"
        return "build-local: " + queue_facts.fetch_bounce_results(branch, self.repo / CI_BOUNCE_RESULTS, self.gh).line

    def preflight(self) -> dict[str, tuple[str, ...]]:
        """THE GATE'S PREFLIGHT (scripts/build_targets.json, `buildgraph.Graph.preflight`): each test
        assembly's declared classes, by assembly."""
        return self.graph().preflight()

    def tracked_files(self, run: Path) -> Path:
        """THE TRACKED-FILE LIST, ONCE PER GATE (DESIGN-landing-pipeline.md section 3.3): `git ls-files -z` at the repository root, run here, in
        the gate's own process before any test host starts, its bytes written to `<run>/tracked-files.z`; every host is
        handed the path (TRACKED_FILES). Raises OSError when git fails: a gate that cannot list its tree has a broken
        checkout to report, never a partial list to hand down."""
        listed = git.run("ls-files", "-z", cwd=self.repo, text=False, check=False)
        if listed.returncode != 0:
            raise OSError(f"`git ls-files -z` in {self.repo} exited {listed.returncode}: "
                          f"{listed.stderr.decode('utf-8', 'replace').strip()}")
        path = run / TRACKED_FILES_NAME
        path.write_bytes(listed.stdout)
        return path

    def exclusive(self) -> tuple[str, ...]:
        """THE EXCLUSIVE STAGE (scripts/build_targets.json `"stage": "exclusive"`, `buildgraph.Graph.exclusive`;
        DESIGN-landing-pipeline.md section 3.2): the assemblies whose tests start a build, each run alone after the solution build."""
        return self.graph().exclusive()

    def test_dll(self, asm: str) -> Path:
        """`asm`'s BUILT test assembly, the one thing every gate host starts on: `dotnet test <dll>` runs
        vstest on the assembly with no MSBuild evaluation of the project, which `dotnet test <project> --no-build` repeats at
        each of an assembly's up to three starts (listing, preflight, population)."""
        return self.test_output_dir(asm) / f"{(self.repo / GATED_ASSEMBLIES[asm]).name}.dll"

    def run_host(self, asm: str, run: Path, env: dict[str, str], spawn: Spawn, name: str,
                 say: Callable[[str], None]) -> int:
        """One assembly's host: `dotnet test <built dll>` with a trx logger, its trx and its whole output in `run` (the run
        directory, `TestResults/build-local/<run>`, gate_runs.RUN_ROOT), `<name>.trx` and `<name>.log`, `name` being the
        assembly's own for its population host and `preflight-<asm>` for its preflight host, under the
        hang watchdog (`watched`)."""
        cmd = ["dotnet", "test", str(self.test_dll(asm)), "--results-directory", str(run), "--logger", f"trx;LogFileName={name}.trx"]
        return self.watched(cmd, asm, run, env, spawn, name, say)

    def watched(self, cmd: list[str], asm: str, run: Path, env: dict[str, str], spawn: Spawn, name: str,
                say: Callable[[str], None]) -> int:
        """Run the test host `cmd`, its output in `<run>/<name>.log`, and answer its exit code. The host is registered in
        `hosts_live` while it runs as the root of a ProcessJob, so `stop_hosts` ends its whole tree, orphans included;
       a host that starts after the stop is killed at once and exits non-zero.
        ⛔ THE HANG WATCHDOG (scripts/gate_watchdog.py) waits on it: a tree idle over its assembly's window
        (`hang_window`) has its stacks sampled into `<run>/<name>.hang-stacks.txt` (`sample_stacks`), is recorded in `hangs`
        with the tests and code its stacks name, and is killed; its exit code is then the kill's. A window the weights cannot
        give leaves the host unwatched, said."""
        try:
            window = self.hang_window(asm)
        except ValueError as e:
            window = None
            say(f"build-local: ⚠ {name}: no hang window ({e}); this host is not watched (kb/Work PB6487)")
        progress = [run / f"{name}.log", run / f"{name}.trx"] + (
            [Path(env["WISEOWL_COBOL_HARNESS_LOG"])] if env.get("WISEOWL_COBOL_HARNESS_LOG") else [])
        with open(run / f"{name}.log", "wb") as fh:
            with process_job.ProcessJob.start(cmd, cwd=self.repo, stdout=fh, stderr=subprocess.STDOUT,
                                              **spawn(env=env)) as p:
                self.hosts_live.add(p)
                try:
                    if window is None:
                        return p.wait()
                    dog = gate_watchdog.Watchdog(window, poll_s=self.watchdog_poll_s())
                    rc = dog.wait(p.popen.poll, p.cpu_seconds, progress, say)
                    if rc is not None:
                        return rc
                    hang = gate_watchdog.Hang(name, window.seconds, window.why, dog.idle_s, dog.cpu_s, p.alive())
                    stacks = run / f"{name}.hang-stacks.txt"
                    text, hang.sampled = self.sample_stacks(hang.pids, stacks)
                    hang.stacks = stacks.name if stacks.is_file() else ""
                    hang.tests, hang.modules = gate_watchdog.named_tests(text), gate_watchdog.stack_modules(text)
                    hang.paths = gate_watchdog.module_paths(hang.modules, self.repo)
                    self.hangs[name] = hang
                    say(f"build-local: ⛔ {hang.said()}; its tree is killed (kb/Work PB6487)")
                    p.kill()
                    return p.wait()
                finally:
                    self.hosts_live.discard(p)
                    self._note_cpu(name, p)

    def _note_cpu(self, name: str, p: process_job.ProcessJob) -> None:
        """Keep the CPU seconds `p`'s tree used, when the platform can say."""
        if (used := p.cpu_seconds()) is not None:
            self.cpu[name] = round(used, 1)

    def hang_window(self, asm: str) -> gate_watchdog.Window:
        """The idle window of `asm`'s host, from the committed weights (`gate_watchdog.window_for`)."""
        return gate_watchdog.window_for(asm, self.repo / WEIGHTS)

    def watchdog_poll_s(self) -> float:
        """How often the watchdog reads a host (the self-test's planted host polls faster)."""
        return gate_watchdog.POLL_S

    def sample_stacks(self, pids: list[int], out: Path) -> tuple[str, str]:
        """Each pid's managed stacks (`dotnet-stack report -p <pid>`), written to `out`: (the stacks found, "" or why there
        are none). A member that is no .NET process answers an error, kept in the file beside the others; a sample that
        does not end in STACK_SAMPLE_S is stopped and named, since the tree is killed whatever it shows."""
        tool = shutil.which(STACK_TOOL)
        if tool is None:
            return "", f"{STACK_TOOL} is not on PATH (`dotnet tool install -g {STACK_TOOL}`)"
        parts: list[str] = []
        for pid in pids:
            with tempfile.TemporaryFile("w+", encoding="utf-8", errors="replace", newline="\n") as fh:
                try:
                    with process_job.ProcessJob.start([tool, "report", "-p", str(pid)], stdout=fh,
                                                      stderr=subprocess.STDOUT) as sample:
                        try:
                            sample.wait(STACK_SAMPLE_S)
                        except subprocess.TimeoutExpired:
                            parts.append(f"=== pid {pid}: {STACK_TOOL} did not answer in {STACK_SAMPLE_S} s ===")
                            continue
                except OSError as e:   # the sample could not start or be stopped: said in the file, the hang still stands
                    parts.append(f"=== pid {pid}: {STACK_TOOL} failed ({type(e).__name__}: {e}) ===")
                    continue
                fh.seek(0)
                parts.append(f"=== pid {pid} ===\n{fh.read()}")
        text = "\n".join(parts)
        out.write_text(text, encoding="utf-8", newline="\n")
        return text, "" if "Thread (" in text else f"{STACK_TOOL} found no managed thread in pids {pids}"


#: ⛔ THE TRACKED-FILE LIST HANDED TO EVERY TEST HOST (DESIGN-landing-pipeline.md section 3.3): the path of
#: the run's `git ls-files -z` output, written once by the gate before any host starts (`Host.tracked_files`).
#: tests/_shared/TrackedTree.cs reads it instead of starting its own `git ls-files` in every host's loaded minutes.
TRACKED_FILES = "WISEOWL_COBOL_TRACKED_FILES"
#: Its file in the run directory.
TRACKED_FILES_NAME = "tracked-files.z"


def host_env(first: Path | None, observations: Path, only: Path | None = None,
             handed: dict[str, str] | None = None, tracked: Path | None = None) -> dict[str, str]:
    """⛔ THE ONLY PLACE A TEST HOST'S ENVIRONMENT IS MADE (DESIGN-test-build-ci.md §3.14.3): the scrubbed environment — no stray
    WISEOWL_COBOL_GATE_*, WISEOWL_COBOL_SHARD, VSTest* or RunSettingsFilePath, so nothing can narrow the run — in English,
    with the one ordering channel (FIRST_CLASSES) when this gate has classes to run first, and the one retry channel
    (ONLY_CASES) when this host runs only the cases an earlier run of the tree did not pass. `handed`: each generated
    target the host's target depends on, its variable naming the output directory the gate generated and keyed the target
    on (kb/Work PB5231; `Generations.handed`), so the host runs exactly that suite. The test harness's observation
    log (every retry and non-observation of a child process, tests/_shared/ProcessObserver.cs) goes to `observations`
    in the run directory, one per host, so a non-observation is read beside the host's own log instead of in one temp
    file every gate on the host appends to. `tracked`: the run's tracked-file list (TRACKED_FILES), when the gate wrote
    one."""
    order = {FIRST_CLASSES: str(first)} if first is not None else {}
    retry = {ONLY_CASES: str(only)} if only is not None else {}
    listed = {TRACKED_FILES: str(tracked)} if tracked is not None else {}
    return {**product_clear_env(), "DOTNET_CLI_UI_LANGUAGE": "en", **order, **retry, **(handed or {}), **listed,
            "WISEOWL_COBOL_HARNESS_LOG": str(observations)}


#: THE PRODUCT'S OWN ENVIRONMENT VARIABLES: what the compiler, the runtime and the CLI read
#: (WISEOWL_COBOL_SORT_MEMORY, _KEYCHECK, _CLOCK, WISEOWL_COBOL_COLLATION_DIR, WISEOWL_COBOL_CLDR_DIR, …, and the compiled-program cache's
#: switch). A test that needs one sets it itself; the operator's shell never reaches a test host or the capture.
PRODUCT_PREFIXES = ("COBOL", "WISEOWL_COBOL_")


def product_clear_env() -> dict[str, str]:
    """THE ONE ENVIRONMENT every test host and the program differential's capture start from: the
    scrubbed environment (`scrubbed_env`) less every product variable (PRODUCT_PREFIXES), so a pass, whole or per case,
    never stands for a run under an environment its key does not name. The gate adds its own channels after it."""
    return {k: v for k, v in scrubbed_env().items() if not k.upper().startswith(PRODUCT_PREFIXES)}

