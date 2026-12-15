#!/usr/bin/env python3
"""Cases of probe.py (DESIGN-landing-pipeline.md sections 4, 5.2 and 9.1): the probe runs under its own lease of the probe
worktree (kind `probe`, its process the heartbeat), nested over the lease the train lane hands it, and gives it back when
it ends; a worktree another holder holds answers every check NOT RUN, naming the holder, and nothing runs in it; the
launch hands the lane's lease to the probe's process (`--lease`). THE OBSERVATION (`observe`, the probe's and the READY
stamp's base control's) runs the named audits alone through the tree's own gate, the self-tests by path through its own
runner and the cases through the gate's host, and answers ABSENT for a check the tree has not: an audit its gate does
not name, a self-test with no file or none the runner discovers, a case whose test method its listing has not.
Run: python scripts/self_tests.py --only scripts/selftests/probe/test_probe.py"""
from __future__ import annotations

import sys
from pathlib import Path

import selftest_cases
from scratch_repo import ScratchRepo, isolate, scratch_dir
from standard_streams import ensure_utf8

pr = selftest_cases.subject(__file__)   # scripts/probe.py
import detached  # noqa: E402
from pipeline import worktree_lease as wl  # noqa: E402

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


#: A tree's own gate, planted: `--audits-only --audit NAME ...` prints each named audit's block, GOOD green and BAD red,
#: says any other name ABSENT in the gate's words, then the verdict line; every argv it was handed is appended to a file.
PLANTED_GATE = '''import sys
from pathlib import Path
Path("gate-argv.txt").open("a", encoding="utf-8").write(" ".join(sys.argv[1:]) + "\\n")
names = [sys.argv[i + 1] for i, a in enumerate(sys.argv) if a == "--audit"]
red = False
for n in names:
    if n == "GOOD":
        print(f"--- audit {n} (1.0s) ---\\nfine")
    elif n == "BAD":
        print(f"--- audit {n} (1.0s) ---\\nbroken\\n=== {n}: RED (see above) ===")
        red = True
    else:
        print(ABSENT.format(name=n))
print("=== GATE AUDITS: " + ("RED" if red else "GREEN") + " — planted ===")
'''
#: A tree's own self-test runner, planted: `--only PATH ...` refuses a path that is no self-test of this tree in the
#: runner's words, else prints each one's report line by its name.
PLANTED_RUNNER = '''import sys
from pathlib import Path
Path("runner-argv.txt").open("a", encoding="utf-8").write(" ".join(sys.argv[1:]) + "\\n")
paths = sys.argv[sys.argv.index("--only") + 1:]
if "scripts/s/helper.py" in paths:
    print(VERDICT + ONLY_UNKNOWN + "scripts/s/helper.py ===")
    sys.exit(2)
for p in paths:
    state = "RED (exit 1)" if "red" in p else "HANG" if "hang" in p else "GREEN"
    print(f"self-test {p}: {state} in 1.0s")
    if "red" in p:
        print("    self-test scripts/s/quoted.py: GREEN in 1.0s")
'''


def _tree(name: str) -> Path:
    """A tree whose own gate and self-test runner are planted, with the self-test files it has."""
    import gate_audits  # noqa: PLC0415
    import self_tests  # noqa: PLC0415
    wt = scratch_dir(f"probe-observe-{name}-")
    (wt / "scripts" / "s").mkdir(parents=True)
    consts = (f"ABSENT = {gate_audits.ABSENT_AUDIT!r}\nVERDICT = {self_tests.VERDICT!r}\n"
              f"ONLY_UNKNOWN = {self_tests.ONLY_UNKNOWN!r}\n")
    (wt / "scripts" / "gate.py").write_text(consts + PLANTED_GATE, encoding="utf-8", newline="\n")
    (wt / "scripts" / "self_tests.py").write_text(consts + PLANTED_RUNNER, encoding="utf-8", newline="\n")
    for f in ("test_red.py", "test_green.py", "test_hang.py", "helper.py"):
        (wt / "scripts" / "s" / f).write_text("pass\n", encoding="utf-8", newline="\n")
    return wt


