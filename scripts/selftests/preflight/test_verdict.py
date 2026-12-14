#!/usr/bin/env python3
"""The preflight command's verdict on planted hosts: a declared class that fails is RED and named, all
passing is GREEN, an empty declaration and a declared class that ran no case fail loudly, a failed build is RED, and the host
environment is the gate's own, so a WISEOWL_COBOL_UPDATE_* switch in the caller's environment can never make it GREEN. The
hosts are planted runners that write a trx, so no dotnet runs. A change the Conformance target reads also runs its classes outside the
two suite theories, read from the listing after the build. A run whose failed cases the gate's table leaves unjudged is
NOT RUN, never RED or GREEN."""
import os
import sys
from pathlib import Path

import selftest_cases
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

pf = selftest_cases.subject(__file__)   # scripts/preflight.py
from test_population import COLLECTIONS_DIFFER, failed_texts, synthetic_trx  # noqa: E402

DECLARED = {"Unit": ("N.SnapshotTests", "N.PinTests")}


def _write(trx, cases, messages=None):
    """A trx of `cases` (name -> outcome) by the one fixture writer (`test_population.synthetic_trx`), each failed case
    named in `messages` with that error message."""
    synthetic_trx(trx, [(n, [o]) for n, o in cases.items()], messages=messages)


def _runner(cases, rc=0, seen=None, messages=None):
    """A host that ran `cases` (display name -> outcome), exits `rc` and records the environment it was handed; each
    failed case `messages` names fails with that error message."""
    def run(asm, env, results):
        if seen is not None:
            seen.append(env)
        _write(results / f"preflight-{asm}.trx", cases, messages)
        return rc
    return run


def _go(declared, runner, build=lambda: True, after_build=None, said=None):
    return pf.preflight(declared, scratch_dir("preflight-"), runner, build, after_build,
                        said.append if said is not None else lambda line: None)


def case_00_a_failing_declared_class_is_red_and_named(expect):
    rc, line = _go(DECLARED, _runner({"N.SnapshotTests.A(x)": "Failed", "N.PinTests.B": "Passed"}, rc=1))
    expect("RED, exit 1", rc == 1 and line.startswith("=== PREFLIGHT: RED"), line)
    expect("it names the red class once and not the green one", "red: N.SnapshotTests -" in line and "N.PinTests" not in line, line)


def case_01_all_declared_classes_passing_is_green(expect):
    rc, line = _go(DECLARED, _runner({"N.SnapshotTests.A": "Passed", "N.PinTests.B": "Passed"}))
    expect("GREEN, exit 0", rc == 0 and line.startswith("=== PREFLIGHT: GREEN"), line)


def case_02_an_empty_declaration_fails_loudly(expect):
    rc, line = _go({}, _runner({}))
    expect("NOT RUN, exit 2, never GREEN", rc == 2 and "NOT RUN" in line and "GREEN" not in line, line)


def case_03_stale_declaration_missing_trx_and_red_host_are_red(expect):
    rc, line = _go(DECLARED, _runner({"N.SnapshotTests.A": "Passed"}))
    expect("a class that ran no case is RED naming it", rc == 1 and "N.PinTests" in line and "ran no case" in line, line)
    rc, line = _go(DECLARED, lambda asm, env, results: 1)
    expect("a host that wrote no trx is RED (declared classes ran no case)", rc == 1 and "ran no case" in line, line)
    rc, line = _go(DECLARED, _runner({"N.SnapshotTests.A": "Passed", "N.PinTests.B": "Passed"}, rc=1))
    expect("a host red with every case passed is RED", rc == 1 and "no red case" in line, line)


def case_04_a_failed_build_is_red_and_no_host_starts(expect):
    started = []
    rc, line = _go(DECLARED, lambda asm, env, results: started.append(asm) or 0, build=lambda: False)
    expect("RED naming the build, and no host ran on stale binaries", rc == 1 and "build failed" in line and not started, line)


