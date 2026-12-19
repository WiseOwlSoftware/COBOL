      *>--- conformance-case
      *> id: SR-8_3_3_5_3-2
      *> rules: [SR-8.3.3.5.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.3.3.5.3 SR2 (National literals). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC N(5).
       01 WS-L PIC 9.
       01  WS-L-E PIC X.
       PROCEDURE DIVISION.
           MOVE N'ABC' TO WS-N
           IF WS-N = N'ABC  '
               DISPLAY 'EQUAL'
           ELSE
               DISPLAY 'NOT EQUAL'
           END-IF
           MOVE FUNCTION LENGTH(N'ABC') TO WS-L
           MOVE WS-L TO WS-L-E
           DISPLAY WS-L-E
           IF WS-N(2:1) = N'B'
               DISPLAY 'SECOND B'
           ELSE
               DISPLAY 'SECOND NOT B'
           END-IF
           STOP RUN.
