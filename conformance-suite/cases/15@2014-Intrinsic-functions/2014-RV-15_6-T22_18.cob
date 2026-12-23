      *>--- conformance-case
      *> id: 2014-RV-15_6-T22_18
      *> rules: [2014-RV-15.6-T22.18, 2014-RV-15.24-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.6 Table 22 row 18; §2014:15.24 p2 (Intrinsic
      *> functions). A refusal: the rule forbids line 8 of the program
      *> below, and WiseOwl refuses it at 2014 with COBOL1627 there; a
      *> compiler that accepts it fails. Placed from written and run by
      *> inventory-2014 r34 by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUME.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9(6).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R = FUNCTION MOD(
            FUNCTION E 3)
           DISPLAY R
           STOP RUN.
