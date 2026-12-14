#!/usr/bin/env python3
"""Cases of the HELD state (DESIGN-landing-pipeline.md section 7.5, the held loser), replaying the recorded abandon
`decision-class-20261212` of `scripts/selftests/orchestrator/jobs/fixtures.py`: a `decide` unit abandoned a branch
reviewed CLEAN and gated GREEN at its tip for one that carried the same note with no report and no gate, and finishers
were sent onto the latter. Carried on to the three ends of a hold: the survey holds the branch the rule of evidence ranks
lower (the code before read it DECISION, a finisher's to continue), and every starter asks `landing_states.held` (the
train lane, whether its row reads READY: `train_lane.offered`) and starts nothing on it; when the winner lands, the landing lane abandons it with a record carrying both evidence rows;
when the winner is parked first, it goes on. Then the one writer's refusal, the branches the rule never holds (an
agent's, a job's, the queue's), and a hold recorded while its branch was unheld, which never lets that branch hold its
own winner (the two branches held by each other that the code before reached in three surveys).
Run: python scripts/self_tests.py --only scripts/selftests/orchestrator/landing_states/test_held.py"""
from __future__ import annotations

import dataclasses
import datetime as dt
import json
import os
import sys
import time
from pathlib import Path

import selftest_cases
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

ls = selftest_cases.subject(__file__)   # scripts/orchestrator/landing_states.py
import coord  # noqa: E402
import jobs  # noqa: E402
import land_lane  # noqa: E402
import next_unit  # noqa: E402
import owner  # noqa: E402
import prune_worktrees as pw  # noqa: E402
import reports  # noqa: E402
import review_findings  # noqa: E402
import review_lane  # noqa: E402
import train  # noqa: E402
import train_lane  # noqa: E402

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "jobs"))
from fixtures import INCIDENTS  # noqa: E402

#: The recorded abandon: `kept` was reviewed CLEAN and gated GREEN at its tip, `taken` had no report and no gate.
ABANDON = INCIDENTS["decision-class-20261212"]["abandon"]
NOTE, KEPT, TAKEN = ABANDON["note"], ABANDON["kept"]["branch"], ABANDON["taken"]["branch"]
KEPT_TIP, TAKEN_TIP = ABANDON["kept"]["tip"], ABANDON["taken"]["tip"]
GREEN = {KEPT: ABANDON["kept"]["green"], TAKEN: ABANDON["taken"]["green"]}
#: The abandon's commit (09:35:05 PST): the reading every replay starts from.
T0 = dt.datetime(2026, 12, 12, 17, 35, 5, tzinfo=dt.timezone.utc)
REPO = Path("repo")


class Graph:
    """The survey's ancestry as hold_rows asks it: each tip reaches itself beyond the base, and the tips `contains`
    names for it."""

    def __init__(self, contains: dict[str, set[str]] | None = None) -> None:
        self.contains = contains or {}

    def beyond(self, tip: str) -> frozenset[str]:
        return frozenset({tip, *self.contains.get(tip, ())})


def _plant(tag: str) -> Path:
    """A coordination directory holding the kept branch's report as it stood: DONE, its review stamp at its tip, written
    now by the Python clock (the survey reads a report's age from its file's time, and a DONE report a day old is
    stale)."""
    c = scratch_dir(f"held-{tag}-") / "coord"
    rdir = c / "scratch" / "reports"
    rdir.mkdir(parents=True)
    (c / "logs").mkdir()
    report = rdir / f"w1a-{NOTE}-report.md"
    report.write_text(
        f"Status: DONE\nBranch: {KEPT}\nHEAD: {KEPT_TIP}\n**Review:** {ABANDON['kept']['review']} w1a-r1 {KEPT_TIP}\n",
        encoding="utf-8", newline="\n")
    os.utime(report, (time.time(), time.time()))
    return c


def _rows(c: Path, *, landed: bool = False, past: list[str] | None = None, kept_worktree: bool = True,
          taken_idle_min: float = 600.0, extra: list[pw.Row] = (), taken_report: bool = False) -> list[pw.Row]:
    """The survey's rows, each state read by `prune_worktrees.lifecycle`: the kept branch with its report (LANDED, its
    note with it, once `landed`; `past`: commits past its report's head), the taken one with no report, its commits
    naming the note while the note is open; with `taken_report`, the taken one carries the report `c` holds for it
    (its lead the same note) and its tip is that report's head."""
    terminal = (lambda n: n == NOTE) if landed else (lambda n: False)
    index = reports.report_index(c / "scratch" / "reports", terminal)
    rep = reports.newest_report(index, KEPT, None)
    kept = pw.Row(KEPT, "LANDED" if landed else "UNLANDED", [], [], 2, f"E:/wt/{KEPT}" if kept_worktree else None, None,
                  0, 600.0, "x", report=rep, tip=KEPT_TIP, report_since=past or [])
    own = reports.newest_report(index, TAKEN, None) if taken_report else None
    taken = pw.Row(TAKEN, "UNLANDED", [], [], 1, f"E:/wt/{TAKEN}", None, 0, taken_idle_min, "x",
                   tip=own.head if own else TAKEN_TIP, report=own, named=() if landed or own else (NOTE,))
    rows = [kept, taken, *extra]
    for r in rows:
        r.state, r.why = pw.lifecycle(r, in_flight_slugs=set(), min_age=30, live=lambda lock: pw.Holder(None, None), now=T0)
    return rows


