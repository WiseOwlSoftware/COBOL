#!/usr/bin/env python3
"""Cases of land_lane.py: THE LINUX RUN A LANDING WILL ASK FOR, MADE FIRST (`linux_first`, DESIGN-test-build-ci.md
section 3.15). The runner asks what the landing will ask (enqueue.linux_tested) and, when the answer is a run not yet
made and no gate of the worktree runs, asks the tool's question first: READY makes the run, as does NOT RUN [arguments],
which predicts nothing of it, and a run that ended GREEN or RED leaves the answer to the landing; a no of the host's
ends the attempt in THE LINUX WAIT (exit 19) with no run, no landing and no stop; any other no the branch carries starts
the landing; another run of the tree is waited for; a run that began and left nothing ends exit 2, retried once. The
later cases replay the runner itself on a scratch branch that touches a script, with a planted tool.
Run: python scripts/self_tests.py --only scripts/selftests/orchestrator/land_lane/test_linux_first.py"""
from __future__ import annotations

import json
import pathlib
import sys

import selftest_cases
from standard_streams import ensure_utf8

import fixtures
from scratch_repo import ScratchRepo
import coord
import detached
from pipeline import capacity
import linux_gate_record
import verdict_line
from enqueue import Tested

ll = selftest_cases.subject(__file__)   # scripts/orchestrator/land_lane.py

OWED = Tested(False, "the change touches 1 path(s) under scripts/ (scripts/x.py), and no Linux run of the worktree "
                     "ended with a verdict of its legs")
PROVED = Tested(True, "covered by the GREEN Linux run")
BUSY = "=== LINUX GATE: BUSY — another Linux gate of this tree is running (pid 7); this run touched nothing ==="
HOST = "=== LINUX GATE: NOT RUN [host] (this host is not Linux and has no WSL to run the gate on) ==="
TOOLCHAIN = ("=== LINUX GATE: NOT RUN [toolchain] (this host's tools are not the merged tree's toolchain.env — the "
             "check's last line says why) ===")
TREE = "=== LINUX GATE: NOT RUN [tree] (could not clone HEAD 012345678 into /x; see TestResults/linux-gate/clone.log) ==="
ARGUMENTS = "=== LINUX GATE: NOT RUN [arguments] (bad arguments) ==="
UNCLASSIFIED = "=== LINUX GATE: NOT RUN [nosuch] (planted: a cause no reader classifies) ==="
READY = (True, "=== LINUX GATE: READY (HEAD 012345678, legs repo-drift: a run would start now; planted) ===")

# the world's state: bound by case_000, read by the later ones
root = repo = tip = None


class _First:
    """One call of `linux_first` with planted collaborators: `asked` is what the landing would answer at each reading,
    `answers` the tool's answer to its question at each asking, `runs` each run's (exit code, the line it leaves in the
    attempt's log; an OSError is raised); of `asked` and `answers` the last one repeats. `planted` are further
    collaborators. It records each question's worktree, each run's worktree and gate class, each wait and each line
    said, and `order`, the questions and runs as they came."""

    def __init__(self, name: str, asked: list, runs: list, answers: list | None = None, **planted) -> None:
        self.c = fixtures.fresh(name)
        self.log = self.c / "attempt.log"
        self.log.write_text("land lane: an earlier line\n" + BUSY + "\n", encoding="utf-8", newline="\n")
        self.asked, self.runs, self.answers = list(asked), list(runs), list(answers or [READY])
        self.questions: list[str] = []
        self.ran: list[tuple[str, str | None]] = []
        self.order: list[str] = []
        self.slept: list[float] = []
        self.said: list[str] = []
        with detached.open_shared_log(self.log) as log:
            self.ended = ll.linux_first({"branch": "wlin", "worktree": str(repo.path), "log": str(self.log)}, log,
                                        needs=self.needs, ask=self.ask, run=self.run, sleep=self.slept.append,
                                        say=self.said.append, **planted)

    def needs(self, wt: pathlib.Path, head: str):
        return self.asked.pop(0) if len(self.asked) > 1 else self.asked[0]

    def ask(self, wt: str) -> tuple[bool, str]:
        self.questions.append(wt)
        self.order.append("question")
        return self.answers.pop(0) if len(self.answers) > 1 else self.answers[0]

    def run(self, wt: pathlib.Path, log, env) -> int:
        self.ran.append((str(wt), env.get(capacity.CLASS_ENV)))
        self.order.append("run")
        rc, line = self.runs.pop(0)
        if isinstance(rc, OSError):
            raise rc
        if line:
            log.write((line + "\n").encode("utf-8"))
            log.flush()
        return rc


