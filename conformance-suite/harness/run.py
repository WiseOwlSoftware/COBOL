#!/usr/bin/env python3
"""run.py — the conformance-suite harness: runs the generator's per-edition suites against a compiler through its
adapter, and reports a verdict per test (DESIGN-conformance-suite.md §5).

    python conformance-suite/harness/run.py --compiler wiseowl --set cobol=<path to cobol>
    python conformance-suite/harness/run.py --compiler gnucobol [--editions 85,2014] [--test ID ...] [--jobs N]
        [--hang-guard SECONDS] [--out DIR] [--keep] [--record-baseline]
    python conformance-suite/harness/run.py --compiler <name> --adapters <dir>   # the adapter (and its hook) from <dir>
    python conformance-suite/harness/run.py --compiler gnucobol --population --editions 2002   # every test judged there
    python conformance-suite/harness/run.py --self-test

It executes `suites/<edition>/manifest.json`, which `generate.py` writes (run it first); it never reads a test's
header (§10: one reader of the headers). The compiler is described by `adapters/<compiler>.json`, what it claims by
the profile the adapter names, and its recorded verdicts by `baselines/<compiler>/`, one file per test and edition
(their formats: `config.py`).

EACH TEST runs in its own fresh working directory, holding its source (under a name the harness chooses, within the
adapter's name limit) and its declared files, with stdin closed (end of file) unless the test declares its standard
input (`stdin`, §3.1: the program's run is fed that file) and the hang guard on every process; the directory is removed
afterwards unless `--keep`. Tests run in parallel without sharing a file. A test that declares an output file
(`output-file`, §3.1) is also judged on that file in its directory once the process has ended, and one that declares how
its run unit ends (`termination`, §3.2) on the exit status, read as the adapter says.

THE VERDICTS (§5):
  PASS            an accepted test compiled, ran, and its standard output (normalized: line ends to LF, trailing
                  spaces of each line and trailing empty lines dropped, exactly CutRunner.Normalize) agrees with the
                  expected output for the profile's Annex A.1 values (`difference`, §3.3); a flagged test's control compiled and, with the
                  warning mechanism invoked (the adapter's `flag` command, ISO 4.2.2), a diagnostic was reported at
                  its marked line (at one of them, where the test marks the entries that disagree) of a severity or code that the
                  control does not draw at the place it marks.
  FAIL            the output differs; an accepted test did not translate or did not run; a flagged test's control
                  compiled, and no diagnostic was reported at the marked line nor any elsewhere that the control does not
                  draw, or the control draws at the place it marks all that the test draws there. Whether a flagged
                  program also translates is not judged, and neither is a program's exit status (it is not standard, §3.2).
  UNLOCATED       (decision 9) the compiler diagnoses the program, and only away from every marked line: a diagnostic
                  that the control, under the same mechanism, does not draw (of a severity or code it draws fewer of, in
                  the source or a file beside it), or a refusal of the program, its control translated, in words that name
                  no line. No pass and no FAIL: nothing says the diagnostic is of the violation, so its exact text is kept
                  (`diagnostics` in the results). A flagged test only: a test flagged where it is accepted (kind `directive`)
                  FAILs, since a compiler that ignores the directive must fail whatever else it reports (§3.2).
  NOT APPLICABLE  the profile lacks the edition, a module or element the test requires, or the test uses a word the
                  profile reserves beyond the standard (ISO 4.2.10); or the flagged test's control did not compile,
                  so the compiler lacks what the test needs and a diagnostic would prove nothing.
  NO VERDICT      the compiler crashed (a signal, an exit code the adapter declares a crash, or its own report of one
                  whatever status it exits with), a process exceeded
                  the hang guard (a generous limit, never a time expectation) or a size guard (OUTPUT_LIMIT on each
                  output stream, FILE_LIMIT on the files under the test's working directory, MEMORY_LIMIT on the memory
                  the process and its children hold), or the harness could
                  not run the test.

RESULTS go to `--out` (default `conformance-suite/results/<compiler>/`, git-ignored): `results.json` (every verdict
with its reason, an UNLOCATED one with its diagnostics; totals per edition and per clause; the CHANGES) and `junit.xml`
(FAIL and UNLOCATED a failure, NO VERDICT an error, NOT APPLICABLE skipped).

THE CHANGES (§5) compare the run with `baselines/<compiler>/`: a regression (a recorded PASS that this run does
not PASS), a new FAIL, UNLOCATED or NO VERDICT, any other change of verdict, an improvement, and a recorded test that did
not run. The run is RED when a verdict differs from its recorded one (or has none) and is FAIL, UNLOCATED or NO VERDICT, or
was a recorded PASS; so a second compiler's known failures are a regression net, never a permanently red leg, and a
compiler with no baseline is RED on every FAIL and UNLOCATED. `--record-baseline` writes the run's verdicts as the baseline: a
whole run (never one narrowed by `--test`) replaces it, and an `--editions` run replaces the record of each edition it
ran and keeps every other edition's.

Exit status: 0 GREEN (or a baseline recorded), 1 RED, 2 a usage or configuration error.
Standard library only (§5), with this repository's scripts/standard_streams.py and scripts/child_slots.py (the host-wide child
budget, kb/Work PB6807): Windows, Linux and z/OS.
"""
from __future__ import annotations

import argparse
import base64
import contextlib
import dataclasses
import io
import json
import queue
import os
import re
import shutil
import subprocess
import threading
import sys
import tempfile
import time
import xml.etree.ElementTree as ET
from collections import Counter
from concurrent.futures import ThreadPoolExecutor
from dataclasses import dataclass, field
from pathlib import Path, PurePosixPath
from typing import Any, NamedTuple

HARNESS = Path(__file__).resolve().parent
SUITE = HARNESS.parent
sys.path.insert(0, str(HARNESS))

import requires  # noqa: E402  (this directory's: the two comparisons a manifest entry names)
import config  # noqa: E402  (this directory's: the adapter, profile and baseline formats)
import implementor_names  # noqa: E402  (this directory's: the placeholders of the names only the implementor gives)
import process_memory  # noqa: E402  (this directory's: what a process and its children hold, for MEMORY_LIMIT)
from config import FAIL, NO_VERDICT, NOT_APPLICABLE, PASS, UNLOCATED, VERDICTS, Step, StepContext  # noqa: E402
sys.path.append(str(Path(__file__).resolve().parents[2] / "scripts"))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402
import child_slots as slots  # noqa: E402  (scripts/: the host-wide child budget, kb/Work PB6807)
import toolchain  # noqa: E402  (scripts/: where a build releases the compiler)

VERDICT = "=== CONFORMANCE RUN: "
#: The default hang guard per process, in seconds: generous, a guard against a hang and never a time expectation.
HANG_GUARD = 600
#: The most standard output (and, apart, standard error) of one process the harness keeps: a runaway program is ended there.
OUTPUT_LIMIT = 64 * 1024 * 1024
#: The most file data the files under one test's working directory may hold while a process of it runs: a process that
#: writes more (a compiler whose preprocessor runs away, a program that writes without end) is ended there, so a runaway
#: never fills a disk. Its temporary files count: the process's temporary directory is one inside the working directory
#: (`TEMPORARY_VARIABLES`). Generous: no test of the suite comes within a hundredth of it.
FILE_LIMIT = 1024 * 1024 * 1024
#: The most memory one process of a test and the processes it starts may hold together: a compiler or a program that
#: allocates without end is ended there, so it never takes the machine's memory (two runaway compiles held 46 GiB within
#: their 600 s). Generous: no test of the suite comes within a tenth of it.
MEMORY_LIMIT = 4 * 1024 * 1024 * 1024
#: How often the file and memory guards measure a running process, in seconds.
WATCH_INTERVAL = 0.25
#: The variables that name a process's directory for temporary files (POSIX TMPDIR; Windows TMP and TEMP): every process
#: of a test, a compile worker's request among them, gets `.tmp` inside the test's working directory
#: (`temporary_environment`), which the file guard measures and the run removes with the working directory.
TEMPORARY_VARIABLES = ("TMPDIR", "TMP", "TEMP")
#: The verdicts a test must not newly reach (with no recorded verdict, or a different one).
BAD = (FAIL, UNLOCATED, NO_VERDICT)


def normalize(text: str) -> str:
    """CutRunner.Normalize (tests/WiseOwl.Cobol.Tests.Conformance/CompilerUnderTest.cs), the same rule: the host's newline
    (CR LF, or LF) ends a line, each line's trailing spaces are dropped, trailing LFs are dropped. A lone CR, a form feed,
    NEL, LS and PS are what the program printed and stay (kb/Work PB5460)."""
    return "\n".join(line.rstrip(" ") for line in text.replace("\r\n", "\n").split("\n")).rstrip("\n")


#: What ends a run of printed characters on a terminal: a control sequence (ISO/IEC 6429: ESC [ ... final byte, ESC ] ... BEL or
#: ESC \\, ESC with its intermediate and final bytes) or a control character.
TERMINAL_CONTROL = re.compile(r"\x1b\[[0-?]*[ -/]*[@-~]|\x1b\][^\x07\x1b]*(?:\x07|\x1b\\)|\x1b[ -/]*[0-~]|[\x00-\x1f\x7f]")


def difference(expected: str, actual: str, expected_path: str, comparison: str = requires.EXACT, what: str = "the output") -> str | None:
    """How a normalized output fails the expected one, or None where it holds: the one comparison of the runner, the same as
    ConformanceSuiteRunner.Difference (tests/WiseOwl.Cobol.Tests.Conformance/), both held to normalization-fixture.json.
    `comparison` is the manifest entry's (`requires.comparison`): EXACT, the two texts are equal; RESULT_LINES, each line of
    the expected output that is not blank is found, in the order of the file, as a whole run of printed characters between two
    controls of the terminal, the spaces at its two ends apart (kb/Work PB9019)."""
    want, got = expected.split("\n"), actual.split("\n")
    if comparison == requires.RESULT_LINES:
        runs = iter([run.strip(" ") for run in TERMINAL_CONTROL.split(actual)])
        numbered = [(i, line) for i, line in enumerate(want) if line.strip(" ")]
        if not numbered:
            return f"{expected_path} holds no result line, so {what} cannot be judged"
        for i, line in numbered:
            if line.strip(" ") not in runs:   # `in` consumes the iterator up to the line found: the next is looked for after it
                return f"{what} does not hold line {i + 1} of {expected_path} in its place: {line[:160]!r}"
        return None
    for i in range(max(len(want), len(got))):
        w = want[i] if i < len(want) else "<end of output>"
        g = got[i] if i < len(got) else "<end of output>"
        if w != g:
            return f"{what} differs from {expected_path} at line {i + 1}: expected {w[:160]!r}, got {g[:160]!r}"
    return None


# ── one process ─────────────────────────────────────────────────────────────────────────────────────────────────────

def _drain(stream, into: bytearray, cap: int, over: threading.Event, kill) -> None:
    """Read `stream` to its end into `into`; past `cap` bytes stop keeping them, say so and end the process."""
    while chunk := stream.read(65536):
        if len(into) + len(chunk) > cap:
            over.set()
            kill()
            return
        into += chunk


def _tree_size(root: Path) -> int:
    """The bytes the regular files under `root` hold (a file that goes while it is read counts as empty). Each file is
    asked its size itself (os.stat): a directory listing's size of a file still being written is stale on Windows, where
    NTFS updates it only when the file is closed."""
    total = 0
    stack = [root]
    while stack:
        try:
            with os.scandir(stack.pop()) as entries:
                for entry in entries:
                    try:
                        if entry.is_dir(follow_symlinks=False):
                            stack.append(Path(entry.path))
                        elif entry.is_file(follow_symlinks=False):
                            total += os.stat(entry.path, follow_symlinks=False).st_size
                    except OSError:
                        pass
        except OSError:
            pass
    return total


def temporary_environment(work: Path) -> dict[str, str]:
    """The variables that put a process's temporary files in `.tmp` inside its test's working directory `work` (created
    here), where the file guard measures them: a compiler that writes a runaway temporary file is ended before it fills
    a disk, and the run's removal of `work` takes the file with it."""
    temporary = work / ".tmp"
    temporary.mkdir(parents=True, exist_ok=True)
    return {name: str(temporary) for name in TEMPORARY_VARIABLES}


def _watch(proc: subprocess.Popen, work: Path, memory: process_memory.Gauge, filled: threading.Event,
           outgrew: threading.Event, kill) -> None:
    """While `proc` runs, end it (`kill`) once the files under `work` hold more than FILE_LIMIT bytes, or it and its
    children more than MEMORY_LIMIT bytes of memory, and say which (`filled`, `outgrew`)."""
    while proc.poll() is None:
        if _tree_size(work) > FILE_LIMIT:
            filled.set()
        elif memory.used() > MEMORY_LIMIT:
            outgrew.set()
            memory.end()
        else:
            time.sleep(WATCH_INTERVAL)
            continue
        kill()
        return


def _kill_tree(proc: subprocess.Popen) -> None:
    """End `proc` and, on POSIX, every process it started (it leads a session of its own, `execute`): a compiler driver's
    preprocessor or C compiler child is ended with it."""
    try:
        if os.name == "posix":
            os.killpg(proc.pid, 9)
        else:
            proc.kill()
    except OSError:
        pass


def _feed(stream, data: bytes) -> None:
    """Write `data` to a process's standard input and close it; a program that ends (or is ended by the hang guard) or
    closes its input before reading it all breaks the pipe, which ends the write."""
    try:
        stream.write(data)
        stream.close()
    except OSError:
        pass


_child_slots: slots.ChildSlots | None = None
_child_slots_guard = threading.Lock()


def child_slots() -> slots.ChildSlots:
    """THE HOST-WIDE CHILD BUDGET this process draws from (kb/Work PB6807), made once: `--jobs` bounds this run's threads, the
    pool bounds every child process of every run and test host on the machine."""
    global _child_slots
    with _child_slots_guard:
        if _child_slots is None:
            _child_slots = slots.ChildSlots.from_environment()
        return _child_slots


def execute(argv: tuple[str, ...], work: Path, environment: dict[str, str], timeout: float,
            stdin: bytes | None = None) -> Step:
    """Run one process in `work` under the hang guard, with `stdin` as its standard input (a test's declared input, §3.1),
    or, with none, standard input closed (end of file). Each of its two output streams is kept up to OUTPUT_LIMIT
    bytes: a program that prints without end (a runaway loop of the compiler under test) is ended there and reported
    as `overflowed`, because its output would otherwise fill this process's memory long before the hang guard fires.
    The files under `work`, its temporary directory among them (`temporary_environment`, which the caller puts in
    `environment`), may hold FILE_LIMIT bytes: a process that writes more is ended there and reported as `filled`,
    because a runaway writes a disk full long before the hang guard fires (a GnuCOBOL preprocessor loop wrote about
    100 GB in its 600 s). The process and its children may hold MEMORY_LIMIT bytes of memory (`process_memory`): one
    that holds more is ended and reported as `outgrew`.

    ⛔ The process holds ONE slot of the host-wide child budget for its life (`child_slots`, kb/Work PB6807), and its hang guard
    starts when it holds the slot: a wait for a slot is never charged to the program, so one program's hang costs another
    program nothing. Only this leaf holds a slot; the run itself holds none, or the runs would starve their own children."""
    with child_slots().acquire(f"run.py {Path(argv[0]).name} (pid {os.getpid()})"):
        return _execute_holding_slot(argv, work, environment, timeout, stdin)


def _execute_holding_slot(argv: tuple[str, ...], work: Path, environment: dict[str, str], timeout: float,
                          stdin: bytes | None) -> Step:
    try:
        proc = subprocess.Popen(list(argv), cwd=work, env=environment, stdout=subprocess.PIPE, stderr=subprocess.PIPE,
                                stdin=subprocess.DEVNULL if stdin is None else subprocess.PIPE,
                                start_new_session=os.name == "posix")
    except OSError as e:
        return Step(None, error=f"{argv[0]}: {e.strerror or e}")
    out, err = bytearray(), bytearray()
    over, filled, outgrew = threading.Event(), threading.Event(), threading.Event()
    memory = process_memory.Gauge(proc)

    def kill() -> None:
        _kill_tree(proc)

    pumps = [threading.Thread(target=_drain, args=(proc.stdout, out, OUTPUT_LIMIT, over, kill), daemon=True),
             threading.Thread(target=_drain, args=(proc.stderr, err, OUTPUT_LIMIT, over, kill), daemon=True),
             threading.Thread(target=_watch, args=(proc, work, memory, filled, outgrew, kill), daemon=True)]
    if stdin is not None:
        # Fed from a thread of its own, as the output is drained: a program that never reads an input larger than the
        # pipe's buffer would block a write on this thread before the hang guard below is reached (kb/Work PB6562 R1-2).
        pumps.append(threading.Thread(target=_feed, args=(proc.stdin, stdin), daemon=True))
    for r in pumps:
        r.start()
    timed_out = False
    try:
        proc.wait(timeout=timeout)
    except subprocess.TimeoutExpired:
        timed_out = True
        kill()
        proc.wait()
    for r in pumps:
        r.join()
    memory.close()
    if outgrew.is_set():
        return Step(None, bytes(out), bytes(err), outgrew=True)
    if filled.is_set():
        return Step(None, bytes(out), bytes(err), filled=True)
    if over.is_set():
        return Step(None, bytes(out), bytes(err), overflowed=True)
    if timed_out:
        return Step(None, bytes(out), bytes(err), timed_out=True)
    return Step(proc.returncode, bytes(out), bytes(err))


# ── the warm compile worker ─────────────────────────────────────────────────────────────────────────────────────────

