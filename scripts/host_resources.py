#!/usr/bin/env python3
"""host_resources.py — WHAT THIS HOST CAN GIVE A GATE, AND HOW ITS RUNNING OUT SHOWS (kb/Work PB5697;
docs/rearchitecture/DESIGN-test-build-ci.md section 3.14.6).

    python scripts/host_resources.py            # this host's commit now, and what one gate needs to be admitted
    (its cases: scripts/selftests/host_resources/)

⛔ WHY. Three whole-population gates at once, beside two probe fleets, exhausted this host's commit limit on 2026-11-15,
and one gate reported 24 test failures that were the host's errors (ERROR_PAGEFILE_QUOTA on a CreateDirectory, an out
of memory loading CoreLib, a paging file too small to load hostfxr, and the empty outputs and torn reads that follow
them). The gate said RED: its reader either gated again (a whole-population run spent) or hunted a defect that was not
there. Two mechanisms answer it, and this module is the one home of the data both read:

  THE SIGNATURES (`SIGNATURES`, one table): a host error code or message that says the host, not the test, ran out.
    A PRIMARY signature is the host's own error (a Win32 code, its HRESULT or its message text) and proves the host ran
    out of the resource it names. A SECONDARY symptom (an empty program output, a child that exited non-zero and said
    nothing, a decoder that read torn data) is what a test sees AFTER a host error, and is never evidence on its own: it
    counts only in a run that also shows a primary signature (`judge`). The gate's verdict (scripts/gate.py `_verdict`:
    NOT RUN [host-exhausted] when every red is the host's, RED naming the unjudged cases apart when one is not) and the
    landing lane's class of a merge-queue red (scripts/orchestrator/land_lane.py `classify_red`: INFRA when every red case
    is the host's) both read this table and `judge`, so the two never disagree on what a host error is.

  THE ADMISSION (`admit`): a gate takes a slot only when the host's free commit, less what the gates already holding a
    slot are still expected to commit, covers one gate's measured peak plus a margin (`GATE_NEED_BYTES`). Otherwise it
    WAITS in the FIFO at the head of the queue, as it does for a slot, and says why (scripts/gate_slot.py `acquire`,
    `status`). This is not a second cap: the cap bounds how many gates run, the admission keeps the next one from
    starting into a host that cannot hold it, whatever else (a probe fleet) is using the host.

THE COMMIT READING is Windows': the commit limit (RAM plus the paging files) and the commit charge, from
GetPerformanceInfo. Linux does not refuse a commit by default (overcommit), and the repository's gates run on Windows
(the slot cap does not span operating systems, gate_slot.py), so on Linux `read_commit` answers None, said as such:
the admission is open there by that policy, never by a default standing in for a reading."""
from __future__ import annotations

import os
import re
import sys
from dataclasses import dataclass, field
from typing import Callable, Iterable

from standard_streams import ensure_utf8  # this directory's: UTF-8 standard streams, called first in __main__

IS_WINDOWS = os.name == "nt"
GIB = 1 << 30

#: The resources a signature can name, and what each is. The verdict names the resource, never "the host" alone.
RESOURCES = {
    "commit": "the host's commit limit (the virtual memory RAM and the paging files can back)",
    "memory": "memory (a process could not allocate what it needed to start or run)",
    "cpu": "processor time (every processor busy, so a child got too little of it to finish within its budget: kb/Work "
           "PB6643)",
}
#: How a verdict line spells each resource (`Judgement.named`), one word per row of RESOURCES.
RESOURCE_WORDS = {"commit": "commit limit", "memory": "memory", "cpu": "processor time"}
#: The KIND of running out each resource is (kb/Work PB6643): a secondary symptom is evidence only beside a primary of its
#: own kind. The commit limit and memory are one kind (an empty output follows either); saturated processors make no
#: process die before it writes, so a CPU-starved run says nothing about an empty output.
RESOURCE_KIND = {"commit": "memory", "memory": "memory", "cpu": "cpu"}


@dataclass(frozen=True)
class Signature:
    """One host-resource signature: its TAG, the RESOURCE it names, whether it is PRIMARY (the host's own error) or a
    secondary symptom, the PATTERN a failure's text is searched with, and WHAT it is (the code it comes from)."""
    tag: str
    resource: str
    primary: bool
    pattern: re.Pattern[str]
    what: str


