      *>--- conformance-case
      *> id: SR-14_9_25_3-7
      *> rules: [SR-14.9.25.3-7, 2014-SR-14.9.24.2-7]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.9.25.3 SR7 (MOVE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLZERO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  B-ITEM PIC 1(4) USAGE DISPLAY.
       01  B-ITEM-E PIC X(4).
       PROCEDURE DIVISION.
           MOVE B"1010" TO B-ITEM
           MOVE B-ITEM TO B-ITEM-E
           DISPLAY B-ITEM-E
           MOVE ZERO TO B-ITEM
           MOVE B-ITEM TO B-ITEM-E
           DISPLAY B-ITEM-E
           MOVE B"0110" TO B-ITEM
           MOVE B-ITEM TO B-ITEM-E
           DISPLAY B-ITEM-E
           MOVE ZEROS TO B-ITEM
           MOVE B-ITEM TO B-ITEM-E
           DISPLAY B-ITEM-E
           STOP RUN.
