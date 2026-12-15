#!/usr/bin/env python3
"""worktree_lease.py — THE ONE LOCK ON A LINKED WORKTREE, THE PIPELINE'S LEASE: who works in it now
(docs/rearchitecture/DESIGN-pipeline.md 5.5; DESIGN-landing-pipeline.md section 9.1). The pipeline's `lease` step:
it owns duty L36, one lease per worktree (scripts/pipeline/duties.json).

    python scripts/pipeline/worktree_lease.py show <worktree>                  # the lock, its kind and whether it is alive
    python scripts/pipeline/worktree_lease.py take <worktree> --why "<words>"  # a hand lease; prints its id (journaled as hand)
    python scripts/pipeline/worktree_lease.py take <worktree> --kind implementer --holder <branch> --why "<wave group>"
    python scripts/pipeline/worktree_lease.py release <worktree> --id <lease id>

THE HOLDERS (HOLDER_KINDS). Every layer of a worktree's lock is one holder of four kinds, and this module is the one
reader and writer of each: a STAGE's lease (KINDS: a job, an implementer, a train, a gate, a landing, a probe; and a
hand lease, an operator's take by the command), written and given back here; an AGENT's harness lock (`HarnessLock`:
Claude Code's `isolation: worktree` lock, `claude agent <agent id> (pid N)`), written by the harness and read here; the
OPERATOR'S HOLD (`Hold`, a reason that begins `HELD`), written by the operator and read here; and a HAND lock, any other
reason, honoured and never taken over. Every other lock file of the tools is no worktree's owner (a gate run's lock, a
coordination file's mutex, git's own `index.lock`): the drift test (scripts/selftests/pipeline/worktree_lease/
test_drift.py) refuses a new worktree lock written anywhere else.

STORAGE. git's own worktree lock, `<git dir>/worktrees/<name>/locked`, whose text is the lock's reason. A lease's reason
is `lease ` and percent-encoded `key=value` fields (`Lease.reason`): its id, the holder's kind (KINDS) and id, the
host's boot time, when it was taken, why, its heartbeat, and the reason it nests over (`under`). `git worktree list`,
`git worktree remove`, the survey's IN FLIGHT rule (prune_worktrees.lifecycle) and an operator's `HELD` hold all read
that one file, so the lease needs no second store. It lives in the worktree, never in a process's environment: the
implementers of one wave are subagents of one session and share its environment and its pid.

EXCLUSION IS AT THE TAKE (`take`). An absent lock is created with an atomic exclusive create. A live lease of another
holder refuses (`LeaseHeld`, naming the holder) unless the taker PRESENTS its id (`--lease`, or WISEOWL_COBOL_LEASE in
the environment of a process tree the holder started); a presented lease, and any lock a gate, a landing or a probe
finds that is not a lease (an agent harness's `(pid N)` lock, a `HELD` hold, a hand lock), is NESTED: the new lease
records the old reason in `under` and `release` writes it back. A stale lease (`alive` false: its heartbeat is stale or
it was taken under another boot) and a dead agent's harness lock are taken over: the old file is renamed aside first, an
atomic step only one taker wins (the taker checks that what it moved is what it read), and a `lease-stolen` event is
journaled, naming every stale layer it took over. Stale layers nested over a live lock (a gate killed under a train's
lease or an operator's hold) are no holder: they are set aside, the lock reverts to that live lock, and the take reads
it. A starter of work (job, implementer, train, hand) never nests over a live lock that is not a lease: that is another
agent or an operator's hold, with one exception, the taker's OWN harness lock (`own_harness_lock`): an agent the harness
gave a worktree of its own (Claude Code's `isolation: worktree`, which locks it `claude agent <agent id> (pid N)`) takes
its lease over that lock, nested in `under` so `release` writes it back. The lock is the taker's own only when it is
live (below), it names the worktree it locks (the harness names the worktree after its agent), its pid is the taker's
session's (`CLAUDE_PID`, which the harness sets in every process of its session: SESSION_PID_ENV), and the taker works
inside that worktree (the harness starts each agent's shell in the agent's own worktree): every subagent of one session
shares the session's pid, so a sibling subagent, working in its own worktree, is refused over a worktree it does not
own. No process ancestry is read. A worktree its holder creates is created BORN LEASED (`mint`, then `born`: the
arguments of `git worktree add` that lock it with the lease's reason), with no moment unlocked.

AN AGENT'S HARNESS LOCK IS READ BY ITS OWN RECORD (`HarnessLock`). The harness records the agent's id and its session's
pid, and nothing else: no session id, no start time (measured, kb/Work PB7203's leases addendum). Its writer's start is
bounded by when the lock was written: the lock file's modification time while the harness lock is the top layer, the
`taken` of the lease nested over it once one is (the harness lock stood before that take), and `release` writes the
harness lock back with that time, never the release's. The lock is live while its pid is a running claude process that
started no later than that bound (coord.lock_held's rule); a process that started after the lock was written holds a
REUSED pid, and the lock is a dead agent's, taken over like a stale lease.

THE LIVE HOLDER (`live_holder`). Who holds a worktree is its lock read down through the stale layers nested over it to the
first live one: a gate killed over an implementer's lease leaves a stale top layer, and the implementer still holds the
worktree. The take, the survey's IN FLIGHT rule, the dispatch and commit guards, the close's lock reading
(jobs.lock_holder), the stamp's reading of a refused take and `show` all read it there; no reader classifies the top
layer alone. Every reading below the top walks the lock's one stack (`layers`): the live holder, a holder's own lease
wherever it stands (`own`, `surrender`, `beat`, train.unlease_own) and an operator's hold at its bottom
(jobs.operator_hold, prune_worktrees.hold_lines).

A HOLDER THAT OUTLIVES ITS PROCESSES (the train lane: its state is its journal, DESIGN-landing-pipeline.md section 7.3;
a job, whose runner the lane starts again after it died, jobs.take_lease) re-reads its lease after a crash by its kind
and holder (`own`): its own live lease is resumed wherever it stands in the lock (on top, or under the gate or probe it
started, which presented it), anything else is taken as above. It gives its lease back wherever the lease stands
(`surrender`): on top, or under stale layers, which are set aside; under a live nested holder (its own gate or probe
still running) the lease is left for that holder to write back.

ALIVE (`alive`). A lease taken under another boot is stale (a host restart frees every lease). Its heartbeat says the
rest: `pid` (a gate's, a landing's or a probe's own process, coord.lock_held: a reused pid is not its writer),
`files` (a job's runner touches its file each poll; an implementer's worktree index and HEAD log move as it works)
fresh within `quiet_s`, the take itself counting as their newest write, or `none` (a hand lease, and a train's: alive
until released or the host restarts).

A SELF-TEST WRITES ONLY SCRATCH LOCKS (`SCRATCH_ONLY_ENV`). A self-test's fixture may name a real worktree (a
recorded incident's path), and the lane code it drives would take, replace or release that worktree's real lock. The
self-tests' runner sets SCRATCH_ONLY_ENV in every self-test it runs (self_tests.Runner.run_one), and a case file run by
itself sets it too (selftest_cases.run); in a process that carries it each write of a lock (`_create`, `_replace`,
`_set_aside`, `release`, `born`, `unlock_for_removal`) outside the temporary directory, the self-test's scratch,
raises ScratchOnly: the test is RED, the real lock untouched.

The commit guard (scripts/hooks/lease_commit_guard.py, git's `pre-commit` and `pre-merge-commit` hooks) refuses a commit
in a worktree whose live holder is a gate's, a landing's or a probe's lease unless the committer presents its id; the
dispatch guard (scripts/hooks/dispatch_guard.py) refuses an Agent call whose prompt names a worktree whose live holder is
a lease the prompt does not present.
"""
from __future__ import annotations

