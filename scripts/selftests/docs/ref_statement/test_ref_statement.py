#!/usr/bin/env python3
"""Cases of ref_statement.py: the pages of this checkout's conformance statement, and the links to them.
Run: PYTHONPATH=scripts python scripts/selftests/docs/ref_statement/test_ref_statement.py"""
from __future__ import annotations

import sys

import selftest_cases
from standard_streams import ensure_utf8

r = selftest_cases.subject(__file__)   # scripts/docs/ref_statement.py


def case_01_every_entry_has_an_address_and_every_link_a_target(expect):
    expect.equal("the statement's own findings", r.self_test(), [])


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
