      *>--- conformance-case
      *> id: 2014-FMT-14_9_1_1-2
      *> rules: [2014-FMT-14.9.1.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.1.1 (ACCEPT statement). A refusal: the rule forbids
      *> line 8 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL2269 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF075.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D8 PIC 9(8).
       PROCEDURE DIVISION.
       MAIN-P.
           ACCEPT D8 FROM DATE YYYYDDD
           DISPLAY "X"
           STOP RUN.
