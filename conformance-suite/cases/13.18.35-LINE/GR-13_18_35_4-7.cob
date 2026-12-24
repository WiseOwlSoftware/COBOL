      *>--- conformance-case
      *> id: GR-13_18_35_4-7
      *> rules: [GR-13.18.35.4-7, 2014-GR-13.18.35.3-7]
      *> accept: {from: 2014}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.35.4 GR7 (LINE clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LINECL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-LC PIC 99.
       01  WS-LC-E PIC Z9.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 60 LINES.
       01  DET TYPE IS DETAIL.
           05  LINE NUMBER IS 4.
               10  COLUMN NUMBER IS 1 PIC X(5) VALUE "AAAAA".
           05  LINE NUMBER IS 6.
               10  COLUMN NUMBER IS 1 PIC X(5) VALUE "BBBBB".
           05  LINE NUMBER IS PLUS 3.
               10  COLUMN NUMBER IS 1 PIC X(5) VALUE "CCCCC".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DET
           MOVE LINE-COUNTER OF RPT TO WS-LC
           MOVE WS-LC TO WS-LC-E
           DISPLAY WS-LC-E
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
