#!/usr/bin/env python3
"""The clearing tool on planted case folders (DESIGN-conformance-suite.md section 8, Stage 2; kb/Work PB6562): which tests
are candidates, the mark's removal, the restore of each test the check refuses (its own, or through a library text), the
loud failure on a refusal it cannot place, and the report files."""
import sys

import selftest_cases
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

T = selftest_cases.subject(__file__)   # conformance-suite/harness/clear.py

HEAD = "*>--- conformance-case\n*> id: {id}\n*> rules: [SR-1.1-1]\n*> accept: {accept}\n*> portable: unverified\n*>---\n"
FIXED_HEAD = HEAD.replace("*>", "      *>")


def _suite(files):
    root = scratch_dir("clear-")
    for rel, text in files.items():
        p = root / rel
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_text(text, encoding="utf-8", newline="")
    return root


def case_00_the_candidates_are_the_marked_tests_accepted_at_85(expect):
    root = _suite({
        "cases/F/a.cob": HEAD.format(id="a", accept="[85, 2002]") + "body\n",
        "cases/F/b.cob": FIXED_HEAD.format(id="b", accept="[85]") + "body\n",
        "cases/F/c.cob": HEAD.format(id="c", accept="[2002]") + "body\n",
        "cases/F/d.cob": HEAD.format(id="d", accept="[85]").replace("*> portable: unverified\n", "") + "body\n",
        "cases/F/e.cob": HEAD.format(id="e", accept="{from: 85}") + "body\n",
        "cases/F/f.cob": HEAD.format(id="f", accept="{from: 2002}") + "body\n",
    })
    got = [p.name for p in T.candidates(root / "cases", ["F"])]
    expect.equal("a marked test accepted at 85 is a candidate, in either column layout and either spelling of its editions "
                 "([85, ...] or {from: 85}, design section 3.5); the others are not",
                 got, ["a.cob", "b.cob", "e.cob"])
    expect.equal("the mark's removal takes its one line and nothing else",
                 T.strip_mark(HEAD.format(id="a", accept="[85]") + "body\n"),
                 HEAD.format(id="a", accept="[85]").replace("*> portable: unverified\n", "") + "body\n")


def case_01_a_refused_test_is_restored_and_the_others_stay_cleared(expect):
    root = _suite({
        "cases/F/ok.cob": HEAD.format(id="ok", accept="[85]") + "ok\n",
        "cases/F/bad.cob": HEAD.format(id="bad", accept="[85]") + "bad\n",
    })
    files = T.candidates(root / "cases", ["F"])
    bad = root / "cases/F/bad.cob"
    before = bad.read_bytes()

    def check():
        return ("REFUSED conformance-suite/cases/F/bad.cob:9: portability lint: DISPLAY N: a data item of class numeric"
                if "portable: unverified" not in bad.read_text(encoding="utf-8") else "=== GREEN ===")

    cleared, reasons = T.clear(files, root, check)
    expect.equal("the refused test is restored byte for byte", bad.read_bytes(), before)
    expect.equal("the clean test is cleared and has lost its mark",
                 ["ok.cob", "portable: unverified" in (root / "cases/F/ok.cob").read_text(encoding="utf-8")],
                 [cleared[0].name, False])
    expect.equal("the lint's own reason is kept for the refused test", list(reasons.values()),
                 ["portability lint: DISPLAY N: a data item of class numeric"])


def case_02_a_refusal_in_a_library_text_restores_the_tests_that_name_it(expect):
    root = _suite({
        "cases/F/uses.cob": HEAD.format(id="uses", accept="[85]") + "COPY LIB1.\n",
        "cases/F/other.cob": HEAD.format(id="other", accept="[85]") + "nothing\n",
        "cases/F/LIB1.cpy": "01 X PIC 9.\n",
    })
    files = T.candidates(root / "cases", ["F"])
    uses = root / "cases/F/uses.cob"

    def check():
        return ("REFUSED conformance-suite/cases/F/LIB1.cpy:1: portability lint: DISPLAY X: a data item of class numeric"
                if "portable: unverified" not in uses.read_text(encoding="utf-8") else "=== GREEN ===")

    cleared, reasons = T.clear(files, root, check)
    expect.equal("the test that copies the library text is restored, the other one stays cleared",
                 [[p.name for p in cleared], [p.name for p in reasons]], [["other.cob"], ["uses.cob"]])


def case_03_a_refusal_it_cannot_place_fails_loudly(expect):
    root = _suite({"cases/F/a.cob": HEAD.format(id="a", accept="[85]") + "a\n"})
    files = T.candidates(root / "cases", ["F"])
    try:
        T.clear(files, root, lambda: "REFUSED conformance-suite/cases/G/zzz.cob:3: anything")
        expect("a refusal naming no cleared test is an error", False)
    except RuntimeError as e:
        expect("a refusal naming no cleared test is an error that shows the generator's text", "zzz.cob" in str(e))


def case_04_the_refusal_lines_of_the_generator_are_read_with_either_slash(expect):
    out = ("noise\nREFUSED conformance-suite\\cases\\F\\a.cob:12: first\n"
           "REFUSED cases/F/LIB.cpy:3: second: with a colon\n")
    expect.equal("path, line and reason of each refusal", T.refusals(out),
                 [("cases/F/a.cob", 12, "first"), ("cases/F/LIB.cpy", 3, "second: with a colon")])


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
