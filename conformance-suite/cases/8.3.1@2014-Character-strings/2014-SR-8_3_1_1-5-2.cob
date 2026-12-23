      *>--- conformance-case
      *> id: 2014-SR-8_3_1_1-5-2
      *> rules: [2014-SR-8.3.1.1-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.3.1.1 SR5 (Character-strings). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL0901 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r5 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR5-RANDOM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RANDOM PIC X VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
