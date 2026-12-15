#!/usr/bin/env python3
"""lane_import.py — THE ONE ADAPTER from the old lanes' files to the subject fold (DESIGN-pipeline.md 5.4).

Until the switch-over (DESIGN-pipeline.md section 9) the lanes of `DESIGN-landing-pipeline.md` keep a subject's state in
their own files: a train's state in its train report (pending `*-report.md.pending`, released `*-report.md`, shelved
`*.red`) and its branch, a fix-lane branch's in its report's status, READY stamp and review stamp. This module reads those files into `subject.Event`s and folds them with `subject.fold_all`, so a
reader asks the fold, never the files; section 9's `pipeline import` writes the same events into the subjects' journals
once, and this module is deleted with the old lanes.

What it reads, and the events each becomes:

    a train report (train.train_reports)   the train: SUBMIT at its branch's tip with its members; VALIDATED when the
                                           report is released (its gate read GREEN); LANDED when the branch has nothing
                                           to land (subject.landed); ABANDONED when the branch is gone
    each member line of it                 the member's submission at the tip the train merged (the branch's tip when
                                           the line names none): SUBMIT, then CARRIED by the train
    a fix-lane report (reports.Report)     its branch's submission at its HEAD (`report_events`): READY, finished and
                                           stopped short are each a fold state (`ready`, `unstamped`, `finished`,
                                           `findings`, `unfinished`); with its branch's tip, a train's carriage and the
                                           one rule of nothing to land, the train lane's input (`readiness`)
    a survey row (landing_states.carried)  an IN FLIGHT row naming a carrier: SUBMIT at its tip, CARRIED by that carrier
                                           (`carried_by_survey`)
    a survey row's measured facts          SUBMIT at its pull request's head; BOUNCED or QUEUED; NOTHING TO LAND when its
                                           content is on main (`survey_subject`, prune_worktrees.lifecycle)
    the ancestry of the branches           a branch's first carrier that holds its tip (subject.carries over one batched
                                           graph): SUBMIT at its tip, CARRIED by it (`carried_by_ancestry`, the survey's
                                           prune_worktrees.contained and the planner's inflight.branch_carrier)

A member carried by two live trains (two live train reports naming it) is refused by the fold: the first train
by report order keeps it and `Import.refusals` names the second, so a reader sees the conflict instead of one train's
answer silently replacing the other's.
"""
from __future__ import annotations

import dataclasses
import pathlib
import sys
from collections.abc import Callable, Iterable, Mapping, Sequence

HERE = pathlib.Path(__file__).resolve().parent
for _p in (HERE.parent, HERE.parent / "orchestrator"):
    if str(_p) not in sys.path:
        sys.path.append(str(_p))

from pipeline import subject  # noqa: E402
from pipeline.subject import Event, Fact, Kind, State, Subject  # noqa: E402

TipOf = Callable[[str], "str | None"]
Landed = Callable[[str], bool]


@dataclasses.dataclass(frozen=True)
class Import:
    """The old lanes' trains as the fold reads them: every subject folded, the branch of each submission, and the facts
    the fold refused (`refusals`: "<subject>: <why>")."""
    subjects: Mapping[str, Subject]
    refusals: tuple[str, ...]


