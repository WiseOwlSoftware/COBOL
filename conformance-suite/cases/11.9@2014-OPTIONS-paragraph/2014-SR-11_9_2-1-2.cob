      *>--- conformance-case
      *> id: 2014-SR-11_9_2-1-2
      *> rules: [2014-SR-11.9.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:11.9.2 SR1 (OPTIONS paragraph). A refusal: the rule
      *> forbids line 3 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL0307 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r8 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R18M.
       OPTIONS ARITHMETIC IS NATIVE.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
