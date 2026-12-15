#!/usr/bin/env python3
"""progress.py — the loop's progress line, and the stalls it names (kb/Work PB3638 defect 3).

WHY. Work running with no updates or progress for multiple
hours is a failure: other items simply block and also make no progress. Without this line a unit can write two milestones
in two hours, and the operator learns where a tier-1 note stands only by reading the wave's files. The supervisor
(`orchestrate.ps1`) runs this script every `-ProgressSeconds` while a unit runs, in the background like its other
ticks, says the line in its log, and posts each NEW stall to the mailbox of the lane that dispatched the group, once per stalled item (a message
per tick would wake the attended session every ten minutes for news it already has).

THE LINE, read from the coordination directory only (no git, no GitHub: it runs every few minutes):
  groups        every dispatch-ledger group (coord.ledger_groups: the dispatched work still in flight) by its
                state: RUNNING (no report answers it, reports.answers, and it has left an act), QUEUED (no report
                and no act: the rolling wave has not started it), NOT STARTED and ENDED (below), DONE and reviewed CLEAN, DONE with
                review FINDINGS, DONE and not yet reviewed, or another status (SPLIT, DISCHARGED, BLOCKED,
                GATE-PENDING)
  landings      the landing records (landing_measure.read_all) enqueued and merged since the unit started (whether a
                pull request is in the merge queue NOW is the hosting service's to say: a record enqueued and never
                merged may be a closed pull request, so the line does not guess)
  oldest        the item that has waited longest, and on what
  reviewed      the groups whose branch review has a verdict, and how many of them drew FINDINGS at round 1 (a CLEAN
                stamp at round 2 or later means round 1 found something): the round-1 FINDINGS rate
  queue empty   the minutes of the unit's window in which no landing record was enqueued and unmerged (the merge queue
                sat empty). A record with no merged stamp counts as in the queue for at most
                `QUEUE_OPEN_MAX_MIN` after its enqueue, so a closed, never-merged record cannot fill the
                window forever; a pull request queued longer than that is under-counted
A QUEUED GROUP IS NOT A STALLED GROUP. The ledger stamps `at` once for the whole wave, when it is planned,
and the rolling wave starts a group only when a worker is free (a wave of eight groups at concurrency six starts two of them
an hour later), so a group's `at` is no clock of its own. A group with no report and no act in the coordination directory
(`group_activity`: the first thing an implementer does is make its scratch directory, MANDATORY-PRACTICES P16) has not begun:
it is `queued`, counted apart from `running`, and neither mailed as a STALL nor held to a limit. A queued group is
ORPHANED when its wave has begun (a group of it left an act or a report) and has left none for `ORPHAN_IDLE_MIN` minutes with
no group running, so its runner is gone and will never start it: `answer_orphans` writes the `NOT STARTED` report that answers
its dispatch, so the notes it holds return to the planner (an unanswered dispatch holds its notes, `held_by_dispatch`).
A GROUP'S JOB BINDS IT BY REGISTRATION (DESIGN-landing-pipeline.md section 8.1, jobs.py): the dispatch registers a job
for each group (make_dispatch_specs.py, or `jobs.py register` by hand) naming its scratch directory, wherever that is;
the newest act there and the job's heartbeat are acts of the group, and a group whose job is alive is RUNNING, never
queued, NOT STARTED or ENDED, however its agent's prompt is worded.
START EVIDENCE, NOT THE LEDGER. A group's agent is read from its transcript (agent_evidence.group_agents:
every account's subagent transcripts, bound to a group by the dispatch spec name the prompt carries; a Workflow journal
says how the agent ended), and a transcript's mtime is an act of its group. A group whose newest agent ENDED more than
`agent_evidence.ENDED_GRACE_MIN` ago with no report is ENDED (an agent that dies at its first model call leaves its group,
which made a scratch directory, reading `running` and STALLing for hours); a queued group with no evidence
`LAUNCH_WINDOW_MIN` after its dispatch, in a wave where nothing runs or moved for that long, is NOT STARTED. Neither is a
stall: each is mailed ONCE to its dispatching lane with its release command (`post_unstarted`, with --post).
A GATE IS NEVER SILENT. A gate in its test phase and a gate waiting in the slot queue write a line to their
console log at least every `capacity.HEARTBEAT_S`; the gate's output is redirected into the group's scratch directory,
so the line is an act of the group (`group_activity`). The two heartbeats fit twice in `STALL_IDLE_MIN`.
TWO SIGNALS, TWO WORDS. A STALL means a group stopped MOVING: a group RUNNING, or a DONE report awaiting
its review, with no act in the coordination directory for `STALL_IDLE_MIN` minutes (`group_activity`: the group's scratch
directory, its scratch files and its reports, and for a DONE report the worktree's last act). A gate waiting for a slot or
running its tests writes a heartbeat line to its log, so neither is a stall. OVER-SIZE means a group still MOVING that
is past its limit: `RUNNING_LIMIT_MIN` (the owner's unit hand-off, 60 minutes) or its campaign's own `running_limit_min:`
(work.campaign_running_limit), or a DONE report awaiting its review past
`REVIEW_LIMIT_MIN` (half the owner's 30-minute dispatch-to-queue bar). Over-size is a finding about the SIZE of the work:
it is counted in the PROGRESS line, per wave, and never mailed. Only a stall is mailed.
A DONE REPORT IS NOT YET A RETURN. The rolling wave starts a branch's review only when its implementer
RETURNS, and an implementer writes its report, then gates the tip it reports and fills the gate line in at the verdict, so
the report's mtime can be a whole gate (25 to 60 minutes) before the return. `implementer_activity` reads the report's own
worktree: a gate holding its lock there means the implementer is still working (the group counts as running, with the
idle clock of its activity, from its dispatch), and otherwise the review clock starts at the newest of the report's mtime and the
worktree's last act (its HEAD log, its STATUS.md), never at the report alone.

Usage:
    python scripts/orchestrator/progress.py [--coord <dir>] [--since ISO] [--json]
    python scripts/orchestrator/progress.py --self-test
"""
from __future__ import annotations

import argparse
import datetime as dt
import json
import os
import pathlib
import re
import sys
import time

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE.parent / "spec"))   # work.py, THE register reader
import coord  # noqa: E402
import work  # noqa: E402  (a campaign's running limit: work.campaign_running_limit)
import group_sizes  # noqa: E402  (THE history of the groups' run times)
import landing_measure  # noqa: E402
import reports  # noqa: E402  (THE fleet-report reader: a report, a ledger group's slug, "answered")
import agent_evidence  # noqa: E402  (THE reader of a group's start evidence: its agent's transcript)
import jobs  # noqa: E402  (a group's job: its registration binds the group's acts, section 8.1)
sys.path.append(str(pathlib.Path(__file__).resolve().parents[1]))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402

