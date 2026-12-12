#!/usr/bin/env python3
"""host_restarts.py — WHEN THIS HOST RESTARTED, WHY, AND WHAT EACH RESTART KILLED (kb/Work PB7036).

    python scripts/host_restarts.py              # the session probe's `restart:` lines
    python scripts/host_restarts.py --json       # the same restarts as records
    (its cases: scripts/selftests/host_restarts/)

⛔ WHY. Windows Update restarted this host at 01:59, 02:02 and 09:17 on 2026-12-12. The 01:59 restart killed the loop and
two implementers mid-unit, and the next session started without a line saying so: it read the dead agents' stale locks as
ordinary idle branches until the owner pointed at the reboot. A restart is the one event that ends every agent at once and
leaves no report, so the probe names it at the first session after it.

WHAT IT READS.
  THE RESTARTS: the Windows System log over `WINDOW_HOURS`. Each start of the event log service (6005) is one boot. Its
  cause is the restart that a process asked for (1074: the process, and its reason) or, when the shutdown was not clean
  (6008, or 41 Kernel-Power), "unexpected": a crash, a hang or lost power. The time the host went down is the request's
  time, else the event log service's stop (6006), else the boot itself.
  THE WORK IT KILLED: every Claude transcript (`*.jsonl`, subagents included) of every account of
  model_rules.json `accounts.list`, under this repository's project key, whose LAST write lies in the `KILLED_MINUTES`
  before the host went down. A session resumed after the restart writes again, so the count is the sessions the restart
  killed that nobody has resumed: what a restarting session must pick up.

A restart that killed a session prints ⛔, as does an unexpected one (the host itself failed); a quiet restart prints for
information. On a host without the Windows System log the probe prints the boot time alone and says the causes were not
read: it never says "no restart" when it could not look.
"""
from __future__ import annotations

import argparse
import dataclasses
import datetime as dt
import json
import pathlib
import subprocess
import sys
import xml.etree.ElementTree as ET
from typing import Iterable

sys.path.append(str(pathlib.Path(__file__).resolve().parent))                   # scripts/, for standard_streams
sys.path.append(str(pathlib.Path(__file__).resolve().parent / "orchestrator"))  # coord, account
from standard_streams import ensure_utf8  # noqa: E402

#: How far back the probe looks. A restart on a Friday night must still show on Monday morning's first session.
WINDOW_HOURS = 72
#: A transcript last written this long before the host went down was a session running when it died.
KILLED_MINUTES = 15
#: A shutdown request older than this before a boot belongs to no boot (the restart was cancelled, or the log lost it).
REQUEST_MINUTES = 30

BOOT, CLEAN_STOP, REQUESTED, UNEXPECTED, KERNEL_POWER = 6005, 6006, 1074, 6008, 41
EVENT_IDS = (BOOT, CLEAN_STOP, REQUESTED, UNEXPECTED, KERNEL_POWER)
NS = {"e": "http://schemas.microsoft.com/win/2004/08/events/event"}


@dataclasses.dataclass(frozen=True)
class Event:
    id: int
    at: dt.datetime                 # aware, UTC
    data: dict[str, str]            # EventData by name (1074: param1 the process, param3 the reason, param5 the action)


@dataclasses.dataclass(frozen=True)
class Restart:
    booted: dt.datetime
    down: dt.datetime
    cause: str                      # "<process> (<reason>)", or "unexpected (...)"
    unexpected: bool
    killed: tuple[str, ...] = ()    # transcripts last written in the KILLED_MINUTES before `down`

    @property
    def alarm(self) -> bool:
        return self.unexpected or bool(self.killed)


# ── reading the log ─────────────────────────────────────────────────────────────────────────────────────────────────────
def parse_events(xml_text: str) -> list[Event]:
    """`wevtutil qe /f:xml` prints one <Event> element after another with no root: wrap them to parse."""
    out = []
    for ev in ET.fromstring(f"<Events>{xml_text}</Events>"):
        sysel = ev.find("e:System", NS)
        stamp = sysel.find("e:TimeCreated", NS).get("SystemTime")
        at = dt.datetime.fromisoformat(stamp[:19] + "+00:00")     # SystemTime is UTC to 100 ns; the second is enough
        data = {d.get("Name"): (d.text or "") for d in ev.findall("e:EventData/e:Data", NS) if d.get("Name")}
        out.append(Event(int(sysel.find("e:EventID", NS).text), at, data))
    return sorted(out, key=lambda e: e.at)


def read_events(hours: int = WINDOW_HOURS) -> list[Event]:
    """The restart events of the last `hours` from the System log. Raises when the log cannot be read."""
    ids = " or ".join(f"EventID={i}" for i in EVENT_IDS)
    query = f"*[System[({ids}) and TimeCreated[timediff(@SystemTime) <= {hours * 3_600_000}]]]"
    r = subprocess.run(["wevtutil", "qe", "System", f"/q:{query}", "/f:xml"], capture_output=True, text=True,
                       encoding="utf-8", errors="replace", timeout=60)
    if r.returncode != 0:
        raise OSError(f"wevtutil exit {r.returncode}: {(r.stderr or r.stdout).strip()[:200]}")
    return parse_events(r.stdout)


