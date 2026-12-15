#!/usr/bin/env python3
"""Cases of scripts/pipeline/quota.py (DESIGN-pipeline.md 5.9, the duty S04): a reading that cannot be made is above the
line; above the line every live subject of the account is held QUOTA once, the account's transition journaled once, and
another account's subjects and a terminal subject are left alone; back at `go` every QUOTA hold is released and a hand
hold stays; a QUOTA hold holds no validation. The drift test: no live tool but quota.py decides by budget.py's decision
(a function that calls `budget.current` and compares a decision with `go`).
Run: python scripts/pipeline/cli.py run --cases selftest:scripts/selftests/pipeline/quota/test_quota.py"""
from __future__ import annotations

import ast
import json
import sys

import live_tools
import scratch_repo
import selftest_cases
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

selftest_cases.subject(__file__)   # scripts/pipeline/quota.py: its directory on the path
from pipeline import quota, subject  # noqa: E402  (the module the pipeline's callers import)

REPO = selftest_cases.REPO
E, F = subject.Event, subject.Fact
H = "a" * 40
OWNER = "scripts/pipeline/quota.py"


def _journal(cdir, sid: str, account: str, *more) -> subject.Journal:
    j = subject.Journal(cdir, sid)
    j.record(E(F.SUBMIT, H, data={"branch": sid, "account": account}))
    for e in more:
        j.record(e)
    return j


def case_010_a_reading_that_cannot_be_made_is_above_the_line(expect):
    def broken(*_a):
        raise OSError("the telemetry sink is gone")
    q = quota.check(scratch_dir("quota-unreadable-"), "account1", None, broken)
    expect.equal("unreadable, not go, and it says why", (q.decision, q.go, "telemetry sink is gone" in q.note),
                 ("unreadable", False, True))
    ok = quota.check(scratch_dir("quota-go-"), "account1", None, lambda *a: quota.QuotaRead("go", grant="g"))
    expect.equal("a reading at go is go", (ok.go, ok.grant), (True, "g"))


def case_020_above_the_line_the_account_s_subjects_are_held_once_and_released_at_go(expect):
    cdir = scratch_dir("quota-holds-") / "coord"
    mine = _journal(cdir, "b-mine", "mythos")
    hand = _journal(cdir, "b-hand", "mythos", E(F.HELD, H, data={"why": "the operator's"}))
    other = _journal(cdir, "b-other", "operator")
    done = _journal(cdir, "b-done", "mythos", E(F.LANDED, H))
    above = quota.QuotaRead("hold-day")
    said = quota.ensure_holds(cdir, "mythos", "account1", above)
    again = quota.ensure_holds(cdir, "mythos", "account1", above)
    fold = lambda j: subject.fold(j.subject_id, j.events())  # noqa: E731
    expect.equal("the account's two live subjects are held QUOTA, once; the other account's and the landed one are not",
                 (len(said), again), (2, []))
    expect.equal("the holds by subject", {j.subject_id: sorted(fold(j).holds) for j in (mine, hand, other, done)},
                 {"b-mine": [subject.QUOTA], "b-hand": sorted([subject.HAND, subject.QUOTA]), "b-other": [], "b-done": []})
    expect.equal("a QUOTA hold holds no validation; the hand hold does",
                 (dict(fold(mine).holds_validation), sorted(fold(hand).holds_validation)), ({}, [subject.HAND]))
    rows = [json.loads(x) for x in (cdir / quota.QUOTA_JOURNAL).read_text(encoding="utf-8").splitlines()]
    expect.equal("the account's transition is journaled once", [(r["account"], r["decision"]) for r in rows],
                 [("account1", "hold-day")])
    back = quota.ensure_holds(cdir, "mythos", "account1", quota.QuotaRead("go"))
    expect.equal("back at go: both QUOTA holds released, the hand hold stays",
                 (len(back), {j.subject_id: sorted(fold(j).holds) for j in (mine, hand)}),
                 (2, {"b-mine": [], "b-hand": [subject.HAND]}))
    rows = [json.loads(x) for x in (cdir / quota.QUOTA_JOURNAL).read_text(encoding="utf-8").splitlines()]
    expect.equal("and the return journaled", [r["decision"] for r in rows], ["hold-day", "go"])


def _decides(fn: ast.AST) -> bool:
    nodes = list(ast.walk(fn))
    calls = any(isinstance(n, ast.Call) and isinstance(n.func, ast.Attribute) and n.func.attr == "current"
                and isinstance(n.func.value, ast.Name) and n.func.value.id == "budget" for n in nodes)
    go = any(isinstance(n, ast.Compare) and any(isinstance(c, ast.Constant) and c.value == "go"
                                                for c in [n.left, *n.comparators]) for n in nodes)
    return calls and go


def _deciders(rel: str, source: str) -> list[str]:
    return [f"{rel}#{n.name}" for n in ast.walk(ast.parse(source))
            if isinstance(n, (ast.FunctionDef, ast.AsyncFunctionDef)) and "self_test" not in n.name and _decides(n)]


def case_030_no_live_tool_but_quota_py_decides_by_budget_py_s_decision(expect):
    found = []
    for rel in live_tools.tracked(REPO, (".py",), scratch_repo.git_env()):
        name = rel.rsplit("/", 1)[-1]
        if rel.startswith("scripts/") and "/selftests/" not in rel and not name.startswith("test_") and rel != OWNER:
            found += _deciders(rel, (REPO / rel).read_text(encoding="utf-8"))
    expect.equal("every decision by the quota line is quota.py's", found, [])
    expect.equal("the detection sees a decider and passes a display",
                 _deciders("x.py", "def a():\n    return budget.current()['decision'] == 'go'\n"
                                   "def b():\n    return f\"{budget.current()['decision']}\"\n"), ["x.py#a"])


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