class CompileWorker:
    """One warm compile process of the adapter's `compile-server` (config.CompileServer; kb/Work PB6808): it answers one
    compile at a time, in lockstep, so a caller holds it for the length of one request (WorkerPool.request does).

    ISOLATION: a request carries its own arguments, working directory and whole environment, and the worker restores
    its own after it, so no request sees another's. THE CRASH AND HANG RULE: a worker that ends before it answers, or
    does not answer within the hang guard, ends THAT request only: the request's Step says so (`died`, or `timed_out`),
    the worker is killed, and the next request starts a fresh one. The file guard is `execute`'s: while the worker
    compiles a request, the files under the request's working directory may hold FILE_LIMIT bytes and the worker
    MEMORY_LIMIT bytes of memory, and a request that makes them hold more ends the worker and is `filled` or `outgrew`.
    A program is never run in a worker."""

    def __init__(self, command: tuple[str, ...]):
        self.command = command
        self.proc: subprocess.Popen[bytes] | None = None
        self.answers: queue.Queue[bytes | None] = queue.Queue()
        self.stderr = bytearray()
        self.memory: process_memory.Gauge | None = None

    def _start(self) -> None:
        # Its working directory is a request's own, set per request, so the worker starts where the harness is.
        self.proc = subprocess.Popen(list(self.command), stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                                     stderr=subprocess.PIPE)
        self.answers, self.stderr = queue.Queue(), bytearray()
        if self.memory is not None:
            self.memory.close()
        self.memory = process_memory.Gauge(self.proc)
        threading.Thread(target=self._read_answers, args=(self.proc.stdout, self.answers), daemon=True).start()
        threading.Thread(target=self._keep_stderr, args=(self.proc.stderr, self.stderr), daemon=True).start()

    @staticmethod
    def _read_answers(stream, answers: "queue.Queue[bytes | None]") -> None:
        for line in stream:
            answers.put(line)
        answers.put(None)   # the worker's output ended: it died, or was ended

    @staticmethod
    def _keep_stderr(stream, into: bytearray) -> None:
        """What the worker itself says (a runtime crash's text), the last 4 KiB, for the request that it ended."""
        while chunk := stream.read(4096):
            into += chunk
            del into[:-4096]

    def stop(self, kill: bool = False) -> None:
        """End the worker: close its input (it ends at end of input) and, if it does not, or `kill`, kill it. A worker that
        did not answer is killed at once: it is not reading its input."""
        proc, self.proc = self.proc, None
        if proc is None:
            return
        try:
            if kill:
                raise OSError
            proc.stdin.close()
            proc.wait(timeout=5)
        except (OSError, subprocess.TimeoutExpired):
            proc.kill()
            proc.wait()
        if self.memory is not None:
            self.memory.close()
            self.memory = None

    def request(self, args: list[str], cwd: Path, environment: dict[str, str], timeout: float) -> Step:
        try:
            if self.proc is not None and self.proc.poll() is not None:
                self.proc = None   # it ended between requests: no request of this one's is to blame; a fresh worker serves it
            if self.proc is None:
                self._start()
            assert self.proc is not None and self.proc.stdin is not None
            # A Windows `=C:`-style entry is not a variable of a .NET process's environment.
            env = {k: v for k, v in environment.items() if k and not k.startswith("=") and "=" not in k}
            line = json.dumps({"args": args, "cwd": str(cwd), "env": env, "limit": OUTPUT_LIMIT}, ensure_ascii=True) + "\n"
            self.proc.stdin.write(line.encode("ascii"))
            self.proc.stdin.flush()
        except OSError as e:
            if self.proc is None:
                return Step(None, error=f"{self.command[0]}: {e.strerror or e}")
            return Step(None, died=self._died())
        deadline = time.monotonic() + timeout
        while True:
            try:
                answer = self.answers.get(timeout=min(WATCH_INTERVAL, max(0.0, deadline - time.monotonic())))
                break
            except queue.Empty:
                if _tree_size(cwd) > FILE_LIMIT:
                    self.stop(kill=True)
                    return Step(None, filled=True)
                if self.memory is not None and self.memory.used() > MEMORY_LIMIT:
                    self.memory.end()
                    self.stop(kill=True)
                    return Step(None, outgrew=True)
                if time.monotonic() >= deadline:
                    self.stop(kill=True)
                    return Step(None, timed_out=True)
        if answer is None:
            return Step(None, died=self._died())
        try:
            reply = json.loads(answer)
            if reply.get("refused"):
                # Not a compile's verdict: the worker declined to serve the request, so nothing was compiled.
                return Step(None, died=f"its compile worker refused the request: {reply['refused']}")
            stdout, stderr = base64.b64decode(reply["stdout"], validate=True), base64.b64decode(reply["stderr"], validate=True)
            if reply.get("overflowed"):
                return Step(None, stdout, stderr, overflowed=True)
            return Step(int(reply["exit"]), stdout, stderr)
        except (ValueError, KeyError, TypeError) as e:
            self.stop(kill=True)
            return Step(None, died=f"its compile worker answered {answer[:80]!r}, which is no answer ({e!r})")

    def _died(self) -> str:
        """How the worker ended (reaping it), for the Step of the request it ended; the next request starts a new one."""
        proc, self.proc = self.proc, None
        code = None
        if proc is not None:
            try:
                code = proc.wait(timeout=10)
            except subprocess.TimeoutExpired:
                proc.kill()
                code = proc.wait()
        said = bytes(self.stderr).decode("utf-8", errors="replace").strip().splitlines()
        return f"its compile worker ended (exit {code})" + (f": {said[-1][:160]}" if said else "")


class WorkerPool:
    """The run's compile workers: at most `size`, each started when first needed, each held by one request at a time
    (a compile is CPU-bound, so more concurrent compiles than workers would only queue behind each other anyway)."""

    def __init__(self, server: config.CompileServer, command: tuple[str, ...], size: int):
        self.server = server
        self._idle: queue.Queue[CompileWorker] = queue.Queue()
        self._all = [CompileWorker(command) for _ in range(max(1, size))]
        for w in self._all:
            self._idle.put(w)
        #: how many compile requests were served: what a drift test (and the self-test) counts instead of time.
        self.requests = 0
        self._guard = threading.Lock()

    def request(self, args: list[str], cwd: Path, environment: dict[str, str], timeout: float) -> Step:
        """Serve one compile on an idle worker. ⛔ The request holds ONE slot of the host-wide child budget while the worker
        compiles it (`child_slots`, kb/Work PB6807), as `execute` holds one for a process's life, and its hang guard starts
        when it holds the slot: a wait for a slot is never charged to the compile. An idle worker holds no slot: it uses no
        processor between requests."""
        worker = self._idle.get()
        try:
            with self._guard:
                self.requests += 1
            with child_slots().acquire(f"run.py compile worker (pid {os.getpid()})"):
                return worker.request(args, cwd, environment, timeout)
        finally:
            self._idle.put(worker)

    def close(self) -> None:
        for w in self._all:
            w.stop()


# ── the run ─────────────────────────────────────────────────────────────────────────────────────────────────────────

@dataclass(frozen=True)
class Result:
    edition: str
    test_id: str
    clause: str
    expect: str
    verdict: str
    reason: str
    seconds: float
    #: of an UNLOCATED verdict: what the compiler said, line for line.
    diagnostics: tuple[str, ...] = ()


@dataclass
class Run:
    """One run's fixed inputs: the suite root, the adapter and profile, the tests per edition, the settings."""

    root: Path
    adapter: config.Adapter
    profile: config.Profile
    variables: dict[str, str]
    #: edition -> {test id -> manifest entry}
    tests: dict[str, dict[str, dict[str, Any]]]
    work: Path
    timeout: float
    keep: bool
    environment: dict[str, str] = field(default_factory=lambda: dict(os.environ))
    #: the warm compile workers (kb/Work PB6808), or None: every compile is its own process.
    workers: WorkerPool | None = None
    #: a flagged test's control compile, once per (edition, control id, operation): what is read of it is the same for every test naming it.
    controls: dict[tuple[str, str, str], Control] = field(default_factory=dict)
    control_locks: dict[tuple[str, str, str], threading.Lock] = field(default_factory=dict)
    control_guard: threading.Lock = field(default_factory=threading.Lock)

    # ── the working directory ──

    def content(self, entry: dict[str, Any], path: str) -> bytes:
        """The bytes of a file of the test as the run reads it: the adapter's names written over the placeholders of its source and of
        each declared file the manifest says holds one (§3.3, implementor_names.py), read byte for byte (Latin-1) so no other byte
        of it changes; any other file as it is."""
        data = (self.root / path).read_bytes()
        form = entry["source-format"] if path == entry["source"] else entry.get("placeholders-in", {}).get(path)
        if form is None:
            return data
        try:
            return implementor_names.staged(data, form, self.adapter.implementor_names)
        except ValueError as e:
            what = "source" if path == entry["source"] else f"declared file {path}"
            raise HarnessError(f"its {what} cannot hold the adapter's implementor-names: {e}") from None

    def stage(self, entry: dict[str, Any], work: Path) -> tuple[str, str]:
        """Put a test's source and declared files in `work` (`content`); return the source file's and the program's names."""
        source, name = self.names(entry)
        work.mkdir(parents=True)
        (work / source).write_bytes(self.content(entry, entry["source"]))
        for declared in entry["files"]:
            staged = self.staged(entry, declared)
            if staged == source:
                raise HarnessError(f"its declared file {declared} has the name the harness gives its source")
            (work / staged).parent.mkdir(parents=True, exist_ok=True)
            (work / staged).write_bytes(self.content(entry, declared))
        return source, name

    def names(self, entry: dict[str, Any]) -> tuple[str, str]:
        """The source file's and the program's names a test is staged under."""
        name = entry["id"] if self.adapter.name_limit is None else entry["id"][:self.adapter.name_limit]
        return name + self.adapter.source_extension, name

    @staticmethod
    def staged(entry: dict[str, Any], declared: str) -> str:
        """Where a declared file lies in the working directory: at its place beside the test's source, so a library
        text in a library folder (`<library>/<file>`, a WiseOwl test's or a draft's) keeps its library, as the in-process
        runner stages it (ConformanceSuiteRunner.Stage). A file outside the source's folder is refused."""
        relative = PurePosixPath(declared).relative_to(PurePosixPath(entry["source"]).parent) \
            if PurePosixPath(declared).is_relative_to(PurePosixPath(entry["source"]).parent) else None
        if relative is None or ".." in relative.parts:
            raise HarnessError(f"its declared file {declared} does not lie beside its source {entry['source']}")
        return relative.as_posix()

    def placeholders(self, edition: str, entry: dict[str, Any], work: Path, source: str,
                     program: str) -> dict[str, str]:
        return {**self.variables, "source": source, "program": program, "work": str(work),
                "std": self.adapter.editions[edition], "python": sys.executable}

    def environment_for(self, entry: dict[str, Any], work: Path, values: dict[str, str]) -> dict[str, str]:
        env = dict(self.environment)
        env.update({fill(k, values): fill(v, values) for k, v in self.adapter.environment.items()})
        for declared in entry["files"]:
            per_file = {"name": Path(declared).stem, "path": str(work / self.staged(entry, declared))}
            env.update({fill(k, per_file): fill(v, per_file) for k, v in self.adapter.assign_environment.items()})
        return env

    def operation(self, op: str, edition: str, entry: dict[str, Any], work: Path, source: str,
                  program: str, unit: dict[str, Any] | None = None) -> Step:
        """Perform one operation of the test: a compile of its own source, which is the last step of its `compilations` where
        it has them, or of `unit`, an earlier step (§3.1)."""
        values = self.placeholders(edition, entry, work, source, program)
        compilation = unit or (entry["compilations"][-1] if "compilations" in entry and op != "run" else None)
        stated = config.DEFAULT_FORMAT if entry.get("format-option") is False else entry["source-format"]
        template = self.adapter.arguments(op, edition, stated, compilation)
        argv = tuple(fill(a, values) for a in template) if template is not None else None
        # Only the program's run reads the test's declared input (§3.1 `stdin`); a compile always sees it closed.
        stdin = self.content(entry, entry["stdin"]) if op == "run" and "stdin" in entry else None
        environment = self.environment_for(entry, work, values) | temporary_environment(work)
        if op == "run" and "default-locales" in entry:
            environment.update(self.adapter.locale_environment(entry["default-locales"]))
        # The variables a test sets in its program's process (§3.1 `environment`): the run's alone, never a compile's, and this
        # test's alone, since each process gets its own copy.
        if op == "run":
            environment.update(entry.get("environment", {}))
        ctx = StepContext(op, argv, work, environment, self.timeout, values, stdin, entry["id"] if unit is None else f"{entry['id']}/{source}")
        hook = getattr(self.adapter.hook, op, None) if self.adapter.hook is not None else None
        if callable(hook):
            step = hook(ctx)
            # A hook that returns None declines this one operation: the adapter's own command performs it, as for an adapter
            # with no hook (the replay adapter forwards a compile it holds no faithful answer for, kb/Work PB6829).
            if step is not None:
                if not isinstance(step, Step):
                    raise HarnessError(f"the adapter's hook {op}() returned {type(step).__name__}, not a Step")
                return step
            if argv is None:
                raise HarnessError(f"the adapter's hook {op}() declined the operation, and the adapter has no {op} command")
        assert argv is not None  # config.load_adapter refuses an operation with neither a template nor a hook
        if self.workers is not None and op in self.workers.server.operations:
            return self.workers.request(list(argv[1:]), work, ctx.environment, self.timeout)
        return execute(argv, work, ctx.environment, self.timeout, stdin)

    def crashed(self, step: Step) -> bool:
        if step.returncode is not None and (step.returncode < 0 or step.returncode in self.adapter.crash_exit_codes):
            return True
        report = self.adapter.crash_report
        return report is not None and any(report.search(line) for line in step.text().splitlines())

    def guarded(self, step: Step) -> str | None:
        """What a process did that made a guard of the harness end it, or None: the time guard or a size guard."""
        if step.timed_out:
            return f"exceeded the hang guard ({self.timeout:g} s)"
        if step.overflowed:
            return f"wrote more than {OUTPUT_LIMIT >> 20} MiB (a runaway)"
        if step.filled:
            return f"wrote more than {FILE_LIMIT >> 20} MiB of files (a runaway)"
        if step.outgrew:
            return f"held more than {MEMORY_LIMIT >> 20} MiB of memory (a runaway)"
        return None

    def unjudgeable(self, step: Step, what: str) -> str | None:
        """Why a compile cannot be judged (NO VERDICT), or None: a guard ended it, a crash, a compiler that did not start."""
        if ended := self.guarded(step):
            return f"{what} {ended}"
        if step.error is not None:
            return f"{what} did not start: {step.error}"
        if step.died is not None:
            return f"{what} did not complete: {step.died}"
        if self.crashed(step):
            return f"{what} crashed (exit {step.returncode})"
        return None

    def diagnostics(self, step: Step, source: str, entry: dict[str, Any]) -> list[Diagnostic]:
        """Each diagnostic the compiler reported, as the adapter reads them, by line; one of a file that is neither the test's `source`
        nor one it declares (the command line, a file of the compiler's) stands at line 0, which no program marks. A line in which
        the compiler speaks of itself (the adapter's `compiler-remark`) is none."""
        found: list[Diagnostic] = []
        pattern, remark = self.adapter.diagnostic, self.adapter.compiler_remark
        for line in step.text().splitlines():
            m = pattern.search(line)
            if m is None or (remark is not None and remark.search(line)):
                continue
            file = self.file_of(m.group("file"), source, entry) if m.groupdict().get("file") is not None else ""
            found.append(Diagnostic(0 if file is None else int(m.group("line")),
                                    tuple(m.groupdict().get(part) or "" for part in ("severity", "code")), file or "", line.strip()))
        return sorted(found)

    def file_of(self, reported: str, source: str, entry: dict[str, Any]) -> str | None:
        """The file of the test a diagnostic names: "" for its source, a declared file by its place in the working directory, None for
        another. A compiler may write a name or a path, so the longest place the path ends in is meant."""
        def parts(path: str) -> tuple[str, ...]:
            return PurePosixPath(path.replace("\\", "/").casefold()).parts

        written = parts(reported.strip())
        there = [p for p in (source, *(self.staged(entry, f) for f in entry["files"])) if written[-len(parts(p)):] == parts(p)]
        named = max(there, key=lambda p: len(parts(p)), default=None)
        return "" if named == source else named

    # ── one test ──

    def run_test(self, edition: str, entry: dict[str, Any]) -> Result:
        start = time.monotonic()
        verdict, reason = NOT_APPLICABLE, self.profile.declines(edition, entry, self.adapter)
        said: list[tuple[str, ...]] = []
        if reason is None:
            work = self.work / edition / entry["id"]
            try:
                if entry["expect"] == "accept":
                    verdict, reason, *said = self.accept(edition, entry, work)
                else:
                    verdict, reason, *said = self.flagged(edition, entry, work)
            except HarnessError as e:
                verdict, reason = NO_VERDICT, f"the harness could not run it: {e}"
            except OSError as e:
                verdict, reason = NO_VERDICT, f"the harness could not run it: {e}"
            finally:
                if not self.keep:
                    shutil.rmtree(work, ignore_errors=True)
        return Result(edition, entry["id"], entry.get("clause", ""), entry["expect"], verdict, reason or "",
                      round(time.monotonic() - start, 3), said[0] if said else ())

    def units(self, edition: str, entry: dict[str, Any], work: Path) -> tuple[str, str] | None:
        """Compile the units that a test's `compilations` (§3.1) put before its own source, in order, each into the test's working
        directory; return the verdict one of them settles, or None when the test's own source is to be compiled."""
        for unit in entry.get("compilations", ())[:-1]:
            source = self.staged(entry, unit["file"])
            step = self.operation("compile", edition, entry, work, source, PurePosixPath(source).stem, unit)
            if why := self.unjudgeable(step, f"the compiler, on its unit {source},"):
                return NO_VERDICT, why
            if step.returncode != 0:
                return FAIL, f"its unit {source} did not translate (exit {step.returncode}): {first_lines(step.text())}"
        return None

    def accept(self, edition: str, entry: dict[str, Any], work: Path) -> Outcome:
        source, program = self.stage(entry, work)
        # A test that is flagged where it is accepted (§3.2): its control is judged first, as every flagged test's.
        verdict, unflagged = self.control_of(edition, entry, work) if "control" in entry else (None, NOTHING)
        if verdict is not None or (verdict := self.units(edition, entry, work)) is not None:
            return verdict
        step = self.operation("compile", edition, entry, work, source, program)
        why = self.unjudgeable(step, "the compiler")
        if why:
            return NO_VERDICT, why
        if step.returncode != 0:
            return FAIL, f"it did not translate (exit {step.returncode}): {first_lines(step.text())}"
        flagged: Outcome = (PASS, "")   # the verdict of a program that runs as declared
        if "control" in entry:
            if (op := mechanism(entry)) != "compile":
                step = self.operation(op, edition, entry, work, source, program)
                if why := self.unjudgeable(step, "the compiler"):
                    return NO_VERDICT, why
            flagged = self.element_flagged(edition, entry, work, step, source, unflagged)
            if flagged[0] not in (PASS, UNLOCATED):
                return flagged
        ran = self.operation("run", edition, entry, work, source, program)
        if ended := self.guarded(ran):
            return NO_VERDICT, f"the program {ended}"
        if ran.error is not None:
            return FAIL, f"it did not run: {ran.error}"
        key = ".".join(f"{item}={self.profile.implementor_defined[item]}" for item in sorted(entry["implementor-defined"]))
        expected_path = entry["expected-output"].get(key)
        if expected_path is None:
            raise HarnessError(f"the manifest has no expected output for {key or 'no A.1 value'}")
        # read_bytes, not read_text: text mode turns a lone CR into a line end before normalize sees it.
        expected = normalize((self.root / expected_path).read_bytes().decode("utf-8"))
        actual = normalize(ran.stdout.decode("utf-8", errors="replace"))
        if (why := difference(expected, actual, expected_path, entry["comparison"])) is not None:
            return FAIL, why + how_it_ended(ran)
        if "termination" in entry and (why := self.termination_differs(entry["termination"], ran)) is not None:
            return FAIL, why
        if "output-file" in entry and (verdict := self.output_file(entry["output-file"], work))[0] != PASS:
            return verdict
        return flagged

    def element_flagged(self, edition: str, entry: dict[str, Any], work: Path, step: Step, source: str,
                        unflagged: frozenset[tuple[str, ...]]) -> Outcome:
        """The flag of a test that is flagged where it is accepted (§3.2), `step` the compile under its `mechanism`. A test of an
        obsolete or archaic element is UNLOCATED as a flagged test is (`off_the_mark`); one of a mechanism the program or its compilation
        enables FAILs, since a compiler that ignores what enables it must fail whatever else it reports."""
        reported = self.diagnostics(step, source, entry)
        why = self.not_flagged(entry, reported, unflagged)
        if why is None:
            return PASS, ""
        return self.off_the_mark(edition, entry, work, step, reported, unflagged, why) if entry["flag"] in config.ELEMENT_KINDS else (FAIL, why)

    def termination_differs(self, declared: str, ran: Step) -> str | None:
        """Why the run unit did not indicate the termination the test declares (§3.2 `termination`), or None when it did: the
        adapter says which exit statuses of its compiler's programs indicate which (`config.Adapter.terminated`)."""
        if not self.adapter.termination:
            raise HarnessError(f"the {self.adapter.compiler} adapter states no exit statuses (`termination`)")
        seen = self.adapter.terminated(ran.returncode)
        if seen == declared:
            return None
        return (f"the termination is indicated as {seen or 'neither normal nor error'}, not {declared}"
                f"{how_it_ended(ran) or '; the program ended with exit 0'}")

    def output_file(self, declared: dict[str, str], work: Path) -> tuple[str, str]:
        """The verdict on a test's declared output file (§3.1 `output-file`), judged once the process has ended: the file
        the program left in its run directory equals the expected content beside the test, on the normalization of the
        standard output. Three failures, each naming the file: the expected content is absent, the program left no file,
        the file differs."""
        name, expected_path = declared["name"], declared["expected"]
        expected_file, written = self.root / expected_path, work / name
        if not expected_file.is_file():
            return FAIL, f"the declared output file {name} cannot be judged: its expected content {expected_path} is absent"
        if not written.is_file():
            return FAIL, f"the program left no output file {name} in its run directory (expected: {expected_path})"
        expected = normalize(expected_file.read_bytes().decode("utf-8"))
        actual = normalize(written.read_bytes().decode("utf-8", errors="replace"))
        why = difference(expected, actual, expected_path, what=f"the output file {name}")
        return (PASS, "") if why is None else (FAIL, why)

    def control_compile(self, edition: str, control: dict[str, Any], work: Path, source: str,
                        program: str, op: str = "compile") -> Control:
        """What a flagged test's control shows under `op`, the ordinary compile or the one that invokes the warning mechanism
        (`Control`). Only that is read of the control's compile, and it depends on the control, the edition and `op` alone, so a
        judged compile is made ONCE per run however many flagged tests name it (kb/Work PB6808)."""
        key = (edition, control["id"], op)
        with self.control_guard:
            lock = self.control_locks.setdefault(key, threading.Lock())
        with lock:
            if key in self.controls:
                return self.controls[key]
            if (settled := self.units(edition, control, work)) is not None:
                verdict, why = settled
                return Control(f"on its control {control['id']}: {why}" if verdict == NO_VERDICT else None, 1, ())
            compiled = self.operation(op, edition, control, work, source, program)
            judged = Control(self.unjudgeable(compiled, f"the compiler, on its control {control['id']},"), compiled.returncode,
                             tuple(self.diagnostics(compiled, source, control)))
            if judged.why is None:
                # Only a JUDGED compile is kept: a crash or a hang ends the one request it was in, so the next test naming this
                # control compiles it again, as a cold run would.
                self.controls[key] = judged
            return judged

    def control_of(self, edition: str, entry: dict[str, Any], work: Path) -> tuple[tuple[str, str] | None, frozenset[tuple[str, ...]]]:
        """What the control of a flagged test, staged inside the test's directory, says of the test (§3.2): the verdict it settles,
        or None when the test is to be judged; and the kinds of the diagnostics the control draws at the place it marks (to the end of
        its text for a test of an unclosed construct), under the mechanism the test is judged by."""
        control = self.tests[edition].get(entry["control"])
        if control is None:
            raise HarnessError(f"its control {entry['control']} is not a test of the {edition} suite")
        control_work = work / "control"
        source, program = self.stage(control, control_work)
        why, returncode, reported = self.control_compile(edition, control, control_work, source, program)
        if why:
            return (NO_VERDICT, why), NOTHING
        if returncode != 0:
            return (NOT_APPLICABLE, f"its control {control['id']} did not compile (exit {returncode}), so "
                                    f"the compiler lacks what the test needs (§3.2)"), NOTHING
        if (op := mechanism(entry)) != "compile" and "lines" in control:
            why, _, reported = self.control_compile(edition, control, control_work, source, program, op)
            if why:
                return (NO_VERDICT, why), NOTHING
        return None, kinds_at(site_of(control), reported, "unclosed" in entry)

    @staticmethod
    def not_flagged(entry: dict[str, Any], reported: list[Diagnostic], unflagged: frozenset[tuple[str, ...]]) -> str | None:
        """Why a flagged test whose compile `reported` those diagnostics fails, or None: at no marked line does the compiler report one
        of a kind its control does not draw where it marks (`unflagged`). A compiler that ignores a FLAG directive, or that sees only
        the obsolete element at the place, gives both programs the same kinds, however many of each. A construct that is never closed
        (`unclosed`) may be reported at any later line of its text too."""
        site, to_end = site_of(entry), "unclosed" in entry
        if kinds_at(site, reported, to_end) - unflagged:
            return None
        lines = dict.fromkeys(place(d.file, d.line) for d in reported if d.line)
        where = (f"diagnostics at line(s) {', '.join(lines)}" if lines
                 else "diagnostics in another file only" if reported else "no diagnostic reported")
        beyond = f" of a kind its control {entry['control']} does not draw there" if unflagged else ""
        return f"no diagnostic at the marked line {' or '.join(place(*at) for at in site)}{' or after it' if to_end else ''}{beyond} ({where})"

    def off_the_mark(self, edition: str, entry: dict[str, Any], work: Path, step: Step, reported: list[Diagnostic],
                     unflagged: frozenset[tuple[str, ...]], why: str) -> Outcome:
        """The verdict of a flagged test whose compile under its `mechanism` flagged no marked line (`why`): steps 2, 4 and 5 of §3.2's
        order. FAIL where the control is flagged at the place it marks (not discriminating, step 2). UNLOCATED, with what the
        compiler said, where it diagnosed the program elsewhere: more diagnostics of some kind away from the marked lines
        than the control draws away from its own under the same mechanism, or a refusal of the program in words the adapter reads no line
        in, the control translated. Else FAIL: it said of the test what it said of the control."""
        if unflagged:
            return FAIL, why
        control = self.tests[edition][entry["control"]]
        source, program = self.names(control)
        unjudged, returncode, control_reported = self.control_compile(edition, control, work / "control", source, program, mechanism(entry))
        if unjudged:
            return NO_VERDICT, unjudged
        to_end = "unclosed" in entry
        away = away_from(site_of(entry), reported, to_end) - away_from(site_of(control), control_reported, to_end)
        refused = step.returncode != 0 and returncode == 0
        if not away and not refused:
            return FAIL, why
        said = [d.text for d in reported] or [line.strip() for line in step.text().splitlines() if line.strip()]
        if not said:
            return FAIL, why
        here = str(work)
        return UNLOCATED, why, tuple(line.replace(here + os.sep, "").replace(here + "/", "") for line in said)

    def flagged(self, edition: str, entry: dict[str, Any], work: Path) -> Outcome:
        source, program = self.stage(entry, work)
        verdict, unflagged = self.control_of(edition, entry, work)
        if verdict is not None or (verdict := self.units(edition, entry, work)) is not None:
            return verdict
        step = self.operation(mechanism(entry), edition, entry, work, source, program)
        why = self.unjudgeable(step, "the compiler")
        if why:
            return NO_VERDICT, why
        reported = self.diagnostics(step, source, entry)
        why = self.not_flagged(entry, reported, unflagged)
        return (PASS, "") if why is None else self.off_the_mark(edition, entry, work, step, reported, unflagged, why)




