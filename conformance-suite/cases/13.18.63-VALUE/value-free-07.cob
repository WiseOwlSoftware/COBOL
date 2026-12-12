*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb97-value-edited-truncation
*> rules: [SR-13.18.63.3-3, SR-13.18.63.3-6]
*> portable: unverified
*>---
      *> ISO 1989:2023 13.18.63.3 SR6: a numeric-edited item's numeric VALUE literal converts per the MOVE rules
      *> "such that no truncation of digits or sign is required", and SR3 admits a signed literal only for "a
      *> numeric-edited data item with a representation of a sign": 12345 does not fit ZZ9.99 (three integer
      *> positions), 123.456 loses a decimal, -5 has no sign position in ZZ9.99, and 12345 exceeds the scaled
      *> range of ZZZPP (COBOL1625 for each; kb/Work PB97 - before it every one compiled silently).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB97NVT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NE1 PIC ZZ9.99 VALUE 12345.
       01 NE2 PIC ZZ9.99 VALUE 123.456.
       01 NE3 PIC ZZ9.99 VALUE -5.
       01 NE4 PIC ZZZPP VALUE 12345.
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb558-condition-name-in-report-section
*> rules: [SR-13.18.63.3-30]
*> portable: unverified
*>---
*> ISO 1989:2023 13.18.63.3 SR30 - "Condition-name and content-validation formats shall not be specified in
*> the report section." This is the WITNESS for that rule, and the rule is enforced as a CONSEQUENCE of two
*> others rather than by a screen of its own: SR33 confines formats 3 and 5 to a level-number of 88, and
*> 13.18.33.3 SR4 - "Report group description entries that are subordinate to an RD entry shall have
*> level-numbers with the values 1 through 49" - refuses 88 in this section (COBOL1746, LevelNumberPass).
*> The conjunction is exact, so writing a third screen would report the same line twice.
*> kb/Work PB558 measured the hole this closes: the report-entry walk had no level-88 arm, so the entry was
*> neither rejected nor registered but DROPPED, and a program that went on to reference the condition-name
*> compiled and then aborted at RUN time with a not-implemented exception. PB485 (14d0b9d93, 2026-09-05) gave
*> the level-number a domain and closed it; this test is what keeps it closed.
*> No edition changes the rule - Annex E carries no 2023 change to SR30 or to SR4, and neither screen has a
*> version predicate - so all four editions reject.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB558RPT88.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRT ASSIGN TO "pb558rpt88.txt".
DATA DIVISION.
FILE SECTION.
FD PRT REPORT IS R1.
WORKING-STORAGE SECTION.
01 W PIC 9 VALUE 3.
REPORT SECTION.
RD R1.
01 DT TYPE DETAIL.
   88 D-ON VALUE "X".
   05 LINE 1.
      10 PIC 9 SOURCE W.
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT PRT
    INITIATE R1
    GENERATE DT
    TERMINATE R1
    CLOSE PRT
    STOP RUN.
*>--- test
*> id: pb556-value-through-at-non-88
*> rules: [SR-13.18.63.3-30, SR-13.18.63.3-33]
*> portable: unverified
*>---
*> ISO 1989:2023 13.18.63.3 SR33 - "Formats 3 and 5 may be specified only when the level-number of the
*> subject of the entry is 88." The THROUGH phrase is written only in those two formats (13.18.63.2), so a
*> level-01 entry carrying one is nonconforming source and shall be diagnosed at compile time (COBOL2167).
*> No edition changes this: Annex E carries no 2023 change to SR33 and the screen has no version predicate,
*> so all four editions reject.
*> MEASURED BEFORE the screen: the grammar admits every VALUE format through one rule (formats 3 and 5 share
*> their literal/THROUGH list), and the binder took `valueItem.GetText()` - so this program reached the code
*> generator with the raw text `1THRU5` as a NUMERIC initializer and failed the whole compilation with Roslyn
*> `CS1002: ; expected` plus two CS1519s. A syntax-rule violation is a compile-time reject, never a backend
*> failure. Its silent twin is pb556-value-through-at-non-88-alphanumeric.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB556THRU01.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC 9 VALUE 1 THRU 5.
PROCEDURE DIVISION.
MAIN.
    DISPLAY X
    STOP RUN.
