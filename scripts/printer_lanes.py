#!/usr/bin/env python3
"""printer_lanes.py — THE GATE'S PRINTER LANES (kb/Work PB6855; plan r2 section 5 F6; DESIGN-test-build-ci.md
section 3.14.17; the `gate` skill).

    python scripts/printer_lanes.py [--base <sha>]   # the lanes this worktree's change triggers, and what each selects
    (its cases: scripts/selftests/printer_lanes/; the gate's use of it: scripts/selftests/gate/test_printer_lanes.py)

One lowering, two printers (DESIGN-emit-tree.md, DESIGN-backend-abstraction.md): a fix in a converted family is made in
the lowering, so both printers get it, and a one-sided fix can only be a PRINTER fix. The gate therefore runs each
printer when its own code changes. The lanes are declared in ONE place, `printer_lanes` of scripts/build_targets.json:
each names the path prefixes that trigger it, the back end it runs and what it selects:

  * `admitted` under an admission policy (`explicit`: the floor is Converted, `auto`: Lowered; the Lowering's
    `Admission.Decide`): the programs of the population that printer may take, run under that back end. A program is
    admitted only when every node of its tree is of a family at or above the floor, so while NO family is at the floor
    the lane selects ZERO programs, a static fact of the family table. The gate reads the table from
    tests/doc-facts/compiler-facts.json (`emitFamilyStatuses`, written from `EmitFamilies.All` and held equal to it by
    the Unit preflight class DocumentedFactsDriftTests) and says the count in its verdict line: `cecil lane: 0 admitted`.
  * `population`: the gate's own hosts are this lane (the `auto` lane: the population runs under auto, the default).

THE PER-PROGRAM RUN IS NOT BUILT YET, AND SAYS SO (kb/Work PB6855's decision, owner package P3): lowering each program
of the population, deciding its admission and printing the admitted ones under the lane's printer needs the IL printer
over the emit tree, which PB6838 P3 builds (today an explicit cecil or srm lowers from the bound tree and never consults
`Admission`). So when a family reaches a lane's floor, the static zero no longer holds and this module answers RED,
naming P3: the gate fails loudly instead of reporting a selection it did not make. The change that FLIPS a status meets
it: an `admitted` lane is triggered by its printer's paths and also by a change of the families at or above its floor,
the facts at the change's base against the measured tree's (`decide`), so the flipping branch's own gate is RED, never
the next unrelated printer change's (kb/Work PB6855 review R2-1). A flip whose facts were not regenerated is the Unit
preflight's red (DocumentedFactsDriftTests) first. The `auto` lane's oracle half, the `.g.cs`, emit-tree and IL hashes of
every compile in the PB2116 oracle, landed with PB6856 (TreeHash and RoslynIlHash).

`decide` is pure (the self-test plants every case); `decide_at` reads the repository's declaration and facts.
"""
from __future__ import annotations

import argparse
import json
import subprocess
import sys
from dataclasses import dataclass, field
from pathlib import Path

from standard_streams import ensure_utf8

REPO = Path(__file__).resolve().parents[1]
TARGETS = "scripts/build_targets.json"
FACTS = "tests/doc-facts/compiler-facts.json"
FACTS_KEY = "emitFamilyStatuses"
#: The family statuses in order (Lowering's EmitFamilyStatus), and the floor of each admission policy (Admission.Decide).
STATUSES = ("Unconverted", "Converted", "Lowered")
FLOOR = {"explicit": "Converted", "auto": "Lowered"}
SELECTIONS = ("admitted", "population")
#: The package that builds the per-program run of an `admitted` lane (kb/Work PB6855's decision).
OWNER = "PB6838 P3"


class LaneError(ValueError):
    """The declaration or the facts are malformed: the gate cannot say what a lane selects, so it is RED."""


@dataclass(frozen=True)
class Lane:
    name: str
    paths: tuple[str, ...]
    backend: str
    selection: str
    admission: str | None
    about: str


