      *>--- conformance-case
      *> id: 2014-SR-8_3_1_1_3-p1
      *> rules: [2014-SR-8.3.1.1.3-p1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.3.1.1.3 p1 (COBOL words). A refusal: the rule forbids
      *> line 5 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL0901 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r43 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RW14.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FARTHEST-FROM-ZERO PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "X"
           STOP RUN.
