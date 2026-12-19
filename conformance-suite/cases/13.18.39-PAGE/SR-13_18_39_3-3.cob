      *>--- conformance-case
      *> id: SR-13_18_39_3-3
      *> rules: [SR-13.18.39.3-3]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.39.3 SR3 (PAGE clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PAGECLS.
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
       01  WS-PC PIC 99.
       01  WS-LC-E PIC Z9.
       01  WS-PC-E PIC Z9.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 20 LINES
           HEADING 1
           FIRST DETAIL 5
           LAST DETAIL 15
           FOOTING 18.
       01  DL TYPE DETAIL LINE NUMBER 6.
           05 COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REPFILE
           INITIATE RPT
           GENERATE DL
           MOVE LINE-COUNTER OF RPT TO WS-LC
           MOVE PAGE-COUNTER OF RPT TO WS-PC
           MOVE WS-LC TO WS-LC-E
           MOVE WS-PC TO WS-PC-E
           DISPLAY WS-LC-E " " WS-PC-E
           GENERATE DL
           MOVE LINE-COUNTER OF RPT TO WS-LC
           MOVE PAGE-COUNTER OF RPT TO WS-PC
           MOVE WS-LC TO WS-LC-E
           MOVE WS-PC TO WS-PC-E
           DISPLAY WS-LC-E " " WS-PC-E
           TERMINATE RPT
           CLOSE REPFILE
           STOP RUN.
