#!/usr/bin/env python3
"""The gate's answers from its own earlier runs: what a re-gate never reuses, a retry that composes with the run
that was RED, a composition across inert commits, and a stopped run recovered from its own files
(DESIGN-orchestrator-loop.md section 16.2)."""
import json
import os
import sys
from pathlib import Path
from test_population import GATED_ASSEMBLIES, synthetic_trx  # noqa: E402
import fixtures
import selftest_cases
from gate_fake_host import FakeHost
from standard_streams import ensure_utf8
from scratch_repo import remove_tree
gate_mod = selftest_cases.subject(__file__)   # scripts/gate.py
from gate_verdict import VERDICT
from gate_host import ONLY_CASES
from gate_runs import (ORIGINAL_VERDICT_FILE, SCHEMA_WHOLE, VERDICT_FILE, measuring_runs, read_record,
                       run_dirs, run_started)
from gate_reuse import PassCarry, Rederived


def case_10_what_a_regate_never_reuses(expect):
    root, sink, gate, said = fixtures.world()
    same = {"tree-2": "tree-1"}   # tree-2 differs from tree-1 only in paths no target reads
    d = root / "reuse-red"
    d.mkdir()
    fixtures.regate(sink, d, plant={"red"})
    red_again, hr = fixtures.regate(sink, d)
    expect("a RED is never reused: the same tree is gated again",
        "REUSED" not in red_again.line and "build" in hr.events, red_again.line)
    d = root / "reuse-old"
    d.mkdir()
    older, _ = fixtures.regate(sink, d)
    older_run = run_dirs(d / "runs")[-1]
    rec_old = read_record(older_run)
    (older_run / VERDICT_FILE).write_text(json.dumps({**rec_old, "schema": SCHEMA_WHOLE - 1, "leg1_only": True}),
                                          encoding="utf-8", newline="\n")
    remove_tree(d / "store")   # an older gate recorded nothing in the store
    after_old, ho = fixtures.regate(sink, d)
    expect("a GREEN a gate before PB4328 wrote (record schema below SCHEMA_WHOLE: it may be LEG 1 ONLY) never answers a "
        "re-gate of the same tree: the whole population runs",
        older.verdict == "GREEN" and "REUSED" not in after_old.line and "build" in ho.events
        and after_old.verdict == "GREEN", after_old.line)
    d = root / "reuse-moved"
    d.mkdir()
    edited, _ = fixtures.regate(sink, d, trees=["tree-1", "tree-edited"])
    after_edit, he = fixtures.regate(sink, d)
    rebased, hb = fixtures.regate(sink, d, base="1" * 40)
    expect("a gate whose tree changed WHILE it ran is never reused, and another base is no answer to reuse (the reuse rule "
        "reads the base its lane was decided against); a run whose tree moved records no pass, and the same tree under "
        "another base finds every target up to date at its keys (kb/Work PB5218)",
        edited.tree == "tree-1" and edited.tree_end == "tree-edited" and "REUSED" not in after_edit.line
        and not edited.recorded and "build" in he.events and "REUSED" not in rebased.line
        and "EVERY TARGET UP TO DATE" in rebased.line and hb.events == [],
        f"{after_edit.line} | {rebased.line}")
    d = root / "moved-inert"
    d.mkdir()
    # The tree moves WHILE the gate runs by a path only Unit reads (a plan file committed mid-gate moves
    # a golden's tree, so the run records no pass and the next gate re-runs every target).
    moved, hm = fixtures.regate(sink, d, trees=["tree-1", "tree-moved"],
                       keys={"tree-moved": {"Conformance": "tree-1", "Characterization": "tree-1", "RepoDrift": "tree-1"}})
    next_gate, hn = fixtures.regate(sink, d, trees=["tree-moved"],
                           keys={"tree-moved": {"Conformance": "tree-1", "Characterization": "tree-1", "RepoDrift": "tree-1"}})
    expect("a pass is keyed to its TARGET'S inputs, never the whole tree (kb/Work PB4333): a run whose tree moved while it "
        "ran records the pass of every target whose key at the end equals its key at the start, and not of the one whose "
        "key moved; the next gate at the moved tree runs only that one",
        moved.verdict == "GREEN" and moved.tree_end == "tree-moved"
        and sorted(moved.recorded) == ["Characterization", "Conformance", "RepoDrift"]
        and moved.keys_end["Unit"] != moved.keys["Unit"] and moved.keys_end["Conformance"] == moved.keys["Conformance"]
        and read_record(run_dirs(d / "runs")[0]).get("keys_end") == moved.keys_end
        and sorted(fixtures.ran(next_gate.up_to_date)) == ["Characterization", "Conformance", "RepoDrift"]
        and sorted(hn.envs) == ["Unit"],
        f"{moved.recorded} {moved.keys_end} | {next_gate.line} {sorted(hn.envs)}")


