      *>--- conformance-case
      *> id: 2014-GR-13_18_41_3-3
      *> rules: [2014-GR-13.18.41.3-3]
      *> accept: [2014]
      *> requires: [2014-A.4.10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.41.3 GR3 (PRESENT WHEN clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r13 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-REPORT-PAGE-WIDTH CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PWG3W.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PWG3WOUT".
       DATA DIVISION.
       FILE SECTION.
       FD PRT REPORT IS R.
       WORKING-STORAGE SECTION.
       01 A-SW PIC 9 VALUE 1.
       01 B-SW PIC 9 VALUE 0.
       REPORT SECTION.
       RD R PAGE LIMIT 20 LINES 12 COLUMNS.
       01 D TYPE DETAIL LINE PLUS 1.
          05 COLUMN PLUS 1 PIC X(6) VALUE "ABCDEF"
             PRESENT WHEN A-SW = 1.
          05 COLUMN PLUS 3 PIC X(5) VALUE "VWXYZ"
             PRESENT WHEN B-SW = 1.
       PROCEDURE DIVISION.
           OPEN OUTPUT PRT
           INITIATE R
           GENERATE D
           DISPLAY "ABSENT [" FUNCTION EXCEPTION-STATUS (1:20) "]"
           MOVE 1 TO B-SW
           GENERATE D
           DISPLAY "PRESENT [" FUNCTION EXCEPTION-STATUS (1:20) "]"
           TERMINATE R
           CLOSE PRT
           STOP RUN.
