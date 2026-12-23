      *>--- conformance-case
      *> id: 2014-AR-15_67_2-3
      *> rules: [2014-AR-15.67.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.67.2 AR3 (ORD-MIN function). A refusal: the rule
      *> forbids line 11 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1627 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r25 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2014:15.67.2 AR3: alphanumeric and national are not of the
      *> same class; only alphabetic with alphanumeric may mix.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ORDXN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(2) VALUE "AB".
       01 N PIC N(2) VALUE N"AA".
       01 R PIC 9.
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION ORD-MIN(X N)
           STOP RUN.
