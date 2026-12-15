#!/usr/bin/env python3
"""flow_numbers.py — the numbers every tooling change is judged against (docs/rearchitecture/DESIGN-orchestrator-loop.md §18).

    python scripts/orchestrator/flow_numbers.py [--days N] [--json] [--brief] [--no-plan]

Over a window ending now (default 7 days):
  1  compiler notes landed per day: notes whose `status` changed from a non-terminal status to landed on origin/main's
     first-parent history inside the window, whose frontmatter AT THE LANDING COMMIT has `process_only` other than
     true. A note git cannot show at that commit is counted and printed UNMEASURED, never skipped.
  2  median and p90 hours from actionable to merged, for the same notes. No actionable moment is recorded anywhere, so
     the start is the start of the note's `filed` date: an UPPER bound on the real wait, printed as such.
  3  the share of actionable notes waiting and why: `plan_wave.py --dry-run --from-budget --json-out` is run (about a
     minute) and its plan record is read: the notes of the planned groups, of the groups it skipped (the budget, the
     group cap, a missing predecessor) and its waiting notes are the actionable ones. Notes awaiting landing are not.
     The last full reading is kept in `<coord>/flow-numbers.json`; `--brief` (the session probe's line) reads that file
     and its age, and runs nothing slow.
  4  dollars and gate minutes per landed compiler note: the Claude telemetry's `cost_usd` of the events inside the window
     (scripts/telemetry/usage_report.py, every agent on the machine) and the `local_gate_s` of the landings merged in
     the window (landing_measure.py), each divided by the compiler notes landed. Tooling landings spend the same
     dollars and gate minutes, so they are in the numerator, not the denominator.

  5  DUPLICATE WORK: notes that two or more branches carried at once, per 100 notes landed in the window. The relation
     branch to note is the fix-lane REPORT's: its `Branch` field and the notes it carries (its lead, and the notes whose
     `## PB<id>` section it writes; a group's listed notes are only dispatched, not carried). The ledger itself records no branch and drops a group whose
     notes are terminal, so it gives the relation only through a report. Reports written in the window count (a report's
     write time moves when the reviewer stamps it, so a stamp inside the window brings its report in); a train's report,
     a NOT STARTED one and a DISCHARGED one with no branch work are no branch's attempt. Per note, branches are ordered by
     the dispatch time of the report's ledger group (else the report's write time); a branch is a DUPLICATE when an
     earlier branch was still LIVE when it began and it does not declare itself that branch's continuation. An earlier
     branch is NOT live when (a) the newest of its reports written before this branch began says SPLIT (the planner's
     finisher arm: a note re-dispatched after a recorded SPLIT is continuation), or (b) it had merged into
     origin/main before this branch began (a landed partial: the note stayed open and a later branch took the rest), or
     (c) this branch's ledger group names it in `continues` (the chain's own record). A BLOCKED, DONE or READY earlier
     branch is live: two such branches on one note are the duplicate this number watches.
  6  TRAINS WITH NO OUTCOME per 100 built: over every lane under `<coord>/train-lane/<lane>/` (both accounts), the
     trains whose first event is inside the window, each read from its journal (`trains/<id>.jsonl`, train_state.py),
     and a train older than the journals from the lane's retired `history.jsonl` (and `cycle.json`), never written again.
     A train is BUILT when its record holds a `built` event, or a `build-failed` one with none (a build that found nothing
     to merge). Its bisection subsets (`<id>-b<n>`) belong to it. It HAS AN OUTCOME when a `finished` event carries
     `green` or `red`; every other built train has none: build-failed "nothing to build", parked, hung with no verdict,
     never finished. An open train (its journal's fold is not terminal; in the retired record, the train `cycle.json`
     names) younger than IN_FLIGHT_MAX_H hours is in flight, counted in neither figure; an older one is a wedge and counts
     as no outcome.

Numbers 5 and 6 have a second reader, the lanes' health line (lane_health.py): it asks `train_figures` over its own window
and `kept_duplicates` (number 5 as the last full reading's, with its age) and prints what they answer, so this command
and that line read each of the two figures one way.

A number whose input cannot be read prints UNMEASURED and the reason, in the report, the brief line and the lanes'
health line alike (`why_unmeasured`); it is never a default.
"""
from __future__ import annotations

import argparse
import datetime as dt
import functools
import json
import pathlib
import re
import subprocess
import sys
import tempfile
from collections import Counter, defaultdict
from typing import Callable, Sequence

