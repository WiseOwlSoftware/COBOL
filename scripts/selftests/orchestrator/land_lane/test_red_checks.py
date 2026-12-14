#!/usr/bin/env python3
"""Cases of land_lane.py: THE RED CHECKS OF A MERGE-GROUP RUN, a self-test file, an audit or a CI step that failed beside
the trx, classified like a red test case (the class section of land_lane.py; DESIGN-test-build-ci.md section 3.17.2
step 4). The replays read recorded merge-group runs: each run's failed jobs as GitHub's jobs API gave them, reduced as
queue_facts.py keeps them (its BOUNCE_JOBS file), and the self-tests' verdict file each failed self-test job uploads
(scripts/self_tests.py, THE VERDICT FILE), its red file the one the run's log names. The workflow they ran under is
WORKFLOW_RECORDED, the recorded jobs' shape with the uploads of the verdict file; the last cases hold the live workflow
to the same rules.
Run: python scripts/self_tests.py --only scripts/selftests/orchestrator/land_lane/test_red_checks.py"""
from __future__ import annotations

import sys
import selftest_cases
from standard_streams import ensure_utf8

import fixtures
from scratch_repo import ScratchRepo
from typing import Any
import dataclasses
import datetime as dt
import json
import pathlib

ll = selftest_cases.subject(__file__)   # scripts/orchestrator/land_lane.py
import ci_workflow  # noqa: E402  (scripts/: THE one reader of a workflow's shape)
import gate_audits  # noqa: E402
import gate_host  # noqa: E402
import gate_runs  # noqa: E402
import landing_measure as lm  # noqa: E402  (scripts/orchestrator/: the record of the reds and their causes)
import probe  # noqa: E402  (scripts/: THE one spelling of a check)
import queue_facts  # noqa: E402
import review_lane  # noqa: E402  (scripts/orchestrator/: the bounce finisher's brief)
import self_tests  # noqa: E402  (scripts/: THE verdict file)

AUDIT = probe.AUDIT
MACHINERY = ll.MACHINERY
MACHINERY_ACTIONS = ll.MACHINERY_ACTIONS
MACHINERY_STEPS = ll.MACHINERY_STEPS
LEFT = ll.LEFT
WATCHING = ll.WATCHING
SELFTEST = probe.SELFTEST
STEP = probe.STEP
TEST = ll.TEST
RedFacts = ll.RedFacts
WatchEffects = ll.WatchEffects
cause_text = ll.cause_text
check_of = probe.check_of
classify_bounce = ll.classify_bounce
classify_red = ll.classify_red
job_verdicts = ll.job_verdicts
open_causes_now = ll.open_causes_now
red_facts = ll.red_facts
step_kind = ll.step_kind

# The shape of the recorded runs' jobs (build-and-test.yml at their heads, reduced to the jobs and steps the replays
# read), with the upload of each self-test job's verdict file as the workflow now has it.
WORKFLOW_RECORDED = """\
name: Build and Test
jobs:
  audits:
    name: audits (${{ matrix.group }})
    steps:
      - id: checkout
        uses: actions/checkout@v7
        continue-on-error: true
      - if: steps.checkout.outcome != 'success'
        uses: actions/checkout@v7
      - name: Python packages for the tooling self-tests (pyyaml, numpy, pinned)
        run: python3 -m pip install pyyaml numpy
      - name: DEVLOG — the landing carries exactly one new, stamped entry file (devlog.py check)
        run: python3 scripts/devlog.py check --base "$MG_BASE" --rev HEAD
      - name: Line endings — LF in every tracked text file, index and checkout (line_endings.py --check)
        run: python3 scripts/line_endings.py --check
      - name: Script self-tests — every self-test under scripts/ and conformance-suite/harness/, discovered (self_tests.py)
        run: python3 scripts/self_tests.py
      - name: Upload the self-tests' verdict file
        if: ${{ always() }}
        uses: ./.github/actions/upload-results
        with:
          name: test-results-${{ runner.os }}-audits-${{ matrix.group }}
          path: TestResults/self-tests/
  linux-shard:
    name: Linux shard ${{ matrix.shard }}/16
    steps:
      - id: checkout
        uses: actions/checkout@v7
        continue-on-error: true
      - if: steps.checkout.outcome != 'success'
        uses: actions/checkout@v7
      - name: RepoDrift, this shard
        run: python3 scripts/inert_lane.py watch -- dotnet test tests/RepoDrift.csproj --no-build
      - name: The hosts ran the generated outputs they were handed (ci_plan.py handed)
        run: python3 scripts/ci_plan.py handed
      - name: Upload test results (TRX + shard 1's population listings + harness log)
        if: ${{ always() }}
        uses: ./.github/actions/upload-results
        with:
          name: test-results-${{ runner.os }}-shard-${{ matrix.shard }}
          path: TestResults/
  windows-self-tests:
    name: Windows script self-tests ${{ matrix.shard }}/2
    steps:
      - id: checkout
        uses: actions/checkout@v7
        continue-on-error: true
      - if: steps.checkout.outcome != 'success'
        uses: actions/checkout@v7
      - name: Python packages for the script self-tests (tzdata, pyyaml, numpy, pinned)
        run: python -m pip install tzdata pyyaml numpy
      - name: Script self-tests on Windows, this shard's half (self_tests.py --shard)
        shell: pwsh
        run: python scripts/self_tests.py --shard ${{ matrix.shard }}/2
      - name: Upload the self-tests' verdict file
        if: ${{ always() }}
        uses: ./.github/actions/upload-results
        with:
          name: test-results-${{ runner.os }}-self-tests-${{ matrix.shard }}
          path: TestResults/self-tests/
  ci-gate:
    name: ci-gate
    steps:
      - uses: actions/checkout@v7
      - name: Verdict
        run: exit 1
"""
def _step(number: int, name: str, conclusion: str = "failure") -> dict:
    """A step of a kept job as queue_facts.BOUNCE_JOBS holds it: its number, its name and how it did not pass."""
    return {"number": number, "name": name, "conclusion": conclusion}


