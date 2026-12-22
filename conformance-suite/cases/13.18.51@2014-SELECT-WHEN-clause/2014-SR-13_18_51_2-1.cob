      *>--- conformance-case
      *> id: 2014-SR-13_18_51_2-1
      *> rules: [2014-SR-13.18.51.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.51.2 SR1 (SELECT WHEN clause). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL7343 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r13 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D51L77.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  X PIC X SELECT WHEN OTHER.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
