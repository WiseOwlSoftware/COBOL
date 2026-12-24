      *>--- conformance-case
      *> id: 2002-FMT-13_12_1-2
      *> rules: [2002-FMT-13.12.1, 2014-FMT-13.18.39.1,
      *>    2014-FMT-13.14.1]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.10]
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
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT1.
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
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT1
           TERMINATE RPT1
           CLOSE RPT-FILE
           DISPLAY "RD OK"
           STOP RUN.