def _survey(c: Path, rows: list[pw.Row], *, landed: bool = False, graph: Graph | None = None,
            at: dt.datetime = T0) -> list[dict]:
    """The survey's hold pass over `rows` (the landing lane's hold and abandon records read from `c`), then its rows as
    the lanes read them, written where they read them."""
    pw.hold_rows(rows, land_lane.held_records(c), pw.abandon_records([r.name for r in rows], None, c),
                 lambda r: GREEN.get(r.name, False), (lambda n: n == NOTE) if landed else (lambda n: False),
                 graph or Graph(), lambda b: land_lane.hold_abandon_note(c, b))
    dicts = land_lane.row_dicts(rows, None, c)
    land_lane.lane_dir(c).mkdir(parents=True, exist_ok=True)
    coord.write_json(land_lane.survey_path(c), {"at": at.isoformat(timespec="seconds"), "rows": dicts,
                                                "landing_order": []})
    return dicts


def _tick(c: Path, dicts: list[dict], said: list[str], observe: str | None = None) -> int:
    """One landing lane tick over the planted survey: no train, no jobs step, its runner's spawn fixed."""
    return land_lane.tick(c, REPO, survey=lambda repo, cd: (dicts, [], None), start=lambda argv, log: 1,
                          alive=lambda a: False, trains=lambda *a: None, jobs_step=lambda *a: None, say=said.append,
                          observe=observe)


def _named(dicts: list[dict], name: str) -> dict:
    return next(d for d in dicts if d["name"] == name)


def _unheld(d: dict) -> dict:
    """The same row as the code before read it: DECISION, held by nobody."""
    return {**d, "state": "DECISION", "hold": None, "why": "no fix-lane report names it"}


# ── the hold ────────────────────────────────────────────────────────────────────────────────────────────────────────
def case_010_replay_the_survey_holds_the_branch_the_rule_of_evidence_ranks_lower(expect):
    c = _plant("hold")
    rows = _rows(c)
    expect.equal("CONTROL, the lifecycle alone (the code before): the kept branch WAITING TO LAND, the taken one a "
                 "DECISION a finisher continues (the planner sent finishers onto it)",
                 [(r.state, pw.finisher_answers(r)) for r in rows], [("WAITING TO LAND", False), ("DECISION", True)])
    dicts = _survey(c, rows)
    kept, taken = rows
    expect.equal("the taken branch reads HELD by the kept one, for the note both carry; the kept one goes on",
                 (taken.state, taken.hold.winner, taken.hold.note, taken.hold.step, kept.state),
                 (ls.HELD, KEPT, NOTE, ls.HOLD, "WAITING TO LAND"))
    expect("its why names the branch holding it and both evidence rows, the held one's first",
           taken.why.startswith(f"HELD by {KEPT}") and taken.why.index(f"{TAKEN}: review CLEAN at the tip no, GREEN gate "
                                                                       "at the tip no")
           < taken.why.index(f"{KEPT}: review CLEAN at the tip yes, GREEN gate at the tip yes"), taken.why)
    expect.equal("the one question every starter asks reads it, from the survey's rows and from the lanes' reading alike",
                 (list(ls.held(rows)), list(ls.held(dicts))), ([TAKEN], [TAKEN]))
    expect.equal("no `decide` unit is given either branch: the rule of evidence chose",
                 next_unit.triage(dicts, set(), lambda names: {}, jobs_have=lambda names: {}).decide, [])
    said: list[str] = []
    _tick(c, dicts, said)
    rec = land_lane.held_records(c).get(TAKEN) or {}
    expect.equal("the landing lane records the hold, its winner, note, both rows and this account",
                 (rec.get("winner"), rec.get("note"), rec.get("rows"), rec.get("account")),
                 (KEPT, NOTE, list(taken.hold.rows), owner.mine(c)))
    _tick(c, dicts, said)
    expect.equal("and says it once: a hold it already recorded is not said again",
                 sum(s.startswith(f"land lane: {TAKEN}: HELD by {KEPT}") for s in said), 1)


