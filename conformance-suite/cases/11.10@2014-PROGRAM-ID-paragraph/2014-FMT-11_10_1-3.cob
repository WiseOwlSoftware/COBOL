      *>--- conformance-case
      *> id: 2014-FMT-11_10_1-3
      *> rules: [2014-FMT-11.10.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:11.10.1 (PROGRAM-ID paragraph). A refusal: the rule
      *> forbids line 1 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL0001 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r37 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       PROGRAM-ID. P1 IS PROTOTYPE COMMON.
       PROCEDURE DIVISION.
       END PROGRAM P1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1.
       PROCEDURE DIVISION.
           DISPLAY "OK".
       END PROGRAM M1.