import argparse
import dataclasses
import datetime as dt
import json
import os
import pathlib
import re
import secrets
import sys
import tempfile
import time
import urllib.parse
from typing import Any, Callable

REPO = pathlib.Path(__file__).resolve().parents[2]
sys.path.insert(0, str(REPO / "scripts" / "orchestrator"))
sys.path.insert(0, str(REPO / "scripts"))
import coord  # noqa: E402  (the coordination directory, the live-process probe, lock_held)
from detached import open_shared_text  # noqa: E402  (THE one opener of a file several processes append to)
from standard_streams import ensure_utf8  # noqa: E402

#: A lease's reason begins with this word; every other reason in a `locked` file is not a lease (`lock_kind`).
PREFIX = "lease "
#: The characters a lease's field values keep unencoded (Lease.reason): none that git's porcelain quotes.
REASON_SAFE = "-._~:/@,+()"
#: The holders of a lease: a lane's or the decide unit's job, an implementer's dispatch, the train lane, a gate run, a
#: landing, a probe run (scripts/probe.py), and an operator by hand.
KINDS = ("job", "implementer", "train", "gate", "land", "probe", "hand")
#: The holders that run INSIDE another holder's work: they nest over a presented lease or a lock that is not a lease.
NESTING = ("gate", "land", "probe")
#: The holders during whose run no other process commits in the worktree (the commit guard): a commit mid-gate moves
#: the tree the gate measures (TreeMoved), one mid-landing races its merge, and one mid-probe moves the merge it builds.
NO_COMMIT = ("gate", "land", "probe")
#: The environment variable through which a holder's own process tree presents its lease's id (a gate under a job's
#: lease, the landing's own merge commit under its land lease).
PRESENT_ENV = "WISEOWL_COBOL_LEASE"
#: Set in a self-test's process (self_tests.Runner.run_one, selftest_cases.run): every lock this module writes must lie
#: in the temporary directory, where a self-test's scratch repositories live (module doc, A SELF-TEST WRITES ONLY
#: SCRATCH LOCKS).
SCRATCH_ONLY_ENV = "WISEOWL_COBOL_SCRATCH_LOCKS_ONLY"
#: Two readings of one boot time differ by the clock's drift and rounding; a gap past this is another boot.
BOOT_SLACK_S = 120
#: How long an implementer's worktree may sit with no index or HEAD write before its lease is stale. An implementer
#: blocks up to ten minutes on one build or test run and reads between them; an hour and a half of silence is no work.
IMPLEMENTER_QUIET_S = 90 * 60
#: How long a job's heartbeat file may go untouched (its runner touches it every poll, seconds apart).
JOB_QUIET_S = 15 * 60
#: The journal of the lease events a lane-health reader counts (`lease-stolen`, a `hand` take), and the shared journal
#: of hand events (DESIGN-landing-pipeline.md section 10), both under the coordination directory.
LEASE_JOURNAL = ("landing", "leases.jsonl")
HAND_JOURNAL = ("landing", "hand.jsonl")
#: An agent harness's lock names its session's process (`claude agent <id> (pid N)`).
LOCK_PID = re.compile(r"\(pid (\d+)\)")
#: The whole of an agent harness's lock: the agent's id, which names the worktree the harness made for it, and its
#: session's pid (`own_harness_lock`).
HARNESS_LOCK = re.compile(r"^claude agent (\S+) \(pid (\d+)\)$")
#: The variable the agent harness sets in every process of its session: the session's own process id, the pid its
#: harness locks name (`own_harness_lock`).
SESSION_PID_ENV = "CLAUDE_PID"
#: AN OPERATOR'S HOLD: a lock reason that begins `HELD` (`HELD by <setter> <YYYY-MM-DD>: <why>`, or the older
#: `HELD: <why>, <setter> <YYYY-MM-DD>`). It freezes the worktree on someone's order: no starter takes it, and the
#: survey names it as a hold with its reason, setter and age; session_probe.py asks the owner about every hold past its
#: re-ask date (`re-ask <YYYY-MM-DD>` in the reason; else HOLD_REASK_DAYS after the date it was set; a hold with no date
#: is due at once). `hold_of` is its one reader.
HOLD = re.compile(r"^HELD\b")
HOLD_DATE = re.compile(r"\b(\d{4}-\d{2}-\d{2})\b")
HOLD_REASK = re.compile(r"\bre-ask (\d{4}-\d{2}-\d{2})\b", re.I)
HOLD_SETTER = re.compile(r"^HELD by (.+?) \d{4}-\d{2}-\d{2}|,\s*([^,:]+?) \d{4}-\d{2}-\d{2}")
HOLD_REASK_DAYS = 7
#: THE HOLDERS OF A WORKTREE (module doc, THE HOLDERS): each kind, who writes its layer, and its reader here.
HOLDER_KINDS = {
    "stage": "a lease of KINDS, written and given back by this module (`take`, `own`, `born`, `release`, `surrender`, "
             "`unlock_for_removal`)",
    "agent": "an agent harness's lock, written by the harness, read by its own record (`HarnessLock`)",
    "hold": "the operator's hold, written by the operator, read by `hold_of`",
    "hand": "any other reason, placed by hand: honoured, never taken over",
}
#: The kinds of worktree lock (`lock_kind`): a hold, a live agent harness's lock (its pid a live claude process that
#: started before the lock was written), a dead one's (its pid gone or reused: no owner), one placed by hand with no pid
#: and no HELD prefix (honoured as live), a live lease and a stale lease.
LOCK_KINDS = ("hold", "agent", "dead agent", "hand", "lease", "stale lease")
#: The lock kinds a new holder may take over without being handed anything.
TAKEN_OVER = ("dead agent", "stale lease")