def case_000_a_change_that_owes_no_run_or_has_its_proof_starts_none(expect):
    global root, repo, tip
    root = fixtures.world()
    repo = ScratchRepo.init(root / "wt-wlin")
    repo.commit("base", {"a.txt": "base\n"})
    tip = repo.git("rev-parse", "HEAD")
    got = [(_First(n, [asked], []).ended, _First(n + "-b", [asked], []).order)
           for n, asked in (("none", None), ("proved", PROVED))]
    expect.equal("a change that touches no script, and one whose Linux run is recorded GREEN, ask no question and start "
                 "no run: the landing starts", got, [(None, []), (None, [])])
    red = _First("red", [Tested(False, "its Linux run at this tip is no proof: it read RED", red=True)], [])
    gated = _First("gate-runs", [OWED], [], gate_free=lambda worktree: (False, "the gate lock is held"))
    expect.equal("a RED run recorded at this tip is never made again, and nothing is asked or made while a gate of the "
                 "worktree runs: the landing words each (the refusal, GATE BUSY)",
                 (red.ended, red.order, gated.ended, gated.order), (None, [], None, []))


def case_010_a_run_not_yet_made_is_made_then_the_landing_starts(expect):
    green = _First("green", [OWED, PROVED], [(0, "=== LINUX GATE: GREEN (legs selftests repo-drift inert-watch; HEAD 0) ===")])
    expect.equal("the question is asked first, in the branch's worktree; on READY the run is made once, in the landing "
                 "class of the gate slots, and the landing starts",
                 (green.ended, green.order, green.questions, green.ran, green.slept),
                 (None, ["question", "run"], [str(repo.path)], [(str(repo.path), capacity.LANDING)], []))
    expect.equal("the runner says why it runs and names the command",
                 [linux_gate_record.COMMAND in s and "wlin" in s and "scripts/x.py" in s for s in green.said], [True])
    red = _First("ran-red", [OWED, Tested(False, "its Linux run at this tip is no proof: it read RED", red=True)],
                 [(1, "=== LINUX GATE: RED (failed or not run: selftests; HEAD 0; logs in TestResults/linux-gate/) ===")])
    expect.equal("a run that ends RED leaves the refusal to the landing, which reads the record: the landing starts",
                 (red.ended, len(red.ran)), (None, 1))


def case_020_a_question_the_host_answers_no_ends_the_attempt_in_the_wait(expect):
    host = _First("host", [OWED], [], [(False, HOST)])
    toolchain = _First("toolchain", [OWED], [], [(False, TOOLCHAIN)])
    rc, ended = toolchain.ended
    expect.equal("a NOT RUN of an ENVIRONMENT cause, answered to the question, ends the attempt in THE LINUX WAIT: the "
                 "runner's own exit, a wait the lane retries by itself, and no run is made",
                 (rc, rc in ll.WAITS, host.ended[0], toolchain.order, host.order),
                 (ll.EXIT_LINUX_WAIT, True, ll.EXIT_LINUX_WAIT, ["question"], ["question"]))
    expect.equal("its outcome says what it waits for: the tool's answer in its own words, nothing landed or red, and "
                 "the question that clears it",
                 (ended.startswith("LINUX WAIT — the Linux host cannot make the run of "),
                  linux_gate_record.words(TOOLCHAIN) in ended, "nothing landed and nothing is red" in ended,
                  f"once `{linux_gate_record.QUESTION}` answers READY" in ended), (True, True, True, True))
    expect.equal("its outcome is a verdict line the lane reads back whole",
                 verdict_line.outcomes(verdict_line.render(ended, "wlin")), [ended])
    unstarted = _First("no-bash", [OWED], [], [(False, "the tool's question could not be started (no Git Bash under "
                                                       "git's install directory)")])
    silent = _First("silent", [OWED], [], [(False, "the tool printed no line of its own for `x` (exit 1): boom")])
    bounded = _First("bounded", [OWED], [], [(False, f"the tool did not answer `{linux_gate_record.QUESTION}` within "
                                                      f"{linux_gate_record.READY_LIMIT_S} s")])
    expect.equal("a question that could not be started, that the tool answered with no line of its own, or that held "
                 "no answer within its bound (a tool waiting on a gate slot before it reads its arguments), is the "
                 "host's too: the wait, naming why, and no run",
                 (unstarted.ended[0], "no Git Bash" in unstarted.ended[1], silent.ended[0], "boom" in silent.ended[1],
                  bounded.ended[0], "did not answer" in bounded.ended[1], bounded.order),
                 (ll.EXIT_LINUX_WAIT, True, ll.EXIT_LINUX_WAIT, True, ll.EXIT_LINUX_WAIT, True, ["question"]))
    carried = _First("unclassified", [OWED], [], [(False, UNCLASSIFIED)])
    expect.equal("a NOT RUN of a cause the BRANCH carries (the tree's own tool) is the branch's: no run, and the landing "
                 "starts and refuses it, a finisher's", (carried.ended, carried.order), (None, ["question"]))


