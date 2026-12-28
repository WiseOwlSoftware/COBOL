#!/usr/bin/env python3
"""suite_tree.py: the repository's files with those of the conformance suite.

`conformance-suite/` is a submodule, the private repository WiseOwlSoftware/COBOL-conformance-suite, so a plain `git ls-files` names
the folder and none of its files. A reader whose population holds the suite lists the tree with `ARGS` in front of its command
(`git *ARGS ls-files --recurse-submodules ...`) or calls `paths`. The other submodules (the licensed standards, the shared skills) are
no part of the population, checked out or not.

`paths(root, *pathspecs, untracked=False)` is the sorted repository paths, with `untracked` those not yet added and not ignored too.
"""
from __future__ import annotations

import subprocess
from collections.abc import Mapping
from pathlib import Path

SUITE = "conformance-suite"
#: Options of git itself, before its command.
ARGS = ("-c", "core.quotePath=false", "-c", "submodule.specs-private.active=false", "-c", "submodule.tools/claude-skills.active=false")


def _names(root: Path, args: list[str], env: Mapping[str, str] | None) -> list[str]:
    out = subprocess.run(["git", "-C", str(root), *args], capture_output=True, check=True, env=env).stdout
    return [p for p in out.decode("utf-8").split("\0") if p]


def is_checked_out(root: Path | str) -> bool:
    """Whether the suite's submodule is checked out in `root` (a tree of a test holds it as an ordinary folder, or not at all)."""
    return (Path(root) / SUITE / ".git").exists()


def paths(root: Path | str, *pathspecs: str, untracked: bool = False, env: Mapping[str, str] | None = None) -> list[str]:
    root = Path(root)
    tail = ["--", *pathspecs] if pathspecs else []
    found = set(_names(root, [*ARGS, "ls-files", "--recurse-submodules", "-z", *tail], env))
    if untracked:
        new = ["ls-files", "--others", "--exclude-standard", "-z"]
        found |= set(_names(root, [*ARGS, *new, *tail], env))
        if is_checked_out(root) and not pathspecs:
            found |= {f"{SUITE}/{p}" for p in _names(root / SUITE, [*ARGS, *new], env)}
    return sorted(found)
