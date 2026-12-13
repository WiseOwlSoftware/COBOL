#!/usr/bin/env python3
"""landing_states.py — EVERY STATE OF A BRANCH HAS AN OWNER, AND ONE RULE PREFERS A BRANCH
(docs/rearchitecture/DESIGN-landing-pipeline.md sections 7.4 and 7.5, rule 6).

STATES is the table of section 7.4: every state the branch survey can return (`prune_worktrees.STATES`) and every state
the lanes add (a train's member, FINDINGS, the tip past the report's head, PARKED) names the one step that leaves it,
the fact that ends it, a deadline and what the lane does when the deadline passes. Its drift test
(scripts/selftests/orchestrator/landing_states/) fails a survey state with no row: a state nothing acts on cannot be
declared.

`prefer` is section 7.5's rule of evidence, the ONE place a branch is preferred to another that carries the same note:
a pure function of recorded evidence, never of a unit's reading. The order, first difference wins: a review stamp CLEAN
that covers the tip; a GREEN gate record at the tip; a finished report whose head covers the tip, then a READY report;
the older report. A commit past the report's head is never evidence against a branch (the lane closes it, section 8.3).
`abandon_refusal` is what `prune_worktrees.py --abandon` asks: a branch that `prefer` ranks above a live branch carrying
the same note is not abandoned without the owner's words.
"""
from __future__ import annotations

import dataclasses
import pathlib
import sys
from typing import Iterable

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))


@dataclasses.dataclass(frozen=True)
class State:
    """One row of section 7.4: the step that leaves the state, the fact it leaves on, its deadline in minutes (None:
    no deadline runs, the state is a wait on an outside fact or terminal) and what the lane does past it."""
    owner: str
    leaves_on: str
    deadline_min: int | None
    past_deadline: str
    terminal: bool = False


#: A tick of the landing driver at its idle wait: the deadlines below that say "2 ticks" are this many minutes.
TICK_MIN = 5

STATES: dict[str, State] = {
    "IN FLIGHT": State("the dispatch's job (jobs.py: its heartbeat)", "its report, or the job's death",
                       30, "progress.py: ENDED or NOT STARTED, and the planner continues the notes"),
    "READY": State("train lane `plan`", "a train carries it", 2 * TICK_MIN, "the lone bound builds the train"),
    "in a train": State("the train's journal (train_lane.py)", "`finished`, `parked`, or named",
                        None, "section 7.3: a fault, then a park"),
    "WAITING FOR REVIEW": State("review lane `launch` (a review job)", "the stamp at the tip", 90,
                                "the job's recovery (jobs.recover)"),
    "FINDINGS": State("review lane (a finisher job)", "the tip moves and the lane closes the job", 240,
                      "the job's recovery (jobs.recover)"),
    "WAITING TO LAND": State("landing lane `launch`", "an attempt at the tip", 2 * TICK_MIN, "relaunch"),
    "STOPPED": State("review lane (a finisher job from the attempt's brief: exit 4 CONFLICT, exit 6 REFUSAL; a train's "
                     "branch as any other's, never dissolved for its stop)", "the tip moves and the lane closes the job",
                     240, "the finisher's recovery (a CONFLICT one that ends at the head it found is a hold; a REFUSAL "
                          "one runs once more first: review_lane.plan_stop), then a hold; a released train's REFUSAL "
                          "hold PARKS the train (train.park_released): a later train carries its members"),
    "ENQUEUED": State("landing lane `watch_queue`", "merged, or a bounce", None,
                      "the queue's own state is read each tick"),
    "NOT QUEUED": State("landing lane `requeue`", "`enqueue.py land` at the tip", 2 * TICK_MIN, "relaunch once, then PARKED"),
    "BOUNCED": State("landing lane `classify_bounce` (a PIPELINE_CLASSES red is re-queued once per landing and "
                     "once per cause); a watch that ended at a red is a BOUNCE stop (land_lane.bounce_stop): review "
                     "lane (a finisher job from the watch's own record; a train's branch as any other's), or, HELD for "
                     "its cause's fix, the operator's alert; a DIRTY or foreseen conflict: the conflict finisher's", "merged, or the tip moves and the lane closes the job",
                     240, "the finisher's recovery (once more at an unchanged head: review_lane.plan_stop), then a BOUNCE "
                          "hold, which parks nothing: the train stays a train for the operator"),
    "the tip is past the report's head": State("landing lane `close_tip` (jobs.py, section 8.3)",
                                               "the lane's head line covers the tip", 0, "immediate: no agent is asked"),
    "DECISION": State("the `decide` unit and the operator", "a recorded decision", None, "⛔ every probe"),
    "PARKED": State("the `decide` unit and the operator", "a recorded decision", None, "⛔ every probe"),
    "OTHER ACCOUNT": State("the owning account's lanes", "that account's own states", None,
                           "that account's own deadlines", terminal=True),
    "OWNER UNKNOWN": State("the operator (owner.py names why it cannot be read)", "an owner the branch's report names",
                           None, "⛔ every probe"),
    "LANDED": State("none: terminal", "", None, "", terminal=True),
}


