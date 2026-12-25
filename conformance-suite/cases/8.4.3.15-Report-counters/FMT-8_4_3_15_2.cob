      *>--- conformance-case
      *> id: FMT-8_4_3_15_2
      *> rules: [FMT-8.4.3.15.2, 2014-SR-8.4.1.1.2-3, FMT-8.4.3.1.2,
      *>    SR-8.4.2.2.3-3]
      *> accept: {from: 2014}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.15.2 (Report counters). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCTR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "RCTR.OUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-P PIC 99.
       01  WS-L PIC 99.
       01  WS-P-E PIC Z9.
       01  WS-L-E PIC Z9.
       REPORT SECTION.
       RD  RPT PAGE LIMIT IS 20 LINES.
       01  DL TYPE IS DETAIL LINE NUMBER IS 3.
           05 COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
           OPEN OUTPUT RFILE
           INITIATE RPT
           MOVE PAGE-COUNTER IN RPT TO WS-P
           MOVE LINE-COUNTER OF RPT TO WS-L
           MOVE WS-P TO WS-P-E
           MOVE WS-L TO WS-L-E
           DISPLAY "P=" WS-P-E " L=" WS-L-E
           GENERATE DL
           MOVE PAGE-COUNTER OF RPT TO WS-P
           MOVE LINE-COUNTER IN RPT TO WS-L
           MOVE WS-P TO WS-P-E
           MOVE WS-L TO WS-L-E
           DISPLAY "P=" WS-P-E " L=" WS-L-E
           TERMINATE RPT
           CLOSE RFILE
           STOP RUN.
