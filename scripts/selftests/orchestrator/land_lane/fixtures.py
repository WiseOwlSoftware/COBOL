#!/usr/bin/env python3
"""The landing lane's planted worlds (DESIGN-orchestrator-loop.md section 16.2): `world()` makes the scratch
directory every case of a process shares, `fresh` a coordination directory in it, `row` a survey row, `Fake` the planted survey,
recording launcher and liveness oracle (no git, no GitHub, no process), `LockClock` the clock a tick lock's wait runs on
with its planted holder, `finish` the runner's own completion of an attempt and `wait_runners` the wait for every real
runner to exit, `person_stop` a stop a person wrote and `live_fleet_stop` the loop's fleet stop as a live supervisor
writes it, `TrainStop` a released train's branch stopped short of main with the review lane's collaborators. No case and
no expectation lives here."""
from __future__ import annotations

import selftest_cases

from typing import Any, Callable
import datetime as dt
import json
import os
import pathlib
import time
from scratch_repo import ScratchRepo, scratch_dir

ll = selftest_cases.subject(__file__)   # scripts/orchestrator/land_lane.py: puts scripts/orchestrator/ on sys.path
import coord  # noqa: E402
import owner  # noqa: E402
import reports  # noqa: E402
import review_lane as rl  # noqa: E402
import train  # noqa: E402
RedFacts = ll.RedFacts
WatchEffects = ll.WatchEffects
attempts = ll.attempts
finished = ll.finished
now_utc = ll.now_utc
runner_alive = ll.runner_alive
tick = ll.tick
update = ll.update

root: pathlib.Path | None = None   # the process's scratch directory, set by `world()`


def world() -> pathlib.Path:
    """The scratch directory of this process's cases (made once: a case file's cases share it)."""
    global root
    if root is None:
        root = scratch_dir("land-lane-selftest-")
    return root


def fresh(name: str) -> pathlib.Path:
    c = root / name
    (c / "scratch").mkdir(parents=True)
    return c


def row(name: str, state: str, tip: str) -> dict[str, Any]:
    return {"name": name, "state": state, "tip": tip, "worktree": str(root / f"wt-{name}"), "why": "",
            "lead": None}


class Fake:
    """A planted survey, a recording launcher and a liveness oracle: no git, no GitHub, no process."""
    def __init__(self, rows: list[dict[str, Any]]):
        self.rows, self.started, self.live, self.free = rows, [], set(), False
        self.asked: list[str] = []
        self.wait = self.overlap                   # what a retry-when-free exit waits on: planted, or the real one
        self.prs: dict[str, Any] | None = None     # GitHub's facts: unobserved unless a case plants them
        self.now: dt.datetime | None = None
        self.effects: list[tuple] = []
        self.reds: dict[str, RedFacts] = {}        # each bounced branch's planted facts (red_facts)
        self.held: dict[str, dict] = {}            # the open causes (open_causes)
        self.lock_clock: LockClock | None = None   # the tick lock's wait: planted, or the real clock and sleep

    def survey(self, repo: pathlib.Path, cdir: pathlib.Path) -> tuple[list, list[str], dict | None]:
        return self.rows, [r["name"] for r in self.rows if r["state"] == "WAITING TO LAND"], self.prs

    def watch_effects(self) -> WatchEffects:
        rec = self.effects.append
        return WatchEffects(rerun=lambda repo, run: rec(("rerun", repo, run)) or (True, "re-run requested"),
                            requeue=lambda repo, pr, head: rec(("requeue", repo, pr)) or (True, "requeued"),
                            close=lambda repo, pr, comment: rec(("close", repo, pr, comment)) or (True, "closed"),
                            alert=lambda subject, body, ref: rec(("alert", subject, body)),
                            measure=lambda pr, b, read, cause, act, ok: rec(("measure", pr, b, read, cause, act)),
                            red_facts=lambda att, pr: self.reds.get(att["branch"], RedFacts(unobserved="planted")),
                            measure_red=lambda pr, b, run, cls, why, act, ok, cases, cause: rec(("red", pr, b, run, cls, act, ok)),
                            open_causes=lambda: self.held, cause_note=lambda cases: "PB5478")

    def start(self, argv: list[str], log: pathlib.Path) -> int:
        self.started.append(json.loads(pathlib.Path(argv[-1]).read_text(encoding="utf-8"))["branch"])
        pid = 40000 + len(self.started)
        self.live.add(pid)
        return pid

    def alive(self, a: dict[str, Any]) -> bool:
        return a.get("pid") in self.live

    def overlap(self, rc: int | None, wt: str) -> tuple[bool, str]:
        self.asked.append(wt)
        return self.free, "shares scripts/x.py with w1069g (dispatched earlier)"

    def tick(self, cdir: pathlib.Path) -> list[str]:
        before = len(self.started)
        out: list[str] = []
        waits = {"clock": self.lock_clock, "sleep": self.lock_clock.sleep} if self.lock_clock else {}
        tick(cdir, root, survey=self.survey, start=self.start, alive=self.alive, wait_free=self.wait,
             effects=self.watch_effects(), now=self.now, say=out.append, **waits)
        self.said = out
        return self.started[before:]


