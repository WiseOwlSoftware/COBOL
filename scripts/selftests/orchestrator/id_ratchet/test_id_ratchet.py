#!/usr/bin/env python3
"""Cases of id_ratchet.py, the drift test that the count of kb/Work ids cited in scripts/orchestrator only goes down: the
count is of DISTINCT ids over every text file of the tree (the ratchet file and compiled caches excepted), and the real
tree's count must equal the number in id_ratchet.json. A change that cites a new id fails here until it removes one;
a change that removes ids records the fall with `python scripts/orchestrator/id_ratchet.py --lower` in the same change.
Run: python scripts/self_tests.py --only scripts/selftests/orchestrator/id_ratchet/test_id_ratchet.py"""
from __future__ import annotations

import sys

import selftest_cases
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

ir = selftest_cases.subject(__file__)   # scripts/orchestrator/id_ratchet.py


def case_010_the_count_is_of_distinct_ids_over_every_text_file_but_the_ratchet(expect):
    d = scratch_dir("id-ratchet-")
    (d / "sub").mkdir()
    (d / "__pycache__").mkdir()
    (d / "a.py").write_text("# PB12 and PB12 again; PB3x is not an id; XPB9 neither\n", encoding="utf-8", newline="\n")
    (d / "sub" / "b.ps1").write_text("# PB7, PB12\n", encoding="utf-8", newline="\n")
    (d / "__pycache__" / "c.txt").write_text("PB99\n", encoding="utf-8", newline="\n")
    (d / "bin.dat").write_bytes(b"\xff\xfe PB55")
    ratchet = d / "id_ratchet.json"
    ratchet.write_text('{"max": 1} PB88\n', encoding="utf-8", newline="\n")
    expect.equal("PB12 once, PB7 once; the cache, the binary file and the ratchet file name none",
                 ir.cited_ids(d, ratchet), {"PB12", "PB7"})


def case_020_the_ratchet_equals_the_trees_count(expect):
    count, top = len(ir.cited_ids()), ir.read_max()
    expect(f"scripts/orchestrator cites {count} distinct kb/Work ids and the ratchet is {top}: above it, remove citations; "
           "below it, run python scripts/orchestrator/id_ratchet.py --lower in the same change (a fall left unrecorded is "
           "headroom for the next change)", count == top)


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
