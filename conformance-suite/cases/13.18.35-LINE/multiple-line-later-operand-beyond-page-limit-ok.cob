      *>--- conformance-case
      *> id: multiple-line-later-operand-beyond-page-limit-ok
      *> rules: [2002-SR-13.16.33.2-3, 2014-SR-13.18.35.2-3,
      *>    SR-13.18.35.3-3]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of multiple-line-later-operand-beyond-page-limit:
      *> the second operand is 20, the last line of the page.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LINMULP-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "linmulp.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES.
       01  DL TYPE DE.
           03  LINES ARE 5 20.
               05  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
