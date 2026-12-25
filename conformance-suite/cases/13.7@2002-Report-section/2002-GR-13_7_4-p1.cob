      *>--- conformance-case
      *> id: 2002-GR-13_7_4-p1
      *> rules: [2002-GR-13.7.4-p1, 2014-GR-13.8.4-p1,
      *>    2002-FMT-13.12.1]
      *> accept: [2002, 2014]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:13.7.4 p1 (Report section). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RGEMPTY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RGEMPTY.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-LC PIC Z9.
       REPORT SECTION.
       RD  RPT.
       01  DET-0 TYPE DETAIL.
       01  DET-1 TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D0 SECTION.
           USE BEFORE REPORTING DET-0.
       D0-P.
           DISPLAY "DET-0".
       END DECLARATIVES.
       MAIN-S SECTION.
       M-P.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DET-0
           MOVE LINE-COUNTER TO WS-LC
           DISPLAY "LC=" WS-LC
           GENERATE DET-1
           MOVE LINE-COUNTER TO WS-LC
           DISPLAY "LC=" WS-LC
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
