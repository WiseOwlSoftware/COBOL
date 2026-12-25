      *>--- conformance-case
      *> id: columns-largest-present-when-past-the-page-width-control
      *> rules: [2002-SR-13.16.14.2-8, 2014-SR-13.18.14.2-8,
      *>    SR-13.18.14.3-8]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of
      *> columns-largest-present-when-past-the-page-width: the largest
      *> item fits, and the two items, which together need 17 of the 12
      *> columns, are each subject to a different PRESENT WHEN clause,
      *> so the entries are legal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLPWHC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "clpwh.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WN PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES 12 COLUMNS.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN PLUS 1 PIC X(5) VALUE "A" PRESENT WHEN WN = 1.
           03  COLUMN PLUS 1 PIC X(12) VALUE "B" PRESENT WHEN WN = 2.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
