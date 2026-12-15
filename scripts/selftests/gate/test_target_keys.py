#!/usr/bin/env python3
"""Each target's pass at its own key: a run RED only for a hung self-test, the targets a re-gate finds up to date,
one store across worktrees, the real keys over a scratch repository, the generated target, and a cycle in the
targets file (DESIGN-orchestrator-loop.md section 16.2)."""
import buildgraph  # noqa: E402  — THE targets and their keys (kb/Work PB5207)
from pipeline import keys  # noqa: E402  — THE one store (DESIGN-pipeline.md 5.2)
import json
import sys
from test_population import GATED_ASSEMBLIES  # noqa: E402
import fixtures
import selftest_cases
from gate_fake_host import FakeHost
from standard_streams import ensure_utf8
from scratch_repo import ScratchRepo, remove_tree
gate_mod = selftest_cases.subject(__file__)   # scripts/gate.py
from gate_verdict import Outcome
from gate_host import GATE_CONFIGURATION, Host
Gate = gate_mod.Gate
from gate_runs import read_record, run_dirs


def case_05_the_hung_self_test_s_audit_turns_red_as_the_last_host_returns(expect):
    """The `audit-after-hosts` arm plants a self-test that hangs past the last test host: its audit turns RED once every
    population host the gate starts has returned (`FakeHost.population_hosts`: the exclusive stage's targets are up to
    date at their key and the planted preflight runs Characterization whole, so neither starts one), never at the bound
    of its wait."""
    root, sink, gate, said = fixtures.world()
    o, h = gate("hang-order", plant={"tooling", "audit-after-hosts"})
    expect.equal("the hung self-test's audit turned RED as the gate's last population host returned: the order the arm "
                 "plants came, and its wait never ran to its bound",
                 (o.audit_reds, h.orders_missed), (["SELF-TESTS HANG"], []))
    d = root / "hang-order-missed"
    d.mkdir()
    host = FakeHost(d, d / "gate.lock", plant={"tooling", "audit-after-hosts"})
    host.order_wait_s = 0.05
    # the arm awaiting the exclusive stage's host too, which never starts: the order it plants never comes
    host.population_hosts = lambda: sorted(a for a in GATED_ASSEMBLIES if a not in host.planted_preflight_whole())
    sink.clear()
    missed = Gate(host, d / "runs", say=sink.append).run()
    expect.equal("CONTROL: an arm whose order never comes turns the gate RED for the missed order itself, "
                 "named, at the bound of its wait", (missed.verdict, missed.audit_reds, host.orders_missed),
                 ("RED", ["PLANTED ORDER NEVER CAME: audit-after-hosts"], ["audit-after-hosts"]))