class Diagnostic(NamedTuple):
    line: int
    #: its severity and its code, each empty where the adapter's pattern does not read it: what tells two diagnostics apart, for no
    #: judgement reads a message
    kind: tuple[str, ...]
    #: the declared file of the line, by its place in the working directory, "" for the test's source
    file: str = ""
    #: the line of the compiler's output that reports it, kept with an UNLOCATED verdict
    text: str = ""


class Control(NamedTuple):
    """What is read of one compile of a control (`control_compile`)."""

    #: why it cannot be judged, or None
    why: str | None
    returncode: int | None
    reported: tuple[Diagnostic, ...]


#: A verdict and its reason, and for UNLOCATED what the compiler said.
Outcome = tuple[str, str] | tuple[str, str, tuple[str, ...]]


#: The kinds of diagnostics at a place that draws none.
NOTHING: frozenset[tuple[str, ...]] = frozenset()


def mechanism(entry: dict[str, Any]) -> str:
    """The operation that shows a flagged test's flag (§3.2): the compile with the conformance mechanism invoked for a program that is
    not accepted; the one that indicates obsolete and archaic elements for a test of an element; and the ordinary compile for a
    mechanism the program or its compilation enables itself."""
    return "flag" if entry["expect"] == "flag" else "elements" if entry["flag"] in config.ELEMENT_KINDS else "compile"


def site_of(entry: dict[str, Any]) -> list[tuple[str, int]]:
    """The site a test marks (§3.2), each line with its file (`Diagnostic.file`): the marked lines, and for a marked library text
    the lines of the COPY statements that bring it in."""
    return [("", n) for n in entry.get("lines", ())] + [(f, n) for f, lines in entry.get("library-lines", {}).items() for n in lines]


def place(file: str, line: int) -> str:
    """A line as a verdict names it: its number, after its file where that is not the test's source."""
    return f"{file}:{line}" if file else str(line)


def kinds_at(site: Iterable[tuple[str, int]], reported: Iterable[Diagnostic], to_end: bool = False) -> frozenset[tuple[str, ...]]:
    """The kinds of the diagnostics `reported` at the site (`at_site`)."""
    return frozenset(d.kind for d in at_site(site, reported, to_end))


def away_from(site: Iterable[tuple[str, int]], reported: Iterable[Diagnostic], to_end: bool = False) -> Counter[tuple[str, ...]]:
    """How many diagnostics of each kind are `reported` anywhere but at the site (`at_site`)."""
    reported = list(reported)
    return Counter(d.kind for d in reported) - Counter(d.kind for d in at_site(site, reported, to_end))


def at_site(site: Iterable[tuple[str, int]], reported: Iterable[Diagnostic], to_end: bool = False) -> list[Diagnostic]:
    """The diagnostics `reported` at one of the lines of `site`, or, `to_end`, at one of them or a later line of its file."""
    first: dict[str, int] = {}
    for file, line in (site := frozenset(site)):
        first[file] = min(line, first.get(file, line))
    return [d for d in reported if (d.file, d.line) in site or to_end and d.line > first.get(d.file, d.line)]


class HarnessError(Exception):
    """The harness could not run a test (a manifest or file problem): the test's verdict is NO VERDICT."""


def fill(template: str, values: dict[str, str]) -> str:
    return config.PLACEHOLDER.sub(lambda m: values[m.group(1)], template)


def first_lines(text: str, n: int = 3) -> str:
    lines = [line.strip() for line in text.splitlines() if line.strip()]
    return " | ".join(lines[:n])[:400] or "no output"


def how_it_ended(ran: Step) -> str:
    """The program's exit status and the first lines of its standard error, appended to an output-differs FAIL when either
    says something (a nonzero exit or any error text), so a run that ended before its output names its cause: the output
    alone cannot tell a program that wrote the wrong line from one the run environment ended (kb/Work PB6583). Empty for
    a run that exited 0 and wrote no error text."""
    said = ran.stderr.decode("utf-8", errors="replace").strip()
    if ran.returncode in (0, None) and not said:
        return ""
    status = f"exit {ran.returncode}" if ran.returncode is not None else "no exit status"
    return f"; the program ended with {status}" + (f", its standard error: {first_lines(said)}" if said else "")


# ── results ─────────────────────────────────────────────────────────────────────────────────────────────────────────

def totals(results: list[Result]) -> tuple[dict[str, dict[str, int]], dict[str, dict[str, dict[str, int]]]]:
    by_edition: dict[str, dict[str, int]] = {}
    by_clause: dict[str, dict[str, dict[str, int]]] = {}
    for r in results:
        by_edition.setdefault(r.edition, dict.fromkeys(VERDICTS, 0))[r.verdict] += 1
        by_clause.setdefault(r.edition, {}).setdefault(r.clause, dict.fromkeys(VERDICTS, 0))[r.verdict] += 1
    return by_edition, by_clause


def changes(results: list[Result], baseline: dict[str, dict[str, str]] | None, whole: bool) -> dict[str, list]:
    """The CHANGES against the recorded verdicts, and which of them make the run RED."""
    out: dict[str, list] = {"regression": [], "new": [], "changed": [], "improvement": [], "not-run": [], "red": []}
    recorded = baseline or {}
    seen: set[tuple[str, str]] = set()
    for r in results:
        seen.add((r.edition, r.test_id))
        before = recorded.get(r.edition, {}).get(r.test_id)
        if before == r.verdict:
            continue
        row = {"edition": r.edition, "id": r.test_id, "was": before, "now": r.verdict}
        if before is None:
            if baseline is None and r.verdict not in BAD:
                continue  # with no baseline recorded, only a verdict that makes the run RED is a change worth naming
            kind = "new"
        elif before == PASS:
            kind = "regression"
        elif r.verdict == PASS:
            kind = "improvement"
        else:
            kind = "changed"
        out[kind].append(row)
        if r.verdict in BAD or before == PASS:
            out["red"].append(row)
    if whole:
        ran = {r.edition for r in results}
        for edition, tests in sorted(recorded.items()):
            if edition in ran:
                out["not-run"] += [{"edition": edition, "id": t, "was": v, "now": None}
                                   for t, v in sorted(tests.items()) if (edition, t) not in seen]
    return out


def junit(compiler: str, results: list[Result]) -> ET.ElementTree:
    suites = ET.Element("testsuites", name=f"conformance-suite {compiler}")
    by_edition: dict[str, list[Result]] = {}
    for r in results:
        by_edition.setdefault(r.edition, []).append(r)
    grand = dict.fromkeys(("tests", "failures", "errors", "skipped"), 0)
    for edition, rs in by_edition.items():
        counts = {"tests": len(rs), "failures": sum(r.verdict in (FAIL, UNLOCATED) for r in rs),
                  "errors": sum(r.verdict == NO_VERDICT for r in rs),
                  "skipped": sum(r.verdict == NOT_APPLICABLE for r in rs)}
        suite = ET.SubElement(suites, "testsuite", name=f"COBOL {edition}", **{k: str(v) for k, v in counts.items()},
                              time=f"{sum(r.seconds for r in rs):.3f}")
        for r in rs:
            case = ET.SubElement(suite, "testcase", classname=r.clause or edition, name=r.test_id,
                                 time=f"{r.seconds:.3f}")
            if r.verdict in (FAIL, UNLOCATED):
                ET.SubElement(case, "failure", message=r.reason, type=r.verdict).text = "\n".join(r.diagnostics) or None
            elif r.verdict == NO_VERDICT:
                ET.SubElement(case, "error", message=r.reason, type=NO_VERDICT)
            elif r.verdict == NOT_APPLICABLE:
                ET.SubElement(case, "skipped", message=f"{NOT_APPLICABLE}: {r.reason}")
        for k in grand:
            grand[k] += counts[k]
    for k, v in grand.items():
        suites.set(k, str(v))
    return ET.ElementTree(suites)


def write_results(out: Path, run: Run, results: list[Result], found: dict[str, list]) -> None:
    by_edition, by_clause = totals(results)
    out.mkdir(parents=True, exist_ok=True)
    document = {
        "compiler": run.adapter.compiler, "profile": run.profile.compiler, "harness": "conformance-suite/harness/run.py",
        "editions": list(by_edition), "totals": by_edition, "clauses": by_clause,
        "changes": {k: v for k, v in found.items() if k != "red"}, "red": found["red"],
        "tests": [{"edition": r.edition, "id": r.test_id, "clause": r.clause, "expect": r.expect,
                   "verdict": r.verdict, "reason": r.reason, "seconds": r.seconds,
                   **({"diagnostics": list(r.diagnostics)} if r.diagnostics else {})} for r in results],
    }
    (out / "results.json").write_text(json.dumps(document, indent=2) + "\n", encoding="utf-8", newline="\n")
    tree = junit(run.adapter.compiler, results)
    ET.indent(tree)
    tree.write(out / "junit.xml", encoding="utf-8", xml_declaration=True)


def print_summary(run: Run, results: list[Result], found: dict[str, list], baseline_path: Path, recorded: bool) -> None:
    by_edition, by_clause = totals(results)
    print(f"=== CONFORMANCE RESULTS: {run.adapter.compiler} (DESIGN-conformance-suite.md §5) ===")
    print("  " + "  ".join(f"{h:>14}" for h in ("edition", *VERDICTS)))
    for edition, counts in by_edition.items():
        print("  " + "  ".join(f"{v:>14}" for v in (edition, *(str(counts[k]) for k in VERDICTS))))
    for r in results:
        if r.verdict != PASS:
            print(f"  {r.verdict:<14} {r.edition:>4} {r.test_id}: {r.reason}")
    shown = [(k, row) for k in ("regression", "new", "changed", "improvement", "not-run") for row in found[k]]
    print(f"  CHANGES against {baseline_path.relative_to(run.root).as_posix() if baseline_path.is_relative_to(run.root) else baseline_path}"
          f"{'' if recorded else ' (no baseline recorded)'}: {len(shown) or 'none'}")
    for kind, row in shown:
        print(f"    {kind:<11} {row['edition']:>4} {row['id']}: {row['was'] or '-'} -> {row['now'] or 'not run'}")


