#!/usr/bin/env python3
"""flow_numbers.py — the four numbers every tooling change is judged against (docs/rearchitecture/DESIGN-orchestrator-loop.md §18).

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

A number whose input cannot be read prints UNMEASURED and the reason; it is never a default.
"""
from __future__ import annotations

import argparse
import datetime as dt
import json
import pathlib
import re
import subprocess
import sys
import tempfile
from collections import Counter
from typing import Callable, Sequence

HERE = pathlib.Path(__file__).resolve().parent
REPO = HERE.parents[1]
for _p in (HERE, REPO / "scripts", REPO / "scripts" / "spec", REPO / "scripts" / "telemetry"):
    if str(_p) not in sys.path:
        sys.path.append(str(_p))
import coord  # noqa: E402
import landing_measure  # noqa: E402
import usage_report  # noqa: E402
import work  # noqa: E402
from standard_streams import ensure_utf8  # noqa: E402

UNMEASURED = landing_measure.UNMEASURED
OPEN_STATUSES = tuple(sorted(set(work.STATUSES) - set(work.TERMINAL_STATUSES)))
MAIN = "origin/main"
CACHE_NAME = "flow-numbers.json"
PLAN_TIMEOUT_S = 900
Run = Callable[[Sequence[str]], tuple[int, str]]


def unmeasured(reason: str) -> dict:
    return {UNMEASURED: reason}


def run_cmd(argv: Sequence[str]) -> tuple[int, str]:
    p = subprocess.run(list(argv), cwd=str(REPO), stdin=subprocess.DEVNULL, capture_output=True, encoding="utf-8",
                       errors="replace", timeout=PLAN_TIMEOUT_S)
    return p.returncode, (p.stdout or "") + (p.stderr or "")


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


def landed_notes(since: dt.datetime, run: Run) -> list[tuple[str, str, str]] | str:
    rc, out = run(["git", "log", "--first-parent", "-p", "-U0", f"--since={since.isoformat()}", "--format=@@%H %cI",
                   "-G^status: ", MAIN, "--", "kb/Work/PB*.md"])
    return parse_landings(out) if rc == 0 else f"git log of {MAIN} failed ({out.strip()[:120]})"


ReadNote = Callable[[str, str], "dict | None"]


def git_note_reader(run: Run) -> ReadNote:
    """Reads a note's frontmatter as it stood in the commit that landed it, never in the running checkout."""
    def read(note_id: str, sha: str) -> dict | None:
        rc, text = run(["git", "show", f"{sha}:kb/Work/{note_id}.md"])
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


