#!/usr/bin/env python3
"""Cases of land_lane.py's exit 6 and the review lane's REFUSAL finisher (DESIGN-landing-pipeline.md section 7.4, the
STOPPED row): a released train that a landing check refuses is STOPPED like any other branch, never dissolved for it.
Each of the three recorded refusals is replayed from its landing attempt's record and log (`REFUSALS`): the runner
records the stop and leaves the train's report and its members' reports as they are; the review lane's next tick starts
ONE refusal finisher on the TRAIN's branch, briefed by the refusing check's own lines, and collects the attempt; the tick
after starts none, and the driver in OBSERVE runs no review step. Under a stop and above the quota line no finisher
starts. The stop's recovery exhausted (two finishers that ended with the head unchanged) holds the branch and PARKS the
train, and the planner offers its members to the next train. A finisher that moves the head is published and its new tip
reviewed.
Run: python scripts/self_tests.py --only scripts/selftests/orchestrator/land_lane/test_refused_train.py"""
from __future__ import annotations

import datetime as dt
import json
import sys
from pathlib import Path

import selftest_cases
from standard_streams import ensure_utf8

import fixtures
from fixtures import fresh
from scratch_repo import ScratchRepo
import coord
import landing_driver
import owner
import reports
import review_lane as rl
import train
import verdict_line

ll = selftest_cases.subject(__file__)   # scripts/orchestrator/land_lane.py

#: Every planted report is account lane `operator`'s, and so is the reading account.
ACCOUNTS = owner.Accounts("operator", (), {}.get)