@dataclass
class Decision:
    #: One text per triggered lane, in declaration order: what it selected.
    texts: list[str] = field(default_factory=list)
    #: Why the gate cannot run a triggered lane (RED), or None.
    red: str | None = None
    #: Admitted counts by lane (only `admitted` lanes the static fact decides).
    admitted: dict[str, int] = field(default_factory=dict)

    @property
    def line(self) -> str:
        """The verdict line's fragment: every triggered lane, or that none is."""
        return "printer lanes: " + ("; ".join(self.texts) if self.texts else "none (the change touches no printer or lowering source)")


def lanes_of(targets: dict) -> list[Lane]:
    """The declared lanes (`printer_lanes.lanes` of build_targets.json), checked."""
    try:
        declared = targets["printer_lanes"]["lanes"]
    except (KeyError, TypeError):
        raise LaneError(f"{TARGETS} declares no printer_lanes.lanes") from None
    lanes: list[Lane] = []
    for d in declared:
        try:
            lane = Lane(str(d["name"]), tuple(d["paths"]), str(d["backend"]), str(d["selection"]), d.get("admission"), str(d["about"]))
        except (KeyError, TypeError) as e:
            raise LaneError(f"a printer lane declares no {e}: {d!r}") from None
        if lane.selection not in SELECTIONS:
            raise LaneError(f"printer lane {lane.name}: selection {lane.selection!r} is not one of {SELECTIONS}")
        if (lane.selection == "admitted") != (lane.admission in FLOOR):
            raise LaneError(f"printer lane {lane.name}: an `admitted` lane names an admission policy of {sorted(FLOOR)}, and only it")
        if not lane.paths or any("*" in p or "?" in p for p in lane.paths):
            raise LaneError(f"printer lane {lane.name}: its paths are plain prefixes, at least one")
        lanes.append(lane)
    if len({lane.name for lane in lanes}) != len(lanes):
        raise LaneError("two printer lanes share a name")
    return lanes


def statuses_of(facts: dict) -> dict[str, str]:
    """The family statuses the compiler reports (`emitFamilyStatuses`), checked: every value is a status."""
    statuses = facts.get(FACTS_KEY)
    if not isinstance(statuses, dict) or not statuses:
        raise LaneError(f"{FACTS} has no {FACTS_KEY}: regenerate it (DocumentedFactsDriftTests)")
    unknown = {f: s for f, s in statuses.items() if s not in STATUSES}
    if unknown:
        raise LaneError(f"{FACTS} {FACTS_KEY} holds statuses no family has: {unknown}")
    return statuses


def reaching(statuses: dict[str, str], floor: str) -> list[str]:
    """The families at or above `floor`: what decides whether a lane of that floor can admit any program."""
    return sorted(f for f, s in statuses.items() if STATUSES.index(s) >= STATUSES.index(floor))


def decide(changed: list[str] | None, lanes: list[Lane], statuses: dict[str, str],
           base_statuses: dict[str, str] | None) -> Decision:
    """The lanes the change triggers, and what each selects. A lane is triggered by a changed path under its own paths
    (`changed` None: the change could not be listed, so every lane), and an `admitted` lane ALSO by a change of the family
    statuses that moves its admitted set: `base_statuses` (the facts at the change's base; None: unknown, so every
    admitted lane) against `statuses` (the measured tree's). A status flip is a Lowering change, so without the second
    trigger it would meet only the auto lane and land GREEN, and the next unrelated printer change would meet the RED
    (kb/Work PB6855 review R2-1): the change that moves a floor meets the lane itself."""
    decision = Decision()
    for lane in lanes:
        hits = [p for p in changed if p.startswith(lane.paths)] if changed is not None else None
        why = "the change could not be listed" if hits is None else (f"{len(hits)} changed path(s)" if hits else None)
        if lane.selection == "population":
            if why is not None:
                decision.texts.append(f"{lane.name} lane: the population under {lane.backend} ({why})")
            continue
        floor = FLOOR[lane.admission]
        now = reaching(statuses, floor)
        if base_statuses is None or reaching(base_statuses, floor) != now:
            moved = ("the family statuses at the base are unknown" if base_statuses is None else
                     f"the change moves the families at or above {floor.lower()} from "
                     f"[{', '.join(reaching(base_statuses, floor))}] to [{', '.join(now)}]")
            why = moved if why is None else f"{why}; {moved}"
        if why is None:
            continue
        if now:
            decision.red = (f"{lane.name} lane ({why}): the families {', '.join(now)} are {floor.lower()} or above, so "
                            f"the population may hold programs the {lane.backend} printer takes, and the lane's per-program run "
                            f"(lower, admit, print under {lane.backend}) is not built: it is {OWNER}'s (kb/Work PB6855 decision)")
            decision.texts.append(f"{lane.name} lane: NOT RUN ({OWNER})")
            continue
        decision.admitted[lane.name] = 0
        decision.texts.append(f"{lane.name} lane: 0 admitted under {lane.backend} (no family is {floor.lower()}; {why})")
    return decision


