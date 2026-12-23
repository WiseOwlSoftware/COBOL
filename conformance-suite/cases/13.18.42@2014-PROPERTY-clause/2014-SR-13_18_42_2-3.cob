      *>--- conformance-case
      *> id: 2014-SR-13_18_42_2-3
      *> rules: [2014-SR-13.18.42.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.42.2 SR3 (PROPERTY clause). A refusal: the rule
      *> forbids line 14 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2563 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r42 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2014:13.18.42.2 SR3. A refusal: the PROPERTY clause is
      *> specified for a group item, not an elementary item.
      *> Conforming control: 2014-SR-13_18_42_2-3-legal.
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
       01 G PROPERTY.
          05 A PIC X.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS C1.
