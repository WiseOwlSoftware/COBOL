      *>--- conformance-case
      *> id: 2014-SR-7_3_10_2-5
      *> rules: [2014-SR-7.3.10.2-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:7.3.10.2 SR5 (EVALUATE directive). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1619 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r5 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WHSPLIT.
       PROCEDURE DIVISION.
       >>EVALUATE 1
       >>WHEN 2
           DISPLAY "A"
       >>WHEN
             OTHER
           DISPLAY "C"
       >>END-EVALUATE
           STOP RUN.
