      *>--- conformance-case
      *> id: 2014-AR-15_63_2-1
      *> rules: [2014-AR-15.63.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.63.2 AR1 (NUMVAL-C function). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1627 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r26 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> REFUSE COBOL1627: argument-1 of class numeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DRAFT073.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X   PIC 9(3) VALUE 123.
       01  R   PIC 9(5).
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION NUMVAL-C(X)
           STOP RUN.
