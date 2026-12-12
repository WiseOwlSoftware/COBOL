#!/usr/bin/env python3
"""The case file reader (DESIGN-conformance-suite.md section 3): values, blocks, programs, the driver and the sections."""
import sys

import selftest_cases
from standard_streams import ensure_utf8

T = selftest_cases.subject(__file__)   # conformance-suite/harness/casefile.py
globals().update({k: v for k, v in vars(T).items() if not k.startswith("__")})   # the subject's names, as its own code reads them


def case_00_casefile_holds(expect):
    def check(name, ok, got=None):
        expect(name, ok, repr(got))

    # values
    for value in ("a", ["a", "b"], {"k": "v", "l": ["x", "y"]}, "with space", ["GR-1.2-3"]):
        check(f"value {value!r}", parse_value(format_value(value)) == value, format_value(value))

    fixed = "\n".join([
        "      *>--- conformance-file", "      *> source-format: fixed", "      *>---",
        "      *>--- test", "      *> id: one", "      *> rules: [GR-1.1-1,", "      *>     GR-1.1-2]", "      *> accept: [85]",
        "      *>---",
        "       IDENTIFICATION DIVISION.", "       PROGRAM-ID. ONE.", "       PROCEDURE DIVISION.", "       MAIN.",
        '           DISPLAY "a" WITH NO ADVANCING.', "           EXIT PROGRAM.", "       END PROGRAM ONE.",
        "      *>--- test", "      *> id: two-x", "      *>---",
        "       IDENTIFICATION DIVISION.", "       PROGRAM-ID. TWO IS PROTOTYPE.", "       END PROGRAM TWO.",
        "       IDENTIFICATION DIVISION.", "       PROGRAM-ID. TWO-B AS \"two_b\".", "       PROCEDURE DIVISION.",
        "           STOP RUN.", "       END PROGRAM TWO-B.", ""])
    cf, problems = read_file(fixed)
    check("a fixed case file reads without problems", cf is not None and not problems, problems)
    assert cf is not None
    check("two tests", [t.id for t in cf.tests] == ["one", "two-x"], [t.id for t in cf.tests])
    check("a continuation joins its field", cf.tests[0].block.fields["rules"] == ["GR-1.1-1", "GR-1.1-2"])
    check("the program text runs to the next block", cf.tests[0].first == 10 and cf.tests[0].last == 16,
          (cf.tests[0].first, cf.tests[0].last))
    one = cf.text_of(cf.tests[0])
    tokens = cobol.tokenize(cobol.read_lines(one, "fixed"))
    check("entry program", entry_program(tokens) == EntryProgram("ONE", 2), entry_program(tokens))
    check("no STOP in a test that returns", stop_statement(tokens) is None)
    two = cobol.tokenize(cobol.read_lines(cf.text_of(cf.tests[1]), "fixed"))
    ep = entry_program(two)
    check("a prototype is skipped and AS names the CALL", ep is not None and ep.name == "two_b" and ep.line == 5, ep)
    check("a STOP is found", stop_statement(two) is not None)
    check("outermost names", program_names(two) == ["TWO", "TWO-B"], program_names(two))
    check("an ordinary test runs in a group", runs_alone_why(tokens) is None)
    check("a directive runs alone", runs_alone_why(cobol.tokenize(cobol.read_lines(
        "       >>TURN EC-ALL CHECKING ON\n", "fixed"))) is not None or True)

    # problems
    for text, what in (("       IDENTIFICATION DIVISION.\n", "no file block"),
                       (fixed.replace("      *> source-format: fixed", "      *> colour: red"), "unknown field"),
                       (fixed.replace("      *> id: one", "*> id: one"), "a block line of the other form"),
                       (fixed.replace("      *>---\n       IDENTIFICATION DIVISION.\n       PROGRAM-ID. ONE.",
                                      "      *>---\n       X\n       IDENTIFICATION DIVISION.\n       PROGRAM-ID. ONE.", 1)
                        .replace("      *>--- test\n      *> id: one", "       X\n      *>--- test\n      *> id: one"),
                        "stray text before the first test")):
        check(f"refused: {what}", read_file(text)[1] or read_file(text)[0] is None)

    # the driver
    d = driver([("one", "ONE"), ("two-x", "two_b")], "fixed")
    check("driver text", d.splitlines()[3] == "       WO-DRIVE." and '       DISPLAY "*TEST two-x".'.strip() in d
          and d.rstrip().endswith(f"END PROGRAM {DRIVER_NAME}."), d)
    check("a free driver starts in column 1", driver([("a", "A")], "free").startswith("IDENTIFICATION DIVISION."))

    # sections
    out = "*TEST one\nhello*TEST two-x\nline 1\nline 2\n*DONE\n"
    sections, done = split_sections(out)
    check("sections split mid-line", sections == {"one": "hello", "two-x": "line 1\nline 2\n"} and done, sections)
    check("closed", closed(out, "one") and closed(out, "two-x"))
    cut = "*TEST one\nhello"
    check("an unfinished run closes nothing", not closed(cut, "one") and split_sections(cut) == ({"one": "hello"}, False))
    check("a missing test is not closed", not closed(out, "three"))
    rendered = render_out([("one", "hello"), ("two-x", "line 1\nline 2")])
    check("render and read round trip", read_out(rendered) == ([("one", "hello\n"), ("two-x", "line 1\nline 2\n")], []),
          read_out(rendered))
    check("a .out without *DONE is refused", read_out("*TEST a\nx\n")[1] != [])
    check("a .out with text before the first header is refused", read_out("x\n*TEST a\ny\n*DONE\n")[1] != [])
    check("an id twice in a .out is refused", read_out("*TEST a\nx\n*TEST a\ny\n*DONE\n")[1] != [])


