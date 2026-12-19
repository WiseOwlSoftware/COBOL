      *>--- conformance-case
      *> id: 2002-SR-13_16_61_2-28
      *> rules: [2002-SR-13.16.61.2-28]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.61.2 SR28 (VALUE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VAL88TH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 99 VALUE 5.
          88 N-LOW VALUE 1 THROUGH 10.
          88 N-HIGH VALUE 50 THRU 99.
       01  N-E PIC Z9.
       PROCEDURE DIVISION.
           IF N-LOW
              DISPLAY "5 LOW"
           ELSE
              DISPLAY "5 NOT LOW"
           END-IF
           MOVE 10 TO N
           IF N-LOW
              DISPLAY "10 LOW"
           ELSE
              DISPLAY "10 NOT LOW"
           END-IF
           MOVE 11 TO N
           IF N-LOW
              DISPLAY "11 LOW"
           ELSE
              DISPLAY "11 NOT LOW"
           END-IF
           IF N-HIGH
              DISPLAY "11 HIGH"
           ELSE
              DISPLAY "11 NOT HIGH"
           END-IF
           SET N-HIGH TO TRUE
           MOVE N TO N-E
           DISPLAY N-E
           IF N-HIGH
              DISPLAY "HIGH SET"
           END-IF
           STOP RUN.
