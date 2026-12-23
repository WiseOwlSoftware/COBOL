      *>--- conformance-case
      *> id: 2002-RV-15_47-T1_6-2
      *> rules: [2002-RV-15.47-T1.6, 2014-RV-15.55-T1.6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.47 Table 1 row 6 (Intrinsic functions). A refusal: the
      *> rule forbids line 8 of the program below, and WiseOwl refuses
      *> it at 2002 with COBOL1627 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T16NEG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC 9V9 VALUE 2.5.
       01 R PIC 9(9).
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION FACTORIAL(FUNCTION MAX(1 V))
           DISPLAY R
           STOP RUN.