*>--- test
*> id: pb695_value_false_optional_words
*> rules: [SR-13.18.63.3-31, FMT-13.18.63.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> !! THE VALUE CLAUSE'S FORMAT-3 OPTIONAL WORDS, AND ITS TWO TRAILING BRACKETS IN PRINTED ORDER
      *> (kb/Work PB695 family 2 - the sibling sweep, invisible to the optional-word audit because a word
      *> REQUIRED INSIDE an optional group never reaches its candidate list).
      *> ISO 13.18.63.2 format 3, read off the printed page (PDF p546 / folio 516):
      *>     { VALUE IS | VALUES ARE } { literal-2 [ {THROUGH|THRU} literal-3 ] } ... [ IN alphabet-name-1 ]
      *>     [ WHEN SET TO FALSE IS literal-4 ]
      *> The only rules on that bracket sit under FALSE (x 228.02-255.10, 92% cover); WHEN, SET, TO and IS
      *> carry none, and the transcription's own figure note says the same. 8.3.2.4.3 therefore makes
      *> `88 CN VALUE 1 FALSE 0` the same clause as `88 CN VALUE 1 WHEN SET TO FALSE 0`.
      *> The SECOND defect the same measurement found: the printed format ends `... [ IN alphabet-name-1 ]`
      *> and puts `[ WHEN SET TO FALSE IS literal-4 ]` on the LINE AFTER it (format 5 likewise brackets IN
      *> before its {IS INVALID | ARE VALID} tail), and the grammar had the two the other way round - so
      *> `VALUE 1 IN AL1 WHEN SET TO FALSE 0`, the PRINTED spelling, was a COBOL0001 while an order no
      *> format prints was accepted. 5.2.6.2 makes bracket order part of the format.
      *> Expected values. 8.8.4.5.1 tests a conditional variable "to determine whether or not its value is
      *> equal to one of the values associated with condition-name-1", so with C1 = 1 both
      *> CN-BARE and CN-ORDER are true and CN-RANGE (2 THRU 3) is false; with C1 = 3 CN-RANGE is true and
      *> CN-BARE is false. Literal-4 is the value 13.18.63.4 GR20 places in the conditional variable for
      *> `SET condition-name TO FALSE`. Only its SPELLING is under test HERE - the GR20 store itself is
      *> conformance-suite/cases/13.18.63-VALUE/pb555_value_false_phrase's subject (kb/Work PB555, which bound literal-4;
      *> this file predates that and used to say the phrase was accepted-inert). The three literal-4 values
      *> written below are all OUTSIDE their condition's VALUE set, so 13.18.63.3 SR27 is satisfied and this
      *> program stays a POSITIVE case: 0 against VALUE 1, 0 against VALUES 2 THRU 3, "Z" against
      *> "A" THRU "C".
      *> CN-ORDER's subject is C2, NOT C1, and its operand is an ALPHANUMERIC THROUGH RANGE, because
      *> 13.18.63.3 SR31 admits the IN phrase "only when the literals specified in the THROUGH phrase are
      *> of class alphanumeric or national" (kb/Work PB890). This line used to read
      *> `88 CN-ORDER VALUE 1 IN AL1 WHEN SET TO FALSE 0.` -- a numeric SINGLETON with IN, which the rule
      *> excludes twice over -- and a guard in DataBinder.BindCondition skipped the screen to keep it
      *> green. The BRACKET ORDER this program exists to pin is unchanged: IN alphabet-name-1 first, the
      *> WHEN SET TO FALSE bracket second. ORDER1 is still `yes` and the expectation is DERIVED, not
      *> measured: AL1 IS STANDARD-1, so 14.7.8 GR2 orders "A" < "B" < "C" and C2 = "B" is inside the
      *> range; SR26's ascending-endpoint requirement is satisfied by the same ordering.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB695VALFW.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL1 IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  C1              PIC 9 VALUE 1.
           88  CN-BARE     VALUE 1 FALSE 0.
           88  CN-RANGE    VALUES ARE 2 THRU 3 FALSE 0.
       01  C2              PIC X VALUE "B".
           88  CN-ORDER    VALUE "A" THRU "C" IN AL1 WHEN SET TO FALSE "Z".
       PROCEDURE DIVISION.
       MAIN-P.
           IF CN-BARE DISPLAY "BARE1=yes" ELSE DISPLAY "BARE1=no" END-IF
           IF CN-RANGE DISPLAY "RANGE1=yes" ELSE DISPLAY "RANGE1=no" END-IF
           IF CN-ORDER DISPLAY "ORDER1=yes" ELSE DISPLAY "ORDER1=no" END-IF
           MOVE 3 TO C1
           IF CN-BARE DISPLAY "BARE3=yes" ELSE DISPLAY "BARE3=no" END-IF
           IF CN-RANGE DISPLAY "RANGE3=yes" ELSE DISPLAY "RANGE3=no" END-IF
           DISPLAY "DONE"
           GOBACK.
