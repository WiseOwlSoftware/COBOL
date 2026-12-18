      *>--- conformance-case
      *> id: 2002-AR-15_13_2-2
      *> rules: [2002-AR-15.13.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.13.2 AR2 (CHAR function). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CHARAR2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. THIS-MACHINE
           PROGRAM COLLATING SEQUENCE IS STD1.
       SPECIAL-NAMES.
           ALPHABET STD1 IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 999.
       01 WS-C PIC X.
       PROCEDURE DIVISION.
           MOVE FUNCTION CHAR(66) TO WS-C
           DISPLAY WS-C
           MOVE FUNCTION CHAR(49) TO WS-C
           DISPLAY WS-C
           MOVE FUNCTION CHAR(98) TO WS-C
           DISPLAY WS-C
           MOVE FUNCTION ORD(FUNCTION CHAR(1)) TO WS-N
           DISPLAY WS-N
           MOVE FUNCTION ORD(FUNCTION CHAR(128)) TO WS-N
           DISPLAY WS-N
           STOP RUN.