RUNNING_LIMIT_MIN = 60   # the owner's rule: no wave takes hours; one chain link per wave, handed off at ~60 min
REVIEW_LIMIT_MIN = 15    # half the owner's 30-minute dispatch-to-queue bar (kb/Work PB3638, landing_measure.BUDGETS)
STALL_IDLE_MIN = 20      # no act this long is a stall: at least two gate heartbeats (capacity.HEARTBEAT_S)
ORPHAN_IDLE_MIN = 120    # a begun wave with no running group and no act this long has lost its runner (above the reviewer's 90-minute ceiling)
LAUNCH_WINDOW_MIN = 30  # a group with no start evidence this long after its dispatch, in a wave with nothing running, is NOT STARTED
QUEUE_OPEN_MAX_MIN = 60  # an unmerged landing record counts as in the merge queue this long (queue_empty_minutes)
ACTIVITY_SCAN_MAX = 5000  # files of one group's scratch directory read for the newest mtime
REVIEW_ROUND = re.compile(r"-r(?P<n>[0-9]+)$")   # a reviewer id's round: `w7c-review-r2` is round 2


def stall_lane(g: dict) -> str:
    """The inbox a stalled group's message goes to: the lane that dispatched it
    (dispatch_ledger.record_dispatch's `lane`), the one that can act on it; a group recorded with no lane goes to the
    operator, the session that runs this loop."""
    return g.get("lane") or "operator"


def implementer_activity(worktree: str | None) -> tuple[bool, float]:
    """(a gate holds the lock of the report's worktree, the mtime of the worktree's last act): what says a DONE report's
    implementer has NOT returned yet. The lock is the gate's own (`gate_runs.live_gate`, the one reader of "a
    gate is running here"; the worktree's git directory is read with no git process, as the branch survey does); the last
    act is the newest of its HEAD log and its STATUS.md (the two files an implementer's checkpoint rewrites, as
    `prune_worktrees.survey` reads them). A report naming no worktree, or one that is gone, says (False, 0.0): the clock then
    runs from the report alone."""
    if not worktree or not pathlib.Path(worktree).is_dir():
        return False, 0.0
    import gate_host  # noqa: PLC0415  (scripts/, on the path through coord; heavy, so only for a DONE report awaiting review)
    import gate_runs  # noqa: PLC0415
    import prune_worktrees  # noqa: PLC0415
    gdir = prune_worktrees.worktree_git_dir(worktree)
    stamps = []
    for p in (gdir / "logs" / "HEAD", pathlib.Path(worktree) / "STATUS.md"):
        try:
            stamps.append(p.stat().st_mtime)
        except OSError:
            pass
    return gate_runs.live_gate(gdir / gate_host.LOCK_NAME) is not None, max(stamps, default=0.0)


def group_activity(cdir: pathlib.Path, g: dict) -> float:
    """The mtime of a group's newest act in the coordination directory, or 0.0 when it left none. Three
    places, each at the top of `scratch/` and one directory below it (a campaign wave keeps its groups' scratch under its
    own, `scratch/<wave scratch>/<slug>/`, which is where every Mythos 1985-campaign implementer writes): the group's
    scratch directory and files named for its slug `w<wave><letter>` (the gate log it redirects, its probes and batches,
    MANDATORY-PRACTICES P16); its branch review's findings file and scratch, which the rolling wave names
    `review-w<wave>-<letter>` (hyphenated, so the slug never matches them); and its reports (`scratch/reports/<slug>-*`).
    The loop reads no git, so a commit shows only as the STATUS.md and gate log the checkpoint rewrites, which land in
    these places; a gate waiting for a slot or running its tests writes a heartbeat line to its log (capacity.HEARTBEAT_S),
    so neither is silence. 0.0 also says the group has not STARTED: an implementer's first act is its scratch
    directory (P16), and a group the rolling wave has not begun has no file anywhere."""
    slug = reports.ledger_slug(g)
    review = f"review-w{g['wave']}-{str(g['letter']).lower()}"
    scratch = cdir / "scratch"
    newest, seen = 0.0, 0
    for prefix in ("", "*/"):
        for name in (f"{prefix}*{slug}*", f"{prefix}{review}*"):
            for top in scratch.glob(name):
                walk = [(str(top.parent), [], [top.name])] if top.is_file() else os.walk(top)
                for root, _dirs, files in walk:
                    if top.is_dir():
                        try:   # a directory is itself an act: the implementer's first command makes its scratch
                            newest = max(newest, pathlib.Path(root).stat().st_mtime)
                        except OSError:
                            pass
                    for f in files:
                        seen += 1
                        try:
                            newest = max(newest, (pathlib.Path(root) / f).stat().st_mtime)
                        except OSError:
                            pass
                    if seen >= ACTIVITY_SCAN_MAX:
                        return newest
    for p in scratch.glob(f"reports/{slug}-*"):
        try:
            newest = max(newest, p.stat().st_mtime)
        except OSError:
            pass
    return newest


def review_round(r: "reports.Review") -> int:
    """The round a branch review stamp belongs to (`...-r2`): 1 when its reviewer id names none."""
    m = REVIEW_ROUND.search(r.reviewer)
    return int(m.group("n")) if m else 1


def queue_empty_minutes(recs: list[dict], since: float, now: float) -> float:
    """The minutes of [since, now] in which no landing record was in the merge queue: the union of
    the records' [enqueued, merged] intervals, cut to the window, taken from the window's length. A record with no merged
    stamp is a pull request still queued, or one closed and never merged (the register holds such records from weeks ago):
    it counts as queued for at most `QUEUE_OPEN_MAX_MIN` after its enqueue, the longest a merge-group run takes, so an
    abandoned record never fills the window and the figure can still be nonzero."""
    spans = []
    for x in recs:
        if not x.get("enqueued"):
            continue
        a = landing_measure.iso_time(x["enqueued"]).timestamp()
        b = (landing_measure.iso_time(x["merged"]).timestamp() if x.get("merged")
             else min(now, a + QUEUE_OPEN_MAX_MIN * 60))
        a, b = max(a, since), min(b, now)
        if b > a:
            spans.append((a, b))
    busy, end = 0.0, since
    for a, b in sorted(spans):
        a = max(a, end)
        if b > a:
            busy += b - a
            end = b
    return max(0.0, now - since - busy) / 60