def case_022_a_question_answered_not_run_arguments_predicts_nothing_of_the_run_which_is_made(expect):
    made = _First("question-arguments", [OWED, PROVED],
                  [(0, "=== LINUX GATE: GREEN (legs selftests repo-drift inert-watch; HEAD 0) ===")], [(False, ARGUMENTS)])
    expect.equal("the question's own argument is the one the run is not given, so its NOT RUN [arguments] predicts "
                 "nothing: the run is made in the landing class, its record read, and the landing starts, with no wait",
                 (made.ended, made.order, made.ran, made.slept),
                 (None, ["question", "run"], [(str(repo.path), capacity.LANDING)], []))
    expect.equal("the runner says the answer predicts nothing of the run",
                 any("predicts nothing of the run" in s and "NOT RUN [arguments]" in s for s in made.said), True)
    refused = _First("run-arguments", [OWED], [(2, ARGUMENTS)], [(False, ARGUMENTS)])
    expect.equal("a run that itself ends NOT RUN [arguments] is the branch's: the landing starts and refuses it",
                 (refused.ended, refused.order), (None, ["question", "run"]))


def case_025_a_run_that_began_on_ready_and_left_nothing_ends_exit_2(expect):
    silent = _First("ran-silent", [OWED], [(1, "")])
    clone = _First("ran-clone", [OWED], [(2, TREE)])
    expect.equal("a run that began on READY and left no record and no verdict line, or a NOT RUN the question did not "
                 "make (the clone), ends exit 2 with LINUX NOT RUN: retried once, never a wait the next question clears "
                 "at once",
                 (silent.ended[0], silent.ended[1].startswith("LINUX NOT RUN — "), "exit 1" in silent.ended[1],
                  clone.ended[0], "NOT RUN [tree]" in clone.ended[1], silent.order, silent.slept),
                 (ll.EXIT_STATE, True, True, ll.EXIT_STATE, True, ["question", "run"], []))
    unstarted = _First("run-no-bash", [OWED], [(OSError("no Git Bash under git's install directory"), "")])
    expect.equal("a run that could not be started waits, as a question that could not",
                 (unstarted.ended[0], "the tool could not be started" in unstarted.ended[1]),
                 (ll.EXIT_LINUX_WAIT, True))
    carried = _First("ran-arguments", [OWED], [(2, ARGUMENTS)])
    unrecorded = _First("red-unrecorded", [OWED], [(1, "=== LINUX GATE: RED (failed or not run: record; HEAD 0; logs in "
                                                       "TestResults/linux-gate/) ===")])
    expect.equal("a NOT RUN of a cause the BRANCH carries, and a RED the tool could not record, are the branch's: the "
                 "landing starts and refuses it, a finisher's",
                 (carried.ended, len(carried.ran), unrecorded.ended, len(unrecorded.ran)), (None, 1, None, 1))