def waiting(cdir: pathlib.Path, run: Run, now: dt.datetime, brief: bool, no_plan: bool) -> dict:
    if brief or no_plan:
        cached = read_cache(cdir)
        if not cached:
            return unmeasured("no full reading yet: run `python scripts/orchestrator/flow_numbers.py`")
        age_h = (now - landing_measure.iso_time(cached["at"])).total_seconds() / 3600
        return {**cached["waiting"], "read_at": cached["at"], "age_h": round(age_h, 1)}
    with tempfile.TemporaryDirectory(prefix="flow-numbers-") as tmp:
        out_path = pathlib.Path(tmp) / "plan.json"
        try:
            rc, out = run([sys.executable, str(HERE / "plan_wave.py"), "--dry-run", "--from-budget",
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


# ── the whole reading ────────────────────────────────────────────────────────────────────────────────────────────

def measure(days: float, now: dt.datetime, cdir: pathlib.Path, telemetry_dir: pathlib.Path,
            run: Run = run_cmd, brief: bool = False, no_plan: bool = False) -> dict:
    since = now - dt.timedelta(days=days)
    landings = landed_notes(since, run)
    if isinstance(landings, str):
        one = two = unmeasured(landings)
        ids: list[str] = []
    else:
        one, two, ids = landed_figures(landings, git_note_reader(run), days)
    try:
        records = landing_measure.read_all(cdir / "landing-measurements.jsonl")
        gate = gate_minutes(records, since)
    except (OSError, ValueError) as e:
        gate = unmeasured(f"landing-measurements.jsonl unreadable ({e})")
    cost = telemetry_cost(since, now, telemetry_dir)
    return {"window_days": days, "until": now.isoformat(timespec="seconds"), "landed_per_day": one,
            "actionable_to_merged": two, "waiting": waiting(cdir, run, now, brief, no_plan),
            "per_landed_note": per_note(cost, gate, len(ids))}


def _why(d: dict) -> str:
    return f"{UNMEASURED} ({d[UNMEASURED]})"


def _unreadable(d: dict) -> str:
    n = d.get("unreadable", 0)
    return f"; UNMEASURED for {n} landed note(s) whose file git cannot show at the landing commit" if n else ""


def render(r: dict) -> list[str]:
    one, two, wait, per = r["landed_per_day"], r["actionable_to_merged"], r["waiting"], r["per_landed_note"]
    lines = [f"flow numbers: the {r['window_days']:g} days to {r['until']}"]
    lines.append("  1 compiler notes landed per day : " + (_why(one) if UNMEASURED in one else
                 f"{one['per_day']:.2f} ({one['landed']} in {one['days']:g} days; {one['process_only_landed']} "
                 f"process-only notes landed beside them, not counted)" + _unreadable(one)))
    lines.append("  2 hours, actionable to merged   : " + (_why(two) if UNMEASURED in two else
                 f"median {two['median_h']:.1f}  p90 {two['p90_h']:.1f}  (n={two['n']}"
                 + (f", {two['unfiled']} more with no readable filed date" if two["unfiled"] else "")
                 + "; from the start of the note's filed date, an upper bound)" + _unreadable(two)))
    if UNMEASURED in wait:
        lines.append("  3 actionable notes waiting      : " + _why(wait))
    else:
        why = ", ".join(f"{k} {v}" for k, v in wait["why"].items()) or "none"
        stale = f"; read {wait['read_at']}, {wait['age_h']:g} h ago" if "read_at" in wait else ""
        lines.append(f"  3 actionable notes waiting      : {wait['share']:.0%} ({wait['waiting']} of {wait['actionable']}): "
                     f"{why}{stale}")
    usd, gate = per["usd"], per["gate_min"]
    lines.append("  4 dollars per landed note       : " + (_why(usd) if UNMEASURED in usd else
                 f"${usd['per_note']:.2f} (${usd['usd']:.0f} of telemetry inside the window, {usd['days_read']} of "
                 f"{usd['days_asked']} day files" + (f", {usd['untimed']} untimed events left out" if usd["untimed"] else "")
                 + ")"))
    lines.append("    gate minutes per landed note  : " + (_why(gate) if UNMEASURED in gate else
                 f"{gate['per_note']:.1f} ({gate['minutes']:.0f} min over {gate['with_figure']} of "
                 f"{gate['landings']} landings with a figure)"))
    return lines


def brief_line(r: dict) -> str:
    def part(label: str, d: dict, fmt: Callable[[dict], str]) -> str:
        return f"{label} {UNMEASURED}" if UNMEASURED in d else f"{label} {fmt(d)}"
    return " · ".join([
        part("landed/day", r["landed_per_day"], lambda d: f"{d['per_day']:.1f}"),
        part("actionable→merged h", r["actionable_to_merged"], lambda d: f"{d['median_h']:.0f}/{d['p90_h']:.0f}"),
        part("waiting", r["waiting"], lambda d: f"{d['share']:.0%}" + (f" ({d['age_h']:g} h old)" if "age_h" in d else "")),
        part("$/note", r["per_landed_note"]["usd"], lambda d: f"{d['per_note']:.0f}"),
        part("gate min/note", r["per_landed_note"]["gate_min"], lambda d: f"{d['per_note']:.0f}"),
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