# ── the command line ────────────────────────────────────────────────────────────────────────────────────────────────

def load_tests(suites: Path, editions: list[str] | None, only: set[str] | None,
               population: bool = False) -> dict[str, dict[str, dict[str, Any]]]:
    if population:
        return load_population(suites, editions, only)
    found = sorted((p.parent.name for p in suites.glob("*/manifest.json") if p.parent.name.isdigit()), key=int)
    if not found:
        raise UsageError(f"no suite manifests under {suites}: run conformance-suite/harness/generate.py first")
    chosen = editions or found
    missing = [e for e in chosen if e not in found]
    if missing:
        raise UsageError(f"no suite manifest for {', '.join(missing)} under {suites} (it has {', '.join(found)})")
    tests: dict[str, dict[str, dict[str, Any]]] = {}
    for e in chosen:
        try:
            manifest = json.loads((suites / e / "manifest.json").read_text(encoding="utf-8"))
            tests[e] = {t["id"]: t for t in manifest["tests"]}
        except (OSError, ValueError, KeyError, TypeError) as err:
            raise UsageError(f"{suites / e / 'manifest.json'} is not a generator manifest ({err!r}): run "
                             f"conformance-suite/harness/generate.py again") from err
    if not any(tests.values()):
        # A run over nothing is never GREEN: the regression net would pass a suite that lost every test.
        raise UsageError(f"the chosen suites ({', '.join(chosen)}) hold no test")
    if only is not None:
        unknown = sorted(only - {t for ts in tests.values() for t in ts})
        if unknown:
            raise UsageError(f"--test names {', '.join(unknown)}, which no chosen suite holds")
    return tests


def load_population(suites: Path, editions: list[str] | None, only: set[str] | None) -> dict[str, dict[str, dict[str, Any]]]:
    """Every test of `cases/` the wiseowl manifest holds at each chosen edition, cleared or not (`--population`, §5): a test
    clears into an edition's suite only once a second compiler's verdict on it is recorded (§8 Stage 2), so the compiler is
    measured on the tests the suites do not yet hold. `measurements.py record` keeps the edition's population of what this
    run gives and sets the rest aside."""
    path = suites / "wiseowl" / "manifest.json"
    try:
        held = {e: {t["id"]: t for t in ts if t.get("tree") == "cases"}
                for e, ts in json.loads(path.read_text(encoding="utf-8"))["editions"].items()}
    except (OSError, ValueError, KeyError, TypeError, AttributeError) as err:
        raise UsageError(f"{path} is not a generator manifest ({err!r}): run conformance-suite/harness/generate.py again") from err
    chosen = editions or sorted((e for e in held if e.isdigit()), key=int)
    missing = [e for e in chosen if e not in held]
    if missing:
        raise UsageError(f"the wiseowl manifest holds no test at {', '.join(missing)} (it has {', '.join(sorted(held))})")
    tests = {e: held[e] for e in chosen}
    if only is not None:
        # the run picks the --test ids out; the others stay, as the controls the flagged tests among them name
        unknown = sorted(only - {t for ts in tests.values() for t in ts})
        if unknown:
            raise UsageError(f"--test names {', '.join(unknown)}, which no chosen edition's population holds")
    if not any(tests.values()):
        raise UsageError(f"the populations of {', '.join(chosen)} hold no test")
    return tests


class UsageError(Exception):
    pass