class LeaseHeld(Exception):
    """A live lock another holder owns: nothing may start in the worktree. Its text names the holder."""


class ScratchOnly(Exception):
    """A self-test's process would write a lock outside the temporary directory: a real worktree's (`SCRATCH_ONLY_ENV`)."""


class NotLinked(Exception):
    """The path is no linked worktree (the main checkout, a plain directory): git keeps no worktree lock for it."""


@dataclasses.dataclass(frozen=True)
class Lease:
    id: str
    kind: str
    holder: str
    boot: int | None
    taken: str
    why: str
    heartbeat: dict[str, Any]
    under: str | None = None

    def reason(self) -> str:
        """`lease ` and `key=value` fields, each value percent-encoded: a reason holding a double quote or a backslash
        is C-quoted by `git worktree list --porcelain`, which every porcelain reader would then have to undo."""
        fields = dataclasses.asdict(self)
        fields["heartbeat"] = json.dumps(self.heartbeat, separators=(",", ":"), sort_keys=True)
        return PREFIX + " ".join(f"{k}={urllib.parse.quote(str(v), safe=REASON_SAFE)}"
                                 for k, v in fields.items() if v is not None)

    @staticmethod
    def parse(reason: str | None) -> "Lease | None":
        """The lease a lock reason states, or None when the reason is no lease (or a malformed one, which `lock_kind`
        then reads as a hand lock: honoured, never taken over)."""
        if not reason or not reason.startswith(PREFIX):
            return None
        try:
            d = dict(f.split("=", 1) for f in reason[len(PREFIX):].split())
            d = {k: urllib.parse.unquote(v) for k, v in d.items()}
            return Lease(d["id"], d["kind"], d["holder"], int(d["boot"]) if d.get("boot") else None, d["taken"],
                         d.get("why", ""), dict(json.loads(d.get("heartbeat") or "{}")), d.get("under"))
        except (ValueError, KeyError, TypeError):
            return None

    def describe(self) -> str:
        return f"a {self.kind} lease {self.id} held by {self.holder} since {self.taken} ({self.why})"

    def taken_at(self) -> dt.datetime | None:
        """When the lease was taken, or None when its `taken` does not parse as a zoned time."""
        try:
            at = dt.datetime.fromisoformat(self.taken)
        except ValueError:
            return None
        return at if at.tzinfo is not None else None


@dataclasses.dataclass(frozen=True)
class HarnessLock:
    """AN AGENT'S HARNESS LOCK (module doc): what the harness records, the agent's id (None when the reason names a pid
    but not in the harness's exact form) and its session's pid."""
    agent: str | None
    pid: int

    @staticmethod
    def parse(reason: str | None) -> "HarnessLock | None":
        """The harness lock a reason states: any reason that names `(pid N)` and is neither a lease nor a hold."""
        if not reason or Lease.parse(reason) is not None or HOLD.match(reason):
            return None
        if (m := HARNESS_LOCK.match(reason)) is not None:
            return HarnessLock(m.group(1), int(m.group(2)))
        m = LOCK_PID.search(reason)
        return HarnessLock(None, int(m.group(1))) if m else None

    def alive(self, written: dt.datetime | None, alive_pid: Callable[[int], str | None] = coord.process_name,
              started: Callable[[int], dt.datetime | None] = coord.process_start_time) -> bool:
        """Is the agent at work: its pid a running claude process that started no later than `written`, the bound of
        when the lock was written (module doc, AN AGENT'S HARNESS LOCK IS READ BY ITS OWN RECORD)? A start time or a
        bound that cannot be read cannot disprove a live claude pid."""
        name = alive_pid(self.pid)
        if not name or "claude" not in name.lower():
            return False
        if written is None or (since := started(self.pid)) is None:
            return True
        return since <= written + coord.LOCK_START_SLACK


