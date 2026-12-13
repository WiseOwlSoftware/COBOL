#!/usr/bin/env python3
"""worktree_lease.py — THE ONE LOCK ON A LINKED WORKTREE: who works in it now (docs/rearchitecture/DESIGN-landing-pipeline.md
section 9.1).

    python scripts/worktree_lease.py show <worktree>                       # the lock, its kind and whether it is alive
    python scripts/worktree_lease.py take <worktree> --why "<words>"       # a hand lease; prints its id (journaled as hand)
    python scripts/worktree_lease.py take <worktree> --kind implementer --holder <branch> --why "<wave group>"
    python scripts/worktree_lease.py release <worktree> --id <lease id>

STORAGE. git's own worktree lock, `<git dir>/worktrees/<name>/locked`, whose text is the lock's reason. A lease's reason
is `lease ` and percent-encoded `key=value` fields (`Lease.reason`): its id, the holder's kind (KINDS) and id, the
host's boot time, when it was taken, why, its heartbeat, and the reason it nests over (`under`). `git worktree list`,
`git worktree remove`, the survey's IN FLIGHT rule (prune_worktrees.live_lock) and an operator's `HELD` hold all read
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
it. A starter of
work (job, implementer, train, hand) never nests over a live lock that is not a lease: that is another agent or an
operator's hold. A worktree its holder creates is created BORN LEASED (`mint`, then `git worktree add --lock --reason`),
with no moment unlocked.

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

The commit guard (scripts/hooks/lease_commit_guard.py, git's `pre-commit` and `pre-merge-commit` hooks) refuses a commit
in a worktree whose live lease is a gate's or a landing's unless the committer presents its id; the dispatch guard
(scripts/hooks/dispatch_guard.py) refuses an Agent call whose prompt names a worktree with a live lease the prompt does
not present.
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
import time
import urllib.parse
from typing import Any, Callable

REPO = pathlib.Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "scripts" / "orchestrator"))
import coord  # noqa: E402  (the coordination directory, the live-process probe, lock_held)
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
#: AN OPERATOR'S HOLD: a lock reason that begins `HELD` (prune_worktrees.hold_of reads its setter and dates).
HOLD = re.compile(r"^HELD\b")
#: The kinds of worktree lock (`lock_kind`): a hold, a live agent harness's lock (its pid a live claude process), a dead
#: one's (its pid gone: no owner), one placed by hand with no pid and no HELD prefix (honoured as live), a live lease and
#: a stale lease.
LOCK_KINDS = ("hold", "agent", "dead agent", "hand", "lease", "stale lease")
#: The lock kinds a new holder may take over without being handed anything.
TAKEN_OVER = ("dead agent", "stale lease")


class LeaseHeld(Exception):
    """A live lock another holder owns: nothing may start in the worktree. Its text names the holder."""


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
    try:
        return lock_path(worktree).read_text(encoding="utf-8").strip()
    except FileNotFoundError:
        return None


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
              lease_alive: Callable[[Lease], bool] = alive) -> str | None:
    """THE classification of a worktree lock (LOCK_KINDS; None: not locked). A lease is live or stale (`alive`); a HELD
    reason is a hold whatever else it names; a harness lock names its agent's pid, which must be a live claude process
    (a reused pid is some other image), else the lock is a dead agent's; any other reason was placed by hand."""
    if reason is None:
        return None
    if (lease := Lease.parse(reason)) is not None:
        return "lease" if lease_alive(lease) else "stale lease"
    if HOLD.match(reason):
        return "hold"
    m = LOCK_PID.search(reason)
    if not m:
        return "hand"
    name = alive_pid(int(m.group(1)))
    return "agent" if name and "claude" in name.lower() else "dead agent"


def live_lock(reason: str | None, alive_pid: Callable[[int], str | None] = coord.process_name) -> bool:
    """Does this lock keep its branch IN FLIGHT? Every kind but a dead agent's and a stale lease (`lock_kind`)."""
    return lock_kind(reason, alive_pid) not in (None, *TAKEN_OVER)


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
            with open(p, "a", encoding="utf-8", newline="\n") as f:
                f.write(json.dumps(rec, ensure_ascii=False) + "\n")
    except (OSError, SystemExit) as e:
        print(f"worktree_lease: the {event} event of {worktree} was not journaled ({e})", file=sys.stderr)


def _create(path: pathlib.Path, text: str) -> bool:
    """Create the lock file only when it is absent (an atomic exclusive create); False when another holder has one."""
    try:
        fd = os.open(path, os.O_CREAT | os.O_EXCL | os.O_WRONLY, 0o644)
    except FileExistsError:
        return False
    with os.fdopen(fd, "w", encoding="utf-8", newline="\n") as f:
        f.write(text + "\n")
    return True


def _replace(path: pathlib.Path, text: str) -> None:
    tmp = path.with_name(f"locked.{os.getpid()}.{secrets.token_hex(4)}.tmp")
    tmp.write_text(text + "\n", encoding="utf-8", newline="\n")
    os.replace(tmp, path)


def _set_aside(path: pathlib.Path, expected: str) -> bool:
    """Move the lock whose reason was read as `expected` out of the way; only one of two takers racing for it wins the
    rename, and a lock that changed between the read and the rename (another taker's new lease) is put back: False."""
    aside = path.with_name(f"locked.stale.{os.getpid()}.{secrets.token_hex(4)}")
    try:
        os.rename(path, aside)
    except FileNotFoundError:
        return False
    moved = aside.read_text(encoding="utf-8").strip()
    if moved != expected:
        _create(path, moved)
    aside.unlink(missing_ok=True)
    return moved == expected


