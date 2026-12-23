      *>--- conformance-case
      *> id: 2014-SR-13_18_42_2-4
      *> rules: [2014-SR-13.18.42.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.42.2 SR4 (PROPERTY clause). A refusal: the rule
      *> forbids line 40 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2563 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r42 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2014:13.18.42.2 SR4. A refusal: data-name N of class CC is a
      *> property-name of CA, the superclass of its superclass CB.
      *> Conforming control: 2014-SR-13_18_42_2-4-legal.
       IDENTIFICATION DIVISION.
       CLASS-ID. CA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 1 PROPERTY.
       END OBJECT.
       END CLASS CA.

       IDENTIFICATION DIVISION.
       CLASS-ID. CB INHERITS FROM CA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CA.
       IDENTIFICATION DIVISION.
       OBJECT.

       END OBJECT.
       END CLASS CB.

       IDENTIFICATION DIVISION.
       CLASS-ID. CC INHERITS FROM CB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CB.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 2 PROPERTY.
       END OBJECT.
       END CLASS CC.
