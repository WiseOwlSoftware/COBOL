      *>--- conformance-case
      *> id: 2014-SR-12_3_5_2-4-2
      *> rules: [2014-SR-12.3.5.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.3.5.2 SR4 (OBJECT-COMPUTER paragraph). A refusal: the
      *> rule forbids line 6 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL3408 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 r8 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S19CLO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS REV
       SPECIAL-NAMES.
           ALPHABET REV IS "B" "A".
       PROCEDURE DIVISION.
           DISPLAY "RUN"
           STOP RUN.
