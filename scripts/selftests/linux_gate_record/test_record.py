#!/usr/bin/env python3
"""Cases of linux_gate_record.py: a run's record is written from the statuses its legs left and read back whole; a
worktree with no run holds none; a file that is no record of this schema is said, never read as a run or as none; a
record is proof for a landing only when it reads GREEN with every leg the landing asks for; the one start of that
run hands the tool its legs, the caller's environment and the caller's log; and the one start of the question reads the
tool's answer through a pipe: READY only at exit 0, else the line the run would have ended on, or what happened instead,
and a READY line is no verdict of a run.
Run: python scripts/self_tests.py --only scripts/selftests/linux_gate_record/test_record.py"""
from __future__ import annotations

import contextlib
import datetime as dt
import io
import json
import os
import sys

import selftest_cases
from detached import open_shared_log
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

lr = selftest_cases.subject(__file__)   # scripts/linux_gate_record.py

HEAD = "0123456789abcdef0123456789abcdef01234567"
GREEN = "=== LINUX GATE: GREEN (legs selftests repo-drift inert-watch; HEAD 012345678) ==="
RED = "=== LINUX GATE: RED (failed or not run: repo-drift; HEAD 012345678; logs in TestResults/linux-gate/) ==="
AT = dt.datetime(2030, 1, 2, 3, 4, 5, tzinfo=dt.timezone.utc)
ASKED = {"selftests": "GREEN", "repo-drift": "GREEN", "selftests-built": "NOT RUN", "inert-watch": "GREEN"}


def _run(prefix, legs):
    """A worktree whose results directory holds the status file each leg of a run wrote."""
    wt = scratch_dir(prefix)
    results = wt / lr.LINUX_GATE_RESULTS
    results.mkdir(parents=True)
    for leg, status in legs.items():
        (results / f"{leg}{lr.STATUS_SUFFIX}").write_text(status + "\n", encoding="utf-8", newline="\n")
    return wt, results


def _shown(*argv):
    out = io.StringIO()
    with contextlib.redirect_stdout(out):
        rc = lr.main(list(argv))
    return rc, out.getvalue()


def case_010_a_run_s_record_is_written_from_its_legs_statuses_and_read_back(expect):
    wt, results = _run("linux-record-green", ASKED)
    (results / "selftests.log").write_text("a log is no status\n", encoding="utf-8", newline="\n")
    written = lr.write(results, HEAD, GREEN, AT)
    got = lr.read(wt)
    expect.equal("the record holds the head, the verdict line, every leg's status and when the run ended",
                 (got, got == written), (lr.Record(HEAD, GREEN, ASKED, "2030-01-02T03:04:05Z"), True))
    raw = (results / lr.RECORD).read_bytes()
    expect.equal("it is one file of this schema with LF line ends, and no temporary file is left beside it",
                 (json.loads(raw)["schema"], b"\r" in raw, sorted(p.name for p in results.glob("record*"))),
                 (lr.SCHEMA, False, [lr.RECORD]))
    lr.write(results, HEAD, RED, AT)
    expect.equal("a later run's record replaces it: the directory holds the newest run alone",
                 lr.read(wt).verdict, RED)


def case_020_the_command_line_writes_and_shows_it(expect):
    wt, results = _run("linux-record-cli", {"selftests": "GREEN", "repo-drift": "RED"})
    rc = lr.main(["write", "--results", str(results), "--head", HEAD, "--verdict", RED])
    got = lr.read(wt)
    expect.equal("`write` is the tool's call as its run ends: the verdict line reaches the record as given",
                 (rc, got.head, got.verdict, got.legs), (0, HEAD, RED, {"repo-drift": "RED", "selftests": "GREEN"}))
    rc, text = _shown("show", "--worktree", str(wt))
    expect.equal("`show` prints the head, the verdict line and each leg, and says a red run is no proof (exit 1)",
                 (rc, HEAD[:12] in text, RED in text, "  repo-drift: RED" in text, "no proof for a landing" in text),
                 (1, True, True, True, True))
    proved, results = _run("linux-record-cli-green", ASKED)
    lr.write(results, HEAD, GREEN, AT)
    rc, text = _shown("show", "--worktree", str(proved))
    expect.equal("`show` says a green run of the asked legs is proof (exit 0)",
                 (rc, "proof for a landing of a tip that head covers" in text), (0, True))


