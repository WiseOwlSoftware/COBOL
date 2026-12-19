      *>--- conformance-case
      *> id: SR-13_18_39_3-4
      *> rules: [SR-13.18.39.3-4]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.39.3 SR4 (PAGE clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PAGEORD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-LC  PIC 99.
       01  WS-PC  PIC 99.
       01  WS-LC-E PIC Z9.
       01  WS-PC-E PIC Z9.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 20 LINES
               FOOTING 18
               LAST DETAIL 15
               FIRST DETAIL 5
               LAST CONTROL HEADING 12
               HEADING 2.
       01  DET TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(4) VALUE "LINE".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DET
           MOVE LINE-COUNTER TO WS-LC
           MOVE PAGE-COUNTER TO WS-PC
           MOVE WS-LC TO WS-LC-E
           MOVE WS-PC TO WS-PC-E
           DISPLAY "LC=" WS-LC-E " PC=" WS-PC-E
           GENERATE DET
           MOVE LINE-COUNTER TO WS-LC
           MOVE WS-LC TO WS-LC-E
           DISPLAY "LC=" WS-LC-E
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
