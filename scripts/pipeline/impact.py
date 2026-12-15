#!/usr/bin/env python3
"""impact.py — IMPACT FROM A DIFF: which keys a change moves (DESIGN-pipeline.md 5.2 "Impact is computed, never chosen").

A case's result carries while its key is unchanged and carryable (keys.py). Which keys a change moves is computed from
the paths it changes, never chosen:

  * a path of the KEY CODE (`keys.KEY_CODE`) moves every key: the change runs uncarried (`Impact.key_code`);
  * a path a target's declared inputs match (`buildgraph.Target.matches`, `@build` included, its exclusions less) moves
    that target's FLOOR, so every case keyed at the floor runs (`TargetImpact.floor`);
  * a changed input of a GENERATED target the target depends on moves its floor when the generation's output digest
    changes (`TargetImpact.via`): the generation decides, and with no generation (a replay) the floor is taken as moved;
  * for a target with a program differential (`buildgraph.Differential`), each changed path's class: an `everything`
    path runs every case; a `program` or `case` path moves only the carried cases whose program bytes or own files the
    capture finds changed (`TargetImpact.capture`: the Conformance capture is the cost of impact, 3.14.13); an
    `uncarried` path moves only the cases keyed at the floor;
  * a self-test's key is the content of what its last PASS read (3.14.10): it moves when a changed path is one of them
    (`selftests`).

After a red the fix runs what failed plus what its impact moves (`plan`): the failed cases have no carryable key and run;
every case whose key the fix does not move keeps its result.
"""
from __future__ import annotations

import dataclasses
import sys
from collections.abc import Iterable, Mapping
from pathlib import Path

HERE = Path(__file__).resolve().parent
REPO = HERE.parents[1]
for p in (str(REPO / "scripts"), str(HERE)):
    if p not in sys.path:
        sys.path.append(p)
import buildgraph  # noqa: E402  (scripts/: the targets and their declared inputs)
from pipeline import git  # noqa: E402  (scripts/pipeline/: the one door to git)
import keys  # noqa: E402  (this directory's: the key code)

#: What a target's carried cases need when a `program` or `case` path changed: the capture of their digests.
CAPTURE = "capture"
#: A target every case of which runs: its floor moved and it narrows no family, or an `everything` path changed.
WHOLE = "whole"
#: A target only the floor-keyed cases of which run: its floor moved by `uncarried` paths alone.
FLOOR_FAMILY = "floor-family"
#: A target no key of which moved.
NONE = "none"


@dataclasses.dataclass(frozen=True)
class TargetImpact:
    """One target's share of a change: the changed paths its floor matches, the generated dependencies whose inputs
    changed, and, for a target with a differential, the changed paths by class."""
    target: str
    floor: tuple[str, ...]
    via: tuple[str, ...]
    classes: tuple[tuple[str, tuple[str, ...]], ...] = ()
    #: Whether every changed input of the generated dependencies is of the `case` class here: the generation then
    #: changes only those cases' manifest entries, which their case digests name (3.14.13).
    via_cases_only: bool = False

    @property
    def moved(self) -> bool:
        return bool(self.floor or self.via)

    def of_class(self, klass: str) -> tuple[str, ...]:
        return dict(self.classes).get(klass, ())

    @property
    def runs(self) -> str:
        """What the change runs of this target (module docstring): NONE, WHOLE, CAPTURE or FLOOR_FAMILY."""
        if not self.moved:
            return NONE
        if not self.classes or self.of_class("everything") or (self.via and not self.via_cases_only):
            return WHOLE
        if self.of_class("program") or self.of_class("case") or self.via:
            return CAPTURE
        return FLOOR_FAMILY


