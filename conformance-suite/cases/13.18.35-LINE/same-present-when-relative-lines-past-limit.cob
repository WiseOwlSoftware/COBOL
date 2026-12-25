      *>--- conformance-case
      *> id: same-present-when-relative-lines-past-limit
      *> rules: [2002-SR-13.16.33.2-6, 2014-SR-13.18.35.2-6,
      *>    SR-13.18.35.3-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: lines_under_different_present_when_clauses
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.35.3 SR6 (§2014:13.18.35.2 SR6, §2002:13.16.33.2
      *> SR6): d) the relative lines at the end "shall not cause the
      *> report group's lower limit to be exceeded unless each of them
      *> is subject to a different PRESENT WHEN clause". The groups
      *> GD-A and GD-B of one relative line each are subject to the
      *> same one: line 14 and two lines more is line 16, past LAST
      *> DETAIL, line 15.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PWSMED.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pwsmed.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  K PIC 9 VALUE 0.
       01  L-E PIC Z9.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES HEADING 1 FIRST DETAIL 2
           LAST DETAIL 15 FOOTING 17.
       01  GA TYPE DETAIL.
           03  LINE 8 PRESENT WHEN K = 1.
               05  COLUMN 1 PIC X VALUE "A".
           03  LINE 6 PRESENT WHEN K = 2.
               05  COLUMN 1 PIC X VALUE "B".
       01  GB TYPE DETAIL.
           03  PRESENT WHEN K = 1.
               05  LINE 9.
                   07  COLUMN 1 PIC X VALUE "A".
               05  LINE 10.
                   07  COLUMN 1 PIC X VALUE "A".
           03  PRESENT WHEN K = 2.
               05  LINE 10.
                   07  COLUMN 1 PIC X VALUE "B".
               05  LINE 11.
                   07  COLUMN 1 PIC X VALUE "B".
       01  GD TYPE DETAIL.
           03  LINE 14.
               05  COLUMN 1 PIC X VALUE "F".
           03  PRESENT WHEN K = 1.
               05  GD-A.
                   07  LINE PLUS 1.
                       09  COLUMN 1 PIC X VALUE "A".
               05  GD-B.
<<                 07  LINE PLUS 1.
                       09  COLUMN 1 PIC X VALUE "B".
       01  GE TYPE DETAIL.
           03  LINE PLUS 1 PRESENT WHEN K = 1.
               05  COLUMN 1 PIC X VALUE "A".
           03  LINE 12 PRESENT WHEN K = 2.
               05  COLUMN 1 PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RPT.
           INITIATE R1.
           PERFORM 2 TIMES
               ADD 1 TO K
               GENERATE GA
               MOVE LINE-COUNTER TO L-E
               DISPLAY "GA " L-E
               GENERATE GB
               MOVE LINE-COUNTER TO L-E
               DISPLAY "GB " L-E
               GENERATE GD
               MOVE LINE-COUNTER TO L-E
               DISPLAY "GD " L-E
               GENERATE GE
               MOVE LINE-COUNTER TO L-E
               DISPLAY "GE " L-E
           END-PERFORM.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