#: The three recorded refusals of released GREEN trains, by landing attempt: the attempt's record
#: (`<coord>/land-lane/attempts/<id>.json`: its verdict), its log (`<coord>/logs/land-lane-<id>.log`, from the first
#: enqueue line the log keeps whole: the runner's own end-of-run lines overwrite the log's head) and the train's report
#: (its wave, its members at the tips it merged, its gate). Real kb/Work ids are replaced by PB1, PB2, PB3. `refusing`:
#: the refusing check's own lines, the ones the finisher's brief quotes (none: the refusal ran no check); `passing`: a
#: line of the log the brief must not quote.
REFUSALS = {
    "001657-20261213T002742Z-train-20261212T190414Z": {
        "train": "20261212T190414Z", "wave": 20262475, "gate": "GREEN: run 000001-20261212T190601Z",
        "members": {"worktree-wf_6973dfb2-66e-4": "ae5bcc65cbc5", "worktree-wf_cec18d93-c6d-1": "3b684f1076a8",
                    "worktree-wf_85141e9a-3cd-1": "48789681dcba", "worktree-wf_62226f5a-960-2": "0de2e8965f7c"},
        "log": [
            "enqueue: fe403a724110 is covered by the GREEN local gate run 000003-20261213T000455Z at fe403a724110; the "
            "merge with main is the merge queue's to test (the landing gates nothing, kb/Work PB2)",
            "-- enqueue: landing check devlog.py check",
            "=== DEVLOG CHECK: PASS (1 new entry: ## Entry 4722 — 2026-12-12 16:28 PST — PB1: a record-less FORMAT file "
            "formats) ===",
            "-- enqueue: landing check landing_check.py",
            "=== LANDING CHECK: PASS (0 stop(s), 0 warning(s)) ===",
            "-- enqueue: landing check work.py check",
            "✓ 6080 work items, all well-formed",
            "-- enqueue: landing check rename_diagnostic_prefix.py --check",
            "=== DIAGNOSTIC PREFIX: GREEN — 60824 tracked path(s), none spells a code with the former prefix ===",
            "-- enqueue: landing check rename_retired_names.py --check",
            "=== RETIRED NAMES: GREEN — 60824 tracked path(s), none spells a retired name ===",
            "-- enqueue: landing check code_read_landing.py",
            "code_read_landing: no stored code read names code this change moves or rule text this change changes",
            "-- enqueue: landing check edges_landing.py",
            "=== EDGES LANDING: GREEN — no tolerated row gains a pair at an unchanged census key "
            "(13e8d73c3d815457c3a5a6859aa3291108847c24..3c04fa9754d9023497dbea80ca8121b4ea7893a2) ===",
            "-- enqueue: landing check comment_history.py added",
            "=== COMMENT HISTORY ADDED: GREEN — 0 mark(s) on lines 3c04fa9754d9023497dbea80ca8121b4ea7893a2 adds or "
            "changes in 36 file(s) since its merge-base with 13e8d73c3d815457c3a5a6859aa3291108847c24 (kb/Work PB3) ===",
            "-- enqueue: landing check coverage.py --check",
            "=== CONFORMANCE SUITE: RED — 3 refusal(s) over 11993 test(s) ===",
            "=== POINTS 85: STALE — generate.py refuses the tree; run `generate.py --check` and fix it first ===",
            "⛔ enqueue: coverage.py --check refused this landing (above) — nothing pushed, nothing opened.",
            verdict_line.render("NOT QUEUED (exit 6, above)", "train-20261212T190414Z"),
        ],
        "verdict": "NOT QUEUED (exit 6, above)",
        "refusing": ["=== CONFORMANCE SUITE: RED — 3 refusal(s) over 11993 test(s) ===",
                     "=== POINTS 85: STALE — generate.py refuses the tree; run `generate.py --check` and fix it first ==="],
        "passing": "=== LANDING CHECK: PASS (0 stop(s), 0 warning(s)) ===",
    },
    "001658-20261213T005713Z-train-20261212T220115Z": {
        "train": "20261212T220115Z", "wave": 20262478, "gate": "GREEN: run 000002-20261212T233734Z",
        "members": {"w20262477a-lanes": "380d03fe70c4", "worktree-wf_b67b516c-edd-5": "95cd2eca2316",
                    "worktree-wf_a12e6688-8e0-1": "af2040d98802"},
        "log": [
            "enqueue: 3629a1d0df6c is covered by the GREEN local gate run 000003-20261213T003829Z at 3629a1d0df6c; the "
            "merge with main is the merge queue's to test (the landing gates nothing, kb/Work PB2)",
            "-- enqueue: landing check devlog.py check",
            "=== DEVLOG CHECK: PASS (1 new entry: ## Entry 4723 — 2026-12-12 16:57 PST — The train lane's state machine: "
            "one journ) ===",
            "-- enqueue: landing check landing_check.py",
            "=== LANDING CHECK: PASS (0 stop(s), 0 warning(s)) ===",
            "-- enqueue: landing check work.py check",
            "✓ 6081 work items, all well-formed",
            "-- enqueue: landing check rename_diagnostic_prefix.py --check",
            "=== DIAGNOSTIC PREFIX: GREEN — 60855 tracked path(s), none spells a code with the former prefix ===",
            "-- enqueue: landing check rename_retired_names.py --check",
            "=== RETIRED NAMES: GREEN — 60855 tracked path(s), none spells a retired name ===",
            "-- enqueue: landing check code_read_landing.py",
            "code_read_landing: no stored code read names code this change moves or rule text this change changes",
            "-- enqueue: landing check edges_landing.py",
            "=== EDGES LANDING: GREEN — no tolerated row gains a pair at an unchanged census key "
            "(cb55149c0a0ddf8f36b751d0e6b10e7843f7242c..23c0bcbb1bca206b8031fa32eaffc28fe2b8203d) ===",
            "-- enqueue: landing check comment_history.py added",
            "=== COMMENT HISTORY ADDED: GREEN — 0 mark(s) on lines 23c0bcbb1bca206b8031fa32eaffc28fe2b8203d adds or "
            "changes in 42 file(s) since its merge-base with cb55149c0a0ddf8f36b751d0e6b10e7843f7242c (kb/Work PB3) ===",
            "-- enqueue: landing check coverage.py --check",
            "=== CONFORMANCE SUITE: RED — 2 refusal(s) over 12000 test(s) ===",
            "=== POINTS 85: STALE — generate.py refuses the tree; run `generate.py --check` and fix it first ===",
            "⛔ enqueue: coverage.py --check refused this landing (above) — nothing pushed, nothing opened.",
            verdict_line.render("NOT QUEUED (exit 6, above)", "train-20261212T220115Z"),
        ],
        "verdict": "NOT QUEUED (exit 6, above)",
        "refusing": ["=== CONFORMANCE SUITE: RED — 2 refusal(s) over 12000 test(s) ===",
                     "=== POINTS 85: STALE — generate.py refuses the tree; run `generate.py --check` and fix it first ==="],
        "passing": "✓ 6081 work items, all well-formed",
    },
    "001666-20261213T081048Z-train-20261213T002418Z": {
        "train": "20261213T002418Z", "wave": 20262479, "gate": "GREEN: run 000001-20261213T002743Z",
        "members": {"w20262477c-pins": "03b76de1e265"},
        "log": [
            "the merge with main is the merge queue's to test (the landing gates nothing, kb/Work PB2)",
            verdict_line.render("NO ENTRY — the branch adds no single stamped DEVLOG entry to title its pull request",
                                "train-20261213T002418Z"),
        ],
        "verdict": "NO ENTRY — the branch adds no single stamped DEVLOG entry to title its pull request",
        "refusing": [],
        "passing": "the merge with main is the merge queue's to test",
    },
}


