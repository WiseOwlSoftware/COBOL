#!/usr/bin/env python3
# SELF-TEST-CLOCK: real — the long-hold arm compares a holder process's real start time with the clock
"""capacity.py — THE GOVERNOR: the one budget of the host (docs/rearchitecture/DESIGN-pipeline.md section 5.6).

    python scripts/pipeline/capacity.py run [--label TEXT] -- <command> [args…]   # take a gate slot, run it inside
    python scripts/pipeline/capacity.py status                                   # every pool: its cap, slots, queue
    python scripts/pipeline/capacity.py child-run [--label TEXT] -- <command>    # one slot of the host-wide child budget
    python scripts/pipeline/capacity.py set-cap N [--until ISO] [--why TEXT]     # the gate pool's cap
    python scripts/pipeline/capacity.py set-<pool>-cap N [--until ISO] [--why T] # check, run or agent pool's cap
    python scripts/pipeline/capacity.py clear [cap|check-cap|run-cap|agent-cap]  # back to the coded default
    python scripts/pipeline/capacity.py --self-test                              # the arms of the slot pools
    (the governed job, the classes and the host's budget: scripts/selftests/pipeline/capacity/)

THE ONE BUDGET. Every process the pipeline or its agents start draws from one budget at a lowered priority:
  govern   `govern()` is the first act of every entry point of governed work (a gate, a check, a probe, the self-tests'
           runner, `pipeline run`, an agent's job). It puts the calling process into a Windows Job object whose every
           process, every descendant at any depth included, runs at the BelowNormal priority class (the job's
           PRIORITY_CLASS limit: a member that asks for Normal stays BelowNormal) under a CPU hard cap of the host's
           budget (`budget_processors()` of `host_processors()`), and it writes the child budget's cap (`ensure_child_cap`).
           POSIX: a niceness of at least process_job.BELOW_NORMAL_NICE, which every child inherits. Idempotent, and
           a process already in a governed tree (GOVERNED_ENV) makes no second job.
  budget   the host's logical processors less the owner's reserve (OWNER_RESERVE_PROCESSORS, measured: the design's
           section 5.6). It sizes the CPU cap of every governed job and the host-wide child budget below.
  classes  `CLASSES`: what each class of work holds. A class names its pool and how it holds it:
             gate       one slot of the gate pool (a validation's population run)
             check      one slot of the check pool (`hold_check`: audits and self-tests run standalone)
             exclusive  EVERY slot of the gate pool (`GateSlots.widen`: build-spawning tests run alone)
             probe      one slot of the gate pool, served first (attribution probes and sampling serve a landing)
             agent      one slot of the agent pool (a dispatched agent's job: `hold("agent", …)` around its process)
             run        one slot of the run pool (`pipeline run`: an agent's targeted cases, a reproduction, a stress run)
           Under every class, each leaf child process (a compiler, a program) holds a slot of the child budget.
  `hold(name, label)` is the one way to take a class's capacity: it governs the process, then waits in the class's pool.

THE GATE POOL — THE CROSS-WORKTREE GATE CAP: one FIFO counting semaphore per repository, and THE SHARED GATE SETTING, the
cap, that every gate reads from the same place.

⛔ WHY. Concurrent gates starve each other: train 48's lander leg took 30.6 min against 9.6 quiet. Every gate therefore
takes a SLOT before it builds and holds it through its last leg, so at most N of them build
or test at once, repository-wide; the gate has one shape, a landing's included (kb/Work PB3022). The battery and CI
never take a slot (DESIGN-test-build-ci.md §3.14.6). Its callers are the gate driver `scripts/gate.py`,
and `scripts/linux-gate.sh`, which holds a slot around its run through `run` (DESIGN-test-build-ci.md §3.15).

THE MECHANISM — every piece is an OS file lock, so nothing is ever cleaned up by guessing whether a pid is alive:
  slots    N lock files `<git common dir>/cobol-gate-slots/<k>.lock`, each held by an exclusive OS lock (LockFile on
           Windows, flock on Linux). The OS drops a lock when its holder dies, so a crashed gate frees its slot.
  tickets  A waiter first takes a TICKET: under the exclusive lock of `tickets.lock` it increments the monotonic
           counter in `tickets.seq` and creates and locks `ticket-<seq>.lock`, which it holds while it waits. A ticket
           is LIVE while its file is locked, so a waiter that dies leaves the queue by itself. A waiter may take a free
           slot only when no live ticket is served before it: a gate that finishes and re-gates at once queues BEHIND
           everyone already waiting instead of winning every race by polling first.
  classes  THE SERVICE ORDER: a ticket has a CLASS, one of GATE_CLASSES in service order:
           `landing` (`ticket-<seq>-landing.lock`: a gate `enqueue.py land` starts, which sets COBOL_GATE_CLASS=landing for
           it), `fix` (`ticket-<seq>-fix.lock`: the re-gate of a branch already through a review round, which a review or
           gate finisher marks with COBOL_GATE_CLASS=fix, owner) or `implementer` (`ticket-<seq>.lock`, every
           other gate). Every live ticket of an earlier class is served before every ticket of a later one, and each class
           in ticket order, so a branch one fix away from CLEAN does not queue behind a new group's first gate (a fix
           round is 86 % gate time, 14 of its 40 minutes a wait for a slot). The cap is the same for every class, so the
           machine's total gate load does not change.
  the tree The slot is held by the holder's whole PROCESS TREE. On Windows the holder puts itself into a Job object
           with JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE before it spawns anything, so every descendant is in the job and, if
           the holder dies, the OS kills them all as its handle closes — an orphaned build or test host can never run
           on outside the cap. On Linux the slot's descriptor is inherited by the children (`Slot.spawn_kwargs`), and
           an flock lives until the LAST descriptor closes, so an orphaned tree keeps the slot until it exits.
  order    Acquisition nests in one fixed order — (the caller's worktree lock, then) ticket, then slot — so no two
           gates can wait on each other in a cycle.

  settings ONE file, `<git common dir>/cobol-gate-slots/settings.json`, written only by `set-cap`,
           and `clear` (under `settings.lock`, replaced atomically, recording who, when and
           why) and read by every gate and by `status`. ⛔ The cap is a property of the SLOT DIRECTORY, never of a process: while
           each gate read N from its own environment (the deleted WISEOWL_COBOL_GATE_SLOTS), gates started with different
           N shared one FIFO queue, and a cap-1 gate at its head waited for slot 1 while slot 3 stood free, blocking
           every cap-3 gate behind it. A waiter re-reads the cap on every
           poll, so a raise frees the queue at once. A setting may carry an expiry (`--until`, an ISO time with its
           UTC offset); once it passes, the CODED DEFAULT is in force again with no one acting. `clear` removes a
           setting, so its coded default is in force at once.
  holds    `holds.json` beside the slots: every released hold's duration per kind (`hold_kind`), under `holds.lock`. `status`
           marks a held slot older than HOLD_LONG_FACTOR times the median of its kind's recorded holds `LONG HOLD`:
          a hung gate keeps its slot for as long as its process lives, and nothing named it. The flag
           is advice, derived from the gates' own history; this tool never stops a holder.
  commit   THE COMMIT ADMISSION (scripts/host_resources.py `admit`). A waiter at the head of the queue
           with a slot free takes it only when the host's free COMMIT (the commit limit, RAM plus the paging files, less
           the commit charge), less what each holder may still commit up to one gate's measured peak, covers that peak
           plus a margin (host_resources.GATE_NEED_BYTES, the one statement of the threshold). Otherwise it gives the
           slot back and WAITS at the head, saying why, and `status` prints the reading and whether a gate would be
           admitted now. Three whole-population gates beside two probe fleets ran this host out of commit
           and gave 24 false reds: the cap counts gates, the admission reads what the host can hold, so the cap stays
           safe whatever else (a probe fleet, the kernel's file caches) has committed. It is not a second cap: with room
           for every gate it never waits.
  defaults A RECORDED DECISION (kb/Work PB7002), coded here and nowhere else: the cap is DEFAULT_SLOTS = 2. A setting
           exists only to depart from it. (The implementer scope `leg1|whole` and the LIGHT pool do not exist: every
           gate runs the whole population, and the inert lane's Linux half uses no light pool.)

  child    THE HOST-WIDE CHILD BUDGET (`ChildSlots`): a second, finer pool in the same directory, one slot per
           processor of the host's BUDGET (its `cap` file, which `govern` writes), that every leaf child process the test assemblies and `conformance-suite/harness/run.py` start holds
           for its life, whatever gate, test host or partition starts it. The gate pool counts WHOLE GATES and orders them;
           this one counts compiler and program processes and orders nothing (a plain counting semaphore: no ticket, no
           commit admission, no job binding). `capacity.py child-run -- <command>` holds one around a command.
  check    THE CHECK POOL (`CHECK_POOL`, `hold_check`): its own slots, tickets and settings under `check-slots/`, held
           for its life by every standalone run of the gate's checks (`gate.py --audits-only`, `preflight.py`), which
           is governed by the same call. Those runs start outside any gate (the READY stamp, the train's pre-check,
           an agent's own proof), so without it N of them ran N audit fan-outs and builds at once. Its admission is its
           cap alone. A check started inside a holder's tree (CHECK_HELD_ENV) takes none.

N is the settings' cap while it is live, else DEFAULT_SLOTS. ⛔ The cap does not span operating systems: a Windows
lock and a WSL lock on a drvfs mount do not see each other. The repository's gates run on Windows, so a Linux run
started there takes a Windows slot around its WSL run (scripts/linux-gate.sh), and one started inside WSL on a tree of
a Windows drive holds none. The self-test proves the Linux arm in WSL.
"""
from __future__ import annotations

import argparse
import contextlib
import datetime as dt
import errno
import getpass
import io
import json
import os
import platform
import re
import subprocess
import sys
import threading
import time
import queue
import random
from dataclasses import dataclass, field
from pathlib import Path
from typing import Callable

sys.path.append(str(Path(__file__).resolve().parents[1]))  # scripts/, for the modules below when run as a script
import host_resources  # scripts/: the commit a gate needs and this host's reading of it
import process_job  # scripts/: the one Job object a slot holder's process tree is bound into
import sharedfile  # scripts/: the one Windows share-retry rule for the settings file
from detached import kill_tree, open_shared_log, pid_alive  # scripts/: the one tree kill, the one opener of a file several processes append to, the one liveness probe
from standard_streams import ensure_utf8

REPO = Path(__file__).resolve().parents[2]
SLOT_DIR_NAME = "cobol-gate-slots"
SETTINGS_FILE = "settings.json"
SETTINGS_LOCK = "settings.lock"
SETTINGS_SCHEMA = 1
_SLOT_FILE = re.compile(r"(\d+)\.lock")

# ⛔ THE DECISION (kb/Work PB7002, DESIGN §3.14.6): at most two gates build or test at once, repository-wide. A gate's
# test legs cost about 5,000 CPU seconds on the 32 processors, so N gates testing at once take at least N x 156 s:
# 312 s at 2 and 470 s at 3, against the growth trigger's 360 s test-phase limit. What the lower cap costs (quiet box,
# compile cache off): one gate's populations 247 s; three whole gates started together 503 s each, 2.04x, so three
# gates finish in 503 s where one-at-a-time takes 741 s; at cap 1 implementer gates waited 62 % of their wall time
# (evidence impact-map-pb1708/m13: a whole-Conformance leg at 1.24x and 1.30x of quiet with one other gate, 1.58x with
# two, 1.56x with three).
DEFAULT_SLOTS = 2
#: THE CHECK POOL'S CAP (CHECK_POOL), A RECORDED DECISION (DESIGN-test-build-ci.md section 3.14.6): at
#: most two standalone checks at once. Four concurrent audits-only runs took 314.5 s at a peak of 18.7 cores unbounded and
#: 617.8 s at 9.4 at 2; the pool also holds the preflight, a build and its hosts, the shape the gate cap of 2 bounds.
DEFAULT_CHECK_SLOTS = 2
DEFAULT_POLL_S = 1.0
#: THE GATE'S HEARTBEAT: while a gate waits for a slot or runs its tests, its console log gets a line at
#: least this often, so a gate with nothing else to say is not silent. The loop's progress report reads that log (the
#: gate's output is redirected into the group's scratch directory) as an act of the group, and calls a group a STALL after
#: `progress.STALL_IDLE_MIN` (20 minutes) without one; `progress.self_test` holds the two apart, two beats to the stall.
HEARTBEAT_S = 120.0
#: THE GATE CLASSES, IN SERVICE ORDER: a gate `enqueue.py land` starts is a LANDING gate (it sets
#: CLASS_ENV=landing for its gate), the re-gate of a branch already through a review round is a FIX gate (a review or gate
#: finisher sets CLASS_ENV=fix: its branch is one fix away from CLEAN), every other gate an IMPLEMENTER gate. A ticket of
#: an earlier class is served before every ticket of a later one, ticket order within each class; the cap is the same for
#: every class, so the machine's total gate load does not change. The order is THIS TUPLE's: a class added to it is served
#: at its place with no other change (`_service_key`, `_TICKET`, `_ticket_name` read it).
CLASS_ENV = "COBOL_GATE_CLASS"
LANDING = "landing"
FIX = "fix"
IMPLEMENTER = "implementer"
GATE_CLASSES = (LANDING, FIX, IMPLEMENTER)


