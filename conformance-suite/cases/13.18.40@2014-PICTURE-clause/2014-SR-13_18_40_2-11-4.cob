      *>--- conformance-case
      *> id: 2014-SR-13_18_40_2-11-4
      *> rules: [2014-SR-13.18.40.2-11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.40.2 SR11 (PICTURE clause). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL0801 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r12 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF3521.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9(20)P(12).
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
