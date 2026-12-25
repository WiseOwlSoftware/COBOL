      *>--- conformance-case
      *> id: 2014-SR-14_9_35_2-25
      *> rules: [2014-SR-14.9.35.2-25, 2002-SR-14.8.35.2-24,
      *>    SR-14.9.39.3-25]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-14_9_35_2-25-control
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2014:14.9.35.2 SR25 (SET statement). A refusal: the rule
      *> forbids line 11 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1667 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r20 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR25UD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE ES IS SUITE-LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       PROCEDURE DIVISION.
<<         SET LOCALE USER-DEFAULT TO USER-DEFAULT
           DISPLAY "DONE"
           STOP RUN.
