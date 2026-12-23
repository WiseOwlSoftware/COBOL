      *>--- conformance-case
      *> id: 2014-AR-15_73_2-1
      *> rules: [2014-AR-15.73.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.73.2 AR1 (REVERSE function). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1627 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r25 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RVZ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(5).
       PROCEDURE DIVISION.
           MOVE FUNCTION REVERSE("") TO S
           STOP RUN.
