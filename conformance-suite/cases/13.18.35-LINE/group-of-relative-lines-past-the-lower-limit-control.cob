      *>--- conformance-case
      *> id: group-of-relative-lines-past-the-lower-limit-control
      *> rules: [2002-SR-13.16.33.2-6, 2014-SR-13.18.35.2-6,
      *>    SR-13.18.35.3-6]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of group-of-relative-lines-past-the-lower-limit:
      *> the group of relative lines is lines 13 and 15, and LAST
      *> DETAIL is 15, so the limit is reached and not exceeded.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GRPRELC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "grprelc.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  L-E PIC Z9.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES HEADING 1 FIRST DETAIL 4
           LAST DETAIL 15 FOOTING 17.
       01  D1 TYPE DETAIL.
           03  LINE 12.
               05  COLUMN 1 PIC X VALUE "A".
           03  LINE PLUS 1 OCCURS 2 TIMES STEP 2.
               05  COLUMN 1 PIC X VALUE "B".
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
