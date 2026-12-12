#!/usr/bin/env python3
"""Cases of host_restarts.py: each boot is one restart with its cause and the time the host went down, a session killed by
one restart is never counted again by the next, an unexpected shutdown alarms, and the printed lines say what to do.
The events are the System log's own of 2026-12-12 (three Windows Update restarts), as `wevtutil qe /f:xml` printed them.
Run: python scripts/self_tests.py --only scripts/selftests/host_restarts/test_host_restarts.py"""
from __future__ import annotations

import datetime as dt
import pathlib
import sys

import selftest_cases
from standard_streams import ensure_utf8

hr = selftest_cases.subject(__file__)   # scripts/host_restarts.py

NS = "http://schemas.microsoft.com/win/2004/08/events/event"


def _event(eid: int, at: str, **data: str) -> str:
    fields = "".join(f"<Data Name='{k}'>{v}</Data>" for k, v in data.items())
    return (f"<Event xmlns='{NS}'><System><EventID Qualifiers='32768'>{eid}</EventID>"
            f"<TimeCreated SystemTime='{at}'/></System><EventData>{fields}</EventData></Event>")


def _request(at: str, process: str, reason: str) -> str:
    return _event(1074, at, param1=f"{process} (COLOSSUS)", param3=reason, param5="restart")


#: 2026-12-12 UTC, the night the 01:59 local restart killed the loop (09:59Z), then 02:02 (10:02Z) and 09:17 (17:17Z).
NIGHT = "".join([
    _request("2026-12-12T09:59:16.1234567Z", r"C:\WINDOWS\uus\AMD64\MoUsoCoreWorker.exe", "Operating System: Service pack (Planned)"),
    _event(6006, "2026-12-12T10:00:35.0000000Z"),
    _event(6005, "2026-12-12T10:01:41.0000000Z"),
    _request("2026-12-12T10:02:01.0000000Z", r"C:\WINDOWS\servicing\TrustedInstaller.exe", "Operating System: Upgrade (Planned)"),
    _event(6006, "2026-12-12T10:02:08.0000000Z"),
    _event(6005, "2026-12-12T10:02:50.0000000Z"),
    _request("2026-12-12T17:17:54.0574035Z", r"C:\WINDOWS\uus\AMD64\MoNotificationUx.exe", "Operating System: Service pack (Planned)"),
    _event(6006, "2026-12-12T17:18:16.0254072Z"),
    _event(6005, "2026-12-12T17:18:58.9309775Z"),
])


def _utc(text: str) -> dt.datetime:
    return dt.datetime.fromisoformat(text + "+00:00")


def case_0_each_boot_is_one_restart_with_its_cause(expect) -> None:
    found = hr.restarts(hr.parse_events(NIGHT))
    expect.equal("three boots, three restarts", len(found), 3)
    expect.equal("each went down at the restart its process asked for",
                 [r.down for r in found], [_utc("2026-12-12T09:59:16"), _utc("2026-12-12T10:02:01"), _utc("2026-12-12T17:17:54")])
    expect.equal("each came up at its boot", [r.booted for r in found],
                 [_utc("2026-12-12T10:01:41"), _utc("2026-12-12T10:02:50"), _utc("2026-12-12T17:18:58")])
    expect("each cause names the process and its reason, and none is unexpected",
           "MoUsoCoreWorker.exe asked for a restart (Operating System: Service pack (Planned))" in found[0].cause
           and "TrustedInstaller.exe" in found[1].cause and not any(r.unexpected for r in found), [r.cause for r in found])


def case_1_a_dirty_shutdown_is_unexpected_and_alarms(expect) -> None:
    # A boot whose own log records the previous shutdown as dirty: 6005, then 6008 and 41 a few seconds after it.
    events = hr.parse_events(_request("2026-12-12T09:59:16.0Z", r"C:\WINDOWS\uus\AMD64\MoUsoCoreWorker.exe",
                                      "Operating System: Service pack (Planned)")
                             + _event(6005, "2026-12-12T10:01:41.0Z") + _event(6008, "2026-12-12T10:01:47.0Z")
                             + _event(41, "2026-12-12T10:01:49.0Z"))
    (r,) = hr.restarts(events)
    expect("no clean stop and a 6008 after the boot reads unexpected, though a process had asked for a restart, and it "
           "alarms with no session killed", r.unexpected and r.alarm and r.cause.startswith("unexpected"), r)
    expect.equal("an unexpected restart went down at its boot (the log holds no later time)", r.down, r.booted)
    clean = hr.restarts(hr.parse_events(NIGHT + _event(6008, "2026-12-12T18:00:00.0Z")))
    expect("a 6008 long after the last boot belongs to no boot", not any(x.unexpected for x in clean), clean)
    expect("its lines carry the ⛔", "⛔" in hr.render([r])[0], hr.render([r]))


def case_2_a_session_killed_once_is_counted_once(expect) -> None:
    found = hr.restarts(hr.parse_events(NIGHT))
    written = [(pathlib.Path("a.jsonl"), _utc("2026-12-12T09:57:00")),     # killed by 01:59
               (pathlib.Path("b.jsonl"), _utc("2026-12-12T09:40:00")),     # quiet 19 min before: not running
               (pathlib.Path("c.jsonl"), _utc("2026-12-12T10:02:00")),     # started after the 02:01 boot, killed by 02:02
               (pathlib.Path("d.jsonl"), _utc("2026-12-12T17:30:00"))]     # resumed after the last boot: alive
    killed = [r.killed for r in hr.with_killed(found, written)]
    expect.equal("01:59 killed a; 02:02 killed c and not a again; 09:17 killed none", killed, [("a.jsonl",), ("c.jsonl",), ()])


def case_3_the_lines_say_what_to_do(expect) -> None:
    found = hr.with_killed(hr.restarts(hr.parse_events(NIGHT)), [(pathlib.Path("a.jsonl"), _utc("2026-12-12T09:57:00"))])
    lines = hr.render(found)
    expect("newest first; the restart that killed a session carries the ⛔ and the way to pick it up; the quiet ones do not",
           len(lines) == 3 and "⛔" in lines[2] and "killed 1 session(s)" in lines[2] and "pick them up" in lines[2]
           and not any("⛔" in l for l in lines[:2]), lines)
    expect.equal("no restart in the window says so with the window", hr.render([]), ["restart: none in the last 72 h"])


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
