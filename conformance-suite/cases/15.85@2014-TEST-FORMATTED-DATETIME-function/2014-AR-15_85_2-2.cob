      *>--- conformance-case
      *> id: 2014-AR-15_85_2-2
      *> rules: [2014-AR-15.85.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.85.2 AR2 (TEST-FORMATTED-DATETIME function). A
      *> refusal: the rule forbids line 9 of the program below, and
      *> WiseOwl refuses it at 2014 with COBOL1631 there; a compiler
      *> that accepts it fails. Placed from written and run by
      *> inventory-2014 r25 by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADJTFD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC X(8) VALUE "20240101".
       01 T PIC 9(3).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE T = FUNCTION TEST-FORMATTED-DATETIME("BADFORMT" D)
           STOP RUN.
