#!/usr/bin/env python3
"""Cases of next_unit.stall and raise_stall: the loop names a stall when its last units all ended done quickly while it
kept choosing the same one or two units for the same reasons, and stays quiet when any of them ran long, ended short of
done, or the choices varied. The two stalls of record are replayed in their own shape.
Run: python scripts/self_tests.py --only scripts/selftests/orchestrator/next_unit/test_stall.py"""
from __future__ import annotations

import pathlib
import sys
import tempfile

import selftest_cases
from standard_streams import ensure_utf8

nu = selftest_cases.subject(__file__)   # scripts/orchestrator/next_unit.py

ENQUEUE_WHY = "agent work for the enqueue unit: landed by the lane, leads and records to complete: q1, q2"
WAVE_WHY = "a fix-lane wave between campaign waves (PB3160 ready)"
CAMPAIGN_WHY = "campaign PB3160: 2 ready note(s): PB4696, PB7009"


def _unit(unit: str, why: str, seconds: float = 200.0, outcome: str = "done", at: str = "2026-12-11T13:00") -> dict:
    return {"unit": unit, "reason": why, "duration_s": seconds, "handoff_outcome": outcome, "started_at": at}


def _run(n: int, *pairs: tuple[str, str]) -> list[dict]:
    """`n` quick done units cycling through `pairs`."""
    return [_unit(*pairs[i % len(pairs)]) for i in range(n)]


def case_000_an_enqueue_unit_chosen_again_and_again_is_a_stall(expect):
    what = nu.stall(_run(nu.STALL_WINDOW, ("enqueue", ENQUEUE_WHY)))
    expect(f"an enqueue unit chosen {nu.STALL_WINDOW} times for the same attempts is named a stall",
           what is not None and "enqueue (" in what and f"last {nu.STALL_WINDOW} units" in what, repr(what))


def case_001_a_wave_and_a_campaign_alternating_quickly_is_a_stall(expect):
    what = nu.stall(_run(nu.STALL_WINDOW, ("wave", WAVE_WHY), ("campaign", CAMPAIGN_WHY)))
    expect("a wave and a campaign alternating, each over in minutes, is named a stall",
           what is not None and "wave (" in what and "campaign (" in what, repr(what))


def case_002_a_unit_that_ran_long_is_no_stall(expect):
    history = _run(nu.STALL_WINDOW, ("wave", WAVE_WHY), ("campaign", CAMPAIGN_WHY))
    history[2]["duration_s"] = nu.STALL_MAX_S
    what = nu.stall(history)
    expect("a unit in the window that ran a fleet (STALL_MAX_S or longer) means work moved", what is None, repr(what))


def case_003_a_unit_that_ended_short_of_done_is_no_stall(expect):
    history = _run(nu.STALL_WINDOW, ("enqueue", ENQUEUE_WHY))
    history[-1]["handoff_outcome"] = "split"
    what = nu.stall(history)
    expect("a split or failed unit is the circuit breaker's, not a stall", what is None, repr(what))


def case_004_varied_choices_are_no_stall(expect):
    history = _run(nu.STALL_WINDOW, ("wave", WAVE_WHY), ("campaign", CAMPAIGN_WHY), ("enqueue", ENQUEUE_WHY))
    what = nu.stall(history)
    expect(f"more than {nu.STALL_DISTINCT} distinct unit types in the window is no stall", what is None, repr(what))


def case_005_a_short_history_is_no_stall(expect):
    expect("fewer units than the window names nothing",
           nu.stall(_run(nu.STALL_WINDOW - 1, ("enqueue", ENQUEUE_WHY))) is None)
    expect("no history names nothing", nu.stall([]) is None)


def case_006_a_stall_is_named_once_while_its_message_stays_open(expect):
    import mailbox
    history = _run(nu.STALL_WINDOW, ("enqueue", ENQUEUE_WHY))
    with tempfile.TemporaryDirectory() as tmp:
        cdir = pathlib.Path(tmp)
        lane = mailbox.account_lane
        mailbox.account_lane = lambda _c, _e=None: "operator"
        try:
            nu.raise_stall(cdir, history)
            nu.raise_stall(cdir, history)
            nu.raise_stall(cdir, history[:-1])
        finally:
            mailbox.account_lane = lane
        open_msgs = mailbox.listing(cdir, "operator")
        expect("one open message for one stall, however often it is seen", len(open_msgs) == 1, str(len(open_msgs)))
        m = open_msgs[0] if open_msgs else {}
        expect("the message comes from the loop and names the choice",
               m.get("from") == "loop" and m.get("kind") == "question" and "enqueue (" in m.get("body", ""), repr(m))


def case_007_reasons_naming_different_notes_are_one_stall(expect):
    history = [_unit("campaign" if i % 2 else "wave", f"{CAMPAIGN_WHY if i % 2 else WAVE_WHY} PB{7100 + i}")
               for i in range(nu.STALL_WINDOW)]
    what = nu.stall(history)
    expect("a wave and a campaign whose reasons name other notes each time are still one stall", what is not None,
           repr(what))


def case_008_a_long_stall_line_still_makes_one_well_formed_message(expect):
    import mailbox
    history = _run(nu.STALL_WINDOW, ("enqueue", ENQUEUE_WHY + ", " + ", ".join(f"q{i}" for i in range(400))))
    with tempfile.TemporaryDirectory() as tmp:
        cdir = pathlib.Path(tmp)
        lane = mailbox.account_lane
        mailbox.account_lane = lambda _c, _e=None: "operator"
        try:
            nu.raise_stall(cdir, history)
        finally:
            mailbox.account_lane = lane
        msgs = mailbox.listing(cdir, "operator")
        body = msgs[0].get("body", "") if msgs else ""
        expect("a stall line longer than the mailbox's body limit is cut to fit, never refused",
               len(msgs) == 1 and 0 < len(body) <= mailbox.BODY_MAX, f"{len(msgs)} message(s), body {len(body)}")


def case_009_a_message_that_cannot_be_written_never_fails_the_choice(expect):
    import mailbox
    history = _run(nu.STALL_WINDOW, ("enqueue", ENQUEUE_WHY))
    send = mailbox.send

    def _refuse(*_a, **_k):
        raise mailbox.Malformed("refused")
    mailbox.send = _refuse
    try:
        nu.raise_stall(pathlib.Path(tempfile.gettempdir()), history)
        ok = True
    except Exception as e:  # noqa: BLE001  (the case asserts nothing escapes)
        ok = repr(e)
    finally:
        mailbox.send = send
    expect("a refused message is said on stderr and the choice goes on", ok is True, str(ok))


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
