#!/usr/bin/env python3
"""The preflight command's verdict on planted hosts (kb/Work PB6889): a declared class that fails is RED and named, all
passing is GREEN, an empty declaration and a declared class that ran no case fail loudly, a failed build is RED, and the host
environment is the gate's own, so a WISEOWL_COBOL_UPDATE_* switch in the caller's environment can never make it GREEN. The
hosts are planted runners that write a trx, so no dotnet runs."""
import os
import sys

import selftest_cases
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

pf = selftest_cases.subject(__file__)   # scripts/preflight.py

NS = "http://microsoft.com/schemas/VisualStudio/TeamTest/2010"
DECLARED = {"Unit": ("N.SnapshotTests", "N.PinTests")}


def _write(trx, cases):
    rows = "".join(f'<UnitTest name="{n}" id="{i}"><TestMethod className="{n.rsplit(".", 1)[0]}"/></UnitTest>'
                   for i, n in enumerate(cases))
    results = "".join(f'<UnitTestResult testId="{i}" outcome="{o}"/>' for i, o in enumerate(cases.values()))
    trx.write_text(f'<?xml version="1.0"?><TestRun xmlns="{NS}"><Results>{results}</Results>'
                   f'<TestDefinitions>{rows}</TestDefinitions></TestRun>', encoding="utf-8", newline="\n")


def _runner(cases, rc=0, seen=None):
    """A host that ran `cases` (display name -> outcome), exits `rc` and records the environment it was handed."""
    def run(asm, env, results):
        if seen is not None:
            seen.append(env)
        _write(results / f"preflight-{asm}.trx", cases)
        return rc
    return run


def _go(declared, runner, build=lambda: True):
    return pf.preflight(declared, scratch_dir("preflight-"), runner, build)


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



def case_07_the_diffs_governing_classes_are_placed_capped_and_excluded_by_name(expect):
    """kb/Work PB6922: a governing class is placed in every assembly that holds its name and by each of its partitions; a
    class over the weight cap and a declared exclusion are left to the gate by name with why; a class with no weights row
    is placed from its source and runs; only a class nothing places is left, by name (review round 1, R1-1)."""
    heavy = pf.GOVERNED_CLASS_WEIGHT_S + 1
    excluded = next(iter(pf.GOVERNED_EXCLUDED))
    weights = {"Unit": {"W.Unit.RatchetDriftTests": 8.5, "W.Unit.HeavyDriftTests": heavy, "W.Unit.TwinDriftTests": 0.1,
                        "W.Unit.SlotDriftTests_P0": 0.4, "W.Unit.SlotDriftTests_P1": 0.8, "W.Unit.SlotDriftTestsBase": 0.0},
               "RepoDrift": {"W.Repo.TwinDriftTests": 0.2, excluded: 1.0}}
    sources = {"NewDriftTests": ("Unit", "W.Unit.Fresh")}
    run, left = pf.governed({"RatchetDriftTests", "HeavyDriftTests", "TwinDriftTests", "SlotDriftTests", excluded.rsplit(".", 1)[-1],
                             "NewDriftTests", "LostDriftTests"}, weights, sources.get)
    expect("the light classes run, a twin in each assembly, each partition, and the unmeasured class from its source",
           run == {"RepoDrift": ("W.Repo.TwinDriftTests",),
                   "Unit": ("W.Unit.Fresh.NewDriftTests", "W.Unit.RatchetDriftTests", "W.Unit.SlotDriftTests_P0",
                            "W.Unit.SlotDriftTests_P1", "W.Unit.TwinDriftTests")}, run)
    expect("the heavy class is left by its weight", any(x.startswith("HeavyDriftTests (") and "over" in x for x in left), left)
    expect("the declared exclusion is left with its reason", any(pf.GOVERNED_EXCLUDED[excluded] in x for x in left), left)
    expect("only the class nothing places is left as unplaced", [x for x in left if "places it" in x] == [
        "LostDriftTests (no weights row and no source file places it: run it by hand if its rule applies)"], left)


def case_08_the_governing_classes_join_the_declared_ones_once(expect):
    got = pf.merged(DECLARED, {"Unit": ("N.PinTests", "N.RatchetDriftTests"), "RepoDrift": ("R.ShapeDriftTests",)})
    expect("a declared class is not doubled and a new assembly joins",
           got == {"Unit": ("N.PinTests", "N.RatchetDriftTests", "N.SnapshotTests"), "RepoDrift": ("R.ShapeDriftTests",)}, got)


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
