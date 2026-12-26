      *>--- conformance-case
      *> id: line-multiple-relative-with-occurs-control
      *> rules: [2002-SR-13.16.33.2-10, 2014-SR-13.18.35.2-10,
      *>    SR-13.18.35.3-10]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of line-multiple-relative-with-occurs: the same
      *> program without the OCCURS clause. The group is the first body
      *> group of the page, so its first line is FIRST DETAIL, line 2,
      *> and the second one is line 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LMRELOCK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "lmrelock.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  L-E PIC Z9.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES HEADING 1 FIRST DETAIL 2
           LAST DETAIL 15 FOOTING 17.
       01  D1 TYPE DETAIL.
           03  LINE PLUS 1 PLUS 1.
               05  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           MOVE LINE-COUNTER TO L-E.
           DISPLAY "LAST LINE " L-E.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
