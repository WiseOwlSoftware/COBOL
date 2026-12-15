#!/usr/bin/env python3
"""Choose the orchestrator's next unit, and the housekeeping before it, deterministically.

    python scripts/orchestrator/next_unit.py [--operator-handoff FILE] [--handoff FILE] [--coord DIR]
                                             [--cluster LEAD ... [--work DIR]]

Prints JSON {unit, reason, housekeeping, ...}. The order (docs/rearchitecture/DESIGN-orchestrator-loop.md section 3.2),
first match wins:
  0. the OPERATOR's steer (steer.ps1) -> its next_unit; the JSON also carries `"operator": true`, which
     tells the supervisor to consume the steer when it starts the unit. It wins over every unit's handoff (a synthesized
     one included) and every check below, because the operator is the one actor that sees the whole machine. The
     campaign rule does not re-decide it either; a `campaign` steer runs the first --cluster lead.
  1. the handoff carries owner_question            -> owner-question
  2. PARKED rows of this account's landing-lane survey (`triage`: the survey's `parked`, a subject the lane parked,
     DESIGN-landing-pipeline.md section 7.4) that no job has and no `decide` unit has already answered at their tip
                                                    -> decide, naming the rows in `decision_rows`
  3. the handoff names next_unit                    -> that unit; a wave-type unit (`wave` or `campaign`) names only a WAVE, and with --cluster the campaign rule below decides
     its lane. A handoff's `enqueue` is honored only while rule 4 finds agent work: the landing and
     review lanes own the rest (waiting for a merge is no unit's work), so otherwise it falls through to rules 4
     and 5 and the reason says so
  4. AGENT WORK for the enqueue unit                 -> enqueue: the landing lane's survey lists a branch WAITING FOR
     REVIEW, or BOUNCED while the lane is neither landing it nor re-armed to and no review lane finisher takes it (a
     conflict, or a BOUNCE stop: land_lane.agent_work), or a lane attempt STOPPED or ENQUEUED is
     not yet collected (its finisher or reviewer, its leads, its landing record; a survey row STOPPED counts through
     that attempt). The landing lane lands every branch WAITING TO LAND itself, beside whatever unit runs
     (land_lane.py), so a handoff's DONE branches alone start no enqueue unit, unless the lane has no
     current survey (it is not ticking: the enqueue unit's step 3 ticks it).
  5. otherwise                                       -> wave
A unit that failed, ended split or died leaves its branches to these rules: the survey classifies each, the planner
continues a SPLIT one as a finisher, and the lanes take the finished ones, so no rule re-reads the last unit's outcome.
HELD (`held`, every choice that has one): the rows a done `decide` unit answered at their tip that are still DECISION
there. Every answer of that unit changes the row's state (units/decide.md), so a row still there is a failed answer:
the supervisor says it at every choice and asks the operator through the mailbox, once per row. A row whose `decide`
unit enqueued a pull request that has not merged yet (a landing record enqueued while the unit ran, `pending_keys`) is
PENDING, neither held nor asked again: its answer is on its way to main, which the survey reads. A row a job has (its
FINISH, `jobs.py decide`: jobs.holding over the job records, which the chooser reads itself because the survey it reads
may predate the job) is the job's, neither held nor asked: the survey reads it IN FLIGHT from its next tick.
HOUSEKEEPING (`housekeeping`, every choice but an owner question): the survey's LANDED rows, which `prune_worktrees.py
--apply` deletes once idle, and the DECISION rows an abandon record ends (the landing lane's, `land_lane.py abandon`,
or a kb/Work note's line), which `--apply --abandon` removes. The supervisor runs it before the unit starts; it is a
script's work, never a unit's.
THE CAMPAIGN RULE (--cluster LEAD, repeatable: the CAMPAIGN lane) decides every wave-type choice, from
rule 3 or rule 5: `campaign` when a lead's cluster has a ready note the PLANNER can plan (plan_wave.plannable_cluster:
notes awaiting landing, held or colliding make a lead waiting, with the planner's reason) and the last wave-type unit
was not a campaign, so
campaign waves alternate with fix-lane waves; the ready leads take turns, least recently run first, and the JSON names
the one chosen in `cluster`. A wave-type choice then carries `campaign` (run | between | waiting | landed | unknown, the
lane as a whole). With --cluster every choice but an owner question
carries `campaigns` ({lead: ready | waiting | landed | unknown}: the supervisor ends a lead's lane at `landed` and
records the map in units.jsonl) and `starved` (the leads whose ready note has waited through more than one wave-type
unit since their own last campaign wave, measured from that record). Without --cluster the output is the fix lane's,
byte for byte.
(No unit reads the quota meter: budget.py anchors on the status line's cached rate_limits, and the
usage page is never opened. A stale ledger page is NOT a reason for a unit either: a headless unit cannot publish, so the supervisor announces an owed
publish through ledger_state.py and the attended session publishes.)
"""
from __future__ import annotations

