      *>--- conformance-case
      *> id: 2002-SR-14_8_13_2-8
      *> rules: [2002-SR-14.8.13.2-8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.13.2 SR8 (EXIT statement). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL0827 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXITMTH.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "START".
           EXIT METHOD.
           STOP RUN.
