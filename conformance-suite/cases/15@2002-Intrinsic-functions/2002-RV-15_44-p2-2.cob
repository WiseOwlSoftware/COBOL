      *>--- conformance-case
      *> id: 2002-RV-15_44-p2-2
      *> rules: [2002-RV-15.44-p2, RV-15.6-T21.50, 2014-RV-15.6-T22.46,
      *>    2014-RV-15.52-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.44 p2 (Intrinsic functions). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1627 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> draft (refusal): LOG10 is numeric, not integer (§2002:8.4.2.2.2 SR9)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R4444.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(9).
       PROCEDURE DIVISION.
           COMPUTE N = FUNCTION FACTORIAL(FUNCTION LOG10(1))
           STOP RUN.
