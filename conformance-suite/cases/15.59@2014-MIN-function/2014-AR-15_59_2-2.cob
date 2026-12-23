      *>--- conformance-case
      *> id: 2014-AR-15_59_2-2
      *> rules: [2014-AR-15.59.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.59.2 AR2 (MIN function). A refusal: the rule forbids
      *> line 9 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL1627 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r26 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> REFUSE COBOL1627: alphanumeric with national.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DRAFT073.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X   PIC X(3) VALUE "ABC".
       01  N   PIC N(3) VALUE N"ABC".
       PROCEDURE DIVISION.
           DISPLAY FUNCTION MIN(X N)
           STOP RUN.
