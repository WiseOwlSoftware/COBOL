      *>--- conformance-case
      *> id: 2014-AR-15_89_2-1
      *> rules: [2014-AR-15.89.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.89.2 AR1 (TRIM function). A refusal: the rule forbids
      *> line 12 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL1627 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r25 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADJTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(3) VALUE "abc".
       01 N PIC 9(3) VALUE 5.
       01 A PIC A(3) VALUE "abc".
       01 R PIC X(20).
       01 T PIC 9(3).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION TRIM(N) TO R
           STOP RUN.
