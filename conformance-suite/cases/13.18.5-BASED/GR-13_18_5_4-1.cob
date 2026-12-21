      *>--- conformance-case
      *> id: GR-13_18_5_4-1
      *> rules: [GR-13.18.5.4-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.5.4 GR1 (BASED clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BASEDT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(5) VALUE "HELLO".
       01 WS-Y PIC X(5) VALUE "ABCDE".
       01 B-ITEM PIC X(5) BASED.
       PROCEDURE DIVISION.
           SET ADDRESS OF B-ITEM TO ADDRESS OF WS-X
           DISPLAY B-ITEM
           MOVE "WORLD" TO B-ITEM
           DISPLAY WS-X
           SET ADDRESS OF B-ITEM TO ADDRESS OF WS-Y
           DISPLAY B-ITEM
           MOVE "12345" TO B-ITEM
           DISPLAY WS-Y
           DISPLAY WS-X
           STOP RUN.