SELF_TESTS_STEP = "Script self-tests — every self-test under scripts/ and conformance-suite/harness/, discovered (self_tests.py)"
WINDOWS_STEP = "Script self-tests on Windows, this shard's half (self_tests.py --shard)"
CI_GATE = {"name": "ci-gate", "conclusion": "failure", "steps": [_step(7, "Verdict")]}
TRAIN_LANE_TEST = "scripts/selftests/orchestrator/train_lane/test_train_lane.py"
GUARD_TEST = "scripts/selftests/hooks/lease_commit_guard/test_guard.py"
CONFLICT_BRIEF_TEST = "scripts/selftests/orchestrator/land_lane/test_conflict_brief.py"
PRUNE = "scripts/prune_worktrees.py"

# the world's state: bound by the cases in order, read by the later ones
coord_dir = root = None


def _verdict(platform: str, files: dict[str, str], line: str, rc: int, run: int = 0, shard: str = "") -> dict:
    """A self-test verdict file (self_tests.verdict_record's shape): each file's state."""
    return {"schema": self_tests.VERDICT_SCHEMA, "platform": platform, "phase": "default", "shard": shard, "only": [],
            "rc": rc, "line": line, "run": str(run or ""),
            "files": {p: {"state": s, "why": "exit 1" if s == self_tests.RED else ""} for p, s in files.items()}}


def _branch(name: str, touched: tuple[str, ...]) -> tuple[pathlib.Path, str]:
    """A branch's worktree: main's commit (WORKFLOW_RECORDED) under origin/main, then the branch's commit adding or
    changing `touched`. Returns the worktree and the branch's head."""
    repo = ScratchRepo.init(root / name)
    repo.commit("main", {ll.WORKFLOW.as_posix(): WORKFLOW_RECORDED, "README.md": "main\n"})
    repo.git("update-ref", ll.MAIN, "HEAD")
    repo.commit(f"{name}: the change", {p: f"{name}\n" for p in touched})
    return repo.path, repo.git("rev-parse", "HEAD")


def _record(wt: pathlib.Path, head: str, gate_files: dict[str, str] | None, tooling: bool = True) -> pathlib.Path:
    """The branch's GREEN gate run of `head` (enqueue.tested_locally reads it), and its self-tests' verdict file
    (`gate_files`: path -> state; None: a run that keeps no verdict file)."""
    run = wt / gate_runs.RUN_ROOT / "000001-20261213T080000Z"
    run.mkdir(parents=True)
    (run / "verdict.json").write_text(json.dumps({
        "schema": gate_runs.RECORD_SCHEMA, "verdict": "GREEN", "line": "=== planted ===", "exit_code": 0, "head": head,
        "tree": "T", "head_tree": "T", "lane": "tooling" if tooling else "inert", "tooling": tooling}),
        encoding="utf-8", newline="\n")
    if gate_files is not None:
        (run / "self-tests.windows.default.json").write_text(json.dumps(_verdict(
            "windows", gate_files, "=== SELF-TESTS: GREEN — planted ===", 0)), encoding="utf-8", newline="\n")
    return run


def _bounce(wt: pathlib.Path, run: int, number: int, jobs: list[dict], verdicts: dict[str, dict]) -> Any:
    """The failed run `run` of pull request `number` as the bounce fetch leaves it in `wt`: its provenance marker, its
    failed jobs (queue_facts.BOUNCE_JOBS) and each artifact's verdict file (`verdicts`: artifact/file -> record).
    Returns the planted fetch, which answers that run."""
    dest = wt / gate_host.CI_BOUNCE_RESULTS
    dest.mkdir(parents=True, exist_ok=True)
    (dest / queue_facts.BOUNCE_SOURCE).write_text(
        f"GitHub Actions run {run} (merge group of pull request #{number}, failure, 2026-12-13T10:00:00Z); planted\n",
        encoding="utf-8", newline="\n")
    (dest / queue_facts.BOUNCE_JOBS).write_text(json.dumps({"run": run, "jobs": jobs}), encoding="utf-8", newline="\n")
    for rel, record in verdicts.items():
        (dest / rel).parent.mkdir(parents=True, exist_ok=True)
        (dest / rel).write_text(json.dumps(record), encoding="utf-8", newline="\n")
    return lambda branch, d: queue_facts.BounceFetch("ci bounce: planted", run)


def _pr(number: int, head: str) -> Any:
    return queue_facts.PullRequest(number, "u", head, False, "", "BLOCKED", "FAILED_CHECKS at 2026-12-13T10:00:00Z",
                                   (), "o/r")


def _watch(wt: pathlib.Path, head: str, branch: str, number: int, fetch: Any) -> tuple[dict, list]:
    """classify_bounce on the bounce of pull request `number`, the lane's record in `coord_dir` (landing_measure's own
    files, so a cause re-queued on one pull request is open on the next) and its remedies recorded. Returns the watch
    and the remedies."""
    done: list = []
    path = coord_dir / "attempts" / f"{branch}.json"
    path.parent.mkdir(parents=True, exist_ok=True)
    att = {"branch": branch, "worktree": str(wt), "end_head": head, "log": str(coord_dir / f"{branch}.log")}
    path.write_text(json.dumps(att), encoding="utf-8", newline="\n")
    effects = WatchEffects(
        rerun=lambda repo, run: (True, ""),
        requeue=lambda repo, pr, h: done.append(("requeue", pr)) or (True, "requeued"),
        close=lambda repo, pr, comment: done.append(("close", pr)) or (True, "closed"),
        alert=lambda subject, body, ref: done.append(("alert", subject)),
        measure=lambda *a: None,
        red_facts=lambda a, p: red_facts(a, p, fetch),
        measure_red=lambda pr, b, run, cls, why, act, ok, cases, cause: lm.record_red(
            coord_dir / lm.FILE, pr, b, run, cls, why, act, ok, cases=cases, cause=cause),
        open_causes=lambda: open_causes_now(coord_dir, lambda note: False, lambda s: None),
        cause_note=lambda cases: "")
    w: dict = {}
    classify_bounce({**att, "_path": str(path)}, w, _pr(number, head), branch, effects, lambda s: None,
                    dt.datetime(2026, 12, 13, 11, 0, tzinfo=dt.timezone.utc), None)
    return w, done