def _sig(tag: str, resource: str, primary: bool, pattern: str, what: str) -> Signature:
    if resource not in RESOURCES or resource not in RESOURCE_WORDS or resource not in RESOURCE_KIND:
        raise ValueError(f"signature {tag}: {resource!r} is not one of RESOURCES {sorted(RESOURCES)} with its "
                         "RESOURCE_WORDS spelling and RESOURCE_KIND")
    return Signature(tag, resource, primary, re.compile(pattern, re.IGNORECASE | re.MULTILINE), what)


#: ⛔ THE ONE TABLE of host-resource signatures (kb/Work PB5697). Each PRIMARY row is a Win32 error code, its HRESULT
#: (0x8007xxxx) or the system's own message text for it, exactly as a .NET process or the dotnet host prints it; each
#: SECONDARY row a symptom observed in the same runs. A row is added only from a run that showed it: a guess from
#: "empty output" alone would turn a real wrong answer into an unjudged case, so a secondary row never decides alone.
SIGNATURES: tuple[Signature, ...] = (
    _sig("pagefile-quota", "commit", True,
         r"Insufficient quota to complete the requested service|0x800705A[DE]\b",
         "ERROR_PAGEFILE_QUOTA (1454) and ERROR_WORKING_SET_QUOTA (1453), whose message both are: "
         "`System.IO.IOException : Insufficient quota to complete the requested service.` from Directory.CreateDirectory "
         "(run 000004-20261115T203340Z: ConformanceSuiteRunner.Stage, ScratchDirectory.Create)"),
    _sig("commitment-limit", "commit", True,
         r"0x800705AF\b|The paging file is too small for this operation to complete",
         "ERROR_COMMITMENT_LIMIT (1455): `Failed to load [...]\\hostfxr.dll], HRESULT: 0x800705AF` (the dotnet host "
         "could not commit the pages to load hostfxr)"),
    _sig("out-of-memory", "memory", True,
         r"0x8007000E\b",
         "E_OUTOFMEMORY (ERROR_OUTOFMEMORY 14 as an HRESULT): `Failed to load System.Private.CoreLib.dll (error code "
         "0x8007000E)`, `Failed to create CoreCLR, HRESULT: 0x8007000E` (a .NET process that could not start)"),
    _sig("starved-child", "cpu", True,
         r"HARNESS NON-OBSERVATION[^\n]*\n(?:[^\n]*\n)*?[ \t]*attempt1:[^\n]*\bhost: \d+ logical processor\(s\), "
         r"(?:9\d|100) % busy across the attempt[^\n]*\n[ \t]*attempt2:[^\n]*\bhost: \d+ logical processor\(s\), "
         r"(?:9\d|100) % busy across the attempt",
         "a harness non-observation (tests/_shared/ProcessObserver.cs `HarnessNonObservationException`: the child never "
         "finished, so NOTHING was learned) whose BOTH attempts ran on a host at least 90 % busy: train "
         "20261203T190533Z's AnalyzerBuildsOnce, a Release build killed at 360 s twice with 8.5 s and 9.8 s of its own "
         "processor time, host 100 % busy (kb/Work PB6641, PB6643). A non-observation on a host with processors to spare "
         "is no row's: it stays a test red"),
    _sig("empty-output", "commit", False,
         r"\bgot ''[ \t]*$",
         "a program whose output was empty where the golden has a first line (`expected '...', got ''`): its process "
         "died before it wrote, in the same runs as the primary rows"),
    _sig("silent-exit", "commit", False,
         r"exit non-zero:[ \t]*$",
         "a child process that exited non-zero and wrote nothing (`run exit non-zero: `): the dotnet host failed before "
         "it could say why"),
    _sig("torn-decode", "commit", False,
         r"Decoder ran into invalid data",
         "a Brotli read that failed (`System.InvalidOperationException: Decoder ran into invalid data`): the decoder "
         "could not allocate, or read a blob another process was writing when the host ran out"),
)

PRIMARY = tuple(s for s in SIGNATURES if s.primary)
SECONDARY = tuple(s for s in SIGNATURES if not s.primary)