END PROGRAM PB695VALFW.
*>--- test
*> id: pb890-value-alphabet-without-through
*> rules: [SR-13.18.63.3-31, FMT-13.18.63.2]
*> portable: unverified
*>---
*> kb/Work PB890 - ISO 1989:2023 13.18.63.3 SR31, first sentence: "Alphabet-name-1 may be specified only
*> when the literals specified in the THROUGH phrase are of class alphanumeric or national."
*> With no THROUGH phrase written anywhere in the clause there are no "literals specified in the THROUGH
*> phrase", so the permission the words "only when" grant is never satisfied and alphabet-name-1 may not be
*> written. This is a SYNTAX rule: it constrains what may be WRITTEN, whether or not the phrase would have
*> an effect at run time. The counter-argument the compiler used to carry - that the phrase is "inert, not
*> erroneous" over a value LIST, because 8.8.4.5.3 GR2 compares singletons under the PROGRAM collating
*> sequence and the IN phrase never reaches them - is a GENERAL-RULE answer to a SYNTAX-RULE question.
*> MEASURED before the fix: this program compiled clean and ran (rc 0). The guard that skipped the screen
*> existed to keep conformance-suite/cases/13.18.63-VALUE/pb695_value_false_optional_words green, whose line 35 was
*> `88 CN-ORDER VALUE 1 IN AL1 WHEN SET TO FALSE 0.` - a NUMERIC singleton with IN, which SR31 excludes
*> twice over. That golden's operand is now a conforming alphanumeric THROUGH range and the guard is gone.
*> EDITION-INVARIANT: no edition of the clause has ever printed the IN phrase without the THROUGH phrase it
*> orders, and Annex E records no change; MEASURED rejected at all four.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPB890A.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET MYALPH IS STANDARD-1.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 CV PIC X VALUE "Y".
   88 CN VALUE "Y" IN MYALPH.
PROCEDURE DIVISION.
    IF CN DISPLAY "IN" END-IF.
    STOP RUN.
*>--- test
*> id: pb556-value-through-at-non-88-alphanumeric
*> rules: [SR-13.18.63.3-33]
*> portable: unverified
*>---
*> ISO 1989:2023 13.18.63.3 SR33 - the SILENT twin of pb556-value-through-at-non-88, and the reason that one
*> is not enough: the same rule, the same screen, but an ALPHANUMERIC subject, where the glued text is a legal
*> C# string and nothing downstream objects.
*> MEASURED BEFORE the screen, at --std 2023 on this tree: the program compiled CLEAN and X held the three
*> characters `"A` - a quote, an A and a quote, i.e. the source text of `"A" THRU "C"` truncated to the
*> picture width. (The adjudication measured the same at 85, 2002 and 2014; the binder path carries no version
*> predicate either, which is why the rejection band below is all four editions.) A test that only pinned the
*> crashing numeric twin would have left this one passing.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB556THRU05.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G.
   05 X PIC XXX VALUE "A" THRU "C".
PROCEDURE DIVISION.
MAIN.
    DISPLAY X
    STOP RUN.
