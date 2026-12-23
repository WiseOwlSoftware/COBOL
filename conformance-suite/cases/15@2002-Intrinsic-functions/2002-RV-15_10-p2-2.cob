      *>--- conformance-case
      *> id: 2002-RV-15_10-p2-2
      *> rules: [2002-RV-15.10-p2, RV-15.6-T21.5, 2014-RV-15.11-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.10 p2 (Intrinsic functions). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1627 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMTYP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N  PIC 9(4).
       PROCEDURE DIVISION.
           COMPUTE N = FUNCTION FACTORIAL(FUNCTION ATAN(0))
           DISPLAY N
           STOP RUN.
