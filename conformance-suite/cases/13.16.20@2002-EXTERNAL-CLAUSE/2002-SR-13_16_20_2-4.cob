      *>--- conformance-case
      *> id: 2002-SR-13_16_20_2-4
      *> rules: [2002-SR-13.16.20.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.20.2 SR4 (EXTERNAL clause). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1796 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTPTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER EXTERNAL.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
