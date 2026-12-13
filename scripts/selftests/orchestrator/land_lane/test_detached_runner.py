#!/usr/bin/env python3
"""Cases of land_lane.py: the real launch path: a DETACHED runner records its attempt, and its own line follows its child's in the attempt's log, a reused pid, a runner that died after commit (ported from the self-test of scripts/orchestrator/land_lane.py, DESIGN-orchestrator-loop.md
section 16.2). The cases run in name order over ONE world (`fixtures.world()`, bound by case_000), as the
sequential self-test did: a case reads what an earlier one planted (the module globals below).
Run: python scripts/self_tests.py --only scripts/selftests/orchestrator/land_lane/test_detached_runner.py"""
from __future__ import annotations

import sys
import selftest_cases
from standard_streams import ensure_utf8

import fixtures
from scratch_repo import ScratchRepo
import coord
import os
import pathlib
import subprocess
import verdict_line
from fixtures import Fake, fresh, wait_runners

ll = selftest_cases.subject(__file__)   # scripts/orchestrator/land_lane.py
attempts = ll.attempts
runner_alive = ll.runner_alive
tick = ll.tick

# the world's state: bound by the cases in order, read by the later ones
head = root = wt = None


def case_000_a_detached_runner_runs_the_attempt_and_records_r(expect):
    global head, root, wt
    root = fixtures.world()

    # 10. the real launch path: a DETACHED runner records rc, the verdict and the end head of its argv.
    c10 = fresh("runner")
    runner_wt = ScratchRepo.init(root / "wt-runner")
    runner_wt.commit("x", allow_empty=True)
    wt, head = runner_wt.path, runner_wt.git("rev-parse", "HEAD")
    fake = [sys.executable, "-c",
            f"print({verdict_line.render('MERGE NOT COMPLETED, BRANCH-CARRIED (before the queue) on x', 'w9a')!r}); raise SystemExit(5)"]
    r = {"name": "w9a", "state": "WAITING TO LAND", "tip": head, "worktree": str(wt), "why": "", "lead": None}
    out: list[str] = []
    tick(c10, root, survey=lambda repo, cdir: ([r], ["w9a"], None), argv_for=lambda row: fake, say=out.append)
    wait_runners(c10)
    a = (attempts(c10) or [{}])[0]
    expect("a detached runner runs the attempt and records rc 5, the verdict and the end head",
           a.get("rc") == 5 and a.get("verdict") == "MERGE NOT COMPLETED, BRANCH-CARRIED (before the queue) on x" and a.get("end_head") == head,
           f"{a} {out}")


def case_001_a_live_python_process_whose_command_line_cannot(expect):

    # 10b. a pid the OS reused. A live Python process holds the recorded pid but is not the runner (its command
    # line does not name the attempt's record), so the attempt is not RUNNING; the process whose command line does
    # name the record is the runner. Both are real processes, started here and ended in the `finally`.
    c10b = fresh("reused-pid")
    rec10b = {"id": "000001-x", "branch": "w10b", "_path": str(c10b / "attempts" / "000001-x.json")}
    # Each sleeper says `ready` once Python runs, and the check waits for it: Popen returns when execve closes the
    # child's close-on-exec pipe, before Linux has set the new image's argument area, so /proc/<pid>/cmdline can still
    # read EMPTY, and an unreadable command line reads as alive: the stranger would look like a runner.
    sleeper = "import time; print('ready', flush=True); time.sleep(600)"
    stranger = subprocess.Popen([sys.executable, "-c", sleeper], stdin=subprocess.DEVNULL, stdout=subprocess.PIPE,
                                text=True)
    runner = subprocess.Popen([sys.executable, "-c", sleeper, "run", rec10b["_path"]], stdin=subprocess.DEVNULL,
                              stdout=subprocess.PIPE, text=True)
    try:
        for proc in (stranger, runner):
            proc.stdout.readline()
        expect("a live Python process that is not the runner holds the recorded pid (a reused id): not alive; the "
               "process whose command line names the record is",
               not runner_alive({**rec10b, "pid": stranger.pid}) and runner_alive({**rec10b, "pid": runner.pid}),
               f"stranger {runner_alive({**rec10b, 'pid': stranger.pid})} runner {runner_alive({**rec10b, 'pid': runner.pid})}")
    finally:
        for proc in (stranger, runner):
            proc.kill()
            proc.wait()
            proc.stdout.close()
    real_command = coord.process_command
    coord.process_command = lambda pid: ""          # a Python whose command line cannot be read: unknown, so alive
    try:
        unreadable = runner_alive({**rec10b, "pid": os.getpid()})
    finally:
        coord.process_command = real_command
    expect("a live Python process whose command line cannot be read is not called dead (it could be the runner)",
           unreadable)
    expect("a dead pid, no pid and no record path are not alive",
           not runner_alive({**rec10b, "pid": stranger.pid}) and not runner_alive({**rec10b, "pid": None})
           and not runner_alive({"pid": runner.pid}))


