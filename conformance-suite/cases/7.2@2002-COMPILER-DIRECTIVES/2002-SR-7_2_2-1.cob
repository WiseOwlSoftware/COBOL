      *>--- conformance-case
      *> id: 2002-SR-7_2_2-1
      *> rules: [2002-SR-7.2.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.2 SR1 (Compiler directives). A refusal: the rule
      *> forbids line 2 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL0001 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>LISTING
       ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIRLN.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
