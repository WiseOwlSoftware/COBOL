      *>--- conformance-case
      *> id: SR-14_9_39_3-32
      *> rules: [SR-14.9.39.3-32]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.39.3 SR32 (SET statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETINF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-FLT USAGE FLOAT-BINARY-64.
       PROCEDURE DIVISION.
           MOVE 0 TO WS-FLT
           SET WS-FLT TO FLOAT-INFINITY
           IF WS-FLT > 1.0E300
               DISPLAY "INF GREATER"
           ELSE
               DISPLAY "INF NOT GREATER"
           END-IF
           DISPLAY "DONE"
           STOP RUN.
