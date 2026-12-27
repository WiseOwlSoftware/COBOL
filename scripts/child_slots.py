#!/usr/bin/env python3
"""child_slots.py — ⛔ THE HOST-WIDE CHILD BUDGET: ONE counting semaphore per machine over the leaf child
processes the test assemblies and `conformance-suite/harness/run.py` start, sized to the processors.

    python scripts/child_slots.py run [--label TEXT] -- <command>   # hold one slot around a command
    python scripts/child_slots.py status                             # the held slots and the cap in force
    python scripts/child_slots.py --self-test

⛔ WHY. Unbounded, one Conformance test host ran 31 run.py processes, each `--jobs 8`, which held 203 `cobol.exe` on 32
processors at 100% CPU, because every partition sized its own parallelism and nothing bounded the sum.

THE PROTOCOL (one statement, shared with tests/_shared/ChildSlotPool.cs): slot `k` is the file
`<git common dir>/cobol-child-slots/<k>.lock` (in a tree that is no checkout, `<its root>/cobol-child-slots/`), held by an exclusive OS lock on the single byte at offset 2**30 (LockFile on
Windows, fcntl byte-range locks on Linux: the primitive .NET's `FileStream.Lock` uses on both, so a C# test host and a
Python process exclude each other). The OS drops a lock when its holder dies, so a crashed holder frees its slot and
nothing is cleaned up by guessing whether a pid is alive. There is no queue and no ticket: a waiter polls the slots in
index order. The holder's label is written at the start of the file, for `status`; nothing decides on it.

⛔ WHO HOLDS ONE. Only a LEAF child, a process that starts no child that draws a slot itself, holds a slot, for exactly its
life: run.py's `execute` and the C# `ProcessObserver.Observe` of a budget with no children. A SUPERVISOR (run.py itself)
holds none, or 32 supervisors would hold all 32 slots and starve their own children: no holder ever waits for a slot.

⛔ A CHILD'S CLOCK STARTS WHEN IT HOLDS ITS SLOT. `acquire` returns before the caller starts the process and its timeout,
so a wait is never charged to the child; the supervisor's own budget is credited with the waits through
`CHILD_LEDGER_ENV`.

The cap is the directory's: its `cap` file if it holds a positive integer, else the host's processors. Within one process
the slots are claimed in memory first (POSIX locks do not exclude two threads of one process, and closing ANY descriptor
of a file drops the process's lock on it).
"""
from __future__ import annotations

import argparse
import os
import random
import re
import subprocess
import sys
import threading
import time
from pathlib import Path
from typing import Callable

import sharedfile  # this directory's: the one Windows share-retry rule for the cap file
from host_os import open_shared_log  # this directory's: the one opener of a file several processes append to
from standard_streams import ensure_utf8

REPO = Path(__file__).resolve().parents[1]
DIR_NAME = "cobol-child-slots"
#: Names the directory a process takes its child slots from, instead of this repository's (a test's own throwaway
#: directory); the C# harness (tests/_shared/ChildSlotPool.cs) reads the same variable.
CHILD_DIR_ENV = "WISEOWL_COBOL_CHILD_SLOT_DIR"
#: A file the observer of a SUPERVISOR process (one whose children draw slots themselves: run.py) names for it: every wait
#: for a child slot appends its milliseconds as one line, and the observer credits the sum, divided by the supervisor's
#: parallelism, to the supervisor's budget, so a wait for a slot is never charged as a non-observation.
CHILD_LEDGER_ENV = "WISEOWL_COBOL_CHILD_WAIT_LEDGER"
#: The file in a child-slot directory that fixes its cap (a positive integer), when it is not the processor count.
CHILD_CAP_FILE = "cap"
CHILD_POLL_S = 0.05
_SLOT_FILE = re.compile(r"(\d+)\.lock")
# The lock is a byte RANGE far past the end of the file, so the holder's label written at the start of the file stays
# readable to `status` while the lock is held (locking beyond EOF is legal on Windows).
_LOCK_OFFSET = 1 << 30
IS_WINDOWS = os.name == "nt"

if IS_WINDOWS:
    import msvcrt

    def _try_lock(fd: int) -> bool:
        os.lseek(fd, _LOCK_OFFSET, os.SEEK_SET)
        try:
            msvcrt.locking(fd, msvcrt.LK_NBLCK, 1)
            return True
        except OSError as e:
            # LockFile's refusal surfaces as EACCES (13) or EDEADLOCK (36); anything else is a real failure.
            if e.errno in (13, 36):
                return False
            raise

    def _unlock(fd: int) -> None:
        os.lseek(fd, _LOCK_OFFSET, os.SEEK_SET)
        msvcrt.locking(fd, msvcrt.LK_UNLCK, 1)
