#!/usr/bin/env python3
"""Cases of the review lane's BOUNCE finisher (DESIGN-landing-pipeline.md section 7.4, the BOUNCED row): a pull request
the landing lane queued whose queue watch ended at a merge-group red it does not re-queue is a BOUNCE stop
(land_lane.bounce_stop), and the review lane starts ONE finisher for it per head, a train's branch as any other's,
briefed by the bounce's own record. The recorded bounce of pull request #2765 is replayed from its landing attempt's
record: at its first red, which the lane re-queued, nothing starts and the branch is the queue watch's; at its second,
the review lane's next tick starts ONE bounce finisher on the TRAIN's branch, its prompt carrying the watch's record
verbatim (each red's run, class and why, read from the record) and where the failed run's results are, and collects
nothing; the tick after starts none; the enqueue unit is offered none of it. The stop's recovery exhausted (two
finishers that ended with the head unchanged) is a BOUNCE hold that parks no train. A red HELD for its cause's fix
starts none, and a DIRTY or foreseen bounce starts the conflict finisher and only that. Under a stop and above the quota
line none starts. A finisher that moves the head is published and its new tip reviewed.
Run: python scripts/self_tests.py --only scripts/selftests/orchestrator/land_lane/test_bounced_train.py"""
from __future__ import annotations

import copy
import json
import sys
from typing import Any

import selftest_cases
from standard_streams import ensure_utf8

import fixtures
import coord
import gate_host
import landing_driver
import landing_measure as lm
from pipeline import owner
import review_lane as rl
import train

ll = selftest_cases.subject(__file__)   # scripts/orchestrator/land_lane.py

#: The recorded bounce: the landing attempt of `train-20261213T083925Z` (`<coord>/land-lane/attempts/<ATTEMPT>.json`), which
#: queued pull request #2765; the train's report (its wave, its members at the tips it merged, its gate); its queue
#: watch at each of the merge group's two reds (`FIRST`: the watch after the first, which the lane re-queued, as the
#: lanes' log line of that tick reads it; `SECOND`: the record as it stands, the watch ended at the second red); the
#: survey's row of the branch and the provenance marker of the failed run's results in the train's worktree
#: (`TestResults/ci-bounce/SOURCE.txt`). Real kb/Work ids are dropped or replaced by PB1, PB2.
ATTEMPT = "001667-20261213T095818Z-train-20261213T083925Z"
TRAIN, WAVE, GATE = "20261213T083925Z", 20262486, "GREEN at 2221ddb731df: run 000003-20261213T093857Z"
MEMBERS = {"w20262477b-gate": "cd41ab028404", "w20262479a-locate": "83a9519ba27c"}
HEAD, END_HEAD = "2221ddb731df087419f8d622af91b682d53d6968", "598d178d493fb534afe96b64a0181071a93f22be"
RED1 = {"run": 49096111159, "class": "INFRA",
        "why": "no test failed in merge-group run 49096111159: a job died before or outside its tests",
        "act": "requeue-bounce", "ok": True, "removed": "failed_checks at 2026-12-13T10:17:53Z",
        "at": "2026-12-13T10:21:58+00:00"}
RED2 = {"run": 49097895286, "class": "INFRA",
        "why": "no test failed in merge-group run 49097895286: a job died before or outside its tests",
        "act": "finisher", "ok": True, "removed": "failed_checks at 2026-12-13T10:38:34Z",
        "at": "2026-12-13T10:41:25+00:00"}
FIRST = {"state": "watching",
         "why": "pull request #2765 is BOUNCED (failed_checks at 2026-12-13T10:17:53Z) — INFRA: no test failed in "
                "merge-group run 49096111159: a job died before or outside its tests; re-queued once by the landing lane, "
                "no agent woken",
         "pr": 2765, "at": "2026-12-13T10:21:58+00:00", "reds": [RED1]}
SECOND = {"state": "left",
          "why": "pull request #2765 is BOUNCED (failed_checks at 2026-12-13T10:38:34Z) — INFRA: no test failed in "
                 "merge-group run 49097895286: a job died before or outside its tests; the second red of a landing the "
                 "lane already re-queued: the enqueue unit's finisher",
          "pr": 2765, "at": "2026-12-13T10:41:25+00:00", "queued_at": "2026-12-13T10:38:38+00:00", "reds": [RED1, RED2]}
