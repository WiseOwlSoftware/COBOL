      *>--- conformance-case
      *> id: SR-13_16_3-11
      *> rules: [SR-13.16.3-11]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.16.3 SR11 (Data description entry). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ELEMCL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP.
          05 J-ITEM PIC X(5) JUSTIFIED RIGHT.
          05 B-ITEM PIC 9(3) BLANK WHEN ZERO.
       PROCEDURE DIVISION.
           MOVE "AB" TO J-ITEM
           MOVE 0 TO B-ITEM
           DISPLAY "[" J-ITEM "]"
           DISPLAY "[" B-ITEM "]"
           MOVE 5 TO B-ITEM
           DISPLAY "[" B-ITEM "]"
           STOP RUN.
