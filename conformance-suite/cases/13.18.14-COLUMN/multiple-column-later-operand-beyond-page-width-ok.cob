      *>--- conformance-case
      *> id: multiple-column-later-operand-beyond-page-width-ok
      *> rules: [2002-SR-13.16.14.2-6, 2014-SR-13.18.14.2-6,
      *>    SR-13.18.14.3-6]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of multiple-column-later-operand-beyond-page-width:
      *> the third operand is 20, the last column of the page.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLMULW-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "colmulw.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPF REPORT IS RP.
       REPORT SECTION.
       RD  RP PAGE LIMIT IS 10 LINES 20 COLUMNS.
       01  DL TYPE DE LINE PLUS 1.
           03  COLUMNS 1 5 20 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