@dataclass(frozen=True)
class Pool:
    """ONE SLOT POOL: its name, its directory under the slot directory ("" is the slot directory itself),
    the name `set-<name>` and `clear` know its cap by, and that cap's coded default. A pool has its own slots, tickets,
    hold history AND settings file: its cap is the `cap` key of the `settings.json` in its own directory.
    ⛔ A pool's settings never go in another pool's file: every worktree reads the gate pool's `settings.json` with ITS
    OWN copy of this script and refuses a key it does not know, so a key a newer script adds
    there breaks every gate that has not merged main yet."""
    name: str
    subdir: str
    cap_name: str
    default_cap: int
    keys: tuple[str, ...]  # the settings keys its settings.json may carry (a subset of GateSettings.KEYS)
    commit_admission: bool = True  # a waiter takes a free slot only once the host's commit can hold one more gate


GATE_POOL = Pool("gate", "", "cap", DEFAULT_SLOTS, ("cap",))
#: ⛔ THE CHECK POOL (DESIGN-test-build-ci.md section 3.14.6; `hold_check`): the slots every standalone run of the gate's
#: whole-population checks holds for its life, whoever starts it: `gate.py --audits-only` (the named audits included) and
#: `preflight.py`. The READY stamp, the train's pre-check, the probe's controls and every agent's own READY proof run
#: them outside any gate, so nothing else bounds how many run at once. DEFAULT_CHECK_SLOTS is its coded default.
CHECK_POOL = Pool("check", "check-slots", "check-cap", DEFAULT_CHECK_SLOTS, ("cap",), commit_admission=False)
#: THE RUN POOL'S CAP (DESIGN-pipeline.md section 5.6): at most two `pipeline run`s at once. A run is a build of what its
#: cases need and their hosts, the shape the check pool's measured cap of 2 bounds.
DEFAULT_RUN_SLOTS = 2
#: ⛔ THE RUN POOL (`pipeline run`): the slots every targeted run of cases, reproduction and stress run holds for its life.
RUN_POOL = Pool("run", "run-slots", "run-cap", DEFAULT_RUN_SLOTS, ("cap",), commit_admission=False)
#: THE AGENT POOL'S CAP (DESIGN-pipeline.md section 5.6): at most four dispatched agents at once, two for each gate slot
#: of DEFAULT_SLOTS, so one agent codes while another's work is validated. An agent's own process spends little of the
#: host; what it starts to build and test holds the run pool besides.
DEFAULT_AGENT_SLOTS = 4
#: ⛔ THE AGENT POOL: one slot for each dispatched agent's job, held by the process that runs the agent for its life.
AGENT_POOL = Pool("agent", "agent-slots", "agent-cap", DEFAULT_AGENT_SLOTS, ("cap",), commit_admission=False)
POOLS = (GATE_POOL, CHECK_POOL, RUN_POOL, AGENT_POOL)


@dataclass(frozen=True)
class Class:
    """ONE CLASS OF THE GOVERNOR (DESIGN-pipeline.md section 5.6): the pool its work holds, whether it holds the pool
    WHOLE (every slot: the exclusive stage), the service class its ticket is queued in (None: the environment's,
    `gate_class_from_env`), and what holds it."""
    name: str
    pool: Pool
    whole: bool
    service: str | None
    holds: str


#: ⛔ THE CLASSES, the one table of what each kind of work holds; `hold` reads it, and the drift test holds the design's
#: table to it.
CLASSES: dict[str, Class] = {c.name: c for c in (
    Class("gate", GATE_POOL, False, None, "a validation's population run"),
    Class("check", CHECK_POOL, False, None, "audits and self-tests run standalone"),
    Class("exclusive", GATE_POOL, True, None, "build-spawning tests, alone, holding every gate slot"),
    Class("probe", GATE_POOL, False, LANDING, "attribution probes and sampling"),
    Class("agent", AGENT_POOL, False, IMPLEMENTER, "a dispatched agent's job"),
    Class("run", RUN_POOL, False, IMPLEMENTER, "`pipeline run`: targeted cases, a reproduction or a stress run"),
)}

#: ⛔ THE OWNER'S RESERVE (DESIGN-pipeline.md section 5.6, measured there): the logical processors no governed work may
#: take, so the owner's own work on this host keeps them. The rest is the host's budget (`budget_processors`).
OWNER_RESERVE_PROCESSORS = 8
#: Set to "true" on a GitHub Actions runner: a machine with no owner at it keeps no reserve (`owner_reserve`).
CI_ENV = "GITHUB_ACTIONS"
#: The name of the governed job, in the environment of every process `govern` put in it and of each process it starts.
GOVERNED_ENV = "WISEOWL_COBOL_GOVERNED"
#: What a slot holder's children run without (Slot.spawn_kwargs): the persistent build servers that would outlive them.
BUILD_SERVERS_OFF = {"MSBUILDDISABLENODEREUSE": "1", "UseSharedCompilation": "false"}

# Windows LockFile locks a byte RANGE. The range sits far past the end of the file, so the holder's label written at
# the start of the file stays readable to `status` while the lock is held (locking beyond EOF is legal on Windows).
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
    import fcntl

    def _try_lock(fd: int) -> bool:
        try:
            fcntl.flock(fd, fcntl.LOCK_EX | fcntl.LOCK_NB)
            return True
        except BlockingIOError:
            return False

    def _unlock(fd: int) -> None:
        fcntl.flock(fd, fcntl.LOCK_UN)


def _open(path: Path) -> int:
    # os.open descriptors are non-inheritable (PEP 446): only a slot's descriptor is ever handed to children, and only
    # on Linux, by Slot.spawn_kwargs.
    return os.open(path, os.O_RDWR | os.O_CREAT | getattr(os, "O_BINARY", 0), 0o666)


def _write_label(fd: int, label: str) -> None:
    """Record who holds a lock at the start of its file — informational only; `status` shows it, nothing decides on it."""
    os.lseek(fd, 0, os.SEEK_SET)
    data = label.encode("utf-8")
    os.write(fd, data)
    os.ftruncate(fd, len(data))


def _read_label(path: Path) -> str:
    try:
        return path.read_text(encoding="utf-8", errors="replace").strip()
    except OSError:
        return ""


class ExclusiveLock:
    """An exclusive OS lock on ONE file — the gate driver's per-worktree gate lock (DESIGN-test-build-ci.md §3.14.12
    item 1), taken WITHOUT waiting (`try_take`); `take` is the one bounded wait for one (a run root's lock, a lane's
    tick lock). The same primitive as a slot: the OS drops it when its holder dies, so no stale-pid cleanup exists, and
    the holder's label at the start of the file names it to the gate it refuses."""

    def __init__(self, path: Path, fd: int):
        self.path, self._fd = path, fd

    @classmethod
    def try_take(cls, path: Path, label: str) -> "ExclusiveLock | None":
        """The lock, or None when another process holds it (its label: `holder(path)`)."""
        path.parent.mkdir(parents=True, exist_ok=True)
        fd = _open(path)
        try:
            if not _try_lock(fd):
                os.close(fd)
                return None
            _write_label(fd, label)
        except BaseException:
            os.close(fd)
            raise
        return cls(path, fd)

    @classmethod
    def take(cls, path: Path, label: str, wait_s: float, *, poll_s: float, clock: Callable[[], float] = time.monotonic,
             sleep: Callable[[float], None] = time.sleep) -> "ExclusiveLock | None":
        """The lock, tried every `poll_s` until it is free or `wait_s` has passed on `clock`; None when its holder kept it
        that long (its label: `holder(path)`). `clock` and `sleep` are the wait's own, so a self-test plants both and never
        sleeps."""
        deadline = clock() + wait_s
        while (lock := cls.try_take(path, label)) is None:
            left = deadline - clock()
            if left <= 0:
                return None
            sleep(min(poll_s, left))
        return lock

    @staticmethod
    def holder(path: Path) -> str:
        return _read_label(path)

    def release(self) -> None:
        if self._fd >= 0:
            _unlock(self._fd)
            os.close(self._fd)
            self._fd = -1

    def __enter__(self) -> "ExclusiveLock":
        return self

    def __exit__(self, *exc) -> None:
        self.release()


def host_path(text: str) -> Path:
    """The path `text` names on this host: a Windows drive path (`E:/a/b`, as a Windows git writes into a worktree's
    `.git` file) read from Linux is the WSL mount (`/mnt/e/a/b`); any other path is unchanged."""
    m = re.match(r"^([A-Za-z]):[/\\](.*)$", text)
    if m and os.name != "nt":
        return Path(f"/mnt/{m.group(1).lower()}/{m.group(2).replace(chr(92), '/')}")
    return Path(text)


def git_common_dir(repo: Path = REPO) -> Path:
    """The git common dir of the repository `repo` is a checkout of — one directory shared by the main checkout and
    every linked worktree, where the gate's shared state lives (the slots, the timings store). Read from the checkout's
    own pointer files (`.git`: a directory in the main checkout, a `gitdir:` file in a linked worktree whose
    `commondir` names the shared directory), never by running git: a git on Linux cannot read the Windows path a
    Windows worktree's `.git` file holds, so `run.py` under WSL from a worktree failed here."""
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


def slot_dir(repo: Path = REPO) -> Path:
    """`<git common dir>/cobol-gate-slots` of the repository `repo` is a checkout of."""
    return git_common_dir(repo) / SLOT_DIR_NAME


# ── the shared settings (kb/Work PB2515) ─────────────────────────────────────────────────────────────────


def parse_until(text: str) -> dt.datetime:
    """An expiry: an ISO 8601 time WITH its UTC offset. A naive time is refused — which zone it meant is a guess."""
    try:
        when = dt.datetime.fromisoformat(text.strip())
    except ValueError:
        raise ValueError(f"{text!r} is not an ISO 8601 time (e.g. 2026-10-10T10:00:00-07:00)") from None
    if when.tzinfo is None:
        raise ValueError(f"{text!r} has no UTC offset; write it as e.g. 2026-10-10T10:00:00-07:00")
    return when


def _now() -> dt.datetime:
    return dt.datetime.now(dt.timezone.utc).astimezone()


@dataclass(frozen=True)
class Setting:
    """One shared setting as `set-cap` wrote it."""
    value: int | str
    until: dt.datetime | None
    why: str
    set_by: str
    set_at: str

    def live(self, now: dt.datetime) -> bool:
        return self.until is None or now < self.until

    def describe(self, now: dt.datetime) -> str:
        expiry = "" if self.until is None else \
            f" until {self.until.isoformat()}" + ("" if self.live(now) else " — EXPIRED")
        return f"set by {self.set_by} at {self.set_at}{expiry}" + (f": {self.why}" if self.why else "")


def _validate(key: str, value: object, until: dt.datetime | None) -> int:
    if not isinstance(value, int) or isinstance(value, bool) or value < 1:
        raise ValueError(f"the cap must be a positive integer, not {value!r}")
    return value


@dataclass(frozen=True)
class GateSettings:
    """THE SHARED GATE SETTINGS of one POOL's directory (`GateSlots.directory`): the pool's cap, optional and with an
    optional expiry. An absent or expired setting is its DEFAULT. A malformed file is an error, never a silent default:
    a gate that cannot tell its cap must not start."""
    directory: Path
    cap: Setting | None = None

    KEYS = ("cap",)

    @classmethod
    def read(cls, directory: Path) -> "GateSettings":
        path = directory / SETTINGS_FILE
        text = sharedfile.read_text(path)  # every gate polls it each second: the share retry
        if text is None:
            return cls(directory)
        try:
            raw = json.loads(text)
        except ValueError as e:
            raise ValueError(f"{path}: not JSON ({e}); rewrite it with `capacity.py clear` (the coded defaults) "
                             "or `set-cap`") from None
        if not isinstance(raw, dict) or raw.get("schema") != SETTINGS_SCHEMA or \
                set(raw) - {"schema", *cls.KEYS}:
            raise ValueError(f"{path}: not a schema-{SETTINGS_SCHEMA} gate settings file (keys {sorted(raw)})")
        parsed = {}
        for key in cls.KEYS:
            entry = raw.get(key)
            if entry is None:
                continue
            try:
                until = parse_until(entry["until"]) if entry.get("until") else None
                parsed[key] = Setting(_validate(key, entry["value"], until), until, str(entry.get("why", "")),
                                      str(entry["set_by"]), str(entry["set_at"]))
            except (KeyError, TypeError, ValueError) as e:
                raise ValueError(f"{path}: its {key!r} entry is malformed ({type(e).__name__}: {e})") from None
        return cls(directory, **parsed)

    def effective_cap(self, pool: Pool = GATE_POOL, now: dt.datetime | None = None) -> int:
        """`pool`'s cap, `self` being the settings of `pool`'s directory: its live setting, else its coded default."""
        s = self.cap
        return s.value if s is not None and s.live(now or _now()) else pool.default_cap

    def report(self, pool: Pool = GATE_POOL, now: dt.datetime | None = None) -> list[str]:
        """`status`'s settings line for `pool`: its cap."""
        now = now or _now()
        cap_name = pool.cap_name.replace("-", " ")
        return [f"gate-slot: {cap_name} {self.effective_cap(pool, now)}"
                + (f" ({self.cap.describe(now)})" if self.cap else f" (the default; no {cap_name} set)")]

    @classmethod
    def write(cls, directory: Path, key: str, value: int, until: dt.datetime | None, why: str,
              set_by: str, now: dt.datetime | None = None) -> "GateSettings":
        """Set one key: validated, then stored by `_store`."""
        if key not in cls.KEYS:
            raise ValueError(f"unknown gate setting {key!r}")
        now = now or _now()
        _validate(key, value, until)
        if until is not None and until <= now:
            raise ValueError(f"--until {until.isoformat()} has already passed")
        return cls._store(directory, {key: Setting(value, until, why, set_by, now.isoformat(timespec="seconds"))})

    @classmethod
    def clear(cls, directory: Path, keys: tuple[str, ...], pool: Pool = GATE_POOL) -> "GateSettings":
        """Remove settings of `pool`'s directory, so the CODED DEFAULT (DEFAULT_SLOTS) is in force at once. Clearing every key of the pool replaces the file without reading it: the one
        repair of a malformed file."""
        unknown = sorted(set(keys) - set(pool.keys))
        if unknown or not keys:
            raise ValueError(f"unknown gate setting(s) {unknown}; clear any of {pool.keys}")
        return cls._store(directory, dict.fromkeys(keys), replace_all=set(keys) == set(pool.keys))

    @classmethod
    def _store(cls, directory: Path, changes: dict[str, Setting | None],
               replace_all: bool = False) -> "GateSettings":
        """THE ONE WRITER: under `settings.lock`, apply `changes` (a Setting sets its key, None removes it) to the
        current file and replace it atomically; every other key is carried over as it was."""
        directory.mkdir(parents=True, exist_ok=True)
        with _Mutex(directory / SETTINGS_LOCK, DEFAULT_POLL_S):
            current = cls(directory) if replace_all else cls.read(directory)
            out: dict = {"schema": SETTINGS_SCHEMA}
            for k in cls.KEYS:
                s = changes[k] if k in changes else getattr(current, k)
                if s is not None:
                    out[k] = {"value": s.value, "until": s.until.isoformat() if s.until else None, "why": s.why,
                              "set_by": s.set_by, "set_at": s.set_at}
            sharedfile.replace_text(directory / SETTINGS_FILE, json.dumps(out, indent=1, sort_keys=True) + "\n")
        return cls.read(directory)