else:
    import errno
    import fcntl

    def _try_lock(fd: int) -> bool:
        # POSIX byte-range locks (fcntl F_SETLK), the primitive .NET's FileStream.Lock uses on Linux. They belong to the
        # PROCESS, not the descriptor: ChildSlots keeps one open descriptor per slot per process (its in-process claim),
        # and the OS drops the lock when that process dies.
        try:
            fcntl.lockf(fd, fcntl.LOCK_EX | fcntl.LOCK_NB, 1, _LOCK_OFFSET, os.SEEK_SET)
            return True
        except OSError as e:
            if e.errno in (errno.EACCES, errno.EAGAIN):
                return False
            raise

    def _unlock(fd: int) -> None:
        fcntl.lockf(fd, fcntl.LOCK_UN, 1, _LOCK_OFFSET, os.SEEK_SET)


def _open(path: Path) -> int:
    # os.open descriptors are non-inheritable (PEP 446): a child never holds its parent's slot.
    return os.open(path, os.O_RDWR | os.O_CREAT | getattr(os, "O_BINARY", 0), 0o666)


def _write_label(fd: int, label: str) -> None:
    os.lseek(fd, 0, os.SEEK_SET)
    data = label.encode("utf-8")
    os.write(fd, data)
    os.ftruncate(fd, len(data))


def _read_label(path: Path) -> str:
    try:
        return path.read_text(encoding="utf-8", errors="replace").strip()
    except OSError:
        return ""


def host_path(text: str) -> Path:
    """The path `text` names on this host: a Windows drive path (`E:/a/b`, as a Windows git writes into a worktree's
    `.git` file) read from Linux is the WSL mount (`/mnt/e/a/b`); any other path is unchanged."""
    m = re.match(r"^([A-Za-z]):[/\\](.*)$", text)
    if m and os.name != "nt":
        return Path(f"/mnt/{m.group(1).lower()}/{m.group(2).replace(chr(92), '/')}")
    return Path(text)


def git_common_dir(repo: Path = REPO) -> Path:
    """The git common dir of the repository `repo` is a checkout of — one directory shared by the main checkout and every
    linked worktree. Read from the checkout's own pointer files (`.git`: a directory in the main checkout, a `gitdir:`
    file in a linked worktree whose `commondir` names the shared directory), never by running git: a git on Linux cannot
    read the Windows path a Windows worktree's `.git` file holds, so `run.py` under WSL from a worktree failed here."""
    marker = Path(repo) / ".git"
    if marker.is_dir():
        return marker.resolve()
    pointer = marker.read_text(encoding="utf-8").strip()
    if not pointer.startswith("gitdir:"):
        raise ValueError(f"{marker} is neither a git directory nor a gitdir pointer")
    gitdir = host_path(pointer[len("gitdir:"):].strip())
    if not gitdir.is_absolute():
        gitdir = Path(repo) / gitdir
    shared = gitdir / "commondir"
    return (gitdir / host_path(shared.read_text(encoding="utf-8").strip()) if shared.is_file() else gitdir).resolve()


def host_processors() -> int:
    """This host's usable logical processors, the one measure of the child budget: the affinity mask where the platform
    has one (a container's CPU set, Linux), else the processor count. The C# side reads `Environment.ProcessorCount`,
    which honours the same limits."""
    getter = getattr(os, "sched_getaffinity", None)
    return max(1, len(getter(0)) if getter is not None else (os.cpu_count() or 1))


class QueueAbandoned(Exception):
    """A waiter's `abandon` turned true before it took a slot."""


class ChildSlot:
    """One held child slot; release it with `release()` or by leaving its `with` block (the OS releases it if the holder
    dies)."""

    def __init__(self, pool: "ChildSlots", index: int, fd: int, waited_s: float):
        self._pool, self.index, self._fd, self.waited_s = pool, index, fd, waited_s

    def release(self) -> None:
        if self._fd >= 0:
            fd, self._fd = self._fd, -1
            try:
                _unlock(fd)
                os.close(fd)
            finally:
                self._pool._unclaim(self.index)

    def __enter__(self) -> "ChildSlot":
        return self

    def __exit__(self, *exc) -> None:
        self.release()