def wait_hint(resources: Iterable[str]) -> str:
    """What to watch while waiting for the host, by the kinds of resource that ran out (`gate.py` `_unjudged`)."""
    kinds = {RESOURCE_KIND[r] for r in resources}
    said = (["`python scripts/gate_slot.py status` shows its free commit"] if "memory" in kinds else []) + \
           (["the gates and fleets beside this one must finish before its processors are free"] if "cpu" in kinds else [])
    return "; ".join(said)


def primaries(text: str) -> list[Signature]:
    """The PRIMARY signatures `text` shows (a failure's message, stack trace and output, or a host's log)."""
    return [s for s in PRIMARY if s.pattern.search(text)]


def secondaries(text: str) -> list[Signature]:
    """The SECONDARY symptoms `text` shows. Evidence only beside a primary signature in the same run (`judge`)."""
    return [s for s in SECONDARY if s.pattern.search(text)]


@dataclass(frozen=True)
class HostEvidence:
    """What one test host left that a judgement reads: its assembly, whether it was RED, whether its red is EXPLAINED by
    the failed cases its trx names (its own `Failed!` count equals the trx's Failed results: `gate_reuse.PassCarry`'s
    `red_explained`), each failed case's text (message, stack trace and output, `test_population.failed_texts`), and its
    log (the host's console, where a test host that could not start says why)."""
    asm: str
    red: bool
    explained: bool
    failures: dict[str, str] = field(default_factory=dict)
    log: str = ""


@dataclass(frozen=True)
class Judgement:
    """What a run's failures say about the host (`judge`): the RESOURCES its primary signatures name (empty: the host did
    not run out, and every red is a test red), per assembly the cases it could not judge because the host ran out
    (`unjudged`) and the failed cases that are test reds (`genuine`), and the red hosts whose whole red is the host's
    although no case explains it (`whole_host`: a host whose log shows a primary signature and whose red the trx does not
    account for, so every case it did not pass is unjudged), and the red hosts whose red the trx does not account for and
    whose log shows no primary signature (`unexplained`: a red no signature reaches, so it stays a test red)."""
    resources: tuple[str, ...] = ()
    unjudged: dict[str, tuple[str, ...]] = field(default_factory=dict)
    genuine: dict[str, tuple[str, ...]] = field(default_factory=dict)
    whole_host: frozenset[str] = frozenset()
    unexplained: frozenset[str] = frozenset()

    @property
    def exhausted(self) -> bool:
        """The host ran out in this run: some primary signature was seen."""
        return bool(self.resources)

    def host_is_the_hosts(self, asm: str) -> bool:
        """Whether `asm`'s red is wholly the host's: no failed case of it is a test red, and its red is either accounted
        for by its unjudged cases or is a host that could not run (`whole_host`)."""
        return (self.exhausted and not self.genuine.get(asm)
                and (asm in self.whole_host or (asm not in self.unexplained and bool(self.unjudged.get(asm)))))

    def unjudged_count(self) -> int:
        return sum(len(v) for v in self.unjudged.values())

    def named(self) -> str:
        """The resources, spelled for a verdict line: `commit limit exhausted`, `commit limit and memory exhausted`."""
        return " and ".join(RESOURCE_WORDS[r] for r in self.resources) + " exhausted"


def judge(hosts: Iterable[HostEvidence]) -> Judgement:
    """THE ONE JUDGEMENT of a run's failures against the host (kb/Work PB5697). A run is EXHAUSTED when any failed case or
    any red host's log shows a PRIMARY signature. Then a failed case showing a primary signature, or a secondary symptom
    of a resource some primary showed, is UNJUDGED (the host's, not the test's), and every other failed case is GENUINE; a red host whose red no case
    explains and whose log shows a primary signature is the host's whole. In a run with no primary signature every failed
    case is genuine, whatever symptom it shows: an empty output alone is a test red."""
    hosts = [h for h in hosts if h.red]
    seen: list[str] = []
    for h in hosts:
        for text in [*h.failures.values(), h.log]:
            for s in primaries(text):
                if s.resource not in seen:
                    seen.append(s.resource)
    if not seen:
        return Judgement(genuine={h.asm: tuple(sorted(h.failures)) for h in hosts if h.failures})
    unjudged: dict[str, tuple[str, ...]] = {}
    genuine: dict[str, tuple[str, ...]] = {}
    whole: set[str] = set()
    unexplained: set[str] = set()
    for h in hosts:
        # a secondary symptom is evidence only beside a primary of ITS KIND (RESOURCE_KIND, kb/Work PB6643)
        kinds = {RESOURCE_KIND[r] for r in seen}
        mine = sorted(c for c, t in h.failures.items()
                      if primaries(t) or any(RESOURCE_KIND[s.resource] in kinds for s in secondaries(t)))
        rest = sorted(c for c in h.failures if c not in mine)
        if mine:
            unjudged[h.asm] = tuple(mine)
        if rest:
            genuine[h.asm] = tuple(rest)
        if not h.explained:
            (whole if primaries(h.log) else unexplained).add(h.asm)
    return Judgement(tuple(r for r in RESOURCES if r in seen), unjudged, genuine, frozenset(whole), frozenset(unexplained))


