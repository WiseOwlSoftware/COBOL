      *>--- conformance-case
      *> id: 2014-SR-13_10_2-2
      *> rules: [2014-SR-13.10.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.10.2 SR2 (Constant entry). A refusal: the rule forbids
      *> line 6 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL1619 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r10 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K CONSTANT AS 1.
       >>IF K = 1
       01 Z PIC X.
       >>END-IF
       PROCEDURE DIVISION.
           DISPLAY K
           STOP RUN.
