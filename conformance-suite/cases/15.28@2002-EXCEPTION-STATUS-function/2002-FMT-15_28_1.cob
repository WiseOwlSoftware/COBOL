      *>--- conformance-case
      *> id: 2002-FMT-15_28_1
      *> rules: [2002-FMT-15.28.1, 2014-RV-15.6-T22.24,
      *>    2014-FMT-15.30.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.28.1 (EXCEPTION-STATUS function). A refusal: the rule
      *> forbids line 4 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1504 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXSTAT.
       PROCEDURE DIVISION.
           DISPLAY FUNCTION EXCEPTION-STATUS (1).
           STOP RUN.