import argparse
import dataclasses
import datetime as dt
import json
import pathlib
import sys
from typing import Callable

HERE = pathlib.Path(__file__).resolve().parent
REPO = HERE.parent.parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE.parent))
sys.path.insert(0, str(HERE.parent / "spec"))
import coord  # noqa: E402
import work  # noqa: E402  (cluster_order: the one reader of cluster: and blocked_by:)
from standard_streams import ensure_utf8  # noqa: E402
from pipeline import git  # noqa: E402  (the one door to git)

WAVE_TYPES = ("wave", "campaign")


def unit_history(cdir: pathlib.Path) -> list[dict]:
    """units.jsonl, the supervisor's own record of every unit it ran, oldest first (an unreadable line is skipped)."""
    path = cdir / "units.jsonl"
    if not path.is_file():
        return []
    out = []
    for line in path.read_text(encoding="utf-8", errors="replace").splitlines():
        try:
            rec = json.loads(line)
        except ValueError:
            continue
        if isinstance(rec, dict):
            out.append(rec)
    return out


def ran_campaign(rec: dict, lead: str) -> bool:
    """A campaign unit of `lead`. A line written before the supervisor named the cluster ran the one lead it had."""
    return rec.get("unit") == "campaign" and rec.get("cluster", lead) == lead


def lane_states(leads: list[str], work_dir: pathlib.Path) -> dict[str, dict]:
    """Each lead's lane, from work.py's cluster_order (the one reader of cluster: and blocked_by:)."""
    items = work.load(work_dir)
    lanes = {}
    for lead in leads:
        view = work.cluster_order(items, lead)
        ready = [n["id"] for n in view["notes"] if n["ready"]]
        state = ("unknown" if not view["named"] else "landed" if not view["notes"]
                 else "ready" if ready else "waiting")
        lanes[lead] = {"state": state, "ready": ready, "notes": view["notes"]}
    return lanes


def started_at(rec: dict) -> dt.datetime | None:
    """A units.jsonl line's start, offset-aware, or None when it has none the walk can trust."""
    try:
        when = dt.datetime.fromisoformat(str(rec["started_at"]).replace("Z", "+00:00"))
    except (KeyError, ValueError):
        return None
    return when if when.tzinfo is not None else None


def starved(lanes: dict[str, dict], history: list[dict], now: dt.datetime) -> list[dict]:
    """The leads whose ready note has waited through MORE THAN ONE wave-type unit since their own last campaign wave
    (a lead can wait hours through many units, and nothing would say so).
    Measured from the per-choice lane state the supervisor records in units.jsonl (`campaigns`): the walk back from
    the newest unit stops at the lead's
    own campaign unit or at a line that did not record the lead ready, so a gap in the record under-reports, never
    over-reports. `hours` runs from the oldest unit of that unbroken run to now."""
    out = []
    for lead, lane in lanes.items():
        if lane["state"] != "ready":
            continue
        since, waves = None, 0
        for rec in reversed(history):
            if ran_campaign(rec, lead) or (rec.get("campaigns") or {}).get(lead) != "ready":
                break
            when = started_at(rec)
            if when is None:
                break
            since = when
            waves += rec.get("unit") in WAVE_TYPES
        if waves > 1 and since is not None:
            last = next((r.get("started_at") for r in reversed(history) if ran_campaign(r, lead)), None)
            out.append({"cluster": lead, "hours": round((now - since).total_seconds() / 3600, 1), "waves": waves,
                        "last_campaign_at": last})
    return out


def enqueue_chains(history: list[dict]) -> list[dict]:
    """The drift measure of every run of two or more consecutive `enqueue` units in units.jsonl, oldest
    first, each {units, started_at, hours (the units' own durations summed), reasons}. A `meter` line between two is
    invisible (the retired read-only unit, whose lines the history still holds: it was no part of the
    work chain), any other unit ends the run. A chain is the
    footprint of a handoff that named `enqueue` for work the lanes own; the choice above does not start one, so a
    chain that starts is a regression."""
    chains: list[list[dict]] = []
    run: list[dict] = []
    for rec in [*history, {"unit": None}]:
        if rec.get("unit") == "meter":
            continue
        if rec.get("unit") == "enqueue":
            run.append(rec)
            continue
        if len(run) > 1:
            chains.append(run)
        run = []
    return [{"units": len(r), "started_at": r[0].get("started_at"),
             "hours": round(sum(float(u.get("duration_s") or 0) for u in r) / 3600, 2),
             "reasons": [u.get("reason", "") for u in r]} for r in chains]


def lane_why(lead: str, lane: dict) -> str:
    if lane["state"] == "unknown":
        return f"no kb/Work note names the cluster {lead}"
    if lane["state"] == "landed":
        return f"the cluster {lead} is landed: the campaign lane ends"
    if lane.get("unplannable"):
        return f"campaign {lead}: {len(lane['ready'])} ready note(s) but {lane['unplannable']}"
    return f"campaign {lead}: no ready note (" + "; ".join(
        f"{n['id']} waits on {', '.join(n['waiting_on'])}" for n in lane["notes"][:4]) + ")"


