      *>--- conformance-case
      *> id: 2014-FMT-12_3_6_1-3
      *> rules: [2014-FMT-12.3.6.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.3.6.1 (SPECIAL-NAMES paragraph). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2423 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF025.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ORDER TABLE ORD-1 IS "ISO14651_2010_TABLE1"
           ORDER TABLE ORD-2 IS "ISO14651_2010_TABLE1".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "X"
           STOP RUN.
