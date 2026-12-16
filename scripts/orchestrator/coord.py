"""The coordination directory: one place that names it, and the atomic JSON write every tool uses.

The directory lives OUTSIDE every git worktree (docs/rearchitecture/DESIGN-orchestrator-loop.md section 2), so no
branch switch, worktree removal or `git clean` can lose a reservation or a meter reading. Default `E:\\COBOL-coord`;
the environment variable `COBOL_COORD_DIR` overrides it (the tests point it at a temp directory).
"""
from __future__ import annotations

import contextlib
import dataclasses
import datetime
import json
import os
import pathlib
import re
import sys
import time
from typing import Any, Iterator
sys.path.append(str(pathlib.Path(__file__).resolve().parents[1]))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402

# scripts/, for the one Windows share-retry rule (sharedfile.py), which gate_slot.py uses too. Appended,
# so a module of the importer's own directory is never shadowed.
_SCRIPTS = str(pathlib.Path(__file__).resolve().parents[1])
if _SCRIPTS not in sys.path:
    sys.path.append(_SCRIPTS)
import sharedfile  # noqa: E402
from detached import pid_alive  # noqa: E402  (scripts/: THE one liveness probe)

DEFAULT = r"E:\COBOL-coord"
ENV = "COBOL_COORD_DIR"
REPO = pathlib.Path(__file__).resolve().parents[2]


RULES_PATH = pathlib.Path(__file__).resolve().with_name("model_rules.json")


def rules(path: pathlib.Path | None = None) -> dict[str, Any]:
    """model_rules.json: the routing, cost and quota constants budget.py and the R2 review share."""
    return json.loads((path or RULES_PATH).read_text(encoding="utf-8"))


@dataclasses.dataclass(frozen=True)
class CampaignDomain:
    """model_rules.json `campaign`, parsed ONCE: the code roots a note's sites may name
    (work.note_sites reads a site path only under one of them), the extensions, and the directories that hold corpora
    or generated output. `partitioned`: a CODE file under a root (an extension but `.md`) outside every excluded
    directory."""
    roots: tuple[str, ...]
    exts: tuple[str, ...]
    exclude_dir: frozenset[str]

    def partitioned(self, path: str) -> bool:
        return (path.startswith(tuple(r + "/" for r in self.roots))
                and path.endswith(tuple(e for e in self.exts if e != ".md"))
                and not self.exclude_dir & set(path.split("/")[:-1]))


def campaign(rules_doc: dict[str, Any] | None = None) -> CampaignDomain:
    """THE campaign domain of model_rules.json (or of an already-read `rules_doc`)."""
    cfg = (rules_doc or rules())["campaign"]
    return CampaignDomain(tuple(r.strip("/") for r in cfg["src"]),
                          tuple(e.strip() for e in cfg["ext"].split(",") if e.strip()),
                          frozenset(cfg["exclude_dir"]))


def frontier_models(rules_doc: dict[str, Any] | None = None) -> frozenset[str]:
    """THE frontier families of model_rules.json `routing.frontier`: the values a kb/Work note's `frontier_model:` may
    take (work.py check), each dispatched only under the owner's per-dispatch approval (CLAUDE.md, Ownership)."""
    return frozenset((rules_doc or rules())["routing"]["frontier"])


def family(model: str) -> str:
    """A model id or alias ('claude-sonnet-5-5', 'sonnet', 'claude-opus-5-5[1m]', 'claude-mythos-5-1') -> 'sonnet' | 'opus' |
    'haiku' | 'fable' | 'mythos' | ''. Fable and Mythos are priced at their own rate (model_rules.json; kb/Work R69)."""
    m = (model or "").lower()
    return next((f for f in ("opus", "sonnet", "haiku", "fable", "mythos") if f in m), "")


# THE TURN CAP OF A ROLE. The harness enforces one number per role, the `maxTurns` of its frontmatter in
# `.claude/agents/<role>.md`, so that field is the one home; a brief that states a cap (fuzz_triage.py's) reads it here.
AGENTS_DIR = REPO / ".claude" / "agents"
_FRONTMATTER = re.compile(r"\A---\r?\n(.*?)\r?\n---", re.DOTALL)
_MAX_TURNS = re.compile(r"^maxTurns:\s*(\d+)\s*$", re.MULTILINE)


