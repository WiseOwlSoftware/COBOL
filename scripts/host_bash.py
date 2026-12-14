#!/usr/bin/env python3
"""host_bash.py - THE BASH A HOST RUNS A REPOSITORY SCRIPT WITH.

    import host_bash
    subprocess.run([host_bash.bash(), "scripts/<name>.sh", ...])

On Windows it is Git for Windows' own bash, found from git's install directory (`git --exec-path` is
<root>/mingw64/libexec/git-core). A bare `bash` handed to CreateProcess is System32's WSL launcher, which runs the
script in Linux (exit 127 for a Windows path), and a PATH lookup finds that launcher first on a host whose PATH puts
System32 ahead of Git (a CI runner's can); git's own directory names the same bash on every Windows host. On every
other host it is the `bash` the PATH names.
"""
from __future__ import annotations

import functools
import os
import shutil
import subprocess
from pathlib import Path


def bash() -> str:
    """The bash this host runs a repository script with (module doc). Raises OSError on a Windows host whose git
    cannot be asked or has no bash."""
    return _git_bash() if os.name == "nt" else shutil.which("bash") or "bash"


@functools.cache
def _git_bash() -> str:
    r = subprocess.run(["git", "--exec-path"], capture_output=True, text=True, encoding="utf-8")
    exec_path = r.stdout.strip()
    if r.returncode != 0 or not exec_path:
        raise OSError(f"`git --exec-path` failed (exit {r.returncode}): {r.stderr.strip()}")
    root = Path(exec_path).parents[2]
    for candidate in (root / "bin" / "bash.exe", root / "usr" / "bin" / "bash.exe"):
        if candidate.is_file():
            return str(candidate)
    raise OSError(f"no Git Bash under git's install directory {root} (from `git --exec-path` = {exec_path})")
