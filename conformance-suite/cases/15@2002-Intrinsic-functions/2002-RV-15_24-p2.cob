      *>--- conformance-case
      *> id: 2002-RV-15_24-p2
      *> rules: [2002-RV-15.24-p2, 2014-RV-15.26-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.24 p2 (Intrinsic functions). A refusal: the rule
      *> forbids line 4 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1546 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T1.
       PROCEDURE DIVISION.
           DISPLAY FUNCTION NATIONAL-OF(FUNCTION EXCEPTION-FILE-N).
           STOP RUN.
