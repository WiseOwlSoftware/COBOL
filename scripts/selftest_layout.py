#!/usr/bin/env python3
"""selftest_layout.py — THE CASE LAYOUT RULE: where a script's tests live (docs/rearchitecture/DESIGN-test-build-ci.md).

The tests of a script `<root>/<path>/<name>.<ext>`, for each live-tools root (`live_tools.ROOTS`), live in the directory
`<root>/selftests/<path>/<name>/`; `subject_of` is the ONE function of that rule (a test file's repository path to its
subject's), and `selftest_cases.subject` and `scratch_repo` call it. A test whose subject is no file under a root lives in
`<root>/selftests/_tree/<name>/`, the one directory whose subject the rule does not look up. A test file runs by hand:
`PYTHONPATH=scripts python <root>/selftests/<path>/<name>/test_<x>.py`.
"""
from __future__ import annotations

from pathlib import Path

import live_tools

REPO = Path(__file__).resolve().parents[1]
SELFTESTS = "selftests"
UNDER_TREE = "_tree"
#: The suffixes a subject script may have.
SUBJECT_SUFFIXES = (".py", ".sh", ".ps1", ".js", ".mjs", ".cmd")


def tree_parts(rel: str) -> tuple[str, list[str]] | None:
    """(the root, the path components below its `selftests/`) of a repository path under a `<root>selftests/` tree, or
    None for any other path."""
    for root in live_tools.ROOTS:
        prefix = f"{root}{SELFTESTS}/"
        if rel.startswith(prefix):
            return root, rel[len(prefix):].split("/")
    return None


def in_tree(rel: str) -> bool:
    """True for a repository path under a `<root>selftests/` tree (a case file, a fixtures file or a stray one)."""
    return tree_parts(rel) is not None


def subject_dir(rel: str) -> tuple[str, str] | None:
    """(the subject's path without its extension, the test directory's name) for a file or directory path under a
    `selftests/` tree whose directory is a subject's, else None (not under a tree, directly in it, or under `_tree`)."""
    parts = tree_parts(rel)
    if parts is None:
        return None
    root, below = parts
    dirs = below[:-1] if "." in below[-1] else below
    if not dirs or dirs[0] == UNDER_TREE:
        return None
    # the subject's directory is the test directory's path; the files of a test directory sit directly in it
    return f"{root}{'/'.join(dirs)}", dirs[-1]


def tests_dir_of(rel: str) -> str | None:
    """THE PATH RULE, inverted: the directory the tests of the script `rel` live in (`scripts/spec/work.py` ->
    `scripts/selftests/spec/work`), or None when `rel` is under no live root or is itself a test."""
    if in_tree(rel):
        return None
    for root in live_tools.ROOTS:
        if rel.startswith(root):
            stem = rel[len(root):].rpartition(".")[0]
            return f"{root}{SELFTESTS}/{stem}" if stem else None
    return None


def subject_of(rel: str, repo: Path = REPO) -> str | None:
    """THE PATH RULE (module docstring): the repository path of the script a test file `rel` tests, or None when `rel`
    is not under a `selftests/` tree, is a `_tree` test, or names a subject that does not exist."""
    found = subject_dir(rel)
    if found is None:
        return None
    stem, _ = found
    for suffix in SUBJECT_SUFFIXES:
        if (repo / f"{stem}{suffix}").is_file():
            return f"{stem}{suffix}"
    return None
