      *>--- conformance-case
      *> id: GR-13_18_22_4-2
      *> rules: [GR-13.18.22.4-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.22.4 GR2 (EXTERNAL clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2023:13.18.22.4 GR2: MY-ITEM, of level 1, has the external
      *> type. Fails if it is refused at that level, or lacks the
      *> description of the type.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTTYPE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EXT-T TYPEDEF EXTERNAL PIC X(5).
       01 MY-ITEM TYPE EXT-T.
       PROCEDURE DIVISION.
           MOVE "HELLO" TO MY-ITEM
           DISPLAY MY-ITEM
           STOP RUN.
