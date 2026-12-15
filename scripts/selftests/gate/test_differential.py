#!/usr/bin/env python3
"""The program differential inside the gate (scripts/gate_differential.py; DESIGN-test-build-ci.md section
3.14.13): over a planted suite, which Conformance cases a gate carries as byte-identical to a passed case and which it runs,
each arm one input that changes (a program, an expected output, the harness, the runtime, the compiler alone, a path no
carried case reads, the suite's adapter), one case that is new, a store that is empty, one capture that fails, and a red
that keeps its case running at its key; the sampling's KEY DEFECT and the plan after a red. Each arm can fail: its
expectation names the cases that run."""
import json
import shutil
import sys
from pathlib import Path

import selftest_cases
from gate_fake_host import FakeHost
from scratch_repo import isolate, scratch_dir
from standard_streams import ensure_utf8

gate_mod = selftest_cases.subject(__file__)   # scripts/gate.py
Gate = gate_mod.Gate
import buildgraph  # noqa: E402
import gate_differential  # noqa: E402
from pipeline import impact, keys  # noqa: E402
from gate_host import ONLY_CASES  # noqa: E402

NAMES = FakeHost.DIFFERENTIAL_POPULATION
HAND = "N.Conf.Hand"
ABSENT = "<repo>/tests/WiseOwl.Cobol.Tests.Conformance/bin/Debug/net11.0/T1LIB.cpy"


def _world():
    """The planted suite: four accept tests t1..t4 and the refusal r5, their files, the harness, runtime and compiler paths."""
    manifest = {"generator": "conformance-suite/harness/generate.py",
                "editions": {"2023": [{"id": f"t{i}", "clause": "c", "source": f"cases/c/t{i}.cob", "source-format": "fixed",
                                        "rules": [], "files": [], "requires": [], "words": [], "expect": "accept",
                                        "implementor-defined": [], "expected-output": {"": f"cases/c/t{i}.out"},
                                        "tree": "cases", "portable": True, "in-suite": True, "options": {}}
                                       for i in range(1, 7)]},
                "diagnostics": {"r5": {"source": "cases/c/r5.cob", "source-format": "fixed", "files": [], "options": {},
                                       "refuse-at": ["2023"], "expect": "COBOL0001"}}}
    blobs = {f"conformance-suite/cases/c/{n}": f"{i:040x}" for i, n in enumerate(
        [*(f"t{i}.{e}" for i in range(1, 7) for e in ("cob", "out")), "r5.cob"], start=1)}
    blobs.update({"src/WiseOwl.Cobol.Runtime/Move.cs": "a" * 40, "src/WiseOwl.Cobol.Compiler/Emit.cs": "b" * 40,
                  "tests/WiseOwl.Cobol.Tests.Conformance/ConformanceSuiteRunner.cs": "c" * 40,
                  "scripts/gate_differential.py": "5" * 40,
                  # two `uncarried` paths (no carried case reads them) and one of the suite's own
                  # `everything` paths, the adapter a carried theory's verdict reads (ConformanceSuite.LoadCompiler)
                  "conformance-suite/harness/run.py": "1" * 40, "tests/nist/NC101A.CBL": "2" * 40,
                  "conformance-suite/adapters/wiseowl.json": "0" * 40})
    oracle = {f"suite/2023/t{i}": (f"cs{i}", f"dg{i}", f"pg{i}") for i in range(1, 7)}
    oracle["suite/2023/t1"] = ("cs1", "dg1", "pg1", ABSENT)   # its compile probed the working directory and found nothing
    oracle["refusal/r5@2023"] = ("-", "dg5", "-")
    return manifest, blobs, oracle