def _red_of(number: int) -> dict:
    return next(r for r in lm.read_all(coord_dir / lm.FILE) if r.get("pr") == number)["reds"][-1]


def case_000_a_failed_self_test_the_branch_changes_is_genuine(expect):
    global coord_dir, root
    root = fixtures.world()
    coord_dir = fixtures.fresh("red-checks")
    # The recorded red of pull request #2765 (train train-20261213T083925Z): `audits (selftests)` fails at its self-test
    # step, test_train_lane.py RED (the run's log), a file the train changes; ci-gate's Verdict fails with it.
    wt, head = _branch("w2765", (TRAIN_LANE_TEST, "scripts/orchestrator/train_lane.py"))
    _record(wt, head, {TRAIN_LANE_TEST: self_tests.GREEN, "scripts/self_tests.py": self_tests.REUSED})
    fetch = _bounce(wt, 49096111159, 2765, [
        {"name": "audits (selftests)", "conclusion": "failure", "steps": [_step(41, SELF_TESTS_STEP)]},
        CI_GATE], {"test-results-Linux-audits-selftests/self-tests.linux.default.json": _verdict(
            "linux", {TRAIN_LANE_TEST: self_tests.RED, "scripts/self_tests.py": self_tests.GREEN,
                      "scripts/orchestrator/test_autostart.ps1": self_tests.NOT_RUN},
            f"=== SELF-TESTS: RED — 1 of 259 failed: {TRAIN_LANE_TEST} (18 not run on linux: …) ===", 1, 49096111159)})
    facts = red_facts({"branch": "w2765", "worktree": str(wt), "end_head": head}, _pr(2765, head), fetch)
    cls, why = classify_red(facts)
    w, done = _watch(wt, head, "w2765", 2765, fetch)
    expect("replay of run 49096111159 (#2765): a self-test file the branch changes, red in the merge group, is GENUINE "
           "with the file named, never INFRA and never re-queued: the watch ends BOUNCED, the finisher's, the record "
           "carrying the check as the red's cause",
           facts.checks == {check_of(SELFTEST, TRAIN_LANE_TEST)} and facts.own == facts.checks
           and cls == lm.GENUINE and "test_train_lane.py" in why and "own check is red" in why
           and w.get("state") == LEFT and "GENUINE" in w.get("why", "") and not [d for d in done if d[0] == "requeue"]
           and _red_of(2765)["class"] == lm.GENUINE and _red_of(2765)["act"] == "finisher"
           and lm.red_causes(_red_of(2765)) == [check_of(SELFTEST, TRAIN_LANE_TEST)],
           f"{facts} {cls} {why} {w} {done}")


def case_001_the_branch_s_own_self_test_is_genuine_the_first_time(expect):
    # The two recorded reds of pull request #2746, the second the lane's blind re-queue of the first: `audits
    # (selftests)` fails at its self-test step, the branch's own test_guard.py RED both times.
    wt, head = _branch("w2746", (GUARD_TEST, "scripts/hooks/lease_commit_guard.py", PRUNE))
    _record(wt, head, {GUARD_TEST: self_tests.GREEN})
    reads = {}
    for run in (49055416390, 49056857341):
        fetch = _bounce(wt, run, 2746, [
            {"name": "audits (selftests)", "conclusion": "failure", "steps": [_step(41, SELF_TESTS_STEP)]},
            CI_GATE], {"test-results-Linux-audits-selftests/self-tests.linux.default.json": _verdict(
                "linux", {GUARD_TEST: self_tests.RED},
                f"=== SELF-TESTS: RED — 1 of 257 failed: {GUARD_TEST} (18 not run on linux: …) ===", 1, run)})
        reads[run] = classify_red(red_facts({"branch": "w2746", "worktree": str(wt), "end_head": head},
                                            _pr(2746, head), fetch))
    first = _bounce(wt, 49055416390, 2746, [
        {"name": "audits (selftests)", "conclusion": "failure", "steps": [_step(41, SELF_TESTS_STEP)]},
        CI_GATE], {"test-results-Linux-audits-selftests/self-tests.linux.default.json": _verdict(
            "linux", {GUARD_TEST: self_tests.RED}, "=== SELF-TESTS: RED ===", 1, 49055416390)})
    w, done = _watch(wt, head, "w2746", 2746, first)
    expect("replay of runs 49055416390 and 49056857341 (#2746): the branch's own red self-test reads GENUINE the first "
           "time, so the lane re-queues nothing and the second run never happens",
           {r: c for r, (c, _) in reads.items()} == {49055416390: lm.GENUINE, 49056857341: lm.GENUINE}
           and all("test_guard.py" in why for _, why in reads.values())
           and w.get("state") == LEFT and not [d for d in done if d[0] == "requeue"], f"{reads} {w} {done}")
    # The recorded red of pull request #2646: `Windows script self-tests 2/2` and `audits (selftests)` both fail at
    # their self-test step, the branch's own prune_worktrees.py RED on both systems.
    wt, head = _branch("w2646", (PRUNE,))
    _record(wt, head, {PRUNE: self_tests.GREEN})
    fetch = _bounce(wt, 48579409876, 2646, [
        {"name": "Windows script self-tests 2/2", "conclusion": "failure", "steps": [_step(7, WINDOWS_STEP)]},
        {"name": "audits (selftests)", "conclusion": "failure", "steps": [_step(40, SELF_TESTS_STEP)]},
        CI_GATE], {
        "test-results-Windows-self-tests-2/self-tests.windows.default.2of2.json": _verdict(
            "windows", {PRUNE: self_tests.RED}, "=== SELF-TESTS: RED — 1 of 131 failed: scripts/prune_worktrees.py ===",
            1, 48579409876, "2/2"),
        "test-results-Linux-audits-selftests/self-tests.linux.default.json": _verdict(
            "linux", {PRUNE: self_tests.RED}, "=== SELF-TESTS: RED — 1 of 246 failed: scripts/prune_worktrees.py ===", 1,
            48579409876)})
    facts = red_facts({"branch": "w2646", "worktree": str(wt), "end_head": head}, _pr(2646, head), fetch)
    expect("replay of run 48579409876 (#2646): the same file red on Windows and on Linux is ONE check, the branch's "
           "own: GENUINE, never re-queued",
           facts.checks == {check_of(SELFTEST, PRUNE)} and classify_red(facts)[0] == lm.GENUINE, str(facts))


