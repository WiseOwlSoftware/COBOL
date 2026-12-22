      *>--- conformance-case
      *> id: 2014-FMT-13_18_38_1-4
      *> rules: [2014-FMT-13.18.38.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.38.1 (OCCURS clause). A refusal: the rule forbids
      *> line 7 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL0100 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF065.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T4.
           05 E4 OCCURS DYNAMIC
               INDEXED BY IA ASCENDING KEY IS KA.
               10 KA PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "X"
           STOP RUN.
