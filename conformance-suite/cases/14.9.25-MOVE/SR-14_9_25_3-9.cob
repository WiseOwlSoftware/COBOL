      *>--- conformance-case
      *> id: SR-14_9_25_3-9
      *> rules: [SR-14.9.25.3-9]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:14.9.25.3 SR9 (MOVE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VLGMOVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT-A PIC 9 VALUE 3.
       01 CNT-B PIC 9 VALUE 5.
       01 GRP-A.
          05 A-ITEM PIC X OCCURS 1 TO 5 TIMES DEPENDING ON CNT-A.
       01 GRP-B.
          05 B-ITEM PIC X OCCURS 1 TO 5 TIMES DEPENDING ON CNT-B.
       PROCEDURE DIVISION.
           MOVE "ZZZZZ" TO GRP-B
           MOVE 3 TO CNT-B
           MOVE "A" TO A-ITEM (1)
           MOVE "B" TO A-ITEM (2)
           MOVE "C" TO A-ITEM (3)
           MOVE GRP-A TO GRP-B
           DISPLAY GRP-B
           MOVE 5 TO CNT-B
           MOVE GRP-A TO GRP-B
           DISPLAY "[" GRP-B "]"
           STOP RUN.
