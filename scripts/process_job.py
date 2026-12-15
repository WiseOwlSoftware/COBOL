#!/usr/bin/env python3
"""process_job.py — THE ONE WAY a script holds a WHOLE PROCESS TREE it can stop.

    from process_job import ProcessJob, bind_current
    with ProcessJob.start(argv, cwd=..., env=..., stdout=fh, stderr=fh) as job:
        rc = job.wait(timeout_s)        # subprocess.TimeoutExpired past it
        job.kill()                      # the root AND every process it started, orphaned or in a job of its own
        job.alive()                     # the pids still in the tree once the root has exited
        job.cpu_seconds()               # the CPU seconds the whole tree has used (the gate's hang watchdog)
    bind_current()                      # Windows: this process joins a kill-on-close job (a capacity slot holder's tree)
    kill_group_tree(pid)                # POSIX: detached.kill_tree's tree, read as a job's is
    bind_governed(cpu_rate)             # this process and its tree: BelowNormal under a CPU hard cap (capacity.govern)
    python scripts/process_job.py --self-test

⛔ WHY. On Windows a kill reaches one process: `subprocess.run(timeout=)` kills a self-test's `pwsh` and nothing it
has started, so `orchestrate.ps1` test supervisors run on after their gates, and one that holds the runner's stdout pipe
makes `subprocess.run`'s post-kill `communicate()` (no timeout on Windows) wait on it, so the gate's HANG detector itself
hangs. `taskkill /T` walks the tree by PARENT id, so it cannot reach a grandchild whose parent has already exited.

THE MECHANISM.
  * Windows: the root starts SUSPENDED, joins a fresh Job object with KILL_ON_JOB_CLOSE, and only then resumes, so no
    process it starts can escape the job (the job grants no breakaway: detached.py's CREATE_BREAKAWAY_FROM_JOB is refused
    inside it, and its target stays in the tree). `kill` is TerminateJobObject; closing the handle (the `with` block's
    end, or this process dying) kills whatever is still in it. Nested jobs are supported (Windows 8+), so a tree inside
    a capacity slot holder's own job works, and a job a member starts is in the tree.
  * POSIX: the root leads a new session (`start_new_session`), and its environment carries the tree's MARK (JOBS_ENV):
    the ids of every job the starting process is in, with the new job's own id added, whatever environment the caller
    passes. Every process of the tree inherits the mark, and a job a member starts keeps it and adds its own id, so a
    member stays in the tree when it starts a session of its own, at any depth, and when its parent exits. On Linux a
    process is a MEMBER when it is in the root's process group while that group stands, or its /proc/<pid>/environ
    names one of the tree's jobs (its own, and every job a member started: a job's id names its owner), or its parent
    is a member, or an earlier read of the tree found it a member: a process stays one while it lives, since the
    kernel empties /proc/<pid>/environ as soon as a dying process releases its memory, while its state still reads
    running, and its parent may have exited by then. `alive`, `cpu_seconds` and `kill` read that one membership
    (`_PosixTree.read`). The kill FREEZES the
    tree before it kills it: it stops every member (SIGSTOP) and reads again until no running member is left
    unstopped, so no child a member starts as the kill runs is lost with its parent, then kills each (SIGKILL) and
    reads again until none runs. Every signal goes through a pidfd opened before the process is read again, so it
    reaches the process the read found or none, never one that took its pid after the read (`detached.signal_exact`).
    THE RESIDUE, a stated limit the self-test pins: a process outside the root's group whose environment names no job
    of the tree (it was replaced at an exec, as `env -i` and `sudo` do, or is not ours to read) and whose parent is no
    member (it exited) is not reached; and POSIX has no kill on close, so a job whose owner dies outside a kill (a
    SIGKILL from elsewhere) runs on until a kill of a tree it is in. Where there is no /proc to read, the group is all
    there is: `kill` is `killpg(SIGKILL)` and `alive` asks the group. The test hosts' child tree reads the same
    membership by the same mark (tests/_shared/ChildTree.cs), so the two nest across the languages (JOBS_ENV).
  * Windows: no process of the tree is execution-speed throttled (EcoQoS): the root opts out before it resumes, and
    every later member when the sweep (`_Unthrottler`) finds it in the job. `unthrottle_tree` does the
    same for the calling process and everything it starts (the gate).
  * Both: `kill` returns only once EVERY member is gone, so the caller may then delete the files the tree held
    (`ProcessJob.kill`); a member that outlives the bound fails it loudly, naming the pid.
Callers give the child FILES, never pipes, for its output: a pipe an orphan still holds blocks its reader, a file never
does."""
from __future__ import annotations

import itertools
import os
import signal
import subprocess
import sys
import threading
import time
from typing import TYPE_CHECKING, Iterable, Mapping

from standard_streams import ensure_utf8  # this directory's: UTF-8 standard streams, called first in __main__

if TYPE_CHECKING:
    from detached import ProcStat

IS_WINDOWS = os.name == "nt"

#: THE TREE'S MARK on Linux (the module docstring, THE MECHANISM): the ids of the process jobs a process is in,
#: outermost first, joined by ':'. An id names the job's OWNER, the process that started it, as `<pid>.<start>.<n>`: its
#: pid, its start in clock ticks since boot (no other process of the boot has both) and the count of its jobs. No
#: product variable (test_population.PRODUCT_PREFIXES), so no scrub of the product's environment drops it. The test hosts'
#: child tree writes and reads the same mark (tests/_shared/ChildTree.cs, `JobMark`), so a process job inside a test's
#: tree and a test's tree inside a process job are each in the other's; the mark's four functions below
#: (`format_job_id`, `job_owner`, `parse_jobs`, `mark_value`) are that contract, and the RepoDrift drift test
#: `ProcessObservationDriftTests.TheTreesMark_IsTheProcessJobsMark` holds each equal to its C# twin.
JOBS_ENV = "WISEOWL_PROCESS_JOBS"
_JOBS_ENTRY = JOBS_ENV.encode("ascii") + b"="
_JOB_COUNT = itertools.count(1)

