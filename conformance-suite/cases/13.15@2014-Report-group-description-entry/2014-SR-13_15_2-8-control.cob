      *>--- conformance-case
      *> id: 2014-SR-13_15_2-8-control
      *> rules: [2014-SR-13.15.2-8, SR-13.15.3-8, 2002-SR-13.13.2-8]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-13_15_2-8: the lowest entry has no LINE
      *> clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R08DEEPC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "r08deep.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES.
       01  DL TYPE DE.
           05  LINE PLUS 1.
               10  GRP.
                   15  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
