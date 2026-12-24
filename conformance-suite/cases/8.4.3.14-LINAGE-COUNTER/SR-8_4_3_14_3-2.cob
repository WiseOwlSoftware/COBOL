      *>--- conformance-case
      *> id: SR-8_4_3_14_3-2
      *> rules: [SR-8.4.3.14.3-2, 2014-SR-8.4.2.14.2-2]
      *> accept: {from: 2014}
      *> requires: [A.3-37, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.14.3 SR2 (LINAGE-COUNTER). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "LCOUT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT
           LINAGE IS 10 LINES.
       01  RPT-REC          PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-LC            PIC 9(2).
       01  WS-LC-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT
           MOVE LINAGE-COUNTER TO WS-LC
           MOVE WS-LC TO WS-LC-E
           DISPLAY "LC=" WS-LC-E
           IF LINAGE-COUNTER = 1
               DISPLAY "AT LINE ONE"
           ELSE
               DISPLAY "NOT LINE ONE"
           END-IF
           MOVE "HELLO" TO RPT-REC
           WRITE RPT-REC BEFORE ADVANCING 2 LINES
           MOVE LINAGE-COUNTER TO WS-LC
           MOVE WS-LC TO WS-LC-E
           DISPLAY "LC=" WS-LC-E
           CLOSE RPT
           STOP RUN.
