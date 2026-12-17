      *>--- conformance-case
      *> id: 2002-SR-13_9_2-6
      *> rules: [2002-SR-13.9.2-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.9.2 SR6 (Constant entry). A refusal: the rule forbids
      *> line 5 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL1547 there; a compiler that accepts it fails. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONSTFIG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C1 CONSTANT AS ZERO.
       PROCEDURE DIVISION.
           DISPLAY C1.
           STOP RUN.
