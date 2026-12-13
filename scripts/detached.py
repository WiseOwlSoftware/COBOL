#!/usr/bin/env python3
"""detached.py — THE ONE WAY a script starts a process that must OUTLIVE ITS CALLER.

    from detached import spawn_detached
    pid = spawn_detached([sys.executable, "tool.py", ...], log_path, cwd=repo)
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
    that takes the desktop's focus) and CREATE_NEW_PROCESS_GROUP (no Ctrl+C from the caller's console),
    and CREATE_BREAKAWAY_FROM_JOB where the caller's job allows it (a job that refuses breakaway keeps it: a job kill
    still ends it, and that is said in the launcher's answer).
  * POSIX: the target starts a new session (no signal to the caller's process group reaches it) and is re-parented to
    init when the launcher exits.
The target's stdin is the null device and its stdout and stderr are APPENDED to `log`, opened by `open_shared_log`, the
one opener of a log a process shares with its children: a runner that hands its log to a child opens it there too."""
from __future__ import annotations

import io
import json
import os
import pathlib
import signal
import subprocess
import sys
import time
from standard_streams import ensure_utf8

#: The launcher's one answer line: `DETACHED <json>` with the target's pid and whether it left the caller's job.
ANSWER = "DETACHED "


def open_shared_log(path: str | os.PathLike) -> io.BufferedWriter:
    """THE ONE OPENER of a log that a process and its children share (the launcher's log its target inherits as stdout,
    the log a runner hands its child and then writes its own lines to): `path`, created when absent, opened for binary
    writing with the operating system's own append, so every handle to it, in this process or inherited by a child,
    writes at the log's end.
      * Windows: a handle whose only write access is FILE_APPEND_DATA, never FILE_WRITE_DATA (`_append_only`), on
        which the system places every write at the end of the file whatever the handle's file pointer. The C runtime's
        `ab` is not enough: its append is a seek to the end before each write of ITS descriptor, and a handle another
        process inherits carries no descriptor, so a runner that prints through the handle its launcher opened writes
        at that handle's own file pointer, over what its child wrote there through another open of the log.
      * POSIX: `O_APPEND`, which the kernel keeps on the open file itself, so every descriptor a child inherits
        appends too.
    What it guarantees: a write is never placed over another's bytes. What it does not: two writers' lines can still
    interleave between writes."""
    return open(path, "ab", opener=_append_only if os.name == "nt" else None)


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
            except OSError:  # the caller's job refuses breakaway: the target stays in it
                p = subprocess.Popen(spec["argv"], creationflags=base, **kw)
                left_job = False
        else:
            p = subprocess.Popen(spec["argv"], start_new_session=True, **kw)
    print(ANSWER + json.dumps({"pid": p.pid, "left_job": left_job}), flush=True)
    return 0