def case_030_another_run_of_the_tree_is_waited_for(expect):
    waited = _First("busy-then-proved", [OWED, PROVED], [], [(False, BUSY)])
    expect.equal("a tree whose Linux run is running is asked again after the wait, and the other run's GREEN record is "
                 "the proof: no run, the landing starts",
                 (waited.ended, waited.order, waited.slept), (None, ["question"], [ll.LINUX_BUSY_POLL_S]))
    again = _First("busy-then-run", [OWED, OWED, PROVED], [(0, "")], [(False, BUSY), READY])
    expect.equal("when the other run proved nothing of this tip, the run is made after it",
                 (again.ended, again.order, again.slept), (None, ["question", "question", "run"], [ll.LINUX_BUSY_POLL_S]))
    raced = _First("run-busy-then-proved", [OWED, OWED, PROVED], [(3, BUSY)])
    expect.equal("a run that met another run of the tree (it began between the question and the run) waits for it too, "
                 "and that run's GREEN record is the proof",
                 (raced.ended, raced.order, raced.slept), (None, ["question", "run"], [ll.LINUX_BUSY_POLL_S]))
    stuck = _First("busy-forever", [OWED], [], [(False, BUSY)])
    expect.equal("a tree still busy after every try ends the attempt in the wait, with no run, and says how long it "
                 "waited",
                 (stuck.ended[0], "another Linux run of the tree was still running" in stuck.ended[1], len(stuck.ran),
                  len(stuck.questions), len(stuck.slept)),
                 (ll.EXIT_LINUX_WAIT, True, 0, ll.LINUX_BUSY_TRIES, ll.LINUX_BUSY_TRIES))


#: THE PLANTED TOOL (in place of scripts/linux-gate.sh on a scratch branch): it records each call's arguments in
#: calls.txt and answers by the mode in mode.txt (`<mode> <head>`): `toolchain` refuses the question and the run as the
#: real tool refuses a host whose tools are not the merged tree's; `arguments` refuses the question's own argument, as a
#: tool that does not take it does, and its run writes the record the real one writes; any other mode answers the
#: question READY, and its run writes that record (green), dies before its verdict (dies) or answers NOT RUN [host].
PLANTED_TOOL = ('read -r mode head < mode.txt\n'
                'echo "$*" >> calls.txt\n'
                'if [ "$mode" = toolchain ]; then\n'
                f'  echo "{TOOLCHAIN}"; exit 2\n'
                'fi\n'
                'case " $* " in\n'
                f'  *" --ready "*) if [ "$mode" = arguments ]; then echo "{ARGUMENTS}"; exit 2; fi\n'
                '                 echo "=== LINUX GATE: READY (HEAD ${head:0:9}, legs repo-drift: planted) ==="; exit 0 ;;\n'
                'esac\n'
                'if [ "$mode" = green ] || [ "$mode" = arguments ]; then\n'
                '  mkdir -p TestResults/linux-gate\n'
                '  line="=== LINUX GATE: GREEN (legs selftests repo-drift inert-watch; HEAD ${head:0:9}) ==="\n'
                """  printf '{"schema": 1, "head": "%s", "verdict": "%s", "legs": {"selftests": "GREEN", "repo-drift": "GREEN", """
                """"inert-watch": "GREEN"}, "at": "planted"}' "$head" "$line" > TestResults/linux-gate/record.json\n"""
                '  echo "tool: $* as ${COBOL_GATE_CLASS:-none}"; echo "$line"; exit 0\n'
                'fi\n'
                'if [ "$mode" = dies ]; then\n'
                '  echo "linux-gate: Linux clone of HEAD ${head:0:9} (planted: the run dies here)"; exit 1\n'
                'fi\n'
                'echo "=== LINUX GATE: NOT RUN [host] (planted: this host has no WSL) ==="; exit 2\n')


def _touches_a_script(r: ScratchRepo) -> str:
    """The scratch branch `r` made to touch a script: origin/main stands at its base, and the branch adds the planted
    tool and the record's writer, so it is held to the rule -> its new tip."""
    r.git("update-ref", "refs/remotes/origin/main", r.git("rev-parse", "HEAD"))
    r.commit("the branch touches a script", {linux_gate_record.TOOL: PLANTED_TOOL, linux_gate_record.WRITER: "# planted\n"})
    return r.git("rev-parse", "HEAD")


def _tell(r: ScratchRepo, mode: str, head: str) -> None:
    """The planted tool of `r` told `mode`, its calls.txt emptied."""
    (r.path / "mode.txt").write_text(f"{mode} {head}\n", encoding="utf-8", newline="\n")
    (r.path / "calls.txt").write_text("", encoding="utf-8", newline="\n")


def _calls(r: ScratchRepo | None = None) -> list[str]:
    """The planted tool's calls in `r` (default: the runner's branch) since it was last told."""
    return ((r or repo).path / "calls.txt").read_text(encoding="utf-8").splitlines()


