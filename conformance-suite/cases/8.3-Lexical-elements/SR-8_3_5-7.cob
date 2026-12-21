      *>--- conformance-case
      *> id: SR-8_3_5-7
      *> rules: [SR-8.3.5-7]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.3.5 SR7 (Lexical elements). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLONT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TEXT  PIC X(10) VALUE "ABCDEFGHIJ".
       01 WS-START PIC 9 VALUE 3.
       01 WS-LEN   PIC 9 VALUE 2.
       PROCEDURE DIVISION.
           DISPLAY WS-TEXT(2:3)
           DISPLAY WS-TEXT(WS-START:4)
           DISPLAY WS-TEXT(8:)
           DISPLAY WS-TEXT(WS-START + 1:WS-LEN)
           STOP RUN.
