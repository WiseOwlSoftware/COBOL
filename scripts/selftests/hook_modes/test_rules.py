#!/usr/bin/env python3
"""The hook-mode rule on planted repositories: a tracked hook whose index mode is 100644 is RED and named, a clean set is
GREEN, and a repository with no hook or no git is RED, never a clean tree."""
import sys

import selftest_cases
from scratch_repo import ScratchRepo, scratch_dir
from standard_streams import ensure_utf8

hm = selftest_cases.subject(__file__)   # scripts/hook_modes.py


def _index_only(**modes):
    """A planted repository whose INDEX holds `.githooks/<name>` at each given mode, written with `git update-index`."""
    repo = ScratchRepo.init(scratch_dir("hook-modes-"))
    blob = repo.git("hash-object", "-w", "--stdin", input="#!/bin/sh\n")
    for name, mode in modes.items():
        repo.git("update-index", "--add", "--cacheinfo", f"{mode},{blob},.githooks/{name}")
    return repo.path


def case_00_only_a_mode_other_than_100755_is_a_finding(expect):
    expect.equal("100644 is a finding, 100755 is not",
                 hm.non_executable([(".githooks/a", "100755"), (".githooks/b", "100644")]), [(".githooks/b", "100644")])
    expect.equal("a symlink mode is a finding too", hm.non_executable([(".githooks/l", "120000")]), [(".githooks/l", "120000")])


def case_01_the_audit_reads_the_index_and_is_red_on_a_planted_100644_hook(expect):
    rc, report = hm.check(_index_only(**{"pre-commit": "100644", "pre-push": "100755"}))
    expect("a 100644 hook is RED, naming it and no other", rc == 1 and ".githooks/pre-commit: index mode 100644" in report
           and "pre-push:" not in report and "1 of 2" in report, report)
    rc, report = hm.check(_index_only(**{"pre-commit": "100755", "pre-push": "100755"}))
    expect("all-executable hooks are GREEN", rc == 0 and "GREEN — 2 hook(s)" in report, report)


def case_02_a_broken_enumeration_is_red(expect):
    rc, report = hm.check(_index_only())
    expect("a repository with no hook is RED, never a clean tree", rc == 1 and "enumeration is broken" in report, report)
    rc, report = hm.check(scratch_dir("hook-modes-nogit-"))
    expect("a directory git cannot enumerate is RED", rc == 1 and "failed" in report, report)


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
