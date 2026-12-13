#!/usr/bin/env python3
"""Properties of next_unit.triage, the one reading of the landing lane's survey that replaced the resume unit: over
generated surveys, every DECISION row of this account lands in exactly one class (decide, abandon, finisher,
answered), no foreign row in any, a recorded ABANDONED row is never put to a unit, a finisher's row never asked, a
row a done decide unit had at the same tip never asked again, the same branch at a new tip asked again, and the
LANDED count is this account's. Then the choice built on it: `decide` only while a row needs a judgment, and the
housekeeping only while there is something to remove.
Run: python scripts/self_tests.py --only scripts/selftests/orchestrator/next_unit/test_triage.py"""
from __future__ import annotations

import random
import sys

import selftest_cases
from standard_streams import ensure_utf8

nu = selftest_cases.subject(__file__)   # scripts/orchestrator/next_unit.py

STATES = ("DECISION", "LANDED", "IN FLIGHT", "WAITING TO LAND", "WAITING FOR REVIEW", "ENQUEUED", "BOUNCED", "READY")
SEED = 20261209


def _survey(rng: random.Random, n: int) -> tuple[list[dict], set[str], set[str]]:
    """A generated survey of `n` rows, the recorded-ABANDONED branches and the answered `branch@tip` keys."""
    rows, abandoned, answered = [], set(), set()
    for i in range(n):
        row = {"name": f"b{i}", "state": rng.choice(STATES), "tip": f"t{rng.randrange(3)}",
               "finisher": rng.random() < 0.3}
        if rng.random() < 0.2:
            row["foreign"] = rng.choice(("OTHER ACCOUNT", "OWNER UNKNOWN"))
        if rng.random() < 0.2:
            abandoned.add(row["name"])
        if rng.random() < 0.3:
            answered.add(f"{row['name']}@{row['tip'] if rng.random() < 0.7 else 'old'}")
        rows.append(row)
    return rows, abandoned, answered


def _generated(count: int = 300):
    rng = random.Random(SEED)
    for _ in range(count):
        rows, abandoned, answered = _survey(rng, rng.randrange(0, 12))
        asked: list[list[str]] = []

        def records(names: list[str], _ab=abandoned, _asked=asked) -> dict[str, str]:
            _asked.append(list(names))
            return {b: "PB1" for b in names if b in _ab}

        yield rows, abandoned, answered, asked, nu.triage(rows, answered, records)


def case_010_every_own_decision_row_is_in_exactly_one_class(expect):
    bad = []
    for rows, _ab, _an, _asked, t in _generated():
        own = [r for r in rows if r["state"] == "DECISION" and not r.get("foreign")]
        placed = ([k.split("@")[0] for k in t.decide] + t.abandon + t.finisher + [k.split("@")[0] for k in t.answered])
        if sorted(placed) != sorted(r["name"] for r in own):
            bad.append((rows, t))
    expect.equal("over 300 generated surveys, the four classes partition this account's DECISION rows", bad[:1], [])


def case_020_no_foreign_row_and_no_other_state_is_classed(expect):
    bad = []
    for rows, _ab, _an, _asked, t in _generated():
        foreign = {r["name"] for r in rows if r.get("foreign") or r["state"] != "DECISION"}
        placed = {k.split("@")[0] for k in t.decide + t.answered} | set(t.abandon) | set(t.finisher)
        if placed & foreign:
            bad.append(sorted(placed & foreign))
        if t.landed != sum(r["state"] == "LANDED" and not r.get("foreign") for r in rows):
            bad.append(("landed", t.landed))
    expect.equal("another account's row, and a row in any state but DECISION, is never classed; LANDED counts this "
                 "account's rows only", bad[:1], [])


def case_030_the_precedence_of_the_classes(expect):
    bad = []
    for rows, abandoned, answered, asked, t in _generated():
        by = {r["name"]: r for r in rows}
        for name in t.abandon:
            if name not in abandoned:
                bad.append(("abandon without a record", name))
        for key in t.decide:
            name = key.split("@")[0]
            r = by[name]
            if name in abandoned or r["finisher"] or key in answered or key != f"{name}@{r['tip']}":
                bad.append(("asked", key))
        for name in t.finisher:
            if name in abandoned or not by[name]["finisher"]:
                bad.append(("finisher", name))
        for key in t.answered:
            if key not in answered:
                bad.append(("answered", key))
        if asked and sorted(asked[0]) != sorted(r["name"] for r in rows if r["state"] == "DECISION" and not r.get("foreign")):
            bad.append(("records asked for", asked))
        if len(asked) > 1:
            bad.append(("records read more than once", len(asked)))
    expect.equal("a recorded ABANDONED row goes to the housekeeping first, a finisher's row is never asked, a row a done "
                 "decide unit had at this tip is never asked again, a question names the row AT its tip, and the "
                 "register is read once for every DECISION row", bad[:1], [])