HERE = pathlib.Path(__file__).resolve().parent
REPO = HERE.parents[1]
for _p in (HERE, REPO / "scripts", REPO / "scripts" / "spec", REPO / "scripts" / "telemetry"):
    if str(_p) not in sys.path:
        sys.path.append(str(_p))
import coord  # noqa: E402
import landing_measure  # noqa: E402
from pipeline import git  # noqa: E402  (the one door to git)
import reports  # noqa: E402
import train_state as ts  # noqa: E402
import usage_report  # noqa: E402
import work  # noqa: E402
from standard_streams import ensure_utf8  # noqa: E402

UNMEASURED = landing_measure.UNMEASURED
OPEN_STATUSES = tuple(sorted(set(work.STATUSES) - set(work.TERMINAL_STATUSES)))
MAIN = "origin/main"
CACHE_NAME = "flow-numbers.json"
DUPLICATES_CACHE = "flow-numbers-duplicates.json"
PLAN_TIMEOUT_S = 900
#: A lane cycle.json train older than this is a wedge, not a train in flight (a gate runs well inside it).
IN_FLIGHT_MAX_H = 6.0
TRAIN_OUTCOMES = ("green", "red")
#: A command (the planner's argv) -> (exit code, its output and errors): `run_cmd`, or a self-test's fake.
Run = Callable[[Sequence[str]], tuple[int, str]]
#: A git question: git's arguments -> (exit code, its output and errors), in REPO: `ask_git`, or a self-test's fake.
Git = Callable[[Sequence[str]], tuple[int, str]]


def unmeasured(reason: str) -> dict:
    return {UNMEASURED: reason}


def run_cmd(argv: Sequence[str]) -> tuple[int, str]:
    p = subprocess.run(list(argv), cwd=str(REPO), stdin=subprocess.DEVNULL, capture_output=True, encoding="utf-8",
                       errors="replace", timeout=PLAN_TIMEOUT_S)
    return p.returncode, (p.stdout or "") + (p.stderr or "")


def ask_git(args: Sequence[str]) -> tuple[int, str]:
    p = git.run(*args, cwd=REPO, check=False, timeout=PLAN_TIMEOUT_S)
    return p.returncode, p.stdout + p.stderr


# ── 1 and 2: the notes landed ────────────────────────────────────────────────────────────────────────────────────

LOG_HEAD = re.compile(r"^@@(\S+) (\S+)$")
LOG_FILE = re.compile(r"^diff --git a/kb/Work/(PB\d+)\.md ")


def parse_landings(log: str) -> list[tuple[str, str, str]]:
    """[(note id, merge time, commit)] from `git log -p -U0 --format=@@%H %cI`: a note counts where the commit removes an
    open status line and adds `status: landed` (a note created landed, or retired, was not landed by this commit)."""
    out: list[tuple[str, str, str]] = []
    sha = when = note = None
    removed = added = False

    def close() -> None:
        if sha and when and note and removed and added:
            out.append((note, when, sha))

    for line in log.splitlines():
        if m := LOG_HEAD.match(line):
            close()
            sha, when, note, removed, added = m.group(1), m.group(2), None, False, False
        elif m := LOG_FILE.match(line):
            close()
            note, removed, added = m.group(1), False, False
        elif line.startswith("-status: ") and line[9:].strip() in OPEN_STATUSES:
            removed = True
        elif line.startswith("+status: landed"):
            added = True
    close()
    return out


def landed_notes(since: dt.datetime, run: Git) -> list[tuple[str, str, str]] | str:
    rc, out = run(["log", "--first-parent", "-p", "-U0", f"--since={since.isoformat()}", "--format=@@%H %cI",
                   "-G^status: ", MAIN, "--", "kb/Work/PB*.md"])
    return parse_landings(out) if rc == 0 else f"git log of {MAIN} failed ({out.strip()[:120]})"


ReadNote = Callable[[str, str], "dict | None"]


def git_note_reader(run: Git) -> ReadNote:
    """Reads a note's frontmatter as it stood in the commit that landed it, never in the running checkout."""
    def read(note_id: str, sha: str) -> dict | None:
        rc, text = run(["show", f"{sha}:kb/Work/{note_id}.md"])
        return work.parse_frontmatter(text.replace("\r\n", "\n")) if rc == 0 else None
    return read


def filed_start(filed: object, tz: dt.tzinfo) -> dt.datetime | None:
    try:
        d = filed if isinstance(filed, dt.date) else dt.date.fromisoformat(str(filed).strip())
    except ValueError:
        return None
    return dt.datetime(d.year, d.month, d.day, tzinfo=tz)


