      *>--- conformance-case
      *> id: SR-13_18_5_3-2
      *> rules: [SR-13.18.5.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.5.3 SR2 (BASED clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BASEDFIX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-SRC.
          05 WS-A PIC X(3) VALUE "ABC".
          05 WS-B PIC 9(2) VALUE 42.
       01 B-GRP BASED.
          05 B-A PIC X(3).
          05 B-B PIC 9(2).
       01  B-B-E PIC Z9.
       PROCEDURE DIVISION.
           SET ADDRESS OF B-GRP TO ADDRESS OF WS-SRC
           DISPLAY B-A
           MOVE B-B TO B-B-E
           DISPLAY B-B-E
           MOVE "XYZ" TO B-A
           MOVE 7 TO B-B
           DISPLAY WS-SRC
           STOP RUN.
