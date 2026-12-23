      *>--- conformance-case
      *> id: 2014-AR-15_11_2-1
      *> rules: [2014-AR-15.11.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.11.2 AR1 (ATAN function). A refusal: the rule forbids
      *> line 9 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL1627 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r22 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ATANAN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(3) VALUE "ABC".
       01 R PIC S9V9(6).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION ATAN(A).
           STOP RUN.
