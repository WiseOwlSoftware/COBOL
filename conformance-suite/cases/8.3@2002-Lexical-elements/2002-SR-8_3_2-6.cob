      *>--- conformance-case
      *> id: 2002-SR-8_3_2-6
      *> rules: [2002-SR-8.3.2-6, 2014-SR-8.3.2-6, SR-8.3.5-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.3.2 SR6 (Lexical elements). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PSTXT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(5) VALUE "ALPHA".
       01 WS-B PIC X(4) VALUE "BETA".
       PROCEDURE DIVISION.
           REPLACE ==WS-X== BY ==WS-B==, ==WS-Y== BY ==WS-A==.
           DISPLAY WS-X.
           DISPLAY WS-Y.
           REPLACE ==WS-X== BY ==WS-A==; ==WS-Y== BY ==WS-B== .
           DISPLAY WS-X.
           DISPLAY WS-Y.
           REPLACE OFF.
           STOP RUN.