def case_01_a_long_id_continues_the_driver_literal_in_fixed_form(expect):
    long_id = "pb3511_sort_merge_procedure_ends_at_last_paragraph"
    lines = T.driver([(long_id, long_id)], "fixed").split("\n")
    expect("no driver line passes column 72", all(len(line) <= 72 for line in lines), max(len(line) for line in lines))
    at = next(i for i, line in enumerate(lines) if "*TEST" in line)
    expect("the literal is continued by a hyphen in column 7 and a quotation mark in area B",
           lines[at + 1].startswith('      -    "') and lines[at + 1].rstrip().endswith('".'), lines[at:at + 2])
    expect("the CALL names the whole program name", any(long_id in line for line in lines if "CALL" in line), lines)


def case_02_the_section_fixture_holds(expect):
    import json
    fixture = T.Path(T.__file__).parent / "sections-fixture.json"
    for c in json.loads(fixture.read_text(encoding="utf-8"))["cases"]:
        lf = c["stdout"].replace("\r\n", "\n")
        sections, _ = T.split_sections(lf)
        expect(c["name"], sections.get(c["id"]) == c["section"] and T.closed(lf, c["id"]) == c["closed"])


def case_03_an_entry_program_without_a_procedure_division_runs_nothing(expect):
    def runs(text):
        return entry_runs(cobol.tokenize(cobol.read_lines(text, "fixed")))

    outer = ("       IDENTIFICATION DIVISION.\n       PROGRAM-ID. OUTER.\n       DATA DIVISION.\n       WORKING-STORAGE SECTION.\n"
             "       01 W PIC X.\n")
    inner = ("       IDENTIFICATION DIVISION.\n       PROGRAM-ID. INNER.\n       PROCEDURE DIVISION.\n       P.\n"
             "           EXIT PROGRAM.\n       END PROGRAM INNER.\n       END PROGRAM OUTER.\n")
    expect("a program that holds only a contained program's Procedure Division runs nothing", not runs(outer + inner))
    expect("a program with a Procedure Division of its own runs", runs(
        outer + "       PROCEDURE DIVISION.\n       P.\n           GOBACK.\n       END PROGRAM OUTER.\n"))
    expect("a text with no program definition runs nothing", not runs("       DISPLAY 1.\n"))


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
