      *>--- conformance-case
      *> id: SR-14_9_39_3-3
      *> rules: [SR-14.9.39.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.39.3 SR3 (SET statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETIDX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL.
           05  ELEM PIC X OCCURS 5 TIMES INDEXED BY IX.
       01  WS-IDX USAGE INDEX.
       01  WS-N   PIC 9.
       01  WS-N-E PIC X.
       PROCEDURE DIVISION.
           MOVE "ABCDE" TO TBL
           SET IX TO 3
           SET WS-IDX TO IX
           SET IX TO 1
           SET IX TO WS-IDX
           SET WS-N TO IX
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           DISPLAY ELEM (IX)
           STOP RUN.