def landed_figures(landings: list[tuple[str, str, str]], read_note: ReadNote, days: float) -> tuple[dict, dict, list[str]]:
    """(number 1, number 2, the compiler notes landed) from the landings."""
    compiler: list[tuple[str, str, dt.datetime | None]] = []
    process = unreadable = 0
    for nid, merged, sha in landings:
        fm = read_note(nid, sha)
        if fm is None:
            unreadable += 1
            continue
        if fm.get("process_only") is True:
            process += 1
            continue
        m = landing_measure.iso_time(merged)
        compiler.append((nid, merged, filed_start(fm.get("filed"), m.tzinfo)))
    ids = sorted({c[0] for c in compiler})
    one = {"landed": len(ids), "per_day": len(ids) / days, "days": days, "process_only_landed": process,
           "unreadable": unreadable}
    hours = [(landing_measure.iso_time(m) - f).total_seconds() / 3600 for _, m, f in compiler if f is not None]
    unfiled = sum(1 for _, _, f in compiler if f is None)
    if not hours:
        return one, {**one, **unmeasured("no compiler note landed in the window" if not compiler
                                         else f"{unfiled} landed note(s) carry no readable `filed` date")}, ids
    return one, {"n": len(hours), "median_h": landing_measure.median(hours), "unreadable": unreadable,
                 "p90_h": landing_measure.percentile(hours, 90), "unfiled": unfiled,
                 "start": "the start of the note's `filed` date (no actionable moment is recorded): an upper bound"}, ids


# ── 3: the share waiting ─────────────────────────────────────────────────────────────────────────────────────────

def wait_kind(reason: str) -> str:
    head = reason.split(":", 1)[0].strip()
    return head if len(head) <= 40 else " ".join(head.split()[:2])


def waiting_figures(plan: dict) -> dict:
    """The share of actionable notes that wait, from plan_wave's `--json-out` record: the notes of its planned groups, of
    its skipped groups (cut by the group cap, the budget or a missing predecessor) and of its waiting line are the
    actionable ones; the notes awaiting landing are not."""
    why = Counter(wait_kind(w) for w in plan["waiting"].values())
    skipped = 0
    for g in plan["skipped"]:
        skipped += len(g["notes"])
        why["skipped: " + g["reason"]] += len(g["notes"])
    planned = sum(len(g["notes"]) for g in plan["planned"])
    n_wait = len(plan["waiting"]) + skipped
    total = n_wait + planned
    if total == 0:
        return unmeasured("the planner reported no actionable note")
    return {"waiting": n_wait, "actionable": total, "share": n_wait / total, "why": dict(why.most_common())}


def read_cache(cdir: pathlib.Path) -> dict | None:
    return coord.read_json(cdir / CACHE_NAME, None)


def waiting(cdir: pathlib.Path, plan: Run, now: dt.datetime, brief: bool, no_plan: bool) -> dict:
    if brief or no_plan:
        cached = read_cache(cdir)
        if not cached:
            return unmeasured("no full reading yet: run `python scripts/orchestrator/flow_numbers.py`")
        age_h = (now - landing_measure.iso_time(cached["at"])).total_seconds() / 3600
        return {**cached["waiting"], "read_at": cached["at"], "age_h": round(age_h, 1)}
    with tempfile.TemporaryDirectory(prefix="flow-numbers-") as tmp:
        out_path = pathlib.Path(tmp) / "plan.json"
        try:
            rc, out = plan([sys.executable, str(HERE / "plan_wave.py"), "--dry-run", "--from-budget",
                            "--json-out", str(out_path)])
        except (OSError, subprocess.SubprocessError) as e:
            return unmeasured(f"plan_wave.py did not run ({type(e).__name__}: {e})")
        plan = coord.read_json(out_path, None) if rc == 0 else None
    if plan is None:
        last = next((l for l in reversed(out.strip().splitlines()) if l.strip()), "no output")
        return unmeasured(f"plan_wave.py --dry-run wrote no plan (exit {rc}): {last.strip()[:160]}")
    fig = waiting_figures(plan)
    if UNMEASURED not in fig:
        coord.write_json(cdir / CACHE_NAME, {"at": now.isoformat(timespec="seconds"), "waiting": fig})
    return fig


# ── 4: dollars and gate minutes per landed note ──────────────────────────────────────────────────────────────────

