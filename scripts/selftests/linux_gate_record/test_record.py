#!/usr/bin/env python3
"""Cases of linux_gate_record.py: a run's record is written from the statuses its legs left and read back whole; a
worktree with no run holds none; a file that is no record of this schema is said, never read as a run or as none; a
record is proof of the whole run only when it reads GREEN with every leg of REQUIRED; and the question's READY line
is no verdict of a run.
Run: python scripts/self_tests.py --only scripts/selftests/linux_gate_record/test_record.py"""
from __future__ import annotations

import contextlib
import datetime as dt
import io
import json
import sys

import selftest_cases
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
                 (rc, HEAD[:12] in text, RED in text, "  repo-drift: RED" in text, "no proof of the whole run" in text),
                 (1, True, True, True, True))
    proved, results = _run("linux-record-cli-green", ASKED)
    lr.write(results, HEAD, GREEN, AT)
    rc, text = _shown("show", "--worktree", str(proved))
    expect.equal("`show` says a green run of the asked legs is proof (exit 0)",
                 (rc, "proof of the whole run at that head" in text), (0, True))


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

    expect.equal("the whole run is the tool with the one leg, and the legs that run then",
                 (lr.COMMAND, lr.REQUIRED), ("bash scripts/linux-gate.sh --legs repo-drift",
                                             ("selftests", "repo-drift", "inert-watch")))
    expect.equal("a green run of the asked legs is proof, and so is a green run of every leg",
                 (problem(GREEN, ASKED), problem(GREEN, {**ASKED, "selftests-built": "GREEN", "unit": "GREEN"})),
                 ("", ""))
    expect.equal("a red run is no proof, and its record reads red",
                 (problem(RED, {**ASKED, "repo-drift": "RED"}).startswith("it read RED (failed or not run: repo-drift"),
                  lr.Record(HEAD, RED, {}, "x").red, lr.Record(HEAD, GREEN, ASKED, "x").red), (True, True, False))
    other = problem("=== LINUX GATE: GREEN (legs unit; HEAD 012345678) ===", {"unit": "GREEN", "inert-watch": "GREEN"})
    expect.equal("a green run of other legs did not run the whole run, and says which legs it lacks",
                 other.startswith("it did not run selftests, repo-drift GREEN (its legs: inert-watch GREEN, unit GREEN"),
                 True)
    expect.equal("a line that is no verdict line of the tool is no proof: it reads red",
                 (problem("GREEN", ASKED), lr.Record(HEAD, "GREEN", ASKED, "x").red),
                 ("its record holds no verdict line of the tool ('GREEN')", True))


READY_LINE = "=== LINUX GATE: READY (HEAD 012345678, legs repo-drift: planted) ==="
BUSY = "=== LINUX GATE: BUSY — another Linux gate of this tree is running (pid 7); this run touched nothing ==="


def case_050_a_verdict_line_is_read_and_the_ready_answer_is_none(expect):
    got = lr.verdict_of("=== LINUX GATE: NOT RUN [host] (this host is not Linux and has no WSL) ===")
    expect.equal("a verdict line of the tool is read with its cause's class",
                 (got.word, got.cause.tag, got.branch_carried), ("NOT RUN", "host", False))
    expect.equal("a busy line reads BUSY; the READY answer, and a line of another gate, are no verdict of the tool",
                 (lr.verdict_of(BUSY) == lr.gate_verdict.BUSY_READING, lr.verdict_of(READY_LINE),
                  lr.verdict_of("=== BUILD-LOCAL GATE: GREEN ===")), (True, None, None))


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