if IS_WINDOWS:
    import ctypes
    from ctypes import wintypes

    class _IO_COUNTERS(ctypes.Structure):
        _fields_ = [(n, ctypes.c_ulonglong) for n in ("ReadOperationCount", "WriteOperationCount",
                                                      "OtherOperationCount", "ReadTransferCount",
                                                      "WriteTransferCount", "OtherTransferCount")]

    class _BASIC_LIMIT(ctypes.Structure):
        _fields_ = [("PerProcessUserTimeLimit", ctypes.c_int64), ("PerJobUserTimeLimit", ctypes.c_int64),
                    ("LimitFlags", wintypes.DWORD), ("MinimumWorkingSetSize", ctypes.c_size_t),
                    ("MaximumWorkingSetSize", ctypes.c_size_t), ("ActiveProcessLimit", wintypes.DWORD),
                    ("Affinity", ctypes.c_size_t), ("PriorityClass", wintypes.DWORD),
                    ("SchedulingClass", wintypes.DWORD)]

    class _EXTENDED_LIMIT(ctypes.Structure):
        _fields_ = [("BasicLimitInformation", _BASIC_LIMIT), ("IoInfo", _IO_COUNTERS),
                    ("ProcessMemoryLimit", ctypes.c_size_t), ("JobMemoryLimit", ctypes.c_size_t),
                    ("PeakProcessMemoryUsed", ctypes.c_size_t), ("PeakJobMemoryUsed", ctypes.c_size_t)]

    _PID_LIST_MAX = 1024

    class _PROCESS_ID_LIST(ctypes.Structure):
        _fields_ = [("NumberOfAssignedProcesses", wintypes.DWORD), ("NumberOfProcessIdsInList", wintypes.DWORD),
                    ("ProcessIdList", ctypes.c_size_t * _PID_LIST_MAX)]

    class _BASIC_ACCOUNTING(ctypes.Structure):
        _fields_ = [("TotalUserTime", ctypes.c_int64), ("TotalKernelTime", ctypes.c_int64),
                    ("ThisPeriodTotalUserTime", ctypes.c_int64), ("ThisPeriodTotalKernelTime", ctypes.c_int64),
                    ("TotalPageFaultCount", wintypes.DWORD), ("TotalProcesses", wintypes.DWORD),
                    ("ActiveProcesses", wintypes.DWORD), ("TotalTerminatedProcesses", wintypes.DWORD)]

    _JobObjectBasicAccountingInformation = 1
    _JobObjectBasicProcessIdList = 3
    _JobObjectExtendedLimitInformation = 9
    _JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE = 0x2000
    _CREATE_SUSPENDED = 0x00000004
    _PROCESS_TERMINATE, _PROCESS_SET_QUOTA, _PROCESS_SUSPEND_RESUME = 0x0001, 0x0100, 0x0800

    _k32 = ctypes.WinDLL("kernel32", use_last_error=True)
    _k32.CreateJobObjectW.argtypes = [wintypes.LPVOID, wintypes.LPCWSTR]
    _k32.CreateJobObjectW.restype = wintypes.HANDLE
    _k32.OpenJobObjectW.argtypes = [wintypes.DWORD, wintypes.BOOL, wintypes.LPCWSTR]
    _k32.OpenJobObjectW.restype = wintypes.HANDLE
    _JOB_OBJECT_QUERY = 0x0004
    _k32.SetInformationJobObject.argtypes = [wintypes.HANDLE, ctypes.c_int, wintypes.LPVOID, wintypes.DWORD]
    _k32.SetInformationJobObject.restype = wintypes.BOOL
    _k32.QueryInformationJobObject.argtypes = [wintypes.HANDLE, ctypes.c_int, wintypes.LPVOID, wintypes.DWORD,
                                               wintypes.LPVOID]
    _k32.QueryInformationJobObject.restype = wintypes.BOOL
    _k32.AssignProcessToJobObject.argtypes = [wintypes.HANDLE, wintypes.HANDLE]
    _k32.AssignProcessToJobObject.restype = wintypes.BOOL
    _k32.TerminateJobObject.argtypes = [wintypes.HANDLE, wintypes.UINT]
    _k32.TerminateJobObject.restype = wintypes.BOOL
    _k32.OpenProcess.argtypes = [wintypes.DWORD, wintypes.BOOL, wintypes.DWORD]
    _k32.OpenProcess.restype = wintypes.HANDLE
    _k32.CloseHandle.argtypes = [wintypes.HANDLE]
    _k32.CloseHandle.restype = wintypes.BOOL
    _k32.WaitForMultipleObjects.argtypes = [wintypes.DWORD, ctypes.POINTER(wintypes.HANDLE), wintypes.BOOL,
                                            wintypes.DWORD]
    _k32.WaitForMultipleObjects.restype = wintypes.DWORD
    _SYNCHRONIZE, _PROCESS_QUERY_LIMITED_INFORMATION = 0x00100000, 0x1000
    _WAIT_OBJECT_0, _WAIT_TIMEOUT, _MAXIMUM_WAIT_OBJECTS = 0x0, 0x102, 64
    _k32.GetCurrentProcess.restype = wintypes.HANDLE
    _k32.IsProcessInJob.argtypes = [wintypes.HANDLE, wintypes.HANDLE, ctypes.POINTER(wintypes.BOOL)]
    _k32.IsProcessInJob.restype = wintypes.BOOL
    _ntdll = ctypes.WinDLL("ntdll")
    _ntdll.NtResumeProcess.argtypes = [wintypes.HANDLE]
    _ntdll.NtResumeProcess.restype = ctypes.c_long

    class _POWER_THROTTLING_STATE(ctypes.Structure):
        _fields_ = [("Version", wintypes.ULONG), ("ControlMask", wintypes.ULONG), ("StateMask", wintypes.ULONG)]

    _ProcessPowerThrottling = 4
    _POWER_THROTTLING_VERSION = 1
    _THROTTLE_EXECUTION_SPEED = 0x1
    _PROCESS_SET_INFORMATION = 0x0200
    _JOB_OBJECT_LIMIT_BREAKAWAY_OK = 0x00000800
    _JOB_OBJECT_LIMIT_PRIORITY_CLASS = 0x00000020
    _JobObjectCpuRateControlInformation = 15
    _CPU_RATE_CONTROL_ENABLE, _CPU_RATE_CONTROL_HARD_CAP = 0x1, 0x4
    _NORMAL_PRIORITY_CLASS = 0x20

    class _CPU_RATE_CONTROL(ctypes.Structure):
        _fields_ = [("ControlFlags", wintypes.DWORD), ("CpuRate", wintypes.DWORD)]
    _ERROR_INVALID_PARAMETER = 87   # OpenProcess of a pid that names no process
    _k32.SetProcessInformation.argtypes = [wintypes.HANDLE, ctypes.c_int, wintypes.LPVOID, wintypes.DWORD]
    _k32.SetProcessInformation.restype = wintypes.BOOL
    _k32.GetProcessInformation.argtypes = [wintypes.HANDLE, ctypes.c_int, wintypes.LPVOID, wintypes.DWORD]
    _k32.GetProcessInformation.restype = wintypes.BOOL
    _k32.GetProcessTimes.argtypes = [wintypes.HANDLE] + [ctypes.c_void_p] * 4
    _k32.GetProcessTimes.restype = wintypes.BOOL
    _k32.GetPriorityClass.argtypes = [wintypes.HANDLE]
    _k32.GetPriorityClass.restype = wintypes.DWORD
    _k32.SetPriorityClass.argtypes = [wintypes.HANDLE, wintypes.DWORD]
    _k32.SetPriorityClass.restype = wintypes.BOOL
    _k32.CreateToolhelp32Snapshot.argtypes = [wintypes.DWORD, wintypes.DWORD]
    _k32.CreateToolhelp32Snapshot.restype = wintypes.HANDLE
    _k32.Process32FirstW.argtypes = [wintypes.HANDLE, wintypes.LPVOID]
    _k32.Process32FirstW.restype = wintypes.BOOL
    _k32.Process32NextW.argtypes = [wintypes.HANDLE, wintypes.LPVOID]
    _k32.Process32NextW.restype = wintypes.BOOL

    def _check(ok) -> None:
        if not ok:
            raise ctypes.WinError(ctypes.get_last_error())

    def _new_job() -> int:
        """A fresh Job object whose last handle's close kills every process in it; its handle is not inheritable."""
        job = _k32.CreateJobObjectW(None, None)
        _check(job)
        info = _EXTENDED_LIMIT()
        info.BasicLimitInformation.LimitFlags = _JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE
        try:
            _check(_k32.SetInformationJobObject(job, _JobObjectExtendedLimitInformation, ctypes.byref(info),
                                                ctypes.sizeof(info)))
        except OSError:
            _k32.CloseHandle(job)
            raise
        return job


_CURRENT_JOB = None  # kept for the life of the process: closing it would kill the tree it holds


def bind_current() -> None:
    """Windows: put THIS process in a kill-on-close Job object, so every process it starts from now on is in the job
    and dies with it (a capacity slot holder). Idempotent. POSIX: nothing — the caller's own mechanism applies."""
    global _CURRENT_JOB
    if not IS_WINDOWS or _CURRENT_JOB is not None:
        return
    job = _new_job()
    _check(_k32.AssignProcessToJobObject(job, _k32.GetCurrentProcess()))
    _CURRENT_JOB = job


def bound_peak_bytes() -> int | None:
    """Windows: the PEAK COMMIT of the job `bind_current` bound this process into (PeakJobMemoryUsed: the most private
    memory its processes, nested jobs' included, held at once since the bind), in bytes: a gate slot holder's whole tree,
    what the admission threshold is measured from. None when this process bound no job (POSIX, or no slot
    was taken)."""
    if not IS_WINDOWS or _CURRENT_JOB is None:
        return None
    info = _EXTENDED_LIMIT()
    _check(_k32.QueryInformationJobObject(_CURRENT_JOB, _JobObjectExtendedLimitInformation, ctypes.byref(info),
                                          ctypes.sizeof(info), None))
    return int(info.PeakJobMemoryUsed)


def _set_power_throttling(handle, control: int, on: int) -> None:
    """Windows: set the power throttling state of the process `handle` names: `control` is the mask of mechanisms the
    caller takes from the system, `on` those of them that throttle. Both 0 is the default state, in which the system
    decides. OSError when refused."""
    state = _POWER_THROTTLING_STATE(_POWER_THROTTLING_VERSION, control, on)
    _check(_k32.SetProcessInformation(handle, _ProcessPowerThrottling, ctypes.byref(state), ctypes.sizeof(state)))


def _set_unthrottled(handle) -> None:
    """Windows: opt the process `handle` names out of EXECUTION_SPEED power throttling (EcoQoS); OSError when refused."""
    _set_power_throttling(handle, _THROTTLE_EXECUTION_SPEED, 0)


def unthrottle(pid: int) -> bool:
    """Windows: opt process `pid` out of execution-speed throttling (`_set_unthrottled`). False when `pid` names no
    process any more (it exited); OSError when a live process refuses. POSIX: nothing to do, True."""
    if not IS_WINDOWS:
        return True
    handle = _k32.OpenProcess(_PROCESS_SET_INFORMATION, False, pid)
    if not handle:
        if ctypes.get_last_error() == _ERROR_INVALID_PARAMETER:
            return False
        raise ctypes.WinError(ctypes.get_last_error())
    try:
        _set_unthrottled(handle)
    finally:
        _k32.CloseHandle(handle)
    return True


def throttled(pid: int) -> bool:
    """Windows: whether process `pid` may be execution-speed throttled, i.e. has NOT opted out (`unthrottle`). POSIX:
    False (no such throttling)."""
    if not IS_WINDOWS:
        return False
    handle = _k32.OpenProcess(_PROCESS_QUERY_LIMITED_INFORMATION, False, pid)
    _check(handle)
    try:
        state = _POWER_THROTTLING_STATE(_POWER_THROTTLING_VERSION, 0, 0)
        _check(_k32.GetProcessInformation(handle, _ProcessPowerThrottling, ctypes.byref(state), ctypes.sizeof(state)))
    finally:
        _k32.CloseHandle(handle)
    return not (state.ControlMask & _THROTTLE_EXECUTION_SPEED) or bool(state.StateMask & _THROTTLE_EXECUTION_SPEED)


class _PROCESSENTRY32W(ctypes.Structure if IS_WINDOWS else object):
    _fields_ = ([("dwSize", wintypes.DWORD), ("cntUsage", wintypes.DWORD), ("th32ProcessID", wintypes.DWORD),
                 ("th32DefaultHeapID", ctypes.c_size_t), ("th32ModuleID", wintypes.DWORD), ("cntThreads", wintypes.DWORD),
                 ("th32ParentProcessID", wintypes.DWORD), ("pcPriClassBase", ctypes.c_long), ("dwFlags", wintypes.DWORD),
                 ("szExeFile", ctypes.c_wchar * 260)] if IS_WINDOWS else [])


def _children() -> dict[int, list[int]]:
    """Windows: every running process's children by parent pid (one Toolhelp snapshot)."""
    snap = _k32.CreateToolhelp32Snapshot(0x2, 0)   # TH32CS_SNAPPROCESS
    if snap in (None, wintypes.HANDLE(-1).value):
        raise ctypes.WinError(ctypes.get_last_error())
    try:
        entry = _PROCESSENTRY32W()
        entry.dwSize = ctypes.sizeof(entry)
        kids: dict[int, list[int]] = {}
        ok = _k32.Process32FirstW(snap, ctypes.byref(entry))
        while ok:
            kids.setdefault(int(entry.th32ParentProcessID), []).append(int(entry.th32ProcessID))
            ok = _k32.Process32NextW(snap, ctypes.byref(entry))
        return kids
    finally:
        _k32.CloseHandle(snap)


