#!/usr/bin/env python3
"""Cases of compare_oracle.py's two kinds (kb/Work PB2350, PB2116): a parse capture's pair is its tokens and its trees,
each named when it differs (TOKENS, TREES) under the PARSE-ORACLE verdict, a gzipped blob is diffed as text, a manifest
that names no kind is an emit capture (CSHARP, DIAGNOSTICS, ARCH-ORACLE), and two captures of different kinds are a
usage error (exit 2), never a verdict.
Run: python scripts/self_tests.py --only scripts/selftests/arch/compare_oracle/test_compare_oracle.py"""
from __future__ import annotations

import contextlib
import gzip
import io
import json
import sys
import tempfile
from pathlib import Path

import selftest_cases
from standard_streams import ensure_utf8

co = selftest_cases.subject(__file__)   # scripts/arch/compare_oracle.py


def _manifest(directory: Path, cases: dict[str, list[str]], kind: str | None) -> Path:
    """A capture's manifest of `cases` under `directory`, written by the capture script's own writer; `kind` None writes
    the manifest an emit capture made before the parse kind existed (no kind line)."""
    rows = [[case_id, "pop", a, b] for case_id, (a, b) in cases.items()]
    path = directory / "manifest.json"
    co.capture_oracle.write_manifest(path, "a" * 40, False, rows, kind or "emit")
    if kind is None:
        data = json.loads(path.read_text(encoding="utf-8"))
        del data["kind"]
        path.write_text(json.dumps(data), encoding="utf-8", newline="\n")
    return path


def _compare(old: Path, new: Path, show: bool = False) -> tuple[int, str]:
    out = io.StringIO()
    with contextlib.redirect_stdout(out), contextlib.redirect_stderr(out):
        code = co.compare(old, new, show)
    return code, out.getvalue()


def case_a_manifest_without_a_kind_is_an_emit_capture(expect) -> None:
    with tempfile.TemporaryDirectory() as td:
        old = _manifest(Path(td, "old"), {"suite/x": ["c1", "d1"]}, None)
        new = _manifest(Path(td, "new"), {"suite/x": ["c1", "d2"]}, "emit")
        expect.equal("a manifest without a kind reads as emit", co.kind_of(json.loads(old.read_text(encoding="utf-8"))), "emit")
        code, text = _compare(old, new)
        expect.equal("the emit captures differ", code, 1)
        expect("an emit difference is named DIAGNOSTICS", "DIAGNOSTICS suite/x" in text and "CSHARP suite/x" not in text)
        expect("the verdict is the architecture oracle's", "=== ARCH-ORACLE: DIFFERENT" in text)


def case_a_parse_capture_names_its_tokens_and_trees(expect) -> None:
    with tempfile.TemporaryDirectory() as td:
        old_dir, new_dir = Path(td, "old"), Path(td, "new")
        old = _manifest(old_dir, {"suite/x": ["t1", "r1"], "suite/y": ["t2", "r2"]}, "parse")
        same = _manifest(Path(td, "same"), {"suite/x": ["t1", "r1"], "suite/y": ["t2", "r2"]}, "parse")
        code, text = _compare(old, same)
        expect.equal("two identical parse captures are IDENTICAL", code, 0)
        expect("the verdict is the parse oracle's", "=== PARSE-ORACLE: IDENTICAL — 2 cases" in text)
        (old_dir / "suite").mkdir(parents=True)
        (new_dir / "suite").mkdir(parents=True)
        (old_dir / "suite" / "y.trees.txt.gz").write_bytes(gzip.compress(b"compilationUnit\n DOT@4\n"))
        (new_dir / "suite" / "y.trees.txt.gz").write_bytes(gzip.compress(b"compilationUnit\n plant\n  DOT@4\n"))
        new = _manifest(new_dir, {"suite/x": ["t9", "r1"], "suite/y": ["t2", "r9"]}, "parse")
        code, text = _compare(old, new, show=True)
        expect.equal("a differing pair is DIFFERENT", code, 1)
        expect("a differing token stream is TOKENS", "TOKENS suite/x" in text and "TREES suite/x" not in text)
        expect("a differing tree is TREES", "TREES suite/y" in text and "TOKENS suite/y" not in text)
        expect("the gzipped blobs are diffed as text", "+  DOT@4" in text and "new/suite/y.trees.txt" in text)
        expect("the verdict counts the cases", "=== PARSE-ORACLE: DIFFERENT — 2 of 2 cases differ" in text)


def case_two_kinds_are_a_usage_error(expect) -> None:
    with tempfile.TemporaryDirectory() as td:
        emit = _manifest(Path(td, "emit"), {"suite/x": ["c1", "d1"]}, "emit")
        parse = _manifest(Path(td, "parse"), {"suite/x": ["c1", "d1"]}, "parse")
        code, text = _compare(emit, parse)
        expect.equal("an emit and a parse capture are not compared", code, 2)
        expect("the refusal names both kinds", "emit capture" in text and "parse capture" in text)


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