class ChildSlots:
    """The pool of one child-slot directory (module doc)."""

    def __init__(self, directory: Path, cap: int | None = None, poll_s: float = CHILD_POLL_S):
        self.directory, self.poll_s = directory, poll_s
        self._cap = cap
        self._claimed: set[int] = set()
        self._guard = threading.Lock()

    @classmethod
    def for_repo(cls, repo: Path = REPO) -> "ChildSlots":
        """The pool of the checkout `repo`, which every worktree of its repository shares. A tree that is no checkout (an unpacked
        release archive of the conformance suite) has nothing to share it with, and its pool is a directory of its own."""
        root = Path(repo)
        return cls((git_common_dir(root) if (root / ".git").exists() else root) / DIR_NAME)

    @classmethod
    def from_environment(cls, repo: Path = REPO) -> "ChildSlots":
        """The pool this process draws from: the directory `CHILD_DIR_ENV` names, else this repository's."""
        named = os.environ.get(CHILD_DIR_ENV, "").strip()
        return cls(Path(named)) if named else cls.for_repo(repo)

    def cap(self) -> int:
        """The cap in force: the constructor's, else the directory's `cap` file, else the host's processors. A malformed
        `cap` file is an error, never a silent default."""
        if self._cap is not None:
            return self._cap
        path = self.directory / CHILD_CAP_FILE
        text = sharedfile.read_text(path)
        if text is None:
            return host_processors()
        if not text.strip().isdigit() or int(text) < 1:
            raise ValueError(f"{path}: holds {text.strip()!r}, not a positive integer; delete it for the host's processors")
        return int(text)

    def _slot_path(self, k: int) -> Path:
        return self.directory / f"{k}.lock"

    def _unclaim(self, k: int) -> None:
        with self._guard:
            self._claimed.discard(k)

    def try_acquire(self, label: str, cap: int) -> ChildSlot | None:
        """A free slot below `cap` now, or None."""
        for k in range(cap):
            with self._guard:
                if k in self._claimed:
                    continue
                self._claimed.add(k)
            fd = -1
            try:
                fd = _open(self._slot_path(k))
                if _try_lock(fd):
                    _write_label(fd, label)
                    return ChildSlot(self, k, fd, 0.0)
            except BaseException:
                if fd >= 0:
                    os.close(fd)
                self._unclaim(k)
                raise
            os.close(fd)
            self._unclaim(k)
        return None

    def acquire(self, label: str, abandon: Callable[[], bool] | None = None) -> ChildSlot:
        """Wait for a free slot and take it. The wait is appended to the `CHILD_LEDGER_ENV` file, when the process that
        started this one named one. `abandon`, polled before every attempt, ends the wait with `QueueAbandoned`."""
        self.directory.mkdir(parents=True, exist_ok=True)
        start = time.monotonic()
        while True:
            if abandon is not None and abandon():
                raise QueueAbandoned("the caller's verdict was decided while it waited for a child slot")
            got = self.try_acquire(label, self.cap())
            if got is not None:
                got.waited_s = time.monotonic() - start
                self._record_wait(got.waited_s)
                return got
            time.sleep(self.poll_s * (0.5 + random.random()))

    @staticmethod
    def _record_wait(waited_s: float) -> None:
        ledger = os.environ.get(CHILD_LEDGER_ENV, "").strip()
        if ledger and waited_s > 0:
            # One short line per wait, appended in one write: concurrent appenders never interleave inside a line.
            with open_shared_log(ledger) as fh:
                fh.write(f"{int(waited_s * 1000)}\n".encode("ascii"))

    def held(self) -> dict[int, str]:
        """Every held slot's label, by index: every slot file is probed, one above the cap in force included. Called from a
        process that holds none of them, so the OS answer is the holders' (the claim table is not consulted)."""
        held: dict[int, str] = {}
        if not self.directory.is_dir():
            return held
        for p in self.directory.iterdir():
            m = _SLOT_FILE.fullmatch(p.name)
            if not m:
                continue
            fd = _open(p)
            try:
                if _try_lock(fd):
                    _unlock(fd)
                else:
                    held[int(m.group(1))] = _read_label(p)
            finally:
                os.close(fd)
        return held


# ── command line ────────────────────────────────────────────────────────────────────────────────────────────────