def telemetry_cost(since: dt.datetime, now: dt.datetime, directory: pathlib.Path) -> dict:
    days = [since.astimezone(dt.timezone.utc).date() + dt.timedelta(d)
            for d in range((now.astimezone(dt.timezone.utc).date() - since.astimezone(dt.timezone.utc).date()).days + 1)]
    files = [directory / f"{d:%Y-%m-%d}.jsonl" for d in days if (directory / f"{d:%Y-%m-%d}.jsonl").exists()]
    if not files:
        return unmeasured(f"no telemetry file under {directory} for the window's days")
    events, usd, untimed = usage_report.total_cost(files, since=since, until=now)
    if events == 0:
        return unmeasured("the window's telemetry files hold no api_request event inside it")
    return {"usd": usd, "events": events, "untimed": untimed, "days_read": len(files), "days_asked": len(days)}


def gate_minutes(records: list[dict], since: dt.datetime) -> dict:
    landed = [r for r in records if r.get("merged") and landing_measure.iso_time(r["merged"]) >= since]
    seen = [r["local_gate_s"] for r in landed if r.get("local_gate_s") is not None]
    if not seen:
        return unmeasured(f"none of the {len(landed)} landing(s) merged in the window carries a local gate figure")
    return {"minutes": sum(seen) / 60, "landings": len(landed), "with_figure": len(seen)}


def per_note(cost: dict, gate: dict, landed: int) -> dict:
    if landed == 0:
        why = unmeasured("no compiler note landed in the window")
        return {"usd": why, "gate_min": why}
    return {"usd": cost if UNMEASURED in cost else {**cost, "per_note": cost["usd"] / landed},
            "gate_min": gate if UNMEASURED in gate else {**gate, "per_note": gate["minutes"] / landed}}


# ── 5: duplicate work ────────────────────────────────────────────────────────────────────────────────────────────

LandedAt = Callable[[str, "str | None"], "dt.datetime | None"]


def merge_times(cdir: pathlib.Path) -> dict[str, dt.datetime]:
    """{branch: when it merged into main}, the earliest, from the landing measure's records (`branch`, `merged`) and,
    for a record of a TRAIN branch, the members the train lane gives that train or subset: a journal's `built` event of
    that subject (its `merged`), or, for a train older than the journals, the retired history's `built` event (or the
    `bisect` event of a `-b<n>` subset): a train lands its members under the train's own branch name."""
    members: dict[str, list[str]] = {}
    for f in sorted((cdir / "train-lane").glob("*/history.jsonl")):
        for e in read_history(f):
            tid = e.get("subset") if e.get("event") == "bisect" else e.get("train") if e.get("event") == "built" else None
            if tid and e.get("members"):
                members[tid] = e["members"]
    for lane in sorted(p for p in (cdir / "train-lane").glob("*") if p.is_dir()):
        for path in ts.journals(lane):
            for e in ts.read(path):
                if e.get("event") == "built" and e.get("subject") and e.get("merged"):
                    members[str(e["subject"])] = list(e["merged"])
    out: dict[str, dt.datetime] = {}
    for rec in landing_measure.read_all(cdir / "landing-measurements.jsonl"):
        if not rec.get("merged") or not rec.get("branch"):
            continue
        when = landing_measure.iso_time(rec["merged"])
        branch = str(rec["branch"])
        for name in (members.get(branch[len("train-"):], []) if branch.startswith("train-") else []) + [branch]:
            out[name] = min(when, out.get(name, when))
    return out


def landed_at_from(merged: dict[str, dt.datetime], run: Git) -> LandedAt:
    """When a branch merged: the recorded merge (merge_times) of the branch, else, for a head that is an ancestor of
    origin/main, the commit time of the first first-parent commit after it on the way to main; None when neither says."""
    @functools.cache
    def by_head(head: str) -> dt.datetime | None:
        rc, _ = run(["merge-base", "--is-ancestor", head, MAIN])
        if rc != 0:
            return None
        rc, out = run(["log", "--first-parent", "--ancestry-path", "--reverse", "--format=%cI", f"{head}..{MAIN}"])
        first = out.strip().splitlines()[0] if rc == 0 and out.strip() else ""
        try:
            return landing_measure.iso_time(first) if first else None
        except ValueError:
            return None

    def landed(branch: str, head: str | None) -> dt.datetime | None:
        return merged.get(branch) or (by_head(head) if head else None)
    return landed


