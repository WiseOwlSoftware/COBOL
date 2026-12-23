      *>--- conformance-case
      *> id: 2014-AR-15_86_2-1
      *> rules: [2014-AR-15.86.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.86.2 AR1 (TEST-NUMVAL function). A refusal: the rule
      *> forbids line 11 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1627 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r25 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A15862-1-ALPHABETIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC A(4) VALUE "ABCD".
       01 X PIC X(4) VALUE "ABCD".
       01 T PIC 9(3).
       01 E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE T = FUNCTION TEST-NUMVAL(A)
           STOP RUN.
