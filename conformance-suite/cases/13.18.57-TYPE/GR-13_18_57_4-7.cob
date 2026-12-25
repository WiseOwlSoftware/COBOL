      *>--- conformance-case
      *> id: GR-13_18_57_4-7
      *> rules: [GR-13.18.57.4-7, 2014-GR-13.18.57.3-7,
      *>    2002-GR-13.16.55.3-7]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.57.4 GR7 (TYPE clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UPLIM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "UPLIM.OUT".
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
           PAGE LIMIT 20 LINES
           HEADING 2
           FIRST DETAIL 5
           LAST DETAIL 15
           FOOTING 18.
       01  TYPE PAGE HEADING LINE 2.
           05  COLUMN 1 PIC X(4) VALUE "HEAD".
       01  DET TYPE DETAIL LINE 5.
           05  COLUMN 1 PIC X(4) VALUE "BODY".
       01  TYPE PAGE FOOTING LINE 19.
           05  COLUMN 1 PIC X(4) VALUE "FOOT".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DET
           MOVE LINE-COUNTER OF RPT TO WS-LC
           MOVE PAGE-COUNTER OF RPT TO WS-PC
           MOVE WS-LC TO WS-LC-E
           MOVE WS-PC TO WS-PC-E
           DISPLAY "L" WS-LC-E " P" WS-PC-E
           GENERATE DET
           MOVE LINE-COUNTER OF RPT TO WS-LC
           MOVE PAGE-COUNTER OF RPT TO WS-PC
           MOVE WS-LC TO WS-LC-E
           MOVE WS-PC TO WS-PC-E
           DISPLAY "L" WS-LC-E " P" WS-PC-E
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
