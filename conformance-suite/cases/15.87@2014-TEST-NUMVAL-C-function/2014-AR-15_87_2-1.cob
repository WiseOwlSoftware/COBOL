      *>--- conformance-case
      *> id: 2014-AR-15_87_2-1
      *> rules: [2014-AR-15.87.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.87.2 AR1 (TEST-NUMVAL-C function). A refusal: the rule
      *> forbids line 12 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1627 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r25 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADJTNC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NE PIC $$9.99.
       01 X PIC X(5) VALUE "$1.50".
       01 T PIC 9(3).
       01 NC PIC N(2) VALUE N"U".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1.5 TO NE
           COMPUTE T = FUNCTION TEST-NUMVAL-C(NE)
           STOP RUN.
