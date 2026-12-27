#!/usr/bin/env python3
"""Cases of attach.py: what it adds to a release, and what refuses the step before anything is added.
Run: PYTHONPATH=scripts python scripts/selftests/release/attach/test_attach.py"""
from __future__ import annotations

import hashlib
import sys

import selftest_cases
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

at = selftest_cases.subject(__file__)   # scripts/release/attach.py

COMMIT = "a" * 40
TAG = {"sha": COMMIT}


def _files():
    root = scratch_dir("attach-")
    out = []
    for name in ("one.zip", "two.zip"):
        (root / name).write_bytes(name.encode())
        out.append(root / name)
    return out


def _held(name: str, content: bytes) -> dict:
    return {"name": name, "digest": f"sha256:{hashlib.sha256(content).hexdigest()}"}


def case_01_what_is_missing_is_added(expect):
    files = _files()
    expect.equal("everything, on an empty release", at.plan(files, COMMIT, TAG, {"assets": []}), (files, []))
    expect.equal("the rest, after an attempt that broke off", at.plan(files, COMMIT, TAG, {"assets": [_held("one.zip", b"one.zip")]}), (files[1:], []))
    both = {"immutable": True, "assets": [_held(f.name, f.read_bytes()) for f in files]}
    expect.equal("nothing, when the draft had them, though the release is immutable", at.plan(files, COMMIT, TAG, both), ([], []))


def case_02_nothing_is_replaced(expect):
    files = _files()
    for label, held in (("other bytes", _held("one.zip", b"other")), ("no digest", {"name": "one.zip"})):
        adds, why = at.plan(files, COMMIT, TAG, {"assets": [held]})
        expect(f"a file of the same name with {label} refuses the whole step", not adds and len(why) == 1 and "one.zip" in why[0], str(why))


def case_03_what_else_refuses(expect):
    files = _files()
    for label, tag, release in (("a tag that names another commit", {"sha": "b" * 40}, {"assets": []}), ("a tag GitHub does not know", {}, {"assets": []}),
                                ("no release", TAG, {}), ("an immutable release that lacks a file", TAG, {"immutable": True, "assets": []})):
        adds, why = at.plan(files, COMMIT, tag, release)
        expect(f"{label} is refused", not adds and len(why) == 1, str(why))


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
