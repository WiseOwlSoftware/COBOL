#!/usr/bin/env python3
"""measured_params.py — THE TWO MEASURED PARAMETERS OF THE FIX LANE: the train size N and the group size cap
(kb/Work PB6357: N is set by measurement, not fixed, and the cap is a measured parameter, the way train N
is, recorded by landing_measure.py).

THE RECORDS (`landing_measure.py` writes them, this module reads them; both files in the coordination directory):
  train-runs.jsonl   one JSON object per TRAIN, keyed on `train`: {train, at, n_cap: the N in force when it was built,
                     size: members built, fixes: notes it carried, outcome: green|red, gates: whole-population gates it
                     took (its own gate runs; a red is attributed by probe), dropped: [branches], tokens: the members'
                     implementer tokens}
  group-fixes.jsonl  one object per DISPATCHED GROUP that returned, keyed on `group`: {group, at, notes, files, cap: the
                     group cap in force when it was planned, tokens}

THE TRAIN SIZE N (`train_n`). The owner's model: with p the chance a READY branch reds a train, gates per fix is about
(1 + (1-(1-p)^N)) / N (a red costs the remainder's one gate: its attribution runs probes, never a gate), so N is raised
while trains pass and lowered while they red. It starts at
`model_rules.json` `train.n_start` (20). The move is made from the trains built AT THE CURRENT N only (the latest
`train.min_samples`, at most `train.window`, whose `n_cap` equals the N in force): too red (more than
`train.shrink_red_rate` of them red) shrinks it by a quarter, all green with the latest one FULL (size = n_cap) grows it
by a quarter, within [`n_min`, `n_max`]; a new N has no trains at it yet, so it holds until min_samples trains have
measured it. The same trains give no move twice.

THE GROUP CAP (`pack_cap`). plan_wave.py packs related member units into one group (clusters.pack_by_cost), and has
fix_clusters.py cut its clusters, up to `wave.pack_notes_cap` notes (`wave.pack_files_cap` files), never past what one implementer holds (clusters.notes_cap, the `limit`). The cap in force
is the one the measured tokens per fix recommend: over the groups recorded at each size (at least `wave.pack_min_samples`
of a size), the size with the lowest MEDIAN tokens per fix, the larger on a tie; when that is the cap in force itself
(nothing larger was ever measured) the cap tries one more, up to `limit`. With too few samples it is the rule's start.
"""
from __future__ import annotations

import json
import pathlib
import statistics
from typing import Any, Mapping, Sequence

TRAIN_FILE = "train-runs.jsonl"
GROUP_FILE = "group-fixes.jsonl"


def read(path: pathlib.Path) -> list[dict[str, Any]]:
    """The records of a JSONL file (none when it does not exist); a line that is not JSON is an error naming it."""
    if not path.exists():
        return []
    out = []
    for n, line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
        if line.strip():
            try:
                out.append(json.loads(line))
            except ValueError as e:
                raise ValueError(f"{path}:{n} is not JSON ({e})") from None
    return out


def gates_per_fix(trains: Sequence[Mapping[str, Any]]) -> float | None:
    """Whole-population gates per fix over `trains`: the figure the train size is judged by (None with no fix)."""
    fixes = sum(t.get("fixes", 0) for t in trains)
    return sum(t.get("gates", 0) for t in trains) / fixes if fixes else None


def predicted_gates_per_fix(p: float, n: int) -> float:
    """The owner's model of gates per fix at red chance `p` per READY branch and train size `n` (kb/Work PB6357): a train reds with
    1-(1-p)^n and a red costs one more gate, its remainder's (the attribution runs probes, DESIGN-landing-pipeline.md
    section 4)."""
    return (1 + (1 - (1 - p) ** n)) / n if n > 1 else 1.0


def train_n(train_rules: Mapping[str, Any], trains: Sequence[Mapping[str, Any]]) -> tuple[int, str]:
    """-> (the train size N in force, why), from `model_rules.json` `train` and the train records (module docstring)."""
    n = trains[-1].get("n_cap", train_rules["n_start"]) if trains else train_rules["n_start"]
    # A sample is a train whose gate decided it: a built record with no outcome (still gating, or given up with no
    # verdict, train_lane.regate) says nothing about the red rate, and counted it would read as a pass.
    at_n = [t for t in trains if t.get("n_cap") == n and t.get("outcome") in ("green", "red")][-train_rules["window"]:]
    if len(at_n) < train_rules["min_samples"]:
        return n, f"{len(at_n)} of {train_rules['min_samples']} trains measured at N={n}: it holds"
    reds = sum(1 for t in at_n if t.get("outcome") == "red")
    rate = reds / len(at_n)
    full = at_n[-1].get("size", 0) >= n
    if rate > train_rules["shrink_red_rate"]:
        lowered = max(train_rules["n_min"], n - max(1, n // 4))
        return lowered, f"{reds} of the last {len(at_n)} trains at N={n} reded: N shrinks to {lowered}"
    if rate == 0 and full:
        raised = min(train_rules["n_max"], n + max(1, n // 4))
        return raised, f"the last {len(at_n)} trains at N={n} all passed and the latest was full: N grows to {raised}"
    return n, f"{reds} of the last {len(at_n)} trains at N={n} reded: N holds"


def tokens_per_fix_by_size(groups: Sequence[Mapping[str, Any]]) -> dict[int, list[float]]:
    """{group size in notes: tokens per fix of each recorded group of that size} (a record with no tokens is no sample)."""
    out: dict[int, list[float]] = {}
    for g in groups:
        if g.get("notes", 0) >= 1 and isinstance(g.get("tokens"), (int, float)) and g["tokens"] > 0:
            out.setdefault(int(g["notes"]), []).append(g["tokens"] / g["notes"])
    return out


def pack_cap(wave_rules: Mapping[str, Any], groups: Sequence[Mapping[str, Any]], limit: int) -> tuple[int, str]:
    """-> (the group cap in notes in force, why): the measured one, never above `limit` (module docstring)."""
    start = min(wave_rules["pack_notes_cap"], limit)
    by = {s: v for s, v in tokens_per_fix_by_size(groups).items() if len(v) >= wave_rules["pack_min_samples"] and s <= limit}
    if not by:
        return start, f"fewer than {wave_rules['pack_min_samples']} groups recorded at any size: the rule's {start}"
    now = min(groups[-1].get("cap", start), limit) if groups else start
    best = min(by, key=lambda s: (statistics.median(by[s]), -s))
    if best >= now:
        grown = min(limit, now + 1)
        return grown, (f"size {best} has the lowest median tokens per fix ({statistics.median(by[best]):.0f}), and is the "
                       f"cap in force ({now}): the cap tries {grown}")
    return best, f"size {best} has the lowest median tokens per fix ({statistics.median(by[best]):.0f}), below the cap {now}"
