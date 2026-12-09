#!/usr/bin/env python3
"""The re-key of stored unit dispositions (kb/Work PB6830): a unit whose key moved is found by its clause and label with
its old (norm-only) key, its new key and its order among the clause's units of that key; a unit whose key did not move
is not listed."""
import sys

import selftest_cases
from standard_streams import ensure_utf8

R = selftest_cases.subject(__file__)   # scripts/spec/rekey_unit_digests.py
import text_units  # noqa: E402  (scripts/spec is on the path once the subject is loaded)


def case_00_only_a_unit_whose_key_moved_is_listed(expect):
    lines = ["| Sign | Effect |", "|---|---|", "| + | The effect of the literal +1 |", "| – | The effect of the literal -1 |",
             "", "A paragraph of words, which keeps its key."]
    units = {"8.7.1": text_units.segment(list(enumerate(lines, start=1)))}
    moved = R.rekeys(units)
    expect("both rows moved, each to order 0, from the one old key",
           sorted(moved) == [("8.7.1", "T1.1"), ("8.7.1", "T1.2")]
           and {m[0] for m in moved.values()} == {R.norm_only("+ | The effect of the literal +1")}
           and all(m[2] == 0 and m[1] != m[0] for m in moved.values()))
    expect("the paragraph keeps its key", ("8.7.1", "p1") not in moved)
    empty = {"13.16.38.5": text_units.segment(list(enumerate(["| Symbol | A |", "|---|---|", "| + |  |"], start=1)))}
    expect("a row of symbols leaves the empty string's key", R.rekeys(empty)["13.16.38.5", "T1.1"][0] == "da39a3ee5e6b")


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
