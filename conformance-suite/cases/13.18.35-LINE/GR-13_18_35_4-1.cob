      *>--- conformance-case
      *> id: GR-13_18_35_4-1
      *> rules: [GR-13.18.35.4-1, 2014-GR-13.18.35.3-1]
      *> accept: {from: 2014}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.35.4 GR1 (LINE clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LINECTR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REPFILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  REPFILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-LC PIC 99.
       01  WS-LC-E PIC Z9.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 10 LINES
           HEADING 1
           FIRST DETAIL 2
           LAST DETAIL 9.
       01  DET TYPE IS DETAIL.
           03  LINE 3.
               05  COLUMN 1 PIC X(5) VALUE "LINE3".
           03  LINE 4.
               05  COLUMN 1 PIC X(5) VALUE "LINE4".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REPFILE
           INITIATE RPT
           MOVE LINE-COUNTER TO WS-LC
           MOVE WS-LC TO WS-LC-E
           DISPLAY "BEFORE " WS-LC-E
           GENERATE DET
           MOVE LINE-COUNTER TO WS-LC
           MOVE WS-LC TO WS-LC-E
           DISPLAY "AFTER " WS-LC-E
           TERMINATE RPT
           CLOSE REPFILE
           STOP RUN.
