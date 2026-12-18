      *>--- conformance-case
      *> id: 2002-GR-13_16_37_3-1
      *> rules: [2002-GR-13.16.37.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.37.3 GR1 (PAGE clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PAGETST2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REPORT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  REPORT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-LC PIC 99.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 10 LINES.
       01  DETAIL-LINE TYPE IS DETAIL.
           05  LINE NUMBER IS 1.
               10  COLUMN 1 PIC X(5) VALUE "HELLO".
           05  LINE NUMBER IS PLUS 1.
               10  COLUMN 1 PIC X(5) VALUE "WORLD".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REPORT-FILE
           INITIATE RPT
           GENERATE DETAIL-LINE
           MOVE LINE-COUNTER TO WS-LC
           DISPLAY "LC=" WS-LC
           TERMINATE RPT
           CLOSE REPORT-FILE
           STOP RUN.
