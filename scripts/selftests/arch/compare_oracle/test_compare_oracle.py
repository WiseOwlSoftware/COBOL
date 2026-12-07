#!/usr/bin/env python3
"""Cases of compare_oracle.py's two kinds (kb/Work PB2350, PB2116): a parse capture's pair is its tokens and its trees,
each named when it differs (TOKENS, TREES) under the PARSE-ORACLE verdict, a gzipped blob is diffed as text, a manifest
that names no kind is an emit capture (CSHARP, DIAGNOSTICS, ARCH-ORACLE), and two captures of different kinds are a
usage error (exit 2), never a verdict.
Run: python scripts/self_tests.py --only scripts/selftests/arch/compare_oracle/test_compare_oracle.py"""
from __future__ import annotations

import contextlib
import gzip
import hashlib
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
    rows = [[case_id, "pop", *observed] for case_id, observed in cases.items()]
    path = directory / "manifest.json"
    co.capture_oracle.write_manifest(path, "a" * 40, False, rows, kind or "emit")
    if kind is None:
        data = json.loads(path.read_text(encoding="utf-8"))
        del data["kind"]
        path.write_text(json.dumps(data), encoding="utf-8", newline="\n")
    return path


def _compare(old: Path, new: Path, show: bool = False, presentation: bool = False,
             conversion: bool = False, families: str = "") -> tuple[int, str]:
    out = io.StringIO()
    with contextlib.redirect_stdout(out), contextlib.redirect_stderr(out):
        code = co.compare(old, new, show, presentation, conversion, frozenset(families.split(",")) if families else frozenset())
    return code, out.getvalue()


def case_a_conversion_is_accepted_only_with_its_il_and_diagnostics_unchanged(expect) -> None:
    """kb/Work PB6871: --conversion accepts a moved tree and/or C# whose IL is a real equal hash and whose diagnostics are equal; the row's fifth
    column is the new capture's families."""
    with tempfile.TemporaryDirectory() as td:
        old = _manifest(Path(td, "old"), {"a": ["c1", "d1", "t1", _h("i1")], "b": ["c2", "d2", "t2", _h("i2")], "c": ["c3", "d3", "t3", _h("i3")],
                                          "d": ["c4", "d4", "t4", _h("i4")], "e": ["c5", "d5", "t5", _h("i5")]}, "emit")
        good = _manifest(Path(td, "good"), {"a": ["c1x", "d1", "t1x", _h("i1"), "Move"], "b": ["c2", "d2", "t2x", _h("i2"), "Move,Perform"],
                                            "c": ["c3", "d3", "t3", _h("i3"), "Move"], "d": ["c4x", "d4", "t4", _h("i4"), "Perform"],
                                            "e": ["c5", "d5", "t5", _h("i5"), "Move"]}, "emit")
        code, text = _compare(old, good, conversion=True, families="Move")
        expect.equal("only conversions: accepted", code, 0)
        expect("tree and C# moved: CONVERTED", "CONVERTED a" in text and "CONVERTED b" in text)
        expect("a C# change with the tree unchanged needs no family", "CONVERTED d" in text)
        expect("an unchanged case is not listed", "CONVERTED c" not in text and "CONVERTED e" not in text)
        expect("the verdict counts the converted cases", "=== ARCH-ORACLE: CONVERSION — 3 of 5 cases" in text)
        code, text = _compare(old, good)
        expect.equal("without --conversion the same change is DIFFERENT", code, 1)
        bad_il = _manifest(Path(td, "bad_il"), {"a": ["c1x", "d1", "t1x", _h("i1x"), "Move"]}, "emit")
        base = _manifest(Path(td, "base"), {"a": ["c1", "d1", "t1", _h("i1")]}, "emit")
        code, text = _compare(base, bad_il, conversion=True, families="Move")
        expect.equal("a changed IL fails", code, 1)
        expect("and names IL", "IL a" in text and "CONVERTED" not in text)
        bad_dx = _manifest(Path(td, "bad_dx"), {"a": ["c1x", "d1x", "t1x", _h("i1"), "Move"]}, "emit")
        code, text = _compare(base, bad_dx, conversion=True, families="Move")
        expect.equal("a changed diagnostic stream fails", code, 1)
        expect("and names DIAGNOSTICS", "DIAGNOSTICS a" in text and "CONVERTED" not in text)


