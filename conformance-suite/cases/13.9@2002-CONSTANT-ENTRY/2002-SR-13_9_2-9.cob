      *>--- conformance-case
      *> id: 2002-SR-13_9_2-9
      *> rules: [2002-SR-13.9.2-9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.9.2 SR9 (Constant entry). A refusal: the rule forbids
      *> line 6 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL1547 there; a compiler that accepts it fails. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONSTDUP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MY-CONST CONSTANT AS 5.
       01 MY-CONST CONSTANT AS 6.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
