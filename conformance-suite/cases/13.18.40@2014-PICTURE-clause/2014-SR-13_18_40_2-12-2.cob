      *>--- conformance-case
      *> id: 2014-SR-13_18_40_2-12-2
      *> rules: [2014-SR-13.18.40.2-12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.40.2 SR12 (PICTURE clause). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1658 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r12 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R107.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC +9(36).9E+99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