def _landing(marker: pathlib.Path, branch: str) -> list[str]:
    """A landing command that leaves `marker` and prints a QUEUED verdict: never the real `enqueue.py land`."""
    return [sys.executable, "-c",
            f"import pathlib; pathlib.Path({str(marker)!r}).write_text('landed', encoding='utf-8'); "
            f"print({verdict_line.render('ENQUEUED pr=1 planted', branch)!r})"]


def _attempt(name: str, mode: str) -> tuple[pathlib.Path, pathlib.Path, pathlib.Path]:
    """An attempt record of the lane's own landing of the scratch branch, the planted tool told `mode`, and the
    landing a command that leaves a marker and prints a QUEUED verdict."""
    c = fixtures.fresh(name)
    adir = ll.lane_dir(c) / ll.ATTEMPTS
    adir.mkdir(parents=True)
    marker = c / "landed.txt"
    _tell(repo, mode, tip)
    path = adir / "000001-x.json"
    path.write_text(json.dumps({"id": "000001-x", "branch": "wlin", "head": tip, "worktree": str(repo.path),
                                "argv": _landing(marker, "wlin"), "cwd": str(c), "log": str(adir / "000001-x.log"),
                                "linux_first": True}), encoding="utf-8", newline="\n")
    return path, marker, adir / "000001-x.log"


def case_040_the_runner_makes_the_run_then_starts_the_landing(expect):
    global tip
    tip = _touches_a_script(repo)
    path, marker, log = _attempt("runner-green", "green")
    rc = ll.run_attempt(path)
    rec = coord.read_json(path, {})
    lines = log.read_text(encoding="utf-8").splitlines()
    expect.equal("the runner asks the question, makes the asked run in the landing class, then the landing runs and its "
                 "outcome is the attempt's", (rc, rec.get("rc"), rec.get("verdict"), marker.is_file(), _calls()),
                 (0, 0, "ENQUEUED pr=1 planted", True, ["--legs repo-drift --ready", "--legs repo-drift"]))
    expect.equal("the run's lines stand before the landing's in the attempt's log, and the question's answer is in none",
                 [x for x in lines if x.startswith(("tool: ", "=== "))],
                 ["tool: --legs repo-drift as landing",
                  f"=== LINUX GATE: GREEN (legs selftests repo-drift inert-watch; HEAD {tip[:9]}) ===",
                  verdict_line.render("ENQUEUED pr=1 planted", "wlin")])
    expect.equal("and the landing would read the record the run left as proof of the tip",
                 (linux_gate_record.read(repo.path).head, ll.linux_tested(repo.path, tip).ok), (tip, True))


def case_050_a_planted_tool_answering_not_run_toolchain_ends_the_attempt_in_the_wait(expect):
    (repo.path / linux_gate_record.LINUX_GATE_RESULTS / linux_gate_record.RECORD).unlink()
    path, marker, log = _attempt("runner-toolchain", "toolchain")
    rc = ll.run_attempt(path)
    rec = coord.read_json(path, {})
    verdict = str(rec.get("verdict"))
    expect.equal("the attempt ends in the wait the lane retries by itself (a retry-when-free exit, never the enqueue "
                 "unit's), the tool asked its question and never ran its legs, and the landing never ran",
                 (rc == rec.get("rc"), rc in ll.WAITS, ll.classify(rec), _calls(), marker.exists()),
                 (True, True, ll.FREE, ["--legs repo-drift --ready"], False))
    expect.equal("its verdict says what it waits for, in the tool's own words",
                 (verdict.startswith("LINUX WAIT — "), "NOT RUN [toolchain]" in verdict,
                  linux_gate_record.QUESTION in verdict), (True, True, True))
    expect.equal("the lane reads it as waiting, not stopped: no agent work",
                 ll.effective([rec]), ll.FREE)


def case_055_a_run_that_died_stays_exit_2_retried_once(expect):
    path, marker, log = _attempt("runner-dies", "dies")
    rc = ll.run_attempt(path)
    rec = coord.read_json(path, {})
    expect.equal("the question answered READY, the run began and left neither a record nor a verdict line: exit 2, the "
                 "class the lane retries once, LINUX NOT RUN, and the landing never ran",
                 (rc, rec.get("rc"), ll.classify(rec), str(rec.get("verdict")).startswith("LINUX NOT RUN — "),
                  _calls(), marker.exists()),
                 (ll.EXIT_STATE, ll.EXIT_STATE, ll.ONCE, True, ["--legs repo-drift --ready", "--legs repo-drift"], False))
    again = {**rec, "id": "000002-x"}
    expect.equal("the lane retries it once at this head, and a second such exit is STOPPED, the enqueue unit's",
                 (ll.decide(tip, [rec], lambda: (False, "never asked")).launch,
                  ll.decide(tip, [rec, again], lambda: (False, "never asked")).launch, ll.effective([rec, again])),
                 (True, False, ll.STOPPED))


