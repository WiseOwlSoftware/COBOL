      *>--- conformance-case
      *> id: 2002-SR-13_9_2-7
      *> rules: [2002-SR-13.9.2-7, 2014-SR-13.10.2-7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.9.2 SR7 (Constant entry). A refusal: the rule forbids
      *> line 6 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL1547 there; a compiler that accepts it fails. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONST7.
       >>DEFINE CV AS 3
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K CONSTANT AS CV + 1.
       PROCEDURE DIVISION.
           DISPLAY K.
           STOP RUN.
