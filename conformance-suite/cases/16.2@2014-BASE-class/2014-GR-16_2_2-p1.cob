      *>--- conformance-case
      *> id: 2014-GR-16_2_2-p1
      *> rules: [2014-GR-16.2.2-p1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:16.2.2 p1 (BASE class). A refusal: the rule forbids line
      *> 18 of the program below, and WiseOwl refuses it at 2014 with
      *> COBOL0825 there; a compiler that accepts it fails. Placed from
      *> written and run by inventory-2014 r35 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. CLS INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS CLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
           INVOKE CLS "FactoryObject" RETURNING U
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MAINPROG.
