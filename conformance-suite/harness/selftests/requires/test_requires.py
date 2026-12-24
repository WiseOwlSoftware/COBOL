#!/usr/bin/env python3
"""requires.py on planted program text (DESIGN-conformance-suite.md §3.1 `requires`): the optional module or
processor-dependent element a phrase belongs to, read in the statement or division that gives the phrase its meaning; a word
inside a literal or a word the program defines is no use; the names a header holds at the test's editions; the header line
replaced, inserted or removed; the tests read (the marked ones judged at the edition); the detection of an exception
condition, read from the checking a program enables; the element a cleared test uses and does not name."""
import json
import sys
import tempfile
from pathlib import Path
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
    item = "DATA DIVISION. WORKING-STORAGE SECTION. 01 A PIC 9 {}."
    expect.equal("the clauses of a validation entry (§2023:13.16 format 4) are VALIDATE (A.4.14 items 1, 4, 5, 7, 8)",
                 [_needs(item.format(c)) for c in ("CLASS IS NUMERIC", "INVALID WHEN B = 1", "PRESENT WHEN B = 1", "OCCURS 3 VARYING I FROM 1",
                                                   ". 88 VALUES 1 2 ARE VALID", ". 88 C VALUE 1 WHEN SET TO FALSE 2")], [["A.4.14"]] * 5 + [[]])
    expect.equal("... and in a report section Report Writer (A.4.11 items 14 and 20)",
                 _needs("DATA DIVISION. REPORT SECTION. RD R. 01 G TYPE DETAIL PRESENT WHEN B = 1. 02 COLUMN 1 OCCURS 2 VARYING I SOURCE I."),
                 ["A.4.11"])
    expect.equal("RECORD IS VARYING, the CLASS specifier of the repository and an END CLASS marker are core",
                 [_needs("DATA DIVISION. FILE SECTION. FD F RECORD IS VARYING DEPENDING ON N."),
                  _needs("DATA DIVISION. WORKING-STORAGE SECTION. 01 A PIC 9. END CLASS C. PROGRAM-ID. P. ENVIRONMENT DIVISION. "
                         "CONFIGURATION SECTION. REPOSITORY. CLASS C.")], [[], []])
    expect.equal("the division is that of each program of a compilation group",
                 _needs("PROGRAM-ID. P. DATA DIVISION. WORKING-STORAGE SECTION. 01 A PIC 9. PROCEDURE DIVISION. STOP RUN. END PROGRAM P. "
                        "PROGRAM-ID. Q. DATA DIVISION. WORKING-STORAGE SECTION. 01 A PIC 9 DEFAULT 9."), ["A.4.14"])
    expect.equal("FUNCTION STANDARD-COMPARE is A.3 item 25 and A.4.9 item 11",
                 _needs("MOVE FUNCTION STANDARD-COMPARE (A B) TO C."), ["A.3-25", "A.4.9"])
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
    expect.equal("so is a compilation variable", _needs(">>DEFINE EC-FLOW-SEARCH AS 1\nCONTINUE."), [])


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


def case_04_the_tests_read_are_the_marked_ones_judged_at_the_edition(expect):
    def case(id, accept, portable=False, tree="cases", requires=(), flag=()):
        return SimpleNamespace(test_id=id, accept=tuple(accept), portable=portable, tree=tree, requires=tuple(requires),
                               flag=SimpleNamespace(at=tuple(flag)) if flag else None, defined=frozenset(),
                               path=f"{tree}/F/{id}.cob", stream=_stream("RESUME AT NEXT STATEMENT."))
    cases = [case("a", ["2023"]), case("b", ["2023"], portable=True), case("c", ["2002"]), case("d", ["2023"], tree="wiseowl"),
             case("e", ["2023"], requires=["A.4.12"]), case("f", ["2014"]), case("g", ["2014"], flag=["2023"])]
    expect.equal("by default the marked tests of cases/ accepted or flagged there that omit an element",
                 [(c.test_id, m) for c, m in T.omissions(cases, "2023", ELEMENTS)], [("a", ["A.4.12"]), ("g", ["A.4.12"])])
    expect.equal("with every, the cleared tests too", [c.test_id for c, _ in T.omissions(cases, "2023", ELEMENTS, every=True)], ["a", "b", "g"])
    expect.equal("a test judged at 2014 alone omits 2014's name, one flagged at 2023 too the 2023 name",
                 [(c.test_id, m) for c, m in T.omissions(cases, "2014", ELEMENTS)], [("f", ["2014-A.4.11"]), ("g", ["A.4.12"])])