@dataclasses.dataclass(frozen=True)
class Hold:
    """An operator's hold (HOLD): the lock's whole reason, who set it, the day it was set and the day the owner is asked
    again (None: no date at all, so it is due now)."""
    reason: str
    setter: str
    set_on: dt.date | None
    reask_on: dt.date | None

    def due(self, today: dt.date) -> bool:
        return self.reask_on is None or today >= self.reask_on

    def describe(self, today: dt.date) -> str:
        age = f"{(today - self.set_on).days} days ago" if self.set_on else "on no recorded day"
        when = f"re-ask {self.reask_on}" if self.reask_on else "no re-ask date"
        return f"HELD by {self.setter}, set {age}, {when}: {self.reason}"


def hold_of(reason: str | None) -> Hold | None:
    """THE READER OF AN OPERATOR'S HOLD: the hold a lock reason states, or None when it is no hold (HOLD)."""
    if reason is None or not HOLD.match(reason):
        return None
    m = HOLD_SETTER.search(reason)
    setter = (m.group(1) or m.group(2)).strip() if m else "an unnamed setter"
    d = HOLD_DATE.search(reason)
    set_on = dt.date.fromisoformat(d.group(1)) if d else None
    r = HOLD_REASK.search(reason)
    reask = (dt.date.fromisoformat(r.group(1)) if r else
             set_on + dt.timedelta(days=HOLD_REASK_DAYS) if set_on else None)
    return Hold(reason, setter, set_on, reask)


def boot_time() -> int | None:
    """When this host last started (seconds since the epoch), or None when it cannot be read."""
    if os.name == "nt":
        import ctypes  # noqa: PLC0415
        k32 = ctypes.WinDLL("kernel32")
        k32.GetTickCount64.restype = ctypes.c_ulonglong
        return int(time.time() - k32.GetTickCount64() / 1000)
    try:
        return next(int(line.split()[1]) for line in pathlib.Path("/proc/stat").read_text().splitlines()
                    if line.startswith("btime "))
    except (OSError, StopIteration, ValueError, IndexError):
        return None


def git_dir(worktree: str | pathlib.Path) -> pathlib.Path:
    """A linked worktree's own git directory (`<common dir>/worktrees/<name>`), read from its `.git` file; NotLinked for
    anything else."""
    dot = pathlib.Path(worktree) / ".git"
    try:
        text = dot.read_text(encoding="utf-8").strip()
    except (OSError, UnicodeDecodeError):
        raise NotLinked(f"{worktree} is not a linked worktree (no .git file)") from None
    if not text.startswith("gitdir:"):
        raise NotLinked(f"{worktree} is not a linked worktree ({dot} names no gitdir)")
    gd = pathlib.Path(text[len("gitdir:"):].strip())
    gd = gd if gd.is_absolute() else (pathlib.Path(worktree) / gd).resolve()
    if gd.parent.name != "worktrees":
        raise NotLinked(f"{worktree} is not a linked worktree (its git dir {gd} is no worktrees/<name>)")
    return gd


def lock_path(worktree: str | pathlib.Path) -> pathlib.Path:
    return git_dir(worktree) / "locked"


def read_reason(worktree: str | pathlib.Path) -> str | None:
    """The lock's reason ('' when locked with none), or None when the worktree is not locked."""
    return read_lock(worktree)[0]


def read_lock(worktree: str | pathlib.Path) -> tuple[str | None, dt.datetime | None]:
    """The lock's reason (`read_reason`) and when its file was last written (UTC; None when not locked): the bound of
    the top layer's writer's start (module doc, AN AGENT'S HARNESS LOCK IS READ BY ITS OWN RECORD)."""
    path = lock_path(worktree)
    try:
        reason = path.read_text(encoding="utf-8").strip()
        written = dt.datetime.fromtimestamp(path.stat().st_mtime, dt.timezone.utc)
    except FileNotFoundError:
        return None, None
    return reason, written


def alive(lease: Lease, *, boot: int | None = None, now: float | None = None,
          held: Callable[[dict], bool] = coord.lock_held) -> bool:
    """Is the lease's holder still at work (module doc, ALIVE)?"""
    boot = boot_time() if boot is None else boot
    if lease.boot is not None and boot is not None and abs(int(lease.boot) - boot) > BOOT_SLACK_S:
        return False
    hb = lease.heartbeat
    if "pid" in hb:
        return held({"pid": hb["pid"], "started_at": hb.get("started_at")})
    if "files" in hb:
        now = time.time() if now is None else now
        quiet = float(hb.get("quiet_s", JOB_QUIET_S))
        # the take itself is a sign of life: a heartbeat file older than the take (a job's, left by its earlier start;
        # an implementer's index, untouched for hours) does not make a lease stale the moment it is taken
        newest = max([dt.datetime.fromisoformat(lease.taken).timestamp(),
                      *(p.stat().st_mtime for p in map(pathlib.Path, hb["files"]) if p.exists())])
        return now - newest <= quiet
    return True


