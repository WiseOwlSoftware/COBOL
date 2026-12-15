#!/usr/bin/env python3
"""Cases of scripts/pipeline/impact.py (DESIGN-pipeline.md 5.2): over the real targets file, a change moves exactly the
keys its paths reach: the key code every key; a note none; the runtime every Conformance case (`everything`); a compiler
source the carried cases through the capture and every case of the targets with no narrowing; a suite case only through
the capture; a path only the floor family reads the floor family. A generated dependency moves its dependents when its
output moves; the generation's own record decides it when the change had one. A self-test's key moves when a path it read
changed. After a red, the plan is the failed cases plus what the fix moves.
Run: python scripts/pipeline/cli.py run --cases selftest:scripts/selftests/pipeline/impact/test_impact.py"""
from __future__ import annotations

import sys

import buildgraph
import selftest_cases
from scratch_repo import ScratchRepo, scratch_dir
from standard_streams import ensure_utf8

im = selftest_cases.subject(__file__)   # scripts/pipeline/impact.py
GRAPH = buildgraph.load_targets()


def _runs(paths, outputs_moved=None) -> dict[str, str]:
    i = im.impact(GRAPH, paths, outputs_moved)
    return {t.target: t.runs for t in i.targets if t.runs != im.NONE}


def case_a_the_key_code_and_a_note(expect):
    i = im.impact(GRAPH, ["scripts/pipeline/keys.py", "kb/Work/PB1.md"])
    expect.equal("a key-code path moves every key: the plan runs every case uncarried",
                 (i.key_code, im.plan(i, []).uncarried), (("scripts/pipeline/keys.py",), True))
    expect.equal("a kb/Work note moves no target's key", _runs(["kb/Work/PB1.md"]), {})
    expect.equal("every key-code path is a file of the tree",
                 [p for p in im.keys.KEY_CODE if not (im.REPO / p).is_file()], [])


def case_b_the_compiler_and_the_runtime(expect):
    runtime = _runs(["src/WiseOwl.Cobol.Runtime/Runtime.cs"])
    expect.equal("the runtime (`everything` to the differential) runs every Conformance case",
                 runtime.get("conformance"), im.WHOLE)
    frontend = _runs(["src/WiseOwl.Cobol.Frontend/Parser.cs"])
    expect.equal("a compiler source moves the carried cases through the capture, and every case of a target that "
                 "narrows nothing", (frontend.get("conformance"), frontend.get("unit")), (im.CAPTURE, im.WHOLE))


def case_c_a_suite_case_and_the_floor_family(expect):
    case = "conformance-suite/cases/14.9.24-MERGE/x.cob"
    expect.equal("a suite case whose manifest did not move: Conformance through the capture",
                 _runs([case], {"conformance-suite": False}).get("conformance"), im.CAPTURE)
    expect.equal("a suite case whose manifest moved: still the capture (only its own entry is in its digest)",
                 _runs([case], {"conformance-suite": True}).get("conformance"), im.CAPTURE)
    expect.equal("a generator input that is no case, its manifest moved: every Conformance case",
                 _runs(["conformance-suite/harness/generate.py"], {"conformance-suite": True}).get("conformance"),
                 im.WHOLE)
    expect.equal("the same, its manifest unmoved: no Conformance key moves (Conformance reads the generator only "
                 "through its output)",
                 _runs(["conformance-suite/harness/generate.py"], {"conformance-suite": False}).get("conformance"),
                 None)
    expect.equal("a path only the floor-keyed family reads (`uncarried`): the floor family",
                 _runs(["tests/nist/corpus.tsv"]).get("conformance"), im.FLOOR_FAMILY)


def case_d_selftests_and_the_plan_after_a_red(expect):
    records = {"scripts/selftests/a/test_a.py": ["scripts/a.py", "scripts/b.py"],
               "scripts/selftests/c/test_c.py": ["scripts/c.py"]}
    expect.equal("a self-test runs when a path its PASS read changed",
                 im.selftests(records, ["scripts/b.py", "kb/x.md"]), {"scripts/selftests/a/test_a.py": ("scripts/b.py",)})
    p = im.plan(im.impact(GRAPH, ["kb/Work/PB1.md"]), ["Unit:X.Y", "Unit:X.Y"])
    expect.equal("a fix that moves no key runs the failed cases only", p.describe(), "1 failed case(s) only")
    p = im.plan(im.impact(GRAPH, ["src/WiseOwl.Cobol.Frontend/Parser.cs"]), ["Unit:X.Y"])
    expect.equal("a compiler fix runs the failed case plus the targets it moves",
                 dict(p.targets).get("conformance"), im.CAPTURE)


def case_e_diff_paths(expect):
    repo = ScratchRepo.init(scratch_dir("impact-diff-") / "repo")
    repo.commit("one", {"a/x.txt": "1", "b.txt": "1"})
    one = repo.git("rev-parse", "HEAD").strip()
    repo.commit("two", {"a/x.txt": "2", "c.txt": "new", "b.txt": None})
    two = repo.git("rev-parse", "HEAD").strip()
    expect.equal("the changed, added and removed paths between two commits",
                 sorted(im.diff_paths(repo.path, one, two)), ["a/x.txt", "b.txt", "c.txt"])


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