*>--- test
*> id: pb556-value-when-set-false-at-non-88
*> rules: [SR-13.18.63.3-33]
*> portable: unverified
*>---
*> ISO 1989:2023 13.18.63.3 SR33 - the FORMAT-3-ONLY phrase, which the THROUGH twins do not reach:
*> `WHEN SET TO FALSE IS literal-4` appears in format 3 and nowhere else (13.18.63.2; 13.18.63.4 GR20 is its
*> only general rule), so a level-01 entry carrying one is nonconforming source (COBOL2167).
*> Rejected from 2002 rather than 85 because the phrase and its SET condition-name TO FALSE statement are both
*> COBOL-2002 additions - at 85 the entry is refused earlier, by the edition band (COBOL0900), which is a
*> different rule and belongs to a different test.
*> MEASURED BEFORE the screen, at --std 2023 on this tree: the phrase was parsed and DROPPED in silence, the
*> program compiled clean and X held 1. (The adjudication measured the same at 2002 and 2014.)
IDENTIFICATION DIVISION.
PROGRAM-ID. PB556WSF01.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC 9 VALUE 1 WHEN SET TO FALSE IS 0.
PROCEDURE DIVISION.
MAIN.
    DISPLAY X
    STOP RUN.
*>--- test
*> id: pb506_report_operand_lists_2002
*> rules: [SR-13.18.63.3-34, SR-13.18.63.3-35, GR-13.18.63.4-21, GR-13.18.63.4-23]
*> accept: [2002]
*> portable: unverified
*>---
      *> THE EARLIEST EDITION AT WHICH THE OPERAND LIST CAN EXIST (kb/Work PB506).
      *> ISO §2023:13.18.63.3 SR35 (VALUE) and §2023:13.18.53.3 SR6 (SOURCE) carry no version proviso, and Annex E lists no
      *> 2014→2023 change to either; what IS edition-bound is the REPETITION VEHICLE they require — §2023:13.15.4 GR3's
      *> "a LINE or COLUMN clause with more than one operand" — and the multiple COLUMN clause, the COLUMNS/ARE
      *> spellings and the SOURCES spelling are all COBOL-2002 introductions (COBOL0900 below 2002; the
      *> version-matrix rows report-multi-column-2002 and report-multi-source-2002 pin those gates).  So COBOL-2002
      *> is the oldest edition at which a conforming multi-operand VALUE or SOURCE clause can be WRITTEN at all,
      *> and this program is the proof that it compiles and runs there — the same source as the 2023 twin's
      *> report section, with the two lists and all five VALUE-initialization shapes.
      *>
      *> WHY THIS PROGRAM DOES NOT READ THE REPORT FILE BACK, and the 2023 twin does.  The read-back needs
      *> ORGANIZATION IS LINE SEQUENTIAL, which is itself a COBOL-2023 introduction (§2023:12.4.5.10.3 GR2 — the
      *> Foreword lists it among the main changes over ISO/IEC 1989:2014), so it cannot appear in a COBOL-2002
      *> program at all (the kb/Work PB688 precedent, which removed exactly this read-back from an 85 fixture).
      *> The CONTENT assertions therefore live in conformance-suite/cases/13.18.53-SOURCE/pb506_report_value_operand_list, and what
      *> this program asserts at 2002 is that the whole construct is ACCEPTED and the report presents: the
      *> emitter's operand-cycling and VALUE-recipe paths carry no version predicate, so a divergence between the
      *> editions could only come from a gate, and a gate would show up here as a COBOL0900 rejection.
      *>
      *> DERIVATION OF THE EXPECTED OUTPUT.  One INITIATE, two GENERATEs of the same TYPE DE group, one TERMINATE;
      *> nothing is control-broken and nothing is suppressed, so the program simply reaches its final DISPLAY.
      *> Expected: GEN-1, GEN-2, DONE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB506OL02.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb506ol02.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-OL.
       WORKING-STORAGE SECTION.
       01  WS-P    PIC X(3)  VALUE "PPP".
       01  WS-Q    PIC X(3)  VALUE "QQQ".
       REPORT SECTION.
       RD  R-OL PAGE LIMIT 20 LINES.
       01  DET TYPE DE LINE PLUS 1.
           03  COLUMNS ARE 1 6 11 PIC X(3) VALUES ARE "AAA" "BBB" "CCC".
           03  COLUMNS ARE 16 21  PIC X(3) SOURCES ARE WS-P WS-Q.
           03  COLUMN 26 PIC XXBXX VALUE "AB CD".
           03  COLUMN 34 PIC X(5) JUSTIFIED RIGHT VALUE "AB".
           03  COLUMN 40 PIC ZZZ9 BLANK WHEN ZERO VALUE "0000".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R-OL.
           DISPLAY "GEN-1".
           GENERATE DET.
           DISPLAY "GEN-2".
           GENERATE DET.
           TERMINATE R-OL.
           CLOSE PRT.
           DISPLAY "DONE".
           GOBACK.
