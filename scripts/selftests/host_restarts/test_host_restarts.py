#!/usr/bin/env python3
"""Cases of host_restarts.py: each boot is one restart with its cause and the time the host went down, a session killed by
one restart is never counted again by the next, a session whose last turn had ended (or a workflow journal) is never
counted as killed, an unexpected shutdown alarms, and the printed lines say what to do.
The events are three Windows Update restarts in the shape `wevtutil qe /f:xml` prints them.
Run: python scripts/self_tests.py --only scripts/selftests/host_restarts/test_host_restarts.py"""
from __future__ import annotations

import datetime as dt
import json
import pathlib
import sys

import selftest_cases
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

hr = selftest_cases.subject(__file__)   # scripts/host_restarts.py

NS = "http://schemas.microsoft.com/win/2004/08/events/event"


def _event(eid: int, at: str, **data: str) -> str:
    fields = "".join(f"<Data Name='{k}'>{v}</Data>" for k, v in data.items())
    return (f"<Event xmlns='{NS}'><System><EventID Qualifiers='32768'>{eid}</EventID>"
            f"<TimeCreated SystemTime='{at}'/></System><EventData>{fields}</EventData></Event>")


def _request(at: str, process: str, reason: str) -> str:
    return _event(1074, at, param1=f"{process} (COLOSSUS)", param3=reason, param5="restart")


#: Three restarts, in UTC: 09:59, 10:02 and 17:17 (01:59, 02:02 and 09:17 at UTC-8, as the case names read them).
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



def _at(name: str, at: str) -> tuple[pathlib.Path, dt.datetime]:
    return pathlib.Path(name), _utc(at)


def case_2_a_session_killed_once_is_counted_once(expect) -> None:
    found = hr.restarts(hr.parse_events(NIGHT))
    written = [_at("a.jsonl", "2026-12-12T09:57:00"),     # killed by 01:59
               _at("b.jsonl", "2026-12-12T09:40:00"),     # quiet 19 min before: not running
               _at("c.jsonl", "2026-12-12T10:02:00"),     # started after the 02:01 boot, killed by 02:02
               _at("d.jsonl", "2026-12-12T17:30:00"),     # resumed after the last boot: alive
               _at("e.jsonl", "2026-12-12T09:58:00")]     # its last turn ended a minute before 01:59
    read: list[str] = []

    def finished(p: pathlib.Path) -> bool:
        read.append(p.name)
        return p.name == "e.jsonl"

    killed = [r.killed for r in hr.with_killed(found, written, finished=finished)]
    expect.equal("01:59 killed a and not the finished e; 02:02 killed c and not a again; 09:17 killed none", killed,
                 [("a.jsonl",), ("c.jsonl",), ()])
    expect.equal("only the transcripts inside a restart's window are read", sorted(read), ["a.jsonl", "c.jsonl", "e.jsonl"])
    quiet = hr.with_killed(found, [_at("e.jsonl", "2026-12-12T09:58:00")], finished=lambda p: True)
    expect("a restart a minute after a subagent returned killed nothing and raises no alarm",
           not any(r.alarm for r in quiet), quiet)


def case_3_the_lines_say_what_to_do(expect) -> None:
    found = hr.with_killed(hr.restarts(hr.parse_events(NIGHT)), [_at("a.jsonl", "2026-12-12T09:57:00")],
                           finished=lambda p: False)
    lines = hr.render(found)
    expect("newest first; the restart that killed a session carries the ⛔ and the way to pick it up; the quiet ones do not",
           len(lines) == 3 and "⛔" in lines[2] and "killed 1 session(s)" in lines[2] and "pick them up" in lines[2]
           and not any("⛔" in l for l in lines[:2]), lines)
    expect.equal("no restart in the window says so with the window", hr.render([]), ["restart: none in the last 72 h"])


def _rec(kind: str, content, stop: str | None = None) -> dict:
    return {"type": kind, "message": {"role": kind, "content": content, "stop_reason": stop}}


def case_4_a_turn_ends_only_with_a_reply_or_a_delivered_result(expect) -> None:
    tool_result = _rec("user", [{"type": "tool_result", "tool_use_id": "t1", "content": "some output"}])
    reply = _rec("assistant", [{"type": "text", "text": "done"}], "end_turn")
    calling = _rec("assistant", [{"type": "text", "text": "next"}, {"type": "tool_use", "id": "t2", "name": "Bash"}],
                   "tool_use")
    delivered = _rec("user", [{"type": "tool_result", "tool_use_id": "t3", "content": hr.STRUCTURED_OUTPUT_DONE}])
    trailer = [{"type": "system", "subtype": "stop_hook_summary"}, {"type": "last-prompt"}, {"type": "cost-state"}]
    expect("an assistant reply that calls no tool ends the turn, whatever bookkeeping records follow it",
           hr.turn_finished([tool_result, reply, *trailer]), None)
    expect("a subagent's StructuredOutput answered ends its turn", hr.turn_finished([calling, delivered, *trailer]), None)
    expect("a tool result the model had not answered is a turn cut off",
           not hr.turn_finished([calling, tool_result, {"type": "api-request"}]), None)
    expect("an assistant message calling a tool is a turn cut off", not hr.turn_finished([tool_result, calling]), None)
    expect("a transcript with no message is not finished", not hr.turn_finished(trailer), None)


def case_5_only_session_transcripts_are_read(expect) -> None:
    root = scratch_dir("host-restarts-")
    workflow = root / "8bfe0b96-67db-41b9-918b-404d415994dd" / "subagents" / "workflows" / "wf_85141e9a-3cd"
    workflow.mkdir(parents=True)
    files = {
        root / "46fcf916-0eb8-4d3c-acdc-4273e582ca02.jsonl": [_rec("assistant", [{"type": "text", "text": "x"}], "end_turn"),
                                                             {"type": "cost-state"}],
        workflow / "agent-a3082bdf38e8ed7dc.jsonl": [_rec("user", [{"type": "tool_result", "content": "partial"}]),
                                                     {"type": "api-request"}],
        workflow / "agent-a11aa85a27996d19d.jsonl": [_rec("user", [{"type": "tool_result",
                                                                   "content": hr.STRUCTURED_OUTPUT_DONE}])],
        workflow / "journal.jsonl": [{"type": "step"}],
    }
    for path, recs in files.items():   # each ends in a line the restart left half written
        text = "".join(json.dumps(r) + "\n" for r in recs) + '{"type": "user", "mess'
        path.write_text(text, encoding="utf-8", newline="\n")
    found = {p.name: hr.transcript_finished(p) for p, _ in hr.transcripts([root])}
    expect.equal("the workflow journal is no session; the finished session and the delivered subagent read finished; the "
                 "subagent waiting on its next call reads cut off (a half-written last line is skipped)", found,
                 {"46fcf916-0eb8-4d3c-acdc-4273e582ca02.jsonl": True, "agent-a3082bdf38e8ed7dc.jsonl": False,
                  "agent-a11aa85a27996d19d.jsonl": True})


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
