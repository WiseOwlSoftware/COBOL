#!/usr/bin/env python3
"""THE GATE'S BUILT SETTLERS on a planted machine (DESIGN-landing-pipeline.md section 5.3): after the build and before
everything that measures the head (the tracked-file list, the exclusive stage, the preflight, the population), the edges
ratchet runs when the gate tests RepoDrift; a settle commit becomes the head the gate measures (its trees, keys and
audits fixed again there, the head it began with recorded as `settled_from`); the commit waits for the audits of the
head the gate began with, and a RED one keeps the tree as merged; a settle that changes nothing, a target up to date and
a worktree no settler may commit in change nothing, and a settle refused or ended or a settler that fails is named, with
its cause, in the record and the verdict line; a target whose key the settle moved is tested. After a settle the loss
history the verdict judges by is the settle commit's (section 3.1): a loss at the head the gate began with is another
key's, so it makes no loss at the settle commit UNJUDGED TWICE and holds no release, and a loss an earlier run left at
the settle commit's key does both."""
import json
import sys

import fixtures
import selftest_cases
from gate_fake_host import FakeHost
from standard_streams import ensure_utf8

gate_mod = selftest_cases.subject(__file__)   # scripts/gate.py
Gate = gate_mod.Gate
from gate_runs import VERDICT_FILE, run_dirs

#: The planted keys of the settled tree: only RepoDrift reads the settled file, so every other target keeps its key.
SETTLED_KEYS = {"tree-settled": {"Conformance": "tree-1", "Unit": "tree-1", "Characterization": "tree-1"}}


def _record(root, name: str) -> dict:
    return json.loads((run_dirs(root / name / "runs")[-1] / VERDICT_FILE).read_text(encoding="utf-8"))


def _regate(root, sink, name: str, **fake):
    """One gate more in the worktree directory `name` (its first gate makes it): the gate carries the runs before it,
    as a gate of one worktree again does."""
    d = root / name
    d.mkdir(exist_ok=True)
    host = FakeHost(d, d / "gate.lock", **fake)
    sink.clear()
    return Gate(host, d / "runs", say=sink.append).run()


def case_00_the_settle_commit_is_the_head_the_gate_measures(expect):
    root, sink, gate, said = fixtures.world()
    o, h = gate("settled", plant={"settle"}, trees=["tree-1", "tree-settled"], keys=SETTLED_KEYS)
    rec = _record(root, "settled")
    expect("the edges ratchet ran after the build, once, because the gate tests RepoDrift; its commit is the head the "
           "gate measured and records, over the head it began with (`settled_from`), and the gate is GREEN there",
           o.verdict == "GREEN" and h.settled_by == [["architecture-edges"]] and h.built
           and o.head == rec["head"] == "settled-1" and o.settled_from == rec["settled_from"] == "head-1"
           and o.tree == o.head_tree == o.tree_end == rec["tree"] == rec["head_tree"] == "tree-settled"
           and "settle_s" in rec["timings"], f"{o.line} {h.settled_by} {rec.get('settled_from')}")
    expect("the audits ran at the head the gate began with and again at the settle commit, each with its own tree, and "
           "the output of each is printed",
           [c[1] for c in h.audits_seen] == ["tree-1", "tree-settled"] and said("the gate measures the settle commit")
           and sum("PLANTED-AUDIT-OUTPUT" in line for line in sink) == 2, str(h.audits_seen))
    expect("the keys are the settle commit's: RepoDrift's moved with the file, the others did not, and the pass of every "
           "target the gate ran is recorded at its settled key (the exclusive stage's, up to date at the build files, ran "
           "in no host)",
           "tree-settled" in o.keys["RepoDrift"] and all("tree-1" in o.keys[a] for a in ("Unit", "Conformance", "Characterization"))
           and set(o.recorded) == set(fixtures.RAN) and fixtures.hosted_once(h)
           and h.store().target_record(h.targets()["RepoDrift"].name, o.keys["RepoDrift"]) is not None, f"{o.keys} {o.recorded}")


def case_01_the_commit_waits_for_the_audits_of_the_head_the_gate_began_with(expect):
    root, sink, gate, said = fixtures.world()
    o, h = gate("audit-red", plant={"audit-settle"}, trees=["tree-1", "tree-settled"], keys=SETTLED_KEYS)
    rec = _record(root, "audit-red")
    expect("an audit of the head the gate began with that turns RED while the settler runs keeps the tree as merged: "
           "nothing is committed, the gate ends RED on the audit at its first head, and the audits ran once",
           o.verdict == "RED" and "RENDERED VIEWS RED" in o.line and o.head == rec["head"] == "head-1"
           and o.settled_from is None and rec["settled_from"] is None and h.head_commit == "head-1"
           and h.settled_by == [["architecture-edges"]] and len(h.audits_seen) == 1 and not o.runs
           and said("commit NOT SETTLED: the audits at head-1 are RED"), f"{o.line} {h.audits_seen}")


