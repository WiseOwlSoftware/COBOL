      *>--- conformance-case
      *> id: 2014-SR-13_18_44_2-2-2
      *> rules: [2014-SR-13.18.44.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.44.2 SR2 (REDEFINES clause). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1747 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r13 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 A PIC XX.
       66 R RENAMES A.
       66 S REDEFINES R PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
