"""docchecks/common.py — the shapes every documentation check shares.

A documentation check is a PURE FUNCTION of the text it is given: `name`, `inputs(root) -> inputs` reads the tree, and
`judge(inputs) -> findings` decides. Keeping the two apart is what lets each module's self-test plant a violation in
fabricated inputs and require the finding back (a guard that cannot fail is no evidence), with no scratch repository.
`doc_audits.py` runs every check of every module over the committed tree.
"""
from __future__ import annotations

import json
import re
import subprocess
import sys
from collections.abc import Callable, Iterable
from dataclasses import dataclass
from pathlib import Path

#: scripts/spec holds the ONE reader of docs/CONFORMANCE.md (conformance_source), and the registers' own modules.
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "spec"))
sys.path.append(str(Path(__file__).resolve().parents[1]))
import suite_tree  # noqa: E402  (scripts/: the one listing of the tree with the suite)

#: The compiler-side facts the documents state (`tests/doc-facts/compiler-facts.json`, written by the Unit test
#: DocumentedFactsDriftTests and held equal to the compiler there): the Markdown is checked against THIS FILE, so a
#: compiler test never opens a Markdown file.
FACTS_PATH = "tests/doc-facts/compiler-facts.json"
VCR = "docs/VERSION_CHANGE_REFERENCE.md"
README = "README.md"

#: A row of docs/VERSION_CHANGE_REFERENCE.md starts with its number: `28`, `130e` (Tables 1-6) or `7.20` / `7.20a` (Table 7's
#: dotted per-table numbering). The ONE grammar of it: `facts.py` and `vcr.py` both
#: read the table, and neither carries its own copy.
ROW_NUMBER = re.compile(r"^\|\s*([0-9]+(?:\.[0-9]+)?[a-z]?)\s*\|")


@dataclass(frozen=True)
class Check:
    """One documentation check: `run(root)` returns its findings, an empty list when the documents agree. A check that only waits
    for a process of its own is `apart`: `doc_audits.py` runs those beside the others."""
    name: str
    run: Callable[[Path], list[str]]
    apart: bool = False


def text(root: Path, rel: str) -> str:
    """A tracked file's text, LF line endings (universal newlines), UTF-8."""
    return (root / rel).read_text(encoding="utf-8")


def lines(root: Path, rel: str) -> list[str]:
    return text(root, rel).split("\n")


def facts(root: Path) -> dict:
    return json.loads(text(root, FACTS_PATH))


def tracked(root: Path, *pathspecs: str) -> list[str]:
    """Tracked paths under the pathspecs that exist in the working tree, the conformance suite's among them (`suite_tree`)."""
    return [p for p in suite_tree.paths(root, *pathspecs) if (root / p).is_file()]


def need(findings: list[str], ok: bool, message: str) -> None:
    if not ok:
        findings.append(message)


def self_test_arms(arms: Iterable[tuple[str, object, object]]) -> list[str]:
    """`(name, got, want)` arms: the names of those whose result differs."""
    return [f"{name}: got {got!r}, wanted {want!r}" for name, got, want in arms if got != want]


def split_locations(value: str, sep: str) -> list[str]:
    """A code-location field's entries: the schema's `Schema.split` rule (split on the stripped separator, entries stripped)."""
    return [p for p in (p.strip() for p in value.split(sep.strip())) if p]


def words(pattern: str, body: str) -> set[str]:
    return set(re.findall(pattern, body))