def _created(pid: int) -> int | None:
    """Windows: process `pid`'s creation time (FILETIME ticks), or None when it cannot be read (it exited, or it is
    refused): a process whose birth cannot be read is never walked into."""
    handle = _k32.OpenProcess(_PROCESS_QUERY_LIMITED_INFORMATION, False, pid)
    if not handle:
        return None
    try:
        times = [ctypes.c_ulonglong() for _ in range(4)]
        if not _k32.GetProcessTimes(handle, *(ctypes.byref(t) for t in times)):
            return None
        return times[0].value
    finally:
        _k32.CloseHandle(handle)


def _descendants(roots: set[int], kids: dict[int, list[int]], created=None) -> set[int]:
    """`roots` and every process below them in `kids` (a parent's pid, a child's: a child that left its parent's job is
    still its child). A recorded parent pid outlives its process and is reused, so a link is followed only when the
    process now holding the parent's pid was created no later than the child (`created`, `_created` by default): a child
    born before it is a dead parent's, not this one's."""
    created = created or _created
    seen, todo = set(roots), list(roots)
    while todo:
        parent = todo.pop()
        born = None
        for child in kids.get(parent, ()):
            if child in seen:
                continue
            born = created(parent) if born is None else born
            child_born = created(child)
            if born is None or child_born is None or child_born < born:
                continue
            seen.add(child)
            todo.append(child)
    return seen


def _job_pids(job) -> list[int]:
    ids = _PROCESS_ID_LIST()
    _check(_k32.QueryInformationJobObject(job, _JobObjectBasicProcessIdList, ctypes.byref(ids), ctypes.sizeof(ids),
                                          None))
    return [int(ids.ProcessIdList[i]) for i in range(ids.NumberOfProcessIdsInList)]


class _Unthrottler:
    """⛔ NO PROCESS OF A WATCHED TREE IS EXECUTION-SPEED THROTTLED. Windows 11 applies EcoQoS to the
    processes of a session it judges background, and the opt-out is per process: a child does not inherit it. Measured
    on the 32-processor host at 8 % load: a busy BelowNormal child used 0.07 CPU-s a second, 0.99 opted out; at Normal
    0.45 against 0.99; a grandchild of an opted-out child, 0.0. So one thread sweeps the process list of every watched
    Job object (`watch`) every `SWEEP_S` and opts out each member it has not yet; a member that exited first needs
    nothing, and one that refuses is said on standard error, once per pid, never swallowed."""

    SWEEP_S = 0.2

    def __init__(self):
        import threading  # noqa: PLC0415
        self._lock = threading.Lock()
        self._jobs: dict[int, set[int]] = {}   # job handle -> the members already opted out
        self._said: set[int] = set()
        self._thread = threading.Thread(target=self._run, name="process-job-unthrottle", daemon=True)
        self._started = False

    def watch(self, job) -> None:
        with self._lock:
            self._jobs.setdefault(job, set())
            if not self._started:
                self._started = True
                self._thread.start()
        self.sweep()

    def unwatch(self, job) -> None:
        """Stop sweeping `job` BEFORE its handle is closed, so the sweep never reads a closed or reused handle."""
        with self._lock:
            self._jobs.pop(job, None)

    def sweep(self) -> None:
        """One pass over every watched job, from ONE process snapshot and one reading of each process's birth, shared
        by all the jobs. The self-test runner watches a job per running self-test, so a snapshot per job would walk
        every process of the host once per running self-test every SWEEP_S (kb/Work PB7203, the keys measurement)."""
        with self._lock:
            if not self._jobs:
                return
            try:
                kids = _children()
            except OSError as e:
                self._say(0, f"process_job: the process list could not be read to opt watched jobs out of power "
                             f"throttling ({e}); they may run throttled")
                return
            births: dict[int, int | None] = {}

            def born(pid: int) -> int | None:
                if pid not in births:
                    births[pid] = _created(pid)
                return births[pid]

            for job, done in self._jobs.items():
                try:
                    # the job's members and their descendants: a process started with CREATE_BREAKAWAY_FROM_JOB (measured:
                    # the java.exe of gen-grammar-diagrams.ps1 under a test host) leaves every job, not its parent
                    listed = _descendants(set(_job_pids(job)), kids, born)
                except OSError as e:
                    self._say(-job, f"process_job: the members of job {job} could not be listed to opt them out of "
                                    f"power throttling ({e}); they may run throttled")
                    continue
                done &= listed
                for pid in sorted(listed - done):
                    try:
                        if unthrottle(pid):
                            done.add(pid)
                    except OSError as e:
                        self._say(pid, f"process_job: pid {pid} refused the opt-out of power throttling ({e}); "
                                       "it may run throttled")
                        done.add(pid)

    def _say(self, key: int, text: str) -> None:
        if key not in self._said:
            self._said.add(key)
            print(text, file=sys.stderr, flush=True)

    def _run(self) -> None:
        while True:
            time.sleep(self.SWEEP_S)
            self.sweep()


_UNTHROTTLER = _Unthrottler() if IS_WINDOWS else None
_TREE_JOB = None  # the membership job `unthrottle_tree` put this process in, kept for the life of the process


def unthrottle_tree() -> None:
    """Windows: opt THIS process, and every process it starts from now on, its descendants' descendants and orphans
    included, out of execution-speed throttling (`_Unthrottler`): the process joins a Job object that limits nothing
    (no kill on close; a child may break away, as `detached.py`'s do), whose members the sweep opts out. The gate calls
    it first. Idempotent. A refusal raises OSError: the caller says it. POSIX: nothing."""
    global _TREE_JOB
    if not IS_WINDOWS or _TREE_JOB is not None:
        return
    _set_unthrottled(_k32.GetCurrentProcess())
    job = _k32.CreateJobObjectW(None, None)
    _check(job)
    info = _EXTENDED_LIMIT()
    info.BasicLimitInformation.LimitFlags = _JOB_OBJECT_LIMIT_BREAKAWAY_OK
    try:
        _check(_k32.SetInformationJobObject(job, _JobObjectExtendedLimitInformation, ctypes.byref(info),
                                            ctypes.sizeof(info)))
        _check(_k32.AssignProcessToJobObject(job, _k32.GetCurrentProcess()))
    except OSError:
        _k32.CloseHandle(job)
        raise
    _TREE_JOB = job
    _UNTHROTTLER.watch(job)


#: Windows priority classes (GetPriorityClass); the two a child inherits from its creator are IDLE and BELOW_NORMAL.
_IDLE_PRIORITY_CLASS, _BELOW_NORMAL_PRIORITY_CLASS = 0x40, 0x4000
#: POSIX: the niceness BelowNormal is read as. A child inherits its creator's niceness.
BELOW_NORMAL_NICE = 10


_GOVERNED_JOB = None  # the job `bind_governed` put this process in, kept for the life of the process
_GOVERNED_NAME = ""   # its name


def bind_governed(cpu_rate: int) -> str:
    """THE GOVERNED JOB (scripts/pipeline/capacity.py `govern`, its one caller): put THIS process, and so every process
    it starts from now on at any depth, under BelowNormal and a CPU hard cap. Windows: a NAMED Job object whose
    PRIORITY_CLASS limit holds every member at the BELOW_NORMAL priority class (a member that sets Normal for itself
    stays BelowNormal) and whose CPU rate control is a HARD CAP of `cpu_rate` hundredths of a percent of the whole host;
    it kills nothing on close and grants breakaway, so `detached.py`'s CREATE_BREAKAWAY_FROM_JOB still starts a process
    outside it, as that module states (such a process is no member, `in_job_named`, and governs itself again). POSIX: a
    niceness of at least BELOW_NORMAL_NICE, which every child inherits (a process already lower stays where it is), and
    no CPU cap. Returns the job's name (POSIX: ""). Idempotent. OSError when the system refuses."""
    global _GOVERNED_JOB, _GOVERNED_NAME
    if not 1 <= cpu_rate <= 10000:
        raise ValueError(f"cpu_rate {cpu_rate} is not within 1..10000 hundredths of a percent")
    if not IS_WINDOWS:
        if os.getpriority(os.PRIO_PROCESS, 0) < BELOW_NORMAL_NICE:
            os.setpriority(os.PRIO_PROCESS, 0, BELOW_NORMAL_NICE)
        return ""
    if _GOVERNED_JOB is not None:
        return _GOVERNED_NAME
    name = f"WiseOwlCobolGoverned-{os.getpid()}-{_created(os.getpid()) or 0}"
    job = _k32.CreateJobObjectW(None, name)
    _check(job)
    try:
        info = _EXTENDED_LIMIT()
        info.BasicLimitInformation.LimitFlags = _JOB_OBJECT_LIMIT_BREAKAWAY_OK | _JOB_OBJECT_LIMIT_PRIORITY_CLASS
        info.BasicLimitInformation.PriorityClass = _BELOW_NORMAL_PRIORITY_CLASS
        _check(_k32.SetInformationJobObject(job, _JobObjectExtendedLimitInformation, ctypes.byref(info),
                                            ctypes.sizeof(info)))
        rate = _CPU_RATE_CONTROL(_CPU_RATE_CONTROL_ENABLE | _CPU_RATE_CONTROL_HARD_CAP, cpu_rate)
        _check(_k32.SetInformationJobObject(job, _JobObjectCpuRateControlInformation, ctypes.byref(rate),
                                            ctypes.sizeof(rate)))
        _check(_k32.AssignProcessToJobObject(job, _k32.GetCurrentProcess()))
    except OSError:
        _k32.CloseHandle(job)
        raise
    _GOVERNED_JOB, _GOVERNED_NAME = job, name
    return name


