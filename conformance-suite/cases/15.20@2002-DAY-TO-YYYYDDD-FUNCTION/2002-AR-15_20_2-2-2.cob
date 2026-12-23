      *>--- conformance-case
      *> id: 2002-AR-15_20_2-2-2
      *> rules: [2002-AR-15.20.2-2, 2014-AR-15.22.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.20.2 AR2 (DAY-TO-YYYYDDD function). A refusal: the
      *> rule forbids line 8 of the program below, and WiseOwl refuses
      *> it at 2002 with COBOL1627 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. AR2REF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-FRAC PIC 9V9 VALUE 5.0.
       01 W-R PIC 9(7).
       PROCEDURE DIVISION.
           COMPUTE W-R = FUNCTION DAY-TO-YYYYDDD(10004, W-FRAC, 2000)
           STOP RUN.