def progress(cdir: pathlib.Path, since: float, now: float | None = None,
             work_dir: pathlib.Path | None = None, agent_dirs: list[pathlib.Path] | None = None) -> dict:
    """The progress figures, the stalls and the over-size groups, as a dict (render prints the line). `work_dir` is the
    register a campaign's `running_limit_min:` is read from (default kb/Work); `agent_dirs` the transcript directories
    the groups' agents are read from (default agent_evidence.project_dirs(), every account's)."""
    now = time.time() if now is None else now
    reps = reports.load_reports(coord.reports_dir(str(cdir)))
    # a CLAIM (owner.py --claim) is no dispatch: nothing runs for it, so it is never NOT STARTED, and
    # the stall mail's "release it" would drop the claim and let the other account dispatch the note
    ledger = [g for g in coord.ledger_groups(cdir) if not g.get("claim")]
    ats = [g["at"] for g in ledger if isinstance(g.get("at"), (int, float))]
    agents = agent_evidence.group_agents(min(ats), agent_dirs) if ats else {}
    registered = jobs.load(cdir)
    groups: dict[str, int] = {"running": 0, "queued": 0, "not_started": 0, "ended": 0, "clean": 0, "findings": 0,
                              "unreviewed": 0, "other": 0}
    ended: list[dict] = []     # {slug, wave, letter, notes, lane, agent, how, worktree, gone, minutes}: no report will come
    queued: list[dict] = []    # {slug, wave, notes, minutes, lane}: dispatched, not begun
    wave_act: dict[str, float] = {}      # a wave's newest act or report: the runner's last sign of life
    wave_running: set[str] = set()       # the waves with a group running or gating
    waiting: list[dict] = []   # {slug, wave, notes, minutes, idle, on, limit, lane}
    reviewed = {"total": 0, "round1_findings": 0}
    register: list[dict] | None = None   # the notes, read once and only when a running group asks for its campaigns

    def wait(g: dict, since_act: float, on: str, acts: float) -> dict:
        """One waiting item: `minutes` since `since_act`, `idle` since the newest act (its own, or the dispatch). A
        RUNNING item is held to its campaign's limit and names its campaigns (work.note_campaigns, what group_sizes
        records); a review wait is held to REVIEW_LIMIT_MIN."""
        nonlocal register
        notes = list(g.get("notes", []))
        item = {"slug": reports.ledger_slug(g), "wave": str(g["wave"]), "notes": notes,
                "minutes": (now - since_act) / 60, "idle": (now - max(acts, since_act)) / 60, "on": on,
                "limit": REVIEW_LIMIT_MIN, "lane": stall_lane(g)}
        if on == "running":
            if register is None:
                register = work.read_notes(work_dir or work.WORK)[0]
            item["campaigns"] = work.note_campaigns(register, notes)
            item["limit"] = work.campaign_running_limit(register, notes) or RUNNING_LIMIT_MIN
        return item

    for g in ledger:
        slug = reports.ledger_slug(g)
        mine = [r for r in reps if reports.answers(r, g)]
        acts = group_activity(cdir, g)
        wave = str(g["wave"])
        agent = agents.get((wave, str(g["letter"]).lower()))
        if agent is not None:
            acts = max(acts, agent.last_act)   # a model call appends to the transcript: it is an act of the group
        job = jobs.for_subject(cdir, slug, registered)
        held = job is not None and jobs.alive(job, now)
        if job is not None:   # an act in the job's registered scratch, or a heartbeat after its registration
            acts = max(acts, jobs.scratch_act(job.scratch), job.heartbeat if job.heartbeat > job.started else 0.0)
        if not mine and not held and agent is not None and agent.ended and not agent_evidence.holds_group(agent, now):
            # its agent returned or died and wrote no report, and no newer agent took the group: no report will come
            groups["ended"] += 1
            wave_act[wave] = max(wave_act.get(wave, 0.0), acts)
            ended.append({"slug": slug, "wave": wave, "letter": str(g["letter"]), "notes": list(g.get("notes", [])),
                          "lane": stall_lane(g), "agent": agent.agent_id, "how": agent.ended, "worktree": agent.worktree,
                          "gone": agent.worktree_gone(), "minutes": (now - agent.last_act) / 60})
            continue
        if acts or mine:
            wave_act[wave] = max(wave_act.get(wave, 0.0), acts, *(r.path.stat().st_mtime for r in mine if r.path.exists()))
        if not mine and not acts:
            groups["queued"] += 1
            queued.append({"slug": slug, "wave": wave, "letter": str(g["letter"]), "notes": list(g.get("notes", [])),
                           "lane": stall_lane(g), "dispatched": g["at"] if isinstance(g.get("at"), (int, float)) else now,
                           "minutes": (now - g["at"]) / 60 if isinstance(g.get("at"), (int, float)) else 0.0})
            continue
        if not mine:
            groups["running"] += 1
            wave_running.add(wave)
            if isinstance(g.get("at"), (int, float)):
                waiting.append(wait(g, g["at"], "running", acts))
            continue
        r = mine[-1]   # load_reports' order: the newest last
        if r.status != "DONE":
            groups["other"] += 1
        elif r.review:
            groups["clean" if r.review.verdict == "CLEAN" else "findings"] += 1
            reviewed["total"] += 1
            # a FINDINGS stamp, or a CLEAN stamp past round 1, is a branch whose round 1 drew findings
            reviewed["round1_findings"] += r.review.verdict != "CLEAN" or review_round(r.review) > 1
        else:
            gating, last_act = implementer_activity(r.worktree)
            if gating and isinstance(g.get("at"), (int, float)):
                # its report is written but its implementer is still gating the tip: no review can have started
                groups["running"] += 1
                wave_running.add(wave)
                waiting.append(wait(g, g["at"], "running", max(acts, last_act)))
                continue
            groups["unreviewed"] += 1
            try:
                returned = max(r.path.stat().st_mtime, last_act)
                waiting.append(wait(g, returned, "its branch review", max(acts, returned)))
            except OSError:
                pass
    recs = landing_measure.read_all(cdir / landing_measure.FILE)

    def after(field: str) -> list[dict]:
        return [x for x in recs if x.get(field) and landing_measure.iso_time(x[field]).timestamp() >= since]

    landings = {"enqueued": len(after("enqueued")), "merged": len(after("merged"))}
    waiting.sort(key=lambda w: -w["minutes"])
    stalls = [w for w in waiting if w["idle"] > STALL_IDLE_MIN]
    oversize = [w for w in waiting if w["idle"] <= STALL_IDLE_MIN and w["minutes"] > w["limit"]]
    by_wave: dict[str, int] = {}
    for w in oversize:
        by_wave[w["wave"]] = by_wave.get(w["wave"], 0) + 1
    # the running groups as group_sizes.record keeps them: the planner's memory of a campaign's pace
    running = [{**w, "over": any(w is o for o in oversize)} for w in waiting if w["on"] == "running"]
    # a queued group of a begun wave that has stopped moving: its runner is gone (`answer_orphans`)
    orphans = [q for q in queued if q["wave"] in wave_act and q["wave"] not in wave_running
               and (now - wave_act[q["wave"]]) / 60 > ORPHAN_IDLE_MIN]
    # NOT STARTED: no start evidence (no agent transcript, no act, no report) LAUNCH_WINDOW_MIN after its
    # dispatch, in a wave where nothing runs and nothing has moved for that long: no runner holds it. A queued group of a
    # wave whose runner is still working (a group running, or an act within the window) stays queued.
    not_started = [q for q in queued if (now - q["dispatched"]) / 60 > LAUNCH_WINDOW_MIN and q["wave"] not in wave_running
                   and (now - wave_act.get(q["wave"], 0.0)) / 60 > LAUNCH_WINDOW_MIN]
    queued = [q for q in queued if q not in not_started]
    groups["queued"], groups["not_started"] = len(queued), len(not_started)
    return {"groups": groups, "queued": queued, "not_started": not_started, "ended": ended, "orphans": orphans, "landings": landings,
            "oldest": waiting[0] if waiting else None, "stalls": stalls, "oversize": oversize, "oversize_by_wave": by_wave, "running": running, "reviewed": reviewed,
            "queue_empty_min": queue_empty_minutes(recs, since, now), "unit_minutes": (now - since) / 60}


