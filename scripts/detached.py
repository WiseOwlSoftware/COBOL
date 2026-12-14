#!/usr/bin/env python3
"""detached.py — THE ONE WAY a script starts a process that must OUTLIVE ITS CALLER.

    from detached import spawn_detached, run_bounded
    pid = spawn_detached([sys.executable, "tool.py", ...], log_path, cwd=repo)
    p = run_bounded(["git", "fetch", ...], 120, cwd=repo)      # its opposite: below
    python scripts/detached.py --self-test

Two callers need it: the loop's landing lane starts each `enqueue.py land` so that a supervisor tick that ends does not
end a landing mid-gate, and the gate driver starts every gate so that the agent or session that asked
for it can end without ending the gate (scripts/gate.py). A workflow
agent's return KILLS the process tree of every background command it started, so a gate it started dies mid-audit
with no verdict. The harness kills by walking the process TREE (the agent's shell is in no
job object: `IsProcessInJob` is false there), so a process the caller started directly dies with it, whatever its
creation flags.

THE MECHANISM, both platforms: a short-lived LAUNCHER (this file, `--launch`) starts the target and exits at once, so
the target's parent is gone before anyone walks the caller's tree, and no walk from the caller reaches it.
  * Windows: the target gets CREATE_NO_WINDOW (a new console with no window, which every descendant inherits; never
    DETACHED_PROCESS, under which each console program it starts — git, pwsh, dotnet — opens a console WINDOW of its own
    that takes the desktop's focus) and CREATE_NEW_PROCESS_GROUP (no Ctrl+C or Ctrl+Break from the caller's console,
    and no console close: the target's console is its own), and CREATE_BREAKAWAY_FROM_JOB where the caller's job allows
    it. A job that refuses breakaway keeps the target: the job's end ends it (a job that kills on close, when its last
    handle closes; Task Scheduler's job of a task, when the task is ended or stopped), and the launcher says so in the
    answer and in the target's log. A windowless interpreter (`pythonw.exe`, a GUI program, to which CREATE_NO_WINDOW
    gives no console) is replaced by its console twin (`console_interpreter`), for the launcher and for the target, so a
    caller that runs under pythonw (a scheduled task's action) still starts a target that owns a console.
  * POSIX: the target starts a new session (no signal to the caller's process group reaches it) and is re-parented to
    init when the launcher exits. A process job the caller is in keeps the target, as a Windows job that refuses
    breakaway does: the target's environment carries the job's mark (process_job.py, THE MECHANISM), so the job's kill
    ends it, and the launcher's answer says it did not leave.
The target's stdin is the null device and its stdout and stderr are APPENDED to `log`, opened by `open_shared_log`, the
one opener of a log a process shares with its children: a runner that hands its log to a child opens it there too.

THE ONE OPENER OF ANY FILE MORE THAN ONE PROCESS OR THREAD APPENDS TO (a lane's journal or record file, a log, the
telemetry sink's day file, the gate's wait ledger) is `open_shared_log` for bytes and `open_shared_text` for UTF-8 text
over it. On Windows the C runtime's own append (`open(path, "a")`, `os.O_APPEND`) is a seek to the end and then a write:
two calls, atomic neither against another process nor against another descriptor of the same process, so two writers
that both seek before either writes write at one offset, and the later write lands over the earlier one. The operating
system's own append (`_append_only`) places every write itself. The tree's drift test
(scripts/selftests/_tree/one_opener/) holds every append of the live tools to this opener, with a short list of
exemptions, each a file that only one process writes.

ITS OPPOSITE, A CHILD THAT MUST NOT OUTLIVE ITS DEADLINE, is `run_bounded`: THE ONE BOUNDED WAIT on a child whose output
the caller reads (the landing driver's steps and account checks, adopt_main's git and gh). At the deadline it kills the
child's whole tree (`kill_tree`) before it reads the pipes again, and that read is bounded too. subprocess.run(timeout=)
kills the child alone, so a grandchild that inherited its pipes (git's git-remote-https on a stalled read) lives on, and
on Windows run then reads those pipes with no limit: the caller would wait for as long as the grandchild lived. Every
such child runs UNATTENDED."""
from __future__ import annotations

import io
import json
import os
import pathlib
import signal
import subprocess
import sys
import time
from typing import Callable, Mapping, NamedTuple
from standard_streams import ensure_utf8

#: The launcher's one answer line: `DETACHED <json>` with the target's pid and whether it left the caller's job.
ANSWER = "DETACHED "
#: Windows' answer to CREATE_BREAKAWAY_FROM_JOB in a job that refuses breakaway (ERROR_ACCESS_DENIED). Any other error
#: of that launch (a program or a working directory that is not there) is that error, never a refusal.
REFUSED_BREAKAWAY = 5
#: The launcher's own line in the target's log when the caller's job refused breakaway (module doc). It is the one line
#: of the log that is not the target's, and it is always the first: the launcher writes it before the target starts.
REFUSED_NOTE = "detached.py: the caller's job refused breakaway"
#: What every child a script waits on unattended runs with (`run_bounded`): no prompt waits for a person (git's, the Git
#: Credential Manager's, the GitHub CLI's), and git ends an HTTP transfer slower than GIT_HTTP_LOW_SPEED_LIMIT bytes a
#: second for GIT_HTTP_LOW_SPEED_TIME seconds itself, so a stalled read fails long before its caller's deadline.
UNATTENDED = {"GIT_TERMINAL_PROMPT": "0", "GCM_INTERACTIVE": "never", "GH_PROMPT_DISABLED": "1",
              "GIT_HTTP_LOW_SPEED_LIMIT": "1000", "GIT_HTTP_LOW_SPEED_TIME": "60"}
#: How long `run_bounded` reads the pipes of a tree it killed: they close as the tree dies.
KILLED_READ_S = 10


def open_shared_log(path: str | os.PathLike) -> io.BufferedWriter:
    """THE ONE OPENER of a file that more than one process or thread appends to: a log a process and its children share
    (the launcher's log its target inherits as stdout, the log a runner hands its child and then writes its own lines
    to), a journal, a record file. `path`, created when absent, opened for binary writing with the operating system's
    own append, so every handle to it, in this process or inherited by a child, writes at the file's end.
      * Windows: a handle whose only write access is FILE_APPEND_DATA, never FILE_WRITE_DATA (`_append_only`), on
        which the system places every write at the end of the file whatever the handle's file pointer. The C runtime's
        `ab` is not enough: its append is a seek to the end before each write of ITS descriptor, and a handle another
        process inherits carries no descriptor, so a runner that prints through the handle its launcher opened writes
        at that handle's own file pointer, over what its child wrote there through another open of the log. Two
        writers that each seek before either writes lose a record the same way.
      * POSIX: `O_APPEND`, which the kernel keeps on the open file itself, so every descriptor a child inherits
        appends too.
    What it guarantees: a write is never placed over another's bytes, so a record handed over in ONE `write` call and
    flushed before the next (or the file closed) is whole. What it does not: two writers' lines can still interleave
    between writes."""
    return open(path, "ab", opener=_append_only if os.name == "nt" else None)