def case_020_every_starter_asks_and_starts_nothing_on_a_held_branch(expect):
    c = _plant("starters")
    dicts = _survey(c, _rows(c))
    held, free = _named(dicts, TAKEN), _unheld(_named(dicts, TAKEN))
    att = {"id": "000001-retry", "branch": TAKEN, "head": TAKEN_TIP, "end_head": TAKEN_TIP, "outcome": "DIED"}
    expect.equal("the landing lane retries and re-arms the branch unheld (CONTROL), and neither once it is HELD",
                 ([r["name"] for r in land_lane.candidates([free], [], {TAKEN: [att]}, {TAKEN: {"head": TAKEN_TIP}})],
                  [r["name"] for r in land_lane.candidates([held], [], {TAKEN: [att]}, {TAKEN: {"head": TAKEN_TIP}})]),
                 ([TAKEN], []))
    expect("the re-arm predicate says why, naming the branch that holds it",
           land_lane.rearm_hold({"head": TAKEN_TIP}, held).startswith("the survey reads it HELD")
           and KEPT in land_lane.rearm_hold({"head": TAKEN_TIP}, held)
           and land_lane.rearm_hold({"head": TAKEN_TIP}, free) == "")
    closable = {"finished": True, "report": "w1b-report.md", "report_head": "e0e0e0e", "past_head": True}
    expect.equal("the jobs step gates the tip of the branch unheld (CONTROL), and not once it is HELD",
                 (len(jobs.subjects([{**free, **closable}], [], lambda wt: None)),
                  len(jobs.subjects([{**held, **closable}], [], lambda wt: None))), (1, 0))
    resumed, spawned = {}, []
    real_launch = jobs.launch   # the step's one start of an agent: recorded here, never a process
    jobs.launch = lambda cdir, job, text, spawn=None: spawned.append(job.id) or 4242
    try:
        for arm, row in (("held", held), ("free", free)):
            cj = _plant(f"jobs-{arm}")
            # a finisher that started (its log) and died with no result two hours before the step
            dead = jobs.Job("j-held-1", TAKEN, "findings", T0.timestamp() - 7200, T0.timestamp() - 7200,
                            argv=[sys.executable, "-c", "pass"], account=owner.mine(cj),
                            logs=[str(cj / "logs" / "job-j-held-1-0.log")])
            jobs.save(cj, dead)
            said: list[str] = []
            jobs.real_step(cj, REPO, [row], said.append)
            after = next(j for j in jobs.load(cj) if j.id == dead.id)
            resumed[arm] = (after.resumes, after.pid is not None, any("resumed" in s for s in said))
    finally:
        jobs.launch = real_launch
    expect.equal("the jobs step resumes the dead job of the branch unheld (CONTROL), and not once it is HELD: it waits, "
                 "untouched, for the hold's end", (resumed["free"], resumed["held"]), ((1, True, True), (0, False, False)))
    started = {}
    head = TAKEN_TIP.ljust(7, "0")   # a findings file names a head of seven hex digits at least
    for arm, row in (("free", free), ("held", held)):
        ca = _plant(f"review-{arm}")
        fp = ca / "scratch" / f"review-{TAKEN}.jsonl"
        review_findings.start(fp, 1, TAKEN, head, "w1b-review")
        review_findings.finding(fp, 1, json.dumps({"file": "x.py", "line": 3, "category": "c", "severity": "high",
                                                   "summary": "s", "failure_scenario": "f"}))
        review_findings.verdict(fp, 1)
        rows = [{**row, "tip": head, "findings_file": str(fp),
                 "report": str(ca / "scratch" / "reports" / f"w1a-{NOTE}-report.md")}]
        land_lane.lane_dir(ca).mkdir(parents=True, exist_ok=True)
        coord.write_json(land_lane.survey_path(ca), {"at": T0.isoformat(timespec="seconds"), "rows": rows,
                                                     "landing_order": []})
        started[arm] = []
        review_lane.tick(ca, REPO, budget=lambda: "go",
                         start=lambda argv, log, arm=arm: started[arm].append(argv) or 61000 + len(started[arm]),
                         tip={r["worktree"]: r["tip"] for r in rows}.get,
                         argv_for=lambda k: ["claude", "-p", "--agent", review_lane.ROLE[k]],
                         brief_for=lambda b: "", files_for=lambda r: [], now=T0, say=lambda s: None)
    expect.equal("the review lane starts a findings finisher on the branch unheld (CONTROL), and none once it is HELD",
                 (len(started["free"]), len(started["held"])), (1, 0))
    ready = [train.Ready(TAKEN, None, TAKEN_TIP, owner.mine(c))]
    said = []
    expect.equal("the train lane carries the HELD branch on no train, and says why",
                 ([r.branch for r in train_lane.offered(ready, c, said.append)],
                  any(s.startswith(f"train lane: {TAKEN}: rides no train: HELD by {KEPT}") for s in said)), ([], True))
    coord.write_json(land_lane.survey_path(c), {
        "at": T0.isoformat(timespec="seconds"), "landing_order": [],
        "rows": [{**free, "state": "READY", "why": f"{TAKEN}: READY, waits for a train"}]})
    expect.equal("CONTROL: unheld and READY, it rides", [r.branch for r in train_lane.offered(ready, c, lambda s: None)],
                 [TAKEN])


