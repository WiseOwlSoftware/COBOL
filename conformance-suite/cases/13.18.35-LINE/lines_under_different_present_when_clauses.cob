      *>--- conformance-case
      *> id: lines_under_different_present_when_clauses
      *> rules: [2002-SR-13.16.33.2-6, 2014-SR-13.18.35.2-6,
      *>    SR-13.18.35.3-6]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.35.3 SR6 (§2014:13.18.35.2 SR6, §2002:13.16.33.2
      *> SR6): the lines of a report group that would break a), b), d)
      *> or e) are allowed when they are "subject to a different PRESENT
      *> WHEN clause". The control of the tests same-present-
      *> when-* and different-present-when-largest-line-past-limit.
      *> GA has line 8 before line 6; GB has the lines 9 and 10 and the
      *> lines 10 and 11, two groups of lines that overlap; GD has line
      *> 14 and two relative lines, which only together would pass LAST
      *> DETAIL, line 15; GE has a relative line before line 12.
      *> For K = 1 the line numbers after each GENERATE are 8, 10 and
      *> 15; GE does not fit on the page and its relative line is on the
      *> first line for a detail of the next one, 2. For K = 2 they are
      *> 6, 11 and 15, and line 12 of GE is on a new page.
      *> Fails if such lines are always refused, or if a line whose
      *> condition is false is printed (GD would end on line 16).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PWDIFF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pwdiff.txt".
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
           03  LINE PLUS 1 PRESENT WHEN K = 1.
               05  COLUMN 1 PIC X VALUE "A".
           03  LINE PLUS 1 PRESENT WHEN K = 2.
               05  COLUMN 1 PIC X VALUE "B".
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
