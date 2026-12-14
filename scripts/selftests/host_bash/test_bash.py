#!/usr/bin/env python3
"""Cases of host_bash.py: the bash a host runs a repository script with runs a script, and on Windows it is Git for
Windows' own, never System32's WSL launcher.
Run: python scripts/self_tests.py --only scripts/selftests/host_bash/test_bash.py"""
from __future__ import annotations

import os
import subprocess
import sys
from pathlib import Path

import selftest_cases
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

hb = selftest_cases.subject(__file__)   # scripts/host_bash.py


def case_010_the_host_s_bash_runs_a_script_of_the_tree(expect):
    wt = scratch_dir("host-bash")
    (wt / "scripts").mkdir()
    (wt / "scripts" / "say.sh").write_text('echo "ran: $1 on $(uname -s)"\n', encoding="utf-8", newline="\n")
    r = subprocess.run([hb.bash(), "scripts/say.sh", "here"], cwd=wt, capture_output=True, text=True, encoding="utf-8")
    said = r.stdout.strip()
    expect.equal("it runs a script by the tree's own path, on this host (on Windows never inside WSL's Linux)",
                 (r.returncode, said.startswith("ran: here on "), "Linux" in said), (0, True, os.name != "nt"))


def case_020_on_windows_it_is_git_s_own_bash(expect):
    if os.name != "nt":
        expect.equal("on every other host it is the bash the PATH names", Path(hb.bash()).name, "bash")
        return
    found = hb.bash()
    expect.equal("on Windows it is bash.exe under git's install directory, never System32's WSL launcher",
                 ("system32" in found.lower(), Path(found).name.lower(), Path(found).is_file()), (False, "bash.exe", True))


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
