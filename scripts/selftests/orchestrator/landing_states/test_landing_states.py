#!/usr/bin/env python3
"""Cases of landing_states.py (DESIGN-landing-pipeline.md sections 6.2, 7.4 and 7.5): the states table's drift test (every
state the branch survey can return has an owner, an exit, a deadline and a recovery), the rule of evidence, replayed
on the recorded abandon of a8a2e744f9 (`decision-class-20261212` of `scripts/selftests/orchestrator/jobs/fixtures.py`)
and on review train-20261213T182238Z's finding that a GREEN gate record of an ancestor read as one at the tip, and a
hand integration's one declaration, its name (the survey's replays of it are `prune_worktrees.py --self-test`'s).
Run: python scripts/self_tests.py --only scripts/selftests/orchestrator/landing_states/test_landing_states.py"""
from __future__ import annotations

import dataclasses
import importlib.util
import json
import os
import sys
from pathlib import Path

import selftest_cases
from scratch_repo import ScratchRepo, scratch_dir
from standard_streams import ensure_utf8

ls = selftest_cases.subject(__file__)   # scripts/orchestrator/landing_states.py
import enqueue  # noqa: E402
import gate_runs  # noqa: E402
import jobs  # noqa: E402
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
    worktree: str | None = None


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


def _gated_branch(root: Path, name: str, after: dict[str, str] | None) -> tuple[str, str]:
    """A branch's worktree, a repository of its own whose main commit is origin/main: the branch's commit, a GREEN gate
    record of it (as gate.py writes one), then `after`, one more commit with no record -> (worktree, tip)."""
    repo = ScratchRepo.init(root / name)
    repo.commit("main", {".gitignore": f"{gate_runs.RUN_ROOT.as_posix()}/\n", "README.md": "main\n"})
    repo.git("update-ref", "refs/remotes/origin/main", "HEAD")
    repo.commit(f"{name}: the change", {"src/change.py": f"{name}\n"})
    run = repo.path / gate_runs.RUN_ROOT / "000001-20261213T080000Z"
    run.mkdir(parents=True)
    (run / "verdict.json").write_text(json.dumps({
        "schema": gate_runs.RECORD_SCHEMA, "verdict": "GREEN", "line": "=== planted ===", "exit_code": 0,
        "head": repo.git("rev-parse", "HEAD"), "tree": "T", "head_tree": "T", "lane": "full"}),
        encoding="utf-8", newline="\n")
    if after:
        repo.commit(f"{name}: after its gate", after)
    return str(repo.path), repo.git("rev-parse", "HEAD")