def render(unit: str, p: dict) -> str:
    g, la, o, rv = p["groups"], p["landings"], p["oldest"], p["reviewed"]
    line = (f"PROGRESS {unit} at {p['unit_minutes']:.0f} min: groups running {g['running']}, queued {g['queued']}, "
            f"NOT STARTED {g['not_started']}, agent ended with no report {g['ended']}, DONE reviewed CLEAN "
            f"{g['clean']}, FINDINGS {g['findings']}, unreviewed {g['unreviewed']}, other {g['other']}; landings since "
            f"the unit started: enqueued {la['enqueued']}, merged {la['merged']}; round-1 FINDINGS "
            f"{rv['round1_findings']} of {rv['total']} reviewed; merge queue empty {p['queue_empty_min']:.0f} of "
            f"{p['unit_minutes']:.0f} min; over-size {len(p['oversize'])}")
    if p["oversize_by_wave"]:
        line += " (" + ", ".join(f"wave {w}: {n}" for w, n in sorted(p["oversize_by_wave"].items())) + ")"
    if o:
        line += f"; oldest waiting: {o['slug']} ({', '.join(o['notes'])}) {o['minutes']:.0f} min on {o['on']}"
    return line


def answer_orphans(cdir: pathlib.Path, p: dict, now: float | None = None) -> list[str]:
    """Answer each ORPHANED queued group's dispatch with a `NOT STARTED` report and return the slugs
    answered. The report is the one `reports.answers` reads (`<reports>/<slug>-<lead note>-report.md`, written now, so at
    or after the group's `at`), and `plan_wave` plans a NOT STARTED report's notes again as finishers; without it the
    unanswered dispatch held its notes from the planner indefinitely while its runner was dead
    A report that already exists is never overwritten (the runner may have started the group in the meantime)."""
    now = time.time() if now is None else now
    out = []
    for q in p.get("orphans", []):
        if not q["notes"]:
            continue
        path = coord.reports_dir(str(cdir)) / f"{q['slug']}-{q['notes'][0]}-report.md"
        if path.exists():
            continue
        path.parent.mkdir(parents=True, exist_ok=True)
        when = dt.datetime.fromtimestamp(now).astimezone().isoformat(timespec="minutes")
        nl = chr(10)
        path.write_text(
            f"# {q['slug']} - {', '.join(q['notes'])} - never started{nl}{nl}"
            f"**Status:** {reports.NEVER_STARTED} · **worktree:** none · **branch:** none · **HEAD:** none{nl}{nl}"
            f"Written by progress.py at {when} (kb/Work PB5097): the dispatch was queued in wave {q['wave']}, the wave began and "
            f"then showed no act for more than {ORPHAN_IDLE_MIN} minutes with no group running, so its runner is gone and "
            f"will never start this group. No scratch directory, worktree, branch or report existed for it. Its notes are "
            f"unchanged and open: plan them fresh from current main.{nl}", encoding="utf-8", newline=nl)
        out.append(q["slug"])
    return out


def stall_line(w: dict) -> str:
    """One stall's line, its subject (the text before the first colon) stable for one stalled item (the mailbox's
    --unless-pending key)."""
    return (f"STALL {w['slug']} ({', '.join(w['notes'])}): no progress for {w['idle']:.0f} min on {w['on']} "
            f"({w['minutes']:.0f} min since it began)")


def stall_lines(p: dict) -> list[str]:
    """One line per stall."""
    return [stall_line(w) for w in p["stalls"]]


STALLS_POSTED = "progress-stalls.json"   # {subject: when it was last posted}, in the coordination directory
REPOST_MIN = 60                          # a stall still open an hour after its message is posted again


def post_stalls(cdir: pathlib.Path, p: dict, unit_line: str, ref: str, now: float | None = None) -> list[str]:
    """Post each stall to the inbox of the lane that dispatched its group (`stall_lane`; mailbox.send, kind `info`,
    from the loop: the operator can neither act on the Mythos lane's agents nor speed them, and six
    messages about one Mythos wave woke it to close each) and return the subjects posted. One message per stalled
    ITEM: the subject is the stall line's stable head (`STALL <slug> (<notes>)`), sent
    with --unless-pending while one is open, and again only `REPOST_MIN` after the last post (the attended session is
    woken by every message, so a message per tick would cost it a turn every ten minutes for news it
    has). `ref` is an existing path the message points at (the unit's log)."""
    import mailbox  # noqa: PLC0415  (THE writer of a message)
    now = time.time() if now is None else now
    posted = coord.read_json(cdir / STALLS_POSTED, {})
    sent = []
    for w in p["stalls"]:
        line = stall_line(w)
        subject = line.split(":", 1)[0]
        if now - float(posted.get(subject, 0)) < REPOST_MIN * 60:
            continue
        if mailbox.send(cdir, to=w["lane"], kind="info", subject=subject, body=f"{line}. {unit_line}"[:mailbox.BODY_MAX],
                        refs=[ref], sender="loop", session="orchestrate.ps1 progress", unless_pending=True):
            sent.append(subject)
        posted[subject] = now
    stalled = {line.split(":", 1)[0] for line in stall_lines(p)}
    coord.write_json(cdir / STALLS_POSTED, {s: t for s, t in posted.items() if s in stalled})
    return sent


UNSTARTED_POSTED = "progress-unstarted.json"   # {subject: when it was posted}, in the coordination directory


def release_command(item: dict) -> str:
    """The command that drops a group's dispatch-ledger entry, so its notes return to the planner (plan_wave --release)."""
    return f"python scripts/orchestrator/plan_wave.py --release {item['wave']}{item['letter'].lower()}"