def case_00_the_differential_carries_exactly_the_unchanged_cases(expect):
    isolate()
    d = scratch_dir("gate-differential-selftest-")
    sink: list[str] = []
    n = [0]

    def gate(plant=frozenset(), change=None, new_case=False, tools="dotnet-sdk 10.0.403, python 3.15.2"):
        """One gate in the worktree `d` at a tree of its own (so Conformance is never up to date at its key), its suite
        planted, `change` editing the planted world first."""
        n[0] += 1
        tree = f"tree-{n[0]}"
        host = FakeHost(d, d / "gate.lock", plant={"differential", *plant}, trees=[tree], tools=tools,
                        keys={tree: {"Unit": "u", "RepoDrift": "r", "Characterization": "c"}})
        host.suite_manifest, host.blobs, host.oracle = _world()
        if new_case:
            host.POPULATION["Conformance"] = [*host.POPULATION["Conformance"],
                                             NAMES[0].replace("_P1.", "_P5.").replace('"t1"', '"t6"')]
        if change:
            change(host)
        sink.clear()
        out = Gate(host, d / "runs", say=sink.append).run()
        only = host.envs.get("Conformance", {}).get(ONLY_CASES)
        ran = Path(only).read_text(encoding="utf-8").splitlines() if only else (
            list(host.POPULATION["Conformance"]) if "Conformance" in host.envs else [])
        return out, host, sorted(ran)

    def t(i):   # the display name of accept test t<i>
        return next(x for x in NAMES if f'"t{i}"' in x) if i <= 4 else None

    first, h1, ran1 = gate()
    expect("with no observation at any case's key the whole Conformance population runs after its capture, and each "
           "of the five carried-family cases the host ran is recorded PASS at its key in the one store",
           first.verdict == "GREEN" and ran1 == sorted(h1.POPULATION["Conformance"]) and h1.captures == 1
           and first.differential.get("stands") is False and first.differential.get("carried") == 0
           and "Conformance" in first.recorded and first.differential.get("recorded") == 5
           and any("5 passed and 0 red case(s) recorded" in line for line in sink),
           f"{first.line} | {first.differential}")

    second, h2, ran2 = gate()
    expect("at the same harness key, with every program, diagnostic, entry and file unchanged, the five are CARRIED: only "
           "the case of no carried family runs, the population is EXACT, the pass is recorded and the line says so",
           second.verdict == "GREEN" and ran2 == [HAND] and second.differential.get("carried") == 5
           and second.populations["Conformance"].exact and second.populations["Conformance"].carried == 5
           and "Conformance" in second.recorded and "5 carried as byte-identical" in second.line
           and h2.growth == [] and h2.compiled == [], f"{second.line} | {ran2} | compiled {h2.compiled}")
    expect("each gate keeps what its differential carried and what it could carry (kb/Work PB6938): the first, with no pass "
           "at its key, carried 0 of 5; the second carried all 5, the population of the carried families",
           [c[2:] for c in (*h1.carried, *h2.carried)] == [(False, 0, 5), (True, 5, 5)]
           and h1.carried[0][1] == first.differential["harness"], f"{h1.carried} {h2.carried}")

    def program(host):   # a compiler change, after which it emits other bytes for t1
        host.blobs["src/WiseOwl.Cobol.Compiler/Emit.cs"] = "d" * 40
        host.oracle["suite/2023/t1"] = ("cs1", "dg1", "pg1-changed", ABSENT)
    changed, h3, ran3 = gate(change=program)
    expect("a changed PROGRAM is selected: after a compiler change every compile is made again (a new compiler key), and t1, "
           "whose program digest differs, runs, with the case of no family",
           changed.verdict == "GREEN" and ran3 == sorted([t(1), HAND]) and len(h3.compiled) == 5, f"{changed.line} | {ran3}")

    def expected_output(host):
        host.blobs["conformance-suite/cases/c/t2.out"] = "e" * 40
    out_changed, h4, ran4 = gate(change=expected_output)
    expect("a changed EXPECTED OUTPUT is selected: t2, whose named file's blob differs, runs, and only its compile is made "
           "again (the others are the capture store's at the same compiler key)",
           out_changed.verdict == "GREEN" and ran4 == sorted([t(2), HAND]) and h4.compiled == ["suite/2023/t2"],
           f"{out_changed.line} | {ran4} | compiled {h4.compiled}")

    def diagnostics(host):   # another compiler change, after which it reports r5 otherwise
        host.blobs["src/WiseOwl.Cobol.Compiler/Emit.cs"] = "7" * 40
        host.oracle["refusal/r5@2023"] = ("-", "dg5-changed", "-")
    diag_changed, _, ran5 = gate(change=diagnostics)
    expect("a changed DIAGNOSTIC STREAM is selected: the refusal r5 runs",
           diag_changed.verdict == "GREEN" and ran5 == sorted([NAMES[4], HAND]), f"{diag_changed.line} | {ran5}")

    new, _, ran6 = gate(new_case=True)
    expect("a NEW case runs: t6, listed for the first time, has no pass at its digest",
           new.verdict == "GREEN" and len(ran6) == 2 and HAND in ran6 and any('"t6"' in r for r in ran6), f"{ran6}")

    def compiler_only(host):   # a compiler source changes and every program it emits is byte-identical
        host.blobs["src/WiseOwl.Cobol.Compiler/Emit.cs"] = "f" * 40
    compiler, _, ran7 = gate(change=compiler_only)
    expect("a compiler change whose programs and diagnostics are byte-identical carries them all: the compiler is of the "
           "`program` class, out of the harness key",
           compiler.verdict == "GREEN" and ran7 == [HAND] and compiler.differential.get("carried") == 5, f"{ran7}")

    def uncarried(host):   # the compiler-neutral runner and a NIST program change, nothing else
        host.blobs["conformance-suite/harness/run.py"] = "c" * 40
        host.blobs["tests/nist/NC101A.CBL"] = "d" * 40
    unread, hun, ran_un = gate(change=uncarried)
    expect("a change of only `uncarried` paths (run.py, the NIST corpus) keeps the harness key: the five are carried and "
           "only the case of no carried family runs (kb/Work PB6938)",
           unread.verdict == "GREEN" and ran_un == [HAND] and unread.differential.get("carried") == 5
           and unread.differential.get("harness") == second.differential.get("harness"), f"{ran_un} {unread.differential}")

    def adapter(host):   # the suite's adapter, which a carried theory reads, changes
        host.blobs["conformance-suite/adapters/wiseowl.json"] = "e" * 40
    adapted, had, ran_ad = gate(change=adapter)
    expect("a change of the suite's ADAPTER (still `everything` under conformance-suite/) runs everything: a new harness key",
           adapted.verdict == "GREEN" and ran_ad == sorted(had.POPULATION["Conformance"])
           and adapted.differential.get("stands") is False, f"{ran_ad} {adapted.differential}")

    def entry(host):   # t3's manifest entry gains a WiseOwl option; its files are unchanged
        host.suite_manifest["editions"]["2023"][2]["options"] = {"flag": "on"}
    entried, he, ran_e = gate(change=entry)
    expect("a changed manifest ENTRY is selected: t3, whose entry alone changed, runs, and only its compile is made again",
           entried.verdict == "GREEN" and ran_e == sorted([t(3), HAND]) and he.compiled == ["suite/2023/t3"], f"{ran_e} {he.compiled}")

    def ambient(host):   # the compiler now reads the environment for t4 (a >>DEFINE ... AS PARAMETER)
        host.blobs["src/WiseOwl.Cobol.Compiler/Emit.cs"] = "4" * 40
        host.oracle["suite/2023/t4"] = ("cs4", "dg4", gate_differential.AMBIENT)
    ambiented, _, ran_a = gate(change=ambient)
    expect("a compile that read an AMBIENT input is never carried: t4 runs, its reason named (kb/Work PB4333 F1)",
           ambiented.verdict == "GREEN" and ran_a == sorted([t(4), HAND])
           and any("an ambient input" in r for r in ambiented.differential.get("ran", {})), f"{ran_a} {ambiented.differential}")

    def stray_library(host):   # a library text now sits where t1's compile probed the working directory and found none
        host.present = {ABSENT}
    strayed, hs, ran_s = gate(change=stray_library)
    expect("a path the compile probed and did not find that now EXISTS is selected: t1 runs (kb/Work PB4333 F2), though "
           "its capture row is reused unchanged",
           strayed.verdict == "GREEN" and ran_s == sorted([t(1), HAND]) and "suite/2023/t1" not in hs.compiled,
           f"{ran_s} {hs.compiled}")

    def generator(host):   # the suite manifest's non-case content changes
        host.suite_manifest["generator"] = "conformance-suite/harness/generate2.py"
    generated, hg, ran_g = gate(change=generator)
    expect("a change of the manifest's NON-CASE content runs everything: a new harness key",
           generated.verdict == "GREEN" and ran_g == sorted(hg.POPULATION["Conformance"]), f"{ran_g}")

    def own(host):   # the differential's own code changes
        host.blobs["scripts/gate_differential.py"] = "3" * 40
    owned, ho, ran_o = gate(change=own)
    expect("a change of the differential's OWN inputs runs everything: a new harness key",
           owned.verdict == "GREEN" and ran_o == sorted(ho.POPULATION["Conformance"]), f"{ran_o}")

    retooled, hrt, ran_t = gate(tools="dotnet-sdk 10.0.500, python 3.15.2")
    expect("another TOOLCHAIN (a facet) runs everything: a new harness key",
           retooled.verdict == "GREEN" and ran_t == sorted(hrt.POPULATION["Conformance"]), f"{ran_t}")

    def runtime_update(host):   # a .NET runtime patch is installed: every program now rolls forward to it
        host.run_facts_text = "runtimes Microsoft.NETCore.App 10.0.5"
    updated, hu, ran_u = gate(change=runtime_update)
    expect("another installed .NET RUNTIME runs everything: the run's facts are in the harness key (kb/Work PB4333 F3)",
           updated.verdict == "GREEN" and ran_u == sorted(hu.POPULATION["Conformance"]), f"{ran_u}")

    def harness(host):
        host.blobs["tests/WiseOwl.Cobol.Tests.Conformance/ConformanceSuiteRunner.cs"] = "9" * 40
    harnessed, hh, ran8 = gate(change=harness)
    expect("a HARNESS change runs everything: a new harness key, where no pass stands",
           harnessed.verdict == "GREEN" and ran8 == sorted(hh.POPULATION["Conformance"])
           and harnessed.differential.get("stands") is False, f"{ran8} {harnessed.differential}")

    def runtime(host):
        host.blobs["src/WiseOwl.Cobol.Runtime/Move.cs"] = "8" * 40
    runtimed, hr, ran9 = gate(change=runtime)
    expect("a RUNTIME change runs everything: the runtime is of the `everything` class, in the harness key",
           runtimed.verdict == "GREEN" and ran9 == sorted(hr.POPULATION["Conformance"]), f"{ran9}")

    shutil.rmtree(d / "store")
    missing, hm, ran10 = gate()
    expect("an EMPTY store runs everything, compiling every case again, and the gate records each case it ran",
           missing.verdict == "GREEN" and ran10 == sorted(hm.POPULATION["Conformance"]) and len(hm.compiled) == 5
           and missing.differential.get("recorded") == 5, f"{ran10} {missing.differential}")

    def compiler_again(host):   # a compiler change: every compile must be made again, and the capture fails
        host.blobs["src/WiseOwl.Cobol.Compiler/Emit.cs"] = "6" * 40
    failed, hf, ran11 = gate(plant={"capture-fails"}, change=compiler_again)
    expect("a capture that FAILS carries nothing: everything runs, the verdict is the hosts' (GREEN), and nothing is recorded "
           "at the harness key from it",
           failed.verdict == "GREEN" and ran11 == sorted(hf.POPULATION["Conformance"]) and not failed.differential
           and any("the capture failed" in line for line in sink), f"{ran11} {failed.differential}")

    red, hred, ran12 = gate(plant={"red"}, change=program)
    expect("a carried selection hides no red: the changed case that runs and fails makes the gate RED, records no pass "
           "of its target, and records the red case RED at its key (its other cases PASS)",
           red.verdict == "RED" and t(1) in ran12 and "Conformance" not in red.recorded
           and any(" red case(s) recorded" in line and " 0 red " not in line for line in sink), red.line)
    rerun, _, ran13 = gate(change=program)
    expect("THE CARRY RULE: at the key where it was RED the case runs again though the same key once passed, until a "
           "kb/Work defect names the red; the cases that passed there carry",
           rerun.verdict == "GREEN" and t(1) in ran13 and rerun.differential.get("carried", 0) >= 1, f"{ran13}")


