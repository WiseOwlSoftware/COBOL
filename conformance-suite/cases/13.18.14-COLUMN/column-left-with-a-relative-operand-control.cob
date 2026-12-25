      *>--- conformance-case
      *> id: column-left-with-a-relative-operand-control
      *> rules: [2002-SR-13.16.14.2-9, 2014-SR-13.18.14.2-9,
      *>    SR-13.18.14.3-9]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of column-left-with-a-relative-operand: the operand
      *> of COLUMN LEFT is absolute.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLRELLC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "colrel.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES 40 COLUMNS.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE "A".
           03  COLUMN LEFT 12 PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK".
           STOP RUN.