def in_job_named(name: str) -> bool:
    """Windows: whether THIS process is in the job `name` names (the governed job its creator made, which a process
    started with breakaway has left). False when no job has that name. POSIX: False."""
    if not IS_WINDOWS or not name:
        return False
    job = _k32.OpenJobObjectW(_JOB_OBJECT_QUERY, False, name)
    if not job:
        return False
    try:
        inside = wintypes.BOOL()
        _check(_k32.IsProcessInJob(_k32.GetCurrentProcess(), job, ctypes.byref(inside)))
        return bool(inside.value)
    finally:
        _k32.CloseHandle(job)


def job_limits(name: str) -> tuple[bool, int | None]:
    """Windows: what the job `name` names holds its members to: whether its PRIORITY_CLASS limit holds them at the
    BELOW_NORMAL class, and its CPU hard cap in hundredths of a percent (None: no hard cap). OSError when no job has that
    name. POSIX: (False, None), there being no such job."""
    if not IS_WINDOWS:
        return False, None
    job = _k32.OpenJobObjectW(_JOB_OBJECT_QUERY, False, name)
    _check(job)
    try:
        info = _EXTENDED_LIMIT()
        _check(_k32.QueryInformationJobObject(job, _JobObjectExtendedLimitInformation, ctypes.byref(info),
                                              ctypes.sizeof(info), None))
        rate = _CPU_RATE_CONTROL()
        _check(_k32.QueryInformationJobObject(job, _JobObjectCpuRateControlInformation, ctypes.byref(rate),
                                              ctypes.sizeof(rate), None))
    finally:
        _k32.CloseHandle(job)
    basic = info.BasicLimitInformation
    below = bool(basic.LimitFlags & _JOB_OBJECT_LIMIT_PRIORITY_CLASS) and basic.PriorityClass == _BELOW_NORMAL_PRIORITY_CLASS
    return below, (int(rate.CpuRate) if rate.ControlFlags & _CPU_RATE_CONTROL_HARD_CAP else None)


def set_priority_normal() -> None:
    """Ask for the Normal priority class (Windows) or niceness 0 (POSIX) for THIS process: what a governed member must not
    obtain (the governed job's self-test asks it of a grandchild). OSError when the system refuses outright."""
    if IS_WINDOWS:
        _check(_k32.SetPriorityClass(_k32.GetCurrentProcess(), _NORMAL_PRIORITY_CLASS))
        return
    os.setpriority(os.PRIO_PROCESS, 0, 0)


def runs_below_normal(pid: int) -> bool:
    """Whether process `pid` runs at BelowNormal or lower (`bind_governed`'s reading). OSError when it cannot be read."""
    if IS_WINDOWS:
        handle = _k32.OpenProcess(_PROCESS_QUERY_LIMITED_INFORMATION, False, pid)
        _check(handle)
        try:
            got = _k32.GetPriorityClass(handle)
            _check(got)
        finally:
            _k32.CloseHandle(handle)
        return got in (_IDLE_PRIORITY_CLASS, _BELOW_NORMAL_PRIORITY_CLASS)
    return os.getpriority(os.PRIO_PROCESS, pid) >= BELOW_NORMAL_NICE


# ── THE TREE ON POSIX (the module docstring, THE MECHANISM) ────────────────────────────────────────────────────────

def job_ids(env: Mapping[str, str]) -> list[str]:
    """The process jobs the environment `env` names (JOBS_ENV), outermost first: the jobs a process started with it is
    in. This process's own: `job_ids(os.environ)`."""
    return parse_jobs(env.get(JOBS_ENV, ""))


def parse_jobs(value: str) -> list[str]:
    """THE ONE PARSE of a mark's value (JOBS_ENV): its ids, in order. The mark's contract (JOBS_ENV): `JobMark.Parse`."""
    return [j for j in value.split(":") if j]


def mark_value(env: Mapping[str, str], own: str) -> str:
    """THE ONE JOIN of a mark's value (JOBS_ENV) for a job a process with the environment `env` starts: the jobs `env`
    names, outermost first, and the job's own id `own` after them. The mark's contract (JOBS_ENV): `JobMark.Value`."""
    return ":".join([*job_ids(env), own])


def format_job_id(pid: int, start: int, n: int) -> str:
    """THE ONE FORMAT of a job id (JOBS_ENV): the `n`th job of the process `pid` that started at `start` (clock ticks
    since boot), `<pid>.<start>.<n>`. The mark's contract (JOBS_ENV): `JobMark.Id`."""
    return f"{pid}.{start}.{n}"


def job_owner(job: str) -> tuple[int, int] | None:
    """The owner of the job id `job` (`format_job_id`) as (pid, start); None for another shape of id: three parts, the
    first two ASCII digits. The mark's contract (JOBS_ENV): `JobMark.Owner`."""
    parts = job.split(".")
    if len(parts) != 3 or not all(p.isascii() and p.isdigit() for p in parts[:2]):
        return None
    return int(parts[0]), int(parts[1])


def _environ_jobs(pid: int) -> frozenset[str]:
    """The ids of the jobs in the environment process `pid` was started with (/proc/<pid>/environ, JOBS_ENV); empty when
    it names none or cannot be read (the process has exited or is a zombie, or it is not ours to read)."""
    try:
        with open(f"/proc/{pid}/environ", "rb") as fh:
            block = fh.read()
    except OSError:
        return frozenset()
    for entry in block.split(b"\0"):
        if entry.startswith(_JOBS_ENTRY):
            return frozenset(parse_jobs(entry[len(_JOBS_ENTRY):].decode("ascii", "replace")))
    return frozenset()


def _tree_readable() -> bool:
    """Whether this host can read a POSIX tree as THE MECHANISM does: Linux, with /proc (where it cannot, the group is
    all there is)."""
    return sys.platform.startswith("linux") and os.path.isdir("/proc/self")


def _new_job_id() -> str:
    """Linux: the id of a job this process starts (JOBS_ENV), which names this process as its owner."""
    from detached import proc_stat  # noqa: PLC0415  (this directory's: the one parse of /proc/<pid>/stat)
    me = os.getpid()
    stat = proc_stat(me)
    if stat is None:
        raise OSError(f"process_job: /proc/{me}/stat, this process's own, cannot be read")
    return format_job_id(me, stat.start, next(_JOB_COUNT))


class _PosixTree:
    """Linux: THE ONE READ of a tree's members (the module docstring, THE MECHANISM), and its kill. A process job's
    tree: `group` its root's pid and `ids` its own job id; `kill_group_tree`'s: `group` alone. `leader_start` is the
    group leader's start (ProcStat.start) when it is known.

    A process is a MEMBER when its process group is the tree's group while that group stands, or its environment names
    one of the tree's jobs, or its parent is a member, or an earlier read found it a member (the same pid and start).
    The tree's jobs are its own and every job a member started (a job's id names its owner). Each read keeps what it
    learned for the next: a process read once as a member stays a member while it lives, and the owner of the jobs it
    started after it has exited. A process the kill has signalled reads an EMPTY environment once its exit has
    released its memory, while /proc still says it runs; its parent may have exited by then, so neither its mark nor
    its parent would keep it, and the kill's last read would end with it still running. THE GROUP STANDS until a read finds it empty (`killpg(group, 0)`
    fails), or finds its id held by a process that started at another time than its leader: a group's id is never
    handed to another process while the group holds one, so a group read empty, or an id reused, is never read or
    signalled again."""

    def __init__(self, group: int, leader_start: int | None, ids: Iterable[str] = ()):
        self.group, self.leader_start = group, leader_start
        self.ids: set[str] = set(ids)
        self.owners: set[tuple[int, int]] = set()   # (pid, start) of every process a read found a member
        self.group_ended = False
        self._lock = threading.Lock()   # a watchdog thread reads while another thread kills

    def read(self) -> "dict[int, ProcStat]":
        """Every member as /proc reads it now, by pid, a zombie included (`ProcStat.running` tells which run)."""
        from detached import proc_stat  # noqa: PLC0415  (this directory's: the one parse of /proc/<pid>/stat)
        with self._lock:
            if not self.group_ended:
                try:
                    os.killpg(self.group, 0)
                except ProcessLookupError:
                    self.group_ended = True
                except PermissionError:
                    pass   # it holds processes, none of them ours to signal
            procs: dict[int, ProcStat] = {}
            for entry in os.listdir("/proc"):
                if entry.isdigit() and (stat := proc_stat(int(entry))) is not None:
                    procs[int(entry)] = stat
            leader = procs.get(self.group)
            if leader is not None and self.leader_start is not None and leader.start != self.leader_start:
                self.group_ended = True
            jobs = {pid: _environ_jobs(pid) for pid in procs}
            children: dict[int, list[int]] = {}
            for pid, stat in procs.items():
                children.setdefault(stat.ppid, []).append(pid)
            members = {pid for pid, stat in procs.items()
                       if (not self.group_ended and stat.pgid == self.group) or jobs[pid] & self.ids
                       or (pid, stat.start) in self.owners}
            todo = list(members)
            while todo:
                while todo:   # every descendant of a member, by parent link
                    for child in children.get(todo.pop(), ()):
                        if child not in members:
                            members.add(child)
                            todo.append(child)
                # every process of a job a member started
                self.owners.update((pid, procs[pid].start) for pid in members)
                self.ids.update(j for pid in procs for j in jobs[pid] if job_owner(j) in self.owners)
                todo = [pid for pid in procs if pid not in members and jobs[pid] & self.ids]
                members.update(todo)
            return {pid: procs[pid] for pid in sorted(members)}

    def end(self, deadline: float, wait: bool) -> None:
        """Kill every member: FREEZE, then KILL. Each running member is stopped (SIGSTOP) and the tree read again, until
        a read finds no running member it has not stopped. A stopped process starts nothing, and a child one started
        before its stop is read with that parent still there to link it, so the last read holds every member, and each
        is then killed (SIGKILL). A kill without the freeze can end a parent before its newest child is read, and that
        child, re-parented, can then fall outside the read. Every signal goes to a process the read just found
        (`detached.signal_exact`), never to the calling process. With `wait` (`ProcessJob.kill`) it returns once a read
        finds no member running, killing any it finds still running. Past `deadline` OSError names the members still
        running, every stopped one killed first."""
        from detached import signal_exact  # noqa: PLC0415  (this directory's: the one signal to a process just read)
        me = os.getpid()
        stopped: set[tuple[int, int]] = set()
        try:
            while fresh := [(pid, stat.start) for pid, stat in self.read().items()
                            if stat.running and pid != me and (pid, stat.start) not in stopped]:
                for pid, start in fresh:
                    signal_exact(pid, start, signal.SIGSTOP)
                stopped.update(fresh)
                if time.monotonic() >= deadline:
                    raise OSError(f"process_job: pids {sorted(p for p, _ in fresh)} of {self.group}'s tree were still "
                                  "starting processes when its kill's bound was reached")
        finally:
            for pid, start in stopped:
                signal_exact(pid, start, signal.SIGKILL)
        while wait and (running := [(pid, stat.start) for pid, stat in self.read().items()
                                    if stat.running and pid != me]):
            if time.monotonic() >= deadline:
                raise OSError(f"process_job: pids {sorted(p for p, _ in running)} of {self.group}'s tree survived "
                              "its kill")
            for pid, start in running:
                if (pid, start) not in stopped:
                    signal_exact(pid, start, signal.SIGKILL)
                    stopped.add((pid, start))
            time.sleep(0.01)


