      *>--- conformance-case
      *> id: 2002-RV-15_47-T1_3-2
      *> rules: [2002-RV-15.47-T1.3, 2014-RV-15.55-T1.3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.47 Table 1 row 3 (Intrinsic functions). A refusal: the
      *> rule forbids line 9 of the program below, and WiseOwl refuses
      *> it at 2002 with COBOL0844 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAXT13.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D1 USAGE INDEX.
       01 D2 USAGE INDEX.
       01 WS-N PIC 9(3).
       PROCEDURE DIVISION.
           COMPUTE WS-N = FUNCTION MAX(D1 D2) + 1
           STOP RUN.
