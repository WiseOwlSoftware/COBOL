      *>--- conformance-case
      *> id: 2014-GR-7_2_3_3-9-2
      *> rules: [2014-GR-7.2.3.3-9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:7.2.3.3 GR9 (REPLACE statement). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2574 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r5 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BAD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       PROCEDURE DIVISION.
       REPLACE LEADING ==QQ== BY ==>>==.
       QQSOURCE FORMAT IS FREE
       DISPLAY "A".
       STOP RUN.