ROW = {"content": "UNLANDED", "lead": "PB1", "finisher": False, "foreseen": [],
       "why": "pull request #2765 was removed from the merge queue (failed_checks at 2026-12-13T10:38:34Z; "
              "https://github.com/WiseOwlSoftware/COBOL/pull/2765): ONE finisher fixes the branch and returns DONE; its new "
              "tip is reviewed before enqueue.py land takes it"}
SOURCE = ("GitHub Actions run 49097895286 (merge group of pull request #2765, failure, 2026-12-13T10:23:00Z); fetched by "
          "queue_facts.fetch_bounce_results\n")


class _World(fixtures.TrainStop):
    """The recorded bounce, planted (fixtures.TrainStop: the train, its members and the review lane's collaborators):
    the landing attempt that queued the pull request (ENQUEUED, exit 0, uncollected), its queue watch as `watch` reads,
    the failed run's results marker in the worktree, and the survey's BOUNCED row at the head the attempt queued."""

    def __init__(self, name: str, watch: dict[str, Any], **row: Any) -> None:
        super().__init__(name, TRAIN, WAVE, GATE, MEMBERS)
        self.attempt = self.adir / f"{ATTEMPT}.json"
        self.attempt.write_text(json.dumps({
            "id": ATTEMPT, "branch": self.branch, "head": HEAD, "worktree": str(self.wt), "why": "first attempt",
            "log": str(self.adir / f"{ATTEMPT}.log"), "started": "2026-12-13T09:58:18+00:00", "collected": False, "rc": 0,
            "ended": "2026-12-13T10:02:19+00:00", "end_head": END_HEAD, "verdict": "ENQUEUED", "pr": 2765,
            "watch": watch}), encoding="utf-8", newline="\n")
        results = self.wt / gate_host.CI_BOUNCE_RESULTS
        (results / "test-results-Linux-shard-1").mkdir(parents=True)
        (results / "SOURCE.txt").write_text(SOURCE, encoding="utf-8", newline="\n")
        self.results = results
        self.survey(END_HEAD, "BOUNCED", **{**ROW, **row})

    def watch(self, watch: dict[str, Any]) -> None:
        """The queue watch's next reading, written into the attempt record as the landing tick writes it."""
        coord.write_json(self.attempt, {**coord.read_json(self.attempt, {}), "watch": watch})

    def record(self) -> dict[str, Any]:
        return coord.read_json(self.attempt, {})

    def stop(self) -> Any:
        """The row's BOUNCE stop by the landing lane's one rule (land_lane.bounce_stop), or None."""
        rows = json.loads(ll.survey_path(self.c).read_text(encoding="utf-8"))["rows"]
        return ll.bounce_stop(rows[0], [self.record()])

    def paths(self) -> list[tuple[str, str]]:
        """The driver's paths in flight for the train's branch, in the lane whose survey the world wrote: (step, why)."""
        return [(p.step, p.why) for p in landing_driver.paths(self.c, owner.mine(self.c)) if p.path == self.branch]

    def unit_work(self) -> list[str]:
        """What the enqueue unit is offered (land_lane.agent_work and review_lane.agent_work)."""
        return [*ll.agent_work(self.c).reasons, *rl.agent_work(self.c)]


def _held(watch: dict[str, Any]) -> dict[str, Any]:
    """`watch` with its last red HELD for its cause's fix (`bounce_step`'s HOLD_BOUNCE, recorded hold-for-fix)."""
    held = copy.deepcopy(watch)
    held["reds"][-1]["act"] = lm.HOLD_FOR_FIX
    return held


def case_000_the_first_red_of_2765_which_the_lane_re_queued_starts_no_finisher(expect):
    w = _World("bounce-first-red", copy.deepcopy(FIRST))
    expect("at the first red the lane re-queued, the watch still reads: no BOUNCE stop", w.stop() is None, f"{w.stop()}")
    expect.equal("the driver reads the branch as the queue watch's path", [s for s, _ in w.paths()], ["merge watch"])
    expect("the review lane's tick starts no finisher", w.tick() == [], f"{w.said}")
    expect("the enqueue unit is offered no bounce of it (the watch is the lane's), only the queued attempt's leads and "
           "record", not [x for x in w.unit_work() if x.startswith("bounced:")]
           and any(x.startswith("landed by the lane") and w.branch in x for x in w.unit_work()), f"{w.unit_work()}")


