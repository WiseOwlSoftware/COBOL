      *>--- conformance-case
      *> id: SR-8_4_3_15_3-1
      *> rules: [SR-8.4.3.15.3-1]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.3.15.3 SR1 (Report counters). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPTCTR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-P PIC 9(4).
       01  WS-L PIC 9(4).
       01  WS-P-E PIC ZZZ9.
       01  WS-L-E PIC ZZZ9.
       REPORT SECTION.
       RD  RPT PAGE LIMIT IS 60 LINES.
       01  DL TYPE IS DETAIL LINE NUMBER IS 5.
           05 COLUMN NUMBER IS 1 PIC 9(4) SOURCE PAGE-COUNTER.
           05 COLUMN NUMBER IS 6 PIC 9(4) SOURCE LINE-COUNTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RFILE
           INITIATE RPT
           MOVE PAGE-COUNTER TO WS-P
           MOVE LINE-COUNTER TO WS-L
           MOVE WS-P TO WS-P-E
           MOVE WS-L TO WS-L-E
           DISPLAY "P=" WS-P-E " L=" WS-L-E
           GENERATE DL
           MOVE PAGE-COUNTER TO WS-P
           MOVE LINE-COUNTER TO WS-L
           MOVE WS-P TO WS-P-E
           MOVE WS-L TO WS-L-E
           DISPLAY "P=" WS-P-E " L=" WS-L-E
           ADD PAGE-COUNTER LINE-COUNTER GIVING WS-P
           MOVE WS-P TO WS-P-E
           DISPLAY "SUM=" WS-P-E
           TERMINATE RPT
           CLOSE RFILE
           STOP RUN.
