      *>--- conformance-case
      *> id: 2002-GR-13_16_52_3-12
      *> rules: [2002-GR-13.16.52.3-12]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.52.3 GR12 (SUM clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUMALT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-AMT  PIC 999 VALUE 5.
       01  WS-OUT  PIC 99999.
       REPORT SECTION.
       RD  RPT
           CONTROL IS FINAL.
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC 999 SOURCE WS-AMT.
       01  TYPE IS CONTROL FOOTING FINAL LINE NUMBER IS PLUS 1.
           05  TOT COLUMN 1 PIC 9(5) SUM WS-AMT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           MOVE TOT TO WS-OUT
           DISPLAY WS-OUT
           MOVE 42 TO TOT
           ADD 1 TO TOT
           MOVE TOT TO WS-OUT
           DISPLAY WS-OUT
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
