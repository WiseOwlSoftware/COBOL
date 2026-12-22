      *>--- conformance-case
      *> id: 2014-SR-13_18_52_2-1
      *> rules: [2014-SR-13.18.52.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.52.2 SR1 (SIGN clause). A refusal: the rule forbids
      *> line 5 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL2422 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r13 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D52BIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G GROUP-USAGE IS BIT SIGN IS LEADING.
           05  A PIC 1(4).
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