def case_20_a_retry_runs_only_the_red_run_s_cases(expect):
    root, sink, gate, said = fixtures.world()
    d = root / "compose"
    d.mkdir()
    red1, _ = fixtures.regate(sink, d, plant={"red"})
    again_red, ha = fixtures.regate(sink, d, plant={"red"})
    expect("a retry that is still RED is RED (the carried passes hide nothing, the case runs again alone)",
        again_red.verdict == "RED" and again_red.populations["Conformance"].carried == 5
        and sorted(ha.envs) == ["Conformance"] and "Conformance RED" in again_red.line, again_red.line)
    fix, hf = fixtures.regate(sink, d)
    fix_rec = read_record(run_dirs(d / "runs")[-1])
    only_text = (run_dirs(d / "runs")[-1] / "only-Conformance.txt").read_text(encoding="utf-8")
    expect("a re-gate of a tree whose earlier run was RED runs ONLY that run's red case: one host, one retry file, the "
        "other assemblies up to date in the store, and the verdict is GREEN with Conformance EXACT",
        red1.verdict == "RED" and fix.verdict == "GREEN" and sorted(hf.envs) == ["Conformance"]
        and only_text == "N.Conf.A\n" and hf.envs["Conformance"].get(ONLY_CASES) is not None
        and fix.populations["Conformance"].exact and sorted(fixtures.ran(fix.up_to_date)) == ["Characterization", "RepoDrift", "Unit"]
        and fix.carried == {"Conformance": 5} and fix.recorded == ["Conformance"]
        and "Conformance 6/6" in fix.line and "5 carried from run(s)" in fix.line and "build" in hf.events,
        f"{fix.line} {sorted(hf.envs)} {only_text!r}")
    expect("the composed record names the runs it composes with and what it carried, writes no growth sample, and "
        "`measuring_runs` resolves it to the runs that hold its evidence",
        fix_rec["composed_from"] == [run_dirs(d / "runs")[1].name, run_dirs(d / "runs")[0].name]
        and fix_rec["carried"] == {"Conformance": 5} and hf.growth == [] and [p.name for p in measuring_runs(run_dirs(d / "runs")[-1])]
        == [run_dirs(d / "runs")[-1].name, run_dirs(d / "runs")[1].name, run_dirs(d / "runs")[0].name],
        str(fix_rec["composed_from"]))
    d = root / "compose-cleanup"
    d.mkdir()
    cl1, _ = fixtures.regate(sink, d, plant={"cleanup-red"})
    cl2, hcl = fixtures.regate(sink, d, plant={"cleanup-red"})
    expect("a host that went RED with every case Passed (a cleanup failure) leaves no case to retry, so the retry runs the "
        "whole assembly again and a deterministic host failure stays RED (review R1-1)",
        cl1.verdict == "RED" and cl2.verdict == "RED" and sorted(hcl.envs) == ["Conformance"]
        and not (run_dirs(d / "runs")[-1] / "only-Conformance.txt").exists() and ONLY_CASES not in hcl.envs["Conformance"]
        and cl2.populations["Conformance"].carried == 0 and "Conformance RED" in cl2.line, cl2.line)
    d = root / "compose-miscount"
    d.mkdir()
    mc1, _ = fixtures.regate(sink, d, plant={"red", "log-miscount"})
    mc2, hmc = fixtures.regate(sink, d, plant={"red", "log-miscount"})
    expect("a red host whose verdict counts a failure its trx does not name (a host-level fault beside a failed case) "
        "runs the whole assembly again, and the carried passes do not turn it GREEN (review R2-1)",
        mc1.verdict == "RED" and mc2.verdict == "RED" and sorted(hmc.envs) == ["Conformance"]
        and mc2.populations["Conformance"].carried == 0, mc2.line)
    d = root / "compose-prune"
    d.mkdir()
    fixtures.regate(sink, d, plant={"red"})
    for i in range(4):   # four runs that measured nothing (killed, refused) between the RED run and its retry
        (d / "runs" / f"2026012{i}T000000Z-00000{i + 2}").mkdir()
    fixed, _ = fixtures.regate(sink, d)
    names = [p.name for p in run_dirs(d / "runs")]
    expect("the retry's prune never deletes a run its verdict composes with (review R1-2)",
        fixed.verdict == "GREEN" and bool(fixed.composed_from) and all(n in names for n in fixed.composed_from)
        and len(measuring_runs(run_dirs(d / "runs")[-1])) == 1 + len(fixed.composed_from), f"{fixed.composed_from} {names}")
    d = root / "compose-code"
    d.mkdir()
    fixtures.regate(sink, d, plant={"red"})
    code, hc2 = fixtures.regate(sink, d, trees=["tree-2"])
    expect("a re-gate of a tree that differs in a path a test may read runs the WHOLE population: no retry file, "
        "nothing carried, no composition across two keys",
        code.verdict == "GREEN" and fixtures.hosted_once(hc2) and not code.composed_from
        and all(ONLY_CASES not in v for n, v in hc2.envs.items() if not n.startswith("preflight-")) and not any(code.carried.values()), code.line)
    d = root / "compose-toolchain"
    d.mkdir()
    fixtures.regate(sink, d, plant={"red"})
    tool, ht = fixtures.regate(sink, d, tools="dotnet-sdk 9.0.100, python 3.12.0")
    expect("a run under another toolchain is never composed with: the whole population runs (the toolchain is a facet "
        "of every target's key, kb/Work PB5218)",
        tool.verdict == "GREEN" and fixtures.hosted_once(ht) and not tool.composed_from, tool.line)
    d = root / "compose-moved"
    d.mkdir()
    fixtures.regate(sink, d, plant={"red"}, trees=["tree-1", "tree-edited"])
    moved, hm = fixtures.regate(sink, d)
    expect("a run whose tree changed WHILE it ran contributes no pass: the whole population runs",
        moved.verdict == "GREEN" and fixtures.hosted_once(hm) and not moved.composed_from, moved.line)