def main(argv: list[str], root: Path = SUITE) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--compiler", help="the adapter: adapters/<compiler>.json")
    ap.add_argument("--adapters", type=Path, metavar="DIR",
                    help="the directory holding the adapter (and the hook it names) instead of conformance-suite/adapters: "
                         "a run that replays recorded observations through an adapter's hook (kb/Work PB6829)")
    ap.add_argument("--version", metavar="VERSION",
                    help="the build this run is of, when it is not the one the record is of (`3.3-dev r5825`): the profile's "
                         "claims of its release line apply too, and the run is compared with no baseline")
    ap.add_argument("--set", action="append", default=[], metavar="NAME=VALUE",
                    help="override one of the adapter's variables (repeatable)")
    ap.add_argument("--editions", help="comma-separated editions to run (default: every suite the generator wrote)")
    ap.add_argument("--test", action="append", metavar="ID", help="run only this test (repeatable)")
    ap.add_argument("--population", action="store_true",
                    help="run every test of cases/ judged at each edition, cleared or not, from the wiseowl manifest: the "
                         "second compiler's measured population (measurements.py record), not only the per-edition suites")
    ap.add_argument("--suites", type=Path, help="the generator's output (default: conformance-suite/suites)")
    ap.add_argument("--out", type=Path, help="where results go (default: conformance-suite/results/<compiler>)")
    ap.add_argument("--jobs", type=int, default=max(1, min(8, (os.cpu_count() or 2) // 2)))
    ap.add_argument("--compile-workers", type=int, metavar="N",
                    help="how many warm compile workers the adapter's compile-server runs (default: a quarter of --jobs, "
                         "at least 1); 0 starts one cold compiler process per compile")
    ap.add_argument("--hang-guard", type=float, default=HANG_GUARD, metavar="SECONDS",
                    help=f"the limit on any one process (default {HANG_GUARD} s; a guard, never an expectation)")
    ap.add_argument("--keep", action="store_true", help="keep each test's working directory")
    ap.add_argument("--record-baseline", action="store_true", help="write this run's verdicts as the baseline")
    ap.add_argument("--self-test", action="store_true", help="drive a stub compiler through every verdict")
    args = ap.parse_args(argv)
    if args.self_test:
        return self_test()
    try:
        return _run(args, root)
    except UsageError as e:
        print(f"{VERDICT}ERROR — {e} ===")
        return 2


def _run(args: argparse.Namespace, root: Path) -> int:
    if not args.compiler:
        raise UsageError("--compiler names the adapter (adapters/<compiler>.json)")
    adapter, problems = config.load_adapter((args.adapters or root / "adapters") / f"{args.compiler}.json")
    if adapter is None:
        raise UsageError("; ".join(problems))
    profile, problems = config.load_profile(root / "profiles" / f"{adapter.profile}.json")
    if profile is None:
        raise UsageError("; ".join(problems))
    profile = profile.at(args.version or "")
    unmapped = [e for e in profile.editions if e not in adapter.editions]
    if unmapped:
        raise UsageError(f"the profile supports {', '.join(unmapped)}, which the adapter's editions do not map")
    variables = dict(adapter.variables)
    for item in args.set:
        name, eq, value = item.partition("=")
        if not eq or name not in adapter.variables:
            raise UsageError(f"--set {item}: the adapter's variables are {', '.join(adapter.variables) or 'none'}")
        if problem := toolchain.build_output_problem(value):
            raise UsageError(f"--set {name}: {problem}")
        variables[name] = value
    if args.record_baseline and args.test:
        raise UsageError("--record-baseline records a whole run; it cannot be combined with --test")
    if args.record_baseline and args.version:
        raise UsageError("--record-baseline records the version the record is of; --version names another")
    if args.record_baseline and args.population:
        raise UsageError("--record-baseline records the per-edition suites; --population runs tests they do not hold")
    only = set(args.test) if args.test else None
    editions = [e.strip() for e in args.editions.split(",")] if args.editions else None
    tests = load_tests(args.suites or root / "suites", editions, only, args.population)
    needed = {i for ts in tests.values() for t in ts.values() for i in t.get("implementor-defined", ())}
    unstated = sorted(needed - set(profile.implementor_defined))
    if unstated:
        raise UsageError(f"the profile states no value of Annex A.1 item(s) {', '.join(map(str, unstated))}, "
                         f"which tests of these suites depend on")
    baseline_path = config.baseline_dir(root, adapter.compiler)
    # The baseline is of the version the record is of, so another version's run is compared with none.
    baseline, problems = (None, []) if args.version else config.load_baseline(root, adapter.compiler)
    if problems:
        raise UsageError("; ".join(problems))
    with tempfile.TemporaryDirectory(prefix="conformance-") as scratch:
        run = Run(root=root, adapter=adapter, profile=profile, variables=variables, tests=tests, work=Path(scratch),
                  timeout=args.hang_guard, keep=args.keep)
        if args.keep:
            run.work = Path(tempfile.mkdtemp(prefix="conformance-kept-"))
        jobs = [(e, t) for e in tests for i, t in sorted(tests[e].items()) if only is None or i in only]
        if adapter.compile_server is not None and args.compile_workers != 0:
            size = args.compile_workers if args.compile_workers else max(1, args.jobs // 4)
            command = tuple(fill(a, {**variables, "python": sys.executable}) for a in adapter.compile_server.command)
            run.workers = WorkerPool(adapter.compile_server, command, size)
        try:
            with ThreadPoolExecutor(max_workers=max(1, args.jobs)) as pool:
                results = list(pool.map(lambda job: run.run_test(*job), jobs))
        finally:
            if run.workers is not None:
                run.workers.close()
        found = changes(results, baseline, whole=only is None)
        out = args.out or root / "results" / adapter.compiler
        write_results(out, run, results, found)
        print_summary(run, results, found, baseline_path, baseline is not None)
        if args.keep:
            print(f"  working directories kept under {run.work}")
    by = {v: sum(r.verdict == v for r in results) for v in VERDICTS}
    counts = " · ".join(f"{v} {by[v]}" for v in VERDICTS)
    where = f"{len(results)} test(s) at {len(tests)} edition(s): {counts}; results in {out}"
    if args.record_baseline:
        # Each edition's record is a whole run of that edition's suite; an --editions run re-records only the
        # editions it ran, so every other edition's recorded verdicts stay a regression net (§5).
        recorded = dict(baseline or {}) if editions else {}
        recorded.update({e: {r.test_id: r.verdict for r in results if r.edition == e} for e in tests})
        config.write_baseline(root, adapter.compiler, recorded)
        print(f"{VERDICT}BASELINE RECORDED — {adapter.compiler}: {where}; written to {baseline_path} ===")
        return 0
    red = found["red"]
    if red:
        print(f"{VERDICT}RED — {adapter.compiler}: {where}; {len(red)} verdict(s) worse than "
              f"{'the baseline' if baseline is not None else 'PASS, and no baseline is recorded'} ===")
        return 1
    print(f"{VERDICT}GREEN — {adapter.compiler}: {where}; no verdict worse than "
          f"{'the baseline' if baseline is not None else 'PASS'} ===")
    return 0


# ── the self-test ───────────────────────────────────────────────────────────────────────────────────────────────────

#: A stub compiler, a Python script: `stubcc.py compile|flag <source> <program>` and `stubcc.py run <program>`. It
#: reads `STUB <directive>` lines of its source, so each planted test states the behaviour it drives.
_STUB = '''
import os, sys, time
from pathlib import Path, PurePosixPath
op = sys.argv[1]
if op == "run":
    program = Path(sys.argv[2] + ".prog")
    if not program.is_file():
        sys.exit(3)
    lines = program.read_text(encoding="utf-8").splitlines()
    out = []
    for line in lines:
        word, _, rest = line.partition(" ")
        if word == "out":
            out.append(rest)
        elif word == "err":
            sys.stderr.write(rest + chr(10))
        elif word == "out-crlf":
            sys.stdout.buffer.write((rest + "   " + chr(13) + chr(10)).encode("utf-8"))
        elif word == "stdin":
            out.append("STDIN=" + repr(sys.stdin.read()))
        elif word == "printenv":
            out.append(rest + "=" + repr(os.environ.get(rest)))
        elif word == "run-hang":
            time.sleep(60)
        elif word == "run-flood":
            while True:
                sys.stdout.buffer.write(b"x" * 65536)
        elif word == "run-swell":
            held = []
            while len(held) < 128:   # 2 GiB at most, whatever becomes of the guard
                held.append(b"x" * (16 << 20))
                time.sleep(0.02)
            sys.exit(3)
        elif word == "run-fill":
            if not Path(os.environ["TMPDIR"]).resolve().is_relative_to(Path.cwd().resolve()):
                print("run-fill: TMPDIR is outside the working directory", file=sys.stderr)   # never outside the guard
                sys.exit(3)
            with open(os.path.join(os.environ["TMPDIR"], "fill"), "wb") as f:
                while True:
                    f.write(b"x" * 1048576)
                    f.flush()
        elif word == "tmpdir":
            inside = Path(os.environ["TMPDIR"]).resolve().parent == Path.cwd().resolve()
            out.append("TMP=" + ("INSIDE" if inside else os.environ["TMPDIR"]))
        elif word == "leave":
            Path(rest).write_text("x")
        elif word == "write":
            name, _, text = rest.partition(" ")
            Path(name).write_bytes(text.replace("|", chr(10)).encode("utf-8"))
        elif word == "absent":
            out.append("ABSENT" if not Path(rest).exists() else "PRESENT")
        elif word == "exit":
            sys.stdout.write("".join(o + chr(10) for o in out))
            sys.exit(int(rest))
    sys.stdout.write("".join(o + chr(10) for o in out))
    sys.exit(0)
source, program = sys.argv[2], sys.argv[3]
directives = [l.split("STUB ", 1)[1].strip() for l in Path(source).read_text(encoding="utf-8").splitlines() if "STUB " in l]
limit = os.environ.get("STUB_NAME_LIMIT")
if limit and len(Path(source).stem) > int(limit):
    print(source + ":1: error: file name too long", file=sys.stderr)
    sys.exit(1)
for d in directives:
    word, _, rest = d.partition(" ")
    if word == "diag":
        line, _, file = rest.partition(" ")
        print((file or source) + ":" + line + ": warning: flagged")
    elif word == "coded" or word == op + "-only":   # `coded <line> <severity> <code>`; flag-only, elements-only: under that operation alone
        line, severity, code = rest.split()
        print(source + ":" + line + ": " + severity + ": [" + code + "] said")
    elif word == "crash" and op != "run" or word == "crash-elements" and op == "elements":
        sys.exit(77)
    elif word == "own-report" and op in ("compile", "flag"):   # its own report of a fault, with the status of a refusal
        print("stubcc: please report this fault", file=sys.stderr)
        sys.exit(1)
    elif word == "remark" and op == "flag":   # what the compiler says of itself, at the line given
        print(source + ":" + rest + ": warning: a facility used here is not implemented")
    elif word == "hang" and op == "compile":
        time.sleep(60)
    elif word == "swell" and op == "compile":
        held = []
        while len(held) < 128:   # 2 GiB at most, whatever becomes of the guard
            held.append(b"x" * (16 << 20))
            time.sleep(0.02)
        sys.exit(3)
    elif word == "fill" and op == "compile":
        if not Path(os.environ["TMPDIR"]).resolve().is_relative_to(Path.cwd().resolve()):
            print("fill: TMPDIR is outside the working directory", file=sys.stderr)   # never write outside the guard
            sys.exit(3)
        with open(os.path.join(os.environ["TMPDIR"], "fill"), "wb") as f:
            while True:
                f.write(b"x" * 1048576)
                f.flush()
    elif word == "refuse-unlocated" and op == "flag":
        print(source + ": rejected, naming no line", file=sys.stderr)
        sys.exit(1)
    elif word == "refuse" and op == "compile":
        print(source + ":2: error: refused", file=sys.stderr)
        sys.exit(1)
    elif word == "asked" and sys.argv[4:] != rest.split():
        print("asked for " + " ".join(sys.argv[4:]) + ", not " + rest, file=sys.stderr)
        sys.exit(1)
    elif word == "need" and not Path(rest).is_file():
        print("missing declared file " + rest, file=sys.stderr)
        sys.exit(1)
    elif word == "env" and not os.environ.get(rest.split("=")[0], "").endswith(rest.split("=")[1]):
        print("no assign mapping " + rest, file=sys.stderr)
        sys.exit(1)
if op == "compile" and "no-program" not in directives:
    Path(program + ".prog").write_text("".join(d.partition(" ")[2] + chr(10) for d in directives if d.startswith("run ")),
                                       encoding="utf-8")
sys.exit(0)
'''

#: A stub compile worker (the adapter's `compile-server`, kb/Work PB6808): the protocol of config.CompileServer over the stub
#: compiler. It logs each request's arguments (so the self-test counts the compiles a run sent) and dies, unanswered, on a
#: source that says `STUB worker-dies`.
_SERVER = '''
import base64, contextlib, io, json, os, runpy, sys
from pathlib import Path
log = Path(sys.argv[1] + "." + str(os.getpid()))   # a file per worker: two processes appending to one file can overwrite each other on Windows
protocol = sys.stdout
for line in sys.stdin:
    request = json.loads(line)
    args, cwd, env = request["args"], request["cwd"], request["env"]
    with log.open("a", encoding="utf-8") as f:
        f.write(" ".join(args[1:]) + "\\n")
    text = "".join(Path(cwd, a).read_text(encoding="utf-8") for a in args if a.endswith(".cob") and Path(cwd, a).is_file())
    if "STUB worker-dies" in text:
        os._exit(9)
    if "STUB worker-swells" in text:
        import time
        held = []
        while len(held) < 128:   # 2 GiB at most, whatever becomes of the guard
            held.append(b"x" * (16 << 20))
            time.sleep(0.02)
        os._exit(3)
    for word, answer in (("worker-refuses", {"exit": 64, "stdout": "", "stderr": "", "refused": "no"}),
                         ("worker-floods", {"exit": 0, "stdout": "", "stderr": "", "overflowed": True})):
        if "STUB " + word in text:
            protocol.write(json.dumps(answer) + "\\n")
            protocol.flush()
            break
    else:
        answer = None
    if answer is not None:
        continue
    # In-process, as the real worker is: the request's directory and environment are set for it, and its output is captured.
    os.chdir(cwd)
    os.environ.clear()
    os.environ.update(env)
    out, err, code = io.StringIO(), io.StringIO(), 0
    sys.argv = args
    with contextlib.redirect_stdout(out), contextlib.redirect_stderr(err):
        try:
            runpy.run_path(args[0], run_name="__main__")
        except SystemExit as e:
            code = e.code or 0
    os.chdir(os.path.dirname(os.path.abspath(__file__)))
    protocol.write(json.dumps({"exit": code, "stdout": base64.b64encode(out.getvalue().encode()).decode(),
                               "stderr": base64.b64encode(err.getvalue().encode()).decode()}) + "\\n")
    protocol.flush()
'''

#: A hook that performs `run` itself (an adapter's Python hook, §5): it prints what the stub's program would, upper-cased.
_HOOK = '''
import subprocess
import config
def run(ctx):
    done = subprocess.run([ctx.placeholders["python"], ctx.placeholders["stub"], "run", ctx.placeholders["program"]],
                          cwd=ctx.work, env=ctx.environment, input=ctx.stdin if ctx.stdin is not None else b"",
                          capture_output=True, timeout=ctx.timeout)
    return config.Step(done.returncode, done.stdout.upper(), done.stderr)
def compile(ctx):
    # Declines every compile (None): the adapter's own compile command performs it.
    return None
'''


def _stub_adapter(name: str, stub: Path, **extra: Any) -> dict[str, Any]:
    adapter = {
        "compiler": name, "profile": "stub", "editions": {"85": "85", "2002": "2002", "2023": "2023"},
        "source-formats": {"fixed": [], "free": ["-free"], "default": []}, "implementor-names": {"SUITE-COMPUTER": "SUITE-COMPUTER"},
        "variables": {"stub": str(stub)}, "compile": ["{python}", "{stub}", "compile", "{source}", "{program}", "{source-format}"],
        "run": ["{python}", "{stub}", "run", "{program}"],
        "flag": ["{python}", "{stub}", "flag", "{source}", "{program}", "{source-format}"],
        "elements": ["{python}", "{stub}", "elements", "{source}", "{program}", "{source-format}"],
        "diagnostic": r"^(?P<file>[^:\s]+):(?P<line>[0-9]+): (?P<severity>error|warning)(?:: \[(?P<code>\w+)\])?",
        "crash-exit-codes": [77], "crash-report": "^stubcc: please report this", "compiler-remark": "is not implemented$",
        "termination": {"normal": [0], "error": [5, 6]}, "assign": {"environment": {"DD_{name}": "{path}"}},
    }
    adapter.update(extra)
    return adapter


def _repository(stub: Path, **changed: Any) -> dict[str, Any]:
    """The fields of a stub adapter whose compiler has the two mechanisms of the external repository, `changed` in place of some."""
    compile_unit = ["{python}", "{stub}", "compile", "{source}", "{program}", "{source-format}", "{repository-options}"]
    return {"compile": compile_unit, "flag": ["{python}", "{stub}", "flag", *compile_unit[3:]],
            "elements": ["{python}", "{stub}", "elements", *compile_unit[3:]], "repository": {
        "compile": compile_unit, "update": {"on": ["u+"], "off": ["u-"]}, "check": {"on": ["c+"], "off": ["c-"]}, **changed}}


def _entry(test_id: str, clause: str, expect: str = "accept", files: tuple[str, ...] = (), requires: tuple[str, ...] = (),
           words: tuple[str, ...] = (), outputs: dict[str, str] | None = None, items: tuple[int, ...] = (),
           line: int | tuple[int, ...] = (), control: str = "", kind: str = "directive", stdin: str | None = None,
           output_file: tuple[str, str] | None = None, environment: dict[str, str] | None = None,
           comparison: str = requires.EXACT, termination: str | None = None,
           compilations: tuple[tuple[str | None, bool, bool], ...] | None = None) -> dict[str, Any]:
    entry: dict[str, Any] = {"id": test_id, "clause": clause, "source": f"cases/{clause}/{test_id}.cob",
                             "source-format": "fixed", "rules": ["GR-1.1.1-1"],
                             "files": [f"cases/{clause}/{f}" for f in files], "requires": list(requires),
                             "words": list(words)}
    lines = [line] if isinstance(line, int) else list(line)
    if compilations is not None:
        entry["compilations"] = [{"file": f and f"cases/{clause}/{f}", "update": u, "check": k} for f, u, k in compilations]
    if expect == "accept":
        entry.update({"expect": "accept", "implementor-defined": list(items),
                      "expected-output": outputs if outputs is not None else {"": f"cases/{clause}/{test_id}.out"},
                      "comparison": comparison})
        if stdin is not None:
            entry["stdin"] = f"cases/{clause}/{stdin}"
        if output_file is not None:
            entry["output-file"] = {"name": output_file[0], "expected": f"cases/{clause}/{output_file[1]}"}
        if environment is not None:
            entry["environment"] = environment
        if control:
            entry.update({"flag": kind, "control": control})
        if lines:
            entry["lines"] = lines
        if termination is not None:
            entry["termination"] = termination
    else:
        entry.update({"expect": "flag", "flag": "syntax", "lines": lines, "control": control})
    return entry


def self_test() -> int:
    global FILE_LIMIT, MEMORY_LIMIT
    rc = 0
    limits = FILE_LIMIT, MEMORY_LIMIT
    # the file and memory guards' arms write megabytes and hold hundreds of them, not gigabytes
    FILE_LIMIT, MEMORY_LIMIT = 8 * 1024 * 1024, 512 * 1024 * 1024
    try:
        return _self_test(rc)
    finally:
        FILE_LIMIT, MEMORY_LIMIT = limits


def _self_test(rc: int) -> int:

    def check(name: str, ok: bool, got: object = None) -> None:
        nonlocal rc
        print(("  ok: " if ok else "  SELF-TEST FAILED: ") + name + ("" if ok else f" — got {got!r}"))
        rc |= 0 if ok else 1

    print("=== run.py --self-test ===")
    check("arm: normalize is CutRunner.Normalize (CR LF and LF end a line; a lone CR, NEL, FF, LS and PS do not; "
          "trailing spaces and trailing line ends go; inner spaces stay)",
          normalize("a  \r\nb\rc\u0085d \u000ce \n\n") == "a\nb\rc\u0085d \u000ce"
          and normalize(" x ] \n") == " x ]", normalize("a  \r\nb\rc\u0085d \u000ce \n\n"))
    fixture = json.loads((HARNESS / "normalization-fixture.json").read_text(encoding="utf-8"))
    wrong = [c["name"] for c in fixture["cases"] if normalize(c["input"]) != c["normalized"]]
    check("arm: normalize makes of each case of the fixture the text it states", not wrong, wrong)
    wrong = [f"{c['name']}, {kind}" for c in fixture["comparisons"] for kind in (requires.EXACT, requires.RESULT_LINES)
             if (difference(normalize(c["expected"]), normalize(c["actual"]), "x.out", kind) is None) != c[kind]]
    check("arm: difference judges each comparison of the fixture as it states, exactly and by result lines", not wrong, wrong)
    # kb/Work PB6825: the control a flag test names compiles once per (edition, control) for the whole run, from any thread, and a
    # control that does not compile refuses every flag test naming it alike from that one compile.
    class CountingRun(Run):
        def __init__(self, control_exit: int) -> None:
            super().__init__(root=Path("."), adapter=None, profile=None, variables={},  # type: ignore[arg-type]
                             tests={}, work=Path("."), timeout=1.0, keep=False)
            self.control_exit = control_exit
            self.operations: list[tuple[str, str]] = []

        def stage(self, entry: dict[str, Any], work: Path) -> tuple[str, str]:
            return entry["id"] + ".cob", entry["id"]

        def crashed(self, step: Step) -> bool:
            return False

        def diagnostics(self, step: Step, source: str, entry) -> list[Diagnostic]:
            return []

        def operation(self, op: str, edition: str, entry: dict[str, Any], work: Path, source: str, program: str) -> Step:
            self.operations.append((op, entry["id"]))   # list.append is atomic under the GIL
            return Step(self.control_exit if op == "compile" else 0)

    counting = CountingRun(control_exit=0)
    with ThreadPoolExecutor(8) as pool:
        answers = list(pool.map(lambda _: counting.control_compile("85", {"id": "ctl"}, Path("control"), "ctl.cob", "ctl"),
                                range(40)))
    check("arm: a control that compiles is compiled once for forty flag tests on eight threads",
          set(answers) == {(None, 0, ())} and counting.operations == [("compile", "ctl")], (set(answers), counting.operations))
    for edition, ident in [("85", "b"), ("2002", "ctl"), ("85", "ctl"), ("85", "b")]:
        counting.control_compile(edition, {"id": ident}, Path("control"), ident + ".cob", ident)
    check("arm: each distinct (edition, control) is compiled once",
          sorted(counting.operations) == [("compile", "b"), ("compile", "ctl"), ("compile", "ctl")], counting.operations)
    broken = CountingRun(control_exit=1)
    first = broken.control_compile("85", {"id": "bad"}, Path("control"), "bad.cob", "bad")
    check("arm: a control that does not compile answers every flag test alike from one compile",
          first == (None, 1, ())
          and broken.control_compile("85", {"id": "bad"}, Path("control"), "bad.cob", "bad") == first
          and broken.operations == [("compile", "bad")],
          (first, broken.operations))
    # --population runs every test of cases/ the wiseowl manifest holds at an edition, cleared or not; never a wiseowl/ test.
    with tempfile.TemporaryDirectory() as tmp:
        planted = Path(tmp)
        (planted / "wiseowl").mkdir()
        (planted / "wiseowl" / "manifest.json").write_text(json.dumps({"editions": {
            "2002": [{"id": "cleared", "tree": "cases", "in-suite": True}, {"id": "uncleared", "tree": "cases", "in-suite": False},
                     {"id": "own", "tree": "wiseowl", "in-suite": False}],
            "85": [{"id": "old", "tree": "cases", "in-suite": True}]}}), encoding="utf-8", newline="\n")
        got = load_population(planted, ["2002"], None)
        check("arm: --population holds every cases/ test at the chosen edition, cleared or not, and no wiseowl/ test",
              {e: sorted(ts) for e, ts in got.items()} == {"2002": ["cleared", "uncleared"]}, got)
        try:
            load_population(planted, ["2002"], {"own"})
            refused = False
        except UsageError:
            refused = True
        check("arm: --population refuses a --test the edition's population does not hold", refused)
    c = "1.1.1-Rule"
    stub_tests: dict[str, tuple[list[str], str | None, dict[str, Any]]] = {
        # id: (STUB directives, expected .out text or None, manifest entry)
        "passes": (["run out-crlf HELLO", "run out WORLD  "], "HELLO\nWORLD\n", _entry("passes", c)),
        "differs": (["run out HELLO"], "GOODBYE\n", _entry("differs", c)),
        "differs-ended": (["run err EC-SIZE-OVERFLOW ended the run", "run exit 7"], "GOODBYE\n", _entry("differs-ended", c)),
        # The entry's `comparison` reaches the judge (kb/Work PB9019): the same output, once by result lines and once exactly.
        "screen": (["run out PROMPT", "run out HELLO"], "HELLO\n", _entry("screen", c, comparison=requires.RESULT_LINES)),
        "no-screen": (["run out PROMPT", "run out HELLO"], "HELLO\n", _entry("no-screen", c)),
        "lower": (["run out hello"], "HELLO\n", _entry("lower", c)),
        "refused": (["refuse"], "x\n", _entry("refused", c)),
        "no-program": (["no-program"], "x\n", _entry("no-program", c)),
        "crashes": (["crash"], "x\n", _entry("crashes", c)),
        "stdin": (["run stdin"], "STDIN=''\n", _entry("stdin", c)),
        # A declared standard input (§3.1 `stdin`, kb/Work PB5755): the run is fed the file, byte for byte.
        "stdin-fed": (["run stdin"], "STDIN='L1\\nL2\\n'\n", _entry("stdin-fed", c, stdin="fed.in")),
        # A declared environment (§3.1 `environment`): the run's process holds the variable; another test's run, a compile
        # and the harness's own process do not.
        "env-set": (["run printenv STUB_ENV_VAR"], "STUB_ENV_VAR='T1'\n",
                    _entry("env-set", c, environment={"STUB_ENV_VAR": "T1"})),
        "env-unset": (["run printenv STUB_ENV_VAR"], "STUB_ENV_VAR=None\n", _entry("env-unset", c)),
        "env-compile-blind": (["env STUB_ENV_VAR=T1", "run out x"], "x\n",
                              _entry("env-compile-blind", c, environment={"STUB_ENV_VAR": "T1"})),
        # A declared output file (§3.1 `output-file`, kb/Work PB5765): judged after the process ends, in addition to stdout.
        "of-pass": (["run write R.DAT A|B"], "", _entry("of-pass", c, output_file=("R.DAT", "of-pass.exp"))),
        "of-differs": (["run write R.DAT A|C"], "", _entry("of-differs", c, output_file=("R.DAT", "of-pass.exp"))),
        "of-missing": (["run out SILENT"], "SILENT\n", _entry("of-missing", c, output_file=("R.DAT", "of-pass.exp"))),
        "of-no-expected": (["run write R.DAT A|B"], "", _entry("of-no-expected", c,
                                                                output_file=("R.DAT", "nothing-here.exp"))),
        "of-stdout": (["run out WRONG", "run write R.DAT A|B"], "RIGHT\n", _entry("of-stdout", c,
                                                                                output_file=("R.DAT", "of-pass.exp"))),
        "staged": (["need DATA1.dat", "env DD_DATA1=DATA1.dat", "run out OK"], "OK\n",
                   _entry("staged", c, files=("DATA1.dat",))),
        # a library text in a library folder keeps its library in the working directory (kb/Work PB5067)
        "staged-library": (["need LIB1/TEXT1.cpy", "run out OK"], "OK\n",
                           _entry("staged-library", c, files=("LIB1/TEXT1.cpy",))),
        "leaves": (["run leave LEFT.txt", "run absent LEFT.txt"], "PRESENT\n", _entry("leaves", c)),
        "fresh": (["run absent LEFT.txt"], "ABSENT\n", _entry("fresh", c)),
        "exit-status": (["run out DONE", "run exit 9"], "DONE\n", _entry("exit-status", c)),
        # A declared termination (§3.2 `termination`): the exit status, read as the adapter says (0 normal, 5 and 6 error).
        "ends-normal": (["run out DONE"], "DONE\n", _entry("ends-normal", c, termination="normal")),
        "ends-error": (["run out DONE", "run exit 6"], "DONE\n", _entry("ends-error", c, termination="error")),
        "ends-not-normal": (["run out DONE", "run exit 5"], "DONE\n", _entry("ends-not-normal", c, termination="normal")),
        "ends-not-error": (["run out DONE"], "DONE\n", _entry("ends-not-error", c, termination="error")),
        "ends-neither": (["run out DONE", "run exit 9"], "DONE\n", _entry("ends-neither", c, termination="error")),
        "ends-other-output": (["run out DOWN", "run exit 5"], "DONE\n", _entry("ends-other-output", c, termination="error")),
        "valued": (["run out TWO"], None, _entry("valued", c, items=(9,), outputs={
            "9=one": f"cases/{c}/valued.9=one.out", "9=two": f"cases/{c}/valued.9=two.out"})),
        "needs-module": (["run out x"], "x\n", _entry("needs-module", c, requires=("A.4.11",))),
        "needs-claimed": (["run out x"], "x\n", _entry("needs-claimed", c, requires=("A.4.4", "A.3-15"))),
        "reserved-word": (["run out x"], "x\n", _entry("reserved-word", c, words=("W-OK", "VENDORWORD"))),
        "named": (["run out x"], "x\n", {**_entry("named", c), "implementor-names": ["SUITE-COMPUTER"]}),
        "unnamed": (["run out x"], "x\n", {**_entry("unnamed", c), "implementor-names": ["SUITE-COMPUTER", "SUITE-LOCALE"]}),
        "a-very-long-test-identifier": (["run out LONG"], "LONG\n", _entry("a-very-long-test-identifier", c)),
        "control": (["run out ok"], "ok\n", _entry("control", c)),
        "flag-pass": (["diag 4"], None, _entry("flag-pass", c, "flag", line=4, control="control")),
        "flag-elsewhere": (["diag 9"], None, _entry("flag-elsewhere", c, "flag", line=4, control="control")),
        "flag-copybook": (["diag 4 CPY.cpy"], None, _entry("flag-copybook", c, "flag", line=4, control="control")),
        "flag-silent": ([], None, _entry("flag-silent", c, "flag", line=4, control="control")),
        # A refusal in words that name no line, the control translated, is a diagnosis; a silent refusal is none.
        "flag-unlocated": (["refuse-unlocated"], None, _entry("flag-unlocated", c, "flag", line=4, control="control")),
        "flag-crash": (["crash"], None, _entry("flag-crash", c, "flag", line=4, control="control")),
        "own-report": (["own-report"], "x\n", _entry("own-report", c)),
        "flag-own-report": (["own-report"], None, _entry("flag-own-report", c, "flag", line=4, control="control")),
        "flag-remark-marked": (["remark 4"], None, _entry("flag-remark-marked", c, "flag", line=4, control="control")),
        "flag-remark-away": (["remark 9"], None, _entry("flag-remark-away", c, "flag", line=4, control="control")),
        "flag-remark-and-away": (["remark 4", "diag 9"], None, _entry("flag-remark-and-away", c, "flag", line=4, control="control")),
        "weak-control": (["refuse"], "x\n", _entry("weak-control", c)),
        "flag-na": (["diag 4"], None, _entry("flag-na", c, "flag", line=4, control="weak-control")),
        # Kind `directive` (§3.2): an accepted test that must also draw a diagnostic at its marked line, one that its control does
        # not draw at its own. A compiler that ignores the directive says the same of both; one with a remark of its own at the
        # line passes when a flag of another severity or code comes beside it.
        "dir-control": (["run out ok"], "ok\n", _entry("dir-control", c, line=3)),
        "dir-noisy-control": (["diag 3", "run out ok"], "ok\n", _entry("dir-noisy-control", c, line=3)),
        "dir-pass": (["diag 4", "run out ok"], "ok\n", _entry("dir-pass", c, line=4, control="dir-control")),
        "dir-ignored": (["run out ok"], "ok\n", _entry("dir-ignored", c, line=4, control="dir-control")),
        "dir-elsewhere": (["diag 5", "run out ok"], "ok\n", _entry("dir-elsewhere", c, line=4, control="dir-control")),
        "dir-same-remark": (["diag 4", "run out ok"], "ok\n", _entry("dir-same-remark", c, line=4, control="dir-noisy-control")),
        "dir-remark-twice": (["diag 4", "diag 4", "run out ok"], "ok\n", _entry("dir-remark-twice", c, line=4, control="dir-noisy-control")),
        # A flagged line that holds an obsolete element (§3.2): what the compiler says of the element it says of the control too,
        # under the mechanism that flags, and however often it says it that is no flag of the violation.
        "obs-control": (["flag-only 3 warning W1", "run out ok"], "ok\n", _entry("obs-control", c, line=3)),
        "obs-alone": (["flag-only 4 warning W1"], None, _entry("obs-alone", c, "flag", line=4, control="obs-control")),
        "obs-twice": (["flag-only 4 warning W1", "flag-only 4 warning W1"], None, _entry("obs-twice", c, "flag", line=4, control="obs-control")),
        "obs-other-code": (["flag-only 4 warning W1", "flag-only 4 warning W2"], None,
                           _entry("obs-other-code", c, "flag", line=4, control="obs-control")),
        "obs-refused": (["flag-only 4 error W1"], None, _entry("obs-refused", c, "flag", line=4, control="obs-control")),
        "obs-unmarked": (["flag-only 4 warning W1"], None, _entry("obs-unmarked", c, "flag", line=4, control="control")),
        # An obsolete or archaic element (§3.2): the program is accepted and runs, and the compile that indicates such elements reports
        # it where it stands. What the ordinary compile reports there, or a report of its control too, is no flag.
        "element-control": (["elements-only 3 warning W9", "run out ok"], "ok\n", _entry("element-control", c, line=3)),
        "element-flagged": (["elements-only 4 warning W1", "run out ok"], "ok\n",
                            _entry("element-flagged", c, line=4, control="element-control", kind="obsolete")),
        "element-archaic": (["elements-only 4 warning W1", "run out ok"], "ok\n",
                            _entry("element-archaic", c, line=4, control="element-control", kind="archaic")),
        "element-silent": (["flag-only 4 warning W1", "compile-only 4 warning W1", "run out ok"], "ok\n",
                           _entry("element-silent", c, line=4, control="element-control", kind="obsolete")),
        "element-drawn-by-both": (["elements-only 4 warning W9", "run out ok"], "ok\n",
                                  _entry("element-drawn-by-both", c, line=4, control="element-control", kind="obsolete")),
        "element-refused": (["refuse", "elements-only 4 warning W1"], "ok\n",
                            _entry("element-refused", c, line=4, control="element-control", kind="obsolete")),
        "element-wrong-output": (["elements-only 4 warning W1", "run out no"], "ok\n",
                                 _entry("element-wrong-output", c, line=4, control="element-control", kind="obsolete")),
        "element-quiet-control": (["run out ok"], "ok\n", _entry("element-quiet-control", c, line=3)),
        "element-elsewhere": (["elements-only 3 warning W1", "run out ok"], "ok\n",
                              _entry("element-elsewhere", c, line=4, control="element-quiet-control", kind="obsolete")),
        "element-elsewhere-wrong-output": (["elements-only 3 warning W1", "run out no"], "ok\n",
                                           _entry("element-elsewhere-wrong-output", c, line=4, control="element-quiet-control", kind="obsolete")),
        "element-crash": (["crash-elements", "run out ok"], "ok\n",
                          _entry("element-crash", c, line=4, control="element-control", kind="obsolete")),
        # Two entries that disagree, each marked: a diagnostic at either is the flag, and one elsewhere is none.
        "conflict-first": (["diag 4"], None, _entry("conflict-first", c, "flag", line=(4, 7), control="control")),
        "conflict-second": (["diag 7"], None, _entry("conflict-second", c, "flag", line=(4, 7), control="control")),
        "conflict-between": (["diag 5"], None, _entry("conflict-between", c, "flag", line=(4, 7), control="control")),
        "dir-flag-beside-remark": (["diag 4", "coded 4 warning W2", "run out ok"], "ok\n",
                                   _entry("dir-flag-beside-remark", c, line=4, control="dir-noisy-control")),
        "dir-differs": (["diag 4", "run out no"], "ok\n", _entry("dir-differs", c, line=4, control="dir-control")),
        "dir-refused": (["diag 4", "refuse"], "ok\n", _entry("dir-refused", c, line=4, control="dir-control")),
        "dir-na": (["diag 4", "run out ok"], "ok\n", _entry("dir-na", c, line=4, control="weak-control")),
        # Several compilations (§3.1): each unit is compiled before the test's own source, in the same directory, with what its step
        # asks of the two mechanisms; a control makes its own compilations, and one whose unit fails did not compile.
        "repo-pass": (["asked u- c+", "need RU.prog", "run out ok"], "ok\n",
                      _entry("repo-pass", c, files=("RU.cbl",), compilations=(("RU.cbl", True, False), (None, False, True)))),
        "repo-bad": (["run out ok"], "ok\n",
                     _entry("repo-bad", c, files=("RU.cbl",), compilations=(("RU.cbl", False, False), (None, False, False)))),
        "repo-flag": (["asked u- c-", "diag 4"], None, _entry("repo-flag", c, "flag", line=4, control="repo-pass", files=("RV.cbl",),
                                                              compilations=(("RV.cbl", False, False), (None, False, False)))),
        "repo-flag-na": (["diag 4"], None, _entry("repo-flag-na", c, "flag", line=4, control="repo-bad", files=("RV.cbl",),
                                                  compilations=(("RV.cbl", False, False), (None, False, False)))),
        # A run that prints without end is ended at OUTPUT_LIMIT, NO VERDICT: under the default guard, so the verdict
        # never depends on how fast the host pushes 64 MiB through the pipe (kb/Work PB6562 review R1-1).
        "run-floods": (["run run-flood"], "x\n", _entry("run-floods", c)),
        # A compile or a run that writes files without end (in its temporary directory, where a runaway preprocessor
        # writes) is ended at FILE_LIMIT, NO VERDICT; the self-test lowers the limit so the arm writes megabytes, not a
        # gigabyte. Its temporary directory is inside its working directory, where the guard measures.
        "compile-fills": (["fill"], "x\n", _entry("compile-fills", c)),
        "run-fills": (["run run-fill"], "x\n", _entry("run-fills", c)),
        # A compile or a run that allocates without end is ended at MEMORY_LIMIT, NO VERDICT, which the self-test lowers.
        "compile-swells": (["swell"], "x\n", _entry("compile-swells", c)),
        "run-swells": (["run run-swell"], "x\n", _entry("run-swells", c)),
        "tmp-inside": (["run tmpdir"], "TMP=INSIDE\n", _entry("tmp-inside", c)),
    }
    # The hang arms run as a suite of their own, under a short hang guard: a stub that sleeps far beyond the guard is
    # NO VERDICT however loaded the host is. Every other arm runs under the default guard (HANG_GUARD), so no verdict
    # the self-test expects depends on how fast a process finishes (kb/Work PB1590).
    hang_tests: dict[str, tuple[list[str], str | None, dict[str, Any]]] = {
        "hangs": (["hang"], "x\n", _entry("hangs", c)),
        "run-hangs": (["run run-hang"], "x\n", _entry("run-hangs", c)),
        # A declared input larger than any pipe's buffer, which the program never reads: the guard still fires, the
        # write that feeds it never holding the harness (kb/Work PB6562 review R1-2).
        "run-hangs-fed": (["run run-hang"], "x\n", _entry("run-hangs-fed", c, stdin="big.in")),
    }
    expected = {
        "passes": PASS, "differs": FAIL, "differs-ended": FAIL, "lower": FAIL, "refused": FAIL, "no-program": FAIL, "crashes": NO_VERDICT,
        "screen": PASS, "no-screen": FAIL, "stdin": PASS, "stdin-fed": PASS, "env-set": PASS, "env-unset": PASS, "env-compile-blind": FAIL, "of-pass": PASS, "of-differs": FAIL, "of-missing": FAIL, "of-no-expected": FAIL,
        "of-stdout": FAIL, "staged": PASS, "staged-library": PASS, "leaves": PASS, "fresh": PASS,
        "ends-normal": PASS, "ends-error": PASS, "ends-not-normal": FAIL, "ends-not-error": FAIL, "ends-neither": FAIL, "ends-other-output": FAIL,
        "exit-status": PASS, "valued": PASS, "needs-module": NOT_APPLICABLE, "needs-claimed": PASS,
        "element-control": PASS, "element-flagged": PASS, "element-archaic": PASS, "element-silent": FAIL, "element-drawn-by-both": FAIL,
        "element-refused": FAIL, "element-wrong-output": FAIL, "element-quiet-control": PASS, "element-elsewhere": UNLOCATED,
        "element-elsewhere-wrong-output": FAIL, "element-crash": NO_VERDICT,
        "reserved-word": NOT_APPLICABLE, "named": PASS, "unnamed": NOT_APPLICABLE, "a-very-long-test-identifier": PASS, "control": PASS, "flag-pass": PASS,
        "flag-elsewhere": UNLOCATED, "flag-copybook": UNLOCATED, "flag-silent": FAIL, "flag-crash": NO_VERDICT,
        "flag-unlocated": UNLOCATED,
        "own-report": NO_VERDICT, "flag-own-report": NO_VERDICT, "flag-remark-marked": FAIL, "flag-remark-away": FAIL,
        "flag-remark-and-away": UNLOCATED,
        "dir-control": PASS, "dir-noisy-control": PASS, "dir-pass": PASS, "dir-ignored": FAIL, "dir-elsewhere": FAIL, "dir-same-remark": FAIL,
        "dir-remark-twice": FAIL, "obs-control": PASS, "obs-alone": FAIL, "obs-twice": FAIL, "obs-other-code": PASS, "obs-refused": PASS,
        "obs-unmarked": PASS, "conflict-first": PASS, "conflict-second": PASS, "conflict-between": UNLOCATED,
        "dir-flag-beside-remark": PASS, "dir-differs": FAIL, "dir-refused": FAIL, "dir-na": NOT_APPLICABLE,
        "weak-control": FAIL, "flag-na": NOT_APPLICABLE, "repo-pass": PASS, "repo-bad": FAIL, "repo-flag": PASS, "repo-flag-na": NOT_APPLICABLE, "run-floods": NO_VERDICT, "compile-fills": NO_VERDICT,
        "run-fills": NO_VERDICT, "compile-swells": NO_VERDICT, "run-swells": NO_VERDICT, "tmp-inside": PASS,
    }
    with tempfile.TemporaryDirectory() as d:
        root = Path(d)
        # The arms draw their stub processes' slots from a pool of their own, never the host's (kb/Work PB6807).
        os.environ[slots.CHILD_DIR_ENV] = str(root / "child-slots")
        stub = root / "stubcc.py"
        stub.write_text(_STUB, encoding="utf-8", newline="\n")
        for test_id, (directives, out, _) in {**stub_tests, **hang_tests}.items():
            folder = root / "cases" / c
            folder.mkdir(parents=True, exist_ok=True)
            (folder / f"{test_id}.cob").write_text("".join(f"      * STUB {x}\n" for x in directives), encoding="utf-8",
                                                                newline="\n")
            if out is not None:
                (folder / f"{test_id}.out").write_text(out, encoding="utf-8", newline="\n")
        (root / "cases" / c / "RU.cbl").write_text("      * STUB asked u+ c-\n", encoding="utf-8", newline="\n")
        (root / "cases" / c / "RV.cbl").write_text("      * STUB asked u- c-\n", encoding="utf-8", newline="\n")
        (root / "cases" / c / "DATA1.dat").write_text("data\n", encoding="utf-8", newline="\n")
        (root / "cases" / c / "fed.in").write_text("L1\nL2\n", encoding="utf-8", newline="\n")
        (root / "cases" / c / "big.in").write_bytes(b"x" * (4 * 1024 * 1024))
        (root / "cases" / c / "of-pass.exp").write_text("A\nB\n", encoding="utf-8", newline="\n")
        (root / "cases" / c / "LIB1").mkdir()
        (root / "cases" / c / "LIB1" / "TEXT1.cpy").write_text("       01  X PIC X.\n", encoding="utf-8", newline="\n")
        (root / "cases" / c / "valued.9=one.out").write_text("ONE\n", encoding="utf-8", newline="\n")
        (root / "cases" / c / "valued.9=two.out").write_text("TWO\n", encoding="utf-8", newline="\n")
        manifest = [entry for _, _, entry in stub_tests.values()]
        for e in ("85", "2023"):
            (root / "suites" / e).mkdir(parents=True)
            (root / "suites" / e / "manifest.json").write_text(json.dumps({"edition": e, "tests": manifest}),
                                                               encoding="utf-8", newline="\n")
        (root / "hang-suites" / "85").mkdir(parents=True)
        (root / "hang-suites" / "85" / "manifest.json").write_text(json.dumps(
            {"edition": "85", "tests": [entry for _, _, entry in hang_tests.values()]}), encoding="utf-8", newline="\n")
        (root / "adapters").mkdir()
        (root / "profiles").mkdir()
        (root / "adapters" / "stub.json").write_text(json.dumps(_stub_adapter(
            "stub", stub, **_repository(stub), **{"name-limit": 12, "environment": {"STUB_NAME_LIMIT": "12"}})), encoding="utf-8", newline="\n")
        profile = {"compiler": "stub", "editions": ["85", "2002"], "modules": {"A.4.4": "planted"},
                   "elements": {"A.3-15": "planted", "A.3-44": "planted"}, "implementor-defined": {"9": "two"},
                   "extra-reserved-words": {"85": ["VENDORWORD"]}}
        (root / "profiles" / "stub.json").write_text(json.dumps(profile), encoding="utf-8", newline="\n")
        out = root / "results"

        def quiet(args: list[str]) -> int:
            """One run of the harness on the planted tree, its printed report kept out of the self-test's output."""
            with contextlib.redirect_stdout(io.StringIO()):
                return main(args, root)

        def results_of(code: int) -> tuple[int, dict[str, Any]]:
            doc = json.loads((out / "results.json").read_text(encoding="utf-8")) if (out / "results.json").is_file() else {}
            return code, doc

        code, doc = results_of(quiet(["--compiler", "stub", "--out", str(out), "--jobs", "4"]))
        got = {(t["edition"], t["id"]): t["verdict"] for t in doc.get("tests", [])}
        verdicts85 = {i: v for (e, i), v in got.items() if e == "85"}
        verdicts2023 = {i: v for (e, i), v in got.items() if e == "2023"}
        for test_id, want in expected.items():
            check(f"arm: {test_id} is {want}", verdicts85.get(test_id) == want,
                  (verdicts85.get(test_id), next((t["reason"] for t in doc.get("tests", [])
                                                  if t["id"] == test_id and t["edition"] == "85"), None)))
        reasons = {t["id"]: t["reason"] for t in doc.get("tests", []) if t["edition"] == "85"}
        check("arm: a termination that is not the declared one names what the adapter reads from the exit status, and the output is judged first",
              reasons["ends-not-normal"] == "the termination is indicated as error, not normal; the program ended with exit 5"
              and reasons["ends-not-error"] == "the termination is indicated as normal, not error; the program ended with exit 0"
              and reasons["ends-neither"] == "the termination is indicated as neither normal nor error, not error; the program ended with exit 9"
              and reasons["ends-other-output"].startswith("the output differs"), {k: v for k, v in reasons.items() if k.startswith("ends-")})
        # --adapters: the adapter read from another directory is the same adapter (kb/Work PB6829: the replay adapter and its hook live in a test's scratch).
        elsewhere = root / "elsewhere"
        elsewhere.mkdir()
        shutil.copyfile(root / "adapters" / "stub.json", elsewhere / "stub.json")
        code2 = quiet(["--compiler", "stub", "--adapters", str(elsewhere), "--out", str(out / "e"), "--jobs", "4"])
        doc2 = json.loads((out / "e" / "results.json").read_text(encoding="utf-8")) if (out / "e" / "results.json").is_file() else {}
        check("arm: --adapters DIR reads the adapter from DIR and gives every test the same verdict",
              {(t["edition"], t["id"]): t["verdict"] for t in doc2.get("tests", [])} == got and code2 == code, code2)
        check("arm: a FAIL names the line that differs", "at line 1: expected 'GOODBYE', got 'HELLO'"
              in reasons.get("differs", ""), reasons.get("differs"))
        check("arm: a FAIL of a program that exited 0 with no error text says nothing of how it ended",
              "the program ended" not in reasons.get("differs", ""), reasons.get("differs"))
        check("arm: an output-differs FAIL names the program's exit status and its standard error (kb/Work PB6583)",
              "the program ended with exit 7, its standard error: EC-SIZE-OVERFLOW ended the run"
              in reasons.get("differs-ended", ""), reasons.get("differs-ended"))
        check("arm: a run that floods its output is ended at the limit, the reason naming it",
              "wrote more than 64 MiB (a runaway)" in reasons.get("run-floods", ""), reasons.get("run-floods"))
        check("arm: a compile that writes files without end is ended at the file limit, NO VERDICT naming it",
              "wrote more than 8 MiB of files (a runaway)" in reasons.get("compile-fills", ""), reasons.get("compile-fills"))
        check("arm: a run that writes files without end is ended at the file limit, NO VERDICT naming it",
              "the program wrote more than 8 MiB of files (a runaway)" in reasons.get("run-fills", ""),
              reasons.get("run-fills"))
        check("arm: a compile and a run that hold more memory than the limit are NO VERDICT, the reason saying so",
              "the compiler held more than 512 MiB of memory (a runaway)" in reasons.get("compile-swells", "")
              and "the program held more than 512 MiB of memory (a runaway)" in reasons.get("run-swells", ""),
              (reasons.get("compile-swells"), reasons.get("run-swells")))
        check("arm: a declared output file that differs FAILs naming the file and the line",
              "the output file R.DAT differs from cases/1.1.1-Rule/of-pass.exp at line 2: expected 'B', got 'C'"
              in reasons.get("of-differs", ""), reasons.get("of-differs"))
        check("arm: a declared output file the program did not write FAILs naming the file",
              "left no output file R.DAT" in reasons.get("of-missing", ""), reasons.get("of-missing"))
        check("arm: an absent expected file FAILs naming it, apart from the other two",
              "nothing-here.exp is absent" in reasons.get("of-no-expected", ""), reasons.get("of-no-expected"))
        check("arm: the standard output is still judged when an output file is declared",
              "differs from cases/1.1.1-Rule/of-stdout.out" in reasons.get("of-stdout", ""), reasons.get("of-stdout"))
        check("arm: a flagged FAIL names where the diagnostics were", "diagnostics at line(s) 9"
              in reasons.get("flag-elsewhere", ""), reasons.get("flag-elsewhere"))
        said = {t["id"]: t.get("diagnostics") for t in doc.get("tests", []) if t["edition"] == "85"}
        check("arm: an UNLOCATED verdict keeps what the compiler said, line for line, and no other verdict does",
              said.get("flag-elsewhere") and ":9: " in said["flag-elsewhere"][0] and said.get("flag-unlocated")
              and not said.get("flag-silent") and not said.get("flag-pass")
              and all(bool(t.get("diagnostics")) == (t["verdict"] == UNLOCATED) for t in doc.get("tests", [])),
              {k: v for k, v in said.items() if k.startswith("flag")})
        check("arm: a test that writes a placeholder the adapter gives no name is NOT APPLICABLE, the reason naming it",
              "it writes SUITE-LOCALE, for which" in reasons.get("unnamed", ""), reasons.get("unnamed"))
        check("arm: the edition the profile lacks is NOT APPLICABLE for every test",
              {v for (e, _), v in got.items() if e == "2023"} == {NOT_APPLICABLE}, {v for (e, _), v in got.items()})
        check("arm: totals per edition", doc.get("totals", {}).get("85") == {
            PASS: sum(v == PASS for v in expected.values()), FAIL: sum(v == FAIL for v in expected.values()),
            UNLOCATED: sum(v == UNLOCATED for v in expected.values()),
            NOT_APPLICABLE: sum(v == NOT_APPLICABLE for v in expected.values()),
            NO_VERDICT: sum(v == NO_VERDICT for v in expected.values())}, doc.get("totals"))
        check("arm: totals per clause", doc.get("clauses", {}).get("85", {}).get(c) == doc.get("totals", {}).get("85"),
              doc.get("clauses"))
        check("arm: no baseline and FAILs: RED, exit 1", code == 1, code)
        try:
            tree = ET.parse(out / "junit.xml").getroot()
            suite85 = next(s for s in tree if s.get("name") == "COBOL 85")
            check("arm: JUnit XML counts FAIL and UNLOCATED as failures, NO VERDICT as errors, NOT APPLICABLE as skipped",
                  (suite85.get("failures"), suite85.get("errors"), suite85.get("skipped"), suite85.get("tests"))
                  == (str(sum(v in (FAIL, UNLOCATED) for v in expected.values())), str(sum(v == NO_VERDICT for v in expected.values())),
                      str(sum(v == NOT_APPLICABLE for v in expected.values())), str(len(expected))),
                  dict(suite85.attrib))
        except (ET.ParseError, StopIteration, OSError) as e:
            check("arm: JUnit XML is well-formed", False, e)
        # A process that exceeds the hang guard is NO VERDICT, at compile and at run.
        code, doc = results_of(quiet(["--compiler", "stub", "--suites", str(root / "hang-suites"), "--out", str(out),
                                      "--hang-guard", "3"]))
        hung = {t["id"]: (t["verdict"], t["reason"]) for t in doc.get("tests", [])}
        for test_id in hang_tests:
            why = "exceeded the hang guard (3 s)"
            check(f"arm: {test_id} is {NO_VERDICT} ({why})", hung.get(test_id, ("", ""))[0] == NO_VERDICT
                  and why in hung[test_id][1], hung.get(test_id))
        # --keep: the working directory holds the staged source under the adapter's name limit (12 here). The run's
        # temp root is a directory this self-test owns, never the machine-wide one: a concurrent self-test on the
        # host (two gates' Linux legs share /tmp) would otherwise take this run's kept directory for its own and
        # remove it (kb/Work PB2922's rule: nothing counts or removes files of a shape in the shared temp directory).
        private = root / "tmp"
        private.mkdir()
        shared, tempfile.tempdir = tempfile.tempdir, str(private)
        try:
            quiet(["--compiler", "stub", "--out", str(out), "--editions", "85", "--test",
                   "a-very-long-test-identifier", "--test", "staged", "--keep"])
        finally:
            tempfile.tempdir = shared
        kept = sorted(private.glob("conformance-kept-*"))
        staged = kept[0] / "85" / "staged" if kept else Path("missing")
        check("arm: a kept working directory holds the source under the name limit and the declared files",
              len(kept) == 1 and (kept[0] / "85" / "a-very-long-test-identifier" / "a-very-long-.cob").is_file()
              and (staged / "DATA1.dat").is_file() and (staged / "staged.cob").is_file(),
              [str(p.relative_to(private)) for p in private.rglob("*")])

        # The computer-name placeholder (§3.3): the staged source carries the adapter's computer-name wherever the test
        # writes SUITE-COMPUTER in program text, and every other byte as the test holds it (a comment, a literal, the
        # sequence and identification areas, a Latin-1 byte, a CR LF ending); an adapter declaring the placeholder
        # itself stages the bytes unchanged, and a name the fixed form cannot hold inside column 72 is the harness's
        # refusal, never a moved margin.
        placed = root / "placeholder"
        (placed / "cases" / "c").mkdir(parents=True)
        held = "\n".join([
            "      *> SOURCE-COMPUTER. SUITE-COMPUTER.", "       IDENTIFICATION DIVISION.", "       PROGRAM-ID. P.",
            "       ENVIRONMENT DIVISION.", "       CONFIGURATION SECTION.",
            "       SOURCE-COMPUTER. SUITE-COMPUTER.".ljust(72) + "SEQ00001",
            "       OBJECT-COMPUTER. suite-computer.\r", "       PROCEDURE DIVISION.",
            '           DISPLAY "SUITE-COMPUTER \xe9" *> SUITE-COMPUTER', ""]).encode("latin-1")
        crowded = "\n".join(["       IDENTIFICATION DIVISION.", "       PROGRAM-ID. P.", "       ENVIRONMENT DIVISION.",
                             "       CONFIGURATION SECTION.",
                             "       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.", ""]).encode("latin-1")
        (placed / "cases" / "c" / "p.cob").write_bytes(held)
        (placed / "cases" / "c" / "q.cob").write_bytes(crowded)

        def staged_bytes(test_id: str, name: str) -> bytes | str:
            adapter = config.load_adapter(root / "adapters" / "stub.json")[0]
            assert adapter is not None
            run = Run(root=placed, adapter=dataclasses.replace(adapter, implementor_names={implementor_names.SUITE_COMPUTER: name}),
                      profile=None, variables={}, tests={}, work=placed, timeout=1.0, keep=False)  # type: ignore[arg-type]
            work = placed / f"work-{test_id}-{name}"
            entry = {"id": test_id, "source": f"cases/c/{test_id}.cob", "source-format": "fixed", "files": []}
            try:
                source, _ = run.stage(entry, work)
            except HarnessError as e:
                return str(e)
            return (work / source).read_bytes()

        want = held.replace(b"SOURCE-COMPUTER. SUITE-COMPUTER.".ljust(65), b"SOURCE-COMPUTER. HOST-9.".ljust(65)) \
            .replace(b"OBJECT-COMPUTER. suite-computer.", b"OBJECT-COMPUTER. HOST-9.")
        got = staged_bytes("p", "HOST-9")
        check("arm: the staged source names the adapter's computer-name in place of SUITE-COMPUTER, every other byte kept",
              got == want, got)
        got = staged_bytes("p", "SUITE-COMPUTER")
        check("arm: an adapter declaring SUITE-COMPUTER stages the test's bytes unchanged", got == held, got)
        got = staged_bytes("q", "C" * 30)
        check("arm: a computer-name carried past column 72 is the harness's refusal", "past column 72" in str(got), got)

        # A hook performs an operation (§5: a compiler that needs more supplies a Python hook).
        (root / "adapters" / "hooked.py").write_text(_HOOK, encoding="utf-8", newline="\n")
        hooked = _stub_adapter("hooked", stub, hook="hooked.py")
        del hooked["run"]
        (root / "adapters" / "hooked.json").write_text(json.dumps(hooked), encoding="utf-8", newline="\n")
        code, doc = results_of(quiet(["--compiler", "hooked", "--out", str(out), "--editions", "85", "--test", "passes",
                                     "--test", "lower"]))
        hv = {t["id"]: t["verdict"] for t in doc.get("tests", [])}
        check("arm: the hook's run() replaces the template (it upper-cases the output, so `lower` now PASSes)",
              hv == {"passes": PASS, "lower": PASS}, (hv, doc.get("tests")))
        check("arm: a hook's compile() that returns None declines it, and the adapter's compile command compiles (both translated)",
              all("translate" not in t["reason"] for t in doc.get("tests", [])), doc.get("tests"))
        # A declined operation with no template of its own is a harness error, never a silent verdict.
        (root / "adapters" / "declined.py").write_text("def run(ctx):\n    return None\n", encoding="utf-8", newline="\n")
        declined = _stub_adapter("declined", stub, hook="declined.py")
        del declined["run"]
        (root / "adapters" / "declined.json").write_text(json.dumps(declined), encoding="utf-8", newline="\n")
        code, doc = results_of(quiet(["--compiler", "declined", "--out", str(out), "--editions", "85", "--test", "passes"]))
        check("arm: a hook that declines an operation the adapter has no command for is NO VERDICT, naming it",
              [(t["verdict"], "declined" in t["reason"]) for t in doc.get("tests", [])] == [(NO_VERDICT, True)], doc.get("tests"))

        # The arguments of an edition (`edition-options`): its compiles and flag checks get them where the template says so, another
        # edition's get none, and an adapter whose template never asks for them is refused.
        plain = _stub_adapter("optioned", stub, editions={"85": "85", "2023": "23"}, **{"edition-options": {"85": ["-w=63", "-c"]}})
        optioned = {**plain, "compile": [*plain["compile"], "{edition-options}"], "flag": [*plain["flag"], "{edition-options}"],
                    "elements": [*plain["elements"], "{edition-options}"]}
        (root / "adapters" / "optioned.json").write_text(json.dumps(optioned), encoding="utf-8", newline="\n")
        loaded, problems = config.load_adapter(root / "adapters" / "optioned.json")
        check("arm: an edition's own arguments reach its compile and its flag check, and no other edition's",
              loaded is not None and [loaded.arguments(op, e, "fixed")[-3:] for op in ("compile", "flag") for e in ("85", "2023")]
              == [("{program}", "-w=63", "-c"), ("compile", "{source}", "{program}"),
                  ("{program}", "-w=63", "-c"), ("flag", "{source}", "{program}")], (problems, loaded and loaded.arguments("compile", "2023", "fixed")))
        (root / "adapters" / "optioned.json").write_text(json.dumps({**plain, "edition-options": {"85": ["-c"], "2002": ["{x}"]}}),
                                                        encoding="utf-8", newline="\n")
        _, problems = config.load_adapter(root / "adapters" / "optioned.json")
        check("arm: arguments no template asks for, of an edition the adapter does not run, or with a placeholder are refused",
              [s in "\n".join(problems) for s in ("compile has no {edition-options}", "flag has no {edition-options}",
                                                  "names the edition '2002'", "uses {x}")] == [True] * 4, problems)

        # The arguments of a reference format (`source-formats`, §3.1): `default` gets those of the standard's default, and an adapter
        # that leaves one out, gives two forms the same ones, or has no place for them is refused.
        formats = {"fixed": ["-f", "x"], "free": ["-f", "r"], "default": []}
        (root / "adapters" / "formatted.json").write_text(json.dumps(_stub_adapter("formatted", stub, **{"source-formats": formats})),
                                                          encoding="utf-8", newline="\n")
        loaded, problems = config.load_adapter(root / "adapters" / "formatted.json")
        check("arm: a compile gets the arguments of its test's reference format, and none where the test states none",
              loaded is not None and [loaded.arguments("compile", "85", s)[4:] for s in config.SOURCE_FORMATS]
              == [("{program}", "-f", "x"), ("{program}", "-f", "r"), ("{program}",)], problems)
        refused = []
        for change in ({"source-formats": {"fixed": [], "free": ["-free"]}}, {"source-formats": {**formats, "free": ["-f", "x"]}},
                       {"source-formats": {**formats, "fixed": ["{std}"]}}, {"flag": ["{python}", "{stub}", "flag", "{source}"]}):
            (root / "adapters" / "formatted.json").write_text(json.dumps(_stub_adapter("formatted", stub, **change)), encoding="utf-8",
                                                              newline="\n")
            refused.append(sum("source-formats" in p for p in config.load_adapter(root / "adapters" / "formatted.json")[1]))
        check("arm: source-formats without `default`, with one spelling of two forms, with a placeholder or with no place is refused",
              refused == [1] * 4, refused)

        # The default locales of a run (`default-locales`, §3.1).
        def localed(**locales: Any) -> tuple[config.Adapter | None, list[str]]:
            (root / "adapters" / "localed.json").write_text(json.dumps(_stub_adapter("localed", stub, **{
                "implementor-names": {"SUITE-LOCALE": '"aa"', "SUITE-LOCALE-2": '"bb"'}, "default-locales": locales})),
                encoding="utf-8", newline="\n")
            return config.load_adapter(root / "adapters" / "localed.json")

        loaded, problems = localed(user={"U": "{locale}.x"}, system={"S": "{locale}"})
        check("arm: a run gets each default locale its test asks for by the adapter's own variables",
              loaded is not None and loaded.locale_environment({"user": "SUITE-LOCALE-2", "system": "SUITE-LOCALE"}) == {"U": "bb.x", "S": "aa"},
              problems)
        check("arm: default-locales with one default, one environment for both or a value that is no locale is refused",
              [len(localed(**x)[1]) for x in ({"user": {"U": "{locale}"}}, {"user": {"U": "{locale}"}, "system": {"U": "{locale}"}},
                                              {"user": {"U": "{locale}"}, "system": {"S": "x"}})] == [1] * 3)
        plain_adapter, _ = config.load_adapter(root / "adapters" / "stub.json")
        stub_profile, _ = config.load_profile(root / "profiles" / "stub.json")
        asks = {**_entry("passes", "1.1.1-Rule"), "default-locales": {"user": "SUITE-COMPUTER", "system": "SUITE-COMPUTER"}}
        why = stub_profile.declines("85", asks, plain_adapter)
        check("arm: a test that asks for them is NOT APPLICABLE to an adapter without them", why is not None and "default locale" in why, why)

        # A site in a library text (§3.2): the text's own line or the COPY statement's, by the file each diagnostic names.
        here = Run(root, plain_adapter, stub_profile, {}, {}, root / "sites", 1.0, False)
        copying = {**_entry("t", "c", "flag", ("B.cpy", "LIB/B.cpy"), line=4, control="k"), "library-lines": {"LIB/B.cpy": [2]}}
        said = config.Step(1, "\n".join(("t.cob:4: error: [E1]", "x/LIB\\B.cpy:2: error: [E2]", "B.cpy:2: error: [E3]",
                                         "other.cpy:4: error: [E4]")).encode())
        reported = here.diagnostics(said, "t.cob", copying)
        check("arm: a diagnostic is read with its file: the source, or the declared file its path ends in, and one of another file stands at line 0",
              sorted((d.file, d.line, d.kind[1]) for d in reported) == [("", 0, "E4"), ("", 4, "E1"), ("B.cpy", 2, "E3"), ("LIB/B.cpy", 2, "E2")],
              reported)
        check("arm: a site in a library text is the marked line there and the COPY statement's line",
              kinds_at(site_of(copying), reported) == {("error", "E1"), ("error", "E2")}
              and away_from(site_of(copying), reported) == {("error", "E3"): 1, ("error", "E4"): 1}
              and Run.not_flagged(copying, [d for d in reported if d.file == "B.cpy"], NOTHING) is not None, kinds_at(site_of(copying), reported))

        # A construct that is never closed (`unclosed`, §3.2): reported where it opens or at a later line of its text, less what the
        # control draws from its own place on; before the place, and in another file, a diagnostic is none of it.
        open_at = {**_entry("t", "c", "flag", line=4, control="k"), "unclosed": True}
        late, early, elsewhere = (config.Step(0, f"{x}: error: [E1]".encode()) for x in ("t.cob:9", "t.cob:3", "other.cpy:9"))
        late, early, elsewhere = (here.diagnostics(x, "t.cob", open_at) for x in (late, early, elsewhere))
        check("arm: an unclosed construct is flagged at any later line, unless its control draws the same there",
              [Run.not_flagged(open_at, x, known) is None for x, known in ((late, NOTHING), (early, NOTHING), (elsewhere, NOTHING),
                                                                          (late, frozenset({("error", "E1")})))] == [True, False, False, False])
        check("arm: ... and only a diagnostic before the place or in another file is away from it",
              [sum(away_from(site_of(open_at), x, True).values()) for x in (late, early, elsewhere)] == [0, 1, 1])
        check("arm: ... and at its marked line alone where the test does not say so",
              Run.not_flagged({k: v for k, v in open_at.items() if k != "unclosed"}, late, NOTHING) is not None)
        in_library = {**open_at, "library-lines": {"B.cpy": [2]}, "files": [{"at": "B.cpy", "path": "c/B.cpy"}]}
        check("arm: in a library text the later lines are those of the text", kinds_at(site_of(in_library), [
            Diagnostic(1, ("1",), "B.cpy"), Diagnostic(3, ("3",), "B.cpy"), Diagnostic(3, ("0",))], True) == {("3",)})

        # The adapter's names are written over the placeholders of the files the manifest names (§3.3), and no other file is touched.
        folder = root / "cases" / "c"
        folder.mkdir(parents=True, exist_ok=True)
        for name, text in (("t.cob", "       COPY L."), ("L.cpy", "       SUITE-COMPUTER"), ("D.dat", "'suite-computer'"), ("K.dat", "SUITE-COMPUTER"),
                           ("IN.txt", "SUITE-COMPUTER")):
            (folder / name).write_text(text, encoding="utf-8", newline="\n")
        named = dataclasses.replace(here, adapter=dataclasses.replace(plain_adapter, implementor_names={"SUITE-COMPUTER": "HOST-9"}))
        holds = {**_entry("t", "c", files=("L.cpy", "D.dat", "K.dat"), stdin="IN.txt"),
                 "placeholders-in": {"cases/c/L.cpy": "fixed", "cases/c/D.dat": "data", "cases/c/IN.txt": "data"}}
        named.stage(holds, root / "sites" / "names")
        check("arm: a library text and a data file get the adapter's name for a placeholder, and a file the manifest does not name is copied",
              [(root / "sites" / "names" / n).read_text(encoding="utf-8") for n in ("L.cpy", "D.dat", "K.dat")] + [named.content(holds, holds["stdin"])]
              == ["       HOST-9", "'HOST-9'", "SUITE-COMPUTER", b"HOST-9"])
        shutil.rmtree(folder)

        # An adapter's `repository` (§5): without it a test of several compilations is NOT APPLICABLE, and a malformed one is refused.
        (root / "adapters" / "apart.json").write_text(json.dumps(_stub_adapter("apart", stub)), encoding="utf-8", newline="\n")
        code, doc = results_of(quiet(["--compiler", "apart", "--out", str(out), "--editions", "85", "--test", "repo-pass", "--test", "passes"]))
        check("arm: a test of several compilations is NOT APPLICABLE to a compiler whose adapter names no mechanism, and no other test is",
              {t["id"]: t["verdict"] for t in doc.get("tests", [])} == {"repo-pass": NOT_APPLICABLE, "passes": PASS}, doc.get("tests"))

        def mechanisms(**extra: Any) -> str:
            (root / "adapters" / "apart.json").write_text(json.dumps(_stub_adapter("apart", stub, **extra)), encoding="utf-8", newline="\n")
            return " | ".join(config.load_adapter(root / "adapters" / "apart.json")[1])

        fields = _repository(stub)
        got_problems = [mechanisms(**fields), mechanisms(repository=fields["repository"]),
                        mechanisms(**{k: v for k, v in fields.items() if k != "repository"}),
                        mechanisms(**_repository(stub, check={"on": ["c"], "off": ["c"]})), mechanisms(**_repository(stub, update={"on": ["u"]})),
                        mechanisms(**_repository(stub, update={"on": ["{x}"], "off": []}))]
        check("arm: a repository no template asks for, a template that asks for none, one choice for on and off, a missing choice and an "
              "unknown placeholder are refused",
              got_problems[0] == "" and all(want in got for want, got in zip(
                  ("compile has no {repository-options}", "and the adapter no repository", "asks for check on and off with the same arguments",
                   'repository is {"compile"', "repository uses {x}"), got_problems[1:])), got_problems)

        # An adapter's `termination` (§3.2): both ends, each by one exit status or more, none of them a crash's; stated where the
        # profile claims the element and nowhere else.
        claims = root / "claims"
        for folder in ("adapters", "profiles"):
            (claims / folder).mkdir(parents=True)

        def adapted(termination: Any, elements: dict[str, str]) -> str:
            raw = _stub_adapter("stub", stub, termination=termination)
            if termination is None:
                del raw["termination"]
            (claims / "adapters" / "stub.json").write_text(json.dumps(raw), encoding="utf-8", newline="\n")
            (claims / "profiles" / "stub.json").write_text(json.dumps({"compiler": "stub", "editions": ["85"], "elements": elements}),
                                                           encoding="utf-8", newline="\n")
            return " | ".join(m for _, m in config.check_tree(claims, ["85", "2002", "2023"], frozenset({"A.3-44"}), {}, {}, {}))

        claimed = {"A.3-44": "planted"}
        ends = {"normal": [0], "error": [1]}
        both = [adapted(ends, claimed), adapted(None, {})]
        check("arm: a termination is stated with the claim, or neither is", both == ["", ""], both)
        lone = [adapted(None, claimed), adapted(ends, {})]
        check("arm: ... the claim without it, and it without the claim, are refused",
              all("the profile claims A.3-44, and nowhere else" in m for m in lone), lone)
        shapes = [adapted(t, claimed) for t in ({"normal": [0]}, {"normal": [0], "error": []}, {"normal": [0], "error": ["1"]},
                                                {"normal": 0, "error": [1]}, [0, 1])]
        check("arm: ... one that lacks an end, lists none or lists no integers is refused",
              all("termination maps normal and error" in m for m in shapes), shapes)
        shared = [adapted(t, claimed) for t in ({"normal": [0], "error": [0, 1]}, {"normal": [0], "error": [77]})]
        check("arm: ... an exit status of both ends, or of a crash, is refused", all("indicates one termination" in m for m in shared), shared)

        # The warm compile worker (kb/Work PB6808): the same verdicts as cold processes, a worker that dies ends only its request,
        # and a control is compiled once per run.
        server = root / "stubserver.py"
        server.write_text(_SERVER, encoding="utf-8", newline="\n")
        requests = root / "requests.log"
        served = _stub_adapter("served", stub, **_repository(stub), **{"name-limit": 12, "environment": {"STUB_NAME_LIMIT": "12"},
                                                  "compile-server": {"command": ["{python}", "{server}", "{log}"],
                                                                     "operations": ["compile", "flag", "elements"]}})
        served["variables"].update({"server": str(server), "log": str(requests)})
        (root / "adapters" / "served.json").write_text(json.dumps(served), encoding="utf-8", newline="\n")
        (root / "profiles" / "served.json").write_text(json.dumps(profile), encoding="utf-8", newline="\n")
        code, doc = results_of(quiet(["--compiler", "served", "--out", str(out), "--jobs", "4", "--compile-workers", "2"]))
        servedv = {t["id"]: t["verdict"] for t in doc.get("tests", []) if t["edition"] == "85"}
        check("arm: every verdict through the warm workers is the verdict of a cold process", servedv == verdicts85,
              {i: (v, verdicts85.get(i)) for i, v in servedv.items() if v != verdicts85.get(i)})
        sent = [l for f in sorted(root.glob("requests.log.*")) for l in f.read_text(encoding="utf-8").splitlines()]
        check("arm: a flagged test's control is compiled once per run (the control's own test and its flagged tests' one)",
              sum(1 for r in sent if r.startswith("compile control.cob")) == 2
              and sum(1 for r in sent if r.startswith("compile weak-control.cob")) == 2,
              [r for r in sent if "control.cob" in r])
        check("arm: only compiles go to a worker (run never does)", not any(" run " in f" {r} " for r in sent), sent[:3])
        for f in root.glob("requests.log.*"):
            f.unlink()
        code, doc = results_of(quiet(["--compiler", "served", "--out", str(out), "--jobs", "4", "--compile-workers", "0"]))
        check("arm: --compile-workers 0 starts no worker and gives the same verdicts",
              not list(root.glob("requests.log.*")) and {t["id"]: t["verdict"] for t in doc.get("tests", []) if t["edition"] == "85"} == verdicts85)
        (root / "cases" / c / "worker-dies.cob").write_text("      * STUB worker-dies\n", encoding="utf-8", newline="\n")
        (root / "cases" / c / "worker-dies.out").write_text("x\n", encoding="utf-8", newline="\n")
        for word in ("worker-refuses", "worker-floods", "worker-swells"):
            (root / "cases" / c / f"{word}.cob").write_text(f"      * STUB {word}\n", encoding="utf-8", newline="\n")
            (root / "cases" / c / f"{word}.out").write_text("x\n", encoding="utf-8", newline="\n")
        dies = [_entry("worker-dies", c), _entry("worker-refuses", c), _entry("worker-floods", c), _entry("worker-swells", c),
                stub_tests["passes"][2],
                stub_tests["flag-pass"][2], stub_tests["control"][2]]
        (root / "served-suites" / "85").mkdir(parents=True)
        (root / "served-suites" / "85" / "manifest.json").write_text(json.dumps({"edition": "85", "tests": dies}),
                                                                       encoding="utf-8", newline="\n")
        code, doc = results_of(quiet(["--compiler", "served", "--suites", str(root / "served-suites"), "--out", str(out),
                                      "--jobs", "1", "--compile-workers", "1"]))
        died = {t["id"]: (t["verdict"], t["reason"]) for t in doc.get("tests", [])}
        check("arm: a compile that kills its worker is NO VERDICT, the reason saying so",
              died.get("worker-dies", ("", ""))[0] == NO_VERDICT and "its compile worker ended (exit 9)" in died["worker-dies"][1],
              died.get("worker-dies"))
        check("arm: a request the worker refuses is NO VERDICT, never read as a compile's exit status",
              died.get("worker-refuses", ("", ""))[0] == NO_VERDICT and "refused the request: no" in died["worker-refuses"][1],
              died.get("worker-refuses"))
        check("arm: a compile whose output passes the limit is NO VERDICT, the reason naming the runaway",
              died.get("worker-floods", ("", ""))[0] == NO_VERDICT and "wrote more than 64 MiB (a runaway)" in died["worker-floods"][1],
              died.get("worker-floods"))
        check("arm: a compile whose worker holds more memory than the limit is NO VERDICT, the reason naming the runaway",
              died.get("worker-swells", ("", ""))[0] == NO_VERDICT and "held more than 512 MiB of memory" in died["worker-swells"][1],
              died.get("worker-swells"))
        check("arm: the tests after a dead worker get a fresh one and keep their verdicts",
              [died.get(i, ("",))[0] for i in ("passes", "flag-pass", "control")] == [PASS, PASS, PASS], died)
        hangs = [hang_tests["hangs"][2], stub_tests["passes"][2]]
        (root / "served-hang-suites" / "85").mkdir(parents=True)
        (root / "served-hang-suites" / "85" / "manifest.json").write_text(json.dumps({"edition": "85", "tests": hangs}),
                                                                            encoding="utf-8", newline="\n")
        code, doc = results_of(quiet(["--compiler", "served", "--suites", str(root / "served-hang-suites"), "--out", str(out),
                                      "--jobs", "1", "--compile-workers", "1", "--hang-guard", "3"]))
        hung = {t["id"]: (t["verdict"], t["reason"]) for t in doc.get("tests", [])}
        check("arm: a worker that does not answer within the hang guard is ended, that compile NO VERDICT, the next test judged",
              hung.get("hangs", ("", ""))[0] == NO_VERDICT and "exceeded the hang guard (3 s)" in hung["hangs"][1]
              and hung.get("passes", ("",))[0] == PASS, hung)

        # A compile request holds one slot of the host-wide child budget while its worker compiles it (kb/Work PB6807): with a
        # pool of one slot, the slot is taken for the whole request and free again after it.
        class _SlotProbe:
            def __init__(self):
                self.held_during: list[bool] = []

            def request(self, args, cwd, environment, timeout) -> Step:
                probe = _child_slots.try_acquire("self-test probe", 1)
                self.held_during.append(probe is None)
                if probe is not None:
                    probe.release()
                return Step(0)

        global _child_slots
        (root / "worker-slots").mkdir()
        saved_slots, _child_slots = _child_slots, slots.ChildSlots(root / "worker-slots", cap=1)
        try:
            probe_pool = WorkerPool(None, ("unused",), 1)   # type: ignore[arg-type]  (the server is only carried)
            fake = _SlotProbe()
            probe_pool._idle, probe_pool._all = queue.Queue(), []
            probe_pool._idle.put(fake)   # type: ignore[arg-type]
            for _ in range(2):
                probe_pool.request(["x.cob"], root, {}, 5.0)
            after = _child_slots.try_acquire("self-test probe", 1)
            check("arm: a warm worker's compile request holds a slot of the host-wide child budget, and frees it after",
                  fake.held_during == [True, True] and after is not None, (fake.held_during, after))
            if after is not None:
                after.release()
        finally:
            _child_slots = saved_slots

        # The baseline and the CHANGES (§5).
        whole = ["--compiler", "stub", "--out", str(out)]
        small = whole + ["--editions", "85"]
        code = quiet(whole + ["--record-baseline"])
        recorded, problems = config.load_baseline(root, "stub")
        check("arm: --record-baseline writes every verdict of the run", code == 0 and not problems
              and recorded == {"85": verdicts85, "2023": verdicts2023}, (code, problems, recorded))
        check("arm: ... one file per test and edition, its verdict on one line",
              (root / "baselines" / "stub" / "85" / "passes.json").read_text(encoding="utf-8")
              == json.dumps({"verdict": verdicts85["passes"]}) + "\n")
        config.write_baseline(root, "stub", {"85": {"passes": FAIL}, "2023": {**verdicts2023, "passes": FAIL}})
        check("arm: a baseline written with fewer tests holds no file of the others",
              sorted(f.name for f in (root / "baselines" / "stub" / "85").iterdir()) == ["passes.json"])
        code = quiet(small + ["--record-baseline"])
        recorded, problems = config.load_baseline(root, "stub")
        check("arm: --record-baseline with --editions re-records only the editions it ran and keeps the others",
              code == 0 and not problems and recorded == {"85": verdicts85, "2023": {**verdicts2023, "passes": FAIL}},
              (code, problems, recorded))
        config.write_baseline(root, "stub", {"85": verdicts85, "2023": verdicts2023})
        recorded = {"85": dict(verdicts85), "2023": dict(verdicts2023)}
        code, doc = results_of(quiet(small))
        check("arm: a run equal to its baseline is GREEN with no CHANGES despite its FAILs",
              code == 0 and not any(doc["changes"][k] for k in doc["changes"]), (code, doc.get("changes")))
        (root / "cases" / c / "passes.out").write_text("CHANGED\n", encoding="utf-8", newline="\n")
        (root / "cases" / c / "differs.out").write_text("HELLO\n", encoding="utf-8", newline="\n")
        code, doc = results_of(quiet(small))
        ch = doc.get("changes", {})
        check("arm: a lost PASS is a regression and RED", code == 1 and [r["id"] for r in ch.get("regression", [])]
              == ["passes"], (code, ch))
        check("arm: a gained PASS is an improvement", [r["id"] for r in ch.get("improvement", [])] == ["differs"], ch)
        recorded["85"]["gone"] = PASS
        config.write_baseline(root, "stub", recorded)
        code, doc = results_of(quiet(small))
        check("arm: a recorded test that no longer runs is reported not-run",
              [r["id"] for r in doc.get("changes", {}).get("not-run", [])] == ["gone"], doc.get("changes"))
        check("arm: --record-baseline with --test is a usage error (2)",
              quiet(small + ["--record-baseline", "--test", "passes"]) == 2)
        check("arm: an unknown --set is a usage error (2)", quiet(small + ["--set", "nope=1"]) == 2)

        # A compiler that does not start is NO VERDICT, never FAIL.
        broken = _stub_adapter("broken", stub)
        broken["compile"] = [str(root / "no-such-compiler"), "{source}", "{source-format}"]
        (root / "adapters" / "broken.json").write_text(json.dumps(broken), encoding="utf-8", newline="\n")
        code, doc = results_of(quiet(["--compiler", "broken", "--out", str(out), "--editions", "85", "--test", "passes"]))
        check("arm: a compiler that does not start is NO VERDICT",
              [t["verdict"] for t in doc.get("tests", [])] == [NO_VERDICT] and "did not start"
              in doc["tests"][0]["reason"], doc.get("tests"))

        # The profile must state the value of every A.1 item a test depends on.
        (root / "profiles" / "stub.json").write_text(json.dumps({**profile, "implementor-defined": {}}),
                                                     encoding="utf-8", newline="\n")
        check("arm: a profile with no value of an A.1 item a test needs is a configuration error (2)",
              quiet(small) == 2)
        (root / "profiles" / "stub.json").write_text(json.dumps(profile), encoding="utf-8", newline="\n")
        check("arm: a missing suite manifest is a usage error (2)", quiet(whole + ["--editions", "2014"]) == 2)
        (root / "suites" / "2014").mkdir()
        (root / "suites" / "2014" / "manifest.json").write_text(json.dumps({"edition": "2014", "tests": []}),
                                                                 encoding="utf-8", newline="\n")
        check("arm: a run over suites holding no test is a usage error (2), never GREEN",
              quiet(whole + ["--editions", "2014"]) == 2)
        (root / "suites" / "2014" / "manifest.json").write_text("{not json", encoding="utf-8", newline="\n")
        check("arm: a run of another version records no baseline (2)", quiet(whole + ["--version", "3.3.0", "--record-baseline"]) == 2)
        # Another version: the claims of its release line apply, and no baseline of the record's version is compared with it.
        lined = {**profile, "versions": {"3.3": {"A.4.11": "planted"}}}
        (root / "profiles" / "stub.json").write_text(json.dumps(lined), encoding="utf-8", newline="\n")
        at = {}
        for v in ("3.2.0", "3.3.0"):
            _, doc = results_of(quiet(small + ["--test", "needs-module", "--version", v]))
            at[v] = [t["verdict"] for t in doc.get("tests", [])]
        (root / "profiles" / "stub.json").write_text(json.dumps(profile), encoding="utf-8", newline="\n")
        check("arm: a claim of a release line makes its tests apply to a build of that line only",
              at == {"3.2.0": [NOT_APPLICABLE], "3.3.0": [PASS]}, at)
        check("arm: an unreadable manifest is a usage error (2)", quiet(whole + ["--editions", "2014"]) == 2)
        shutil.rmtree(root / "suites" / "2014")

        # The configuration formats (config.py), as the generator's audit checks them.
        bad_adapter = _stub_adapter("bad", stub, **{"compile": ["{nope}"], "diagnostic": "no-line-group",
                                                     "implementor-names": {"SUITE-COMPUTER": "-HOST"}})
        (root / "adapters" / "bad.json").write_text(json.dumps(bad_adapter), encoding="utf-8", newline="\n")
        (root / "profiles" / "lax.json").write_text(json.dumps(
            {"compiler": "lax", "editions": ["2002", "85"], "modules": {"A.4.99": "x", "A.3-1": "y"},
             "implementor-defined": {"9": "three"}}), encoding="utf-8", newline="\n")
        (root / "baselines" / "orphan" / "85").mkdir(parents=True)
        (root / "baselines" / "orphan" / "85" / "ghost.json").write_text(json.dumps({"verdict": "MAYBE"}), encoding="utf-8",
                                                                         newline="\n")
        (root / "baselines" / "retired.json").write_text(json.dumps(
            {"compiler": "retired", "verdicts": {"85": {"ghost": "PASS"}}}), encoding="utf-8", newline="\n")
        recorded = config.load_baselines(root)
        found = [f"{p}: {m}" for p, m in config.check_tree(root, ["85", "2002", "2014", "2023"],
                                                            frozenset({"A.4.4", "A.4.11", "A.3-15", "A.3-44"}), {9: ("one", "two")},
                                                            {"85": set(expected) - {"gone"}, "2023": set(expected)},
                                                            recorded)]
        for needle in ("adapters/bad.json: compile uses {nope}", "adapters/bad.json: diagnostic is a regular expression",
                       "adapters/bad.json: implementor-names: SUITE-COMPUTER is a computer-name",
                       "profiles/lax.json: editions are listed in ascending order",
                       "profiles/lax.json: A.4.99 is not an Annex A.4 module", "profiles/lax.json: modules names A.4.",
                       "profiles/lax.json: item 9 is 'three'", "baselines/orphan/85/ghost.json: 'MAYBE'",
                       "baselines/orphan: a baseline of 'orphan', which has no adapter",
                       "baselines/retired.json: a file where a record of one file per test belongs"):
            check(f"arm: the configuration audit reports {needle!r}", any(f.startswith(needle) for f in found), found)
        stale = [f"{p}: {m}" for p, m in config.stale_records(recorded, {"85": set(expected) - {"gone"}, "2023": set(expected)})]
        check("arm: a baseline naming a test its suite no longer holds is a stale record, not a problem of the tree",
              any(s.startswith("baselines/stub/85/gone.json: 85 gone: no test of the 85 suite") for s in stale)
              and not any("no test of the" in f for f in found), stale + found)
        check("arm: the well-formed stub adapter and profile are not reported",
              not any(f.startswith(("adapters/stub.json", "profiles/stub.json", "adapters/hooked.json"))
                      for f in found), found)
    print("=== run.py --self-test: " + ("ALL GREEN" if not rc else "FAILED") + " ===")
    return rc


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main(sys.argv[1:]))
