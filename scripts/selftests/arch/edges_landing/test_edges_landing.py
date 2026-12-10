#!/usr/bin/env python3
"""The tolerated edges' landing check on planted edges files: a pair or row added at an unchanged census key is refused,
naming the row and both counts; a rename, a fall, a recorded census and an absent file pass; a `uses`-only growth
is outside the walked count (PB6991's open half); and against a scratch
repository the check reads both revisions as committed and exits 1 on a refusal, 0 on a pass."""
import json
import sys
import tempfile
from pathlib import Path

import selftest_cases
from scratch_repo import ScratchRepo
from standard_streams import ensure_utf8

M = selftest_cases.subject(__file__)   # scripts/arch/edges_landing.py


def _doc(census, *rows):
    return {"census": census, "tolerated": [{"from": f, "to": t, "pairs": [{"from": f"{f}.T{i}", "to": f"{t}.U"}
                                                                           for i in range(n)]} for f, t, n in rows]}


BASE = _doc("c1", ("A", "B", 2), ("C", "D", 1))


def _commit(repo, doc, message):
    repo.commit(message, {M.EDGES_FILE: json.dumps(doc)})
    return repo.git("rev-parse", "HEAD").strip()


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
    with tempfile.TemporaryDirectory() as tmp:
        repo = ScratchRepo.init(Path(tmp) / "r")
        base = _commit(repo, BASE, "base")
        grown = _commit(repo, _doc("c1", ("A", "B", 3), ("C", "D", 1)), "grown")
        repo.write({M.EDGES_FILE: json.dumps(BASE)})   # uncommitted: never read
        expect.equal("a committed growth is refused (exit 1) whatever the working tree holds",
                     M.check(repo.path, grown, base), 1)
        censused = _commit(repo, _doc("c2", ("A", "B", 3), ("C", "D", 1)), "census")
        expect.equal("the same growth with a recorded census passes (exit 0)", M.check(repo.path, censused, base), 0)
        try:
            M.check(repo.path, "no-such-rev", base)
            expect("an unreadable revision raises NotRun (never a pass)", False)
        except M.NotRun:
            pass


def case_04_a_census_only_growth_is_outside_the_walked_count(expect):
    # The boundary kb/Work PB6991 keeps `half`: a row's census `uses` rising at the same walked pairs and census key
    # (PB6902's ObjectComputerEmit -> AlphabetDef) is not this check's to see; closing that half changes this case.
    base, head = _doc("c1", ("A", "B", 2)), _doc("c1", ("A", "B", 2))
    base["tolerated"][0]["uses"], head["tolerated"][0]["uses"] = 1, 2
    expect.equal("a uses-only growth at unchanged pairs and census key is not judged", M.grown(base, head), [])


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