def agent_turn_cap(role: str, agents_dir: pathlib.Path | None = None) -> int:
    """The `maxTurns` of the role `role` (`cobol-adjudicator`): the one turn cap, read from its agent definition.
    Raises ValueError when the file has no frontmatter `maxTurns`, so a role without a cap cannot render one."""
    path = (agents_dir or AGENTS_DIR) / f"{role}.md"
    front = _FRONTMATTER.match(path.read_text(encoding="utf-8"))
    cap = _MAX_TURNS.search(front.group(1)) if front else None
    if cap is None:
        raise ValueError(f"{path}: no frontmatter `maxTurns:` (the role's turn cap, kb/Work PB3701)")
    return int(cap.group(1))


def coord_path(override: str | None = None) -> pathlib.Path:
    """The coordination directory's path, WITHOUT creating it (a reader on a machine without one stays read-only). An
    explicit `override` (a script's --coord) must be absolute (absolute_problem): a drive-relative one,
    which Git Bash makes of an unquoted Windows path, names a directory inside whatever the current one is, and a
    writer that takes this path (mailbox.py send) would create its files there. The default and the environment keep
    coord_dir's rule (it refuses either when it is not absolute on this host)."""
    if override and (why := absolute_problem(override, "the coordination directory")):
        raise SystemExit(f"⛔ {why}")
    return pathlib.Path(override or os.environ.get(ENV) or DEFAULT)


def coord_dir(override: str | None = None) -> pathlib.Path:
    """The coordination directory, created when missing (the tools that write into it). It must be ABSOLUTE: the
    default is a Windows path, which on Linux is a relative name, so a writer there would create a private directory
    inside its own checkout and every lock and lease in it would bind no one else."""
    d = coord_path(override)
    if not d.is_absolute():
        raise SystemExit(f"⛔ the coordination directory {d} is not an absolute path on this host (the default "
                         f"{DEFAULT} is a Windows path): set {ENV} to the shared directory")
    d.mkdir(parents=True, exist_ok=True)
    return d


# THE STOP FILES. A stop is SCOPED, so one session's stop does not abort another session's agents.
#   global  <coord>\scratch\STOP           the owner's stop: every agent of every session reads it
#   fleet   <scratch>\STOP-<scope>          one fleet's stop: only the agents whose brief names it read it
# fuzz_triage.py and the R2 review (scripts/arch/r2_inputs.py) name both in their briefs.
STOP_SCOPE = re.compile(r"[A-Za-z0-9][A-Za-z0-9._-]*")


def global_stop(override: str | None = None) -> pathlib.Path:
    """The owner's global stop file. Never creates the directory (a check on a machine without one stays read-only)."""
    return coord_path(override) / "scratch" / "STOP"


def fleet_stop(scratch: pathlib.Path | str, scope: str) -> pathlib.Path:
    """One fleet's own stop file in its scratch directory: `STOP-<scope>` (e.g. `r2`, or a fuzz run's id)."""
    if not STOP_SCOPE.fullmatch(scope):
        raise ValueError(f"stop scope {scope!r} is not a plain name ([A-Za-z0-9._-])")
    return pathlib.Path(scratch) / f"STOP-{scope}"


# THE FLEET PATHS A DISPATCH WRITES OR NAMES: the fleet's scratch directory and its own stop file. Git
# Bash drops the backslashes of an UNQUOTED Windows path, so `--scratch E:\COBOL-coord\scratch` arrives as the
# DRIVE-RELATIVE `E:COBOL-coordscratch` (`pathlib.Path("E:x").is_absolute()` is False), which Windows resolves against
# drive E:'s current directory: fleets once wrote their specs into a folder inside the main checkout and named a
# stop file nobody watches. A writer asks these before it writes anything (fuzz_triage.py, r2_inputs.py).
def absolute_problem(path: pathlib.Path | str, what: str) -> str | None:
    """Why `path` cannot be a fleet path on this host, or None: it must be ABSOLUTE (no drive-relative `E:x`, no
    root-relative `\\x`, no relative name)."""
    if not str(path) or not pathlib.Path(path).is_absolute():
        return (f"{what} {str(path)!r} is not an absolute path on this host (Git Bash drops the backslashes of an unquoted "
                "Windows path: quote it, kb/Work PB3114)")
    return None


