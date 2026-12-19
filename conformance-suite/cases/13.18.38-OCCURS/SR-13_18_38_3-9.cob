      *>--- conformance-case
      *> id: SR-13_18_38_3-9
      *> rules: [SR-13.18.38.3-9]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.38.3 SR9 (OCCURS clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ODOTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 3.
       01 T.
          05 E PIC X OCCURS 1 TO 5 TIMES DEPENDING ON N.
       PROCEDURE DIVISION.
           MOVE "A" TO E(1)
           MOVE "B" TO E(2)
           MOVE "C" TO E(3)
           DISPLAY T
           MOVE 2 TO N
           DISPLAY T
           STOP RUN.
