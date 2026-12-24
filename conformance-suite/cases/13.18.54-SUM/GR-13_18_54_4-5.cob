      *>--- conformance-case
      *> id: GR-13_18_54_4-5
      *> rules: [GR-13.18.54.4-5, 2014-GR-13.18.54.3-5]
      *> accept: {from: 2014}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.54.4 GR5 (SUM clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUMCTR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REPORT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  REPORT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-AMT  PIC 9(4) VALUE 0.
       01  WS-OUT  PIC 9(4) VALUE 0.
       01  WS-OUT-E PIC ZZZ9.
       REPORT SECTION.
       RD  RPT
           CONTROL IS FINAL.
       01  DL TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC 9(4) SOURCE WS-AMT.
       01  TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           05  TOT-CNT COLUMN 1 PIC 9(4) SUM WS-AMT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REPORT-FILE
           INITIATE RPT
           MOVE 10 TO WS-AMT
           GENERATE DL
           MOVE TOT-CNT TO WS-OUT
           MOVE WS-OUT TO WS-OUT-E
           DISPLAY WS-OUT-E
           MOVE 25 TO WS-AMT
           GENERATE DL
           MOVE TOT-CNT TO WS-OUT
           MOVE WS-OUT TO WS-OUT-E
           DISPLAY WS-OUT-E
           TERMINATE RPT
           CLOSE REPORT-FILE
           STOP RUN.
