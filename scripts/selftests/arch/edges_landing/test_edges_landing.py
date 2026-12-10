#!/usr/bin/env python3
"""The tolerated edges' landing check on planted edges files: a pair or row added at an unchanged census key is refused,
naming the row and both counts; a rename, a fall, a recorded census and an absent file pass; and against a scratch
repository the check reads both revisions as committed and exits 1 on a refusal, 0 on a pass."""
import subprocess
import sys
import tempfile
from pathlib import Path

import selftest_cases
from standard_streams import ensure_utf8

M = selftest_cases.subject(__file__)   # scripts/arch/edges_landing.py


def _doc(census, *rows):
    return {"census": census, "tolerated": [{"from": f, "to": t, "pairs": [{"from": f"{f}.T{i}", "to": f"{t}.U"}
                                                                           for i in range(n)]} for f, t, n in rows]}


BASE = _doc("c1", ("A", "B", 2), ("C", "D", 1))


def case_01_a_grown_row_at_the_same_census_key_is_refused(expect):
    expect.equal("a pair added at the same census key names the row and both counts",
                 M.grown(BASE, _doc("c1", ("A", "B", 3), ("C", "D", 1))), ["A -> B: 2 -> 3 walked pair(s)"])
    expect.equal("a new row at the same census key is refused",
                 M.grown(BASE, _doc("c1", ("A", "B", 2), ("C", "D", 1), ("E", "F", 1))),
                 ["E -> F: a new tolerated row (1 pair(s))"])
    expect.equal("a head with rows over a base with no edges file: nothing measured them",
                 M.grown(None, _doc("c1", ("A", "B", 1))), ["A -> B: a new tolerated row (1 pair(s))"])


def case_02_what_keeps_the_count_or_records_a_census_passes(expect):
    expect.equal("an unchanged file passes", M.grown(BASE, _doc("c1", ("A", "B", 2), ("C", "D", 1))), [])
    renamed = _doc("c1", ("A", "B", 2), ("C", "D", 1))
    renamed["tolerated"][0]["pairs"][0]["from"] = "A.Renamed"
    expect.equal("a renamed pair keeps the count and passes", M.grown(BASE, renamed), [])
    expect.equal("a removed pair or row passes (the ratchet owns falls)", M.grown(BASE, _doc("c1", ("A", "B", 1))), [])
    expect.equal("a pair added with a new census recorded passes",
                 M.grown(BASE, _doc("c2", ("A", "B", 3), ("C", "D", 1))), [])
    expect.equal("a head with no edges file passes", M.grown(BASE, None), [])


def case_03_the_check_reads_committed_revisions(expect):
    import json
    with tempfile.TemporaryDirectory() as tmp:
        root = Path(tmp)
        def git(*a):
            return subprocess.run(["git", *a], cwd=root, capture_output=True, text=True, check=True).stdout.strip()
        git("init", "--quiet")
        git("config", "user.email", "t@example.invalid")
        git("config", "user.name", "t")
        edges = root / M.EDGES_FILE
        edges.parent.mkdir(parents=True)
        def commit(doc, msg):
            edges.write_text(json.dumps(doc), encoding="utf-8", newline="\n")
            git("add", "-A")
            git("commit", "--quiet", "-m", msg)
            return git("rev-parse", "HEAD")
        base = commit(BASE, "base")
        grown = commit(_doc("c1", ("A", "B", 3), ("C", "D", 1)), "grown")
        edges.write_text(json.dumps(BASE), encoding="utf-8", newline="\n")   # uncommitted: never read
        expect.equal("a committed growth is refused (exit 1) whatever the working tree holds",
                     M.check(root, grown, base), 1)
        censused = commit(_doc("c2", ("A", "B", 3), ("C", "D", 1)), "census")
        expect.equal("the same growth with a recorded census passes (exit 0)", M.check(root, censused, base), 0)
        try:
            M.check(root, "no-such-rev", base)
            expect("an unreadable revision raises NotRun (never a pass)", False)
        except M.NotRun:
            pass


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