def case_01_the_classification_refuses_an_unclassified_input(expect):
    """THE DRIFT RULE: the targets file with one declared input of Conformance left out of its differential
    classes is refused by the graph's one reader, so the BUILD TARGETS audit is RED."""
    isolate()
    d = scratch_dir("gate-differential-graph-")
    data = json.loads(buildgraph.TARGETS_FILE.read_text(encoding="utf-8"))
    del data["targets"]["conformance"]["differential"]["classes"]["tests/differential/"]
    (d / "unclassified.json").write_text(json.dumps(data), encoding="utf-8", newline="\n")
    data = json.loads(buildgraph.TARGETS_FILE.read_text(encoding="utf-8"))
    data["targets"]["conformance"]["differential"]["classes"]["docs/nowhere/"] = ["case", "a path no input holds"]
    (d / "stray.json").write_text(json.dumps(data), encoding="utf-8", newline="\n")
    # code compiled into the host and a build input are never `uncarried`
    for name, pattern in (("project", "tests/WiseOwl.Cobol.Tests.Conformance/"), ("shared", "tests/_shared/"),
                          ("runtime", "src/WiseOwl.Cobol.Runtime/")):
        data = json.loads(buildgraph.TARGETS_FILE.read_text(encoding="utf-8"))
        data["targets"]["conformance"]["differential"]["classes"][pattern] = ["uncarried", "planted"]
        (d / f"{name}.json").write_text(json.dumps(data), encoding="utf-8", newline="\n")
    errors = {}
    for name in ("unclassified", "stray", "project", "shared", "runtime"):
        try:
            buildgraph.load_targets(d / f"{name}.json")
        except buildgraph.GraphError as e:
            errors[name] = str(e)
    graph = buildgraph.load_targets()
    expect("a declared input with no differential class, and a class under no declared input, are each a GraphError; the "
           "real targets file classes every input of Conformance",
           "tests/differential/" in errors.get("unclassified", "") and "docs/nowhere/" in errors.get("stray", "")
           and graph.by_assembly()["Conformance"].differential is not None, str(errors))
    expect("an `uncarried` class over the test project, the shared harness or the runtime is a GraphError (kb/Work PB6938): "
           "code compiled into the host or a build input reaches every carried case",
           all("`uncarried`" in errors.get(n, "") for n in ("project", "shared", "runtime")), str(errors))


