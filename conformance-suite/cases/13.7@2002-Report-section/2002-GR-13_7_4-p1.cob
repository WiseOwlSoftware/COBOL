      *>--- conformance-case
      *> id: 2002-GR-13_7_4-p1
      *> rules: [2002-GR-13.7.4-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.7.4 p1 (Report section). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RGTEST2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REPFILE ASSIGN TO "REPOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  REPFILE
           REPORT IS REP1.
       WORKING-STORAGE SECTION.
       01  WS-NAME   PIC X(5) VALUE "WORLD".
       01  WS-LC     PIC 99.
       REPORT SECTION.
       RD  REP1.
       01  DET-GRP TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1  PIC X(5) VALUE "HELLO".
           05  COLUMN 7  PIC X(5) SOURCE WS-NAME.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REPFILE
           INITIATE REP1
           MOVE LINE-COUNTER TO WS-LC
           DISPLAY "LC0=" WS-LC
           GENERATE DET-GRP
           MOVE LINE-COUNTER TO WS-LC
           DISPLAY "LC1=" WS-LC
           GENERATE DET-GRP
           MOVE LINE-COUNTER TO WS-LC
           DISPLAY "LC2=" WS-LC
           TERMINATE REP1
           CLOSE REPFILE
           STOP RUN.
