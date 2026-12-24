#!/usr/bin/env python3
"""requires.py on planted program text (DESIGN-conformance-suite.md §3.1 `requires`): the optional module or
processor-dependent element a phrase belongs to, read in the statement or division that gives the phrase its meaning; a word
inside a literal or a word the program defines is no use; the names a header holds at the test's editions; the header line
replaced, inserted or removed; the tests read (the marked ones accepted at the edition)."""
import sys
from types import SimpleNamespace

import selftest_cases
from standard_streams import ensure_utf8

T = selftest_cases.subject(__file__)   # conformance-suite/harness/requires.py

import annex_elements  # noqa: E402  (the harness directory is on the path once the subject is loaded)
import cobol_text  # noqa: E402
import reach  # noqa: E402


def _stream(code: str) -> str:
    return reach.stream(cobol_text.tokenize(cobol_text.read_lines(code, "free")))


def _needs(code: str, defined=()) -> list:
    """The 2023 elements alone: the names of an older edition's elements are case_02's."""
    return [n for n in T.needs(_stream(code), frozenset(defined)) if annex_elements.edition_of(n) == "2023"]


#: Three elements 2002 and 2014 list under numbers of their own, one 2002 does not list, and one 2014 alone lists.
ELEMENTS = annex_elements.Elements(
    frozenset({"A.3-12", "A.4.7", "A.4.12"}),
    {"2002": {"B.3-24": "A.4.7", "B.3-28": "A.4.7", "B.3-9": None}, "2014": {"A.3-6": "A.3-12", "A.4.6": "A.4.7", "A.4.11": "A.4.12",
                                                                           "A.4.2": None}})


def case_00_an_optional_module_is_read_from_its_own_syntax(expect):
    expect.equal("REPORT SECTION, INITIATE and an FD REPORT clause are Report Writer (A.4.11)",
                 _needs("DATA DIVISION. FILE SECTION. FD F REPORT IS R. REPORT SECTION. RD R. "
                        "PROCEDURE DIVISION. INITIATE R."), ["A.4.11"])
    expect.equal("LINAGE is Report Writer at 2023 (A.4.11 item 10)",
                 _needs("DATA DIVISION. FILE SECTION. FD F LINAGE 10. 01 R PIC X."), ["A.4.11"])
    expect.equal("COMMIT is the module A.4.3 and the processor-dependent facility A.3 item 6", _needs("COMMIT."),
                 ["A.3-6", "A.4.3"])
    expect.equal("RESUME, VALIDATE, REWRITE FILE (A.4.12, A.4.14, A.4.13 with REWRITE's A.3-35)",
                 _needs("RESUME AT NEXT STATEMENT. VALIDATE R. REWRITE FILE F FROM X."),
                 ["A.3-35", "A.4.12", "A.4.13", "A.4.14"])
    expect.equal("OCCURS DYNAMIC is a dynamic-capacity table (A.4.4); PIC X DYNAMIC LENGTH is A.4.5",
                 [_needs("DATA DIVISION. WORKING-STORAGE SECTION. 01 T. 05 E PIC X OCCURS DYNAMIC."),
                  _needs("DATA DIVISION. WORKING-STORAGE SECTION. 01 D PIC X DYNAMIC LENGTH.")], [["A.4.4"], ["A.4.5"]])
    expect.equal("an exception-condition name of a module, also inside a >>TURN directive",
                 [_needs("RAISE EXCEPTION EC-VALIDATE-CONTENT."), _needs(">>TURN EC-BOUND-OVERFLOW CHECKING ON\nCONTINUE.")],
                 [["A.4.14"], ["A.4.4"]])
    expect.equal("multiple inheritance and parametric polymorphism are A.4.10; single inheritance is core",
                 [_needs("CLASS-ID. C INHERITS A B."), _needs("INTERFACE-ID. I USING E."), _needs("CLASS-ID. C INHERITS A.")],
                 [["A.4.10"], ["A.4.10"], []])
    expect.equal("an extended letter in a user-defined word is A.4.6; in a literal it is none",
                 [_needs("DATA DIVISION. WORKING-STORAGE SECTION. 01 CUSTOMER-İD PIC X."), _needs('DISPLAY "Zσ".')],
                 [["A.4.6"], []])


