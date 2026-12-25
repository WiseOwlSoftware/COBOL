      *>--- conformance-case
      *> id: occurs-of-a-report-group-at-level-01-control
      *> rules: [2002-SR-13.16.36.2-1, 2014-SR-13.18.38.2-1,
      *>    SR-13.18.38.3-1]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of occurs-of-a-report-group-at-level-01: the same
      *> LINE and OCCURS clauses in an entry of level 02.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M30ORG-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "M30ORGC.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES.
       01  D TYPE DETAIL.
           02  LINE PLUS 1 OCCURS 2 TIMES.
               03  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