def open_shared_text(path: str | os.PathLike) -> io.TextIOWrapper:
    """`open_shared_log`'s TEXT FORM, the one opener of a journal, a record file or a log written as text: UTF-8, LF line
    ends (nothing translated), over `open_shared_log`'s handle. Write a record in ONE `write` call and close the file
    (or flush it) before the next: the record then reaches the system as one write, which the system places at the
    file's end, so it is whole whatever else appends to the file. A record split over several `write` calls, or a file
    kept open between records, can have another writer's record land between its parts."""
    return io.TextIOWrapper(open_shared_log(path), encoding="utf-8", newline="\n")


def _append_only(path: str | os.PathLike, flags: int) -> int:
    """`open_shared_log`'s opener on Windows: a C runtime descriptor of a handle to `path` (created when absent) whose
    only write access is FILE_APPEND_DATA, shared for reading and writing as the C runtime's own `open` shares a file.
    `open`'s `flags` are not read: the access is the point. Raises the OSError `open` would (FileNotFoundError for a
    directory that does not exist), naming `path`."""
    import ctypes  # noqa: PLC0415
    import msvcrt  # noqa: PLC0415
    from ctypes import wintypes  # noqa: PLC0415
    k32 = ctypes.WinDLL("kernel32", use_last_error=True)
    k32.CreateFileW.restype = wintypes.HANDLE
    k32.CreateFileW.argtypes = [wintypes.LPCWSTR, wintypes.DWORD, wintypes.DWORD, wintypes.LPVOID, wintypes.DWORD,
                                wintypes.DWORD, wintypes.HANDLE]
    k32.CloseHandle.argtypes = [wintypes.HANDLE]
    # FILE_APPEND_DATA; FILE_SHARE_READ | FILE_SHARE_WRITE; OPEN_ALWAYS; FILE_ATTRIBUTE_NORMAL
    h = k32.CreateFileW(os.fspath(path), 0x0004, 0x1 | 0x2, None, 4, 0x80, None)
    if h is None or h == ctypes.c_void_p(-1).value:   # INVALID_HANDLE_VALUE
        err = ctypes.get_last_error()
        raise OSError(0, ctypes.FormatError(err), os.fspath(path), err)
    try:
        return msvcrt.open_osfhandle(h, os.O_APPEND)
    except OSError:
        k32.CloseHandle(h)
        raise


def _launch(spec: dict) -> int:
    """The launcher: start the target as the module doc says, print its pid, exit."""
    log = pathlib.Path(spec["log"])
    log.parent.mkdir(parents=True, exist_ok=True)
    with open_shared_log(log) as out:
        kw: dict = {"stdin": subprocess.DEVNULL, "stdout": out, "stderr": subprocess.STDOUT, "close_fds": True,
                    "cwd": spec.get("cwd")}
        left_job = True
        if os.name == "nt":
            base = subprocess.CREATE_NO_WINDOW | subprocess.CREATE_NEW_PROCESS_GROUP
            try:
                p = subprocess.Popen(spec["argv"], creationflags=base | subprocess.CREATE_BREAKAWAY_FROM_JOB, **kw)
            except OSError as exc:
                if getattr(exc, "winerror", None) != REFUSED_BREAKAWAY:
                    raise
                out.write(f"{REFUSED_NOTE}, so {spec['argv'][0]} stays in it and ends when that job ends\n"
                          .encode("utf-8"))
                out.flush()
                p = subprocess.Popen(spec["argv"], creationflags=base, **kw)
                left_job = False
        else:
            from process_job import job_ids  # noqa: PLC0415  (this directory's: the one read of a process job's mark)
            p = subprocess.Popen(spec["argv"], start_new_session=True, **kw)
            left_job = not job_ids(os.environ)   # the target's environment is this one: a mark keeps it in the job
    print(ANSWER + json.dumps({"pid": p.pid, "left_job": left_job}), flush=True)
    return 0


def console_interpreter(exe: str) -> str:
    """The console twin of a windowless Windows Python (`pythonw.exe` -> the `python.exe` beside it; module doc), else
    `exe` itself: a twin that is not there leaves `exe` as it is."""
    p = pathlib.Path(exe)
    if os.name == "nt" and p.name.lower().startswith("pythonw"):
        twin = p.with_name("python" + p.name[len("pythonw"):])
        if twin.is_file():
            return str(twin)
    return exe


def spawn_detached(argv: list[str], log: pathlib.Path, cwd: str | os.PathLike | None = None) -> int:
    """Start `argv` DETACHED from the caller (module doc), its output appended to `log`; returns its pid. Raises
    OSError when the launcher gives no pid (the target did not start)."""
    spec = {"argv": [console_interpreter(str(argv[0]))] + [str(a) for a in argv[1:]], "log": str(log),
            "cwd": str(cwd) if cwd is not None else None}
    flags = {"creationflags": subprocess.CREATE_NO_WINDOW} if os.name == "nt" else {}
    p = subprocess.run([console_interpreter(sys.executable), str(pathlib.Path(__file__).resolve()), "--launch", json.dumps(spec)],
                       stdin=subprocess.DEVNULL, capture_output=True, text=True, encoding="utf-8", errors="replace",
                       **flags)
    line = next((ln for ln in p.stdout.splitlines() if ln.startswith(ANSWER)), None)
    if p.returncode != 0 or line is None:
        raise OSError(f"the detached launcher did not start {argv[0]} (exit {p.returncode}): "
                      f"{(p.stdout + p.stderr).strip()[-400:]}")
    return int(json.loads(line[len(ANSWER):])["pid"])


def pid_alive(pid: int) -> bool:
    """Is process `pid` RUNNING? THE ONE liveness probe of the scripts: it asks the operating system
    whether the process has EXITED, never whether a process listing still names it. On Windows an exited process whose
    object another handle keeps (a `Popen` not yet closed) is signaled, and `WaitForSingleObject(h, 0)` says so; a
    snapshot can still list it under its image name, which once read as alive. On Linux a zombie still answers
    `kill(pid, 0)` and its /proc entry; it holds nothing, so it counts as dead.
    A process that exists but is NOT OURS TO OPEN (another user's or a protected one: Windows ERROR_ACCESS_DENIED, POSIX
    EPERM) reads as running, the same on both systems: its exit state cannot be asked, and a caller that must tell its
    own process from a stranger on a reused pid does so by name and command line (`coord.runs_python`). It never raises."""
    if os.name == "nt":
        import ctypes  # noqa: PLC0415
        k32 = ctypes.WinDLL("kernel32", use_last_error=True)
        k32.OpenProcess.restype = ctypes.c_void_p
        h = k32.OpenProcess(0x00100000 | 0x1000, False, pid)  # SYNCHRONIZE | PROCESS_QUERY_LIMITED_INFORMATION
        if not h:
            return ctypes.get_last_error() == 5   # ERROR_ACCESS_DENIED: it exists; no such pid is ERROR_INVALID_PARAMETER
        try:
            return k32.WaitForSingleObject(ctypes.c_void_p(h), 0) != 0  # 0 = WAIT_OBJECT_0: it has exited
        finally:
            k32.CloseHandle(ctypes.c_void_p(h))
    try:
        os.kill(pid, 0)
    except ProcessLookupError:
        return False
    except PermissionError:
        pass   # EPERM: it exists and is another user's; its /proc stat still says whether it is a zombie
    stat = proc_stat(pid)
    return stat is None or stat.running   # no readable stat: it exists (kill said so), so it reads as running