class Attempt:
    """One branch's reports about one note: the branch, when it began (the dispatch time of its report's ledger group,
    else the write time of its first report), its reports as (write time, status, head), and the branches its ledger
    groups say it continues."""

    def __init__(self, branch: str, began: float) -> None:
        self.branch, self.began = branch, began
        self.reports: list[tuple[float, str, str | None]] = []
        self.continues: set[str] = set()

    def closed_before(self, t: float, landed_at: LandedAt) -> bool:
        """Not live at time t: its newest report written before t says SPLIT, or its head had merged by t."""
        before = sorted(r for r in self.reports if r[0] < t)
        if before and before[-1][1] == "SPLIT":
            return True
        heads = [h for _, _, h in sorted(self.reports) if h]
        merged = landed_at(self.branch, heads[-1] if heads else None)
        return merged is not None and merged.timestamp() < t


SECTION = re.compile(r"^## .*\bPB\d+.*$", re.M)
NOT_CARRIED = re.compile(r"not (?:started|made|done)|still held|\bdeferred\b", re.I)


def carried_notes(r: reports.Report) -> list[str]:
    """The notes a report's branch CARRIED: its lead, and every note whose `## PB<id>` section the report writes (the
    template's one section per note), unless that heading says the note was not started, made or done. The notes a
    dispatch group merely listed are not carried: a ten-note group's every branch would else carry all ten."""
    text = r.path.read_text(encoding="utf-8", errors="replace")
    heads = [h for h in SECTION.findall(text) if not NOT_CARRIED.search(h)]
    return list(dict.fromkeys([r.lead, *(n for h in heads for n in re.findall(r"PB\d+", h))]))


def attempts_by_note(reps: list, groups: list[dict]) -> dict[str, dict[str, Attempt]]:
    """{note: {branch: Attempt}} from the reports that are some branch's attempt (see the module docstring, number 5)."""
    out: dict[str, dict[str, Attempt]] = defaultdict(dict)
    for r in reps:
        if (not r.branch or r.members or r.status == reports.NEVER_STARTED
                or (r.status == "DISCHARGED" and (not r.head or reports.same_commit(r.head, r.base)))):
            continue
        mine = [g for g in groups if reports.answers(r, g)]
        wrote = r.path.stat().st_mtime
        began = min([g["at"] for g in mine if isinstance(g.get("at"), (int, float))] + [wrote])
        for note in carried_notes(r):
            a = out[note].setdefault(r.branch, Attempt(r.branch, began))
            a.began = min(a.began, began)
            a.reports.append((wrote, r.status, r.head))
            a.continues.update(b for g in mine for b in g.get("continues", []))
    return out


def duplicate_notes(by_note: dict[str, dict[str, Attempt]], landed_at: LandedAt) -> dict[str, list[str]]:
    """{note: the branches that began while an earlier branch of the note was live} for the notes with at least one."""
    dup: dict[str, list[str]] = {}
    for note, branches in by_note.items():
        ordered = sorted(branches.values(), key=lambda a: (a.began, a.branch))
        for i, b in enumerate(ordered):
            if any(a.branch not in b.continues and not a.closed_before(b.began, landed_at) for a in ordered[:i]):
                dup.setdefault(note, []).append(b.branch)
    return dup


def duplicate_figures(reports_dir: pathlib.Path, cdir: pathlib.Path, since: dt.datetime, landed_ids: list[str] | None,
                      run: Git, landed_at: LandedAt | None = None) -> dict:
    """Number 5. `landed_ids`: every note landed in the window (None when git could not say)."""
    if not reports_dir.is_dir():
        return unmeasured(f"no reports directory at {reports_dir}")
    try:
        reps = [r for r in reports.load_reports(reports_dir, cdir) if r.path.stat().st_mtime >= since.timestamp()]
        dup = duplicate_notes(attempts_by_note(reps, coord.ledger_groups(cdir)),
                              landed_at or landed_at_from(merge_times(cdir), run))
    except (OSError, ValueError) as e:
        return unmeasured(f"the fix-lane reports or the dispatch ledger are unreadable ({type(e).__name__}: {e})")
    fig: dict = {"notes": len(dup), "branches": {n: sorted(set(b)) for n, b in sorted(dup.items())},
                 "reports_read": len(reps), "per_100_landed": None}
    if landed_ids:
        fig.update(per_100_landed=100 * len(dup) / len(landed_ids), landed=len(landed_ids))
    else:
        fig["per_100_reason"] = "the landed notes are unreadable" if landed_ids is None else "no note landed in the window"
    return fig


