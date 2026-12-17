      *>--- conformance-case
      *> id: 2002-SR-6_1_2_1-5
      *> rules: [2002-SR-6.1.2.1-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:6.1.2.1 SR5 (Floating indicators). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL2686 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLTCONT.
       PROCEDURE DIVISION.
           DISPLAY "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
      -    "BBB"-
           "CCC"
           STOP RUN.
