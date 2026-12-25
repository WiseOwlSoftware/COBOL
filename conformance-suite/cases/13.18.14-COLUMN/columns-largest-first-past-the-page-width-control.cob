      *>--- conformance-case
      *> id: columns-largest-first-past-the-page-width-control
      *> rules: [2014-SR-13.18.14.2-8, 2002-SR-13.16.14.2-8,
      *>    SR-13.18.14.3-8]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of columns-largest-first-past-the-page-width: the
      *> largest item, the first, has 12 character positions and fits.
      *> The two items together need 17 columns, which the rule allows.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLPWFC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "clpwfc.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WN PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES 12 COLUMNS.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN PLUS 1 PIC X(12) VALUE "B" PRESENT WHEN WN = 2.
           03  COLUMN PLUS 1 PIC X(5) VALUE "A" PRESENT WHEN WN = 1.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