def unstarted_line(item: dict) -> str:
    """One NOT STARTED or ENDED group's line, its subject (the text before the first colon) stable for the item."""
    head = f"{item['slug']} ({', '.join(item['notes'])})"
    if "agent" not in item:
        return (f"NOT STARTED {head}: dispatched in wave {item['wave']} {item['dispatched_min']:.0f} min ago and no agent "
                f"holds it (no transcript names its spec, no act, no report) while nothing of its wave runs: no report "
                f"will come. Release it with `{release_command(item)}`, or start it")
    left = ("its worktree is gone, so it left nothing to finish" if item["gone"] else
            f"its worktree {item['worktree']} remains: a finisher may take it from there" if item["worktree"] else
            "no worktree is recorded for it")
    return (f"ENDED {head}: its agent {item['agent']} ended ({item['how']}) {item['minutes']:.0f} min ago with no report, "
            f"and no agent took the group since: no report will come; {left}. Release it with `{release_command(item)}`")


def unstarted_items(p: dict, now: float) -> list[dict]:
    """The groups no report will answer: NOT STARTED, then ENDED."""
    return ([{**q, "dispatched_min": (now - q["dispatched"]) / 60} for q in p.get("not_started", [])]
            + list(p.get("ended", [])))


def post_unstarted(cdir: pathlib.Path, p: dict, ref: str, now: float | None = None) -> list[str]:
    """Post each NOT STARTED or ENDED group ONCE to the inbox of the lane that dispatched it (`stall_lane`)
    with its release command, and return the subjects posted. Unlike a stall, the item never moves again, so it is
    never posted twice while it stays; its record goes when the group does (released, answered or started)."""
    import mailbox  # noqa: PLC0415  (THE writer of a message)
    now = time.time() if now is None else now
    posted = coord.read_json(cdir / UNSTARTED_POSTED, {})
    sent, live = [], set()
    for item in unstarted_items(p, now):
        line = unstarted_line(item)
        subject = line.split(":", 1)[0]
        live.add(subject)
        if subject in posted:
            continue
        if mailbox.send(cdir, to=item["lane"], kind="info", subject=subject, body=line[:mailbox.BODY_MAX], refs=[ref],
                        sender="loop", session="orchestrate.ps1 progress", unless_pending=True):
            sent.append(subject)
        posted[subject] = now
    coord.write_json(cdir / UNSTARTED_POSTED, {s: t for s, t in posted.items() if s in live})
    return sent


