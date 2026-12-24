      *>--- conformance-case
      *> id: 2014-SR-11_7_2-6
      *> rules: [2014-SR-11.7.2-6, SR-11.7.3-6]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: 2014-SR-11_7_2-6-control
      *> source-format: fixed
      *>---
      *> §2014:11.7.2 SR6 (METHOD-ID paragraph). A refusal: the rule
      *> forbids line 13 of the program below, and WiseOwl refuses it at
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
       01 W PIC 9(4).
       PROCEDURE DIVISION.
<<     IDENTIFICATION DIVISION.
       METHOD-ID. GET PROPERTY BAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC 9(4).
       01 R PIC 9(4).
       PROCEDURE DIVISION USING A RETURNING R.
           CONTINUE.
       END METHOD.
       END OBJECT.
       END CLASS K1172.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR1726M.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM SR1726M.