def case_02_nothing_to_settle_and_a_refused_settle_change_nothing(expect):
    root, sink, gate, said = fixtures.world()
    o, h = gate("unchanged")
    expect("a settler that lowers nothing leaves the head and the audits as they were: one audit run, no settle commit, "
           "and nothing unsettled in the record or the verdict line",
           o.verdict == "GREEN" and h.settled_by == [["architecture-edges"]] and o.head == "head-1"
           and o.settled_from is None and len(h.audits_seen) == 1 and said("settle: nothing to settle")
           and _record(root, "unchanged")["unsettled"] is None and "settle:" not in o.line, o.line)
    o, h = gate("refused", plant={"settle-refused"})
    expect("a worktree no settler may commit in (main checked out) is said, the gate measures the tree as merged, and "
           "the record and the verdict line name why the settle did not run",
           o.verdict == "GREEN" and o.head == "head-1" and o.settled_from is None
           and said("settle: not settled (planted: the worktree has main checked out); the gate measures the tree as merged")
           and _record(root, "refused")["unsettled"] == "not settled (planted: the worktree has main checked out)"
           and o.line.endswith("· settle: not settled (planted: the worktree has main checked out) ==="), o.line)
    o, h = gate("failed", plant={"settle-failed"})
    expect("a settler that fails leaves the tree as merged, and the record and the verdict line name it and its exit",
           o.verdict == "GREEN" and o.head == "head-1" and o.settled_from is None
           and _record(root, "failed")["unsettled"] == "architecture-edges NOT SETTLED: exit 1: planted"
           and "· settle: architecture-edges NOT SETTLED: exit 1: planted ===" in o.line, o.line)


def case_03_an_up_to_date_target_runs_no_settler_and_a_moved_key_is_tested(expect):
    """Two worktrees of one repository share the store: the first records every pass at tree-1. The second's tree-2 holds
    RepoDrift's inputs and Unit's changed: RepoDrift is up to date, so the edges ratchet does not run. The third's tree-2
    changes only RepoDrift's inputs, and its settle commit (tree-3) moves Unit's key too: Unit is tested."""
    root, sink, gate, said = fixtures.world()
    shared = root / "shared-store"
    hosts = {}
    for name, plant, trees, keys in (
            ("first", set(), ["tree-1"], {}),
            ("drift-up-to-date", {"settle"}, ["tree-2"], {"tree-2": {"RepoDrift": "tree-1", "Conformance": "tree-1",
                                                                    "Characterization": "tree-1"}}),
            ("moved", {"settle"}, ["tree-2", "tree-3"], {"tree-2": {"Unit": "tree-1", "Conformance": "tree-1",
                                                                     "Characterization": "tree-1"},
                                                          "tree-3": {"Conformance": "tree-1", "Characterization": "tree-1"}})):
        d = root / name
        d.mkdir()
        h = FakeHost(d, d / "gate.lock", plant=plant, trees=trees, keys=keys, store_dir=shared)
        sink.clear()
        hosts[name] = (Gate(h, d / "runs", say=sink.append).run(), h, list(sink))
    o, h, _ = hosts["drift-up-to-date"]
    expect("RepoDrift up to date: no settler runs, and the gate measures its first head",
           o.verdict == "GREEN" and h.settled_by == [] and "RepoDrift" in o.up_to_date and o.settled_from is None
           and h.hosts_run == ["Unit"], f"{o.line} {h.hosts_run}")
    o, h, lines = hosts["moved"]
    expect("a target the settle commit's keys no longer show up to date is tested at the settle commit, beside RepoDrift",
           o.verdict == "GREEN" and o.settled_from == "head-1" and "Unit" not in o.up_to_date
           and sorted(n for n in h.hosts_run if not n.startswith("preflight-")) == ["RepoDrift", "Unit"]
           and any("Unit is no longer UP TO DATE" in line for line in lines), f"{o.line} {h.hosts_run}")


def case_04_the_list_and_both_stages_read_the_settle_commit(expect):
    """A build-file change plants the exclusive stage (section 3.2) beside a settle; the settle commit leaves the
    build-graph target's key, which is the build files."""
    root, sink, gate, said = fixtures.world()
    keys = {"tree-settled": {**SETTLED_KEYS["tree-settled"], "BuildGraph": "tree-1"}}
    o, h = gate("settled-exclusive", plant={"settle", "build-graph"}, trees=["tree-1", "tree-settled"], keys=keys)
    run = run_dirs(root / "settled-exclusive" / "runs")[-1]
    expect("the tracked-file list is written once, at the settle commit, and handed to the exclusive stage's host, which "
           "runs first and alone; then the preflight and the population: every target in one host, at the settle commit",
           o.verdict == "GREEN" and o.head == "settled-1" and o.settled_from == "head-1" and h.listed_at == ["settled-1"]
           and h.envs["BuildGraph"].get("WISEOWL_COBOL_TRACKED_FILES") == str(run / "tracked-files.z")
           and h.events[-3:] == ["build", "widen", "narrow"] and h.hosts_widened == ["BuildGraph"]
           and h.hosts_run[0] == "BuildGraph" and h.hosts_run[1] == "preflight-Characterization"
           and sorted(h.hosts_run[2:]) == sorted(a for a in fixtures.RAN if a != "Characterization")
           and len(h.cases_run) == len(set(h.cases_run)), f"{o.line} {h.listed_at} {h.hosts_run} {h.events}")


