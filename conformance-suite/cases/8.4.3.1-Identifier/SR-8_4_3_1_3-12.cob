      *>--- conformance-case
      *> id: SR-8_4_3_1_3-12
      *> rules: [SR-8.4.3.1.3-12, 2014-SR-8.4.2.1.2-12]
      *> accept: {from: 2014}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.1.3 SR12 (Identifier). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. QRCTR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORTS ARE R1 R2.
       WORKING-STORAGE SECTION.
       01  WS-P1  PIC 9.
       01  WS-P2  PIC 9.
       01  WS-L1  PIC 9.
       01  WS-P1-E PIC X.
       01  WS-P2-E PIC X.
       01  WS-L1-E PIC X.
       REPORT SECTION.
       RD  R1.
       01  D1 TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(5) VALUE "HELLO".
       RD  R2.
       01  D2 TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(5) VALUE "WORLD".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE R1 R2
           ADD 4 TO PAGE-COUNTER OF R2
           MOVE PAGE-COUNTER OF R1 TO WS-P1
           MOVE PAGE-COUNTER OF R2 TO WS-P2
           MOVE LINE-COUNTER OF R1 TO WS-L1
           MOVE WS-P1 TO WS-P1-E
           DISPLAY "P1=" WS-P1-E
           MOVE WS-P2 TO WS-P2-E
           DISPLAY "P2=" WS-P2-E
           MOVE WS-L1 TO WS-L1-E
           DISPLAY "L1=" WS-L1-E
           TERMINATE R1 R2
           CLOSE RPT-FILE
           STOP RUN.