def case_30_a_composition_across_inert_commits(expect):
    root, sink, gate, said = fixtures.world()
    d = root / "compose-inert"
    d.mkdir()
    green1, _ = fixtures.regate(sink, d)
    inert, hi = fixtures.regate(sink, d, trees=["tree-2"], keys={"tree-2": "tree-1"})
    inert_rec = read_record(run_dirs(d / "runs")[-1])
    expect("a GREEN code-lane run, then a commit that changes only inert paths, is GREEN with NO fetch, slot, build or "
        "host: the audits ran, the line says EVERY TARGET UP TO DATE and names the run whose passes stand, and the "
        "record names them",
        green1.verdict == "GREEN" and inert.verdict == "GREEN" and inert.exit_code == 0 and hi.events == []
        and hi.slots_taken == 0 and hi.audited and not inert.runs and hi.envs == {} and hi.growth == []
        and "EVERY TARGET UP TO DATE (kb/Work PB5207, PB5218)" in inert.line
        and f"run {run_dirs(d / 'runs')[0].name}" in inert.line
        and {u["run"] for u in fixtures.ran(inert_rec["up_to_date"]).values()} == {run_dirs(d / "runs")[0].name}
        and inert_rec["tree"] == "tree-2" and inert_rec["lane"] == "full", f"{inert.line} {hi.events}")
    reused_inert, hri = fixtures.regate(sink, d, trees=["tree-2"], keys={"tree-2": "tree-1"})
    expect("a composed GREEN is itself the answer for a re-gate of its tree (REUSED), and `measuring_runs` still reaches "
        "the run that measured the tests",
        "REUSED" in reused_inert.line and hri.events == []
        and [p.name for p in measuring_runs(run_dirs(d / "runs")[-1])] == [run_dirs(d / "runs")[1].name,
                                                                          run_dirs(d / "runs")[0].name],
        reused_inert.line)
    code_after, hca = fixtures.regate(sink, d, trees=["tree-3"], keys={"tree-3": "tree-1"})
    expect("an inert-only commit on top of an up-to-date run is up to date through the run that measured the tests, "
        "never through the up-to-date one's own (absent) trx",
        "EVERY TARGET UP TO DATE" in code_after.line and hca.events == []
        and [p.name for p in measuring_runs(run_dirs(d / "runs")[-1])]
        == [run_dirs(d / "runs")[-1].name, run_dirs(d / "runs")[0].name], code_after.line)
    d = root / "compose-code-after-green"
    d.mkdir()
    fixtures.regate(sink, d)
    code_green, hcg = fixtures.regate(sink, d, trees=["tree-2"])
    expect("a GREEN code-lane run, then a commit that touches one path a test may read, runs EVERYTHING",
        code_green.verdict == "GREEN" and hcg.events[:3] == ["fetch", "slot", "build"]
        and fixtures.hosted_once(hcg) and not code_green.composed_from, code_green.line)
    d = root / "compose-inert-audit"
    d.mkdir()
    fixtures.regate(sink, d)
    inert_red, hir = fixtures.regate(sink, d, trees=["tree-2"], keys={"tree-2": "tree-1"}, plant={"audit"})
    expect("a composed gate whose audits are RED is RED with nothing run (the audits are the only work it has)",
        inert_red.verdict == "RED" and hir.events == [] and hir.envs == {} and "RENDERED VIEWS RED" in inert_red.line,
        inert_red.line)
    d = root / "compose-inert-red"
    d.mkdir()
    fixtures.regate(sink, d, plant={"red"})
    inert_retry, hrr = fixtures.regate(sink, d, trees=["tree-2"], keys={"tree-2": "tree-1"})
    expect("a RED run, then an inert-only commit, retries only the red case: the inert path costs no case",
        inert_retry.verdict == "GREEN" and sorted(hrr.envs) == ["Conformance"]
        and inert_retry.carried == {"Conformance": 5} and sorted(fixtures.ran(inert_retry.up_to_date)) == ["Characterization", "RepoDrift", "Unit"],
        inert_retry.line)


