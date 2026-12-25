#!/usr/bin/env python3
"""requires.py on planted program text (DESIGN-conformance-suite.md §3.1 `requires`): the Annex A.4 module or Annex A.3
element a phrase belongs to, read in the statement or division that gives the phrase its meaning; a word inside a literal
or a word the program defines is no use; the editions at which an element is optional; the header line merged or inserted;
the tests read; the detection of an exception condition, read from the checking a program enables."""
import json
import re
import sys
import tempfile
from pathlib import Path
from types import SimpleNamespace

import selftest_cases
from standard_streams import ensure_utf8

T = selftest_cases.subject(__file__)   # conformance-suite/harness/requires.py

import cobol_text  # noqa: E402  (the harness directory is on the path once the subject is loaded)
import generate  # noqa: E402
import reach  # noqa: E402


def _stream(code: str) -> str:
    return reach.stream(cobol_text.tokenize(cobol_text.read_lines(code, "free")))


#: The construct rows' `optionalIn`, as `generate.optional_constructs` reads them.
OPTIONAL = generate.optional_constructs()


def _needs(code: str, edition: str = "2023", defined=()) -> list:
    return T.needs(_stream(code), edition, OPTIONAL, frozenset(defined))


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
    expect.equal("a word the program defines is a name, no element's word", _needs("ADD 1 TO COMMIT.", defined=["COMMIT"]), [])
    expect.equal("so is a compilation variable", _needs(">>DEFINE EC-FLOW-SEARCH AS 1\nCONTINUE."), [])


def case_12_a_word_that_is_no_use_of_the_element(expect):
    """§2023:7.3.19.4 GR1, §2023:11.9.10.2, §2023:14.9.3.4 GR4."""
    expect.equal("the comment-text of a PAGE directive is no program text", [
        _needs(">>PAGE CLOSE OF UNIT 1 WITH REWIND BINARY\nCONTINUE."), _needs("CLOSE F UNIT.")], [[], ["A.3-28"]])
    expect.equal("BINARY ZEROES is a fill-character, BINARY a usage", [
        _needs("IDENTIFICATION DIVISION. PROGRAM-ID. P. OPTIONS. INITIALIZE WORKING-STORAGE TO BINARY ZEROES."),
        _needs("DATA DIVISION. WORKING-STORAGE SECTION. 01 B PIC 9 BINARY VALUE ZERO.")], [[], ["A.3-15"]])
    named = "DATA DIVISION. WORKING-STORAGE SECTION. 01 STANDARD-BINARY PIC X. 01 FLOAT-DECIMAL PIC X. PROCEDURE DIVISION. DISPLAY STANDARD-BINARY."
    expect.equal("a data item that has the word as its name", _needs(named, defined=("STANDARD-BINARY", "FLOAT-DECIMAL")), [])


def case_02_the_header_line_is_merged_or_inserted(expect):
    fixed = ("      *>--- conformance-case\n      *> id: t\n      *> rules: [SR-1.1-1]\n      *> accept: {from: 2023}\n"
             "      *> source-format: fixed\n      *>---\n")
    expect.equal("inserted before source-format with the fixed lead",
                 T.with_requires(fixed, ["A.4.11", "A.3-15"]).split("\n")[4], "      *> requires: [A.3-15, A.4.11]")
    free = "*>--- conformance-case\n*> id: t\n*> accept: {from: 2023}\n*> requires: [A.4.2]\r\n*> source-format: free\n*>---\n"
    expect.equal("merged with what the header held, in annex order, its line end kept",
                 T.with_requires(free, ["A.3-4", "A.4.2"]).split("\n")[3], "*> requires: [A.3-4, A.4.2]\r")


