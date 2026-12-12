#!/usr/bin/env python3
"""Where a test may be placed: the windows of the facilities it stands on (DESIGN-conformance-suite.md section 3.5, kb/Work PB4689).

A test is placed at an edition when the rules it witnesses exist there (their bands, `Inputs.band`) AND the facilities it uses
exist there (their windows). A test names two kinds of facility:

  derived   the `facility` of each rule in `rules` (inventory row field, `scripts/spec/facility.py`): the construct, function or
            reserved word whose arrival is the reason the rule exists, so a test of the rule needs no `constructs` line for it;
  declared  the `constructs` its program uses incidentally (section 3.1), by their `constructs/` id.

Both resolve through `facility.Registry`, the one reader of a window, so moving a window re-places every test that stands on it.
"""
from __future__ import annotations

import sys
from pathlib import Path
from typing import Iterable, Mapping

REPO = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(REPO / "scripts" / "spec"))
import facility  # noqa: E402  (scripts/spec: the one resolver of a facility's window)


def declared(construct: str) -> str:
    """The facility name of a `constructs` entry: `construct:<id>`."""
    return f"construct:{construct}"


def derived(rules: Iterable[str], rows: Mapping[str, Mapping[str, object]]) -> dict[str, list[str]]:
    """Each facility the rules `rules` name, to the rules that name it, in order. A rule whose row names none, or that has no
    row, contributes nothing: an unknown rule is `check_cases`'s refusal."""
    out: dict[str, list[str]] = {}
    for rule in rules:
        if name := rows.get(rule, {}).get("facility"):
            out.setdefault(str(name), []).append(rule)
    return out


def refusals(accept: Iterable[str], declared_constructs: Iterable[str], rules: Iterable[str],
             rows: Mapping[str, Mapping[str, object]], registry: facility.Registry) -> list[str]:
    """What stops a test accepted at `accept` from standing on its facilities: a declared construct no `constructs/` row holds,
    and each accepted edition outside the window of a declared construct or of a witnessed rule's facility."""
    out: list[str] = []
    needed: dict[str, str] = {}
    for c in declared_constructs:
        if declared(c) not in registry:
            out.append(f"constructs names {c!r}, which tests/version-matrix/constructs/ does not have")
        else:
            needed[declared(c)] = f"the construct {c}"
    for name, rule_ids in derived(rules, rows).items():
        needed.setdefault(name, f"{name}, the facility of {', '.join(rule_ids)}")
    for name, what in needed.items():
        if name not in registry:
            out.append(f"{what} names a facility no register holds ({name})")
            continue
        window = registry.window(name).editions
        out += [f"accepted at {e}, where {what} does not exist (its window: {', '.join(window) or 'no edition'})"
                for e in accept if e not in window]
    return out


def introduced(declared_constructs: Iterable[str], registry: facility.Registry) -> int | None:
    """The latest introduction among the declared constructs `registry` holds (`introducedIn`), or None when there is none."""
    years = [registry.window(declared(c)).introduced for c in declared_constructs if declared(c) in registry]
    return max(years) if years else None
