      *>--- conformance-case
      *> id: 2014-SR-13_18_12_2-2-3-control
      *> rules: [SR-13.18.12.3-2, 2014-SR-13.18.12.2-2]
      *> accept: {from: 2014}
      *> requires: [A.4.4, A.4.11]
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-13_18_12_2-2-3: the same program
      *> without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CODEDCT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "codedct.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  W-A PIC X VALUE "A".
       01  G.
           05  A PIC X.
           05  T PIC X OCCURS 5.
       REPORT SECTION.
       RD  R1 CODE IS G.
       01  D1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X SOURCE W-A.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