class ProcStat(NamedTuple):
    """Linux: what /proc/<pid>/stat says of a process (`proc_stat`)."""
    state: str       # R running, S sleeping, D waiting on a device, T stopped, Z zombie, X dead, ...
    ppid: int        # its parent: the process that started it, or the one that adopted it when that one exited
    pgid: int        # its process group
    cpu_ticks: int   # the CPU it and its reaped children have used (utime, stime, cutime, cstime), in clock ticks
    start: int       # when it started, in clock ticks since boot: with the pid, the process's identity for this boot

    @property
    def running(self) -> bool:
        """Whether it still runs: a zombie, or a process already reaped, holds nothing and is dead."""
        return self.state not in ("Z", "X")


def proc_stat(pid: int) -> ProcStat | None:
    """Linux: /proc/<pid>/stat read (ProcStat), or None when it cannot be read (no such pid, no /proc).
    THE ONE parse of that file: the second field, the command name, is the process's own
    choice of up to 15 BYTES in parentheses, so it may hold spaces, ')' and bytes that are not ASCII; the fields after
    it start after the LAST ') ', and are read as bytes so no name can make the parse raise."""
    try:
        with open(f"/proc/{pid}/stat", "rb") as fh:
            fields = fh.read().rsplit(b") ", 1)[1].split()
        return ProcStat(fields[0].decode("ascii", "replace"), int(fields[1]), int(fields[2]),
                        sum(int(f) for f in fields[11:15]), int(fields[19]))
    except (OSError, IndexError, ValueError):
        return None


def signal_exact(pid: int, start: int, sig: int) -> bool:
    """Linux: send `sig` to process `pid` only while it is still the process a read found there, the one that started
    at `start` (`ProcStat.start`): NEVER A PROCESS NOT JUST READ. A pidfd is opened first and the pid's process read
    again; the signal goes through the pidfd, so it reaches the process the read saw or none, never one that took the
    pid after it. True when it was sent; False when that process is gone, or is not ours to signal."""
    try:
        fd = os.pidfd_open(pid)
    except ProcessLookupError:
        return False
    try:
        now = proc_stat(pid)
        if now is None or now.start != start:
            return False
        signal.pidfd_send_signal(fd, sig)
        return True
    except (ProcessLookupError, PermissionError):
        return False
    finally:
        os.close(fd)


def kill_tree(pid: int) -> None:
    """Kill `pid` and every process its TREE reaches, as the agent harness does when an agent returns: on Windows
    `taskkill /T /F` walks the tree by parent id. On POSIX the tree is anchored at `pid`'s process GROUP, so `pid` must
    lead one (start it with `start_new_session=True`, as the launcher here does); it is read as a process job's tree is
    (process_job.kill_group_tree): every process of the group, every descendant of one by parent link, and every
    process of a job one of them started, so a process job inside the tree, in a session of its own, ends with it. A
    target `spawn_detached` started is no part of it once the launcher has exited, unless a job the tree started holds
    it. A `pid` already gone is no error. A LIVE `pid` that leads no group is the caller's defect, never "already
    gone": it is killed alone and ChildProcessError says so, since whatever it started lives on (a reviewer started
    with a plain Popen would swallow the ProcessLookupError, a hung reviewer would never be killed on Linux, and the
    self-test would wait out its sleeps and pass)."""
    if os.name == "nt":
        subprocess.run(["taskkill", "/PID", str(pid), "/T", "/F"], capture_output=True)
        return
    try:
        os.killpg(pid, 0)
    except ProcessLookupError:
        if not pid_alive(pid):
            return
        stat = proc_stat(pid)
        if stat is None:
            os.kill(pid, signal.SIGKILL)   # no /proc to read it by: the pid alone
        else:
            signal_exact(pid, stat.start, signal.SIGKILL)
        raise ChildProcessError(f"kill_tree: process {pid} leads no process group (it was started without "
                                "start_new_session), so it alone was killed and what it started may live on "
                                "(kb/Work PB4072)") from None
    from process_job import kill_group_tree  # noqa: PLC0415  (this directory's: the one read of a POSIX tree)
    kill_group_tree(pid)


def run_bounded(argv: list[str], timeout: float, *, cwd: str | os.PathLike | None = None,
                env: "Mapping[str, str] | None" = None) -> subprocess.CompletedProcess:
    """Run `argv` UNATTENDED (in `env`, else this process's environment, with UNATTENDED over it) and wait for it at
    most `timeout` seconds (module doc, ITS OPPOSITE): its exit code, stdout and stderr, each read whole. At the deadline
    its whole tree is killed (`kill_tree`; it leads a process group of its own on POSIX), what its pipes still hold is
    read for at most KILLED_READ_S, and subprocess.TimeoutExpired is raised. A program that cannot start raises OSError."""
    p = subprocess.Popen([str(a) for a in argv], stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.PIPE,
                         text=True, encoding="utf-8", errors="replace", cwd=cwd,
                         env={**(os.environ if env is None else env), **UNATTENDED}, start_new_session=os.name != "nt")
    try:
        out, err = p.communicate(timeout=timeout)
    except subprocess.TimeoutExpired:
        kill_tree(p.pid)
        try:
            p.communicate(timeout=KILLED_READ_S)
        except subprocess.TimeoutExpired:
            pass   # a process outside the tree still holds a pipe: its reader threads are left to it, never the caller
        raise subprocess.TimeoutExpired(p.args, timeout) from None
    return subprocess.CompletedProcess(p.args, p.returncode, out, err)


def _wait_for(predicate, what: str, limit_s: float = 120.0) -> None:
    """Wait for `predicate`; a hang guard, never a verdict: the arm that needs it names `what` it never saw."""
    t = time.monotonic()
    while not predicate():
        if time.monotonic() - t > limit_s:
            raise TimeoutError(f"never saw {what}")
        time.sleep(0.05)


#: The self-test's console probe: one line naming the target's interpreter, its console's code page (0: it owns no
#: console) and whether that console has a visible window.
CONSOLE_PROBE = ("import ctypes, os, sys; k = ctypes.windll.kernel32; u = ctypes.windll.user32; h = k.GetConsoleWindow(); "
                 "print('console-cp', k.GetConsoleCP(), 'visible', 1 if (h and u.IsWindowVisible(h)) else 0, 'exe', "
                 "os.path.basename(sys.executable), flush=True)")


