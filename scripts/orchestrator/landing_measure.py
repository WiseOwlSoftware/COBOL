#!/usr/bin/env python3
"""landing_measure.py — the landing pipeline's measurement, one record per pull request (kb/Work PB3028).

    python scripts/orchestrator/landing_measure.py record --pr 17 [--branch B] [--changes N] [--done ISO] \
        [--review-clean ISO] [--enqueued ISO] [--merged ISO] [--bounces N] [--bounce-causes CAUSE[,CAUSE...]] \
        [--pre-queue-reds N] [--ci-wall-s S] [--local-gate-s S] [--local-gate-runs N] [--note TEXT]
    python scripts/orchestrator/landing_measure.py complete [--pr N]
    python scripts/orchestrator/landing_measure.py summary [--since ISO] [--before PATH]
    python scripts/orchestrator/landing_measure.py gaps [--since ISO]   # the landing driver's waits between steps
    python scripts/orchestrator/landing_measure.py freeze
    python scripts/orchestrator/landing_measure.py --self-test

WHY. The landing-pipeline redesign rests on measurements (evidence
under docs/rearchitecture/evidence/fleet-optimization/) and the redesign is
judged by the same instrument that found the problem: changes landed per hour and minutes per landing, before and
after (DESIGN-test-build-ci.md §3.17.5). Its unit is a landing: a finished branch is one pull request in GitHub's
merge queue (kb/Work PB3024), not a train (clusters, first run, attribution minutes) as in the retired `train_measure.py`.
The retired file's records are the "before" column of `summary`.

THE RECORD, one JSON object per pull request in `<coord>/landing-measurements.jsonl` (outside every git worktree,
scripts/orchestrator/coord.py), built up by PATCHES: each `record` call sets only the fields it names, and the others
stay as an earlier call left them, because no single tool sees the whole life of a landing.
  done_each     when each change the pull request carries was finished: one time per change (per lead note), the
                committer time of the HEAD commit its DONE implementer report names — git's time, never a report
                file's, which the branch review rewrites when it stamps (`done_times`); `enqueue.py queue` fills it
  done          the earliest of `done_each` (the order check below runs on it); a later patch never moves it later
  dispatched    the first dispatch of a lead note the branch answers: the dispatch ledger's time, read at enqueue
                (`stage_times`, kb/Work PB3638)
  review_clean  the branch review's CLEAN verdict: its findings-file record's time, read at enqueue (`stage_times`);
                `record --review-clean` sets it by hand
  enqueued      the FIRST time the branch was queued (a bounce and a re-enqueue keep it: the wait includes the bounce)
  merged        GitHub's `mergedAt` — `complete` reads it
  bounces       merge-group runs of this pull request that FAILED (a run GitHub cancelled because an earlier entry
                failed is a ripple, not this pull request's bounce); `complete` counts them
  bounce_causes one of CAUSES per bounce, named by the finisher that fixed it; a bounce with no cause is counted
                UNATTRIBUTED, never guessed
  pre_queue_reds the pull request's OWN runs (event `pull_request`, its head branch) that FAILED before the queue took
                it: a red there never reaches a merge group, so `bounces` cannot see it; `complete`
                counts them, and a branch with no pull-request run at all stays null (UNMEASURED), never 0
  stalls        the pull request was handed to the queue but was NOT in it past the landing lane's grace:
                one entry per stalled read of the lane's queue watch, {read: its number, 1 first, cause: one
                of STALL_CAUSES, act: what the watch did (one of STALL_ACTS), ok: whether GitHub took it, at}. A stall
                is not a bounce: `bounces` counts failed merge-group runs, which `complete` re-reads from GitHub, and a
                stalled pull request never reached a merge group (the lane writes them, `record_stall`)
  reds          each merge-queue red the landing lane CLASSIFIED: {run: the failed merge-group
                run, class: one of RED_CLASSES, why, act: one of RED_ACTS (re-queued by the lane, left to a finisher, or
                HELD for the root fix of its cause, kb/Work PB5483), ok, at, and optionally cases: the red cases (trx
                cases and red checks, probe.check_of), cause: the kb/Work note id of the cause; a hold carries
                cases or cause}, once per run
                (`record_red`). An INFRA or RUNNER red is filed against the pipeline as the `infrastructure` bounce
                cause in the same write: no finisher is woken to name it. `summary` counts the re-queues and holds PER
                CAUSE (`red_causes`, the one key the hold uses too), so "this cause was re-run N times before its fix landed" is one number
  fix_first     each FIX FIRST attempt of this landing (`enqueue.py land --fix-first`, kb/Work PB5483): {cause: as
                stated, notes: the kb/Work ids it names, runs: the failed run ids it names, jumped: whether GitHub put
                it at the front of the merge queue, detail, at}. `summary` counts the jumps and the landings the named
                causes hit first: every other pull request whose `reds` hold a run the fix names
  ci_wall_s     the successful merge-group run's wall time (`complete`)
  local_gate_s  the seconds of every local gate the landing worktree ran (the sum of its verdict.json `timings.wall_s`)
  landing_gate_runs  how many of those gates the LANDING ran itself (`enqueue.py land`): 0 (the
                landing gates nothing; the merge group is the first run of the merged tree), 0 or 1 in a record made under the
                earlier rule (kb/Work PB3612: 1 when bringing main in changed a file the branch also
                changed, or a lane gated nowhere else); null for a landing recorded before that rule or by hand, and
                `summary` says so
A field never observed stays null and `summary` says how many landings lack it: a MISSING observation is not a zero.

`summary` prints the after column (this file) beside the before column (the retired train records, then the frozen
evidence): changes landed per hour, median and p90 minutes DONE → on main per change, bounces per landing
and their causes, pull-request reds before the queue per landing, merge-group CI wall, local gate minutes. `freeze` copies the retired train file under
docs/rearchitecture/evidence/fleet-optimization/ together with the first after-summary (it refuses until a pull request
has landed), after which `summary` reads the tracked copy and the coordination directory's file is not needed.
"""
from __future__ import annotations

import argparse
import datetime as dt
import functools
import json
import os
import pathlib
import re
import statistics
import subprocess
import sys
from typing import Callable

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import coord  # noqa: E402
import measured_params  # noqa: E402  (the measured train size and group cap these records feed, kb/Work PB6357)
import ruleset  # noqa: E402
sys.path.append(str(pathlib.Path(__file__).resolve().parents[1]))  # scripts/, for standard_streams and detached
from detached import open_shared_text  # noqa: E402  (THE one opener of a file several processes append to)
from standard_streams import ensure_utf8  # noqa: E402
from pipeline import git  # noqa: E402  (the one door to git)

REPO = HERE.parents[1]
FILE = "landing-measurements.jsonl"
RETIRED_TRAINS = "train-measurements.jsonl"          # train_measure.py's file; no writer remains
EVIDENCE_DIR = REPO / "docs" / "rearchitecture" / "evidence" / "fleet-optimization"
FROZEN_TRAINS = EVIDENCE_DIR / "train-measurements-frozen.jsonl"
FIRST_AFTER = EVIDENCE_DIR / "first-after-summary.md"
EVIDENCE_MD = EVIDENCE_DIR / "2026-10-11-pipeline-measurement-2026-10-10.md"
WORKFLOW = "build-and-test.yml"
SCHEMA = 1
CAUSES = ("cluster-defect", "load-timing", "conflict", "infrastructure")
#: Why the landing lane's queue watch read a pull request as stalled (land_lane.py): a required
#: check-run that never resolved although its job completed, the checks resolved but the pull
#: request still not in the queue, or the pull request not open with the branch not on main.
STALL_CAUSES = ("stuck-check-run", "not-queued", "closed")
#: What the watch did on that read: re-ran the stuck check's run, closed, reopened and re-queued the pull request, or
#: alerted the operator (the read after the last remedy; it acts no more).
STALL_ACTS = ("rerun", "requeue", "alert")
#: THE CLASS OF A MERGE-QUEUE RED (the rule of CLAUDE.md Testing), the record's vocabulary: the landing lane
#: decides it (land_lane.classify_red) by comparing the failed run's red cases, its trx red cases and its red checks
#: (a self-test file, an audit or a CI step that failed: probe.check_of), with the branch's GREEN gate record.
#: INFRA: no test and no check failed (a job died in machinery), or the run timed out. RUNNER: every red case ran GREEN
#: in that record (or the record is the inert lane's), and the branch changes no red check's file. MERGE: a red case is
#: not in the branch's population at its head. GENUINE: a red case the gate listed but did not run, or a red check whose
#: file the branch adds or changes. UNCLASSIFIED: the run's results, its failed jobs, a red check's detail or the record
#: could not be read.
INFRA, RUNNER, MERGE, GENUINE, UNCLASSIFIED = "INFRA", "RUNNER", "MERGE", "GENUINE", "UNCLASSIFIED"
RED_CLASSES = (INFRA, RUNNER, MERGE, GENUINE, UNCLASSIFIED)
#: The classes the lane re-queues once with no agent, and files against the pipeline: each is the `infrastructure`
#: bounce cause (CAUSES), so no finisher is woken to name it.
PIPELINE_CLASSES = (INFRA, RUNNER)
#: What the lane did about a red: re-queued it (a PIPELINE_CLASSES red, once per landing), left it to a finisher, or
#: HELD it for the root fix of its cause (kb/Work PB5483: a cause already re-run once is not re-run again before its fix
#: lands; the record carries the cause's key).
HOLD_FOR_FIX = "hold-for-fix"
RED_ACTS = ("requeue", "finisher", HOLD_FOR_FIX)
STAMPS = ("dispatched", "done", "review_clean", "enqueued", "merged")      # in the order a landing passes them
#: THE FIX-CYCLE BAR (kb/Work PB3638: "As an individual developer, I can make a bug fix, compile it
#: to ensure it compiles cleanly, and run various local tests to ensure it's working, all within 10-15 mins"): a simple
#: fix reaches the merge queue within about 30 minutes of its dispatch and merges about 15 minutes later. `summary`
#: prints each stage's median and p90 and marks a span whose median exceeds its budget OVER, which is a defect filed
#: against PB3638. Each stage is (label, from stamp, to stamp); each budget is (label, from, to, minutes).
STAGES = (("dispatch → DONE", "dispatched", "done"), ("DONE → review clean", "done", "review_clean"),
          ("review clean → enqueued", "review_clean", "enqueued"), ("enqueued → merged", "enqueued", "merged"))
BUDGETS = (("dispatch → enqueued", "dispatched", "enqueued", 30), ("enqueued → merged", "enqueued", "merged", 15))
UNMEASURED = "UNMEASURED"
#: The line each cluster commit of a lander's train carries (`Report: <path>`), written by the retired train applier
#: and by the last trains' landers; the commits stay in main's history, so the measurement still reads them.
TRAILER_REPORT = re.compile(r"^Report:[ \t]*(\S[^\r\n]*?)[ \t]*$", re.M)

#: The frozen evidence's figures that the train records cannot give (the lander minutes in gates and in the former
#: direct-push landing plus CI, the CI wall; "push-main + CI" is the frozen evidence's own label). Typed from the frozen evidence file; `self_test` re-reads that file and fails when a
#: figure here is not in its text, so none of them is remembered.
EVIDENCE = {"lander_minutes": 567, "gate_minutes": 233, "gate_pct": 41, "push_ci_minutes": 94, "push_ci_pct": 16.5,
            "clusters_landed": 38, "ci_wall_min": 13}
EVIDENCE_QUOTES = ("567 lander minutes, of which 233 (41 %) inside Windows/WSL gate runs and 94\n(16.5 %) inside "
                   "push-main + CI", "13 minutes on 20 runners", "38 clusters on main")

Gh = Callable[[list[str]], tuple[int, str, str]]
Say = Callable[[str], None]
Git = Callable[..., subprocess.CompletedProcess]   # git's arguments -> the finished process, unchecked: the door's shape


def iso_time(text: str) -> dt.datetime:
    t = dt.datetime.fromisoformat(str(text).strip().replace("Z", "+00:00"))
    if t.tzinfo is None:
        raise ValueError(f"{text!r} has no UTC offset (write e.g. 2026-10-12T09:15:00-07:00)")
    return t


def now_iso() -> str:
    return dt.datetime.now().astimezone().isoformat(timespec="seconds")


# ── the record file ──────────────────────────────────────────────────────────────────────────────────────────────

def read_all(path: pathlib.Path) -> list[dict]:
    if not path.exists():
        return []
    out = []
    for n, line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
        if line.strip():
            try:
                out.append(json.loads(line))
            except ValueError as e:
                raise ValueError(f"{path}:{n} is not JSON ({e})") from None
    return out


def _write_all(path: pathlib.Path, recs: list[dict]) -> None:
    tmp = path.with_name(f"{path.name}.{os.getpid()}.tmp")
    with open(tmp, "w", encoding="utf-8", newline="\n") as f:       # LF everywhere
        f.write("".join(json.dumps(r, sort_keys=True) + "\n" for r in recs))
    os.replace(tmp, path)