#: What the campaign rule asks of the planner for one lead: its plannability (plan_wave.Plannable), or None when the
#: planner could not read the work (said on stderr; the lead then stays ready by the register alone).
Planner = Callable[[str], "plan_wave.Plannable | None"]


def planner_over(cdir: pathlib.Path) -> Planner:
    """plan_wave.plannable_cluster over the chooser's own coordination directory `cdir`: the planner's reading is the
    only one of whether a lead's ready notes can be planned (awaiting landing, held, colliding), so the chooser holds no
    copy of those rules, and both read the same dispatch ledger and reports."""
    def ask(lead: str) -> "plan_wave.Plannable | None":
        import plan_wave  # noqa: PLC0415  (it imports the planner's modules: only a ready lead needs it)
        try:
            return plan_wave.plannable_cluster(lead, cdir)
        except plan_wave.PlanUnavailable as e:
            print(f"next_unit: the planner could not read campaign {lead}: {e}", file=sys.stderr)
            return None
    return ask


#: THE OPERATOR'S CAMPAIGN-ONLY STEER: while `<coord>/campaign-only.json` exists, every wave-type choice
#: is the campaign's, never the fix lane's: no fix-lane wave runs between campaign waves, and a campaign with no ready
#: note IDLES (the landing and review lanes still tick) instead of starting other work. An owner priority order freezes
#: all other work; the alternation gave the campaign every other wave. `steer.ps1 -CampaignOnly <reason>` writes it and
#: `steer.ps1 -EndCampaignOnly` removes it; the supervisor reads it at every choice, so neither needs a restart.
CAMPAIGN_ONLY = "campaign-only.json"


def campaign_only(cdir: pathlib.Path) -> dict | None:
    """The operator's campaign-only steer ({reason, set_at}), or None when the file is absent. A file that does not
    read as a JSON object with a reason FAILS LOUDLY: guessing either way would run work the owner froze, or freeze work
    silently."""
    path = cdir / CAMPAIGN_ONLY
    try:
        text = path.read_text(encoding="utf-8-sig")
    except FileNotFoundError:
        return None
    steer = json.loads(text)
    if not isinstance(steer, dict) or not steer.get("reason"):
        raise ValueError(f"{path}: a campaign-only steer is a JSON object with a `reason` (steer.ps1 -CampaignOnly)")
    return steer


def campaign_choice(lanes: dict[str, dict], history: list[dict], named_reason: str | None,
                    only: dict | None = None, planner: Planner | None = None) -> dict[str, str]:
    """The campaign rule: the lane a wave-type unit runs. `named_reason` is the handoff's reason when the last handoff
    named the wave, else None; the alternation is the supervisor's rule, not the model's, so the
    handoff's reason is kept in the log and decides nothing. With the operator's campaign-only steer (`only`), no
    fix-lane wave runs: campaign waves follow one another, and with no ready lead the loop idles.

    A lead is READY only when the register says so AND the planner can plan one of its ready notes (`planner`; None
    asks nobody, so the register alone decides: the seam of a fixture register). The leads are asked in turn order and
    the first plannable one runs; a lead the planner places no group for is set `waiting` in `lanes` (its `unplannable`
    says why), so the recorded lane state and the starvation measure read it as waiting, and a choice with no plannable
    lead is the no-ready-lead choice."""
    named = "" if named_reason is None else f"named by the last handoff: {named_reason}; "
    ready = [lead for lead, lane in lanes.items() if lane["state"] == "ready"]
    wave_types = [r for r in history if r.get("unit") in WAVE_TYPES]
    if ready and only is None and wave_types and wave_types[-1].get("unit") == "campaign":
        return {"unit": "wave", "reason": named + f"a fix-lane wave between campaign waves ({', '.join(ready)} ready)",
                "campaign": "between"}
    # Round-robin: the ready lead whose own last campaign unit is oldest (never run = oldest), ties in -Cluster order.
    last_run = {lead: max((i for i, r in enumerate(history) if ran_campaign(r, lead)), default=-1) for lead in ready}
    for lead in sorted(ready, key=lambda k: (last_run[k], ready.index(k))):
        verdict = planner(lead) if planner else None
        if verdict is not None and not verdict.ok:
            lanes[lead]["state"], lanes[lead]["unplannable"] = "waiting", verdict.why
            continue
        ids = lanes[lead]["ready"]
        handoff = "" if named_reason is None else f"; the handoff named wave: {named_reason}"
        unread = "" if planner is None or verdict is not None else "; the planner could not be read: the register alone decides"
        return {"unit": "campaign", "cluster": lead,
                "reason": f"campaign {lead}: {len(ids)} ready note(s): {', '.join(ids[:6])}{unread}{handoff}",
                "campaign": "run"}
    states = [lane["state"] for lane in lanes.values()]
    overall = "waiting" if "waiting" in states else "landed" if all(s == "landed" for s in states) else "unknown"
    why = "; ".join(lane_why(k, v) for k, v in lanes.items())
    if only is not None:
        return {"unit": "idle", "reason": named + why + f"; campaign only ({only['reason']}): no fix-lane wave",
                "campaign": overall}
    return {"unit": "wave", "reason": named + why, "campaign": overall}