# ── section 7.5: the rule of evidence ─────────────────────────────────────────────────────────────────────────────
@dataclasses.dataclass(frozen=True)
class Evidence:
    """What is RECORDED about one branch that carries a note (section 7.5): never a reading of its prose."""
    branch: str
    clean_at_tip: bool = False         # a review stamp CLEAN that covers the tip
    green_at_tip: bool = False         # a GREEN gate record at the tip (enqueue.tested_locally)
    finished_at_tip: bool = False      # a finished report (DONE) whose head covers the tip
    ready_at_tip: bool = False         # a READY report (stamp) at the tip
    report_at: float | None = None     # the report's write time; None: no report

    def row(self) -> str:
        return (f"{self.branch}: review CLEAN at the tip {'yes' if self.clean_at_tip else 'no'}, GREEN gate at the tip "
                f"{'yes' if self.green_at_tip else 'no'}, finished report {'yes' if self.finished_at_tip else 'no'}, "
                f"READY {'yes' if self.ready_at_tip else 'no'}, report "
                f"{'none' if self.report_at is None else f'at {self.report_at:.0f}'}")


def rank(e: Evidence) -> tuple:
    """The sort key of section 7.5's order, best first (first difference wins)."""
    return (not e.clean_at_tip, not e.green_at_tip, not e.finished_at_tip, not e.ready_at_tip,
            e.report_at is None, e.report_at if e.report_at is not None else 0.0, e.branch)


def prefer(evidence: Iterable[Evidence]) -> list[Evidence]:
    """The branches carrying one note, best first: the first goes on, every other is HELD until it lands."""
    return sorted(evidence, key=rank)


def row_evidence(row, green) -> Evidence:
    """The Evidence of a branch survey row (prune_worktrees.Row: its tip, report and commits since the report's head);
    `green(row)` answers whether a GREEN gate record covers its tip (enqueue.tested_locally)."""
    rep = getattr(row, "report", None)
    tip = getattr(row, "tip", "") or ""
    covers = bool(rep and rep.head and tip and (tip.startswith(rep.head) or rep.head.startswith(tip)
                                                 or getattr(row, "report_since", None) == []))
    at = None
    if rep is not None:
        try:
            at = rep.path.stat().st_mtime
        except OSError:
            at = None
    return Evidence(row.name, bool(rep and rep.review and rep.review.verdict == "CLEAN" and rep.review.covers(tip)),
                    bool(tip and green(row)), bool(rep and rep.finished and covers), bool(rep and rep.ready and covers), at)


def abandon_refusal(branch: Evidence, live: Iterable[Evidence], owner_words: str | None) -> str | None:
    """Why `branch` must not be abandoned (section 7.5): `prefer` ranks it above a live branch carrying the same note,
    and no owner's words were passed. None: it may be."""
    better_than = [e for e in live if e.branch != branch.branch and rank(branch) < rank(e)]
    if not better_than or owner_words:
        return None
    return (f"{branch.branch} ranks above {', '.join(e.branch for e in better_than)} by the rule of evidence "
            f"(DESIGN-landing-pipeline.md section 7.5): {branch.row()}; "
            + "; ".join(e.row() for e in better_than)
            + ". Abandon the lower-ranked branch, or pass the owner's words (`--owner \"<words>\"`).")
