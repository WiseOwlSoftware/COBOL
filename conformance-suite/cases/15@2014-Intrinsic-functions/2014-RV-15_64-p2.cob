      *>--- conformance-case
      *> id: 2014-RV-15_64-p2
      *> rules: [2014-RV-15.64-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.64 p2 (Intrinsic functions). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1627 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r35 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMTYP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N  PIC 9(4).
       PROCEDURE DIVISION.
           COMPUTE N = FUNCTION FACTORIAL(FUNCTION NUMVAL-F("4E+0"))
           DISPLAY N
           STOP RUN.
