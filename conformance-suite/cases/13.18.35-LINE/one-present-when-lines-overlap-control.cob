      *>--- conformance-case
      *> id: one-present-when-lines-overlap-control
      *> rules: [2002-SR-13.16.33.2-6, 2014-SR-13.18.35.2-6,
      *>    SR-13.18.35.3-6]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of one-present-when-lines-overlap: each of
      *> the two lines is subject to a PRESENT WHEN clause of its own.
      *> For K = 1 the lines "A" stand on 2 (FIRST DETAIL), 4 and 6; for
      *> K = 2 the lines "B" stand on 6 + 4 = 10, 12 and 14.
      *> Fails if lines that overlap are always refused, or if a line
      *> whose condition is false is printed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PWONEBK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pwonebk.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  K PIC 9 VALUE 0.
       01  L-E PIC Z9.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES HEADING 1 FIRST DETAIL 2
           LAST DETAIL 15 FOOTING 17.
       01  GB TYPE DETAIL.
           02  OCCURS 3 TIMES STEP 2.
               03  LINE PLUS 1 PRESENT WHEN K = 1.
                   05  COLUMN 1 PIC X VALUE "A".
               03  LINE PLUS 4 PRESENT WHEN K = 2.
                   05  COLUMN 1 PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RPT.
           INITIATE R1.
           PERFORM 2 TIMES
               ADD 1 TO K
               GENERATE GB
               MOVE LINE-COUNTER TO L-E
               DISPLAY "GB " L-E
           END-PERFORM.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
