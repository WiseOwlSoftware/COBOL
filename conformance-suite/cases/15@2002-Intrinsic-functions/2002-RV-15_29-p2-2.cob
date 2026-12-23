      *>--- conformance-case
      *> id: 2002-RV-15_29-p2-2
      *> rules: [2002-RV-15.29-p2, RV-15.6-T21.28, 2014-RV-15.6-T22.25,
      *>    2014-RV-15.31-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.29 p2 (Intrinsic functions). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1627 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXPTYP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9 VALUE 0.
       01 R PIC 9(7) VALUE 0.
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION MOD (FUNCTION EXP (W) 3)
           DISPLAY R
           STOP RUN.