@dataclasses.dataclass(frozen=True)
class Impact:
    """A change's impact: the key-code paths it changes (every key moves) and each target's share."""
    paths: tuple[str, ...]
    key_code: tuple[str, ...]
    targets: tuple[TargetImpact, ...]

    def target(self, name: str) -> TargetImpact:
        return next(t for t in self.targets if t.target == name)

    def describe(self) -> str:
        if self.key_code:
            return f"the key code changed ({', '.join(self.key_code)}): every case runs uncarried"
        moved = [f"{t.target} {t.runs}" for t in self.targets if t.moved]
        return "; ".join(moved) if moved else "no target's key moved"


def impact(graph: buildgraph.Graph, paths: Iterable[str], outputs_moved: Mapping[str, bool] | None = None) -> Impact:
    """THE IMPACT of a change of `paths` (repository paths, `/`-separated) on the targets of `graph`. `outputs_moved`
    holds, for a generated target its generation ran on both sides of the change, whether its output digest moved; a
    generated target it does not name is taken as moved whenever its inputs changed."""
    paths = tuple(sorted(set(paths)))
    out: list[TargetImpact] = []
    known = outputs_moved or {}
    direct = {name: tuple(p for p in paths if t.matches(p)) for name, t in graph.targets.items()}

    def moved(dep: str) -> bool:
        if dep in known:
            return known[dep]
        return bool(direct.get(dep)) or any(x.target == dep and x.moved for x in out)

    for name in graph.order:
        t = graph.targets[name]
        via = tuple(d for d in sorted(t.depends) if moved(d))
        classes: tuple[tuple[str, tuple[str, ...]], ...] = ()
        cases_only = False
        diff = getattr(t, "differential", None)
        if diff is not None:
            by: dict[str, list[str]] = {}
            for p in direct[name]:
                by.setdefault(diff.class_of(p) or "everything", []).append(p)
            classes = tuple(sorted((k, tuple(v)) for k, v in by.items()))
            generated = [p for d in via for p in direct.get(d, ())]
            cases_only = (bool(via) and all(not any(x.target == d and x.via for x in out) for d in via)
                          and all(diff.class_of(p) == "case" for p in generated))
        out.append(TargetImpact(name, direct[name], via, classes, cases_only))
    return Impact(paths, tuple(p for p in paths if p in keys.KEY_CODE), tuple(out))


def selftests(records: Mapping[str, Iterable[str]], paths: Iterable[str]) -> dict[str, tuple[str, ...]]:
    """Each self-test whose key a change moves, with the changed paths it read: `records` holds each self-test's reads
    as its newest PASS recorded them; a self-test with no record is not in it, and runs."""
    changed = set(paths)
    out = {}
    for test, reads in records.items():
        if hit := tuple(sorted(changed & set(reads))):
            out[test] = hit
    return out


@dataclasses.dataclass(frozen=True)
class Plan:
    """What a validation after a red runs: the failed cases, and each target whose key the change moved."""
    failed: tuple[str, ...]
    targets: tuple[tuple[str, str], ...]
    uncarried: bool

    def describe(self) -> str:
        if self.uncarried:
            return "every case, uncarried (the key code changed)"
        moved = [f"{t} {r}" for t, r in self.targets if r != NONE]
        return (f"{len(self.failed)} failed case(s)" + (f" + {'; '.join(moved)}" if moved else " only"))


def plan(change: Impact, failed: Iterable[str]) -> Plan:
    """After a red, the fix runs what failed plus what its impact moves (module docstring)."""
    return Plan(tuple(sorted(set(failed))), tuple((t.target, t.runs) for t in change.targets), bool(change.key_code))


def diff_paths(repo: Path, a: str, b: str) -> tuple[str, ...]:
    """The paths that differ between two commits, both sides of a rename (git's own `--no-renames`), through the door
    (`pipeline.git.run`; git.GitError when git refuses either commit)."""
    out = git.run("diff", "--name-only", "--no-renames", "-z", a, b, cwd=repo, text=False).stdout
    return tuple(p for p in out.decode("utf-8", "surrogateescape").split("\0") if p)
