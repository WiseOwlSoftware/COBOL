      *>--- conformance-case
      *> id: GR-13_18_40_4-17
      *> rules: [GR-13.18.40.4-17]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.40.4 GR17 (PICTURE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICLEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A-ITEM PIC X(5).
       01 N-ITEM PIC 9(3).
       01 L-ITEM PIC 9(2).
       PROCEDURE DIVISION.
           MOVE "ABCDEFGH" TO A-ITEM
           DISPLAY "[" A-ITEM "]"
           MOVE "AB" TO A-ITEM
           DISPLAY "[" A-ITEM "]"
           MOVE 12345 TO N-ITEM
           DISPLAY "[" N-ITEM "]"
           MOVE FUNCTION LENGTH(A-ITEM) TO L-ITEM
           DISPLAY L-ITEM
           STOP RUN.