# ── the rule ────────────────────────────────────────────────────────────────────────────────────────────────────────────
def restarts(events: Iterable[Event]) -> list[Restart]:
    """One Restart per boot, oldest first: its cause and when the host went down, from the events since the boot before."""
    events = sorted(events, key=lambda e: e.at)
    boots = [e for e in events if e.id == BOOT]
    out, since = [], None
    for i, boot in enumerate(boots):
        after = boots[i + 1].at if i + 1 < len(boots) else None
        before = [e for e in events if (since is None or e.at > since) and e.at <= boot.at and e.id != BOOT]
        requests = [e for e in before if e.id == REQUESTED and boot.at - e.at <= dt.timedelta(minutes=REQUEST_MINUTES)]
        stops = [e for e in before if e.id == CLEAN_STOP]
        # 6008 and 41 are written by the boot that found the shutdown dirty, just after it starts the event log.
        dirty = [e for e in events if e.id in (UNEXPECTED, KERNEL_POWER) and e.at >= boot.at
                 and (after is None or e.at < after) and e.at - boot.at <= dt.timedelta(minutes=REQUEST_MINUTES)]
        if dirty and not stops:
            cause, unexpected = "unexpected (no clean shutdown: a crash, a hang or lost power)", True
        elif requests:
            r = requests[-1].data
            process = (r.get("param1") or "an unnamed process").split(" (")[0]
            cause = f"{process} asked for a {r.get('param5') or 'restart'} ({r.get('param3') or 'no reason given'})"
            unexpected = False
        else:
            cause, unexpected = "a clean shutdown no process logged", False
        down = requests[-1].at if requests and not unexpected else (stops[-1].at if stops else boot.at)
        out.append(Restart(boot.at, down, cause, unexpected))
        since = boot.at
    return out


def transcripts(dirs: Iterable[pathlib.Path]) -> list[tuple[pathlib.Path, dt.datetime]]:
    out = []
    for d in dirs:
        for p in d.rglob("*.jsonl") if d.is_dir() else ():
            try:
                out.append((p, dt.datetime.fromtimestamp(p.stat().st_mtime, dt.timezone.utc)))
            except OSError:
                continue
    return out


def with_killed(found: list[Restart], written: list[tuple[pathlib.Path, dt.datetime]],
                minutes: int = KILLED_MINUTES) -> list[Restart]:
    """Each restart with the transcripts last written in the `minutes` before it went down, and after the boot before it:
    a session the previous restart killed is that restart's, never counted twice."""
    span, out, prev = dt.timedelta(minutes=minutes), [], None
    for r in found:
        start = max(r.down - span, prev) if prev else r.down - span
        out.append(dataclasses.replace(r, killed=tuple(sorted(str(p) for p, at in written if start < at <= r.down))))
        prev = r.booted
    return out


def project_dirs() -> list[pathlib.Path]:
    """This repository's project directory under every account's Claude config dir (worktree sessions share it)."""
    import account  # noqa: PLC0415
    import coord    # noqa: PLC0415
    rules = coord.rules()
    checkout = account.main_checkout(coord.REPO)
    return [account.by_name(row["name"], rules).project_dir(checkout) for row in rules["accounts"]["list"]]


# ── printing ────────────────────────────────────────────────────────────────────────────────────────────────────────────
def local(t: dt.datetime) -> str:
    return t.astimezone().strftime("%Y-%m-%d %H:%M")


def render(found: list[Restart], hours: int = WINDOW_HOURS, minutes: int = KILLED_MINUTES) -> list[str]:
    if not found:
        return [f"restart: none in the last {hours} h"]
    lines = []
    for r in reversed(found):
        mark = "⛔ " if r.alarm else ""
        killed = (f"; it killed {len(r.killed)} session(s) nobody resumed (transcripts last written in the {minutes} min "
                  f"before it, e.g. {pathlib.Path(r.killed[-1]).name}): their worktrees, WIP commits and checkpoints "
                  f"survive; pick them up from there" if r.killed else "; no session was writing when it went down")
        lines.append(f"restart: {mark}down {local(r.down)}, up {local(r.booted)}: {r.cause}{killed}")
    return lines


def boot_time_only() -> list[str]:
    """Where no System log exists (Linux, a cloud session): the last boot, and that the causes were not read."""
    try:
        btime = next(int(l.split()[1]) for l in pathlib.Path("/proc/stat").read_text().splitlines() if l.startswith("btime"))
        up = local(dt.datetime.fromtimestamp(btime, dt.timezone.utc))
        return [f"restart: host up since {up}; earlier restarts and their causes are read from the Windows System log only"]
    except (OSError, StopIteration, ValueError) as e:
        return [f"restart: UNREAD ({type(e).__name__}: no Windows System log and no /proc/stat boot time) — do not infer "
                f"no restart"]


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--json", action="store_true", help="print the restarts as JSON records")
    args = ap.parse_args(argv)
    if sys.platform != "win32":
        print("\n".join(boot_time_only()))
        return 0
    try:
        found = with_killed(restarts(read_events()), transcripts(project_dirs()))
    except (OSError, subprocess.SubprocessError, ET.ParseError) as e:
        print(f"restart: UNREAD ({type(e).__name__}: {str(e)[:200]}) — do not infer no restart")
        return 2
    if args.json:
        print(json.dumps([{**dataclasses.asdict(r), "booted": r.booted.isoformat(), "down": r.down.isoformat()}
                          for r in found], indent=1))
    else:
        print("\n".join(render(found)))
    return 1 if any(r.alarm for r in found) else 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