def case_05_an_update_switch_in_the_callers_environment_never_reaches_a_host(expect):
    switches = ("WISEOWL_COBOL_UPDATE_SNAPSHOTS", "WISEOWL_COBOL_UPDATE_LISTING_SCHEMA", "WISEOWL_COBOL_UPDATE_NIST_FILES")
    saved = {k: os.environ.get(k) for k in switches}
    try:
        for k in switches:
            os.environ[k] = "1"

        def rewriting(asm, env, results):
            """The re-recording tests: with a switch set they rewrite their file and pass; otherwise they compare and fail."""
            rewrite = any(k in env for k in switches)
            _write(results / f"preflight-{asm}.trx", {"N.SnapshotTests.A": "Passed" if rewrite else "Failed",
                                                      "N.PinTests.B": "Passed"})
            return 0 if rewrite else 1

        seen = []
        rc, line = _go(DECLARED, rewriting)
        expect("with every switch set in the caller's environment the verdict is still RED", rc == 1, line)
        _go(DECLARED, _runner({"N.SnapshotTests.A": "Passed", "N.PinTests.B": "Passed"}, seen=seen))
        expect("the host environment holds no WISEOWL_COBOL_UPDATE_* variable", seen and not any(
            k.upper().startswith("WISEOWL_COBOL_UPDATE_") for k in seen[0]), str(sorted(seen[0])) if seen else "no host ran")
    finally:
        for k, v in saved.items():
            if v is None:
                os.environ.pop(k, None)
            else:
                os.environ[k] = v


def case_06_the_declaration_is_the_targets_files_and_the_retry_file_names_whole_classes(expect):
    import buildgraph
    declared = buildgraph.load_targets().preflight()
    expect("the real targets file declares classes through buildgraph", bool(declared) and all(declared.values()))
    path = pf.retry_file(scratch_dir("preflight-"), "Unit", ("N.A", "N.B"))
    expect.equal("each class is a line of the gate's retry file", path.read_text(encoding="utf-8"), "N.A.···\nN.B.···\n")



def case_07_the_drift_stage_is_every_drift_class_of_every_target_by_rule(expect):
    """DESIGN-landing-pipeline.md section 5.1: the drift stage is every listed class whose name (less a partition suffix) ends DriftTests or
    RatchetTests, in every test target, and the classes the targets file adds; an unmeasured class runs (the rule reads
    the listing, never the weights); the excluded build-spawning class is left by name with why; the compile-through
    classes join only when the change reaches them; a listing that fails raises, never a smaller stage."""
    graph = pf.buildgraph.load_targets()
    excluded = next(iter(pf.buildgraph.DRIFT_STAGE_EXCLUDED))
    added = graph.drift_extra[0][0]
    listings = {a: [] for a in graph.by_assembly()}
    listings["Unit"] = ["W.Unit.RatchetTests.A", "W.Unit.NewDriftTests.Fresh", "W.Unit.SlotDriftTests_P1.B",
                        "W.Unit.PlainTests.C", f"{added}.D"]
    listings["RepoDrift"] = [f"{excluded}.E", "W.Repo.ShapeDriftTests.F(x: 1)"]
    listings[pf.COMPILE_ASSEMBLY] = ["C.ExternalRepositoryResolutionTests.G", "C.ArchOracleDriftTests.H"]
    said = []
    stage = pf.stage_lister(said.append, graph, compiler=False, listing=lambda a: listings[a])()
    expect.equal("the stage, by rule", stage,
                 {"Conformance": ("C.ArchOracleDriftTests",), "RepoDrift": ("W.Repo.ShapeDriftTests",),
                  "Unit": tuple(sorted(("W.Unit.NewDriftTests", "W.Unit.RatchetTests", "W.Unit.SlotDriftTests_P1", added)))})
    expect("the excluded class is left with its reason and said",
           any(pf.buildgraph.DRIFT_STAGE_EXCLUDED[excluded] in s and "drift stage" in s for s in said), said)
    both = pf.stage_lister(lambda s: None, graph, compiler=True, listing=lambda a: listings[a])()
    expect.equal("a change that reaches the compiler adds the compile-through classes, once each",
                 both["Conformance"], ("C.ArchOracleDriftTests", "C.ExternalRepositoryResolutionTests"))

    def broken(a):
        raise pf.PopulationError(f"{a}: `--list-tests` failed")
    try:
        pf.stage_lister(lambda s: None, graph, compiler=False, listing=broken)()
        expect("an assembly that cannot be listed raises: RED, never a smaller stage", False)
    except pf.PopulationError:
        expect("an assembly that cannot be listed raises: RED, never a smaller stage", True)


def case_08_the_listed_classes_join_the_declared_ones_once(expect):
    got = pf.merged(DECLARED, {"Unit": ("N.PinTests", "N.RatchetDriftTests"), "RepoDrift": ("R.ShapeDriftTests",)})
    expect("a declared class is not doubled and a new assembly joins",
           got == {"Unit": ("N.PinTests", "N.RatchetDriftTests", "N.SnapshotTests"), "RepoDrift": ("R.ShapeDriftTests",)}, got)


