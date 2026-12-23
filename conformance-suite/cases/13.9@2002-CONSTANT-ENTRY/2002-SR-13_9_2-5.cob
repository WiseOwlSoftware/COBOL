      *>--- conformance-case
      *> id: 2002-SR-13_9_2-5
      *> rules: [2002-SR-13.9.2-5, 2014-SR-13.10.2-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.9.2 SR5 (Constant entry). A refusal: the rule forbids
      *> line 5 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL1547 there; a compiler that accepts it fails. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONST1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MYC CONSTANT AS MYC.
       PROCEDURE DIVISION.
           DISPLAY MYC.
           STOP RUN.
