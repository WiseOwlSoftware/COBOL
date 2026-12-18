      *>--- conformance-case
      *> id: 2002-GR-13_7_3-p1
      *> rules: [2002-GR-13.7.3-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.7.3 p1 (Report section). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDTEST2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RDTEST2.OUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-PC PIC 99.
       01  WS-LC PIC 99.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 20 LINES
           HEADING 1
           FIRST DETAIL 3
           LAST DETAIL 18.
       01  DL TYPE IS DETAIL LINE NUMBER IS 5.
           05 COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DL
           MOVE PAGE-COUNTER OF RPT TO WS-PC
           MOVE LINE-COUNTER OF RPT TO WS-LC
           DISPLAY "PC=" WS-PC " LC=" WS-LC
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