# ── THE ADMISSION ────────────────────────────────────────────────────────────────────────────────────────────────────

#: ⛔ ONE WHOLE-POPULATION GATE'S PEAK COMMIT ON THIS HOST, MEASURED (kb/Work PB5697; DESIGN-test-build-ci.md section
#: 3.14.6): the most private commit a gate's whole process tree (the audits and self-tests beside it, its build and its
#: test hosts) held at once, the same tree `tree_commit` reads of a holder. Measured 2026-11-15 PST by sampling each tree
#: every 2 s: two whole-population gates from their slot to their GREEN verdicts, 7.5 GiB and 8.6 GiB (runs
#: 000004-20261116T000125Z and 000004-20261116T000652Z, 12.1 GiB the two together); and the gate of this change's own branch
#: (run 000001-20261116T004607Z, whole population with the script self-tests beside its test hosts), 12.1 GiB, of which
#: its slot-held job peaked at 7.6 GiB (`peak_commit_bytes`). Rounded up to 13 GiB. Every gate now records its slot-held
#: job's peak (`peak_commit_bytes`, PeakJobMemoryUsed, scripts/process_job.py `bound_peak_bytes`), so a re-measurement
#: reads the records.
GATE_PEAK_COMMIT_BYTES = 13 * GIB
#: The margin above the peak a gate needs free to start. It covers what a gate adds to the host's charge OUTSIDE its tree:
#: the kernel's paged and nonpaged pools grow with every file the gate touches (about 8 KB a cached file on this host's
#: ReFS Dev Drive), and what the host's own work (an editor, a language server) commits while the gate runs, so a gate
#: admitted at its exact need does not take the last page.
ADMISSION_MARGIN_BYTES = 8 * GIB
#: THE THRESHOLD, stated once: the free commit, after what the gates already holding a slot have still to commit, that
#: one more gate needs before it takes a slot.
GATE_NEED_BYTES = GATE_PEAK_COMMIT_BYTES + ADMISSION_MARGIN_BYTES


@dataclass(frozen=True)
class Commit:
    """The host's commit now: its LIMIT and the CHARGE against it, in bytes."""
    limit: int
    charge: int

    @property
    def free(self) -> int:
        return max(0, self.limit - self.charge)


def gib(n: int | float) -> str:
    return f"{n / GIB:.1f} GiB"


