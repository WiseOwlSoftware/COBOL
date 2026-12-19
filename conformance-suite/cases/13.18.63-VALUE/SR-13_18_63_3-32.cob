      *>--- conformance-case
      *> id: SR-13_18_63_3-32
      *> rules: [SR-13.18.63.3-32]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.63.3 SR32 (VALUE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. THRUTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 99.
          88 IN-RANGE VALUE 10 THRU 20.
       01  WS-N-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 9 TO WS-N
           PERFORM CHK
           MOVE 10 TO WS-N
           PERFORM CHK
           MOVE 15 TO WS-N
           PERFORM CHK
           MOVE 20 TO WS-N
           PERFORM CHK
           MOVE 21 TO WS-N
           PERFORM CHK
           STOP RUN.
       CHK.
           IF IN-RANGE
              MOVE WS-N TO WS-N-E
              DISPLAY "IN " WS-N-E
           ELSE
              MOVE WS-N TO WS-N-E
              DISPLAY "OUT " WS-N-E
           END-IF.
