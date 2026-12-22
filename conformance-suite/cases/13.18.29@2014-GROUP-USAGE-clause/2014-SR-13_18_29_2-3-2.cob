      *>--- conformance-case
      *> id: 2014-SR-13_18_29_2-3-2
      *> rules: [2014-SR-13.18.29.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.29.2 SR3 (GROUP-USAGE clause). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL0881 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r11 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Refused: an alphanumeric subordinate.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G GROUP-USAGE NATIONAL.
          05 A PIC X(2).
       PROCEDURE DIVISION.
           STOP RUN.
