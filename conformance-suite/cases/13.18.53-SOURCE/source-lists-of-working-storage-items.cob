      *>--- conformance-case
      *> id: source-lists-of-working-storage-items
      *> rules: [2002-SR-13.16.51.2-2, 2014-SR-13.18.53.2-2,
      *>    SR-13.18.53.3-2, 2002-SR-13.16.51.2-4,
      *>    2014-SR-13.18.53.2-4, SR-13.18.53.3-4]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of source-second-operand-a-report-item,
      *> source-second-operand-alphabetic and
      *> source-expression-second-identifier-a-report-item: each of those is
      *> this program with one entry changed. Every operand is a numeric
      *> item of the working-storage section.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCLIST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "SRCLIST.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  N PIC 9(3) VALUE 5.
       01  M PIC 9(3) VALUE 6.
       01  AL PIC A(3) VALUE "ABC".
       REPORT SECTION.
       RD  R1.
       01  TYPE DE LINE PLUS 1.
           03  PI COLUMN 1 PIC 9 VALUE 1.
           03  COLUMNS ARE 5 9 PIC 9(3) SOURCES ARE N M.
           03  COLUMN 13 PIC 9(4) SOURCE IS N + M.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
