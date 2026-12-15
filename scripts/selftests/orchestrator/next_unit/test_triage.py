#!/usr/bin/env python3
"""Properties of next_unit.triage, the one reading of the landing lane's survey that replaced the resume unit: over
generated surveys, every DECISION row of this account lands in exactly one class (decide, abandon, finisher, job_holds,
lane_closes, answered), no foreign row in any, a recorded ABANDONED row is never put to a unit, a finisher's row never
asked, a row a job has never asked, only a PARKED row asked (DESIGN-landing-pipeline.md section 7.4), a row a done
decide unit had at the same tip never asked again, the same branch at a new tip asked again, and the LANDED count is
this account's. Then the choice built on it: `decide` only while a parked row waits, and the housekeeping only while
there is something to remove.
Run: python scripts/self_tests.py --only scripts/selftests/orchestrator/next_unit/test_triage.py"""
from __future__ import annotations

import random
import sys

import selftest_cases
from standard_streams import ensure_utf8

nu = selftest_cases.subject(__file__)   # scripts/orchestrator/next_unit.py

STATES = ("DECISION", "LANDED", "IN FLIGHT", "WAITING TO LAND", "WAITING FOR REVIEW", "ENQUEUED", "BOUNCED", "READY")
SEED = 20261209


def _survey(rng: random.Random, n: int) -> tuple[list[dict], set[str], set[str], set[str]]:
    """A generated survey of `n` rows, the recorded-ABANDONED branches, the answered `branch@tip` keys and the branches a
    job has."""
    rows, abandoned, answered, working = [], set(), set(), set()
    for i in range(n):
        row = {"name": f"b{i}", "state": rng.choice(STATES), "tip": f"t{rng.randrange(3)}",
               "finisher": rng.random() < 0.3, "parked": rng.random() < 0.7}
        if rng.random() < 0.2:
            row["foreign"] = rng.choice(("OTHER ACCOUNT", "OWNER UNKNOWN"))
        if rng.random() < 0.2:
            abandoned.add(row["name"])
        if rng.random() < 0.3:
            answered.add(f"{row['name']}@{row['tip'] if rng.random() < 0.7 else 'old'}")
        if rng.random() < 0.2:
            working.add(row["name"])
        rows.append(row)
    return rows, abandoned, answered, working


def _generated(count: int = 300):
    rng = random.Random(SEED)
    for _ in range(count):
        rows, abandoned, answered, working = _survey(rng, rng.randrange(0, 12))
        asked: list[list[str]] = []
        jobs_asked: list[list[str]] = []

        def records(names: list[str], _ab=abandoned, _asked=asked) -> dict[str, str]:
            _asked.append(list(names))
            return {b: "PB1" for b in names if b in _ab}

        def jobs_have(names: list[str], _w=working, _asked=jobs_asked) -> dict[str, str]:
            _asked.append(list(names))
            return {b: f"decide-{b}" for b in names if b in _w}

        yield (rows, abandoned, answered, (working, jobs_asked), asked,
               nu.triage(rows, answered, records, jobs_have=jobs_have))


def _no_job(names: list[str]) -> dict[str, str]:
    return {}


def case_010_every_own_decision_row_is_in_exactly_one_class(expect):
    bad = []
    for rows, _ab, _an, _jobs, _asked, t in _generated():
        own = [r for r in rows if r["state"] == "DECISION" and not r.get("foreign")]
        placed = ([k.split("@")[0] for k in t.decide] + t.abandon + t.finisher + t.job_holds + t.lane_closes
                  + [k.split("@")[0] for k in t.answered + t.pending])
        if sorted(placed) != sorted(r["name"] for r in own):
            bad.append((rows, t))
    expect.equal("over 300 generated surveys, the classes partition this account's DECISION rows", bad[:1], [])


def case_020_no_foreign_row_and_no_other_state_is_classed(expect):
    bad = []
    for rows, _ab, _an, _jobs, _asked, t in _generated():
        foreign = {r["name"] for r in rows if r.get("foreign") or r["state"] != "DECISION"}
        placed = ({k.split("@")[0] for k in t.decide + t.answered + t.pending} | set(t.abandon) | set(t.finisher)
                  | set(t.job_holds) | set(t.lane_closes))
        if placed & foreign:
            bad.append(sorted(placed & foreign))
        if t.landed != sum(r["state"] == "LANDED" and not r.get("foreign") for r in rows):
            bad.append(("landed", t.landed))
    expect.equal("another account's row, and a row in any state but DECISION, is never classed; LANDED counts this "
                 "account's rows only", bad[:1], [])


def case_030_the_precedence_of_the_classes(expect):
    bad = []
    for rows, abandoned, answered, (working, jobs_asked), asked, t in _generated():
        by = {r["name"]: r for r in rows}
        for name in t.abandon:
            if name not in abandoned:
                bad.append(("abandon without a record", name))
        for key in t.decide:
            name = key.split("@")[0]
            r = by[name]
            if (name in abandoned or r["finisher"] or name in working or not r["parked"] or key in answered
                    or key != f"{name}@{r['tip']}"):
                bad.append(("asked", key))
        for name in t.finisher:
            if name in abandoned or not by[name]["finisher"]:
                bad.append(("finisher", name))
        for name in t.job_holds:
            if name in abandoned or by[name]["finisher"] or name not in working:
                bad.append(("a job's", name))
        for name in t.lane_closes:
            if name in abandoned or by[name]["finisher"] or name in working or by[name]["parked"]:
                bad.append(("the lane's", name))
        for key in t.answered:
            if key not in answered or not by[key.split("@")[0]]["parked"]:
                bad.append(("answered", key))
        decisions = sorted(r["name"] for r in rows if r["state"] == "DECISION" and not r.get("foreign"))
        for what, got in (("records", asked), ("jobs", jobs_asked)):
            if got and sorted(got[0]) != decisions:
                bad.append((f"{what} asked for", got))
            if len(got) > 1:
                bad.append((f"{what} read more than once", len(got)))
    expect.equal("a recorded ABANDONED row goes to the housekeeping first, a finisher's row is never asked, nor a row a "
                 "job has, nor a row the survey does not read parked (the lane's), a row a done decide unit had at this "
                 "tip is never asked again, a question names the row AT its tip, and the register and the job records "
                 "are each read once for every DECISION row", bad[:1], [])