def case_02_a_case_the_rule_cannot_name_exactly_runs(expect):
    """Each case the digest cannot stand for exactly has no digest, so it can never be carried."""
    from collections import Counter
    manifest, blobs, oracle = _world()
    manifest["editions"]["2023"][1]["build"] = [{"file": "cases/c/t2.cob", "output": "T2"}]   # a multi-unit test
    del blobs["conformance-suite/cases/c/t3.out"]                                                # a named file untracked
    oracle["suite/2023/t4"] = ("!", "!", "!", "")                                                 # its compile threw
    oracle["suite/2023/t6"] = ("cs6", "dg6", gate_differential.CLOCK, "")                     # WHEN-COMPILED
    truncated = NAMES[0].replace('id: "t1")', 'id: "t1"...)')
    clock = NAMES[0].replace('"t1"', '"t6"')
    listed = Counter({NAMES[0]: 1, NAMES[1]: 1, NAMES[2]: 1, NAMES[3]: 1, NAMES[4]: 2, truncated: 1, HAND: 1, clock: 1})
    oracle = {i: (*v, "")[:4] for i, v in oracle.items()}
    got = gate_differential.case_digests(gate_differential.case_inputs(listed, manifest, blobs), oracle, lambda p: False)
    expect("only t1 has a digest: a multi-unit entry, an untracked named file, a capture that threw, a program that reads "
           "the compile clock, a name listed twice, a truncated display name and a case of no family each have none, by "
           "their reasons",
           sorted(got.by_name) == [NAMES[0]] and got.uncarriable == Counter({
               "an entry the rule does not carry (build steps, servers, a flag test)": 1,
               "a file its entry names is not tracked": 1, "no digest of its compile": 1, "listed more than once": 2,
               "its program reads the compile clock (WHEN-COMPILED)": 1,
               "not a carried family": 2}), f"{sorted(got.by_name)} {dict(got.uncarriable)}")


