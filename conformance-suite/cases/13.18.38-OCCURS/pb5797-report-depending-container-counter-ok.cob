      *>--- conformance-case
      *> id: pb5797-report-depending-container-counter-ok
      *> rules: [SR-13.18.38.3-18, 2014-SR-13.18.38.2-18,
      *>    2002-SR-13.16.36.2-17]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of pb5797-report-depending-container-counter:
      *> the counter NL is a global name described in the data
      *> division of the report.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5797OK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NG PIC 9 VALUE 2 GLOBAL.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "PB5797IK"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5797IK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb5797ik.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  NL PIC 9 VALUE 2 GLOBAL.
       REPORT SECTION.
       RD  R1 GLOBAL PAGE LIMIT 30 LINES.
       01  DET TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X OCCURS 1 TO 3 DEPENDING ON NL
                       STEP 2 VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
       END PROGRAM PB5797IK.
       END PROGRAM PB5797OK.
