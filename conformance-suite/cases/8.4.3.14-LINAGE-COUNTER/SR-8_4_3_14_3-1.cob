      *>--- conformance-case
      *> id: SR-8_4_3_14_3-1
      *> rules: [SR-8.4.3.14.3-1, 2014-FMT-13.4.4.1,
      *>    2014-SR-8.4.2.14.2-1]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.14.3 SR1 (LINAGE-COUNTER). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT-FILE ASSIGN TO "LCOUT.TXT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT-FILE
           LINAGE IS 10 LINES.
       01  PRT-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-N PIC 9(2).
       01  WS-N-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT-FILE
           MOVE LINAGE-COUNTER TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           IF LINAGE-COUNTER = 1
               DISPLAY "ONE"
           ELSE
               DISPLAY "NOT ONE"
           END-IF
           CLOSE PRT-FILE
           STOP RUN.
