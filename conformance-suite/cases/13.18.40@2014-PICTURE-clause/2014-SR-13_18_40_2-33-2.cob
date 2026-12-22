      *>--- conformance-case
      *> id: 2014-SR-13_18_40_2-33-2
      *> rules: [2014-SR-13.18.40.2-33]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.40.2 SR33 (PICTURE clause). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1673 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r13 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S33.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE US IS "en-US".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9.9+ LOCALE IS US SIZE IS 8.
       PROCEDURE DIVISION.
           MOVE 1.5 TO X
           DISPLAY "OK"
           STOP RUN.