def lock_kind(reason: str | None, alive_pid: Callable[[int], str | None] = coord.process_name, *,
              lease_alive: Callable[[Lease], bool] = alive, written: dt.datetime | None = None,
              started: Callable[[int], dt.datetime | None] = coord.process_start_time) -> str | None:
    """THE classification of one layer of a worktree lock (LOCK_KINDS; None: not locked). A lease is live or stale
    (`alive`); a HELD reason is a hold whatever else it names; a harness lock is live by its own record
    (`HarnessLock.alive`: its pid a running claude process that started no later than `written`, the bound of when the
    layer was written), else it is a dead agent's; any other reason was placed by hand. Who holds the worktree is the
    first live layer (`live_holder`), never the top layer's kind alone."""
    if reason is None:
        return None
    if (lease := Lease.parse(reason)) is not None:
        return "lease" if lease_alive(lease) else "stale lease"
    if HOLD.match(reason):
        return "hold"
    if (harness := HarnessLock.parse(reason)) is None:
        return "hand"
    return "agent" if harness.alive(written, alive_pid, started) else "dead agent"


def layers(reason: str | None) -> list[str]:
    """THE STACK of a worktree lock: its reason and each reason nested under it, top first. A lease's `under` is the
    layer beneath it; a reason that is no lease (a hold, an agent harness's lock, a hand lock) nests over nothing and is
    the bottom. Every reading of a lock below its top layer walks it here."""
    out: list[str] = []
    while reason is not None:
        out.append(reason)
        lease = Lease.parse(reason)
        reason = lease.under if lease else None
    return out


def leases(reason: str | None) -> list[Lease]:
    """The leases of a lock's stack (`layers`), top first: every layer but a bottom that is no lease."""
    return [lease for r in layers(reason) if (lease := Lease.parse(r)) is not None]


@dataclasses.dataclass(frozen=True)
class Holder:
    """A worktree lock read through its stale layers (`live_holder`): the live layer's reason and kind (LOCK_KINDS less
    TAKEN_OVER), both None when no layer is live (no lock, or every layer stale), and the stale layers over it, top
    first."""
    reason: str | None
    kind: str | None
    stale: tuple[str, ...] = ()

    @property
    def lease(self) -> Lease | None:
        """The live lease that holds the worktree, or None when its live holder is no lease or nothing holds it."""
        return Lease.parse(self.reason)


def live_holder(reason: str | None, alive_pid: Callable[[int], str | None] = coord.process_name, *,
                lease_alive: Callable[[Lease], bool] = alive, written: dt.datetime | None = None,
                started: Callable[[int], dt.datetime | None] = coord.process_start_time) -> Holder:
    """THE LIVE HOLDER of a worktree lock (module doc): its stack (`layers`) read down through each stale layer
    (`lock_kind`: a stale lease, a dead agent's lock) to the first live one. A lock whose every layer is stale holds
    nothing. `written` bounds when the top layer was written (`read_lock`); a layer under a lease was written no later
    than that lease was taken."""
    stale: list[str] = []
    for layer in layers(reason):
        kind = lock_kind(layer, alive_pid, lease_alive=lease_alive, written=written, started=started)
        if kind not in TAKEN_OVER:
            return Holder(layer, kind, tuple(stale))
        stale.append(layer)
        written = lease.taken_at() if (lease := Lease.parse(layer)) is not None else None
    return Holder(None, None, tuple(stale))


def worktree_holder(worktree: str | pathlib.Path, alive_pid: Callable[[int], str | None] = coord.process_name, *,
           lease_alive: Callable[[Lease], bool] = alive,
           started: Callable[[int], dt.datetime | None] = coord.process_start_time) -> Holder:
    """THE LIVE HOLDER of a worktree, read from its lock file (`read_lock`, `live_holder`); NotLinked for a path that is
    no linked worktree."""
    reason, written = read_lock(worktree)
    return live_holder(reason, alive_pid, lease_alive=lease_alive, written=written, started=started)


def _inside(path: str | pathlib.Path, root: str | pathlib.Path) -> bool:
    """Does `path` lie in `root` or under it, each read through its links (a temporary directory may be reached by an
    alias) and case-folded where the file system folds case?"""
    p, r = (os.path.normcase(os.path.realpath(x)) for x in (path, root))
    return p == r or p.startswith(r.rstrip(os.sep) + os.sep)


def own_harness_lock(worktree: str | pathlib.Path, reason: str | None, *, session_pid: int | None = None,
                     cwd: str | pathlib.Path | None = None) -> bool:
    """Is `reason` the harness lock of the agent this process works as (module doc, EXCLUSION IS AT THE TAKE)? All three:
    the lock names the worktree it locks (its agent id is the worktree's git directory name), its pid is this process's
    session's (`session_pid`, default SESSION_PID_ENV in the environment), and this process works inside the worktree
    (`cwd`). The pid alone is not the agent's: every subagent of a session carries the session's pid. Whether the lock is
    live is the take's question, asked first (`lock_kind`)."""
    harness = HarnessLock.parse(reason)
    if harness is None or harness.agent is None or harness.agent != git_dir(worktree).name:
        return False
    if session_pid is None:
        try:
            session_pid = int(os.environ.get(SESSION_PID_ENV, ""))
        except ValueError:
            return False
    return harness.pid == session_pid and _inside(os.getcwd() if cwd is None else cwd, worktree)


def presented(explicit: str | None = None) -> str | None:
    """The lease id this process presents: the one it was handed (`--lease`), else its environment's."""
    return explicit or os.environ.get(PRESENT_ENV) or None


