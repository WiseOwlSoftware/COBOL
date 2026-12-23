      *>--- conformance-case
      *> id: 2014-SR-14_9_24_2-7-2
      *> rules: [2014-SR-14.9.24.2-7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.24.2 SR7 (MOVE statement). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL0819 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r18 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DRAFT056.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC 1(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE HIGH-VALUE TO B.
           STOP RUN.