class _Mutex:
    """The exclusive lock on `tickets.lock` — held only for the few milliseconds of a ticket operation."""

    def __init__(self, path: Path, poll_s: float):
        self._path, self._poll_s, self._fd = path, min(poll_s, 0.05), -1

    def __enter__(self) -> "_Mutex":
        self._fd = _open(self._path)
        while not _try_lock(self._fd):
            time.sleep(self._poll_s)
        return self

    def __exit__(self, *exc) -> None:
        _unlock(self._fd)
        os.close(self._fd)


_TICKET = re.compile(r"ticket-(\d+)(?:-(" + "|".join(c for c in GATE_CLASSES if c != IMPLEMENTER) + r"))?\.lock")


def gate_class_from_env() -> str:
    """The waiting gate's CLASS: the one the process that started it names in CLASS_ENV (`landing`: `enqueue.py land`;
    `fix`: a review or gate finisher), else `implementer`. Any other value stops the gate with the reason,
    as malformed settings do."""
    value = os.environ.get(CLASS_ENV, "").strip() or IMPLEMENTER
    if value not in GATE_CLASSES:
        raise ValueError(f"{CLASS_ENV}={value!r} is not a gate class ({', '.join(GATE_CLASSES)})")
    return value


def _ticket_name(seq: int, gate_class: str) -> str:
    return f"ticket-{seq}.lock" if gate_class == IMPLEMENTER else f"ticket-{seq}-{gate_class}.lock"


def _service_key(seq: int, gate_class: str) -> tuple[int, int]:
    """THE SERVICE ORDER: every ticket of an earlier class (GATE_CLASSES' order) before every ticket of a later one, ticket
    order within each class."""
    return (GATE_CLASSES.index(gate_class), seq)


def _remove_ticket_file(path: Path) -> None:
    """Delete an unlocked ticket's file. A ticket is live by its LOCK, never by its file, so a file some other process
    (an indexer, an antivirus scan) holds open on Windows is left for the next scan to delete; that is the one
    refusal tolerated here."""
    try:
        path.unlink(missing_ok=True)
    except PermissionError:
        pass


# ── how long a slot is held ───────────────────────────────────────────────────────────────────

#: ⛔ A HUNG GATE HOLDS A SLOT FOR AS LONG AS IT LIKES (the OS releases only a DEAD holder's lock): a Linux
#: gate whose WSL clone had been deleted under it held one of the three slots for 6 h 40 min, a third of the machine's
#: landing capacity, and the operator's peer session noticed it, not a tool. Every released hold therefore records how
#: long it lasted, per KIND (`hold_kind`), in `holds.json` beside the slots, and `status` flags a held slot older than
#: HOLD_LONG_FACTOR times the median of its kind's recorded holds: a limit derived from the gates' own history, never
#: a fixed one. The flag is SURFACED only, never a kill: whether the holder is hung or merely slow is the operator's
#: judgment, and the pid is verified before anything is stopped.
HOLDS_FILE = "holds.json"
HOLDS_LOCK = "holds.lock"
HOLDS_SCHEMA = 1
HOLD_HISTORY = 50          # holds kept per kind, newest last
HOLD_MIN_SAMPLES = 5       # fewer recorded holds than this give no baseline, so nothing is flagged
HOLD_LONG_FACTOR = 5       # a hold longer than this many times its kind's median is flagged
_PID_SUFFIX = re.compile(r"\s*\(pid \d+.*$", re.DOTALL)


def hold_kind(label: str) -> str:
    """The KIND of hold a slot label names, the one rule `Slot.release` (writing) and `status` (reading) share: the
    label without its `(pid …)` suffix, then the text after its last `": "` when it has one (`enqueue <branch>: Linux
    gate` is a `Linux gate`), else its first word (`gate <worktree>` is a `gate`, `battery <sha>` is a
    `battery`). A branch name or a path therefore never splits one kind into many."""
    head = _PID_SUFFIX.sub("", label).strip()
    if ": " in head:
        return head.rsplit(": ", 1)[1].strip() or head
    return head.split(" ", 1)[0] if head else "(no label)"


def read_holds(directory: Path) -> dict[str, list[float]]:
    """The recorded hold durations in seconds, per kind, oldest first. A missing file is no history. A file that is
    unreadable or not this schema raises ValueError: a corrupt history is said, never silently replaced by none."""
    path = directory / HOLDS_FILE
    if not path.exists():
        return {}
    try:
        doc = json.loads(path.read_text(encoding="utf-8"))
        if doc.get("schema") != HOLDS_SCHEMA:
            raise ValueError("not schema " + str(HOLDS_SCHEMA))
        return {k: [float(x) for x in v] for k, v in doc["holds"].items()}
    except (OSError, ValueError, KeyError, TypeError, AttributeError) as e:
        raise ValueError(f"{path}: unreadable hold history ({type(e).__name__}: {e}); delete it to start a new one") from None


def record_hold(directory: Path, kind: str, seconds: float) -> None:
    """Append one released hold to its kind's history (the last HOLD_HISTORY kept), under `holds.lock`, replaced
    atomically."""
    directory.mkdir(parents=True, exist_ok=True)
    with _Mutex(directory / HOLDS_LOCK, DEFAULT_POLL_S):
        holds = read_holds(directory)
        holds[kind] = [*holds.get(kind, []), round(seconds, 1)][-HOLD_HISTORY:]
        sharedfile.replace_text(directory / HOLDS_FILE, json.dumps({"schema": HOLDS_SCHEMA, "holds": holds}, indent=1,
                                                                   sort_keys=True) + "\n")


def hold_baseline(holds: dict[str, list[float]], kind: str) -> float | None:
    """The median of `kind`'s recorded holds in seconds, or None below HOLD_MIN_SAMPLES of them (no baseline yet)."""
    seen = sorted(holds.get(kind, []))
    if len(seen) < HOLD_MIN_SAMPLES:
        return None
    mid = len(seen) // 2
    return seen[mid] if len(seen) % 2 else (seen[mid - 1] + seen[mid]) / 2


def long_hold(held_s: float, baseline_s: float | None) -> bool:
    """A hold older than HOLD_LONG_FACTOR times its kind's median. No baseline, no flag."""
    return baseline_s is not None and held_s > HOLD_LONG_FACTOR * baseline_s


def _duration(seconds: float) -> str:
    minutes = seconds / 60
    return f"{minutes / 60:.1f} h" if minutes >= 120 else f"{minutes:.1f} min"


def hold_report(label: str, held_s: float, holds: dict[str, list[float]]) -> str:
    """What `status` appends to a held slot: how long it has been held and, when it is far past its kind's median,
    the LONG HOLD flag (the marker session-probe greps for)."""
    kind = hold_kind(label)
    base = hold_baseline(holds, kind)
    text = f", held {_duration(held_s)}"
    if long_hold(held_s, base):
        text += (f" — ⚠ LONG HOLD: {held_s / base:.0f}x the median {_duration(base)} of its last "
                 f"{len(holds[kind])} '{kind}' holds (flagged above {HOLD_LONG_FACTOR}x). Verify the holder's pid is "
                 f"alive and making progress before stopping anything; this tool never kills a holder")
    return text


@dataclass
class Slot:
    """A held slot. Release it with `release()` or by leaving its `with` block; the OS releases it if the holder dies.
    A released hold's duration is recorded under its kind (`record_hold`) when the slot knows its directory."""
    index: int
    count: int
    ticket: int
    waited_s: float
    _fd: int = field(repr=False)
    directory: Path | None = field(default=None, repr=False)
    label: str = ""
    taken_at: float = field(default_factory=time.monotonic, repr=False)
    pool: str = GATE_POOL.name
    #: The other slots of the pool this holder took for the exclusive stage (`GateSlots.widen`), given back by `narrow`.
    _extra: list[int] = field(default_factory=list, repr=False)

    def spawn_kwargs(self, **kwargs) -> dict:
        """`subprocess` keyword arguments that keep a child inside the slot for exactly as long as it lives.

        * Linux: the slot's descriptor in `pass_fds` (on Windows the job already holds the whole tree).
        * Both: the child's environment (`env` if given, else this process's) with PERSISTENT BUILD SERVERS off —
          `MSBUILDDISABLENODEREUSE=1` and `UseSharedCompilation=false` (MSBuild imports every environment variable as
          a property). A reused MSBuild node or a VBCSCompiler server started inside the slot is a descendant of the
          holder that OTHER worktrees' builds connect to: on Windows the job kills it when this gate ends, in the
          middle of another gate's build; on Linux it inherits the slot's descriptor and holds the slot for its whole
          idle lifetime (DESIGN-test-build-ci.md §3.14.6)."""
        base_env = kwargs["env"] if kwargs.get("env") is not None else os.environ
        out = {**kwargs, "env": {**base_env, **BUILD_SERVERS_OFF}}
        if IS_WINDOWS or self._fd < 0:
            return out
        return {**out, "pass_fds": tuple(kwargs.get("pass_fds", ())) + (self._fd,)}

    def describe(self) -> str:
        kind = "" if self.pool == GATE_POOL.name else f"{self.pool} "
        return f"{kind}slot {self.index + 1} of {self.count} (ticket {self.ticket}, waited {self.waited_s:.1f} s)"

    def narrow(self) -> None:
        """Give back the other slots `GateSlots.widen` took, keeping this one: the exclusive stage is over."""
        while self._extra:
            fd = self._extra.pop()
            _unlock(fd)
            os.close(fd)

    def release(self) -> None:
        self.narrow()
        if self._fd >= 0:
            if self.directory is not None:
                try:
                    record_hold(self.directory, hold_kind(self.label), time.monotonic() - self.taken_at)
                except (OSError, ValueError) as e:  # the history is a convenience: a gate never fails over it, but says so
                    print(f"gate-slot: could not record this hold's duration ({e})", file=sys.stderr)
            _unlock(self._fd)
            os.close(self._fd)
            self._fd = -1

    def __enter__(self) -> "Slot":
        return self

    def __exit__(self, *exc) -> None:
        self.release()


@dataclass(frozen=True)
class SlotState:
    """What `status` reports: the settings, the cap in force, EVERY held slot (with its holder's label) — one taken
    under an earlier, higher cap included — and the live tickets in SERVICE order (seq, class, label)."""
    directory: Path
    settings: GateSettings
    cap: int
    held: dict[int, str]
    waiting: list[tuple[int, str, str]]
    held_s: dict[int, float] = field(default_factory=dict)       # seconds each held slot has been held
    holds: dict[str, list[float]] = field(default_factory=dict)  # recorded hold durations per kind
    holds_problem: str = ""                                      # why the hold history could not be read, else ""
    pool: Pool = GATE_POOL
    admission: host_resources.Admission | None = None            # whether one more gate is admitted now


class QueueAbandoned(Exception):
    """The caller's `abandon` predicate turned true while it waited in the queue (`GateSlots.acquire`): its ticket was
    withdrawn and no slot was taken."""


class Heartbeat:
    """When a waiting process owes its log a line: `due()` is true once `interval_s` has passed since the
    last line (`mark()`, or the `due()` that answered true), by the injected `clock`, so a test steps time instead of
    waiting on it."""

    def __init__(self, interval_s: float = HEARTBEAT_S, clock: Callable[[], float] = time.monotonic):
        self.interval_s, self.clock = interval_s, clock
        self._last = clock()

    def mark(self) -> None:
        """A line was written for another reason: the next beat is a whole interval away."""
        self._last = self.clock()

    def due(self) -> bool:
        if self.clock() - self._last < self.interval_s:
            return False
        self.mark()
        return True