def _probe_words(log: pathlib.Path) -> list[str]:
    """The words of the console probe's line in `log` (a line the launcher wrote before it is not the probe's)."""
    def line() -> str | None:
        text = log.read_text(encoding="utf-8", errors="replace") if log.exists() else ""
        return next((ln for ln in text.splitlines() if ln.startswith("console-cp")), None)
    _wait_for(lambda: line() is not None, f"the console probe's line in {log}")
    return (line() or "").split()


def _append_arms(root: pathlib.Path, expect) -> None:
    """The self-test's arm 9: writers that append at once through the one opener lose no record, and on Windows the
    plain append (the control) loses most of them. Four processes append 41-byte records through `open_shared_log`, and
    eight threads append records of 41 and of 20,000 bytes (the second beyond the file object's buffer), each record
    through its own `open_shared_text`, as the telemetry sink's request threads do. A record is whole when the file
    holds it as written, once."""
    import re  # noqa: PLC0415
    import threading  # noqa: PLC0415
    here = str(pathlib.Path(__file__).resolve().parent)
    record = re.compile(rb"(\d\d) (\d{8}) x+")
    # a writing process: opens the file, says it is ready, waits for the start, then writes its records one write each
    child = ("import pathlib, sys, time\n"
             f"sys.path.insert(0, {here!r})\n"
             "from detached import open_shared_log\n"
             "path, who, count, how, ready, go = sys.argv[1:7]\n"
             "fh = open_shared_log(path) if how == 'opener' else open(path, 'ab', buffering=0)\n"
             "pathlib.Path(ready).touch()\n"
             "while not pathlib.Path(go).exists(): time.sleep(0.001)\n"
             "for k in range(int(count)):\n"
             "    fh.write(('%02d %08d ' % (int(who), k) + 'x' * 28 + '\\n').encode())\n"
             "    fh.flush()\n"
             "fh.close()\n")

    def whole(path: pathlib.Path, size: int) -> int:
        """The distinct records of `size` bytes (newline included) that `path` holds whole."""
        return len({m.groups() for m in map(record.fullmatch, path.read_bytes().split(b"\n"))
                    if m and len(m.group(0)) == size - 1})

    def processes(how: str, count: int, writers: int = 4) -> tuple[int, int]:
        """(records whole, records written) of `writers` processes, started together, each appending `count` records."""
        tag = f"append-processes-{how}-{count}"
        path, go = root / f"{tag}.log", root / f"{tag}.go"
        ready = [root / f"{tag}.ready{who}" for who in range(writers)]
        kids = [subprocess.Popen([sys.executable, "-c", child, str(path), str(who), str(count), how, str(ready[who]),
                                  str(go)], stdin=subprocess.DEVNULL) for who in range(writers)]
        _wait_for(lambda: all(r.exists() for r in ready) or any(p.poll() is not None for p in kids),
                  f"the writers of {tag} to be ready")
        go.touch()
        for p in kids:
            p.wait(timeout=120)   # a hang guard, never a verdict: a writer that ended early shows in the count
        return whole(path, 41), writers * count

    def threads(how: str, count: int, size: int, writers: int = 8) -> tuple[int, int]:
        """(records whole, records written) of `writers` threads, started together, each appending `count` records of
        `size` bytes, every record through an open of its own."""
        path = root / f"append-threads-{how}-{size}-{count}.log"
        start = threading.Barrier(writers)

        def write(who: int) -> None:
            start.wait(timeout=60)
            for k in range(count):
                with (open_shared_text(path) if how == "opener"
                      else open(path, "a", encoding="utf-8", newline="\n")) as fh:
                    fh.write("%02d %08d " % (who, k) + "x" * (size - 13) + "\n")

        pool = [threading.Thread(target=write, args=(who,)) for who in range(writers)]
        for t in pool:
            t.start()
        for t in pool:
            t.join()
        return whole(path, size), writers * count

    def control(probe: Callable[[int], tuple[int, int]]) -> tuple[int, int]:
        """The plain append's figures. On Windows its loss is a race between writers that overlap, so a try that loses
        nothing is repeated at twice the volume, up to eight times the first's; on POSIX, where O_APPEND is the kernel's,
        one try."""
        for volume in (1, 2, 4, 8):
            kept = probe(volume)
            if os.name != "nt" or kept[0] < kept[1]:
                break
        return kept

    text = root / "text-form.log"
    for line in ("café\n", "second\n"):
        with open_shared_text(text) as fh:
            fh.write(line)
    expect("the text form writes UTF-8 with LF line ends, nothing translated, after what the file holds",
           text.read_bytes() == b"caf\xc3\xa9\nsecond\n", repr(text.read_bytes()))
    probes = (("four processes appending 2,500 records each", processes("opener", 2500),
               lambda n: processes("plain", n * 2500)),
              ("eight threads appending 400 records of 41 bytes each", threads("opener", 400, 41),
               lambda n: threads("plain", n * 400, 41)),
              ("eight threads appending 100 records of 20,000 bytes each", threads("opener", 100, 20000),
               lambda n: threads("plain", n * 100, 20000)))
    for label, kept, plain in probes:
        expect(f"through the one opener, {label} keep every record whole [{kept[0]} of {kept[1]}]", kept[0] == kept[1])
        lost = control(plain)
        said = "records are lost on Windows" if os.name == "nt" else "every record is kept, as O_APPEND is the kernel's"
        expect(f"the control, the same writers through the plain append: {said} [{lost[0]} of {lost[1]} whole]",
               (lost[0] < lost[1]) if os.name == "nt" else lost[0] == lost[1])


