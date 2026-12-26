      *>--- conformance-case
      *> id: 2002-FMT-13_12_1-2
      *> rules: [2002-FMT-13.12.1, 2014-FMT-13.18.39.1, 2014-FMT-13.14.1,
      *>    FMT-13.4.5.2, 2002-FMT-13.16.44.1]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:13.12.1 (Report description entry). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDFMT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
           SELECT RPT-FILE2 ASSIGN TO "RPTOUT2".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORTS RPT1 RPT2.
       FD  RPT-FILE2 REPORT RPT3.
       WORKING-STORAGE SECTION.
       01  WS-KEY     PIC X(3) VALUE "AAA".
       01  WS-VAL     PIC X(5) VALUE "HELLO".
       REPORT SECTION.
       RD  RPT1
           CONTROLS ARE FINAL WS-KEY
           PAGE LIMITS ARE 20 LINES 80 COLUMNS
           HEADING IS 1
           FIRST DE IS 3
           LAST CH IS 10
           LAST DE IS 18
           FOOTING IS 19.
       01  DET-LINE TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) SOURCE WS-VAL.
       RD  RPT2 CONTROLS FINAL WS-KEY
           PAGE 20
           HEADING 1
           FIRST DETAIL 3
           LAST CONTROL HEADING 10
           LAST DETAIL 18
           FOOTING 19.
       01  DET-LINE2 TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) SOURCE WS-VAL.
       RD  RPT3 CONTROL WS-KEY.
       01  DET-LINE3 TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) SOURCE WS-VAL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE RPT-FILE2
           INITIATE RPT1 RPT2 RPT3
           TERMINATE RPT1 RPT2 RPT3
           CLOSE RPT-FILE RPT-FILE2
           DISPLAY "RD OK"
           STOP RUN.