def case_03_the_edition_decides_whether_an_element_is_optional(expect):
    resume = "RESUME AT NEXT STATEMENT."
    expect.equal("RESUME is optional at 2014 (§2014:A.4.11) and 2023 (§2023:A.4.12) and required at 2002",
                 [_needs(resume, e) for e in ("2002", "2014", "2023")], [[], ["A.4.12"], ["A.4.12"]])
    locale = "ENVIRONMENT DIVISION. CONFIGURATION SECTION. SPECIAL-NAMES. LOCALE L IS \"en-US\"."
    expect.equal("locale support is optional from 2014 (§2014:A.4.8)",
                 [_needs(locale, e) for e in ("2002", "2014")], [[], ["A.4.9"]])
    expect.equal("the screen section is processor-dependent at 2002 (§2002:B.3 item 1) and optional from 2014",
                 [_needs("DATA DIVISION. SCREEN SECTION. 01 S.", e) for e in ("2002", "2014")], [["A.4.2"], ["A.4.2"]])
    expect.equal("file sharing and record locking are processor-dependent at 2002 (§2002:B.3 items 24 and 28)",
                 [_needs(c, "2002") for c in ("OPEN INPUT SHARING ALL F.", "READ F WITH LOCK.")], [["A.4.7"]] * 2)
    expect.equal("the SEND statement and its ADVANCING phrase (§2002:B.3 item 22) are the communication facility's row",
                 _needs("SEND C FROM A WITH EMI AFTER ADVANCING PAGE.", "2002"), ["communication-facility-removed-2014"])
    report = "DATA DIVISION. REPORT SECTION. RD R. PROCEDURE DIVISION. INITIATE R."
    expect.equal("Report Writer is an optional module at 85 (§1985:I.1.5.1), required at 2002, optional from 2014",
                 [_needs(report, e) for e in ("85", "2002", "2014")], [["A.4.11"], [], ["A.4.11"]])
    linage = "DATA DIVISION. FILE SECTION. FD F LINAGE IS 10 LINES. 01 R PIC X."
    expect.equal("LINAGE is Sequential I-O at 85 and Report Writer from 2014 (§2014:A.4.10 item 10)",
                 [_needs(linage, e) for e in ("85", "2014")], [[], ["A.4.11"]])
    packed = "DATA DIVISION. WORKING-STORAGE SECTION. 01 A PIC 9 PACKED-DECIMAL."
    expect.equal("PACKED-DECIMAL is hardware-dependent at every edition", [_needs(packed, e) for e in ("85", "2002", "2014", "2023")],
                 [["A.3-23"]] * 4)


def case_04_an_element_the_2023_annexes_do_not_name_is_its_construct_row(expect):
    expect.equal("the optional modules of 1985: Intrinsic Function, Debug, Segmentation, Communication",
                 [_needs("COMPUTE A = FUNCTION MAX (1 2).", "85"),
                  _needs("DECLARATIVES. D SECTION. USE FOR DEBUGGING ON P.", "85"),
                  _needs("PROCEDURE DIVISION. S SECTION 50. P. CONTINUE.", "85"),
                  _needs("DATA DIVISION. COMMUNICATION SECTION. CD C FOR INPUT.", "85")],
                 [["intrinsic-function-module"], ["use-for-debugging-removed-2002"], ["segment-numbers-removed-2002"],
                  ["communication-facility-removed-2014"]])
    expect.equal("the intrinsic functions are required from 2002", _needs("COMPUTE A = FUNCTION MAX (1 2).", "2002"), [])
    expect.equal("OPEN REVERSED, MULTIPLE FILE and PADDING are hardware-dependent at 85 (§1985:p.XVII-94 items 14, 7, 5)",
                 [_needs("OPEN INPUT F REVERSED.", "85"), _needs("I-O-CONTROL. MULTIPLE FILE TAPE CONTAINS F.", "85"),
                  _needs("SELECT F ASSIGN TO \"F\" PADDING CHARACTER IS \"X\".", "85")],
                 [["open-reversed-removed-2002"], ["multiple-file-tape-removed-2002"], ["padding-character-removed-2014"]])
    standard = "IDENTIFICATION DIVISION. PROGRAM-ID. P. OPTIONS. ARITHMETIC IS STANDARD."
    expect.equal("ARITHMETIC IS STANDARD is required at 2002 and optional at 2014 (§2014:A.4.2)",
                 [_needs(standard, e) for e in ("2002", "2014")], [[], ["arithmetic-standard-2002"]])


