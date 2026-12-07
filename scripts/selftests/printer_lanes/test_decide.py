#!/usr/bin/env python3
"""The printer lanes' decision (kb/Work PB6855; plan r2 F6): which lanes a change triggers, what each selects while no
family is at its floor, RED once one is (the per-program run is P3's), the checks of the declaration and the facts, and the
repository's own declaration. Pure but for the last case, which reads the tree."""
import json
import sys

import printer_lanes
import selftest_cases
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

Lane = printer_lanes.Lane
LaneError = printer_lanes.LaneError
decide = printer_lanes.decide
LANES = [Lane("cecil", ("src/WiseOwl.Cobol.Backend.Cil",), "cecil", "admitted", "explicit", ""),
         Lane("csharp", ("src/WiseOwl.Cobol.Backend.CSharp/",), "csharp", "admitted", "auto", ""),
         Lane("auto", ("src/WiseOwl.Cobol.Lowering/",), "auto", "population", None, "")]
NONE = {"ProgramShell": "Unconverted", "Move": "Unconverted"}
CONVERTED = {**NONE, "Move": "Converted"}
LOWERED = {**NONE, "Move": "Lowered"}
#: The paths a status flip changes: the table, the analyzer's list and the regenerated facts, none a printer's.
FLIP = ["src/WiseOwl.Cobol.Lowering/Tree/EmitFamilies.cs", "src/WiseOwl.Cobol.Lowering/Tree/ConvertedFamilySources.txt",
        "tests/doc-facts/compiler-facts.json"]


def _refused(call) -> bool:
    try:
        call()
    except LaneError:
        return True
    return False


def case_00_each_lane_is_triggered_by_its_own_paths(expect):
    d = decide(["src/WiseOwl.Cobol.Backend.Cil.Cecil/CecilWriter.cs"], LANES, NONE, NONE)
    expect("a diff under Backend.Cil* triggers the cecil lane alone, which selects 0 programs while no family is converted, and says so",
           d.red is None and d.admitted == {"cecil": 0} and len(d.texts) == 1 and "cecil lane: 0 admitted" in d.line, d.line)
    d = decide(["src/WiseOwl.Cobol.Backend.CSharp/X.cs", "src/WiseOwl.Cobol.Lowering/Y.cs"], LANES, NONE, NONE)
    expect("a diff under Backend.CSharp and Lowering triggers the csharp and auto lanes, never the cecil one",
           d.red is None and d.admitted == {"csharp": 0} and "auto lane: the population under auto" in d.line and "cecil" not in d.line, d.line)
    d = decide(["docs/x.md", "src/WiseOwl.Cobol.Compiler/Z.cs"], LANES, NONE, NONE)
    expect("a change under no lane's path triggers none, and the line says so",
           d.red is None and not d.texts and d.line.startswith("printer lanes: none"), d.line)
    d = decide(None, LANES, NONE, None)
    expect("a change that could not be listed triggers every lane", len(d.texts) == 3 and d.red is None, d.line)


def case_01_a_family_at_the_floor_makes_the_lane_red(expect):
    d = decide(["src/WiseOwl.Cobol.Backend.Cil/A.cs"], LANES, CONVERTED, CONVERTED)
    expect("once a family reaches the explicit floor the cecil lane is RED, naming the family and the package that builds its run",
           d.red is not None and printer_lanes.OWNER in d.red and "Move" in d.red and "NOT RUN" in d.line, d.red)
    d = decide(["src/WiseOwl.Cobol.Backend.CSharp/A.cs"], LANES, CONVERTED, CONVERTED)
    expect("a Converted family is below auto's floor, so the csharp lane still selects 0", d.red is None and d.admitted == {"csharp": 0}, d.line)
    d = decide(["src/WiseOwl.Cobol.Backend.CSharp/A.cs"], LANES, LOWERED, LOWERED)
    expect("a Lowered family reaches auto's floor: the csharp lane is RED", d.red is not None, d.line)


def case_01a_the_change_that_flips_a_status_meets_the_lane_itself(expect):
    d = decide(FLIP, LANES, CONVERTED, NONE)
    expect("a flip to Converted touches no printer path, yet it triggers the cecil lane, which is RED on the flipping change "
           "itself; the csharp lane, whose Lowered floor no family reached, is not triggered (review R2-1)",
           d.red is not None and d.red.startswith("cecil lane") and "from [] to [Move]" in d.red
           and "auto lane: the population" in d.line and "csharp" not in d.line, d.line)
    d = decide(FLIP, LANES, LOWERED, CONVERTED)
    expect("a promotion from Converted to Lowered moves only auto's floor: the csharp lane is triggered and RED, the cecil "
           "lane (Move was already at its floor) is not", d.red is not None and d.red.startswith("csharp lane")
           and "cecil" not in d.line, d.line)
    d = decide(FLIP, LANES, NONE, CONVERTED)
    expect("a demotion back below the floor triggers the lane too, and it selects 0 again",
           d.red is None and d.admitted == {"cecil": 0} and "from [Move] to []" in d.line, d.line)
    d = decide(["src/WiseOwl.Cobol.Lowering/Y.cs"], LANES, NONE, None)
    expect("facts at the base that cannot be read trigger every admitted lane: never a silently skipped one",
           d.red is None and d.admitted == {"cecil": 0, "csharp": 0}, d.line)


def case_02_a_malformed_declaration_or_facts_are_refused(expect):
    lane = {"name": "x", "paths": ["src/"], "backend": "cecil", "about": ""}
    for bad, what in (({"printer_lanes": {"lanes": [{**lane, "selection": "admitted"}]}}, "an admitted lane with no policy"),
                      ({"printer_lanes": {"lanes": [{**lane, "selection": "some"}]}}, "an unknown selection"),
                      ({"printer_lanes": {"lanes": [{**lane, "paths": ["src/*"], "selection": "population"}]}}, "a glob path"),
                      ({}, "no declaration")):
        expect(f"{what} is refused", _refused(lambda: printer_lanes.lanes_of(bad)), bad)
    for bad in ({}, {printer_lanes.FACTS_KEY: {"Move": "Half"}}):
        expect("facts with no statuses, or an unknown status, are refused", _refused(lambda: printer_lanes.statuses_of(bad)), bad)


def case_03_a_lane_path_naming_nothing_is_red(expect):
    root = scratch_dir("printer-lanes-")   # removed at exit
    (root / "src" / "WiseOwl.Cobol.Backend.Cil.Cecil").mkdir(parents=True)
    (root / "src" / "WiseOwl.Cobol.Lowering").mkdir()
    expect("a prefix that names a directory, or the start of one's name, is found; one that names nothing is listed",
           printer_lanes.missing_prefixes(root, LANES) == ["csharp: src/WiseOwl.Cobol.Backend.CSharp/"],
           printer_lanes.missing_prefixes(root, LANES))


def case_04_the_repository_declares_the_three_lanes(expect):
    real = printer_lanes.lanes_of(json.loads((printer_lanes.REPO / printer_lanes.TARGETS).read_text(encoding="utf-8")))
    expect("the declaration has the cecil, csharp and auto lanes of plan r2 F6, with their policies",
           {(lane.name, lane.admission) for lane in real} >= {("cecil", "explicit"), ("csharp", "auto"), ("auto", None)},
           [lane.name for lane in real])


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