def case_09_a_reaching_path_is_any_conformance_input_but_a_case_file(expect):
    """The trigger is the Conformance target's inputs less the program differential's `case`
    class, never a hand list: the compiler, the runtime and the harness trigger; a suite case's own file, a script the
    target does not read and a note do not."""
    import buildgraph
    target = buildgraph.load_targets().by_assembly()[pf.COMPILE_ASSEMBLY]
    paths = ["src/WiseOwl.Cobol.Lowering/Tree/X.cs", "src/WiseOwl.Cobol.Frontend/Y.cs", "src/WiseOwl.Cobol.Runtime/Z.cs",
             "tests/WiseOwl.Cobol.Tests.Conformance/T.cs", "conformance-suite/cases/2023/pb1/prog.cob",
             "scripts/preflight.py", "kb/Work/PB6936.md"]
    expect.equal("the target's inputs less a suite case's own file", pf.reaching_paths(paths, target),
                 ["src/WiseOwl.Cobol.Lowering/Tree/X.cs", "src/WiseOwl.Cobol.Frontend/Y.cs", "src/WiseOwl.Cobol.Runtime/Z.cs",
                  "tests/WiseOwl.Cobol.Tests.Conformance/T.cs"])


def case_10_the_compile_through_classes_are_the_listing_less_the_suite_theories(expect):
    c = "WiseOwl.Cobol.Tests.Conformance."
    listed = [c + 'ConformanceSuiteTests_P0.SuiteTest_IsNoWorseThanItsVerdictAllows(edition: "2023", id: "a")',
              c + 'ConformanceSuiteTests_P31.WiseOwlRefusal_RefusesTheSourceWithItsDiagnostic(id: "b", edition: "85")',
              c + 'ConformanceSuiteTests_P1.SuiteTest_IsNoWorseThanItsVerdictAllows(edition: "2023", id: "' + "x" * 20 + "···",
              c + "ExternalRepositoryResolutionTests.AnEntryNamingAClassNoEntryPublishes_IsRepo11",
              c + 'NistDifferentialTests_P0.NistProgram_MatchesGolden(program: "NC101A")',
              c + 'VersionMatrixTests_P3.Row(id: "' + "y" * 30 + "···",
              c + "ConformanceSuiteTests.Partitions_AreTheFloor",
              c + "BothRunnersVerdictDriftTests_P0.EveryTest_GetsTheSameVerdictFromBothRunners",
              c + "BothRunnersVerdictDriftTests_P7.EveryTest_GetsTheSameVerdictFromBothRunners",
              c + "ConformanceSuiteRunnerDriftTests.BothRunners_RunExactlyTheSameTests"]
    run, left = pf.compile_through(listed)
    expect.equal("every class but the suite's partitions and the suite judgement's, a truncated row's class too", run,
                 (c + "ConformanceSuiteRunnerDriftTests", c + "ConformanceSuiteTests", c + "ExternalRepositoryResolutionTests",
                  c + "NistDifferentialTests_P0", c + "VersionMatrixTests_P3"))
    expect("the suite judgement's partitions are left once, by name and why",
           len(left) == 1 and left[0].startswith("BothRunnersVerdictDriftTests (") and "JudgedSuite" in left[0], left)
    try:
        pf.compile_through(listed + [c + "ConformanceSuiteTests_P0.AnotherFact"])
        expect("a partition class with another case fails loudly", False, "no error")
    except pf.PopulationError as e:
        expect("a partition class with another case fails loudly, naming it", "ConformanceSuiteTests_P0" in str(e), str(e))
    try:
        pf.compile_through(listed[:3])
        expect("a listing of only the suite theories fails loudly", False, "no error")
    except pf.PopulationError as e:
        expect("a listing of only the suite theories fails loudly", "names no class" in str(e), str(e))


