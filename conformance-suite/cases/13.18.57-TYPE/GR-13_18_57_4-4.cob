      *>--- conformance-case
      *> id: GR-13_18_57_4-4
      *> rules: [GR-13.18.57.4-4, 2014-GR-13.18.57.3-4]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.57.4 GR4 (TYPE clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> Fails if B-ITEM is not based: SRC would keep DEF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TBASED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-REC TYPEDEF BASED.
          05 T-A PIC X(3).
          05 T-B PIC X(3).
       01 SRC.
          05 FILLER PIC X(6) VALUE "ABCDEF".
       01 B-ITEM TYPE T-REC BASED.
       PROCEDURE DIVISION.
           SET ADDRESS OF B-ITEM TO ADDRESS OF SRC
           DISPLAY T-A OF B-ITEM
           DISPLAY T-B OF B-ITEM
           MOVE "XYZ" TO T-B OF B-ITEM
           DISPLAY SRC
           STOP RUN.
