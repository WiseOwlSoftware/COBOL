      *>--- conformance-case
      *> id: 2014-SR-14_9_1_2-1
      *> rules: [2014-SR-14.9.1.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.1.2 SR1 (ACCEPT statement). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL0818 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r15 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> draft 2014-SR-14.9.1.2-1: ACCEPT into an index data item is
      *> refused
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACC1IX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IX USAGE INDEX.
       PROCEDURE DIVISION.
           ACCEPT IX.
           STOP RUN.
