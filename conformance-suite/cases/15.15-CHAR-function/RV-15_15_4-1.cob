      *>--- conformance-case
      *> id: RV-15_15_4-1
      *> rules: [RV-15.15.4-1, RV-15.6-T21.9, RV-15.15.1-p1,
      *>    RV-15.15.1-p2, 2014-RV-15.6-T22.8, 2014-AR-15.14.2-1,
      *>    2014-RV-15.14.3-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.15.4 RV1 (CHAR function). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CHARTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. TESTCOMP
           PROGRAM COLLATING SEQUENCE IS MY-ALPHA.
       SPECIAL-NAMES.
           ALPHABET MY-ALPHA IS "Z" "Y" "X".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-C PIC X.
       PROCEDURE DIVISION.
           MOVE FUNCTION CHAR(1) TO WS-C
           DISPLAY WS-C
           MOVE FUNCTION CHAR(2) TO WS-C
           DISPLAY WS-C
           MOVE FUNCTION CHAR(3) TO WS-C
           DISPLAY WS-C
           MOVE FUNCTION CHAR(FUNCTION ORD("Q")) TO WS-C
           DISPLAY WS-C
           STOP RUN.
