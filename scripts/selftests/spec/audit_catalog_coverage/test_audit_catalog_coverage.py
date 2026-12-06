#!/usr/bin/env python3
"""The catalog coverage audit's two counts on planted rows (kb/Work PB5456, the 2002 mint): a rule block's printed
ordinals are held to its NUMBERED rows only, a row minted from a unit (its `shape`) being no ordinal; the sentence-for-
sentence check holds a clause that IS its paragraph rows and no clause that also holds a numbered rule, a table's or an
item's row; and the body it reads is the units' text, a display and a caption no unit's."""
import sys

import selftest_cases
from standard_streams import ensure_utf8

M = selftest_cases.subject(__file__)   # scripts/spec/audit_catalog_coverage.py


def _row(section, kind="GR", shape=None):
    return {"section": section, "kind": kind, **({"shape": shape} if shape else {})}


def case_01_a_unit_row_is_no_printed_ordinal(expect):
    rules = [_row("6.4"), _row("6.4"), _row("6.4", shape="paragraph"), _row("6.4", "FMT"), _row("B.1", "DOC"),
             _row("8.10", shape="table-row")]
    expect.equal("a rule block counts its numbered rows, never a unit's row, a format or an implementor item",
                 {c: len(rs) for c, rs in M.numbered_rows(rules).items()}, {"6.4": 2})


def case_02_only_a_clause_of_paragraph_rows_is_held_sentence_for_sentence(expect):
    rules = [_row("6.2", shape="paragraph"), _row("6.2", "FMT"), _row("6.4"), _row("6.4", shape="paragraph"),
             _row("8.10", shape="paragraph"), _row("8.10", shape="table-row"), _row("B.1", "DOC"),
             _row("B.1", shape="paragraph"), _row("9.9", shape="paragraph")]
    expect.equal("the clauses that are their paragraph rows (a format beside them is no row of the text)",
                 M.wholly_paragraph_rows({"6.2", "6.4", "8.10", "B.1", "9.9", "7.7"}, rules), ["6.2", "7.7", "9.9"])


def case_03_the_body_is_the_units_text(expect):
    body = ["The reference format is shown in figure 1.", "", "```", "Margin   Margin", "```",
            "Figure 1 \u2014 Fixed-form reference format", "**Table 3 \u2014 Symbols**", "Margin L is left of the line."]
    expect.equal("a display and a caption are no unit text",
                 M.unit_text(body), ["The reference format is shown in figure 1.", "", "Margin L is left of the line."])


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