def trains(reports_dir: pathlib.Path, tip_of: TipOf, landed: Landed = subject.landed) -> Import:
    """The train reports of `reports_dir` and their members, folded (module doc). `tip_of`: a branch's tip or None;
    `landed`: whether a branch has nothing to land (subject.landed)."""
    import train as train_mod  # noqa: PLC0415  (scripts/orchestrator/: the train report's fields; it imports this module)
    from reports import TRAIN_FIELD, train_members  # noqa: PLC0415  (scripts/orchestrator/)
    journals: dict[str, list[Event]] = {}
    refusals: list[str] = []
    for p in train_mod.train_reports(reports_dir):
        text = p.read_text(encoding="utf-8", errors="replace")
        tid, br = TRAIN_FIELD.search(text), train_mod.TRAIN_BRANCH.search(text)
        if not tid or not br:
            continue
        train_id, branch = tid.group(1), br.group(1)
        if train_id in journals:
            refusals.append(f"{train_id}: a second train report names it ({p.name})")
            continue
        members = train_members(text)
        tip = tip_of(branch)
        events = [Event(Fact.SUBMIT, tip, data={"subject_kind": Kind.TRAIN.value, "branch": branch,
                                                "members": {m: merged or "" for m, merged in members}})]
        if tip is None:
            events.append(Event(Fact.ABANDONED, data={"why": f"its branch {branch} is gone"}))
        elif landed(branch):
            events.append(Event(Fact.LANDED, tip))
        elif not p.name.endswith(train_mod.PENDING):
            events.append(Event(Fact.VALIDATED, tip))
        journals[train_id] = events
        for m, merged in members:
            head = merged or tip_of(m)
            if head is None:
                continue
            sid = subject.submission_id(m, head)
            mine = journals.setdefault(sid, [Event(Fact.SUBMIT, head, data={"branch": m})])
            carry = Event(Fact.CARRIED, head, data={"by": train_id, "carrier_kind": Kind.TRAIN.value})
            try:
                subject.fold(sid, [*mine, carry], strict=True)
            except subject.Refused as e:
                refusals.append(str(e))
                continue
            mine.append(carry)
    return Import(subject.fold_all(journals), tuple(refusals))


def carried_by_trains(reports_dir: pathlib.Path, tip_of: TipOf, landed: Landed = subject.landed) -> dict[str, str]:
    """{member branch: train id} of every member a live train carries AT THE BRANCH'S TIP: the fold reads its submission
    IN TRAIN or QUEUED (the train is pending or released, its branch exists and has work to land), and the branch is
    still at the head the train merged (a member whose agent went on is a new submission at its new tip, which no train
    carries yet; a member whose branch is gone stays carried at the head the train merged). A member a landed train
    carried is LANDED at that head, and a train whose branch is gone carries nothing."""
    out: dict[str, str] = {}
    for sid, s in trains(reports_dir, tip_of, landed).subjects.items():
        if s.kind != Kind.SUBMISSION or s.progress not in (State.IN_TRAIN, State.QUEUED) or not s.branch:
            continue
        now = tip_of(s.branch)
        if now is None or s.covers(now):
            out[s.branch] = str(s.carrier)
    return out


# ── the fix-lane reports ────────────────────────────────────────────────────────────────────────────────────────────────
#: The kind of submission a fix-lane report makes (`Subject.lane`): READY waits for a train's whole-population gate; DONE,
#: DISCHARGED with branch work and GATE-PENDING carried their own gate; SPLIT and NOT STARTED are a job that stopped short.
READY_LANE = "ready"
OWN_LANE = "own"
STOPPED_LANE = "stopped"
#: Why a READY report with no stamp at its HEAD is no READY branch yet (`readiness`' refusals).
UNSTAMPED = "READY with no ready-check at its HEAD: the train lane stamps it (ready.py stamp), then a train carries it"