def case_10_each_target_is_up_to_date_at_its_own_key(expect):
    root, sink, gate, said = fixtures.world()
    same = {"tree-2": "tree-1"}   # tree-2 differs from tree-1 only in paths no target reads
    d = root / "target-hang"
    d.mkdir()
    hang, _ = fixtures.regate(sink, d, plant={"tooling", "audit-after-hosts"})
    hang_rec = read_record(run_dirs(d / "runs")[-1]) or {}
    expect("an audit that turns RED after every test host has exited (a self-test that hung past the last host) stops no "
        "host: the run is RED for the audit alone, its populations are measured EXACT and each target's pass is "
        "recorded in the store at its key",
        hang.verdict == "RED" and "SELF-TESTS HANG" in hang.line and len(hang.populations) == len(fixtures.RAN)
        and all(pp.exact for pp in hang.populations.values()) and hang_rec.get("tree_end") == "tree-1"
        and hang_rec.get("audit_reds") == ["SELF-TESTS HANG"] and sorted(hang.recorded) == sorted(fixtures.RAN)
        and all(FakeHost(d, d / "gate.lock").store().target_record(t, hang.keys[a]) is not None
                for a, t in (("Unit", "unit"), ("RepoDrift", "repo-drift"), ("Conformance", "conformance"),
                             ("Characterization", "characterization"))),
        hang.line)
    tool_hang, hth = fixtures.regate(sink, d, trees=["tree-2"], keys=same, plant={"tooling"})
    expect("a run RED only for a hung self-test, then a tooling-only difference (every key equal): every target is up to "
        "date, so no corpus fetch and no test host; the audits run with the self-tests, and the change touches a script, "
        "so the post-build self-tests are built and run",
        tool_hang.verdict == "GREEN" and hth.envs == {} and not tool_hang.runs and "fetch" not in hth.events
        and hth.built and hth.audited and hth.tooling_seen is True
        and sorted(fixtures.ran(tool_hang.up_to_date)) == sorted(fixtures.RAN)
        and f"run {run_dirs(d / 'runs')[0].name}" in tool_hang.line, f"{tool_hang.line} {hth.events}")
    d = root / "target-hang-code"
    d.mkdir()
    fixtures.regate(sink, d, plant={"tooling", "audit-after-hosts"})
    hang_code, hhc = fixtures.regate(sink, d, trees=["tree-2"], plant={"tooling"})
    expect("a run RED only for a hung self-test, then a difference in a path every target reads (every key differs): "
        "nothing is up to date or carried and everything runs",
        hang_code.verdict == "GREEN" and hhc.events[:3] == ["fetch", "slot", "build"]
        and fixtures.hosted_once(hhc) and not hang_code.composed_from and not fixtures.ran(hang_code.up_to_date)
        and not any(hang_code.carried.values()), f"{hang_code.line} {hhc.events}")
    d = root / "target-green-docs"
    d.mkdir()
    fixtures.regate(sink, d)
    docs, hdo = fixtures.regate(sink, d, trees=["tree-2"], keys=same)
    expect("a GREEN run, then a change no target reads and that touches no script: EVERY TARGET UP TO DATE, the audits "
        "alone run (no corpus fetch, slot, build or host), and the line names each target's pass",
        docs.verdict == "GREEN" and hdo.events == [] and hdo.slots_taken == 0 and hdo.audited and not hdo.built
        and "EVERY TARGET UP TO DATE" in docs.line and all(a in docs.line for a in GATED_ASSEMBLIES), docs.line)
    d = root / "target-unit-only"
    d.mkdir()
    fixtures.regate(sink, d)
    unit_only, huo = fixtures.regate(sink, d, trees=["tree-2"], keys={"tree-2": {"Conformance": "tree-1", "Characterization": "tree-1",
                                                            "RepoDrift": "tree-1"}})
    expect("equal conformance and characterization keys with a changed unit key (a records-only change) run Unit ONLY: "
        "one host, the others up to date, and Unit's new pass is recorded",
        unit_only.verdict == "GREEN" and sorted(huo.envs) == ["Unit"] and "build" in huo.events
        and sorted(fixtures.ran(unit_only.up_to_date)) == ["Characterization", "Conformance", "RepoDrift"] and unit_only.recorded == ["Unit"]
        and "Conformance up to date" in unit_only.line and "Unit 4/4 ran" in unit_only.line, unit_only.line)
    d = root / "target-conformance-input"
    d.mkdir()
    fixtures.regate(sink, d)
    conf_in, hci = fixtures.regate(sink, d, trees=["tree-2"], keys={"tree-2": {"Unit": "tree-1", "Characterization": "tree-1",
                                                          "RepoDrift": "tree-1"}})
    expect("a changed input of conformance (its key differs) runs Conformance, and only it",
        conf_in.verdict == "GREEN" and sorted(hci.envs) == ["Conformance"] and conf_in.recorded == ["Conformance"],
        conf_in.line)
    shared = root / "shared-store"
    wa, wb = root / "worktree-a", root / "worktree-b"
    wa.mkdir()
    wb.mkdir()
    in_a = Gate(FakeHost(wa, wa / "gate.lock", store_dir=shared), wa / "runs", say=sink.append).run()
    hb = FakeHost(wb, wb / "gate.lock", store_dir=shared)
    sink.clear()
    in_b = Gate(hb, wb / "runs", say=sink.append).run()
    expect("a pass recorded from worktree A is UP TO DATE in worktree B at the same content (one store, the git common "
        "directory's): B starts no slot, build or host, and names A's run",
        in_a.verdict == "GREEN" and in_b.verdict == "GREEN" and hb.events == [] and hb.envs == {}
        and all(u["worktree"] == str(wa) for u in fixtures.ran(in_b.up_to_date).values()) and "worktree-a" in in_b.line,
        f"{in_b.line} {hb.events}")
    d = root / "target-facets"
    d.mkdir()
    fixtures.regate(sink, d)
    other_tools, hot = fixtures.regate(sink, d, tools="dotnet-sdk 9.0.100, python 3.12.0", trees=["tree-2"], keys=same)
    other_plat, hop = fixtures.regate(sink, d, platform="linux", trees=["tree-3"], keys={"tree-3": "tree-1"})
    expect("another toolchain or another platform is another key: every target runs",
        fixtures.hosted_once(hot) and not fixtures.ran(other_tools.up_to_date)
        and fixtures.hosted_once(hop) and not fixtures.ran(other_plat.up_to_date), f"{other_tools.line} | {other_plat.line}")
    d = root / "target-not-exact"
    d.mkdir()
    dropped, _ = fixtures.regate(sink, d, plant={"drop"})
    d_red = root / "target-red"
    d_red.mkdir()
    red, _ = fixtures.regate(sink, d_red, plant={"red"})
    red_store = FakeHost(d_red, d_red / "gate.lock").store()
    expect("a population that is not EXACT, or a red host, records nothing for that target (the others' passes are "
        "recorded)",
        dropped.verdict == "RED" and "Conformance" not in dropped.recorded and "Unit" in dropped.recorded
        and FakeHost(d, d / "gate.lock").store().target_record("conformance", dropped.keys["Conformance"]) is None
        and red.verdict == "RED" and "Conformance" not in red.recorded
        and red_store.target_record("conformance", red.keys["Conformance"]) is None, f"{dropped.line} | {red.line}")
    d = root / "target-audit-and-postbuild"
    d.mkdir()
    both, _ = fixtures.regate(sink, d, plant={"tooling", "audit-after-hosts", "post-build"})
    after_both, hab = fixtures.regate(sink, d, trees=["tree-2"], keys=same, plant={"tooling"})
    expect("a run RED for an audit AND the post-build self-tests, every host green (kb/Work PB5205 review R1-1): its "
        "targets' passes stand, and the next gate at their keys starts no host but builds and runs the post-build "
        "self-tests again",
        both.verdict == "RED" and "POST-BUILD SELF-TESTS RED" in both.line and sorted(both.recorded) == sorted(fixtures.RAN)
        and after_both.verdict == "GREEN" and hab.built and hab.envs == {} and "post-build self-tests" in hab.events,
        f"{both.line} | {after_both.line} {hab.events}")
    d = root / "target-carry"
    d.mkdir()
    fixtures.regate(sink, d, plant={"red"})
    carried_retry, hcr = fixtures.regate(sink, d, trees=["tree-2"], keys=same)
    expect("at a target's key, an earlier RED run of this worktree leaves only its unpassed case to run (kb/Work PB5099); "
        "the targets that passed are up to date",
        carried_retry.verdict == "GREEN" and sorted(hcr.envs) == ["Conformance"]
        and carried_retry.carried == {"Conformance": 5} and sorted(fixtures.ran(carried_retry.up_to_date)) == ["Characterization", "RepoDrift", "Unit"]
        and carried_retry.recorded == ["Conformance"], carried_retry.line)


