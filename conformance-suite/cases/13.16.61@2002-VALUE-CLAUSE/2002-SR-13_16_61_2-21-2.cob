      *>--- conformance-case
      *> id: 2002-SR-13_16_61_2-21-2
      *> rules: [2002-SR-13.16.61.2-21, 2014-SR-13.18.63.2-24]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.61.2 SR21 (VALUE clause). A refusal: the rule
      *> forbids line 10 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL5983 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ALPH IS "A" "B" "C".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BF PIC 1(3).
          88 BR VALUE B"001" THRU B"011".
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
