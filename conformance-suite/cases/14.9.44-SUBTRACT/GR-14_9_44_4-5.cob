      *>--- conformance-case
      *> id: GR-14_9_44_4-5
      *> rules: [GR-14.9.44.4-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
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
       PROCEDURE DIVISION.
           SUBTRACT CORRESPONDING GRP-A FROM GRP-B
           DISPLAY ITEM-X OF GRP-B
           DISPLAY ITEM-Y OF GRP-B
           DISPLAY ITEM-W OF GRP-B
           DISPLAY ITEM-X OF GRP-A
           DISPLAY ITEM-Z OF GRP-A
           STOP RUN.
