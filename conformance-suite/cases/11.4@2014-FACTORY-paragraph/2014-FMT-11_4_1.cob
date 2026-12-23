      *>--- conformance-case
      *> id: 2014-FMT-11_4_1
      *> rules: [2014-FMT-11.4.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:11.4.1 (FACTORY paragraph). A refusal: the rule forbids
      *> line 21 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL0001 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r37 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Z PIC X.
       
       PROCEDURE DIVISION.
           CONTINUE.
           DISPLAY "OK".
       END PROGRAM M1.
       IDENTIFICATION DIVISION.
       CLASS-ID. C1 INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       FACTORY. IMPLEMENTS.
       END FACTORY.
       
       END CLASS C1.
