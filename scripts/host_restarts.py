#!/usr/bin/env python3
"""host_restarts.py — WHEN THIS HOST RESTARTED, WHY, AND WHAT EACH RESTART KILLED.

    python scripts/host_restarts.py              # the session probe's `restart:` lines
    python scripts/host_restarts.py --json       # the same restarts as records
    (its cases: scripts/selftests/host_restarts/)

⛔ WHY. A restart is the one event that ends every agent at once and leaves no report. Without a line naming it, the next
session reads the dead agents' stale locks as ordinary idle branches; so the probe names each restart, its cause and the
sessions it killed at the first session after it.

WHAT IT READS.
  THE RESTARTS: the Windows System log over `WINDOW_HOURS`. Each start of the event log service (6005) is one boot. Its
  cause is the restart that a process asked for (1074: the process, and its reason) or, when the shutdown was not clean
  (6008, or 41 Kernel-Power), "unexpected": a crash, a hang or lost power. The time the host went down is the request's
  time, else the event log service's stop (6006), else the boot itself.
  THE WORK IT KILLED: every Claude session transcript (`<session uuid>.jsonl`, and a subagent's `agent-<id>.jsonl`; a
  workflow's `journal.jsonl` is no session) of every account of model_rules.json `accounts.list`, under this repository's
  project key, whose LAST write lies in the `KILLED_MINUTES` before the host went down and whose last turn had not
  ended. A session whose last message ends its turn (an assistant reply that calls no tool, or the harness's answer to a
  subagent's StructuredOutput call) was done or waiting for input, and the restart took nothing from it. A session
  resumed after the restart writes again, so the count is the sessions the restart cut off mid-turn that nobody has
  resumed: what a restarting session must pick up.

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
import re
import subprocess
import sys
import xml.etree.ElementTree as ET
from typing import Callable, Iterable

sys.path.append(str(pathlib.Path(__file__).resolve().parent))                   # scripts/, for standard_streams
sys.path.append(str(pathlib.Path(__file__).resolve().parent / "orchestrator"))  # coord, account
from standard_streams import ensure_utf8  # noqa: E402

#: How far back the probe looks. A restart on a Friday night must still show on Monday morning's first session.
WINDOW_HOURS = 72
#: An unfinished transcript last written this long before the host went down was a session running when it died.
KILLED_MINUTES = 15
#: A shutdown request older than this before a boot belongs to no boot (the restart was cancelled, or the log lost it).
REQUEST_MINUTES = 30

BOOT, CLEAN_STOP, REQUESTED, UNEXPECTED, KERNEL_POWER = 6005, 6006, 1074, 6008, 41
EVENT_IDS = (BOOT, CLEAN_STOP, REQUESTED, UNEXPECTED, KERNEL_POWER)
NS = {"e": "http://schemas.microsoft.com/win/2004/08/events/event"}
#: A session transcript's file name: a session's uuid, or a subagent's `agent-<id>`.
SESSION_FILE = re.compile(r"(?:[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}|agent-[0-9a-z]+)\.jsonl", re.I)
#: The harness's answer to a subagent's StructuredOutput call: the subagent's last act, its result delivered.
STRUCTURED_OUTPUT_DONE = "Structured output provided successfully"
#: How much of a transcript's end is read to find its last message (one tool result can be long).
TAIL_BYTES = 1 << 20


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
    killed: tuple[str, ...] = ()    # transcripts cut off mid-turn in the KILLED_MINUTES before `down`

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


def turn_finished(records: Iterable[dict]) -> bool:
    """Whether the last message of a transcript ends its turn: an assistant reply that calls no tool, or the harness's
    answer to a subagent's StructuredOutput call. Anything else (a tool result the model had not yet answered, an
    assistant message calling a tool, no message at all) is a turn a restart cut off."""
    last = None
    for rec in records:
        if rec.get("type") in ("user", "assistant") and isinstance(rec.get("message"), dict):
            last = rec
    if last is None:
        return False
    content = last["message"].get("content")
    blocks = [b for b in content if isinstance(b, dict)] if isinstance(content, list) else []
    if last["type"] == "assistant":
        return (last["message"].get("stop_reason") in ("end_turn", "stop_sequence")
                and not any(b.get("type") == "tool_use" for b in blocks))
    return any(b.get("type") == "tool_result" and b.get("content") == STRUCTURED_OUTPUT_DONE for b in blocks)


def tail_records(path: pathlib.Path, size: int = TAIL_BYTES) -> list[dict]:
    """The whole JSON records in the last `size` bytes of a transcript (a line the cut or a dying write left partial is
    skipped)."""
    with path.open("rb") as f:
        f.seek(0, 2)
        start = max(0, f.tell() - size)
        f.seek(start)
        lines = f.read().splitlines()
    out = []
    for raw in lines[1:] if start else lines:
        try:
            rec = json.loads(raw)
        except ValueError:
            continue
        if isinstance(rec, dict):
            out.append(rec)
    return out


def transcript_finished(path: pathlib.Path) -> bool:
    """Whether the session of a transcript file had ended its last turn (an unreadable file reads as cut off: the probe
    then names it, never hides it)."""
    try:
        return turn_finished(tail_records(path))
    except OSError:
        return False


def transcripts(dirs: Iterable[pathlib.Path]) -> list[tuple[pathlib.Path, dt.datetime]]:
    """Every session transcript under `dirs` (SESSION_FILE: a workflow's journal is no session) with its last write."""
    out = []
    for d in dirs:
        for p in d.rglob("*.jsonl") if d.is_dir() else ():
            if not SESSION_FILE.fullmatch(p.name):
                continue
            try:
                out.append((p, dt.datetime.fromtimestamp(p.stat().st_mtime, dt.timezone.utc)))
            except OSError:
                continue
    return out


def with_killed(found: list[Restart], written: list[tuple[pathlib.Path, dt.datetime]], minutes: int = KILLED_MINUTES,
                finished: Callable[[pathlib.Path], bool] = transcript_finished) -> list[Restart]:
    """Each restart with the transcripts last written in the `minutes` before it went down, and after the boot before it,
    whose last turn had not ended: a session the previous restart killed is that restart's, never counted twice, and a
    session whose last turn had ended was finished or waiting for input: no restart killed it. `finished` reads only the
    transcripts inside a restart's window."""
    span, out, prev = dt.timedelta(minutes=minutes), [], None
    for r in found:
        start = max(r.down - span, prev) if prev else r.down - span
        killed = sorted(str(p) for p, at in written if start < at <= r.down and not finished(p))
        out.append(dataclasses.replace(r, killed=tuple(killed)))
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
        killed = (f"; it killed {len(r.killed)} session(s) nobody resumed (transcripts cut off mid-turn in the {minutes} min "
                  f"before it, e.g. {pathlib.Path(r.killed[-1]).name}): their worktrees, WIP commits and checkpoints "
                  f"survive; pick them up from there" if r.killed else "; no session was cut off mid-turn when it went down")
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