def kept_duplicates(cdir: pathlib.Path, now: dt.datetime) -> dict:
    """Number 5 as the last full reading's (`duplicate_reading` keeps it), with its age, and no git: what the brief line
    and the lanes' health line (lane_health.py) print. A reading that cannot be read is UNMEASURED with its reason."""
    path = cdir / DUPLICATES_CACHE
    try:
        kept = coord.read_json(path, None)
        if not kept:
            return unmeasured("no full reading yet: run `python scripts/orchestrator/flow_numbers.py`")
        age_h = (now - landing_measure.iso_time(kept["at"])).total_seconds() / 3600
        return {**kept["duplicate_work"], "read_at": kept["at"], "age_h": round(age_h, 1)}
    except (OSError, ValueError, KeyError, TypeError) as e:
        return unmeasured(f"the last full reading, {path}, is unreadable ({type(e).__name__}: {e}): "
                          "run `python scripts/orchestrator/flow_numbers.py`")


def duplicate_reading(cdir: pathlib.Path, since: dt.datetime, now: dt.datetime, landed_ids: list[str] | None, run: Git,
                      landed_at: LandedAt | None, kept_only: bool) -> dict:
    """Number 5 as the full reading (about half a minute of git) or, with `kept_only` (`--brief`, `--no-plan`), the last
    full reading's, with its age (`kept_duplicates`): the brief line must not run git per branch."""
    if kept_only:
        return kept_duplicates(cdir, now)
    fig = duplicate_figures(coord.reports_dir(str(cdir)), cdir, since, landed_ids, run, landed_at)
    if UNMEASURED not in fig:
        coord.write_json(cdir / DUPLICATES_CACHE, {"at": now.isoformat(timespec="seconds"), "duplicate_work": fig})
    return fig


# ── 6: trains with no outcome ────────────────────────────────────────────────────────────────────────────────────

def read_history(path: pathlib.Path) -> list[dict]:
    events = []
    for n, line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
        if line.strip():
            try:
                events.append(json.loads(line))
            except ValueError as e:
                raise ValueError(f"{path} line {n}: {e}") from e
    return events


def lane_trains(events: list[dict], in_flight: str | None, now: dt.datetime) -> dict[str, dict]:
    """{base train id: {first event time, outcome green|red|None, flying, failed}} of the trains built (number 6)."""
    by: dict[str, list[dict]] = defaultdict(list)
    for e in events:
        if e.get("train"):
            by[e["train"].split("-b")[0]].append(e)
    out = {}
    for tid, es in by.items():
        kinds = {e["event"] for e in es}
        if not kinds & {"built", "build-failed"}:
            continue
        fin = next((e for e in es if e["event"] == "finished"), None)
        first = min(landing_measure.iso_time(e["at"]) for e in es)
        out[tid] = {"first": first, "outcome": fin.get("outcome") if fin and fin.get("outcome") in TRAIN_OUTCOMES else None,
                    "failed": "built" not in kinds,
                    "flying": (fin is None and tid == in_flight and "built" in kinds
                               and (now - first).total_seconds() / 3600 < IN_FLIGHT_MAX_H)}
    return out


def journal_trains(lane: pathlib.Path, now: dt.datetime) -> dict[str, dict]:
    """lane_trains' record of each train of one lane's journals (train_state.py): an open train (its fold not terminal) is
    the one in flight; a PARKED one has no outcome."""
    out = {}
    for path in ts.journals(lane):
        events = ts.read(path)
        st = ts.fold(events)
        kinds = {e["event"] for e in events}
        if st is None or not kinds & {"built", "build-failed"}:
            continue
        first = landing_measure.iso_time(events[0]["at"])
        out[st.train] = {"first": first,
                         "outcome": st.outcome if st.phase == ts.FINISHED and st.outcome in TRAIN_OUTCOMES else None,
                         "failed": "built" not in kinds,
                         "flying": (not st.terminal and "built" in kinds
                                    and (now - first).total_seconds() / 3600 < IN_FLIGHT_MAX_H)}
    return out