def case_002_a_red_check_the_record_ran_green_is_runner_then_held(expect):
    # The recorded red of pull request #2692: `Windows script self-tests 1/2` fails at its self-test step,
    # test_conflict_brief.py RED, a file the branch (75 files) does not touch and its gate ran GREEN. The other half's
    # verdict file is planted with a red of its own, which this job's red must never read.
    wt, head = _branch("w2692", ("scripts/orchestrator/enqueue.py",))
    _record(wt, head, {CONFLICT_BRIEF_TEST: self_tests.GREEN, PRUNE: self_tests.REUSED})
    jobs = [{"name": "Windows script self-tests 1/2", "conclusion": "failure",
             "steps": [_step(7, WINDOWS_STEP)]}, CI_GATE]
    halves = {
        "test-results-Windows-self-tests-1/self-tests.windows.default.1of2.json": _verdict(
            "windows", {CONFLICT_BRIEF_TEST: self_tests.RED, PRUNE: self_tests.NOT_RUN},
            f"=== SELF-TESTS: RED — 1 of 133 failed: {CONFLICT_BRIEF_TEST} ===", 1, 48789570759, "1/2"),
        "test-results-Windows-self-tests-2/self-tests.windows.default.2of2.json": _verdict(
            "windows", {CONFLICT_BRIEF_TEST: self_tests.NOT_RUN, PRUNE: self_tests.RED},
            "=== SELF-TESTS: RED — planted in the other half ===", 1, 48789570759, "2/2")}
    fetch = _bounce(wt, 48789570759, 2692, jobs, halves)
    facts = red_facts({"branch": "w2692", "worktree": str(wt), "end_head": head}, _pr(2692, head), fetch)
    w, done = _watch(wt, head, "w2692", 2692, fetch)
    expect("replay of run 48789570759 (#2692): a red self-test file the branch does not touch, which its gate ran "
           "GREEN, is RUNNER, re-queued ONCE with no agent woken, and the record keys its cause by the check; the "
           "failed half's verdict file is read, never the other half's",
           facts.checks == {check_of(SELFTEST, CONFLICT_BRIEF_TEST)} and not facts.own
           and classify_red(facts)[0] == lm.RUNNER and "test_conflict_brief.py" in classify_red(facts)[1]
           and w.get("state") == WATCHING and [d for d in done if d[0] == "requeue"] == [("requeue", 2692)]
           and _red_of(2692)["act"] == "requeue"
           and lm.red_causes(_red_of(2692)) == [check_of(SELFTEST, CONFLICT_BRIEF_TEST)],
           f"{facts} {w} {done}")
    # The same check red on another pull request, no fix landed: held for its fix, never re-run.
    wt2, head2 = _branch("w-other", ("docs/x.md",))
    _record(wt2, head2, {CONFLICT_BRIEF_TEST: self_tests.GREEN})
    again = _bounce(wt2, 9302, 2, jobs, {
        "test-results-Windows-self-tests-1/self-tests.windows.default.1of2.json": _verdict(
            "windows", {CONFLICT_BRIEF_TEST: self_tests.RED}, "=== SELF-TESTS: RED ===", 1, 9302, "1/2")})
    w2, done2 = _watch(wt2, head2, "w-other", 2, again)
    expect("the same red check on another pull request with no fix landed is HELD for its fix: not re-queued, the "
           "hold recorded with the check as its cause and the operator alerted (kb/Work PB5483's rule, per check)",
           w2.get("state") == LEFT and "HELD" in w2.get("why", "") and not [d for d in done2 if d[0] == "requeue"]
           and any(d[0] == "alert" for d in done2) and _red_of(2)["act"] == lm.HOLD_FOR_FIX
           and lm.red_causes(_red_of(2)) == [check_of(SELFTEST, CONFLICT_BRIEF_TEST)], f"{w2} {done2}")


def case_003_a_job_that_died_in_machinery_is_infra_named(expect):
    # The recorded red of pull request #2607: `Linux shard 5/16` fails at its second checkout (step 3), and every step
    # that runs after it fails with it; ci-gate's Verdict fails. No test fails.
    wt, head = _branch("w2607", ("docs/x.md",))
    _record(wt, head, None, tooling=False)
    fetch = _bounce(wt, 48405268565, 2607, [
        {"name": "Linux shard 5/16", "conclusion": "failure", "steps": [
            _step(3, "Run actions/checkout@v7"), _step(12, "RepoDrift, this shard"),
            _step(13, "Characterization snapshots (behavior-neutrality gate), this shard"),
            _step(14, "Conformance, this shard"),
            _step(15, "INV-1-strong, this shard (NIST goldens byte-exact at --std 2023 --permissive)"),
            _step(16, "The hosts ran the generated outputs they were handed (ci_plan.py handed)"),
            _step(17, "Upload test results (TRX + shard 1's population listings + harness log)")]},
        CI_GATE], {})
    facts = red_facts({"branch": "w2607", "worktree": str(wt), "end_head": head}, _pr(2607, head), fetch)
    cls, why = classify_red(facts)
    w, done = _watch(wt, head, "w2607", 2607, fetch)
    expect("replay of run 48405268565 (#2607): a job that died at its checkout is INFRA, the reason naming the job and "
           "the step that died; the steps that failed after it are its death's, no check; re-queued once",
           not facts.checks and cls == lm.INFRA and "Linux shard 5/16 at its step 'Run actions/checkout@v7'" in why
           and w.get("state") == WATCHING and [d for d in done if d[0] == "requeue"] == [("requeue", 2607)],
           f"{facts} {why} {w} {done}")