if IS_WINDOWS:
    import ctypes
    from ctypes import wintypes

    class _PERFORMANCE_INFORMATION(ctypes.Structure):
        _fields_ = [("cb", wintypes.DWORD), ("CommitTotal", ctypes.c_size_t), ("CommitLimit", ctypes.c_size_t),
                    ("CommitPeak", ctypes.c_size_t), ("PhysicalTotal", ctypes.c_size_t),
                    ("PhysicalAvailable", ctypes.c_size_t), ("SystemCache", ctypes.c_size_t),
                    ("KernelTotal", ctypes.c_size_t), ("KernelPaged", ctypes.c_size_t),
                    ("KernelNonpaged", ctypes.c_size_t), ("PageSize", ctypes.c_size_t),
                    ("HandleCount", wintypes.DWORD), ("ProcessCount", wintypes.DWORD), ("ThreadCount", wintypes.DWORD)]

    class _PROCESSENTRY32W(ctypes.Structure):
        _fields_ = [("dwSize", wintypes.DWORD), ("cntUsage", wintypes.DWORD), ("th32ProcessID", wintypes.DWORD),
                    ("th32DefaultHeapID", ctypes.c_size_t), ("th32ModuleID", wintypes.DWORD),
                    ("cntThreads", wintypes.DWORD), ("th32ParentProcessID", wintypes.DWORD),
                    ("pcPriClassBase", ctypes.c_long), ("dwFlags", wintypes.DWORD), ("szExeFile", ctypes.c_wchar * 260)]

    class _PROCESS_MEMORY_COUNTERS_EX(ctypes.Structure):
        _fields_ = [("cb", wintypes.DWORD), ("PageFaultCount", wintypes.DWORD),
                    *[(n, ctypes.c_size_t) for n in ("PeakWorkingSetSize", "WorkingSetSize", "QuotaPeakPagedPoolUsage",
                                                     "QuotaPagedPoolUsage", "QuotaPeakNonPagedPoolUsage",
                                                     "QuotaNonPagedPoolUsage", "PagefileUsage", "PeakPagefileUsage",
                                                     "PrivateUsage")]]

    _k32 = ctypes.WinDLL("kernel32", use_last_error=True)
    _k32.K32GetPerformanceInfo.argtypes = [ctypes.POINTER(_PERFORMANCE_INFORMATION), wintypes.DWORD]
    _k32.K32GetPerformanceInfo.restype = wintypes.BOOL
    _k32.CreateToolhelp32Snapshot.argtypes = [wintypes.DWORD, wintypes.DWORD]
    _k32.CreateToolhelp32Snapshot.restype = wintypes.HANDLE
    _k32.Process32FirstW.argtypes = [wintypes.HANDLE, ctypes.POINTER(_PROCESSENTRY32W)]
    _k32.Process32FirstW.restype = wintypes.BOOL
    _k32.Process32NextW.argtypes = [wintypes.HANDLE, ctypes.POINTER(_PROCESSENTRY32W)]
    _k32.Process32NextW.restype = wintypes.BOOL
    _k32.OpenProcess.argtypes = [wintypes.DWORD, wintypes.BOOL, wintypes.DWORD]
    _k32.OpenProcess.restype = wintypes.HANDLE
    _k32.CloseHandle.argtypes = [wintypes.HANDLE]
    _k32.K32GetProcessMemoryInfo.argtypes = [wintypes.HANDLE, ctypes.POINTER(_PROCESS_MEMORY_COUNTERS_EX), wintypes.DWORD]
    _k32.K32GetProcessMemoryInfo.restype = wintypes.BOOL
    _TH32CS_SNAPPROCESS, _INVALID_HANDLE = 0x2, wintypes.HANDLE(-1).value
    _PROCESS_QUERY_LIMITED_INFORMATION, _PROCESS_VM_READ = 0x1000, 0x0010


#: A PLANTED READING (`<limit bytes>:<charge bytes>`): what gate_slot.py's self-test hands each child process it starts, so
#: its queue arms never wait on this host's commit. Nothing else sets it, and a malformed one raises ValueError.
PLANTED_READING = "WISEOWL_COBOL_GATE_COMMIT_READING"


def read_commit() -> Commit | None:
    """The host's commit limit and charge now (GetPerformanceInfo), or the PLANTED_READING a self-test handed this
    process; None off Windows (the module docstring: the admission is Windows'). OSError when Windows refuses the
    reading: never a guessed value."""
    if (planted := os.environ.get(PLANTED_READING)) is not None:
        limit, _, charge = planted.partition(":")
        return Commit(int(limit), int(charge))
    if not IS_WINDOWS:
        return None
    info = _PERFORMANCE_INFORMATION()
    info.cb = ctypes.sizeof(info)
    if not _k32.K32GetPerformanceInfo(ctypes.byref(info), info.cb):
        raise ctypes.WinError(ctypes.get_last_error())
    return Commit(info.CommitLimit * info.PageSize, info.CommitTotal * info.PageSize)