def _checked(code: str, defined=()) -> list:
    return sorted(T.checked(_stream(code), frozenset(defined)))


def case_05_the_conditions_whose_detection_a_program_asks_for(expect):
    expect.equal("a TURN directive that enables checking, its ON optional, each name of it",
                 [_checked(">>TURN EC-BOUND-SUBSCRIPT EC-SIZE CHECKING ON\nCONTINUE."), _checked(">>TURN EC-ALL CHECKING\nCONTINUE."),
                  _checked(">>TURN EC-SIZE CHECKING ON WITH LOCATION\nCONTINUE.")], [["EC-BOUND-SUBSCRIPT", "EC-SIZE"], ["EC-ALL"], ["EC-SIZE"]])
    expect.equal("a TURN directive that disables checking asks for none", _checked(">>TURN EC-SIZE CHECKING OFF\nCONTINUE."), [])
    expect.equal("a WHEN phrase of an exception-checking PERFORM enables checking for its names (§2023:14.9.28.4 GR14)",
                 _checked("PERFORM COMPUTE A = B WHEN EC-SIZE EC-DATA DISPLAY \"E\" END-PERFORM."), ["EC-DATA", "EC-SIZE"])
    expect.equal("a USE procedure alone enables none", _checked("USE AFTER EXCEPTION CONDITION EC-SIZE."), [])
    turn = ">>TURN {} CHECKING ON\n"
    expect.equal("a condition a RAISE statement or a RAISING phrase raises by name is not detected",
                 [_checked(turn.format("EC-SIZE-OVERFLOW") + "RAISE EXCEPTION EC-SIZE-OVERFLOW."),
                  _checked(turn.format("EC-SIZE-OVERFLOW") + "GOBACK RAISING EXCEPTION EC-SIZE-OVERFLOW."),
                  _checked(turn.format("EC-OO-EXCEPTION") + "GOBACK RAISING OB.")], [[], [], []])
    expect.equal("the RAISING phrase of a procedure division header raises none",
                 _checked(turn.format("EC-SIZE-OVERFLOW") + "PROCEDURE DIVISION RAISING EC-SIZE-OVERFLOW. GOBACK RAISING LAST EXCEPTION."),
                 ["EC-SIZE-OVERFLOW"])
    expect.equal("EC-USER and an implementor's condition are no matter of detection", _checked(turn.format("EC-USER-A EC-IMP-B EC-SIZE-IMP")), [])
    expect.equal("a condition the I-O status gives is not either, and EC-I-O without LINAGE names those alone",
                 [_checked(turn.format("EC-I-O-AT-END EC-I-O") + "READ F."), _checked("FD F LINAGE 5. " + turn.format("EC-I-O") + "WRITE R.")],
                 [[], ["EC-I-O"]])


def case_06_a_cleared_test_names_the_detection_or_is_listed_with_the_reason(expect):
    elements = annex_elements.Elements(frozenset({"A.3-46"}), {"2002": {}, "2014": {"A.3-40": "A.3-46"}})

    def case(id, accept, portable=True, tree="cases", requires=(), flag=(), code=">>TURN EC-SIZE CHECKING ON\nCONTINUE."):
        return SimpleNamespace(test_id=id, accept=tuple(accept), portable=portable, tree=tree, requires=tuple(requires),
                               flag=SimpleNamespace(at=tuple(flag)) if flag else None, defined=frozenset(), path=f"{tree}/F/{id}.cob",
                               stream=_stream(code))

    def problems(cases, listed=()):
        return [(c and c.test_id, m) for c, m in T.detection_problems(cases, elements, dict.fromkeys(listed, "why"))]
    expect.equal("the name of the editions judged; none at 2002, whose list has no such item",
                 [T.detection_names(case("a", at, flag=flag), elements) for at, flag in
                  ((["2014", "2023"], ()), (["2002", "2014"], ()), (["2014"], ["2023"]), (["2002"], ["2023"]), (["2002"], ()))],
                 [["A.3-46"], ["2014-A.3-40"], ["A.3-46"], [], []])
    refused = problems([case("a", ["2023"]), case("b", ["2023"], requires=["A.3-46"]), case("c", ["2023"], portable=False),
                        case("d", ["2002"]), case("e", ["2023"], tree="wiseowl"), case("f", ["2014"]), case("g", ["2023"])], ["g"])
    expect.equal("refused: the cleared tests of cases/ that neither name it nor are listed", [i for i, _ in refused], ["a", "f"])
    expect.equal("... with the name to write", ["name A.3-46 in requires" in refused[0][1], "name 2014-A.3-40 in requires" in refused[1][1]],
                 [True, True])
    stale = problems([case("a", ["2023"], requires=["A.3-46"]), case("b", ["2002"]), case("c", ["2023"], code="CONTINUE.")], ["a", "b", "c", "x"])
    expect.equal("a listed test that names the element, needs no entry or does not exist is refused", [i for i, _ in stale], ["a", "b", "c", None])
    expect.equal("the tool proposes the element for a test that is not listed",
                 [(c.test_id, m) for c, m in T.omissions([case("a", ["2023"]), case("g", ["2023"])], "2023", elements, True, ["g"])],
                 [("a", ["A.3-46"])])