class LockClock:
    """The clock and the sleep a tick lock's wait runs on (land_lane.take_tick_lock), so no case sleeps: each sleep moves
    the clock. The planted `holder` lets the lock go once the wait has slept `release_after` seconds; None holds it past
    any wait."""
    def __init__(self, holder: Any, release_after: float | None):
        self.t, self.holder, self.release_after = 0.0, holder, release_after

    def __call__(self) -> float:
        return self.t

    def sleep(self, s: float) -> None:
        self.t += s
        if self.holder is not None and self.release_after is not None and self.t >= self.release_after:
            self.holder.release()
            self.holder = None


def finish(cdir: pathlib.Path, branch: str, rc: int, verdict: str, end_head: str | None = None) -> None:
    """The runner's own completion of the branch's running attempt (the record `run_attempt` writes)."""
    for a in attempts(cdir):
        if a["branch"] == branch and not finished(a):
            update(a, {"rc": rc, "verdict": verdict, "ended": now_utc().isoformat(),
                       "end_head": end_head or a["head"]})


def wait_runners(cdir: pathlib.Path) -> None:
    """Wait until every runner an attempt names has EXITED: bounded by the runner's own exit (its outcome is
    written before it exits), never by a fixed wall-clock ceiling."""
    while any(runner_alive(a) for a in attempts(cdir)):
        time.sleep(0.2)


def person_stop(path: pathlib.Path) -> pathlib.Path:
    """A stop a person wrote (stop.ps1) at `path`: it stands until a person clears it."""
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text("", encoding="utf-8", newline="\n")
    return path


def live_fleet_stop(cdir: pathlib.Path) -> pathlib.Path:
    """The loop's fleet stop as a live supervisor writes it for its own wind-down, this process its writer
    (coord.loop_fleet_stop): it stands until it is removed. One that names no live writer is removed by its reader."""
    born = coord.process_start_time(os.getpid()) or dt.datetime.now(dt.timezone.utc)
    path = coord.fleet_stop(cdir / "scratch", "loop")
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps({"writer": coord.FLEET_STOP_WRITER, "pid": os.getpid(), "why": "context-hard",
                                "started_at": (born + dt.timedelta(seconds=1)).isoformat()}),
                    encoding="utf-8", newline="\n")
    return path


#: Every planted report is account lane `operator`'s, and so is the reading account.
ACCOUNTS = owner.Accounts("operator", (), {}.get)