def _parents() -> dict[int, int]:
    """Every process's parent, by pid (one Toolhelp snapshot)."""
    snap = _k32.CreateToolhelp32Snapshot(_TH32CS_SNAPPROCESS, 0)
    if snap == _INVALID_HANDLE or not snap:
        raise ctypes.WinError(ctypes.get_last_error())
    try:
        entry = _PROCESSENTRY32W()
        entry.dwSize = ctypes.sizeof(entry)
        parents: dict[int, int] = {}
        ok = _k32.Process32FirstW(snap, ctypes.byref(entry))
        while ok:
            parents[int(entry.th32ProcessID)] = int(entry.th32ParentProcessID)
            ok = _k32.Process32NextW(snap, ctypes.byref(entry))
        return parents
    finally:
        _k32.CloseHandle(snap)


def _private_bytes(pid: int) -> int:
    """One process's commit charge (PrivateUsage); 0 for one that ended or that this user may not read."""
    h = _k32.OpenProcess(_PROCESS_QUERY_LIMITED_INFORMATION | _PROCESS_VM_READ, False, pid)
    if not h:
        return 0
    try:
        c = _PROCESS_MEMORY_COUNTERS_EX()
        c.cb = ctypes.sizeof(c)
        return int(c.PrivateUsage) if _k32.K32GetProcessMemoryInfo(h, ctypes.byref(c), c.cb) else 0
    finally:
        _k32.CloseHandle(h)


def tree_commit(roots: Iterable[int]) -> dict[int, int | None]:
    """Per root pid, the commit charge of its whole process tree now (the root and every descendant by parent pid);
    None for a root that is not running (its slot's holder ended, or the pid is not this host's). Off Windows every root
    reads None."""
    roots = list(roots)
    if not IS_WINDOWS:
        return {r: None for r in roots}
    parents = _parents()
    children: dict[int, list[int]] = {}
    for pid, parent in parents.items():
        if pid != parent:
            children.setdefault(parent, []).append(pid)
    out: dict[int, int | None] = {}
    for root in roots:
        if root not in parents:
            out[root] = None
            continue
        total, todo, seen = 0, [root], set()
        while todo:
            pid = todo.pop()
            if pid in seen:
                continue
            seen.add(pid)
            total += _private_bytes(pid)
            todo += children.get(pid, [])
        out[root] = total
    return out


@dataclass(frozen=True)
class Admission:
    """Whether one more gate may take a slot now (`admit`), and the line that says why."""
    ok: bool
    why: str


_HOLDER_PID = re.compile(r"\(pid (\d+)\b")


def holder_pid(label: str) -> int | None:
    """The pid a slot's label names (`gate <repo> (pid N, ...)`, `<command> (pid N, ...)`: every holder's label carries
    it, gate.py's and gate_slot.py run's), or None."""
    m = _HOLDER_PID.search(label or "")
    return int(m.group(1)) if m else None


def admit(commit: Commit | None, holders: dict[str, int | None], need: int = GATE_NEED_BYTES,
          peak: int = GATE_PEAK_COMMIT_BYTES) -> Admission:
    """THE ADMISSION RULE (kb/Work PB5697; the module docstring). `commit`: the host's reading (None: not Windows, open
    by policy). `holders`: each slot holder's label and its tree's commit now (None: unreadable, so it is reserved at a
    whole `peak`: a holder whose use cannot be read is assumed to have it all still to commit). A gate is admitted when
    the free commit, less each holder's remaining reservation (`peak` less what it has committed already, never below 0),
    is at least `need`."""
    if commit is None:
        return Admission(True, "no commit reading off Windows: the commit admission is a Windows host's (host_resources.py)")
    reserved = sum(peak if used is None else max(0, peak - used) for used in holders.values())
    room = commit.free - reserved
    how = (f"free commit {gib(commit.free)} of the limit {gib(commit.limit)}"
           + (f", less {gib(reserved)} the {len(holders)} gate(s) holding a slot may still commit" if holders else "")
           + f" = {gib(room)}; one gate needs {gib(need)} (its measured peak {gib(peak)} plus a margin of "
             f"{gib(need - peak)}, host_resources.GATE_NEED_BYTES, kb/Work PB5697)")
    return Admission(room >= need, how)