def case_03_the_sampling_and_the_plan_after_a_red(expect):
    """THE SAMPLING (`keys.decide` in the selection): a carried case the sampling draws runs uncarried, and when it runs
    RED where its key carries a PASS it is a KEY DEFECT, said at once and journaled (`keys.KeyDefects`). THE PLAN AFTER A
    RED (`impact.plan`): the gate after a red names the cases that failed there and what the change since moves."""
    isolate()
    d = scratch_dir("gate-differential-sampling-")
    sink: list[str] = []

    def gate(tree, plant=frozenset(), sampling=0.0, changes=None):
        host = FakeHost(d, d / "gate.lock", plant={"differential", *plant}, trees=[tree],
                        keys={tree: {"Unit": "u", "RepoDrift": "r", "Characterization": "c"}})
        host.suite_manifest, host.blobs, host.oracle = _world()
        host.sampling, host.changes = sampling, dict(changes or {})
        sink.clear()
        out = Gate(host, d / "runs", say=sink.append).run()
        only = host.envs.get("Conformance", {}).get(ONLY_CASES)
        ran = Path(only).read_text(encoding="utf-8").splitlines() if only else (
            list(host.POPULATION["Conformance"]) if "Conformance" in host.envs else [])
        return out, host, sorted(ran)

    gate("tree-1")
    unsampled, _, ran = gate("tree-2")
    expect("at a rate of 0 the sampling draws nothing: the five are carried", unsampled.differential.get("carried") == 5
           and unsampled.differential.get("sampled") == 0 and ran == [HAND], f"{ran} {unsampled.differential}")
    drawn, hd, ran = gate("tree-3", plant={"red"}, sampling=1.0)
    journal = keys.KeyDefects(hd.store()).entries()
    expect("at a rate of 1 every carried case is drawn and runs uncarried; the one that runs RED where its key carries a "
           "PASS is a KEY DEFECT: the gate is RED, says so at once and journals it for the key-defect step",
           drawn.verdict == "RED" and ran == sorted(hd.POPULATION["Conformance"]) and drawn.differential.get("sampled") == 5
           and drawn.differential.get("carried") == 0 and drawn.differential.get("key_defects") == [NAMES[0]]
           and any("KEY DEFECT" in line and NAMES[0] in line for line in sink)
           and [(e["case"], e["net"], e["observed"]) for e in journal] == [(NAMES[0], "sampling", "RED")],
           f"{drawn.line} | {drawn.differential} | {journal}")
    fix = ("src/WiseOwl.Cobol.Compiler/Emit.cs",)
    after, _, ran = gate("tree-4", changes={("tree-3", "tree-4"): fix})
    expect("THE PLAN AFTER A RED: the next gate names the previous red run, its failed case and the change's reach "
           "(the compiler, a `program` path, moves Conformance through its capture), and runs the failed case",
           after.after_red.get("failed") == [NAMES[0]] and after.after_red.get("paths") == 1
           and after.after_red.get("targets", {}).get("conformance") == impact.CAPTURE
           and after.after_red.get("uncarried") is False and NAMES[0] in ran
           and any("after the red of run" in line and "1 failed case(s)" in line for line in sink),
           f"{after.after_red} | {ran}")
    unread, _, _ = gate("tree-5")
    expect("after a GREEN gate there is no plan, and no line names one",
           unread.after_red == {} and not any("after the red of run" in line for line in sink), f"{unread.after_red}")
    gate("tree-6", plant={"red"})
    lost, _, _ = gate("tree-7")
    expect("a change between trees git does not hold leaves no plan, and the line says why",
           lost.after_red == {} and any("no plan (GitError" in line for line in sink), f"{lost.after_red}")