#: The unit that answers the PARKED rows (`triage`: no script, finisher, lane step or job owns them; units/decide.md).
DECIDE = "decide"


@dataclasses.dataclass(frozen=True)
class Triage:
    """THE one reading of a landing-lane survey's own rows for the chooser. Every DECISION row of this account is in
    exactly one of `decide`, `abandon`, `finisher`, `job_holds`, `lane_closes`, `pending` and `answered`; a foreign row
    (another account's, or one whose owner cannot be read) is in none. Only a PARKED row (the survey's `parked`,
    DESIGN-landing-pipeline.md section 7.4) is ever the `decide` unit's: a row a finisher, a lane step or a job owns is
    that owner's, and a choice between branches that carry one note is the rule of evidence's (section 7.5)."""
    decide: list[str]      # `branch@tip` of each PARKED row no job has and no unit answered at it: the `decide` unit's
    abandon: list[str]     # branches an abandon record names (the landing lane's or a kb/Work note's): `prune_worktrees.py
                           # --apply --abandon`
    finisher: list[str]    # branches a finisher answers (the planner's or the review lane's): no decision to make
    answered: list[str]    # `branch@tip` a done `decide` unit already had at this tip and whose answer changed
                           # nothing: never asked again, named in every choice (`held`), escalated to the operator
    landed: int            # LANDED rows: `prune_worktrees.py --apply` deletes each once it is idle
    pending: list[str] = dataclasses.field(default_factory=list)   # `branch@tip` whose unit's answer is an
                           # enqueued, unmerged pull request (`pending_keys`): neither held nor asked again
    job_holds: list[str] = dataclasses.field(default_factory=list)   # branches a job has (jobs.holding: a `decide`
                           # unit's FINISH): the job's until it returns, neither held nor asked
    lane_closes: list[str] = dataclasses.field(default_factory=list)   # finished branches whose tip is past the
                           # report's head (prune_worktrees.lane_closes): the landing lane closes them (section 8.3)
    shelved: int = 0       # SHELVED rows (a train that is over) no member still takes commits from: `prune_worktrees.py
                           # --apply` deletes each once idle


def row_key(row: dict) -> str:
    """A row at its tip: a decision answers the branch AS IT WAS, so a commit since makes it a new question."""
    return f"{row.get('name')}@{row.get('tip') or ''}"


def answered_keys(history: list[dict]) -> set[str]:
    """The `branch@tip` keys every `decide` unit that ended `done` was given (units.jsonl `decision_rows`). A failed
    or killed unit answered nothing, so its rows are asked again."""
    return {k for r in history if r.get("unit") == DECIDE and r.get("handoff_outcome") == "done"
            for k in r.get("decision_rows") or []}


#: How long after a `decide` unit ends a pull request it enqueued may be recorded (the enqueue's record is written as the
#: unit hands off).
PENDING_SLACK_MIN = 10


def pending_keys(history: list[dict], landings: list[dict]) -> set[str]:
    """The `branch@tip` keys of every done `decide` unit that enqueued a pull request still unmerged: a landing record
    (landing_measure.py's) enqueued between the unit's start and PENDING_SLACK_MIN after its end, with no merged stamp.
    The unit recorded its answer in kb/Work notes on that pull request's branch, and the survey reads main: until the
    pull request merges the row still reads DECISION, and that is no failed answer."""
    import landing_measure  # noqa: PLC0415  (the landing records' one reader)

    def when(text: object) -> float | None:
        try:
            return landing_measure.iso_time(str(text)).timestamp()
        except (ValueError, TypeError):
            return None
    open_at = [t for r in landings if not r.get("merged") and (t := when(r.get("enqueued"))) is not None]
    out: set[str] = set()
    for r in history:
        if r.get("unit") != DECIDE or r.get("handoff_outcome") != "done":
            continue
        start, end = when(r.get("started_at")), when(r.get("ended_at"))
        if start is None or end is None:
            continue
        if any(start <= t <= end + PENDING_SLACK_MIN * 60 for t in open_at):
            out.update(r.get("decision_rows") or [])
    return out