def main_checkout(checkout: pathlib.Path) -> pathlib.Path | None:
    """The main checkout `checkout` is an agent worktree of (`<main>/.claude/worktrees/<name>`), or None when it is
    not one. Read from the path's PARTS, never from its parents by index: a checkout at a drive's top level
    (`E:\\COBOL`) has a single parent, so indexing a second one would crash there."""
    return checkout.parents[2] if checkout.parts[-3:-1] == (".claude", "worktrees") else None


def scratch_problem(scratch: pathlib.Path | str, checkout: pathlib.Path = REPO) -> str | None:
    """Why `scratch` cannot be a fleet's scratch directory, or None: absolute, and outside this repository's checkout,
    and outside the main checkout when this is one of its agent worktrees (main_checkout): fleet files inside either
    are one careless `git add -A` from a commit."""
    if why := absolute_problem(scratch, "the scratch directory"):
        return why
    here = pathlib.Path(checkout).resolve()
    checkouts = [here] + ([main] if (main := main_checkout(here)) else [])
    if inside := next((c for c in checkouts if pathlib.Path(scratch).resolve().is_relative_to(c)), None):
        return f"the scratch directory {scratch} is inside the repository checkout {inside}: fleet files live outside it"
    return None


def fleet_stop_problem(stop: pathlib.Path | str) -> str | None:
    """Why `stop` cannot be a fleet's own graceful-stop file, or None: absolute and named
    `STOP-<scope>` (fleet_stop's name), so never the owner's global `STOP` (global_stop)."""
    if why := absolute_problem(stop, "the fleet stop file"):
        return why
    name = pathlib.Path(stop).name
    if not (name.startswith("STOP-") and STOP_SCOPE.fullmatch(name[len("STOP-"):])):
        return (f"the fleet stop file {stop} is not named STOP-<scope> ([A-Za-z0-9._-]): a fleet's stop is its own, never "
                "the owner's global STOP (kb/Work PB2483)")
    return None


# THE COORDINATION DIRECTORY'S ONE SHORT MUTEX (the allocator's `alloc.lock`):
# held for the milliseconds of a read-modify-write of one JSON file, never across a wait. It is an atomic create
# (os.open with O_CREAT|O_EXCL) holding the PID and time, because the coordination tools are short processes that share
# no OS handle. A lock older than LOCK_STALE_S was left by a crashed holder and is broken by an atomic rename to a name
# only the breaker uses, so two breakers cannot both win; a waiter gives up after LOCK_WAIT_S.
LOCK_STALE_S = 60.0
LOCK_WAIT_S = 30.0


@contextlib.contextmanager
def locked(cdir: pathlib.Path, name: str) -> Iterator[None]:
    lock = cdir / name
    deadline = time.monotonic() + LOCK_WAIT_S
    while True:
        try:
            fd = os.open(lock, os.O_CREAT | os.O_EXCL | os.O_WRONLY)
            os.write(fd, f"{os.getpid()} {time.time():.3f}\n".encode())
            os.close(fd)
            break
        except FileExistsError:
            try:
                age = time.time() - lock.stat().st_mtime
            except FileNotFoundError:
                continue  # released between our create and our stat: try again at once
            if age > LOCK_STALE_S:
                # Between our stat and our rename another breaker may already have removed the stale lock and a live
                # holder created a fresh one; if the file we moved is fresh, put it back with a link (which, unlike a
                # POSIX rename, never overwrites a lock created meanwhile).
                grave = lock.with_name(f"{name}.stale.{os.getpid()}.{time.time_ns()}")
                with contextlib.suppress(OSError):
                    os.rename(lock, grave)
                    if time.time() - grave.stat().st_mtime <= LOCK_STALE_S:
                        with contextlib.suppress(OSError):
                            os.link(grave, lock)
                    os.remove(grave)
                continue
            if time.monotonic() > deadline:
                raise SystemExit(f"⛔ {name} held for more than {LOCK_WAIT_S:.0f}s: {lock} (a live holder never keeps it "
                                 f"for more than milliseconds; if no coordination tool is running, delete it)")
            time.sleep(0.02)
        except PermissionError:
            # Windows: the file is being deleted by its holder at this instant. Bounded like the wait above: a lock path
            # that can never be created (an ACL, a file stuck delete-pending) fails loudly instead of spinning.
            if time.monotonic() > deadline:
                raise SystemExit(f"⛔ {name} could not be created for {LOCK_WAIT_S:.0f}s: {lock} (access denied)")
            time.sleep(0.02)
    try:
        yield
    finally:
        sharedfile.remove(lock, missing_ok=True)


