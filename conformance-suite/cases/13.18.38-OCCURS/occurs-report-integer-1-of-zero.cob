      *>--- conformance-case
      *> id: occurs-report-integer-1-of-zero
      *> rules: [SR-13.18.38.3-16, 2014-SR-13.18.38.2-16,
      *>    2002-SR-13.16.36.2-15, SR-13.18.38.3-17,
      *>    2014-SR-13.18.38.2-17, 2002-SR-13.16.36.2-16]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of occurs-report-integer-2-equal-to-integer-1
      *> and of occurs-report-depending-on-non-integer: integer-1 is
      *> zero, the least value SR16 allows, integer-2 is greater, and
      *> N describes an integer.
      *> Fails if the compiler refuses zero.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCRZRO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "ocrzro.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       01  X PIC 9V9 VALUE 2.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES.
       01  DET TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X OCCURS 0 TO 3 DEPENDING ON N
                       STEP 2 VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