def case_11_the_listed_classes_run_after_the_build_and_a_red_one_is_named(expect):
    """The proof in miniature: the compile-through class REPO-11's case lives in runs beside the declared
    ones and its red is named; a failed listing is RED; a failed build lists nothing."""
    repo11 = "C.ExternalRepositoryResolutionTests"
    declared = {"Unit": ("N.SnapshotTests",), "Conformance": ("C.ArchOracleDriftTests",)}
    handed = {}

    def runner(asm, env, results):
        handed[asm] = open(env["WISEOWL_COBOL_GATE_ONLY"], encoding="utf-8").read()
        cases = {"N.SnapshotTests.A": "Passed"} if asm == "Unit" else {
            "C.ArchOracleDriftTests.A": "Passed", repo11 + ".AnEntryNamingAClassNoEntryPublishes_IsRepo11": "Failed"}
        _write(results / f"preflight-{asm}.trx", cases)
        return 0 if asm == "Unit" else 1

    said = []
    rc, line = _go(declared, runner, after_build=lambda: {"Conformance": ("C.ArchOracleDriftTests", repo11)}, said=said)
    expect("RED naming the compile-through class", rc == 1 and f"red: {repo11} -" in line, line)
    expect.equal("the Conformance host is handed the declared class and the listed one, once each",
                 handed.get("Conformance", "").splitlines(), ["C.ArchOracleDriftTests.···", f"{repo11}.···"])
    expect("the listing and each host's wall time are said",
           any("compile-through" in s and "Conformance 2" in s for s in said)
           and any(s.startswith("preflight: Conformance: 2 class(es), host ") for s in said), said)

    def broken():
        raise pf.PopulationError("`--list-tests` failed")
    rc, line = _go(declared, _runner({}), after_build=broken)
    expect("a listing that fails is RED, never GREEN", rc == 1 and "could not be listed" in line, line)
    listed = []
    rc, line = _go(declared, _runner({}), build=lambda: False, after_build=lambda: listed.append(1) or {})
    expect("a failed build lists nothing", rc == 1 and not listed, line)


def case_12_a_run_whose_failures_are_all_unjudged_is_not_run_and_names_them(expect):
    """DESIGN-landing-pipeline.md section 3.1, the gate's table: the recorded preflight host's four failures (its trx
    and log, scripts/testdata/gate/) are the host's, the starved-child signature explaining each, so the run is NOT RUN
    [host-exhausted] with the gate's words, exit 2, never RED; with the host 58 % busy they are UNOBSERVED, NOT RUN
    [unobserved]; beside a FAILED case the run is RED on it alone, the others named apart."""
    recorded = Path(__file__).resolve().parents[2] / "testdata" / "gate" / "000002-20261213T180817Z"
    declared = {"RepoDrift": ("WiseOwl.Cobol.Tests.RepoDrift.ArchReviewFleetDriftTests",
                              "WiseOwl.Cobol.Tests.RepoDrift.TrackedTreeScopeDriftTests")}
    failed = sorted(failed_texts([recorded / "preflight-RepoDrift.trx"]))

    def host(edit):
        """The recorded host: its trx and log written as recorded, each through `edit`, and its exit code, 1."""
        def run(asm, env, results):
            for suffix in (".trx", ".log"):
                text = (recorded / f"preflight-RepoDrift{suffix}").read_text(encoding="utf-8")
                (results / f"preflight-{asm}{suffix}").write_text(edit(text), encoding="utf-8", newline="\n")
            return 1
        return run

    rc, line = _go(declared, host(lambda t: t))
    expect("the recorded run: NOT RUN [host-exhausted], exit 2, naming the processor time and the four, and to run it again",
           rc == 2 and line.startswith("=== PREFLIGHT: NOT RUN [host-exhausted] - HOST EXHAUSTED (processor time exhausted): "
                                       "4 case(s) UNJUDGED (WiseOwl.Cobol.Tests.RepoDrift.") and "run it again" in line
           and "RED" not in line, line)
    rc, line = _go(declared, host(lambda t: t.replace("100 % busy", "58 % busy")))
    expect("at 58 % busy: NOT RUN [unobserved], exit 2, in the gate's words",
           rc == 2 and line.startswith("=== PREFLIGHT: NOT RUN [unobserved] - UNOBSERVED: 4 case(s) the harness could not "
                                       "observe (RepoDrift: ") and "never passed and no test red" in line, line)
    message = "<Message>WiseOwl.Cobol.Tests.Shared.HarnessNonObservationException"
    rc, line = _go(declared, host(lambda t: t.replace("100 % busy", "58 % busy").replace(
        message, "<Message>Assert.Equal() Failure: Values differ", 1)))
    expect("a FAILED case beside the others: RED on it alone, exit 1, the three UNOBSERVED named apart",
           rc == 1 and line.startswith("=== PREFLIGHT: RED - 1 of 2 class(es) red: ") and "UNOBSERVED: 3 case(s)" in line,
           line)