def case_060_only_the_lane_s_own_landing_is_preceded_by_the_run(expect):
    c = fixtures.fresh("launch")
    started: list[list[str]] = []

    def start(argv: list[str], log: pathlib.Path) -> int:
        started.append(argv)
        return 4242

    row = {"name": "wlin", "tip": tip, "worktree": str(repo.path)}
    own = ll.launch(c, root, row, "first attempt", start)
    planted = ll.launch(c, root, row, "first attempt", start, ["python", "-c", "pass"])
    expect.equal("the lane's own landing is marked for the run first and an attempt with a planted command is not",
                 (own["linux_first"], own["argv"][1:3] == [str(ll.HERE / "enqueue.py"), "land"], planted["linux_first"]),
                 (True, True, False))
    path, marker, log = _attempt("runner-unmarked", "toolchain")
    rec = json.loads(path.read_text(encoding="utf-8"))
    path.write_text(json.dumps({k: v for k, v in rec.items() if k != "linux_first"}), encoding="utf-8", newline="\n")
    rc = ll.run_attempt(path)
    expect.equal("an attempt not marked runs its command and no tool, not even its question",
                 (rc, marker.is_file(), "LINUX GATE" in log.read_text(encoding="utf-8"), _calls()), (0, True, False, []))


# THE LINUX WAIT'S TICK, replayed: two branches whose landing waits for the Linux host. The tick's own wait_free asks
# each branch's planted tool its real question. Bound by case_070, read by case_080.
lane = fake = waiting = None


def case_070_two_landings_waiting_for_the_linux_host_start_nothing_and_the_account_is_told_once(expect):
    global lane, fake, waiting
    import mailbox  # noqa: PLC0415  (scripts/orchestrator/: the sessions' mailbox)
    lane = fixtures.fresh("linux-wait")
    waiting = {}
    for name in ("wla", "wlb"):
        r = ScratchRepo.init(root / f"wt-{name}")
        r.commit("base", {"a.txt": "base\n"})
        waiting[name] = (r, _touches_a_script(r))
        _tell(r, "toolchain", waiting[name][1])
    fake = fixtures.Fake([fixtures.row(n, "WAITING TO LAND", t) for n, (r, t) in waiting.items()])
    fake.wait = ll.wait_free
    first = fake.tick(lane)
    ended = []
    for a in ll.attempts(lane):
        ll.update(a, {"argv": _landing(lane / f"landed-{a['branch']}.txt", a["branch"])})
        pathlib.Path(a["log"]).parent.mkdir(parents=True, exist_ok=True)   # the launcher's, which the fake skips
        rc = ll.run_attempt(pathlib.Path(a["_path"]))
        ended.append((a["branch"], rc in ll.WAITS, ll.classify(coord.read_json(pathlib.Path(a["_path"]), {})),
                      _calls(waiting[a["branch"]][0]), (lane / f"landed-{a['branch']}.txt").exists()))
    expect.equal("the first tick starts both landings; each runner asks its tool's question, which answers NOT RUN "
                 "[toolchain], and ends in a wait the lane retries by itself, with no run and no landing",
                 (first, ended), (["wla", "wlb"], [(n, True, ll.FREE, ["--legs repo-drift --ready"], False)
                                                   for n in ("wla", "wlb")]))
    fake.live.clear()
    for r, t in waiting.values():
        _tell(r, "toolchain", t)
    started = [fake.tick(lane), fake.tick(lane)]
    inbox = sorted(mailbox.inbox(lane, mailbox.account_lane(lane)).glob("*.json"))
    expect.equal("two ticks while the host cannot make the run start nothing, ask the question once each, in each "
                 "waiting branch's worktree in turn, and tell the account once",
                 (started, {n: _calls(r) for n, (r, t) in waiting.items()}, len(inbox)),
                 ([[], []], {n: ["--legs repo-drift --ready"] for n in waiting}, 1))
    told = json.loads(inbox[0].read_text(encoding="utf-8")) if inbox else {}
    rec = coord.read_json(ll.lane_dir(lane) / coord.LAND_LINUX_WAIT, {})
    expect.equal("the notice and the wait's record name the cause in the tool's own words and both landings, and "
                 "the notice says no re-arm is needed",
                 (linux_gate_record.words(TOOLCHAIN) in str(told.get("body")), "no re-arm is needed" in str(told.get("body")),
                  rec.get("cause"), rec.get("waiting"), bool(rec.get("told"))),
                 (True, True, TOOLCHAIN, ["wla", "wlb"], True))
    status = ll.status_lines(lane)
    expect.equal("`status` shows the wait with its cause and each waiting branch with its own verdict",
                 ([ln.startswith("LINUX WAIT") and "2 landing(s)" in ln and "NOT RUN [toolchain]" in ln for ln in status]
                  .count(True), sum(1 for ln in status if ln.startswith(ll.FREE.upper()) and "LINUX WAIT — " in ln)),
                 (1, 2))


