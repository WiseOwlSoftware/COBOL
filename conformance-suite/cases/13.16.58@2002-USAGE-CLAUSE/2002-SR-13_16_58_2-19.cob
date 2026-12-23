      *>--- conformance-case
      *> id: 2002-SR-13_16_58_2-19
      *> rules: [2002-SR-13.16.58.2-19, 2014-SR-13.18.60.2-20]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.58.2 SR19 (USAGE clause). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL0881 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC N(3) USAGE DISPLAY.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