def case_025_replay_a_red_member_the_survey_holds_is_turned_back_and_its_finisher_starts_when_the_hold_ends(expect):
    """DESIGN-landing-pipeline.md sections 7.4 and 7.5: a red train's search named the taken branch while the survey
    held it, and the train lane marked it all the same (`train_lane.ensure_marked`: its own cases replay the mark): the
    branch's READY report is turned SPLIT under `## Train gate RED` by the lane's own writer, `train.mark_red`. Held, the
    review lane starts no finisher job for it; the winner parked, the hold is released, the survey reads the branch
    TURNED BACK, and the review lane's tick registers and starts its one finisher job."""
    c = _plant("red-member")
    head = TAKEN_TIP.ljust(40, "0")
    report = c / "scratch" / "reports" / f"w1b-{NOTE}-report.md"
    report.write_text(f"READY\n# {NOTE}\n**Status:** READY · **branch:** `{TAKEN}` · **HEAD:** `{head}` · "
                      f"**account:** `{owner.mine(c)}`\n**ready-check:** `{head}` · audits GREEN · preflight GREEN "
                      "(9 classes)\n\n## Rule\nx\n", encoding="utf-8", newline="\n")
    train.mark_red(reports.parse_report(report), "train 20261201T000000Z's gate failed (RED): Unit::Red, and the "
                   "shortest failing prefix ended on this branch", reports.GATE_RED)
    started: list = []
    said: list[str] = []

    def review(dicts: list[dict]) -> None:
        """One review lane tick over the survey: its agents' command fixed, its spawn recorded."""
        review_lane.tick(c, REPO, budget=lambda: "go",
                         start=lambda argv, log: started.append(argv) or 61000 + len(started),
                         tip={d["worktree"]: d["tip"] for d in dicts}.get,
                         argv_for=lambda k: ["claude", "-p", "--agent", review_lane.ROLE[k]],
                         brief_for=lambda b: "", files_for=lambda r: [], now=T0, say=said.append)
    rows = _rows(c, taken_report=True)
    expect.equal("CONTROL, the lifecycle alone: the turned-back branch reads TURNED BACK, naming the lane's heading",
                 (rows[1].state, reports.GATE_RED in rows[1].why), ("TURNED BACK", True))
    dicts = _survey(c, rows)
    expect.equal("the rule of evidence holds it (both carry the note, the kept branch's evidence ranks higher): HELD",
                 (rows[1].state, rows[1].hold.winner), (ls.HELD, KEPT))
    _tick(c, dicts, said)
    review(dicts)
    expect.equal("held, the review lane registers and starts no finisher job for it", (jobs.load(c), started), ([], []))
    rows = _rows(c, past=["e1e1e1e a commit no report describes"], kept_worktree=False, taken_report=True)
    dicts = _survey(c, rows)
    expect.equal("the winner is parked, so the hold ends: the survey reads the branch TURNED BACK again",
                 (rows[0].state, rows[1].state, rows[1].hold), ("DECISION", "TURNED BACK", None))
    _tick(c, dicts, said)
    review(dicts)
    job = jobs.turn_back_id(TAKEN, head, 1)
    expect.equal("the review lane registers its ONE finisher job, and starts it once",
                 ([j.id for j in jobs.load(c)], [j.role for j in jobs.load(c)], len(started)),
                 ([job], [jobs.TURN_BACK], 1))
    review(dicts)
    expect.equal("a second tick registers and starts none: the job holds the subject",
                 ([j.id for j in jobs.load(c)], len(started)), ([job], 1))


# ── the winner lands ────────────────────────────────────────────────────────────────────────────────────────────────
def case_030_replay_the_winner_lands_and_the_lane_abandons_the_held_branch(expect):
    c = _plant("landed")
    said: list[str] = []
    _tick(c, _survey(c, _rows(c)), said)
    rows = _rows(c, landed=True)
    expect.equal("CONTROL, the lifecycle alone once the kept branch landed with its note: the taken one is a DECISION "
                 "nobody owns", (rows[0].state, rows[1].state, pw.parked(rows[1])), ("LANDED", "DECISION", True))
    dicts = _survey(c, rows, landed=True)
    taken = rows[1]
    expect.equal("the recorded hold stands, its step ABANDON, though the branch carries the landed note no more",
                 (taken.state, taken.hold.step, pw.notes_carried(taken)), (ls.HELD, ls.ABANDON, ()))
    _tick(c, dicts, said, observe="the quota is above the line")
    expect.equal("an observing tick abandons nothing and keeps the hold's record",
                 (land_lane.abandon_record_of(c, TAKEN), TAKEN in land_lane.held_records(c)), (None, True))
    _tick(c, dicts, said)
    record = land_lane.abandon_record_of(c, TAKEN)
    text = record.read_text(encoding="utf-8") if record else ""
    expect("an acting tick abandons it: the record names the landing lane and the winner, and carries both evidence "
           "rows as the hold read them",
           text.startswith(f"`{TAKEN}` ABANDONED by the landing lane: `{KEPT}` carried {NOTE} with better evidence, and "
                           "landed")
           and all(f"- {row}\n" in text for row in taken.hold.rows), text)
    expect.equal("its hold record is gone, and the abandon reader finds the lane's record",
                 (TAKEN in land_lane.held_records(c), pw.abandon_records([KEPT, TAKEN], None, c)),
                 (False, {TAKEN: record.relative_to(c).as_posix() if record else None}))
    rows = _rows(c, landed=True)
    dicts = _survey(c, rows, landed=True)
    expect("the next survey reads it DECISION, ABANDONED, naming the record",
           rows[1].state == "DECISION" and rows[1].why.startswith(f"ABANDONED ({land_lane.lane_dir(c).name}/"),
           rows[1].why)
    t = next_unit.triage(dicts, set(), lambda names: pw.abandon_records(names, None, c), jobs_have=lambda names: {})
    expect.equal("the chooser sends it to `prune_worktrees.py --apply --abandon`, never to a `decide` unit",
                 (t.abandon, t.decide), ([TAKEN], []))
    expect.equal("and the delete finds the decision recorded", pw.abandon_record(TAKEN, None, c),
                 record.relative_to(c).as_posix() if record else None)