def case_a_conversion_moved_tree_must_hold_a_node_of_the_converted_families(expect) -> None:
    """kb/Work PB6871, review R1-2: a tree that moved for another reason cannot hide in the conversion's count."""
    with tempfile.TemporaryDirectory() as td:
        old = _manifest(Path(td, "old"), {"a": ["c1", "d1", "t1", _h("i1")], "b": ["c2", "d2", "t2", _h("i2")]}, "emit")
        new = _manifest(Path(td, "new"), {"a": ["c1", "d1", "t1x", _h("i1"), "Perform,Display"], "b": ["c2", "d2", "t2x", _h("i2"), "Move"]}, "emit")
        code, text = _compare(old, new, conversion=True, families="Move")
        expect.equal("a tree moved with no Move node fails", code, 1)
        expect("NOFAMILY names it", "NOFAMILY a" in text and "CONVERTED a" not in text)
        expect("the Move case converted", "CONVERTED b" in text)
        code, text = _compare(old, new, conversion=True, families="Move,Perform")
        expect.equal("either family of the set suffices", code, 0)
        old4 = _manifest(Path(td, "old4"), {"a": ["c1", "d1", "t1", _h("i1")]}, "emit")
        new4 = _manifest(Path(td, "new4"), {"a": ["c1", "d1", "t1x", _h("i1")]}, "emit")
        code, text = _compare(old4, new4, conversion=True, families="Move")
        expect.equal("a new capture with no families column: usage error", code, 2)
        expect("the refusal names the column", "families" in text)


def case_a_families_column_is_metadata_in_every_mode(expect) -> None:
    """kb/Work PB6871, review R2-2: two captures that differ only in the families column are IDENTICAL, in every mode."""
    with tempfile.TemporaryDirectory() as td:
        old = _manifest(Path(td, "old"), {"x": ["c1", "d1", "t1", _h("i1"), "Move"]}, "emit")
        new = _manifest(Path(td, "new"), {"x": ["c1", "d1", "t1", _h("i1"), "Perform"]}, "emit")
        for label, kwargs in (("default", {}), ("presentation", {"presentation": True}), ("conversion", {"conversion": True, "families": "Move"})):
            code, text = _compare(old, new, **kwargs)
            expect.equal(f"{label}: exit 0", code, 0)
            expect(f"{label}: IDENTICAL", "IDENTICAL — 1 cases" in text and "CONVERTED" not in text)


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


def _h(text: str) -> str:
    """A stand-in RoslynIlHash: a real SHA-256 shape, which --presentation requires as its proof."""
    return hashlib.sha256(text.encode()).hexdigest()


def case_a_presentation_change_is_accepted_only_with_its_il_unchanged(expect) -> None:
    """kb/Work PB6856: the row is [C#, diagnostics, TreeHash, RoslynIlHash]; --presentation accepts a C# change that leaves the tree
    and the IL alone, and nothing else."""
    with tempfile.TemporaryDirectory() as td:
        old = _manifest(Path(td, "old"), {"a": ["c1", "d1", "t1", _h("i1")], "b": ["c2", "d2", "t2", _h("i2")], "c": ["c3", "d3", "t3", _h("i3")],
                                          "d": ["c4", "d4", "t4", _h("i4")]}, "emit")
        new = _manifest(Path(td, "new"), {"a": ["c1x", "d1", "t1", _h("i1")], "b": ["c2x", "d2", "t2", _h("i2x")], "c": ["c3x", "d3x", "t3", _h("i3")],
                                          "d": ["c4x", "d4", "t4x", _h("i4")]}, "emit")
        code, text = _compare(old, new, presentation=True)
        expect.equal("a change that is not only presentation is DIFFERENT", code, 1)
        expect("a C# change with the IL unchanged is accepted", "PRESENTATION a" in text and "CSHARP a" not in text)
        expect("a C# change with a changed IL is a difference", "CSHARP b" in text and "IL b" in text and "PRESENTATION b" not in text)
        expect("a diagnostic change beside a C# change is a difference", "CSHARP c" in text and "DIAGNOSTICS c" in text)
        expect("a changed tree is a difference even with the IL unchanged", "TREE d" in text and "CSHARP d" in text)
        only = _manifest(Path(td, "only"), {"a": ["c1x", "d1", "t1", _h("i1")], "b": ["c2", "d2", "t2", _h("i2")]}, "emit")
        base = _manifest(Path(td, "base"), {"a": ["c1", "d1", "t1", _h("i1")], "b": ["c2", "d2", "t2", _h("i2")]}, "emit")
        code, text = _compare(base, only, presentation=True)
        expect.equal("only presentation changes: accepted", code, 0)
        expect("the verdict says so", "=== ARCH-ORACLE: PRESENTATION-ONLY — 1 of 2 cases" in text)
        code, text = _compare(base, only)
        expect.equal("without --presentation the same change is DIFFERENT", code, 1)
        expect("and names the C#", "CSHARP a" in text and "PRESENTATION" not in text)