def case_07_the_list_of_the_tests_that_need_no_detection(expect):
    with tempfile.TemporaryDirectory() as d:
        path = Path(d) / "listed.json"
        path.write_text(json.dumps({"r1": ["a", "b"], "r2": ["c"]}), encoding="utf-8")
        expect.equal("test id to reason", T.load_not_detected(path), {"a": "r1", "b": "r1", "c": "r2"})
        path.write_text(json.dumps({"r1": ["a"], "r2": ["a"]}), encoding="utf-8")
        try:
            T.load_not_detected(path)
            twice = None
        except ValueError as e:
            twice = "twice" in str(e)
        expect.equal("a test listed twice is refused", twice, True)


def case_08_a_cleared_test_names_each_element_its_text_uses(expect):
    def case(id, accept, portable=True, tree="cases", requires=(), flag=(), code="RESUME AT NEXT STATEMENT. READ F WITH LOCK."):
        return SimpleNamespace(test_id=id, accept=tuple(accept), portable=portable, tree=tree, requires=tuple(requires),
                               flag=SimpleNamespace(at=tuple(flag)) if flag else None, defined=frozenset(), path=f"{tree}/F/{id}.cob",
                               stream=_stream(code))

    def problems(cases, baseline):
        return [(c and c.test_id, m) for c, m in T.naming_problems(cases, ELEMENTS, baseline)]
    both = ["A.4.7", "A.4.12"]
    refused = problems([case("a", ["2023"], requires=["A.4.7"]), case("b", ["2023"], requires=both), case("c", ["2023"], portable=False),
                        case("d", ["2023"], tree="wiseowl"), case("e", [], flag=["2023"]), case("f", ["2023"], code="CONTINUE.")], {})
    expect.equal("refused: the cleared tests of cases/ accepted or flagged somewhere that omit a name", [i for i, _ in refused], ["a", "e"])
    expect.equal("... with the names", ["uses A.4.12, which" in refused[0][1], "uses A.4.7, A.4.12, which" in refused[1][1]], [True, True])
    cases = [case("a", ["2023"]), case("b", ["2023"], requires=["A.4.7"]), case("c", ["2023"], requires=both)]
    exact = {"a": both, "b": ["A.4.12"]}
    expect.equal("the baseline holds exactly what is omitted", problems(cases, exact), [])
    stale = {"a": ["A.4.12"], "b": both, "c": both, "x": both}
    expect.equal("a name the baseline lacks, one it has too many and an entry of no cleared test are refused",
                 [i for i, _ in problems(cases, stale)], ["a", "b", "c", None])
    expect.equal("pruning takes out what is named and adds nothing", T.pruned(cases, ELEMENTS, stale), {"a": ["A.4.12"], "b": ["A.4.12"]})
    with tempfile.TemporaryDirectory() as d:
        (Path(d) / "harness").mkdir()
        path = Path(d) / "harness" / T.BASELINE.name
        expect.equal("no file, no entry", T.load_baseline(path), {})
        path.write_text(json.dumps(stale), encoding="utf-8")
        T.main(["--prune-baseline"], lambda: (cases, ELEMENTS), Path(d))
        expect.equal("--prune-baseline writes it", T.load_baseline(path), {"a": ["A.4.12"], "b": ["A.4.12"]})
        (Path(d) / "cases" / "F").mkdir(parents=True)
        for i in ("a", "b"):
            (Path(d) / f"cases/F/{i}.cob").write_bytes(b"*> source-format: free\n")
        T.main(["--prune-baseline", "--apply"], lambda: (cases, ELEMENTS), Path(d))
        expect.equal("with --apply the headers hold the names and no entry is left",
                     [(Path(d) / f"cases/F/{i}.cob").read_bytes().split(b"\n")[0] for i in ("a", "b")] + [T.load_baseline(path)],
                     [b"*> requires: [A.4.12]", b"*> requires: [A.4.7, A.4.12]", {}])


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
