      *>--- conformance-case
      *> id: 2002-SR-13_9_2-8
      *> rules: [2002-SR-13.9.2-8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.9.2 SR8 (Constant entry). A refusal: the rule forbids
      *> line 7 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL1547 there; a compiler that accepts it fails. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>DEFINE CV-ON AS 5
       >>DEFINE CV-OFF AS OFF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K CONSTANT FROM CV-OFF.
       PROCEDURE DIVISION.
           DISPLAY K
           STOP RUN.