def journal(event: str, worktree: str | pathlib.Path, *, coord_dir: pathlib.Path | None = None,
            hand: bool = False, **fields: Any) -> None:
    """Append one lease event to the lease journal (and a hand take to the hand journal too); a journal that cannot be
    written is said on stderr and never stops the take it records."""
    rec = {"at": dt.datetime.now(dt.timezone.utc).isoformat(timespec="seconds"), "event": event,
           "worktree": str(worktree), **fields}
    try:
        cdir = coord_dir or coord.coord_dir()
        for rel in [LEASE_JOURNAL, *([HAND_JOURNAL] if hand else [])]:
            p = cdir.joinpath(*rel)
            p.parent.mkdir(parents=True, exist_ok=True)
            with open_shared_text(p) as f:
                f.write(json.dumps(rec, ensure_ascii=False) + "\n")
    except (OSError, SystemExit) as e:
        print(f"worktree_lease: the {event} event of {worktree} was not journaled ({e})", file=sys.stderr)


def _writable(path: pathlib.Path) -> None:
    """ScratchOnly when this process is a self-test's (`SCRATCH_ONLY_ENV`) and `path` lies outside the temporary
    directory: the lock is a real worktree's."""
    if os.environ.get(SCRATCH_ONLY_ENV) and not _inside(path, tempfile.gettempdir()):
        raise ScratchOnly(f"a self-test would write the lock {path}, outside the temporary directory "
                          f"{tempfile.gettempdir()}: a fixture names a real worktree; plant its own in scratch")


def _create(path: pathlib.Path, text: str) -> bool:
    """Create the lock file only when it is absent (an atomic exclusive create); False when another holder has one."""
    _writable(path)
    try:
        fd = os.open(path, os.O_CREAT | os.O_EXCL | os.O_WRONLY, 0o644)
    except FileExistsError:
        return False
    with os.fdopen(fd, "w", encoding="utf-8", newline="\n") as f:
        f.write(text + "\n")
    return True


def _replace(path: pathlib.Path, text: str) -> None:
    _writable(path)
    tmp = path.with_name(f"locked.{os.getpid()}.{secrets.token_hex(4)}.tmp")
    tmp.write_text(text + "\n", encoding="utf-8", newline="\n")
    os.replace(tmp, path)


def _write_back(path: pathlib.Path, reason: str, written: dt.datetime | None) -> None:
    """Write a layer that was nested under a lease back as the whole lock, with the bound of when it was first written
    (the `taken` of the lease that nested over it; never later than now) as the file's time, so a harness lock written
    back keeps its own record (module doc, AN AGENT'S HARNESS LOCK IS READ BY ITS OWN RECORD)."""
    _replace(path, reason)
    if written is not None:
        at = min(written.timestamp(), time.time())
        os.utime(path, (at, at))


def _set_aside(path: pathlib.Path, expected: str) -> bool:
    """Move the lock whose reason was read as `expected` out of the way; only one of two takers racing for it wins the
    rename, and a lock that changed between the read and the rename (another taker's new lease) is put back: False."""
    _writable(path)
    aside = path.with_name(f"locked.stale.{os.getpid()}.{secrets.token_hex(4)}")
    try:
        os.rename(path, aside)
    except FileNotFoundError:
        return False
    moved = aside.read_text(encoding="utf-8").strip()
    if moved != expected and _create(path, moved):
        at = aside.stat().st_mtime   # the lock put back keeps its own time: its writer's start is bounded by it
        os.utime(path, (at, at))
    aside.unlink(missing_ok=True)
    return moved == expected


def mint(kind: str, holder: str, why: str, heartbeat: dict[str, Any] | None = None) -> Lease:
    """A new lease of `holder`, in no lock yet: what `take` writes, and the reason a holder that creates its worktree
    gives git (`born`), so the worktree is born leased."""
    if kind not in KINDS:
        raise ValueError(f"lease kind {kind!r} is not one of {KINDS}")
    return Lease(f"L-{secrets.token_hex(6)}", kind, holder, boot_time(),
                 dt.datetime.now(dt.timezone.utc).isoformat(timespec="seconds"), why, dict(heartbeat or {}), None)


def born(lease: Lease, worktree: str | pathlib.Path) -> tuple[str, ...]:
    """The arguments of `git worktree add` that create `worktree` BORN LEASED to `lease` (module doc): locked with its
    reason from the start, no moment unlocked. ScratchOnly in a self-test's process for a worktree outside its scratch."""
    _writable(pathlib.Path(worktree))
    return ("--lock", "--reason", lease.reason())


def take(worktree: str | pathlib.Path, kind: str, holder: str, why: str, heartbeat: dict[str, Any] | None = None, *,
         present: str | None = None, coord_dir: pathlib.Path | None = None,
         alive_pid: Callable[[int], str | None] = coord.process_name,
         lease_alive: Callable[[Lease], bool] = alive,
         started: Callable[[int], dt.datetime | None] = coord.process_start_time,
         session_pid: int | None = None, cwd: str | pathlib.Path | None = None) -> Lease:
    """Take the worktree's lease for `holder` (module doc, EXCLUSION IS AT THE TAKE): the new Lease, or LeaseHeld naming
    the live holder, or NotLinked. `present` is the id of a lease the taker runs under (`presented`); `session_pid` and
    `cwd` are the taker's session's process and its working directory, read for its own harness lock
    (`own_harness_lock`); `alive_pid` and `started` read a harness lock's process (`HarnessLock.alive`)."""
    minted = mint(kind, holder, why, heartbeat)
    path = lock_path(worktree)
    for _ in range(8):
        reason, written = read_lock(worktree)
        held = live_holder(reason, alive_pid, lease_alive=lease_alive, written=written, started=started)
        new = minted
        if reason is None:
            if _create(path, new.reason()):
                return new
            continue   # another taker created it between the read and the create: read it again
        if held.stale:
            if not _set_aside(path, reason):
                continue
            if held.reason is not None:
                if _create(path, held.reason):
                    over = Lease.parse(held.stale[-1])
                    if over is not None and (at := over.taken_at()) is not None:
                        os.utime(path, (min(at.timestamp(), time.time()),) * 2)
                continue
            if not _create(path, new.reason()):
                continue
            journal("lease-stolen", worktree, coord_dir=coord_dir, lease=new.id, kind=kind, holder=holder,
                    stale="; over ".join(le.describe() if (le := Lease.parse(r)) else r for r in held.stale))
            return new
        old = held.lease
        mine = old is not None and present is not None and present == old.id
        if (mine or (kind in NESTING and held.kind != "lease")
                or (held.kind == "agent" and own_harness_lock(worktree, held.reason, session_pid=session_pid, cwd=cwd))):
            new = dataclasses.replace(new, under=reason)
            _replace(path, new.reason())
            return new
        raise LeaseHeld(f"{worktree} is held by "
                        f"{old.describe() if old else f'a live {held.kind} lock ({reason or 'no reason'})'}"
                        + ("" if old is None else f"; a holder's own process presents its id ({PRESENT_ENV} or --lease)"))
    raise LeaseHeld(f"{worktree}: its lock changed under eight takes in a row; nothing taken")


