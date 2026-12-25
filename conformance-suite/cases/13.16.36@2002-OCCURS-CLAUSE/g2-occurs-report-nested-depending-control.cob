      *>--- conformance-case
      *> id: g2-occurs-report-nested-depending-control
      *> rules: [2002-SR-13.16.36.2-1, 2014-SR-13.18.38.2-1,
      *>    SR-13.18.38.3-1]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of g2-occurs-report-nested-depending: the LINE
      *> entry above the variable-occurrence item has no OCCURS clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2OCCN1C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "g2occn1c.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-RE.
       WORKING-STORAGE SECTION.
       01  WS-N PIC 9 VALUE 2.
       REPORT SECTION.
       RD  R-RE PAGE LIMIT 20 LINES.
       01  DET-A TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(3) OCCURS 1 TO 4 TIMES
                   DEPENDING ON WS-N STEP 4 VALUE "CCC".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
