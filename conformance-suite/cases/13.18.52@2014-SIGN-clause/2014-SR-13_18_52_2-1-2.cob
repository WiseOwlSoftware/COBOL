      *>--- conformance-case
      *> id: 2014-SR-13_18_52_2-1-2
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
       PROGRAM-ID. D52VG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G SIGN IS LEADING SEPARATE.
           05  A PIC S9(3).
           05  D PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
