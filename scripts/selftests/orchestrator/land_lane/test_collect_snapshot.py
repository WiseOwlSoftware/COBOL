#!/usr/bin/env python3
"""Cases of land_lane.py and next_unit.py: the snapshot of the queued attempts an enqueue unit is chosen for, and their
collect at the next choice when that unit ended done. The cases run in name order over ONE world (`fixtures.world()`, bound by case_000).
Run: python scripts/self_tests.py --only scripts/selftests/orchestrator/land_lane/test_collect_snapshot.py"""
from __future__ import annotations

import importlib.util
import sys
import selftest_cases
from standard_streams import ensure_utf8

import fixtures
import coord
from fixtures import Fake, finish, fresh, row

ll = selftest_cases.subject(__file__)   # scripts/orchestrator/land_lane.py
agent_work = ll.agent_work
collect_snapshot = ll.collect_snapshot
queued_ids = ll.queued_ids
snapshot = ll.snapshot

# the world's state: bound by the cases in order, read by the later ones
cdir = fake = root = snap = None


def _queued(reasons: list[str]) -> str:
    """The branches agent_work names as queued attempts to complete, as one string ('' when none)."""
    return next((r.split(": ", 1)[1] for r in reasons if r.startswith("landed by the lane")), "")


def case_000_a_snapshot_names_each_queued_uncollected_attempt(expect):
    global cdir, fake, root, snap
    root = fixtures.world()
    cdir = fresh("snapshot")
    fake = Fake([row("q1", "WAITING TO LAND", "a1"), row("q2", "WAITING TO LAND", "b1")])
    fake.tick(cdir)
    finish(cdir, "q1", 0, "ENQUEUED", end_head="a1")
    finish(cdir, "q2", 0, "ENQUEUED", end_head="b1")
    fake.live.clear()
    snap = root / "snapshot.queued.json"
    snapshot(cdir, snap)
    ids = coord.read_json(snap, {}).get("queued", [])
    expect("the snapshot names the two queued, uncollected attempts by id, and agent_work names both branches",
           sorted(ids) == sorted(queued_ids(cdir)) and len(ids) == 2
           and _queued(agent_work(cdir).reasons) == "q1, q2", f"{ids} {agent_work(cdir).reasons}")


def case_001_collect_takes_the_snapshot_s_attempts_and_leaves(expect):
    # an attempt queued while the unit ran is not in the snapshot, and stays the next unit's work
    fake.rows = [row("q3", "WAITING TO LAND", "c1")]
    fake.tick(cdir)
    finish(cdir, "q3", 0, "ENQUEUED", end_head="c1")
    fake.live.clear()
    said: list[str] = []
    rc = collect_snapshot(cdir, snap, say=said.append)
    expect("collect --snapshot collects exactly the two attempts it names; the one queued after it stays agent work",
           rc == 0 and _queued(agent_work(cdir).reasons) == "q3" and said == [
               "land lane: 2 of the 2 attempt(s) the enqueue unit started with collected"],
           f"{rc} {said} {agent_work(cdir).reasons}")


def case_002_a_second_collect_of_the_same_snapshot_changes(expect):
    said: list[str] = []
    rc = collect_snapshot(cdir, snap, say=said.append)
    expect("collecting the same snapshot again changes nothing",
           rc == 0 and said == ["land lane: 0 of the 2 attempt(s) the enqueue unit started with collected"]
           and _queued(agent_work(cdir).reasons) == "q3", f"{said} {agent_work(cdir).reasons}")


def _next_unit():
    """next_unit.py, loaded from beside the subject (scripts/orchestrator/)."""
    path = __import__("pathlib").Path(ll.__file__).with_name("next_unit.py")
    spec = importlib.util.spec_from_file_location("next_unit_under_test", path)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


def _handoff(name: str, unit: str, outcome: str) -> tuple[dict, str]:
    """A handoff file the way the supervisor leaves handoff.last.json, and its identity."""
    path = root / f"{name}.handoff.json"
    h = {"unit": unit, "outcome": outcome, "summary": "nothing for an agent"}
    coord.write_json(path, h)
    return h, _next_unit().handoff_identity(str(path))


def case_003_next_unit_collects_only_once_the_enqueue_unit_has_ended(expect):
    nu = _next_unit()
    snap_at = cdir / nu.ENQUEUE_SNAPSHOT
    before, ident0 = _handoff("e0", "enqueue", "done")     # the handoff the enqueue unit is chosen after
    nu.snapshot_enqueue(cdir, ident0)                       # q3 is queued and uncollected
    # a second run of next_unit while that unit runs (a dry run, a hand diagnosis): the handoff is still e0
    pending = nu.settle_enqueue_snapshot(before, ident0, cdir)
    still = pending and snap_at.exists() and _queued(agent_work(cdir).reasons) == "q3"
    # the unit ends with a handoff of the SAME words: a new file, so a new identity, and its done collects
    after, ident1 = _handoff("e1", "enqueue", "done")
    gone = (not nu.settle_enqueue_snapshot(after, ident1, cdir) and not snap_at.exists()
            and _queued(agent_work(cdir).reasons) == "")
    expect("a rerun before the chosen enqueue unit ends collects nothing and keeps the snapshot; that unit's done "
           "handoff, even in the same words, collects its attempts",
           ident0 != ident1 and still and gone, f"{ident0} {ident1} {still} {gone} {agent_work(cdir).reasons}")


def case_004_an_enqueue_unit_that_did_not_end_done_leaves_its_attempts(expect):
    nu = _next_unit()
    fake.rows = [row("q4", "WAITING TO LAND", "d1")]
    fake.tick(cdir)
    finish(cdir, "q4", 0, "ENQUEUED", end_head="d1")
    fake.live.clear()
    _, ident0 = _handoff("e2", "wave", "done")
    nu.snapshot_enqueue(cdir, ident0)
    split, ident1 = _handoff("e3", "enqueue", "split")
    expect("an enqueue unit that split leaves its attempts as agent work, and the snapshot goes",
           not nu.settle_enqueue_snapshot(split, ident1, cdir) and not (cdir / nu.ENQUEUE_SNAPSHOT).exists()
           and _queued(agent_work(cdir).reasons) == "q4", f"{agent_work(cdir).reasons}")


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
