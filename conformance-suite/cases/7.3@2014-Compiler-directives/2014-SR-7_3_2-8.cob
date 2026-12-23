      *>--- conformance-case
      *> id: 2014-SR-7_3_2-8
      *> rules: [2014-SR-7.3.2-8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:7.3.2 SR8 (Compiler directives). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2696 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r5 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BAD.
       PROCEDURE DIVISION.
           DISPLAY "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
       >>LISTING ON
      -    "B".
           STOP RUN.