def validate(rec: dict) -> dict:
    """One landing record, checked as a whole: its stamps in the order a landing passes them, its counts consistent."""
    if not isinstance(rec.get("pr"), int) or rec["pr"] < 1:
        raise ValueError(f"--pr {rec.get('pr')!r} is not a pull-request number")
    if not rec.get("branch"):
        raise ValueError(f"pull request {rec['pr']} has no --branch (the first record of a landing names it)")
    if rec["changes"] < 1:
        raise ValueError(f"--changes {rec['changes']} must be at least 1")
    each = [iso_time(t) for t in rec["done_each"]]
    if rec.get("enqueued") and any(t > iso_time(rec["enqueued"]) for t in each):
        raise ValueError(f"pull request {rec['pr']}: a change finished after it was enqueued ({rec['done_each']})")
    stamps = [(k, iso_time(rec[k])) for k in STAMPS if rec.get(k)]
    for (ka, ta), (kb, tb) in zip(stamps, stamps[1:]):
        if tb < ta:
            raise ValueError(f"pull request {rec['pr']}: {kb} {rec[kb]} is before {ka} {rec[ka]} "
                             f"(a landing passes {' → '.join(STAMPS)})")
    for k in ("bounces", "pre_queue_reds", "local_gate_runs", "landing_gate_runs"):
        if rec.get(k) is not None and rec[k] < 0:
            raise ValueError(f"--{k.replace('_', '-')} {rec[k]} is negative")
    for k in ("ci_wall_s", "local_gate_s"):
        if rec.get(k) is not None and rec[k] < 0:
            raise ValueError(f"--{k.replace('_', '-')} {rec[k]} is negative")
    bad = [c for c in rec["bounce_causes"] if c not in CAUSES]
    if bad:
        raise ValueError(f"bounce cause {bad} is not one of {', '.join(CAUSES)}")
    if rec["bounce_causes"] and rec.get("bounces") is None:
        raise ValueError("--bounce-causes without --bounces: say how many bounces the causes name")
    if rec.get("bounces") is not None and len(rec["bounce_causes"]) > rec["bounces"]:
        raise ValueError(f"{len(rec['bounce_causes'])} bounce cause(s) name more than the {rec['bounces']} bounce(s)")
    for s in rec["stalls"]:
        if not isinstance(s, dict) or not isinstance(s.get("read"), int) or s["read"] < 1 \
                or s.get("cause") not in STALL_CAUSES or s.get("act") not in STALL_ACTS or not s.get("at"):
            raise ValueError(f"stall {s!r} is not {{read >= 1, cause in {STALL_CAUSES}, act in {STALL_ACTS}, at}}")
        iso_time(s["at"])
    for red in rec["reds"]:
        if not isinstance(red, dict) or not isinstance(red.get("run"), int) or red["run"] < 0 \
                or red.get("class") not in RED_CLASSES or red.get("act") not in RED_ACTS or not red.get("at"):
            raise ValueError(f"red {red!r} is not {{run >= 0, class in {RED_CLASSES}, act in {RED_ACTS}, at}}")
        if not isinstance(red.get("cases", []), list) or (red["act"] == HOLD_FOR_FIX and not red_causes(red)):
            raise ValueError(f"red {red!r}: cases must be a list, and a {HOLD_FOR_FIX} names its cause")
        iso_time(red["at"])
    for f in rec["fix_first"]:
        if not isinstance(f, dict) or not str(f.get("cause") or "").strip() or not isinstance(f.get("jumped"), bool) \
                or not isinstance(f.get("notes"), list) or not isinstance(f.get("runs"), list) \
                or not (f["notes"] or f["runs"]) or not all(isinstance(r, int) for r in f["runs"]) or not f.get("at"):
            raise ValueError(f"fix-first attempt {f!r} is not {{cause, notes, runs (one of them named), jumped, at}}")
        iso_time(f["at"])
    return rec


def patch_record(existing: dict | None, patch: dict) -> dict:
    """`existing` with every non-None field of `patch` laid over it, validated. The FIRST `enqueued` and `done_each`
    are kept and `dispatched` and `done` only move earlier: a re-enqueue after a bounce is the same landing, still
    waiting (a later dispatch is a finisher's, inside the wait the first one began)."""
    rec = {"schema": SCHEMA, "pr": patch["pr"], "branch": None, "changes": 1, "dispatched": None, "done": None,
           "review_clean": None,
           "enqueued": None, "merged": None, "bounces": None, "bounce_causes": [], "pre_queue_reds": None,
           "done_each": [], "stalls": [], "reds": [], "fix_first": [], "ci_wall_s": None,
           "local_gate_s": None, "local_gate_runs": None, "landing_gate_runs": None, "note": "", **(existing or {})}
    for k, v in patch.items():
        if v is None or (k in ("bounce_causes", "done_each", "stalls", "reds", "fix_first") and not v):
            continue
        if k == "stalls":   # each read is recorded once, whatever patch repeats it: a list that only grows
            have = {s.get("read") for s in rec["stalls"] if isinstance(s, dict)}
            rec["stalls"] = [*rec["stalls"], *(s for s in v if s.get("read") not in have)]
            continue
        if k == "reds":     # each failed merge-group run is classified once: a list that only grows
            have = {red.get("run") for red in rec["reds"] if isinstance(red, dict)}
            rec["reds"] = [*rec["reds"], *(red for red in v if red.get("run") not in have)]
            continue
        if k == "fix_first":   # each attempt once (by its time): a list that only grows
            have = {f.get("at") for f in rec["fix_first"] if isinstance(f, dict)}
            rec["fix_first"] = [*rec["fix_first"], *(f for f in v if f.get("at") not in have)]
            continue
        if k in ("enqueued", "done_each") and rec.get(k):
            continue
        if k in ("dispatched", "done") and rec.get(k) and iso_time(v) >= iso_time(rec[k]):
            continue
        rec[k] = v
    return validate(rec)


def record(path: pathlib.Path, patch: dict) -> dict:
    recs = read_all(path)
    old = next((r for r in recs if r.get("pr") == patch["pr"]), None)
    new = patch_record(old, patch)
    _write_all(path, [*(r for r in recs if r is not old), new])
    return new


def record_stall(path: pathlib.Path, pr: int, branch: str, read: int, cause: str, act: str, ok: bool,
                 at: str | None = None) -> dict:
    """One stalled read of the landing lane's queue watch on pull request `pr`(`stalls` above)."""
    return record(path, {"pr": pr, "branch": branch,
                         "stalls": [{"read": read, "cause": cause, "act": act, "ok": ok, "at": at or now_iso()}]})


def record_red(path: pathlib.Path, pr: int, branch: str, run: int, cls: str, why: str, act: str, ok: bool,
               at: str | None = None, cases: tuple[str, ...] | list[str] = (), cause: str = "") -> dict:
    """One merge-queue red of pull request `pr`, classified by the landing lane (`reds` above):
    the failed run, its class, why, and what the lane did. A PIPELINE_CLASSES red is filed against the pipeline here, as
    the `infrastructure` bounce cause, since no finisher is woken to name it; `complete` re-counts the bounces later.
    `cases`: the red cases, trx cases and red checks (the cause's key when `cause` is not given); `cause`: a kb/Work
    note id (kb/Work PB5483)."""
    old = next((r for r in read_all(path) if r.get("pr") == pr), None) or {}
    red = {"run": run, "class": cls, "why": why, "act": act, "ok": ok, "at": at or now_iso(),
           **({"cases": sorted(cases)} if cases else {}), **({"cause": cause} if cause else {})}
    patch: dict = {"pr": pr, "branch": branch, "reds": [red]}
    if cls in PIPELINE_CLASSES and run not in {red.get("run") for red in old.get("reds") or []}:
        causes = [*(old.get("bounce_causes") or []), "infrastructure"]
        patch.update(bounce_causes=causes, bounces=max(old.get("bounces") or 0, len(causes)))
    return record(path, patch)


# ── trains and groups (kb/Work PB6357) ────────────────────────────────────────────────────────────────────────────

def _upsert(path: pathlib.Path, key: str, rec: dict) -> dict:
    """The record of `path` keyed on `key` with `rec`'s non-None fields laid over it (a list field that only grows is the
    caller's to merge), written whole."""
    recs = measured_params.read(path)
    old = next((r for r in recs if r.get(key) == rec[key]), None)
    new = {**(old or {}), **{k: v for k, v in rec.items() if v is not None}}
    _write_all(path, [*(r for r in recs if r is not old), new])
    return new


def record_train(cdir: pathlib.Path, train: str, *, n_cap: int | None = None, size: int | None = None,
                 fixes: int | None = None, members: list[str] | None = None, outcome: str | None = None,
                 bisect_gates: int | None = None, dropped: list[str] | None = None, tokens: int | None = None,
                 at: str | None = None, own_gates: int | None = None, conflicted: list[str] | None = None) -> dict:
    """One TRAIN of the fix lane (kb/Work PB6357 item 1) in `<coord>/train-runs.jsonl`, an upsert on its id: `build` writes
    it with the N in force (`n_cap`), the members built (`size`), the fixes they carry, the branches dropped and, of those,
    the ones dropped because their merge conflicted (`conflicted`, conflicts_per_100's input); the gate's
    outcome (`green`|`red`), the `bisect_gates` a red cost and the implementers' `tokens` are patched in later. Its `gates`
    are the whole-population gates the train took, `own_gates` (the gate runs its own worktree recorded,
    `train.counted_gates`: a red fixed on the train branch and gated again is a gate too) + bisect_gates,
    `own_gates` 1 when not counted, so `train_summary` states gates per fix."""
    if outcome not in (None, "green", "red"):
        raise ValueError(f"--outcome {outcome!r} is not green or red")
    for k, v in (("size", size), ("fixes", fixes), ("bisect_gates", bisect_gates), ("tokens", tokens),
                 ("own_gates", own_gates)):
        if v is not None and v < 0:
            raise ValueError(f"{k} {v} is negative")
    path = cdir / measured_params.TRAIN_FILE
    old = next((r for r in measured_params.read(path) if r.get("train") == train), {})
    own = own_gates if own_gates is not None else old.get("own_gates", 1)
    gates = own + (bisect_gates if bisect_gates is not None else old.get("bisect_gates", 0))
    if not old and (n_cap is None or size is None or fixes is None):
        raise ValueError(f"train {train}: the first record names n_cap, size and fixes")
    return _upsert(path, "train", {"train": train, "at": at or now_iso(), "n_cap": n_cap, "size": size, "fixes": fixes,
                                   "members": members, "outcome": outcome, "bisect_gates": bisect_gates,
                                   "dropped": dropped, "conflicted": conflicted, "tokens": tokens, "own_gates": own_gates,
                                   "gates": gates if (old or outcome) else None})


def record_group(cdir: pathlib.Path, group: str, notes: int, files: int, tokens: int, cap: int,
                 at: str | None = None) -> dict:
    """One DISPATCHED GROUP that returned (kb/Work PB6357 item 2) in `<coord>/group-fixes.jsonl`, an upsert on its slug: the
    notes it fixed, the files it changed, the implementer's counted tokens and the pack cap in force when it was planned.
    `measured_params.pack_cap` reads tokens per fix by size from these."""
    for k, v in (("notes", notes), ("files", files), ("tokens", tokens), ("cap", cap)):
        if v < 1:
            raise ValueError(f"{k} {v} must be at least 1")
    return _upsert(cdir / measured_params.GROUP_FILE, "group",
                   {"group": group, "at": at or now_iso(), "notes": notes, "files": files, "tokens": tokens, "cap": cap})


def conflicts_per_100(recs: list[dict], trains: list[dict], since: dt.datetime | None = None) -> str:
    """CONFLICTS PER 100 LANDINGS, the line `summary` prints for kb/Work PB6985 (change 2 of the tooling review):
    the partition holds work only on a shared MEMBER, so a conflict two branches make on one file is repaired when they
    meet, by a finisher. Counted: the train members dropped because their merge conflicted (a train record's
    `conflicted`) and the merge-queue bounces attributed to `conflict`, per 100 pull requests landed, over the records
    enqueued (trains built) at or after `since`. The revert trigger: when this rate doubles against its value at
    PB6985's landing, the member-only partition is reverted."""
    if since is not None:
        recs = [r for r in recs if r.get("enqueued") and iso_time(r["enqueued"]) >= since]
        trains = [t for t in trains if t.get("at") and iso_time(t["at"]) >= since]
    landed = sum(1 for r in recs if r.get("merged"))
    bounced = sum((r.get("bounce_causes") or []).count("conflict") for r in recs if r.get("merged"))
    measured = [t for t in trains if t.get("conflicted") is not None]
    dropped = sum(len(t["conflicted"]) for t in measured)
    if not landed:
        return f"conflicts per 100 landings (kb/Work PB6985's revert trigger): {UNMEASURED} (no pull request has landed)"
    return (f"conflicts per 100 landings (kb/Work PB6985's revert trigger: revert if it doubles): "
            f"{100 * (bounced + dropped) / landed:.1f} ({dropped} train member(s) dropped on a merge conflict in "
            f"{len(measured)} train(s) that record it, {bounced} conflict bounce(s), {landed} landing(s))")


def train_summary(cdir: pathlib.Path, rules: dict, limit: int) -> list[str]:
    """The lines `summary` prints for trains and groups: the trains by size (count, red rate, gates per fix), the train size
    N in force and why, and tokens per fix by group size with the pack cap in force and why."""
    trains = measured_params.read(cdir / measured_params.TRAIN_FILE)
    groups = measured_params.read(cdir / measured_params.GROUP_FILE)
    out = [f"trains: {len(trains)} recorded"]
    for size in sorted({t.get("size", 0) for t in trains}):
        at = [t for t in trains if t.get("size", 0) == size and t.get("outcome")]
        if at:
            out.append(f"  size {size}: {len(at)} train(s), {sum(1 for t in at if t['outcome'] == 'red')} red, "
                       f"{measured_params.gates_per_fix(at):.2f} gates per fix, "
                       f"{sum(t.get('bisect_gates', 0) for t in at)} bisect gate(s)")
    n, why = measured_params.train_n(rules["train"], trains)
    out.append(f"train size N in force: {n} ({why})")
    by = measured_params.tokens_per_fix_by_size(groups)
    out.append(f"groups: {len(groups)} recorded; tokens per fix by group size")
    for size in sorted(by):
        out.append(f"  {size} note(s): {len(by[size])} group(s), median {statistics.median(by[size]):.0f} tokens per fix")
    cap, why = measured_params.pack_cap(rules["wave"], groups, limit)
    out.append(f"group pack cap in force: {cap} ({why})")
    return out


# ── the figures ──────────────────────────────────────────────────────────────────────────────────────────────────

# ── the landing driver's steps ──────────────────────────────────────────────────────────────────
#: The landing driver (landing_driver.py) records the start and the end of every step it runs, one JSON line each
#: ({at, step, event: start|end, lane, rc}: `lane` the account lane the step ran for), in
#: `<coord>/landing-driver/steps.jsonl`: the measure of the owner's rule that each
#: step of a path to main starts when the previous one ends (kb/Work PB6579). Its writer and its reader live HERE, beside
#: the landing records, so `summary` prints the waits with the landings (landing_driver imports this; never the reverse).
DRIVER_DIR = "landing-driver"
DRIVER_STEPS = "steps.jsonl"
#: A lane's steps in the driver's cycle, in order (landing_driver.cycle_steps names exactly these): a wait is measured
#: only from one step to the next of ONE lane in ONE cycle; between cycles the driver waits by design (FAST_S, IDLE_S).
DRIVER_STEP_NAMES = ("land", "review")
#: A wait between one step's end and the next step's start above this many minutes is a defect.
GAP_MIN = 1.0