def kill_group_tree(group: int) -> None:
    """POSIX: kill the tree anchored at the process group `group`, `detached.kill_tree`'s: every process of the group,
    every descendant of one by parent link, and every process of a job one of them started (`_PosixTree`, the read of a
    job's tree), without waiting for them to end. Where the tree cannot be read (no /proc), the group alone."""
    if not _tree_readable():
        try:
            os.killpg(group, signal.SIGKILL)
        except ProcessLookupError:
            pass
        return
    from detached import proc_stat  # noqa: PLC0415  (this directory's: the one parse of /proc/<pid>/stat)
    leader = proc_stat(group)
    _PosixTree(group, None if leader is None else leader.start).end(time.monotonic() + ProcessJob.KILL_BOUND_S, False)


class ProcessJob:
    """One root process and everything it starts, stopped as one (module docstring). Use it as a context manager: the
    block's end kills whatever of the tree is still alive, so nothing it started outlives its caller's step."""

    def __init__(self, popen: subprocess.Popen, job=None, tree: _PosixTree | None = None):
        self.popen, self._job, self._tree = popen, job, tree

    @classmethod
    def start(cls, argv: list[str], **kw) -> "ProcessJob":
        """Start `argv` as the root of a held tree; `kw` are subprocess.Popen's (give stdout/stderr FILES). On POSIX the
        root's environment (`env`, else this process's) carries the tree's mark: the jobs this process is in and the new
        job's own id (JOBS_ENV), whatever `env` says of it."""
        if not IS_WINDOWS:
            if not _tree_readable():
                return cls(subprocess.Popen(argv, start_new_session=True, **kw))
            from detached import proc_stat  # noqa: PLC0415  (this directory's: the one parse of /proc/<pid>/stat)
            own = _new_job_id()
            kw["env"] = {**(os.environ if kw.get("env") is None else kw["env"]), JOBS_ENV: mark_value(os.environ, own)}
            p = subprocess.Popen(argv, start_new_session=True, **kw)
            root = proc_stat(p.pid)   # ours until it is waited for, so it is there to read, a zombie at the least
            return cls(p, tree=_PosixTree(p.pid, None if root is None else root.start, (own,)))
        job = _new_job()
        try:
            p = subprocess.Popen(argv, creationflags=kw.pop("creationflags", 0) | _CREATE_SUSPENDED, **kw)
        except BaseException:
            _k32.CloseHandle(job)
            raise
        handle = _k32.OpenProcess(_PROCESS_TERMINATE | _PROCESS_SET_QUOTA | _PROCESS_SUSPEND_RESUME
                                  | _PROCESS_SET_INFORMATION, False, p.pid)
        try:
            _check(handle)
            _check(_k32.AssignProcessToJobObject(job, handle))
            _set_unthrottled(handle)   # before it runs a single instruction; its descendants by the sweep (_Unthrottler)
            _UNTHROTTLER.watch(job)
            if _ntdll.NtResumeProcess(handle) != 0:
                raise OSError(f"process_job: NtResumeProcess failed for pid {p.pid}")
        except BaseException:
            p.kill()
            p.wait()
            _UNTHROTTLER.unwatch(job)
            _k32.CloseHandle(job)
            raise
        finally:
            if handle:
                _k32.CloseHandle(handle)
        return cls(p, job)

    @property
    def pid(self) -> int:
        return self.popen.pid

    def wait(self, timeout: float | None = None) -> int:
        """The root's exit code; subprocess.TimeoutExpired when it is still running after `timeout` seconds."""
        return self.popen.wait(timeout)

    def alive(self) -> list[int]:
        """The pids of the tree still running (the root's included while it runs). Running is `ProcStat.running`, the
        state `detached.pid_alive`, the scripts' one liveness probe, reads: a zombie holds nothing and is dead. On Linux
        the members are `_PosixTree.read`'s; `killpg(pgid, 0)` alone answers for a zombie too, and a killed orphan
        stays one until whatever adopted it reaps it (a CI runner's subreaper reaps late: the merge group of #1475 read
        the killed grandchild as still in the tree). Where there is no /proc the group signal is all there is."""
        if not IS_WINDOWS:
            if self._tree is None:
                try:
                    os.killpg(self.popen.pid, 0)
                except (ProcessLookupError, PermissionError):
                    return []
                return [self.popen.pid]
            return [pid for pid, stat in self._tree.read().items() if stat.running]
        if self._job is None:
            return []
        return _job_pids(self._job)

    def cpu_seconds(self) -> float | None:
        """The CPU seconds (user and kernel) the WHOLE tree has used since it started, every member's, the exited ones'
        included (what the gate's hang watchdog reads, `gate_watchdog`). Windows: the job's accounting
        (JobObjectBasicAccountingInformation, which counts every process ever in the job). Linux: the running members'
        utime and stime and their reaped children's (/proc/<pid>/stat fields 14 to 17), from the read `alive` makes,
        so a member that exited and was reaped by another member still counts; one reaped by a process outside the tree
        does not, so the reading can fall, and a reader compares it only with its own earlier reading (a fall is no
        progress). None where it cannot be read (no job, no /proc): the caller cannot judge the tree's idleness and
        must say so."""
        if not IS_WINDOWS:
            if self._tree is None:
                return None
            return sum(stat.cpu_ticks for stat in self._tree.read().values() if stat.running) / os.sysconf("SC_CLK_TCK")
        if self._job is None:
            return None
        info = _BASIC_ACCOUNTING()
        _check(_k32.QueryInformationJobObject(self._job, _JobObjectBasicAccountingInformation, ctypes.byref(info),
                                              ctypes.sizeof(info), None))
        return (info.TotalUserTime + info.TotalKernelTime) / 1e7   # 100-nanosecond units

    def kill(self) -> None:
        """Kill the root and every process of its tree, orphaned or in a job of its own, and return only once EVERY one
        of them is gone: a caller may then read, move or delete the files the tree wrote. A member still running
        `KILL_BOUND_S` after the kill is the defect this module exists for: OSError naming its pid. Idempotent.

        Gone is not what the kill call or the job's pid list says. TerminateJobObject and SIGKILL only REQUEST the end,
        and Windows drops a process from the job's pid list BEFORE it closes that process's handles: on a loaded host an
        orphan that inherited the root's output file still held it after `alive()` read empty (18 of 50). A process
        object is signaled only once its handle table is run down, so on Windows the kill opens a SYNCHRONIZE handle to
        every member BEFORE terminating the job and waits on each; on POSIX a member's descriptors are closed before it
        is a zombie, which the tree's read (`_PosixTree.end`) already reads as ended."""
        deadline = time.monotonic() + self.KILL_BOUND_S
        if IS_WINDOWS:
            if self._job is not None:
                self._terminate_and_await(deadline)
        elif self._tree is not None:
            self._tree.end(deadline, True)
        else:
            try:
                os.killpg(self.popen.pid, signal.SIGKILL)
            except ProcessLookupError:
                pass
        try:
            self.popen.wait(max(0.0, deadline - time.monotonic()))
        except subprocess.TimeoutExpired:  # a root the kill did not reach is the defect this module exists for
            raise OSError(f"process_job: pid {self.popen.pid} survived its tree's kill") from None
        if not IS_WINDOWS and self._tree is None:
            while survivors := self.alive():
                if time.monotonic() >= deadline:
                    raise OSError(f"process_job: pids {survivors} of {self.popen.pid}'s tree survived its kill")
                time.sleep(0.01)

    KILL_BOUND_S = 30.0

    def _terminate_and_await(self, deadline: float) -> None:
        """Windows: hold every member, terminate the job, and wait until each held process object is signaled. The
        members are re-read after each pass, so a process a member started between the hold and the terminate is
        caught while it is still listed."""
        waited: set[int] = set()
        while True:
            held = self._hold_members(waited)
            _k32.TerminateJobObject(self._job, 1)
            if not held:
                return
            try:
                self._await(held, deadline)
            finally:
                for h in held.values():
                    _k32.CloseHandle(h)
            waited.update(held)

    def _hold_members(self, skip: set[int]) -> dict[int, int]:
        """A SYNCHRONIZE handle to each listed member not in `skip`; a pid that is gone, or reused by a process outside
        the job between the listing and the open, is not held (it is no member)."""
        held: dict[int, int] = {}
        for pid in self.alive():
            if pid in skip:
                continue
            h = _k32.OpenProcess(_SYNCHRONIZE | _PROCESS_QUERY_LIMITED_INFORMATION, False, pid)
            if not h:
                continue
            member = wintypes.BOOL()
            if not _k32.IsProcessInJob(h, self._job, ctypes.byref(member)):
                err = ctypes.WinError(ctypes.get_last_error())
                _k32.CloseHandle(h)
                for other in held.values():
                    _k32.CloseHandle(other)
                raise err
            if member.value:
                held[pid] = h
            else:
                _k32.CloseHandle(h)
        return held

    @staticmethod
    def _await(held: dict[int, int], deadline: float) -> None:
        """Wait until every held process object is signaled; OSError naming the pids still running at `deadline`."""
        items = list(held.items())
        for i in range(0, len(items), _MAXIMUM_WAIT_OBJECTS):
            chunk = items[i:i + _MAXIMUM_WAIT_OBJECTS]
            arr = (wintypes.HANDLE * len(chunk))(*(h for _, h in chunk))
            ms = int(max(0.0, deadline - time.monotonic()) * 1000)
            rc = _k32.WaitForMultipleObjects(len(chunk), arr, True, ms)
            if rc == _WAIT_TIMEOUT:
                survivors = [pid for pid, h in chunk
                             if _k32.WaitForMultipleObjects(1, (wintypes.HANDLE * 1)(h), True, 0) == _WAIT_TIMEOUT]
                raise OSError(f"process_job: pids {survivors} of a tree survived its kill")
            if not _WAIT_OBJECT_0 <= rc < _WAIT_OBJECT_0 + len(chunk):
                raise ctypes.WinError(ctypes.get_last_error())

    def close(self) -> None:
        """Kill what is left and release the job."""
        self.kill()
        if IS_WINDOWS and self._job is not None:
            _UNTHROTTLER.unwatch(self._job)
            _k32.CloseHandle(self._job)
            self._job = None

    def __enter__(self) -> "ProcessJob":
        return self

    def __exit__(self, *exc) -> None:
        self.close()