def case_01_a_phrase_is_read_in_the_statement_or_division_that_gives_it_meaning(expect):
    expect.equal("CLOSE ... WITH LOCK is the core CLOSE phrase; READ ... WITH LOCK is record locking (A.4.7)",
                 [_needs("CLOSE F WITH LOCK."), _needs("READ F WITH LOCK.")], [[], ["A.4.7"]])
    expect.equal("the SUPPRESS statement is Report Writer (A.4.11 item 23); SUPPRESS WHEN of an alternate key is core",
                 [_needs("USE BEFORE REPORTING G. SUPPRESS PRINTING."),
                  _needs("ENVIRONMENT DIVISION. INPUT-OUTPUT SECTION. FILE-CONTROL. SELECT F ASSIGN TO \"F\" "
                         "ORGANIZATION INDEXED RECORD KEY K ALTERNATE RECORD KEY A WITH DUPLICATES SUPPRESS WHEN SPACES.")],
                 [["A.4.11"], []])
    expect.equal("ACCESS MODE IS DYNAMIC is the access mode, no dynamic-length item",
                 _needs("ENVIRONMENT DIVISION. INPUT-OUTPUT SECTION. FILE-CONTROL. SELECT F ASSIGN TO \"F\" "
                        "ORGANIZATION INDEXED ACCESS MODE IS DYNAMIC RECORD KEY K."), [])
    expect.equal("OPEN I-O, OPEN EXTEND, USE ... I-O (A.3 items 32, 34, 36); OPEN INPUT is core",
                 [_needs("OPEN I-O F."), _needs("OPEN EXTEND F."), _needs("USE AFTER ERROR PROCEDURE ON I-O."),
                  _needs("OPEN INPUT F.")], [["A.3-32"], ["A.3-34"], ["A.3-36"], []])
    expect.equal("WRITE AFTER ADVANCING is A.3 item 37, a WRITE without it is none",
                 [_needs("WRITE R AFTER ADVANCING 2 LINES."), _needs("WRITE R. DISPLAY \"AFTER\".")], [["A.3-37"], []])
    expect.equal("START with LESS, NOT GREATER or <= is A.3 item 39; NOT LESS is core",
                 [_needs("START F KEY IS LESS THAN K."), _needs("START F KEY NOT GREATER K."), _needs("START F KEY <= K."),
                  _needs("START F KEY IS NOT LESS THAN K."), _needs("READ F PREVIOUS RECORD.")],
                 [["A.3-39"], ["A.3-39"], ["A.3-39"], [], ["A.3-39"]])
    expect.equal("DEFAULT ROUNDED is A.3 item 9; a DEFAULT clause of a data description is VALIDATE (A.4.14)",
                 [_needs("IDENTIFICATION DIVISION. PROGRAM-ID. P. OPTIONS. DEFAULT ROUNDED MODE IS TRUNCATION."),
                  _needs("DATA DIVISION. WORKING-STORAGE SECTION. 01 A PIC 9 DEFAULT 9.")], [["A.3-9"], ["A.4.14"]])
    expect.equal("RECORD DELIMITER IS STANDARD-1 is A.3 item 26; the STANDARD-1 alphabet is none",
                 [_needs("ENVIRONMENT DIVISION. INPUT-OUTPUT SECTION. FILE-CONTROL. SELECT F ASSIGN TO \"F\" "
                         "RECORD DELIMITER IS STANDARD-1."),
                  _needs("ENVIRONMENT DIVISION. CONFIGURATION SECTION. SPECIAL-NAMES. ALPHABET A IS STANDARD-1.")],
                 [["A.3-26"], []])
    expect.equal("a zero-length variable record (A.3 item 43)",
                 _needs("DATA DIVISION. FILE SECTION. FD F RECORD IS VARYING IN SIZE FROM 0 TO 10 DEPENDING ON N."),
                 ["A.3-43"])

    env = ('ENVIRONMENT DIVISION. CONFIGURATION SECTION. OBJECT-COMPUTER. X PROGRAM COLLATING SEQUENCE IS {p}. '
           'SPECIAL-NAMES. ALPHABET REV IS "ZYX" ALPHABET NAT IS NATIVE. INPUT-OUTPUT SECTION. FILE-CONTROL. '
           'SELECT F ASSIGN TO "F" ORGANIZATION INDEXED RECORD KEY K COLLATING SEQUENCE OF K IS {k}.')
    expect.equal("a key collating sequence by an alphabet of literals is A.3 item 41; by NATIVE, or the program's, none",
                 [_needs(env.format(p="NAT", k="REV")), _needs(env.format(p="REV", k="NAT"))], [["A.3-41"], []])
    expect.equal("a floating-point picture or literal with a 32-digit significand or a 4-digit exponent is A.3 item 1",
                 [_needs("DATA DIVISION. WORKING-STORAGE SECTION. 01 F PIC +9.9(31)E+99."),
                  _needs("COMPUTE X = 1.5E+1000."), _needs("DATA DIVISION. WORKING-STORAGE SECTION. 01 F PIC +9.9(30)E+99.")],
                 [["A.3-1"], ["A.3-1"], []])