def case_05_each_annex_item_of_each_edition_states_the_element(expect):
    """Each entry of `ANNEX` names an item of its edition's text that speaks of the same element as the 2023 item: the item's
    text shares a word of the element's syntax or subject with it."""
    specs = {e: (generate.REPO / "specs" / f).read_text(encoding="utf-8") for e, f in
             (("85", "ANSI_COBOL_1985.md"), ("2002", "ISO_COBOL_2002.md"), ("2014", "ISO_COBOL_2014.md"), ("2023", "ISO_COBOL_2023.md"))}
    part = {
        "85": re.search(r"(?ms)^## 3\. <u>HARDWARE DEPENDENT LANGUAGE ELEMENT LIST.*?^## 4\. ", specs["85"]).group(0),
        "2002": re.search(r"(?ms)^#### B\.3 Processor-dependent language element list$.*?^### Annex C", specs["2002"]).group(0),
        "2014": re.search(r"(?ms)^#### A\.3 Processor-dependent language element list$.*?^#### A\.4 ", specs["2014"]).group(0),
        "2023": re.search(r"(?ms)^### A\.3 Processor-dependent language element list$.*?^### A\.4 ", specs["2023"]).group(0)}

    def item(edition, n):
        lead = rf"^\({n}\) " if edition == "85" else rf"^{n}\\\) "
        return re.search(rf"(?m){lead}(.*)$", part[edition]).group(1)

    def words(text):
        return set(re.findall(r"[A-Z0-9][A-Z0-9-]{2,}", text)) or set(re.findall(r"[a-z-]{8,}", text.lower())) - {"dependent", "capabilities", "processor"}

    wrong = []
    for name, at in T.ANNEX.items():
        for edition, where in at.items():
            m = re.fullmatch(r"(?:A\.3|B\.3|p\.XVII-9[45]) item (\d+)", where)
            if name in T.ASSUMED and name.startswith("A.1-"):
                clause, n = re.fullmatch(r"(.*) item (\d+)", where).groups()
                lists = {"85": r"(?ms)^## 2\. <u>IMPLEMENTOR.*?^## 3\. ", "2002": r"(?ms)^#### B\.1 .*?^#### B\.2 ",
                         "2014": r"(?ms)^#### A\.1 .*?^#### A\.2 ", "2023": r"(?ms)^### A\.1 .*?^### A\.2 "}
                found = re.search(lists[edition], specs[edition])
                lead = rf"^\({n}\) " if edition == "85" else rf"^{n}\\\) "
                text = re.search(rf"(?m){lead}(.*)$", found.group(0)) if found else None
                about = {T.FORMATTED: ("format clause", "representation produced"),
                         T.CODE_SET: ("open statement", "validation of fixed file attributes")}.get(name, ("record structure", "report file"))
                if text is None or any(a not in text.group(1).lower() for a in about):
                    wrong.append((name, edition, where))
            elif name.startswith("A.3-"):
                if not m or not words(item(edition, m.group(1))) & words(item("2023", name.split("-")[1])):
                    wrong.append((name, edition, where))
            elif re.fullmatch(r"A\.4\.\d+", where):
                title = {e: re.search(rf"(?m)^#+ {re.escape(w)} (.*)$", specs[e]).group(1).lower() for e, w in ((edition, where), ("2023", name))}
                if title[edition] != title["2023"]:
                    wrong.append((name, edition, title))
    expect.equal("every item found and about the same element", wrong, [])
    modules = re.findall(r"(?m)^##### (A\.4\.[0-9]+) ", specs["2014"])
    listed = {"2002": {f"B.3-{n}" for n in re.findall(r"(?m)^([0-9]+)\\\) ", part["2002"])},
              "2014": {f"A.3-{n}" for n in re.findall(r"(?m)^([0-9]+)\\\) ", part["2014"])} | set(modules)}
    expect.equal("each item of the 2002 and 2014 lists has its name, and no other item has one",
                 {e: set(T.older_names(e)) ^ listed[e] for e in ("2002", "2014")}, {"2002": set(), "2014": set()})
    expect.equal("an item 2023 does not list is named by a construct row the tool finds",
                 {n for at in T.OLDER_ONLY.values() for n in at.values()} - set(T.CONSTRUCTS), set())
    expect.equal("the names are those the 2023 annexes give", set(T.ANNEX) - set(T.ASSUMED), set(generate.annex_names(specs["2023"])))
    expect.equal("each assumed form has its item in every edition, the FORMAT clause's from 2002, the first with the clause",
                 {n: sorted(T.ANNEX[n], key=int) for n in T.ASSUMED},
                 {**dict.fromkeys(T.ASSUMED, ["85", "2002", "2014", "2023"]), T.FORMATTED: ["2002", "2014", "2023"], T.CODE_SET: ["2002", "2014", "2023"],
                  T.QUAD: ["2014", "2023"]})
    expect.equal("each construct row the tool finds records its editions, and each such row is found",
                 set(T.CONSTRUCTS), set(OPTIONAL))


