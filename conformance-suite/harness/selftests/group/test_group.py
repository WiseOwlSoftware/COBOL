#!/usr/bin/env python3
"""The one-time migration to case files (DESIGN-conformance-suite.md section 6 step 2): the return to the driver, the cut and the sections."""
import sys
import tempfile

import selftest_cases
from standard_streams import ensure_utf8

T = selftest_cases.subject(__file__)   # conformance-suite/harness/group.py
globals().update({k: v for k, v in vars(T).items() if not k.startswith("__")})   # the subject's names, as its own code reads them


def case_00_group_holds(expect):
    def check(name, ok, got=None):
        expect(name, ok, repr(got))

    fixed = ("       IDENTIFICATION DIVISION.\n       PROGRAM-ID. ONE.\n       PROCEDURE DIVISION.\n       MAIN.\n"
             '           DISPLAY "STOP RUN" WITH NO ADVANCING\n           STOP RUN.\n')
    new, why = returns_to_driver(fixed, "fixed", True)
    check("STOP RUN becomes EXIT PROGRAM outside a literal; the END marker is added",
          new is not None and 'DISPLAY "STOP RUN"' in new and "           EXIT PROGRAM." in new
          and new.rstrip().endswith("END PROGRAM ONE."), (new, why))
    new, _ = returns_to_driver(fixed, "fixed", False)
    check("at 2002 and later it is GOBACK", new is not None and "           GOBACK." in new, new)
    two = ("       IDENTIFICATION DIVISION.\n       PROGRAM-ID. A.\n       PROCEDURE DIVISION.\n           CALL \"B\".\n"
           "           STOP RUN.\n       END PROGRAM A.\n       IDENTIFICATION DIVISION.\n       PROGRAM-ID. B.\n"
           "       PROCEDURE DIVISION.\n           STOP RUN.\n")
    new, _ = returns_to_driver(two, "fixed", False)
    check("a callee's STOP RUN returns too, and only the unit that lacks it gets an END marker",
          new is not None and new.count("GOBACK") == 2 and new.count("END PROGRAM") == 2
          and new.rstrip().endswith("END PROGRAM B."), new)
    split = "       PROGRAM-ID. X.\n       PROCEDURE DIVISION.\n           STOP\n               RUN.\n"
    check("a STOP RUN over two lines is not rewritten", returns_to_driver(split, "fixed", True)[0] is None)
    check("a literal-named unit is not rewritten", returns_to_driver(
        '       PROGRAM-ID. "lit".\n       PROCEDURE DIVISION.\n           STOP RUN.\n', "fixed", True)[0] is None)
    check("slug", slug("14.9.8-COMPUTE") == "compute" and slug("VI.6.18@1985-INSPECT-STATEMENT") == "inspect-statement")

    with tempfile.TemporaryDirectory() as d:
        suite = Path(d)
        folder = suite / "cases" / "14.9.8-COMPUTE"
        folder.mkdir(parents=True)
        for n in ("a", "b"):
            (folder / f"{n}.cob").write_text(
                "      *>--- conformance-case\n      *> id: " + n + "\n      *> rules: [GR-1.1-1]\n      *> accept: [85, 2002]\n"
                "      *> source-format: fixed\n      *>---\n"
                + fixed.replace("ONE", "P" + n.upper()), encoding="utf-8", newline="")
            (folder / f"{n}.out").write_text("STOP RUN\n", encoding="utf-8", newline="")
        (folder / "a.2002.out").write_text("x \n", encoding="utf-8", newline="")
        stats = migrate(suite, set())
        check("one case file holds both tests", stats == {"tests": 2, "files": 1, "main": 0}, stats)
        cf, problems = casefile.read_file((folder / "compute-01.cob").read_text(encoding="utf-8"))
        check("the case file reads", cf is not None and not problems and [t.id for t in cf.tests] == ["a", "b"], problems)
        sections, problems = casefile.read_out((folder / "compute-01.out").read_text(encoding="utf-8"))
        check("the file's .out holds each test's section", sections == [("a", "STOP RUN\n"), ("b", "STOP RUN\n")]
              and not problems, sections)
        narrow, _ = casefile.read_out((folder / "compute-01.2002.out").read_text(encoding="utf-8"))
        check("a narrower file holds only the sections that differ", narrow == [("a", "x\n")], narrow)
        check("the old files are gone", not (folder / "a.cob").exists() and not (folder / "a.out").exists())
        try:
            migrate(suite, set())
            check("a tree already in the new form is refused", False)
        except ValueError:
            pass


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