def record_step(cdir: pathlib.Path, name: str, event: str, **fields: object) -> None:
    """Append one driver step record (`event` start or end) to `<coord>/landing-driver/steps.jsonl`."""
    d = cdir / DRIVER_DIR
    d.mkdir(parents=True, exist_ok=True)
    with open_shared_text(d / DRIVER_STEPS) as fh:
        fh.write(json.dumps({"at": now_iso(), "step": name, "event": event, **fields}) + "\n")


def read_steps(cdir: pathlib.Path) -> list[dict]:
    """The driver's step records, oldest first; an unreadable line is skipped (a record caught mid-append)."""
    path = cdir / DRIVER_DIR / DRIVER_STEPS
    out = []
    for line in path.read_text(encoding="utf-8").splitlines() if path.is_file() else []:
        try:
            rec = json.loads(line)
        except ValueError:
            continue
        if isinstance(rec, dict):
            out.append(rec)
    return out


def step_gaps(recs: list[dict], since: dt.datetime | None = None, limit_min: float = GAP_MIN) -> list[str]:
    """Each wait between a step's end and the start of the NEXT step of its lane's cycle above `limit_min`: a DEFECT
    line each. A step of another lane is never the next one (the driver runs each account lane's steps in turn)."""
    lines = []
    for a, b in zip(recs, recs[1:]):
        if a.get("event") != "end" or b.get("event") != "start" or a.get("step") not in DRIVER_STEP_NAMES \
                or b.get("step") not in DRIVER_STEP_NAMES or a.get("lane") != b.get("lane") \
                or DRIVER_STEP_NAMES.index(b["step"]) != DRIVER_STEP_NAMES.index(a["step"]) + 1 \
                or (since and iso_time(a["at"]) < since):
            continue
        minutes = _minutes(a["at"], b["at"])
        if minutes > limit_min:
            lines.append(f"DEFECT: {minutes:.1f} min between the end of {a['step']} ({a['at']}) and the start of {b['step']}"
                         + (f" (lane {a['lane']})" if a.get("lane") else ""))
    return lines


def driver_summary(cdir: pathlib.Path, since: dt.datetime | None = None) -> list[str]:
    """The lines `summary` prints for the landing driver: its steps measured, and each wait above GAP_MIN as a DEFECT."""
    recs = [r for r in read_steps(cdir) if not since or iso_time(str(r.get("at"))) >= since]
    starts = sum(1 for r in recs if r.get("event") == "start")
    if not starts:
        return ["landing driver: no step recorded (UNMEASURED)"]
    gaps = step_gaps(recs)
    return [f"landing driver: {starts} step(s) recorded; {len(gaps)} wait(s) between two steps of a cycle above "
            f"{GAP_MIN:g} min", *gaps]