# ── the winner is parked first ──────────────────────────────────────────────────────────────────────────────────────
def case_040_replay_the_winner_parked_first_and_the_held_branch_goes_on(expect):
    c = _plant("parked")
    said: list[str] = []
    _tick(c, _survey(c, _rows(c)), said)
    past = ["e1e1e1e a commit no report describes"]
    closed = _rows(c, past=past)
    _survey(c, closed)
    expect.equal("a winner whose tip is past its report's head is not parked: the lane closes it (section 8.3), the "
                 "jobs step reads it so, and the hold stands",
                 (closed[0].state, pw.parked(closed[0]), len(jobs.subjects(land_lane.row_dicts(closed[:1], None, c), [],
                                                                            lambda wt: None)), closed[1].state),
                 ("DECISION", False, 1, ls.HELD))
    rows = _rows(c, past=past, kept_worktree=False)
    dicts = _survey(c, rows)
    expect.equal("with no worktree the lane cannot close it: the kept branch is parked",
                 (rows[0].state, pw.parked(rows[0])), ("DECISION", True))
    expect.equal("the hold is released: the taken branch reads DECISION again, a finisher's to continue",
                 (rows[1].state, rows[1].hold, pw.finisher_answers(rows[1])), ("DECISION", None, True))
    _tick(c, dicts, said)
    expect.equal("the lane drops its record and abandons nothing",
                 (TAKEN in land_lane.held_records(c), land_lane.abandon_record_of(c, TAKEN)), (False, None))
    expect("and says so", any(s.startswith(f"land lane: {TAKEN}: held by {KEPT} no more: it reads DECISION")
                              for s in said), str(said))


def case_045_the_winner_abandoned_first_and_the_held_branch_goes_on(expect):
    c = _plant("abandoned")
    said: list[str] = []
    dicts = _survey(c, _rows(c))
    _tick(c, dicts, said)
    expect.equal("the owner's words let the one writer abandon the kept branch",
                 land_lane.abandon(c, KEPT, "the owner's call", dicts, by="the operator", owner_words="abandon it"), None)
    rows = _rows(c)
    dicts = _survey(c, rows)
    expect.equal("the kept branch reads DECISION, ABANDONED; the taken one goes on, a finisher's to continue",
                 (rows[0].state, bool(rows[0].abandoned), rows[1].state, pw.finisher_answers(rows[1])),
                 ("DECISION", True, "DECISION", True))
    _tick(c, dicts, said)
    expect.equal("the lane drops the hold's record", TAKEN in land_lane.held_records(c), False)


# ── the one writer ──────────────────────────────────────────────────────────────────────────────────────────────────
def case_050_the_one_writer_refuses_the_branch_the_rule_ranks_higher(expect):
    c = _plant("refusal")
    dicts = _survey(c, _rows(c))
    refusal = land_lane.abandon(c, KEPT, "a duplicate carries the audit fixes", dicts, by="the decide unit")
    expect("abandoning the kept branch is refused, naming both branches' evidence and the owner's words",
           bool(refusal) and KEPT in refusal and TAKEN in refusal and "--owner" in refusal, refusal or "")
    expect.equal("and no record is written", land_lane.abandon_record_of(c, KEPT), None)
    said: list[str] = []
    expect.equal("the command refuses over a survey older than SURVEY_MAX_AGE_MIN",
                 land_lane.abandon_command(c, TAKEN, "superseded", "the decide unit", None,
                                           now=T0 + dt.timedelta(minutes=land_lane.SURVEY_MAX_AGE_MIN + 1),
                                           say=said.append), 1)
    expect.equal("over a fresh one it abandons the lower-ranked branch",
                 land_lane.abandon_command(c, TAKEN, "superseded", "the decide unit", None,
                                           now=T0 + dt.timedelta(minutes=1), say=said.append), 0)
    record = land_lane.abandon_record_of(c, TAKEN)
    expect("its record names who abandoned it and why, then the rows the decision read",
           record is not None and record.read_text(encoding="utf-8").startswith(
               f"`{TAKEN}` ABANDONED by the decide unit: superseded\n\n- {TAKEN}: review CLEAN at the tip no"))
    foreign = [{**d, "state": "OTHER ACCOUNT", "foreign": "OTHER ACCOUNT"} if d["name"] == KEPT else d for d in dicts]
    expect("another account's branch is that account's to abandon",
           "its own account abandons it" in (land_lane.abandon(c, KEPT, "x", foreign, by="the decide unit",
                                                               owner_words="w") or ""))
    other = f"{TAKEN}-b"
    (land_lane.lane_dir(c) / land_lane.ABANDONED / f"{land_lane.slug(other)}.md").write_text(
        ls.abandon_text(TAKEN, "the decide unit", "a record in another branch's file", []), encoding="utf-8",
        newline="\n")
    expect.equal("a record is its own branch's alone: a file whose first line names another branch abandons nothing",
                 land_lane.abandon_record_of(c, other), None)