def case_001_the_second_red_of_2765_starts_one_bounce_finisher_on_the_train_s_branch(expect):
    w = _World("bounce-second-red", copy.deepcopy(FIRST))
    expect("the first red starts none", w.tick() == [], f"{w.said}")
    w.watch(copy.deepcopy(SECOND))
    stop = w.stop()
    expect("the second red ends the watch at a BOUNCE stop: the red the watch recorded last, not held",
           stop is not None and stop.red == RED2 and not stop.held and stop.attempt["id"] == ATTEMPT, f"{stop}")
    due = w.paths()
    expect("the driver reads the stop as a path in flight: its bounce finisher is due",
           [s for s, _ in due] == ["finish"] and "#2765" in due[0][1] and str(RED2["run"]) in due[0][1], f"{due}")
    work = w.unit_work()
    expect("the enqueue unit is offered no bounce (the review lane's), still the queued attempt's leads and record",
           not [x for x in work if x.startswith("bounced:")]
           and any(x.startswith("landed by the lane") and w.branch in x for x in work), f"{work}")
    started = w.tick()
    expect("the tick after the second red starts ONE bounce finisher, a cobol-finisher on the train's branch at the head "
           "the attempt queued",
           [(rl.kind_of(j), j.subject, j.head, (j.argv or [])[3]) for j in started]
           == [(rl.BOUNCE, w.branch, END_HEAD, "cobol-finisher")], f"{started} {w.said}")
    prompt = (fixtures.pathlib.Path(str(started[0].brief)).read_text(encoding="utf-8") if started else "")
    rec = w.record()
    reds = [f"- run {r['run']}; {r['removed']}; {r['class']}: {r['why']}; {r['act']}" for r in rec["watch"]["reds"]]
    expect("its prompt is the bounce's own record, verbatim: the attempt and its pull request, the watch's last reading, "
           "and each red's run, removal, class, why and act, read from the record",
           "BOUNCE FINISHER" in prompt and f"landing attempt {ATTEMPT} queued pull request #2765 at {END_HEAD}" in prompt
           and f"its queue watch ended left at {SECOND['at']}: {SECOND['why']}" in prompt
           and all(line in prompt for line in reds), prompt[-2500:])
    expect("... and where the failed run's results are, whose they are by their marker, and how to read the failed job; "
           "the finisher fixes the train's own branch",
           f"The failed run's test results: {w.results}" in prompt
           and f"it holds merge-group run {RED2['run']}'s results." in prompt
           and f"`gh run view {RED2['run']} --log-failed`" in prompt and "fixed on the train's own branch" in prompt,
           prompt[-1200:])
    expect("starting it collects nothing: the ENQUEUED attempt's leads and record stay the unit's",
           w.record().get("collected") is False and w.untouched(), f"{w.record()}")
    expect("the tick after it starts none: its bounce finisher runs",
           w.tick() == [] and any("its bounce finisher" in s and "is running" in s for s in w.said), f"{w.said}")


def case_002_the_stop_s_recovery_exhausted_is_a_bounce_hold_that_parks_no_train(expect):
    w = _World("bounce-held", copy.deepcopy(SECOND))
    expect.equal("while the train stands BOUNCED it carries its members: the planner offers them to no other train",
                 w.offered(END_HEAD), ([], sorted(MEMBERS)))
    first = w.tick()
    w.end(first[0], END_HEAD)           # the finisher ended with the head unchanged (a runner's red, no commit)
    second = w.tick()
    expect("a bounce finisher that ended with the head unchanged is started once more at the same head",
           [rl.kind_of(j) for j in second] == [rl.BOUNCE] and "again" in second[0].why, f"{w.said}")
    w.end(second[0], END_HEAD)
    expect("the second one that ends with the head unchanged exhausts the stop's recovery: no third finisher, a BOUNCE "
           "hold at the head",
           w.tick() == [] and [(h["branch"], h["kind"], h["head"]) for h in coord.review_lane_holds(w.c)]
           == [(w.branch, rl.BOUNCE, END_HEAD)], f"{w.said}")
    expect("the hold PARKS NOTHING: the train's report and its members' reports stand, nothing shelved, and the planner "
           "still offers its members to no other train",
           w.untouched() and w.offered(END_HEAD) == ([], sorted(MEMBERS)), f"{w.offered(END_HEAD)} {w.said}")
    expect("the held branch is no path in flight, and the hold is the unit's or the operator's to read",
           w.paths() == [] and any(x.startswith("review lane holds:") and w.branch in x for x in w.unit_work()),
           f"{w.paths()} {w.unit_work()}")
    expect("a later tick starts nothing and holds nothing twice",
           w.tick() == [] and len(coord.review_lane_holds(w.c)) == 1 and w.untouched(), f"{w.said}")


