"""process_memory.py — what a process and the processes it started hold in memory (DESIGN-conformance-suite.md §5).

The harness ends a process of a test that holds more than its memory limit (run.py MEMORY_LIMIT): a compiler or a program
that allocates without end would take the machine's memory, and every other process's with it, long before the hang guard
fires. The amount is measured while the process runs, and never set as a limit of the process: a limit on its address space
keeps a .NET runtime from starting, and a runtime told its limit behaves otherwise than the compiler under test does.

Windows asks a job object that the process joins (the committed memory of the whole job, its peak); Linux reads the resident
and swapped memory of the process and its descendants under /proc; another POSIX system asks `ps` for their resident memory.

Standard library only (§5).
"""
from __future__ import annotations

import os
import subprocess
from pathlib import Path

if os.name == "nt":
    import ctypes
    from ctypes import wintypes

    class _Basic(ctypes.Structure):   # JOBOBJECT_BASIC_LIMIT_INFORMATION
        _fields_ = [("PerProcessUserTimeLimit", ctypes.c_longlong), ("PerJobUserTimeLimit", ctypes.c_longlong),
                    ("LimitFlags", wintypes.DWORD), ("MinimumWorkingSetSize", ctypes.c_size_t),
                    ("MaximumWorkingSetSize", ctypes.c_size_t), ("ActiveProcessLimit", wintypes.DWORD),
                    ("Affinity", ctypes.c_size_t), ("PriorityClass", wintypes.DWORD), ("SchedulingClass", wintypes.DWORD)]

    class _Extended(ctypes.Structure):   # JOBOBJECT_EXTENDED_LIMIT_INFORMATION
        _fields_ = [("Basic", _Basic), ("Io", ctypes.c_ulonglong * 6), ("ProcessMemoryLimit", ctypes.c_size_t),
                    ("JobMemoryLimit", ctypes.c_size_t), ("PeakProcessMemoryUsed", ctypes.c_size_t),
                    ("PeakJobMemoryUsed", ctypes.c_size_t)]

    _EXTENDED_LIMITS = 9   # JobObjectExtendedLimitInformation
    _kernel32 = ctypes.WinDLL("kernel32", use_last_error=True)
    _kernel32.CreateJobObjectW.restype = wintypes.HANDLE
    _kernel32.CreateJobObjectW.argtypes = [ctypes.c_void_p, wintypes.LPCWSTR]
    _kernel32.AssignProcessToJobObject.argtypes = [wintypes.HANDLE, wintypes.HANDLE]
    _kernel32.QueryInformationJobObject.argtypes = [wintypes.HANDLE, ctypes.c_int, ctypes.c_void_p, wintypes.DWORD, ctypes.c_void_p]
    _kernel32.TerminateJobObject.argtypes = [wintypes.HANDLE, wintypes.UINT]
    _kernel32.CloseHandle.argtypes = [wintypes.HANDLE]


def _proc_tree(root: int) -> int:
    """Linux: the resident and swapped bytes of `root` and its descendants (one that ends while it is read counts as empty)."""
    total, pending = 0, [root]
    while pending:
        pid = pending.pop()
        try:
            for line in Path(f"/proc/{pid}/status").read_bytes().splitlines():
                if line.startswith((b"VmRSS:", b"VmSwap:")):
                    total += int(line.split()[1]) * 1024
            for thread in os.listdir(f"/proc/{pid}/task"):
                pending += map(int, Path(f"/proc/{pid}/task/{thread}/children").read_bytes().split())
        except (OSError, ValueError):
            pass
    return total


def _ps_tree(root: int) -> int:
    """Another POSIX system: the resident bytes of `root` and its descendants as `ps` lists them."""
    try:
        listed = subprocess.run(["ps", "-A", "-o", "pid=", "-o", "ppid=", "-o", "rss="], capture_output=True, check=False).stdout
        rows = [tuple(map(int, line.split())) for line in listed.splitlines() if line.strip()]
    except (OSError, ValueError):
        return 0
    total, pending = 0, {root}
    while pending:
        total += sum(rss * 1024 for pid, _, rss in rows if pid in pending)
        pending = {pid for pid, parent, _ in rows if parent in pending}
    return total


class Gauge:
    """The memory of one started process and of what it starts. Made as soon as the process is started, closed when it has
    ended."""

    def __init__(self, proc: subprocess.Popen) -> None:
        self.pid = proc.pid
        self.job = None
        if os.name == "nt":
            job = _kernel32.CreateJobObjectW(None, None)
            # A process that has already ended joins no job; there is then nothing to measure.
            if job and _kernel32.AssignProcessToJobObject(job, int(proc._handle)):   # noqa: SLF001  (no public handle)
                self.job = job
            elif job:
                _kernel32.CloseHandle(job)

    def used(self) -> int:
        """The bytes held now (Windows: the most held so far)."""
        if os.name != "nt":
            return _proc_tree(self.pid) if os.path.isdir("/proc/self/task") else _ps_tree(self.pid)
        if self.job is None:
            return 0
        told = _Extended()
        asked = _kernel32.QueryInformationJobObject(self.job, _EXTENDED_LIMITS, ctypes.byref(told), ctypes.sizeof(told), None)
        return told.PeakJobMemoryUsed if asked else 0

    def end(self) -> None:
        """End every process of a Windows job (on POSIX the caller ends the process's session)."""
        if self.job is not None:
            _kernel32.TerminateJobObject(self.job, 1)

    def close(self) -> None:
        if self.job is not None:
            _kernel32.CloseHandle(self.job)
            self.job = None