def case_05_a_loss_at_the_head_the_gate_began_with_is_another_key_s(expect):
    """A loss counts only at the key it was observed at (DESIGN-landing-pipeline.md section 3.1). The worktree's first
    gate leaves RepoDrift's N.Drift.A UNOBSERVED at tree-1; the next gate settles, which moves RepoDrift's key, so the
    loss history it judges by is the settle commit's, where no run has measured RepoDrift."""
    root, sink, gate, said = fixtures.world()
    settling = {"trees": ["tree-1", "tree-settled"], "keys": SETTLED_KEYS}
    first = _regate(root, sink, "lost-again", plant={"unobserved"})
    o = _regate(root, sink, "lost-again", plant={"settle", "unobserved"}, **settling)
    rec = _record(root, "lost-again")
    expect("the first gate leaves N.Drift.A UNOBSERVED at tree-1, measured with nothing to settle: NOT RUN "
           "[unobserved]",
           first.verdict == "NOT RUN [unobserved]" and first.settled_from is None
           and first.unobserved == {"RepoDrift": ["N.Drift.A"]}, first.line)
    expect("N.Drift.A UNOBSERVED at the settle commit is a first loss there: NOT RUN [unobserved], never RED — "
           "UNJUDGED TWICE, and the record carries no loss of the head the gate began with",
           o.verdict == "NOT RUN [unobserved]" and o.exit_code == 2 and o.settled_from == "head-1"
           and "UNJUDGED TWICE:" not in o.line and o.unobserved == {"RepoDrift": ["N.Drift.A"]}
           and o.unobserved_before == rec["unobserved_before"] == {}, o.line)
    _regate(root, sink, "passed-after", plant={"unobserved"})
    o = _regate(root, sink, "passed-after", plant={"settle"}, **settling)
    expect("N.Drift.A observed and passed at the settle commit holds no release: GREEN, nothing observed again",
           o.verdict == "GREEN" and o.settled_from == "head-1" and o.observed_again == {}
           and "OBSERVED AND PASSED" not in o.line, o.line)


def case_06_a_loss_left_at_the_settle_commit_s_key_counts_there(expect):
    """The other way: the worktree's first gate settled and left N.Drift.A UNOBSERVED at the settle commit's key; the
    next gate begins at the head that settle was made over and settles to the same tree. Before its settle the loss
    history holds nothing of RepoDrift (another key); after it, N.Drift.A."""
    root, sink, gate, said = fixtures.world()
    settling = {"trees": ["tree-1", "tree-settled"], "keys": SETTLED_KEYS}
    first = _regate(root, sink, "twice", plant={"settle", "unobserved"}, **settling)
    o = _regate(root, sink, "twice", plant={"settle", "unobserved"}, **settling)
    expect("the first gate measures its settle commit and leaves N.Drift.A UNOBSERVED there: NOT RUN [unobserved]",
           first.verdict == "NOT RUN [unobserved]" and first.settled_from == "head-1"
           and first.unobserved == {"RepoDrift": ["N.Drift.A"]}, first.line)
    expect("N.Drift.A UNOBSERVED again at the settle commit's key is RED — UNJUDGED TWICE, exit 1, and the record "
           "carries the loss the first gate left there",
           o.verdict == "RED" and o.exit_code == 1 and o.settled_from == "head-1"
           and "UNJUDGED TWICE: 1 case(s)" in o.line and "RepoDrift: N.Drift.A" in o.line
           and o.unobserved_before == _record(root, "twice")["unobserved_before"] == {"RepoDrift": ["N.Drift.A"]},
           o.line)
    _regate(root, sink, "held", plant={"settle", "unobserved"}, **settling)
    o = _regate(root, sink, "held", plant={"settle"}, **settling)
    expect("N.Drift.A observed and passed at the settle commit's key after a loss there is GREEN and holds the release "
           "until its defect exists: observed again",
           o.verdict == "GREEN" and o.settled_from == "head-1" and o.observed_again == {"RepoDrift": ["N.Drift.A"]}
           and "OBSERVED AND PASSED here (N.Drift.A)" in o.line, o.line)


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