def case_040_a_moved_tip_is_a_new_question(expect):
    row = {"name": "w1", "state": "DECISION", "tip": "t2", "finisher": False, "parked": True}
    t = nu.triage([row], {"w1@t1"}, lambda names: {}, jobs_have=_no_job)
    expect.equal("answered at t1, now at t2: asked again", (t.decide, t.answered), (["w1@t2"], []))
    t = nu.triage([row], {"w1@t2"}, lambda names: {}, jobs_have=_no_job)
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
                 {"landed": 3, "shelved": 0, "abandon": ["z"]})
    shelved = nu.triage([{"name": "train-1", "state": "SHELVED", "tip": "t"}, {"name": "train-2", "state": "SHELVED"},
                         {"name": "train-3", "state": "SHELVED", "foreign": "OTHER ACCOUNT"}],
                        set(), lambda names: {}, jobs_have=lambda names: {})
    expect.equal("a train that is over (SHELVED) is housekeeping's: removed by `--apply`, never a decide unit's row",
                 (nu.housekeeping(shelved), shelved.decide), ({"landed": 0, "shelved": 2, "abandon": []}, []))
    kept = nu.triage([{"name": "train-1", "state": "SHELVED", "takers": ["w1a-branch"]}], set(), lambda names: {},
                     jobs_have=lambda names: {})
    expect.equal("... but not one whose own commits a member still takes: `--apply` keeps it, so nothing is run for it",
                 nu.housekeeping(kept), {})


def case_070_the_planner_continues_rule_has_one_home(expect):
    import pathlib
    import plan_wave
    import prune_worktrees as pw
    import reports
    from pipeline import lane_import
    expect.equal("plan_wave reads the fold's unfinished (lane_import.unfinished) and defines none: one rule, no copy",
                 (hasattr(plan_wave, "unfinished"), hasattr(reports, "unfinished"), plan_wave.lane_import is lane_import),
                 (False, False, True))

    class _R:   # what the fold reads of a Report: its status, head, handed gate's state, a lane's turn-back
        def __init__(self, status, gate_state="NONE", turned_back=None):
            self.status, self.gate_state, self.turned_back = status, gate_state, turned_back
            self.head, self.base, self.branch = "1" * 9, "2" * 9, "b"
            self.account, self.ready_check, self.review = None, None, None

    # a handed gate is a GATE-PENDING report's alone (Report.gate_state is NONE for every other status)
    got = {(st, g): lane_import.unfinished(_R(st, g if st == "GATE-PENDING" else "NONE"))
           for st in ("DONE", "SPLIT", "NOT STARTED", "GATE-PENDING", "BLOCKED") for g in ("NONE", "RUNNING", "ENDED", "GREEN")}
    want = {k: k[0] in ("SPLIT", "NOT STARTED") or (k[0] == "GATE-PENDING" and k[1] in ("RUNNING", "ENDED")) for k in got}
    expect.equal("unfinished: SPLIT or NOT STARTED, or a handed gate RUNNING or ENDED (a GATE-PENDING one gone red)",
                 got, want)
    expect.equal("... but a SPLIT a lane turned back (any heading of reports.TURN_BACKS) is the lane's finisher job's, "
                 "never the planner's to continue",
                 [lane_import.unfinished(_R("SPLIT", "NONE", h)) for h in reports.TURN_BACKS],
                 [False] * len(reports.TURN_BACKS))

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
    t = nu.triage([{"name": "w1", "state": "DECISION", "tip": "t1", "finisher": False, "parked": True}], {"w1@t1"},
                  lambda names: {}, jobs_have=_no_job)
    expect.equal("an answered row still DECISION at its tip is held, and asks no unit", (t.answered, nu.decide_choice(t)),
                 (["w1@t1"], None))


def case_090_only_a_parked_row_is_the_decide_unit_s(expect):
    closes = {"name": "w1", "state": "DECISION", "tip": "t1", "finisher": False, "parked": False}
    parked = {"name": "w2", "state": "DECISION", "tip": "t2", "finisher": False, "parked": True}
    t = nu.triage([closes, parked], set(), lambda names: {}, jobs_have=_no_job)
    expect.equal("a finished branch whose tip the landing lane closes (not parked) asks no unit; a parked one is asked",
                 (t.lane_closes, t.decide), (["w1"], ["w2@t2"]))
    t = nu.triage([closes, parked], {"w2@t2"}, lambda names: {}, jobs_have=lambda names: {"w2": "decide-w2-t2"})
    expect.equal("a parked row a job has (the decide unit's FINISH) is the job's: neither asked nor held for the operator",
                 (t.job_holds, t.decide, t.answered, nu.decide_choice(t)), (["w2"], [], [], None))


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
