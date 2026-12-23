      *>--- conformance-case
      *> id: 2014-AR-15_87_2-1-13
      *> rules: [2014-AR-15.87.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.87.2 AR1 (TEST-NUMVAL-C function). A refusal: the rule
      *> forbids line 10 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1627 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r25 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A15872-1-NUMERIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(5) VALUE "$1.50".
       01 T PIC 9(3).
       01 N PIC 9(3) VALUE 5.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE T = FUNCTION TEST-NUMVAL-C(N)
           STOP RUN.
