      *>--- conformance-case
      *> id: 2002-SR-13_16_58_2-11
      *> rules: [2002-SR-13.16.58.2-11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.58.2 SR11 (USAGE clause). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL0881 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-ITEM PIC X(3) USAGE NATIONAL.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
