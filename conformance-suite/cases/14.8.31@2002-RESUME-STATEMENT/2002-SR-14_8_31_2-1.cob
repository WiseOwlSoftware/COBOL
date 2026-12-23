      *>--- conformance-case
      *> id: 2002-SR-14_8_31_2-1
      *> rules: [2002-SR-14.8.31.2-1, 2014-SR-14.9.31.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.31.2 SR1 (RESUME statement). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL0712 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RESTEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "START".
           RESUME MAIN-PARA.
           STOP RUN.