#: THE paths a worktree's dirt or diff never counts as work, one list for every reader: the harness's
#: local settings, modified in every agent's worktree; the checkpoint file (gitignored; excluded as well in case a tree
#: tracks one); and the gate's results directory (an entry ending in `/` is a directory: everything under it). A reader with its own copy that lacks the settings file would count it as work, since every
#: worktree owns `.claude/settings.local.json`, and a reader that counted it would see work in every worktree.
NEVER_WORK = (".claude/settings.local.json", "STATUS.md", "TestResults/")
#: The same list as git pathspecs: `git status --porcelain -- . *NEVER_WORK_PATHSPECS`.
NEVER_WORK_PATHSPECS = tuple(f":!{p}" for p in NEVER_WORK)


def is_work(path: str) -> bool:
    """Whether a repo-relative path (either separator) can be work: it is no NEVER_WORK file and lies under no
    NEVER_WORK directory."""
    p = path.replace("\\", "/")
    return not any(p.startswith(n) if n.endswith("/") else p == n for n in NEVER_WORK)


def read_json(path: pathlib.Path, default: Any) -> Any:
    text = sharedfile.read_text(path)
    return default if text is None else json.loads(text)


def write_json(path: pathlib.Path, value: Any) -> None:
    """Write to a sibling temp file and rename over the target, so a crash never leaves a half-written file."""
    sharedfile.replace_text(path, json.dumps(value, indent=1) + "\n")


def process_name(pid: int) -> str | None:
    """The image name of the RUNNING process `pid`, or None when no running process has that id (read-only; no psutil
    here). Running is the operating system's answer (`detached.pid_alive`), never the listing's: a Windows snapshot can
    still name an exited process whose object another handle keeps, and a Linux zombie keeps its /proc entry, so a dead
    worker once read as a live Python."""
    if not pid_alive(pid):
        return None
    if os.name == "nt":
        return next((p["name"] for p in _nt_snapshot() if p["pid"] == pid), None)
    try:
        return pathlib.Path(f"/proc/{pid}/comm").read_text().strip()
    except OSError:
        return None