def case_004_a_failed_audit_step_is_runner_or_merge_by_the_record(expect):
    wt, head = _branch("w-audit", ("docs/y.md",))
    _record(wt, head, None, tooling=False)
    att = {"branch": "w-audit", "worktree": str(wt), "end_head": head}
    endings = _bounce(wt, 9401, 3, [
        {"name": "audits (tree)", "conclusion": "failure", "steps": [
            _step(24, "Line endings — LF in every tracked text file, index and checkout (line_endings.py --check)")]},
        CI_GATE], {})
    gate_ran = red_facts(att, _pr(3, head), endings)
    devlog = _bounce(wt, 9402, 3, [
        {"name": "audits (citations)", "conclusion": "failure", "steps": [
            _step(12, "DEVLOG — the landing carries exactly one new, stamped entry file (devlog.py check)")]},
        CI_GATE], {})
    ci_only = red_facts(att, _pr(3, head), devlog)
    expect("a failed audit step is a red check by its audit's name: one the branch's gate ran GREEN is RUNNER; a check "
           "only CI runs (the DEVLOG landing check) is not in the record, MERGE; neither is ever INFRA",
           gate_ran.checks == {check_of(AUDIT, "LINE ENDINGS")} and classify_red(gate_ran)[0] == lm.RUNNER
           and "LINE ENDINGS" in classify_red(gate_ran)[1]
           and ci_only.checks == {check_of(STEP, "audits (citations): DEVLOG — the landing carries exactly one new, "
                                                   "stamped entry file (devlog.py check)")}
           and classify_red(ci_only)[0] == lm.MERGE, f"{gate_ran} {ci_only}")


def case_005_a_self_test_red_with_no_verdict_file_is_unclassified(expect):
    # The red of pull request #2765 as GitHub keeps it: no job of it uploads a verdict file.
    wt, head = _branch("w2765-recorded", (TRAIN_LANE_TEST,))
    _record(wt, head, {TRAIN_LANE_TEST: self_tests.GREEN})
    fetch = _bounce(wt, 49096111159, 2765, [
        {"name": "audits (selftests)", "conclusion": "failure", "steps": [_step(41, SELF_TESTS_STEP)]},
        CI_GATE], {})
    facts = red_facts({"branch": "w2765-recorded", "worktree": str(wt), "end_head": head}, _pr(2765, head), fetch)
    cls, why = classify_red(facts)
    w, done = _watch(wt, head, "w2765-recorded", 2765, fetch)
    expect("a failed self-test step whose job left no verdict file (every run before the file existed) is the red "
           "check `selftest::<job>`: UNCLASSIFIED, saying the files could not be read, never INFRA and never re-queued",
           facts.checks == {check_of(SELFTEST, "audits (selftests)")} and cls == lm.UNCLASSIFIED
           and "no verdict file of the job" in why and w.get("state") == LEFT
           and not [d for d in done if d[0] == "requeue"], f"{facts} {why} {w} {done}")
    # The red of pull request #2692 against a gate record that keeps no verdict file: its self-tests compare nothing.
    wt, head = _branch("w2692-old-record", ("scripts/orchestrator/enqueue.py",))
    _record(wt, head, None)
    fetch = _bounce(wt, 48789570759, 2692, [
        {"name": "Windows script self-tests 1/2", "conclusion": "failure", "steps": [_step(7, WINDOWS_STEP)]},
        CI_GATE], {"test-results-Windows-self-tests-1/self-tests.windows.default.1of2.json": _verdict(
            "windows", {CONFLICT_BRIEF_TEST: self_tests.RED}, "=== SELF-TESTS: RED ===", 1, 48789570759, "1/2")})
    old = red_facts({"branch": "w2692-old-record", "worktree": str(wt), "end_head": head}, _pr(2692, head), fetch)
    expect("a gate record that ran the self-tests and keeps no verdict file of them compares no self-test: a red one "
           "is UNCLASSIFIED, saying so, never RUNNER",
           classify_red(old)[0] == lm.UNCLASSIFIED and "keeps no verdict file" in classify_red(old)[1], str(old))
    # A bounce that keeps no failed jobs: whether a check failed is unknown.
    (wt / gate_host.CI_BOUNCE_RESULTS / queue_facts.BOUNCE_JOBS).unlink()
    unkept = red_facts({"branch": "w2692-old-record", "worktree": str(wt), "end_head": head}, _pr(2692, head), fetch)
    expect("a bounce whose failed jobs are not kept is UNCLASSIFIED, never INFRA on a guess",
           classify_red(unkept)[0] == lm.UNCLASSIFIED and "failed jobs" in classify_red(unkept)[1], str(unkept))


