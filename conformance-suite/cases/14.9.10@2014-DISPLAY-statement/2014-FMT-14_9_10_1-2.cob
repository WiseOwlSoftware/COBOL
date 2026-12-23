      *>--- conformance-case
      *> id: 2014-FMT-14_9_10_1-2
      *> rules: [2014-FMT-14.9.10.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.10.1 (DISPLAY statement). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2269 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF084.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CONSOLE IS CONS.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "a" WITH NO ADVANCING UPON CONS
           DISPLAY " "
           STOP RUN.
