      *>--- conformance-case
      *> id: GR-14_9_44_4-5
      *> rules: [GR-14.9.44.4-5, 2014-GR-14.9.40.3-5,
      *>    2014-GR-14.9.40.3-6]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.9.44.4 GR5 (SUBTRACT statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBCORR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP-A.
           05 ITEM-X PIC 99 VALUE 5.
           05 ITEM-Y PIC 99 VALUE 3.
           05 ITEM-Z PIC 99 VALUE 7.
       01 GRP-B.
           05 ITEM-Y PIC 99 VALUE 20.
           05 ITEM-X PIC 99 VALUE 10.
           05 ITEM-W PIC 99 VALUE 50.
       01  ITEM-X-E1 PIC Z9.
       01  ITEM-Y-E1 PIC Z9.
       01  ITEM-W-E1 PIC Z9.
       01  ITEM-X-E2 PIC Z9.
       01  ITEM-Z-E1 PIC Z9.
       PROCEDURE DIVISION.
           SUBTRACT CORRESPONDING GRP-A FROM GRP-B
           MOVE ITEM-X OF GRP-B TO ITEM-X-E1
           DISPLAY ITEM-X-E1
           MOVE ITEM-Y OF GRP-B TO ITEM-Y-E1
           DISPLAY ITEM-Y-E1
           MOVE ITEM-W OF GRP-B TO ITEM-W-E1
           DISPLAY ITEM-W-E1
           MOVE ITEM-X OF GRP-A TO ITEM-X-E2
           DISPLAY ITEM-X-E2
           MOVE ITEM-Z OF GRP-A TO ITEM-Z-E1
           DISPLAY ITEM-Z-E1
           STOP RUN.