class _World:
    """One recorded refusal, planted: the train's worktree (a scratch repository), its RELEASED report and its members'
    READY reports at the tips the train merged, the attempt record whose argv prints the recorded log and exits 6, and
    the review lane's collaborators (a recording launcher, liveness, the worktrees' tips, origin's publication): no
    agent, no GitHub, no git but the worktree's own."""

    def __init__(self, name: str, attempt: str) -> None:
        fixtures.world()
        rec = REFUSALS[attempt]
        self.c, self.rec, self.branch = fresh(name), rec, f"train-{rec['train']}"
        self.rdir = coord.reports_dir(str(self.c))
        self.rdir.mkdir(parents=True)
        repo = ScratchRepo.init(fixtures.root / f"wt-{name}")
        repo.commit("the train's tip", allow_empty=True)
        self.wt = repo.path
        self.members: dict[Path, str] = {}
        ready = []
        for k, (member, tip) in enumerate(rec["members"].items(), start=1):
            p = self.rdir / f"w1{'abcd'[k - 1]}-PB{k}-report.md"
            text = (f"READY\n# PB{k}\n**Status:** READY · **branch:** `{member}` · **HEAD:** `{tip}` · **account:** "
                    f"`operator`\n\n## Rule\nx\n")
            p.write_text(text, encoding="utf-8", newline="\n")
            self.members[p] = text
            ready.append(train.Ready(member, reports.parse_report(p), tip, "operator"))
        rname, rtext = train.train_report(rec["train"], self.branch, str(self.wt), "d" * 40, "e" * 40, rec["wave"], "PB1",
                                          1, ready, {})
        self.report = self.rdir / rname[:-len(train.PENDING)]
        self.report_text = rtext.replace(train.GATE_PLACEHOLDER, rec["gate"])
        self.report.write_text(self.report_text, encoding="utf-8", newline="\n")
        adir = ll.lane_dir(self.c) / ll.ATTEMPTS
        adir.mkdir(parents=True)
        self.attempt = adir / f"{attempt}.json"
        data = ("\r\n".join(rec["log"]) + "\r\n").encode("utf-8").hex()   # the recorded log: UTF-8, CRLF
        argv = [sys.executable, "-c", f"import sys; sys.stdout.buffer.write(bytes.fromhex('{data}')); "
                                      "sys.stdout.flush(); raise SystemExit(6)"]
        self.attempt.write_text(json.dumps({"id": attempt, "branch": self.branch, "head": repo.git("rev-parse", "HEAD"),
                                            "worktree": str(self.wt), "argv": argv,
                                            "log": str(adir / f"{attempt}.log")}), encoding="utf-8", newline="\n")
        self.tips: dict[str, str] = {}
        self.live: set[int] = set()
        self.said: list[str] = []
        self.pids = iter(range(70000, 80000))
        self.pushes: list[tuple[str, str]] = []

    def refuse(self) -> tuple[int, dict]:
        """The landing attempt's end: the runner runs the recorded landing and records its outcome."""
        rc = ll.run_attempt(self.attempt)
        return rc, coord.read_json(self.attempt, {})

    def survey(self, tip: str, state: str = "STOPPED") -> None:
        """The landing tick's survey: the train's branch at `tip` (STOPPED: a report and a CLEAN review cover it and the
        lane's attempt at the tip ended exit 6)."""
        self.tips[str(self.wt)] = tip
        row = {"name": self.branch, "state": state, "content": "UNIQUE", "tip": tip, "worktree": str(self.wt),
               "why": "", "lead": None, "report": str(self.report), "conflicts": False}
        coord.write_json(ll.survey_path(self.c), {"at": dt.datetime.now(dt.timezone.utc).isoformat(timespec="seconds"),
                                                  "rows": [row], "landing_order": []})

    def start(self, argv: list[str], log: Path) -> int:
        pid = next(self.pids)
        self.live.add(pid)
        return pid

    def tick(self, budget: str = "go", origin: rl.Publication | None = None) -> list[dict]:
        """One review lane tick: -> the runs it started."""
        before = {r["id"] for r in rl.runs(self.c)}
        rl.tick(self.c, Path("repo"), budget=lambda: budget, start=self.start, alive=lambda r: r.get("pid") in self.live,
                tip=self.tips.get, publication_of=lambda wt, b, t: origin or rl.Publication(rl.PUSHED, t),
                push=lambda wt, b, t: self.pushes.append((b, t)), now=dt.datetime.now(dt.timezone.utc),
                say=self.said.append)
        return [r for r in rl.runs(self.c) if r["id"] not in before]

    def end(self, run: dict, end_head: str) -> None:
        """The finisher's runner records its end (rc 0) at `end_head`."""
        self.live.discard(run.get("pid"))
        ll.update(run, {"rc": 0, "ended": dt.datetime.now(dt.timezone.utc).isoformat(timespec="seconds"),
                        "end_head": end_head, "verdict": None})

    def untouched(self) -> bool:
        """The train's released report and every member's report stand as planted, and nothing is shelved."""
        return (self.report.is_file() and self.report.read_text(encoding="utf-8") == self.report_text
                and all(p.read_text(encoding="utf-8") == text for p, text in self.members.items())
                and not list(self.rdir.glob(f"*{train.SHELVED}")))


