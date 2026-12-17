      *>--- conformance-case
      *> id: 2002-FMT-12_2_1
      *> rules: [2002-FMT-12.2.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.2.1 (Configuration section). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL2987 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CFGTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
       SOURCE-COMPUTER.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