def case_002_a_runner_that_died_after_committing_is_retried_f(expect):

    # 11. a runner that died AFTER enqueue.py committed: the survey reads the branch IN FLIGHT at its new tip, and
    #     the lane retries it from its own record (the DIED attempt's end head is the worktree's tip at the reap).
    c11 = fresh("died-after-commit")
    f11 = Fake([{"name": "w9b", "state": "WAITING TO LAND", "tip": "before-merge", "worktree": str(wt), "why": "",
                 "lead": None}])
    f11.tick(c11)
    f11.live.clear()
    f11.rows[0] = {**f11.rows[0], "state": "IN FLIGHT", "tip": head}
    expect("a runner that died after committing is retried from its record at the branch's new tip",
           f11.tick(c11) == ["w9b"] and attempts(c11)[0].get("end_head") == head,
           f"{f11.started} {attempts(c11)[0]}")


def case_003_a_train_refused_exit_6_releases_its_members(expect):
    # a released train that `enqueue.py land` refuses exit 6 (a landing check) is shelved by the runner
    # that recorded the refusal, so it carries no members; a non-train branch refused exit 6 is left alone.
    import json  # noqa: PLC0415
    import train  # noqa: PLC0415
    import reports  # noqa: PLC0415
    c = fresh("refused-train")
    rdir = c / "scratch" / "reports"
    rdir.mkdir(parents=True)
    member = rdir / "w1a-PB1-report.md"
    member.write_text("READY\n# PB1\n**Status:** READY · **branch:** `b-a` · **HEAD:** `1111111`\n", encoding="utf-8",
                      newline="\n")
    ready = train.Ready("b-a", reports.parse_report(member), "11111119", "operator")
    name, text = train.train_report("T5", "train-T5", str(wt), "f" * 40, "e" * 40, 1, "PB1", 1, [ready], {})
    released = rdir / name[:-len(train.PENDING)]
    released.write_text(text.replace(train.GATE_PLACEHOLDER, "GREEN: run 1"), encoding="utf-8", newline="\n")
    refusal = [sys.executable, "-c",
               f"print({verdict_line.render('CODE READS STALE (above)', 'train-T5')!r}); raise SystemExit(6)"]
    adir = ll.lane_dir(c) / ll.ATTEMPTS
    adir.mkdir(parents=True)
    out = {}
    for branch in ("train-T5", "w9c"):
        p = adir / f"00000{len(out) + 1}-{branch}.json"
        p.write_text(json.dumps({"id": p.stem, "branch": branch, "head": head, "worktree": str(wt), "argv": refusal,
                                 "log": str(adir / f"{p.stem}.log")}), encoding="utf-8", newline="\n")
        out[branch] = (ll.run_attempt(p), coord.read_json(p, {}))
    t_rc, t_rec = out["train-T5"]
    n_rc, n_rec = out["w9c"]
    expect("a train refused exit 6 is shelved with the refusal and its member is READY again; a non-train branch refused "
           "exit 6 is left as it is",
           t_rc == 6 and not released.exists() and (rdir / (released.name + train.SHELVED)).is_file()
           and t_rec.get("train_refused", {}).get("ready") == ["b-a"] and "CODE READS STALE" in
           (rdir / (released.name + train.SHELVED)).read_text(encoding="utf-8")
           and n_rc == 6 and "train_refused" not in n_rec and "refuse_error" not in n_rec,
           f"{t_rec} {n_rec}")


def case_004_the_runner_s_own_line_follows_enqueue_s_whole_in_the_log(expect):
    # Replays the landing log of attempt 001666 (exit 6, NO ENTRY) through the real launch path: `enqueue.py land`, here a
    # planted child, writes its gate record's line and its verdict line; the detached runner then prints its own end
    # line through the stdout the launcher handed it. The log begins with the child's first line, whole, and the
    # runner's line follows the child's last.
    c = fresh("runner-line-follows")
    gate_line = (f"enqueue: {head[:12]} is covered by the GREEN local gate run 000003-20261213T000455Z at {head[:12]}; the "
                 "merge with main is the merge queue's to test (the landing gates nothing)")
    said = verdict_line.render("NO ENTRY — the branch adds no single stamped DEVLOG entry to title its pull request", "w9d")
    out = f"{gate_line}\n{said}\n".encode("utf-8")   # enqueue's own lines in UTF-8, written as the bytes they are
    child = [sys.executable, "-c", f"import sys; sys.stdout.buffer.write({out!r}); sys.stdout.buffer.flush(); raise SystemExit(6)"]
    r = {"name": "w9d", "state": "WAITING TO LAND", "tip": head, "worktree": str(wt), "why": "", "lead": None}
    tick(c, root, survey=lambda repo, cdir: ([r], ["w9d"], None), argv_for=lambda row: child, say=lambda s: None)
    wait_runners(c)
    a = (attempts(c) or [{}])[0]
    log = a.get("log")
    lines = pathlib.Path(log).read_text(encoding="utf-8", errors="replace").splitlines() if log else []
    expect("the landing log begins with enqueue's first line, whole; the runner's end line follows enqueue's verdict line",
           a.get("rc") == 6 and lines == [gate_line, said, f"land lane: attempt {a.get('id')} ended exit 6: {a.get('verdict')}"],
           f"{lines!r} {a}"[:900])


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
