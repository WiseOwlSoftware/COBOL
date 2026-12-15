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
`abandon_refusal` is what the one writer of an abandon record (`land_lane.abandon`) and `prune_worktrees.py --abandon`
ask: a branch that `prefer` ranks above a live branch carrying the same note is not abandoned without the owner's words.
`holds` is the held loser of section 7.5: every carrier the first unparked one outranks is HELD (no agent, no gate, no
train) until it lands, and `hold_step` says what the landing lane does with a hold it recorded; `held` is the question
every starter asks of the survey's rows.
`carried` reads the survey's rows that a carrier carries, whoever the carrier is: its carrier's, they are no lane
step's subject (section 7.4). INTEGRATION_PREFIX names a hand integration (section 6.2), one such carrier:
`integration` is the one test of a branch's name.
"""
from __future__ import annotations

import dataclasses
import pathlib
import sys
from typing import Callable, Iterable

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
#: A branch whose report a lane turned SPLIT (reports.Report.turned_back): the lane's own finisher job owns it, and one
#: start of that job runs at most its row's deadline (the review lane reads it as the job's `deadline_min`).
TURNED_BACK = "TURNED BACK"
#: A branch carrying a note that a better-evidenced live branch also carries (section 7.5, `holds`): it waits for that
#: branch, which the survey names.
HELD = "HELD"
#: A train's branch whose train report is shelved (train.shelved_branches): the train is over, and `prune_worktrees.py
#: --apply` removes the branch.
SHELVED = "SHELVED"
#: A HAND INTEGRATION (section 6.2): the operator's one landing of several branches. Its name is its one declaration, so
#: the survey reads a branch named `integration-<slug>` as the carrier of every branch its tip contains, whatever its own
#: state, from the moment it exists until it lands or is abandoned (prune_worktrees.contained).
INTEGRATION_PREFIX = "integration-"

STATES: dict[str, State] = {
    "IN FLIGHT": State("the job that has it (jobs.py: its heartbeat): a dispatch's, or a parked branch's `decide` job; "
                       "a carried branch's carrier (`carried`: no lane step acts on it)",
                       "its report (a `decide` job's DONE: the lane's close), or the job's death; a carried branch: "
                       "its carrier lands (LANDED) or carries it no more",
                       30, "progress.py: ENDED or NOT STARTED, and the planner continues the notes; a `decide` job: "
                           "jobs.recover"),
    "READY": State("train lane `plan`", "a train carries it, or another carrier does (`carried`)", 2 * TICK_MIN,
                   "the lone bound builds the train"),
    "in a train": State("the train's journal (train_lane.py)", "`finished`, `parked`, or named",
                        None, "section 7.3: a fault, then a park"),
    "WAITING FOR REVIEW": State("review lane `launch` (a reviewer job)", "the stamp at the tip", 90,
                                "its runner ends it (ENDED STALLED: jobs.run_job); one that ended with no verdict at "
                                "the tip is started again, and ATTEMPT_LIMIT such ends are a hold "
                                "(review_lane.plan_review); one dead with no end is resumed (jobs.recover), and "
                                "PARKED it is a hold"),
    "FINDINGS": State("review lane (a findings finisher job)", "the tip moves and the lane closes it (section 8.3)",
                      240, "the finisher's recovery (resumed dead: jobs.recover; started once more when it ended at "
                           "an unchanged head: review_lane.plan_findings), then a hold, which hands the branch back to "
                           "the planner"),
    "WAITING TO LAND": State("landing lane `launch`", "an attempt at the tip", 2 * TICK_MIN, "relaunch"),
    "STOPPED": State("review lane (a finisher job from the attempt's brief: exit 4 CONFLICT, exit 6 REFUSAL; a train's "
                     "branch as any other's, never dissolved for its stop)", "the tip moves and the lane closes it",
                     240, "the finisher's recovery (resumed dead: jobs.recover; a CONFLICT one that ends at the "
                          "head it found is a hold; a REFUSAL one runs once more first: review_lane.plan_stop), then a "
                          "hold; a released train's REFUSAL hold PARKS the train (train.park_released): each member "
                          "that takes the train's own commits is TURNED BACK under `## Train PARKED`, and a later "
                          "train carries the others"),
    "ENQUEUED": State("landing lane `watch_queue`", "merged, or a bounce", None,
                      "the queue's own state is read each tick"),
    "NOT QUEUED": State("landing lane `requeue`", "`enqueue.py land` at the tip", 2 * TICK_MIN, "relaunch once, then PARKED"),
    "BOUNCED": State("landing lane `classify_bounce` (a PIPELINE_CLASSES red is re-queued once per landing and "
                     "once per cause); a watch that ended at a red is a BOUNCE stop (land_lane.bounce_stop): review "
                     "lane (a finisher job from the watch's own record; a train's branch as any other's), or, HELD for "
                     "its cause's fix, the operator's alert; a DIRTY or foreseen conflict: the conflict finisher's", "merged, or the tip moves and the lane closes it",
                     240, "the finisher's recovery (resumed dead: jobs.recover; once more at an unchanged head: "
                          "review_lane.plan_stop), then a BOUNCE hold, which parks nothing: the train stays a train "
                          "for the operator"),
    "the tip is past the report's head": State("landing lane `close_tip` (jobs.py, section 8.3)",
                                               "the lane's head line covers the tip", 0, "immediate: no agent is asked"),
    TURNED_BACK: State("review lane (a finisher job from the lane's own brief: `jobs.turn_back` START)",
                       "its job returns DONE and `close_tip` writes READY at the tip", 240,
                       "the job's recovery (jobs.recover), then DECISION: the lane parked it; so is a branch with no "
                       "worktree to start the job in, and the TURN_BACK_MAX-th turn-back of one report"),
    HELD: State("landing lane `step_held` (section 7.5: no agent, no gate, no train while the branch that holds it goes "
                "on)", "the branch holding it lands (the lane abandons it, both evidence rows in the record), or is "
                "parked or abandoned first (it goes on)", None, "the holding branch's own deadlines"),
    "DECISION": State("the `decide` unit and the operator", "a recorded decision", None, "⛔ every probe"),
    "PARKED": State("the `decide` unit and the operator", "a recorded decision", None, "⛔ every probe"),
    "OTHER ACCOUNT": State("the owning account's lanes", "that account's own states", None,
                           "that account's own deadlines", terminal=True),
    "OWNER UNKNOWN": State("the operator (owner.py names why it cannot be read)", "an owner the branch's report names",
                           None, "⛔ every probe"),
    "LANDED": State("none: terminal", "", None, "", terminal=True),
    SHELVED: State("none: terminal (`prune_worktrees.py --apply`, the chooser's housekeeping, removes it once idle and "
                   "no member's report takes its own commits: until then the members' finisher jobs take them)", "",
                   None, "", terminal=True),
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


# ── section 7.5: the held loser ──────────────────────────────────────────────────────────────────────────────────────
#: The survey states in which a branch is never held: an agent works on it (IN FLIGHT), or the merge queue has it
#: (ENQUEUED). The rule holds it once it leaves them. A branch a job has (jobs.holding: a turned-back branch's running
#: finisher, whatever its state reads) is never held either (prune_worktrees.hold_rows).
UNHELD = ("IN FLIGHT", "ENQUEUED")
#: What the landing lane does with a held branch (`hold_step`): keep holding it, abandon it, or let it go on.
HOLD, ABANDON, RELEASE = "HOLD", "ABANDON", "RELEASE"


@dataclasses.dataclass(frozen=True)
class Hold:
    """One held branch (section 7.5): the branch that holds it, the note both carry, both evidence rows as the hold
    read them when it began (the held branch's first), and what the landing lane does with it now (`hold_step`)."""
    branch: str
    winner: str
    note: str
    rows: tuple[str, str]
    step: str = HOLD

    def why(self) -> str:
        return (f"HELD by {self.winner}, which carries {self.note} with better evidence (DESIGN-landing-pipeline.md "
                f"section 7.5): no agent, no gate, no train until it lands"
                + ("; it landed, and the landing lane abandons this branch" if self.step == ABANDON else "")
                + f"; {self.rows[0]}; {self.rows[1]}")


def holds(carriers: dict[str, list[Evidence]], cannot_win: set[str], unheld: set[str], standing: dict[str, Hold],
          related: Callable[[str, str], bool]) -> dict[str, Hold]:
    """THE HOLD (section 7.5). `carriers`: {note: the Evidence of every live branch carrying it}; `cannot_win`: the
    branches that never hold another (one a lane parked goes nowhere; one a recorded hold holds while it is unheld for a
    survey would hold its own winner); `unheld`: the branches an agent or the queue has (an UNHELD state, or a job that
    has it); `standing`: the holds the landing lane recorded whose step is not RELEASE (`hold_step`) and whose branch is
    not unheld, each kept whatever the order says now, so a held branch never holds its own winner; `related(a, b)`: one
    branch's tip contains the other's, so they are one line of work and neither holds the other (the one lands through,
    or before, the other). Of each note's carriers, the first `prefer` ranks that can win and is not held goes on, and it
    holds every carrier it outranks but an unheld or a related one. -> {held branch: its Hold}."""
    out = dict(standing)
    for note, carried in sorted(carriers.items()):
        ranked = prefer(carried)
        win = next((i for i, e in enumerate(ranked) if e.branch not in cannot_win and e.branch not in out), None)
        if win is None:
            continue
        w = ranked[win]
        for e in ranked[win + 1:]:
            if e.branch not in unheld and e.branch not in out and not related(e.branch, w.branch):
                out[e.branch] = Hold(e.branch, w.branch, note, (e.row(), w.row()))
    return out


def hold_step(winner: str | None, note_landed: bool, carried: bool) -> str:
    """What the landing lane does with a recorded hold (section 7.5), from its winner's reading now: LANDED, PARKED
    (a DECISION no finisher answers, an abandoned branch among them), LIVE, or None when no survey row reads it, and
    whether the held branch still carries the hold's note (`carried`, prune_worktrees.carries_note). RELEASE when it
    carries the note no more (its own report leads another note: its work is its own, whatever became of the winner);
    ABANDON once the winner landed or the note it carries did (the held branch's work is superseded); RELEASE when the
    winner is parked, abandoned or gone with the note open (the held branch goes on); HOLD while the winner goes on."""
    if not carried:
        return RELEASE
    if winner == "LANDED" or note_landed:
        return ABANDON
    if winner in (None, "PARKED"):
        return RELEASE
    return HOLD


def _field(row, key: str):
    """One field of a survey row, the survey's as the lanes read it (`land_lane.row_dicts`) or as the survey returns it
    (`prune_worktrees.Row`)."""
    return row.get(key) if isinstance(row, dict) else getattr(row, key, None)


def held(rows: Iterable) -> dict[str, str]:
    """{branch: why} of every survey row the rule holds (state HELD, the why naming the branch that holds it): THE
    question every starter asks before it starts an agent, a gate, a train or a landing on a branch (section 7.5). A row
    is read by `_field`."""
    return {str(_field(r, "name")): str(_field(r, "why") or "") for r in rows if _field(r, "state") == HELD}


def integration(name: str) -> bool:
    """Whether the survey row `name` is a hand integration's branch (section 6.2): INTEGRATION_PREFIX and a slug, the
    local branch or origin's copy of it, which the survey names `origin/<branch>` (prune_worktrees.Row.origin)."""
    branch = name.removeprefix("origin/")
    return branch.startswith(INTEGRATION_PREFIX) and len(branch) > len(INTEGRATION_PREFIX)


def carried(rows: Iterable) -> dict[str, str]:
    """{branch: its carrier} of every survey row the survey reads carried (section 7.4): IN FLIGHT with a `carrier`
    (prune_worktrees.contained: a train's member, a branch a reported carrier contains or replays, a hand integration's
    part; prune_worktrees.carrying_landing_branch: a branch an enqueued pull request contains), each read into the
    fold as its branch CARRIED by that carrier (lane_import.carried_by_survey). The carrier lands it, so
    it is the carrier's, whoever the carrier is, and no lane step makes a subject of it: no train and no stamp (its row
    is not READY, train_lane.offered), no agent (review_lane.tick, beside the HELD rows), no close and no resume
    (jobs.subjects, jobs.real_step), and the jobs step says so with the row's own why. The planner keeps a part a hand
    integration carries off every arm (`integration_carried`, plan_wave.plan_held: section 6.2). THE one reader of
    carriage. A row is read by `_field`."""
    from pipeline import lane_import  # noqa: PLC0415  (scripts/pipeline/: the fold of the survey's carriage)
    return lane_import.carried_by_survey((str(_field(r, "name")), str(_field(r, "state")), str(_field(r, "carrier") or ""),
                                          _field(r, "tip")) for r in rows)


def integration_carried(rows: Iterable) -> dict[str, str]:
    """{branch: the hand integration that carries it} (section 6.2): `carried`, the carriers that are integrations
    (`integration`). The integration answers what its parts owe, so the planner keeps such a part off every arm
    (plan_wave.plan_held), and a red train's mark of one is withheld (train_lane.real_effects' `markable`: a train's own
    member is carried by its train, so the mark asks of integrations alone)."""
    return {branch: carrier for branch, carrier in carried(rows).items() if integration(carrier)}


def carried_why(carrier: str) -> str:
    """What the planner says of a branch the hand integration `carrier` carries (section 6.2): its note's waiting
    reason. The train lane says the survey row's own why (train_lane.offered)."""
    return f"contained in {carrier} (a hand integration), which lands it"


def abandon_text(branch: str, by: str, why: str, rows: Iterable[str]) -> str:
    """AN ABANDON RECORD (section 7.5): its first line names the branch, the word ABANDONED, who abandoned it and why
    (`abandons`), then the evidence rows the decision read."""
    return f"`{branch}` ABANDONED by {by}: {why}\n\n" + "".join(f"- {r}\n" for r in rows)


#: Who abandons a held branch whose winner landed (`land_lane.step_held`), as its abandon record names it.
HOLD_ABANDONER = "the landing lane"


def hold_abandon_why(winner: str, note: str) -> str:
    """The why of the abandon record the landing lane writes when a held branch's winner landed (`land_lane.step_held`):
    the winner and the hold's note, which `hold_abandon_note` reads back."""
    return f"`{winner}` carried {note} with better evidence, and landed"


def hold_abandon_note(text: str, branch: str) -> str | None:
    """The hold's note of `text` when it is the abandon record of `branch` that the landing lane wrote for a hold whose
    winner landed (`abandon_text` over `hold_abandon_why`), else None: a record the `decide` unit or the operator wrote
    is theirs, and is never read as a hold's."""
    import re  # noqa: PLC0415
    head = f"`{branch}` ABANDONED by {HOLD_ABANDONER}: "
    first = text.split("\n", 1)[0]
    if not first.startswith(head):
        return None
    m = re.fullmatch(r"`[^`]+` carried (\S+) with better evidence, and landed", first[len(head):])
    return m.group(1) if m else None


def abandons(text: str, branch: str) -> bool:
    """Is `text` the abandon record of `branch` (`abandon_text`): its first line names exactly that branch."""
    return text.startswith(f"`{branch}` ABANDONED by ")
