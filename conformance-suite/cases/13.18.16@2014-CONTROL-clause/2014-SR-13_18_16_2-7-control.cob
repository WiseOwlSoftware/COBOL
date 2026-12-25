      *>--- conformance-case
      *> id: 2014-SR-13_18_16_2-7-control
      *> rules: [SR-13.18.16.3-7, 2014-SR-13.18.16.2-7]
      *> accept: {from: 2014}
      *> requires: [A.4.4, A.4.11]
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-13_18_16_2-7: the same program without
      *> the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTLDCT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "ctldct.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  W-A PIC X VALUE "A".
       01  CG.
           05  CR OCCURS 5.
               10  CX PIC X(3).
       REPORT SECTION.
       RD  R1 CONTROL IS CG.
       01  D1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X SOURCE W-A.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
