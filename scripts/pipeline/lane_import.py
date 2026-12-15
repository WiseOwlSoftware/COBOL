#!/usr/bin/env python3
"""lane_import.py — THE ONE ADAPTER from the old lanes' files to the subject fold (DESIGN-pipeline.md 5.4).

Until the switch-over (DESIGN-pipeline.md section 9) the lanes of `DESIGN-landing-pipeline.md` keep a subject's state in
their own files: a train's state in its train report (pending `*-report.md.pending`, released `*-report.md`, shelved
`*.red`) and its branch. This module reads those files into `subject.Event`s and folds them with `subject.fold_all`, so a
reader asks the fold, never the files; section 9's `pipeline import` writes the same events into the subjects' journals
once, and this module is deleted with the old lanes.

What it reads, and the events each becomes:

    a train report (train.train_reports)   the train: SUBMIT at its branch's tip with its members; VALIDATED when the
                                           report is released (its gate read GREEN); LANDED when the branch has nothing
                                           to land (subject.landed); ABANDONED when the branch is gone
    each member line of it                 the member's submission at the tip the train merged (the branch's tip when
                                           the line names none): SUBMIT, then CARRIED by the train

A member carried by two live trains (a train and its bisected subset, both live) is refused by the fold: the first train
by report order keeps it and `Import.refusals` names the second, so a reader sees the conflict instead of one train's
answer silently replacing the other's.
"""
from __future__ import annotations

import dataclasses
import pathlib
import sys
from collections.abc import Callable, Mapping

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
