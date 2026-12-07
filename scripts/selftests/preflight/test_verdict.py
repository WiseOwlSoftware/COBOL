#!/usr/bin/env python3
"""The preflight command's verdict on planted hosts (kb/Work PB6889): a declared class whose case fails is RED and named,
all classes passing is GREEN, an empty declaration and a declared class that ran no case fail loudly, and the filter selects
whole classes only. The hosts are planted runners that write a trx, so no dotnet runs."""
import sys

import selftest_cases
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

pf = selftest_cases.subject(__file__)   # scripts/preflight.py

NS = "http://microsoft.com/schemas/VisualStudio/TeamTest/2010"


def _runner(cases: dict[str, str], rc: int = 0):
    """A host that ran `cases` (display name -> outcome) and exits `rc`."""
    def run(project, filt, trx):
        rows = "".join(f'<UnitTest name="{n}" id="{i}"><TestMethod className="{n.rsplit(".", 1)[0]}"/></UnitTest>'
                       for i, n in enumerate(cases))
        results = "".join(f'<UnitTestResult testId="{i}" outcome="{o}"/>' for i, o in enumerate(cases.values()))
        trx.write_text(f'<?xml version="1.0"?><TestRun xmlns="{NS}"><Results>{results}</Results>'
                       f'<TestDefinitions>{rows}</TestDefinitions></TestRun>', encoding="utf-8", newline="\n")
        return rc
    return run


DECLARED = {"Unit": ("tests/U/", ("N.SnapshotTests", "N.PinTests"))}


def case_00_a_failing_declared_class_is_red_and_named(expect):
    rc, line = pf.preflight(DECLARED, scratch_dir("preflight-"),
                            _runner({"N.SnapshotTests.A(x)": "Failed", "N.PinTests.B": "Passed"}, rc=1))
    expect("RED, exit 1", rc == 1 and line.startswith("=== PREFLIGHT: RED"), line)
    expect("it names the red class and not the green one", "N.SnapshotTests" in line and "N.PinTests (" not in line, line)


def case_01_all_declared_classes_passing_is_green(expect):
    rc, line = pf.preflight(DECLARED, scratch_dir("preflight-"),
                            _runner({"N.SnapshotTests.A": "Passed", "N.PinTests.B": "Passed"}))
    expect("GREEN, exit 0", rc == 0 and line.startswith("=== PREFLIGHT: GREEN"), line)


def case_02_an_empty_declaration_fails_loudly(expect):
    rc, line = pf.preflight({}, scratch_dir("preflight-"), _runner({}))
    expect("NOT RUN, exit 2, never GREEN", rc == 2 and "NOT RUN" in line and "GREEN" not in line, line)


def case_03_a_declared_class_that_ran_no_case_and_a_host_with_no_trx_are_red(expect):
    rc, line = pf.preflight(DECLARED, scratch_dir("preflight-"), _runner({"N.SnapshotTests.A": "Passed"}))
    expect("the stale declaration is RED naming the class", rc == 1 and "N.PinTests (ran no case" in line, line)
    rc, line = pf.preflight(DECLARED, scratch_dir("preflight-"), lambda p, f, t: 1)
    expect("a host that wrote no trx is RED", rc == 1 and "no trx" in line, line)
    rc, line = pf.preflight(DECLARED, scratch_dir("preflight-"),
                            _runner({"N.SnapshotTests.A": "Passed", "N.PinTests.B": "Passed"}, rc=1))
    expect("a host red with no failed case is RED", rc == 1 and "no failed case" in line, line)


def case_04_the_filter_selects_whole_classes_and_the_declaration_is_the_targets_files(expect):
    expect.equal("each class ends at its dot", pf.filter_of(("N.A", "N.B")), "FullyQualifiedName~N.A.|FullyQualifiedName~N.B.")
    declared = pf.declared_from_targets()
    expect("the real targets file declares preflight classes through buildgraph, each target with a project",
           bool(declared) and all(p.startswith("tests/") and c for p, c in declared.values()), str(declared)[:200])


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
