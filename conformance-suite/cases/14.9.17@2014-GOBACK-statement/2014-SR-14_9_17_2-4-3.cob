      *>--- conformance-case
      *> id: 2014-SR-14_9_17_2-4-3
      *> rules: [2014-SR-14.9.17.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.17.2 SR4 (GOBACK statement). A refusal: the rule
      *> forbids line 15 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL4211 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r17 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IA.
       END INTERFACE IA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR4BF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CA INTERFACE IA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X USAGE OBJECT REFERENCE CA.
       PROCEDURE DIVISION RAISING FACTORY OF CA.
       MAIN-P.
           GOBACK RAISING X.
       END PROGRAM SR4BF.
       IDENTIFICATION DIVISION.
       CLASS-ID. CA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS CA.