def case_040_replay_a_green_record_of_an_ancestor_is_no_green_gate_at_the_tip(expect):
    """Replays review train-20261213T182238Z: the rule of evidence (`prune_worktrees.green_at_tip`) handed
    enqueue.tested_locally each branch's tip as its own base, so no commit lay beyond the base and a GREEN record of any
    ancestor read as one at the tip. A record covers the tip only when every commit since it is main's or
    register-only, read against origin/main (the rule's own default)."""
    root = scratch_dir("landing-states-green-")
    code_wt, code_tip = _gated_branch(root, "a-branch", {"src/change.py": "code no gate ran\n"})
    tip_wt, tip_tip = _gated_branch(root, "b-branch", None)
    reg_wt, reg_tip = _gated_branch(root, "c-branch", {"DEVLOG/pending-c.md": "## The entry\n"})
    older, newer = root / "a-report.md", root / "b-report.md"
    for path, at in ((older, 1_797_000_000), (newer, 1_797_000_600)):
        path.write_text("a report\n", encoding="utf-8", newline="\n")
        os.utime(path, (at, at))
    a = Row("a-branch", code_tip, Rep("PB1", code_tip, None, older), worktree=code_wt)
    b = Row("b-branch", tip_tip, Rep("PB1", tip_tip, None, newer), worktree=tip_wt)
    c = Row("c-branch", reg_tip, None, worktree=reg_wt)
    green = prune_worktrees.green_at_tip
    expect.equal("a GREEN record at h1 and a code commit h2 with none: not GREEN at h2; the record at the tip: GREEN; "
                 "a register-only commit after the record: GREEN", [green(a), green(b), green(c)], [False, True, True])
    expect("CONTROL, the call the code before made (the tip as its own base): the ancestor's record reads as the tip's",
           enqueue.tested_locally(Path(code_wt), code_tip, code_tip).ok)
    expect.equal("on one lead note, B (GREEN at its tip) ranks above A (GREEN only at an ancestor, its finished report "
                 "older)", [e.branch for e in ls.prefer([ls.row_evidence(r, green) for r in (a, b)])],
                 ["b-branch", "a-branch"])
    refusal = prune_worktrees.abandon_refused(b, [a, b], None, green)
    expect("abandoning B is refused, naming A", refusal is not None and "a-branch" in refusal, refusal)
    expect.equal("abandoning A is not", prune_worktrees.abandon_refused(a, [a, b], None, green), None)
    close = jobs.RealClose(root / "coord", Path("repo"), lambda line: None)
    expect.equal("the lane's close reads the same three worktrees the same way: code since the record is no GREEN "
                 "gate, the record at the tip is, and so is a register-only commit after it",
                 [close.gate(w, t)[0] for w, t in ((code_wt, code_tip), (tip_wt, tip_tip), (reg_wt, reg_tip))],
                 ["NONE", "GREEN", "GREEN"])
    ScratchRepo(code_wt).git("update-ref", "-d", "refs/remotes/origin/main")
    expect.equal("with no origin/main to read, neither reads the ancestor's record as the tip's (the close before took "
                 "the tip as the base where git computed no merge base)", (close.gate(code_wt, code_tip)[0], green(a)),
                 ("NONE", False))


def case_050_a_hand_integration_is_declared_by_its_name_alone_and_every_carrier_is_read_by_one_reader(expect):
    """DESIGN-landing-pipeline.md sections 6.2 and 7.4: the name `integration-<slug>` is a hand integration's one
    declaration, for its local branch and for origin's copy of it; the rows a carrier carries, whoever the carrier is,
    are the IN FLIGHT rows naming it (`carried`), and the planner's integrations are that reading's carriers the name
    declares."""
    names = ("integration-all", "origin/integration-all", "integration-", "integration", "acct1-pipeline-all",
             "train-20261213T182238Z", "w1a-integration-all")
    expect.equal("a branch named integration-<slug> is one, local or origin's copy; a bare prefix and any other name are "
                 "not", [ls.integration(n) for n in names], [True, True, False, False, False, False, False])
    rows = [{"name": "pins", "state": "IN FLIGHT", "carrier": "integration-all", "why": "contained in integration-all"},
            {"name": "remote", "state": "IN FLIGHT", "carrier": "origin/integration-all", "why": "contained in it"},
            {"name": "pred", "state": "IN FLIGHT", "carrier": "succ", "why": "contained in succ"},
            {"name": "fresh", "state": "IN FLIGHT", "carrier": "", "why": "changed 3 min ago"},
            {"name": "held", "state": ls.HELD, "carrier": "", "why": "HELD by pins"},
            {"name": "landed", "state": "LANDED", "carrier": "integration-all", "why": "MERGED"}]
    expect.equal("carried reads every IN FLIGHT row a carrier carries, naming it, an integration's and a reported "
                 "carrier's alike; no row in flight by its own work, no HELD or LANDED row",
                 ls.carried(rows), {"pins": "integration-all", "remote": "origin/integration-all", "pred": "succ"})
    expect.equal("the carriers the name declares are the integrations",
                 {b: c for b, c in ls.carried(rows).items() if ls.integration(c)},
                 {"pins": "integration-all", "remote": "origin/integration-all"})
    row = prune_worktrees.Row("pins", "UNLANDED", [], [], 1, None, None, 0, 600.0, "x", state="IN FLIGHT",
                              why="contained in integration-all", carrier="integration-all")
    expect.equal("... read off the survey's own rows as off the lanes' reading of them",
                 (ls.carried([row]), ls.held([row])), ({"pins": "integration-all"}, {}))


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