def _cmd_run(args: argparse.Namespace) -> int:
    """Hold ONE child slot around a command: for a script that starts a leaf child outside run.py and the test harness."""
    command = args.command[1:] if args.command[:1] == ["--"] else args.command
    if not command:
        print("child_slots.py run: no command given (usage: run [--label TEXT] -- <command> [args…])", file=sys.stderr)
        return 2
    pool = ChildSlots.from_environment(args.repo)
    with pool.acquire(f"{args.label or ' '.join(command)[:120]} (pid {os.getpid()})"):
        return subprocess.run(command).returncode


def _cmd_status(args: argparse.Namespace) -> int:
    pool = ChildSlots.from_environment(args.repo)
    held = pool.held()
    print(f"child-slots: {pool.directory} — {len(held)} held, cap {pool.cap()}")
    for k, label in sorted(held.items()):
        print(f"  slot {k + 1}: HELD by {label or '(no label)'}")
    return 0


# ── the self-test ───────────────────────────────────────────────────────────────────────────────────────────────

_GUARD_S = 90.0  # a HANG guard: an arm that has not seen its event by then has failed; it is never a speed bound


def _wait_until(predicate: Callable[[], bool], what: str) -> None:
    deadline = time.monotonic() + _GUARD_S
    while not predicate():
        if time.monotonic() > deadline:
            raise AssertionError(f"{what}: not observed within the hang guard")
        time.sleep(0.05)


