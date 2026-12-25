#!/usr/bin/env python3
"""The two digests a reading names (DESIGN-conformance-suite.md section 6.1.1): what changes one, and what does not."""
import sys
from dataclasses import dataclass, field
from pathlib import Path

import selftest_cases
from standard_streams import ensure_utf8

T = selftest_cases.subject(__file__)   # conformance-suite/harness/reading_digests.py

HERE = Path("cases/1.1-Rule")
HEADER = ("      *>--- conformance-case\n      *> id: t\n      *> rules: [GR-1.1-1,\n      *>     GR-1.1-2]\n"
          "      *> accept: {from: 2002}\n      *> source-format: fixed\n      *>---\n")
BODY = "       IDENTIFICATION DIVISION.\n"


@dataclass
class Case:
    path: Path = HERE / "t.cob"
    outputs: dict = field(default_factory=lambda: {(None, ()): HERE / "t.out", ("2023", ()): HERE / "t.2023.out"})
    files: tuple = ("c.cpy", "LIB1/x.cpy")
    stdin: str | None = "t.in"
    output_file: tuple | None = ("R.DAT", "t.exp")


def _files(**changed):
    held = {"t.cob": HEADER + BODY, "t.out": "1\n", "t.2023.out": "2\n", "c.cpy": "A", "LIB1/x.cpy": "B", "t.in": "I\n", "t.exp": "E\n"}
    held |= {name.replace("__", "/").replace("_", "."): text for name, text in changed.items()}
    return {HERE / name: text.encode("utf-8") for name, text in held.items() if text is not None}


def _test(case=None, **changed):
    return T.test_digest(case or Case(), _files(**changed).get)


def _program(header_from, header_to, body=BODY):
    return _test(t_cob=HEADER.replace(header_from, header_to) + body)


def case_01_a_rule_digest_ignores_markup_and_typography(expect):
    plain = T.rule_digest("GR", 'Data-name-1 is "A" - or 1.5.')
    expect("a digest is lower-case hexadecimal digits", T.DIGEST.fullmatch(plain))
    expect.equal("underlining, an escape, curly quotes, a dash, the 1985 box and line breaks are no part of the rule",
                 T.rule_digest("GR", "\u2551<u>Data-name-1</u>  is \u201cA\u201d \u2013\nor 1\\.5.\u2551"), plain)


def case_02_a_changed_word_sign_or_kind_is_another_rule(expect):
    plain = T.rule_digest("GR", "The value is argument-1 + 1.")
    for name, digest in {"a word": T.rule_digest("GR", "The value is argument-2 + 1."),
                         "an operator": T.rule_digest("GR", "The value is argument-1 - 1."),
                         "a relation written with < and >": T.rule_digest("GR", "The value is argument-1 <> 1."),
                         "the kind": T.rule_digest("SR", "The value is argument-1 + 1.")}.items():
        expect(f"{name} changes the digest", digest != plain)


def case_03_a_general_format_keeps_its_notation(expect):
    expect("an underlined word is a keyword: without the line the format is another",
           T.rule_digest("FMT", "<pre> <u>COPY</u> PRINTING </pre>") != T.rule_digest("FMT", "<pre> COPY PRINTING </pre>"))
    expect("a choice is no option", T.rule_digest("FMT", "\u256d A \u256e") != T.rule_digest("FMT", "\u250c A \u2510"))


def case_04_an_edit_of_the_test_or_of_any_file_of_it_changes_the_digest(expect):
    now = _test()
    expect.equal("the digest is a function of the files", _test(), now)
    for name, text in {"t_cob": HEADER + BODY + "      *> Fails if x.\n", "t_out": "1 \n", "t_2023_out": "3\n", "c_cpy": "AA",
                       "LIB1__x_cpy": "C", "t_in": "J\n", "t_exp": "F\n"}.items():
        expect(f"an edited {name} changes it", _test(**{name: text}) != now)
    expect("a deleted file changes it", _test(c_cpy=None) != now)
    expect("two files that trade their contents change it", _test(t_out="2\n", t_2023_out="1\n") != now)
    expect("a file no longer declared changes it", _test(Case(files=("c.cpy",))) != now)


def case_05_where_a_test_is_judged_is_no_part_of_what_it_shows(expect):
    now = _test()
    expect.equal("another rule claimed, on a continuation line", _program("GR-1.1-2]", "GR-1.1-2, GR-1.1-3]"), now)
    expect.equal("another edition", _program("{from: 2002}", "[2014]"), now)
    expect.equal("a clearing", _program("      *> source-format", "      *> portable: unverified\n      *> source-format"), now)


def case_06_every_other_field_is(expect):
    now = _test()
    expect("a field added", _program("      *> source-format", "      *> termination: error\n      *> source-format") != now)
    flagged = "      *> flag: {kind: %s, at: %s}\n      *> source-format"
    syntax = _program("      *> source-format", flagged % ("syntax", "{from: 2002}"))
    expect("a flag", syntax != now)
    expect("another kind of flag", _program("      *> source-format", flagged % ("obsolete", "{from: 2002}")) != syntax)
    for at in ("[2014, 2023]", "2023"):
        expect.equal(f"but not the editions of a flag ({at})", _program("      *> source-format", flagged % ("syntax", at)), syntax)


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
