      *>--- conformance-case
      *> id: SR-13_18_54_3-6
      *> rules: [SR-13.18.54.3-6, 2014-FMT-13.18.54.1,
      *>    2014-SR-13.18.54.2-6, 2014-GR-13.18.54.3-3,
      *>    GR-13.18.54.4-3, GR-13.18.54.4-7]
      *> accept: {from: 2014}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.54.3 SR6 (SUM clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:13.18.54.4 GR7c1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUMEXPR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-QTY    PIC 99.
       01  WS-PRICE  PIC 99.
       01  WS-OUT    PIC 9(4).
       01  WS-OUT-E PIC ZZZ9.
       REPORT SECTION.
       RD  RPT
           CONTROL IS FINAL.
       01  DET TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC 99 SOURCE WS-QTY.
       01  TYPE IS CONTROL FOOTING FINAL LINE PLUS 1.
           05  TOT COLUMN 1 PIC 9(4) SUM OF WS-QTY * WS-PRICE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           MOVE 2 TO WS-QTY
           MOVE 3 TO WS-PRICE
           GENERATE DET
           MOVE 4 TO WS-QTY
           MOVE 5 TO WS-PRICE
           GENERATE DET
           MOVE TOT TO WS-OUT
           MOVE WS-OUT TO WS-OUT-E
           DISPLAY WS-OUT-E
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
