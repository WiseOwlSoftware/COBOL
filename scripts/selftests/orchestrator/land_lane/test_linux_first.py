#!/usr/bin/env python3
"""Cases of land_lane.py: THE LINUX RUN A LANDING WILL ASK FOR, MADE FIRST (`linux_first`, DESIGN-test-build-ci.md
section 3.15). The runner asks what the landing will ask (enqueue.linux_tested) and makes the run only when the
answer is a run not yet made and no gate of the worktree runs; a run that ended GREEN or RED leaves the answer to the
landing; a run that measured nothing for a cause outside the branch ends the attempt with no landing and no stop;
another run of the tree is waited for. The last cases replay the runner itself on a scratch branch that touches a
script, with a planted tool.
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
import gate_slot
import linux_gate_record
import verdict_line
from enqueue import Tested

ll = selftest_cases.subject(__file__)   # scripts/orchestrator/land_lane.py

OWED = Tested(False, "the change touches 1 path(s) under scripts/ (scripts/x.py), and no Linux run of the worktree "
                     "ended with a verdict of its legs")
PROVED = Tested(True, "covered by the GREEN Linux run")
BUSY = "=== LINUX GATE: BUSY — another Linux gate of this tree is running (pid 7); this run touched nothing ==="
HOST = "=== LINUX GATE: NOT RUN [host] (this host is not Linux and has no WSL to run the gate on) ==="
ARGUMENTS = "=== LINUX GATE: NOT RUN [arguments] (bad arguments) ==="

# the world's state: bound by case_000, read by the later ones
root = repo = tip = None


class _First:
    """One call of `linux_first` with planted collaborators: `asked` is what the landing would answer at each reading
    (the last one repeats), `runs` each run's (exit code, the line it leaves in the attempt's log; an OSError is
    raised); `planted` are further collaborators. It records each run's worktree and gate class, each wait and each
    line said."""

    def __init__(self, name: str, asked: list, runs: list, **planted) -> None:
        self.c = fixtures.fresh(name)
        self.log = self.c / "attempt.log"
        self.log.write_text("land lane: an earlier line\n" + BUSY + "\n", encoding="utf-8", newline="\n")
        self.asked, self.runs = list(asked), list(runs)
        self.ran: list[tuple[str, str | None]] = []
        self.slept: list[float] = []
        self.said: list[str] = []
        with detached.open_shared_log(self.log) as log:
            self.ended = ll.linux_first({"branch": "wlin", "worktree": str(repo.path), "log": str(self.log)}, log,
                                        needs=self.needs, run=self.run, sleep=self.slept.append, say=self.said.append,
                                        **planted)

    def needs(self, wt: pathlib.Path, head: str):
        return self.asked.pop(0) if len(self.asked) > 1 else self.asked[0]

    def run(self, wt: pathlib.Path, log, env) -> int:
        self.ran.append((str(wt), env.get(gate_slot.CLASS_ENV)))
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
    got = [(_First(n, [asked], []).ended, _First(n + "-b", [asked], []).ran)
           for n, asked in (("none", None), ("proved", PROVED))]
    expect.equal("a change that touches no script, and one whose Linux run is recorded GREEN, start no run: the "
                 "landing starts", got, [(None, []), (None, [])])
    red = _First("red", [Tested(False, "its Linux run at this tip is no proof: it read RED", red=True)], [])
    gated = _First("gate-runs", [OWED], [], gate_free=lambda worktree: (False, "the gate lock is held"))
    expect.equal("a RED run recorded at this tip is never made again, and no run is made while a gate of the worktree "
                 "runs: the landing words each (the refusal, GATE BUSY)",
                 (red.ended, red.ran, gated.ended, gated.ran), (None, [], None, []))


def case_010_a_run_not_yet_made_is_made_then_the_landing_starts(expect):
    green = _First("green", [OWED, PROVED], [(0, "=== LINUX GATE: GREEN (legs selftests repo-drift inert-watch; HEAD 0) ===")])
    expect.equal("the run is made once, in the branch's worktree, in the landing class of the gate slots, and the "
                 "landing starts", (green.ended, green.ran, green.slept), (None, [(str(repo.path), gate_slot.LANDING)], []))
    expect.equal("the runner says why it runs and names the command",
                 [linux_gate_record.COMMAND in s and "wlin" in s and "scripts/x.py" in s for s in green.said], [True])
    red = _First("ran-red", [OWED, Tested(False, "its Linux run at this tip is no proof: it read RED", red=True)],
                 [(1, "=== LINUX GATE: RED (failed or not run: selftests; HEAD 0; logs in TestResults/linux-gate/) ===")])
    expect.equal("a run that ends RED leaves the refusal to the landing, which reads the record: the landing starts",
                 (red.ended, len(red.ran)), (None, 1))


def case_020_a_run_the_host_could_not_make_ends_the_attempt(expect):
    host = _First("host", [OWED], [(2, HOST)])
    expect.equal("a NOT RUN of an ENVIRONMENT cause ends the attempt: no landing, nothing red, the tool's line named",
                 (host.ended.startswith("LINUX NOT RUN — "), HOST.removeprefix(linux_gate_record.PREFIX)[:40] in host.ended,
                  "nothing landed and nothing is red" in host.ended, len(host.ran)), (True, True, True, 1))
    line = verdict_line.render(host.ended, "wlin")
    expect.equal("its outcome is a verdict line the lane reads back whole",
                 verdict_line.outcomes(line), [host.ended])
    silent = _First("silent", [OWED], [(1, "")])
    expect.equal("a run that left no record and no verdict line of its own (the BUSY line is an earlier run's) ends the "
                 "attempt too: its starter failed, and no finisher fixes a host",
                 (silent.ended.startswith("LINUX NOT RUN — "), "exit 1" in silent.ended, silent.slept), (True, True, []))
    unstarted = _First("no-bash", [OWED], [(OSError("no Git Bash under git's install directory"), "")])
    expect.equal("a tool that could not be started ends the attempt, naming why",
                 (unstarted.ended.startswith("LINUX NOT RUN — the tool could not be started"),
                  "no Git Bash" in unstarted.ended), (True, True))
    carried = _First("arguments", [OWED], [(2, ARGUMENTS)])
    unrecorded = _First("red-unrecorded", [OWED], [(1, "=== LINUX GATE: RED (failed or not run: record; HEAD 0; logs in "
                                                       "TestResults/linux-gate/) ===")])
    expect.equal("a NOT RUN of a cause the BRANCH carries (the tree's own tool), and a RED the tool could not record, "
                 "are the branch's: the landing starts and refuses it, a finisher's",
                 (carried.ended, len(carried.ran), unrecorded.ended, len(unrecorded.ran)), (None, 1, None, 1))


def case_030_another_run_of_the_tree_is_waited_for(expect):
    waited = _First("busy-then-proved", [OWED, OWED, PROVED], [(3, BUSY)])
    expect.equal("a tree whose Linux run is running is asked again after the wait, and the other run's GREEN record is "
                 "the proof: no second run, the landing starts",
                 (waited.ended, len(waited.ran), waited.slept), (None, 1, [ll.LINUX_BUSY_POLL_S]))
    again = _First("busy-then-run", [OWED, OWED, OWED, PROVED], [(3, BUSY), (0, "")])
    expect.equal("when the other run proved nothing of this tip, the run is made after it",
                 (again.ended, len(again.ran), again.slept), (None, 2, [ll.LINUX_BUSY_POLL_S]))
    stuck = _First("busy-forever", [OWED], [(3, BUSY)] * ll.LINUX_BUSY_TRIES)
    expect.equal("a tree still busy after every try ends the attempt with no landing, and says how long it waited",
                 (stuck.ended.startswith("LINUX NOT RUN — another Linux run of the tree was still running"),
                  len(stuck.ran), len(stuck.slept)), (True, ll.LINUX_BUSY_TRIES, ll.LINUX_BUSY_TRIES))


def _attempt(name: str, mode: str) -> tuple[pathlib.Path, pathlib.Path, pathlib.Path]:
    """An attempt record of the lane's own landing of the scratch branch, the planted tool told `mode`, and the
    landing a command that leaves a marker and prints a QUEUED verdict."""
    c = fixtures.fresh(name)
    adir = ll.lane_dir(c) / ll.ATTEMPTS
    adir.mkdir(parents=True)
    marker = c / "landed.txt"
    (repo.path / "mode.txt").write_text(f"{mode} {tip}\n", encoding="utf-8", newline="\n")
    landing = [sys.executable, "-c",
               f"import pathlib; pathlib.Path({str(marker)!r}).write_text('landed', encoding='utf-8'); "
               f"print({verdict_line.render('ENQUEUED pr=1 planted', 'wlin')!r})"]
    path = adir / "000001-x.json"
    path.write_text(json.dumps({"id": "000001-x", "branch": "wlin", "head": tip, "worktree": str(repo.path),
                                "argv": landing, "cwd": str(c), "log": str(adir / "000001-x.log"),
                                "linux_first": True}), encoding="utf-8", newline="\n")
    return path, marker, adir / "000001-x.log"


def case_040_the_runner_makes_the_run_then_starts_the_landing(expect):
    global tip
    # The scratch branch touches a script: origin/main stands at the base, and the branch adds the planted tool (it
    # writes the record the real one writes, or answers NOT RUN) and the record's writer, so it is held to the rule.
    repo.git("update-ref", "refs/remotes/origin/main", tip)
    tool = ('read -r mode head < mode.txt\n'
            'if [ "$mode" = green ]; then\n'
            '  mkdir -p TestResults/linux-gate\n'
            '  line="=== LINUX GATE: GREEN (legs selftests repo-drift inert-watch; HEAD ${head:0:9}) ==="\n'
            """  printf '{"schema": 1, "head": "%s", "verdict": "%s", "legs": {"selftests": "GREEN", "repo-drift": "GREEN", """
            """"inert-watch": "GREEN"}, "at": "planted"}' "$head" "$line" > TestResults/linux-gate/record.json\n"""
            '  echo "tool: $* as ${COBOL_GATE_CLASS:-none}"; echo "$line"; exit 0\n'
            'fi\n'
            'echo "=== LINUX GATE: NOT RUN [host] (planted: this host has no WSL) ==="; exit 2\n')
    repo.commit("the branch touches a script", {linux_gate_record.TOOL: tool, linux_gate_record.WRITER: "# planted\n"})
    tip = repo.git("rev-parse", "HEAD")
    path, marker, log = _attempt("runner-green", "green")
    rc = ll.run_attempt(path)
    rec = coord.read_json(path, {})
    lines = log.read_text(encoding="utf-8").splitlines()
    expect.equal("the runner makes the asked run in the landing class, then the landing runs and its outcome is the "
                 "attempt's", (rc, rec.get("rc"), rec.get("verdict"), marker.is_file()),
                 (0, 0, "ENQUEUED pr=1 planted", True))
    expect.equal("the tool's lines stand before the landing's in the attempt's log",
                 [x for x in lines if x.startswith(("tool: ", "=== "))],
                 ["tool: --legs repo-drift as landing",
                  f"=== LINUX GATE: GREEN (legs selftests repo-drift inert-watch; HEAD {tip[:9]}) ===",
                  verdict_line.render("ENQUEUED pr=1 planted", "wlin")])
    expect.equal("and the landing would read the record the run left as proof of the tip",
                 (linux_gate_record.read(repo.path).head, ll.linux_tested(repo.path, tip).ok), (tip, True))