def case_20_the_real_keys(expect):
    root, sink, gate, said = fixtures.world()
    keyrepo = ScratchRepo.init(root / "keyrepo")
    planted_tool, code_tool = "scripts/orchestrator/planted_tool.py", "scripts/standard_streams.py"
    files = {"src/A.cs": "class A {}\n", "docs/n.md": "# n\n", "kb/Work/X.md": "x\n", planted_tool: "x = 1\n",
             code_tool: "y = 1\n", "tests/version-matrix/inventory/r.json": "{}\n",
             "tests/WiseOwl.Cobol.Tests.Unit/U.cs": "class U {}\n", "tests/characterization/positive/p.cob": "p\n",
             ".github/workflows/ci.yml": "on: push\n"}
    keyhost = Host(keyrepo.path)
    kfacets = {"platform": "windows", "configuration": GATE_CONFIGURATION, "toolchain": "t1"}
    suite_out = {"conformance-suite": "d" * 64}   # the generated suite's output digest, as a gate's generation gives it
    def keys_after(edit: dict[str, str], facets: dict[str, str] = kfacets,
                   outputs: dict[str, str] = suite_out) -> dict[str, str]:
        keyrepo.commit("edit", {**files, **edit}, allow_empty=True)
        return keyhost.target_keys(keyhost.head_tree() or "", facets, outputs) or {}
    k0 = keys_after({})
    ks = {"docs": keys_after({"docs/n.md": "# edited\n", "kb/Work/X.md": "y\n", planted_tool: "x = 2\n"}),
          "unit-test": keys_after({"tests/WiseOwl.Cobol.Tests.Unit/U.cs": "class U { int x; }\n"}),
          "char": keys_after({"tests/characterization/positive/p.cob": "q\n"}),
          "workflow": keys_after({".github/workflows/ci.yml": "on: pull_request\n"}),
          "inventory": keys_after({"tests/version-matrix/inventory/r.json": '{"v": 2}\n'}),
          "suite-output": keys_after({}, outputs={"conformance-suite": "e" * 64}),
          "src": keys_after({"src/A.cs": "class A { int b; }\n"}),
          "toolchain": keys_after({}, {**kfacets, "toolchain": "t2"})}
    try:
        unresolved = str(keyhost.target_keys(keyhost.head_tree() or "", kfacets))
    except buildgraph.Unresolved as e:
        unresolved = f"Unresolved: {e}"
    expect("the real keys: a docs, kb or tooling-lane edit leaves every key; a Unit test source changes Unit's and "
        "RepoDrift's keys only (a drift test reads every test source), a characterization program Characterization's "
        "and RepoDrift's and not Unit's, a workflow RepoDrift's only; an inventory edit RepoDrift's only (Unit and "
        "Conformance take the generated suite's digest, kb/Work PB5231, PB5230), and another suite digest Unit's and "
        "Conformance's only; src/ and the toolchain change every key but the build-graph target's, which src/ leaves (its key is the build files, DESIGN-landing-pipeline.md section 3.2); with no record of the suite in the store a "
        "dependent's key is UNRESOLVED",
        len(k0) == 5 and ks["docs"] == k0
        and ks["unit-test"]["Unit"] != k0["Unit"] and ks["unit-test"]["Conformance"] == k0["Conformance"]
        and ks["unit-test"]["Characterization"] == k0["Characterization"] and ks["unit-test"]["RepoDrift"] != k0["RepoDrift"]
        and ks["char"]["Characterization"] != k0["Characterization"] and ks["char"]["Conformance"] == k0["Conformance"]
        and ks["char"]["Unit"] == k0["Unit"] and ks["char"]["RepoDrift"] != k0["RepoDrift"]
        and ks["workflow"]["RepoDrift"] != k0["RepoDrift"]
        and all(ks["workflow"][a] == k0[a] for a in ("Unit", "Conformance", "Characterization"))
        and ks["inventory"]["RepoDrift"] != k0["RepoDrift"]
        and all(ks["inventory"][a] == k0[a] for a in ("Unit", "Conformance", "Characterization"))
        and ks["suite-output"]["Conformance"] != k0["Conformance"] and ks["suite-output"]["Unit"] != k0["Unit"]
        and ks["suite-output"]["RepoDrift"] == k0["RepoDrift"]
        and ks["suite-output"]["Characterization"] == k0["Characterization"]
        and all(ks["src"][a] != k0[a] and ks["toolchain"][a] != k0[a] for a in fixtures.RAN)
        and ks["src"]["BuildGraph"] == k0["BuildGraph"] and ks["toolchain"]["BuildGraph"] != k0["BuildGraph"]
        and all(ks[c]["BuildGraph"] == k0["BuildGraph"] for c in ("docs", "unit-test", "char", "workflow", "inventory"))
        and unresolved.startswith("Unresolved: ") and "needs the output digest of conformance-suite" in unresolved,
        f"{ks} {unresolved}")