def case_080_once_the_question_answers_ready_both_landings_start_at_the_next_tick(expect):
    for r, t in waiting.values():
        _tell(r, "green", t)
    started = fake.tick(lane)
    expect.equal("once the tool's question answers READY, both landings start at the next tick, the question asked "
                 "once (in the worktree asked longest ago), and the wait's record is gone",
                 (started, {n: len(_calls(r)) for n, (r, t) in waiting.items()},
                  (ll.lane_dir(lane) / coord.LAND_LINUX_WAIT).exists(),
                  any("the Linux wait is over" in s for s in fake.said)),
                 (["wla", "wlb"], {"wla": 1, "wlb": 0}, False, True))
    expect.equal("and a tick with no landing waiting on the Linux host asks nothing",
                 (fake.tick(lane), {n: len(_calls(r)) for n, (r, t) in waiting.items()}), ([], {"wla": 1, "wlb": 0}))


def case_085_a_question_the_asked_branch_carries_frees_that_branch_alone(expect):
    c = fixtures.fresh("linux-wait-carried")
    f = fixtures.Fake([fixtures.row(n, "WAITING TO LAND", f"{n}1") for n in ("wc1", "wc2")])
    f.tick(c)
    for n in ("wc1", "wc2"):
        fixtures.finish(c, n, ll.EXIT_LINUX_WAIT, "LINUX WAIT — planted")
    f.live.clear()
    asked: list[str] = []
    f.wait = lambda rc, wt: asked.append(wt) or (False, UNCLASSIFIED)
    expect.equal("a question the asked branch's own tool refuses (a NOT RUN the branch carries) frees that branch "
                 "alone, whose landing refuses it, the others wait for the next tick, and no wait is recorded",
                 (f.tick(c), len(asked), (ll.lane_dir(c) / coord.LAND_LINUX_WAIT).exists()), (["wc1"], 1, False))