def admit_now(labels: dict[int, str], reading: Callable[[], Commit | None] = read_commit,
              trees: Callable[[Iterable[int]], dict[int, int | None]] = tree_commit) -> Admission:
    """The admission on this host now, for the held slots' `labels` (slot index to label): the commit reading and each
    holder's tree read live. `reading` and `trees` are injected by a self-test."""
    pids = {k: holder_pid(v) for k, v in labels.items()}
    used = trees([p for p in pids.values() if p is not None])
    return admit(reading(), {labels[k]: (used.get(p) if p is not None else None) for k, p in pids.items()})


# ── the evidence of each row ────────────────────────────────────────────────────────────────────────────────────────────────────────

#: The failure texts of run 000004-20261115T203340Z (kb/Work PB5697), as its trx recorded them, one per signature row.
OBSERVED = {
    "pagefile-quota": "System.IO.IOException : Insufficient quota to complete the requested service. : "
                      "'E:\\Temp\\wiseowl-cobol-tests\\497224-22c513cfab4e\\refuse16bd865dfb74'.",
    "commitment-limit": "[run] exit non-zero: Failed to load [C:\\Program Files\\dotnet\\host\\fxr\\11.0.0\\hostfxr.dll], "
                        "HRESULT: 0x800705AF\nThe library hostfxr.dll was found, but loading it failed",
    "out-of-memory": "[chain ST106A] run exit non-zero: Failed to load System.Private.CoreLib.dll (error code 0x8007000E)\n"
                     "Path: C:\\Program Files\\dotnet\\shared\\Microsoft.NETCore.App\\10.0.15\\System.Private.CoreLib.dll\n"
                     "Error message: Out Of Memory\nFailed to create CoreCLR, HRESULT: 0x8007000E",
    "starved-child": "WiseOwl.Cobol.Tests.Shared.HarnessNonObservationException : ⛔ HARNESS NON-OBSERVATION — this is NOT a "
                     "value mismatch and NOT a compiler verdict.\n"
                     "  command : dotnet build E:\\Temp\\wiseowl-cobol-tests\\289396-5b22f9b56ca1\\analyzer-once-aa1952dd55c9"
                     "\\src\\WiseOwl.Cobol.Runtime\\WiseOwl.Cobol.Runtime.csproj -c Release --nologo -nodeReuse:false\n"
                     "  attempt1: SurvivedKill — process 315836 did not exit within 360000 ms and was STILL ALIVE 5000 ms "
                     "after it was killed; it had used 8.5 s of processor time itself (its children not counted); host: 32 "
                     "logical processor(s), 100 % busy across the attempt; durable flush on the run volume: median 17.5 ms\n"
                     "  attempt2: TimedOut — process did not exit within 360000 ms and was killed; it had used 9.8 s of "
                     "processor time itself (its children not counted); host: 32 logical processor(s), 100 % busy across "
                     "the attempt; durable flush on the run volume: median 18.7 ms\n"
                     "  budget  : 360000 ms for a Release build of the runtime, per attempt",
    "empty-output": "[2002/13.10-Constant/pb1232] FAIL: the output differs from cases/13.10-Constant/pb1232.out at line 1: "
                    "expected 'K1=3 K2=4 K3=3', got ''\n   at WiseOwl.Cobol.Tests.Conformance.ConformanceSuiteTests.Run()",
    "silent-exit": "[chain RL107A] run exit non-zero: \n   at WiseOwl.Cobol.Tests.Conformance.NistDifferentialTestsBase`1."
                   "NistProgram_MatchesGolden(String testName)",
    "torn-decode": "[2023/14.9.12-DIVIDE/pb4702] NO VERDICT: the compiler crashed on it: System.InvalidOperationException: "
                   "Decoder ran into invalid data.\n   at System.IO.Compression.BrotliStream.Read(Span`1 buffer)",
}
GENUINE_TEXT = "Assert.Equal() Failure: Values differ\nExpected: True\nActual:   False"


def main(argv: list[str]) -> int:
    c = read_commit()
    if c is None:
        print("host_resources: no commit reading off Windows (the admission is a Windows host's)")
        return 0
    print(f"host_resources: commit limit {gib(c.limit)}, charge {gib(c.charge)}, free {gib(c.free)}; one gate needs "
          f"{gib(GATE_NEED_BYTES)} free (peak {gib(GATE_PEAK_COMMIT_BYTES)} + margin {gib(ADMISSION_MARGIN_BYTES)})")
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main(sys.argv[1:]))
