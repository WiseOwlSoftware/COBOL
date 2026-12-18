      *>--- conformance-case
      *> id: 2002-GR-13_16_35_3-6
      *> rules: [2002-GR-13.16.35.3-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.35.3 GR6 (NEXT GROUP clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NGRESET.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REPORT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  REPORT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-PC PIC 9.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT 20 LINES
           HEADING 1
           FIRST DETAIL 2
           LAST DETAIL 18.
       01  D1 TYPE DETAIL
           LINE NUMBER PLUS 1
           NEXT GROUP NEXT PAGE WITH RESET.
           05  COLUMN 1 PIC X(2) VALUE "D1".
       01  D2 TYPE DETAIL
           LINE NUMBER PLUS 1
           NEXT GROUP NEXT PAGE.
           05  COLUMN 1 PIC X(2) VALUE "D2".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REPORT-FILE
           INITIATE RPT
           GENERATE D2
           MOVE PAGE-COUNTER TO WS-PC
           DISPLAY "PC " WS-PC
           GENERATE D2
           MOVE PAGE-COUNTER TO WS-PC
           DISPLAY "PC " WS-PC
           GENERATE D1
           MOVE PAGE-COUNTER TO WS-PC
           DISPLAY "PC " WS-PC
           GENERATE D2
           MOVE PAGE-COUNTER TO WS-PC
           DISPLAY "PC " WS-PC
           TERMINATE RPT
           CLOSE REPORT-FILE
           STOP RUN.
