      *>--- conformance-case
      *> id: 2002-AR-15_51_2-1
      *> rules: [2002-AR-15.51.2-1, 2014-AR-15.59.2-1, AR-15.63.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.51.2 AR1 (MIN function). A refusal: the rule forbids
      *> line 8 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL1627 there; a compiler that accepts it fails. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MINTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PTR USAGE POINTER.
       01 NUM PIC 9 VALUE 5.
       PROCEDURE DIVISION.
           DISPLAY FUNCTION MIN(PTR).
           STOP RUN.
