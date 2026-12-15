#!/usr/bin/env python3
"""Cases of lease_commit_guard.py (DESIGN-landing-pipeline.md section 9.1): a commit mid-gate (the TreeMoved red) and mid-landing is refused, through
git's own pre-commit hook too; the holder's own process commits; a job's lease, a gone gate and the main checkout refuse
nothing; and a gone gate's layer over a landing's live lease leaves the landing refusing.
Run: python scripts/self_tests.py --only scripts/selftests/hooks/lease_commit_guard/test_guard.py"""
from __future__ import annotations

import pathlib
import sys

import selftest_cases
from scratch_repo import ScratchRepo, isolate, scratch_dir
from standard_streams import ensure_utf8
from pipeline import worktree_lease as wl

guard = selftest_cases.subject(__file__)   # scripts/hooks/lease_commit_guard.py
HOOKS = pathlib.Path(__file__).resolve().parents[4] / ".githooks"


def case_a_mid_gate_and_mid_landing_commits_refused(expect):
    isolate()
    tmp = scratch_dir("lease-commit-guard-")
    repo = ScratchRepo.init(tmp / "repo")
    repo.commit("base", {"a.txt": "a"})
    wt = tmp / "wt"
    repo.worktree(wt, branch="topic")
    cdir = tmp / "coord"
    expect("an unleased worktree commits", guard.refusal(wt, None) is None)
    job = wl.take(wt, "job", "F1", "finisher", wl.heartbeat_file(wt, "F1"), coord_dir=cdir)
    expect("a job's own lease never refuses its commits", guard.refusal(wt, None) is None)
    gate = wl.take(wt, "gate", "gate", "gate run", wl.process_heartbeat(), present=job.id, coord_dir=cdir)
    expect("a commit mid-gate is refused, naming the gate", "gate lease" in (guard.refusal(wt, None) or ""))
    expect("a commit presenting another lease's id is still refused", guard.refusal(wt, job.id) is not None)
    expect("the gate's own process presents its lease and commits", guard.refusal(wt, gate.id) is None)
    repo.git("config", "core.hooksPath", str(HOOKS))
    (wt / "b.txt").write_text("b", encoding="utf-8", newline="\n")
    repo.git("add", "b.txt", cwd=wt)
    mid = repo.run("commit", "-q", "-m", "mid-gate", cwd=wt, env={wl.PRESENT_ENV: ""})
    expect("git's pre-commit hook refuses the mid-gate commit", mid.returncode != 0 and "COMMIT REFUSED" in mid.stderr,
           mid.stderr)
    own = repo.run("commit", "-q", "-m", "the gate's own", cwd=wt, env={wl.PRESENT_ENV: gate.id})
    expect("git's pre-commit hook lets the holder's own commit through", own.returncode == 0, own.stderr)
    wl.release(wt, gate.id)
    expect("after the gate ends the worktree commits again", guard.refusal(wt, None) is None)
    wl.release(wt, job.id)
    land = wl.take(wt, "land", "enqueue", "land", wl.process_heartbeat(), coord_dir=cdir)
    expect("a commit mid-landing is refused", "land lease" in (guard.refusal(wt, None) or ""))
    wl.release(wt, land.id)
    expect("the main checkout is never refused", guard.refusal(tmp / "repo", None) is None)


def case_b_a_gone_gate_refuses_nothing(expect):
    isolate()
    tmp = scratch_dir("lease-commit-guard-gone-")
    repo = ScratchRepo.init(tmp / "repo")
    repo.commit("base", {"a.txt": "a"})
    wt = tmp / "wt"
    repo.worktree(wt, branch="topic")
    gone = wl.Lease("L-gone", "gate", "gate", wl.boot_time(), "2026-12-12T00:00:00+00:00", "gate run",
                    {"pid": 2 ** 31 - 3, "started_at": "2026-12-12T00:00:00+00:00"})
    wl.lock_path(wt).write_text(gone.reason() + "\n", encoding="utf-8", newline="\n")
    expect("a gate lease whose process is gone refuses nothing", guard.refusal(wt, None) is None)


def case_c_a_gone_gate_s_layer_leaves_the_holder_beneath(expect):
    """The guard reads the lock's live holder through its stale layers (worktree_lease.live_holder): a gate whose process
    is gone, its layer left over a landing's live lease, leaves the landing holding the worktree, so a commit is still
    refused; over a job's live lease it refuses nothing."""
    isolate()
    tmp = scratch_dir("lease-commit-guard-layers-")
    repo = ScratchRepo.init(tmp / "repo")
    repo.commit("base", {"a.txt": "a"})
    wt = tmp / "wt"
    repo.worktree(wt, branch="topic")
    cdir = tmp / "coord"
    land = wl.take(wt, "land", "enqueue", "land", wl.process_heartbeat(), coord_dir=cdir)
    gone = {"pid": 2 ** 31 - 3, "started_at": land.taken}
    gate = wl.take(wt, "gate", "gate", "gate run", gone, present=land.id, coord_dir=cdir)
    why = guard.refusal(wt, None) or ""
    expect("a gone gate's layer over a live landing: the commit is refused, naming the landing",
           "land lease" in why and land.id in why and wl.Lease.parse(wl.read_reason(wt)) == gate, why)
    wl.surrender(wt, land.id)
    job = wl.take(wt, "job", "F1", "finisher", wl.heartbeat_file(wt, "F1"), coord_dir=cdir)
    wl.take(wt, "gate", "gate", "gate run", gone, present=job.id, coord_dir=cdir)
    expect("a gone gate's layer over a job's live lease refuses nothing", guard.refusal(wt, None) is None)


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