def train_figures(cdir: pathlib.Path, since: dt.datetime, now: dt.datetime) -> dict:
    root = cdir / "train-lane"
    lanes_found = [p for p in sorted(root.glob("*")) if p.is_dir() and (ts.journals(p) or (p / "history.jsonl").is_file())]
    if not lanes_found:
        return unmeasured(f"no train journal (train-lane/<lane>/{ts.JOURNALS}/*.jsonl) and no retired "
                          f"train-lane/<lane>/history.jsonl under {cdir}")
    built = flying = none = failed = 0
    lanes: dict[str, int] = {}
    try:
        for lane in lanes_found:
            got = journal_trains(lane, now)
            if (hist := lane / "history.jsonl").is_file():
                cycle = coord.read_json(lane / "cycle.json", None)
                for tid, t in lane_trains(read_history(hist), (cycle or {}).get("train"), now).items():
                    got.setdefault(tid, t)
            for t in got.values():
                if t["first"] < since:
                    continue
                if t["flying"]:
                    flying += 1
                    continue
                built += 1
                lanes[lane.name] = lanes.get(lane.name, 0) + 1
                if t["outcome"] is None:
                    none += 1
                    failed += t["failed"]
    except (OSError, ValueError) as e:
        return unmeasured(f"a train-lane record is unreadable ({type(e).__name__}: {e})")
    if built == 0:
        return unmeasured("no train was built in the window")
    return {"built": built, "no_outcome": none, "per_100_built": 100 * none / built, "build_failed": failed,
            "in_flight": flying, "lanes": lanes}


# ── the whole reading ────────────────────────────────────────────────────────────────────────────────────────────

def measure(days: float, now: dt.datetime, cdir: pathlib.Path, telemetry_dir: pathlib.Path,
            run: Git = ask_git, brief: bool = False, no_plan: bool = False, plan: Run = run_cmd,
            landed_at: LandedAt | None = None) -> dict:
    since = now - dt.timedelta(days=days)
    landings = landed_notes(since, run)
    if isinstance(landings, str):
        one = two = unmeasured(landings)
        ids: list[str] = []
        all_landed = None
    else:
        one, two, ids = landed_figures(landings, git_note_reader(run), days)
        all_landed = sorted({n for n, _, _ in landings})
    try:
        records = landing_measure.read_all(cdir / "landing-measurements.jsonl")
        gate = gate_minutes(records, since)
    except (OSError, ValueError) as e:
        gate = unmeasured(f"landing-measurements.jsonl unreadable ({e})")
    cost = telemetry_cost(since, now, telemetry_dir)
    return {"window_days": days, "until": now.isoformat(timespec="seconds"), "landed_per_day": one,
            "actionable_to_merged": two, "waiting": waiting(cdir, plan, now, brief, no_plan),
            "per_landed_note": per_note(cost, gate, len(ids)),
            "duplicate_work": duplicate_reading(cdir, since, now, all_landed, run, landed_at, brief or no_plan),
            "trains_no_outcome": train_figures(cdir, since, now)}


def why_unmeasured(d: dict) -> str:
    """`UNMEASURED (<reason>)` on one line: THE wording of a number that cannot be measured. The report, the brief line
    (the session probe's) and the lanes' health line (lane_health.py) all print it, so a figure reads one way wherever it
    is shown, and a reason that spans lines (a git error) cannot split a line of the probe."""
    return f"{UNMEASURED} ({' '.join(str(d[UNMEASURED]).split())})"


def _unreadable(d: dict) -> str:
    n = d.get("unreadable", 0)
    return f"; UNMEASURED for {n} landed note(s) whose file git cannot show at the landing commit" if n else ""