def case_030_no_run_is_none_and_a_file_that_is_no_record_is_said(expect):
    wt = scratch_dir("linux-record-none")
    rc, text = _shown("show", "--worktree", str(wt))
    expect.equal("a worktree no Linux run ended in holds no record: None, and `show` says so, with the command, exit 1",
                 (lr.read(wt), rc, "is absent" in text, lr.COMMAND in text), (None, 1, True, True))
    refused = []
    for name, body in (("torn", '{"schema": 1, "head": "'), ("another schema", json.dumps({"schema": 0, "head": HEAD})),
                       ("a field missing", json.dumps({"schema": lr.SCHEMA, "head": HEAD, "verdict": GREEN})),
                       ("a field of another type", json.dumps({"schema": lr.SCHEMA, "head": HEAD, "verdict": GREEN,
                                                               "legs": ["selftests"], "at": "x"})),
                       ("no head", json.dumps({"schema": lr.SCHEMA, "head": "", "verdict": GREEN, "legs": {}, "at": "x"}))):
        bad, results = _run("linux-record-bad", {})
        (results / lr.RECORD).write_text(body, encoding="utf-8", newline="\n")
        try:
            lr.read(bad)
            refused.append((name, "read"))
        except lr.Unreadable as exc:
            refused.append((name, str(results / lr.RECORD) in str(exc)))
    expect.equal("a torn file, another schema, a missing field, a field of another type and an empty head are each "
                 "Unreadable, naming the file",
                 refused, [(n, True) for n in ("torn", "another schema", "a field missing", "a field of another type",
                                               "no head")])
    rc, text = _shown("show", "--worktree", str(bad))
    expect.equal("`show` says an unreadable record with exit 2", (rc, "is no record of a Linux run" in text), (2, True))


def case_040_a_record_is_proof_only_green_with_every_asked_leg_green(expect):
    def problem(verdict, legs):
        return lr.Record(HEAD, verdict, legs, "x").problem()

    expect.equal("the run a landing asks for is the tool with the one leg, and the legs that run then",
                 (lr.COMMAND, lr.REQUIRED), ("bash scripts/linux-gate.sh --legs repo-drift",
                                             ("selftests", "repo-drift", "inert-watch")))
    expect.equal("a green run of the asked legs is proof, and so is a green run of every leg",
                 (problem(GREEN, ASKED), problem(GREEN, {**ASKED, "selftests-built": "GREEN", "unit": "GREEN"})),
                 ("", ""))
    expect.equal("a red run is no proof, and its record reads red",
                 (problem(RED, {**ASKED, "repo-drift": "RED"}).startswith("it read RED (failed or not run: repo-drift"),
                  lr.Record(HEAD, RED, {}, "x").red, lr.Record(HEAD, GREEN, ASKED, "x").red), (True, True, False))
    other = problem("=== LINUX GATE: GREEN (legs unit; HEAD 012345678) ===", {"unit": "GREEN", "inert-watch": "GREEN"})
    expect.equal("a green run of other legs did not run what the landing asks for, and says which legs it lacks",
                 other.startswith("it did not run selftests, repo-drift GREEN (its legs: inert-watch GREEN, unit GREEN"),
                 True)
    expect.equal("a line that is no verdict line of the tool is no proof: it reads red",
                 (problem("GREEN", ASKED), lr.Record(HEAD, "GREEN", ASKED, "x").red),
                 ("its record holds no verdict line of the tool ('GREEN')", True))


def case_050_the_tool_s_newest_verdict_is_read_from_a_log(expect):
    log = "\n".join(("linux-gate: Linux clone of HEAD 012345678",
                     "=== LINUX GATE: BUSY — another Linux gate of this tree is running (pid 7); this run touched nothing ===",
                     "land lane: waits",
                     "=== LINUX GATE: NOT RUN [host] (this host is not Linux and has no WSL) ===",
                     "a line after it"))
    line = lr.last_line(log)
    got = lr.verdict_of(line)
    expect.equal("the newest verdict line of the tool is the one read, with its cause's class",
                 (line, got.word, got.cause.tag, got.branch_carried),
                 ("=== LINUX GATE: NOT RUN [host] (this host is not Linux and has no WSL) ===", "NOT RUN", "host", False))
    expect.equal("a busy line reads BUSY, and a log with no verdict line of the tool holds none",
                 (lr.verdict_of(lr.last_line(log.split("land lane")[0])) == lr.gate_verdict.BUSY_READING,
                  lr.last_line("=== BUILD-LOCAL GATE: GREEN ===\nno line of the tool")), (True, None))


