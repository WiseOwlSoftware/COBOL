#!/usr/bin/env python3
"""The files of the last N runs that saved something are kept for each workflow, and nothing of a run that has not ended
or that the script does not know is deleted."""
import sys

import selftest_cases
from standard_streams import ensure_utf8

K = selftest_cases.subject(__file__)   # scripts/ci_keep_last.py


def _ids(runs, artifacts, **keep):
    return sorted(a[0] for a in K.outdated(runs, artifacts, {f"{k}.yml": n for k, n in keep.items()}))


def case_the_last_runs_are_kept_for_each_workflow(expect):
    runs = {r: (w, f"2026-12-0{r}", True) for r, w in {1: "a.yml", 2: "b.yml", 3: "a.yml", 4: "a.yml"}.items()}
    artifacts = [(10 * r + k, r, 1) for r in runs for k in (0, 1)]
    expect.equal("the oldest run of a.yml goes with both its files", _ids(runs, artifacts, a=2, b=1), [10, 11])
    expect.equal("three kept: nothing goes", _ids(runs, artifacts, a=3, b=1), [])


def case_a_run_without_files_pushes_nothing_out(expect):
    runs = {r: ("a.yml", f"2026-12-0{r}", True) for r in range(1, 6)}
    expect.equal("two runs with files, two kept", _ids(runs, [(1, 1, 1), (2, 2, 1)], a=2), [])


def case_a_run_that_has_not_ended_and_an_unknown_one_are_kept(expect):
    runs = {1: ("a.yml", "2026-12-01", False), 2: ("a.yml", "2026-12-02", True), 3: ("a.yml", "2026-12-03", True),
            4: ("other.yml", "2026-12-01", True)}
    artifacts = [(1, 1, 1), (2, 2, 1), (3, 3, 1), (4, 4, 1), (5, None, 1), (6, 99, 1)]
    expect.equal("only the older ended run of a.yml goes", _ids(runs, artifacts, a=1), [2])


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
