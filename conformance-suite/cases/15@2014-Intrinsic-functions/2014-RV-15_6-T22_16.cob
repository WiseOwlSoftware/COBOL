      *>--- conformance-case
      *> id: 2014-RV-15_6-T22_16
      *> rules: [2014-RV-15.6-T22.16, 2014-AR-15.22.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.6 Table 22 row 16; §2014:15.22.2 AR4 (Intrinsic
      *> functions). A refusal: the rule forbids line 10 of the program
      *> below, and WiseOwl refuses it at 2014 with COBOL1627 there; a
      *> compiler that accepts it fails. Placed from written and run by
      *> inventory-2014 r34 by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DAY4R.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F PIC 9(4)V9 VALUE 2000.5.
       01 I PIC 9(4) VALUE 2000.
       01 R PIC 9(8).
       PROCEDURE DIVISION.
           COMPUTE R =
               FUNCTION DAY-TO-YYYYDDD(100, 50, F)
           STOP RUN.
