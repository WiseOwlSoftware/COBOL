#!/usr/bin/env python3
"""Cases of probe.py (DESIGN-landing-pipeline.md sections 4 and 9.1): the probe runs under its own lease of the probe
worktree (kind `probe`, its process the heartbeat), nested over the lease the train lane hands it, and gives it back when
it ends; a worktree another holder holds answers every check NOT RUN, naming the holder, and nothing runs in it; the
launch hands the lane's lease to the probe's process (`--lease`).
Run: python scripts/self_tests.py --only scripts/selftests/probe/test_probe.py"""
from __future__ import annotations

import sys
from pathlib import Path

import selftest_cases
from scratch_repo import ScratchRepo, isolate, scratch_dir
from standard_streams import ensure_utf8

pr = selftest_cases.subject(__file__)   # scripts/probe.py
import detached  # noqa: E402
import worktree_lease as wl  # noqa: E402

CHECKS = ["Unit::T.a", "audit::RETIRED NAMES"]


def _world(name: str):
    """(repo, the probe worktree's path, not yet created, the base commit) over a scratch repository."""
    isolate()
    root = scratch_dir(f"probe-{name}-")
    repo = ScratchRepo.init(root / "repo")
    repo.commit("base", {"src/A.cs": "a\n"})
    return repo, root / "lane-probe-mythos", repo.git("rev-parse", "HEAD")


def _run(repo: ScratchRepo, wt: Path, base: str, lease: str | None, seen: list) -> dict:
    """`probe.run` over the scratch repository, its leased run planted: it records the lock it runs under."""
    saved = (pr.REPO, pr.run_leased)
    pr.REPO = repo.path

    def leased(wt_, base_, merge, checks, say):
        seen.append(wl.Lease.parse(wl.read_reason(wt_)))
        return {"answers": {c: pr.PASS for c in checks}, "detail": "planted", "head": base_}
    pr.run_leased = leased
    try:
        return pr.run(wt, base, [], CHECKS, say=lambda line: None, lease=lease)
    finally:
        pr.REPO, pr.run_leased = saved


def case_010_a_probe_runs_under_its_own_lease_nested_over_the_lanes(expect):
    repo, wt, base = _world("nest")
    seen: list = []
    got = _run(repo, wt, base, None, seen)
    expect.equal("the first probe creates the worktree and runs under its own probe lease, given back when it ends",
                 ((seen[0].kind, seen[0].under) if seen[0] else None, got["answers"], wl.read_reason(wt)),
                 (("probe", None), {c: pr.PASS for c in CHECKS}, None))
    lane = wl.own(wt, "train", "train-lane mythos", "the train lane's probes", coord_dir=wt.parent / "coord")
    _run(repo, wt, base, lane.id, seen)
    expect.equal("under the lane's lease, which it presents, the probe nests its own and writes the lane's back",
                 ((seen[1].kind, seen[1].under) if seen[1] else None, wl.Lease.parse(wl.read_reason(wt))),
                 (("probe", lane.reason()), lane))
    wl.release(wt, lane.id)


def case_020_another_holder_s_worktree_answers_not_run_naming_it(expect):
    repo, wt, base = _world("held")
    seen: list = []
    _run(repo, wt, base, None, seen)
    hand = wl.take(wt, "hand", "operator", "looking at the probe worktree", {}, coord_dir=wt.parent / "coord")
    got = _run(repo, wt, base, None, seen)
    expect.equal("a probe meeting another holder's live lease runs nothing: every check NOT RUN, the holder named, "
                 "the lock untouched",
                 (got["answers"], "operator" in got["detail"], len(seen), wl.Lease.parse(wl.read_reason(wt))),
                 ({c: pr.NOT_RUN for c in CHECKS}, True, 1, hand))
    lane = wl.mint("train", "train-lane mythos", "x")
    got = _run(repo, wt, base, lane.id, seen)
    expect.equal("presenting a lease that is not the holder's changes nothing", (got["answers"], len(seen)),
                 ({c: pr.NOT_RUN for c in CHECKS}, 1))
    wl.release(wt, hand.id)


def case_030_the_launch_hands_the_lane_s_lease_to_the_probe_process(expect):
    d = scratch_dir("probe-launch-")
    argvs: list[list[str]] = []
    spawn = detached.spawn_detached
    detached.spawn_detached = lambda argv, log, cwd=None: argvs.append(argv) or 4242
    try:
        req = {"base": "b" * 40, "merge": [["b-a", "a" * 40]], "checks": ["Unit::T.a"]}
        pr.launch(d / "wt", {**req, "lease": "L-1"}, d / "one" / "p1.json")
        pr.launch(d / "wt", req, d / "two" / "p1.json")
    finally:
        detached.spawn_detached = spawn

    def lease_of(argv: list[str]) -> str | None:
        return argv[argv.index("--lease") + 1] if "--lease" in argv else None
    expect.equal("the lane's lease rides the probe's command line; a probe with none (MAIN RED's) takes its own alone",
                 [lease_of(a) for a in argvs], ["L-1", None])
    calls: list = []
    saved = pr.run
    pr.run = lambda wt, base, merge, checks, say=print, lease=None: calls.append(lease) or {
        "answers": {}, "detail": "", "head": None}
    try:
        pr.main(["run", "--worktree", str(d / "wt"), "--base", "b" * 40, "--check", "Unit::T.a", "--answer",
                 str(d / "p.json"), "--lease", "L-2"])
    finally:
        pr.run = saved
    expect.equal("`run --lease` runs the probe under it", calls, ["L-2"])


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
