#!/usr/bin/env python3
"""Which tests another version of the second compiler is still to be measured on, and whether an install is the version it is
called (DESIGN-conformance-suite.md section 5). No compiler runs."""
import sys

import selftest_cases
from standard_streams import ensure_utf8

T = selftest_cases.subject(__file__)   # conformance-suite/harness/measure_version.py
DEV = "3.3-dev r5751"


def case_01_a_run_covers_the_tests_with_no_result_and_goes_on_where_it_stopped(expect):
    raw = {"editions": {"85": {"verdicts": dict.fromkeys("abc", "PASS")}, "2002": {"verdicts": dict.fromkeys("xy", "PASS")}},
           "versions": {DEV: {"85": {"verdicts": {"a": "FAIL"}}}}}
    for what, args, want in (("the tests with no result", (DEV, ["85", "2002"], None, False), {"85": ["b", "c"], "2002": ["x", "y"]}),
                             ("the next tests", (DEV, ["85", "2002"], 3, False), {"85": ["b", "c"], "2002": ["x"]}),
                             ("a part that one edition fills", (DEV, ["85", "2002"], 2, False), {"85": ["b", "c"]}),
                             ("every test again", (DEV, ["85"], None, True), {"85": ["a", "b", "c"]}),
                             ("a version never measured", ("3.3.0", ["85"], None, False), {"85": ["a", "b", "c"]})):
        expect.equal(what, T.wanted(raw, *args), want)


def case_02_an_install_is_the_version_its_compiler_prints(expect):
    for line, version, want in (("cobc (GnuCOBOL) 3.3-dev.0", DEV, True), ("cobc (GnuCOBOL) 4.0-early-dev.0", "4.0-early-dev r5800", True),
                                ("cobc (GnuCOBOL) 3.2.0", "3.2.0", True), ("cobc (GnuCOBOL) 3.2.0", DEV, False),
                                ("cobc (GnuCOBOL) 3.3-dev.0", "3.3.0", False), ("cobc (GnuCOBOL) 4.0-early-dev.0", DEV, False),
                                ("not found", "3.2.0", False)):
        expect.equal(f"{line!r} as {version}", T.is_version(line, version), want)


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
