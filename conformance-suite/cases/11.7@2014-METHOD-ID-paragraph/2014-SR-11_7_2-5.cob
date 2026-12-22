      *>--- conformance-case
      *> id: 2014-SR-11_7_2-5
      *> rules: [2014-SR-11.7.2-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:11.7.2 SR5 (METHOD-ID paragraph). A refusal: the rule
      *> forbids line 11 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2790 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r8 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. K1172 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BAL PIC 9(4) PROPERTY WITH NO SET.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SET PROPERTY BAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 V PIC 9(4).
       PROCEDURE DIVISION USING V.
           CONTINUE.
       END METHOD.
       END OBJECT.
       END CLASS K1172.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR1725M.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM SR1725M.