def case_02_the_names_are_those_of_the_editions_the_test_is_judged_at(expect):
    def names(code, *judged, defined=()):
        return T.named(T.needs(_stream(code), frozenset(defined)), judged, ELEMENTS)
    sharing, lock = "OPEN I-O SHARING WITH NO OTHER F.", "READ F WITH LOCK."
    expect.equal("at 2023 the 2023 name, which stands for the element at the older editions",
                 [names("RESUME AT NEXT STATEMENT.", "2002", "2014", "2023"), names(sharing, "2002", "2023")[-1:]], [["A.4.12"], ["A.4.7"]])
    expect.equal("at no 2023 each edition's own name, and none at an edition that requires the element",
                 [names("RESUME AT NEXT STATEMENT.", "2002", "2014"), names("RESUME AT NEXT STATEMENT.", "2002")], [["2014-A.4.11"], []])
    expect.equal("2002 lists file sharing and record locking apart",
                 [names(sharing, "2002"), names(lock, "2002"), names(sharing + lock, "2002", "2014")],
                 [["2002-B.3-24"], ["2002-B.3-28"], ["2002-B.3-24", "2002-B.3-28", "2014-A.4.6"]])
    clause = "IDENTIFICATION DIVISION. PROGRAM-ID. P. OPTIONS. ARITHMETIC IS {}."
    expect.equal("ARITHMETIC IS STANDARD is an element at 2014 alone, and STANDARD-DECIMAL is another",
                 [names(clause.format("STANDARD"), "2014", "2023"), names(clause.format("STANDARD"), "2002"),
                  names(clause.format("STANDARD-BINARY"), "2014")], [["2014-A.4.2"], [], []])
    expect.equal("the FLOAT-BINARY clause by 2014's number", names("OPTIONS. FLOAT-BINARY DEFAULT IS HIGH-ORDER-LEFT.", "2014"), ["2014-A.3-6"])
    expect.equal("the PADDING CHARACTER clause is 2002's item 9", names("SELECT F ASSIGN TO \"F\" PADDING CHARACTER IS \"*\".", "2002"),
                 ["2002-B.3-9"])
    expect.equal("a word the program defines is a name, no element's word", _needs("ADD 1 TO COMMIT.", defined=["COMMIT"]), [])


def case_03_the_header_line_is_replaced_inserted_or_removed(expect):
    fixed = ("      *>--- conformance-case\n      *> id: t\n      *> rules: [SR-1.1-1]\n      *> accept: {from: 2023}\n"
             "      *> source-format: fixed\n      *>---\n")
    expect.equal("inserted before source-format with the fixed lead",
                 T.with_requires(fixed, ["A.4.11", "A.3-15"]).split("\n")[4], "      *> requires: [A.3-15, A.4.11]")
    free = "*>--- conformance-case\n*> id: t\n*> accept: {from: 2023}\n*> requires: [A.4.2]\r\n*> source-format: free\n*>---\n"
    expect.equal("replaced by the names given, the 2023 names first and a construct row last, its line end kept",
                 T.with_requires(free, ["c-row", "2014-A.4.2", "A.3-4", "2002-B.3-9", "A.4.2"]).split("\n")[3],
                 "*> requires: [A.3-4, A.4.2, 2002-B.3-9, 2014-A.4.2, c-row]\r")
    expect.equal("no name, no line", T.with_requires(free, []), free.replace("*> requires: [A.4.2]\r\n", ""))


def case_04_the_tests_read_are_the_marked_ones_accepted_at_the_edition(expect):
    def case(id, accept, portable=False, tree="cases", requires=(), flag=()):
        return SimpleNamespace(test_id=id, accept=tuple(accept), portable=portable, tree=tree, requires=tuple(requires),
                               flag=SimpleNamespace(at=tuple(flag)) if flag else None, defined=frozenset(),
                               path=f"{tree}/F/{id}.cob", stream=_stream("RESUME AT NEXT STATEMENT."))
    cases = [case("a", ["2023"]), case("b", ["2023"], portable=True), case("c", ["2002"]), case("d", ["2023"], tree="wiseowl"),
             case("e", ["2023"], requires=["A.4.12"]), case("f", ["2014"]), case("g", ["2014"], flag=["2023"])]
    expect.equal("by default the marked tests of cases/ accepted there that omit an element",
                 [(c.test_id, m) for c, m in T.omissions(cases, "2023", ELEMENTS)], [("a", ["A.4.12"])])
    expect.equal("with every, the cleared tests too", [c.test_id for c, _ in T.omissions(cases, "2023", ELEMENTS, every=True)], ["a", "b"])
    expect.equal("a test judged at 2014 alone omits 2014's name, one flagged at 2023 too the 2023 name",
                 [(c.test_id, m) for c, m in T.omissions(cases, "2014", ELEMENTS)], [("f", ["2014-A.4.11"]), ("g", ["A.4.12"])])


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
