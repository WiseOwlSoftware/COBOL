      *>--- conformance-case
      *> id: 2014-SR-11_3_2-6
      *> rules: [2014-SR-11.3.2-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:11.3.2 SR6 (CLASS-ID paragraph). A refusal: the rule
      *> forbids line 28 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2791 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r8 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
           DISPLAY "RAN"
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       CLASS-ID. G26A.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. M1 FINAL.
       PROCEDURE DIVISION.
           DISPLAY "G26A".
       END METHOD M1.
       END FACTORY.
       END CLASS G26A.
       IDENTIFICATION DIVISION.
       CLASS-ID. G26B.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       PROCEDURE DIVISION.
           DISPLAY "G26B".
       END METHOD M1.
       END FACTORY.
       END CLASS G26B.
       IDENTIFICATION DIVISION.
       CLASS-ID. G26C INHERITS FROM G26A G26B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G26A
           CLASS G26B.
       END CLASS G26C.