def process_start_time(pid: int) -> datetime.datetime | None:
    """When the live process `pid` started (UTC), or None when no process has that id or its start time cannot be read
    (read-only). It tells a lock's writer from a REUSED process id: the writer started before it wrote
    the lock; a process that started after the lock was written holds a recycled id."""
    if process_name(pid) is None:
        return None
    if os.name == "nt":
        import ctypes  # noqa: PLC0415
        from ctypes import wintypes  # noqa: PLC0415
        k32 = ctypes.WinDLL("kernel32", use_last_error=True)
        k32.OpenProcess.restype = wintypes.HANDLE
        h = k32.OpenProcess(0x1000, False, pid)   # PROCESS_QUERY_LIMITED_INFORMATION
        if not h:
            return None
        try:
            created, exited, kernel, user = (wintypes.FILETIME() for _ in range(4))
            if not k32.GetProcessTimes(h, ctypes.byref(created), ctypes.byref(exited), ctypes.byref(kernel),
                                       ctypes.byref(user)):
                return None
            ticks = (created.dwHighDateTime << 32) | created.dwLowDateTime   # 100 ns since 1601-01-01 UTC
            return datetime.datetime(1601, 1, 1, tzinfo=datetime.timezone.utc) + datetime.timedelta(microseconds=ticks // 10)
        finally:
            k32.CloseHandle(h)
    try:
        jiffies = int(pathlib.Path(f"/proc/{pid}/stat").read_text().rsplit(")", 1)[1].split()[19])   # field 22, starttime
        btime = next(int(line.split()[1]) for line in pathlib.Path("/proc/stat").read_text().splitlines()
                     if line.startswith("btime "))
        return datetime.datetime.fromtimestamp(btime + jiffies / os.sysconf("SC_CLK_TCK"), datetime.timezone.utc)
    except (OSError, ValueError, IndexError, StopIteration):
        return None


# Slack for a start time read coarsely: Linux derives it from the boot time in whole seconds.
LOCK_START_SLACK = datetime.timedelta(seconds=2)


def lock_held(held: object) -> bool:
    """Whether a lock {"pid", "started_at"} names a live process that can be its writer. A live PID is not enough: Windows hands an exited process's id to
    the next process. The writer started no later than started_at; a lock whose started_at does not parse cannot
    disprove its live PID and stays held."""
    pid = held.get("pid") if isinstance(held, dict) else None
    if not isinstance(pid, int) or process_name(pid) is None:
        return False
    try:
        since = datetime.datetime.fromisoformat(str(held.get("started_at")))
    except ValueError:
        return True
    started = process_start_time(pid)
    if started is None or since.tzinfo is None:
        return True
    return started <= since + LOCK_START_SLACK


def process_command(pid: int) -> str | None:
    """The command line of the live process `pid` ('' when it cannot be read), or None when no process has that id
    (read-only). With `process_name` it tells a process from a REUSED process id: an id Windows (or Linux) hands to
    another program after its owner exited answers `process_name`, but its command line is not the owner's."""
    if process_name(pid) is None:
        return None
    if os.name == "nt":
        return _nt_command_line(pid)
    try:
        return pathlib.Path(f"/proc/{pid}/cmdline").read_bytes().replace(b"\0", b" ").decode("utf-8", "replace").strip()
    except OSError:
        return ""


def runs_python(pid: int, mark: str) -> bool:
    """`pid` is a running Python process whose command line names `mark`: how a tool tells its own
    detached process from a dead one and from a stranger on a
    reused pid, its liveness asked of the operating system (`process_name`). An
    UNREADABLE command line (a process not ours to open, which `detached.pid_alive` reads as running on both systems)
    cannot tell the two apart, and calling a live one dead would start a second beside it, so it reads as alive."""
    name = process_name(pid)
    if not name or "python" not in name.lower():
        return False
    cmd = process_command(pid)
    if not cmd:
        return cmd == ""   # None: it ended since the name was read; "": unreadable, so alive (above)
    return os.path.normcase(mark) in os.path.normcase(cmd)


def _nt_snapshot() -> list[dict[str, Any]]:
    """Every live Windows process as {pid, ppid, name}, from ONE Toolhelp32 snapshot through the kernel (about 0.1 s).
    It replaced `tasklist` and a PowerShell CIM query of Win32_Process, which took 6 to 12 s on a loaded host: too slow
    for a check that runs at every attended turn's end."""
    import ctypes  # noqa: PLC0415
    from ctypes import wintypes  # noqa: PLC0415

    class Entry(ctypes.Structure):   # PROCESSENTRY32W
        _fields_ = [("dwSize", wintypes.DWORD), ("cntUsage", wintypes.DWORD), ("th32ProcessID", wintypes.DWORD),
                    ("th32DefaultHeapID", ctypes.c_void_p), ("th32ModuleID", wintypes.DWORD),
                    ("cntThreads", wintypes.DWORD), ("th32ParentProcessID", wintypes.DWORD),
                    ("pcPriClassBase", ctypes.c_long), ("dwFlags", wintypes.DWORD), ("szExeFile", ctypes.c_wchar * 260)]

    k32 = ctypes.WinDLL("kernel32", use_last_error=True)
    k32.CreateToolhelp32Snapshot.restype = wintypes.HANDLE
    snap = k32.CreateToolhelp32Snapshot(0x2, 0)   # TH32CS_SNAPPROCESS
    if not snap or snap == wintypes.HANDLE(-1).value:
        return []
    rows = []
    try:
        e = Entry()
        e.dwSize = ctypes.sizeof(Entry)
        ok = k32.Process32FirstW(snap, ctypes.byref(e))
        while ok:
            rows.append({"pid": e.th32ProcessID, "ppid": e.th32ParentProcessID, "name": e.szExeFile})
            ok = k32.Process32NextW(snap, ctypes.byref(e))
    finally:
        k32.CloseHandle(snap)
    return rows


def _nt_command_line(pid: int) -> str:
    """`pid`'s command line through NtQueryInformationProcess (ProcessCommandLineInformation, Windows 8.1 and later),
    or '' when the process is gone or not ours to open (a protected or another user's process: none is a watcher)."""
    import ctypes  # noqa: PLC0415
    from ctypes import wintypes  # noqa: PLC0415

    class UnicodeString(ctypes.Structure):
        _fields_ = [("Length", wintypes.USHORT), ("MaximumLength", wintypes.USHORT), ("Buffer", ctypes.c_void_p)]

    k32 = ctypes.WinDLL("kernel32", use_last_error=True)
    k32.OpenProcess.restype = wintypes.HANDLE
    h = k32.OpenProcess(0x1000, False, pid)   # PROCESS_QUERY_LIMITED_INFORMATION
    if not h:
        return ""
    try:
        query = ctypes.WinDLL("ntdll").NtQueryInformationProcess
        size = wintypes.ULONG(0)
        query(h, 60, None, 0, ctypes.byref(size))   # 60 = ProcessCommandLineInformation; this call sizes the buffer
        if not size.value:
            return ""
        buf = ctypes.create_string_buffer(size.value)
        if query(h, 60, buf, size, ctypes.byref(size)) != 0:
            return ""
        us = UnicodeString.from_buffer(buf)
        return ctypes.wstring_at(us.Buffer, us.Length // 2) if us.Buffer else ""
    finally:
        k32.CloseHandle(h)


def process_table() -> list[dict[str, Any]]:
    """Every live process as {pid, ppid, name, cmd}, or [] when the table cannot be read (read-only; no psutil here).
    Windows reads one kernel snapshot and each process's command line (`_nt_snapshot`, `_nt_command_line`); elsewhere
    it reads /proc."""
    if os.name == "nt":
        try:
            return [{**p, "cmd": _nt_command_line(p["pid"])} for p in _nt_snapshot()]
        except OSError:
            return []
    table = []
    try:
        procs = list(pathlib.Path("/proc").iterdir())
    except OSError:
        return []   # no /proc (a POSIX host without procfs): the table cannot be read
    for d in procs:
        if not d.name.isdigit():
            continue
        try:
            stat = (d / "stat").read_text()
            table.append({"pid": int(d.name),
                          "ppid": int(stat.rsplit(")", 1)[1].split()[1]),   # after `pid (comm) state`; comm may hold ')'
                          "name": (d / "comm").read_text().strip(),
                          "cmd": (d / "cmdline").read_bytes().replace(b"\0", b" ").decode("utf-8", "replace").strip()})
        except (OSError, ValueError, IndexError):
            continue   # the process ended while the table was read
    return table


def ancestors(table: list[dict[str, Any]], pid: int | None) -> list[int]:
    """`pid` and each process above it in `table` (`process_table`), nearest first: the chain a process runs under."""
    parent = {p["pid"]: p["ppid"] for p in table}
    chain: list[int] = []
    while pid and pid not in chain:
        chain.append(pid)
        pid = parent.get(pid)
    return chain


def _exited_but_listed_arm() -> list[str]:
    """a Python child that has EXITED while its object is still kept is dead to `process_name` and to
    `runs_python`, however a listing still names it. The state is made, never waited for: on Windows the `Popen` keeps
    the handle after `wait()`, and the listing names the pid as the CI runner's snapshot did three times (this host's
    drops it at once); on Linux `waitid(WNOWAIT)` returns at the exit and leaves the zombie unreaped, and a zombie keeps
    its /proc name with an empty command line. The listing alone reads that pid as a live Python whose command line
    cannot be read: alive."""
    import subprocess  # noqa: PLC0415
    global _nt_snapshot
    fails: list[str] = []
    mark = "coord-selftest-exited-child"
    child = subprocess.Popen([sys.executable, "-c", "import sys; sys.stdin.read()", mark], stdin=subprocess.PIPE)
    real_snapshot = _nt_snapshot
    try:
        child.stdin.close()   # the child reads EOF and exits by itself
        if os.name == "nt":
            child.wait()
            _nt_snapshot = lambda: [*real_snapshot(), {"pid": child.pid, "ppid": os.getpid(), "name": "python.exe"}]  # noqa: E731
        else:
            os.waitid(os.P_PID, child.pid, os.WEXITED | os.WNOWAIT)
        got = (process_name(child.pid), process_command(child.pid), runs_python(child.pid, mark))
        if got != (None, None, False):
            fails.append(f"an exited child whose object is kept must read dead (name None, command None, not running); "
                         f"got {got}")
    finally:
        _nt_snapshot = real_snapshot
        child.wait()
    return fails


def _self_test() -> int:
    """lock_held on each lock shape (live PID, reused PID, dead PID); the fleet and scratch paths; the coordination
    path; the process probes (`_exited_but_listed_arm`)."""
    import tempfile
    fails = []
    # the lock times come from this process's own start time, never the wall clock: the gate shifts the clock
    # (self_test_clock.py) and a real start time does not move with it
    born = process_start_time(os.getpid())
    if born is None:
        fails.append("process_start_time cannot read this process's own start time")
        born = datetime.datetime.now(datetime.timezone.utc)
    for held, want in (({"pid": os.getpid(), "started_at": "t"}, True),
                       ({"pid": os.getpid(), "started_at": (born + datetime.timedelta(seconds=1)).isoformat()}, True),
                       # a live PID whose process started after the lock was written is a reused id
                       ({"pid": os.getpid(), "started_at": (born - datetime.timedelta(days=30)).isoformat()}, False),
                       ({"pid": 2 ** 22 + 12345}, False)):
        if lock_held(held) != want:
            fails.append(f"lock_held({held!r}): want {want}")
    with tempfile.TemporaryDirectory() as d:
        # the fleet paths: what Git Bash makes of an unquoted Windows path is refused, on any host
        tmp = pathlib.Path(d).resolve()
        top = pathlib.Path(tmp.anchor) / "COBOL"
        top_wt = top / ".claude" / "worktrees" / "selftest-wt"
        if main_checkout(top) is not None or main_checkout(top_wt) != top or main_checkout(top_wt / "src") is not None:
            fails.append(f"main_checkout: {top} -> {main_checkout(top)}, {top_wt} -> {main_checkout(top_wt)}, "
                         f"{top_wt / 'src'} -> {main_checkout(top_wt / 'src')}; want None, {top}, None")
        for got, want, what in (
                (scratch_problem(tmp / "scratch"), False, "an absolute scratch outside the checkout"),
                (scratch_problem("E:COBOL-coordscratch"), True, "a drive-relative scratch"),
                (scratch_problem("scratch"), True, "a relative scratch"),
                (scratch_problem(REPO / "COBOL-coordscratch"), True, "a scratch inside the repository checkout"),
                (scratch_problem((main_checkout(REPO.resolve()) or REPO) / "COBOL-coordscratch"),
                 True, "a scratch inside the main checkout, from one of its worktrees"),
                # a checkout at a drive's top level has ONE parent: the main checkout `E:\COBOL`
                (scratch_problem(tmp / "scratch", top), False, "an outside scratch, from a drive-top checkout"),
                (scratch_problem(top / "COBOL-coordscratch", top), True, "a scratch inside a drive-top checkout"),
                (scratch_problem(tmp / "scratch", top_wt), False, "an outside scratch, from a drive-top checkout's worktree"),
                (scratch_problem(top / "COBOL-coordscratch", top_wt), True,
                 "a scratch inside a drive-top main checkout, from one of its worktrees"),
                (fleet_stop_problem(fleet_stop(tmp, "r2")), False, "a fleet's STOP-r2"),
                (fleet_stop_problem("E:COBOL-coordscratchSTOP-r2"), True, "a drive-relative stop file"),
                (fleet_stop_problem(tmp / "STOP"), True, "the global stop's name"),
                (fleet_stop_problem(tmp / "STOP-"), True, "an empty scope"),
                (fleet_stop_problem(tmp / "STOP-a b"), True, "a scope that is not a plain name")):
            if (got is not None) != want:
                fails.append(f"fleet paths: {what}: want {'refused' if want else 'accepted'}, got {got!r}")
        try:
            coord_path("E:COBOL-coord")
            fails.append("coord_path: a drive-relative --coord was accepted")
        except SystemExit:
            pass
        if coord_path(str(tmp)) != tmp:
            fails.append(f"coord_path: an absolute --coord reads {coord_path(str(tmp))}, want {tmp}")
    # the turn cap: the frontmatter's `maxTurns` only, LF or CRLF, and a role without one is refused
    with tempfile.TemporaryDirectory() as d:
        agents = pathlib.Path(d)
        for name, body, want in (("lf", "---\nname: x\nmaxTurns: 321\n---\nmaxTurns: 9\n", 321),
                                 ("crlf", "---\r\nname: x\r\nmaxTurns: 77\r\n---\r\n", 77),
                                 ("body", "---\nname: x\n---\nmaxTurns: 9\n", None),
                                 ("none", "no frontmatter\nmaxTurns: 9\n", None)):
            (agents / f"{name}.md").write_bytes(body.encode("utf-8"))
            try:
                got = agent_turn_cap(name, agents)
            except ValueError:
                got = None
            if got != want:
                fails.append(f"agent_turn_cap({name}): want {want}, got {got}")
    if agent_turn_cap("cobol-adjudicator") < 1:
        fails.append("agent_turn_cap(cobol-adjudicator) is not a positive number")
    # process_table reads the REAL table (a kernel snapshot on Windows, /proc elsewhere): this process is in it, under
    # its parent, with its own command line (mailbox.py's watcher check walks exactly these fields)
    me = [p for p in process_table() if p["pid"] == os.getpid()]
    if not me or me[0]["ppid"] != os.getppid() or "coord.py" not in me[0]["cmd"]:
        fails.append(f"process_table: this process (pid {os.getpid()}, ppid {os.getppid()}) not found as itself: {me}")
    if "python" not in (process_name(os.getpid()) or "").lower() or process_name(2 ** 22 + 12345) is not None:
        fails.append(f"process_name: this process reads {process_name(os.getpid())!r}; a dead pid must read None")
    if "coord.py" not in (process_command(os.getpid()) or "") or process_command(2 ** 22 + 12345) is not None:
        fails.append(f"process_command: this process reads {process_command(os.getpid())!r}; a dead pid must read None")
    if not runs_python(os.getpid(), "coord.py") or runs_python(os.getpid(), "not-this-script.py"):
        fails.append("runs_python: this process must run coord.py and must not run not-this-script.py")
    fails += _exited_but_listed_arm()
    for f in fails:
        print(f"FAIL  {f}")
    print(f"=== COORD SELF-TEST: {'GREEN' if not fails else f'RED ({len(fails)})'} ===")
    return 1 if fails else 0


if __name__ == "__main__":
    ensure_utf8()
    import sys
    if sys.argv[1:] == ["--self-test"]:
        sys.exit(_self_test())
    print("usage: python scripts/orchestrator/coord.py --self-test", file=sys.stderr)
    sys.exit(2)
