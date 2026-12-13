#!/usr/bin/env python3
"""hook_modes.py — EVERY TRACKED FILE UNDER `.githooks/` IS EXECUTABLE IN THE INDEX (mode 100755).

    python scripts/hook_modes.py --check        # exit 1 naming every hook whose index mode is not 100755 (the gate's audit, CI's too)

⛔ WHY. git runs a hook only when the file is executable, and on Linux that is the mode the checkout takes from the index.
Windows ignores the mode, so a hook added there as 100644 works on the local gate and is silently skipped by Linux git
("The '.githooks/pre-commit' hook was ignored because it's not set as executable"), which turned the merge group red on the
lease_commit_guard self-test twice. The fact lives in the committed tree, so it gets a check over the committed tree, here.

THE RULE. `git ls-files -s -- .githooks` (the index, which Windows reports correctly) lists each tracked hook with its mode;
any mode other than 100755 is a finding. The fixer is `git update-index --chmod=+x <path>`. There is no allow-list: every
file in the hooks directory is one git may run.

A broken enumeration is RED and never a clean tree: no tracked hook at all means the wrong directory or no git, and a missing
observation is not a negative one.
"""
from __future__ import annotations

import argparse
import subprocess
import sys
from pathlib import Path

from standard_streams import ensure_utf8

REPO = Path(__file__).resolve().parents[1]
HOOKS_DIR = ".githooks"
EXECUTABLE = "100755"
VERDICT = "=== HOOK MODES: "


def non_executable(entries: list[tuple[str, str]]) -> list[tuple[str, str]]:
    """The (path, mode) pairs of `entries` whose mode is not EXECUTABLE, sorted by path."""
    return sorted((path, mode) for path, mode in entries if mode != EXECUTABLE)


def tracked_hooks(root: Path) -> list[tuple[str, str]]:
    """(path, index mode) of every tracked file under HOOKS_DIR at `root`."""
    out = subprocess.run(["git", "-C", str(root), "ls-files", "-s", "-z", "--", HOOKS_DIR],
                         capture_output=True, check=True).stdout.decode("utf-8")
    entries = []
    for record in filter(None, out.split("\0")):
        meta, _, path = record.partition("\t")
        entries.append((path, meta.split(" ")[0]))
    return entries


def check(root: Path = REPO) -> tuple[int, str]:
    """(exit code, report) of `--check` over the index at `root`."""
    try:
        hooks = tracked_hooks(root)
    except (subprocess.CalledProcessError, OSError) as e:
        return 1, f"{VERDICT}RED — `git ls-files` failed ({e}), so nothing was compared ==="
    if not hooks:
        return 1, f"{VERDICT}RED — no tracked file under {HOOKS_DIR}/ at {root}: the enumeration is broken, so the audit would compare nothing ==="
    bad = non_executable(hooks)
    if bad:
        lines = [f"    {path}: index mode {mode}" for path, mode in bad]
        return 1, "\n".join(lines + [
            f"{VERDICT}RED — {len(bad)} of {len(hooks)} hook(s) are not 100755 in the index, so Linux git ignores them. "
            "Fix with `git update-index --chmod=+x <path>` ==="])
    return 0, f"{VERDICT}GREEN — {len(hooks)} hook(s) under {HOOKS_DIR}/, all {EXECUTABLE} in the index ==="


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--check", action="store_true", required=True)
    ap.add_argument("--root", type=Path, default=REPO, help=argparse.SUPPRESS)
    args = ap.parse_args(argv)
    rc, report = check(args.root)
    print(report)
    return rc


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
