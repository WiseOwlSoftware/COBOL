      *>--- conformance-case
      *> id: 2014-SR-7_3_10_2-12-3
      *> rules: [2014-SR-7.3.10.2-12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:7.3.10.2 SR12 (EVALUATE directive). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1619 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r5 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E1.
       PROCEDURE DIVISION.
       >>EVALUATE B"1"
       >>WHEN B"0" THRU B"1"
           DISPLAY "B"
       >>END-EVALUATE
           STOP RUN.