def case_30_the_generated_target(expect):
    root, sink, gate, said = fixtures.world()
    grepo = ScratchRepo.init(root / "genrepo")
    grepo.commit("base", {".gitignore": "TestResults/\n__pycache__/\n", "gen/make.py": buildgraph.PLANTED_GENERATOR,
                          "inv/r1.json": '{"id": "r1", "verdict": "GAP"}\n', "src/A.cs": "class A {}\n",
                          "tests/C/T.cs": "class T {}\n", "tests/U/U.cs": "class U {}\n",
                          "tests/H/H.cs": "class H {}\n", "tests/R/R.cs": "class R {}\n", "tests/B/B.cs": "class B {}\n"})
    every = ("platform", "configuration", "toolchain")
    ggraph = buildgraph.Graph.of({
        "suite": buildgraph.GeneratedTarget(
            name="suite", inputs=("gen/", "inv/"), exclude=("@inert",), facets=("toolchain",),
            command=("gen/make.py", "--out", buildgraph.OUT), outputs=("suite/manifest.json",),
            env="WISEOWL_COBOL_GATE_SUITE"),
        "unit": buildgraph.TestTarget(name="unit", assembly="Unit", project="tests/U/", inputs=("src/", "tests/U/", "inv/"),
                                      exclude=("@inert",), facets=every),
        "conformance": buildgraph.TestTarget(name="conformance", assembly="Conformance", project="tests/C/",
                                             inputs=("src/", "tests/C/"), exclude=("@inert",), facets=every,
                                             depends=("suite",)),
        "repo-drift": buildgraph.TestTarget(name="repo-drift", assembly="RepoDrift", project="tests/R/",
                                            inputs=("src/", "tests/R/"), exclude=("@inert",), facets=every),
        "characterization": buildgraph.TestTarget(name="characterization", assembly="Characterization",
                                                  project="tests/H/", inputs=("src/", "tests/H/"), exclude=("@inert",),
                                                  facets=every),
        "build-graph": buildgraph.TestTarget(name="build-graph", assembly="BuildGraph", project="tests/B/",
                                             inputs=("tests/B/",), exclude=("@inert",), facets=every, stage="exclusive")},
        every)
    gstore, gd = root / "gen-store", root / "gen-gates"
    gd.mkdir()
    suite_dir = str(grepo.path / buildgraph.GENERATED_ROOT / "suite")
    def ggate(edit: dict[str, str | None] | None = None, **fake) -> tuple[Outcome, FakeHost]:
        if edit:
            grepo.commit("edit", edit)
        host = FakeHost(gd, gd / "gate.lock", graph=ggraph, repo=grepo.path, store_dir=gstore,
                        trees=[grepo.git("rev-parse", "HEAD^{tree}")], **fake)
        sink.clear()
        return Gate(host, gd / "runs", say=sink.append).run(), host
    g0, hg0 = ggate()
    expect("a gate brings the generated target up to date first (its generator traced and run) and hands its output "
        "directory to Conformance's host and listing, and to no other assembly's; the line names the generation",
        g0.verdict == "GREEN" and g0.generated["suite"]["ran"] and sorted(g0.recorded) == sorted(fixtures.RAN)
        and hg0.envs["Conformance"].get("WISEOWL_COBOL_GATE_SUITE") == suite_dir
        and hg0.listing_handed["Conformance"] == {"WISEOWL_COBOL_GATE_SUITE": suite_dir}
        and "WISEOWL_COBOL_GATE_SUITE" not in hg0.envs["Unit"] and "suite generated in" in g0.line,
        f"{g0.line} {hg0.envs.get('Conformance', {}).get('WISEOWL_COBOL_GATE_SUITE')}")
    g1, hg1 = ggate({"inv/r1.json": '{"id": "r1", "verdict": "PASS"}\n'})
    expect("an inventory edit that leaves the generator's output unchanged: the generator re-runs, Conformance's key is "
        "unchanged and Conformance is UP TO DATE (no host); Unit, which reads the inventory, runs",
        g1.verdict == "GREEN" and g1.generated["suite"]["ran"] and g1.keys["Conformance"] == g0.keys["Conformance"]
        and sorted(hg1.envs) == ["Unit"] and "Conformance up to date" in g1.line
        and g1.generated["suite"]["outputs"] == g0.generated["suite"]["outputs"], g1.line)
    g2, hg2 = ggate({"inv/r2.json": '{"id": "r2", "verdict": "GAP"}\n'})
    expect("an inventory edit that changes the generator's output changes Conformance's key: Conformance runs on the new "
        "suite",
        g2.verdict == "GREEN" and g2.keys["Conformance"] != g1.keys["Conformance"] and "Conformance" in hg2.envs
        and "Conformance" in g2.recorded and g2.generated["suite"]["outputs"] != g1.generated["suite"]["outputs"],
        g2.line)
    g3, hg3 = ggate({"gen/make.py": buildgraph.PLANTED_GENERATOR + "# edited\n"})
    expect("a generator source edit re-runs the generator; its output unchanged, every test target is UP TO DATE and the "
        "line says the suite was generated",
        g3.verdict == "GREEN" and g3.generated["suite"]["ran"] and g3.generated["suite"]["key"] != g2.generated["suite"]["key"]
        and hg3.envs == {} and "EVERY TARGET UP TO DATE" in g3.line and "suite generated in" in g3.line, g3.line)
    g4, hg4 = ggate({"docs/n.md": "# a path no target reads: another tree, so no REUSED record answers\n"})
    expect("its inputs unchanged: the generated target is up to date (its record and its outputs on disk agree), nothing runs",
        g4.verdict == "GREEN" and not g4.generated["suite"]["ran"] and "suite up to date" in g4.line and hg4.envs == {},
        g4.line)
    rec_file = keys.Store(gstore).path(keys.target_key("suite", g4.generated["suite"]["key"]).digest)
    rec_file.unlink()
    g5, hg5 = ggate({"docs/n.md": "# again\n"})
    expect("a missing dependency record is not up to date: with its outputs still on disk the generator runs again "
        "(no record at its key), and only then is Conformance, at its unchanged key, up to date",
        g5.verdict == "GREEN" and g5.generated["suite"]["ran"] and g5.generated["suite"]["why"] == "no record at its key"
        and rec_file.is_file() and g5.keys["Conformance"] == g4.keys["Conformance"] and hg5.envs == {}, g5.line)
    g6, hg6 = ggate({"tests/C/T.cs": "class T { int x; }\n"}, plant={"tamper-output"})
    expect("a host that changes the generated output it was handed makes the gate RED and records no pass of its target",
        g6.verdict == "RED" and "GENERATED OUTPUT CHANGED" in g6.line and "Conformance" not in g6.recorded
        and keys.Store(gstore).target_record("conformance", g6.keys["Conformance"]) is None, g6.line)
    g6b, _ = ggate({"tests/C/T.cs": "class T { int y; }\n"}, plant={"own-generation"})
    expect("a gate whose Conformance host generated its own suite instead of the handed one is RED and records no pass "
        "of its target (kb/Work PB5231 R1-2)",
        g6b.verdict == "RED" and "GENERATED BY THE HOST" in g6b.line and "Conformance" not in g6b.recorded
        and keys.Store(gstore).target_record("conformance", g6b.keys["Conformance"]) is None, g6b.line)
    g7, _ = ggate({"gen/NONDET": "x\n"})
    remove_tree(grepo.path / buildgraph.GENERATED_ROOT / "suite")
    g8, hg8 = ggate({"docs/n.md": "# the generator's inputs as at g7\n"})
    expect("a nondeterministic generator (planted: the time) is REFUSED when its outputs are generated again at a key: "
        "the gate is RED naming it, and no test host runs",
        g7.verdict == "GREEN" and g8.verdict == "RED" and "GENERATED TARGET RED — Nondeterministic" in g8.line
        and hg8.envs == {} and not hg8.built, g8.line)
    g7_rec = next((r for r in map(read_record, run_dirs(gd / "runs")) if r and r.get("line") == g7.line), {})
    rgate = Gate(FakeHost(gd, gd / "gate.lock", graph=ggraph, repo=grepo.path, store_dir=gstore), gd / "runs",
                 say=sink.append)
    own_refusals: list[str] = []
    own_keys, own_refused = rgate.passes._rederived_keys(g7_rec, own_refusals)
    suite_rec_path = keys.Store(gstore).path(keys.target_key("suite", g7_rec["generated"]["suite"]["key"]).digest)
    kept_text = suite_rec_path.read_text(encoding="utf-8")
    suite_rec_path.write_text(kept_text.replace(g7_rec["generated"]["suite"]["outputs"], "f" * 64), encoding="utf-8",
                              newline="\n")
    moved_refusals: list[str] = []
    rgate.passes._rederived_keys(g7_rec, moved_refusals)
    suite_rec_path.write_text(kept_text, encoding="utf-8", newline="\n")
    old_refusals: list[str] = []
    old_keys, old_refused = rgate.passes._rederived_keys({k: v for k, v in g7_rec.items() if k != "generated"}, old_refusals)
    expect("a re-derivation keys Conformance on the digest the run itself was handed; one whose digest the store now "
        "contradicts is refused naming both; a run from before the hand-off has Conformance REFUSED, never stored",
        own_refusals == [] and own_refused == {} and own_keys == g7_rec["keys"]
        and len(moved_refusals) == 1 and g7_rec["generated"]["suite"]["outputs"][:12] in moved_refusals[0]
        and "f" * 12 in moved_refusals[0]
        and old_refusals == [] and sorted(old_refused) == ["Conformance"] and "Conformance" not in (old_keys or {})
        and (old_keys or {}).get("Unit") == g7_rec["keys"]["Unit"],
        f"{own_refusals} {own_refused} | {moved_refusals} | {old_refusals} {old_refused}")


