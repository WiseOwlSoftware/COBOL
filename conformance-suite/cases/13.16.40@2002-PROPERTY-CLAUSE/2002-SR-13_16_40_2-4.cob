      *>--- conformance-case
      *> id: 2002-SR-13_16_40_2-4
      *> rules: [SR-13.18.42.3-4, 2014-SR-13.18.42.2-4,
      *>    2002-SR-13.16.40.2-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: property_name_not_in_the_superclass
      *> source-format: fixed
      *>---
      *> §2002:13.16.40.2 SR4 (PROPERTY clause). A refusal: the rule
      *> forbids line 20 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL2563 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5M102.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       END PROGRAM C5M102.
       IDENTIFICATION DIVISION.
       CLASS-ID. BASECLS.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 VAL PIC 9 PROPERTY.
       END OBJECT.
       END CLASS BASECLS.
       IDENTIFICATION DIVISION.
       CLASS-ID. SUBCLS INHERITS FROM BASECLS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASECLS.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 VAL PIC 9 PROPERTY. *> subclass
       END OBJECT.
       END CLASS SUBCLS.
