#!/usr/bin/env python3
"""THE GATE'S PRINTER LANES on a planted machine (kb/Work PB6855; scripts/printer_lanes.py): what each triggered lane
selected is on the code-lane verdict line, so a lane that selects nothing says so (`cecil lane: 0 admitted`); a lane the
gate cannot run is RED before any host; the inert and tooling lanes decide no printer lane."""
import json
import sys

import fixtures
import selftest_cases
from standard_streams import ensure_utf8

gate_mod = selftest_cases.subject(__file__)   # scripts/gate.py
from gate_runs import VERDICT_FILE, run_dirs
from gate_verdict import read_verdict


def case_00_a_green_code_lane_verdict_names_each_lane_and_its_selection(expect):
    root, sink, gate, said = fixtures.world()
    o, h = gate("lanes-green")
    rec = json.loads((run_dirs(root / "lanes-green" / "runs")[-1] / VERDICT_FILE).read_text(encoding="utf-8"))
    expect("a GREEN code-lane gate's verdict line names the triggered lane and its zero selection, the record keeps it, and the "
           "line still reads GREEN",
           o.verdict == "GREEN" and "printer lanes: cecil lane: 0 admitted" in o.line and o.line.endswith(" ===")
           and rec["printer_lanes"] == o.printer_lanes and said("build-local: printer lanes: cecil lane: 0 admitted")
           and read_verdict(o.line.split(": ", 1)[1].removesuffix(" ===")).word == "GREEN", o.line)


def case_01_a_lane_the_gate_cannot_run_is_red_before_any_host(expect):
    root, sink, gate, said = fixtures.world()
    o, h = gate("lanes-red", plant={"printer-lane-red"})
    expect("a printer lane the gate cannot run ends the gate RED (exit 1) naming it, before the slot, the build or any host",
           o.verdict == "RED" and o.exit_code == 1 and "PRINTER LANE RED" in o.line and "no test host ran" in o.line
           and h.hosts_run == [] and not h.built and h.slots_taken == 0
           and read_verdict(o.line.split(": ", 1)[1].removesuffix(" ===")).word == "RED", o.line)


def case_02_the_inert_and_tooling_lanes_decide_no_printer_lane(expect):
    root, sink, gate, said = fixtures.world()
    oi, _ = gate("inert", plant={"inert", "printer-lane-red"})
    ot, _ = gate("tooling-lane", plant={"tooling-lane", "printer-lane-red"})
    expect("a change no compiler test reads is not a printer's change: the inert and tooling lanes stay GREEN and say no lane",
           oi.verdict == "GREEN" == ot.verdict and oi.printer_lanes is None is ot.printer_lanes
           and "printer lanes" not in oi.line + ot.line, f"{oi.line} {ot.line}")


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
