      *>--- conformance-case
      *> id: 2002-SR-13_16_61_2-2
      *> rules: [2002-SR-13.16.61.2-2, 2014-SR-13.18.63.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.61.2 SR2 (VALUE clause). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1625 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALRNG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NUM PIC 9(2) VALUE 123.
       PROCEDURE DIVISION.
           DISPLAY WS-NUM.
           STOP RUN.