class TrainStop:
    """A released train's branch stopped short of main, planted for the review lane: the train's worktree (a scratch
    repository), its RELEASED report (`train.train_report`, its gate line `gate`) and its members' READY reports at the
    tips the train merged (`members`: branch -> tip; kb/Work ids PB1, PB2, ... in order), the landing lane's attempts
    directory (the case plants the attempt that stopped it), and the review lane's collaborators (a recording launcher,
    liveness, the worktrees' tips, origin's publication, a recording push): no agent, no GitHub, no git but the
    worktree's own."""

    def __init__(self, name: str, train_id: str, wave: int, gate: str, members: dict[str, str]) -> None:
        world()
        self.c, self.branch, self.member_tips = fresh(name), f"train-{train_id}", dict(members)
        self.rdir = coord.reports_dir(str(self.c))
        self.rdir.mkdir(parents=True)
        self.repo = ScratchRepo.init(root / f"wt-{name}")
        self.repo.commit("the train's tip", allow_empty=True)
        self.wt = self.repo.path
        self.members: dict[pathlib.Path, str] = {}
        ready = []
        for k, (member, tip) in enumerate(members.items(), start=1):
            p = self.rdir / f"w1{'abcd'[k - 1]}-PB{k}-report.md"
            # stamped at its HEAD: a train carries no other READY report (reports.Report.ready)
            text = (f"READY\n# PB{k}\n**Status:** READY · **branch:** `{member}` · **HEAD:** `{tip}` · **account:** "
                    f"`operator`\n**ready-check:** `{tip}` · audits GREEN · preflight GREEN (9 classes)\n\n## Rule\nx\n")
            p.write_text(text, encoding="utf-8", newline="\n")
            self.members[p] = text
            ready.append(train.Ready(member, reports.parse_report(p), tip, "operator"))
        rname, rtext = train.train_report(train_id, self.branch, str(self.wt), "d" * 40, "e" * 40, wave, "PB1", 1, ready,
                                          {})
        self.report = self.rdir / rname[:-len(train.PENDING)]
        self.report_text = rtext.replace(train.GATE_PLACEHOLDER, gate)
        self.report.write_text(self.report_text, encoding="utf-8", newline="\n")
        self.adir = ll.lane_dir(self.c) / ll.ATTEMPTS
        self.adir.mkdir(parents=True)
        self.tips: dict[str, str] = {}
        self.live: set[int] = set()
        self.said: list[str] = []
        self.pids = iter(range(70000, 80000))
        self.pushes: list[tuple[str, str]] = []

    def survey(self, tip: str, state: str, **fields: Any) -> None:
        """The landing tick's survey: the train's branch at `tip`, read `state` (`fields` adds to or overrides its row)."""
        self.tips[str(self.wt)] = tip
        row_ = {"name": self.branch, "state": state, "content": "UNIQUE", "tip": tip, "worktree": str(self.wt),
                "why": "", "lead": None, "report": str(self.report), "conflicts": False, **fields}
        coord.write_json(ll.survey_path(self.c), {"at": dt.datetime.now(dt.timezone.utc).isoformat(timespec="seconds"),
                                                  "rows": [row_], "landing_order": []})

    def start(self, argv: list[str], log: pathlib.Path) -> int:
        pid = next(self.pids)
        self.live.add(pid)
        return pid

    def tick(self, budget: str = "go", origin: rl.Publication | None = None,
             brief_for: Callable[[str], str] | None = None) -> list[dict[str, Any]]:
        """One review lane tick (a CONFLICT finisher's brief from `brief_for`, its files unread): -> the runs it
        started. The train module's git (a park reads the train's own commits: train.park_released) reads the
        worktree's own repository, where the train has no commit of its own, never the checkout the test runs in."""
        before = {r["id"] for r in rl.runs(self.c)}
        saved, train.REPO = train.REPO, self.repo.path
        try:
            rl.tick(self.c, pathlib.Path("repo"), budget=lambda: budget, start=self.start,
                    alive=lambda r: r.get("pid") in self.live, tip=self.tips.get,
                    publication_of=lambda wt, b, t: origin or rl.Publication(rl.PUSHED, t),
                    push=lambda wt, b, t: self.pushes.append((b, t)), brief_for=brief_for, files_for=lambda r: None,
                    now=dt.datetime.now(dt.timezone.utc), say=self.said.append)
        finally:
            train.REPO = saved
        return [r for r in rl.runs(self.c) if r["id"] not in before]

    def end(self, run: dict[str, Any], end_head: str) -> None:
        """The finisher's runner records its end (rc 0) at `end_head`."""
        self.live.discard(run.get("pid"))
        update(run, {"rc": 0, "ended": dt.datetime.now(dt.timezone.utc).isoformat(timespec="seconds"),
                     "end_head": end_head, "verdict": None})

    def untouched(self) -> bool:
        """The train's released report and every member's report stand as planted, and nothing is shelved."""
        return (self.report.is_file() and self.report.read_text(encoding="utf-8") == self.report_text
                and all(p.read_text(encoding="utf-8") == text for p, text in self.members.items())
                and not list(self.rdir.glob(f"*{train.SHELVED}")))

    def offered(self, head: str) -> tuple[list[str], list[str]]:
        """What the planner offers the next train, the train's branch at `head`: (the members it offers, the members a
        live train carries)."""
        tips = {**self.member_tips, self.branch: head}
        ready, refused = train.ready_branches(reports.load_reports(self.rdir), tips.get, lambda b: False,
                                              train.live_trains(self.rdir, tips.get, lambda b: False), accounts=ACCOUNTS)
        return sorted(r.branch for r in ready), sorted(refused)
