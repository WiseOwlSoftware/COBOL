      *>--- conformance-case
      *> id: 2014-FMT-10_7_1-2
      *> rules: [2014-FMT-10.7.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:10.7.1 (End markers). A refusal: the rule forbids line 23
      *> of the program below, and WiseOwl refuses it at 2014 with
      *> COBOL0001 there; a compiler that accepts it fails. Placed from
      *> written and run by inventory-2014 r37 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE C1.
       PROCEDURE DIVISION.
           INVOKE C1 "NEW" RETURNING O.
           INVOKE O "M".
           DISPLAY "OK".
       END PROGRAM M1.
       IDENTIFICATION DIVISION.
       CLASS-ID. C1 INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       END FACTORY C1.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       PROCEDURE DIVISION.
           DISPLAY "M".
       END METHOD M.
       END OBJECT.
       END CLASS C1.
