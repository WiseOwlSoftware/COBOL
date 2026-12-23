      *>--- conformance-case
      *> id: 2014-AR-15_55_2-1
      *> rules: [2014-AR-15.55.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.55.2 AR1 (MAX function). A refusal: the rule forbids
      *> line 10 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL1627 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r24 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D072MM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE.
       01 S PIC X(4).
       01 A PIC X(4) VALUE "AB".
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY FUNCTION MAX(O)
           STOP RUN.