def release(worktree: str | pathlib.Path, lease_id: str) -> bool:
    """Give the lease back: write back the reason it nested over, else remove the lock. False (and nothing touched) when
    the lock holds another lease (taken over as stale) or none."""
    try:
        reason = read_reason(worktree)
    except NotLinked:
        return False
    lease = Lease.parse(reason)
    if lease is None or lease.id != lease_id:
        return False
    path = lock_path(worktree)
    if lease.under is not None:
        _write_back(path, lease.under, lease.taken_at())
    else:
        _writable(path)
        path.unlink(missing_ok=True)
    return True


def own(worktree: str | pathlib.Path, kind: str, holder: str, why: str, heartbeat: dict[str, Any] | None = None, *,
        coord_dir: pathlib.Path | None = None, alive_pid: Callable[[int], str | None] = coord.process_name,
        lease_alive: Callable[[Lease], bool] = alive) -> Lease:
    """THE RESUME RULE of a holder that outlives its processes (module doc; DESIGN-landing-pipeline.md section 7.3): the
    worktree's live lease of this kind and holder is the holder's own, taken before a crash, and is returned to resume
    under, on top or under the layers nested over it (its own gate or probe, running or killed: a later act presenting
    the lease reverts a killed one's layer); anything else goes to `take` (free or stale: taken, journaled
    `lease-stolen` when stale; another holder's live lease: LeaseHeld)."""
    def mine() -> Lease | None:
        return next((lease for lease in leases(read_reason(worktree))
                     if (lease.kind, lease.holder) == (kind, holder) and lease_alive(lease)), None)
    if (lease := mine()) is not None:
        return lease
    try:
        return take(worktree, kind, holder, why, heartbeat, coord_dir=coord_dir, alive_pid=alive_pid,
                    lease_alive=lease_alive)
    except LeaseHeld:
        if (lease := mine()) is not None:
            return lease
        raise


def unlock_for_removal(worktree: str | pathlib.Path, *, hand: bool = False,
                       alive_pid: Callable[[int], str | None] = coord.process_name,
                       lease_alive: Callable[[Lease], bool] = alive) -> str | None:
    """Clear the lock of a worktree its remover is about to remove (the after-landing prune), re-read at that moment:
    None once it holds no lock, else why it is kept, with the lock untouched. A lock whose every layer is stale holds
    nothing and is cleared; a live holder is kept (a starter took the worktree since the survey read it), save a hand
    lock when the remover was told to take one (`hand`: prune_worktrees.py --include-locked)."""
    try:
        reason, written = read_lock(worktree)
    except NotLinked:
        return None
    if reason is None:
        return None
    held = live_holder(reason, alive_pid, lease_alive=lease_alive, written=written)
    if held.kind is not None and not (hand and held.kind == "hand"):
        return f"its lock has a live holder now: {held.lease.describe() if held.lease else held.reason or held.kind}"
    path = lock_path(worktree)
    _writable(path)
    path.unlink(missing_ok=True)
    return None


def surrender(worktree: str | pathlib.Path, lease_id: str, *,
              alive_pid: Callable[[int], str | None] = coord.process_name,
              lease_alive: Callable[[Lease], bool] = alive) -> bool:
    """Give the lease back wherever it stands (module doc): on top (`release`), or under stale layers, each set aside
    first. -> whether the lease is out of the worktree's lock: True when given back now, or when the lock does not hold
    it (taken over as stale, or the worktree removed); False only while it lies under a live nested holder (a gate or
    probe still running), which writes it back when it ends, to be given back then."""
    for _ in range(8):
        try:
            reason = read_reason(worktree)
        except NotLinked:
            return True
        stack = leases(reason)
        if lease_id not in (lease.id for lease in stack):
            return True
        top = stack[0]   # a stack that holds a lease has a lease on top: no other reason nests over anything
        if top.id == lease_id:
            if release(worktree, lease_id):
                return True
            continue
        if lock_kind(reason, alive_pid, lease_alive=lease_alive) not in TAKEN_OVER:
            return False
        if _set_aside(lock_path(worktree), reason or "") and _create(lock_path(worktree), str(top.under)):
            if (at := top.taken_at()) is not None:   # the layer beneath keeps the bound of when it was written
                os.utime(lock_path(worktree), (min(at.timestamp(), time.time()),) * 2)
    return False


