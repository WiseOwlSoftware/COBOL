      *>--- conformance-case
      *> id: SR-13_18_39_3-2
      *> rules: [SR-13.18.39.3-2, 2014-SR-13.18.39.2-2]
      *> accept: {from: 2014}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.39.3 SR2 (PAGE clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PAGELIM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-NUM PIC 99.
       01  WS-NUM-E PIC Z9.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 20 LINES.
       01  DET TYPE IS DETAIL LINE NUMBER IS 3.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           MOVE PAGE-COUNTER TO WS-NUM
           MOVE WS-NUM TO WS-NUM-E
           DISPLAY "PAGE " WS-NUM-E
           MOVE LINE-COUNTER TO WS-NUM
           MOVE WS-NUM TO WS-NUM-E
           DISPLAY "LINE " WS-NUM-E
           GENERATE DET
           MOVE LINE-COUNTER TO WS-NUM
           MOVE WS-NUM TO WS-NUM-E
           DISPLAY "LINE " WS-NUM-E
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