# ── no contest ──────────────────────────────────────────────────────────────────────────────────────────────────────
def case_060_the_rule_holds_nothing_where_there_is_no_contest(expect):
    c = _plant("none")
    rows = _rows(c)
    _survey(c, rows, graph=Graph({TAKEN_TIP: {KEPT_TIP}}))
    expect.equal("a branch whose tip contains the other's is one line of work with it: neither holds the other",
                 (rows[0].state, rows[1].state), ("WAITING TO LAND", "DECISION"))
    rows = _rows(c, taken_idle_min=5.0)
    _survey(c, rows)
    expect.equal("a branch an agent works on (IN FLIGHT) is never held", rows[1].state, "IN FLIGHT")
    rep = reports.report_index(c / "scratch" / "reports", lambda n: False)[-1]
    lead_train = pw.Row("train-20261212T173505Z", "UNLANDED", [], [], 3, "E:/wt/t", None, 0, 600.0, "x",
                        report=dataclasses.replace(rep, members=(KEPT, "other")), tip="7a7a7a7")
    rows = _rows(c, extra=[lead_train])
    _survey(c, rows)
    expect.equal("a train carries no note of its own: it is never held and holds nothing, and the taken branch is "
                 "held by the kept one", (pw.notes_carried(rows[2]), rows[2].state == ls.HELD, rows[1].hold.winner),
                 ((), False, KEPT))
    mine = owner.mine(c)
    held_dir = land_lane.lane_dir(c) / land_lane.HELD
    held_dir.mkdir(parents=True, exist_ok=True)
    for who in ("other", "mine"):
        coord.write_json(held_dir / f"{who}.json", {"branch": f"{TAKEN}-{who}", "winner": KEPT, "note": NOTE,
                                                    "rows": ["a", "b"], "account": mine if who == "mine" else
                                                    f"not-{mine}", "at": T0.isoformat()})
    said: list[str] = []
    land_lane.step_held(c, [], said.append, act=True)
    expect.equal("the lane drops its own account's records that hold nothing now, never another account's",
                 sorted(land_lane.held_records(c)), [f"{TAKEN}-other"])


# ── a job's branch, and a hold recorded while its branch was unheld ─────────────────────────────────────────────────
def _job_has(c: Path, branch: str) -> None:
    """A finisher job of `branch` alive now (a turned-back branch's, as the review lane starts it): registered with
    the agent's command, started (its runner's log), beating."""
    jobs.save(c, jobs.Job(f"tb-{branch}-1", branch, jobs.TURN_BACK, time.time(), time.time(), argv=["claude"],
                          logs=[str(c / "logs" / f"job-tb-{branch}-1-0.log")], account=owner.mine(c)))


def case_070_a_branch_a_job_has_is_never_held_nor_abandoned_under_its_agent(expect):
    c = _plant("job")
    said: list[str] = []
    _tick(c, _survey(c, _rows(c)), said)
    expect.equal("the taken branch is HELD, and its hold recorded", TAKEN in land_lane.held_records(c), True)
    _job_has(c, TAKEN)
    rows = _rows(c)
    pw.job_rows(rows, jobs.load(c), c, time.time())
    dicts = _survey(c, rows)
    expect.equal("a branch whose finisher job is alive (jobs.holding) is never HELD, whatever its state reads: its "
                 "agent works on it", (rows[1].state, ls.held(rows)), ("DECISION", {}))
    expect.equal("its row names the job that has it", dicts[1].get("job"), f"tb-{TAKEN}-1")
    _tick(c, dicts, said)
    expect.equal("... and the lane keeps the hold it recorded while the job has the branch",
                 TAKEN in land_lane.held_records(c), True)
    land_lane.abandon(c, TAKEN, "superseded", dicts, by="the decide unit")
    rows = _rows(c)
    pw.job_rows(rows, jobs.load(c), c, time.time())
    _survey(c, rows)
    expect.equal("an abandon record does not end a branch a job has: it is not read ABANDONED under the running agent",
                 (bool(land_lane.abandon_record_of(c, TAKEN)), rows[1].abandoned, rows[1].state), (True, "", "DECISION"))
    rows = _rows(c)
    _survey(c, rows)
    expect.equal("CONTROL: the same branch with no job is read ABANDONED, the decide unit's record ending it",
                 (rows[1].state, bool(rows[1].abandoned)), ("DECISION", True))