def case_087_a_question_answered_not_run_arguments_lands_the_branch_with_no_wait_no_refusal_and_no_notice(expect):
    # Branches whose planted tool refuses its question's own argument and whose run records GREEN, replayed on real
    # worktrees through the real question (the tick's own wait_free) and the runner: a fresh landing, then one that
    # waits on the Linux host beside a branch whose host answers no.
    import mailbox  # noqa: PLC0415  (scripts/orchestrator/: the sessions' mailbox)
    c = fixtures.fresh("linux-arguments")
    trees: dict[str, tuple[ScratchRepo, str]] = {}
    for name, mode in (("wlarg", "arguments"), ("wlarg2", "arguments"), ("wlhost", "toolchain")):
        r = ScratchRepo.init(root / f"wt-{name}")
        r.commit("base", {"a.txt": "base\n"})
        trees[name] = (r, _touches_a_script(r))
        _tell(r, mode, trees[name][1])

    def run_started() -> list[tuple]:
        """Each attempt the fake launcher started and nothing finished, run by the real runner, its landing planted."""
        out = []
        for a in ll.attempts(c):
            if ll.finished(a):
                continue
            marker = c / f"landed-{a['branch']}.txt"
            ll.update(a, {"argv": _landing(marker, a["branch"])})
            pathlib.Path(a["log"]).parent.mkdir(parents=True, exist_ok=True)   # the launcher's, which the fake skips
            rc = ll.run_attempt(pathlib.Path(a["_path"]))
            r, head = trees[a["branch"]]
            out.append((a["branch"], rc, coord.read_json(pathlib.Path(a["_path"]), {}).get("verdict"), _calls(r),
                        marker.exists(), ll.linux_tested(r.path, head).ok))
        return out

    def recorded_or_told() -> tuple[bool, int]:
        return ((ll.lane_dir(c) / coord.LAND_LINUX_WAIT).exists(),
                len(list(mailbox.inbox(c, mailbox.account_lane(c)).glob("*.json"))))

    landed = ("ENQUEUED pr=1 planted", ["--legs repo-drift --ready", "--legs repo-drift"], True, True)
    f = fixtures.Fake([fixtures.row("wlarg", "WAITING TO LAND", trees["wlarg"][1])])
    f.wait = ll.wait_free
    first = f.tick(c)
    expect.equal("a landing whose tool answers its question NOT RUN [arguments]: the runner makes the run, which records "
                 "GREEN, and the landing starts and reads that record as proof of the tip (no refusal); no wait is "
                 "recorded and nobody is told",
                 (first, run_started(), recorded_or_told()), (["wlarg"], [("wlarg", 0, *landed)], (False, 0)))
    g = fixtures.Fake([fixtures.row(n, "WAITING TO LAND", trees[n][1]) for n in ("wlarg2", "wlhost")])
    g.tick(c)
    for n in ("wlarg2", "wlhost"):
        fixtures.finish(c, n, ll.EXIT_LINUX_WAIT, "LINUX WAIT — planted")
    g.live.clear()
    g.wait = ll.wait_free
    started = g.tick(c)
    asked = {n: _calls(trees[n][0]) for n in ("wlarg2", "wlhost")}
    _tell(trees["wlarg2"][0], "arguments", trees["wlarg2"][1])
    expect.equal("waiting on the Linux host, the branch whose tool answers the tick's question NOT RUN [arguments] is "
                 "started alone and clears no other branch's wait; no wait is recorded and nobody is told; its runner "
                 "makes the run and it lands",
                 (started, asked, recorded_or_told(), run_started()),
                 (["wlarg2"], {"wlarg2": ["--legs repo-drift --ready"], "wlhost": []}, (False, 0),
                  [("wlarg2", 0, *landed)]))


def case_090_drift_the_linux_wait_is_the_runner_s_own_exit(expect):
    import enqueue  # noqa: PLC0415  (scripts/orchestrator/: the landing's exits)
    exits = {name: value for name, value in vars(enqueue).items() if name.startswith("EXIT_") and isinstance(value, int)}
    expect.equal("the Linux wait's exit is the lane's runner's own: no exit of `enqueue.py land` has its number, and "
                 "the lane retries it once what it waits on is free",
                 ([n for n, v in exits.items() if v == ll.EXIT_LINUX_WAIT], ll.EXIT_LINUX_WAIT in ll.WAITS,
                  ll.classify({"rc": ll.EXIT_LINUX_WAIT})), ([], True, ll.FREE))


def case_095_drift_decide_asks_what_a_branch_waits_on_exactly_when_waits_at_names_it(expect):
    # `waits_at` is the one statement of when a branch waits (the tick picks the Linux question's branches by it):
    # decide asks `free_now` for exactly those histories, over every class of last attempt, a running one, a tip at its
    # head, at its end head or past both, and a re-arm at the tip or elsewhere.
    off = []
    for rc in (0, ll.EXIT_STATE, 3, 8, 9, 12, 13, 15, 18, ll.EXIT_LINUX_WAIT, None, "running"):
        last = ({"id": "2"} if rc == "running" else {"id": "2", "outcome": "DIED"} if rc is None else {"id": "2", "rc": rc})
        atts = [{"id": "1", "rc": ll.EXIT_STATE, "head": "h0", "end_head": "h0"},
                {**last, "branch": "b", "head": "h1", "end_head": "h2"}]
        for tip in ("h1", "h2", "h3"):
            for rearmed in (None, {"head": tip}, {"head": "h9"}):
                asked: list[int] = []
                ll.decide(tip, atts, lambda: asked.append(1) or (False, "planted"), rearmed)
                named = ll.waits_at(tip, atts, rearmed)
                if bool(asked) != (named is not None) or (named is not None and named != last.get("rc")):
                    off.append((rc, tip, rearmed, asked, named))
    expect.equal("no history where decide's question and waits_at disagree", off, [])


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
