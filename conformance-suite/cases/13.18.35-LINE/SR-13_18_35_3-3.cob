      *>--- conformance-case
      *> id: SR-13_18_35_3-3
      *> rules: [SR-13.18.35.3-3, 2014-SR-13.18.33.2-4,
      *>    2014-SR-13.18.35.2-4, 2014-SR-13.18.35.2-3,
      *>    2002-SR-13.16.33.2-3]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.35.3 SR3 (LINE clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LINECLS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REPORT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  REPORT-FILE
           REPORT IS REP-1.
       WORKING-STORAGE SECTION.
       01  WS-LC              PIC 99.
       01  WS-LC-E PIC Z9.
       REPORT SECTION.
       RD  REP-1
           PAGE LIMIT IS 20 LINES.
       01  DET-1 TYPE IS DETAIL.
           05  LINE NUMBER IS 3.
               10  COLUMN 1  PIC X(3) VALUE "ABC".
           05  LINE NUMBER IS PLUS 0.
               10  COLUMN 10 PIC X(3) VALUE "DEF".
       01  DET-2 TYPE IS DETAIL.
           05  LINE NUMBER IS PLUS 2.
               10  COLUMN 1  PIC X VALUE "X".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REPORT-FILE
           INITIATE REP-1
           GENERATE DET-1
           MOVE LINE-COUNTER TO WS-LC
           MOVE WS-LC TO WS-LC-E
           DISPLAY "LC1=" WS-LC-E
           GENERATE DET-2
           MOVE LINE-COUNTER TO WS-LC
           MOVE WS-LC TO WS-LC-E
           DISPLAY "LC2=" WS-LC-E
           TERMINATE REP-1
           CLOSE REPORT-FILE
           STOP RUN.