class _PlantedHost:
    """The gate's Host, planted: its build (`built`), and a host run that reports `outcomes` ({case: Passed|Failed}),
    whose listing names `listed`."""

    def __init__(self, built: bool, outcomes: dict[str, str], listed: list[str]):
        self.built, self.outcomes, self.listed = built, outcomes, listed

    def build(self, spawn):
        return self.built

    def run_host(self, asm, results, env, spawn, name, say):
        rows = "".join(f'<UnitTest name="{n}" id="{i}"><TestMethod className="C"/></UnitTest>'
                       for i, n in enumerate(self.outcomes))
        got = "".join(f'<UnitTestResult testId="{i}" outcome="{o}"/>' for i, o in enumerate(self.outcomes.values()))
        (results / f"{name}.trx").write_text(
            f'<?xml version="1.0"?><TestRun xmlns="http://microsoft.com/schemas/VisualStudio/TeamTest/2010"><Results>'
            f'{got}</Results><TestDefinitions>{rows}</TestDefinitions></TestRun>', encoding="utf-8", newline="\n")
        return 0

    def listing(self, asm, spawn):
        from collections import Counter  # noqa: PLC0415
        return Counter(self.listed), ""


def case_040_the_observation_runs_each_named_audit_alone_and_answers_absent_for_a_name_the_tree_has_not(expect):
    wt = _tree("audits")
    got, detail = pr.observe(wt, ["audit::GOOD", "audit::BAD", "audit::NOPE"], lambda **kw: kw, lambda s: None)
    expect.equal("one run of the tree's own gate naming each audit; GOOD PASS, BAD FAIL, a name its gate has not ABSENT",
                 (got, (wt / "gate-argv.txt").read_text(encoding="utf-8").splitlines()),
                 ({"audit::GOOD": pr.PASS, "audit::BAD": pr.FAIL, "audit::NOPE": pr.ABSENT},
                  ["--audits-only --audit GOOD --audit BAD --audit NOPE"]))


def case_050_the_observation_runs_the_self_tests_by_path_and_answers_absent_for_one_the_tree_has_not(expect):
    wt = _tree("self-tests")
    checks = [f"selftest::scripts/s/{f}" for f in ("test_red.py", "test_green.py", "test_hang.py", "test_gone.py",
                                                    "helper.py")] + ["selftest::scripts-job", "step::ci: lint"]
    got, detail = pr.observe(wt, checks, lambda **kw: kw, lambda s: None)
    expect.equal("RED FAIL, GREEN PASS, a hung one UNOBSERVED, a path with no file ABSENT, a file the runner discovers "
                 "no self-test in ABSENT, a job's name and a CI step UNOBSERVED; a red one's quoted output is no report",
                 got, dict(zip(checks, [pr.FAIL, pr.PASS, pr.UNOBSERVED, pr.ABSENT, pr.ABSENT, pr.UNOBSERVED,
                                        pr.UNOBSERVED])))
    expect.equal("the runner ran over the files that stand, then again without the one it refused",
                 (wt / "runner-argv.txt").read_text(encoding="utf-8").splitlines(),
                 ["--only scripts/s/test_red.py scripts/s/test_green.py scripts/s/test_hang.py scripts/s/helper.py",
                  "--only scripts/s/test_red.py scripts/s/test_green.py scripts/s/test_hang.py"])


def case_060_the_observation_runs_the_cases_and_answers_absent_for_a_test_method_the_listing_has_not(expect):
    wt = scratch_dir("probe-observe-cases-")
    checks = ["Unit::N.C.Pass", "Unit::N.C.Fail(x: 1)", "Unit::N.C.Lost", "Unit::N.New.Added(y: 2)"]
    host = _PlantedHost(True, {"N.C.Pass": "Passed", "N.C.Fail(x: 1)": "Failed"},
                        ["N.C.Pass", "N.C.Fail(x: 1)", "N.C.Lost"])
    got, _ = pr.observe(wt, checks, lambda **kw: kw, lambda s: None, host=host)
    expect.equal("PASS and FAIL as the trx says; an unreported case its listing names UNOBSERVED; one whose test method "
                 "the listing has not ABSENT", got,
                 dict(zip(checks, [pr.PASS, pr.FAIL, pr.UNOBSERVED, pr.ABSENT])))
    got, detail = pr.observe(wt, checks[:2], lambda **kw: kw, lambda s: None, host=_PlantedHost(False, {}, []))
    expect.equal("a build that failed: the cases NOT RUN, said", (got, "build failed" in detail),
                 ({c: pr.NOT_RUN for c in checks[:2]}, True))


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