def mint(kind: str, holder: str, why: str, heartbeat: dict[str, Any] | None = None) -> Lease:
    """A new lease of `holder`, in no lock yet: what `take` writes, and the reason a holder that creates its worktree
    passes to `git worktree add --lock --reason`, so the worktree is born leased."""
    if kind not in KINDS:
        raise ValueError(f"lease kind {kind!r} is not one of {KINDS}")
    return Lease(f"L-{secrets.token_hex(6)}", kind, holder, boot_time(),
                 dt.datetime.now(dt.timezone.utc).isoformat(timespec="seconds"), why, dict(heartbeat or {}), None)


def _stale_layers(reason: str | None, alive_pid: Callable[[int], str | None],
                  lease_alive: Callable[[Lease], bool]) -> tuple[list[str], str | None]:
    """A stale lock read down through what it nested over -> (each stale layer, the live lock beneath them or None).
    Stale layers over a live lock are no holder: the lock reverts to it (module doc)."""
    layers: list[str] = []
    while reason is not None and lock_kind(reason, alive_pid, lease_alive=lease_alive) in TAKEN_OVER:
        layers.append(reason)
        lease = Lease.parse(reason)
        reason = lease.under if lease else None
    return layers, reason


def take(worktree: str | pathlib.Path, kind: str, holder: str, why: str, heartbeat: dict[str, Any] | None = None, *,
         present: str | None = None, coord_dir: pathlib.Path | None = None,
         alive_pid: Callable[[int], str | None] = coord.process_name,
         lease_alive: Callable[[Lease], bool] = alive) -> Lease:
    """Take the worktree's lease for `holder` (module doc, EXCLUSION IS AT THE TAKE): the new Lease, or LeaseHeld naming
    the live holder, or NotLinked. `present` is the id of a lease the taker runs under (`presented`)."""
    minted = mint(kind, holder, why, heartbeat)
    path = lock_path(worktree)
    for _ in range(8):
        reason = read_reason(worktree)
        lk = lock_kind(reason, alive_pid, lease_alive=lease_alive)
        old = Lease.parse(reason)
        new = minted
        if lk is None:
            if _create(path, new.reason()):
                return new
            continue   # another taker created it between the read and the create: read it again
        if lk in TAKEN_OVER:
            layers, beneath = _stale_layers(reason, alive_pid, lease_alive)
            if not _set_aside(path, reason or ""):
                continue
            if beneath is not None:
                _create(path, beneath)
                continue
            if not _create(path, new.reason()):
                continue
            journal("lease-stolen", worktree, coord_dir=coord_dir, lease=new.id, kind=kind, holder=holder,
                    stale="; over ".join(le.describe() if (le := Lease.parse(r)) else r for r in layers))
            return new
        mine = old is not None and present is not None and present == old.id
        if mine or (kind in NESTING and lk != "lease"):
            new = dataclasses.replace(new, under=reason)
            _replace(path, new.reason())
            return new
        raise LeaseHeld(f"{worktree} is held by {old.describe() if old else f'a live {lk} lock ({reason or 'no reason'})'}"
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
        _replace(path, lease.under)
    else:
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
        lease = Lease.parse(read_reason(worktree))
        while lease is not None and not ((lease.kind, lease.holder) == (kind, holder) and lease_alive(lease)):
            lease = Lease.parse(lease.under)
        return lease
    if (lease := mine()) is not None:
        return lease
    try:
        return take(worktree, kind, holder, why, heartbeat, coord_dir=coord_dir, alive_pid=alive_pid,
                    lease_alive=lease_alive)
    except LeaseHeld:
        if (lease := mine()) is not None:
            return lease
        raise


def _beneath(lease: Lease) -> list[str]:
    """The ids of the leases nested under `lease`, nearest first."""
    out: list[str] = []
    while (lease := Lease.parse(lease.under)) is not None:   # type: ignore[assignment]
        out.append(lease.id)
    return out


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
        top = Lease.parse(reason)
        if top is None or (top.id != lease_id and lease_id not in _beneath(top)):
            return True
        if top.id == lease_id:
            if release(worktree, lease_id):
                return True
            continue
        if lock_kind(reason, alive_pid, lease_alive=lease_alive) not in TAKEN_OVER:
            return False
        if _set_aside(lock_path(worktree), reason or ""):
            _create(lock_path(worktree), str(top.under))
    return False


def beat(worktree: str | pathlib.Path, lease_id: str) -> bool:
    """Touch a `files` lease's first heartbeat file (a job's runner, each poll), wherever the lease stands in the lock:
    on top, or under the layers nested over it (its agent's own gate), so it is alive when that layer writes it back.
    False when the lock does not hold this lease."""
    try:
        lease = Lease.parse(read_reason(worktree))
    except NotLinked:
        return False
    while lease is not None and lease.id != lease_id:
        lease = Lease.parse(lease.under)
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
            print(f"{args.worktree}: {lock_kind(reason) or 'not locked'}"
                  + (f": {Lease.parse(reason).describe() if Lease.parse(reason) else reason}" if reason is not None else ""))
            return 0
        if args.cmd == "take":
            holder = args.holder or f"{os.environ.get('USERNAME') or os.environ.get('USER') or 'operator'}"
            hb = implementer_heartbeat(args.worktree) if args.kind == "implementer" else (
                heartbeat_file(args.worktree, holder) if args.kind == "job" else {})
            lease = take(args.worktree, args.kind, holder, args.why, hb, present=presented(args.lease))
            if args.kind == "hand":
                journal("hand", args.worktree, hand=True, verb="worktree_lease.py take", lease=lease.id, why=args.why)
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