def self_test() -> int:
    from scratch_repo import scratch_dir  # noqa: PLC0415  (scripts/, on the path through coord)
    fails: list[str] = []

    def check(ok: bool, what: str) -> None:
        if not ok:
            fails.append(what)

    cdir = scratch_dir("progress-selftest-")
    rd = cdir / "scratch" / "reports"
    rd.mkdir(parents=True)
    now = 1_900_000_000.0
    coord.write_json(cdir / coord.DISPATCH_LEDGER, {"groups": [
        {"wave": "7", "letter": "A", "notes": ["PB701"], "files": [], "at": now - 90 * 60,
         "lane": "operator"},                                                                  # running 90 min: a stall
        {"wave": "7", "letter": "B", "notes": ["PB702"], "files": [], "at": now - 20 * 60},    # running 20 min
        {"wave": "7", "letter": "C", "notes": ["PB703"], "files": [], "at": now - 80 * 60},    # DONE, CLEAN
        {"wave": "7", "letter": "D", "notes": ["PB704"], "files": [], "at": now - 80 * 60},    # DONE, unreviewed 40 min
        {"wave": "7", "letter": "E", "notes": ["PB705"], "files": [], "at": now - 80 * 60},    # SPLIT
        {"wave": "7", "letter": "F", "notes": ["PB706"], "files": [], "at": now - 80 * 60},    # DONE, FINDINGS
        {"wave": "7", "letter": "G", "notes": ["PB707"], "files": [], "at": now - 70 * 60,
         "lane": "mythos"},                                                                    # the Mythos lane's, running 70 min
        {"wave": "7", "letter": "H", "notes": ["PB708"], "files": [], "at": now - 45 * 60},    # DONE report, its gate still running
        {"wave": "7", "letter": "I", "notes": ["PB709"], "files": [], "at": now - 80 * 60},    # DONE report, worktree active 5 min ago
        {"wave": "7", "letter": "J", "notes": ["PB712"], "files": [], "at": now - 120 * 60},   # running 120 min, wrote a log 5 min ago
        {"wave": "7", "letter": "K", "notes": ["PB711"], "files": [], "at": now - 100 * 60},   # running 100 min, a 150-minute campaign
        {"wave": "7", "letter": "L", "notes": ["PB713"], "files": [], "at": now - 25 * 60},    # running 25 min, 25 min silent
        {"wave": "7", "letter": "N", "notes": ["PB714"], "files": [], "at": now - 50 * 60},    # a gate in its test phase: a fresh heartbeat
        {"wave": "7", "letter": "O", "notes": ["PB715"], "files": [], "at": now - 45 * 60},    # a gate in the slot queue: a fresh heartbeat
        {"wave": "7", "letter": "Q", "notes": ["PB716"], "files": [], "at": now - 200 * 60},   # queued 200 min: the wave has not started it
        {"wave": "9", "letter": "A", "notes": ["PB901"], "files": [], "at": now - 300 * 60},   # SPLIT 150 min ago, the wave's last act
        {"wave": "9", "letter": "B", "notes": ["PB902"], "files": [], "at": now - 300 * 60},   # queued: its wave's runner is gone (orphaned)
        {"wave": "10", "letter": "A", "notes": ["PB1001"], "files": [], "at": now - 1362 * 60},    # a planned wave never launched
        # wave 11: the groups' agents read from their transcripts
        {"wave": "11", "letter": "A", "notes": ["PB1101"], "files": [], "at": now - 50 * 60},   # made its scratch, agent died, worktree gone
        {"wave": "11", "letter": "B", "notes": ["PB1102"], "files": [], "at": now - 50 * 60},   # its agent died 3 min ago (a retry may follow)
        {"wave": "11", "letter": "C", "notes": ["PB1103"], "files": [], "at": now - 50 * 60},   # its agent works: no scratch yet
        {"wave": "11", "letter": "D", "notes": ["PB1104"], "files": [], "at": now - 50 * 60},   # queued behind C's live runner
        {"wave": "11", "letter": "E", "notes": ["PB1105"], "files": [], "at": now - 50 * 60,
         "lane": "mythos"}]})                                                                    # its agent died, its worktree remains
    register = cdir / "register"
    register.mkdir()
    agents_dir = cdir / "projects" / "E--COBOL"   # an account's transcripts (agent_evidence.project_dirs)
    run_dir = agents_dir / "s1" / "subagents" / "workflows" / "wf_11"
    run_dir.mkdir(parents=True)
    kept_wt = cdir / "worktrees" / "wt-11e"
    kept_wt.mkdir(parents=True)
    for aid, letter, age, wt in (("a11a", "a", 45, cdir / "worktrees" / "gone-11a"), ("a11b", "b", 3, None),
                                 ("a11c", "c", 2, None), ("a11e", "e", 40, kept_wt)):
        t = run_dir / f"agent-{aid}.jsonl"
        t.write_text(json.dumps({"type": "user", "message": {"content": rf"spec E:\s\msg-w11-{letter}.txt"}}) + chr(10),
                     encoding="utf-8", newline=chr(10))
        os.utime(t, (now - age * 60, now - age * 60))
        if wt is not None:
            (run_dir / f"agent-{aid}.meta.json").write_text(json.dumps({"worktreePath": str(wt)}), encoding="utf-8", newline="\n")
    (run_dir / "journal.jsonl").write_text("".join(json.dumps(o) + chr(10) for o in (
        {"type": "started", "agentId": "a11a"}, {"type": "failed", "agentId": "a11a"}, {"type": "started", "agentId": "a11b"},
        {"type": "failed", "agentId": "a11b"}, {"type": "started", "agentId": "a11c"}, {"type": "started", "agentId": "a11e"},
        {"type": "failed", "agentId": "a11e"})), encoding="utf-8", newline=chr(10))
    scratch_11a = cdir / "scratch" / "w11a"   # the sighting's group: its scratch directory, then nothing
    scratch_11a.mkdir(parents=True)
    os.utime(scratch_11a, (now - 48 * 60, now - 48 * 60))
    nl = chr(10)
    for name, body in (("PB710", "cluster: [PB710]" + nl + "running_limit_min: 150"), ("PB711", "cluster: [PB710]")):
        (register / f"{name}.md").write_text(f"---{nl}id: {name}{nl}title: t{nl}{body}{nl}---{nl}", encoding="utf-8", newline=nl)
    from pipeline import capacity  # noqa: PLC0415  (scripts/, on the path through coord)
    beat = capacity.HEARTBEAT_S   # a gate's heartbeat is a line in the log it redirects into its group's scratch
    check(2 * beat <= STALL_IDLE_MIN * 60,
          f"two gate heartbeats ({beat:.0f} s each) fit in the stall window ({STALL_IDLE_MIN} min): a live gate is never idle that long")
    for slug, wave_scratch, last_line, written in (
            ("w7j", "", "gate-slot: waiting, 2 ahead", 5 * 60), ("w7k", "camp", "gate-slot: waiting, 2 ahead", 5 * 60),
            ("w7a", "", "gate-slot: waiting, 2 ahead", 90 * 60),   # a gate that wrote nothing for 90 minutes: a real stall
            ("w7g", "", "gate-slot: waiting, 2 ahead", 70 * 60), ("w7l", "", "compiling", 25 * 60),
            ("w7n", "", "build-local: tests running, 0 of 3 test host(s) finished, 1500 s since the hosts started", beat),
            ("w7o", "", "gate-slot: still waiting, 1 ahead (ticket 5112, cap 3, implementer; 1500 s in the queue)", beat)):
        # a campaign wave's groups write under the wave's own scratch
        log = cdir / "scratch" / wave_scratch / slug / "gate1.log"   # the gate log an implementer redirects
        log.parent.mkdir(parents=True)
        log.write_text(last_line + nl, encoding="utf-8", newline=nl)
        os.utime(log, (now - written, now - written))

    def worktree(name: str) -> pathlib.Path:
        wt = cdir / "worktrees" / name   # the path shape a report header's worktree is read from (reports.WORKTREE)
        (wt / ".git" / "logs").mkdir(parents=True)
        return wt

    def report(name: str, status: str, review: str, age_min: float, wt: pathlib.Path | None = None) -> None:
        p = rd / name
        where = f" · **worktree:** `{wt}`" if wt else ""
        p.write_text(f"{status}\n**Status:** {status} · **branch:** `b{name[:3]}`{where} · **HEAD:** `abcdef12`\n{review}",
                     encoding="utf-8", newline="\n")
        os.utime(p, (now - age_min * 60, now - age_min * 60))

    report("w7c-PB703-report.md", "DONE", "**Review:** CLEAN w7c-review-r1 abcdef12\n", 50)
    report("w7d-PB704-report.md", "DONE", "", 40)
    report("w7e-PB705-report.md", "SPLIT", "", 30)
    report("w7f-PB706-report.md", "DONE", "**Review:** FINDINGS 2 w7f-review-r1 abcdef12 E:/s/review-w7-f.jsonl\n", 30)
    report("w9a-PB901-report.md", "SPLIT", "", 150)
    wt_gating, wt_active = worktree("wt-h"), worktree("wt-i")
    report("w7h-PB708-report.md", "DONE", "", 40, wt_gating)
    report("w7i-PB709-report.md", "DONE", "", 40, wt_active)
    head_log = wt_gating / ".git" / "logs" / "HEAD"   # the gating implementer's last checkpoint commit, 3 minutes ago
    head_log.write_text("x" + nl, encoding="utf-8", newline=nl)
    os.utime(head_log, (now - 3 * 60, now - 3 * 60))
    status_md = wt_active / "STATUS.md"
    status_md.write_text("STATUS-AT: x\n", encoding="utf-8", newline="\n")
    os.utime(status_md, (now - 5 * 60, now - 5 * 60))   # the implementer's last act, 5 minutes ago
    since = now - 100 * 60
    iso = dt.datetime.fromtimestamp
    (cdir / landing_measure.FILE).write_text("".join(json.dumps(x) + chr(10) for x in (
        {"pr": 1, "branch": "b1", "enqueued": iso(now - 50 * 60).astimezone().isoformat(),
         "merged": iso(now - 30 * 60).astimezone().isoformat()},
        {"pr": 2, "branch": "b2", "enqueued": iso(now - 10 * 60).astimezone().isoformat()},
        {"pr": 3, "branch": "b3", "enqueued": iso(now - 300 * 60).astimezone().isoformat(),
         "merged": iso(now - 200 * 60).astimezone().isoformat()},
        {"pr": 4, "branch": "b4", "enqueued": iso(now - 200 * 60).astimezone().isoformat()})),   # closed, never merged
        encoding="utf-8", newline="\n")
    import gate_host  # noqa: PLC0415
    from pipeline import capacity  # noqa: PLC0415
    held = capacity.ExclusiveLock.try_take(wt_gating / ".git" / gate_host.LOCK_NAME, "gate (self-test)")
    try:
        p = progress(cdir, since, now, register, [agents_dir])
    finally:
        if held:
            held.release()
    check(held is not None, "the self-test took the gate lock of the gating worktree")
    check(p["groups"] == {"running": 10, "queued": 3, "not_started": 2, "ended": 2, "clean": 1, "findings": 1,
                          "unreviewed": 2, "other": 2},
          f"each ledger group by its state, a group with no report and no act QUEUED, never running (PB5097), one with no "
          f"start evidence and no runner NOT STARTED, one whose agent ended with no report ENDED (PB6495): {p['groups']}")
    check(sorted(q["slug"] for q in p["not_started"]) == ["w10a", "w9b"],
          f"a group with no transcript, act or report {LAUNCH_WINDOW_MIN} minutes after its dispatch, in a wave with "
          f"nothing running, is NOT STARTED (w9b, w10a); one queued behind a live runner (w7b, w7q, w11d) is not (PB6495): "
          f"{p['not_started']}")
    ends = {e["slug"]: e for e in p["ended"]}
    check(sorted(ends) == ["w11a", "w11e"] and ends["w11a"]["gone"] and ends["w11a"]["how"] == "failed"
          and not ends["w11e"]["gone"] and ends["w11e"]["worktree"] == str(kept_wt)
          and not any(w["slug"] in ("w11a", "w11e") for w in p["stalls"] + p["running"])
          and {w["slug"] for w in p["running"]} >= {"w11b", "w11c"},
          f"a group whose agent died with no report and no newer agent is ENDED, never a running STALL (the 2026-11-29 "
          f"sighting: w11a made its scratch, then its agent died); one that died {agent_evidence.ENDED_GRACE_MIN} minutes ago or less "
          f"(w11b, a retry may follow) and one whose agent works with no scratch yet (w11c) run (PB6495): {p['ended']} "
          f"{[w['slug'] for w in p['running']]}")
    check(sorted(q["slug"] for q in p["queued"]) == ["w11d", "w7b", "w7q"]
          and not any(w["slug"] in ("w7b", "w7q", "w9b", "w10a", "w11d") for w in p["stalls"] + p["oversize"] + p["running"])
          and p["oldest"]["slug"] == "w7j",
          f"a group the rolling wave has not started (no report, no act) is queued: never a stall, never over-size, never "
          f"in the running list, however long ago its wave was planned (PB5097): {p['queued']} {p['stalls']}")
    check(not any(w["slug"] in ("w7n", "w7o") for w in p["stalls"]) and {w["slug"] for w in p["running"]} >= {"w7n", "w7o"},
          f"a gate in its test phase and a gate in the slot queue, each past {STALL_IDLE_MIN} minutes since its group was "
          f"dispatched and with a heartbeat {beat:.0f} s old, are running and not stalled (PB5097): {p['stalls']}")
    check([q["slug"] for q in p["orphans"]] == ["w9b"],
          f"a queued group of a wave that began and has shown no act for {ORPHAN_IDLE_MIN} minutes with nothing running is "
          f"orphaned; one of a wave with a running group (w7b, w7q) or of a wave that never began (w10a) is not: {p['orphans']}")
    check(not any(w["slug"] in ("w7h", "w7i") for w in p["stalls"]),
          f"a DONE report whose implementer still gates is running, not a review stall (PB4918), and one whose worktree "
          f"was active 5 minutes ago has waited 5 minutes for review, not 40: {p['stalls']}")
    check(sorted(round(w["minutes"]) for w in p["stalls"]) == [25, 40, 70, 90], f"the stalls' minutes: {p['stalls']}")
    check([(w["slug"], w["limit"]) for w in p["oversize"]] == [("w7j", RUNNING_LIMIT_MIN)] and p["oversize_by_wave"] == {"7": 1},
          f"a group still writing past its limit is OVER-SIZE, never a stall, and a campaign's own limit (150) lifts "
          f"group K above its 100 minutes (PB4944): {p['oversize']}")
    run = {w["slug"]: w for w in p["running"]}
    check(sorted(run) == ["w11b", "w11c", "w7a", "w7g", "w7h", "w7j", "w7k", "w7l", "w7n", "w7o"] and run["w7j"]["over"] and not run["w7k"]["over"]
          and not run["w7a"]["over"] and run["w7k"]["campaigns"] == ["PB710"] and run["w7k"]["limit"] == 150
          and run["w7j"]["campaigns"] == [],
          f"the running groups carry their campaigns, their limit and whether a tick counted them over-size, a stalled one "
          f"not (what group_sizes.record keeps, PB4944): {p['running']}")
    group_sizes.record(cdir, p["running"], now)
    kept = group_sizes.read(cdir)
    check(sorted(kept) == sorted(run) and kept["w7j"]["over"] and round(kept["w7k"]["minutes"]) == 100,
          f"a tick's running groups are recorded in the group-size history: {kept}")
    check(p["reviewed"] == {"total": 2, "round1_findings": 1},
          f"two reviewed groups, one of which drew FINDINGS at round 1 (PB4888 lever 5): {p['reviewed']}")
    check(round(p["queue_empty_min"]) == 70,
          f"the window's 100 minutes less 20 (a merged record) and 10 (an open one) in the queue: {p['queue_empty_min']}")
    rev = cdir / "scratch" / "camp" / "review-w7-m.jsonl"   # a branch review's findings file, hyphenated, in a wave scratch
    rev.write_text("{}" + nl, encoding="utf-8", newline=nl)
    os.utime(rev, (now - 4 * 60, now - 4 * 60))
    m = group_activity(cdir, {"wave": "7", "letter": "M", "notes": []})
    check(round((now - m) / 60) == 4 and round((now - group_activity(cdir, {"wave": "7", "letter": "K", "notes": []})) / 60) == 5
          and group_activity(cdir, {"wave": "7", "letter": "B", "notes": []}) == 0.0,
          f"a group's acts are its scratch under a wave scratch (K) and its review's hyphenated findings file (M), and a "
          f"silent one (L) has none: {m}")
    empty = cdir / "scratch" / "w7e"   # a started group's first act is an EMPTY scratch directory, not a file
    empty.mkdir()
    os.utime(empty, (now - 3 * 60, now - 3 * 60))
    e = group_activity(cdir, {"wave": "7", "letter": "E", "notes": []})
    check(round((now - e) / 60) == 3,
          f"an empty scratch directory is the group's start signal, so its mtime is its act (not 0.0, queued): {e}")
    r2 = reports.Review("CLEAN", 0, "w7c-review-r2", "abcdef12", None)
    check(review_round(r2) == 2 and review_round(reports.Review("CLEAN", 0, "w7c", "abcdef12", None)) == 1,
          "a reviewer id's -rN suffix is its round")
    check(p["landings"] == {"enqueued": 2, "merged": 1},
          f"the landings enqueued and merged since the unit started, never an earlier one: {p['landings']}")
    check(p["oldest"] and p["oldest"]["slug"] == "w7j" and round(p["oldest"]["minutes"]) == 120,
          f"the oldest waiting item is the longest-running group: {p['oldest']}")
    check([(w["slug"], w["on"]) for w in p["stalls"]] == [("w7a", "running"), ("w7g", "running"),
                                                                     ("w7d", "its branch review"), ("w7l", "running")],
          f"a started group or a DONE report with no act for {STALL_IDLE_MIN} minutes is a stall, a quiet one 25 minutes into "
          f"its run included, and a busy one is not (PB4944): {p['stalls']}")
    line = render("wave", p)
    check(line.startswith("PROGRESS wave at 100 min: groups running 10, queued 3, NOT STARTED 2, agent ended with no report 2,") and "oldest waiting: w7j (PB712) 120 min" in line
          and "round-1 FINDINGS 1 of 2 reviewed; merge queue empty 70 of 100 min; over-size 1 (wave 7: 1)" in line,
          f"the line: {line}")
    check(stall_lines(p)[0] == "STALL w7a (PB701): no progress for 90 min on running (90 min since it began)",
          f"a stall line is stable for its item: {stall_lines(p)}")
    ref = rd / "w7c-PB703-report.md"
    first = post_stalls(cdir, p, line, str(ref), now)
    again = post_stalls(cdir, p, line, str(ref), now + 10 * 60)
    import mailbox  # noqa: PLC0415
    inbox = [m["subject"] for m in mailbox.listing(cdir, "operator")]
    mythos = [m["subject"] for m in mailbox.listing(cdir, "mythos")]
    check(first == ["STALL w7a (PB701)", "STALL w7g (PB707)", "STALL w7d (PB704)", "STALL w7l (PB713)"] and again == [],
          f"each stalled item is posted once, never once per tick: {first} / {again}")
    check(sorted(inbox) == ["STALL w7a (PB701)", "STALL w7d (PB704)", "STALL w7l (PB713)"] and mythos == ["STALL w7g (PB707)"],
          f"a stall goes to the lane that dispatched its group, a group with no recorded lane to the operator "
          f"(PB4190): operator {inbox}, mythos {mythos}")
    told = post_unstarted(cdir, p, str(ref), now)
    told_again = post_unstarted(cdir, p, str(ref), now + 90 * 60)
    inbox = {m["subject"]: m for m in mailbox.listing(cdir, "operator")}
    mythos = {m["subject"]: m for m in mailbox.listing(cdir, "mythos")}
    check(told == ["NOT STARTED w9b (PB902)", "NOT STARTED w10a (PB1001)", "ENDED w11a (PB1101)", "ENDED w11e (PB1105)"]
          and told_again == [] and "ENDED w11e (PB1105)" in mythos and "ENDED w11a (PB1101)" in inbox
          and "plan_wave.py --release 11a" in inbox["ENDED w11a (PB1101)"]["body"]
          and "plan_wave.py --release 10a" in inbox["NOT STARTED w10a (PB1001)"]["body"]
          and "no report will come" in inbox["NOT STARTED w10a (PB1001)"]["body"]
          and str(kept_wt) in mythos["ENDED w11e (PB1105)"]["body"],
          f"each NOT STARTED or ENDED group is mailed ONCE to its dispatching lane with its release command, never again "
          f"while it stays (PB6495): {told} / {told_again} / {sorted(inbox)} / {sorted(mythos)}")
    answered = answer_orphans(cdir, p, now)
    written = rd / "w9b-PB902-report.md"
    if written.exists():
        os.utime(written, (now, now))   # the self-test's clock is the future of the file system's: report written "now"
    again_p = progress(cdir, since, now, register, [agents_dir])
    check(answered == ["w9b"] and answer_orphans(cdir, p, now) == [] and written.is_file()
          and reports.parse_report(written).status == "NOT STARTED"
          and again_p["groups"]["not_started"] == 1 and again_p["groups"]["other"] == 3 and again_p["orphans"] == [],
          f"an orphaned dispatch is answered by a NOT STARTED report (once, never over a report that exists), so its "
          f"notes are no longer held and the group is no longer queued (PB5097): {answered} {again_p['groups']}")
    cleared = post_stalls(cdir, {**p, "stalls": []}, line, str(ref), now + 20 * 60)
    check(cleared == [] and coord.read_json(cdir / STALLS_POSTED, None) == {},
          "a stall that ended leaves no record behind, so its next episode is posted")
    post_unstarted(cdir, again_p, str(ref), now + 20 * 60)
    check(sorted(coord.read_json(cdir / UNSTARTED_POSTED, {})) == ["ENDED w11a (PB1101)", "ENDED w11e (PB1105)",
                                                                    "NOT STARTED w10a (PB1001)"],
          f"an answered group's NOT STARTED record goes with it: {coord.read_json(cdir / UNSTARTED_POSTED, {})}")
    empty = progress(cdir / "nowhere", since, now, agent_dirs=[])
    check(empty["oldest"] is None and empty["stalls"] == [] and sum(empty["groups"].values()) == 0,
          f"an empty coordination directory reads nothing running: {empty}")
    for x in fails:
        print(f"FAIL: {x}")
    print(f"=== PROGRESS SELF-TEST: {'GREEN' if not fails else 'RED'} ===")
    return 1 if fails else 0


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--coord", help="the coordination directory (default: coord.coord_path())")
    ap.add_argument("--since", help="the unit's start, an ISO time with offset (default: one hour ago)")
    ap.add_argument("--unit", default="unit", help="the unit's name, for the line")
    ap.add_argument("--json", action="store_true")
    ap.add_argument("--post", metavar="REF", help="post each new stall to its dispatching lane's mailbox, pointing at REF (an "
                                                  "existing path: the unit's log)")
    ap.add_argument("--record", action="store_true", help="record the running groups' sizes in the coordination "
                                                           "directory's group_sizes history, and answer each orphaned "
                                                           "queued dispatch with a NOT STARTED report (the supervisor's tick)")
    ap.add_argument("--self-test", action="store_true")
    a = ap.parse_args(argv)
    if a.self_test:
        return self_test()
    since = landing_measure.iso_time(a.since).timestamp() if a.since else time.time() - 3600
    cdir = coord.coord_path(a.coord)
    p = progress(cdir, since)
    if a.record:
        group_sizes.record(cdir, p["running"])
        for slug in answer_orphans(cdir, p):
            print(f"answered the orphaned dispatch {slug} with a NOT STARTED report (its runner is gone, PB5097)")
    if a.json:
        print(json.dumps(p, indent=1))
        return 0
    line = render(a.unit, p)
    print(line)
    for s in stall_lines(p):
        print(s)
    for item in unstarted_items(p, time.time()):
        print(unstarted_line(item))
    if a.post:
        for subject in post_stalls(cdir, p, line, a.post) + post_unstarted(cdir, p, a.post):
            print(f"posted to the dispatching lane's mailbox: {subject}")
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
