      *>--- conformance-case
      *> id: group-of-relative-lines-past-the-lower-limit
      *> rules: [2002-SR-13.16.33.2-6, 2014-SR-13.18.35.2-6,
      *>    SR-13.18.35.3-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: group-of-relative-lines-past-the-lower-limit-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.35.3 SR6 d) (§2014:13.18.35.2, §2002:13.16.33.2):
      *> the relative lines, "or groups of relative lines", at the end
      *> "shall not cause the report group's lower limit to be
      *> exceeded". The group of relative lines is lines 13, 15 and 17
      *> after line 12; LAST DETAIL is 15, and no line has a PRESENT
      *> WHEN clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GRPREL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "grprel.txt".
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
<<         03  LINE PLUS 1 OCCURS 3 TIMES STEP 2.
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
