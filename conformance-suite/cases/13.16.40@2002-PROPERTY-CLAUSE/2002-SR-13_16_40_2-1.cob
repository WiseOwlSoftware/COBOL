      *>--- conformance-case
      *> id: 2002-SR-13_16_40_2-1
      *> rules: [SR-13.18.42.3-1, 2014-SR-13.18.42.2-1,
      *>    2002-SR-13.16.40.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: property_clause_absent_in_a_program
      *> source-format: fixed
      *>---
      *> §2002:13.16.40.2 SR1 (PROPERTY clause). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL2563 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROPTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 WS-X PIC 9(4) PROPERTY.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
