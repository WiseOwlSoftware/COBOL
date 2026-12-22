      *>--- conformance-case
      *> id: FMT-13_18_5_2
      *> rules: [FMT-13.18.5.2, 2014-FMT-13.16.1, 2014-FMT-14.9.35.1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.18.5.2 (BASED clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BASEDT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-DATA PIC X(5) VALUE "HELLO".
       01 B-ITEM BASED PIC X(5).
       PROCEDURE DIVISION.
           SET ADDRESS OF B-ITEM TO ADDRESS OF WS-DATA
           DISPLAY B-ITEM
           MOVE "WORLD" TO B-ITEM
           DISPLAY WS-DATA
           STOP RUN.