def _windows_caller_arms(root: pathlib.Path, expect) -> None:
    """The self-test's arms 6 to 8 (Windows): a detached target and the end of its caller's job, of its caller's
    console, and a caller that runs under the windowless interpreter (module doc)."""
    import ctypes  # noqa: PLC0415
    from ctypes import wintypes  # noqa: PLC0415
    import process_job as pj  # noqa: PLC0415  (scripts/: THE definitions of the Job object calls and structures)
    import sharedfile  # noqa: PLC0415  (scripts/: the one read of a file another process writes)
    here = str(pathlib.Path(__file__).resolve().parent)
    kill_on_close, breakaway_ok = pj._JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE, pj._JOB_OBJECT_LIMIT_BREAKAWAY_OK

    def job_with(flags: int):
        job = pj._k32.CreateJobObjectW(None, None)
        pj._check(job)
        info = pj._EXTENDED_LIMIT()
        info.BasicLimitInformation.LimitFlags = flags
        pj._check(pj._k32.SetInformationJobObject(job, pj._JobObjectExtendedLimitInformation, ctypes.byref(info),
                                                  ctypes.sizeof(info)))
        return job

    def target_src(name: str) -> str:
        """A target that records its pid, waits for its release file, then says it outlived what ended."""
        mark, release = root / f"{name}.pid", root / f"{name}.release"
        return ("import os, pathlib, time\n"
                f"tmp = pathlib.Path({str(mark)!r} + '.tmp')\n"
                "tmp.write_text(str(os.getpid()), encoding='utf-8')\n"
                f"os.replace(tmp, {str(mark)!r})\n"
                f"r = pathlib.Path({str(release)!r})\n"
                "while not r.exists(): time.sleep(0.05)\n"
                f"print('outlived: {name}', flush=True)\n")

    def outcome(name: str, log: pathlib.Path, pid: int) -> bool:
        """Release the target `name`; True once it says it outlived, False once it is gone without saying so."""
        (root / f"{name}.release").touch()
        said = lambda: f"outlived: {name}" in (log.read_text(encoding="utf-8", errors="replace") if log.exists() else "")  # noqa: E731
        _wait_for(lambda: said() or not pid_alive(pid), f"{name}'s target to say it outlived, or to be gone")
        return said()

    # 6. THE CALLER'S JOB. A caller joins a job of the shape under test, starts a target, and exits. A session host's job
    #    (Windows Terminal's, the Claude Code host's: kills on close, allows breakaway): the target breaks away and
    #    outlives the job's close, unless a job further up refuses breakaway, which the launcher then says in its log
    #    (a self-test run inside the gate's own job is such a case) and the target ends with the job. Task Scheduler's job
    #    of a task (no limit, no breakaway): the target stays in it, says so, outlives its caller's exit, and ends when
    #    the task is ended (TerminateJobObject). A job that kills on close and refuses breakaway: the target says so and
    #    ends with the job (the limit no launch can pass).
    for name, flags, ends_by in (("session-host", kill_on_close | breakaway_ok, "close"),
                                 ("task-scheduler", 0, "terminate"),
                                 ("kill-no-breakaway", kill_on_close, "close")):
        log, go, gone = root / f"{name}.log", root / f"{name}.go", root / f"{name}.exit"
        caller_src = ("import pathlib, sys, time\n"
                      f"sys.path.insert(0, {here!r})\n"
                      "from detached import spawn_detached\n"
                      f"while not pathlib.Path({str(go)!r}).exists(): time.sleep(0.05)\n"
                      f"spawn_detached([sys.executable, '-c', {target_src(name)!r}], pathlib.Path({str(log)!r}))\n"
                      f"while not pathlib.Path({str(gone)!r}).exists(): time.sleep(0.05)\n")
        job = job_with(flags)
        caller = subprocess.Popen([sys.executable, "-c", caller_src], stdin=subprocess.DEVNULL)
        target = None
        try:
            pj._check(pj._k32.AssignProcessToJobObject(job, wintypes.HANDLE(int(caller._handle))))
            go.touch()
            target = int(sharedfile.await_text(root / f"{name}.pid", f"{name}'s target pid file"))
            gone.touch()
            caller.wait()
            kept = REFUSED_NOTE in log.read_text(encoding="utf-8", errors="replace")
            alive_after_caller = pid_alive(target)
            if ends_by == "terminate":
                pj._check(pj._k32.TerminateJobObject(job, 1))
            pj._k32.CloseHandle(job)
            job = None
            survived = outcome(name, log, target)
        finally:
            if job is not None:
                pj._k32.CloseHandle(job)
            if caller.poll() is None:
                caller.kill()
            if target is not None and pid_alive(target):
                kill_tree(target)
        if name == "session-host":
            expect(f"a session host's job: the target outlives the job's close (it broke away), or says in its log that "
                   f"a job kept it and ends with it [{'kept, said' if kept else 'broke away'}]",
                   alive_after_caller and survived != kept, f"kept {kept}, survived {survived}")
        elif name == "task-scheduler":
            expect("Task Scheduler's job: the target says the job kept it, outlives its caller's exit, and ends when the "
                   "task is ended", kept and alive_after_caller and not survived,
                   f"kept {kept}, alive after the caller {alive_after_caller}, survived the end {survived}")
        else:
            expect("a job that kills on close and refuses breakaway: the target says the job kept it and ends with it",
                   kept and not survived, f"kept {kept}, survived {survived}")

    # 7. THE CALLER'S CONSOLE. A caller with a console of its own starts a control child, which shares that console, and
    #    a detached target, then sends Ctrl+Break to every process of its console (as a closing console signals them):
    #    the caller and its control child end, the target, in a console and a process group of its own, does not. The
    #    caller signals only once its console's processes are itself and its child, so nothing else is reached.
    log7, pids7, unsafe = root / "console-end.log", root / "console-end.pids", root / "console-end.unsafe"
    caller_src = ("import ctypes, os, pathlib, subprocess, sys, time\n"
                  f"sys.path.insert(0, {here!r})\n"
                  "import sharedfile\n"
                  "from detached import spawn_detached\n"
                  "control = subprocess.Popen([sys.executable, '-c', 'import time; time.sleep(600)'])\n"
                  f"spawn_detached([sys.executable, '-c', {target_src('console-end')!r}], pathlib.Path({str(log7)!r}))\n"
                  f"while not pathlib.Path({str(root / 'console-end.pid')!r}).exists(): time.sleep(0.05)\n"
                  "k = ctypes.windll.kernel32\n"
                  "ids = (ctypes.c_uint * 64)()\n"
                  "n = k.GetConsoleProcessList(ids, 64)\n"
                  "attached = sorted(ids[:n])\n"
                  f"sharedfile.replace_text(pathlib.Path({str(pids7)!r}), str(control.pid))\n"
                  "if attached != sorted([os.getpid(), control.pid]):\n"
                  f"    pathlib.Path({str(unsafe)!r}).write_text(repr(attached), encoding='utf-8')\n"
                  "    control.kill()\n"
                  "    sys.exit(3)\n"
                  "k.GenerateConsoleCtrlEvent(1, 0)\n"
                  "time.sleep(600)\n")
    caller = subprocess.Popen([sys.executable, "-c", caller_src], stdin=subprocess.DEVNULL,
                              creationflags=subprocess.CREATE_NO_WINDOW)
    target = control = None
    try:
        caller_rc = caller.wait()
        control = int(sharedfile.await_text(pids7, "the console caller's control pid"))
        target = int(sharedfile.await_text(root / "console-end.pid", "the console caller's target pid"))
        _wait_for(lambda: not pid_alive(control), "the control child's end")
        alive = pid_alive(target)
        survived = outcome("console-end", log7, target)
    finally:
        if caller.poll() is None:
            caller.kill()
        for pid in (control, target):
            if pid is not None and pid_alive(pid):
                kill_tree(pid)
    expect("a console's end (Ctrl+Break to every process of the caller's console) ends the caller and its control child, "
           "never the detached target", not unsafe.exists() and caller_rc != 3 and alive and survived,
           f"unsafe {unsafe.read_text(encoding='utf-8') if unsafe.exists() else None}, caller exit {caller_rc}, "
           f"target alive {alive}, survived {survived}")

    # 8. A WINDOWLESS CALLER. A caller under pythonw.exe (a scheduled task's action) starts a target: the launcher and the
    #    target run under the console twin (`console_interpreter`), so the target owns a console with no window, and
    #    nothing it starts opens one. Under pythonw itself it would own no console (code page 0).
    pythonw = pathlib.Path(sys.executable).with_name("pythonw.exe")
    expect("a windowless interpreter sits beside this python (pythonw.exe)", pythonw.is_file(), str(pythonw))
    if pythonw.is_file():
        log8 = root / "windowless-caller.log"
        subprocess.run([str(pythonw), "-c", f"import pathlib, sys; sys.path.insert(0, {here!r}); "
                        "from detached import spawn_detached, CONSOLE_PROBE; "
                        f"spawn_detached([sys.executable, '-c', CONSOLE_PROBE], pathlib.Path({str(log8)!r}))"],
                       stdin=subprocess.DEVNULL, check=True)
        words = _probe_words(log8)
        expect("a caller under pythonw starts a target under python.exe that owns a console with no visible window",
               words[:6:2] == ["console-cp", "visible", "exe"] and words[1] != "0" and words[3] == "0"
               and words[5].lower() == "python.exe", " ".join(words))
        twin = console_interpreter(str(pythonw))
        expect("console_interpreter maps pythonw.exe to the python.exe beside it, and leaves python.exe and a missing "
               "twin as they are", pathlib.Path(twin).name.lower() == "python.exe" and pathlib.Path(twin).parent == pythonw.parent
               and console_interpreter(sys.executable) == sys.executable
               and console_interpreter(str(root / "pythonw.exe")) == str(root / "pythonw.exe"), twin)