def case_006_the_parts_of_a_red_and_the_old_arms(expect):
    base = RedFacts(run=9501, conclusion="failure", record="000001-r", listed=frozenset({"A.Pass", "A.Skip"}),
                    passed=frozenset({"A.Pass"}), check_record="000001-r",
                    check_listed=frozenset({"selftest::scripts/a.py", "selftest::scripts/linux_only.py", "audit::LINE ENDINGS"}),
                    check_passed=frozenset({"selftest::scripts/a.py", "audit::LINE ENDINGS"}))
    mixed = dataclasses.replace(base, failed=frozenset({"A.Pass"}), checks=frozenset({"selftest::scripts/b.py"}),
                                own=frozenset({"selftest::scripts/b.py"}))
    green = dataclasses.replace(base, failed=frozenset({"A.Pass"}), checks=frozenset({"audit::LINE ENDINGS"}))
    first = dataclasses.replace(base, checks=frozenset({"selftest::scripts/linux_only.py"}))
    timed = dataclasses.replace(base, conclusion="timed_out", checks=frozenset({"selftest::scripts/a.py"}))
    no_rec = dataclasses.replace(base, check_record="", record="", no_record="none covers the head",
                                 checks=frozenset({"selftest::scripts/a.py", "selftest::scripts/b.py"}),
                                 own=frozenset({"selftest::scripts/b.py"}))
    died = dataclasses.replace(base, died="Linux shard 5/16 at its step 'Run actions/checkout@v7'")
    got = {n: classify_red(f) for n, f in {"mixed": mixed, "green": green, "first": first, "timed": timed,
                                           "no record": no_rec, "died": died}.items()}
    expect("the parts of a red: a trx case that ran green beside the branch's own red check is GENUINE, the reason "
           "naming both; a red trx case and a red audit the gate ran green are RUNNER; a check the record lists but "
           "did not run (another system's) is GENUINE; a timed-out run with a red check is classified on the check, "
           "never INFRA; with no record the branch's own check is still GENUINE; a run with no red case and no red "
           "check is INFRA, naming where its job died",
           {n: c for n, (c, _) in got.items()} == {"mixed": lm.GENUINE, "green": lm.RUNNER, "first": lm.GENUINE,
                                                   "timed": lm.RUNNER, "no record": lm.GENUINE, "died": lm.INFRA}
           and "scripts/b.py" in got["mixed"][1] and "A.Pass" in got["mixed"][1]
           and "ran them first" in got["first"][1] and "no gate record" in got["no record"][1]
           and "Run actions/checkout@v7" in got["died"][1], str(got))
    old = {name: classify_red(f)[0] for name, f in {
        "unobserved": RedFacts(unobserved="GitHub unreachable"),
        "timed out": dataclasses.replace(base, conclusion="timed_out", failed=frozenset({"A.Pass"})),
        "no test failed": base,
        "skipped": dataclasses.replace(base, failed=frozenset({"A.Pass", "A.Skip"})),
        "absent": dataclasses.replace(base, failed=frozenset({"A.Pass", "B.New"})),
        "ran green": dataclasses.replace(base, failed=frozenset({"A.Pass"}))}.items()}
    expect("classify_red's arms for trx cases are unchanged by the checks a record keeps",
           old == {"unobserved": lm.UNCLASSIFIED, "timed out": lm.INFRA, "no test failed": lm.INFRA,
                   "skipped": lm.GENUINE, "absent": lm.MERGE, "ran green": lm.RUNNER}, str(old))
    expect("a red check is named for its kb/Work note by its file, its audit or its step",
           [cause_text(c) for c in (check_of(SELFTEST, CONFLICT_BRIEF_TEST), check_of(AUDIT, "LINE ENDINGS"),
                                    check_of(STEP, "ci-gate: The shards' union"), "N.C.Method(x: 1)")]
           == ["test_conflict_brief.py", "LINE ENDINGS", "The shards' union", "Method"])