def case_06_the_tests_read_are_those_of_cases_at_their_editions(expect):
    def case(id, accept, tree="cases", requires=(), at=None):
        return SimpleNamespace(test_id=id, accept=tuple(accept), tree=tree, requires=tuple(requires), path=f"{tree}/F/{id}.cob",
                               output_file=None, termination=None,
                               flag=None if at is None else SimpleNamespace(at=tuple(at)), defined=frozenset(), uses=None, stream=_stream("RESUME AT NEXT STATEMENT."))
    cases = [case("a", ["2002", "2023"]), case("b", [], at=["2014"]), case("c", ["2002"]), case("d", ["2023"], tree="wiseowl"),
             case("e", ["2023"], requires=["A.4.12"])]
    expect.equal("a test accepted or flagged where RESUME is optional that omits it, and no test of wiseowl/",
                 [(c.test_id, m) for c, m in T.omissions(cases, OPTIONAL)], [("a", ["A.4.12"]), ("b", ["A.4.12"])])
    expect.equal("at one edition", [c.test_id for c, _ in T.omissions(cases, OPTIONAL, ["2023"])], ["a"])
    ends = case("f", ["2002", "2023"], requires=["A.4.12"])
    ends.termination = "normal"
    expect.equal("a test that declares how its run unit ends needs the indication (A.3-44)", T.omitted(ends, OPTIONAL), ["A.3-44"])


def _checked(code: str, defined=()) -> list:
    return sorted(T.checked(_stream(code), frozenset(defined)))


def case_07_the_conditions_whose_detection_a_program_asks_for(expect):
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


def case_08_a_cleared_test_names_the_detection_or_is_listed_with_the_reason(expect):
    def case(id, accept, portable=True, tree="cases", requires=(), code=">>TURN EC-SIZE CHECKING ON\nCONTINUE."):
        return SimpleNamespace(test_id=id, accept=tuple(accept), portable=portable, tree=tree, requires=tuple(requires), flag=None,
                               output_file=None, termination=None,
                               defined=frozenset(), uses=None, path=f"{tree}/F/{id}.cob", stream=_stream(code))

    def problems(cases, listed=()):
        return [(c and c.test_id, m) for c, m in T.detection_problems(cases, dict.fromkeys(listed, "why"))]
    expect.equal("the element applies at 2014 and 2023; none at 2002, whose list has no such item, nor at 85",
                 [T.may_need_detection(case("a", at)) for at in (["2014", "2023"], ["2002", "2014"], ["2023"], ["2002"], ["85"], [])],
                 [True, True, True, False, False, False])
    refused = problems([case("a", ["2023"]), case("b", ["2023"], requires=["A.3-46"]), case("c", ["2023"], portable=False),
                        case("d", ["2002"]), case("e", ["2023"], tree="wiseowl"), case("f", ["2014"]), case("g", ["2023"])], ["g"])
    expect.equal("refused: the cleared tests of cases/ that neither name it nor are listed", [i for i, _ in refused], ["a", "f"])
    expect.equal("... with the name to write", ["name A.3-46 in requires" in m for _, m in refused], [True, True])
    stale = problems([case("a", ["2023"], requires=["A.3-46"]), case("b", ["2002"]), case("c", ["2023"], code="CONTINUE.")], ["a", "b", "c", "x"])
    expect.equal("a listed test that names the element, needs no entry or does not exist is refused", [i for i, _ in stale], ["a", "b", "c", None])
    expect.equal("the tool does not write it: whether the expected result needs it is the author's",
                 T.omissions([case("a", ["2023"])], OPTIONAL), [])


