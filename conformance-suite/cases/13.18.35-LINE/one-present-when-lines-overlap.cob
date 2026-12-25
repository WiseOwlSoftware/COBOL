      *>--- conformance-case
      *> id: one-present-when-lines-overlap
      *> rules: [2002-SR-13.16.33.2-6, 2014-SR-13.18.35.2-6,
      *>    SR-13.18.35.3-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: one-present-when-lines-overlap-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.35.3 SR6 (§2014:13.18.35.2 SR6, §2002:13.16.33.2
      *> SR6): b) "If any two or more lines, or groups of lines,
      *> overlap each other, they shall each be subject to a different
      *> PRESENT WHEN clause." The lines 9 to 11 and the line 10 of GB
      *> overlap, and only line 10 is subject to such a clause. The
      *> line numbers written, 9 and 10, are in increasing order, so
      *> a) does not refuse them. Fails if a PRESENT WHEN clause on
      *> one of the two is enough.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PWONEB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pwoneb.txt".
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
           03  LINE 9 OCCURS 3 TIMES STEP 1.
               05  COLUMN 1 PIC X VALUE "A".
<<         03  LINE 10 PRESENT WHEN K = 2.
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
