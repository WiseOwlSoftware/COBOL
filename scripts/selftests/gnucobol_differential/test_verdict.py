#!/usr/bin/env python3
"""The verdict of one case: a case GnuCOBOL's suite marks AT_XFAIL_IF is never a divergence, and the extractor
reads the mark."""
import sys

import fixtures as F
import selftest_cases
from standard_streams import ensure_utf8

D = selftest_cases.subject(__file__)   # scripts/gnucobol_differential.py


def case_00_an_expected_failure_of_the_suite_is_no_divergence(expect):
    for ours in (True, False):
        for theirs in (True, False):
            expect.equal(f"xfail, we accept {ours}, the case expects acceptance {theirs}",
                         D.verdict_of(True, ours, theirs), "GNUCOBOL_XFAIL")
    expect.equal("the four other verdicts",
                 [D.verdict_of(False, ours, theirs) for ours in (True, False) for theirs in (True, False)],
                 ["AGREE_ACCEPT", "WE_ACCEPT_THEY_REJECT", "WE_REJECT_THEY_ACCEPT", "AGREE_REJECT"])


def case_01_the_extractor_reads_the_mark_of_its_own_case_alone(expect):
    src = F.corpus()
    marked = F.SETUP.replace("AT_DATA", "AT_XFAIL_IF([true])\nAT_DATA", 1)
    (src / "syn_x.at").write_text(F.WRAPPER.format(setups=marked + "\n" + F.SETUP), encoding="utf-8", newline="\n")
    groups, _ = D.select_cases(str(src), "syn_x")
    expect.equal("the first case is marked and the second is not", [g["xfail"] for g in groups], [True, False])


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