def case_060_the_one_start_runs_the_tool_with_its_legs_in_the_worktree(expect):
    wt = scratch_dir("linux-record-run")
    (wt / "scripts").mkdir()
    (wt / lr.TOOL).write_text('echo "args: $*"\necho "class: ${COBOL_GATE_CLASS:-none}"\necho "in: $(basename "$(pwd)")"\n'
                              "exit 7\n", encoding="utf-8", newline="\n")
    log = wt / "attempt.log"
    log.write_text("an earlier line\n", encoding="utf-8", newline="\n")
    # the log the landing lane hands it: one several processes append to, opened for append alone
    with open_shared_log(log) as out:
        rc = lr.run(wt, out, {**os.environ, "COBOL_GATE_CLASS": "landing"})
        out.write(b"a later line\n")
    expect.equal("the tool runs in the worktree with the asked leg and the caller's environment, every line the script "
                 "prints is appended to the caller's shared log in order, and its exit code is the answer",
                 (rc, log.read_text(encoding="utf-8").splitlines()),
                 (7, ["an earlier line", "args: --legs repo-drift", "class: landing", f"in: {wt.name}", "a later line"]))


READY_LINE = "=== LINUX GATE: READY (HEAD 012345678, legs repo-drift: planted) ==="
TOOLCHAIN = "=== LINUX GATE: NOT RUN [toolchain] (planted) ==="
BUSY = "=== LINUX GATE: BUSY — another Linux gate of this tree is running (pid 7); this run touched nothing ==="
ARGUMENTS = "=== LINUX GATE: NOT RUN [arguments] (planted) ==="


def case_070_the_question_s_one_start_reads_the_tool_s_answer_through_a_pipe(expect):
    wt = scratch_dir("linux-record-ready")
    (wt / "scripts").mkdir()
    (wt / lr.TOOL).write_text("\n".join(('echo "$*" > args.txt', 'echo "linux-gate: a line before the answer"',
                                         "read -r mode < mode.txt", 'case "$mode" in',
                                         f'  ready) echo "{READY_LINE}"; exit 0 ;;',
                                         f'  late) echo "{READY_LINE}"; exit 1 ;;',
                                         f'  toolchain) echo "{TOOLCHAIN}"; exit 2 ;;',
                                         f'  busy) echo "{BUSY}"; exit 3 ;;', "  hang) sleep 60 ;;", "esac",
                                         'echo "scripts/linux-gate.sh: line 9: x: unbound variable" >&2; exit 1', "")),
                              encoding="utf-8", newline="\n")
    got = {}
    for mode in ("ready", "late", "toolchain", "busy", "silent"):
        (wt / "mode.txt").write_text(mode + "\n", encoding="utf-8", newline="\n")
        got[mode] = lr.ready(wt)
    (wt / "mode.txt").write_text("hang\n", encoding="utf-8", newline="\n")
    bound, lr.READY_LIMIT_S = lr.READY_LIMIT_S, 2
    try:
        hung = lr.ready(wt)
    finally:
        lr.READY_LIMIT_S = bound
    expect.equal("a question the tool does not answer within its bound is a no that says so (its tree is ended)",
                 hung, (False, f"the tool did not answer `{lr.QUESTION}` within 2 s"))
    expect.equal("the question is the tool with the asked leg and --ready, in the worktree",
                 ((wt / "args.txt").read_text(encoding="utf-8").strip(), lr.QUESTION),
                 ("--legs repo-drift --ready", "bash scripts/linux-gate.sh --legs repo-drift --ready"))
    expect.equal("READY at exit 0 is the one yes; the run's own NOT RUN and BUSY lines are the no, as the tool printed "
                 "them; READY at another exit and no line of the tool's own are a no that says what happened",
                 got, {"ready": (True, READY_LINE),
                       "late": (False, f"the tool answered READY with exit 1, not 0: {READY_LINE}"),
                       "toolchain": (False, TOOLCHAIN), "busy": (False, BUSY),
                       "silent": (False, f"the tool printed no line of its own for `{lr.QUESTION}` (exit 1): "
                                         "scripts/linux-gate.sh: line 9: x: unbound variable")})
    expect.equal("a READY line is no verdict of a run: verdict_of reads none in it, and a log's newest verdict line is "
                 "read past it", (lr.verdict_of(READY_LINE), lr.last_line(f"{RED}\n{READY_LINE}\n")), (None, RED))
    expect.equal("NOT RUN [arguments] alone predicts nothing of the run (no_prediction): the question's own argument is "
                 "the one the run is not given; every other answer, and a line that is none of the tool's, does",
                 [lr.no_prediction(x) for x in (ARGUMENTS, TOOLCHAIN, BUSY, READY_LINE, GREEN, RED, got["silent"][1],
                                                hung[1])],
                 [True, False, False, False, False, False, False, False])


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
