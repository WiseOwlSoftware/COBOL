      *>--- conformance-case
      *> id: 2002-GR-14_8_15_3-1
      *> rules: [2002-GR-14.8.15.3-1, 2014-GR-14.9.15.3-1]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.10]
      *> source-format: fixed
      *>---
      *> §2002:14.8.15.3 GR1 (GENERATE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GENTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-N PIC 9 VALUE 0.
       01  WS-L PIC 99 VALUE 0.
       01  WS-L-E PIC Z9.
       REPORT SECTION.
       RD  RPT PAGE LIMIT 20 LINES FIRST DETAIL 1.
       01  DET TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC 9 SOURCE WS-N.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           MOVE 1 TO WS-N.
           GENERATE DET.
           MOVE LINE-COUNTER TO WS-L.
           MOVE WS-L TO WS-L-E
           DISPLAY "LINE " WS-L-E.
           MOVE 2 TO WS-N.
           GENERATE DET.
           MOVE LINE-COUNTER TO WS-L.
           MOVE WS-L TO WS-L-E
           DISPLAY "LINE " WS-L-E.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           STOP RUN.