def case_09_the_list_of_the_tests_that_need_no_detection(expect):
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


def case_10_the_screen_format_of_accept_or_display_chooses_the_comparison(expect):
    screen = "DATA DIVISION. WORKING-STORAGE SECTION. 01 W PIC X. SCREEN SECTION. 01 S-A. 05 S-B LINE 1 COL 1 TO W. PROCEDURE DIVISION. "
    expect.equal("a DISPLAY or an ACCEPT of a name of the SCREEN SECTION is compared by result lines, a subordinate name's too",
                 [T.comparison(_stream(screen + st)) for st in ("DISPLAY S-A.", "ACCEPT S-A.", "MOVE 1 TO W ACCEPT S-B AT LINE 3.")],
                 [T.RESULT_LINES] * 3)
    expect.equal("a program with a SCREEN SECTION that shows no screen, and one with none, are compared exactly",
                 [T.comparison(_stream(code)) for code in (screen + 'DISPLAY W. DISPLAY "S-A".', screen + "ACCEPT W FROM DATE.",
                                                           "DATA DIVISION. WORKING-STORAGE SECTION. 01 S-A PIC X. PROCEDURE DIVISION. DISPLAY S-A.")],
                 [T.EXACT] * 3)
    expect.equal("a contained program's screen is read after its containing program's procedure division",
                 T.comparison(_stream("PROCEDURE DIVISION. DISPLAY W. IDENTIFICATION DIVISION. PROGRAM-ID. I. DATA DIVISION. SCREEN SECTION. "
                                      "01 S-I. 05 LINE 1 VALUE SPACE. PROCEDURE DIVISION. DISPLAY S-I. END PROGRAM I.")), T.RESULT_LINES)


def _file(name: str, external: str, clause: str = "") -> tuple[str, str]:
    return f"SELECT {name} ASSIGN TO {external}. ", f"FD {name}{clause}. " + ("" if "REPORT" in clause else f"01 {name}-R PIC X. ")


def _program(*files: tuple[str, str], code: str = "") -> str:
    return ("IDENTIFICATION DIVISION. PROGRAM-ID. P. ENVIRONMENT DIVISION. INPUT-OUTPUT SECTION. FILE-CONTROL. " + "".join(s for s, _ in files)
            + "DATA DIVISION. FILE SECTION. " + "".join(d for _, d in files) + "PROCEDURE DIVISION. P1. " + code)


