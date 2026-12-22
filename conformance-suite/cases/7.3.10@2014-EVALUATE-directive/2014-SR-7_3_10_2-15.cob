      *>--- conformance-case
      *> id: 2014-SR-7_3_10_2-15
      *> rules: [2014-SR-7.3.10.2-15]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:7.3.10.2 SR15 (EVALUATE directive). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1619 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r9 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S4R15.
       PROCEDURE DIVISION.
       MAIN-PARA.
       >>EVALUATE B"1" B-AND 1
       >>WHEN B"1"
           DISPLAY "M0"
       >>WHEN OTHER
           DISPLAY "OTHER"
       >>END-EVALUATE
           STOP RUN.