def case_13_a_red_run_names_each_red_case_and_each_caseless_red_before_its_verdict(expect):
    """The READY stamp's reading of a red preflight (scripts/orchestrator/ready.py): each FAILED case is said in the
    probe's spelling of a check, each red no case accounts for (a class that ran no case, a host red with every case
    passed) is said as caseless, and a green run says neither."""
    import probe
    said = []
    rc, _ = _go(DECLARED, _runner({"N.SnapshotTests.A(x: 1)": "Failed", "N.PinTests.B": "Passed"}, rc=1), said=said)
    expect.equal("a failed case: one red case line in the probe's spelling, no caseless line",
                 (rc, [s for s in said if s.startswith((pf.RED_CASE, pf.RED_CASELESS))]),
                 (1, [pf.RED_CASE + probe.check_of("Unit", "N.SnapshotTests.A(x: 1)")]))
    said = []
    rc, _ = _go(DECLARED, _runner({"N.SnapshotTests.A": "Passed"}), said=said)
    expect("a class that ran no case: a caseless line naming it, no red case line",
           rc == 1 and not any(s.startswith(pf.RED_CASE) for s in said)
           and any(s.startswith(pf.RED_CASELESS) and "N.PinTests" in s for s in said), said)
    said = []
    rc, _ = _go(DECLARED, _runner({"N.SnapshotTests.A": "Passed", "N.PinTests.B": "Passed"}, rc=1), said=said)
    expect("a host red with every case passed: a caseless line, no red case line",
           rc == 1 and not any(s.startswith(pf.RED_CASE) for s in said)
           and any(s.startswith(pf.RED_CASELESS) and "no red case" in s for s in said), said)
    said = []
    rc, _ = _go(DECLARED, _runner({"N.SnapshotTests.A": "Passed", "N.PinTests.B": "Passed"}), said=said)
    expect("a green run: neither line", rc == 0 and not any(s.startswith(("preflight: red")) for s in said), said)


def case_14_a_red_line_says_what_was_observed(expect):
    """The gate's words (`gate_legs.observed`): a failed case's own named cause first; the meaning of a declared
    class's red only when no message names one and every failed case is of a declared class; a listed class's red whose
    message names none says so."""
    cause = "System.InvalidOperationException : the runtime image is 0 bytes"
    rc, line = _go(DECLARED, _runner({"N.SnapshotTests.A": "Failed", "N.PinTests.B": "Passed"}, rc=1,
                                     messages={"N.SnapshotTests.A": cause + "\n   at N.SnapshotTests.A()"}))
    expect("RED, carrying the failed case's own cause and not the meaning of the class's red",
           rc == 1 and f" - observed: N.SnapshotTests.A: {cause} (logs in " in line and "stale" not in line, line)
    rc, line = _go(DECLARED, _runner({"N.SnapshotTests.A": "Failed", "N.PinTests.B": "Passed"}, rc=1,
                                     messages={"N.SnapshotTests.A": "Assert.Equal() Failure: Strings differ"}))
    expect("a declared class's red whose message names no cause: what such a red means, said as the declaration's",
           rc == 1 and " - observed: a derived or pinned file is stale, what a red of a class scripts/build_targets.json "
           "declares means; no failed case's message names its cause (logs in " in line, line)
    rc, line = _go(DECLARED, _runner({"N.SnapshotTests.A": "Passed", "N.PinTests.B": "Passed",
                                      "N.ShapeDriftTests.C": "Failed"}, rc=1),
                   after_build=lambda: {"Unit": ("N.ShapeDriftTests",)})
    expect("a listed class's red whose message names no cause says so, never the declared classes' meaning",
           rc == 1 and " - observed: no failed case's message names its cause (logs in " in line and "stale" not in line,
           line)


def case_15_an_assertion_that_compared_two_lists_says_what_they_were(expect):
    """DESIGN-test-build-ci.md section 3.14.15: an assertion's message names its cause under its header, in what it
    compared. The replay: a drift test compared a list of files with the tree, and xunit's message
    (`test_population.COLLECTIONS_DIFFER`, written through the one fixture writer) says in its header only that the
    collections differ; the file the actual list holds that the expected does not is on the lines under it."""
    rc, line = _go(DECLARED, _runner({"N.SnapshotTests.A": "Failed", "N.PinTests.B": "Passed"}, rc=1,
                                     messages={"N.SnapshotTests.A": COLLECTIONS_DIFFER}))
    expect("RED, the line carrying the assertion's header and the first file the actual list holds that the expected does "
           "not", rc == 1 and "Collections differ" in line and "AssemblyPackager.cs" in line, line)
    expect("the observation is that cause, header then expected then actual in one line, and neither the words of a "
           "message that names none nor the meaning of the declared class's red",
           ' - observed: N.SnapshotTests.A: Assert.Equal() Failure: Collections differ | Expected: string[] '
           '["IlDisassembler.cs", ' in line and ' | Actual: OrderedIterator<string, string> ["AssemblyPackager.cs", '
           in line and "no failed case's message names its cause" not in line and "is stale" not in line, line)


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