def case_050_the_runner_ends_an_attempt_the_host_could_not_test(expect):
    (repo.path / linux_gate_record.LINUX_GATE_RESULTS / linux_gate_record.RECORD).unlink()
    path, marker, log = _attempt("runner-not-run", "notrun")
    rc = ll.run_attempt(path)
    rec = coord.read_json(path, {})
    expect.equal("the attempt ends exit 2, the class the lane retries once, with the LINUX NOT RUN verdict, and the "
                 "landing never ran", (rc, rec.get("rc"), ll.classify(rec), str(rec.get("verdict")).startswith("LINUX NOT RUN — "),
                                       "NOT RUN [host]" in str(rec.get("verdict")), marker.exists()),
                 (ll.EXIT_STATE, ll.EXIT_STATE, ll.ONCE, True, True, False))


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
    path, marker, log = _attempt("runner-unmarked", "notrun")
    rec = json.loads(path.read_text(encoding="utf-8"))
    path.write_text(json.dumps({k: v for k, v in rec.items() if k != "linux_first"}), encoding="utf-8", newline="\n")
    rc = ll.run_attempt(path)
    expect.equal("an attempt not marked runs its command and no tool",
                 (rc, marker.is_file(), "LINUX GATE" in log.read_text(encoding="utf-8")), (0, True, False))


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