def missing_prefixes(repo: Path, lanes: list[Lane]) -> list[str]:
    """Each lane prefix that names nothing in `repo`: a renamed or moved project would otherwise silence its lane."""
    missing: list[str] = []
    for lane in lanes:
        for prefix in lane.paths:
            parent = (repo / prefix.rstrip("/")).parent
            stem = prefix.rstrip("/").rsplit("/", 1)[-1]
            if not parent.is_dir() or not any(child.name.startswith(stem) for child in parent.iterdir()):
                missing.append(f"{lane.name}: {prefix}")
    return missing


def base_statuses_at(repo: Path, base: str | None) -> dict[str, str] | None:
    """The family statuses the facts held at `base` (None: no base, or git cannot read it). A base whose facts hold no
    `emitFamilyStatuses` predates the fact: every family was Unconverted there, so it reads as none at any floor."""
    if not base:
        return None
    try:
        text = subprocess.run(["git", "-C", str(repo), "show", f"{base}:{FACTS}"], capture_output=True,
                              check=True).stdout.decode("utf-8")
        facts = json.loads(text)
    except (subprocess.CalledProcessError, OSError, json.JSONDecodeError):
        return None
    return statuses_of(facts) if FACTS_KEY in facts else {}


def decide_at(repo: Path, changed: list[str] | None, base: str | None) -> Decision:
    """`decide` over the repository's declaration and facts, against the facts at `base`; a malformed one, or a lane path
    that names nothing, is a RED decision, never a skipped lane."""
    try:
        lanes = lanes_of(json.loads((repo / TARGETS).read_text(encoding="utf-8")))
        if missing := missing_prefixes(repo, lanes):
            raise LaneError(f"lane paths name nothing in the tree: {', '.join(missing)}")
        statuses = statuses_of(json.loads((repo / FACTS).read_text(encoding="utf-8")))
        before = base_statuses_at(repo, base)
    except (OSError, json.JSONDecodeError, LaneError) as e:
        return Decision(red=f"the printer lanes cannot be decided: {e}")
    return decide(changed, lanes, statuses, before)


def changed_paths(repo: Path, base: str) -> list[str]:
    out = subprocess.run(["git", "-C", str(repo), "diff", "--name-only", "--no-renames", "-z", base],
                         capture_output=True, check=True).stdout
    return [p for p in out.decode("utf-8").split("\0") if p]


def main(argv: list[str]) -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--base", default=None)
    args = ap.parse_args(argv)
    base = args.base or subprocess.run(["git", "-C", str(REPO), "merge-base", "HEAD", "origin/main"],
                                       capture_output=True, text=True, check=True).stdout.strip()
    d = decide_at(REPO, changed_paths(REPO, base), base)
    print(d.line)
    if d.red:
        print(f"RED: {d.red}")
    return 1 if d.red else 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main(sys.argv[1:]))
