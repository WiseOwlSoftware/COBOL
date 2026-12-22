      *>--- conformance-case
      *> id: 2014-SR-13_18_32_2-3-4
      *> rules: [2014-SR-13.18.32.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.32.2 SR3 (JUSTIFIED clause). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2405 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r12 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. J3INDEX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X USAGE INDEX JUSTIFIED.
       PROCEDURE DIVISION.
           STOP RUN.