def case_003_a_red_held_for_its_cause_s_fix_starts_no_finisher(expect):
    w = _World("bounce-hold-for-fix", _held(SECOND))
    stop = w.stop()
    expect("a red the watch HELD for its cause's fix is a held BOUNCE stop", stop is not None and stop.held, f"{stop}")
    expect("it starts no finisher, is no path in flight and is offered to no enqueue unit (the operator's alert)",
           w.tick() == [] and w.paths() == [] and not [x for x in w.unit_work() if x.startswith("bounced:")]
           and not coord.review_lane_holds(w.c), f"{w.said} {w.paths()} {w.unit_work()}")


def case_004_a_dirty_or_foreseen_bounce_starts_the_conflict_finisher_and_only_that(expect):
    for name, row in (("dirty", {"conflicts": True}), ("foreseen", {"foreseen": ["train-20261213T000000Z"]})):
        w = _World(f"bounce-{name}", copy.deepcopy(SECOND), **row)
        started = w.tick(brief_for=lambda b: "the conflict brief")
        expect(f"a {name} bounce is no BOUNCE stop", w.stop() is None, f"{w.stop()}")
        expect(f"a {name} bounce starts ONE conflict finisher and no bounce finisher, collecting nothing",
               [(rl.kind_of(j), j.subject) for j in started] == [(rl.CONFLICT, w.branch)]
               and w.record().get("collected") is False, f"{started} {w.said}")


def case_005_no_bounce_finisher_starts_under_a_stop_or_above_the_quota_line(expect):
    w = _World("bounce-guards", copy.deepcopy(SECOND))
    for what, plant in (("the loop's STOP", lambda: fixtures.person_stop(w.c / "STOP")),
                        ("the owner's global stop", lambda: fixtures.person_stop(coord.global_stop(str(w.c)))),
                        ("the loop's fleet stop, as its live supervisor writes it", lambda: fixtures.live_fleet_stop(w.c))):
        stop = plant()
        expect(f"no bounce finisher starts under {what}", w.tick() == [] and "no agent starts" in w.said[-1], f"{w.said}")
        stop.unlink()
    expect("none starts above the quota line (a budget decision other than go)",
           w.tick("hold-day") == [] and "budget decision hold-day" in w.said[-1], f"{w.said}")
    expect("... and the stop waits for the next tick the guards pass: one bounce finisher then",
           [rl.kind_of(j) for j in w.tick()] == [rl.BOUNCE], f"{w.said}")


def case_006_a_bounce_finisher_s_new_tip_is_published_and_reviewed(expect):
    w = _World("bounce-published", copy.deepcopy(SECOND))
    job = w.tick()[0]
    moved = "c" * 40
    w.end(job, moved)
    w.survey(moved, "WAITING FOR REVIEW")   # the finisher's commit: no review covers the branch's new tip
    started = w.tick(origin=rl.Publication(rl.AHEAD, END_HEAD))
    done = rl.jobs.get(w.c, job.id)
    expect("a bounce finisher that moved the head and left origin behind it is pushed by the lane (a fast-forward)",
           w.pushes == [(w.branch, moved)] and done is not None and done.published == "pushed by the lane",
           f"{w.pushes} {done}")
    expect("its new tip is reviewed: the same tick starts the branch's reviewer at it, and no second bounce finisher",
           [(rl.kind_of(j), j.head) for j in started] == [(rl.REVIEW, moved)], f"{started} {w.said}")
    expect("the train still stands", w.untouched() and not list(w.rdir.glob(f"*{train.SHELVED}")))


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
