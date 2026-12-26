      *>--- conformance-case
      *> id: relative-line-after-two-absolute-lines-past-limit
      *> rules: [2002-SR-13.16.33.2-6, 2014-SR-13.18.35.2-6,
      *>    SR-13.18.35.3-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: relative-line-after-two-absolute-lines-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.35.3 SR6 d) (§2014:13.18.35.2, §2002:13.16.33.2):
      *> "If the report group consists of one or more absolute lines,
      *> not subject to any PRESENT WHEN clause, and ends in a set of
      *> relative lines", these "shall not cause the report group's
      *> lower limit to be exceeded". PLUS 2 counts from the line
      *> before it, line 14, not from line 8: line 16 is past LAST
      *> DETAIL, line 15. A compiler that counts from the first
      *> absolute line gets line 10, accepts the group and fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REL2ABS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "rel2abs.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  L-E PIC Z9.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES HEADING 1 FIRST DETAIL 2
           LAST DETAIL 15 FOOTING 17.
       01  D1 TYPE DETAIL.
           03  LINE 8.
               05  COLUMN 1 PIC X VALUE "A".
           03  LINE 14.
               05  COLUMN 1 PIC X VALUE "B".
<<         03  LINE PLUS 2.
               05  COLUMN 1 PIC X VALUE "C".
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
