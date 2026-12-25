      *>--- conformance-case
      *> id: pb1261-report-depending-not-global-ok
      *> rules: [SR-13.18.38.3-18, 2014-SR-13.18.38.2-18,
      *>    2002-SR-13.16.36.2-17]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of pb1261-report-depending-not-global: N has the
      *> GLOBAL clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1261NRK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb1261nrk.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2 GLOBAL.
       REPORT SECTION.
       RD  R1 GLOBAL PAGE LIMIT 30 LINES.
       01  DET TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X OCCURS 1 TO 3 DEPENDING ON N
                       STEP 2 VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
