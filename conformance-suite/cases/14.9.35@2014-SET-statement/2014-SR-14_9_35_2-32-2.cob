      *>--- conformance-case
      *> id: 2014-SR-14_9_35_2-32-2
      *> rules: [2014-SR-14.9.35.2-32]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.35.2 SR32 (SET statement). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1940 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r20 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR32SNAN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F USAGE FLOAT-LONG.
       01 N PIC S9(4).
       PROCEDURE DIVISION.
           SET CONTENT OF F TO FLOAT-NOT-A-NUMBER-SIGNALING
           STOP RUN.
