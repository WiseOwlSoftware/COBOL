      *>--- conformance-case
      *> id: 2014-SR-14_9_35_2-27-2
      *> rules: [2014-SR-14.9.35.2-27]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.35.2 SR27 (SET statement). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1668 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r20 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR27PP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PP USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
           SET LOCALE LC_ALL TO PP
           STOP RUN.
