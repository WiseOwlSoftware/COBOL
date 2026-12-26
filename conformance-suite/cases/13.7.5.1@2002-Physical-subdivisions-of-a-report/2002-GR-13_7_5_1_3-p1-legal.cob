      *>--- conformance-case
      *> id: 2002-GR-13_7_5_1_3-p1-legal
      *> rules: [2002-GR-13.7.5.1.3-p1, 2014-GR-13.8.5.1.3-p1,
      *>    GR-13.18.54.4-5,
      *>    2014-GR-13.18.54.3-5,
      *>    2002-GR-13.16.52.3-5]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:13.7.5.1.3 p1 (Physical subdivisions of a report). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: In 2002 the VALUE literal of a numeric-edited item
      *> must be alphanumeric; WS-ED PIC ZZZZ9 VALUE 0 uses a numeric
      *> literal (allowed only from 2023), so the program is invalid; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWUNPR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT1.
       WORKING-STORAGE SECTION.
       01  WS-AMT PIC 9(5) VALUE 0.
       01  WS-ED  PIC ZZZZ9.
       REPORT SECTION.
       RD  RPT1
           CONTROL IS FINAL.
       01  DET-LINE TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC 9(5) SOURCE WS-AMT.
           05  COLUMN 10 PIC X(4) VALUE "ITEM".
       01  TYPE IS CONTROL FOOTING FINAL LINE PLUS 2.
           05  TOT-UNP PIC 9(5) SUM WS-AMT.
           05  COLUMN 10 PIC 9(5) SOURCE TOT-UNP.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT1
           MOVE TOT-UNP TO WS-ED
           DISPLAY WS-ED
           MOVE 10 TO WS-AMT
           GENERATE DET-LINE
           MOVE 20 TO WS-AMT
           GENERATE DET-LINE
           MOVE 30 TO WS-AMT
           GENERATE DET-LINE
           MOVE TOT-UNP TO WS-ED
           DISPLAY WS-ED
           TERMINATE RPT1
           CLOSE RPT-FILE
           STOP RUN.