# ── self-test ───────────────────────────────────────────────────────────────────────────────────────────────────

def _self_test() -> int:
    import tempfile
    from pathlib import Path
    fails: list[str] = []

    def check(name: str, got, want) -> None:
        ok = got == want
        print(f"{'PASS' if ok else 'FAIL'}: {name}" + ("" if ok else f" — got {got!r}, want {want!r}"))
        if not ok:
            fails.append(name)

    from detached import pid_alive, proc_stat  # this directory's: the one liveness probe
    from sharedfile import await_text, read_text  # this directory's: the one read of a file another process writes

    if sys.platform.startswith("linux"):
        # Adopt this test's orphans and do not reap them until the end: a killed orphan then stays a
        # zombie, as under a CI runner's late-reaping subreaper, so the zombie case runs on every host, not only on one
        # whose init is slow. PR_SET_CHILD_SUBREAPER = 36.
        import ctypes  # noqa: PLC0415
        if ctypes.CDLL(None, use_errno=True).prctl(36, 1, 0, 0, 0) != 0:
            fails.append("prctl(PR_SET_CHILD_SUBREAPER) failed")

    def orphan_tree(d: str, name: str) -> tuple[list[str], str]:
        """A root that starts a sleeping grandchild (which inherits the root's stdout), writes its pid and sleeps on. The
        pid is written WHOLE, to a temp file renamed onto the name, so `read_pid` reads all of it or no file."""
        pidfile = os.path.join(d, name + ".pid")
        sleeper = [sys.executable, "-c", "import time; time.sleep(600)"]
        return ([sys.executable, "-c", "import os, subprocess, time; p = subprocess.Popen(" + repr(sleeper)
                 + f", stdin=subprocess.DEVNULL); f = open({pidfile + '.tmp'!r}, 'w'); f.write(str(p.pid)); f.close(); "
                 + f"os.replace({pidfile + '.tmp'!r}, {pidfile!r}); time.sleep(600)"],
                pidfile)

    def read_pid(pidfile: str, job: "ProcessJob") -> int:
        """The grandchild's pid once the root has written it (no wall clock: a root that never writes is a hang). The
        read is the shared file's (`sharedfile.read_text`): the root's rename holds the file for an instant after the
        name appears, and a plain read in that instant is refused on Windows."""
        while (text := read_text(Path(pidfile))) is None:
            if job.popen.poll() is not None:
                raise OSError(f"process_job self-test: the root exited ({job.popen.returncode}) before it wrote "
                              f"{pidfile}")
            time.sleep(0.02)
        return int(text)

    with tempfile.TemporaryDirectory(prefix="process-job-") as d:
        pidfile = os.path.join(d, "grandchild.pid")
        # The root starts a grandchild that sleeps, writes its pid, and EXITS at once: the grandchild is an orphan,
        # the shape taskkill /T cannot reach and the one that hangs the runner.
        sleeper = [sys.executable, "-c", "import time; time.sleep(600)"]
        root_code = ("import subprocess, sys; p = subprocess.Popen(" + repr(sleeper) + ", stdin=subprocess.DEVNULL); "
                     f"open({pidfile!r}, 'w').write(str(p.pid))")
        with open(os.path.join(d, "out.txt"), "w", encoding="utf-8", newline="\n") as out:
            job = ProcessJob.start([sys.executable, "-c", root_code], stdout=out, stderr=out, stdin=subprocess.DEVNULL)
            with job:
                rc = job.wait()
                check("the root exits while its orphaned grandchild runs on", rc, 0)
                grand = int(open(pidfile, encoding="utf-8").read().strip())  # written before the root exited
                check("the orphan is still in the tree after its parent exited", bool(job.alive()), True)
                job.kill()
                check("kill reaches the orphaned grandchild (taskkill /T cannot), and returns once it is gone",
                      pid_alive(grand), False)
                check("nothing of the tree is left after kill", job.alive(), [])
                if sys.platform.startswith("linux"):
                    stat = proc_stat(grand)
                    check("the killed orphan is an unreaped zombie here, the case alive() must call dead",
                          stat.state if stat else "gone", "Z")
                    if stat:
                        os.waitpid(grand, 0)   # reap it now that the case is checked (ours only as its subreaper)

        # A root still running past its wait is TimeoutExpired, and the block's end kills it and its child. The
        # grandchild inherited out2.txt as its stdout, so the file is free only once the WHOLE tree is gone: a kill
        # that returns when the root is reaped lets the grandchild still hold the file (WinError 32 deleting out2.txt).
        out2 = os.path.join(d, "out2.txt")
        hold, pidfile2 = orphan_tree(d, "held")
        with open(out2, "w", encoding="utf-8", newline="\n") as out:
            job = ProcessJob.start(hold, stdout=out, stderr=out, stdin=subprocess.DEVNULL)
        with job:
            grand = read_pid(pidfile2, job)
            try:
                job.wait(1.0)
                timed_out = False
            except subprocess.TimeoutExpired:
                timed_out = True
            root = job.pid
        check("a root past its wait is TimeoutExpired", timed_out, True)
        check("the block's end kills a still-running root", pid_alive(root), False)
        check("the block's end returns once the grandchild is gone too", pid_alive(grand), False)
        try:
            os.remove(out2)
            freed = True
        except PermissionError as e:
            freed = f"{e}"
        check("the tree's output file is free once the block ends", freed, True)
        if sys.platform.startswith("linux") and proc_stat(grand):
            os.waitpid(grand, 0)

        # kill() returns only once every member is gone, and fails LOUDLY naming one the kill did not end. The tree's
        # kill primitives are stubbed to end the root alone, so the grandchild survives them: a kill()
        # that ignored the grandchild would return normally here, the root being reaped.
        tree, pidfile3 = orphan_tree(d, "survivor")
        with open(os.path.join(d, "out3.txt"), "w", encoding="utf-8", newline="\n") as out:
            job = ProcessJob.start(tree, stdout=out, stderr=out, stdin=subprocess.DEVNULL)
        with job:
            grand = read_pid(pidfile3, job)
            job.KILL_BOUND_S = 0.5   # the survivor never dies, so the bound is reached on any host
            if IS_WINDOWS:
                real = _k32.TerminateJobObject
                _k32.TerminateJobObject = lambda _job, _code: (job.popen.kill(), True)[1]
            else:
                import detached  # noqa: PLC0415  (this directory's: the signal the tree's kill sends)
                real, real_exact = os.killpg, detached.signal_exact
                os.killpg = lambda pg, sig: os.kill(pg, sig) if sig else real(pg, sig)
                detached.signal_exact = lambda pid, start, sig: pid == job.pid and real_exact(pid, start, sig)
            try:
                job.kill()
                raised = "kill() returned with a member still running"
            except OSError as e:
                raised = str(grand) in str(e) or f"the error does not name pid {grand}: {e}"
            finally:
                if IS_WINDOWS:
                    _k32.TerminateJobObject = real
                else:
                    os.killpg, detached.signal_exact = real, real_exact
            check("a member the kill does not end fails kill() loudly, naming its pid", raised, True)
            del job.KILL_BOUND_S
        check("the real kill then ends the survivor", pid_alive(grand), False)
        if sys.platform.startswith("linux") and proc_stat(grand):
            os.waitpid(grand, 0)

    # A TREE A MEMBER CANNOT LEAVE (the module docstring, THE MECHANISM): a job started inside a job is in the outer
    # tree at any depth, whatever environment each start passes, and after the process between them has exited; a
    # member that starts a session of its own stays in the tree, by its mark once its parent has exited, by its parent
    # link when it has no mark. Each process of a case runs NEST at its level: it does its level's STEP, which starts
    # the next level, writes its pid, then sleeps or exits as the step says:
    #   job     the next level is the root of a ProcessJob started with an environment without the mark; it waits for
    #           that root and sleeps on, holding the job unclosed (a closed job would end what this case proves)
    #   fork    the next level is a plain child; it sleeps on          orphan   the same; it exits
    #   detach  the next level leads a session of its own (POSIX); it exits
    #   leave   the next level leads a session of its own (POSIX) in an environment without the mark; it sleeps on
    #   sleep   it sleeps                                              spin     it spins (CPU), until killed
    # The waits are hang guards, never a verdict. Whatever a case finds, its end ends every process it made that still
    # runs and reaps the ones this test adopted (`end_case`), so a failing case leaves nothing behind either.
    def hang_guard(done, what: str, limit_s: float = 120.0) -> None:
        bound = time.monotonic() + limit_s
        while not done():
            if time.monotonic() > bound:
                raise TimeoutError(f"never saw {what}")
            time.sleep(0.02)

    def running(pid: int, start: int | None) -> bool:
        """Whether the process a case read as `pid` (on Linux the one that started at `start`) still runs."""
        if IS_WINDOWS:
            return pid_alive(pid)
        stat = proc_stat(pid)
        return stat is not None and stat.running and stat.start == start

    def own_cpu(pid: int) -> float:
        """The CPU seconds process `pid` alone has used, 0.0 once it cannot be read."""
        if not IS_WINDOWS:
            stat = proc_stat(pid)
            return 0.0 if stat is None else stat.cpu_ticks / os.sysconf("SC_CLK_TCK")
        from ctypes import byref, c_ulonglong  # noqa: PLC0415  (this function's own: `ctypes` is a Linux arm's name here)
        handle = _k32.OpenProcess(_PROCESS_QUERY_LIMITED_INFORMATION, False, pid)
        if not handle:
            return 0.0
        try:
            times = [c_ulonglong() for _ in range(4)]   # creation, exit, kernel, user
            ok = _k32.GetProcessTimes(handle, *(byref(t) for t in times))
            return (times[2].value + times[3].value) / 1e7 if ok else 0.0
        finally:
            _k32.CloseHandle(handle)

    def end_case(who: dict[int, tuple[int, int | None]]) -> None:
        from detached import signal_exact  # noqa: PLC0415  (this directory's: the one signal to a process just read)
        for pid, start in who.values():
            if running(pid, start):
                if IS_WINDOWS:
                    subprocess.run(["taskkill", "/F", "/PID", str(pid)], capture_output=True, check=False)
                elif start is not None:
                    signal_exact(pid, start, signal.SIGKILL)
        for level, (pid, start) in who.items():
            hang_guard(lambda: not running(pid, start), f"the end of process {pid}")
            stat = None if IS_WINDOWS or level == 0 else proc_stat(pid)   # level 0 is the job's root, its own to reap
            if stat is not None and stat.state == "Z" and stat.ppid == os.getpid() and stat.start == start:
                os.waitpid(pid, 0)

    nest_code = (
        "import os, subprocess, sys, time\n"
        "here, d, name, level, steps = sys.argv[1], sys.argv[2], sys.argv[3], int(sys.argv[4]), sys.argv[5:]\n"
        "sys.path.insert(0, here)\n"
        "import process_job\n"
        "step = steps[level]\n"
        "after = [sys.executable, __file__, here, d, name, str(level + 1), *steps]\n"
        "unmarked = {k: v for k, v in os.environ.items() if k != process_job.JOBS_ENV}\n"
        "if step == 'job':\n"
        "    job = process_job.ProcessJob.start(after, env=unmarked, stdin=subprocess.DEVNULL)\n"
        "elif step in ('fork', 'orphan'):\n"
        "    subprocess.Popen(after, stdin=subprocess.DEVNULL)\n"
        "elif step in ('detach', 'leave'):\n"
        "    subprocess.Popen(after, stdin=subprocess.DEVNULL, start_new_session=os.name != 'nt',\n"
        "                     env=unmarked if step == 'leave' else None)\n"
        "tmp = os.path.join(d, f'{name}.{level}.tmp')\n"
        "with open(tmp, 'w', encoding='utf-8') as f:\n"
        "    f.write(str(os.getpid()))\n"
        "os.replace(tmp, os.path.join(d, f'{name}.{level}.pid'))\n"
        "if step == 'job':\n"
        "    job.wait()\n"
        "end = time.monotonic() + 600\n"
        "if step == 'spin':\n"
        "    while time.monotonic() < end:\n"
        "        sum(range(10000))\n"
        "elif step not in ('orphan', 'detach'):\n"
        "    time.sleep(600)\n")

    case_numbers = itertools.count()

    def nest_case(d: str, label: str, steps: list[str], residue: tuple[int, ...] = (), blind: bool = False) -> None:
        """Run one case: the job, the levels `steps` make, what `alive`, `cpu_seconds` and `kill` read of them. A level
        in `residue` is THE RESIDUE (the module docstring): on POSIX the tree does not reach it, as the case says. With
        `blind`, on Linux, the tree is read once more after `alive` listed every member with every environment reading
        empty, as the kernel shows a process whose exit has released its memory: each member must still be listed."""
        name = f"case{next(case_numbers)}"
        nest = os.path.join(d, name + ".py")
        with open(nest, "w", encoding="utf-8", newline="\n") as f:
            f.write(nest_code)
        out_path = os.path.join(d, name + ".out")
        beyond = set() if IS_WINDOWS else set(residue)
        exits = {i for i, s in enumerate(steps) if s in ("orphan", "detach")}
        who: dict[int, tuple[int, int | None]] = {}
        try:
            with open(out_path, "w", encoding="utf-8", newline="\n") as out:
                outer = ProcessJob.start([sys.executable, nest, os.path.dirname(os.path.abspath(__file__)), d, name,
                                          "0", *steps], stdin=subprocess.DEVNULL, stdout=out, stderr=out)
            with outer:
                for level in range(len(steps)):
                    pid = int(await_text(Path(d) / f"{name}.{level}.pid", f"level {level}'s pid"))
                    stat = None if IS_WINDOWS else proc_stat(pid)
                    who[level] = (pid, None if stat is None else stat.start)
                for level in exits:
                    hang_guard(lambda: not running(*who[level]), f"the exit of level {level}")
                live = {level: pid for level, (pid, _) in who.items() if level not in exits}
                if steps[-1] == "spin":
                    spinner, first = live[len(steps) - 1], outer.cpu_seconds() or 0.0
                    while ((outer.cpu_seconds() or 0.0) - first < 0.5 and own_cpu(spinner) < 2.0
                           and running(*who[len(steps) - 1])):
                        time.sleep(0.05)
                    check(f"{label}: the outer job's cpu_seconds counts the spinning process (0.5 CPU-s of it shows "
                          "before it has spun 2 CPU-s of its own)",
                          (outer.cpu_seconds() or 0.0) - first >= 0.5, True)
                listed = set(outer.alive())
                check(f"{label}: before the kill, the outer job's alive lists every process of the jobs inside it",
                      sorted(pid for level, pid in live.items() if level not in beyond and pid not in listed), [])
                if blind and not IS_WINDOWS:
                    seen = globals()["_environ_jobs"]
                    globals()["_environ_jobs"] = lambda pid: frozenset()
                    try:
                        still = set(outer.alive())
                    finally:
                        globals()["_environ_jobs"] = seen
                    check(f"{label}: with every environment reading empty, as a dying process's does, alive still lists "
                          "each member an earlier read found",
                          sorted(pid for level, pid in live.items() if level not in beyond and pid not in still), [])
                outer.kill()
                check(f"{label}: when the outer job's kill returns, nothing of it is left running",
                      sorted(pid for level, pid in live.items() if level not in beyond and running(*who[level])), [])
                if beyond:
                    check(f"{label}: POSIX, the stated limit: alive did not list it and the kill did not reach it",
                          [(live[level] in listed, running(*who[level])) for level in sorted(beyond)],
                          [(False, True)] * len(beyond))
        except (OSError, TimeoutError) as e:
            said = open(out_path, encoding="utf-8", errors="replace").read()[-400:] if os.path.exists(out_path) else ""
            check(f"{label}: the case runs to its end", f"{type(e).__name__}: {e}; its output {said!r}", "no error")
        finally:
            end_case(who)

    if IS_WINDOWS or _tree_readable():
        with tempfile.TemporaryDirectory(prefix="process-job-nest-") as d:
            nest_case(d, "a job inside a job", ["job", "fork", "sleep"])
            nest_case(d, "a job inside a job inside a job, each started with an environment without the mark",
                      ["job", "job", "fork", "sleep"])
            nest_case(d, "a job whose root has exited, its orphan adopted outside the tree", ["job", "orphan", "sleep"],
                      blind=True)
            nest_case(d, "a member that starts a session of its own and exits, as a detached launch does",
                      ["fork", "detach", "sleep"], blind=True)
            nest_case(d, "a session started in an environment without the mark, its parent alive", ["leave", "sleep"])
            nest_case(d, "a nested job's spinning process", ["job", "spin"])
            nest_case(d, "THE RESIDUE: a session started in an environment without the mark, its parent exited",
                      ["leave", "orphan", "sleep"], residue=(2,))
    else:
        print("SKIP: the nested-job cases: no /proc to read the tree from, so the group is all there is")

    # THE TREE'S CPU: a root that starts a busy grandchild and waits counts the grandchild's CPU; a tree
    # that only sleeps counts next to none. Each spins or sleeps until its marker file is removed, so no clock decides it.
    with tempfile.TemporaryDirectory(prefix="process-job-cpu-") as d:
        def tree(work: str) -> list[str]:
            child = [sys.executable, "-c", f"import os, time\nwhile os.path.exists({os.path.join(d, 'go')!r}): {work}"]
            return [sys.executable, "-c", f"import subprocess; subprocess.Popen({child!r}).wait()"]
        open(os.path.join(d, "go"), "w", encoding="utf-8", newline="\n").close()
        with open(os.path.join(d, "o.txt"), "w", encoding="utf-8", newline="\n") as out, ProcessJob.start(tree("sum(range(10000))"), stdout=out,
                                                                              stderr=out) as busy, \
                ProcessJob.start(tree("time.sleep(0.05)"), stdout=out, stderr=out) as idle:
            first = busy.cpu_seconds() or 0.0
            while (busy.cpu_seconds() or 0.0) - first < 0.5:   # the busy grandchild's CPU reaches the root's job
                if busy.popen.poll() is not None:
                    break
                time.sleep(0.05)
            spent, slept = (busy.cpu_seconds() or 0.0) - first, idle.cpu_seconds()
            os.remove(os.path.join(d, "go"))
            check("cpu_seconds counts a grandchild's CPU in its tree", spent >= 0.5, True)
            check("cpu_seconds of a sleeping tree is far below a busy one's", slept is not None and slept < spent, True)

    if IS_WINDOWS:
        # THE OPT-OUT OF POWER THROTTLING: the root before it resumes, a grandchild by the sweep. THE CONTROL is a
        # process in the default state, which reports throttling allowed: the query discriminates. A plain child of
        # this test is in that state only until a sweep reaches it: the test itself runs inside watched jobs (the
        # self-test runner's job for it, a gate's tree), and a sweep opts out every descendant of a watched job's
        # member. Each watching job opts a process out ONCE (`_Unthrottler.sweep`), so the control is put back in the
        # default state and read again until the reading stands: at most one round per watching job, never a wait.
        # The waits are hang bounds, never a judgement on speed.
        def settled(pid: int) -> bool:
            bound = time.monotonic() + 30
            while throttled(pid) and time.monotonic() < bound:
                time.sleep(0.05)
            return not throttled(pid)

        default_rounds = 16   # a hang bound: a self-test under a gate has two watching jobs above it

        def default_reads_throttled(pid: int) -> bool:
            """Whether process `pid`, put in the default state (the system decides: nothing controlled, nothing on),
            reads as one that may be throttled, once every watching job above it has acted on it."""
            for _ in range(default_rounds):
                handle = _k32.OpenProcess(_PROCESS_SET_INFORMATION, False, pid)
                _check(handle)
                try:
                    _set_power_throttling(handle, 0, 0)
                finally:
                    _k32.CloseHandle(handle)
                if throttled(pid):
                    return True
            return False

        sleeper = [sys.executable, "-c", "import time; time.sleep(600)"]
        control = subprocess.Popen(sleeper, stdin=subprocess.DEVNULL)
        try:
            check("control: a process in the default state may be throttled", default_reads_throttled(control.pid),
                  True)
        finally:
            control.kill()
            control.wait()
        with tempfile.TemporaryDirectory(prefix="process-job-throttle-") as d:
            hold, pidfile = orphan_tree(d, "throttle")
            with open(os.path.join(d, "o.txt"), "w", encoding="utf-8", newline="\n") as out, \
                    ProcessJob.start(hold, stdout=out, stderr=out, stdin=subprocess.DEVNULL) as job:
                check("a started root is not execution-speed throttled", throttled(job.pid), False)
                grandchild = read_pid(pidfile, job)
                check("the sweep opts the root's grandchild out too", settled(grandchild), True)
                # The control's own failure, made certain: a sweep has reached this process (the arm above), and the
                # query must still tell its default state from the opt-out.
                check("control: a process a sweep already opted out, put back in the default state, may be throttled",
                      default_reads_throttled(grandchild), True)
        unthrottle_tree()
        unthrottle_tree()
        check("unthrottle_tree opts this process out, idempotently", throttled(os.getpid()), False)
        child = subprocess.Popen(sleeper, stdin=subprocess.DEVNULL)
        try:
            check("unthrottle_tree opts out a child started by plain subprocess", settled(child.pid), True)
            check("the sweep's walk finds a child by its parent", child.pid in _descendants({os.getpid()}, _children()),
                  True)
            # A RECORDED PARENT PID OUTLIVES ITS PROCESS AND IS REUSED: a process that holds a pid now, but was created
            # after a process recording that pid as its parent, is not that process's parent. Here this process stands
            # as the parent of `child` with a birth AFTER the child's, so the walk must not follow it.
            births = {os.getpid(): (_created(child.pid) or 0) + 1, child.pid: _created(child.pid)}
            check("a pid holder created after a process that names it as parent is not walked into",
                  child.pid in _descendants({os.getpid()}, {os.getpid(): [child.pid]}, births.get), False)
            check("control: the same link with the parent born first is walked",
                  child.pid in _descendants({os.getpid()}, {os.getpid(): [child.pid]},
                                            {os.getpid(): 0, child.pid: births[child.pid]}.get), True)
        finally:
            child.kill()
            child.wait()
        # A DESCENDANT THAT IS NO MEMBER OF THE WATCHED JOB (the java.exe gen-grammar-diagrams.ps1 starts with
        # CREATE_BREAKAWAY_FROM_JOB) is reached by its parent link. Whether a breakaway is granted depends on the jobs
        # that enclose the caller, so the arm makes the same shape in a way that depends on none of them: the parent
        # joins a fresh job AFTER starting its child, and job membership is inherited only at a process's creation. One sweep of an Unthrottler watching that job alone must reach the child; the members
        # alone (`_job_pids`) would miss it.
        with tempfile.TemporaryDirectory(prefix="process-job-walk-") as d:
            script = os.path.join(d, "parent.py")
            with open(script, "w", encoding="utf-8", newline="\n") as f:
                f.write("import subprocess, time\n"
                        f"c = subprocess.Popen({sleeper!r}, stdin=subprocess.DEVNULL)\n"
                        "print(c.pid, flush=True)\n"
                        "time.sleep(600)\n")
            # the child's pid comes back on the parent's stdout: a line, or end of file if the parent died first
            parent = subprocess.Popen([sys.executable, script], stdin=subprocess.DEVNULL, stdout=subprocess.PIPE,
                                      text=True)
            late, kid = _k32.CreateJobObjectW(None, None), None
            try:
                _check(late)
                kid = int(parent.stdout.readline())
                handle = _k32.OpenProcess(_PROCESS_TERMINATE | _PROCESS_SET_QUOTA, False, parent.pid)
                _check(handle)
                try:
                    _check(_k32.AssignProcessToJobObject(late, handle))
                finally:
                    _k32.CloseHandle(handle)
                members = _job_pids(late)
                check("control: the late-joined job lists the parent and not its earlier child",
                      (parent.pid in members, kid in members), (True, False))
                walker = _Unthrottler()
                walker._jobs[late] = set()
                walker.sweep()
                check("one sweep opts out a descendant that is no member of the watched job, by its parent link",
                      kid in walker._jobs[late], True)
                # ONE SNAPSHOT A SWEEP, however many jobs it watches (the runner watches one per running self-test)
                more = [_k32.CreateJobObjectW(None, None) for _ in range(3)]
                # the count holds this thread's snapshots only: the module's own sweeper (`_UNTHROTTLER`, started
                # by an earlier arm's watch) reads `_children` on its thread every SWEEP_S
                snapshots, here = [], threading.get_ident()
                real_children = globals()["_children"]
                try:
                    for j in more:
                        _check(j)
                        walker._jobs[j] = set()
                    globals()["_children"] = (
                        lambda: (threading.get_ident() == here and snapshots.append(1)) or real_children())
                    walker.sweep()
                finally:
                    globals()["_children"] = real_children
                    for j in more:
                        walker._jobs.pop(j, None)
                        if j:
                            _k32.CloseHandle(j)
                check("a sweep of four watched jobs takes one process snapshot", len(snapshots), 1)
            finally:
                if kid is not None:
                    subprocess.run(["taskkill", "/F", "/PID", str(kid)], capture_output=True, check=False)
                parent.kill()
                parent.wait()
                if late:
                    _k32.CloseHandle(late)

    check("no job bound yet: bound_peak_bytes is None", bound_peak_bytes(), None)
    if IS_WINDOWS:
        bind_current()
        bind_current()
        check("bind_current is idempotent and holds one job", _CURRENT_JOB is not None, True)
        # A child in the job commits 300 MiB and exits: the job's peak covers it, a reading no process of the tree holds now.
        subprocess.run([sys.executable, "-c", "b = bytearray(300 << 20); b[::4096] = b'x' * len(b[::4096])"], check=True)
        check("the bound job's peak commit covers a child's 300 MiB (kb/Work PB5697)",
              (bound_peak_bytes() or 0) >= 300 << 20, True)
    print(f"process_job self-test: {'GREEN' if not fails else 'RED — ' + ', '.join(fails)}")
    return 1 if fails else 0


if __name__ == "__main__":
    ensure_utf8()
    if sys.argv[1:] == ["--self-test"]:
        sys.exit(_self_test())
    print(__doc__)
    sys.exit(2)
