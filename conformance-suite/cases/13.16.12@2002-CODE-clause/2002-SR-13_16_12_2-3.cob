      *>--- conformance-case
      *> id: 2002-SR-13_16_12_2-3
      *> rules: [2002-SR-13.16.12.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.12.2 SR3 (CODE clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CODERPT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORTS ARE RPT-A RPT-B.
       WORKING-STORAGE SECTION.
       01  WS-TEXT     PIC X(5) VALUE "HELLO".
       01  WS-PAGE     PIC 9.
       REPORT SECTION.
       RD  RPT-A
           CODE "AA"
           PAGE LIMIT 20 LINES.
       01  DET-A TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) SOURCE WS-TEXT.
       RD  RPT-B
           CODE "BB"
           PAGE LIMIT 20 LINES.
       01  DET-B TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) SOURCE WS-TEXT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT-A RPT-B
           GENERATE DET-A
           GENERATE DET-B
           MOVE PAGE-COUNTER OF RPT-A TO WS-PAGE
           DISPLAY "PAGE A " WS-PAGE
           MOVE PAGE-COUNTER OF RPT-B TO WS-PAGE
           DISPLAY "PAGE B " WS-PAGE
           TERMINATE RPT-A RPT-B
           CLOSE RPT-FILE
           DISPLAY "DONE"
           STOP RUN.
