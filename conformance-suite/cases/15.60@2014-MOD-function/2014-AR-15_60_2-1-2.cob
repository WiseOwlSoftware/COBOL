      *>--- conformance-case
      *> id: 2014-AR-15_60_2-1-2
      *> rules: [2014-AR-15.60.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.60.2 AR1 (MOD function). A refusal: the rule forbids
      *> line 9 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL1627 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r26 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> REFUSE COBOL1627: argument-2 data item is not an integer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DRAFT073.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N  PIC 9V9 VALUE 2.5.
       01  R  PIC 9(4).
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION MOD(7 N)
           STOP RUN.
