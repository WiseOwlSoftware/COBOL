      *>--- conformance-case
      *> id: 2002-SR-13_16_61_2-23-2
      *> rules: [2002-SR-13.16.61.2-23, 2014-SR-13.18.63.2-26]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.61.2 SR23 (VALUE clause). A refusal: the rule
      *> forbids line 10 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1998 there; a compiler that accepts it fails.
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
       01 N PIC 9.
          88 VALUE 1 THRU 3 IN ALPH IS VALID.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