def case_080_replay_a_hold_recorded_while_its_branch_was_unheld_never_lets_it_hold_its_winner(expect):
    # Three surveys from the recorded abandon of 2026-12-12T17:35:05Z, carried on: (1) the taken branch is HELD by the
    # kept one and the lane records it; (2) an agent works on the taken branch (IN FLIGHT) and its evidence now ranks
    # above the kept branch's; (3) the agent is gone. The code before skipped the standing record of an unheld branch,
    # let it win in (2), recorded the kept branch HELD by it, and in (3) read both records:
    # [(TAKEN, HELD, KEPT, HOLD), (KEPT, HELD, TAKEN, HOLD)], two branches held by each other, nothing landing.
    c = _plant("mutual")
    said: list[str] = []
    _tick(c, _survey(c, _rows(c)), said)
    better = {KEPT: ls.Evidence(KEPT), TAKEN: ls.Evidence(TAKEN, clean_at_tip=True, green_at_tip=True)}

    def ranked(rows: list[pw.Row]) -> list[pw.Row]:
        for r in rows:
            r.evidence = better[r.name]   # the hold pass reads each row's evidence (row_evidence) when it has none
        return rows
    rows = ranked(_rows(c, taken_idle_min=5.0))
    dicts = _survey(c, rows)
    expect.equal("survey 2: the taken branch is unheld (an agent works on it); its recorded hold makes it no winner, so "
                 "the kept branch is held by nobody",
                 (rows[1].state, rows[0].state, rows[0].hold), ("IN FLIGHT", "WAITING TO LAND", None))
    old = ls.holds({NOTE: [better[KEPT], better[TAKEN]]}, set(), {TAKEN}, {}, lambda a, b: False)
    expect.equal("CONTROL, the rule with the recorded branch free to win (the code before): the kept branch is held by "
                 "the unheld one", {b: h.winner for b, h in old.items()}, {KEPT: TAKEN})
    _tick(c, dicts, said)
    rows = ranked(_rows(c))
    _survey(c, rows)
    expect.equal("survey 3: the recorded hold stands and the kept branch goes on: never two branches held by each other",
                 [(r.name, r.state, r.hold.winner, r.hold.step) for r in rows if r.hold], [(TAKEN, ls.HELD, KEPT, ls.HOLD)])


#: The note the held branch's own report leads, once it has one (the incident's PB7151; the hold's note was PB7142).
OWN_NOTE = "PB7151"
#: The held branch's tip once it was rebuilt on the winner's landing, which its own report names.
OWN_TIP = "d00d7151b1b1"


def _own_report(c: Path) -> None:
    """The held branch's own finished report, its lead OWN_NOTE and its head the branch's tip."""
    report = c / "scratch" / "reports" / f"w1b-{OWN_NOTE}-report.md"
    report.write_text(f"Status: DONE\nBranch: {TAKEN}\nHEAD: {OWN_TIP}\n", encoding="utf-8", newline="\n")
    os.utime(report, (time.time(), time.time()))


def _winner_landed(c: Path, *, taken_report: bool) -> list[pw.Row]:
    """The rows once the winner LANDED with the hold's note still OPEN (the incident: `suite85-pins` landed, PB7142
    stayed open): the held branch with its own report (`taken_report`) or, with none, its own commits naming the note."""
    index = reports.report_index(c / "scratch" / "reports", lambda n: False)
    kept = pw.Row(KEPT, "LANDED", [], [], 2, f"E:/wt/{KEPT}", None, 0, 600.0, "x",
                  report=reports.newest_report(index, KEPT, None), tip=KEPT_TIP, report_since=[])
    own = reports.newest_report(index, TAKEN, None) if taken_report else None
    taken = pw.Row(TAKEN, "UNLANDED", [], [], 1, f"E:/wt/{TAKEN}", None, 0, 600.0, "x", tip=OWN_TIP if own else TAKEN_TIP,
                   report=own,
                   report_since=[] if own else None, named=() if own else (NOTE,))
    rows = [kept, taken]
    for r in rows:
        r.state, r.why = pw.lifecycle(r, in_flight_slugs=set(), min_age=30, live=lambda lock: pw.Holder(None, None), now=T0)
    return rows