def case_11_a_report_file_read_back_assumes_its_record_structure(expect):
    """§2023:13.4.5.4 GR4, §2014:13.4.4.3 GR4, §2002:13.3.4.3 GR4, §1985:XIII.3.2.4 GR2: the implementor defines it."""
    report = _file("PRT", '"r.txt"', " REPORT IS R")
    back, other = _file("CHK", '"R.TXT"'), _file("CHK", '"s.txt"')

    def assumed(*programs, compared=None):
        return T.READ_BACK in T.needs(_stream(" ".join(programs)), "85", OPTIONAL, frozenset(), compared)

    expect.equal("the physical file of a report file opened INPUT or I-O under another file description entry, also after an OUTPUT phrase",
                 [assumed(_program(report, back, code=c)) for c in ("OPEN INPUT CHK.", "OPEN I-O CHK.", "OPEN OUTPUT Q INPUT Z CHK.")], [True] * 3)
    expect.equal("not when that entry is another physical file's, a report file's too, or is only written",
                 [assumed(_program(report, other, code="OPEN INPUT CHK.")),
                  assumed(_program(report, _file("CHK", '"r.txt"', " REPORTS ARE S"), code="OPEN INPUT CHK.")),
                  assumed(_program(report, back, code="OPEN INPUT Z OUTPUT CHK.")), assumed(_program(report, back, code="CLOSE CHK."))],
                 [False] * 4)
    expect.equal("the USING phrase of SORT or MERGE reads it; the GIVING phrase writes it",
                 [assumed(_program(report, back, code=c)) for c in ("SORT S ASCENDING KEY K USING CHK GIVING Z.", "MERGE S KEY K USING Z CHK GIVING Q.",
                                                                    "SORT S ASCENDING KEY K USING Z GIVING CHK.")], [True, True, False])
    expect.equal("a second program of the compilation group reads it, each file-name of its own program",
                 [assumed(_program(report), _program(_file("PRT", '"r.txt"'), code="OPEN INPUT PRT.")),
                  assumed(_program(report), _program(_file("PRT", '"s.txt"'), code="OPEN INPUT PRT."))], [True, False])
    by_item = "SELECT CHK ASSIGN USING N. ", "FD CHK. 01 C PIC X. "
    expect.equal("ASSIGN USING names it by the literals the program gives the data item",
                 [assumed(_program(report, by_item, code=c)) for c in ('MOVE "r.txt" TO N. OPEN INPUT CHK.', 'MOVE "s.txt" TO N. OPEN INPUT CHK.')]
                 + [assumed(_program(report, by_item, code="OPEN INPUT CHK.").replace("PROCEDURE", 'WORKING-STORAGE SECTION. 01 N PIC X(9) VALUE "r.txt". PROCEDURE', 1))],
                 [True, False, True])
    expect.equal("the harness reads it where the test declares it as its output file",
                 [assumed(_program(report), compared=f) for f in ("R.TXT", "s.txt", None)], [True, False, False])
    expect.equal("at every edition, before the other elements", [T.needs(_stream(_program(report, back, code="OPEN INPUT CHK.")), e, OPTIONAL)
                                                                for e in ("85", "2002", "2014", "2023")],
                 [["A.1-159", "A.4.11"], ["A.1-159"], ["A.1-159", "A.4.11"], ["A.1-159", "A.4.11"]])
    expect.equal("the form feed of a page is the author's to state, and stands after it",
                 T.with_requires("*> requires: [A.4.11, A.1-159-page]\n*> source-format: free\n", ["A.1-159"]).split("\n")[0],
                 "*> requires: [A.1-159, A.1-159-page, A.4.11]")
    case = SimpleNamespace(test_id="a", accept=("85",), tree="cases", requires=("A.4.11",), path="cases/F/a.cob", flag=None, defined=frozenset(), uses=None,
                           stream=_stream(_program(report)), output_file=("r.txt", "a.exp"), termination=None)
    expect.equal("a test that declares it as its output file and does not state the assumption", T.omitted(case, OPTIONAL), ["A.1-159"])


