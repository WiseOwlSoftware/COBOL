      *>--- conformance-case
      *> id: SR-13_18_39_3-6
      *> rules: [SR-13.18.39.3-6]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.39.3 SR6 (PAGE clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PAGECL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-TXT     PIC X(4) VALUE "ROW ".
       01  WS-PAGE    PIC 9.
       01  WS-LINE    PIC 9.
       01  WS-PAGE-E PIC X.
       01  WS-LINE-E PIC X.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 5 LINES
           HEADING IS 1
           FIRST DETAIL IS 1
           LAST DETAIL IS 3
           FOOTING IS 3.
       01  DL TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(4) SOURCE IS WS-TXT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DL
           GENERATE DL
           GENERATE DL
           MOVE PAGE-COUNTER TO WS-PAGE
           MOVE LINE-COUNTER TO WS-LINE
           MOVE WS-PAGE TO WS-PAGE-E
           MOVE WS-LINE TO WS-LINE-E
           DISPLAY "P" WS-PAGE-E " L" WS-LINE-E
           GENERATE DL
           MOVE PAGE-COUNTER TO WS-PAGE
           MOVE LINE-COUNTER TO WS-LINE
           MOVE WS-PAGE TO WS-PAGE-E
           MOVE WS-LINE TO WS-LINE-E
           DISPLAY "P" WS-PAGE-E " L" WS-LINE-E
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