def case_007_the_live_workflow_holds_the_machinery_rules(expect):
    live = ci_workflow.jobs((selftest_cases.REPO / ll.WORKFLOW).read_text(encoding="utf-8"))
    by = {j.id: j for j in live}

    def shown_as(template: str, values: dict[str, str]) -> str:
        return ll.EXPRESSION.sub(lambda m: values.get(m.group(1), "1"), template)

    def job_name(job: Any, values: dict[str, str] | None = None) -> str:
        return shown_as(ll._unquoted(job.value("name") or job.id), values or {})

    stale = [f"{j}: {s}" for j, names in MACHINERY_STEPS.items() for s in names
             if j not in by or step_kind(live, job_name(by[j]), s).kind != MACHINERY
             or s not in [ll._step_shows(x) for x in by[j].steps if not x.value("uses")]]
    used = {ll._unquoted(s.value("uses") or "").split("@", 1)[0] for j in live for s in j.steps}
    checkouts = [f"{j.id}: {ll._step_shows(s)}" for j in live for s in j.steps
                 if ll._unquoted(s.value("uses") or "").startswith("actions/checkout@")
                 and step_kind(live, job_name(j), shown_as(ll._step_shows(s), {})).kind != MACHINERY]
    expect("every MACHINERY_STEPS entry is a run step of its job that resolves MACHINERY, every MACHINERY_ACTIONS entry "
           "is an action the workflow uses, and every checkout of every job is machinery",
           (stale, sorted(set(MACHINERY_ACTIONS) - used), checkouts), ([], [], []))
    tests = [f"{j.id}: {ll._step_shows(s)}" for j in live for s in j.steps if ll.DOTNET_TEST.search(s.code)
             and step_kind(live, job_name(j), shown_as(ll._step_shows(s), {})).kind != TEST]
    audits = by["audits"]
    names = {n for n, _ in gate_audits.AUDITS}
    wrong = []
    for s in audits.steps:
        scripts = {m.group(1) for m in gate_audits.CI_PYTHON_RE.finditer(s.code)}
        kind = step_kind(live, job_name(audits), shown_as(ll._step_shows(s), {}))
        if scripts and not (kind.kind == SELFTEST or (kind.kind == AUDIT and kind.audit in names)
                            or (kind.kind == STEP and scripts <= set(gate_audits.CI_AUDITS_ELSEWHERE))):
            wrong.append(f"{ll._step_shows(s)}: {kind}")
    expect("every `dotnet test` step is TEST, and every step of the audits job that runs a script is its ONE gate audit "
           "by name, the self-tests, or a check CI alone runs (gate_audits.CI_AUDITS_ELSEWHERE)", (tests, wrong), ([], []))
    dest = root / "live-results"
    found = {}
    for job in (j for j in live if any(ll.SELF_TESTS_RUNNER in s.code for s in j.steps)):
        runs = [s for s in job.steps if ll.SELF_TESTS_RUNNER in s.code]
        uploads = [ll._unquoted(s.input("name") or "") for s in job.steps
                   if ll._unquoted(s.value("uses") or "").split("@", 1)[0] == ll.UPLOAD_ACTION
                   and ll._unquoted(s.input("path") or "").rstrip("/") == self_tests.VERDICT_DIR.as_posix()]
        exprs = sorted(set(ll.EXPRESSION.findall(" ".join([job.value("name") or "", *uploads]))))
        os_name = ll.RUNNER_OS.get((job.value("runs-on") or "").split("-", 1)[0])
        values = {e: os_name if e == "runner.os" and os_name else f"v{i}" for i, e in enumerate(exprs)}
        mine = dest / shown_as(uploads[0], values) / "self-tests.planted.json" if uploads else None
        other = dest / shown_as(uploads[0], {e: v + "x" for e, v in values.items()}) / "self-tests.planted.json" \
            if uploads else None
        for p in (mine, other):
            if p is not None:
                p.parent.mkdir(parents=True, exist_ok=True)
                p.write_text(json.dumps(_verdict("linux", {"scripts/x.py": self_tests.RED}, "x", 1)), encoding="utf-8",
                             newline="\n")
        got = [p for p, _ in job_verdicts(live, job_name(job, values), dest)]
        bound = set(ll.EXPRESSION.findall(job.value("name") or "")) | ({"runner.os"} if os_name else set())
        legs = bool(bound & set(ll.EXPRESSION.findall(uploads[0]))) if uploads else False
        found[job.id] = ([step_kind(live, job_name(job, values), shown_as(ll._step_shows(s), values)).kind
                          for s in runs], mine in got, (other in got) != legs)
        for p in (mine, other):
            if p is not None:
                p.unlink()
    expect("every job of the live workflow that runs the self-tests: its step is SELFTEST, and its verdict file is found "
           "under the artifact its upload names, never under another matrix leg's or another runner OS's",
           found == {"linux-built-self-tests": ([SELFTEST], True, True), "linux-self-tests": ([SELFTEST], True, True),
                     "windows-self-tests": ([SELFTEST], True, True)}, str(found))
    # The Linux and the Windows self-test jobs upload one name template; shard 1 of each is its own job's alone.
    both = {}
    for os_name in ("Linux", "Windows"):
        p = dest / f"test-results-{os_name}-self-tests-1" / "self-tests.planted.json"
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_text(json.dumps(_verdict(os_name.lower(), {"scripts/x.py": self_tests.RED}, "x", 1)), encoding="utf-8",
                     newline="\n")
        both[os_name] = p
    read = {jid: [p.parent.name for p, _ in job_verdicts(live, job_name(by[jid], {"matrix.shard": "1"}), dest)]
            for jid in ("linux-self-tests", "windows-self-tests")}
    for p in both.values():
        p.unlink()
    expect("shard 1 of the Linux self-tests reads the Linux artifact of shard 1 and shard 1 of the Windows self-tests the "
           "Windows one, never each other's", read == {"linux-self-tests": ["test-results-Linux-self-tests-1"],
                                                       "windows-self-tests": ["test-results-Windows-self-tests-1"]},
           str(read))
    expect("a step or a job the workflow does not have is a check that names itself, never machinery; GitHub's own "
           "steps and an action's Post step are machinery",
           [step_kind(live, "audits (views)", "No such step").kind, step_kind(live, "No such job", "Verdict").kind,
            step_kind(live, "ci-gate", "Set up job").kind, step_kind(live, "ci-gate", "Post Run actions/checkout@v7").kind,
            step_kind(live, "ci-gate", "Verdict").kind]
           == [STEP, STEP, MACHINERY, MACHINERY, MACHINERY])


def case_008_a_stopped_job_died_where_it_stopped(expect):
    # No recorded red has one: fixture runs 9601 to 9603, a job stopped while a step ran (its time ran out, or it was
    # cancelled), the step `cancelled` and the job `failure` or `cancelled`.
    wt, head = _branch("w-stop", ("docs/z.md",))
    _record(wt, head, None, tooling=False)
    att = {"branch": "w-stop", "worktree": str(wt), "end_head": head}
    stopped = _bounce(wt, 9601, 4, [
        {"name": "audits (selftests)", "conclusion": "failure", "steps": [_step(41, SELF_TESTS_STEP, "cancelled")]},
        CI_GATE], {})
    facts = red_facts(att, _pr(4, head), stopped)
    cls, why = classify_red(facts)
    w, done = _watch(wt, head, "w-stop", 4, stopped)
    expect("a job stopped while its self-test step ran (its time ran out) died there: INFRA, the reason naming the job, "
           "the step and the stop, never a red check (a verdict never comes from the clock); re-queued once",
           not facts.checks and cls == lm.INFRA and f"audits (selftests) at its step {SELF_TESTS_STEP!r} (cancelled)" in why
           and [d for d in done if d[0] == "requeue"] == [("requeue", 4)], f"{facts} {why} {w} {done}")
    whole = red_facts(att, _pr(5, head), _bounce(wt, 9602, 5, [
        {"name": "Windows script self-tests 1/2", "conclusion": "cancelled", "steps": [_step(7, WINDOWS_STEP, "cancelled")]},
        CI_GATE], {}))
    after = red_facts(att, _pr(6, head), _bounce(wt, 9603, 6, [
        {"name": "audits (tree)", "conclusion": "failure", "steps": [
            _step(24, "Line endings — LF in every tracked text file, index and checkout (line_endings.py --check)"),
            _step(41, SELF_TESTS_STEP, "cancelled")]},
        CI_GATE], {}))
    expect("a job cancelled whole while its step ran is kept and died there, INFRA naming it; a step stopped after a check "
           "failed is that stop's, no check: the red is the failed check's, by the record",
           not whole.checks and classify_red(whole)[0] == lm.INFRA
           and "Windows script self-tests 1/2 at its step" in classify_red(whole)[1]
           and after.checks == {check_of(AUDIT, "LINE ENDINGS")} and classify_red(after)[0] == lm.RUNNER,
           f"{classify_red(whole)} {after.checks} {classify_red(after)}")