def spawn_detached(argv: list[str], log: pathlib.Path, cwd: str | os.PathLike | None = None) -> int:
    """Start `argv` DETACHED from the caller (module doc), its output appended to `log`; returns its pid. Raises
    OSError when the launcher gives no pid (the target did not start)."""
    spec = {"argv": [str(a) for a in argv], "log": str(log), "cwd": str(cwd) if cwd is not None else None}
    flags = {"creationflags": subprocess.CREATE_NO_WINDOW} if os.name == "nt" else {}
    p = subprocess.run([sys.executable, str(pathlib.Path(__file__).resolve()), "--launch", json.dumps(spec)],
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
    return stat is None or stat[0] != "Z"   # no readable stat: it exists (kill said so), so it reads as running


def proc_stat(pid: int) -> "tuple[str, int] | None":
    """Linux: (state, process group id) from /proc/<pid>/stat, or None when it cannot be read (no such pid, no /proc).
    THE ONE parse of that file: the second field, the command name, is the process's own
    choice of up to 15 BYTES in parentheses, so it may hold spaces, ')' and bytes that are not ASCII; the fields after
    it start after the LAST ') ', and are read as bytes so no name can make the parse raise."""
    try:
        with open(f"/proc/{pid}/stat", "rb") as fh:
            fields = fh.read().rsplit(b") ", 1)[1].split()
        return fields[0].decode("ascii", "replace"), int(fields[2])
    except (OSError, IndexError, ValueError):
        return None


def kill_tree(pid: int) -> None:
    """Kill `pid` and every process its TREE reaches, as the agent harness does when an agent returns: on Windows
    `taskkill /T /F` walks the tree by parent id; on POSIX the tree is `pid`'s process GROUP, so `pid` must lead one
    (start it with `start_new_session=True`, as the launcher here does). A `pid` already gone is no error. A LIVE `pid`
    that leads no group is the caller's defect, never "already gone": it is killed alone and ChildProcessError says so,
    since whatever it started lives on (a reviewer started with a plain Popen would
    swallow the ProcessLookupError, a hung reviewer would never be killed on Linux, and the self-test would wait out
    its sleeps and pass)."""
    if os.name == "nt":
        subprocess.run(["taskkill", "/PID", str(pid), "/T", "/F"], capture_output=True)
        return
    try:
        os.killpg(pid, signal.SIGKILL)
    except ProcessLookupError:
        if not pid_alive(pid):
            return
        os.kill(pid, signal.SIGKILL)
        raise ChildProcessError(f"kill_tree: process {pid} leads no process group (it was started without "
                                "start_new_session), so it alone was killed and what it started may live on "
                                "(kb/Work PB4072)") from None


def _wait_for(predicate, what: str, limit_s: float = 120.0) -> None:
    """Wait for `predicate`; a hang guard, never a verdict: the arm that needs it names `what` it never saw."""
    t = time.monotonic()
    while not predicate():
        if time.monotonic() - t > limit_s:
            raise TimeoutError(f"never saw {what}")
        time.sleep(0.05)


def self_test() -> int:
    from scratch_repo import remove_tree, scratch_dir  # noqa: PLC0415  (scripts/: the one scratch fixture)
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
            expect("proc_stat reads its state past the name", stat is not None and stat[0] in "RS", repr(stat))
            expect("a running process with ') Z ' in its name is alive", pid_alive(named.pid))
        finally:
            named.kill()
            named.wait()
    try:
        # 1. a detached process OUTLIVES a tree kill of its caller (the agent harness's kill): a caller
        #    process starts it, the caller's whole tree is killed, and the target still runs and still writes its log.
        mark, log, go = root / "target.pid", root / "target.log", root / "go"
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
             "import sys, time\n"
             f"sys.path.insert(0, {str(pathlib.Path(__file__).resolve().parent)!r})\n"
             "from detached import spawn_detached\n"
             f"spawn_detached([sys.executable, '-c', {target!r}], __import__('pathlib').Path({str(log)!r}))\n"
             "time.sleep(3600)\n"],
            start_new_session=os.name != "nt")
        _wait_for(mark.exists, "the detached target's pid file")
        survivor = int(mark.read_text(encoding="utf-8"))
        kill_tree(caller.pid)
        caller.wait()
        alive_after_kill = pid_alive(survivor)
        go.touch()
        _wait_for(lambda: not pid_alive(survivor), "the target's exit")
        expect("a detached process outlives a tree kill of its caller and keeps writing its log",
               alive_after_kill and "outlived its caller" in log.read_text(encoding="utf-8", errors="replace"),
               f"alive {alive_after_kill}; log {log.read_text(encoding='utf-8', errors='replace')!r}")
        survivor = None

        # 2. a target that cannot start is the caller's error, never a pid of nothing
        try:
            spawn_detached([str(root / "no-such-program.exe")], root / "never.log")
            refused = False
        except OSError:
            refused = True
        expect("a target that cannot start raises OSError (the launcher's answer is missing)", refused)

        # 3. a launch opens no window: the target OWNS a console with no visible window, so every
        #    console program it starts (enqueue.py, git, pwsh, dotnet) shares it. Under DETACHED_PROCESS the target has
        #    no console (code page 0), and each program it starts gets a console of its own, a window that takes focus.
        if os.name == "nt":
            log3 = root / "console-probe.log"
            spawn_detached([sys.executable, "-c", "import ctypes; k = ctypes.windll.kernel32; u = ctypes.windll.user32; "
                            "h = k.GetConsoleWindow(); print('console-cp', k.GetConsoleCP(), 'visible', "
                            "1 if (h and u.IsWindowVisible(h)) else 0, flush=True)"], log3)
            _wait_for(lambda: "console-cp" in (log3.read_text(encoding="utf-8", errors="replace")
                                               if log3.exists() else ""), "the console probe's line")
            words = log3.read_text(encoding="utf-8", errors="replace").split()
            expect("a detached target owns a console with no visible window, so nothing it starts opens a window",
                   words[:4:2] == ["console-cp", "visible"] and words[1] != "0" and words[3] == "0", " ".join(words))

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
            shared[name] = log6.read_text(encoding="utf-8", errors="replace").splitlines()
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