def triage(rows: list[dict], answered: set[str], abandoned: Callable[[list[str]], dict[str, str]],
           pending: set[str] | frozenset[str] = frozenset(), *,
           jobs_have: Callable[[list[str]], dict[str, str]]) -> Triage:
    """Sort the survey's own rows. `abandoned(branches)`: prune_worktrees.abandon_records over the lane's records and the
    register, asked once for every DECISION branch; `pending` the rows whose answer is an enqueued pull request
    (`pending_keys`); `jobs_have(branches)`: {branch: job id} of the branches a job has now (jobs.holding over the job
    records), asked once for every DECISION branch. A row the survey does not read `parked` is no `decide` unit's."""
    own = [r for r in rows if not r.get("foreign")]
    decisions = [r for r in own if r.get("state") == "DECISION"]
    names = [r["name"] for r in decisions]
    recorded = abandoned(names) if decisions else {}
    working = jobs_have(names) if decisions else {}
    out: dict[str, list[str]] = {"decide": [], "abandon": [], "finisher": [], "answered": [], "pending": [],
                                 "job_holds": [], "lane_closes": []}
    for r in decisions:
        if r["name"] in recorded:
            out["abandon"].append(r["name"])
        elif r.get("finisher"):
            out["finisher"].append(r["name"])
        elif r["name"] in working:
            out["job_holds"].append(r["name"])
        elif not r.get("parked"):
            out["lane_closes"].append(r["name"])
        elif row_key(r) in pending:
            out["pending"].append(row_key(r))
        elif row_key(r) in answered:
            out["answered"].append(row_key(r))
        else:
            out["decide"].append(row_key(r))
    return Triage(**out, landed=sum(r.get("state") == "LANDED" for r in own),
                  shelved=sum(r.get("state") == "SHELVED" and not r.get("takers") for r in own))


def survey_triage(cdir: pathlib.Path, history: list[dict], work_dir: pathlib.Path,
                  now: dt.datetime | None = None) -> tuple[Triage | None, str]:
    """`triage` of the landing lane's current survey, or (None, why) when the lane has none younger than
    land_lane.SURVEY_MAX_AGE_MIN: rows read from an old survey would decide branches as they were, not as they are."""
    import land_lane  # noqa: PLC0415  (it imports enqueue.py, capacity and ruleset)
    import prune_worktrees  # noqa: PLC0415  (abandon_records: the one reader of an ABANDONED record)
    lane = land_lane.view(cdir)
    age = lane.survey_age_min(now)
    if age is None or age > land_lane.SURVEY_MAX_AGE_MIN:
        return None, ("the landing lane has no survey" if age is None else f"the landing lane's survey is {age:.0f} min old")
    import landing_measure  # noqa: PLC0415  (the landing records: a decide unit's enqueued answer)
    import jobs  # noqa: PLC0415  (the job records: a decide unit's FINISH, jobs.holding)
    landings = landing_measure.read_all(cdir / landing_measure.FILE)
    lane_jobs = jobs.load(cdir)
    at = (now or dt.datetime.now(dt.timezone.utc)).timestamp()
    return triage(lane.rows, answered_keys(history),
                  lambda names: prune_worktrees.abandon_records(names, work_dir, cdir), pending_keys(history, landings),
                  jobs_have=lambda names: {b: j.id for b in names if (j := jobs.holding(cdir, b, at, lane_jobs))}), ""


def housekeeping(t: Triage | None) -> dict:
    """What the supervisor runs before the unit (`prune_worktrees.py --apply [--abandon B ...]`), or {} for nothing."""
    if t is None or not (t.landed or t.shelved or t.abandon):
        return {}
    return {"landed": t.landed, "shelved": t.shelved, "abandon": t.abandon}


def decide_choice(t: Triage | None) -> dict | None:
    """Rule 2: a `decide` unit for the rows `triage` could not decide, else None."""
    if t is None or not t.decide:
        return None
    left = f"; {len(t.answered)} answered before, still DECISION, held for the operator" if t.answered else ""
    return {"unit": DECIDE, "reason": f"{len(t.decide)} PARKED row(s) need a decision: {', '.join(t.decide[:6])}{left}",
            "decision_rows": t.decide}


def base_choice(h: dict, cdir: pathlib.Path, t: Triage | None) -> dict:
    """Rules 2 to 5: the unit, before the campaign rule decides the lane of a wave-type one.

    A handoff's `enqueue` is a REQUEST, not an order: `enqueue` is the one unit whose work the lanes
    own (the landing lane lands and the review lane reviews, beside whatever unit runs), so rule 3 honors the name only
    while `enqueue_work` (rule 4's one reader) finds work no lane owns. Otherwise the choice falls through to rules 4
    and 5 and says so: a handoff that names `enqueue` to wait for a merge does not chain one enqueue unit after
    another while the waves and campaigns wait."""
    if decided := decide_choice(t):
        return decided
    named = h.get("next_unit")
    if named and named != "enqueue":
        return {"unit": named, "reason": "named by the last handoff: " + h.get("next_unit_reason", "")}
    landing = enqueue_work(h, cdir)
    if named and landing:
        return {"unit": "enqueue", "reason": "named by the last handoff: " + h.get("next_unit_reason", "") + "; "
                                             + landing["reason"]}
    choice = landing or {"unit": "wave", "reason": "nothing pending"}
    if named:
        choice["reason"] = ("the last handoff named enqueue for work the lanes own (a merge to wait for, a branch to "
                            "land or review), so no enqueue unit runs; " + choice["reason"])
    return choice