def _by_cap_alone(_held: dict[int, str]) -> host_resources.Admission:
    """The admission of a pool with no commit admission (`Pool.commit_admission`): its cap alone. The commit admission's
    threshold is a whole gate's measured peak, which no check reaches."""
    return host_resources.Admission(True, "admitted by the pool's cap alone")


class GateSlots:
    """One POOL of the repository's gate cap: N slots, served in SERVICE order (every ticket of an earlier
    class first, ticket order within each class). N is read from the pool's settings on every poll, never fixed
    per process. `root` is the slot directory; the pool's own slots, tickets, hold history and settings
    are in `directory`, the root itself for the gate pool and a subdirectory for any other."""

    def __init__(self, root: Path, poll_s: float = DEFAULT_POLL_S, pool: Pool = GATE_POOL,
                 heartbeat: Callable[[], Heartbeat] = Heartbeat,
                 admission: Callable[[dict[int, str]], host_resources.Admission] | None = None):
        """`heartbeat` makes the clock of one wait's heartbeat (`acquire`); a test passes one with a stepped clock.
        `admission` answers whether one more gate may take a slot, given the held slots' labels (the module docstring's
        commit admission, when the pool has one; else its cap alone); a test injects the host's reading."""
        self.root, self.poll_s, self.pool, self.heartbeat = root, poll_s, pool, heartbeat
        self.admission = admission or (host_resources.admit_now if pool.commit_admission else _by_cap_alone)
        self.directory = root / pool.subdir if pool.subdir else root

    @classmethod
    def for_repo(cls, repo: Path = REPO, poll_s: float = DEFAULT_POLL_S, pool: Pool = GATE_POOL) -> "GateSlots":
        return cls(slot_dir(repo), poll_s, pool)

    def settings(self) -> GateSettings:
        return GateSettings.read(self.directory)

    def _slot_path(self, k: int) -> Path:
        return self.directory / f"{k}.lock"

    def _take_ticket(self, label: str, gate_class: str) -> tuple[int, int]:
        self.directory.mkdir(parents=True, exist_ok=True)
        seq_file = self.directory / "tickets.seq"
        with _Mutex(self.directory / "tickets.lock", self.poll_s):
            text = seq_file.read_text(encoding="ascii").strip() if seq_file.exists() else "0"
            if not text.isdigit():
                # Written only by os.replace below, so a torn counter cannot happen; a hand-edited one must be LOUD —
                # resetting it could hand a new waiter a number below a live one and let it jump the queue.
                raise RuntimeError(f"{seq_file} holds {text!r}, not a ticket number; delete it when no gate is waiting")
            seq = int(text) + 1
            tmp = seq_file.with_suffix(".tmp")
            tmp.write_text(str(seq), encoding="ascii", newline="\n")
            os.replace(tmp, seq_file)
            fd = _open(self.directory / _ticket_name(seq, gate_class))
            if not _try_lock(fd):
                os.close(fd)
                raise RuntimeError(f"ticket {seq} is locked by another process — {seq_file} was rolled back by hand")
            _write_label(fd, label)
        return seq, fd

    def _live_tickets(self) -> list[tuple[int, str, str]]:
        """Every live ticket as (seq, class, label), in SERVICE order (`_service_key`); dead ones are deleted on the
        way. Runs under the tickets mutex, so a ticket is never probed between its creation and its lock."""
        live: list[tuple[int, str, str]] = []
        with _Mutex(self.directory / "tickets.lock", self.poll_s):
            for p in self.directory.glob("ticket-*.lock"):
                m = _TICKET.fullmatch(p.name)
                if not m:
                    continue
                fd = _open(p)
                try:
                    if _try_lock(fd):          # nobody holds it: its waiter died — it leaves the queue
                        _unlock(fd)
                        os.close(fd)
                        fd = -1
                        _remove_ticket_file(p)
                    else:
                        live.append((int(m.group(1)), m.group(2) or IMPLEMENTER, _read_label(p)))
                finally:
                    if fd >= 0:
                        os.close(fd)
        return sorted(live, key=lambda t: _service_key(t[0], t[1]))

    def _tickets_ahead(self, seq: int, gate_class: str) -> list[tuple[int, str, str]]:
        """The live tickets served before this one, as (seq, class, label): every earlier ticket of its class, and every
        ticket of an earlier class whatever its number."""
        mine = _service_key(seq, gate_class)
        return [t for t in self._live_tickets() if _service_key(t[0], t[1]) < mine]

    def _drop_ticket(self, seq: int, fd: int, gate_class: str) -> None:
        with _Mutex(self.directory / "tickets.lock", self.poll_s):
            _unlock(fd)
            os.close(fd)
            _remove_ticket_file(self.directory / _ticket_name(seq, gate_class))

    def _try_slot(self, label: str, cap: int) -> tuple[int, int] | None:
        for k in range(cap):
            fd = _open(self._slot_path(k))
            if _try_lock(fd):
                _write_label(fd, label)
                return k, fd
            os.close(fd)
        return None

    def acquire(self, label: str, say: Callable[[str], None] = print, gate_class: str | None = None,
                abandon: Callable[[], bool] | None = None) -> Slot:
        """Wait in service order for a slot, then bind this process's tree to it. Blocks until a slot below the cap
        IN FORCE is free and every live ticket served before this one (`_tickets_ahead`) has been served. The cap is re-read on
        every poll, so every waiter applies the same cap at the same moment and a raise (or an expiry) reaches the
        queue at once. `gate_class` defaults to the environment's (`gate_class_from_env`: `enqueue.py land` marks its
        gate a landing one, a review or gate finisher its re-gate a fix one), so a gate takes the next free slot ahead of
        every waiting gate of a later class.
        ⛔ A WAITER THAT KNOWS IT HAS NOTHING TO RUN LEAVES: `abandon`, polled before every attempt, turns
        true when the caller's verdict is already decided (the gate's queued audits ended RED). The ticket is then
        withdrawn like a dead waiter's, the slot is never taken, and `QueueAbandoned` is raised: a gate that kept its
        place only to find that out held up every ticket behind it and its worker for the whole wait (66 min measured)."""
        self.settings()  # a malformed settings file stops the gate before it queues, with the reason
        gate_class = gate_class or gate_class_from_env()
        if gate_class not in GATE_CLASSES:
            raise ValueError(f"{gate_class!r} is not a gate class ({', '.join(GATE_CLASSES)})")
        start = time.monotonic()
        seq, ticket_fd = self._take_ticket(label, gate_class)
        beat = self.heartbeat()
        try:
            reported, told, refused = None, set(), None
            while True:
                if abandon is not None and abandon():
                    raise QueueAbandoned(f"ticket {seq} withdrawn: the caller's verdict was decided while it queued")
                tickets_ahead = self._tickets_ahead(seq, gate_class)
                ahead = len(tickets_ahead)
                cap = self.settings().effective_cap(self.pool)
                got = None
                held_now = self._held() if ahead == 0 else {}
                if ahead == 0 and any(k not in held_now for k in range(cap)):
                    # ⛔ THE COMMIT ADMISSION: with a slot free, the host is asked FIRST, and the slot is
                    # taken only once it can hold one more gate. A refused waiter never touches the slot: taking it and
                    # giving it back on every poll showed the waiter HOLDING it to any reader in between (another gate
                    # would find the pool full, and a self-test arm would read `held={0: 'C'}`).
                    admitted = self.admission(held_now)
                    if admitted.ok:
                        got = self._try_slot(label, cap)
                        if got is not None:
                            if refused is not None:
                                say(f"gate-slot: the host can hold one more gate now ({admitted.why})")
                            break
                        # another holder took the free slot between the look and the take: wait as a full pool does
                    else:
                        if refused is None or beat.due():
                            say(f"gate-slot: waiting for COMMIT, next in line with a slot free (ticket {seq}): "
                                f"{admitted.why}; the gate takes the slot once the host can hold it (kb/Work PB5697)")
                            beat.mark()
                        refused = admitted
                        time.sleep(self.poll_s)
                        continue
                if (ahead, cap) != reported:
                    say(f"gate-slot: waiting, {ahead} ahead (ticket {seq}, cap {cap}, {gate_class}, {self.directory})")
                    reported = (ahead, cap)
                    beat.mark()
                    if ahead == 0:
                        say(f"gate-slot: next in line; all {cap} slot(s) of the {self.pool.name} pool are held, and this "
                            "gate takes the first one released")
                # WHY A LATER TICKET IS AHEAD: a ticket numbered after this one is served first only when
                # its class is served before this one's; say so once per such ticket, so a count that
                # rises while the gate waits reads as the rule working, not as a defect.
                for s_, c_, l_ in tickets_ahead:
                    if s_ > seq and s_ not in told:
                        told.add(s_)
                        beat.mark()
                        say(f"gate-slot: ticket {s_} ({c_}) was taken after ticket {seq} ({gate_class}) and is served "
                            f"first: {c_} gates go ahead of {gate_class} gates (service order {' > '.join(GATE_CLASSES)}; "
                            "kb/Work PB3103, PB4888)")
                if beat.due():   # a queue that does not move writes nothing above: 26 minutes of silence were measured
                    say(f"gate-slot: still waiting, {ahead} ahead (ticket {seq}, cap {cap}, {gate_class}; "
                        f"{time.monotonic() - start:.0f} s in the queue)")
                time.sleep(self.poll_s)
        except BaseException:
            self._drop_ticket(seq, ticket_fd, gate_class)
            raise
        # The slot is taken BEFORE the ticket is dropped, so no later waiter can slip in between.
        k, fd = got
        slot = Slot(k, cap, seq, time.monotonic() - start, fd, self.directory, label, pool=self.pool.name)
        try:
            self._drop_ticket(seq, ticket_fd, gate_class)
            process_job.bind_current()  # Windows: every process this holder starts dies with it
            if not IS_WINDOWS:
                os.set_inheritable(fd, True)
        except BaseException:
            slot.release()  # a holder whose tree cannot be bound must not keep the slot it cannot honour
            raise
        say(f"gate-slot: took {slot.describe()}")
        return slot

    def widen(self, slot: Slot, say: Callable[[str], None] = print, gate_class: str | None = None) -> None:
        """⛔ THE EXCLUSIVE STAGE'S HOLD (DESIGN-landing-pipeline.md section 3.2): the holder of `slot` comes
        to hold EVERY slot of the pool, so no other gate runs while it does. It gives its own slot back first and queues
        for the pool whole: a ticket in service order, served once every ticket ahead of it is served and no slot of the
        pool is held, and then it locks every slot below the cap in force. Giving its slot back first is what keeps two
        widening gates from each holding one slot and waiting for the other's. `slot` is rebound in place to the first slot
        taken and keeps the rest as its extras until `Slot.narrow` (or its release) gives them back; its hold is still
        measured from its first take. The wait is paid only by a gate with an exclusive target to run."""
        gate_class = gate_class or gate_class_from_env()
        if gate_class not in GATE_CLASSES:
            raise ValueError(f"{gate_class!r} is not a gate class ({', '.join(GATE_CLASSES)})")
        if slot._fd < 0 or slot._extra:
            raise ValueError(f"widen: {slot.describe()} is not one held slot")
        start = time.monotonic()
        seq, ticket_fd = self._take_ticket(slot.label, gate_class)
        _unlock(slot._fd)
        os.close(slot._fd)
        slot._fd = -1
        beat = self.heartbeat()
        say(f"gate-slot: the exclusive stage gave back {slot.describe()} and waits for every slot of the "
            f"{self.pool.name} pool (ticket {seq})")
        beat.mark()
        try:
            while True:
                cap = self.settings().effective_cap(self.pool)
                if not self._tickets_ahead(seq, gate_class) and not self._held():
                    taken: list[int] = []
                    for k in range(cap):
                        fd = _open(self._slot_path(k))
                        if not _try_lock(fd):
                            os.close(fd)
                            break
                        _write_label(fd, slot.label)
                        taken.append(fd)
                    if len(taken) == cap:
                        break
                    for fd in taken:   # another holder took one between the look and the take: wait as a full pool does
                        _unlock(fd)
                        os.close(fd)
                if beat.due():
                    say(f"gate-slot: the exclusive stage still waits for every slot ({time.monotonic() - start:.0f} s; "
                        f"ticket {seq}, cap {cap}, held {self._held()})")
                time.sleep(self.poll_s)
        except BaseException:
            self._drop_ticket(seq, ticket_fd, gate_class)
            raise
        slot.index, slot.count, slot._fd, slot._extra = 0, cap, taken[0], taken[1:]
        self._drop_ticket(seq, ticket_fd, gate_class)
        if not IS_WINDOWS:
            os.set_inheritable(slot._fd, True)
        say(f"gate-slot: the exclusive stage holds all {cap} slot(s) of the {self.pool.name} pool "
            f"(waited {time.monotonic() - start:.1f} s)")

    def _held(self, held_s: dict[int, float] | None = None) -> dict[int, str]:
        """EVERY held slot's label, by index: every slot file is probed, not only those below the cap. `held_s`, when
        given, gets each held slot's seconds held (the label is written when the slot is taken, so the file's write time
        is the hold's start)."""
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
                    if held_s is not None:
                        held_s[int(m.group(1))] = max(0.0, time.time() - p.stat().st_mtime)
            finally:
                os.close(fd)
        return held

    def state(self) -> SlotState:
        """EVERY slot file is probed, not only those below the cap: a slot taken under an earlier, higher cap is still
        a running gate, and hiding it hid two of three holders from the operator."""
        settings = self.settings()
        held_s: dict[int, float] = {}
        held = self._held(held_s)
        waiting = self._live_tickets() if self.directory.is_dir() else []
        try:
            holds, problem = read_holds(self.directory), ""
        except ValueError as e:  # a corrupt history must not hide the holders: status says it instead
            holds, problem = {}, str(e)
        return SlotState(self.directory, settings, settings.effective_cap(self.pool), held, waiting, held_s, holds,
                         problem, self.pool, self.admission(held) if self.pool.commit_admission else None)