END PROGRAM PB506OL02.
*>--- test
*> id: pb506_report_operand_lists_2014
*> rules: [SR-13.18.63.3-34, SR-13.18.63.3-35, GR-13.18.63.4-23]
*> accept: [2014]
*> portable: unverified
*>---
      *> THE MIDDLE EDITION'S ARM of the operand-list rules its 2002 and 2023 twins prove
      *> (conformance-suite/cases/13.18.63-VALUE/pb506_report_operand_lists_2002,
      *>  conformance-suite/cases/13.18.53-SOURCE/pb506_report_value_operand_list; kb/Work PB506).
      *> ISO §2023:13.18.63.3 SR35 (VALUE) and §2023:13.18.53.3 SR6 (SOURCE) carry no version proviso, Annex E lists no
      *> 2014→2023 change to either, and the repetition vehicle they require — §2023:13.15.4 GR3's "a LINE or COLUMN
      *> clause with more than one operand" — has existed since COBOL-2002 along with the COLUMNS/ARE and SOURCES
      *> spellings.  So the whole construct shall compile and run at COBOL-2014 exactly as it does at 2002 and
      *> 2023, and there is no gating diagnostic to check here: nothing this program writes is edition-gated at
      *> 2014.  The binder's operand list, the SR35/SR6 screen and the emitter's cycling all carry no version
      *> predicate, so a divergence between the editions could only come from a gate — which would show up here
      *> as a COBOL0900 rejection.
      *>
      *> WHY THIS PROGRAM DOES NOT READ THE REPORT FILE BACK, and the 2023 twin does.  The read-back needs
      *> ORGANIZATION IS LINE SEQUENTIAL, which is itself a COBOL-2023 introduction (§2023:12.4.5.10.3 GR2 — the
      *> Foreword lists it among the main changes over ISO/IEC 1989:2014), so it cannot appear in a COBOL-2014
      *> program at all (the kb/Work PB688 precedent, which removed exactly this read-back from an 85 fixture).
      *> The CONTENT assertions therefore live in the 2023 twin.
      *>
      *> DERIVATION OF THE EXPECTED OUTPUT.  One INITIATE, two GENERATEs of the same TYPE DE group, one TERMINATE;
      *> nothing is control-broken and nothing is suppressed, so the program simply reaches its final DISPLAY.
      *> Expected: GEN-1, GEN-2, DONE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB506OL14.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb506ol14.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-OL.
       WORKING-STORAGE SECTION.
       01  WS-P    PIC X(3)  VALUE "PPP".
       01  WS-Q    PIC X(3)  VALUE "QQQ".
       REPORT SECTION.
       RD  R-OL PAGE LIMIT 20 LINES.
       01  DET TYPE DE LINE PLUS 1.
           03  COLUMNS ARE 1 6 11 PIC X(3) VALUES ARE "AAA" "BBB" "CCC".
           03  COLUMNS ARE 16 21  PIC X(3) SOURCES ARE WS-P WS-Q.
           03  COLUMN 26 PIC XXBXX VALUE "AB CD".
           03  COLUMN 34 PIC X(5) JUSTIFIED RIGHT VALUE "AB".
           03  COLUMN 40 PIC ZZZ9 BLANK WHEN ZERO VALUE "0000".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R-OL.
           DISPLAY "GEN-1".
           GENERATE DET.
           DISPLAY "GEN-2".
           GENERATE DET.
           TERMINATE R-OL.
           CLOSE PRT.
           DISPLAY "DONE".
           GOBACK.
