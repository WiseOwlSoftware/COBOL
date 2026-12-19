      *>--- conformance-case
      *> id: SR-14_9_39_3-1
      *> rules: [SR-14.9.39.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.39.3 SR1 (SET statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETIDX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 ELEM PIC X OCCURS 5 TIMES INDEXED BY IX.
       01 WS-IDX USAGE INDEX.
       01 WS-NUM PIC 99 VALUE 0.
       01 WS-NUM2 PIC 99 VALUE 0.
       01  WS-NUM-E PIC Z9.
       01  WS-NUM2-E PIC Z9.
       PROCEDURE DIVISION.
           MOVE "ABCDE" TO TBL.
           SET IX TO 3.
           SET WS-NUM TO IX.
           SET WS-IDX TO IX.
           SET IX TO 1.
           DISPLAY ELEM (IX).
           SET IX TO WS-IDX.
           DISPLAY ELEM (IX).
           SET WS-NUM2 TO IX.
           MOVE WS-NUM TO WS-NUM-E
           DISPLAY WS-NUM-E.
           MOVE WS-NUM2 TO WS-NUM2-E
           DISPLAY WS-NUM2-E.
           STOP RUN.