def case_40_a_cycle_in_the_targets_file_is_refused(expect):
    root, sink, gate, said = fixtures.world()
    cyclic = root / "cyclic-targets.json"
    cyclic.write_text(json.dumps({"facets": ["toolchain"], "build": {"inputs": {}}, "targets": {
        "a": {"kind": "generated", "command": ["a.py", "{out}"], "outputs": {"x": ""}, "env": "WISEOWL_COBOL_GATE_A",
              "inputs": {"a.py": ""}, "depends": ["b"]},
        "b": {"kind": "generated", "command": ["b.py", "{out}"], "outputs": {"x": ""}, "env": "WISEOWL_COBOL_GATE_B",
              "inputs": {"b.py": ""}, "depends": ["a"]}}}), encoding="utf-8", newline="\n")
    cd = root / "gate-cycle"
    cd.mkdir()
    chost = FakeHost(cd, cd / "gate.lock")
    chost.graph = lambda: buildgraph.load_targets(cyclic)   # the targets file has a cycle
    sink.clear()
    cyc = Gate(chost, cd / "runs", say=sink.append).run()
    expect("a dependency cycle in the targets file is refused: the gate is RED naming the cycle, and nothing is built or run",
        cyc.verdict == "RED" and "a dependency cycle: a -> b -> a" in cyc.line and not chost.built and chost.envs == {},
        cyc.line)


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
