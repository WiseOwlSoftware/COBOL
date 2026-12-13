#!/usr/bin/env python3
"""The per-slice view of the COBOL-85 suite's owed work (kb/Work PB7023's attribution rule, PB7071): the attribution on planted
rows, points and NIST units, and the check that its sums equal the status line's terms."""
import sys

import selftest_cases
from standard_streams import ensure_utf8

T = selftest_cases.subject(__file__)   # conformance-suite/harness/suite_slices.py

ROW_VII = "1985-GR-VII.4.4.4-9"
ROW_VI6 = "1985-GR-VI.6.20.4-1"
ROW_VI3 = "1985-GR-VI.3.2.3-2"
ROW_IX = "1985-GR-IX.3.2-1"
ROW_XIII = "1985-GR-XIII.1.2-3"


def case_01_a_row_belongs_to_the_slice_of_its_module(expect):
    expect.equal("VII", T.slice_of(ROW_VII), "PB7031")
    expect.equal("VI.6 splits from the data division", (T.slice_of(ROW_VI6), T.slice_of(ROW_VI3)), ("PB7030", "PB7029"))
    expect.equal("IX rides with VIII", T.slice_of(ROW_IX), "PB7032")
    expect.equal("an FMT row's locator", T.slice_of("1985-FMT-XIII.2.3.1"), "PB7034")
    expect.equal("the 1989 amendment", T.slice_of("1989-RV-A.2.11.3-1"), "PB7035")
    try:
        T.slice_of("2023-GR-5.1-1")
        expect("a row of another edition is refused", False)
    except ValueError:
        expect("a row of another edition is refused", True)


def case_02_residue_rows_stay_beside_the_slice_and_the_columns_sum(expect):
    p = T.partition(rows=[(ROW_VII, "no-test"), (ROW_VII, "accepted-uncleared"), (ROW_XIII, "refusal-only")],
                    points={"1985-FMT-VII.3.2.2": 3, "1985-FMT-XIII.2.3.1": 5, "1985-FMT-XII.2.2": 16},
                    no_frame={"1985-FMT-XII.2.2"}, units=[], unenumerated=[])
    vii = p.slices["PB7031"]
    expect.equal("a slice's rows exclude the residue", (vii.row_total(), vii.residue_rows), (1, 1))
    expect.equal("a no-frame point is PB7026's, not its slice's", (p.slices["PB7033"].point_total(), p.no_frame_points), (0, 16))
    expect.equal("the totals add the cross-family shares back", T.totals(p), {"rows": 3, "points": 24, "NIST": 0, "awaiting": 0})


def case_03_a_unit_belongs_to_exactly_one_slice(expect):
    both = T.Unit("SQ101A", ((ROW_VII, "no-test"), (ROW_VII, "refusal-only"), (ROW_IX, "no-test")))
    only_residue = T.Unit("SQ102A", ((ROW_VII, "accepted-uncleared"),))
    with_residue = T.Unit("SQ103A", ((ROW_VII, "accepted-uncleared"), (ROW_IX, "no-test")))
    with_non_support = T.Unit("SQ104A", ((ROW_VII, "non-support"), (ROW_IX, "no-test")))
    p = T.partition(rows=[], points={}, no_frame=set(), units=[both, only_residue, with_residue, with_non_support],
                    unenumerated=[("NC107A", "12"), ("OB1", "3"), ("DB105A", "7")])
    expect.equal("the slice holding most of the unit's unmet rows", p.slices["PB7031"].nist, 1)
    expect.equal("residue and non-support rows do not attribute", p.slices["PB7032"].nist, 2)
    expect.equal("a unit with only residue rows is PB7024's", p.residue_nist, 1)
    expect.equal("every unit is counted once", sum(s.nist for s in p.slices.values()) + p.residue_nist, 4)
    expect.equal("unenumerated sites follow the program prefix",
                 (p.slices["PB7030"].unenumerated, p.slices["PB7033"].unenumerated, p.slices["PB7035"].unenumerated),
                 (["NC107A:12"], ["OB1:3"], ["DB105A:7"]))


def case_04_an_awaiting_unit_is_counted_in_the_slice_of_its_first_row(expect):
    p = T.partition(rows=[], points={}, no_frame=set(), units=[], unenumerated=[],
                    awaiting_units=[T.Unit("SQ101M", ((ROW_VII, "non-support"),))])
    expect.equal("awaiting", (p.slices["PB7031"].awaiting, T.totals(p)["awaiting"]), (1, 1))


def case_05_a_partition_that_loses_or_repeats_a_share_is_named(expect):
    p = T.partition(rows=[(ROW_VII, "no-test")], points={"1985-FMT-VII.3.2.2": 3}, no_frame=set(), units=[], unenumerated=[])
    want = {"rows": 1, "points": 3, "NIST": 0, "awaiting": 0}
    expect.equal("equal sums name nothing", T.mismatches(p, want), [])
    wrong = T.mismatches(p, want | {"rows": 2, "NIST": 5})
    expect.equal("each differing term is named", [m.split(":")[0] for m in wrong], ["rows", "NIST"])


def case_06_an_edition_without_a_slice_table_is_refused(expect):
    try:
        T.read("74")
        expect("74 has no slices", False)
    except ValueError as e:
        expect("74 has no slices", "no slice table" in str(e), str(e))


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