def case_12_a_file_with_a_format_clause_read_without_it_assumes_its_representation(expect):
    """§2023:13.18.24.4 GR10, §2014:13.18.24.3 GR10, §2002:13.16.22.3 GR10: the implementor specifies it."""
    formatted = _file("F", '"f.txt"', " FORMAT CHARACTER DATA")
    raw, other = _file("B", '"F.TXT"'), _file("B", '"g.txt"')
    expect.equal("the file read under an entry with no FORMAT clause, at each edition that has the clause",
                 [T.needs(_stream(_program(formatted, raw, code="OPEN INPUT B.")), e, OPTIONAL) for e in ("2002", "2014", "2023")],
                 [["A.1-84"], ["A.1-84", "A.4.8"], ["A.1-84", "A.4.8"]])
    expect.equal("not when it is read under its own entry or under one with the clause, or when the other entry is of another file",
                 [T.FORMATTED in T.needs(_stream(p), "2023", OPTIONAL) for p in (
                     _program(formatted, raw, code="OPEN INPUT F."), _program(formatted, other, code="OPEN INPUT B."),
                     _program(formatted, _file("B", '"f.txt"', " FORMAT CHARACTER DATA"), code="OPEN INPUT B."))], [False] * 3)


def case_13_a_printed_file_read_back_assumes_the_form_of_an_advance(expect):
    """§2023:14.9.51.4 GR25, §2014:14.9.47.3 GR22, §2002:14.8.47.3 GR21: "If the physical file does not support vertical
    positioning, the ADVANCING and END-OF-PAGE phrases are ignored"."""
    page, plain = _file("P", '"p.txt"', " LINAGE 3 LINES"), _file("P", '"p.txt"')
    back, other = _file("B", '"P.TXT"'), _file("B", '"q.txt"')
    line, both = [T.LINE_ADVANCE], [T.LINE_ADVANCE, T.PAGE_ADVANCE]

    def assumed(*programs, compared=None, edition="2023"):
        return [n for n in T.needs(_stream(" ".join(programs)), edition, OPTIONAL, frozenset(), compared) if n in T.ASSUMED]

    write = "WRITE P-R AFTER ADVANCING 2 LINES. "
    expect.equal("a file with a LINAGE clause, and one written with BEFORE or AFTER ADVANCING, by its record or by WRITE FILE",
                 [assumed(_program(page, back, code="WRITE P-R. OPEN INPUT B."))]
                 + [assumed(_program(plain, back, code=c + " OPEN INPUT B.")) for c in (
                     write, "WRITE P-R FROM X BEFORE 1 LINE.", "WRITE FILE P FROM X AFTER 1 LINE.", "WRITE P-R OF P AFTER 1 LINE.")], [line] * 5)
    expect.equal("at every edition", [assumed(_program(plain, back, code=write + "OPEN INPUT B."), edition=e) for e in ("85", "2002", "2014", "2023")],
                 [line] * 4)
    expect.equal("the harness reads it where the test declares it as its output file", assumed(_program(plain, code=write), compared="p.txt"), line)
    expect.equal("not a file written without the phrase, a printed file no other entry reads, one another file is printed beside, or one that is not read",
                 [assumed(p) for p in (
                     _program(plain, back, code="WRITE P-R. OPEN INPUT B."), _program(plain, code=write + "OPEN INPUT P."),
                     _program(plain, other, code=write + "OPEN INPUT B."), _program(plain, back, code=write + "OPEN OUTPUT B."),
                     _program(plain, back, other[:1] + ("FD C. 01 C-R PIC X. ",), code="WRITE C-R AFTER 1 LINE. OPEN INPUT B."))], [[]] * 5)
    expect.equal("ADVANCING PAGE assumes the form of a page advance too, except with a LINAGE clause, where the next logical page is lines away",
                 [assumed(_program(f, back, code="WRITE P-R AFTER ADVANCING PAGE. OPEN INPUT B.")) for f in (plain, page)], [both, line])
    expect.equal("a report file is not one, and its form is another name's",
                 assumed(_program(_file("P", '"p.txt"', " REPORT IS R"), back, code="OPEN INPUT B.")), [T.READ_BACK])
    expect.equal("the names stand after their element", sorted(["A.3-38", "A.3-37-page", "A.3-37", "A.3-37-line", "A.1-159"], key=T.annex_order),
                 ["A.1-159", "A.3-37", "A.3-37-line", "A.3-37-page", "A.3-38"])


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
