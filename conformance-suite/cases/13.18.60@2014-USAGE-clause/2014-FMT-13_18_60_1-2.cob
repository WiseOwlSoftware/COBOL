      *>--- conformance-case
      *> id: 2014-FMT-13_18_60_1-2
      *> rules: [2014-FMT-13.18.60.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.60.1 (USAGE clause). A refusal: the rule forbids
      *> line 5 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL1941 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF071.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X9 USAGE IS BINARY-LONG SIGNED UNSIGNED.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "X"
           STOP RUN.