def report_events(rep) -> list[Event]:
    """The facts one fix-lane report (reports.Report) states about its branch's submission at its HEAD H, oldest first;
    [] for a report that submits nothing (BLOCKED, a DISCHARGED report whose HEAD is its base, no status line):

        READY                         SUBMIT (READY_LANE); VALIDATED at H when its READY stamp is at H (ready.py stamp)
        SPLIT, NOT STARTED            SUBMIT (STOPPED_LANE); TURNED_BACK when a lane turned it back (its turn-back heading)
        DONE, DISCHARGED with work    SUBMIT (OWN_LANE); VALIDATED at H; then its branch review's stamp: REVIEWING and
                                      REVIEWED (CLEAN) or TURNED_BACK (FINDINGS) at the head the stamp names
        GATE-PENDING                  as DONE when its handed gate is GREEN at H (Report.gate_state); VALIDATING while
                                      that gate runs; VALIDATING, RED when it ended other than GREEN"""
    from reports import FINISH_STATUSES, same_commit  # noqa: PLC0415  (scripts/orchestrator/)
    head = rep.head

    def submit(lane: str) -> Event:
        return Event(Fact.SUBMIT, head, data={"branch": rep.branch, "account": rep.account, "lane": lane,
                                              "notes": sorted({*rep.notes, *rep.closed})})

    if rep.status == "READY":
        stamp = [Event(Fact.VALIDATED, head, data={"evidence": f"the READY stamp at {(head or '')[:12]}"})]
        return [submit(READY_LANE), *(stamp if same_commit(rep.ready_check, head) else [])]
    if rep.status in FINISH_STATUSES:
        back = [Event(Fact.TURNED_BACK, head, data={"why": rep.turned_back})] if rep.turned_back else []
        return [submit(STOPPED_LANE), *back]
    work = rep.status == "DISCHARGED" and bool(head) and not same_commit(head, rep.base)
    if not (rep.status in ("DONE", "GATE-PENDING") or work):
        return []
    gate = rep.gate_state
    if gate in ("RUNNING", "ENDED"):
        red = [Event(Fact.RED, head, data={"evidence": "its handed gate ended other than GREEN at its HEAD"})]
        return [submit(OWN_LANE), Event(Fact.VALIDATING, head), *(red if gate == "ENDED" else [])]
    events = [submit(OWN_LANE), Event(Fact.VALIDATED, head, data={"evidence": rep.status})]
    if rv := rep.review:
        outcome = (Event(Fact.REVIEWED, rv.sha, data={"evidence": f"CLEAN by {rv.reviewer}"}) if rv.verdict == "CLEAN"
                   else Event(Fact.TURNED_BACK, rv.sha, data={"why": f"{rv.findings} finding(s) in {rv.file}"}))
        events += [Event(Fact.REVIEWING, rv.sha), outcome]
    return events


def submission(rep) -> Subject | None:
    """The fold of one fix-lane report's facts (`report_events`), None for a report that submits nothing."""
    events = report_events(rep)
    if not events:
        return None
    return subject.fold(subject.submission_id(rep.branch or rep.path.name, rep.head or ""), events)


def ready(rep) -> bool:
    """READY FOR A TRAIN: the report's submission is VALIDATED in READY_LANE (it says READY and its READY stamp is at its
    HEAD): its goldens, targeted tests, audits and preflight are GREEN at the committed head and the whole-population gate
    has not run, so a train gates it with its siblings. Never `finished`."""
    s = submission(rep)
    return bool(s) and s.lane == READY_LANE and s.progress == State.VALIDATED


def unstamped(rep) -> bool:
    """The report says READY and no READY stamp is at its HEAD: SUBMITTED in READY_LANE, which the train lane stamps
    (train_lane.ensure_stamps) before a train carries it."""
    s = submission(rep)
    return bool(s) and s.lane == READY_LANE and s.progress == State.SUBMITTED


def finished(rep) -> bool:
    """A FINISHED REPORT: its submission carried its own gate and is VALIDATED at its HEAD, reviewed or not (OWN_LANE:
    DONE, DISCHARGED with branch work, GATE-PENDING whose handed gate is GREEN). SPLIT, BLOCKED, NOT STARTED, a
    GATE-PENDING report whose gate runs or ended other than GREEN, a DISCHARGED one with no work and a header with no
    status are not."""
    s = submission(rep)
    return bool(s) and s.lane == OWN_LANE and s.progress in (State.VALIDATED, State.IN_REVIEW, State.REVIEWED,
                                                               State.TURNED_BACK)


def findings(rep) -> bool:
    """A finished report whose branch review stamped FINDINGS, at whatever head: TURNED BACK by its review."""
    s = submission(rep)
    return bool(s) and s.lane == OWN_LANE and s.progress == State.TURNED_BACK


