      *>--- conformance-case
      *> id: columns-second-operand-beyond-the-page-width-control
      *> rules: [SR-13.18.14.3-6, 2014-SR-13.18.14.2-6,
      *>    2002-SR-13.16.14.2-6]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of columns-second-operand-beyond-the-page-width:
      *> the same program without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLSEC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "colsec.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  W-A PIC X VALUE "A".
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES 20 COLUMNS.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMNS 1 20 PIC X SOURCE W-A.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RPT
           INITIATE R1
           GENERATE D1
           TERMINATE R1
           CLOSE RPT
           DISPLAY "DONE"
           STOP RUN.