def case_conversion_needs_a_real_il_hash_on_both_sides(expect) -> None:
    with tempfile.TemporaryDirectory() as td:
        old = _manifest(Path(td, "old"), {"n": ["c1", "d1", "t1", "-"], "k": ["c2", "d2", "t2", "clock"], "o": ["c3", "d3", "t3", "-"],
                                          "same": ["c4", "d4", "t4", "-"]}, "emit")
        new = _manifest(Path(td, "new"), {"n": ["c1x", "d1", "t1x", "-", "Move"], "k": ["c2x", "d2", "t2", "clock", "Move"], "o": ["c3x", "d3", "t3", _h("i3"), "Move"],
                                          "same": ["c4", "d4", "t4", "-", "Move"]}, "emit")
        code, text = _compare(old, new, conversion=True, families="Move")
        expect.equal("a moved case with no IL hash to prove it fails", code, 1)
        expect("no assembly: NOIL", "NOIL n" in text and "CONVERTED n" not in text)
        expect("a placeholder: NOIL", "NOIL k" in text and "CONVERTED k" not in text)
        expect("an assembly on one side only: IL differs, never accepted", "\nIL o" in text and "CONVERTED o" not in text)
        expect("a case with no difference needs no IL", "same" not in text)
        older = _manifest(Path(td, "older"), {"a": ["c1", "d1"]}, "emit")
        newer = _manifest(Path(td, "newer"), {"a": ["c1x", "d1", "t1", _h("i"), "Move"]}, "emit")
        code, text = _compare(older, newer, conversion=True, families="Move")
        expect.equal("a baseline with no hashes: usage error", code, 2)
        expect("the refusal names the hashes", "RoslynIlHash" in text and "--conversion" in text)


def case_presentation_needs_a_real_il_hash_on_both_sides(expect) -> None:
    """kb/Work PB6856, review R1-1: two equal IL values that are not hashes (null: no assembly written; a placeholder such as the
    old "clock") compare nothing, so a C# change beside them is CSHARP, never PRESENTATION."""
    with tempfile.TemporaryDirectory() as td:
        old = _manifest(Path(td, "old"), {"n": ["c1", "d1", "t1", "-"], "k": ["c2", "d2", "t2", "clock"],
                                          "h": ["c3", "d3", "t3", _h("i3")], "o": ["c4", "d4", "t4", "-"]}, "emit")
        new = _manifest(Path(td, "new"), {"n": ["c1x", "d1", "t1", "-"], "k": ["c2x", "d2", "t2", "clock"],
                                          "h": ["c3x", "d3", "t3", _h("i3")], "o": ["c4x", "d4", "t4", _h("i4")]}, "emit")
        code, text = _compare(old, new, presentation=True)
        expect.equal("a C# change with no IL hash to prove it is DIFFERENT", code, 1)
        expect("no assembly on either side: CSHARP", "CSHARP n" in text and "PRESENTATION n" not in text)
        expect("a placeholder on both sides: CSHARP", "CSHARP k" in text and "PRESENTATION k" not in text)
        expect("an assembly on one side only: CSHARP and IL", "CSHARP o" in text and "IL o" in text and "PRESENTATION o" not in text)
        expect("a real hash on both sides still proves it", "PRESENTATION h" in text and "CSHARP h" not in text)


def case_presentation_needs_both_hashes_in_both_captures(expect) -> None:
    with tempfile.TemporaryDirectory() as td:
        older = _manifest(Path(td, "older"), {"a": ["c1", "d1"]}, "emit")   # captured before the two hashes existed
        newer = _manifest(Path(td, "newer"), {"a": ["c1x", "d1", "t1", "i1"]}, "emit")
        code, text = _compare(older, newer, presentation=True)
        expect.equal("a baseline with no IL hash cannot prove neutrality: usage error", code, 2)
        expect("the refusal names the hashes", "RoslynIlHash" in text)
        code, text = _compare(older, newer)
        expect.equal("without --presentation the common columns are compared", code, 1)
        expect("only the C# differs there", "CSHARP a" in text and "IL a" not in text)
        same = _manifest(Path(td, "same"), {"a": ["c1", "d1", "t9", "i9"]}, "emit")
        code, _ = _compare(older, same)
        expect.equal("a hash the baseline lacks is not a difference", code, 0)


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