def enqueue_work(h: dict, cdir: pathlib.Path) -> dict[str, str] | None:
    """Rule 4: an `enqueue` unit only for what its agents (or its clerk and records) must do — the landing lane lands
    the branches WAITING TO LAND itself (land_lane.agent_work), and the review lane reviews the branches
    WAITING FOR REVIEW and finishes the CONFLICT, REFUSAL and BOUNCE stops (review_lane.agent_work: only its holds, or
    its own work while it is not ticking, reach the unit). DONE branches in a handoff start one
    only while the lane has no survey younger than land_lane.SURVEY_MAX_AGE_MIN: the lane is not ticking, and the
    enqueue unit's step 3 ticks it."""
    import land_lane  # noqa: PLC0415  (it imports enqueue.py, capacity and ruleset: only rules 2 and 4 need them)
    import review_lane  # noqa: PLC0415  (and the review lane's holds: what its agents could not do)
    work = land_lane.agent_work(cdir)
    reasons = [*work.reasons, *review_lane.agent_work(cdir)]
    if reasons:
        return {"unit": "enqueue", "reason": "agent work for the enqueue unit: " + "; ".join(reasons)}
    done = [b["branch"] for b in h.get("branches_pending", []) if b.get("status") == "DONE"]
    if done and (work.survey_age_min is None or work.survey_age_min > land_lane.SURVEY_MAX_AGE_MIN):
        return {"unit": "enqueue", "reason": f"finished branches waiting: {', '.join(done)}; the landing lane has no "
                                             f"survey in {land_lane.SURVEY_MAX_AGE_MIN} min (the enqueue unit ticks it)"}
    return None


def choose(handoff: dict | None, cdir: pathlib.Path, now: dt.datetime,
           clusters: list[str] | None = None, work_dir: pathlib.Path = work.WORK,
           operator: dict | None = None, planner: Planner | None = None) -> dict:
    h = handoff or {}
    history = unit_history(cdir)
    if h.get("owner_question") and not (operator and operator.get("next_unit")):
        return {"unit": "owner-question", "reason": "the last handoff asks the owner"}
    t, unread = survey_triage(cdir, history, work_dir)
    choice = pick(h, cdir, t, clusters, work_dir, operator, history, now, planner)
    choice["housekeeping"] = housekeeping(t)
    if t is not None and t.answered:
        choice["held"] = t.answered
    if unread:
        choice["survey"] = unread + ": no DECISION row read, no housekeeping"
    return choice


def pick(h: dict, cdir: pathlib.Path, t: Triage | None, clusters: list[str] | None, work_dir: pathlib.Path,
         operator: dict | None, history: list[dict], now: dt.datetime, planner: Planner | None = None) -> dict:
    """Rules 0 and 2 to 5, then the campaign rule (rule 1, the owner question, is `choose`'s)."""
    if operator and operator.get("next_unit"):
        # Rule 0: the operator's steer names the unit itself, so neither rules 1-5 nor the campaign rule re-decide it.
        choice = {"unit": operator["next_unit"], "reason": "the operator: " + operator.get("next_unit_reason", ""),
                  "operator": True}
        if choice["unit"] == "campaign" and clusters:
            choice["cluster"] = clusters[0]  # a steer names no lead: it runs the first (`-Unit campaign` is a steer)
    else:
        choice = base_choice(h, cdir, t)
    only = campaign_only(cdir)
    if not clusters:
        if only is not None and choice["unit"] in WAVE_TYPES and not choice.get("operator"):
            # the steer froze the fix lane and no campaign lane runs (none named, or each landed): idle,
            # and say how to end it, rather than start the work the owner froze.
            return {"unit": "idle", "reason": f"campaign only ({only['reason']}) and no campaign lane runs: end it with "
                                              "steer.ps1 -EndCampaignOnly, or restart the loop with -Cluster"}
        return choice
    lanes = lane_states(clusters, work_dir)
    if choice["unit"] in WAVE_TYPES and not choice.get("operator"):
        # The handoff named THIS wave only when its next_unit is wave-type.
        named = h.get("next_unit_reason", "") if h.get("next_unit") in WAVE_TYPES else None
        choice = campaign_choice(lanes, history, named, only, planner)
    choice["campaigns"] = {lead: lane["state"] for lead, lane in lanes.items()}
    choice["starved"] = starved(lanes, history, now)
    return choice


def read_handoff(path: str | None) -> dict | None:
    """A handoff file's JSON, or None when it is not named, absent or unreadable."""
    if not path:
        return None
    try:
        return json.loads(pathlib.Path(path).read_text(encoding="utf-8"))
    except (OSError, ValueError):
        return None