END PROGRAM PB506OL14.
*>--- test
*> id: pb506-report-value-not-repeating
*> rules: [SR-13.18.63.3-35]
*> portable: unverified
*>---
      *> ISO §2023:13.18.63.3 SR35, sentence 1: "If the VALUE clause has more than one operand, the entry shall be a
      *> repeating entry or shall be subordinate to a repeating entry."  §2023:13.15.4 GR3 defines a repeating entry:
      *> "An entry that contains either an OCCURS clause or a LINE or COLUMN clause with more than one operand is
      *> said to be a repeating entry … The number of repetitions of an entry that is not a repeating entry is
      *> defined to be 1."  The entry below has a SINGLE COLUMN operand, no OCCURS and no multiple LINE clause, so
      *> it is not a repeating entry and is subordinate to none: three VALUE operands are not conforming source.
      *> Before kb/Work PB506 this compiled clean and printed `AAA` — the whole operand list was glued into the
      *> raw text `"AAA""BBB""CCC"`, whose doubled quotes the literal decoder read as escaped ones, and the PIC
      *> then truncated the result.  SR35 carries no version proviso, so it is reported at all four editions;
      *> this program writes nothing edition-gated (ONE absolute COLUMN operand is the COBOL-85 form), so
      *> COBOL2012 is the only diagnostic at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB506N1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb506n1.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-N1.
       REPORT SECTION.
       RD  R-N1 PAGE LIMIT 20 LINES.
       01  DET TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X(3) VALUE "AAA" "BBB" "CCC".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R-N1.
           GENERATE DET.
           TERMINATE R-N1.
           CLOSE PRT.
           STOP RUN.
*>--- test
*> id: pb506-report-value-operand-count
*> rules: [SR-13.18.63.3-35]
*> portable: unverified
*>---
      *> ISO §2023:13.18.63.3 SR35, sentence 2: "The number of operands of the VALUE clause shall be equal to the
      *> number of repetitions of the repeating entry or the same number multiplied by the number of repetitions
      *> of any number of successive repeating entries at higher levels than the repeating entry."  The entry
      *> below is a repeating entry — §2023:13.15.4 GR3, a COLUMN clause with more than one operand, three repetitions
      *> — and writes TWO operands.  Two is neither three nor three times the repetitions of any higher repeating
      *> entry (there are none), so the clause is not conforming source.  §2023:13.18.63.4 GR23's wrap-around sentence
      *> ("If no further operands remain, assignment begins again from the first operand") is what governs the
      *> LEGAL multi-level case SR35's "multiplied by" admits; it does not license a short list here.
      *> Before kb/Work PB506 this compiled clean and printed `AAA  AAA  AAA`, indistinguishable from the legal
      *> three-operand program.  SR35 carries no version proviso, so it is reported at all four editions; at 85
      *> the COBOL0900 introduction gate for the multiple COLUMN clause is reported ALONGSIDE it, not instead
      *> of it (the kb/Work PB505 negative-fixture precedent).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB506N2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb506n2.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-N2.
       REPORT SECTION.
       RD  R-N2 PAGE LIMIT 20 LINES.
       01  DET TYPE DE LINE PLUS 1.
           03  COLUMNS ARE 1 6 11 PIC X(3) VALUES ARE "AAA" "BBB".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R-N2.
           GENERATE DET.
           TERMINATE R-N2.
           CLOSE PRT.
           STOP RUN.
*>--- test
*> id: pb206-group-value-oversize
*> rules: [SR-13.18.63.3-4]
*> portable: unverified
*>---
      *> ISO 13.18.63.3 SR4, sentence 3: "Alphanumeric literals in the VALUE clause of an alphanumeric group
      *> item shall not exceed the size of the group item."  GZ is an alphanumeric group item (13.18.29.4 GR3;
      *> 8.5.2.1) of FOUR character positions - O1's two plus O2's two - and "ABCDEF" is six.
      *> MEASURED BEFORE THIS SCREEN (kb/Work PB206, on c86e0bf1): this program compiled CLEAN and `DISPLAY GZ`
      *> printed ABCD - the literal SILENTLY TRUNCATED, with no diagnostic.  The rule is a "shall", so the only
      *> conforming response is a compile-time rejection; a truncating store is the answer to a question the
      *> standard does not ask.  Not dialect-gated: SR4 carries this sentence at every edition, and so does its NUMERIC-EDITED sibling arm (COBOL1570, kb/Work PB4610); Annex E.2
      *> item 27 is no size change.
      *> The conforming boundary - a literal of EXACTLY the group's size, and the `ALL "literal"` form that
      *> 8.3.3.6.4 GR2 repeats and truncates BY RULE - is pinned by 85/pb206_value_size_alphanumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB206N2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GZ VALUE "ABCDEF".
          05 O1 PIC X(2).
          05 O2 PIC X(2).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY O1
           STOP RUN.
