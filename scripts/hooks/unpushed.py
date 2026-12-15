#!/usr/bin/env python3
"""Stop hook — surface unpushed commits.

Project rule: commit AND push every checkpoint. Work that is committed but not pushed is invisible to the owner and
lost to a machine failure. Read-only; silent when the branch is up to date or has no upstream.
"""
import json
import pathlib
import sys
sys.path.append(str(pathlib.Path(__file__).resolve().parents[1]))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402
from pipeline import git  # noqa: E402  (the one door to git)

ensure_utf8()

REPO = pathlib.Path(__file__).resolve().parents[2]


def bail() -> None:
    sys.exit(0)


try:
    r = git.run("log", "--oneline", "@{u}..HEAD", cwd=REPO, timeout=30, check=False)
except Exception:  # noqa: BLE001
    bail()

if r.returncode != 0:  # no upstream configured
    bail()

count = len([line for line in r.stdout.splitlines() if line.strip()])
if count == 0:
    bail()

json.dump(
    {"systemMessage": f"⚠ {count} unpushed commit(s) — project rule: commit AND push every checkpoint."},
    sys.stdout,
)
