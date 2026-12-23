      *>--- conformance-case
      *> id: 2014-SR-13_18_42_2-5-2
      *> rules: [2014-SR-13.18.42.2-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.42.2 SR5 (PROPERTY clause). A refusal: the rule
      *> forbids line 16 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2563 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r42 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2014:13.18.42.2 SR5. A refusal: an item subordinate to a
      *> CONSTANT RECORD item carries PROPERTY WITH NO GET, which is
      *> not the SET phrase. Conforming control:
      *> 2014-SR-13_18_42_2-5-legal-2.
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
       01 C CONSTANT RECORD.
          05 K PIC 9 VALUE 1 PROPERTY WITH NO GET.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS C1.
