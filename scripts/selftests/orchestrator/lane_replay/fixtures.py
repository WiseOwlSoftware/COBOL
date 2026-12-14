#!/usr/bin/env python3
"""THE SWEEP of lane_replay.py in parts (DESIGN-orchestrator-loop.md section 16.2): one (kind, when) part per case file
`test_sweep_<kind>_<when>.py`, so the runner deals the parts as it deals files. Each part runs the sweep's own work
(every scenario's spies, its run with no crash and its OBSERVED run, the unswept pairs) and the injections of its kind
at its point; `SWEEP_PARTS` names every part, and `parts_findings` holds it to `lane_replay.KINDS` x `WHENS` and to the
case files present, so a kind or a point added to the sweep is red until a part runs it. No case lives here."""
from __future__ import annotations

import itertools
from pathlib import Path

import selftest_cases
from scratch_repo import scratch_dir

lr = selftest_cases.subject(__file__)   # scripts/orchestrator/lane_replay.py
import train_lane as tl  # noqa: E402

#: Each sweep case file of this directory and the (kind, when) part of THE SWEEP it runs: every kind of
#: `lane_replay.KINDS` at every point of `lane_replay.WHENS`, once (`parts_findings`).
SWEEP_PARTS: dict[str, tuple[str, str]] = {
    "test_sweep_kill_after.py": ("kill", "after"),
    "test_sweep_kill_before.py": ("kill", "before"),
    "test_sweep_oserror_after.py": ("OSError", "after"),
    "test_sweep_oserror_before.py": ("OSError", "before"),
    "test_sweep_systemexit_after.py": ("SystemExit", "after"),
    "test_sweep_systemexit_before.py": ("SystemExit", "before"),
}


def swept(case_file: str) -> tuple[str, str, int, int, list[str]]:
    """The part of THE SWEEP the case file runs (SWEEP_PARTS) -> (its kind, its point, the runs made, the (phase,
    effect) pairs of PHASE_EFFECTS, a line per failure)."""
    kind, when = SWEEP_PARTS[Path(case_file).name]
    runs, failures = lr.sweep(scratch_dir(f"replay-sweep-{kind}-{when}-"), kinds=(kind,), whens=(when,))
    return kind, when, runs, sum(len(v) for v in tl.PHASE_EFFECTS.values()), failures


def parts_findings(directory: Path, parts: dict[str, tuple[str, str]] = SWEEP_PARTS) -> list[str]:
    """What keeps the sweep's case files from being the whole sweep once: a (kind, when) of KINDS x WHENS no part
    runs, a part two files run, a part the sweep has no such kind or point for, a part whose case file is not in
    `directory`, and a sweep case file there that `parts` does not name."""
    want = set(itertools.product(lr.KINDS, lr.WHENS))
    runs: dict[tuple[str, str], list[str]] = {}
    for name, part in sorted(parts.items()):
        runs.setdefault(part, []).append(name)
    out = [f"no case file sweeps {kind} {when}" for kind, when in sorted(want - set(runs))]
    out += [f"{' and '.join(names)} each sweep {kind} {when}" for (kind, when), names in sorted(runs.items())
            if len(names) > 1]
    out += [f"{name} sweeps {kind} {when}, which lane_replay.KINDS x WHENS does not hold"
            for name, (kind, when) in sorted(parts.items()) if (kind, when) not in want]
    present = {p.name for p in directory.glob("test_sweep_*.py")}
    out += [f"SWEEP_PARTS names {name}, which is not in {directory.name}/" for name in sorted(set(parts) - present)]
    out += [f"{name} is a sweep case file SWEEP_PARTS does not name" for name in sorted(present - set(parts))]
    return out
