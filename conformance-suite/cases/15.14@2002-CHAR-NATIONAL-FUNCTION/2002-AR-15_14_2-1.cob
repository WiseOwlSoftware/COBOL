      *>--- conformance-case
      *> id: 2002-AR-15_14_2-1
      *> rules: [2002-AR-15.14.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.14.2 AR1 (CHAR-NATIONAL function). A refusal: the rule
      *> forbids line 4 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1627 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CHNAT.
       PROCEDURE DIVISION.
           DISPLAY FUNCTION CHAR-NATIONAL (65.5).
           STOP RUN.
