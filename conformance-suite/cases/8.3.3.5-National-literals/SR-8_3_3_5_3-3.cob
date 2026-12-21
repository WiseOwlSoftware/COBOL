      *>--- conformance-case
      *> id: SR-8_3_3_5_3-3
      *> rules: [SR-8.3.3.5.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.3.3.5.3 SR3 (National literals). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC N(3) VALUE N'A"B'.
       01 WS-M PIC N(3) VALUE N"X'Y".
       01 WS-L PIC 9.
       01  WS-L-E PIC X.
       PROCEDURE DIVISION.
           MOVE FUNCTION LENGTH(N"A""B") TO WS-L
           MOVE WS-L TO WS-L-E
           DISPLAY WS-L-E
           IF WS-N = N"A""B"
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           MOVE FUNCTION LENGTH(N'X''Y') TO WS-L
           MOVE WS-L TO WS-L-E
           DISPLAY WS-L-E
           IF WS-M = N'X''Y'
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           STOP RUN.