def percentile(values: list[float], p: float) -> float:
    """Nearest-rank percentile (p in 0..100) of a non-empty list."""
    s = sorted(values)
    return s[max(0, min(len(s) - 1, -(-len(s) * p // 100) - 1))] if p else s[0]


def median(values: list[float]) -> float:
    s = sorted(values)
    m = len(s) // 2
    return s[m] if len(s) % 2 else (s[m - 1] + s[m]) / 2


def _minutes(a: str, b: str) -> float:
    return (iso_time(b) - iso_time(a)).total_seconds() / 60


def _spread(mins: list[float]) -> dict | None:
    """{n, median, p90} of a list of minutes, None when it is empty (UNMEASURED, never 0)."""
    return {"n": len(mins), "median": median(mins), "p90": percentile(mins, 90)} if mins else None


def _dones(rec: dict) -> list[str]:
    """Each change's finish (`done_each`), else the one `done` a hand `record --done` gave, else none."""
    return rec.get("done_each") or ([rec["done"]] if rec.get("done") else [])


def after_figures(recs: list[dict]) -> dict:
    """The after column from the landing records (`merged` ones are the landings)."""
    landed = [r for r in recs if r.get("merged")]
    out: dict = {"records": len(recs), "landings": len(landed), "changes": sum(r["changes"] for r in landed)}
    starts = [iso_time(r.get("done") or r["enqueued"]) for r in landed if r.get("done") or r.get("enqueued")]
    if landed and starts:
        window_h = (max(iso_time(r["merged"]) for r in landed) - min(starts)).total_seconds() / 3600
        out["window_h"] = window_h
        out["per_h"] = out["changes"] / window_h if window_h > 0 else None
    mins = [_minutes(d, r["merged"]) for r in landed for d in _dones(r)]
    out["done_to_main"] = _spread(mins)
    out["no_done"] = sum(1 for r in landed if not _dones(r))
    out["stages"] = {label: _spread([_minutes(r[a], r[b]) for r in landed if r.get(a) and r.get(b)])
                     for label, a, b in STAGES}
    out["budgets"] = {label: (_spread([_minutes(r[a], r[b]) for r in landed if r.get(a) and r.get(b)]), limit)
                      for label, a, b, limit in BUDGETS}
    counted =[r for r in landed if r.get("bounces") is not None]
    causes = {c: sum(r["bounce_causes"].count(c) for r in counted) for c in CAUSES}
    out["bounces"] = {"n": len(counted), "total": sum(r["bounces"] for r in counted), "causes": causes,
                      "unattributed": sum(r["bounces"] - len(r["bounce_causes"]) for r in counted)}
    seen = [r["pre_queue_reds"] for r in landed if r.get("pre_queue_reds") is not None]
    out["pre_queue_reds"] = {"n": len(seen), "total": sum(seen)}
    reads = [s for r in landed for s in r.get("stalls") or []]
    out["stalls"] = {"landings": sum(1 for r in landed if r.get("stalls")), "reads": len(reads),
                     "causes": {c: sum(s["cause"] == c for s in reads) for c in STALL_CAUSES},
                     "alerts": sum(s["act"] == "alert" for s in reads)}
    reds = [red for r in recs for red in r.get("reds") or []]   # every record: a red belongs to the queue, landed or not
    out["reds"] = {"n": len(reds), "classes": {c: sum(red["class"] == c for red in reds) for c in RED_CLASSES},
                   "requeued": sum(red["act"] == "requeue" for red in reds),
                   "held": sum(red["act"] == HOLD_FOR_FIX for red in reds), "by_cause": {}}
    for red in reds:   # PER CAUSE (kb/Work PB5483): how often one cause was re-run, and held, before its fix landed
        for key in red_causes(red) if red["act"] in ("requeue", HOLD_FOR_FIX) else []:
            n = out["reds"]["by_cause"].setdefault(key, {"requeued": 0, "held": 0})
            n["requeued" if red["act"] == "requeue" else "held"] += 1
    attempts = [(r["pr"], f) for r in recs for f in r.get("fix_first") or []]
    named = {run for _, f in attempts for run in f["runs"]}
    fixes = {pr for pr, _ in attempts}
    out["fix_first"] = {"landings": len(fixes), "attempts": len(attempts),
                        "jumped": sum(f["jumped"] for _, f in attempts),
                        "hit_first": len({r["pr"] for r in recs if r["pr"] not in fixes
                                          and any(red.get("run") in named for red in r.get("reds") or [])})}
    ci =[r["ci_wall_s"] / 60 for r in landed if r.get("ci_wall_s") is not None]
    out["ci_wall"] = _spread(ci)
    gate = [r["local_gate_s"] / 60 for r in landed if r.get("local_gate_s") is not None]
    out["local_gate"] = {"n": len(gate), "median": median(gate), "total": sum(gate)} if gate else None
    own = [r["landing_gate_runs"] for r in landed if r.get("landing_gate_runs") is not None]
    out["landing_gates"] = {"n": len(own), "total": sum(own), "ungated": sum(1 for n in own if n == 0)} if own else None
    return out


def red_causes(red: dict) -> list[str]:
    """THE ONE KEY OF A CAUSE (kb/Work PB5483), read by the per-cause figures and the hold alike: each red case
    of one red, a trx case or a red check (probe.check_of), is a cause (the failing test is the cause's identity
    across pull requests); a red with no case is keyed by its named kb/Work note, and a red that names neither (an INFRA
    red: no test and no check failed) has no cause."""
    return list(red.get("cases") or []) or ([str(red["cause"])] if red.get("cause") else [])


#: The releases of a hold (kb/Work PB5483), one JSON object per line in `<coord>/hold-releases.jsonl`:
#: {case, by: one of RELEASED_BY, reason, at}. A FIX-FIRST release is not written here: it is read from the landing
#: records themselves (a merged landing whose `fix_first` names a failed run of the cause).
RELEASES = "hold-releases.jsonl"
FIX_LANDED, NOTE_LANDED, OPERATOR = "fix-first", "note-landed", "operator"
RELEASED_BY = (FIX_LANDED, NOTE_LANDED, OPERATOR)
#: A hold older than this is alerted again (land_lane.hold_alarms), and again every HOLD_ALARM_H after, so no hold sits
#: unseen while its cause's fix is somewhere the lane cannot read.
HOLD_ALARM_H = 12


def record_release(path: pathlib.Path, case: str, by: str, reason: str, at: str | None = None) -> dict:
    """Append one release of the hold on `case` (RELEASES)."""
    if not case.strip() or by not in RELEASED_BY or not reason.strip():
        raise ValueError(f"a release names its case, one of {RELEASED_BY} and a reason (got {case!r}, {by!r}, {reason!r})")
    rel = {"case": case, "by": by, "reason": reason[:300], "at": at or now_iso()}
    iso_time(rel["at"])
    _write_all(path, [*read_all(path), rel])
    return rel


#: THE MOST RED CASES A FLAKE HAS (kb/Work PB5483). A red of at most this many failing cases is keyed per case
#: (a re-queue opens each case as a cause, and the red is held when ANY of its cases is open). A red of more is no flake:
#: many tests that ran GREEN at the branch's gate failing at once is a Linux, Release or runner difference or a broken
#: runner, so it opens no cause, is never held, and the landing lane sends it to a finisher instead of re-running it
#: (land_lane.bounce_step).
FLAKE_CASES = 3
#: The notes attached to a hold after it began, one JSON object per line in `<coord>/hold-notes.jsonl`:
#: {case, note, at}. The landing lane re-resolves a hold with no note on every read (land_lane.open_causes_now), so a
#: note filed AFTER the hold is attached, and its landing then releases the hold.
HOLD_NOTES = "hold-notes.jsonl"


def keyed(red: dict) -> list[str]:
    """The causes one red can open or advance: its cases when it is flake-sized (FLAKE_CASES), else none."""
    causes = red_causes(red)
    return causes if len(causes) <= FLAKE_CASES else []


def record_hold_note(path: pathlib.Path, case: str, note: str, at: str | None = None) -> dict:
    """Attach `note` to the open hold on `case` (HOLD_NOTES)."""
    if not case.strip() or not re.fullmatch(r"(?:PB|R|A)\d+", note or ""):
        raise ValueError(f"a hold's note is a kb/Work id and its case is named (got {case!r}, {note!r})")
    entry = {"case": case, "note": note, "at": at or now_iso()}
    iso_time(entry["at"])
    _write_all(path, [*read_all(path), entry])
    return entry


def open_causes(recs: list[dict], releases: list[dict], names: list[dict] = ()) -> dict[str, dict]:
    """THE CAUSES THE LANDING LANE HAS RE-RUN OR HELD AND NO FIX HAS RELEASED (kb/Work PB5483; land_lane.bounce_step),
    read IN TIME ORDER: each cause with {since: its first re-queue after its last release, requeued,
    held_at: its first hold since then or None, notes: the kb/Work notes its holds name or were attached later (`names`,
    HOLD_NOTES), runs}. A cause is OPENED only by a re-queue of a flake-sized red (`keyed`), one per case: the case
    itself went through the re-run. A held red advances only the open causes among its cases and opens nothing (review
    the tests that merely co-failed with the held one are not held). A release covers only the reds BEFORE it, so a
    red of the same case after a fix is a new cause: one re-queue, then a hold. A release is a recorded one (RELEASES:
    the operator's, or a note the lane read `landed` on origin/main) or a merged landing whose fix-first attempt names a
    failed run of the cause, at its `merged` time."""
    events: list[tuple[dt.datetime, int, object]] = []   # (time, 0 red | 1 release | 2 note, payload)
    run_cases: dict[object, set[str]] = {}
    for r in recs:
        for red in r.get("reds") or []:
            run_cases.setdefault(red.get("run"), set()).update(keyed(red))
            if red.get("act") in ("requeue", HOLD_FOR_FIX) and keyed(red):
                events.append((iso_time(red["at"]), 0, red))
    for r in recs:
        if r.get("merged"):
            for f in r.get("fix_first") or []:
                for case in {c for run in f.get("runs") or [] for c in run_cases.get(run, ())}:
                    events.append((iso_time(r["merged"]), 1, case))
    events += [(iso_time(rel["at"]), 1, rel["case"]) for rel in releases]
    events += [(iso_time(n["at"]), 2, n) for n in names]
    state: dict[str, dict] = {}
    for _at, kind, item in sorted(events, key=lambda e: (e[0], e[1])):   # a red at a release's instant: before it
        if kind == 1:
            state.pop(item, None)
        elif kind == 2:
            if (s := state.get(item["case"])) is not None and item["note"] not in s["notes"]:
                s["notes"].append(item["note"])
        elif item["act"] == "requeue":
            for case in keyed(item):
                s = state.setdefault(case, {"since": item["at"], "requeued": 0, "held_at": None, "notes": [], "runs": []})
                s["requeued"] += 1
                s["runs"].append(item.get("run"))
        else:
            for case in (c for c in keyed(item) if c in state):
                s = state[case]
                s["held_at"] = s["held_at"] or item["at"]
                s["runs"].append(item.get("run"))
                if item.get("cause") and item["cause"] not in s["notes"]:
                    s["notes"].append(item["cause"])
    return state


def requeued_unfixed(recs: list[dict], releases: list[dict]) -> frozenset[str]:
    """The causes a red may not be re-run for again: each one `open_causes` holds open."""
    return frozenset(open_causes(recs, releases))


def before_figures(trains: list[dict]) -> dict | None:
    """The before column from the retired train records (batched gating) and the
    frozen evidence. A train's minutes (lander start → push) are a FLOOR for DONE → main: the implementers' wait for a
    lander is not in them."""
    rs = [r for r in trains if r.get("gating") == "batched"]
    if not rs:
        return None
    landed = sum(r["landed"] for r in rs)
    window_h = (max(iso_time(r["pushed"]) for r in rs) - min(iso_time(r["started"]) for r in rs)).total_seconds() / 3600
    if landed < 1 or window_h <= 0:       # a rate needs a landed change over a window above zero
        return None
    per_change = [m for r in rs for m in [_minutes(r["started"], r["pushed"])] * r["landed"]]
    return {"trains": len(rs), "changes": landed, "window_h": window_h, "per_h": landed / window_h,
            "floor": {"median": median(per_change), "p90": percentile(per_change, 90)} if per_change else None,
            "ejected": sum(r["ejected"] for r in rs), "ci_reds": sum(r["ci"] == "red" for r in rs)}


def _cell(v: float | None, fmt: str = "{:.1f}") -> str:
    return UNMEASURED if v is None else fmt.format(v)


def summarize(recs: list[dict], trains: list[dict], since: dt.datetime | None = None) -> list[str]:
    if since is not None:
        recs = [r for r in recs if r.get("enqueued") and iso_time(r["enqueued"]) >= since]
    a, b = after_figures(recs), before_figures(trains)
    rows: list[tuple[str, str, str]] = []
    rows.append(("changes landed per hour",
                 (f"{a['per_h']:.2f} ({a['changes']} change(s), {a['landings']} pull request(s), {a['window_h']:.1f} h)"
                  if a.get("per_h") else (f"{UNMEASURED} (" + (f"{a['landings']} landing(s); a rate needs a window above zero"
                                                              if a["landings"] else "no pull request has landed yet") + ")")),
                 f"{b['per_h']:.2f} ({b['changes']} changes, {b['trains']} trains, {b['window_h']:.1f} h)" if b else UNMEASURED))
    d = a["done_to_main"]
    rows.append(("minutes DONE → on main per change, median / p90",
                 (f"{d['median']:.0f} / {d['p90']:.0f} ({d['n']} change(s))" if d else UNMEASURED)
                 + (f"; {a['no_done']} landing(s) with no DONE time" if a["no_done"] else ""),
                 (f"{b['floor']['median']:.0f} / {b['floor']['p90']:.0f} per landed change (lander start → push: a floor)"
                  if b and b["floor"] else UNMEASURED)))
    # THE STAGES OF THE OWNER'S FIX-CYCLE BAR (kb/Work PB3638): each stage's median / p90, then each budgeted span with
    # its budget and OVER when its median exceeds it. A train had no dispatch, review or queue stamps of this shape.
    for label, s in a["stages"].items():
        rows.append((f"minutes {label}, median / p90",
                     f"{s['median']:.0f} / {s['p90']:.0f} ({s['n']} landing(s))" if s else UNMEASURED,
                     f"{UNMEASURED} (a train recorded no such stamps)"))
    for label, (s, limit) in a["budgets"].items():
        rows.append((f"minutes {label} against the owner's {limit}-minute bar",
                     (f"median {s['median']:.0f}, p90 {s['p90']:.0f} ({s['n']} landing(s)): "
                      + ("OVER the bar (a defect against kb/Work PB3638)" if s["median"] > limit else "within the bar"))
                     if s else UNMEASURED,
                     f"{UNMEASURED} (a train recorded no such stamps)"))
    bo = a["bounces"]
    causes = ", ".join(f"{c} {n}" for c, n in bo["causes"].items() if n)
    rows.append(("bounces per landing",
                 (f"{bo['total'] / bo['n']:.2f} ({bo['total']} in {bo['n']} landing(s)"
                  + (f"; {causes}" if causes else "") + (f"; {bo['unattributed']} UNATTRIBUTED" if bo["unattributed"] else "")
                  + ")") if bo["n"] else UNMEASURED,
                 f"{b['ejected'] / b['changes']:.2f} ejected to a finisher per landed change; {b['ci_reds']} CI red(s); "
                 "causes UNMEASURED" if b else UNMEASURED))
    pq = a["pre_queue_reds"]
    rows.append(("pull-request reds before the queue per landing",
                 (f"{pq['total'] / pq['n']:.2f} ({pq['total']} in {pq['n']} landing(s))" if pq["n"] else UNMEASURED)
                 + (f"; {a['landings'] - pq['n']} landing(s) UNMEASURED" if pq["n"] and a["landings"] > pq["n"] else ""),
                 f"{UNMEASURED} (a train opened no pull request)"))
    st = a["stalls"]
    stall_causes = ", ".join(f"{c} {n}" for c, n in st["causes"].items() if n)
    rows.append(("queue stalls (handed to the queue, not in it past the grace)",
                 (f"{st['landings']} of {a['landings']} landing(s), {st['reads']} stalled read(s)"
                  + (f": {stall_causes}" if stall_causes else "") + (f"; {st['alerts']} alert(s)" if st["alerts"] else ""))
                 if a["landings"] else UNMEASURED,
                 f"{UNMEASURED} (a train opened no pull request)"))
    rd = a["reds"]
    red_classes = ", ".join(f"{c} {n}" for c, n in rd["classes"].items() if n)
    rows.append(("merge-queue reds by class (PB4271)",
                 f"{rd['n']} red(s): {red_classes}; {rd['requeued']} re-queued by the landing lane"
                 + (f", {rd['held']} held for their fix" if rd["held"] else "")
                 + "".join(f"; cause {k}: re-queued {v['requeued']}, held {v['held']}"
                           for k, v in sorted(rd["by_cause"].items())) if rd["n"] else
                 f"{UNMEASURED} (the landing lane has classified no red)",
                 f"{UNMEASURED} (no red was classified before kb/Work PB4331)"))
    ci = a["ci_wall"]
    rows.append(("merge-group CI wall, minutes",
                 (f"median {ci['median']:.1f}, p90 {ci['p90']:.1f} ({ci['n']} landing(s))" if ci else UNMEASURED),
                 f"{EVIDENCE['ci_wall_min']} (train 1057's head, evidence); push-main + CI "
                 f"{EVIDENCE['push_ci_minutes'] / EVIDENCE['clusters_landed']:.1f} per landed change "
                 f"({EVIDENCE['push_ci_pct']:g} % of lander minutes)"))
    g = a["local_gate"]
    rows.append(("local gate minutes per landing",
                 (f"median {g['median']:.1f}, total {g['total']:.0f} ({g['n']} landing(s))" if g else UNMEASURED),
                 f"{EVIDENCE['gate_minutes'] / EVIDENCE['clusters_landed']:.1f} in the landers' gates per landed change "
                 f"({EVIDENCE['gate_pct']} % of {EVIDENCE['lander_minutes']} lander minutes)"))
    ff = a["fix_first"]
    rows.append(("fix-first landings (kb/Work PB5483)",
                 f"{ff['landings']} landing(s), {ff['attempts']} attempt(s), {ff['jumped']} jumped to the queue's front; "
                 f"{ff['hit_first']} other landing(s) hit their named runs first" if ff["attempts"] else
                 f"{UNMEASURED} (no landing jumped the queue)",
                 f"{UNMEASURED} (no landing could jump before kb/Work PB5483)"))
    lg = a["landing_gates"]
    rows.append(("gates the landing ran itself, per landing (PB3612)",
                 (f"{lg['total'] / lg['n']:.2f} ({lg['total']} in {lg['n']} landing(s); {lg['ungated']} ran none)"
                  + (f"; {a['landings'] - lg['n']} landing(s) UNMEASURED" if a["landings"] > lg["n"] else ""))
                 if lg else UNMEASURED,
                 "1 or more: the whole-leg gate on both hosts at every landing, again whenever main moved while it waited "
                 "(PB3140: 3 runs, 4,615 s)"))
    w = max(len(r[0]) for r in rows)
    return [f"{'':<{w}}  AFTER (merge queue, this file)  |  BEFORE (retired trains, 2026-10-10 evidence)"] + \
           [f"{k:<{w}}  {x}  |  {y}" for k, x, y in rows]


def before_path(coord_dir: pathlib.Path | None = None) -> pathlib.Path:
    """The frozen copy once `freeze` has run (tracked, so every machine sees it), else the coordination directory's."""
    return FROZEN_TRAINS if FROZEN_TRAINS.exists() else (coord_dir or coord.coord_path()) / RETIRED_TRAINS


# ── observation: what enqueue.py can see, and what `complete` reads from GitHub ──────────────────────────────────

def _report_header(p: pathlib.Path) -> str:
    """A report's header: its lines above the first `## ` heading (the same header plan_wave and the review stamp read)."""
    head = []
    for i, line in enumerate(p.read_text(encoding="utf-8", errors="replace").splitlines()):
        if i > 0 and line.startswith("## "):
            break
        head.append(line)
    return "\n".join(head)


def _names_branch(header: str, branch: str) -> bool:
    """The header names `branch` on a line that says `branch` (exactly that name, not a longer one containing it)."""
    pat = re.compile(r"(?<![\w/.\-])" + re.escape(branch) + r"(?![\w/.\-])")
    return any("branch" in ln.lower() and pat.search(ln) for ln in header.splitlines())


def git_runner(cwd: pathlib.Path) -> Git:
    """The `git` seam's real value in `cwd`: the door bound to the landing worktree, unchecked (DESIGN-pipeline.md 5.7)."""
    return functools.partial(git.run, cwd=cwd, check=False)


def done_times(branch: str, reports_dir: pathlib.Path, not_after: str, git: Git,
               upstream: str = "refs/remotes/origin/main") -> list[str]:
    """When each change this landing carries was FINISHED: one ISO time per change, earliest first ([] when none is
    known). The time is git's, never a file's: the committer time of the HEAD commit a DONE implementer report names
    (the implementer's last commit, minutes before its report). A report file's time is NOT used, because the branch
    review rewrites the report it stamps (review_findings.py stamp, kb/Work PB3027) and a finisher's re-review re-stamps
    its own, so a file time is the LAST rewrite, never the finish.

    The changes are found from two seeds, each a DONE report (reports.parse_report: its status, lead note and HEAD):
      - a report whose header names `branch` (the implementer's own branch, queued as it is);
      - a report a commit in `upstream..HEAD` names on its `Report:` line: each cluster commit of a lander's train
        carries one (the retired train applier wrote it), and no implementer report names that train's branch.
    A change is one LEAD note: its time is the earliest of every DONE report with that lead whose HEAD is an ancestor
    of the seed's HEAD — so a review finisher's branch, which merged its predecessor's (kb/Work PB3027, I10), keeps the
    first implementer's finish, and the review and finisher wait is inside DONE → on main. (A branch REBASED onto main
    rewrites its predecessor's commits; the chain then ends at the finisher's own report.) A report whose HEAD commit
    is after `not_after` (the queue) is no DONE of this landing, and a lander's report (status LANDED) is no seed.
    A report whose HEAD is already on `upstream` is a change that LANDED before this one: it is neither a seed nor in
    a chain. The merge queue merges with method MERGE (ruleset-main.json),
    so every landed branch head is an ancestor of main and of every branch cut after it; without this a later landing
    under a reused lead note (a lead note that lands in several records or phases) would take the FIRST
    landing's finish as its DONE. It reads the commit itself on `upstream` (subject.contains), never the one rule of
    nothing to land the branch survey reads (subject.nothing_to_land, which reads a head whose work main received as
    other commits as landed too): such a head stays in its chain here until its LANDED event carries the landing."""
    import reports  # noqa: PLC0415  (THE report reader: status, lead and HEAD are parsed in one place)
    from pipeline import lane_import, subject  # noqa: PLC0415  (scripts/pipeline/: the fold's reading of a report, ancestry)
    reps = [r for r in reports.load_reports(reports_dir) if lane_import.finished(r) and r.head]
    if not reps:
        return []
    log = git("log", "--format=%B", f"{upstream}..HEAD")
    named = {pathlib.PureWindowsPath(m.group(1).strip()).name
             for m in TRAILER_REPORT.finditer(log.stdout if log.returncode == 0 else "")}
    seeds = [r for r in reps if r.path.name in named or _names_branch(_report_header(r.path), branch)]
    limit = iso_time(not_after)
    times: dict[str, str | None] = {}

    def finished(sha: str) -> str | None:
        if sha not in times:
            shown = git("show", "-s", "--format=%cI", sha)
            t = shown.stdout.strip() if shown.returncode == 0 and shown.stdout.strip() else None
            times[sha] = t if t and iso_time(t) <= limit else None
        return times[sha]

    landed: dict[str, bool] = {}

    def unlanded(r: reports.Report) -> bool:
        if r.head not in landed:
            landed[r.head] = subject.contains(upstream, r.head, git)
        return not landed[r.head]

    per_lead: dict[str, dt.datetime] = {}
    for s in filter(unlanded, seeds):
        chain = [r for r in reps
                 if r.lead == s.lead and (r is s or subject.contains(s.head, r.head, git)) and unlanded(r)]
        found = [iso_time(t) for r in chain if (t := finished(r.head))]
        if found:
            per_lead[s.lead] = min([*found, *([per_lead[s.lead]] if s.lead in per_lead else [])])
    return [t.isoformat() for t in sorted(per_lead.values())]


def local_gate(worktree: pathlib.Path) -> tuple[float, int] | None:
    """(seconds, runs) over every gate the worktree ran: the sum of `timings.wall_s` in its verdict.json files."""
    secs, runs = 0.0, 0
    for p in (worktree / "TestResults" / "build-local").glob("*/verdict.json"):
        try:
            secs += float(json.loads(p.read_text(encoding="utf-8"))["timings"]["wall_s"])
            runs += 1
        except (OSError, ValueError, KeyError, TypeError):
            continue
    return (secs, runs) if runs else None


def stage_times(branch: str, reports_dir: pathlib.Path, coord_dir: pathlib.Path, done: str | None,
                enqueued: str, existing: dict | None = None) -> dict:
    """The two stamps no tool records as it happens, read back when the pull request is queued (kb/Work PB3638: the
    owner's fix-cycle bar is measured per stage, and `review_clean` had been recorded for 0 of 540 landings):
      dispatched    the dispatch ledger's time (`at`, dispatch_ledger.record_dispatch) of the EARLIEST dispatch still
                    recorded for a lead note that this branch's finished reports answer: a SPLIT predecessor's dispatch
                    counts, so a finisher's wait is inside dispatch → DONE. The ledger drops an entry once its notes are
                    terminal, so an earlier landing of a reused lead note is never read.
      review_clean  the `at` of the CLEAN verdict the newest report naming the branch is stamped with: the findings
                    file's verdict record with that reviewer and head (review_findings.findings_files; a torn file is
                    skipped, review_findings.load refuses it).
    A stamp that would break the order a landing passes (review_clean before `done` or after `enqueued`, dispatched
    after any later stamp) is None: a missing observation, never a guessed one, and never a record `validate` refuses
    (enqueue.py would then write no record at all).
    `existing` is the pull request's record from an earlier enqueue, when there is one: the stamps are bounded by what
    the record WILL hold once `patch_record` has laid this call over it (the FIRST `enqueued`, the earliest `done`, the
    `review_clean` and `dispatched` it already carries), not by this call's times alone. A re-enqueue after a bounce and
    a re-review is the same landing, still waiting: its second CLEAN verdict follows the first enqueue and stays out of
    the record, where it would make `enqueued` precede `review_clean`."""
    import reports  # noqa: PLC0415  (THE report reader, and the slug of a dispatch-ledger group)
    old = existing or {}
    enqueued = old.get("enqueued") or enqueued
    done = min((x for x in (done, old.get("done")) if x), key=iso_time, default=None)
    import review_findings  # noqa: PLC0415  (THE findings-file reader)
    reps = reports.load_reports(reports_dir)
    from pipeline import lane_import  # noqa: PLC0415  (scripts/pipeline/: the fold's reading of a report)
    mine = [r for r in reps if r.branch == branch and lane_import.finished(r)]
    leads = {r.lead for r in mine}
    slugs = {r.slug.lower() for r in reps if r.lead in leads}
    ats = [g["at"] for g in coord.ledger_groups(coord_dir)
           if reports.ledger_slug(g) in slugs and isinstance(g.get("at"), (int, float))]
    dispatched = dt.datetime.fromtimestamp(min(ats)).astimezone().isoformat(timespec="seconds") if ats else None
    clean = None
    stamp = next((r.review for r in reversed(mine) if r.review and r.review.verdict == "CLEAN"), None)
    if stamp:
        for f in review_findings.findings_files(coord_dir / "scratch"):
            try:
                recs = review_findings.load(f)
            except (review_findings.RecordError, OSError, ValueError):
                continue
            hits = [v["at"] for v in recs if v.get("kind") == "verdict" and v.get("verdict") == "CLEAN"
                    and v.get("reviewer") == stamp.reviewer and str(v.get("head", "")).startswith(stamp.sha)]
            if hits:
                clean = max(hits)
                break
    if clean and ((done and iso_time(clean) < iso_time(done)) or iso_time(clean) > iso_time(enqueued)):
        clean = None
    if dispatched and iso_time(dispatched) > min(iso_time(x) for x in (done, clean or old.get("review_clean"), enqueued) if x):
        dispatched = None
    return {"dispatched": dispatched, "review_clean": clean}


def record_enqueued(path: pathlib.Path, worktree: pathlib.Path, branch: str, pr: int, reports_dir: pathlib.Path,
                    changes: int | None = None, enqueued: str | None = None, git: Git | None = None,
                    landing_gates: int | None = None, fix_first: dict | None = None) -> dict:
    """What `enqueue.py queue` can record the moment a pull request is queued: the branch, the enqueue time, each
    carried change's finish (`done_times`, run in the landing worktree), the dispatch and review-clean times
    (`stage_times`, from the coordination directory that holds `path`) and the local gate seconds from the worktree's
    verdict.json files. `changes` defaults to the changes found (one per lead note), else 1. A pull request already
    recorded is judged against its FIRST enqueue, by `done_times` and `stage_times` alike, so the re-enqueue's update
    is never one `validate` refuses."""
    at = enqueued or now_iso()
    g = local_gate(worktree)
    old = next((r for r in read_all(path) if r.get("pr") == pr), None)    # an earlier enqueue of this pull request
    # a re-enqueue after a bounce is the same landing, still waiting since its FIRST enqueue (`patch_record` keeps it):
    # a change finished after that time is no DONE of this landing, so it is not written
    each = done_times(branch, reports_dir, (old or {}).get("enqueued") or at, git or git_runner(worktree))
    stages = stage_times(branch, reports_dir, path.parent, each[0] if each else None, at, old)
    return record(path, {"pr": pr, "branch": branch, "changes": changes or len(each) or None, "enqueued": at,
                         "done": each[0] if each else None, "done_each": each, **stages,
                         "local_gate_s": round(g[0], 1) if g else None, "local_gate_runs": g[1] if g else None,
                         "landing_gate_runs": landing_gates, "fix_first": [fix_first] if fix_first else []})


def complete(path: pathlib.Path, gh: Gh, only: int | None = None, say: Say = print) -> int:
    """Complete every record with no `merged` time (or the one pull request `only`) from GitHub: `mergedAt`, the count
    of failed merge-group runs of the pull request (bounces), the count of its own failed `pull_request` runs on its head
    branch (pre_queue_reds) and the successful merge-group run's wall (CI wall). Returns 0 when every
    record asked about was read, 2 when GitHub could not be asked."""
    recs = [r for r in read_all(path) if (only is None and not r.get("merged")) or r["pr"] == only]
    if only is not None and not recs:
        say(f"landing-measure: no record for pull request {only}")
        return 2
    if not recs:
        say("landing-measure: every recorded pull request is already complete")
        return 0
    rc, out, err = gh(["run", "list", "--workflow", WORKFLOW, "--event", "merge_group", "--limit", "200",
                       "--json", "headBranch,conclusion,startedAt,updatedAt"])
    if rc != 0:
        say(f"⛔ landing-measure: gh run list failed (exit {rc}): {(out + err).strip()} — nothing completed")
        return 2
    runs = json.loads(out or "[]")
    bad = 0
    for r in recs:
        rc, out, err = gh(["pr", "view", str(r["pr"]), "--json", "state,mergedAt"])
        if rc != 0:
            say(f"⛔ landing-measure: gh pr view {r['pr']} failed (exit {rc}): {(out + err).strip()}")
            bad += 1
            continue
        pr = json.loads(out)
        if not pr.get("mergedAt"):
            say(f"landing-measure: PR #{r['pr']} is {pr.get('state', '?')} and not merged — left open")
            continue
        # The pull request's own runs (the cheap jobs, before the queue): a red there never reaches a merge group, so
        # `bounces` cannot count it. Every pull request has at least one such run, so none at all is
        # an observation missed (an expired or truncated listing), recorded as null, never as 0.
        rc, out, err = gh(["run", "list", "--workflow", WORKFLOW, "--event", "pull_request", "--branch", r["branch"],
                           "--limit", "100", "--json", "conclusion"])
        if rc != 0:
            say(f"⛔ landing-measure: gh run list --event pull_request --branch {r['branch']} failed (exit {rc}): "
                f"{(out + err).strip()}")
            bad += 1
            continue
        own = json.loads(out or "[]")
        mine = [x for x in runs if re.search(rf"/pr-{r['pr']}-", x.get("headBranch") or "")]
        ok = [x for x in mine if x.get("conclusion") == "success"]
        patch: dict = {"pr": r["pr"], "merged": pr["mergedAt"],
                       "bounces": sum(x.get("conclusion") in ("failure", "timed_out") for x in mine)}
        if own:
            patch["pre_queue_reds"] = sum(x.get("conclusion") in ("failure", "timed_out") for x in own)
        else:
            say(f"⚠ landing-measure: PR #{r['pr']}: no pull_request run of {WORKFLOW} on branch {r['branch']} — "
                "pre-queue reds UNMEASURED")
        if ok:
            x = max(ok, key=lambda y: y["updatedAt"])
            patch["ci_wall_s"] = round((iso_time(x["updatedAt"]) - iso_time(x["startedAt"])).total_seconds(), 1)
        else:
            say(f"⚠ landing-measure: PR #{r['pr']} merged but no successful merge-group run of {WORKFLOW} names it — "
                "bounces and CI wall recorded as observed, the CI wall UNMEASURED")
        try:
            new = record(path, patch)
        except ValueError as e:
            say(f"⛔ landing-measure: PR #{r['pr']}: {e}")
            bad += 1
            continue
        say(f"landing-measure: completed PR #{new['pr']}: merged {new['merged']}, {new['bounces']} bounce(s), "
            f"{_cell(new['pre_queue_reds'], '{}')} pre-queue red(s), CI wall {_cell(new['ci_wall_s'] and new['ci_wall_s'] / 60)} min")
    return 2 if bad else 0


def freeze(coord_dir: pathlib.Path, say: Say = print, today: str | None = None, frozen: pathlib.Path = FROZEN_TRAINS,
           first_after: pathlib.Path = FIRST_AFTER) -> int:
    """Copy the retired train file and the first after-summary under the evidence directory. Refused until a pull
    request has landed (the first after-summary needs a landing), when the first after-summary already exists, and when
    a frozen copy already differs: frozen evidence is written once and never edited."""
    src = coord_dir / RETIRED_TRAINS
    recs = read_all(coord_dir / FILE)
    if not any(r.get("merged") for r in recs):
        say("⛔ freeze: no pull request has landed yet — the first after-summary needs one")
        return 2
    if first_after.exists():
        say(f"⛔ freeze: {first_after} exists — the first after-summary is written once and never edited")
        return 2
    if not src.exists() and not frozen.exists():
        say(f"⛔ freeze: {src} does not exist and nothing is frozen")
        return 2
    if src.exists():
        data = src.read_bytes().replace(b"\r\n", b"\n")
        if frozen.exists() and frozen.read_bytes() != data:
            say(f"⛔ freeze: {frozen} exists and differs from {src}; the evidence is never edited")
            return 2
        frozen.write_bytes(data)
    lines = summarize(recs, read_all(frozen))
    first_after.write_text(
        f"# The first after-summary ({today or dt.date.today().isoformat()})\n\n> FROZEN EVIDENCE: written by "
        "`landing_measure.py freeze`, never edited.\n\n```\n" + "\n".join(lines) + "\n```\n",
        encoding="utf-8", newline="\n")
    say(f"landing-measure: froze {frozen.name} and {first_after.name} under {frozen.parent}")
    return 0


# ── command line ─────────────────────────────────────────────────────────────────────────────────────────────────

def parser() -> argparse.ArgumentParser:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--self-test", action="store_true", help="prove the record, the figures and the completion")
    ap.add_argument("--coord", help=f"the coordination directory (default: ${coord.ENV}, else {coord.DEFAULT})")
    sub = ap.add_subparsers(dest="action")
    r = sub.add_parser("record", help="set fields of one pull request's landing record (a patch)")
    r.add_argument("--pr", type=int, required=True)
    r.add_argument("--branch", help="the branch the pull request lands (required on a landing's first record)")
    r.add_argument("--changes", type=int, help="changes the pull request lands (default 1; a lander's train is several)")
    for k in STAMPS:
        r.add_argument("--" + k.replace("_", "-"), help=f"ISO time with offset: {k.replace('_', ' ')}")
    r.add_argument("--bounces", type=int)
    r.add_argument("--bounce-causes", help=f"comma-separated, one per bounce, of: {', '.join(CAUSES)}")
    r.add_argument("--pre-queue-reds", type=int, help="the pull request's own failed runs before the queue took it")
    r.add_argument("--ci-wall-s", type=float)
    r.add_argument("--local-gate-s", type=float)
    r.add_argument("--local-gate-runs", type=int)
    r.add_argument("--landing-gate-runs", type=int, help="how many of the local gates the landing itself ran")
    r.add_argument("--note")
    c = sub.add_parser("complete", help="read merge time, bounces, pre-queue reds and CI wall from GitHub for unmerged "
                                        "records")
    c.add_argument("--pr", type=int, help="only this pull request (merged ones too)")
    s = sub.add_parser("summary", help="the after column beside the before column")
    s.add_argument("--since", help="only landings enqueued at or after this ISO time")
    s.add_argument("--before", help="the train records to compare against (default: the frozen copy, else the "
                                    "coordination directory's)")
    gp = sub.add_parser("gaps", help="the landing driver's waits between two steps of one cycle above a minute (kb/Work PB6580)")
    gp.add_argument("--since", help="only steps at or after this ISO time")
    t = sub.add_parser("train", help="record one train (kb/Work PB6357): build writes it, the gate's outcome patches it")
    t.add_argument("train")
    t.add_argument("--n-cap", type=int)
    t.add_argument("--size", type=int)
    t.add_argument("--fixes", type=int)
    t.add_argument("--outcome", choices=("green", "red"))
    t.add_argument("--bisect-gates", type=int)
    t.add_argument("--tokens", type=int)
    g = sub.add_parser("group", help="record one returned group's tokens by size (kb/Work PB6357 item 2)")
    g.add_argument("group", help="the group's slug, w<wave><letter>")
    g.add_argument("--notes", type=int, required=True)
    g.add_argument("--files", type=int, required=True)
    g.add_argument("--tokens", type=int, help="the implementer's counted tokens")
    g.add_argument("--transcript", help="or its agent transcript, whose counted tokens are read (r2_cost.transcript_tokens)")
    g.add_argument("--cap", type=int, required=True, help="the pack cap in force when the group was planned")
    sub.add_parser("freeze", help="freeze the retired train records and the first after-summary under the evidence directory")
    return ap


def patch_from_args(a: argparse.Namespace) -> dict:
    p = {"pr": a.pr, "branch": a.branch, "changes": a.changes, "bounces": a.bounces,
         "pre_queue_reds": a.pre_queue_reds, "ci_wall_s": a.ci_wall_s,
         "local_gate_s": a.local_gate_s, "local_gate_runs": a.local_gate_runs,
         "landing_gate_runs": a.landing_gate_runs, "note": a.note,
         "bounce_causes": [c.strip() for c in a.bounce_causes.split(",") if c.strip()] if a.bounce_causes else []}
    for k in STAMPS:
        v = getattr(a, k)
        p[k] = iso_time(v).isoformat() if v else None
    return p


# ── self-test ────────────────────────────────────────────────────────────────────────────────────────────────────
ARMS = ("a record is a patch: later calls fill fields, the first enqueue time stays, and every stamp must follow the last",
        "an inconsistent record is refused: stamps out of order, an unknown cause, causes with no bounces, a bad number",
        "done is each carried change's earliest DONE report by its HEAD commit's time, never a report file's time: a "
        "finisher keeps its predecessor's, a train's changes come from its Report lines, nothing after the queue or "
        "already on main counts",
        "local gate seconds are the sum of every verdict.json in the worktree, and the gates the landing ran itself are "
        "recorded apart (0 or 1; null for a landing that predates the rule, said UNMEASURED, never 0)",
        "complete reads the merge time, counts only failed merge-group runs as bounces and takes the CI wall of the "
        "successful run",
        "summary sets the after column beside the before column, names unattributed bounces and says UNMEASURED for a "
        "figure it never saw",
        "freeze waits for a landing, refuses to rewrite the frozen copy, and the evidence figures are in the evidence file",
        "complete counts the pull request's own failed runs before the queue on its head branch (pre_queue_reds), and a "
        "branch with no pull-request run stays UNMEASURED, never 0",
        "a queue stall is recorded once per read with its cause and what the watch did, never as a bounce (complete "
        "re-reads the bounces and keeps the stalls), a malformed stall is refused, and summary counts the stalls",
        "the dispatch and review-clean stamps are read at enqueue from the dispatch ledger and the CLEAN verdict's "
        "findings record, a stamp out of order stays null, a re-enqueue after a bounce and a re-review is bounded by "
        "the record's first enqueue, for its DONE and its CLEAN alike (its record is never refused, kb/Work PB3710), "
        "and summary prints each stage and "
        "marks a span over the owner's bar",
        "a merge-queue red the landing lane classified is recorded once per run with its class and what the lane did, "
        "an INFRA or RUNNER red is filed against the pipeline as the infrastructure cause, an unknown class is refused, "
        "and summary counts the reds by class (kb/Work PB4271, PB4331)",
        "a held red names its cause, the re-queues and holds are counted PER CAUSE, a cause re-queued once stays "
        "unfixed (the lane holds its next red) until a merged fix-first landing names one of its runs, and each "
        "fix-first attempt is "
        "recorded once with its cause, a jump counted, and the landings its named runs hit first (kb/Work PB5483); an "
        "attempt that names no red, and a hold with no cause, are refused",
        "the landing driver's steps are recorded start and end, a wait between two steps of one cycle above a minute is "
        "a DEFECT line and a wait between cycles is none, and summary prints them or says UNMEASURED (kb/Work PB6580)",
        "conflicts per 100 landings counts the train members dropped on a merge conflict and the conflict bounces of "
        "landed pull requests since the window's start, ignores a train that does not record them, and says UNMEASURED "
        "with no landing (kb/Work PB6985)")


def _self_test(tmp: pathlib.Path) -> list[str]:
    fails: list[str] = []
    (patch_arm, refuse_arm, done_arm, gate_arm, complete_arm, summary_arm, freeze_arm, prequeue_arm,
     stall_arm, stage_arm, red_arm, fix_arm, driver_arm, conflict_arm) = ARMS
    path = tmp / FILE
    z = "2026-10-12T"

    def t(hm: str) -> str:
        return f"{z}{hm}:00-07:00"

    # patch
    record(path, {"pr": 17, "branch": "b17", "enqueued": t("10:00"), "local_gate_s": 300.0, "local_gate_runs": 2})
    record(path, {"pr": 17, "done": t("09:00"), "review_clean": t("09:30"), "enqueued": t("10:30")})
    r = read_all(path)[0]
    if r["enqueued"] != t("10:00") or r["done"] != t("09:00") or r["branch"] != "b17" or r["local_gate_s"] != 300.0:
        fails.append(f"{patch_arm}: {r}")
    record(path, {"pr": 17, "done": t("09:20")})                         # a later DONE never moves it later
    if read_all(path)[0]["done"] != t("09:00"):
        fails.append(f"{patch_arm}: a later done moved the earliest: {read_all(path)[0]}")
    cli = patch_from_args(parser().parse_args(["record", "--pr", "5", "--branch", "b5", "--changes", "3", "--enqueued",
                                               t("10:00"), "--bounces", "2", "--bounce-causes", "conflict, load-timing",
                                               "--pre-queue-reds", "1"]))
    made = patch_record(None, cli)
    if (made["changes"], made["bounces"], made["bounce_causes"], made["branch"], made["pre_queue_reds"]) \
            != (3, 2, ["conflict", "load-timing"], "b5", 1):
        fails.append(f"{patch_arm}: the command line's mapping: {made}")
    # refusals
    for name, p in (("merged before enqueued", {"pr": 17, "merged": t("09:50")}),
                    ("an unknown cause", {"pr": 17, "bounces": 1, "bounce_causes": ["flake"]}),
                    ("causes with no bounces", {"pr": 17, "bounce_causes": ["conflict"]}),
                    ("more causes than bounces", {"pr": 17, "bounces": 1, "bounce_causes": ["conflict", "conflict"]}),
                    ("a negative gate", {"pr": 17, "local_gate_s": -1.0}),
                    ("negative pre-queue reds", {"pr": 17, "pre_queue_reds": -1}),
                    ("no branch on a first record", {"pr": 18, "enqueued": t("10:00")}),
                    ("a time with no offset", {"pr": 17, "merged": "2026-10-12T11:00:00"})):
        try:
            record(path, {k: (iso_time(v).isoformat() if k in STAMPS and v else v) for k, v in p.items()})
            fails.append(f"{refuse_arm}: accepted {name}")
        except ValueError:
            pass
    if len(read_all(path)) != 1 or read_all(path)[0]["bounces"] is not None:
        fails.append(f"{refuse_arm}: a refused patch changed the file: {read_all(path)}")
    # done_times: git's commit time of each DONE report's HEAD, never the file's time
    rd = tmp / "reports"
    rd.mkdir()

    def report(name: str, status: str, branch: str, head: str) -> pathlib.Path:
        p = rd / name
        p.write_text(f"# {name}\n\n**Status:** {status} · **branch:** `{branch}` · **HEAD:** `{head}`\n"
                     f"**Review:** CLEAN r {head}\n\n## Rule\n", encoding="utf-8", newline="\n")
        os.utime(p, (1_900_000_000, 1_900_000_000))        # stamped long after: a file time would be the stamp's
        return p
    report("w1-PB1-report.md", "DONE", "b17", "aaaaaaa1")          # the implementer
    report("w2-PB1-report.md", "DONE", "b17f", "bbbbbbb2")         # its review finisher, which merged b17
    report("w1-PB2-report.md", "DONE", "c2", "ccccccc3")           # another change, brought into a train
    report("w1-PB3-report.md", "SPLIT", "b17", "ddddddd4")         # not finished
    report("w3-PB4-report.md", "DONE", "b17", "eeeeeee5")          # committed after the queue
    report("w1-PB5-report.md", "DONE", "b170", "fffffff6")         # a longer branch name
    report("w0-PB1-report.md", "DONE", "b16", "1111111a")          # PB1's EARLIER landing, merged into main
    report("w0-PB6-report.md", "DONE", "b17", "2222222b")          # a landed change under a reused branch name
    (rd / "t1-lander-report.md").write_text("Status: LANDED\nBranch: b17\nHEAD: aaaaaaa9\n", encoding="utf-8", newline="\n")
    commits = {"aaaaaaa1": t("09:00"), "bbbbbbb2": t("09:50"), "ccccccc3": t("08:00"), "ddddddd4": t("07:00"),
               "eeeeeee5": t("23:00"), "fffffff6": t("06:00"), "aaaaaaa9": t("05:00"), "1111111a": t("01:00"),
               "2222222b": t("02:00")}
    main = "refs/remotes/origin/main"           # the merge queue's MERGE method: a landed head is main's ancestor
    on_main = frozenset({("1111111a", main), ("1111111a", "aaaaaaa1"), ("1111111a", "bbbbbbb2"), ("2222222b", main)})

    def fake_git(log: str = "", ancestry: frozenset = frozenset({("aaaaaaa1", "bbbbbbb2")}) | on_main) -> Git:
        def run(*args: str) -> subprocess.CompletedProcess:
            def done(rc: int, out: str = "") -> subprocess.CompletedProcess:
                return subprocess.CompletedProcess(list(args), rc, out, "")
            if args[0] == "log":
                return done(0, log)
            if args[:2] == ("show", "-s"):
                return done(0, commits[args[-1]] + chr(10)) if args[-1] in commits else done(128)
            if args[:2] == ("merge-base", "--is-ancestor"):
                return done(0 if (args[2], args[3]) in ancestry else 1)
            return done(2)
        return run
    q = t("10:30")
    trailers = chr(10).join(["Cluster A brought in by the train applier", "Notes: PB2",
                             "Report: E:" + chr(92) + "COBOL-coord" + chr(92) + "w1-PB2-report.md", "",
                             "Report: (none named)", "Report: /coord/scratch/reports/w2-PB1-report.md"])
    got = {"own": done_times("b17", rd, q, fake_git()),
           "finisher": done_times("b17f", rd, q, fake_git()),
           "rebased finisher": done_times("b17f", rd, q, fake_git(ancestry=on_main)),
           "train": done_times("lander-x", rd, q, fake_git(trailers)),
           "before every finish": done_times("b17", rd, t("08:30"), fake_git()),
           "no report": done_times("zzz", rd, q, fake_git())}
    want = {"own": [t("09:00")], "finisher": [t("09:00")], "rebased finisher": [t("09:50")],
            "train": [t("08:00"), t("09:00")], "before every finish": [], "no report": []}
    rpath = tmp / "enqueued.jsonl"
    rec = record_enqueued(rpath, tmp / "no-worktree", "lander-x", 40, rd, enqueued=q, git=fake_git(trailers))
    if got != want or (rec["done"], rec["done_each"], rec["changes"]) != (t("08:00"), want["train"], 2):
        fails.append(f"{done_arm}: {got} (want {want}); enqueued record {rec}")
    # the stages (kb/Work PB3638): dispatched from the dispatch ledger, review_clean from the CLEAN verdict's record
    sc = tmp / "stagecoord"
    srd = sc / "scratch" / "reports"
    srd.mkdir(parents=True)
    (srd / "w5a-PB7-report.md").write_text("DONE\n**Status:** DONE · **branch:** `bs` · **HEAD:** `abcdef12`\n"
                                           "**Review:** CLEAN w5a-review-r1 abcdef12\n", encoding="utf-8", newline="\n")
    (srd / "w4b-PB7-report.md").write_text("SPLIT\n**Status:** SPLIT · **branch:** `bp` · **HEAD:** `0123abcd`\n",
                                           encoding="utf-8", newline="\n")
    coord.write_json(sc / coord.DISPATCH_LEDGER, {"groups": [
        {"wave": "5", "letter": "A", "notes": ["PB7"], "files": [], "at": iso_time(t("08:30")).timestamp()},
        {"wave": "4", "letter": "B", "notes": ["PB7"], "files": [], "at": iso_time(t("08:00")).timestamp()},
        {"wave": "9", "letter": "C", "notes": ["PB8"], "files": [], "at": iso_time(t("07:00")).timestamp()}]})
    (sc / "scratch" / "w5").mkdir()
    (sc / "scratch" / "w5" / "review-w5-a.jsonl").write_text("".join(json.dumps(x) + chr(10) for x in (
        {"kind": "start", "round": 1, "branch": "bs", "head": "abcdef12", "reviewer": "w5a-review-r1", "at": t("09:10")},
        {"kind": "verdict", "round": 1, "branch": "bs", "head": "abcdef12", "reviewer": "w5a-review-r1",
         "verdict": "CLEAN", "findings": 0, "blocking": ["critical", "high", "medium"], "leads": [], "at": t("09:20")})),
        encoding="utf-8", newline="\n")
    st = stage_times("bs", srd, sc, t("09:00"), t("09:40"))
    early = stage_times("bs", srd, sc, t("07:30"), t("09:40"))            # a DONE before the dispatch: null
    late = stage_times("bs", srd, sc, t("09:00"), t("09:15"))             # a review after the queue: null
    if (iso_time(st["dispatched"]) != iso_time(t("08:00")) or st["review_clean"] != t("09:20")
            or early["dispatched"] is not None or late["review_clean"] is not None
            or stage_times("zz", srd, sc, None, t("09:40")) != {"dispatched": None, "review_clean": None}):
        fails.append(f"{stage_arm}: {st} / {early} / {late}")
    # enqueued 09:40 (CLEAN 09:20), a bounce, a re-review CLEAN at 10:00, re-enqueued 10:10: the same
    # landing, still waiting since 09:40, so the re-review is out of order against the record and is not written
    commits["abcdef12"] = t("09:00")
    again = sc / "enqueued.jsonl"
    first = record_enqueued(again, tmp / "no-worktree", "bs", 90, srd, enqueued=t("09:40"), git=fake_git())
    with open(sc / "scratch" / "w5" / "review-w5-a.jsonl", "a", encoding="utf-8", newline="\n") as f:
        f.write(json.dumps({"kind": "verdict", "round": 2, "branch": "bs", "head": "abcdef12",
                            "reviewer": "w5a-review-r1", "verdict": "CLEAN", "findings": 0,
                            "blocking": ["critical", "high", "medium"], "leads": [], "at": t("10:00")}) + chr(10))
    try:
        second = record_enqueued(again, tmp / "no-worktree", "bs", 90, srd, enqueued=t("10:10"), git=fake_git())
    except ValueError as e:
        second = {"refused": str(e)}
    if (first["enqueued"], first["review_clean"], first["done"]) != (t("09:40"), t("09:20"), t("09:00")) \
            or (second.get("enqueued"), second.get("review_clean"), second.get("done")) \
            != (t("09:40"), t("09:20"), t("09:00")):
        fails.append(f"{stage_arm}: a re-enqueue after a re-review: first {first}, second {second}")
    # the same for DONE: b170 is first enqueued at 05:00 with no DONE report (its report's HEAD is committed 06:00),
    # bounces, is finished after that enqueue and re-enqueued at 07:00: the finish follows the first enqueue, is no
    # DONE of this landing, and would make `done` follow `enqueued` so the record is refused
    redone = sc / "redone.jsonl"
    d1 = record_enqueued(redone, tmp / "no-worktree", "b170", 93, rd, enqueued=t("05:00"), git=fake_git())
    try:
        d2 = record_enqueued(redone, tmp / "no-worktree", "b170", 93, rd, enqueued=t("07:00"), git=fake_git())
    except ValueError as e:
        d2 = {"refused": str(e)}
    if (d1["done"], d1["done_each"], d2.get("enqueued"), d2.get("done"), d2.get("done_each")) \
            != (None, [], t("05:00"), None, []) \
            or done_times("b170", rd, t("07:00"), fake_git()) != [t("06:00")]:
        fails.append(f"{stage_arm}: a re-enqueue with a DONE after the first enqueue: first {d1}, second {d2}")
    # a re-enqueue that finds the first one's clean stamp missing still bounds the new one by the first enqueue
    # (stage_times alone: the record is the caller's), and an earlier dispatch is never replaced by a later one
    bare = {"pr": 91, "branch": "bs", "enqueued": t("09:40"), "done": t("09:00")}
    if stage_times("bs", srd, sc, t("09:00"), t("10:10"), bare)["review_clean"] is not None \
            or stage_times("bs", srd, sc, t("09:00"), t("10:10"))["review_clean"] != t("10:00"):
        fails.append(f"{stage_arm}: stage_times ignored the record's first enqueue")
    later = patch_record(patch_record(None, {"pr": 92, "branch": "b92", "dispatched": t("08:00")}),
                         {"pr": 92, "dispatched": t("08:30")})
    if later["dispatched"] != t("08:00"):
        fails.append(f"{stage_arm}: a later dispatch replaced the first: {later['dispatched']}")
    srec =[patch_record(None, {"pr": 81, "branch": "b81", "dispatched": t("08:00"), "done": t("08:20"),
                                "review_clean": t("08:40"), "enqueued": t("09:00"), "merged": t("09:10")}),
            patch_record(None, {"pr": 82, "branch": "b82", "enqueued": t("10:00"), "merged": t("10:40")})]
    stext = "\n".join(summarize(srec, []))
    swant = ["20 / 20 (1 landing(s))", "minutes enqueued → merged, median / p90", "25 / 40 (2 landing(s))",
             "median 60, p90 60 (1 landing(s)): OVER the bar", "median 25, p90 40 (2 landing(s)): OVER the bar"]
    if [w for w in swant if w not in stext] or "minutes dispatch → DONE, median / p90" not in stext:
        fails.append(f"{stage_arm}: missing {[w for w in swant if w not in stext]} in" + chr(10) + stext)
    # local gate
    wt = tmp / "wt"
    for i, w in enumerate((100.5, 200.0)):
        d = wt / "TestResults" / "build-local" / f"run{i}"
        d.mkdir(parents=True)
        (d / "verdict.json").write_text(json.dumps({"timings": {"wall_s": w}}), encoding="utf-8", newline="\n")
    bad = wt / "TestResults" / "build-local" / "runbad"
    bad.mkdir()
    (bad / "verdict.json").write_text("{}", encoding="utf-8", newline="\n")
    if local_gate(wt) != (300.5, 2) or local_gate(tmp / "nowhere") is not None:
        fails.append(f"{gate_arm}: {local_gate(wt)}")
    # the gates the LANDING ran itself (kb/Work PB3612): 0 or 1 recorded, null for a landing that predates the rule
    lg_recs = [patch_record(None, {"pr": n, "branch": f"b{n}", "enqueued": t("10:00"), "merged": t("11:00"),
                                   "landing_gate_runs": runs_n}) for n, runs_n in ((71, 0), (72, 1), (73, None))]
    lg_text = "\n".join(summarize(lg_recs, []))
    try:
        patch_record(None, {"pr": 74, "branch": "b74", "landing_gate_runs": -1})
        lg_refused = False
    except ValueError:
        lg_refused = True
    if (after_figures(lg_recs)["landing_gates"] != {"n": 2, "total": 1, "ungated": 1} or not lg_refused
            or "0.50 (1 in 2 landing(s); 1 ran none); 1 landing(s) UNMEASURED" not in lg_text
            or after_figures(lg_recs[2:])["landing_gates"] is not None
            or patch_from_args(parser().parse_args(["record", "--pr", "5", "--landing-gate-runs", "0"]))
            ["landing_gate_runs"] != 0):
        fails.append(f"{gate_arm}: landing gates {after_figures(lg_recs)['landing_gates']} refused={lg_refused}\n{lg_text}")
    # complete
    runs = [{"headBranch": "gh-readonly-queue/main/pr-17-aaa", "conclusion": "failure", "startedAt": t("10:40").replace("-07:00", "Z"),
             "updatedAt": t("11:00").replace("-07:00", "Z")},
            {"headBranch": "gh-readonly-queue/main/pr-17-bbb", "conclusion": "cancelled", "startedAt": "2026-10-12T18:00:00Z",
             "updatedAt": "2026-10-12T18:05:00Z"},
            {"headBranch": "gh-readonly-queue/main/pr-17-ccc", "conclusion": "success", "startedAt": "2026-10-12T18:10:00Z",
             "updatedAt": "2026-10-12T18:25:30Z"},
            {"headBranch": "gh-readonly-queue/main/pr-170-ddd", "conclusion": "failure", "startedAt": "2026-10-12T18:10:00Z",
             "updatedAt": "2026-10-12T18:11:00Z"}]

    # the pull request's own runs, per head branch: two reds before the queue (a failure, a timeout), a green re-run, and
    # a run cancelled because its head moved (superseded, not a red); branch b19 has none at all
    pr_runs = {"b17": [{"conclusion": "failure"}, {"conclusion": "timed_out"}, {"conclusion": "cancelled"},
                       {"conclusion": "success"}]}

    def gh(args: list[str]) -> tuple[int, str, str]:
        if args[:2] == ["run", "list"]:
            if args[args.index("--event") + 1] == "pull_request":
                return 0, json.dumps(pr_runs.get(args[args.index("--branch") + 1], [])), ""
            return 0, json.dumps(runs), ""
        if args[:2] == ["pr", "view"]:
            return 0, json.dumps({"state": "MERGED", "mergedAt": "2026-10-12T18:26:00Z"}), ""
        return 1, "", "unrouted"
    lines: list[str] = []
    rc = complete(path, gh, say=lines.append)
    r = read_all(path)[0]
    if rc != 0 or r["bounces"] != 1 or r["ci_wall_s"] != 930.0 or not r["merged"].startswith("2026-10-12T18:26"):
        fails.append(f"{complete_arm}: rc={rc} {r} {lines}")
    if r["pre_queue_reds"] != 2:
        fails.append(f"{prequeue_arm}: {r['pre_queue_reds']} pre-queue red(s), not 2: {lines}")
    unseen = tmp / "unseen.jsonl"
    record(unseen, {"pr": 19, "branch": "b19", "enqueued": t("10:00")})
    seen_lines: list[str] = []
    rc19 = complete(unseen, gh, say=seen_lines.append)
    if rc19 != 0 or read_all(unseen)[0]["pre_queue_reds"] is not None \
            or not any("pre-queue reds UNMEASURED" in x for x in seen_lines):
        fails.append(f"{prequeue_arm}: an unobserved branch: rc={rc19} {read_all(unseen)[0]} {seen_lines}")
    def gh_down(args: list[str]) -> tuple[int, str, str]:
        if args[:2] == ["run", "list"] and "pull_request" in args:
            return 1, "", "HTTP 502"
        return gh(args)
    down = tmp / "down.jsonl"
    record(down, {"pr": 20, "branch": "b20", "enqueued": t("10:00")})
    if complete(down, gh_down, say=seen_lines.append) != 2 or read_all(down)[0]["merged"] is not None:
        fails.append(f"{prequeue_arm}: a failed pull-request listing completed the record: {read_all(down)[0]}")
    # queue stalls: the landing lane's queue watch, one entry per stalled read, never a bounce
    stalls = tmp / "stalls.jsonl"
    record(stalls, {"pr": 385, "branch": "b385", "enqueued": "2026-10-22T18:44:50Z"})
    record_stall(stalls, 385, "b385", 1, "stuck-check-run", "rerun", True, "2026-10-22T19:00:00Z")
    record_stall(stalls, 385, "b385", 1, "stuck-check-run", "rerun", True, "2026-10-22T19:00:00Z")   # repeated: kept once
    record_stall(stalls, 385, "b385", 2, "not-queued", "requeue", True, "2026-10-22T19:20:00Z")
    refused = []
    for bad_stall in ({"read": 0, "cause": "stuck-check-run", "act": "rerun", "at": "2026-10-22T19:00:00Z"},
                      {"read": 3, "cause": "flake", "act": "rerun", "at": "2026-10-22T19:00:00Z"},
                      {"read": 3, "cause": "closed", "act": "retry", "at": "2026-10-22T19:00:00Z"},
                      {"read": 3, "cause": "closed", "act": "alert", "at": "2026-10-22T19:00:00"}):
        try:
            record(stalls, {"pr": 385, "stalls": [bad_stall]})
            refused.append(False)
        except ValueError:
            refused.append(True)

    def gh_merged(args: list[str]) -> tuple[int, str, str]:
        if args[:2] == ["pr", "view"]:
            return 0, json.dumps({"state": "MERGED", "mergedAt": "2026-10-22T20:06:51Z"}), ""
        if args[:2] == ["run", "list"]:
            return 0, json.dumps([] if "merge_group" in args else [{"conclusion": "success"}]), ""
        return 1, "", "unrouted"
    complete(stalls, gh_merged, say=lambda s: None)
    s385 = read_all(stalls)[0]
    stall_text = "\n".join(summarize(read_all(stalls), []))
    if [(s["read"], s["cause"], s["act"]) for s in s385["stalls"]] != [(1, "stuck-check-run", "rerun"),
                                                                       (2, "not-queued", "requeue")] \
            or s385["bounces"] != 0 or s385["bounce_causes"] or refused != [True] * 4 \
            or "1 of 1 landing(s), 2 stalled read(s): stuck-check-run 1, not-queued 1" not in stall_text:
        fails.append(f"{stall_arm}: {s385} refused={refused}\n{stall_text}")
    # merge-queue reds the landing lane classified: once per run; INFRA and RUNNER are filed as
    # the `infrastructure` cause in the same write, a MERGE red is left to the finisher, who names its cause
    reds = tmp / "reds.jsonl"
    record(reds, {"pr": 893, "branch": "b893", "enqueued": "2026-10-31T10:00:00Z"})
    record_red(reds, 893, "b893", 7001, INFRA, "no test failed", "requeue", True, "2026-10-31T10:20:00Z")
    record_red(reds, 893, "b893", 7001, INFRA, "no test failed", "requeue", True, "2026-10-31T10:20:00Z")   # kept once
    record_red(reds, 893, "b893", 7002, MERGE, "a case main brought", "finisher", True, "2026-10-31T10:40:00Z")
    r893 = read_all(reds)[0]
    try:
        record(reds, {"pr": 893, "reds": [{"run": 7003, "class": "SELECTION", "act": "requeue", "at": "2026-10-31T11:00:00Z"}]})
        red_refused = False
    except ValueError:
        red_refused = True
    red_text = "\n".join(summarize(read_all(reds), []))
    if [(r["run"], r["class"], r["act"]) for r in r893["reds"]] != [(7001, INFRA, "requeue"), (7002, MERGE, "finisher")] \
            or r893["bounce_causes"] != ["infrastructure"] or r893["bounces"] != 1 or not red_refused \
            or "2 red(s): INFRA 1, MERGE 1; 1 re-queued by the landing lane" not in red_text:
        fails.append(f"{red_arm}: {r893} refused={red_refused}\n{red_text}")
    # held reds and fix-first attempts (kb/Work PB5483): pull request 901 meets a flake twice (re-queued, then
    # held), 902 meets it once; the fix, pull request 903, jumps the queue naming the two runs of 901
    held = tmp / "held.jsonl"
    flake = ("Unit.FlakyCase",)
    record_red(held, 901, "b901", 43550577247, RUNNER, "a flake", "requeue", True, "2026-11-13T01:00:00Z", cases=flake)
    record_red(held, 901, "b901", 43553292493, RUNNER, "a flake", HOLD_FOR_FIX, True, "2026-11-13T02:00:00Z",
               cases=flake, cause="PB5478")
    record_red(held, 902, "b902", 43553300000, RUNNER, "a flake", "requeue", True, "2026-11-13T02:10:00Z", cases=flake)
    attempt = {"cause": "PB5478, run 43550577247, run 43553292493", "notes": ["PB5478"],
               "runs": [43550577247, 43553292493], "jumped": True, "detail": "front", "at": "2026-11-13T03:00:00Z"}
    record(held, {"pr": 903, "branch": "b903", "fix_first": [attempt]})
    record(held, {"pr": 903, "fix_first": [attempt]})                        # the same attempt, kept once
    refusals = []
    for bad in ({"pr": 904, "branch": "b904", "fix_first": [{**attempt, "notes": [], "runs": []}]},
                {"pr": 904, "branch": "b904", "reds": [{"run": 1, "class": RUNNER, "act": HOLD_FOR_FIX,
                                                        "at": "2026-11-13T03:00:00Z"}]}):
        try:
            record(held, bad)
            refusals.append(False)
        except ValueError:
            refusals.append(True)
    unfixed_before = requeued_unfixed(read_all(held), [])           # the fix has not merged yet
    ledger_before = open_causes(read_all(held), []).get("Unit.FlakyCase") or {}
    record(held, {"pr": 903, "merged": "2026-11-13T04:00:00Z"})
    unfixed_after = requeued_unfixed(read_all(held), [])
    record_red(held, 905, "b905", 43560000000, RUNNER, "another", "requeue", True, "2026-11-13T05:00:00Z",
               cases=("Unit.Other",))
    # a red of the fixed case AFTER the fix merged is a new cause: open again, its next red held
    record_red(held, 906, "b906", 43570000000, RUNNER, "a new flake", "requeue", True, "2026-11-13T06:00:00Z", cases=flake)
    reopened = requeued_unfixed(read_all(held), [])
    # a cause fixed the ordinary way (no fix-first) is released by a recorded release (the note landed, or
    # the operator), which covers only the reds before it
    rel = tmp / RELEASES
    record_release(rel, "Unit.Other", NOTE_LANDED, "PB9 is landed on origin/main", "2026-11-13T07:00:00Z")
    record_release(rel, "Unit.FlakyCase", OPERATOR, "fixed by PR #1612", "2026-11-13T07:00:00Z")
    released = requeued_unfixed(read_all(held), read_all(rel))
    try:
        record_release(rel, "Unit.X", "whim", "because")
        release_refused = False
    except ValueError:
        release_refused = True
    if unfixed_before != {"Unit.FlakyCase"} or unfixed_after != frozenset() \
            or ledger_before.get("held_at") != "2026-11-13T02:00:00Z" or ledger_before.get("notes") != ["PB5478"] \
            or ledger_before.get("requeued") != 2 or reopened != {"Unit.Other", "Unit.FlakyCase"} \
            or released != frozenset() or not release_refused:
        fails.append(f"{fix_arm}: unfixed {unfixed_before} -> {unfixed_after}, ledger {ledger_before}, reopened "
                     f"{reopened}, released {released}, release refused {release_refused}")
    # ONE key: a red of cases {A, B} and a red of {A} count A twice, never "A, B" apart
    keyed = after_figures([patch_record(None, {"pr": 950, "branch": "b950", "reds": [
        {"run": 1, "class": RUNNER, "act": "requeue", "cases": ["A", "B"], "at": "2026-11-13T01:00:00Z"},
        {"run": 2, "class": RUNNER, "act": HOLD_FOR_FIX, "cases": ["A"], "at": "2026-11-13T02:00:00Z"}]})])
    if keyed["reds"]["by_cause"] != {"A": {"requeued": 1, "held": 1}, "B": {"requeued": 1, "held": 0}}:
        fails.append(f"{fix_arm}: per-cause keys {keyed['reds']['by_cause']}")
    # a held red opens nothing for the tests that merely co-failed; a red too big for a flake opens nothing
    many = [patch_record(None, {"pr": 960, "branch": "b960", "reds": [
        {"run": 11, "class": RUNNER, "act": "requeue", "cases": ["X"], "at": "2026-11-13T01:00:00Z"},
        {"run": 12, "class": RUNNER, "act": HOLD_FOR_FIX, "cases": ["X", "Z0", "Z1"], "cause": "PB7",
         "at": "2026-11-13T02:00:00Z"},
        {"run": 13, "class": RUNNER, "act": "requeue", "cases": [f"W{i}" for i in range(FLAKE_CASES + 1)],
         "at": "2026-11-13T03:00:00Z"}]})]
    co_failed = open_causes(many, [])
    # a note attached after the hold is the hold's note
    attached = open_causes(many, [], [{"case": "X", "note": "PB8", "at": "2026-11-13T04:00:00Z"},
                                      {"case": "Z0", "note": "PB9", "at": "2026-11-13T04:00:00Z"}])
    if set(co_failed) != {"X"} or co_failed["X"]["held_at"] != "2026-11-13T02:00:00Z" or co_failed["X"]["requeued"] != 1 \
            or attached["X"]["notes"] != ["PB7", "PB8"] or set(attached) != {"X"}:
        fails.append(f"{fix_arm}: co-failed {co_failed} attached {attached}")
    held_path_recs = [r for r in read_all(held) if r["pr"] not in (905, 906)]
    _write_all(held, held_path_recs)
    hf = after_figures([r for r in read_all(held) if r["pr"] != 905])
    held_text = "\n".join(summarize(read_all(held), []))
    r903 = next(r for r in read_all(held) if r["pr"] == 903)
    if hf["reds"]["by_cause"] != {"Unit.FlakyCase": {"requeued": 2, "held": 1}} \
            or hf["reds"]["held"] != 1 or len(r903["fix_first"]) != 1 or refusals != [True, True] \
            or hf["fix_first"] != {"landings": 1, "attempts": 1, "jumped": 1, "hit_first": 1} \
            or "1 held for their fix" not in held_text or "cause Unit.FlakyCase: re-queued 2, held 1" not in held_text \
            or "1 jumped to the queue's front; 1 other landing(s) hit their named runs first" not in held_text:
        fails.append(f"{fix_arm}: {hf['reds']} {hf['fix_first']} {r903['fix_first']} refused={refusals}\n{held_text}")
    # summary
    record(path, {"pr": 17, "bounce_causes": ["cluster-defect"], "bounces": 1})
    trains = [{"gating": "batched", "started": "2026-10-10T10:00:00-07:00", "pushed": "2026-10-10T12:00:00-07:00",
               "landed": 4, "ejected": 1, "ci": "green"},
              {"gating": "batched", "started": "2026-10-10T12:00:00-07:00", "pushed": "2026-10-10T14:00:00-07:00",
               "landed": 4, "ejected": 0, "ci": "red"},
              {"gating": "whole", "started": "2026-10-09T10:00:00-07:00", "pushed": "2026-10-09T11:00:00-07:00",
               "landed": 9, "ejected": 0, "ci": "green"}]
    one = summarize(read_all(path), trains)
    text = "\n".join(one)
    want = ["0.41 (1 change(s), 1 pull request(s), 2.4 h)", "2.00 (8 changes, 2 trains, 4.0 h)", "146 / 146 (1 change(s))",
            "0.12 ejected to a finisher per landed change; 1 CI red(s); causes UNMEASURED",
            "1.00 (1 in 1 landing(s); cluster-defect 1)", "2.00 (2 in 1 landing(s))",
            "UNMEASURED (a train opened no pull request)", "median 15.5, p90 15.5 (1 landing(s))",
            "median 5.0, total 5 (1 landing(s))"]
    missing = [w for w in want if w not in text]
    if missing:
        fails.append(f"{summary_arm}: missing {missing} in\n{text}")
    record(path, {"pr": 17, "bounces": 2})
    if "1 UNATTRIBUTED" not in "\n".join(summarize(read_all(path), [])) or "UNMEASURED" not in "\n".join(summarize([], [])):
        fails.append(f"{summary_arm}: unattributed / empty\n" + "\n".join(summarize(read_all(path), [])))
    # freeze + the evidence figures
    quotes_missing = [q for q in EVIDENCE_QUOTES if q not in EVIDENCE_MD.read_text(encoding="utf-8")] \
        if EVIDENCE_MD.exists() else ["(the evidence file is missing)"]
    cd = tmp / "coord-empty"
    cd.mkdir()
    lines = []
    waits = freeze(cd, say=lines.append)
    ev = tmp / "evidence"
    ev.mkdir()
    fz, fa = ev / "frozen.jsonl", ev / "first.md"
    (tmp / RETIRED_TRAINS).write_bytes(json.dumps(trains[0]).encode("utf-8") + bytes([13, 10]))
    first = freeze(tmp, say=lines.append, today="2026-10-12", frozen=fz, first_after=fa)
    written = fa.read_text(encoding="utf-8") if fa.exists() else ""
    again = freeze(tmp, say=lines.append, frozen=fz, first_after=fa)            # the first after-summary exists
    fa.unlink()
    (tmp / RETIRED_TRAINS).write_text("{}" + chr(10), encoding="utf-8", newline="\n")
    differs = freeze(tmp, say=lines.append, frozen=fz, first_after=fa)          # the frozen copy would change
    if not (waits == 2 and first == 0 and again == 2 and differs == 2 and not fa.exists() and not quotes_missing
            and bytes([13]) not in fz.read_bytes() and "AFTER (merge queue" in written):
        fails.append(f"{freeze_arm}: waited={waits} first={first} again={again} differs={differs} missing={quotes_missing} {lines}")

    # the landing driver's steps
    dd = tmp / "driver-coord"
    dd.mkdir()
    unmeasured = driver_summary(dd)
    record_step(dd, "land", "start")
    record_step(dd, "land", "end", rc=0)
    if [(r["step"], r["event"]) for r in read_steps(dd)] != [("land", "start"), ("land", "end")] \
            or read_steps(dd)[1].get("rc") != 0:
        fails.append(f"{driver_arm}: the records written: {read_steps(dd)}")
    steps = [{"at": f"{z}10:00:00+00:00", "step": "land", "event": "end"},
             {"at": f"{z}10:00:20+00:00", "step": "review", "event": "start"},     # 20 s: fine
             {"at": f"{z}10:01:00+00:00", "step": "review", "event": "end"},
             {"at": f"{z}10:06:00+00:00", "step": "land", "event": "start"},       # 5 min between cycles: by design
             {"at": f"{z}10:06:30+00:00", "step": "land", "event": "end"},
             {"at": f"{z}10:09:00+00:00", "step": "review", "event": "start"}]     # 2.5 min inside a cycle: a defect
    got = step_gaps(steps)
    late = step_gaps(steps, since=iso_time(f"{z}10:07:00+00:00"))
    (dd / DRIVER_DIR / DRIVER_STEPS).write_text("".join(json.dumps(r) + "\n" for r in steps) + "{torn", encoding="utf-8",
                                                newline="\n")
    summ = driver_summary(dd)
    if not (len(got) == 1 and "2.5 min between the end of land" in got[0] and "start of review" in got[0] and late == []
            and unmeasured == ["landing driver: no step recorded (UNMEASURED)"]
            and summ[0].startswith("landing driver: 3 step(s) recorded; 1 wait(s)") and summ[1:] == got):
        fails.append(f"{driver_arm}: gaps={got} since={late} unmeasured={unmeasured} summary={summ}")
    # Two account lanes in one cycle: a lane's land is followed by its OWN review; another lane's review that starts
    # after a lane observed (no review step of its own) is no wait of the first lane's.
    lanes = [{"at": f"{z}11:00:00+00:00", "step": "land", "event": "end", "lane": "operator"},
             {"at": f"{z}11:03:00+00:00", "step": "review", "event": "start", "lane": "mythos"},
             {"at": f"{z}11:04:00+00:00", "step": "land", "event": "end", "lane": "mythos"},
             {"at": f"{z}11:06:00+00:00", "step": "review", "event": "start", "lane": "mythos"}]
    per_lane = step_gaps(lanes)
    if per_lane != ["DEFECT: 2.0 min between the end of land (" + f"{z}11:04:00+00:00" + ") and the start of review (lane mythos)"]:
        fails.append(f"{driver_arm}: two lanes' steps: {per_lane}")
    landings = [{"pr": 1, "enqueued": f"{z}09:00:00+00:00", "merged": f"{z}10:00:00+00:00", "bounce_causes": ["conflict"]},
                {"pr": 2, "enqueued": f"{z}09:00:00+00:00", "merged": f"{z}10:00:00+00:00", "bounce_causes": []},
                {"pr": 3, "enqueued": f"{z}09:00:00+00:00", "merged": None, "bounce_causes": ["conflict"]},
                {"pr": 4, "enqueued": f"{z}07:00:00+00:00", "merged": f"{z}08:00:00+00:00", "bounce_causes": ["conflict"]}]
    trains = [{"train": "t1", "at": f"{z}09:30:00+00:00", "conflicted": ["b1", "b2"]},
              {"train": "t2", "at": f"{z}09:40:00+00:00"},
              {"train": "t0", "at": f"{z}06:00:00+00:00", "conflicted": ["b0"]}]
    since = iso_time(f"{z}08:30:00+00:00")
    rate, none = conflicts_per_100(landings, trains, since), conflicts_per_100([], trains)
    if not (": 150.0 (2 train member(s) dropped on a merge conflict in 1 train(s) that record it, 1 conflict bounce(s), "
            "2 landing(s))" in rate and UNMEASURED in none):
        fails.append(f"{conflict_arm}: rate={rate!r} none={none!r}")
    return fails


def self_test() -> int:
    sys.path.insert(0, str(HERE.parent))
    from scratch_repo import remove_tree, scratch_dir  # noqa: PLC0415  (scripts/: the one scratch fixture)
    d = scratch_dir("landing-measure-")
    try:
        fails = _self_test(d)
    finally:
        remove_tree(d)
    for name in ARMS:
        bad = [f for f in fails if f.startswith(name)]
        print(f"  {'FAIL' if bad else 'PASS'}  {name}" + "".join(f"\n        {f}" for f in bad))
    print(f"=== landing_measure SELF-TEST: {'PASS' if not fails else 'FAIL'} ({len(ARMS)} arms) ===")
    return 1 if fails else 0


def main(argv: list[str]) -> int:
    a = parser().parse_args(argv)
    if a.self_test:
        return self_test()
    try:
        if a.action == "record":
            rec = record(coord.coord_dir(a.coord) / FILE, patch_from_args(a))
            print(f"landing-measure: recorded PR #{rec['pr']} ({rec['branch']})")
            return 0
        if a.action == "complete":
            return complete(coord.coord_dir(a.coord) / FILE, ruleset.real_gh, a.pr)
        if a.action == "summary":
            d = coord.coord_path(a.coord)
            before = pathlib.Path(a.before) if a.before else before_path(d)
            for line in summarize(read_all(d / FILE), read_all(before), iso_time(a.since) if a.since else None):
                print(line)
            rules = coord.rules()
            from clusters import notes_cap  # noqa: PLC0415  (the planner's group size, the pack cap's ceiling)
            for line in train_summary(d, rules, notes_cap(rules)):
                print(line)
            print(conflicts_per_100(read_all(d / FILE), measured_params.read(d / measured_params.TRAIN_FILE),
                                    iso_time(a.since) if a.since else None))
            for line in driver_summary(d, iso_time(a.since) if a.since else None):
                print(line)
            return 0
        if a.action == "gaps":
            lines = step_gaps(read_steps(coord.coord_path(a.coord)), iso_time(a.since) if a.since else None)
            print("\n".join(lines) or "landing driver: no step waited more than a minute for the next")
            return 1 if lines else 0
        if a.action == "freeze":
            return freeze(coord.coord_dir(a.coord))
        if a.action == "train":
            rec = record_train(coord.coord_dir(a.coord), a.train, n_cap=a.n_cap, size=a.size, fixes=a.fixes,
                               outcome=a.outcome, bisect_gates=a.bisect_gates, tokens=a.tokens)
            print(f"landing-measure: train {rec['train']}: {rec.get('outcome') or 'built'}, {rec.get('gates')} gate(s)")
            return 0
        if a.action == "group":
            tokens = a.tokens
            if a.transcript:
                sys.path.insert(0, str(REPO / "scripts" / "arch"))
                import r2_cost  # noqa: PLC0415  (the one transcript token counter)
                tokens = r2_cost.transcript_tokens(pathlib.Path(a.transcript))
            if not tokens:
                raise ValueError("--tokens or --transcript is required")
            rec = record_group(coord.coord_dir(a.coord), a.group, a.notes, a.files, tokens, a.cap)
            print(f"landing-measure: group {rec['group']}: {rec['notes']} note(s), {rec['tokens'] // rec['notes']} tokens per fix")
            return 0
    except (ValueError, ruleset.Unobserved) as e:
        print(f"landing_measure.py: {e}", file=sys.stderr)
        return 2
    parser().print_help()
    return 2


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main(sys.argv[1:]))
