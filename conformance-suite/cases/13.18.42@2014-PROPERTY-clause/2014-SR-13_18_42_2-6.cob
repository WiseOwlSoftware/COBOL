      *>--- conformance-case
      *> id: 2014-SR-13_18_42_2-6
      *> rules: [2014-SR-13.18.42.2-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.42.2 SR6 (PROPERTY clause). A refusal: the rule
      *> forbids line 14 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2563 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r42 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2014:13.18.42.2 SR6. A refusal: the item is an object
      *> reference described FACTORY OF ACTIVE-CLASS. Conforming
      *> control: 2014-SR-13_18_42_2-6-legal.
       IDENTIFICATION DIVISION.
       CLASS-ID. C1 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS
              PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS C1.
