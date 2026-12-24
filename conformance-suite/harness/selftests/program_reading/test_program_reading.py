#!/usr/bin/env python3
"""The store of program readings (program_reading.py): a kept reading is the reading, every fact a reading depends on is in its key, and
a store that cannot be used changes nothing but the time."""
import contextlib
import dataclasses
import io
import sys

import selftest_cases
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

T = selftest_cases.subject(__file__)   # conformance-suite/harness/program_reading.py

TEXT = "\n".join(["       IDENTIFICATION DIVISION.", "       PROGRAM-ID. P.", "       DATA DIVISION.",
                  "       WORKING-STORAGE SECTION.", "       COPY BOOK.", "       COPY GONE.", "       01 N PIC S9.",
                  "       PROCEDURE DIVISION.", "           ACCEPT N.", "           DISPLAY N.", ""])
PROGRAM = T.Program(path="cases/F/p.cob", text=TEXT, source_format="fixed", header_end=0, flag_line=None, accept=("2002",),
                    in_suite=True, files=(T.Declared("BOOK.cpy", "cases/F/BOOK.cpy", b"       01 B PIC X.\n"),))


def case_00_a_kept_reading_is_the_reading(expect):
    path = scratch_dir("readings-") / "s.sqlite"
    first, plain = T.Store(path), T.read(PROGRAM)
    made = first.reading(PROGRAM)
    first.close()
    second = T.Store(path)
    kept = second.reading(PROGRAM)
    second.close()
    expect.equal("the program draws refusals (the undeclared COPY, the DISPLAY of a signed item)", len(plain.refusals) >= 2, True)
    expect.equal("the first run reads it", (first.found, first.made, made), (0, 1, plain))
    expect.equal("the second finds it, field for field", (second.found, second.made, kept), (1, 0, plain))


def case_01_every_fact_is_in_the_key(expect):
    book = PROGRAM.files[0]
    others = {"path": "cases/F/q.cob", "text": TEXT + " ", "source_format": "free", "header_end": 1, "flag_line": 1,
              "accept": ("2014",), "in_suite": False,
              "files": (dataclasses.replace(book, content=b"       01 C PIC X.\n"),)}
    expect.equal("each field of a program is tried", set(others), {f.name for f in dataclasses.fields(T.Program)})
    for name, value in others.items():
        expect.equal(f"another {name} is another key", dataclasses.replace(PROGRAM, **{name: value}).key() != PROGRAM.key(), True)
    for name, value in (("name", "B2.cpy"), ("path", "cases/G/BOOK.cpy"), ("content", None)):
        other = dataclasses.replace(PROGRAM, files=(dataclasses.replace(book, **{name: value}),))
        expect.equal(f"another {name} of a declared file is another key", other.key() != PROGRAM.key(), True)


def case_02_other_reader_code_finds_nothing(expect):
    path = scratch_dir("readings-") / "s.sqlite"
    first = T.Store(path)
    first.reading(PROGRAM)
    first.close()
    second = T.Store(path)
    second._readers = b"other code"
    second.reading(PROGRAM)
    expect.equal("a reading made by other code is not found", (second.found, second.made), (0, 1))
    second.close()


def case_04_a_refused_program_shows_nothing(expect):
    text = ("       IDENTIFICATION DIVISION.\n       PROGRAM-ID. P.\n       PROCEDURE DIVISION.\n"
            "           DISPLAY 'A' UPON M.\n           STOP RUN.\n")
    def refused(accept):
        return [m for _, _, m in T.read(T.Program(
            path="P.cob", text=text, source_format="fixed", header_end=0, flag_line=None, accept=accept, in_suite=True,
            files=())).refusals if "UPON" in m]
    expect.equal("an accepted program's DISPLAY UPON is refused", len(refused(("2002",))), 1)
    expect.equal("a program refused at every edition is not judged by what it displays", refused(()), [])


def case_03_an_unusable_store_changes_only_the_time(expect):
    path = scratch_dir("readings-") / "s.sqlite"
    path.write_bytes(b"this is no database, whatever its name says" * 40)
    said = io.StringIO()
    with contextlib.redirect_stderr(said):
        store = T.Store(path)
        read = store.reading(PROGRAM)
        store.close()
    expect.equal("the program is read", read, T.read(PROGRAM))
    expect.equal("the store's failure is said", "not usable" in said.getvalue(), True)


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
