      *>--- conformance-case
      *> id: FMT-13_18_35_2
      *> rules: [FMT-13.18.35.2]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.35.2 (LINE clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:13.18.35.4 GR4b) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LINECL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE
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
           FIRST DETAIL 2
           LAST DETAIL 18
           FOOTING 18.
       01  DL TYPE IS DETAIL.
           03  LINES ARE 5.
               05  COLUMN 1 PIC X(5) VALUE "HELLO".
           03  LINE NUMBER IS + 2.
               05  COLUMN 1 PIC X(5) VALUE "WORLD".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RFILE
           INITIATE RPT
           MOVE LINE-COUNTER TO WS-LC
           MOVE PAGE-COUNTER TO WS-PC
           MOVE WS-LC TO WS-LC-E
           MOVE WS-PC TO WS-PC-E
           DISPLAY WS-LC-E " " WS-PC-E
           GENERATE DL
           MOVE LINE-COUNTER TO WS-LC
           MOVE PAGE-COUNTER TO WS-PC
           MOVE WS-LC TO WS-LC-E
           MOVE WS-PC TO WS-PC-E
           DISPLAY WS-LC-E " " WS-PC-E
           GENERATE DL
           MOVE LINE-COUNTER TO WS-LC
           MOVE PAGE-COUNTER TO WS-PC
           MOVE WS-LC TO WS-LC-E
           MOVE WS-PC TO WS-PC-E
           DISPLAY WS-LC-E " " WS-PC-E
           TERMINATE RPT
           CLOSE RFILE
           STOP RUN.
