      *>--- conformance-case
      *> id: 2014-SR-6_2_2_1-3
      *> rules: [2014-SR-6.2.2.1-3, 2014-SR-6.3.4-p7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:6.2.2.1 SR3 (Floating indicators). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2496 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r5 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P.
       PROCEDURE DIVISION.
       >
      -    >PAGE
           DISPLAY "A".
           STOP RUN.
