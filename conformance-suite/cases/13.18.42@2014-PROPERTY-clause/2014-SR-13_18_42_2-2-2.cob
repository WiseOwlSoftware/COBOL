      *>--- conformance-case
      *> id: 2014-SR-13_18_42_2-2-2
      *> rules: [2014-SR-13.18.42.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.42.2 SR2 (PROPERTY clause). A refusal: the rule
      *> forbids line 15 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2563 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r42 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2014:13.18.42.2 SR2. A refusal: item E carries an OCCURS
      *> DYNAMIC clause and the PROPERTY clause in its own entry.
      *> Conforming control: 2014-SR-13_18_42_2-2-legal.
       IDENTIFICATION DIVISION.
       CLASS-ID. PC4 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 E PIC 9 OCCURS DYNAMIC PROPERTY.
       END OBJECT.
       END CLASS PC4.