def render(r: dict) -> list[str]:
    one, two, wait, per = r["landed_per_day"], r["actionable_to_merged"], r["waiting"], r["per_landed_note"]
    lines = [f"flow numbers: the {r['window_days']:g} days to {r['until']}"]
    lines.append("  1 compiler notes landed per day : " + (why_unmeasured(one) if UNMEASURED in one else
                 f"{one['per_day']:.2f} ({one['landed']} in {one['days']:g} days; {one['process_only_landed']} "
                 f"process-only notes landed beside them, not counted)" + _unreadable(one)))
    lines.append("  2 hours, actionable to merged   : " + (why_unmeasured(two) if UNMEASURED in two else
                 f"median {two['median_h']:.1f}  p90 {two['p90_h']:.1f}  (n={two['n']}"
                 + (f", {two['unfiled']} more with no readable filed date" if two["unfiled"] else "")
                 + "; from the start of the note's filed date, an upper bound)" + _unreadable(two)))
    if UNMEASURED in wait:
        lines.append("  3 actionable notes waiting      : " + why_unmeasured(wait))
    else:
        why = ", ".join(f"{k} {v}" for k, v in wait["why"].items()) or "none"
        stale = f"; read {wait['read_at']}, {wait['age_h']:g} h ago" if "read_at" in wait else ""
        lines.append(f"  3 actionable notes waiting      : {wait['share']:.0%} ({wait['waiting']} of {wait['actionable']}): "
                     f"{why}{stale}")
    usd, gate = per["usd"], per["gate_min"]
    lines.append("  4 dollars per landed note       : " + (why_unmeasured(usd) if UNMEASURED in usd else
                 f"${usd['per_note']:.2f} (${usd['usd']:.0f} of telemetry inside the window, {usd['days_read']} of "
                 f"{usd['days_asked']} day files" + (f", {usd['untimed']} untimed events left out" if usd["untimed"] else "")
                 + ")"))
    lines.append("    gate minutes per landed note  : " + (why_unmeasured(gate) if UNMEASURED in gate else
                 f"{gate['per_note']:.1f} ({gate['minutes']:.0f} min over {gate['with_figure']} of "
                 f"{gate['landings']} landings with a figure)"))
    dup, trains = r["duplicate_work"], r["trains_no_outcome"]
    if UNMEASURED in dup:
        lines.append("  5 duplicate work                : " + why_unmeasured(dup))
    else:
        per = (f"{dup['per_100_landed']:.1f} per 100 landed notes ({dup['landed']} landed)" if dup["per_100_landed"] is not None
               else f"{UNMEASURED} per 100 landed ({dup['per_100_reason']})")
        who = "; ".join(f"{n}: {', '.join(b)}" for n, b in list(dup["branches"].items())[:5])
        lines.append(f"  5 duplicate work                : {dup['notes']} note(s) on two live branches, {per}"
                     f" (from {dup['reports_read']} fix-lane reports"
                     + (f"; read {dup['read_at']}, {dup['age_h']:g} h ago" if "read_at" in dup else "") + ")" + (f"; {who}" if who else ""))
    lines.append("  6 trains with no outcome        : " + (why_unmeasured(trains) if UNMEASURED in trains else
                 f"{trains['per_100_built']:.1f} per 100 built ({trains['no_outcome']} of {trains['built']} trains, "
                 f"{trains['build_failed']} build-failed; lanes {', '.join(f'{k} {v}' for k, v in trains['lanes'].items())}; "
                 f"{trains['in_flight']} in flight not counted)"))
    return lines


def brief_line(r: dict) -> str:
    def part(label: str, d: dict, fmt: Callable[[dict], str]) -> str:
        return f"{label} {why_unmeasured(d)}" if UNMEASURED in d else f"{label} {fmt(d)}"
    return " · ".join([
        part("landed/day", r["landed_per_day"], lambda d: f"{d['per_day']:.1f}"),
        part("actionable→merged h", r["actionable_to_merged"], lambda d: f"{d['median_h']:.0f}/{d['p90_h']:.0f}"),
        part("waiting", r["waiting"], lambda d: f"{d['share']:.0%}" + (f" ({d['age_h']:g} h old)" if "age_h" in d else "")),
        part("$/note", r["per_landed_note"]["usd"], lambda d: f"{d['per_note']:.0f}"),
        part("gate min/note", r["per_landed_note"]["gate_min"], lambda d: f"{d['per_note']:.0f}"),
        part("dup notes", r["duplicate_work"],
             lambda d: f"{d['notes']}" + (f" ({d['per_100_landed']:.1f}/100)" if d["per_100_landed"] is not None else "")
             + (f" ({d['age_h']:g} h old)" if "age_h" in d else "")),
        part("trains no outcome/100", r["trains_no_outcome"], lambda d: f"{d['per_100_built']:.0f}"),
    ]) + f" ({r['window_days']:g} d; python scripts/orchestrator/flow_numbers.py)"


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--days", type=float, default=7.0)
    ap.add_argument("--json", action="store_true")
    ap.add_argument("--brief", action="store_true", help="one line; the waiting share is the last full reading's")
    ap.add_argument("--no-plan", action="store_true", help="do not run the planner: the last full reading's waiting share")
    ap.add_argument("--coord")
    a = ap.parse_args(argv)
    if a.days <= 0:
        ap.error("--days must be positive")
    now = dt.datetime.now().astimezone()
    r = measure(a.days, now, coord.coord_dir(a.coord), usage_report.DIR, brief=a.brief,
                no_plan=a.no_plan)
    print(json.dumps(r, indent=2) if a.json else brief_line(r) if a.brief else "\n".join(render(r)))
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
