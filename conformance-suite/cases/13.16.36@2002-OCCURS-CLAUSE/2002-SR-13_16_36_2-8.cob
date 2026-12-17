      *>--- conformance-case
      *> id: 2002-SR-13_16_36_2-8
      *> rules: [2002-SR-13.16.36.2-8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.36.2 SR8 (OCCURS clause). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1724 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. KEYPTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
           05 T-ENT USAGE POINTER OCCURS 3 ASCENDING KEY T-ENT.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
