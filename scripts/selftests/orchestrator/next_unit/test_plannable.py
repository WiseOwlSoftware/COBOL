#!/usr/bin/env python3
"""Cases of the campaign rule's plannability: a lead is ready only when the planner can plan one of its ready notes, so
a campaign whose ready notes all await landing, wait on a collision or are held starts no unit, and the choice says why.
The planner is a seam here (`planner`); the planner's own reading is selftests/orchestrator/plan_wave/test_plannable.py.
Run: python scripts/self_tests.py --only scripts/selftests/orchestrator/next_unit/test_plannable.py"""
from __future__ import annotations

import datetime as dt
import pathlib
import sys
import tempfile

import selftest_cases
from standard_streams import ensure_utf8

nu = selftest_cases.subject(__file__)   # scripts/orchestrator/next_unit.py
import plan_wave  # noqa: E402

AWAITING = plan_wave.Plannable((), "the plan places no group: 8 note(s) await landing on 3 unlanded branch(es) (b1, b2, b3)")
COLLIDING = plan_wave.Plannable((), "the plan places no group: 2 note(s) wait (PB1: held by running work)")
PLAN = plan_wave.Plannable(("PB5",), "")
NOW = dt.datetime(2026, 12, 12, 18, 0, tzinfo=dt.timezone.utc)


def _lane(*ready: str) -> dict:
    return {"state": "ready", "ready": list(ready), "notes": []}


def _planner(answers: dict, asked: list):
    def ask(lead):
        asked.append(lead)
        return answers[lead]
    return ask


def case_000_ready_notes_that_all_await_landing_start_no_campaign_unit(expect):
    lanes = {"PB3160": _lane("PB4696", "PB7009")}
    asked: list[str] = []
    c = nu.campaign_choice(lanes, [], None, None, _planner({"PB3160": AWAITING}, asked))
    expect.equal("the planner is asked of the lead", asked, ["PB3160"])
    expect.equal("a lead the planner places no group for starts no campaign unit: the fix lane's wave", c["unit"], "wave")
    expect("the reason carries the planner's reason", "await landing on 3 unlanded branch(es)" in c["reason"], c["reason"])
    expect.equal("the lane reads waiting, for the record and the starvation measure", (c["campaign"], lanes["PB3160"]["state"]),
                 ("waiting", "waiting"))


def case_010_ready_notes_that_all_collide_start_no_campaign_unit(expect):
    lanes = {"PB6561": _lane("PB6581")}
    c = nu.campaign_choice(lanes, [], None, None, _planner({"PB6561": COLLIDING}, []))
    expect.equal("a lead whose ready notes wait on running work starts no campaign unit", c["unit"], "wave")
    expect("the reason names the notes' wait", "PB1: held by running work" in c["reason"], c["reason"])


def case_020_a_plannable_lead_runs(expect):
    c = nu.campaign_choice({"PB3160": _lane("PB5")}, [], None, None, _planner({"PB3160": PLAN}, []))
    expect.equal("a lead the planner can plan runs its campaign unit", (c["unit"], c["cluster"], c["campaign"]),
                 ("campaign", "PB3160", "run"))


def case_030_the_leads_are_asked_in_turn_order_and_the_first_plannable_runs(expect):
    lanes = {"A": _lane("PB1"), "B": _lane("PB2"), "C": _lane("PB3")}
    asked: list[str] = []
    history = [{"unit": "campaign", "cluster": "A"}, {"unit": "wave"}, {"unit": "campaign", "cluster": "B"}, {"unit": "wave"}]
    c = nu.campaign_choice(lanes, history, None, None, _planner({"A": PLAN, "B": PLAN, "C": AWAITING}, asked))
    expect.equal("C ran least recently, is unplannable, and the next lead runs", (c["unit"], c["cluster"]), ("campaign", "A"))
    expect.equal("the leads after the chosen one are never asked", asked, ["C", "A"])
    expect.equal("only the unplannable lead is waiting", {k: v["state"] for k, v in lanes.items()},
                 {"A": "ready", "B": "ready", "C": "waiting"})


def case_040_campaign_only_idles_when_no_lead_is_plannable(expect):
    c = nu.campaign_choice({"PB3160": _lane("PB5")}, [], None, {"reason": "owner priority"},
                           _planner({"PB3160": AWAITING}, []))
    expect.equal("campaign only and nothing plannable: idle, never a fix-lane wave", c["unit"], "idle")


def case_050_a_planner_that_cannot_read_leaves_the_register_deciding_and_says_so(expect):
    c = nu.campaign_choice({"PB3160": _lane("PB5")}, [], None, None, _planner({"PB3160": None}, []))
    expect.equal("an unread plan is no plannability finding: the lead runs", c["unit"], "campaign")
    expect("and the reason says the planner could not be read", "the planner could not be read" in c["reason"], c["reason"])


def case_060_no_planner_is_the_register_alone(expect):
    c = nu.campaign_choice({"PB3160": _lane("PB5")}, [], None, None, None)
    expect.equal("with no planner (a fixture register) the register decides", c["unit"], "campaign")
    expect("with no mention of the planner", "planner" not in c["reason"], c["reason"])


def case_070_the_plannability_decides_through_the_whole_choice(expect):
    with tempfile.TemporaryDirectory() as tmp:
        root = pathlib.Path(tmp)
        work_dir = root / "Work"
        work_dir.mkdir()
        for nid in ("PB9501", "PB9502"):
            (work_dir / f"{nid}.md").write_text(
                f'---\ntitle: "{nid} - step"\nid: {nid}\nkind: defect\nstatus: open\narea: build/ci\nwrong_answer: false\n'
                f"process_only: true\nblocked_by: []\ncluster: [PB9500]\n---\n\n# {nid}\n", encoding="utf-8", newline="\n")
        cdir = root / "coord"
        cdir.mkdir()
        asked: list[str] = []
        stuck = nu.choose(None, cdir, NOW, ["PB9500"], work_dir, None, _planner({"PB9500": AWAITING}, asked))
        expect.equal("the register says ready, the planner says awaiting landing: a wave, the lane recorded waiting",
                     (stuck["unit"], stuck["campaigns"], asked), ("wave", {"PB9500": "waiting"}, ["PB9500"]))
        expect.equal("and no starvation is recorded for a lead that is not ready", stuck["starved"], [])
        run = nu.choose(None, cdir, NOW, ["PB9500"], work_dir, None, _planner({"PB9500": PLAN}, []))
        expect.equal("the planner plans it: the campaign unit runs, the lane recorded ready",
                     (run["unit"], run["cluster"], run["campaigns"]), ("campaign", "PB9500", {"PB9500": "ready"}))


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
