      *>--- conformance-case
      *> id: SR-13_18_63_3-33
      *> rules: [SR-13.18.63.3-33]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.63.3 SR33 (VALUE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T88THRU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 99 VALUE 5.
          88 N-LOW VALUE 1 THRU 9.
          88 N-HIGH VALUES ARE 10 THROUGH 20, 50.
       01  WS-N-E PIC Z9.
       PROCEDURE DIVISION.
           IF N-LOW
              DISPLAY "LOW"
           ELSE
              DISPLAY "NOT LOW"
           END-IF
           IF N-HIGH
              DISPLAY "HIGH"
           ELSE
              DISPLAY "NOT HIGH"
           END-IF
           MOVE 15 TO WS-N
           IF N-LOW
              DISPLAY "LOW"
           ELSE
              DISPLAY "NOT LOW"
           END-IF
           IF N-HIGH
              DISPLAY "HIGH"
           ELSE
              DISPLAY "NOT HIGH"
           END-IF
           MOVE 50 TO WS-N
           IF N-HIGH
              DISPLAY "HIGH"
           ELSE
              DISPLAY "NOT HIGH"
           END-IF
           SET N-LOW TO TRUE
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           STOP RUN.
