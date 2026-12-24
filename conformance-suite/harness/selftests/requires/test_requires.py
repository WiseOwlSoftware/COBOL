#!/usr/bin/env python3
"""requires.py on planted program text (DESIGN-conformance-suite.md §3.1 `requires`): the Annex A.4 module or Annex A.3
element a phrase belongs to, read in the statement or division that gives the phrase its meaning; a word inside a literal
is no use; the editions at which an element is optional; the header line merged or inserted; the tests read."""
import re
import sys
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


def _needs(code: str, edition: str = "2023") -> list:
    return T.needs(_stream(code), edition, OPTIONAL)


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
    expect.equal("sharing is processor-dependent at 2002 (§2002:B.3 item 24)", _needs("OPEN INPUT SHARING ALL F.", "2002"), ["A.4.7"])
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
            if name.startswith("A.3-"):
                if not m or not words(item(edition, m.group(1))) & words(item("2023", name[4:])):
                    wrong.append((name, edition, where))
            elif re.fullmatch(r"A\.4\.\d+", where):
                title = {e: re.search(rf"(?m)^#+ {re.escape(w)} (.*)$", specs[e]).group(1).lower() for e, w in ((edition, where), ("2023", name))}
                if title[edition] != title["2023"]:
                    wrong.append((name, edition, title))
    expect.equal("every item found and about the same element", wrong, [])
    expect.equal("the names are those the 2023 annexes give", set(T.ANNEX), set(generate.annex_names(specs["2023"])))
    expect.equal("each construct row the tool finds records its editions, and each such row is found",
                 set(T.CONSTRUCTS), set(OPTIONAL))


def case_06_the_tests_read_are_those_of_cases_at_their_editions(expect):
    def case(id, accept, tree="cases", requires=(), at=None):
        return SimpleNamespace(test_id=id, accept=tuple(accept), tree=tree, requires=tuple(requires), path=f"{tree}/F/{id}.cob",
                               flag=None if at is None else SimpleNamespace(at=tuple(at)), stream=_stream("RESUME AT NEXT STATEMENT."))
    cases = [case("a", ["2002", "2023"]), case("b", [], at=["2014"]), case("c", ["2002"]), case("d", ["2023"], tree="wiseowl"),
             case("e", ["2023"], requires=["A.4.12"])]
    expect.equal("a test accepted or flagged where RESUME is optional that omits it, and no test of wiseowl/",
                 [(c.test_id, m) for c, m in T.omissions(cases, OPTIONAL)], [("a", ["A.4.12"]), ("b", ["A.4.12"])])
    expect.equal("at one edition", [c.test_id for c, _ in T.omissions(cases, OPTIONAL, ["2023"])], ["a"])


def case_07_the_screen_format_of_accept_or_display_chooses_the_comparison(expect):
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


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
