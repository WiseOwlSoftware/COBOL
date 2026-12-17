      *>--- conformance-case
      *> id: 2002-FMT-13_16_20_1
      *> rules: [2002-FMT-13.16.20.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.20.1 (EXTERNAL clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  EXT-ITEM IS EXTERNAL AS "EXTITEM" PIC X(5).
       PROCEDURE DIVISION.
           MOVE "HELLO" TO EXT-ITEM
           DISPLAY EXT-ITEM
           STOP RUN.
