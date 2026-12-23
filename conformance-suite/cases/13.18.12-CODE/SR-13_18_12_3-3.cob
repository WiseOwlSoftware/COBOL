      *>--- conformance-case
      *> id: SR-13_18_12_3-3
      *> rules: [SR-13.18.12.3-3, 2014-SR-13.18.12.2-3, 2014-FMT-13.8.1]
      *> accept: {from: 2014}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.12.3 SR3 (CODE clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CODECLS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORTS ARE R1 R2.
       WORKING-STORAGE SECTION.
       01  WS-N PIC 9.
       01  WS-N-E PIC X.
       REPORT SECTION.
       RD  R1
           CODE "AA".
       01  D1 TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(5) VALUE "HELLO".
       RD  R2
           CODE "BB".
       01  D2 TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(5) VALUE "WORLD".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE R1 R2
           GENERATE D1
           GENERATE D1
           GENERATE D2
           MOVE LINE-COUNTER OF R1 TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY "R1 " WS-N-E
           MOVE LINE-COUNTER OF R2 TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY "R2 " WS-N-E
           TERMINATE R1 R2
           CLOSE RPT-FILE
           DISPLAY "DONE"
           STOP RUN.