def case_04_no_product_variable_of_the_shell_reaches_a_test_host(expect):
    """THE RUN'S ENVIRONMENT IS THE GATE'S a product variable the operator's shell holds (a sort
    budget, a fixed clock, a collation directory) reaches neither a test host nor the capture, so no pass, whole or per
    case, stands for a run under an environment its key does not name; the gate's own channels are added after."""
    import os
    from gate_host import host_env
    from test_population import product_clear_env
    planted = {"WISEOWL_COBOL_SORT_MEMORY": "1", "WISEOWL_COBOL_COLLATION_DIR": "x", "WiseOwl_Cobol_Clock": "2026"}
    saved = {k: os.environ.get(k) for k in planted}
    os.environ.update(planted)
    try:
        env, clear = host_env(None, Path("obs.log")), product_clear_env()
    finally:
        for k, v in saved.items():
            os.environ.pop(k, None) if v is None else os.environ.__setitem__(k, v)
    expect("no product variable (any case) is in a test host's environment or the capture's; PATH and the gate's own "
           "harness log are",
           not any(k.upper() in {p.upper() for p in planted} for k in [*env, *clear]) and "PATH" in {k.upper() for k in env}
           and env.get("WISEOWL_COBOL_HARNESS_LOG") == "obs.log", sorted(k for k in env if "COBOL" in k.upper()))


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
