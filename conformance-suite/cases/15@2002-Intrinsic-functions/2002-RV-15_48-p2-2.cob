      *>--- conformance-case
      *> id: 2002-RV-15_48-p2-2
      *> rules: [2002-RV-15.48-p2, 2014-RV-15.6-T22.50,
      *>    2014-RV-15.56-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.48 p2 (Intrinsic functions). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1627 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MEANNEG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9(9).
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION FACTORIAL(FUNCTION MEAN(2 4))
           DISPLAY R
           STOP RUN.