def beat(worktree: str | pathlib.Path, lease_id: str) -> bool:
    """Touch a `files` lease's first heartbeat file (a job's runner, each poll), wherever the lease stands in the lock:
    on top, or under the layers nested over it (its agent's own gate), so it is alive when that layer writes it back.
    False when the lock does not hold this lease."""
    try:
        lease = next((lease for lease in leases(read_reason(worktree)) if lease.id == lease_id), None)
    except NotLinked:
        return False
    if lease is None or not lease.heartbeat.get("files"):
        return False
    p = pathlib.Path(lease.heartbeat["files"][0])
    p.parent.mkdir(parents=True, exist_ok=True)
    p.touch()
    return True


def heartbeat_in(directory: str | pathlib.Path, lease_holder: str, quiet_s: int = JOB_QUIET_S) -> dict[str, Any]:
    """A job's heartbeat: a file in `directory` its runner touches each poll (`beat`)."""
    name = re.sub(r"[^A-Za-z0-9._-]", "_", lease_holder)
    return {"files": [str(pathlib.Path(directory) / f"lease-heartbeat-{name}")], "quiet_s": quiet_s}


def heartbeat_file(worktree: str | pathlib.Path, lease_holder: str, quiet_s: int = JOB_QUIET_S) -> dict[str, Any]:
    """A job's heartbeat beside its worktree's lock (`heartbeat_in` the worktree's git directory). A worktree born
    leased to its job has no git directory yet when the lease is minted: that lease's file is beside the job's record
    (jobs.born_leased)."""
    return heartbeat_in(git_dir(worktree), lease_holder, quiet_s)


def implementer_heartbeat(worktree: str | pathlib.Path) -> dict[str, Any]:
    """An implementer's heartbeat: its worktree's own writes (the index and HEAD's log move with every add and commit)."""
    gd = git_dir(worktree)
    return {"files": [str(gd / "index"), str(gd / "logs" / "HEAD")], "quiet_s": IMPLEMENTER_QUIET_S}


def process_heartbeat(pid: int | None = None) -> dict[str, Any]:
    """A gate's, a landing's or a probe's heartbeat: its own process, with its start time so a reused pid is not its
    writer."""
    pid = os.getpid() if pid is None else pid
    started = coord.process_start_time(pid)
    return {"pid": pid, "started_at": (started or dt.datetime.now(dt.timezone.utc)).isoformat()}


class Held:
    """A lease a run holds for its whole length (`hold`): `release()` gives it back once, and sets PRESENT_ENV in this
    process while held, so the run's own children (git's commit hooks) present it."""

    def __init__(self, worktree: str | pathlib.Path, lease: Lease):
        self.worktree, self.lease = worktree, lease
        self._env = os.environ.get(PRESENT_ENV)
        os.environ[PRESENT_ENV] = lease.id

    def release(self) -> None:
        if self.lease is None:
            return
        release(self.worktree, self.lease.id)
        if self._env is None:
            os.environ.pop(PRESENT_ENV, None)
        else:
            os.environ[PRESENT_ENV] = self._env
        self.lease = None   # type: ignore[assignment]


def hold(worktree: str | pathlib.Path, kind: str, holder: str, why: str, *, present: str | None = None) -> Held | None:
    """A gate's, a landing's or a probe's lease for its run, its process the heartbeat: a Held, None when the path is no
    linked worktree (the main checkout keeps no worktree lock), LeaseHeld when a live holder refuses it."""
    try:
        lease = take(worktree, kind, holder, why, process_heartbeat(), present=presented(present))
    except NotLinked:
        return None
    return Held(worktree, lease)


# ── the command ───────────────────────────────────────────────────────────────────────────────────────────────────
def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    sub = ap.add_subparsers(dest="cmd")
    s = sub.add_parser("show", help="the worktree's lock, its kind and whether it is alive")
    s.add_argument("worktree")
    t = sub.add_parser("take", help="take the worktree's lease; prints its id")
    t.add_argument("worktree")
    t.add_argument("--why", required=True)
    t.add_argument("--kind", default="hand", choices=("hand", "implementer", "job"))
    t.add_argument("--holder", default=None, help="the holder's id (default: the user and this host)")
    t.add_argument("--lease", default=None, help="the id of a lease this take runs under")
    r = sub.add_parser("release", help="give a lease back")
    r.add_argument("worktree")
    r.add_argument("--id", required=True)
    args = ap.parse_args(argv)
    try:
        if args.cmd == "show":
            reason = read_reason(args.worktree)
            held = worktree_holder(args.worktree)
            words = lambda r: le.describe() if (le := Lease.parse(r)) else (r or "no reason")  # noqa: E731
            print(f"{args.worktree}: "
                  + ("not locked" if reason is None else f"{held.kind}: {words(held.reason)}" if held.kind else
                     "nothing holds it")
                  + "".join(f"; over it, stale: {words(r)}" for r in held.stale))
            return 0
        if args.cmd == "take":
            holder = args.holder or f"{os.environ.get('USERNAME') or os.environ.get('USER') or 'operator'}"
            hb = implementer_heartbeat(args.worktree) if args.kind == "implementer" else (
                heartbeat_file(args.worktree, holder) if args.kind == "job" else {})
            lease = take(args.worktree, args.kind, holder, args.why, hb, present=presented(args.lease))
            if args.kind == "hand":
                journal("hand", args.worktree, hand=True, verb="pipeline/worktree_lease.py take", lease=lease.id, why=args.why)
            print(lease.id)
            return 0
        if args.cmd == "release":
            ok = release(args.worktree, args.id)
            print(f"{args.worktree}: lease {args.id} " + ("released" if ok else "is not the worktree's lease; nothing done"))
            return 0 if ok else 1
    except LeaseHeld as e:
        print(f"LEASE HELD: {e}", file=sys.stderr)
        return 3
    except NotLinked as e:
        print(f"NOT A LINKED WORKTREE: {e}", file=sys.stderr)
        return 2
    ap.print_help()
    return 2


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
