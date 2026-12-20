      *>--- conformance-case
      *> id: SR-13_10_3-9
      *> rules: [SR-13.10.3-9]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.10.3 SR9 (Constant entry). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONSTDUP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MY-CONST CONSTANT AS 42.
       01 MY-CONST CONSTANT AS 42.
       01 SUM-CONST CONSTANT AS 2 + 3.
       01 SUM-CONST CONSTANT AS 2 + 3.
       01 WS-NUM PIC 99 VALUE MY-CONST.
       01 WS-SUM PIC 9.
       PROCEDURE DIVISION.
           MOVE SUM-CONST TO WS-SUM
           DISPLAY WS-NUM
           DISPLAY WS-SUM
           STOP RUN.