def _tree_kill_arm(arm: pathlib.Path, expect) -> None:
    """The self-test's arm 10 (its comment there): kill_tree of a caller ends the orphan of the process job the caller
    holds and the child the caller started in a session of its own. Every process the arm made that still runs at its
    end is ended there, whatever the arm found."""
    import sharedfile  # noqa: PLC0415  (scripts/: the one read of a file another process writes)
    arm.mkdir()
    (arm / "orphaner.py").write_text(
        "import os, pathlib, subprocess, sys\n"
        "p = subprocess.Popen([sys.executable, '-c', 'import time; time.sleep(600)'], stdin=subprocess.DEVNULL)\n"
        "pathlib.Path(sys.argv[1] + '.tmp').write_text(str(p.pid), encoding='utf-8')\n"
        "os.replace(sys.argv[1] + '.tmp', sys.argv[1])\n", encoding="utf-8", newline="\n")
    (arm / "caller.py").write_text(
        "import os, pathlib, subprocess, sys, time\n"
        "here, d = sys.argv[1], pathlib.Path(sys.argv[2])\n"
        "sys.path.insert(0, here)\n"
        "import process_job\n"
        "def note(name, pid):\n"
        "    (d / (name + '.tmp')).write_text(str(pid), encoding='utf-8')\n"
        "    os.replace(d / (name + '.tmp'), d / name)\n"
        "job = process_job.ProcessJob.start([sys.executable, str(d / 'orphaner.py'), str(d / 'orphan.pid')],\n"
        "                                   stdin=subprocess.DEVNULL)\n"
        "note('root.pid', job.pid)\n"
        "unmarked = {k: v for k, v in os.environ.items() if k != process_job.JOBS_ENV}\n"
        "s = subprocess.Popen([sys.executable, '-c', 'import time; time.sleep(600)'], stdin=subprocess.DEVNULL,\n"
        "                     env=unmarked, start_new_session=os.name != 'nt')\n"
        "note('session.pid', s.pid)\n"
        "job.wait()\n"
        "time.sleep(600)\n", encoding="utf-8", newline="\n")
    caller = subprocess.Popen([sys.executable, str(arm / "caller.py"), str(pathlib.Path(__file__).resolve().parent),
                               str(arm)], stdin=subprocess.DEVNULL, start_new_session=os.name != "nt")
    made: dict[str, tuple[int, int | None]] = {}
    try:
        for name in ("root.pid", "orphan.pid", "session.pid"):
            pid = int(sharedfile.await_text(arm / name, f"the caller's {name}"))
            stat = None if os.name == "nt" else proc_stat(pid)
            made[name] = (pid, None if stat is None else stat.start)
        _wait_for(lambda: not pid_alive(made["root.pid"][0]), "the exit of the job's root")
        kill_tree(caller.pid)
        caller.wait()
        ended = {}
        for name in ("orphan.pid", "session.pid"):
            try:
                _wait_for(lambda: not pid_alive(made[name][0]), f"the end of the {name} process", limit_s=30.0)
                ended[name] = True
            except TimeoutError:
                ended[name] = False
        expect("kill_tree ends the orphan of a process job its tree holds and a child its tree started in a session of "
               "its own", all(ended.values()), repr(ended))
    finally:
        if caller.poll() is None:   # the arm ended before its kill: the caller's tree, and below what it had read
            kill_tree(caller.pid)
            caller.wait()
        for pid, start in made.values():
            if not pid_alive(pid):
                continue
            if os.name == "nt":
                subprocess.run(["taskkill", "/F", "/PID", str(pid)], capture_output=True, check=False)
            elif start is not None:
                signal_exact(pid, start, signal.SIGKILL)