#: A STALL: the last STALL_WINDOW units all ended `done`, each in under STALL_MAX_S seconds, and they were at most
#: STALL_DISTINCT distinct unit types, so the loop keeps choosing the same one or two units and none of them runs long
#: enough to launch and await a fleet. Unit types, not reasons: a reason carries the note ids of the moment, which vary
#: from one unit to the next of the same stall. Each threshold is the smallest that names both stalls of record (an
#: enqueue unit chosen over and over for attempts it never collected; a wave and a campaign alternating, each planning
#: 0 groups) and no unit that ran a Workflow (those run past 15 minutes).
STALL_WINDOW = 6
STALL_MAX_S = 300
STALL_DISTINCT = 2


def stall(history: list[dict]) -> str | None:
    """What the loop is stalled on (one line), or None: the last STALL_WINDOW units of units.jsonl, as STALL says."""
    last = history[-STALL_WINDOW:]
    if len(last) < STALL_WINDOW or any(r.get("handoff_outcome") != "done" or float(r.get("duration_s") or 0) >= STALL_MAX_S
                                       for r in last):
        return None
    units = sorted({str(r.get("unit")) for r in last})
    if len(units) > STALL_DISTINCT:
        return None
    since = str(last[0].get("started_at", ""))[:16]
    latest = {str(r.get("unit")): str(r.get("reason")) for r in last}
    return (f"the last {STALL_WINDOW} units since {since} each ended done in under {STALL_MAX_S} s, choosing only "
            + "; ".join(f"{u} (latest reason: {latest[u]})" for u in units))


def raise_stall(cdir: pathlib.Path, history: list[dict]) -> None:
    """Name a stall in the running account's inbox, once while its message stays open (the attended session acts: an
    EXAMINE line, a hold, a defect in the choice; closed while the stall lasts, the next choice names it again). The
    choice itself is unchanged, and a message that cannot be written is said on stderr, never a failed choice."""
    what = stall(history)
    if not what:
        return
    import mailbox  # noqa: PLC0415  (only a stall writes a message)
    tail = " — read their handoffs (logs/*.handoff.json) and act on what holds the work."
    body = (what if len(what) + len(tail) <= mailbox.BODY_MAX else what[:mailbox.BODY_MAX - len(tail) - 1] + "…") + tail
    try:
        to = mailbox.account_lane(cdir)
        path = mailbox.send(cdir, to=to, sender="loop", kind="question", unless_pending=True,
                            subject="loop stall: the same units, none of them launching work", body=body,
                            refs=["scripts/orchestrator/next_unit.py"])
    except (mailbox.Malformed, OSError) as e:
        print(f"next_unit: ⛔ a loop stall could not be written to the inbox ({e}): {what}", file=sys.stderr)
        return
    if path:
        print(f"next_unit: loop stall named in the {to} inbox ({path.name})", file=sys.stderr)


#: THE STALL BACK-OFF: a named stall alone did not stop the loop choosing the same no-op unit again (six campaign units
#: in 30 minutes, each re-running the planner and dispatching nothing). While `stall` holds, the loop chooses a unit only
#: when something the choice reads has changed since the last one: main's commit (the register lives there), the
#: register directory and the dispatch ledger (`stall_inputs`). Unchanged, the choice is `idle`, which the supervisor
#: waits out and asks again; changed, one unit runs, and if it too is a no-op the hold takes the new inputs. An
#: operator's steer is an order and is never held.
STALL_HOLD = "stall-hold.json"


def stall_inputs(cdir: pathlib.Path, work_dir: pathlib.Path) -> str:
    """One value for what a choice reads: main's commit, the register's files (name, size, modification time) and the
    dispatch ledger's bytes."""
    import hashlib  # noqa: PLC0415  (only the stall back-off needs it)
    h = hashlib.sha256()
    for ref in ("refs/remotes/origin/main", "HEAD"):
        r = git.run("-C", REPO, "rev-parse", "--verify", "--quiet", ref, check=False)
        h.update(f"{ref}={r.stdout.strip()}\n".encode())
    if work_dir.is_dir():
        for p in sorted(work_dir.rglob("*.md")):
            st = p.stat()
            h.update(f"{p.relative_to(work_dir).as_posix()}:{st.st_size}:{st.st_mtime_ns}\n".encode())
    ledger = cdir / coord.DISPATCH_LEDGER
    h.update(ledger.read_bytes() if ledger.is_file() else b"no ledger")
    return h.hexdigest()


def hold_for_stall(cdir: pathlib.Path, history: list[dict], inputs: str, now: dt.datetime) -> dict | None:
    """The `idle` choice that holds a stalled loop (STALL_HOLD above), or None when the loop may choose. Keeps
    `<coord>/stall-hold.json` (the inputs the hold was taken at, and since when); a loop not stalled has none."""
    path = cdir / STALL_HOLD
    what = stall(history)
    if not what:
        path.unlink(missing_ok=True)
        return None
    try:
        hold = json.loads(path.read_text(encoding="utf-8"))
    except (OSError, ValueError):
        hold = None
    if isinstance(hold, dict) and hold.get("inputs") == inputs:
        return {"unit": "idle", "reason": f"stall back-off: {what}; nothing the choice reads has changed since "
                f"{hold.get('since', '?')[:16]} (main, the register, the dispatch ledger), so the loop chooses again "
                "when one does"}
    first = not isinstance(hold, dict)
    coord.write_json(path, {"inputs": inputs, "since": now.isoformat()})
    if first:
        return {"unit": "idle", "reason": f"stall back-off: {what}; the loop chooses again when main, the register or "
                "the dispatch ledger changes"}
    return None


