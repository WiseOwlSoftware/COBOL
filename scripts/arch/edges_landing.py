#!/usr/bin/env python3
"""THE LANDING CHECK OF THE TOLERATED EDGES' CENSUS COUNTS (DESIGN-architecture-review.md §8.1 "The landing of a
pair"): a landing that adds a type pair to a tolerated row of the architecture edges file records a census.

    python scripts/arch/edges_landing.py [--rev REV] [--base BASE] [--root DIR]

`enqueue.py checks` runs it from the MERGED head's own tree with `--rev <head> --base origin/main`. Exit 0 passes; exit
1 refuses, naming the rows and the remedy; any other exit is "could not run", never a pass.

WHY. A tolerated row carries two counts: the walked `pairs` (ArchitectureEdgesDriftTests' metadata walk holds them to
the code on every gate) and `uses`, the census's count of the same namespace edge, which also sees the uses the walk
cannot (a member read through an inferred `var`, a const, a typeof). The census observer (ArchCensusDriftTests) holds
`uses` against the NEWEST COMMITTED census record, and a change records a census only when it removes a census-only row.
So a landing that adds a pair to a row (a class split re-counts an existing dependency once per new class) keeps every
gate green while the row's census count falls behind the code, and the next unrelated change that records a census goes
red for it. The landing that adds the pair knows both trees, so the rule is here.

THE RULE. Between `--base` and `--rev`, a tolerated row that is new or whose walked pair count grew is refused while the
file's `census` key is unchanged. A renamed or moved pair keeps the count and passes; a removed pair passes (the ratchet
owns falls). The remedy, on the branch: record a census at the committed head (`python scripts/arch/census.py`), run the
ratchet, and set each named row's `uses` to the census's count (the census observer names the count; the ratchet never
raises one).

WHAT IT DOES NOT SEE. It judges the walked `pairs` only. A census `uses` can grow while they do not: a use only the
census sees (an inferred `var`, a const, a typeof), or a pair the walk already lists that the source starts to use
where the census counts it (PB6902's `ObjectComputerEmit -> AlphabetDef`). Only a census measures that, and this check
runs none, so such a growth still surfaces at the next change that records a census (kb/Work PB6991, `half`).

ONE REVISION FOR BOTH. Both files are read as committed (`git show <rev>:<path>`), never from a working tree.
"""
from __future__ import annotations

import argparse
import json
import pathlib
import subprocess
import sys
from typing import Any

sys.path.append(str(pathlib.Path(__file__).resolve().parents[1]))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402

TOOL = "edges_landing.py"
REPO = pathlib.Path(__file__).resolve().parents[2]
EDGES_FILE = "docs/rearchitecture/architecture-edges.json"
REMEDY = ("record a census at the committed head (`python scripts/arch/census.py`), run the ratchet "
          "(WISEOWL_COBOL_ARCH_EDGES_RATCHET=1 on ArchitectureEdgesDriftTests.EveryProductDependency), and set each "
          "row's `uses` to the census's count (ArchCensusDriftTests names it); DESIGN-architecture-review §8.1")


class NotRun(Exception):
    """The check could not read what it judges: never a pass."""


def edges_at(root: pathlib.Path, rev: str) -> dict[str, Any] | None:
    """The edges file as committed at `rev`; None when that revision has no such file."""
    probe = subprocess.run(["git", "cat-file", "-e", f"{rev}:{EDGES_FILE}"], cwd=root, capture_output=True)
    if probe.returncode != 0:
        verify = subprocess.run(["git", "rev-parse", "--verify", "--quiet", f"{rev}^{{commit}}"], cwd=root,
                                capture_output=True)
        if verify.returncode != 0:
            raise NotRun(f"{rev} is not a commit")
        return None
    out = subprocess.run(["git", "show", f"{rev}:{EDGES_FILE}"], cwd=root, capture_output=True, text=True,
                         encoding="utf-8")
    if out.returncode != 0:
        raise NotRun(f"git show {rev}:{EDGES_FILE}: {out.stderr.strip()}")
    try:
        return json.loads(out.stdout)
    except json.JSONDecodeError as e:
        raise NotRun(f"{EDGES_FILE} at {rev} is not JSON: {e}") from e


def grown(base: dict[str, Any] | None, head: dict[str, Any] | None) -> list[str]:
    """Each tolerated row the change adds or whose walked pair count it raises, while the census key stays: one line each."""
    if head is None:
        return []
    if base is not None and base.get("census") != head.get("census"):
        return []
    before = {(r["from"], r["to"]): len(r.get("pairs") or []) for r in (base or {}).get("tolerated") or []}
    out = []
    for r in head.get("tolerated") or []:
        key, n = (r["from"], r["to"]), len(r.get("pairs") or [])
        if key not in before:
            out.append(f"{r['from']} -> {r['to']}: a new tolerated row ({n} pair(s))")
        elif n > before[key]:
            out.append(f"{r['from']} -> {r['to']}: {before[key]} -> {n} walked pair(s)")
    return out


def check(root: pathlib.Path, rev: str, base: str) -> int:
    head_edges = edges_at(root, rev)
    rows = grown(edges_at(root, base), head_edges)
    if not rows:
        print(f"=== EDGES LANDING: GREEN — no tolerated row gains a pair at an unchanged census key ({base}..{rev}) ===")
        return 0
    key = (head_edges or {}).get("census", "?")
    print(f"⛔ {TOOL}: {len(rows)} tolerated row(s) gain pairs while the census key stays {key}: their census `uses` "
          "is not re-measured, and the next change that records a census goes red for them (kb/Work PB6991):")
    for line in rows:
        print(f"    {line}")
    print(f"  remedy: {REMEDY}")
    print(f"=== EDGES LANDING: REFUSED — {len(rows)} row(s) ===")
    return 1


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description="Refuse a landing that adds a pair to a tolerated edges row without "
                                             "recording a census (DESIGN-architecture-review §8.1).")
    ap.add_argument("--rev", default="HEAD", help="the merged head")
    ap.add_argument("--base", default="origin/main", help="main, what the change is measured from")
    ap.add_argument("--root", type=pathlib.Path, default=REPO)
    a = ap.parse_args(argv)
    try:
        return check(a.root, a.rev, a.base)
    except NotRun as e:
        print(f"⛔ {TOOL}: NOT RUN: {e}", file=sys.stderr)
        return 2


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
