      *>--- conformance-case
      *> id: 2014-SR-13_18_14_2-10-control
      *> rules: [2014-SR-13.18.14.2-10, 2002-SR-13.16.14.2-10,
      *>    SR-13.18.14.3-10]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-13_18_14_2-10: one operand of integer-2
      *> and the OCCURS clause. Such a clause is no multiple COLUMN
      *> clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLMOCCC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "colmoccc.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES 20 COLUMNS.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN PLUS 2 PIC X VALUE "A" OCCURS 2 STEP 8.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