#: The queued landing attempts an enqueue unit was chosen for (land_lane.snapshot), in the coordination directory,
#: with the identity of the handoff the choice was made after (`handoff_identity`).
ENQUEUE_SNAPSHOT = "enqueue-queued.json"


def handoff_identity(path: str | None) -> str:
    """The last handoff FILE as one value: its modification time and a hash of its bytes ("none" when there is none).
    The time tells two units apart whose handoffs say the same words; the hash, a file rewritten in the same tick."""
    import hashlib  # noqa: PLC0415  (only the enqueue snapshot needs it)
    p = pathlib.Path(path) if path else None
    if p is None or not p.is_file():
        return "none"
    return f"{p.stat().st_mtime_ns}:{hashlib.sha256(p.read_bytes()).hexdigest()}"


def settle_enqueue_snapshot(handoff: dict | None, identity: str, cdir: pathlib.Path) -> bool:
    """Before the next choice: the enqueue unit chosen with a snapshot read each queued attempt it names for leads.
    While the last handoff is still the one that choice was made after (`identity` equals the snapshot's), that unit
    has not ended: the snapshot stays and nothing is collected, whoever runs this (the supervisor, a dry run, a hand
    diagnosis). Once the handoff has moved on, a `done` enqueue handoff collects the attempts (land_lane.collect_snapshot)
    and any other end leaves them as agent work; the snapshot goes either way. Returns whether a snapshot is still
    pending. Said on stderr: stdout is the choice's JSON."""
    import land_lane  # noqa: PLC0415  (as in enqueue_work)
    snap = cdir / ENQUEUE_SNAPSHOT
    if not snap.exists():
        return False
    if coord.read_json(snap, {}).get("chosen_after") == identity:
        return True
    if handoff and handoff.get("unit") == "enqueue" and handoff.get("outcome") == "done":
        land_lane.collect_snapshot(cdir, snap, say=lambda s: print(s, file=sys.stderr))
    snap.unlink()
    return False


def snapshot_enqueue(cdir: pathlib.Path, identity: str) -> None:
    """As the enqueue unit is chosen: the queued attempts it is chosen for, and the handoff the choice follows."""
    import land_lane  # noqa: PLC0415  (as in enqueue_work)
    snap = cdir / ENQUEUE_SNAPSHOT
    land_lane.snapshot(cdir, snap)
    coord.write_json(snap, {**coord.read_json(snap, {}), "chosen_after": identity})


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--operator-handoff", help="the operator's steer, handoff.operator.json, already validated by the "
                    "supervisor against handoff.schema.json (absent or unreadable = none)")
    ap.add_argument("--handoff", help="the last unit's handoff.json (absent or unreadable = none)")
    ap.add_argument("--coord")
    ap.add_argument("--now")
    ap.add_argument("--cluster", action="append", default=[],
                    help="a campaign lane's lead (repeatable, in the supervisor's -Cluster order)")
    ap.add_argument("--work", default=str(work.WORK), help="the register directory (a test seam: the planner is asked "
                    "only of the default register, so a campaign is ready by that register alone)")
    ap.add_argument("--enqueue-chains", action="store_true",
                    help="print the runs of consecutive enqueue units in units.jsonl as JSON (kb/Work PB4180) and exit")
    a = ap.parse_args(argv)
    if a.enqueue_chains:
        print(json.dumps(enqueue_chains(unit_history(coord.coord_dir(a.coord)))))
        return 0
    handoff, operator = read_handoff(a.handoff), read_handoff(a.operator_handoff)
    cdir = coord.coord_dir(a.coord)
    identity = handoff_identity(a.handoff)
    pending = settle_enqueue_snapshot(handoff, identity, cdir)
    history = unit_history(cdir)
    raise_stall(cdir, history)
    now = dt.datetime.fromisoformat(a.now) if a.now else dt.datetime.now(dt.timezone.utc)
    if operator is None and (held := hold_for_stall(cdir, history, stall_inputs(cdir, pathlib.Path(a.work)), now)):
        print(json.dumps(held))
        return 0
    # The planner is asked of the real register only: `--work` is a fixture register the planner cannot read.
    planner = planner_over(cdir) if pathlib.Path(a.work) == work.WORK else None
    choice = choose(handoff, cdir, now, a.cluster, pathlib.Path(a.work), operator, planner)
    if choice.get("unit") == "enqueue" and not pending:
        snapshot_enqueue(cdir, identity)
    print(json.dumps(choice))
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
