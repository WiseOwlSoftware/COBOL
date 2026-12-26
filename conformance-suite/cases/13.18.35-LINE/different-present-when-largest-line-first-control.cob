      *>--- conformance-case
      *> id: different-present-when-largest-line-first-control
      *> rules: [2002-SR-13.16.33.2-6, 2014-SR-13.18.35.2-6,
      *>    SR-13.18.35.3-6]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of different-present-when-largest-line-first: the
      *> same program, and the first relative line is PLUS 1. For each
      *> K the group ends on line 15, LAST DETAIL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PWLFSTK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pwlfstk.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  K PIC 9 VALUE 0.
       01  L-E PIC Z9.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES HEADING 1 FIRST DETAIL 2
           LAST DETAIL 15 FOOTING 17.
       01  D1 TYPE DETAIL.
           03  LINE 14.
               05  COLUMN 1 PIC X VALUE "A".
           03  LINE PLUS 1 PRESENT WHEN K = 2.
               05  COLUMN 1 PIC X VALUE "B".
           03  LINE PLUS 1 PRESENT WHEN K = 1.
               05  COLUMN 1 PIC X VALUE "C".
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM 2 TIMES
               ADD 1 TO K
               OPEN OUTPUT RPT
               INITIATE R1
               GENERATE D1
               MOVE LINE-COUNTER TO L-E
               DISPLAY "LINE " L-E
               TERMINATE R1
               CLOSE RPT
           END-PERFORM.
           STOP RUN.