def self_test() -> int:
    from scratch_repo import remove_tree, scratch_dir  # noqa: PLC0415
    me, py = str(Path(__file__).resolve()), sys.executable
    root = scratch_dir("child-slots-selftest-")
    # A helper body loops only while this file exists, and the cleanup deletes it FIRST: a red arm must not leave a
    # process spinning on the host.
    alive = root / "alive"
    alive.touch()
    failures: list[str] = []

    def wait_for(tag: Path) -> str:
        return "\n".join([f"a=pathlib.Path({str(alive)!r}); t=pathlib.Path({str(tag)!r})",
                          "while a.exists() and not t.exists(): time.sleep(0.02)"])

    def arm(name: str, body: Callable[[], None]) -> None:
        try:
            body()
            print(f"  ok   {name}")
        except Exception as e:  # noqa: BLE001  (an arm's failure of any kind is reported, and the next arm runs)
            failures.append(name)
            print(f"  FAIL {name}: {type(e).__name__}: {e}")

    def pointer_files() -> None:
        # a Windows drive path in a worktree's `.git` file is the WSL mount on Linux and itself on Windows; the
        # common dir comes from the pointer files alone, so a git that cannot read that path is never asked
        win = host_path("E:/COBOL/.git/worktrees/w1")
        assert win == (Path("E:/COBOL/.git/worktrees/w1") if IS_WINDOWS else Path("/mnt/e/COBOL/.git/worktrees/w1")), win
        assert host_path("/srv/x/.git") == Path("/srv/x/.git") and host_path("rel/dir") == Path("rel/dir")
        common = root / "pointer-common"
        (common / "worktrees" / "w1").mkdir(parents=True)
        (common / "worktrees" / "w1" / "commondir").write_text("../..\n", encoding="utf-8", newline="\n")
        checkout = root / "pointer-checkout"
        checkout.mkdir()
        (checkout / ".git").write_text(f"gitdir: {(common / 'worktrees' / 'w1').as_posix()}\n", encoding="utf-8",
                                       newline="\n")
        assert git_common_dir(checkout) == common.resolve(), git_common_dir(checkout)
        (checkout / ".git").write_text("not a pointer\n", encoding="utf-8", newline="\n")
        try:
            git_common_dir(checkout)
        except ValueError:
            pass
        else:
            raise AssertionError("a .git file that is no gitdir pointer was read as one")
        unpacked = root / "unpacked"
        unpacked.mkdir()
        with ChildSlots.for_repo(unpacked).acquire("a run of an unpacked archive"):
            assert (unpacked / DIR_NAME).is_dir(), "the slot of a tree that is no checkout is held in that tree"

    def child_budget() -> None:
        # a counting semaphore. Cap 2: two holders (threads of THIS process included: POSIX locks do not exclude them,
        # the in-process claim does), a third waits and takes the first slot released; a wait is written to the ledger
        # the supervisor named; a holder in ANOTHER process counts; a killed one frees its slot.
        pool = ChildSlots(root / "child-budget", cap=2, poll_s=0.01)
        a, b = pool.acquire("A"), pool.acquire("B")
        assert {a.index, b.index} == {0, 1}, f"two holders did not take two distinct slots: {a.index}, {b.index}"
        assert pool.try_acquire("C", 2) is None, "a third holder took a slot of a cap-2 pool"
        ledger = root / "child-budget.ledger"
        os.environ[CHILD_LEDGER_ENV] = str(ledger)
        got: list[ChildSlot] = []
        t = threading.Thread(target=lambda: got.append(pool.acquire("C")), daemon=True)
        try:
            t.start()
            time.sleep(0.2)
            assert not got, "the third waiter took a slot while two were held"
            freed = a.index
            a.release()
            t.join(_GUARD_S)
            assert got and got[0].index == freed, f"the waiter did not take the slot released: {got}"
        finally:
            os.environ.pop(CHILD_LEDGER_ENV, None)
        lines = ledger.read_text(encoding="ascii").split()
        assert len(lines) == 1 and int(lines[0]) >= 100, f"the wait was not recorded once in the ledger: {lines}"
        b.release()
        got[0].release()
        assert pool.held() == {}, f"slots held after every holder released: {pool.held()}"
        # Another PROCESS holds a slot: this one cannot take it, and `held()` names its label.
        one = ChildSlots(root / "child-budget-one", cap=1, poll_s=0.01)
        tag = root / "child-budget.go"
        env = {**os.environ, CHILD_DIR_ENV: str(one.directory)}
        holder = subprocess.Popen([py, me, "run", "--label", "other-process", "--",
                                   py, "-c", "\n".join(["import time,pathlib", wait_for(tag)])],
                                  cwd=root.parent, env=env, stdout=subprocess.DEVNULL, stderr=subprocess.PIPE)
        try:
            _wait_until(lambda: one.held() != {}, "the other process's child slot")
            assert "other-process" in one.held()[0], f"the holder's label is not shown: {one.held()}"
            assert one.try_acquire("me", 1) is None, "a second process took the slot another process holds"
            holder.kill()           # the holder dies: the OS frees its slot, nothing is cleaned up by guessing
            holder.wait()
            _wait_until(lambda: one.held() == {}, "the killed holder's child slot freed")
            one.try_acquire("me", 1).release()
        finally:
            tag.touch()
            if holder.poll() is None:
                holder.kill()
            holder.wait()
            holder.stderr.close()
        # the cap is the directory's: a `cap` file wins over the host's processors; a malformed one is refused
        capped = ChildSlots(root / "child-budget-cap")
        capped.directory.mkdir()
        assert capped.cap() == host_processors(), "no cap file: the cap is the host's processors"
        (capped.directory / CHILD_CAP_FILE).write_text("3", encoding="ascii", newline="\n")
        assert capped.cap() == 3, "the directory's cap file was not read"
        (capped.directory / CHILD_CAP_FILE).write_text("many", encoding="ascii", newline="\n")
        try:
            capped.cap()
        except ValueError:
            pass
        else:
            raise AssertionError("a malformed cap file was read as a cap")

    try:
        print(f"child_slots.py --self-test ({'Windows LockFile' if IS_WINDOWS else 'Linux fcntl'} arm)")
        arm("the common dir is read from the checkout's pointer files, a Windows drive path as the WSL mount on Linux "
            "(kb/Work PB6845)", pointer_files)
        arm("threads and processes hold at most the cap, waits are ledgered, a killed holder frees its slot (kb/Work "
            "PB6807)", child_budget)
    finally:
        alive.unlink(missing_ok=True)
        remove_tree(root)
    if failures:
        print(f"child_slots.py --self-test: RED — {len(failures)} arm(s) failed")
        return 1
    print("child_slots.py --self-test: ALL GREEN — 2 arms")
    return 0


def main(argv: list[str]) -> int:
    ensure_utf8()
    if argv[:1] == ["--self-test"]:
        return self_test()
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    sub = ap.add_subparsers(dest="cmd", required=True)
    run = sub.add_parser("run", help="hold one child slot around a command")
    run.add_argument("--label")
    run.add_argument("--repo", type=Path, default=REPO)
    run.add_argument("command", nargs=argparse.REMAINDER)
    status = sub.add_parser("status", help="the held slots and the cap in force")
    status.add_argument("--repo", type=Path, default=REPO)
    args = ap.parse_args(argv)
    return _cmd_run(args) if args.cmd == "run" else _cmd_status(args)


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
