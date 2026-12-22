      *>--- conformance-case
      *> id: GR-13_18_54_4-1
      *> rules: [GR-13.18.54.4-1, DOC-A.4.11-17, GR-13.8.6.2.3-p1,
      *>    GR-13.8.6.3-p1, 2014-GR-13.18.54.3-1, 2014-GR-13.18.54.3-3]
      *> accept: {from: 2014}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.54.4 GR1 (SUM clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUMCTR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-VAL     PIC S99 VALUE ZERO.
       01  WS-OUT     PIC -9(3).
       REPORT SECTION.
       RD  RPT
           CONTROL IS FINAL.
       01  DET-LINE TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC -99 SOURCE WS-VAL.
       01  TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           05  SUM-TOTAL COLUMN 1 PIC ZZ9 SUM WS-VAL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           MOVE 5 TO WS-VAL
           GENERATE DET-LINE
           MOVE -8 TO WS-VAL
           GENERATE DET-LINE
           MOVE SUM-TOTAL TO WS-OUT
           DISPLAY WS-OUT
           IF SUM-TOTAL < 0
               DISPLAY "NEGATIVE"
           ELSE
               DISPLAY "NOT NEGATIVE"
           END-IF
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