def case_40_a_stopped_run_is_recovered_from_its_own_files(expect):
    root, sink, gate, said = fixtures.world()
    same = {"tree-2": "tree-1"}   # tree-2 differs from tree-1 only in paths no target reads
    def old_stopped(d: Path, keep_listings: bool = False) -> Path:
        fixtures.regate(sink, d)
        r = run_dirs(d / "runs")[-1]
        rec = read_record(r) or {}
        # what a stopped gate's record lacks; its `up_to_date` stays, decided before any host started (the exclusive stage's
        # target is in it, DESIGN-landing-pipeline.md section 3.2)
        for k in ("keys", "audit_reds", "recorded"):
            rec.pop(k, None)
        rec.update(verdict="RED", exit_code=1, reasons=["RULE CHAINS RED"], populations={}, tree_end=None,
                   line=f"{VERDICT}RED — RULE CHAINS RED — fail-fast: an audit that ran beside the test hosts was RED "
                        "and STOPPED them: their results are partial and NOT measured ===")
        (r / VERDICT_FILE).write_text(json.dumps(rec), encoding="utf-8", newline="\n")
        remove_tree(d / "store")   # the old gate recorded nothing in the store
        if not keep_listings:
            for f in r.glob("listing-*.txt"):
                f.unlink()
        return r
    def rederive_in(d: Path, r: Path, **fake) -> tuple[Rederived, FakeHost]:
        host = FakeHost(d, d / "gate.lock", **fake)
        return PassCarry(host, d / "runs", say=sink.append).rederive(r), host
    d = root / "rederive-passes"
    d.mkdir()
    r = old_stopped(d)
    rd, _ = rederive_in(d, r)
    PassCarry(FakeHost(d, d / "gate.lock"), d / "runs", say=sink.append).write_rederived(r, rd) if rd.record else None
    written, original = read_record(r) or {}, json.loads((r / ORIGINAL_VERDICT_FILE).read_text(encoding="utf-8")) \
        if (r / ORIGINAL_VERDICT_FILE).exists() else {}
    after, hpa = fixtures.regate(sink, d, trees=["tree-2"], keys=same)
    expect("a stopped run with complete green trx and no listing is RECOVERED from its own files (passes): its record "
        "gains tree_end, keys and `rederived` (with the residue: an edit undone at ANY time before the re-derivation), "
        "stays RED, keeps the original beside it, stores nothing, and the next gate at its keys builds and lists but "
        "starts no test host, then records the passes",
        rd.record is not None and rd.level == "passes" and written.get("tree_end") == "tree-1"
        and len(written.get("keys") or {}) == len(GATED_ASSEMBLIES) and written.get("exit_code") == 1
        and original.get("tree_end") is None
        and "undone at any time before this re-derivation" in written.get("rederived", {}).get("residue", "")
        and not rd.stored and after.verdict == "GREEN" and "build" in hpa.events and hpa.envs == {}
        and sum(after.carried.values()) == sum(len(FakeHost.POPULATION[a]) for a in fixtures.RAN)
        and sorted(after.recorded) == sorted(fixtures.RAN),
        f"{rd.refusals} {after.line} {hpa.events}")
    d = root / "rederive-green"
    d.mkdir()
    r = old_stopped(d, keep_listings=True)
    rd, _ = rederive_in(d, r)
    PassCarry(FakeHost(d, d / "gate.lock"), d / "runs", say=sink.append).write_rederived(r, rd) if rd.record else None
    after, hpg = fixtures.regate(sink, d, trees=["tree-2"], keys=same)
    expect("a stopped run with complete green trx and its keys' listings is RECOVERED EXACT: the store holds each "
        "target's pass, so the next gate at those keys finds every target up to date with no build and no test host",
        rd.record is not None and rd.level == "stored" and sorted(rd.stored) == sorted(fixtures.RAN)
        and after.verdict == "GREEN" and hpg.events == [] and hpg.envs == {} and "EVERY TARGET UP TO DATE" in after.line,
        f"{rd.refusals} {after.line}")
    d = root / "rederive-unfinished"
    d.mkdir()
    r = old_stopped(d)
    (r / "Unit.log").write_text("  Passed N.Unit.A [1 s]\n", encoding="utf-8", newline="\n")   # killed: no verdict line
    unfinished, _ = rederive_in(d, r)
    d = root / "rederive-short"
    d.mkdir()
    r = old_stopped(d)
    synthetic_trx(r / "Conformance.trx", [(n, ["Passed"]) for n in FakeHost.POPULATION["Conformance"][:-1]])
    short, _ = rederive_in(d, r)
    expect("a run with a host that never finished (no `Passed!` line) or a SHORT trx (fewer results than its host's line) "
        "is REFUSED, naming the assembly and what is missing, and nothing is written",
        unfinished.record is None and any("Unit" in x and "never finished" in x for x in unfinished.refusals)
        and short.record is None and any("Conformance" in x and "not complete" in x for x in short.refusals)
        and read_record(r).get("rederived") is None, f"{unfinished.refusals} | {short.refusals}")
    d = root / "rederive-moved"
    d.mkdir()
    r = old_stopped(d)
    moved_at = int(run_started(r) or 0) + 1   # a second after the gate started, by the hosts' own clock
    os.utime(r / "Conformance.log", (moved_at + 1, moved_at + 1))   # the hosts' last write: after the move
    host = FakeHost(d, d / "gate.lock")
    host.reflog = [("head-2", moved_at), ("head-1", 0)]
    moved = PassCarry(host, d / "runs", say=sink.append).rederive(r)
    expect("a run whose HEAD moved while it ran (a reflog entry between its start and its hosts' last write) is REFUSED",
        moved.record is None and any("HEAD moved while the run ran" in x for x in moved.refusals), str(moved.refusals))
    d = root / "rederive-toolchain"
    d.mkdir()
    r = old_stopped(d)
    other, _ = rederive_in(d, r, tools="dotnet-sdk 9.0.100, python 3.12.0")
    d = root / "rederive-reason"
    d.mkdir()
    r = old_stopped(d)
    rec = read_record(r) or {}
    (r / VERDICT_FILE).write_text(json.dumps({**rec, "reasons": ["RULE CHAINS RED", "Unit POPULATION UNMEASURED (x)"]}),
                                  encoding="utf-8", newline="\n")
    reason, _ = rederive_in(d, r)
    expect("a run recorded under another toolchain, or RED for a reason no audit gave, is REFUSED",
        other.record is None and any("toolchain" in x for x in other.refusals)
        and reason.record is None and any("reasons no audit gave" in x for x in reason.refusals),
        f"{other.refusals} | {reason.refusals}")


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
