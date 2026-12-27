#!/usr/bin/env python3
"""Cases of prove_release.py's reading of a directory of packages. What it proves of them needs the packages: the release workflow
runs it. Run: PYTHONPATH=scripts python scripts/selftests/release/prove_release/test_prove_release.py"""
from __future__ import annotations

import sys

import selftest_cases
from standard_streams import ensure_utf8

pr = selftest_cases.subject(__file__)   # scripts/release/prove_release.py

NAMES = [f"{p}.1.2.3-preview.4.nupkg" for p in pr.PACKAGES] + [f"{pr.RUNTIME}.1.2.3-preview.4.snupkg"]


def _refusal(names) -> str:
    try:
        pr.release_version(names)
    except pr.NotProven as e:
        return str(e)
    return ""


def case_01_the_packages_of_a_release(expect):
    expect.equal("the version they share", pr.release_version(NAMES), "1.2.3-preview.4")
    expect("a package that names others is pushed after them", [pr.PACKAGES.index(p) for p in (pr.RUNTIME, pr.PORTABLE, pr.TOOL, pr.SDK, pr.TEMPLATES)]
           == sorted(pr.PACKAGES.index(p) for p in (pr.RUNTIME, pr.PORTABLE, pr.TOOL, pr.SDK, pr.TEMPLATES)))


def case_02_what_is_no_release(expect):
    expect("a missing package", "a release has" in _refusal(NAMES[1:]))
    expect("a package too many", "a release has" in _refusal([*NAMES, "WiseOwl.COBOL.Tests.1.2.3-preview.4.nupkg"]))
    expect("two versions", "several versions" in _refusal([NAMES[0].replace("1.2.3", "1.2.4"), *NAMES[1:]]))
    expect("a file that is no package", "notes.txt" in _refusal([*NAMES, "notes.txt"]))


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
