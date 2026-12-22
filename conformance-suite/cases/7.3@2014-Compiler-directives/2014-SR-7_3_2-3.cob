      *>--- conformance-case
      *> id: 2014-SR-7_3_2-3
      *> rules: [2014-SR-7.3.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:7.3.2 SR3 (Compiler directives). A refusal: the rule
      *> forbids line 1 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2616 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r5 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      >>DEFINE VV AS 1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BAD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       PROCEDURE DIVISION.
       DISPLAY "A".
       STOP RUN.
