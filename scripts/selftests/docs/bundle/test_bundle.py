#!/usr/bin/env python3
"""Cases of bundle.py: the pages a docs bundle holds, over this checkout's manual.
Run: PYTHONPATH=scripts python scripts/selftests/docs/bundle/test_bundle.py"""
from __future__ import annotations

import sys

import selftest_cases
from standard_streams import ensure_utf8

b = selftest_cases.subject(__file__)   # scripts/docs/bundle.py


def case_01_the_pages(expect):
    pages = b.pages()
    committed = {p.removeprefix("docs/manual/") for p in b.release_files.tracked(b.REPO, "docs/manual")}
    expect.equal("every page of the manual is held, but the writers' brief", committed - set(pages), {"reference/CONTRIBUTING.md"})
    for edition in ("1985", "2002", "2014", "2023"):
        expect(f"the {edition} standard is an appendix", f"standard/{edition}/index.md" in pages)
    expect.equal("no page holds an address or a machine's path that is not the standard's own",
                 b.release_files.private(pages, b.OF_THE_STANDARD), [])


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
