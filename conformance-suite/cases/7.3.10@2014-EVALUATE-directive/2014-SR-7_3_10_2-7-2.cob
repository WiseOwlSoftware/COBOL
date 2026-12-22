      *>--- conformance-case
      *> id: 2014-SR-7_3_10_2-7-2
      *> rules: [2014-SR-7.3.10.2-7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:7.3.10.2 SR7 (EVALUATE directive). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL9509 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r5 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E1.
       PROCEDURE DIVISION.
       >>EVALUATE 1
       >>WHEN 1
           DISPLAY "B"
       >>
           END-EVALUATE
           STOP RUN.
