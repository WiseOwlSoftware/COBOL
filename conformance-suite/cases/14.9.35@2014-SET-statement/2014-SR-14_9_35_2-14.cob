      *>--- conformance-case
      *> id: 2014-SR-14_9_35_2-14
      *> rules: [2014-SR-14.9.35.2-14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.35.2 SR14 (SET statement). A refusal: the rule
      *> forbids line 28 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL0867 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 repair-r1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. I1.
       END INTERFACE I1.
       IDENTIFICATION DIVISION.
       CLASS-ID. CA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE I1.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS I1.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. OM.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 AF USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS.
       01 AI USAGE OBJECT REFERENCE ACTIVE-CLASS.
       01 AI2 USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION.
           SET AI TO AF.
       END METHOD OM.
       END OBJECT.
       END CLASS CA.
