      *>--- conformance-case
      *> id: 2014-FMT-11_6_1-2
      *> rules: [2014-FMT-11.6.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:11.6.1 (INTERFACE-ID paragraph). A refusal: the rule
      *> forbids line 16 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL0001 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r37 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE I1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Z PIC X.
       
       PROCEDURE DIVISION.
           CONTINUE.
           DISPLAY "OK".
       END PROGRAM M1.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. I1 INHERITS.
       END INTERFACE I1.