def unfinished(rep) -> bool:
    """A report whose work stopped short: STOPPED_LANE and no lane turned it back (SPLIT, NOT STARTED: the planner
    continues its branch), or OWN_LANE still VALIDATING or RED (a GATE-PENDING report whose handed gate runs or ended
    other than GREEN). A report a lane turned back is TURNED BACK: the lane's own finisher job continues it, never the
    planner."""
    s = submission(rep)
    return bool(s) and ((s.lane == STOPPED_LANE and s.progress == State.SUBMITTED)
                        or (s.lane == OWN_LANE and s.progress in (State.VALIDATING, State.RED)))


#: One survey row as the fold reads it: (branch, the survey's state, the carrier it names or '', the branch's tip or None).
SurveyRow = tuple[str, str, str, "str | None"]


def carried_by_survey(rows: Iterable[SurveyRow]) -> dict[str, str]:
    """{branch: its carrier} of every survey row the survey reads carried (landing_states.carried): an IN FLIGHT row that
    names a carrier is its branch's submission at its tip, CARRIED by that carrier (IN TRAIN when the carrier is a train's
    branch), and the fold answers who carries it."""
    import train as train_mod  # noqa: PLC0415  (scripts/orchestrator/: a train's branch name; it imports this module)
    out: dict[str, str] = {}
    for branch, state, carrier, tip in rows:
        if state != "IN FLIGHT" or not carrier:
            continue
        kind = Kind.TRAIN if carrier.startswith(train_mod.TRAIN_PREFIX) else Kind.SUBMISSION
        s = subject.fold(subject.submission_id(branch, tip or ""), [
            Event(Fact.SUBMIT, tip, data={"branch": branch}),
            Event(Fact.CARRIED, tip, data={"by": carrier, "carrier_kind": kind.value})])
        if s.progress in (State.IN_TRAIN, State.CARRIED):
            out[branch] = str(s.carrier)
    return out


def survey_subject(branch: str, tip: str | None, *, on_main: str = "", pr_head: str | None = None,
                   queued: bool = False, bounced: str = "") -> Subject:
    """A survey row's measured facts (`prune_worktrees.lifecycle`) as the fold reads them: the branch's submission at the
    head its pull request carries (its tip when it has none) is SUBMITTED; BOUNCED when the survey measured a bounce at
    that head (`bounced`, its class: a foreseen conflict in the queue, a failed required check, a conflict with main,
    the queue's removal), else QUEUED while the pull request is in the merge queue (`queued`); then NOTHING TO LAND at
    its tip when its content is on main (`on_main`, the survey's content class: MERGED, an ancestor of main, or LANDED,
    the one rule through `prune_worktrees.classify`), which no pull request state outlasts."""
    head = pr_head or tip
    events = [Event(Fact.SUBMIT, head, data={"branch": branch})]
    if bounced:
        events.append(Event(Fact.BOUNCED, head, data={"class": bounced}))
    elif queued:
        events.append(Event(Fact.QUEUED, head))
    if on_main:
        events.append(Event(Fact.NOTHING, tip, data={"evidence": on_main}))
    return subject.fold(subject.submission_id(branch, head or ""), events)


#: One carriage question: (branch, its tip, its kind, the subjects that may carry it in order, each (name, tip, kind)).
Question = tuple[str, "str | None", Kind, Sequence[tuple[str, "str | None", Kind]]]


