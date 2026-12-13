#!/usr/bin/env python3
"""Cases of landing_states.py (DESIGN-landing-pipeline.md sections 7.4 and 7.5): the states table's drift test (every
state the branch survey can return has an owner, an exit, a deadline and a recovery) and the rule of evidence, replayed
on the recorded abandon of a8a2e744f9 (`decision-class-20261212` of `scripts/selftests/orchestrator/jobs/fixtures.py`).
Run: python scripts/self_tests.py --only scripts/selftests/orchestrator/landing_states/test_landing_states.py"""
from __future__ import annotations

import dataclasses
import importlib.util
import sys
from pathlib import Path

import selftest_cases
from standard_streams import ensure_utf8

ls = selftest_cases.subject(__file__)   # scripts/orchestrator/landing_states.py
import prune_worktrees  # noqa: E402

def _incidents() -> dict[str, dict]:
    """The jobs cases' recorded incidents, read from their fixtures module (one copy of each record)."""
    path = Path(__file__).resolve().parents[1] / "jobs" / "fixtures.py"
    spec = importlib.util.spec_from_file_location("jobs_fixtures", path)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod.INCIDENTS


def case_010_every_survey_state_has_an_owner_an_exit_a_deadline_and_a_recovery(expect):
    missing = [s for s in prune_worktrees.STATES if s not in ls.STATES]
    expect.equal("every state prune_worktrees.lifecycle can return is a row of the table (rule 6)", missing, [])
    ownerless = [name for name, st in ls.STATES.items()
                 if not st.terminal and not (st.owner and st.leaves_on and st.past_deadline)]
    expect.equal("every non-terminal state names its owner step, the fact that ends it and what happens past its deadline",
                 ownerless, [])
    expect("the design's states the lanes add are rows too",
           all(s in ls.STATES for s in ("in a train", "FINDINGS", "the tip is past the report's head", "PARKED")))


@dataclasses.dataclass
class Review:
    verdict: str
    sha: str

    def covers(self, tip):
        return bool(tip) and (tip.startswith(self.sha) or self.sha.startswith(tip))


@dataclasses.dataclass
class Rep:
    lead: str
    head: str | None
    review: Review | None
    path: Path
    finished: bool = True
    ready: bool = False
    members: tuple = ()
    lead_terminal: bool = False


@dataclasses.dataclass
class Row:
    name: str
    tip: str
    report: Rep | None
    state: str = "DECISION"
    report_since: list | None = None
    named: tuple = ()
    abandoned: str = ""


def case_020_replay_the_abandon_of_a_clean_green_branch_is_refused_without_the_owner_s_words(expect):
    inc = _incidents()["decision-class-20261212"]["abandon"]
    kept, taken = inc["kept"], inc["taken"]
    report = Path(__file__)
    rows = [Row(kept["branch"], kept["tip"], Rep(inc["note"], kept["tip"], Review("CLEAN", kept["tip"]), report)),
            Row(taken["branch"], taken["tip"], Rep(inc["note"], None, None, report, finished=False))]
    green = {kept["branch"]: kept["green"], taken["branch"]: taken["green"]}
    ev = [ls.row_evidence(r, lambda r: green[r.name]) for r in rows]
    expect.equal("prefer reads rows 1 and 2 (a CLEAN stamp and a GREEN gate at the tip) and keeps the first",
                 [e.branch for e in ls.prefer(reversed(ev))], [kept["branch"], taken["branch"]])
    refusal = prune_worktrees.abandon_refused(rows[0], rows, None, lambda r: green[r.name])
    expect("abandoning the higher-ranked branch is refused, naming both branches' evidence",
           refusal is not None and kept["branch"] in refusal and taken["branch"] in refusal and "--owner" in refusal, refusal)
    expect.equal("the owner's words let it through", prune_worktrees.abandon_refused(rows[0], rows, "the owner said so",
                                                                                      lambda r: green[r.name]), None)
    expect.equal("abandoning the lower-ranked branch is not refused",
                 prune_worktrees.abandon_refused(rows[1], rows, None, lambda r: green[r.name]), None)


def case_030_the_order_is_first_difference_wins(expect):
    a = ls.Evidence("a", green_at_tip=True, report_at=5.0)
    b = ls.Evidence("b", finished_at_tip=True, ready_at_tip=True, report_at=1.0)
    c = ls.Evidence("c", report_at=0.5)
    d = ls.Evidence("d")
    expect.equal("a GREEN gate outranks a finished report; a finished report outranks the older report; no report is last",
                 [e.branch for e in ls.prefer([d, c, b, a])], ["a", "b", "c", "d"])
    e = ls.Evidence("e", report_at=2.0)
    expect.equal("between two with nothing else, the older report wins", [x.branch for x in ls.prefer([e, c])], ["c", "e"])


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
