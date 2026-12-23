      *>--- conformance-case
      *> id: 2014-FMT-11_7_1-2
      *> rules: [2014-FMT-11.7.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:11.7.1 (METHOD-ID paragraph). A refusal: the rule forbids
      *> line 19 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL0001 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r37 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C1.
       PROCEDURE DIVISION.
           DISPLAY "OK".
       END PROGRAM M1.
       IDENTIFICATION DIVISION.
       CLASS-ID. C1 INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M FINAL OVERRIDE.
       
       PROCEDURE DIVISION.
           CONTINUE.
       END METHOD.
       END OBJECT.
       END CLASS C1.