def carried_by_ancestry(questions: Iterable[Question], graph: subject.Graph) -> dict[str, tuple[str, Kind]]:
    """{branch: (its carrier, the carrier's kind)} of every question whose branch a carrier carries by the old lanes'
    ancestry (the survey's `prune_worktrees.contained`, the planner's `inflight.branch_carrier`): the first carrier in
    order that carries its tip (`subject.carries`, over ONE batched ancestry graph for every pair) is CARRIED's `by`,
    and the fold answers who carries the branch's submission at its tip (IN TRAIN when the carrier is a train)."""
    out: dict[str, tuple[str, Kind]] = {}
    for branch, tip, kind, carriers in questions:
        c = next((c for c in carriers if subject.carries((c[1] or "", c[2]), (tip or "", kind), graph)), None)
        if c is None:
            continue
        s = subject.fold(subject.submission_id(branch, tip or ""), [
            Event(Fact.SUBMIT, tip, data={"branch": branch}),
            Event(Fact.CARRIED, tip, data={"by": c[0], "carrier_kind": c[2].value})])
        if s.progress in (State.IN_TRAIN, State.CARRIED):
            out[branch] = (str(s.carrier), c[2])
    return out


@dataclasses.dataclass(frozen=True)
class Readiness:
    """The READY branches of the reports (`ready`: VALIDATED, waiting for a train), the ones READY but for the stamp
    (`unstamped`: SUBMITTED, which the train lane stamps), each a train.Ready, oldest report first, and {branch: why} of
    every READY report that is not READY (`refused`, UNSTAMPED among them), never silently dropped."""
    ready: list
    unstamped: list
    refused: Mapping[str, str]


def readiness(reports, tip_of: TipOf, landed: Landed, carried: Mapping[str, str] | None = None, *,
              accounts) -> Readiness:
    """THE READINESS OF THE BRANCHES (the train lane's input): each branch's newest report (train.newest_by_branch) of
    READY_LANE, folded with what its branch says: CARRIED by the live train that carries it (`carried`: {member: train
    id}, `carried_by_trains`), else ABANDONED when the branch is gone, else NOTHING TO LAND when it has nothing to land
    (`landed`, subject.landed). A READY report another account owns or whose owner cannot be read (`accounts`,
    owner.Accounts.foreign) is refused before the fold. Then IN TRAIN, ABANDONED and a tip the submission does not cover
    (its agent went on: a commit no report describes) are refused, a subject on main is not waiting, VALIDATED is READY
    and SUBMITTED is UNSTAMPED."""
    import train as train_mod  # noqa: PLC0415  (scripts/orchestrator/: Ready and the newest report; it imports this module)
    from reports import report_order  # noqa: PLC0415
    ready_: list = []
    unstamped_: list = []
    refused: dict[str, str] = {}
    for branch, rep in train_mod.newest_by_branch(reports).items():
        events = report_events(rep)
        if not events or events[0].data.get("lane") != READY_LANE:
            continue
        if foreign := accounts.foreign(rep):
            refused[branch] = f"{foreign[0]}: {foreign[1]}"
            continue
        tip = None
        if carried and branch in carried:
            events.append(Event(Fact.CARRIED, rep.head, data={"by": carried[branch], "carrier_kind": Kind.TRAIN.value}))
        elif (tip := tip_of(branch)) is None:
            events.append(Event(Fact.ABANDONED, data={"why": "the branch does not exist"}))
        elif landed(branch):
            events.append(Event(Fact.NOTHING, tip))
        s = subject.fold(subject.submission_id(branch, rep.head or ""), events)
        if s.progress == State.IN_TRAIN:
            refused[branch] = f"carried by train {s.carrier}: it lands with that train"
        elif s.progress == State.ABANDONED:
            refused[branch] = s.evidence
        elif s.on_main:
            continue    # on main already: the train that carried it landed
        elif not s.covers(tip):
            refused[branch] = (f"the report's HEAD {(rep.head or 'none')[:12]} is not the branch tip {(tip or '')[:12]}: "
                               f"it describes no commit of it")
        else:
            (ready_ if s.progress == State.VALIDATED else unstamped_).append(
                train_mod.Ready(branch, rep, str(tip), accounts.mine))
    by_report = lambda r: report_order(r.report)  # noqa: E731
    return Readiness(sorted(ready_, key=by_report), sorted(unstamped_, key=by_report),
                     {**refused, **{u.branch: UNSTAMPED for u in unstamped_}})
