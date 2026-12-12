#!/usr/bin/env python3
"""Cases of lane_measure.py: one red train bisected to a green and a red subset, planted twice (as a journal, and as the
retired history with its gate logs), reads the same; a journal wins over the legacy record of the same train.
Run: python scripts/self_tests.py --only scripts/selftests/orchestrator/lane_measure/test_lane_measure.py"""
from __future__ import annotations

import json
import os
import sys

import selftest_cases
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

lm = selftest_cases.subject(__file__)   # scripts/orchestrator/lane_measure.py
import train_state as ts  # noqa: E402

TID = "20261212T074209Z"
T0 = lm.stamp(TID)
#: (subject, class, minutes) of the planted train's gates, in order: the train RED, b1 GREEN, b2 RED.
GATES = [(TID, "RED", 30.0), (f"{TID}-b1", "GREEN", 20.0), (f"{TID}-b2", "RED", 10.0)]
MEMBERS = ["b-a", "b-b", "b-c"]


def _journal(cdir):
    jp = ts.journal_path(cdir / "train-lane" / "mythos", TID)
    ts.append(jp, T0, "planned", train=TID, members=[[m, "1" * 12] for m in MEMBERS], base="b")
    ts.append(jp, T0 + 1, "built", subject=TID, branch="t", worktree="w", head="h", base="b", merged=MEMBERS, dropped={})
    for subject, cls, minutes in GATES:
        ts.append(jp, T0 + 2, "gate-read", subject=subject, **{"class": cls}, detail="d", minutes=minutes, members=MEMBERS)
    ts.append(jp, T0 + 3, "finished", outcome="red", bisect_gates=2, red="b-c")


def _legacy(cdir):
    lane = cdir / "train-lane" / "mythos"
    lane.mkdir(parents=True, exist_ok=True)
    rows = [{"event": "built", "train": TID, "members": MEMBERS}, {"event": "red", "train": TID},
            {"event": "bisect", "train": TID, "subset": f"{TID}-b1"}, {"event": "finished", "train": TID, "outcome": "red"}]
    (lane / lm.LEGACY_HISTORY).write_text("".join(json.dumps(r) + "\n" for r in rows), encoding="utf-8", newline="\n")
    logs = cdir / lm.LOGS
    logs.mkdir()
    counts: dict[str, int] = {}
    for subject, cls, minutes in GATES:
        counts[subject] = counts.get(subject, 0) + 1
        p = logs / f"train-lane-{subject}-gate{counts[subject]}.log"
        p.write_text(f"run directory E:\\w\\TestResults\\build-local\\000001-{TID}\n{lm.VERDICT} {cls} — x ===\n",
                     encoding="utf-8", newline="\n")
        os.utime(p, (T0 + minutes * 60, T0 + minutes * 60))


def case_010_a_train_reads_the_same_from_its_journal_and_from_its_legacy_record(expect):
    a, b = scratch_dir("lane-measure-j-"), scratch_dir("lane-measure-l-")
    _journal(a)
    _legacy(b)
    ja, lb = lm.measure(lm.trains(a, "mythos")), lm.measure(lm.trains(b, "mythos"))
    expect.equal("the journal's reading: one red train of three, three gates, an hour, 40 minutes not green, two subset gates",
                 {k: ja[k] for k in ("built", "red", "gates", "gate_hours", "not_green_hours", "subset_gates", "red_by_size")},
                 {"built": 1, "red": 1, "gates": 3, "gate_hours": 1.0, "not_green_hours": 0.7, "subset_gates": 2,
                  "red_by_size": {"3": "1/1"}})
    expect.equal("the two readings are equal but for their source",
                 {k: v for k, v in ja.items() if k != "sources"}, {k: v for k, v in lb.items() if k != "sources"})
    _journal(b)
    expect.equal("a train with a journal is read from it, never twice", lm.measure(lm.trains(b, "mythos"))["sources"],
                 {"journal": 1})


def case_020_a_log_verdict_is_read_into_the_journals_classes(expect):
    expect.equal("GREEN, RED, HUNG, and NOT RUN or no verdict line as NONE",
                 [lm.log_class(f"{lm.VERDICT} {v} ===") for v in ("GREEN — 1", "RED — 2", "HUNG — x", "NOT RUN [x]")]
                 + [lm.log_class("nothing")], ["GREEN", "RED", "HUNG", "NONE", "NONE"])


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