def _replay(attempt: str) -> list[tuple[str, bool, str]]:
    """The recorded refusal `attempt`, replayed through the runner, the driver's path records and two review lane ticks:
    -> (label, held, detail) per expectation, for the case to make."""
    rec = REFUSALS[attempt]
    w = _World(f"refused-{rec['train']}", attempt)
    out: list[tuple[str, bool, str]] = []
    rc, a = w.refuse()
    out.append((f"{attempt}: the refusal is recorded STOPPED (exit 6, the recorded verdict) and the train stays as it is: "
                "its released report and every member's report untouched, nothing shelved, no member released",
                rc == 6 and ll.classify(a) == ll.STOPPED and a.get("verdict") == rec["verdict"] and w.untouched()
                and "train_refused" not in a and "refuse_error" not in a, f"{a}"))
    w.survey(a["end_head"])
    due = [(p.step, p.why) for p in landing_driver.paths(w.c) if p.path == w.branch]
    out.append((f"{attempt}: the driver reads the stop as a path in flight: its refusal finisher is due",
                [s for s, _ in due] == ["finish"] and due[0][1].startswith("the landing was refused (exit 6)"), f"{due}"))
    started = w.tick()
    prompt = Path(started[0]["prompt"]).read_text(encoding="utf-8") if started else ""
    out.append((f"{attempt}: the tick after the refusal starts ONE refusal finisher on the train's branch at the stop's "
                "head, and collects the attempt",
                [(r["kind"], r["branch"], r["head"], r["argv"][3]) for r in started]
                == [(rl.REFUSAL, w.branch, a["end_head"], "cobol-finisher")]
                and coord.read_json(w.attempt, {}).get("collected") is True, f"{started} {w.said}"))
    tail = ("The refusing check's own lines:\n" + "\n".join(rec["refusing"]) if rec["refusing"] else
            "No landing check's lines precede the refusal: the verdict line is the refusal.")
    out.append((f"{attempt}: its brief is the attempt's verdict and the refusing check's own lines, exactly: never a passing "
                "check's line nor enqueue's own; it has the finisher fix the train's own branch",
                prompt.endswith(f"ended exit 6: {rec['verdict']} (its log: {a['log']})\n{tail}")
                and rec["passing"] not in prompt and "⛔ enqueue" not in prompt and "REFUSAL FINISHER" in prompt
                and "fixed on the train's own branch" in prompt, prompt[-1500:]))
    again = w.tick()
    out.append((f"{attempt}: the tick after it starts none, and the train and its members' reports still stand",
                again == [] and w.untouched(), f"{again} {w.said}"))
    mode = landing_driver.mode(w.c, None, lambda: "go")
    steps = landing_driver.cycle_steps(w.c, Path("repo"), [], True, mode[1])
    out.append((f"{attempt}: in OBSERVE the driver's cycle is the observing landing tick alone: no review step starts a "
                "finisher",
                (mode[0], [n for n, _ in steps], "--observe" in steps[0][1]) == (landing_driver.OBSERVE, ["land"], True),
                f"{mode} {steps}"))
    return out


def case_000_the_conformance_suite_refusal_of_20261212T190414Z_keeps_its_four_members(expect):
    for label, held, detail in _replay("001657-20261213T002742Z-train-20261212T190414Z"):
        expect(label, held, detail)


def case_001_the_conformance_suite_refusal_of_20261212T220115Z_keeps_its_three_members(expect):
    for label, held, detail in _replay("001658-20261213T005713Z-train-20261212T220115Z"):
        expect(label, held, detail)


def case_002_the_no_entry_refusal_of_20261213T002418Z_is_briefed_by_its_verdict_alone(expect):
    for label, held, detail in _replay("001666-20261213T081048Z-train-20261213T002418Z"):
        expect(label, held, detail)


