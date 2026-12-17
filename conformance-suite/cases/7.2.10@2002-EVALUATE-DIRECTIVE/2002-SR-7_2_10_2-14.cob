      *>--- conformance-case
      *> id: 2002-SR-7_2_10_2-14
      *> rules: [2002-SR-7.2.10.2-14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.10.2 SR14 (EVALUATE directive). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1619 there; a compiler that accepts it fails.
      *> Placed from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVDIR.
       PROCEDURE DIVISION.
       >>EVALUATE 2 * 3 + 1
       >>WHEN 2 + 4
           DISPLAY "SIX"
       >>WHEN (3 + 4
           DISPLAY "SEVEN"
       >>WHEN OTHER
           DISPLAY "OTHER"
       >>END-EVALUATE
           STOP RUN.
