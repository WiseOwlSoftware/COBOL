      *>--- conformance-case
      *> id: column-overlap-of-one-column-control
      *> rules: [SR-13.18.14.3-8, 2014-SR-13.18.14.2-8,
      *>    2002-SR-13.16.14.2-8]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of column-overlap-of-one-column: the second
      *> item begins in column 4, next to the first.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M109B04.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "M109B04.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES 12 COLUMNS.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X(3) VALUE "AAA".
           03  COLUMN 4 PIC X(3) VALUE "BBB".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           DISPLAY "DONE".
           STOP RUN.