def self_test() -> int:
    from scratch_repo import remove_tree, scratch_dir  # noqa: PLC0415  (scripts/: the one scratch fixture)
    import sharedfile  # noqa: PLC0415  (scripts/: the one read of a file another process writes)
    failures: list[str] = []

    def expect(label: str, ok: bool, detail: str = "") -> None:
        print(f"  {'PASS' if ok else 'FAIL'}  {label}" + (f"  ({detail})" if detail and not ok else ""))
        if not ok:
            failures.append(label)

    root = scratch_dir("detached-selftest-")
    survivor = None
    if sys.platform.startswith("linux"):
        # 0. a running process whose command name holds ') Z ' and a byte that is not ASCII reads as RUNNING, and the
        #    parse does not raise (a first-') ' split would read it as a zombie, an ASCII decode
        #    would raise). PR_SET_NAME = 15 sets the name; the child sleeps until killed.
        named = subprocess.Popen([sys.executable, "-c",
                                  "import ctypes, time; ctypes.CDLL(None).prctl(15, b'x) Z \\xc3\\xa9', 0, 0, 0); "
                                  "print('named', flush=True); time.sleep(600)"],
                                 stdout=subprocess.PIPE, stdin=subprocess.DEVNULL)
        try:
            named.stdout.readline()
            name = pathlib.Path(f"/proc/{named.pid}/comm").read_bytes()
            expect("the probe child carries the hostile name", name.startswith(b"x) Z "), repr(name))
            stat = proc_stat(named.pid)
            expect("proc_stat reads its state past the name", stat is not None and stat.state in "RS", repr(stat))
            expect("a running process with ') Z ' in its name is alive", pid_alive(named.pid))
        finally:
            named.kill()
            named.wait()
    try:
        # 1. a detached process OUTLIVES a tree kill of its caller (the agent harness's kill): a caller
        #    process starts it, the caller's whole tree is killed, and the target still runs and still writes its log.
        #    The tree is walked by parent link on both systems, so the kill comes once `spawn_detached` has returned,
        #    its launcher gone (module doc, THE MECHANISM): the caller says so in `returned`.
        mark, log, go, returned = root / "target.pid", root / "target.log", root / "go", root / "returned"
        # The pid is written atomically (a temp file beside the name, then os.replace onto it), so a reader that sees the
        # name sees the whole pid (a read between the name's creation and its write would find an empty file).
        target = ("import os, pathlib, time\n"
                  f"tmp = pathlib.Path({str(mark)!r} + '.tmp')\n"
                  "tmp.write_text(str(os.getpid()), encoding='utf-8')\n"
                  f"os.replace(tmp, {str(mark)!r})\n"
                  f"g = pathlib.Path({str(go)!r})\n"
                  "while not g.exists(): time.sleep(0.05)\n"
                  "print('outlived its caller', flush=True)\n")
        caller = subprocess.Popen(
            [sys.executable, "-c",
             "import os, pathlib, sys, time\n"
             f"sys.path.insert(0, {str(pathlib.Path(__file__).resolve().parent)!r})\n"
             "from detached import spawn_detached\n"
             f"spawn_detached([sys.executable, '-c', {target!r}], pathlib.Path({str(log)!r}))\n"
             f"tmp = pathlib.Path({str(returned)!r} + '.tmp')\n"
             "tmp.write_text('returned', encoding='utf-8')\n"
             f"os.replace(tmp, {str(returned)!r})\n"
             "time.sleep(3600)\n"],
            start_new_session=os.name != "nt")
        survivor = int(sharedfile.await_text(mark, "the detached target's pid file"))
        sharedfile.await_text(returned, "the caller's word that spawn_detached returned")
        kill_tree(caller.pid)
        caller.wait()
        alive_after_kill = pid_alive(survivor)
        go.touch()
        _wait_for(lambda: not pid_alive(survivor), "the target's exit")
        expect("a detached process outlives a tree kill of its caller and keeps writing its log",
               alive_after_kill and "outlived its caller" in log.read_text(encoding="utf-8", errors="replace"),
               f"alive {alive_after_kill}; log {log.read_text(encoding='utf-8', errors='replace')!r}")
        survivor = None

        # 2. a target that cannot start is the caller's error, never a pid of nothing, and never read as a job that
        #    refused breakaway: only ERROR_ACCESS_DENIED is that refusal (REFUSED_BREAKAWAY), so its log says none
        never = root / "never.log"
        try:
            spawn_detached([str(root / "no-such-program.exe")], never)
            refused = False
        except OSError:
            refused = True
        expect("a target that cannot start raises OSError (the launcher's answer is missing)", refused)
        said = never.read_text(encoding="utf-8", errors="replace") if never.exists() else ""
        expect("... and its log says no refused breakaway: the launch failed, the job refused nothing",
               REFUSED_NOTE not in said, said)

        # 3. a launch opens no window: the target OWNS a console with no visible window, so every
        #    console program it starts (enqueue.py, git, pwsh, dotnet) shares it. Under DETACHED_PROCESS the target has
        #    no console (code page 0), and each program it starts gets a console of its own, a window that takes focus.
        if os.name == "nt":
            log3 = root / "console-probe.log"
            spawn_detached([sys.executable, "-c", CONSOLE_PROBE], log3)
            words = _probe_words(log3)
            expect("a detached target owns a console with no visible window, so nothing it starts opens a window",
                   words[:4:2] == ["console-cp", "visible"] and words[1] != "0" and words[3] == "0", " ".join(words))
            _windows_caller_arms(root, expect)

        # 4. kill_tree reaches the whole tree of a process that leads its own group, and never passes silently over one
        #    that leads none: POSIX only, where the tree is the process group.
        if os.name != "nt":
            sleeper = [sys.executable, "-c", "import time; time.sleep(600)"]
            lead = subprocess.Popen(sleeper, start_new_session=True)
            kill_tree(lead.pid)
            led_rc = lead.wait()
            plain = subprocess.Popen(sleeper)
            try:
                kill_tree(plain.pid)
                said = ""
            except ChildProcessError as exc:
                said = str(exc)
            plain_rc = plain.wait()
            try:
                kill_tree(plain.pid)
                gone = True
            except ChildProcessError:
                gone = False
            expect("kill_tree kills a process that leads its own group; one started without a session is killed alone "
                   "and ChildProcessError names the caller's defect (it never returns as if the process were gone); a "
                   "process already gone is no error",
                   led_rc == -signal.SIGKILL and plain_rc == -signal.SIGKILL and "leads no process group" in said and gone,
                   f"led {led_rc}, plain {plain_rc}, said {said!r}, gone {gone}")

        # 5. pid_alive never raises, and a live process that is not ours to open reads as running on both systems
        #: Windows' System process (pid 4) refuses this probe's open with
        #    ERROR_ACCESS_DENIED to an unelevated caller (an elevated one opens it and finds it running: the same answer);
        #    on POSIX, kill(pid, 0) answers EPERM for another user's process, made here for every host (a root runner may
        #    signal any pid) by an os.kill that refuses as the kernel would.
        if os.name == "nt":
            expect("the System process (pid 4), which an unelevated caller cannot open, reads as running",
                   pid_alive(4) is True)
        else:
            real_kill = os.kill

            def refusing_kill(pid: int, sig: int) -> None:
                raise PermissionError(1, "Operation not permitted")

            os.kill = refusing_kill
            try:
                said = repr(pid_alive(os.getpid()))
            except OSError as exc:
                said = f"raised {exc!r}"
            finally:
                os.kill = real_kill
            expect("a live process that refuses kill(pid, 0) with EPERM (another user's) reads as running; nothing raises",
                   said == "True", said)
        expect("a pid no process has reads dead", pid_alive(2 ** 22 + 12345) is False)

        # 6. THE LOG A RUNNER SHARES WITH ITS CHILD: every handle to it appends, inherited or not.
        #    a. The landing runner's shape: a detached runner hands its log to a child that writes two long lines, then
        #       prints its own line through the stdout the launcher handed it. A handle a process inherits carries no C
        #       runtime append, so where the log is opened plain `ab` the runner's line lands at its handle's own file
        #       pointer, offset 0, over the child's first line (the head of the landing logs of attempts 001657, 001658
        #       and 001666).
        #    b. The runner prints between the child's two lines: the child's second line follows the runner's line,
        #       never over it, so the handle the runner opens for its child appends in the child too.
        one, two = "CHILD ONE " + "1" * 300, "CHILD TWO " + "2" * 300
        wrote, go_on = root / "child-wrote-one", root / "child-goes-on"
        child = ("import pathlib, sys, time\n"
                 f"print({one!r}, flush=True)\n"
                 "if sys.argv[1:]:\n"
                 "    pathlib.Path(sys.argv[1]).touch()\n"
                 "    t = time.monotonic()\n"
                 "    while not pathlib.Path(sys.argv[2]).exists() and time.monotonic() - t < 120: time.sleep(0.05)\n"
                 f"print({two!r}, flush=True)\n")
        head = ("import pathlib, subprocess, sys, time\n"
                f"sys.path.insert(0, {str(pathlib.Path(__file__).resolve().parent)!r})\n"
                "from detached import open_shared_log\n")
        runners = {
            "after": ("with open_shared_log(sys.argv[1]) as log:\n"
                      f"    subprocess.run([sys.executable, '-c', {child!r}], stdin=subprocess.DEVNULL, stdout=log,\n"
                      "                   stderr=subprocess.STDOUT)\n"
                      "print('RUNNER: the child ended', flush=True)\n"),
            "between": ("with open_shared_log(sys.argv[1]) as log:\n"
                        f"    c = subprocess.Popen([sys.executable, '-c', {child!r}, {str(wrote)!r}, {str(go_on)!r}],\n"
                        "                         stdin=subprocess.DEVNULL, stdout=log, stderr=subprocess.STDOUT)\n"
                        f"    while not pathlib.Path({str(wrote)!r}).exists() and c.poll() is None: time.sleep(0.05)\n"
                        "    print('RUNNER: between the child lines', flush=True)\n"
                        f"    pathlib.Path({str(go_on)!r}).touch()\n"
                        "    c.wait()\n")}
        shared: dict[str, list[str]] = {}
        for name, body in runners.items():
            log6 = root / f"shared-{name}.log"
            pid6 = spawn_detached([sys.executable, "-c", head + body, str(log6)], log6)
            _wait_for(lambda: not pid_alive(pid6), f"the exit of the runner that prints {name} its child's lines")
            lines6 = log6.read_text(encoding="utf-8", errors="replace").splitlines()
            # the launcher's own line, there when this run's job refused breakaway (REFUSED_NOTE), is always the first
            shared[name] = lines6[1:] if lines6[:1] and lines6[0].startswith(REFUSED_NOTE) else lines6
        expect("a detached runner's own line, printed once its child ended, follows the child's two lines, whole and in "
               "order (the landing runner's log)",
               shared["after"] == [one, two, "RUNNER: the child ended"], repr(shared["after"])[:400])
        expect("a line the runner prints between its child's two lines stands whole between them: the child's handle "
               "appends too", shared["between"] == [one, "RUNNER: between the child lines", two],
               repr(shared["between"])[:400])

        # 7. the opener opens as `open(path, "ab")` does: it creates the log, keeps what the log holds, and a directory
        #    that does not exist is FileNotFoundError naming the path.
        kept = root / "kept.log"
        for line in (b"first\n", b"second\n"):
            with open_shared_log(kept) as fh:
                fh.write(line)
        try:
            open_shared_log(root / "no-such-directory" / "x.log").close()
            missing = "opened"
        except FileNotFoundError as exc:
            missing = "named" if "no-such-directory" in str(exc) else f"unnamed: {exc}"
        expect("the opener creates a log and appends to what it holds; a directory that does not exist raises "
               "FileNotFoundError naming the path", kept.read_bytes() == b"first\nsecond\n" and missing == "named",
               f"{kept.read_bytes()!r} {missing}")

        # 8. a bounded wait kills the child's WHOLE TREE at its deadline (run_bounded): here a grandchild that inherited
        #    the child's pipes and outlives it, as git's git-remote-https does on a stalled read. subprocess.run(timeout=)
        #    kills the child alone, so the grandchild finishes its sleep and writes its mark (and on Windows run waits for
        #    it). A deadline that came before the grandchild started proves nothing, so it is lengthened until one did:
        #    no time limit decides the verdict.
        gpid, gdone = root / "grandchild.pid", root / "grandchild.done"
        grandchild = ("import os, pathlib, time\n"
                      f"tmp = pathlib.Path({str(gpid)!r} + '.tmp')\n"
                      "tmp.write_text(str(os.getpid()), encoding='utf-8')\n"
                      f"os.replace(tmp, {str(gpid)!r})\n"
                      "time.sleep(60)\n"
                      f"pathlib.Path({str(gdone)!r}).write_text('finished', encoding='utf-8')\n")
        child = f"import subprocess, sys\nsubprocess.Popen([sys.executable, '-c', {grandchild!r}]).wait()\n"
        timed_out, limit = False, 4
        while not gpid.exists() and limit <= 64:
            try:
                run_bounded([sys.executable, "-c", child], limit)
            except subprocess.TimeoutExpired:
                timed_out = True
            limit *= 4
        grand = int(sharedfile.await_text(gpid, "the grandchild's pid file", limit_s=0.0))
        _wait_for(lambda: not pid_alive(grand), "the grandchild's end")
        expect("a bounded wait kills the whole tree at its deadline: the grandchild holding the child's pipes never "
               "finishes, and the wait raises TimeoutExpired", timed_out and not gdone.exists(),
               f"timed out {timed_out}; the grandchild finished {gdone.exists()}")
        p = run_bounded([sys.executable, "-c", "import os, sys; print(os.environ['GIT_TERMINAL_PROMPT']); "
                         "print('to stderr', file=sys.stderr); sys.exit(3)"], 60)
        expect("a child that ends in time gives its exit code, stdout and stderr apart, and runs UNATTENDED",
               (p.returncode, p.stdout.strip(), p.stderr.strip()) == (3, UNATTENDED["GIT_TERMINAL_PROMPT"], "to stderr"),
               repr(p))

        # 9. THE ONE OPENER OF A FILE SEVERAL WRITERS APPEND TO: processes and threads that append records at once lose none
        #    through `open_shared_log` and `open_shared_text`, and the plain append loses them on Windows (`_append_arms`).
        _append_arms(root, expect)

        # 10. kill_tree ENDS WHAT THE TREE STARTED IN SESSIONS OF ITS OWN: a caller that leads its group, as a runner's
        #     agent does, holds a process job whose root has exited, leaving its child an orphan in the job's session,
        #     and a child it started in a session of its own in an environment without the job mark. The caller's
        #     group alone holds neither; the tree's kill ends the first as a process of a job a member started, the
        #     second by its parent link (process_job.py, THE MECHANISM). On Windows the walk by parent id reaches the
        #     second, and the job's close, with the caller's death, the first. The waits are hang guards.
        _tree_kill_arm(root / "tree-kill", expect)
    finally:
        if survivor is not None and pid_alive(survivor):
            kill_tree(survivor)
        remove_tree(root)
    print(f"=== detached.py self-test: {'FAIL' if failures else 'PASS'} ({len(failures)} failure(s)) ===")
    return 1 if failures else 0


if __name__ == "__main__":
    ensure_utf8()
    if sys.argv[1:2] == ["--self-test"]:
        sys.exit(self_test())
    if len(sys.argv) == 3 and sys.argv[1] == "--launch":
        sys.exit(_launch(json.loads(sys.argv[2])))
    print(__doc__)
    sys.exit(2)