# ── the check pool ──────────────────────────────────────────────────────────────────────────────────────────────

#: Names the check slot this process's tree already holds (`hold_check`), so a check a holder's tree starts takes none of
#: its own and never waits on its own holder. No product prefix (test_population.PRODUCT_PREFIXES), so no scrub drops it.
CHECK_HELD_ENV = "WISEOWL_CHECK_SLOT"


def check_slots(root: Path | None = None) -> GateSlots:
    """The CHECK_POOL under the slot directory `root` (default: this repository's, `slot_dir`)."""
    return GateSlots(root if root is not None else slot_dir(), pool=CHECK_POOL)


def hold_check(label: str, say: Callable[[str], None] = print, root: Path | None = None) -> Slot | None:
    """⛔ THE ENTRY OF A STANDALONE WHOLE-POPULATION CHECK (the `check` class; DESIGN-pipeline.md section 5.6): this
    process and every process it starts are governed (`govern`), and it waits in service order for a slot of the check
    pool, which it holds, its tree bound to it, until it exits. The class is the environment's (`gate_class_from_env`: a
    stamp that serves a landing names `landing`). None, with no wait, when this process's tree already holds a check slot
    (CHECK_HELD_ENV). The caller holds the returned slot for its life; the OS drops it when the process dies."""
    govern(root)
    if held := os.environ.get(CHECK_HELD_ENV, "").strip():
        say(f"gate-slot: inside a check that holds {held}: no check slot of its own")
        return None
    slot = check_slots(root).acquire(f"{label} (pid {os.getpid()}, since {time.strftime('%Y-%m-%d %H:%M:%S')})", say=say)
    os.environ[CHECK_HELD_ENV] = f"{slot.describe()} (pid {os.getpid()})"
    return slot


# ── the governed job and the classes ────────────────────────────────────────────────────────────────────────────

def owner_reserve() -> int:
    """The processors this host keeps for its owner: OWNER_RESERVE_PROCESSORS, except on a CI runner (CI_ENV is
    "true"), a machine no one works at, whose whole width is the budget."""
    return 0 if os.environ.get(CI_ENV, "").strip().lower() == "true" else OWNER_RESERVE_PROCESSORS


def budget_processors(processors: int | None = None) -> int:
    """THE HOST'S BUDGET: the logical processors governed work may use, the host's (`host_processors`, or `processors`)
    less the owner's reserve (`owner_reserve`), never fewer than one."""
    return max(1, (processors if processors is not None else host_processors()) - owner_reserve())