def case_003_no_refusal_finisher_starts_under_a_stop_or_above_the_quota_line(expect):
    w = _World("refused-guards", "001657-20261213T002742Z-train-20261212T190414Z")
    _, a = w.refuse()
    w.survey(a["end_head"])
    for what, stop in (("the loop's STOP", w.c / "STOP"), ("the owner's global stop", coord.global_stop(str(w.c))),
                       ("the loop's fleet stop", coord.fleet_stop(w.c / "scratch", "loop"))):
        stop.write_text("", encoding="utf-8", newline="\n")
        expect(f"no refusal finisher starts under {what}", w.tick() == [] and "no agent starts" in w.said[-1],
               f"{w.said}")
        stop.unlink()
    expect("none starts above the quota line (a budget decision other than go)",
           w.tick("hold-day") == [] and "budget decision hold-day" in w.said[-1], f"{w.said}")
    expect("an attempt no finisher took stays the stop's: uncollected",
           coord.read_json(w.attempt, {}).get("collected") is not True)
    expect("... and the stop waits for the next tick the guards pass: one finisher, the attempt collected then",
           [r["kind"] for r in w.tick()] == [rl.REFUSAL] and coord.read_json(w.attempt, {}).get("collected") is True,
           f"{w.said}")


def case_004_the_stop_s_recovery_exhausted_parks_the_train_and_the_planner_offers_its_members(expect):
    w = _World("refused-parked", "001666-20261213T081048Z-train-20261213T002418Z")
    _, a = w.refuse()
    head = a["end_head"]
    w.survey(head)
    tips = {**w.rec["members"], w.branch: head}

    def offered() -> tuple[list[str], list[str]]:
        ready, refused = train.ready_branches(reports.load_reports(w.rdir), tips.get, lambda b: False,
                                              train.live_trains(w.rdir, tips.get, lambda b: False), accounts=ACCOUNTS)
        return sorted(r.branch for r in ready), sorted(refused)
    expect.equal("while the train stands STOPPED it carries its member: the planner offers it to no other train",
                 offered(), ([], ["w20262477c-pins"]))
    first = w.tick()
    w.end(first[0], head)            # the finisher ended with the head unchanged
    second = w.tick()
    expect("a refusal finisher that ended with the head unchanged is started once more at the same head",
           [r["kind"] for r in second] == [rl.REFUSAL] and "again" in second[0]["why"] and w.untouched(), f"{w.said}")
    w.end(second[0], head)
    expect("the second one that ends with the head unchanged exhausts the stop's recovery: no third finisher, a REFUSAL "
           "hold at the head",
           w.tick() == [] and [(h["branch"], h["kind"], h["head"]) for h in coord.review_lane_holds(w.c)]
           == [(w.branch, rl.REFUSAL, head)], f"{w.said}")
    shelved = list(w.rdir.glob(f"*{train.SHELVED}"))
    expect("the hold PARKS the train: its released report shelved under `## Parked` with the reason, its member's report "
           "untouched",
           not w.report.exists() and [p.name for p in shelved] == [w.report.name + train.SHELVED]
           and f"{train.PARKED_SECTION}\n2 refusal finishers ended" in shelved[0].read_text(encoding="utf-8")
           and all(p.read_text(encoding="utf-8") == text for p, text in w.members.items()), f"{shelved} {w.said}")
    expect.equal("the planner offers the parked train's member, at the tip the train merged, to the next train",
                 offered(), (["w20262477c-pins"], []))
    expect("a later tick parks nothing twice and starts nothing",
           w.tick() == [] and len(list(w.rdir.glob(f"*{train.SHELVED}"))) == 1, f"{w.said}")


def case_005_a_refusal_finisher_s_new_tip_is_published_and_reviewed(expect):
    w = _World("refused-published", "001658-20261213T005713Z-train-20261212T220115Z")
    _, a = w.refuse()
    w.survey(a["end_head"])
    run = w.tick()[0]
    moved = "c" * 40
    w.end(run, moved)
    w.survey(moved, "WAITING FOR REVIEW")   # the finisher's commit: no review covers the branch's new tip
    started = w.tick(origin=rl.Publication(rl.AHEAD, a["end_head"]))
    done = coord.read_json(Path(run["_path"]), {})
    expect("a refusal finisher that moved the head and left origin behind it is pushed by the lane (a fast-forward), so its "
           "commits are where the review and the landing read them",
           w.pushes == [(w.branch, moved)] and done.get("published") == "pushed by the lane", f"{w.pushes} {done}")
    expect("its new tip is reviewed: the same tick starts the branch's reviewer at it, and no second refusal finisher",
           [(r["kind"], r["head"]) for r in started] == [(rl.REVIEW, moved)], f"{started} {w.said}")


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
