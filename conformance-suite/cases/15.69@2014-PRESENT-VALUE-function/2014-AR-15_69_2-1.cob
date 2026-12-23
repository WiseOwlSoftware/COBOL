      *>--- conformance-case
      *> id: 2014-AR-15_69_2-1
      *> rules: [2014-AR-15.69.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.69.2 AR1 (PRESENT-VALUE function). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1627 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r25 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PVA2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(3) VALUE "100".
       01 R PIC 9(6)V99.
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION PRESENT-VALUE(0 100 A)
           STOP RUN.
