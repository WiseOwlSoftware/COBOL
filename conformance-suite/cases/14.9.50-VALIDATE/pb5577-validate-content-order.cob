      *>--- conformance-case
      *> id: pb5577-validate-content-order
      *> rules: [GR-14.9.50.4-4, GR-14.9.50.4-6, GR-14.9.50.4-7,
      *>    GR-13.18.63.4-24, GR-8.4.3.2.4-1, 2014-GR-13.18.18.3-1,
      *>    2014-GR-14.9.46.3-4, 2014-GR-14.9.46.3-6, GR-13.18.18.4-1,
      *>    2002-GR-13.16.17.3-1, 2002-GR-14.8.46.3-7, 2014-GR-14.9.46.3-7, 2002-GR-14.8.46.3-6]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.14]
      *> source-format: fixed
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