def case_040_a_moved_tip_is_a_new_question(expect):
    row = {"name": "w1", "state": "DECISION", "tip": "t2", "finisher": False}
    t = nu.triage([row], {"w1@t1"}, lambda names: {})
    expect.equal("answered at t1, now at t2: asked again", (t.decide, t.answered), (["w1@t2"], []))
    t = nu.triage([row], {"w1@t2"}, lambda names: {})
    expect.equal("answered at t2, still at t2: not asked", (t.decide, t.answered), ([], ["w1@t2"]))


def case_050_answered_keys_come_from_done_decide_units_only(expect):
    history = [{"unit": "decide", "handoff_outcome": "done", "decision_rows": ["a@1", "b@2"]},
               {"unit": "decide", "handoff_outcome": "failed", "decision_rows": ["c@3"]},
               {"unit": "decide", "handoff_outcome": "synthesized (missing)", "decision_rows": ["d@4"]},
               {"unit": "wave", "handoff_outcome": "done", "decision_rows": ["e@5"]},
               {"unit": "decide", "handoff_outcome": "done"}]
    expect.equal("a failed, killed or other unit answered nothing", nu.answered_keys(history), {"a@1", "b@2"})


def case_060_the_choice_and_the_housekeeping(expect):
    none = nu.Triage(decide=[], abandon=[], finisher=["f"], answered=["a@1"], landed=0)
    expect.equal("nothing to decide: no decide unit", nu.decide_choice(none), None)
    expect.equal("nothing to remove: no housekeeping", nu.housekeeping(none), {})
    expect.equal("no survey: neither", (nu.decide_choice(None), nu.housekeeping(None)), (None, {}))
    some = nu.Triage(decide=["x@1", "y@2"], abandon=["z"], finisher=[], answered=["a@1"], landed=3)
    c = nu.decide_choice(some)
    expect.equal("a decide unit names its rows, and says what stays for the operator",
                 (c["unit"], c["decision_rows"], "1 answered before, still DECISION, held for the operator" in c["reason"]),
                 ("decide", ["x@1", "y@2"], True))
    expect.equal("the housekeeping names the LANDED count and the recorded branches", nu.housekeeping(some),
                 {"landed": 3, "abandon": ["z"]})


def case_070_the_planner_continues_rule_has_one_home(expect):
    import pathlib
    import plan_wave
    import prune_worktrees as pw
    import reports
    expect.equal("plan_wave's unfinished IS reports.unfinished (one rule, no copy)", plan_wave.unfinished is reports.unfinished, True)

    class _R:   # what unfinished reads of a Report: its status, its handed gate's state and a lane's turn-back
        def __init__(self, status, gate_state="NONE", turned_back=None):
            self.status, self.gate_state, self.turned_back = status, gate_state, turned_back

    got = {(st, g): reports.unfinished(_R(st, g)) for st in ("DONE", "SPLIT", "NOT STARTED", "GATE-PENDING", "BLOCKED")
           for g in ("NONE", "RUNNING", "ENDED", "GREEN")}
    want = {k: k[0] in ("SPLIT", "NOT STARTED") or k[1] in ("RUNNING", "ENDED") for k in got}
    expect.equal("unfinished: SPLIT or NOT STARTED, or a handed gate RUNNING or ENDED (a GATE-PENDING one gone red)",
                 got, want)
    expect.equal("... but a SPLIT a lane turned back (any heading of reports.TURN_BACKS) is the lane's finisher job's, "
                 "never the planner's to continue",
                 [reports.unfinished(_R("SPLIT", "NONE", h)) for h in reports.TURN_BACKS], [False] * 4)

    def _row(rep=None, named=(), state="DECISION"):
        return pw.Row("w1", "UNLANDED", [], [], 2, "wt", None, 0, 600.0, "x", report=rep, state=state, tip="t1",
                      named=tuple(named))

    def _rep(unfinished, lead_terminal=False, status="SPLIT"):
        return reports.IndexedReport(pathlib.Path("w1a-PB1-report.md"), status, "PB1", lead_terminal, 60.0,
                                     unfinished=unfinished)

    bad = []
    for unf in (False, True):
        for term in (False, True):
            for named in ((), ("PB9",)):
                for rep in (None, _rep(unf, term)):
                    r = _row(rep, named)
                    want = (unf and not term) if rep is not None else bool(named)
                    if pw.finisher_answers(r) != want or reports.planner_continues(rep, r.named) != want:
                        bad.append((rep and (unf, term), named))
    expect.equal("finisher_answers is planner_continues for a DECISION row: an unfinished report with an open lead, or no "
                 "report and commits naming an open note (the killed agent's WIP)", bad, [])
    expect.equal("a row in another state is no finisher's DECISION", pw.finisher_answers(_row(None, ("PB9",), "IN FLIGHT")),
                 False)


def case_080_an_answered_row_is_held_in_every_choice(expect):
    t = nu.triage([{"name": "w1", "state": "DECISION", "tip": "t1", "finisher": False}], {"w1@t1"}, lambda names: {})
    expect.equal("an answered row still DECISION at its tip is held, and asks no unit", (t.answered, nu.decide_choice(t)),
                 (["w1@t1"], None))


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
