      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5577-validate-content-stage
      *> rules: [FMT-13.18.11.2, SR-13.18.11.3-1, GR-13.18.11.4-1, GR-13.18.11.4-2, GR-13.18.11.4-3, GR-13.18.11.4-4, FMT-13.18.63.2, SR-13.18.63.3-36, SR-13.18.63.3-39, GR-13.18.63.4-24, GR-13.18.63.4-25, GR-13.18.63.4-26, GR-13.18.63.4-27, GR-13.18.63.4-28, GR-13.18.63.4-29, GR-13.16.4-4, SR-14.9.50.3-3, GR-14.9.50.4-1, GR-14.9.50.4-4, GR-14.9.50.4-5, GR-14.9.50.4-6, GR-14.9.50.4-7, GR-14.9.50.4-8, GR-14.9.50.4-9, GR-14.9.50.4-10, GR-13.18.40.4-15, GR-13.18.60.4-3, DOC-A.1-86]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *> main: yes
      *>---
      *> ISO §2023:14.9.50 VALIDATE (§2002:14.8.46, a required element
      *> at 2002), its CONTENT VALIDATION stage: the CLASS clause
      *> (§2023:13.18.11; §2002:13.16.11) and the level-88 entries written
      *> in the content-validation format (§2023:13.18.63 format 5;
      *> §2002:13.16.61 format 5). GR6 c): "Each of the operand's data
      *> items whose description contains a CLASS clause or is followed by
      *> one or more 88-level entries with the VALID or INVALID phrase is
      *> now checked ... If any data item fails any of these checks, its
      *> internal indicator is set to invalid on content." GR6 e) then
      *> sets EC-VALIDATE-FORMAT and EC-VALIDATE-CONTENT, each nonfatal.
      *> The record is 15 characters:
      *>   R-NAME X(4) CLASS ALPHABETIC-UPPER   (GR3: each character)
      *>   R-QTY  99   88 VALUES 1 THRU 50 VALID (GR23: allowed set)
      *>   R-CODE X    88 R-BAD VALUE "X" "Z" INVALID (GR24: forbidden)
      *>   R-GRP       CLASS HEXDIG over R-G1, R-G2 (CLASS GR4)
      *>   R-TAB  X OCCURS 3, 88 VALUE "A" THRU "C" VALID (each occurrence)
      *>   R-FLAG X    88 VALUES "Y" "N" VALID WHEN STRICT = 1 (GR22)
      *>   R-DEF  X(2) DEFAULT "OK", 88 VALUE "OK" VALID: all spaces
      *>          establishes the default, which the check reads
      *>          (§2023:13.18.17.4 GR1: "any subsequent reference ... uses
      *>          the default value").
      *> Expected, case by case:
      *>  1 every element valid: nothing raised.
      *>  2 "AbCD" has a lower-case letter: CONTENT.
      *>  3 60 is outside 1 THRU 50: CONTENT.
      *>  4 "7x" is not numeric, so invalid on FORMAT, and an elementary
      *>    item invalid on format is not content checked (GR5): FORMAT only.
      *>  5 "Z" is in the INVALID set: CONTENT.
      *>  6 R-G2 "G" is no HEXDIG character: CONTENT.
      *>  7 R-TAB (3) "D" is outside "A" THRU "C": CONTENT.
      *>  8 R-FLAG "Q" with STRICT = 1: CONTENT; with STRICT = 0 the entry is
      *>    ignored, so no set is defined and nothing is raised.
      *>  9 R-DEF all spaces takes its default "OK": valid; "NO": CONTENT.
      *> 10 R-QTY "7x" and R-CODE "X": FORMAT, then CONTENT (GR6 e order).
      *> 11 R-BAD names a condition, "used in the same way" as format 3
      *>    (§2023:13.16.4 GR4): IF R-BAD is true for "X".
      *> 12 checking off: the statement raises nothing.
      *> The content is never changed (GR5): case 10 displays the record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS HEXDIG IS "0" THRU "9" "A" THRU "F".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  STRICT        PIC 9 VALUE 1.
       01  REC.
           05  R-NAME    PIC X(4) CLASS IS ALPHABETIC-UPPER.
           05  R-QTY     PIC 99.
               88  VALUES 1 THRU 50 VALID.
           05  R-CODE    PIC X.
               88  R-BAD VALUE "X" "Z" IS INVALID.
           05  R-GRP     CLASS HEXDIG.
               10  R-G1  PIC X.
               10  R-G2  PIC X.
           05  R-TAB     PIC X OCCURS 3.
               88  VALUE "A" THRU "C" VALID.
           05  R-FLAG    PIC X.
               88  VALUES "Y" "N" ARE VALID WHEN STRICT = 1.
           05  R-DEF     PIC X(2) DEFAULT "OK".
               88  VALUE "OK" VALID.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-FORMAT SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE-FORMAT.
       D-F.
           DISPLAY "  EC-VALIDATE-FORMAT".
       D-CONTENT SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE-CONTENT.
       D-C.
           DISPLAY "  EC-VALIDATE-CONTENT".
       END DECLARATIVES.
       MAIN SECTION.
       M-PARA.
           >>TURN EC-VALIDATE CHECKING ON
           DISPLAY "1 valid"
           MOVE "ABCD10A01ABCYOK" TO REC
           VALIDATE REC
           DISPLAY "2 R-NAME lower case"
           MOVE "AbCD10A01ABCYOK" TO REC
           VALIDATE REC
           DISPLAY "3 R-QTY out of range"
           MOVE "ABCD60A01ABCYOK" TO REC
           VALIDATE REC
           DISPLAY "4 R-QTY not numeric"
           MOVE "ABCD7xA01ABCYOK" TO REC
           VALIDATE REC
           DISPLAY "5 R-CODE forbidden"
           MOVE "ABCD10Z01ABCYOK" TO REC
           VALIDATE REC
           DISPLAY "6 R-G2 not HEXDIG"
           MOVE "ABCD10A0GABCYOK" TO REC
           VALIDATE REC
           DISPLAY "7 R-TAB (3) out of range"
           MOVE "ABCD10A01ABDYOK" TO REC
           VALIDATE REC
           DISPLAY "8 R-FLAG strict"
           MOVE "ABCD10A01ABCQOK" TO REC
           VALIDATE REC
           DISPLAY "8 R-FLAG not strict"
           MOVE 0 TO STRICT
           VALIDATE REC
           DISPLAY "9 R-DEF spaces"
           MOVE "ABCD10A01ABCY  " TO REC
           VALIDATE REC
           DISPLAY "9 R-DEF NO"
           MOVE "ABCD10A01ABCYNO" TO REC
           VALIDATE REC
           DISPLAY "10 format and content"
           MOVE "ABCD7xX01ABCYOK" TO REC
           VALIDATE REC
           DISPLAY "10 unchanged: " REC
           DISPLAY "11 condition-name"
           IF R-BAD
               DISPLAY "R-BAD true"
           END-IF
           >>TURN EC-VALIDATE CHECKING OFF
           DISPLAY "12 checking off"
           VALIDATE REC
           DISPLAY "done"
           STOP RUN.
      *>--- test
      *> id: pb3148-validate-statement-below-2002
      *> rules: [FMT-14.9.50.2]
      *> portable: unverified
      *>---
      *> kb/Work PB3148 - the VALIDATE statement (ISO 14.9.50) is a
      *> COBOL-2002 introduction: 8.9 reserves the word VALIDATE from
      *> 2002, and COBOL-85 has no such statement. At --std 85 the
      *> statement is therefore refused BY NAME, the edition diagnostic
      *> COBOL0900 naming its introduction, as every other post-85
      *> statement is (UNLOCK, ALLOCATE, INVOKE), and with no second
      *> diagnostic of its operand beside it: the facility is not
      *> COBOL-85's. It drew a bare parse error at its operand
      *> (COBOL0307 near 'WS-REC') when the statement arm asked whether
      *> the word was reserved. The accepted control at 2002 and later is
      *> wiseowl/cases/14.9.50-VALIDATE/pb3568-validate-legal-operands-inert.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3148VB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-REC PIC X(8).
       PROCEDURE DIVISION.
       MAIN-PARA.
           VALIDATE WS-REC.
           STOP RUN.
      *>--- test
      *> id: pb5577-validate-default-overlap
      *> rules: [GR-14.9.50.4-10]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.50.4 GR10 (ISO/IEC 1989:2002 §14.8.46.3 GR10): the
      *> operand shall not contain or overlap a data item specified in a
      *> DEFAULT clause within it unless the clause follows that item's
      *> description. OV-C's DEFAULT names OV-D, described after it inside
      *> the operand OV-REC: COBOL9098 (kb/Work PB5577).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577DV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OV-REC.
          05 OV-C     PIC X DEFAULT OV-D DESTINATION L-C.
          05 OV-D     PIC X.
       01 L-C         PIC X.
       PROCEDURE DIVISION.
           VALIDATE OV-REC
           STOP RUN.
      *>--- test
      *> id: pb5577-validate-format-stage
      *> rules: [GR-14.9.50.4-2, GR-14.9.50.4-3, GR-14.9.50.4-5, GR-14.9.50.4-6, GR-14.9.50.4-7, DOC-A.1-86, FMT-14.9.50.2, GR-13.18.40.4-15, GR-13.18.40.4-19, GR-13.18.60.4-3, GR-14.9.50.4-1, GR-14.9.50.4-10, GR-14.9.50.4-4, GR-14.9.50.4-8, GR-14.9.50.4-9, SR-14.9.50.3-3]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *> main: yes
      *>---
      *> ISO §2023:14.9.50 VALIDATE (ISO/IEC 1989:2002 §14.8.46, where the facility is a required element), the FORMAT
      *> VALIDATION stage and the error indication that follows it.
      *>   GR6 a) "Each elementary data item is checked for compatibility with the PICTURE, SIGN, and USAGE clauses, as
      *>   applicable, in the item's data description. ... If any data item fails these checks, the data item's internal
      *>   indicator is set to invalid on format."
      *>   GR6 e) "If any of these internal indicators is set to invalid on format, an EC-VALIDATE-FORMAT exception
      *>   condition is set to exist." EC-VALIDATE-FORMAT is NONFATAL (Table 13), so execution continues after the
      *>   declarative (GR6: "execution continues as if the exception condition had not been set to exist").
      *>   GR5 "the content of the invalid data item does not change".
      *>   GR3 "If more than one identifier-1 is specified ... the result ... is the same as if a separate VALIDATE
      *>   statement had been written for each identifier-1 in the same order as specified".
      *>   GR7 b) "each occurrence of the data item [is] processed independently of the other occurrences"; c) an
      *>   OCCURS DEPENDING ON item's value "establishes ... the number of occurrences of the data item to be processed".
      *>   cite.py: OK  §2023:14.9.50.4 GR6  (General rules)
      *> The records are filled with a group MOVE, which stores the characters as written (the numeric items then hold
      *> their character image, §2023:14.6.9.1 group move), so a numeric item can hold a non-digit. WHY EACH LEG CAN FAIL:
      *> the expected lines name a declarative run (EC) only where a GR6 a) check fails; a validator that ignored the
      *> table, the DEPENDING count, the alphabetic item or the second identifier prints a different line count, and one
      *> that changed the content would change the DISPLAYed record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CNT       PIC 9 VALUE 2.
       01  REC-A.
           05  A-TYPE    PIC 99.
           05  A-NAME    PIC A(3).
           05  A-WEEK    PIC 99 OCCURS 3.
           05  A-VAR     PIC 9 OCCURS 1 TO 3 DEPENDING ON CNT.
       01  REC-B.
           05  B-CODE    PIC 99.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE-FORMAT.
       D-PARA.
           DISPLAY "  EC-VALIDATE-FORMAT".
       END DECLARATIVES.
       MAIN SECTION.
       M-PARA.
           >>TURN EC-VALIDATE CHECKING ON
           MOVE "12ABC010203123" TO REC-A
           DISPLAY "valid"
           VALIDATE REC-A
           DISPLAY "A-TYPE not numeric"
           MOVE "1xABC010203123" TO REC-A
           VALIDATE REC-A
           DISPLAY "A-NAME not alphabetic"
           MOVE "12AB4010203123" TO REC-A
           VALIDATE REC-A
           DISPLAY "A-WEEK(2) not numeric"
           MOVE "12ABC01x203123" TO REC-A
           VALIDATE REC-A
           DISPLAY "A-VAR(3) not numeric but past the count"
           MOVE "12ABC01020312x" TO REC-A
           VALIDATE REC-A
           DISPLAY "A-VAR(2) not numeric"
           MOVE "12ABC0102031x3" TO REC-A
           VALIDATE REC-A
           DISPLAY "one subscripted occurrence, valid"
           MOVE "12ABC01x203123" TO REC-A
           VALIDATE A-WEEK (1)
           DISPLAY "two identifiers, both invalid"
           MOVE "x1" TO REC-B
           MOVE "1xABC010203123" TO REC-A
           VALIDATE REC-A REC-B
           DISPLAY "content unchanged: " REC-A " " REC-B
           >>TURN EC-VALIDATE CHECKING OFF
           DISPLAY "checking off"
           VALIDATE REC-A
           DISPLAY "done"
           STOP RUN.
      *>--- test
      *> id: pb5577-validate-redefines-boolean
      *> rules: [GR-14.9.50.4-2, GR-14.9.50.4-6, FMT-14.9.50.2, GR-13.18.44.4-3]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *> main: yes
      *>---
      *> ISO/IEC 1989:2002 §13.16.42.3 GR3 (REDEFINES clause): "If a REDEFINES clause is specified in the data description entry for a
      *> data item subordinate to the operand of a VALIDATE statement, each definition is used by the VALIDATE statement independently
      *> of the others, subjecting the same data locations to more than one set of checks." Here F is two characters and FN redefines
      *> them as PIC 99, so "AB" passes F (any content) and fails FN's PICTURE; BT is PIC 1, a boolean item whose content shall be
      *> 0 or 1 (the class BOOLEAN, §2023:8.8.4.4.4 GR3; and the format validation stage of §2023:14.9.50.4 GR6 checks "compatibility with the PICTURE").
      *>   cite.py: OK  §2002:13.16.42.3 GR3  (General rules)
      *> WHY EACH LEG CAN FAIL: a walk that skipped the REDEFINES entry would print no line for "AB1"; one that skipped the boolean
      *> item would print none for "122"; one that stopped at the first invalid element would print two lines for "AB2".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05  F     PIC X(2).
           05  FN    REDEFINES F PIC 99.
           05  BT    PIC 1.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE-FORMAT.
       D-PARA.
           DISPLAY "  EC-VALIDATE-FORMAT".
       END DECLARATIVES.
       MAIN SECTION.
       M-PARA.
           >>TURN EC-VALIDATE-FORMAT CHECKING ON
           DISPLAY "121: valid"
           MOVE "121" TO R
           VALIDATE R
           DISPLAY "AB1: FN invalid"
           MOVE "AB1" TO R
           VALIDATE R
           DISPLAY "122: BT invalid"
           MOVE "122" TO R
           VALIDATE R
           DISPLAY "AB2: both invalid, one condition per statement"
           MOVE "AB2" TO R
           VALIDATE R
           DISPLAY "done"
           STOP RUN.
      *>--- test
      *> id: pb5577-validate-no-checked-element
      *> rules: [GR-14.9.50.4-4]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *> main: yes
      *>---
      *> ISO §2023:14.9.50.4 GR4: each stage is executed in order; an operand none of whose elements has a stage-one check
      *> (all alphanumeric) leaves every stage with nothing to do, so the statement compiles, raises nothing and execution
      *> continues. Checking is ON, so a wrongly emitted empty test would fail to compile.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC-X.
          05 X-NAME PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           >>TURN EC-VALIDATE CHECKING ON
           MOVE "ABC" TO REC-X
           VALIDATE REC-X
           DISPLAY "after " REC-X
           STOP RUN.
      *>--- test
      *> id: pb5577-validate-content-order
      *> rules: [GR-14.9.50.4-4, GR-14.9.50.4-6, GR-14.9.50.4-7, GR-13.18.63.4-24, GR-8.4.3.2.4-1]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *> main: yes
      *>---
      *> ISO §2023:14.9.50 VALIDATE (§2002:14.8.46), the ORDER of its
      *> content validation stage. §2002:14.8.46.3 GR6c: "If both a
      *> group item and a subordinate data item are subject to content
      *> validation, content validation on the subordinate data item is
      *> applied before content validation on the group item." Each
      *> content-validation entry's WHEN condition activates TRACE, which
      *> displays its argument, so the output is the order of the checks:
      *> a subordinate before its group at every level, and inside the
      *> table each occurrence's X before that occurrence's T (GR7 b: each
      *> occurrence is processed independently).
      *>   G      checked last           (over H, C and T)
      *>   H      after A and B          (its subordinates)
      *>   T (i)  after X (i)            (each occurrence)
      *> Expected: A B H C X T X T G, and nothing raised: every value is
      *> in its entry's set.
      *> The function is activated when the condition is evaluated at
      *> stage three (§2023:8.4.3.2.4 GR1: the value "is determined when
      *> the function is referenced at runtime"), after stage two's moves:
      *> G2's S moves "Y" to RCV by its DESTINATION clause (stage two),
      *> so ISY(RCV) is 1 at stage three, Q's entry applies, and "Z" is
      *> not in its set: EC-VALIDATE-CONTENT. Activated ahead of stage
      *> two, it would read "N" and the entry would be ignored.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. TRACE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  TAG           PIC X.
       01  RES           PIC 9.
       PROCEDURE DIVISION USING TAG RETURNING RES.
           DISPLAY "CHECK " TAG
           MOVE 1 TO RES
           GOBACK.
       END FUNCTION TRACE.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. ISY.
       DATA DIVISION.
       LINKAGE SECTION.
       01  ARG           PIC X.
       01  RES           PIC 9.
       PROCEDURE DIVISION USING ARG RETURNING RES.
           IF ARG = "Y"
               MOVE 1 TO RES
           ELSE
               MOVE 0 TO RES
           END-IF
           GOBACK.
       END FUNCTION ISY.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577O.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION TRACE
           FUNCTION ISY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  RCV           PIC X VALUE "N".
       01  G.
           88  VALUE "ABCXYXY" VALID WHEN FUNCTION TRACE("G") = 1.
           05  H.
               88  VALUE "AB" VALID WHEN FUNCTION TRACE("H") = 1.
               10  A     PIC X VALUE "A".
                   88  VALUE "A" VALID WHEN FUNCTION TRACE("A") = 1.
               10  B     PIC X VALUE "B".
                   88  VALUE "B" VALID WHEN FUNCTION TRACE("B") = 1.
           05  C         PIC X VALUE "C".
               88  VALUE "C" VALID WHEN FUNCTION TRACE("C") = 1.
           05  T         OCCURS 2.
               88  VALUE "XY" VALID WHEN FUNCTION TRACE("T") = 1.
               10  X     PIC X VALUE "X".
                   88  VALUE "X" VALID WHEN FUNCTION TRACE("X") = 1.
               10  Y     PIC X VALUE "Y".
       01  G2.
           05  S         PIC X VALUE "Y" DESTINATION IS RCV.
           05  Q         PIC X VALUE "Z".
               88  VALUE "Q" VALID WHEN FUNCTION ISY(RCV) = 1.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-CONTENT SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE-CONTENT.
       D-C.
           DISPLAY "  EC-VALIDATE-CONTENT".
       END DECLARATIVES.
       MAIN SECTION.
       M-PARA.
           >>TURN EC-VALIDATE CHECKING ON
           DISPLAY "1 order"
           VALIDATE G
           DISPLAY "2 after stage two"
           VALIDATE G2
           DISPLAY "RCV " RCV
           STOP RUN.
       END PROGRAM PB5577O.
      *>--- test
      *> id: pb5577-validate-edited-operand-unbuilt
      *> rules: [GR-14.9.50.4-6]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.50.4 GR6 a: "Each elementary data item is checked for compatibility with the PICTURE, SIGN, and
      *> USAGE clauses". The check of an EDITED picture is not built yet (docs/rearchitecture/DESIGN-validate-facility.md
      *> section 6), so VALIDATE of an operand holding one is refused (COBOL7363) and never reported valid.
      *> The statement is the only reason for the refusal; the program is otherwise legal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC-E.
          05 E-ED PIC ZZ9.99.
       PROCEDURE DIVISION.
       MAIN-P.
           VALIDATE REC-E.
           STOP RUN.
      *>--- test
      *> id: pb5577-validate-content-when-once
      *> rules: [GR-14.9.50.4-6, GR-8.4.3.2.4-1]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *> main: yes
      *>---
      *> ISO §2023:14.9.50 VALIDATE (§2002:14.8.46), its content
      *> validation stage over more than one content-validation entry
      *> with a WHEN phrase. Each entry's condition-1 decides once per
      *> check whether the entry applies (§2002:13.16.61.3 GR22), and a
      *> function in it is activated when the condition is evaluated
      *> (§2023:8.4.3.2.4 GR1). TRACE displays its argument, so the
      *> output counts the activations: each WHEN's function runs ONCE
      *> per check, in entry order, whatever the shape of the check.
      *>   A  two VALID entries, both with WHEN, value in the first set
      *>   B  two INVALID entries, both with WHEN, value in neither set
      *>   C  a VALID entry with no WHEN beside one with WHEN
      *>   D  two VALID entries, both with WHEN, value in neither set:
      *>      both apply, so EC-VALIDATE-CONTENT
      *> Expected: CHECK 1 2 3 4 5 6 7, each once, and one exception,
      *> after D's two checks.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. TRACE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  TAG           PIC X.
       01  RES           PIC 9.
       PROCEDURE DIVISION USING TAG RETURNING RES.
           DISPLAY "CHECK " TAG
           MOVE 1 TO RES
           GOBACK.
       END FUNCTION TRACE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577W.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION TRACE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  A         PIC X VALUE "A".
               88  VALUE "A" VALID WHEN FUNCTION TRACE("1") = 1.
               88  VALUE "Z" VALID WHEN FUNCTION TRACE("2") = 1.
           05  B         PIC X VALUE "B".
               88  VALUE "X" INVALID WHEN FUNCTION TRACE("3") = 1.
               88  VALUE "Y" INVALID WHEN FUNCTION TRACE("4") = 1.
           05  C         PIC X VALUE "C".
               88  VALUE "C" VALID.
               88  VALUE "D" VALID WHEN FUNCTION TRACE("5") = 1.
       01  G2.
           05  D         PIC X VALUE "Q".
               88  VALUE "A" VALID WHEN FUNCTION TRACE("6") = 1.
               88  VALUE "Z" VALID WHEN FUNCTION TRACE("7") = 1.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-CONTENT SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE-CONTENT.
       D-C.
           DISPLAY "  EC-VALIDATE-CONTENT".
       END DECLARATIVES.
       MAIN SECTION.
       M-PARA.
           >>TURN EC-VALIDATE CHECKING ON
           DISPLAY "1 valid"
           VALIDATE G
           DISPLAY "2 invalid"
           VALIDATE G2
           STOP RUN.
       END PROGRAM PB5577W.
      *>--- test
      *> id: pb5577-validate-destination-overlap
      *> rules: [GR-14.9.50.4-9]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.50.4 GR9 (ISO/IEC 1989:2002 §14.8.46.3 GR9): "The
      *> data item referenced by identifier-1 shall not contain or overlap
      *> any data item specified in a DESTINATION clause contained in or
      *> subordinate to the description of identifier-1." OV-A's
      *> DESTINATION names OV-B, which the operand OV-REC contains:
      *> COBOL9098 (kb/Work PB5577).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577DO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OV-REC.
          05 OV-A     PIC X DESTINATION OV-B.
          05 OV-B     PIC X.
       PROCEDURE DIVISION.
           VALIDATE OV-REC
           STOP RUN.
      *>--- test
      *> id: pb5577-validate-same-occurrence
      *> rules: [GR-14.9.50.4-9]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.50.4 GR9 (ISO/IEC 1989:2002 §14.8.46.3 GR9): "The
      *> data item referenced by identifier-1 shall not contain or overlap
      *> any data item specified in a DESTINATION clause contained in or
      *> subordinate to the description of identifier-1." A's DESTINATION
      *> names B OF ENT(2), which the operand ENT(2) contains: COBOL9098
      *> (kb/Work PB5577 review R1-2; the other occurrence is legal,
      *> pb5577-validate-other-occurrence).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577SO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 ENT OCCURS 3.
             10 A       PIC 9 DESTINATION B OF ENT(2).
             10 B       PIC 9.
       PROCEDURE DIVISION.
           VALIDATE ENT(2)
           STOP RUN.
      *>--- test
      *> id: pb5577-validate-other-occurrence
      *> rules: [GR-14.9.50.4-9, GR-14.9.50.4-10]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.50.4 GR9 and GR10 (ISO/IEC 1989:2002 §14.8.46.3
      *> GR9, GR10) speak of "the data item referenced by identifier-1",
      *> the occurrence the operand's subscript names. VALIDATE ENT(2)
      *> distributes A to B OF ENT(1) and takes C's default from C OF
      *> ENT(1): neither lies in ENT(2), so the statement is legal
      *> (kb/Work PB5577 review R1-2). A DESTINATION whose subscript is a
      *> run-time quantity (Y OF E2(IX)) is not refused: it overlaps the
      *> operand only for some values, and here IX names the other one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577OO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OUT1          PIC 9 VALUE 0.
       01 TBL.
          05 ENT OCCURS 3.
             10 A       PIC 9 DESTINATION B OF ENT(1).
             10 B       PIC 9.
             10 C       PIC 9 DEFAULT C OF ENT(1) DESTINATION OUT1.
       01 IX            PIC 9 VALUE 1.
       01 T2.
          05 E2 OCCURS 2.
             10 X       PIC 9 DESTINATION Y OF E2(IX).
             10 Y       PIC 9.
       PROCEDURE DIVISION.
           MOVE "123456789" TO TBL
           VALIDATE ENT(2)
           DISPLAY TBL " " OUT1
           MOVE "78 " TO ENT(3)
           VALIDATE ENT(3)
           DISPLAY TBL " " OUT1
           MOVE "1234" TO T2
           VALIDATE E2(2)
           DISPLAY T2
           GOBACK.
       END PROGRAM PB5577OO.
