      *>--- conformance-case
      *> id: 2002-FMT-14_8_22_1
      *> rules: [2002-FMT-14.8.22.1, 2014-FMT-14.9.22.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.22.1 (INVOKE statement). A refusal: the rule forbids
      *> line 8 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL0001 there; a compiler that accepts it fails. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INVTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
           INVOKE OBJ "M"
               USING BY VALUE OMITTED
           STOP RUN.
