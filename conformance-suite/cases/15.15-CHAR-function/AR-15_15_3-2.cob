      *>--- conformance-case
      *> id: AR-15_15_3-2
      *> rules: [AR-15.15.3-2, 2014-RV-15.6-T22.8, 2014-AR-15.14.2-1,
      *>    2014-AR-15.14.2-2, RV-15.6-T21.9]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:15.15.3 AR2 (CHAR function). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CHARTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS ASC.
       SPECIAL-NAMES.
           ALPHABET ASC IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 999.
       01  WS-N-E PIC ZZ9.
       PROCEDURE DIVISION.
           DISPLAY FUNCTION CHAR(66)
           DISPLAY FUNCTION CHAR(98)
           COMPUTE WS-N = FUNCTION ORD(FUNCTION CHAR(128))
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           COMPUTE WS-N = FUNCTION ORD(FUNCTION CHAR(1))
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           STOP RUN.
