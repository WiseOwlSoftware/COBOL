      *>--- conformance-case
      *> id: 2014-AR-15_66_2-3
      *> rules: [2014-AR-15.66.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.66.2 AR3 (ORD-MAX function). A refusal: the rule
      *> forbids line 10 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1627 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r26 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> REFUSE COBOL1627: alphanumeric with national.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DRAFT073.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X   PIC X(3) VALUE "ABC".
       01  N   PIC N(3) VALUE N"ABC".
       01  R   PIC 9(5).
       PROCEDURE DIVISION.
           MOVE FUNCTION ORD-MAX(X N) TO R
           STOP RUN.