def cpu_rate_basis_points(processors: int | None = None) -> int:
    """The CPU hard cap of a governed job, in hundredths of a percent of the whole host (the unit of a Job object's
    CPU rate): the budget's share of the host's processors."""
    total = processors if processors is not None else host_processors()
    return max(1, budget_processors(total) * 10000 // total)


def ensure_child_cap(directory: Path, processors: int | None = None) -> int:
    """The child budget's cap in `directory`, written as the host's budget when the directory has no `cap` file: the
    cap is the directory's, read by every holder in either language (`ChildSlots.cap`, tests/_shared/ChildSlotPool.cs),
    never a value each process derives for itself. A `cap` file already there is kept (a person's setting, or this
    write by another process). Returns the cap in force."""
    directory.mkdir(parents=True, exist_ok=True)
    path = directory / CHILD_CAP_FILE
    if sharedfile.read_text(path) is None:
        tmp = directory / f"{CHILD_CAP_FILE}.{os.getpid()}.tmp"
        tmp.write_text(f"{budget_processors(processors)}\n", encoding="ascii", newline="\n")
        try:
            os.replace(tmp, path)
        except OSError:
            tmp.unlink(missing_ok=True)
            if sharedfile.read_text(path) is None:
                raise
    return ChildSlots(directory).cap()


_GOVERNED = False   # this process made or joined its governed job


def govern(root: Path | None = None) -> None:
    """⛔ THE FIRST ACT OF EVERY ENTRY POINT OF GOVERNED WORK (the module docstring, THE ONE BUDGET): this process, and
    every process it starts from now on at any depth, runs at BelowNormal under the CPU hard cap of the host's budget.
    Windows: a Job object with the BELOW_NORMAL priority class limit and that hard cap (`process_job.bind_governed`);
    POSIX: a niceness of at least BELOW_NORMAL_NICE. The child budget's cap is written, when it has none, into the
    child budget under the slot directory `root`, or by default into the one this process draws from
    (`ChildSlots.from_environment`). Idempotent; a process inside the governed job its environment
    names (GOVERNED_ENV, inherited) makes no job of its own, and one started outside it (with breakaway: `detached.py`)
    makes its own. OSError when the system refuses."""
    global _GOVERNED
    if _GOVERNED:
        return
    if not process_job.in_job_named(os.environ.get(GOVERNED_ENV, "").strip()):
        os.environ[GOVERNED_ENV] = process_job.bind_governed(cpu_rate_basis_points())
    ensure_child_cap(root / CHILD_SUBDIR if root is not None else ChildSlots.from_environment().directory)
    _GOVERNED = True


def hold(name: str, label: str, say: Callable[[str], None] = print, root: Path | None = None,
         abandon: Callable[[], bool] | None = None) -> Slot:
    """⛔ THE ONE WAY TO TAKE A CLASS'S CAPACITY (`CLASSES`): govern this process, then wait in the class's pool, in its
    service class, for one slot, or for every slot when the class holds its pool whole. The caller holds the returned
    slot for its life (its `with` block); the OS drops it when the process dies. ValueError for a class the table does
    not name."""
    if name not in CLASSES:
        raise ValueError(f"{name!r} is not a class of the governor ({', '.join(CLASSES)})")
    cls = CLASSES[name]
    govern(root)
    pool = GateSlots(root if root is not None else slot_dir(), pool=cls.pool)
    slot = pool.acquire(f"{label} [{name}] (pid {os.getpid()}, since {time.strftime('%Y-%m-%d %H:%M:%S')})", say=say,
                        gate_class=cls.service, abandon=abandon)
    if cls.whole:
        try:
            pool.widen(slot, say=say, gate_class=cls.service)
        except BaseException:
            slot.release()
            raise
    return slot


# ── the host-wide child budget ──────────────────────────────────────────────────────────────────

CHILD_SUBDIR = "child-slots"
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


def host_processors() -> int:
    """This host's usable logical processors, the one measure of the child budget: the affinity mask where the platform
    has one (a container's CPU set, Linux), else the processor count. The C# side reads `Environment.ProcessorCount`,
    which honours the same limits."""
    getter = getattr(os, "sched_getaffinity", None)
    return max(1, len(getter(0)) if getter is not None else (os.cpu_count() or 1))


if IS_WINDOWS:
    _try_range_lock, _range_unlock = _try_lock, _unlock
else:
    def _try_range_lock(fd: int) -> bool:
        # POSIX byte-range locks (fcntl F_SETLK), the primitive .NET's FileStream.Lock uses on Linux, so a C# holder and a
        # Python holder exclude each other. They belong to the PROCESS, not the descriptor: ChildSlots keeps one open
        # descriptor per slot per process (its in-process claim), and the OS drops the lock when that process dies.
        try:
            fcntl.lockf(fd, fcntl.LOCK_EX | fcntl.LOCK_NB, 1, _LOCK_OFFSET, os.SEEK_SET)
            return True
        except OSError as e:
            if e.errno in (errno.EACCES, errno.EAGAIN):
                return False
            raise

    def _range_unlock(fd: int) -> None:
        fcntl.lockf(fd, fcntl.LOCK_UN, 1, _LOCK_OFFSET, os.SEEK_SET)


class ChildSlot:
    """One held child slot; release it with `release()` or by leaving its `with` block (the OS releases it if the holder
    dies)."""

    def __init__(self, pool: "ChildSlots", index: int, fd: int, waited_s: float):
        self._pool, self.index, self._fd, self.waited_s = pool, index, fd, waited_s

    def release(self) -> None:
        if self._fd >= 0:
            fd, self._fd = self._fd, -1
            try:
                _range_unlock(fd)
                os.close(fd)
            finally:
                self._pool._unclaim(self.index)

    def __enter__(self) -> "ChildSlot":
        return self

    def __exit__(self, *exc) -> None:
        self.release()


class ChildSlots:
    """⛔ THE HOST-WIDE CHILD BUDGET: ONE counting semaphore per machine over the child processes the test
    assemblies and `conformance-suite/harness/run.py` start, sized to the host's budget. Unbounded, one Conformance
    test host ran 31 run.py processes, each `--jobs 8`, which held 203 `cobol.exe` on 32 processors at 100% CPU, because every
    partition sized its own parallelism and nothing bounded the sum; a second gate doubled it.

    The slots are lock files `<git common dir>/cobol-gate-slots/child-slots/<k>.lock`, each held by an exclusive OS byte-range
    lock (LockFile on Windows, fcntl on Linux: the primitive .NET's `FileStream.Lock` uses on both, so a C# test host and this
    process exclude each other). The OS drops a lock when its holder dies, so a crashed holder frees its slot and nothing is
    cleaned up by guessing whether a pid is alive. There is no queue and no ticket: a waiter polls the slots in index order,
    and the pool counts processes, not gates (the gate pool, above, orders whole gates and is held for a gate's life).

    ⛔ WHO HOLDS ONE. Only a LEAF child, a process that starts no child that draws a slot itself, holds a slot, for exactly its
    life: run.py's `execute` and the C# `ProcessObserver.Observe` of a budget with no children. A SUPERVISOR (run.py itself) holds
    none, or 32 supervisors would hold all 32 slots and starve their own children: no holder ever waits for a slot.

    ⛔ A CHILD'S CLOCK STARTS WHEN IT HOLDS ITS SLOT. `acquire` returns before the caller starts the process and its timeout, so
    a wait is never charged to the child; the supervisor's own budget is credited with the waits through `CHILD_LEDGER_ENV`.

    The cap is the directory's: its `cap` file if it holds a positive integer (`ensure_child_cap` writes the host's budget
    there), else the host's processors. Within one
    process the slots are claimed in memory first (POSIX locks do not exclude two threads of one process, and closing ANY
    descriptor of a file drops the process's lock on it)."""

    def __init__(self, directory: Path, cap: int | None = None, poll_s: float = CHILD_POLL_S):
        self.directory, self.poll_s = directory, poll_s
        self._cap = cap
        self._claimed: set[int] = set()
        self._guard = threading.Lock()

    @classmethod
    def for_repo(cls, repo: Path = REPO) -> "ChildSlots":
        return cls(slot_dir(repo) / CHILD_SUBDIR)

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
                if _try_range_lock(fd):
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
                if _try_range_lock(fd):
                    _range_unlock(fd)
                else:
                    held[int(m.group(1))] = _read_label(p)
            finally:
                os.close(fd)
        return held


# ── command line ────────────────────────────────────────────────────────────────────────────────────────────────

def _cmd_run(args: argparse.Namespace) -> int:
    command = args.command[1:] if args.command[:1] == ["--"] else args.command
    if not command:
        print("capacity.py run: no command given (usage: run [--label TEXT] -- <command> [args…])", file=sys.stderr)
        return 2
    slots = GateSlots.for_repo(args.repo, args.poll)
    label = f"{args.label or ' '.join(command)[:120]} (pid {os.getpid()}, {time.strftime('%Y-%m-%d %H:%M:%S')})"
    with slots.acquire(label, say=lambda s: print(s, flush=True)) as slot:
        return subprocess.run(command, **slot.spawn_kwargs()).returncode


def _cmd_status(args: argparse.Namespace) -> int:
    for pool in POOLS:
        _print_pool(GateSlots.for_repo(args.repo, pool=pool).state())
    children = ChildSlots.for_repo(args.repo)
    held = children.held()
    print(f"gate-slot: {children.directory} — {len(held)} child slot(s) held, cap {children.cap()} "
          "(the host-wide child budget, kb/Work PB6807)")
    for k, label in sorted(held.items()):
        print(f"  child slot {k + 1}: HELD by {label or '(no label)'}")
    return 0


def _cmd_child_run(args: argparse.Namespace) -> int:
    """Hold ONE child slot around a command (the host-wide child budget): for a script that starts a leaf
    child outside run.py and the test harness."""
    command = args.command[1:] if args.command[:1] == ["--"] else args.command
    if not command:
        print("capacity.py child-run: no command given (usage: child-run -- <command> [args…])", file=sys.stderr)
        return 2
    pool = ChildSlots.from_environment(args.repo)
    with pool.acquire(f"{args.label or ' '.join(command)[:120]} (pid {os.getpid()})"):
        return subprocess.run(command).returncode


def _print_pool(st: SlotState) -> None:
    """One pool's section of `status`: the gate pool's first; each pool's own settings follow its heading."""
    print(f"gate-slot: {st.directory} — {len(st.held)} slot(s) held, cap {st.cap}, {len(st.waiting)} waiting"
          + ("" if st.pool is GATE_POOL else f" ({st.pool.name} pool)"))
    for line in st.settings.report(st.pool):
        print(line)
    if st.holds_problem:
        print(f"gate-slot: NO LONG-HOLD FLAGS — {st.holds_problem}")
    for k in range(max([st.cap - 1, *st.held]) + 1):
        above = " (above the cap in force: taken under an earlier, higher cap)" if k >= st.cap else ""
        held = f"HELD by {st.held[k] or '(no label)'}{above}{hold_report(st.held[k], st.held_s.get(k, 0.0), st.holds)}" \
            if k in st.held else "free"
        print(f"  slot {k + 1}: {held}")
    for seq, gate_class, label in st.waiting:
        print(f"  ticket {seq} ({gate_class}): waiting — {label or '(no label)'}")
    if st.admission is not None:
        # THE COMMIT ADMISSION: why a first ticket waits with a slot free, said where the operator looks.
        free = len(st.held) < st.cap
        print(f"gate-slot: commit admission {'OPEN' if st.admission.ok else 'WAITS'} — {st.admission.why}"
              + ("" if st.admission.ok or not free or not st.waiting else
                 "; the first ticket waits for commit with a slot free"))


def _set_by(args: argparse.Namespace) -> str:
    return args.by or f"{getpass.getuser()}@{platform.node()}"


#: THE SETTINGS BY THE NAME `set-<name>` AND `clear` KNOW THEM BY: (the pool whose settings.json holds it, its key there),
#: derived from the pools so a new pool's cap is settable and clearable with no second list to keep.
SETTING_NAMES = {p.cap_name: (p, "cap") for p in POOLS}


def _cmd_set(args: argparse.Namespace, name: str, value: int) -> int:
    until = parse_until(args.until) if args.until else None
    pool, key = SETTING_NAMES[name]
    settings = GateSettings.write(GateSlots.for_repo(args.repo, pool=pool).directory, key, value, until,
                                  args.why or "", _set_by(args))
    for line in settings.report(pool):
        print(line)
    return 0


def _cmd_clear(args: argparse.Namespace) -> int:
    unknown = [n for n in args.names if n not in SETTING_NAMES]
    if unknown:
        raise ValueError(f"clear: unknown setting(s) {unknown}; name any of {sorted(SETTING_NAMES)} (none: all)")
    chosen = dict.fromkeys(args.names or SETTING_NAMES)
    for pool in POOLS:
        keys = tuple(dict.fromkeys(key for n in chosen for p, key in [SETTING_NAMES[n]] if p is pool))
        if keys:
            directory = GateSlots.for_repo(args.repo, pool=pool).directory
            for line in GateSettings.clear(directory, keys, pool).report(pool):
                print(line)
    return 0


# ── self-test ───────────────────────────────────────────────────────────────────────────────────────────────────

_GUARD_S = 90.0  # a HANG guard: an arm that has not seen its event by then has failed; it is never a speed bound


class _Proc:
    """A child `capacity.py run` whose stdout lines are read on a thread, so the test can wait for one. On Linux it
    leads its own session, so `kill()` can take its whole tree (on Windows the tree is the holder's job)."""

    def __init__(self, argv: list[str], cwd: Path, gate_class: str = IMPLEMENTER):
        env = {k: v for k, v in os.environ.items() if k != CLASS_ENV}
        env.update(PYTHONUNBUFFERED="1", **({CLASS_ENV: gate_class} if gate_class != IMPLEMENTER else {}))
        self.p = subprocess.Popen(argv, cwd=cwd, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True,
                                  encoding="utf-8", env=env, start_new_session=not IS_WINDOWS)
        self.lines: "queue.Queue[str]" = queue.Queue()
        self.seen: list[str] = []
        threading.Thread(target=self._pump, daemon=True).start()

    def _pump(self) -> None:
        for line in self.p.stdout:
            self.lines.put(line.rstrip("\n"))
        self.lines.put("\x00EOF")

    def expect(self, pattern: str) -> re.Match:
        deadline = time.monotonic() + _GUARD_S
        rx = re.compile(pattern)
        while True:
            remaining = deadline - time.monotonic()
            if remaining <= 0:
                raise AssertionError(f"no line matching /{pattern}/ within the hang guard; saw {self.seen}")
            try:
                line = self.lines.get(timeout=remaining)
            except queue.Empty:
                continue
            if line == "\x00EOF":
                raise AssertionError(f"exited (rc {self.p.wait()}) before a line matching /{pattern}/; saw {self.seen}")
            self.seen.append(line)
            if m := rx.search(line):
                return m

    def finish(self) -> int:
        try:
            return self.p.wait(timeout=_GUARD_S)
        except subprocess.TimeoutExpired:
            raise AssertionError(f"did not exit within the hang guard; saw {self.seen}")

    def kill_holder_only(self) -> None:
        """Kill the `run` process alone, orphaning whatever it started."""
        self.p.kill()
        self.p.wait()

    def kill(self) -> None:
        """Kill the holder's whole tree: the job does it on Windows, the session's process group on Linux (the one tree
        kill, detached.kill_tree, which fails loudly on a holder that leads no group)."""
        if IS_WINDOWS:
            if self.p.poll() is None:
                self.p.kill()
        else:
            kill_tree(self.p.pid)
        self.p.wait()


def _wait_until(predicate: Callable[[], bool], what: str) -> None:
    deadline = time.monotonic() + _GUARD_S
    while not predicate():
        if time.monotonic() > deadline:
            raise AssertionError(f"{what}: not observed within the hang guard")
        time.sleep(0.05)


def self_test() -> int:
    from scratch_repo import ScratchRepo, isolate, remove_tree, scratch_dir  # noqa: PLC0415
    # ⛔ HERMETIC: the self-test builds its OWN repositories, and a git hook exports GIT_DIR and GIT_INDEX_FILE, under
    # which every `git init`/`commit`/`worktree add` act on the caller's REAL repository; dropping the variables from
    # this process also covers the gate children the arms start.
    isolate()
    # The arms test the queue, never this host's commit: this process and every child it starts read a planted roomy
    # reading, and the `commit_admission` arm drives the admission itself.
    os.environ[host_resources.PLANTED_READING] = f"{1 << 50}:0"
    me = str(Path(__file__).resolve())
    py = sys.executable
    root = scratch_dir("gate-slot-selftest-")
    # Every helper body below loops only while this file exists, and the cleanup deletes it FIRST: a red arm (a tree
    # the job failed to kill, a holder that never saw its release) must not leave a process spinning on the host.
    alive = root / "alive"
    alive.touch()
    procs: list[_Proc] = []
    failures: list[str] = []

    def gate(repo: Path, label: str, command: list[str], gate_class: str = IMPLEMENTER) -> _Proc:
        pr = _Proc([py, me, "run", "--repo", str(repo), "--poll", "0.05", "--label", label, "--",
                    *command], root.parent, gate_class)  # a cwd inside `root` would pin it against deletion on Windows
        procs.append(pr)
        return pr

    def cli(repo: Path, *argv: str) -> subprocess.CompletedProcess:
        """A synchronous `capacity.py <argv> --repo <repo>` (set-cap, status)."""
        return subprocess.run([py, me, *argv, "--repo", str(repo)], cwd=root.parent, capture_output=True, text=True,
                              encoding="utf-8", env={**os.environ, "PYTHONUTF8": "1"}, timeout=_GUARD_S)

    def inproc(repo: Path, *argv: str) -> subprocess.CompletedProcess:
        """`main(argv)` in THIS process, its output captured: the same CLI path as `cli` without an interpreter start
        per call (the self-test is a long pole of the gate's self-test phase)."""
        out, err = io.StringIO(), io.StringIO()
        with contextlib.redirect_stdout(out), contextlib.redirect_stderr(err):
            rc = main([*argv, "--repo", str(repo)])
        return subprocess.CompletedProcess(argv, rc, out.getvalue(), err.getvalue())

    def plant_settings(repo: Path, body: str) -> None:
        """A settings file written by hand — the shapes the one writer refuses to produce."""
        d = slot_dir(repo)
        d.mkdir(parents=True, exist_ok=True)
        (d / SETTINGS_FILE).write_text(body, encoding="utf-8", newline="\n")

    def wait_for(tag: Path) -> str:
        return "\n".join([f"a=pathlib.Path({str(alive)!r}); t=pathlib.Path({str(tag)!r})",
                          "while a.exists() and not t.exists(): time.sleep(0.02)"])

    def hold(tag: Path) -> list[str]:
        """A slot body that prints `held pid=<pid>` and stays until the file `tag` exists."""
        return [py, "-c", "\n".join(["import os,time,pathlib", "print('held pid=%d' % os.getpid(), flush=True)",
                                     wait_for(tag)])]

    def append(log: Path, name: str) -> list[str]:
        return [py, "-c", f"open({str(log)!r},'a').write({name!r}+'\\n')"]

    try:
        def make_repo(name: str, one_slot: bool = True) -> tuple[Path, Path]:
            """A throwaway repository and one linked worktree of it: its own slot directory and settings. The queue
            arms prove FIFO, release and sharing on ONE slot, so they set cap 1 explicitly (`one_slot`); the arms
            about the coded defaults start with no settings file at all."""
            scratch = ScratchRepo.init(root / name)
            scratch.commit("self-test", allow_empty=True)
            repo, wt = scratch.path, scratch.worktree(root / f"{name}-linked", detach=True).path
            if one_slot:
                GateSettings.write(slot_dir(repo), "cap", 1, None, "self-test: the queue arms use one slot", "self-test")
            return repo, wt

        main_repo, linked = make_repo("repo")
        # The coded-defaults and clear arms share one repository with NO settings file (the defaults arm runs first
        # and writes none; the clear arm writes its own).
        bare_repo, _ = make_repo("defaults", one_slot=False)

        def arm(name: str, body: Callable[[], None]) -> None:
            try:
                body()
                print(f"  PASS  {name}")
            except AssertionError as e:
                failures.append(name)
                print(f"  FAIL  {name}: {e}")
            finally:
                for pr in procs:
                    pr.kill()
                procs.clear()

        def fifo() -> None:
            go, log = root / "fifo.go", root / "fifo.order"
            h = gate(main_repo, "H", hold(go))
            h.expect(r"^held pid=")
            waiters = []
            for name in ("W1", "W2", "W3"):
                w = gate(main_repo, name, append(log, name))
                w.expect(r"gate-slot: waiting")  # its ticket is live before the next waiter takes one
                waiters.append(w)
            go.touch()
            # H finishes and re-gates AT ONCE: plain polling would let it win the race it starts closest to.
            again = gate(main_repo, "H-again", append(log, "H-again"))
            for pr in (h, *waiters, again):
                assert pr.finish() == 0, f"a gate exited non-zero; saw {pr.seen}"
            order = log.read_text().split()
            assert order == ["W1", "W2", "W3", "H-again"], f"served out of ticket order: {order}"

        def widen_all() -> None:
            # THE EXCLUSIVE STAGE'S HOLD (DESIGN-landing-pipeline.md section 3.2): a holder that widens gives its own slot back while it waits (so
            # two widening gates never each hold one and wait for the other's), takes every slot once the other holder
            # leaves, and narrows back to one.
            repo, _ = make_repo("widen", one_slot=False)
            GateSettings.write(slot_dir(repo), "cap", 2, None, "self-test: the widen arm uses two slots", "self-test")
            go = root / "widen.go"
            h = gate(repo, "H", hold(go))
            h.expect(r"^held pid=")
            slots = GateSlots(slot_dir(repo), poll_s=0.05)
            got = slots._try_slot("W", 2)
            assert got is not None, f"the second slot was not free: {slots._held()}"
            mine = Slot(got[0], 2, 0, 0.0, got[1], slots.directory, "W")
            said: list[str] = []
            widening = threading.Thread(target=lambda: slots.widen(mine, say=said.append), daemon=True)
            widening.start()
            _wait_until(lambda: any("waits for every slot" in line for line in said), "the widening holder's wait")
            try:
                waiting = [v.split(" ")[0] for v in slots._held().values()]
                assert waiting == ["H"], f"the widening holder kept its slot while it waited: {slots._held()}"
                go.touch()
                assert h.finish() == 0, f"the holder exited non-zero; saw {h.seen}"
                widening.join(_GUARD_S)
                assert not widening.is_alive(), f"the widening holder never took the pool: {said}"
                held = slots._held()
                assert sorted(held) == [0, 1] and set(held.values()) == {"W"}, f"not every slot: {held}"
                mine.narrow()
                assert list(slots._held()) == [mine.index], f"narrow kept more than its own slot: {slots._held()}"
            finally:
                go.touch()
                widening.join(_GUARD_S)
                mine.release()
            assert slots._held() == {}, f"release left a slot held: {slots._held()}"

        def class_order() -> None:
            # Two gates of each class queue, interleaved, behind one holder at cap 1: the landing gates (marked as
            # enqueue.py marks its gate: CLASS_ENV=landing) are served first, then the fix gates (a review or gate
            # finisher's re-gate, CLASS_ENV=fix), then the implementer gates, each class in ticket
            # order, and `status` lists the queue in that service order. A bad class value stops a gate.
            go, log = root / "landing.go", root / "landing.order"
            h = gate(main_repo, "H", hold(go))
            h.expect(r"^held pid=")
            waiters = []
            for name, cls in (("W1", IMPLEMENTER), ("F1", FIX), ("L1", LANDING), ("W2", IMPLEMENTER), ("F2", FIX),
                              ("L2", LANDING)):
                w = gate(main_repo, name, append(log, name), cls)
                w.expect(rf"gate-slot: waiting, \d+ ahead \(ticket \d+, cap 1, {cls},")
                waiters.append(w)
            listed = [ln.split(":")[0].strip() for ln in inproc(main_repo, "status").stdout.splitlines()
                      if ln.strip().startswith("ticket ")]
            assert [x.split("(")[1].rstrip(")") for x in listed] == [LANDING, LANDING, FIX, FIX, IMPLEMENTER, IMPLEMENTER], \
                f"status does not list the queue in service order: {listed}"
            go.touch()
            for pr in (h, *waiters):
                assert pr.finish() == 0, f"a gate exited non-zero; saw {pr.seen}"
            order = log.read_text().split()
            assert order == ["L1", "L2", "F1", "F2", "W1", "W2"], \
                f"not served landing, fix, implementer, FIFO within each class: {order}"
            saved = os.environ.get(CLASS_ENV)
            os.environ[CLASS_ENV] = "lander"
            err = io.StringIO()
            try:
                with contextlib.redirect_stdout(io.StringIO()), contextlib.redirect_stderr(err):
                    rc = main(["run", "--repo", str(main_repo), "--", py, "-c", "print('ran')"])
            finally:
                if saved is None:
                    os.environ.pop(CLASS_ENV, None)
                else:
                    os.environ[CLASS_ENV] = saved
            assert rc == 2 and "not a gate class" in err.getvalue(), \
                f"an unknown class did not stop the gate: rc {rc} {err.getvalue()!r}"

        def killed_holder() -> None:
            go = root / "killed.never"
            h = gate(main_repo, "doomed", hold(go))
            h.expect(r"^held pid=")
            w = gate(main_repo, "next", [py, "-c", "print('ran', flush=True)"])
            w.expect(r"gate-slot: waiting")
            h.kill()                                     # the holding tree dies (the orphan arm is separate)
            w.expect(r"^ran$")
            assert w.finish() == 0

        def dead_waiter() -> None:
            go = root / "dead.go"
            h = gate(main_repo, "H", hold(go))
            h.expect(r"^held pid=")
            doomed = gate(main_repo, "doomed-waiter", [py, "-c", "print('doomed ran', flush=True)"])
            doomed.expect(r"gate-slot: waiting, 0 ahead")
            later = gate(main_repo, "later", [py, "-c", "print('ran', flush=True)"])
            later.expect(r"gate-slot: waiting, 1 ahead")
            doomed.kill()
            later.expect(r"gate-slot: waiting, 0 ahead")  # the dead ticket left the queue by itself
            go.touch()
            later.expect(r"^ran$")
            assert h.finish() == 0 and later.finish() == 0

        def orphaned_tree() -> None:
            go = root / "orphan.never"
            grandchild_body = "\n".join(["import time,pathlib", wait_for(go)])
            # close_fds=False: the grandchild inherits what its parent holds, as a dotnet test host does.
            spawner = "\n".join([
                "import os,subprocess,sys,time,pathlib",
                f"g = subprocess.Popen([sys.executable, '-c', {grandchild_body!r}], close_fds=False)",
                "print('tree pid=%d grandchild=%d' % (os.getpid(), g.pid), flush=True)",
                wait_for(go)])
            h = gate(main_repo, "tree", [py, "-c", spawner])
            m = h.expect(r"^tree pid=(\d+) grandchild=(\d+)")
            child, grandchild = int(m.group(1)), int(m.group(2))
            h.kill_holder_only()                         # its tree is now orphaned
            state = GateSlots.for_repo(main_repo, 1)
            if IS_WINDOWS:
                _wait_until(lambda: not pid_alive(child) and not pid_alive(grandchild),
                            "the job killing the orphaned child and grandchild")
                _wait_until(lambda: not state.state().held, "the slot freed after the tree died")
            else:
                assert pid_alive(grandchild), "the grandchild should outlive the holder on Linux"
                assert state.state().held, "an orphaned tree must keep the slot while it runs (flock inheritance)"
                h.kill()                                 # the orphans' process group outlived its leader
                _wait_until(lambda: not state.state().held, "the slot freed once the orphaned tree exited")
            w = gate(main_repo, "after", [py, "-c", "print('ran', flush=True)"])
            w.expect(r"^ran$")
            assert w.finish() == 0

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

        def across_worktrees() -> None:
            a, b = slot_dir(main_repo), slot_dir(linked)
            assert a == b, f"the main checkout and a linked worktree resolve different slot directories: {a} vs {b}"
            assert a.parent == (main_repo / ".git").resolve(), f"the slot directory is not under the common dir: {a}"
            go = root / "wt.go"
            h = gate(main_repo, "main-checkout", hold(go))
            h.expect(r"^held pid=")
            w = gate(linked, "linked-worktree", [py, "-c", "print('ran', flush=True)"])
            w.expect(r"gate-slot: waiting, 0 ahead")     # the linked worktree sees the main checkout's slot
            go.touch()
            w.expect(r"^ran$")
            assert h.finish() == 0 and w.finish() == 0

        def shared_cap() -> None:
            # a gate queued at the HEAD under cap 1 and one behind it. The cap is raised to 3 from a
            # LINKED worktree; both must take a slot while the first holder still holds slot 1. A per-process cap
            # would leave the head waiting for slot 1 and the one behind it blocked by the head (head-of-line).
            repo, wt = make_repo("cap")
            go = root / "cap.go"
            h = gate(repo, "H", hold(go))
            h.expect(r"^held pid=")
            head = gate(repo, "head", hold(go))
            head.expect(r"gate-slot: waiting, 0 ahead \(ticket \d+, cap 1,")
            behind = gate(wt, "behind", hold(go))
            behind.expect(r"gate-slot: waiting, 1 ahead")
            r = cli(wt, "set-cap", "3", "--why", "self-test", "--until", "2999-01-01T00:00:00+00:00")
            assert r.returncode == 0 and "cap 3 (set by" in r.stdout, f"set-cap failed: {r.stdout}{r.stderr}"
            head.expect(r"gate-slot: took slot 2 of 3")
            head.expect(r"^held pid=")
            behind.expect(r"gate-slot: took slot 3 of 3")
            behind.expect(r"^held pid=")
            st = GateSlots.for_repo(repo).state()
            assert st.cap == 3 and sorted(st.held) == [0, 1, 2], f"status from the main checkout: {st}"
            go.touch()
            assert h.finish() == 0 and head.finish() == 0 and behind.finish() == 0

        def expiry_and_refusals() -> None:
            repo, _ = make_repo("expiry")
            d = slot_dir(repo)
            past = "2000-01-01T00:00:00+00:00"
            entry = '{"value": %s, "until": "%s", "why": "", "set_by": "t", "set_at": "t"}'
            # An expired LOWERED cap: once it passes, the coded default is in force.
            plant_settings(repo, '{"schema": 1, "cap": %s}' % (entry % (1, past)))
            s = GateSettings.read(d)
            assert s.effective_cap() == DEFAULT_SLOTS, f"an expired setting is still in force: {s}"
            go = root / "expiry.go"
            h = gate(repo, "H", hold(go))
            h.expect(r"^held pid=")
            w = gate(repo, "W", [py, "-c", "print('ran', flush=True)"])
            w.expect(rf"gate-slot: took slot 2 of {DEFAULT_SLOTS}")  # the expired cap 1 holds no gate back
            w.expect(r"^ran$")
            go.touch()
            assert h.finish() == 0 and w.finish() == 0
            refused = {
                "an --until already past": cli(repo, "set-cap", "2", "--until", past),
                "an --until with no UTC offset": cli(repo, "set-cap", "2", "--until", "2999-01-01T00:00:00"),
                "a cap of 0": cli(repo, "set-cap", "0"),
                "the retired implementer scope": cli(repo, "set-implementer-scope", "whole"),
            }
            bad = {k: r.stdout + r.stderr for k, r in refused.items() if r.returncode != 2}
            assert not bad, f"accepted: {bad}"
            plant_settings(repo, "{not json")
            bad_gate = gate(repo, "malformed", [py, "-c", "print('ran', flush=True)"])
            bad_gate.expect(r"^capacity\.py: .*settings\.json: not JSON")
            rc = bad_gate.finish()
            assert rc == 2, f"a malformed settings file let a gate start (rc {rc}); saw {bad_gate.seen}"

        def status_every_slot() -> None:
            repo, _ = make_repo("status")
            go = root / "status.go"
            assert cli(repo, "set-cap", "2").returncode == 0
            a, b = gate(repo, "A", hold(go)), gate(repo, "B", hold(go))
            a.expect(r"^held pid=")
            b.expect(r"^held pid=")
            assert cli(repo, "set-cap", "1", "--why", "lowered").returncode == 0
            r = cli(repo, "status")
            assert r.returncode == 0 and "2 slot(s) held, cap 1" in r.stdout \
                and re.search(r"slot 2: HELD by [AB] .*above the cap in force", r.stdout) \
                and "cap 1 (set by" in r.stdout and "lowered" in r.stdout, f"status hid a holder:\n{r.stdout}"
            go.touch()
            assert a.finish() == 0 and b.finish() == 0

        def coded_defaults() -> None:
            # The coded default (kb/Work PB7002), with NO settings file: two gates hold a
            # slot at once and a third queues under cap 2; status names no scope and no light pool.
            repo = bare_repo
            d = slot_dir(repo)
            assert not (d / SETTINGS_FILE).exists(), "the defaults arm must start with no settings file"
            s = GateSettings.read(d)
            assert s.effective_cap() == 2, f"the coded default is not cap 2: cap {s.effective_cap()}"
            r = inproc(repo, "status")
            assert r.returncode == 0 and "cap 2 (the default; no cap set)" in r.stdout \
                and "scope" not in r.stdout and "light" not in r.stdout, f"status:\n{r.stdout}{r.stderr}"
            go = root / "defaults.go"
            holders = [gate(repo, f"H{k}", hold(go)) for k in (1, 2)]
            for h in holders:
                h.expect(r"^held pid=")
            w = gate(repo, "W", [py, "-c", "print('ran', flush=True)"])
            w.expect(r"gate-slot: waiting, 0 ahead \(ticket \d+, cap 2,")
            go.touch()
            w.expect(r"^ran$")
            assert all(h.finish() == 0 for h in holders) and w.finish() == 0

        def clear_settings() -> None:
            repo = bare_repo
            d = slot_dir(repo)
            GateSettings.write(d, "cap", 1, None, "departed", "self-test")
            r = inproc(repo, "clear")
            s = GateSettings.read(d)
            assert r.returncode == 0 and s.cap is None \
                and json.loads((d / SETTINGS_FILE).read_text(encoding="utf-8")) == {"schema": SETTINGS_SCHEMA} \
                and "cap 2 (the default; no cap set)" in r.stdout, f"clear: {r.stdout}{r.stderr}"
            GateSettings.write(d, "cap", 1, None, "departed", "self-test")
            r = inproc(repo, "clear", "cap")
            assert r.returncode == 0 and GateSettings.read(d).cap is None, f"clear cap: {r.stdout}{r.stderr}"
            plant_settings(repo, "{not json")
            assert GateSettings.clear(d, GateSettings.KEYS).effective_cap() == DEFAULT_SLOTS, "clear did not repair a malformed file"
            r = inproc(repo, "clear", "slots")
            assert r.returncode == 2 and "unknown setting" in r.stderr, f"clear slots: {r.stdout}{r.stderr}"

        def long_holds() -> None:
            # a slot held far past the median of its kind's recorded holds is FLAGGED by `status`,
            # never killed, and the limit comes from the gates' own recorded holds.
            kinds = {"enqueue wt-a: Linux gate (pid 7, 2026-10-24 10:00:00)": "Linux gate",
                     "gate E:\\COBOL\\wt (pid 8, since 2026-10-24 10:00:00, run x)": "gate",
                     "battery 0123456789ab (pid 9, 2026-10-24 10:00:00)": "battery",
                     "": "(no label)"}
            for label, kind in kinds.items():
                assert hold_kind(label) == kind, f"hold_kind({label!r}) = {hold_kind(label)!r}, not {kind!r}"
            assert hold_baseline({"k": [60.0] * (HOLD_MIN_SAMPLES - 1)}, "k") is None, "a baseline from too few holds"
            assert hold_baseline({"k": [10.0, 30.0, 50.0, 70.0, 5000.0]}, "k") == 50.0, "the median shrugs off a hang"
            assert not long_hold(1e9, None), "no baseline must never flag"
            assert not long_hold(HOLD_LONG_FACTOR * 60.0, 60.0) and long_hold(HOLD_LONG_FACTOR * 60.0 + 1, 60.0), \
                "the flag is a hold ABOVE the factor times the median"
            repo, _ = make_repo("longhold")
            d = slot_dir(repo)
            r = inproc(repo, "status")
            assert r.returncode == 0 and "LONG HOLD" not in r.stdout, f"status of an idle repository:\n{r.stdout}{r.stderr}"
            quick = gate(repo, "Quick", [py, "-c", "print('ran', flush=True)"])
            assert quick.finish() == 0
            assert len(read_holds(d).get("Quick", [])) == 1, f"a released hold was not recorded: {read_holds(d)}"
            for _ in range(HOLD_MIN_SAMPLES):
                record_hold(d, "Hung", 60.0)
            go = root / "longhold.go"
            hung = gate(repo, "Hung", hold(go))
            hung.expect(r"^held pid=")
            r = inproc(repo, "status")
            assert r.returncode == 0 and "LONG HOLD" not in r.stdout and re.search(r"slot 1: HELD by Hung .*, held ", r.stdout), \
                f"a fresh hold was flagged, or its age is missing:\n{r.stdout}"
            long_ago = time.time() - 3 * 3600   # the slot's label write time is the hold's start: age it three hours
            os.utime(d / "0.lock", (long_ago, long_ago))
            r = inproc(repo, "status")
            assert r.returncode == 0 and re.search(r"slot 1: HELD by Hung .*held 3\.0 h — .*LONG HOLD: 180x the median 1\.0 min", r.stdout) \
                and "never kills" in r.stdout, f"a three-hour hold of a one-minute kind was not flagged:\n{r.stdout}"
            (d / HOLDS_FILE).write_text("{not json", encoding="utf-8", newline="\n")
            r = inproc(repo, "status")
            assert r.returncode == 0 and "NO LONG-HOLD FLAGS" in r.stdout and "slot 1: HELD by Hung" in r.stdout, \
                f"a corrupt hold history hid the holders or went unsaid:\n{r.stdout}{r.stderr}"
            go.touch()
            assert hung.finish() == 0

        def withdrawn() -> None:
            # a queued waiter whose `abandon` turns true leaves the queue AT ONCE (its ticket gone, the slot
            # never taken, the queue behind it served), and one whose `abandon` stays false still waits for its slot.
            repo, _ = make_repo("withdrawn")
            go = root / "withdrawn.go"
            h = gate(repo, "H", hold(go))
            h.expect(r"^held pid=")
            slots, flag, told = GateSlots.for_repo(repo, 0.05), threading.Event(), []
            res: list[BaseException | Slot] = []

            def waiter(stop: Callable[[], bool]) -> None:
                try:
                    res.append(slots.acquire("Q", say=told.append, abandon=stop))
                except BaseException as e:  # noqa: BLE001 — the arm reads what ended the wait
                    res.append(e)

            t = threading.Thread(target=waiter, args=(flag.is_set,), daemon=True)
            t.start()
            deadline = time.monotonic() + 30
            while not any("waiting" in x for x in told) and time.monotonic() < deadline:
                time.sleep(0.02)
            assert len(slots.state().waiting) == 1, f"the waiter did not queue: {slots.state().waiting}"
            flag.set()
            t.join(30)
            assert not t.is_alive() and len(res) == 1 and isinstance(res[0], QueueAbandoned), f"the wait did not end: {res}"
            assert slots.state().waiting == [], f"the withdrawn ticket is still queued: {slots.state().waiting}"
            assert 0 in slots.state().held, "the holder lost its slot"
            late = gate(repo, "W", [py, "-c", "print('ran', flush=True)"])
            go.touch()
            assert h.finish() == 0 and late.finish() == 0, "the queue behind the withdrawn ticket was not served"

        def commit_admission() -> None:
            # a first ticket with a slot free WAITS while the admission refuses (the host's reading
            # injected, never the host exhausted), keeps no slot while it waits, says why, and takes the slot the moment
            # the admission opens; status says WAITS with the reason.
            repo, _ = make_repo("commit")
            slots, room, told = GateSlots.for_repo(repo, 0.05), [False], []
            slots.admission = lambda held: host_resources.Admission(room[0], f"planted: room {room[0]}, {len(held)} held")
            # a refused waiter never TAKES the slot, not even for an instant (taking it and giving it back
            # each poll let a reader see it held: this arm read `held={0: 'C'}` on a CI runner). Count the takes, never
            # sample the state, so the arm is exact and not a race.
            takes_refused: list[int] = []
            real_try_slot = slots._try_slot

            def counting_try_slot(label: str, cap: int):
                if not room[0]:
                    takes_refused.append(1)
                return real_try_slot(label, cap)
            slots._try_slot = counting_try_slot
            res: list[BaseException | Slot] = []

            def waiter() -> None:
                try:
                    res.append(slots.acquire("C", say=told.append))
                except BaseException as e:  # noqa: BLE001 — the arm reads what ended the wait
                    res.append(e)

            t = threading.Thread(target=waiter, daemon=True)
            t.start()
            _wait_until(lambda: any("waiting for COMMIT" in x for x in told), "the waiter says it waits for commit")
            st = slots.state()
            assert st.held == {} and len(st.waiting) == 1, f"a refused waiter kept a slot or left the queue: {st}"
            assert st.admission is not None and not st.admission.ok and "planted: room False" in st.admission.why, st
            out = io.StringIO()
            with contextlib.redirect_stdout(out):
                _print_pool(st)
            assert "commit admission WAITS" in out.getvalue() and "waits for commit with a slot free" in out.getvalue(), \
                out.getvalue()
            time.sleep(0.3)   # about six polls of 0.05 s, every one refused
            assert not takes_refused, f"a refused waiter took the slot {len(takes_refused)} time(s) while it waited"
            room[0] = True
            t.join(30)
            assert not t.is_alive() and len(res) == 1 and isinstance(res[0], Slot), f"the open admission did not admit: {res}"
            assert any("can hold one more gate now" in x for x in told), told
            res[0].release()

        def passer_explained() -> None:
            # a waiting gate whose "k ahead" count RISES says why (a fix ticket taken after its own is
            # served first), and the gate next in line says what it waits for.
            repo, _ = make_repo("passed")
            go, log = root / "passed.go", root / "passed.order"
            h = gate(repo, "H", hold(go))
            h.expect(r"^held pid=")
            w = gate(repo, "W", append(log, "W"))
            w.expect(r"gate-slot: waiting, 0 ahead \(ticket \d+, cap 1, implementer,")
            w.expect(r"gate-slot: next in line; all 1 slot\(s\) of the gate pool are held")
            late = gate(repo, "L", append(log, "L"), FIX)
            late.expect(r"gate-slot: waiting, 0 ahead \(ticket \d+, cap 1, fix,")
            w.expect(r"gate-slot: waiting, 1 ahead")
            m = w.expect(r"gate-slot: ticket (\d+) \(fix\) was taken after ticket (\d+) \(implementer\) and is served "
                         r"first: fix gates go ahead of implementer gates \(service order landing > fix > implementer; "
                         r"kb/Work PB3103, PB4888\)")
            assert int(m.group(1)) > int(m.group(2)), f"the passer is not numbered after the passed: {m.group(0)}"
            go.touch()
            for pr in (h, w, late):
                assert pr.finish() == 0, f"a gate exited non-zero; saw {pr.seen}"
            order = log.read_text().split()
            assert order == ["L", "W"], f"the fix gate was not served first: {order}"

        def heartbeat() -> None:
            # a gate whose place in the queue does not move still writes a line at every heartbeat. The
            # clock is the arm's own (100 s a reading, a beat every 300 s), so no wall-clock limit decides the count.
            repo, _ = make_repo("heartbeat")
            go = root / "heartbeat.go"
            h = gate(repo, "H", hold(go))
            h.expect(r"^held pid=")
            ticks = iter(range(0, 10**9, 100))
            slots = GateSlots(slot_dir(repo), 0.05, heartbeat=lambda: Heartbeat(300.0, lambda: float(next(ticks))))
            told: list[str] = []
            t = threading.Thread(target=lambda: slots.acquire("Q", say=told.append).release(), daemon=True)
            t.start()
            deadline = time.monotonic() + 60   # a guard against a hung arm; the count below is what the arm asserts
            while sum("still waiting" in x for x in told) < 3 and time.monotonic() < deadline:
                time.sleep(0.02)
            beats = [x for x in told if "still waiting" in x]
            assert len(beats) >= 3 and all("ticket" in x and "in the queue" in x for x in beats), \
                f"a queued gate whose place never moved wrote no heartbeat: {told}"
            assert sum("gate-slot: waiting," in x for x in told) == 1, f"the heartbeat repeated the place-moved line: {told}"
            go.touch()
            t.join(60)
            assert not t.is_alive() and h.finish() == 0, "the queue was not served after the heartbeat arm"

        def child_budget() -> None:
            # the host-wide child budget is a counting semaphore. Cap 2: two holders (threads of THIS process
            # included: POSIX locks do not exclude them, the in-process claim does), a third waits and takes the first slot
            # released; a wait is written to the ledger the supervisor named; a holder in ANOTHER process counts; a killed one
            # frees its slot.
            d = root / "child-budget"
            pool = ChildSlots(d, cap=2, poll_s=0.01)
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
            os.environ.pop(CHILD_DIR_ENV, None)
            holder = subprocess.Popen([py, me, "child-run", "--label", "other-process", "--",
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

        print(f"capacity.py --self-test ({'Windows Job object' if IS_WINDOWS else 'Linux flock'} arm)")
        arm("FIFO order: a later waiter never overtakes a live earlier ticket, a re-gate queues last", fifo)
        arm("the exclusive stage's widen gives its slot back while it waits, holds every slot, then narrows to one",
            widen_all)
        arm("a killed holder releases its slot", killed_holder)
        arm("a dead waiter leaves the queue", dead_waiter)
        arm("an orphaned tree is killed (Windows) or keeps its slot until it exits (Linux)", orphaned_tree)
        arm("the common dir is read from the checkout's pointer files, a Windows drive path as the WSL mount on Linux (kb/Work PB6845)", pointer_files)
        arm("the slots are shared across worktrees", across_worktrees)
        arm("one shared cap: a raise from another worktree reaches the queued gates at once, no head-of-line block",
            shared_cap)
        arm("an expired setting is the default again; a malformed file stops the gate; bad values are refused",
            expiry_and_refusals)
        arm("status shows every held slot, one above the cap in force included", status_every_slot)
        arm("the coded default, with no setting: cap 2 (two gates at once, a third queues), and no scope or light pool",
            coded_defaults)
        arm("clear returns the cap to its coded default, and repairs a malformed file", clear_settings)
        arm("gate classes in service order: landing, then fix, then implementer tickets, FIFO within each class",
            class_order)
        arm("a hold far past the median of its kind's recorded holds is flagged by status, never killed", long_holds)
        arm("a queued waiter whose abandon turns true withdraws its ticket at once and never takes the slot (kb/Work PB5322)",
            withdrawn)
        arm("a first ticket with a slot free waits for COMMIT while the admission refuses, then takes it (kb/Work PB5697)", commit_admission)
        arm("a waiting gate says why a later ticket is served first (fix before implementer) and what the gate next in line waits for", passer_explained)
        arm("a queued gate whose place does not move still writes a heartbeat line at every interval (kb/Work PB5097)", heartbeat)
        arm("the host-wide child budget: threads and processes hold at most the cap, waits are ledgered, a killed holder frees its slot (kb/Work PB6807)", child_budget)
    finally:
        alive.unlink(missing_ok=True)
        for pr in procs:
            pr.kill()
        remove_tree(root)

    if failures:
        print(f"capacity.py --self-test: RED — {len(failures)} arm(s) failed")
        return 1
    print("capacity.py --self-test: ALL GREEN — 19 arms")
    return 0


def main(argv: list[str]) -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--self-test", action="store_true", help="run every arm of DESIGN-test-build-ci.md §3.14.6")
    sub = ap.add_subparsers(dest="action")
    for name in ("run", "child-run", "status", *(f"set-{n}" for n in SETTING_NAMES), "clear"):
        p = sub.add_parser(name)
        p.add_argument("--repo", type=Path, default=REPO, help="a checkout of the repository (default: this one)")
        if name in ("run", "child-run"):
            p.add_argument("--label", help="who is waiting, as `status` shows it (default: the command)")
            p.add_argument("--poll", type=float, default=DEFAULT_POLL_S, help=argparse.SUPPRESS)
            p.add_argument("command", nargs=argparse.REMAINDER)
        elif name == "clear":
            p.add_argument("names", nargs="*", metavar="SETTING",
                           help=f"any of {', '.join(SETTING_NAMES)}; none named: all. Its coded default "
                                f"(cap {DEFAULT_SLOTS}) is in force at once")
        elif name.startswith("set-"):
            pool = SETTING_NAMES[name.removeprefix("set-")][0]
            p.add_argument("value", type=int, metavar="N",
                           help=f"at most N slots of the {pool.name} pool held at once "
                                f"(the default is {pool.default_cap})")
            p.add_argument("--until", help="an ISO time with its UTC offset, after which the coded default is in "
                                           "force again")
            p.add_argument("--why", help="the reason, as `status` shows it")
            p.add_argument("--by", help="who set it (default: user@host)")
    args = ap.parse_args(argv)
    if args.self_test:
        return self_test()
    try:
        if args.action == "run":
            return _cmd_run(args)
        if args.action == "child-run":
            return _cmd_child_run(args)
        if args.action == "status":
            return _cmd_status(args)
        if (args.action or "").startswith("set-"):
            return _cmd_set(args, args.action.removeprefix("set-"), args.value)
        if args.action == "clear":
            return _cmd_clear(args)
    except ValueError as e:  # malformed settings or a refused value: nothing starts or changes, and it says why
        print(f"capacity.py: {e}", file=sys.stderr)
        return 2
    ap.print_help()
    return 2


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main(sys.argv[1:]))
