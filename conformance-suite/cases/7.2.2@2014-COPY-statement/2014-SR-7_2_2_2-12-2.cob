      *>--- conformance-case
      *> id: 2014-SR-7_2_2_2-12-2
      *> rules: [2014-SR-7.2.2.2-12]
      *> files: [LB9.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:7.2.2.2 SR12 (COPY statement). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2697 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r5 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY LB9 REPLACING LEADING ==AA== BY ==CC
       >>PAGE
       ==.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
