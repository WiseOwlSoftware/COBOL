      *>--- conformance-case
      *> id: 2014-SR-7_3_2-10
      *> rules: [2014-SR-7.3.2-10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:7.3.2 SR10 (Compiler directives). A refusal: the rule
      *> forbids line 1 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1619 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r5 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>DEFINE V AS SPACE
       IDENTIFICATION DIVISION.
       PROGRAM-ID. F3.
       PROCEDURE DIVISION.
           DISPLAY "X"
           STOP RUN.
