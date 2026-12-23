      *>--- conformance-case
      *> id: 2002-AR-15_51_2-1-2
      *> rules: [2002-AR-15.51.2-1, 2014-AR-15.59.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.51.2 AR1 (MIN function). A refusal: the rule forbids
      *> line 8 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL1627 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MINREF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B1 PIC 1(4) USAGE BIT VALUE B"0101".
       01 B2 PIC 1(4) USAGE BIT VALUE B"0011".
       PROCEDURE DIVISION.
           DISPLAY FUNCTION MIN(B1 B2).
           STOP RUN.