def case_009_a_red_check_reaches_the_bounce_finisher_by_name(expect):
    # Fixture run 9701: the branch's own self-test red in `audits (selftests)`, as the review lane's bounce finisher
    # reads it: the watch's record, through the lane's one rule of a BOUNCE stop.
    wt, head = _branch("w-brief", (PRUNE,))
    _record(wt, head, {PRUNE: self_tests.GREEN})
    fetch = _bounce(wt, 9701, 7, [
        {"name": "audits (selftests)", "conclusion": "failure", "steps": [_step(41, SELF_TESTS_STEP)]},
        CI_GATE], {"test-results-Linux-audits-selftests/self-tests.linux.default.json": _verdict(
            "linux", {PRUNE: self_tests.RED}, f"=== SELF-TESTS: RED — 1 of 1 failed: {PRUNE} ===", 1, 9701)})
    w, done = _watch(wt, head, "w-brief", 7, fetch)
    att = {"id": "000007-20261213T100000Z-w-brief", "branch": "w-brief", "rc": 0, "pr": 7, "end_head": head,
           "log": str(coord_dir / "w-brief.log"), "watch": w}
    stop = ll.bounce_stop({"name": "w-brief", "state": "BOUNCED", "tip": head}, [att])
    brief = review_lane.bounce_brief(stop, str(wt)) if stop is not None else ""
    expect("a red whose red check is the branch's own self-test ends the watch at a BOUNCE stop, the review lane's bounce "
           "finisher's, and its brief quotes the red's class and why with the check by name (`selftest::<path>`)",
           stop is not None and not stop.held and ll.BOUNCE_FINISHER in w.get("why", "")
           and f"GENUINE: 1 red check(s) the branch itself adds or changes ({check_of(SELFTEST, PRUNE)})" in brief
           and not [d for d in done if d[0] == "requeue"], f"{stop} {w} {brief}")


def case_010_a_red_s_why_reaches_the_finisher_whole(expect):
    # Fixture run 9702: three of the branch's own self-tests red at once, their paths together longer than a log line.
    long = [f"scripts/selftests/orchestrator/land_lane/test_a_red_check_whose_path_is_long_enough_to_matter_{n}.py"
            for n in ("one", "two", "three")]
    wt, head = _branch("w-long", tuple(long))
    _record(wt, head, {f: self_tests.GREEN for f in long})
    fetch = _bounce(wt, 9702, 8, [
        {"name": "audits (selftests)", "conclusion": "failure", "steps": [_step(41, SELF_TESTS_STEP)]},
        CI_GATE], {"test-results-Linux-audits-selftests/self-tests.linux.default.json": _verdict(
            "linux", {f: self_tests.RED for f in long}, "=== SELF-TESTS: RED — 3 of 3 failed ===", 1, 9702)})
    w, done = _watch(wt, head, "w-long", 8, fetch)
    att = {"id": "000008-20261213T100000Z-w-long", "branch": "w-long", "rc": 0, "pr": 8, "end_head": head,
           "log": str(coord_dir / "w-long.log"), "watch": w}
    stop = ll.bounce_stop({"name": "w-long", "state": "BOUNCED", "tip": head}, [att])
    brief = review_lane.bounce_brief(stop, str(wt)) if stop is not None else ""
    names = [check_of(SELFTEST, f) for f in long]
    expect("a red's why is kept whole in the watch's record and the landing record, so the bounce finisher's brief "
           "quotes every red check it names, three long paths included (a cut belongs only to a line the lane prints)",
           len(", ".join(names)) > 240 and stop is not None and all(n in brief for n in names)
           and all(n in _red_of(8)["why"] for n in names), f"{brief} {_red_of(8)}")


def case_011_a_check_has_one_spelling_the_probe_s(expect):
    """The landing lane's red checks and the train lane's search name a check with one function, so a red check of a
    merge-group run reads back by the probe's own reader, head by head."""
    devlog = "DEVLOG — the landing carries exactly one new, stamped entry file (devlog.py check)"
    endings = "Line endings — LF in every tracked text file, index and checkout (line_endings.py --check)"
    jobs = (queue_facts.FailedJob("audits (selftests)", "failure", (queue_facts.FailedStep(5, SELF_TESTS_STEP, "failure"),)),
            queue_facts.FailedJob("audits (citations)", "failure", (queue_facts.FailedStep(3, devlog, "failure"),
                                                                    queue_facts.FailedStep(4, endings, "failure"))))
    shape = ci_workflow.jobs(WORKFLOW_RECORDED)
    kinds = {s.name: step_kind(shape, j.name, s.name).kind for j in jobs for s in j.steps}
    spelled = sorted(c for c, _ in ll.red_checks(jobs, WORKFLOW_RECORDED, pathlib.Path("no-results"), False).files)
    expect("the lane has no spelling of its own: the function is the probe's, and a failed step's check kind is a head of it",
           not hasattr(ll, "check_name") and not any(hasattr(ll, n) for n in ("AUDIT", "SELFTEST", "STEP"))
           and set(kinds.values()) <= {*probe.HEADS, MACHINERY, TEST}, str(kinds))
    expect("each red check of a run reads back by the probe's reader, its head one of the probe's",
           bool(spelled) and all(probe.split(c)[0] in probe.HEADS and probe.check_of(*probe.split(c)) == c for c in spelled),
           str(spelled))
    groups = probe.by_assembly(["Unit::N.T.Fail", *spelled])
    expect("the probe starts a host for an assembly's cases only: a head that names no assembly gets none",
           probe.hosted(groups) == {"Unit": ["N.T.Fail"]} and set(groups) - {"Unit"} <= set(probe.HEADS), str(groups))


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