def case_090_replay_a_branch_whose_own_report_leads_another_note_is_neither_held_nor_abandoned_when_its_winner_lands(
        expect):
    # The incident of 2026-12-14: `suite85-computer-name` was HELD by `suite85-pins` for PB7142 while neither had a report
    # (`notes_carried` read the notes their commits name, and computer-name had merged pins, whose commits name PB7142).
    # Then computer-name was rebuilt on main after pins landed and got its own report, lead PB7151; pins landed with
    # PB7142 still open. The recorded hold stood "whatever the order says now", its step ABANDON (the winner LANDED),
    # and the lane abandoned computer-name with the evidence rows the hold had recorded a day before: `report none` for
    # both. Now the hold stands only while the held branch carries its note (`prune_worktrees.carries_note`): its own
    # report leads another note, so the hold is released, nothing is abandoned, and an abandon record the lane wrote
    # for that hold is withdrawn by the lane on its next acting tick, said. CONTROL: a held branch with no report whose
    # own commits name the note is still abandoned when its winner lands, its record carrying the rows read now.
    c = _plant("own-report")
    said: list[str] = []
    _tick(c, _survey(c, _rows(c)), said)
    expect.equal("the hold is recorded while the held branch has no report", TAKEN in land_lane.held_records(c), True)
    _own_report(c)
    rows = _winner_landed(c, taken_report=True)
    dicts = _survey(c, rows)
    taken = rows[1]
    expect.equal("its own report leads another note: the hold is released, the branch reads its own state",
                 (taken.report.lead if taken.report else None, taken.state, taken.hold), (OWN_NOTE, "WAITING FOR REVIEW", None))
    _tick(c, dicts, said)
    expect.equal("the lane drops the hold's record and writes no abandon record",
                 (TAKEN in land_lane.held_records(c), land_lane.abandon_record_of(c, TAKEN)), (False, None))
    # the record the lane wrote on the code before, as it wrote it: the hold's rows, `report none` for both
    wrong = land_lane.lane_dir(c) / land_lane.ABANDONED / f"{land_lane.slug(TAKEN)}.md"
    wrong.parent.mkdir(parents=True, exist_ok=True)
    wrong.write_text(ls.abandon_text(TAKEN, "the landing lane", f"`{KEPT}` carried {NOTE} with better evidence, and "
                                     "landed", [f"{TAKEN}: report none", f"{KEPT}: report none"]),
                     encoding="utf-8", newline="\n")
    rows = _winner_landed(c, taken_report=True)
    dicts = _survey(c, rows)
    expect.equal("the survey reads the branch as its own report says, never ABANDONED by that record",
                 (rows[1].state, rows[1].abandoned), ("WAITING FOR REVIEW", ""))
    _tick(c, dicts, said, observe="the quota is above the line")
    expect.equal("an observing tick withdraws nothing", land_lane.abandon_record_of(c, TAKEN) is not None, True)
    _tick(c, dicts, said)
    expect.equal("the next acting tick withdraws the record the corrected rule no longer supports",
                 (land_lane.abandon_record_of(c, TAKEN), wrong.exists()), (None, False))
    expect("and says so, naming the record, the note and the note the branch's report leads",
           any(s.startswith(f"land lane: {TAKEN}: the abandon record ") and NOTE in s and OWN_NOTE in s
               and "withdrawn" in s for s in said), str(said))

    c2 = _plant("own-commits")
    said2: list[str] = []
    _tick(c2, _survey(c2, _rows(c2)), said2)
    rows = _winner_landed(c2, taken_report=False)
    dicts = _survey(c2, rows)
    expect.equal("CONTROL: with no report, its own commits naming the open note, the hold stands at ABANDON",
                 (rows[1].state, rows[1].hold and rows[1].hold.step), (ls.HELD, ls.ABANDON))
    _tick(c2, dicts, said2)
    record = land_lane.abandon_record_of(c2, TAKEN)
    text = record.read_text(encoding="utf-8") if record else ""
    expect("CONTROL: the lane abandons it, its record carrying the hold's rows and the held branch's evidence read at "
           "the abandon", text.startswith(f"`{TAKEN}` ABANDONED by the landing lane: `{KEPT}` carried {NOTE}")
           and f"- at the abandon: {TAKEN}: review CLEAN at the tip no" in text, text)
    rows = _winner_landed(c2, taken_report=False)
    dicts = _survey(c2, rows)
    _tick(c2, dicts, said2)
    expect.equal("CONTROL: a supported record stands, the branch read ABANDONED",
                 (land_lane.abandon_record_of(c2, TAKEN) is not None, bool(rows[1].abandoned)), (True, True))

    # the notes a branch's own commits name: never those of a branch merged into it
    from git_batch import Ancestry  # noqa: PLC0415  (scripts/: the survey's graph)
    graph = Ancestry.of({"a1": [], "b1": [], "m": ["b1", "a1"], "b2": ["m"]},
                        subjects={"a1": f"kb/Work {NOTE}: the merged branch's work", "b1": f"kb/Work {OWN_NOTE}: mine",
                                  "m": f"Merge the {NOTE} branch into mine", "b2": f"kb/Work {OWN_NOTE}: more of mine"})
    try:
        own = pw.own_named(graph, "b2", lambda n: False)
    except AttributeError:   # the code before: every commit beyond the base
        from inflight import PB  # noqa: PLC0415  (the survey's reader of a subject's note ids)
        own = tuple(sorted({n for x in graph.beyond("b2") for n in PB.findall(graph.subject(x))}))
    expect.equal("a branch that merged another names only the notes of its own commits (its first-parent line beyond "
                 "the base, merges aside)", own, (OWN_NOTE,))


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
